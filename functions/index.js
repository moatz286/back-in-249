// Public share pages for Back in 249.
//
//   /post?id=<postId>       a single memory
//   /profile?id=<userId>    a person and their latest memories
//
// Why a function: the Flutter web app is a single-page app, so link-preview
// crawlers (WhatsApp, Telegram, X, Facebook...) only ever see its static
// index.html. This renders real HTML with per-post Open Graph tags (title,
// caption, thumbnail) and lets anyone read a PUBLIC memory without signing
// in. It reads with the Admin SDK, so Firestore rules are unchanged, and it
// only ever returns content from accounts that are not private.
const { onRequest } = require('firebase-functions/v2/https');
const admin = require('firebase-admin');

admin.initializeApp();
const db = admin.firestore();

Object.assign(exports, (({ _test, ...fns }) => fns)(require('./notifications')));

const SITE = 'https://mobile-back-in-249.web.app';
const PLAY_URL =
  'https://play.google.com/store/apps/details?id=com.t2h2soft.back_in_249';
const IOS_URL = 'https://testflight.apple.com/join/9J1eTnfS';
const APP_ID = 'com.t2h2soft.back_in_249';
const DEFAULT_IMAGE = `${SITE}/icons/Icon-512.png`;

const T = {
  ar: {
    dir: 'rtl',
    brand: 'Back in 249',
    tagline: 'رجّعنا لسودان زمان',
    open: 'افتح في التطبيق',
    play: 'حمّل من Google Play',
    ios: 'حمّل لآيفون (TestFlight)',
    web: 'ادخل من المتصفح',
    privateTitle: 'الحساب ده خاص',
    privateText: 'صاحب الحساب اختار يخلي ذكرياته لأصحابه بس. حمّل التطبيق وتابعو عشان تشوفها.',
    missingTitle: 'ما لقينا الذكرى دي',
    missingText: 'يمكن اتحذفت أو الرابط غلط. اكتشف ذكريات تانية في التطبيق.',
    by: 'بواسطة',
    posts: 'الذكريات',
    cta: 'شارك ذكرياتك وتابع أهلك وصحابك',
    desc: 'ذكريات السودان · Back in 249',
  },
  en: {
    dir: 'ltr',
    brand: 'Back in 249',
    tagline: 'Take me back to Sudan',
    open: 'Open in the app',
    play: 'Get it on Google Play',
    ios: 'Get it on iPhone (TestFlight)',
    web: 'Continue on the web',
    privateTitle: 'This account is private',
    privateText: 'The owner shares memories with their friends only. Get the app and follow them to see them.',
    missingTitle: 'We could not find this memory',
    missingText: 'It may have been deleted, or the link is wrong. Discover more memories in the app.',
    by: 'By',
    posts: 'Memories',
    cta: 'Share your memories and stay close to family and friends',
    desc: 'Memories of Sudan · Back in 249',
  },
};

const esc = (s) =>
  String(s ?? '')
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');

// Only ever embed http(s) URLs we got from our own data.
const safeUrl = (u) => (/^https:\/\//i.test(String(u || '')) ? String(u) : '');

const clip = (s, n) => {
  const t = String(s ?? '').replace(/\s+/g, ' ').trim();
  return t.length > n ? t.slice(0, n - 1) + '…' : t;
};

function pickLang(req) {
  const q = String(req.query.lang || '').toLowerCase();
  if (q === 'ar' || q === 'en') return q;
  return /^ar/i.test(String(req.get('accept-language') || '')) ? 'ar' : 'en';
}

function page({ lang, title, description, image, url, body, status }) {
  const t = T[lang];
  return {
    status: status || 200,
    html: `<!doctype html>
<html lang="${lang}" dir="${t.dir}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(title)}</title>
<meta name="description" content="${esc(description)}">
<meta property="og:type" content="article">
<meta property="og:site_name" content="Back in 249">
<meta property="og:title" content="${esc(title)}">
<meta property="og:description" content="${esc(description)}">
<meta property="og:image" content="${esc(image)}">
<meta property="og:url" content="${esc(url)}">
<meta name="twitter:card" content="summary_large_image">
<meta name="twitter:title" content="${esc(title)}">
<meta name="twitter:description" content="${esc(description)}">
<meta name="twitter:image" content="${esc(image)}">
<meta name="theme-color" content="#31C48D">
<link rel="icon" href="${SITE}/favicon.png">
<style>
*{box-sizing:border-box}body{margin:0;font-family:system-ui,-apple-system,"Segoe UI",Roboto,"Noto Sans Arabic",Tahoma,sans-serif;background:#f3efe6;color:#1c2b24;line-height:1.55}
header{background:#31C48D;color:#fff;padding:14px 18px;display:flex;align-items:center;justify-content:space-between}
header b{font-size:20px}header span{opacity:.9;font-size:13px}
main{max-width:640px;margin:0 auto;padding:16px}
.card{background:#fff;border-radius:16px;overflow:hidden;box-shadow:0 2px 14px rgba(0,0,0,.08)}
.who{display:flex;align-items:center;gap:12px;padding:14px}
.who img,.av{width:44px;height:44px;border-radius:50%;object-fit:cover;background:#cfe9dd}
.who div b{display:block}.who small{color:#5b6b63}
.pics{display:flex;overflow-x:auto;scroll-snap-type:x mandatory;gap:2px;background:#000}
.pics img{width:100%;flex:0 0 100%;max-height:78vh;object-fit:contain;scroll-snap-align:center;background:#111}
.txt{padding:14px}.loc{color:#31805f;font-weight:600;margin-bottom:6px}.meta{color:#7a8a82;font-size:13px;margin-top:8px}
.grid{display:grid;grid-template-columns:repeat(3,1fr);gap:4px;padding:4px}.grid a img{width:100%;aspect-ratio:1;object-fit:cover;display:block}
.cta{margin:18px 0;text-align:center}.cta p{color:#40574c}
.btn{display:block;margin:8px auto;max-width:340px;padding:13px 18px;border-radius:999px;text-decoration:none;font-weight:700;text-align:center}
.p{background:#31C48D;color:#fff}.s{background:#fff;color:#1c6e4d;border:2px solid #31C48D}
.mobile{display:none}@media (max-width:820px){.mobile{display:block}}
.center{text-align:center;padding:40px 16px}
</style>
</head>
<body>
<header><b>${esc(t.brand)}</b><span>${esc(t.tagline)}</span></header>
<main>${body}
<div class="cta">
<p>${esc(t.cta)}</p>
<a class="btn p mobile" id="openapp" href="#">${esc(t.open)}</a>
<a class="btn p" href="${PLAY_URL}">${esc(t.play)}</a>
<a class="btn s" href="${IOS_URL}">${esc(t.ios)}</a>
<a class="btn s" href="${SITE}/">${esc(t.web)}</a>
</div></main>
<script>
(function(){var a=document.getElementById('openapp');if(!a)return;
a.addEventListener('click',function(e){e.preventDefault();
var ua=navigator.userAgent||'';
if(/android/i.test(ua)){location.href='intent://${'${KIND}'}#Intent;scheme=yourapp;package=${APP_ID};S.browser_fallback_url='+encodeURIComponent('${PLAY_URL}')+';end';}
else{location.href='yourapp://${'${KIND}'}';setTimeout(function(){location.href='${IOS_URL}';},1200);}
});})();
</script>
</body></html>`,
  };
}

function send(res, { status, html }, maxAge = 300) {
  res
    .status(status)
    .set('Content-Type', 'text/html; charset=utf-8')
    .set('Cache-Control', `public, max-age=${maxAge}, s-maxage=${maxAge * 2}`)
    .send(html);
}

const fillKind = (p, kind) => ({ ...p, html: p.html.split('${KIND}').join(kind) });

async function isPublicUser(userId) {
  if (!userId) return false;
  const snap = await db.collection('users').doc(String(userId)).get();
  return snap.exists && snap.data().isPrivate !== true;
}

function dateText(ts, lang) {
  try {
    const d = ts && ts.toDate ? ts.toDate() : null;
    if (!d) return '';
    return d.toLocaleDateString(lang === 'ar' ? 'ar-SD' : 'en-GB', {
      year: 'numeric', month: 'long', day: 'numeric',
    });
  } catch (_) { return ''; }
}

async function renderPost(req, res, lang) {
  const t = T[lang];
  const id = String(req.query.id || '').trim();
  const url = `${SITE}/post?id=${encodeURIComponent(id)}`;
  const notFound = () =>
    send(res, fillKind(page({
      lang, status: 404, url, image: DEFAULT_IMAGE,
      title: `${t.missingTitle} · Back in 249`, description: t.desc,
      body: `<div class="center"><h2>${esc(t.missingTitle)}</h2><p>${esc(t.missingText)}</p></div>`,
    }), 'post'), 60);
  if (!/^[A-Za-z0-9_-]{6,128}$/.test(id)) return notFound();

  const snap = await db.collection('posts').doc(id).get();
  if (!snap.exists) return notFound();
  const p = snap.data();

  if (p.isPrivate === true || !(await isPublicUser(p.userId))) {
    return send(res, fillKind(page({
      lang, url, image: DEFAULT_IMAGE,
      title: `${t.privateTitle} · Back in 249`, description: t.privateText,
      body: `<div class="center"><h2>${esc(t.privateTitle)}</h2><p>${esc(t.privateText)}</p></div>`,
    }), `post/${id}`), 120);
  }

  const images = (Array.isArray(p.image) ? p.image : []).map(safeUrl).filter(Boolean);
  const name = p.name || p.handler || 'Back in 249';
  const handle = p.handler ? '@' + p.handler : '';
  const caption = clip(p.caption, 280);
  const loc = clip(p.location, 80);
  const title = `${name} · Back in 249`;
  const description = clip([loc, caption].filter(Boolean).join(' — '), 200) || t.desc;
  const avatar = safeUrl(p.profilePicUrl);
  const body = `<div class="card">
<div class="who">${avatar ? `<img src="${esc(avatar)}" alt="">` : '<span class="av"></span>'}<div><b>${esc(name)}</b><small>${esc(handle)}</small></div></div>
<div class="pics">${images.map((u) => `<img src="${esc(u)}" alt="${esc(caption || name)}" loading="lazy">`).join('')}</div>
<div class="txt">${loc ? `<div class="loc">📍 ${esc(loc)}</div>` : ''}${caption ? `<div>${esc(p.caption)}</div>` : ''}<div class="meta">${esc(dateText(p.takenAt || p.timestamp, lang))}</div></div>
</div>`;
  return send(res, fillKind(page({
    lang, url, title, description, body, image: images[0] || DEFAULT_IMAGE,
  }), `post/${id}`));
}

async function renderProfile(req, res, lang) {
  const t = T[lang];
  const id = String(req.query.id || '').trim();
  const url = `${SITE}/profile?id=${encodeURIComponent(id)}`;
  const notFound = () =>
    send(res, fillKind(page({
      lang, status: 404, url, image: DEFAULT_IMAGE,
      title: `${t.missingTitle} · Back in 249`, description: t.desc,
      body: `<div class="center"><h2>${esc(t.missingTitle)}</h2><p>${esc(t.missingText)}</p></div>`,
    }), 'profile'), 60);
  if (!/^[A-Za-z0-9_-]{6,128}$/.test(id)) return notFound();

  const snap = await db.collection('users').doc(id).get();
  if (!snap.exists) return notFound();
  const u = snap.data();
  const name = u.name || u.handler || 'Back in 249';
  const avatar = safeUrl(u.profilePicUrl);

  if (u.isPrivate === true) {
    return send(res, fillKind(page({
      lang, url, image: avatar || DEFAULT_IMAGE,
      title: `${name} · Back in 249`, description: t.privateText,
      body: `<div class="center"><h2>${esc(name)}</h2><p>${esc(t.privateTitle)}</p><p>${esc(t.privateText)}</p></div>`,
    }), `profile/${id}`), 120);
  }

  const ps = await db.collection('posts').where('userId', '==', id).limit(60).get();
  const posts = ps.docs
    .map((d) => ({ id: d.id, ...d.data() }))
    .filter((p) => p.isPrivate !== true && Array.isArray(p.image) && safeUrl(p.image[0]))
    .sort((a, b) => (b.timestamp?.toMillis?.() || 0) - (a.timestamp?.toMillis?.() || 0))
    .slice(0, 15);
  const bio = clip(u.bio, 200);
  const body = `<div class="card">
<div class="who">${avatar ? `<img src="${esc(avatar)}" alt="">` : '<span class="av"></span>'}<div><b>${esc(name)}</b><small>${esc(u.handler ? '@' + u.handler : '')}</small></div></div>
${bio ? `<div class="txt">${esc(bio)}</div>` : ''}
<div class="txt"><b>${esc(t.posts)}</b></div>
<div class="grid">${posts.map((p) => `<a href="/post?id=${encodeURIComponent(p.id)}"><img src="${esc(safeUrl(p.image[0]))}" alt="" loading="lazy"></a>`).join('')}</div>
</div>`;
  return send(res, fillKind(page({
    lang, url, body,
    title: `${name} · Back in 249`,
    description: bio || t.desc,
    image: (posts[0] && safeUrl(posts[0].image[0])) || avatar || DEFAULT_IMAGE,
  }), `profile/${id}`));
}

exports.sharePage = onRequest(
  { region: 'us-central1', memory: '256MiB', maxInstances: 10, timeoutSeconds: 15 },
  async (req, res) => {
    const lang = pickLang(req);
    try {
      if (req.path.startsWith('/profile')) return await renderProfile(req, res, lang);
      return await renderPost(req, res, lang);
    } catch (e) {
      console.error('sharePage failed', e);
      res.status(500).set('Content-Type', 'text/plain; charset=utf-8').send('Something went wrong');
    }
  },
);
