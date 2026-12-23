// Тал Нутгийн Хаан — service worker (суулгах боломж + ачаалал хурдасгах)
// Том файл: кэшээс шууд өгнө (?v= өөрчлөгдвөл л шинээр татна). Ар талд дахин шалгаж татахгүй: GitHub Pages шинэчлэлт бүрт бүх файлын огноо өөрчлөгддөг тул бүгдийг дахин татаж гацаадаг байсан (2026-12-19).
// Шинэ ?v= хувилбар хадгалагдахад ижил файлын хуучин хувилбарыг кэшээс устгана (утасны санах ой дүүрэхгүй).
const CV = 'tnh-v1';
self.addEventListener('install', e => { self.skipWaiting(); });
self.addEventListener('activate', e => { e.waitUntil((async () => { const ks = await caches.keys(); await Promise.all(ks.filter(k => k !== CV).map(k => caches.delete(k))); await self.clients.claim(); })()); });
async function put(r, x) {
  try {
    const k = await caches.open(CV), u = new URL(r.url);
    await k.put(r, x);
    const ks = await k.keys();
    if (u.searchParams.has('r')) return;                                       // дахин оролдлого (&r=) нь үндсэн хувилбарыг устгахгүй
    const vv = u.searchParams.get('v');
    await Promise.all(ks.filter(q => { const v = new URL(q.url); return v.pathname === u.pathname && v.searchParams.get('v') !== vv && !v.searchParams.has('r'); }).map(q => k.delete(q)));
  } catch (e) {}
}
self.addEventListener('fetch', e => {
  const r = e.request; if (r.method !== 'GET') return;
  const u = new URL(r.url); if (u.origin !== location.origin) return;          // Firebase, QPay зэргийг оролдохгүй
  if (r.headers.has('range')) return;                                           // ch.bin зэрэг хэсэгчилсэн таталт
  if (r.mode === 'navigate' || /\/(index\.html)?$/.test(u.pathname)) {         // index.html: эхлээд сүлжээ (HTTP кэшийг тойрч шинэчлэлт шалгана), байхгүй бол кэш
    e.respondWith(fetch(new Request(r.url,{cache:'no-cache',credentials:'same-origin'})).then(x => { if (x.ok && !/\/(battle3d|world3d|web|hf)(\/|$)|\/(privacy|terms|delete-account)\.html$/.test(u.pathname)) { const c = x.clone(); caches.open(CV).then(k => k.put('./index.html', c)); } return x; }).catch(() => caches.match('./index.html')));
    return; }
  if (/\.(bin|m4a|jpg|png|webp|js)$|\/hf\/ay\/[^/]+\.(json|css|mp3)$/.test(u.pathname)) {                        // том файл: кэш эхэлж
    e.respondWith(caches.match(r).then(c => {
      if (c) return c;
      return fetch(r).then(x => { if (x.ok && x.status === 200) { const y = x.clone(), p = put(r, y); try { e.waitUntil(p); } catch (_) {} } return x; });
    })); }
});
