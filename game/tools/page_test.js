// Холбоосны хуудасны дараалал (кино, алгасах, нэр, тоглоом)-ыг jsdom дээр шалгана, жинхэнэ хөтөч биш: NODE_PATH=.../node_modules node tools/page_test.js хавтас. bad 0 бол зөв
const { JSDOM } = require('jsdom'); const fs = require('fs'); const P = process.argv[2] + '/';
const html = fs.readFileSync(P + 'index.html', 'utf8'); let bad = 0; const ok = (n, c) => { if (!c) bad++; console.log(c ? 'ok  ' : 'BAD ', n); };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function page(o = {}) {
  const log = [], fetched = []; let v, engineCalls = 0, ticks = 0, lastNow = 0;
  const dom = new JSDOM(html.replace(/<script>/, '<script id=m>'), { runScripts: 'dangerously', pretendToBeVisual: true, url: 'https://x.test/', beforeParse(w) {
    w.console.error = (...a) => { log.push(a.join(' ')); if (process.env.D) console.log(a); };
    w.TextDecoder = TextDecoder; w.Response = Response; w.Blob = Blob; w.DecompressionStream = o.noDS ? undefined : DecompressionStream; w.URL.createObjectURL = () => 'blob:k'; w.URL.revokeObjectURL = () => log.push('revoke');
    w.fetch = async (n) => { fetched.push(n); if (o.noKino && n === 'kino.mp4') throw new Error('no'); if (o.slow && n !== 'kino.mp4') await sleep(o.slow);
      const body = n === 'kino.mp4' ? Buffer.alloc(5000) : Buffer.from(require('zlib').gzipSync(Buffer.from('data:' + n)).toString('base64')); return new Response(body); };
    const M = w.HTMLMediaElement.prototype; let ct = 0, playing = false, ended = false;
    Object.defineProperty(M, 'currentTime', { get: () => ct, set(x) { ct = x; ended = false; } }); Object.defineProperty(M, 'ended', { get: () => ended });
    M.load = () => {}; M.play = function () { if (o.noPlay) return Promise.reject(new Error('NotAllowed')); playing = true; ended = false; return Promise.resolve(); }; M.pause = function () { if (playing) { playing = false; this.dispatchEvent(new w.Event('pause')); } };
    v = { get t() { return ct; }, set t(x) { ct = x; }, get playing() { return playing; }, end() { ct = 64.5; ended = true; playing = false; const e = w.document.getElementById('v'); e.dispatchEvent(new w.Event('pause')); e.dispatchEvent(new w.Event('ended')); }, sys() { w.document.getElementById('v').pause(); } };
    w.__stub = (`const Engine = class { constructor(c){ window.__cfg = c; } static getMissingFeatures(){ return ${o.miss ? "['WebGL2']" : '[]'}; } async startGame(){ const a = await (await fetch('index.wasm')).text(), b = await (await fetch('index.pck?x')).text(); window.__data = [a, b]; if (${!!o.crash}) throw new Error('boom'); window.__start(); } };`);
    w.__start = () => { engineCalls++; const loop = () => { ticks++; lastNow = w.performance.now(); w.requestAnimationFrame(loop); }; w.requestAnimationFrame(loop); };
    const ap = w.Element.prototype.append; w.Element.prototype.append = function (s) { if (s.tagName === 'SCRIPT') { const q = w.document.createElement('script'); q.textContent = w.__stub; ap.call(this, q); setTimeout(() => s.onload(), 5); } else ap.call(this, s); };
  } });
  const w = dom.window, $ = (i) => w.document.getElementById(i), vis = (i) => !$(i).classList.contains('nuu'), click = (i) => $(i).dispatchEvent(new w.MouseEvent('click', { bubbles: true }));
  return { w, $, vis, click, log, fetched, get v() { return v; }, get ticks() { return ticks; }, get lastNow() { return lastNow; }, get calls() { return engineCalls; } };
}
const T = {
  async full() { const p = await page(); ok('эхэнд «Алгасах» бий, товчнууд нуугдсан', p.vis('alga') && !p.vis('songo')); await sleep(900);
    ok('кино бэлэн болж дарах зураг гарав', p.vis('dar') && !p.vis('kach')); ok('киноны дараа тоглоом ачаалсан', p.fetched[0] === 'kino.mp4' && p.fetched.length === 3 && p.calls === 1); ok('файл зөв задарсан', p.w.__data.join() === 'data:engine.wasm.gz.b64.txt,data:game.pck.gz.b64.txt');
    const n = p.ticks; await sleep(300); ok('тоглоом киноны ард зогссон (' + n + ' зураг)', p.ticks === n && n >= 20 && n < 30); const before = p.lastNow;
    p.click('dar'); ok('дарахад кино эхлэв', p.v.playing && !p.vis('dar')); p.v.t = 53; await sleep(150); ok('53.0-д кино хэвээр', !p.$('kino').classList.contains('uus')); p.v.t = 53.4; await sleep(150);
    ok('53.4-т нэр рүү уусав, дуу үргэлжилсэн, товч гараагүй', p.$('kino').classList.contains('uus') && p.v.playing && !p.vis('songo') && !p.$('kino').classList.contains('hurdan')); p.v.end(); ok('дуу дуусахад хоёр товч гарав', p.vis('songo') && !p.vis('alga') && !p.$('dahin').disabled);
    p.click('dahin'); ok('«Кино үзэх» эхнээс', p.v.playing && p.v.t === 0 && !p.$('kino').classList.contains('uus') && p.vis('alga') && !p.vis('songo')); await sleep(150); p.click('alga'); ok('«Алгасах» нэр рүү', p.vis('songo') && !p.v.playing && p.$('kino').classList.contains('uus'));
    p.click('ehle'); await sleep(200); ok('«Эхлэх» шууд тоглоом', p.$('eh').classList.contains('off') && p.ticks > n && p.calls === 1); ok('тоглоомын цаг үсрээгүй (' + Math.round(p.lastNow - before) + ' мс)', p.lastNow - before < 450); await sleep(1100); ok('киног санах ойгоос чөлөөлсөн', p.log.includes('revoke') && p.$('eh').style.display === 'none' && !p.vis('dar')); },
  async quick() { const p = await page({ slow: 500 }); p.click('alga'); ok('ачаалж байхад алгасав', p.vis('songo') && !p.vis('dar')); p.click('ehle'); await sleep(100); ok('ачаалалтын мөр гарав', p.vis('ach') && !p.vis('songo')); await sleep(1500); ok('бэлэн болмогц өөрөө орсон', p.$('eh').classList.contains('off') && p.calls === 1 && p.ticks > 0); },
  async titleSkip() { const p = await page(); await sleep(900); p.click('dar'); p.v.t = 56; await sleep(150); p.click('alga'); ok('нэрийн дууг алгасахад товч гарч дуу зогсов', p.vis('songo') && !p.v.playing); },
  async pause() { const p = await page(); await sleep(900); p.click('dar'); p.v.t = 20; p.v.sys(); ok('кино тасалдвал «Үргэлжлүүлэх»', p.vis('dar') && p.$('dar').textContent === 'Үргэлжлүүлэх'); p.click('dar'); ok('үргэлжилсэн', p.v.playing && p.v.t === 20); p.v.t = 57; await sleep(150); p.v.sys(); ok('нэр дээр тасалдвал товчнууд', p.vis('songo')); },
  async noPlay() { const p = await page({ noPlay: 1 }); await sleep(900); p.click('dar'); await sleep(20); ok('хөтөч тоглуулахыг хориглоход дахин дарж болно', p.vis('dar')); p.click('alga'); ok('алгасаж болно', p.vis('songo')); },
  async noKino() { const p = await page({ noKino: 1 }); await sleep(7600); ok('кино ирэхгүй бол нэр рүү, «Кино үзэх» нуугдсан', p.vis('songo') && !p.vis('dahin')); p.click('ehle'); await sleep(900); ok('тоглоом орсон', p.$('eh').classList.contains('off')); },
  async fail() { for (const o of [{ miss: 1 }, { noDS: 1 }, { crash: 1 }]) { const p = await page(o); await sleep(900); p.click('dar'); p.v.end(); ok('алдааны мөр: ' + p.$('ach').textContent, p.vis('ach')); } },
};
(async () => { await Promise.all(Object.values(T).map((f) => f())); console.log('bad', bad); process.exit(bad ? 1 : 0); })();
