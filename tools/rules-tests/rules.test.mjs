import { initializeTestEnvironment, assertSucceeds, assertFails } from '@firebase/rules-unit-testing';
import { readFileSync } from 'fs';
import { doc, getDoc, setDoc, updateDoc, deleteDoc, addDoc, collection, arrayUnion, arrayRemove, getDocs, query, where } from 'firebase/firestore';

const env = await initializeTestEnvironment({ projectId: 'demo-back249',
  firestore: { host: '127.0.0.1', port: 8085, rules: readFileSync('./firestore.rules', 'utf8') } });
let pass = 0, fail = 0;
const t = async (name, fn) => { try { await fn(); pass++; console.log('ok   ', name); } catch (e) { fail++; console.log('FAIL ', name, '\n      ', String(e.message).split('\n')[0]); } };

await env.withSecurityRulesDisabled(async (ctx) => {
  const db = ctx.firestore();
  const u = (id, extra={}) => setDoc(doc(db, 'users', id), { id, name: id, email: id+'@x.com', followers: [], following: [], posts: [], isPrivate: false, ...extra });
  await u('alice'); await u('bob'); await u('carol'); await u('priv', { isPrivate: true });
  await setDoc(doc(db, 'posts', 'p1'), { userId: 'alice', image: ['a'], totalReactions: 0, emojis: {}, caption: 'c' });
  await setDoc(doc(db, 'notifications', 'n1'), { receiverId: 'alice', read: false, type: 'x' });
  await setDoc(doc(db, 'notifications', 'n2'), { receiverId: 'bob', read: false, type: 'x' });
});
const as = (uid) => env.authenticatedContext(uid).firestore();
const anon = env.unauthenticatedContext().firestore();

// ---- follow graph
await t('bob follows alice (both sides, own uid)', async () => {
  const db = as('bob');
  await assertSucceeds(updateDoc(doc(db,'users','alice'), { followers: arrayUnion('bob') }));
  await assertSucceeds(updateDoc(doc(db,'users','bob'), { following: arrayUnion('alice') }));
});
await t('bob unfollows alice', async () => {
  const db = as('bob');
  await assertSucceeds(updateDoc(doc(db,'users','alice'), { followers: arrayRemove('bob') }));
  await assertSucceeds(updateDoc(doc(db,'users','bob'), { following: arrayRemove('alice') }));
});
await t('bob CANNOT add carol to alice followers', async () =>
  assertFails(updateDoc(doc(as('bob'),'users','alice'), { followers: arrayUnion('carol') })));
await t('bob CANNOT wipe alice followers', async () => {
  await env.withSecurityRulesDisabled(c => updateDoc(doc(c.firestore(),'users','alice'), { followers: ['carol','bob'] }));
  await assertFails(updateDoc(doc(as('bob'),'users','alice'), { followers: [] }));
  await env.withSecurityRulesDisabled(c => updateDoc(doc(c.firestore(),'users','alice'), { followers: [] }));
});
await t('bob CANNOT follow private account directly', async () =>
  assertFails(updateDoc(doc(as('bob'),'users','priv'), { followers: arrayUnion('bob') })));
await t('bob CANNOT edit alice name/email', async () =>
  assertFails(updateDoc(doc(as('bob'),'users','alice'), { name: 'hacked' })));
await t('bob CANNOT force alice to follow bob', async () =>
  assertFails(updateDoc(doc(as('bob'),'users','alice'), { following: arrayUnion('bob') })));
await t('alice edits own profile', async () =>
  assertSucceeds(updateDoc(doc(as('alice'),'users','alice'), { bio: 'hi' })));
// private account approves bob: owner adds bob to own followers and bob.following gets 'priv'
await t('private owner approves request (own followers + requester.following)', async () => {
  const db = as('priv');
  await assertSucceeds(updateDoc(doc(db,'users','priv'), { followers: arrayUnion('bob') }));
  await assertSucceeds(updateDoc(doc(db,'users','bob'), { following: arrayUnion('priv') }));
});
await t('bob can unfollow private account', async () =>
  assertSucceeds(updateDoc(doc(as('bob'),'users','priv'), { followers: arrayRemove('bob') })));
await t('alice removes bob from her followers (remove follower)', async () => {
  await env.withSecurityRulesDisabled(c => updateDoc(doc(c.firestore(),'users','alice'), { followers: ['bob'] }));
  await env.withSecurityRulesDisabled(c => updateDoc(doc(c.firestore(),'users','bob'), { following: ['alice'] }));
  const db = as('alice');
  await assertSucceeds(updateDoc(doc(db,'users','alice'), { followers: arrayRemove('bob') }));
  await assertSucceeds(updateDoc(doc(db,'users','bob'), { following: arrayRemove('alice') }));
});
await t('anonymous cannot read users', async () => assertFails(getDoc(doc(anon,'users','alice'))));

// ---- posts
await t('carol reacts +1', async () =>
  assertSucceeds(updateDoc(doc(as('carol'),'posts','p1'), { emojis: { carol: '❤' }, totalReactions: 1 })));
await t('carol CANNOT jump total to 999', async () =>
  assertFails(updateDoc(doc(as('carol'),'posts','p1'), { totalReactions: 999 })));
await t('carol CANNOT change caption', async () =>
  assertFails(updateDoc(doc(as('carol'),'posts','p1'), { caption: 'x' })));
await t('carol CANNOT delete alice post', async () => assertFails(deleteDoc(doc(as('carol'),'posts','p1'))));
await t('alice edits caption', async () => assertSucceeds(updateDoc(doc(as('alice'),'posts','p1'), { caption: 'new' })));
await t('alice creates post', async () =>
  assertSucceeds(setDoc(doc(as('alice'),'posts','p2'), { userId: 'alice', image: ['x'], caption: '', totalReactions: 0, emojis: {} })));
await t('alice CANNOT create post as bob', async () =>
  assertFails(setDoc(doc(as('alice'),'posts','p3'), { userId: 'bob', image: ['x'] })));
await t('alice deletes own post', async () => assertSucceeds(deleteDoc(doc(as('alice'),'posts','p2'))));

// ---- notifications
await t('alice reads own notifications (query)', async () =>
  assertSucceeds(getDocs(query(collection(as('alice'),'notifications'), where('receiverId','==','alice')))));
await t('alice CANNOT read bob notification', async () => assertFails(getDoc(doc(as('alice'),'notifications','n2'))));
await t('alice marks own read', async () => assertSucceeds(updateDoc(doc(as('alice'),'notifications','n1'), { read: true })));
await t('alice deletes own notif', async () => assertSucceeds(deleteDoc(doc(as('alice'),'notifications','n1'))));
await t('alice CANNOT create notification', async () =>
  assertFails(setDoc(doc(as('alice'),'notifications','nx'), { receiverId: 'bob' })));

// ---- follow requests & blocks & reports
await t('bob sends follow request to priv', async () =>
  assertSucceeds(setDoc(doc(as('bob'),'users','priv','follow_requests','bob'), { followerId: 'bob', uid: 'bob', timestamp: 1 })));
await t('bob CANNOT list all priv requests', async () => assertFails(getDocs(collection(as('bob'),'users','priv','follow_requests'))));
await t('bob reads only his own request (query by followerId)', async () =>
  assertSucceeds(getDocs(query(collection(as('bob'),'users','priv','follow_requests'), where('followerId','==','bob')))));
await t('bob CANNOT query someone else\'s request', async () =>
  assertFails(getDocs(query(collection(as('bob'),'users','priv','follow_requests'), where('followerId','==','carol')))));
await t('priv reads requests', async () => assertSucceeds(getDocs(collection(as('priv'),'users','priv','follow_requests'))));
await t('bob cancels own request', async () => assertSucceeds(deleteDoc(doc(as('bob'),'users','priv','follow_requests','bob'))));
await t('alice blocks bob', async () => assertSucceeds(setDoc(doc(as('alice'),'users','alice','blocked_users','bob'), { t: 1 })));
await t('bob can check he is blocked', async () => assertSucceeds(getDoc(doc(as('bob'),'users','alice','blocked_users','bob'))));
await t('carol CANNOT list/read alice blocked', async () => assertFails(getDoc(doc(as('carol'),'users','alice','blocked_users','bob'))));
await t('report post', async () => assertSucceeds(addDoc(collection(as('bob'),'reported_posts'), { postId:'p1', reportedBy:'bob', report:'spam', timestamp: 1 })));
await t('report post as someone else fails', async () => assertFails(addDoc(collection(as('bob'),'reported_posts'), { postId:'p1', reportedBy:'carol', report:'spam' })));
await t('reports not readable', async () => assertFails(getDocs(collection(as('bob'),'reported_posts'))));
await t('random collection denied', async () => assertFails(setDoc(doc(as('bob'),'foo','x'), { a: 1 })));

console.log(`\n${pass} passed, ${fail} failed`);
await env.cleanup(); process.exit(fail ? 1 : 0);
