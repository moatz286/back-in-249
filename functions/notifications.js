// Server-side notifications, delete clean-up and housekeeping.
//
// These replace the separate Render server (back-in-249-notifications).
// Everything is driven by Firestore / Auth events, so it cannot be faked by a
// client and does not depend on the sender's phone staying online.
const { onDocumentCreated, onDocumentUpdated, onDocumentDeleted } =
  require('firebase-functions/v2/firestore');
const { onSchedule } = require('firebase-functions/v2/scheduler');
const functionsV1 = require('firebase-functions/v1');
const admin = require('firebase-admin');

const db = admin.firestore();
const FieldValue = admin.firestore.FieldValue;
const REGION = 'us-central1';
const opts = { region: REGION, memory: '256MiB', maxInstances: 10 };

// During the switch-over the old Render server may still send the same
// notification. Skip when an identical one was stored in the last 2 minutes.
async function alreadyNotified({ type, creatorId, receiverId, postId }) {
  let q = db.collection('notifications')
    .where('receiverId', '==', receiverId)
    .where('creatorId', '==', creatorId)
    .where('type', '==', type);
  const snap = await q.orderBy('timestamp', 'desc').limit(3).get().catch(() => null);
  if (!snap) return false;
  const cutoff = Date.now() - 2 * 60 * 1000;
  return snap.docs.some((d) => {
    const x = d.data();
    const t = x.timestamp && x.timestamp.toMillis ? x.timestamp.toMillis() : 0;
    return t >= cutoff && (postId ? x.postId === postId : true);
  });
}

async function userName(id) {
  const s = await db.collection('users').doc(id).get();
  return (s.exists && (s.data().name || s.data().handler)) || 'Someone';
}

const COPY = {
  reaction: { title: 'New Reaction', body: (n) => `${n} reacted to your post`, screen: 'post', channel: 'reaction_channel' },
  follow_request: { title: 'New Follow Request', body: (n) => `${n} wants to follow you`, screen: 'profile', channel: 'follow_request_channel' },
  follow_acceptance: { title: 'Follow Accepted', body: (n) => `${n} accepted your follow request`, screen: 'profile', channel: 'follow_acceptance_channel' },
  new_follower: { title: 'New Follower', body: (n) => `${n} started following you`, screen: 'profile', channel: 'new_follower_channel' },
  new_post: { title: 'New Memory', body: (n) => `${n} shared a new memory`, screen: 'post', channel: 'reaction_channel' },
};

// Stores the in-app notification and sends the push (same shape as before, so
// the app's existing handlers and channels keep working).
async function notify({ type, senderId, receiverId, postId }) {
  if (!senderId || !receiverId || senderId === receiverId) return;
  if (await alreadyNotified({ type, creatorId: senderId, receiverId, postId })) return;

  const [receiver, name] = await Promise.all([
    db.collection('users').doc(receiverId).get(),
    userName(senderId),
  ]);
  if (!receiver.exists) return;
  // The token lives in users/{uid}/private/push; older app versions still put
  // it on the user document, so fall back to that.
  const pushDoc = await receiver.ref.collection('private').doc('push').get().catch(() => null);
  const token = (pushDoc && pushDoc.exists && pushDoc.data().fcmToken) || receiver.data().fcmToken;
  const c = COPY[type];

  let pushSent = false;
  let reason;
  if (token) {
    try {
      await admin.messaging().send({
        token,
        notification: { title: c.title, body: c.body(name) },
        // Use the app's own channel (sound/importance) for the system-shown push.
        android: { notification: { channelId: c.channel } },
        data: {
          type, senderId, screen: c.screen, channel: c.channel,
          click_action: 'FLUTTER_NOTIFICATION_CLICK',
          ...(postId ? { postId } : {}),
        },
      });
      pushSent = true;
    } catch (e) {
      reason = e.code || String(e);
      // A dead token: forget it so we stop trying.
      if (/registration-token-not-registered|invalid-argument|invalid-registration/.test(reason)) {
        await Promise.allSettled([
          receiver.ref.update({ fcmToken: FieldValue.delete() }),
          receiver.ref.collection('private').doc('push').delete(),
        ]);
      }
    }
  } else {
    reason = 'No FCM token';
  }

  await db.collection('notifications').add({
    type,
    creatorId: senderId,
    receiverId,
    ...(postId ? { postId } : {}),
    timestamp: FieldValue.serverTimestamp(),
    status: 'unread',
    pushSent,
    source: 'cloud-function',
    ...(reason ? { reason } : {}),
  });
}

// ---- Reactions -------------------------------------------------------------
const reactors = (emojis) => {
  const out = new Set();
  Object.values(emojis || {}).forEach((e) => {
    if (e && Array.isArray(e.userIds)) e.userIds.forEach((u) => out.add(u));
  });
  return out;
};

exports.onReaction = onDocumentUpdated({ ...opts, document: 'posts/{postId}' }, async (event) => {
  const before = event.data.before.data();
  const after = event.data.after.data();
  const had = reactors(before.emojis);
  const now = reactors(after.emojis);
  const fresh = [...now].filter((u) => !had.has(u));
  for (const uid of fresh.slice(0, 5)) {
    await notify({ type: 'reaction', senderId: uid, receiverId: after.userId, postId: event.params.postId });
  }
});

// ---- Follows ---------------------------------------------------------------
exports.onFollowRequest = onDocumentCreated(
  { ...opts, document: 'users/{targetId}/follow_requests/{followerId}' },
  (event) => notify({
    type: 'follow_request', senderId: event.params.followerId, receiverId: event.params.targetId,
  }),
);

exports.onFollowersChange = onDocumentUpdated({ ...opts, document: 'users/{userId}' }, async (event) => {
  const userId = event.params.userId;
  const b = new Set(event.data.before.data().followers || []);
  const a = event.data.after.data().followers || [];
  const added = a.filter((u) => !b.has(u));
  if (!added.length) return;
  const isPrivate = event.data.after.data().isPrivate === true;
  for (const follower of added.slice(0, 20)) {
    // Private account: a new follower means a request was accepted.
    // Public account: someone simply followed.
    if (isPrivate) {
      await notify({ type: 'follow_acceptance', senderId: userId, receiverId: follower });
    } else {
      await notify({ type: 'new_follower', senderId: follower, receiverId: userId });
    }
  }
});

// ---- New post -> followers ---------------------------------------------------
exports.onPostCreate = onDocumentCreated({ ...opts, document: 'posts/{postId}' }, async (event) => {
  const p = event.data.data();
  if (!p || !p.userId || p.isPrivate === true) return;
  const author = await db.collection('users').doc(p.userId).get();
  if (!author.exists) return;
  const followers = (author.data().followers || []).slice(0, 200);
  // Fan out gently; one failing follower must not stop the rest.
  await Promise.allSettled(followers.map((f) =>
    notify({ type: 'new_post', senderId: p.userId, receiverId: f, postId: event.params.postId })));
});

// ---- Clean-up on delete --------------------------------------------------------
async function deletePostFiles(postId, images) {
  const bucket = admin.storage().bucket();
  const paths = new Set();
  for (const url of images || []) {
    try {
      const u = new URL(url);
      const m = u.pathname.match(/\/o\/(.+)$/); // firebasestorage download URL
      if (m) paths.add(decodeURIComponent(m[1]));
    } catch (_) { /* ignore */ }
  }
  // Keep files that another post still points at (duplicated posts share one image).
  const shared = new Set();
  await Promise.allSettled((images || []).map(async (url) => {
    const snap = await db.collection('posts').where('image', 'array-contains', url).limit(1).get();
    if (!snap.empty) {
      const m = new URL(url).pathname.match(/\/o\/(.+)$/);
      if (m) shared.add(decodeURIComponent(m[1]));
    }
  }));
  await Promise.allSettled([...paths].filter((p) => !shared.has(p)).map((p) => bucket.file(p).delete({ ignoreNotFound: true })));
  await bucket.deleteFiles({ prefix: `images/posts/${postId}/` }).catch(() => {});
}

async function deleteQuery(query) {
  for (;;) {
    const snap = await query.limit(400).get();
    if (snap.empty) return;
    const batch = db.batch();
    snap.docs.forEach((d) => batch.delete(d.ref));
    await batch.commit();
    if (snap.size < 400) return;
  }
}

exports.onPostDelete = onDocumentDeleted({ ...opts, document: 'posts/{postId}' }, async (event) => {
  const p = event.data.data() || {};
  const postId = event.params.postId;
  await Promise.allSettled([
    deletePostFiles(postId, p.image),
    deleteQuery(db.collection('notifications').where('postId', '==', postId)),
    p.userId
      ? db.collection('users').doc(p.userId).update({ posts: FieldValue.arrayRemove(postId) })
      : Promise.resolve(),
  ]);
});

exports.onUserDelete = functionsV1.region(REGION).auth.user().onDelete(async (user) => {
  const uid = user.uid;
  // Their posts (onPostDelete then removes files and notifications).
  await deleteQuery(db.collection('posts').where('userId', '==', uid));
  await deleteQuery(db.collection('notifications').where('receiverId', '==', uid));
  await deleteQuery(db.collection('notifications').where('creatorId', '==', uid));

  // Remove them from other people's lists.
  for (const field of ['followers', 'following']) {
    const snap = await db.collection('users').where(field, 'array-contains', uid).get();
    const other = field === 'followers' ? 'following' : 'followers';
    const batch = db.batch();
    snap.docs.forEach((d) => batch.update(d.ref, { [field]: FieldValue.arrayRemove(uid) }));
    await batch.commit().catch(() => {});
    void other;
  }
  const userRef = db.collection('users').doc(uid);
  const userSnap = await userRef.get().catch(() => null);
  await db.recursiveDelete(userRef).catch(() => {});
  const bucket = admin.storage().bucket();
  // Profile pictures uploaded by older app versions live at a flat legacy path.
  const pic = userSnap && userSnap.exists ? userSnap.data().profilePicUrl : null;
  const picMatch = typeof pic === 'string' ? pic.match(/\/o\/([^?]+)/) : null;
  if (picMatch) await bucket.file(decodeURIComponent(picMatch[1])).delete({ ignoreNotFound: true }).catch(() => {});
  await Promise.allSettled([
    bucket.deleteFiles({ prefix: `images/profile_pictures/${uid}/` }),
    bucket.deleteFiles({ prefix: `images/posts/${uid}/` }),
  ]);
});

// ---- Housekeeping -----------------------------------------------------------------
exports.cleanupOldNotifications = onSchedule(
  { region: REGION, schedule: 'every day 03:00', timeZone: 'Africa/Khartoum', memory: '256MiB' },
  async () => {
    const cutoff = admin.firestore.Timestamp.fromMillis(Date.now() - 60 * 24 * 3600 * 1000);
    await deleteQuery(db.collection('notifications').where('timestamp', '<', cutoff));
  },
);

exports._test = { reactors, COPY };
