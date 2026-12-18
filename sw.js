// Тал Нутгийн Хаан — service worker (суулгах боломж + ачаалал хурдасгах)
// Том файл: кэшээс шууд өгнө. 6 цаг тутамд нэг удаа ар талд зөвхөн толгойг (HEAD) шалгаж, файл өөрчлөгдсөн бол шинээр татна.
// Шинэ ?v= хувилбар хадгалагдахад ижил файлын хуучин хувилбарыг кэшээс устгана (утасны санах ой дүүрэхгүй).
const CV = 'tnh-v1';
const RV = 6 * 3600 * 1000, chk = new Map();
self.addEventListener('install', e => { self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil((async () => { const ks = await caches.keys(); await Promise.all(ks.filter(k => k !== CV).map(k => caches.delete(k))); await self.clients.claim(); })()); });
function sig(x) { const h = x.headers; return (h.get('etag') || '') + '|' + (h.get('last-modified') || ''); }
async function put(r, x) {
  try {
    const k = await caches.open(CV), u = new URL(r.url);
    await k.put(r, x);
    const ks = await k.keys();
    await Promise.all(ks.filter(q => { const v = new URL(q.url); return v.pathname === u.pathname && v.search !== u.search; }).map(q => k.delete(q)));
  } catch (e) {}
}
async function revalidate(r, c) {
  const now = Date.now(); if (now - (chk.get(r.url) || 0) < RV) return; chk.set(r.url, now);
  try {
    const old = sig(c); if (old === '|') return;                               // хуучин хуулбарт тэмдэг алга бол шалгах аргагүй
    const h = await fetch(r.url, {method: 'HEAD', cache: 'no-cache', credentials: 'same-origin'});
    if (!h.ok || sig(h) === '|' || sig(h) === old) return;
    const x = await fetch(r.url, {cache: 'no-cache', credentials: 'same-origin'});
    if (x.ok && x.status === 200) await put(r, x);
  } catch (e) {}
}
self.addEventListener('fetch', e => {
  const r = e.request; if (r.method !== 'GET') return;
  const u = new URL(r.url); if (u.origin !== location.origin) return;          // Firebase, QPay зэргийг оролдохгүй
  if (r.headers.has('range')) return;                                           // ch.bin зэрэг хэсэгчилсэн таталт
  if (r.mode === 'navigate' || /\/(index\.html)?$/.test(u.pathname)) {         // index.html: эхлээд сүлжээ (HTTP кэшийг тойрч шинэчлэлт шалгана), байхгүй бол кэш
    e.respondWith(fetch(new Request(r.url,{cache:'no-cache',credentials:'same-origin'})).then(x => { if (x.ok && !/\/(battle3d|world3d)\//.test(u.pathname)) { const c = x.clone(); caches.open(CV).then(k => k.put('./index.html', c)); } return x; }).catch(() => caches.match('./index.html')));
    return; }
  if (/\.(bin|m4a|jpg|png|webp|js)$/.test(u.pathname)) {                        // том файл: кэш эхэлж, ар талд шалгана
    e.respondWith(caches.match(r).then(c => {
      if (c) { const p = revalidate(r, c); try { e.waitUntil(p); } catch (_) {} return c; }
      return fetch(r).then(x => { if (x.ok && x.status === 200) { const y = x.clone(), p = put(r, y); try { e.waitUntil(p); } catch (_) {} } return x; });
    })); }
});
