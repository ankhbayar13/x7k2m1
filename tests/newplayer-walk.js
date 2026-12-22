/* tests/newplayer-walk.js — Шинэ тоглогчийн замыг шалгах тест (live-д оруулахын өмнө заавал ажиллуулна).
   Шинэ хадгалалтаас гол гэрийг Lv1-ээс MAXB хүртэл түвшин түвшнээр ахиулна. Түвшин бүрт:
   - тухайн түвшинд нээгдсэн барилгыг барина,
   - бусад барилгыг гол гэрийн түвшин хүртэл, дараа нь гол гэрийг ахиулна (тоглоомын жинхэнэ upgrade() функцээр),
   - зөвхөн тэр түвшинд олж болох материалыг өгнө (тухайн материалыг гаргадаг барилга нээгдсэн бол), бусдыг 0 болгоно.
   Ахиулалт эхлэхгүй бол «гацаа» гэж хэвлээд алдаатай (exit 1) дуусна.
   Ажиллуулах: cd tests && npm i jsdom@24 && node newplayer-walk.js [хавтас=..] */
const {JSDOM, ResourceLoader, VirtualConsole} = require('jsdom'); const fs = require('fs'), path = require('path');
const ROOT = path.resolve(process.argv[2] || path.join(__dirname, '..')), ORIGIN = 'https://talnutgiinhaan.com/';
class L extends ResourceLoader { fetch(url, opt){ if(url.startsWith(ORIGIN)){ const p = path.join(ROOT, decodeURIComponent(url.slice(ORIGIN.length).split('?')[0].split('#')[0])); if(fs.existsSync(p) && /\.js$/.test(p)) return Promise.resolve(fs.readFileSync(p)); } return null; } }
function stub(w){
  const noop = function(){ return P; }; const P = new Proxy(function(){}, {get(t, k){ if(k === 'canvas') return {width: 300, height: 300}; if(k === 'getTransform') return () => ({a:1,b:0,c:0,d:1,e:0,f:0}); if(k === 'measureText') return () => ({width: 10}); if(k === 'getImageData' || k === 'createImageData') return () => ({data: new Uint8ClampedArray(4)}); if(k==='createLinearGradient'||k==='createRadialGradient'||k==='createPattern') return () => ({addColorStop(){}}); if(k===Symbol.toPrimitive) return () => 0; return noop; }, set(){ return true; }, apply(){ return P; }});
  w.HTMLCanvasElement.prototype.getContext = function(){ return P; };
  w.HTMLCanvasElement.prototype.toDataURL = function(){ return 'data:,'; };
  w.fetch = () => Promise.reject(new Error('offline test'));
  w.matchMedia = () => ({matches: false, addListener(){}, removeListener(){}, addEventListener(){}});
  w.requestAnimationFrame = () => 0; w.cancelAnimationFrame = () => {};
  w.AudioContext = w.webkitAudioContext = undefined; w.HTMLMediaElement.prototype.play = function(){ return Promise.resolve(); }; w.HTMLMediaElement.prototype.pause = function(){};
  w.navigator.vibrate = () => true; w.scrollTo = () => {}; w.Element.prototype.scrollIntoView = function(){};
  try{ Object.defineProperty(w.navigator, 'serviceWorker', {value: undefined}); }catch(e){}
  w.IntersectionObserver = class { observe(){} disconnect(){} unobserve(){} }; w.ResizeObserver = class { observe(){} disconnect(){} unobserve(){} };
}
(async () => {
  const html = fs.readFileSync(path.join(ROOT, 'index.html'), 'utf8');
  const dom = new JSDOM(html, {url: ORIGIN, runScripts: 'dangerously', resources: new L(), pretendToBeVisual: true, virtualConsole: new VirtualConsole(), beforeParse: stub});
  await new Promise(r => dom.window.addEventListener('load', r)); await new Promise(r => setTimeout(r, 4000));
  const g = s => dom.window.eval(s);
  const out = JSON.parse(g(`(function(){
    var says = []; say = function(t){ says.push(String(t)); };
    /* хурдлуулах: зураг, хадгалалт, дуу унтраана */
    refresh = function(){}; save = function(){}; try{ updateHUD = function(){}; }catch(e){} try{ fillM = function(){}; }catch(e){} try{ sfx = function(){}; }catch(e){}
    /* материал → гаргадаг барилга (null = үргэлж олдоно) */
    var SRC = {gold: null, wood: null, meat: 'hashaa', milk: 'hashaa', wool: 'hashaa', grain: 'tarialan', stone: 'quarry', esgii: 'esgii',
      airag: 'airag', aaruul: 'aaruul', tos: 'tos', buuz: 'buuz'};
    function canGet(x){ if(!(x in SRC)) return false; if(x === 'stone' && (S.bld.modcex || 0) >= 6) return true; /* карьер модны цехэд нэгдсэн (Lv6+) */ var b = SRC[x]; return !b || (S.bld[b] || 0) >= 1; }
    function giveRes(){ Object.keys(S.res).concat(Object.keys(SRC)).forEach(function(x){ if(/^t_/.test(x) || x === 'alt') return; S.res[x] = canGet(x) ? 1e12 : 0; }); }
    function req(k){ return (typeof BREQ !== 'undefined' && BREQ[k]) || 1; }
    S.bld = {ger: 1}; S.sites = {}; S.upg = {};
    /* гол гэрийн шаардлагад ордоггүй тусгай барилга (Хархорум, сүм гэх мэт) алгасна */
    var special = BKEYS.filter(function(k){ if(!BUILD[k] || k === 'ger') return false; var o = S.bld; S.bld = {ger: 2}; S.bld[k] = 1; var r = gerLow().indexOf(k) < 0; S.bld = o; return r && k.indexOf('ger') !== 0; });
    var keys = BKEYS.filter(function(k){ return BUILD[k] && special.indexOf(k) < 0; }), dead = [], log = [];
    function tryUp(k, L){ says.length = 0; giveRes(); S.upg = {};
      try{ upgrade(k); }catch(e){ dead.push({L: L, k: k, err: String(e)}); return false; }
      if(S.upg && S.upg[k]){ delete S.upg[k]; S.bld[k] = (S.bld[k] || 0) + 1; return true; }
      dead.push({L: L, k: k, n: BUILD[k].n, from: S.bld[k], msg: says.slice(-2).join(' | '),
        miss: Object.keys(SRC).filter(function(x){ return !canGet(x); })}); return false; }
    for(var L = 1; L <= MAXB; L++){
      S.bld.ger = L;
      keys.forEach(function(k){ if(k !== 'ger' && !(S.bld[k] > 0) && req(k) <= L) S.bld[k] = 1; });
      keys.forEach(function(k){ if(k === 'ger') return; var g = 0; while((S.bld[k] || 0) > 0 && S.bld[k] < L && g++ < 30){ if(!tryUp(k, L)) break; } });
      if(L < MAXB){ var ok = tryUp('ger', L); log.push(L + (ok ? ' ✔' : ' ✖')); if(!ok) break; }
    }
    return JSON.stringify({log: log, dead: dead, maxGer: S.bld.ger, special: special.map(function(k){ return BUILD[k].n; })}); })()`));
  console.log('Гол гэр:', out.log.join(' '), '→ хүрсэн Lv', out.maxGer); console.log('Алгассан тусгай барилга:', out.special.join(', ') || '-');
  if(out.dead.length){ console.log('ГАЦАА (' + out.dead.length + '):'); out.dead.slice(0, 40).forEach(d => console.log(' Lv' + d.L + ' ' + (d.n || d.k) + ' Lv' + d.from + ' → ' + (d.msg || d.err) + (d.miss ? ' [олдохгүй: ' + d.miss.join(',') + ']' : ''))); process.exit(1); }
  console.log('OK: шинэ тоглогч гацаагүй'); process.exit(0);
})();
