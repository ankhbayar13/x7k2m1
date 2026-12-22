/* tests/quest-walk.js — Шинэ даалгаврын системийн тест (live-д оруулахын өмнө заавал ажиллуулна).
   Шинэ хадгалалтаас ГОЛ ДААЛГАВРЫГ дарааллаар нь дагана. Алхам бүрт:
   - даалгавар тухайн үед хийгдэх боломжтой эсэх (барилга нээгдсэн, урьдчилсан нөхцөл бий) шалгана,
   - «Очих» алдаагүй ажиллахыг шалгана,
   - барилга/гол гэрийг тоглоомын жинхэнэ upgrade()-ээр ахиулж, бусдыг төлөвөөр биелүүлээд шагналыг авна.
   Гацвал «ГАЦАА» гэж хэвлээд exit 1. Ажиллуулах: cd tests && node quest-walk.js */
const {JSDOM, ResourceLoader, VirtualConsole} = require('jsdom'); const fs = require('fs'), path = require('path');
const ROOT = path.resolve((process.argv[2] && process.argv[2] !== 'full' && process.argv[2]) || path.join(__dirname, '..')), ORIGIN = 'https://talnutgiinhaan.com/';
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
  if(!g('!!window.__qst')){ console.log('qst.js ачаалагдаагүй'); process.exit(1); }
  const FULL = process.argv.includes('full');
  const out = JSON.parse(g(`(function(){ var FULL = ${FULL ? 1 : 0};
    var says = []; say = function(t){ says.push(String(t)); };
    refresh = function(){}; save = function(){}; try{ updateHUD = function(){}; }catch(e){} try{ sfx = function(){}; }catch(e){}
    var SRC = {gold: null, wood: null, meat: 'hashaa', milk: 'hashaa', wool: 'hashaa', grain: 'tarialan', stone: 'quarry', esgii: 'esgii', airag: 'airag', aaruul: 'aaruul', tos: 'tos', buuz: 'buuz'};
    function canGet(x){ if(x === 'stone' && (S.bld.modcex || 0) >= 6) return true; var b = SRC[x]; return !b || (S.bld[b] || 0) >= 1; }
    function giveRes(){ Object.keys(SRC).forEach(function(x){ S.res[x] = canGet(x) ? 1e12 : 0; }); }
    function req(k){ return (typeof BREQ !== 'undefined' && BREQ[k]) || 1; }
    S.bld = {ger: 1}; S.sites = {}; S.upg = {}; S.heroes = {}; S.won = 0; S.met = 0; S.st = {}; S.qc = {}; S.rs = {cur: null, done: {}}; S.gear2 = {mig: 1}; S.q3 = null; S.animals = {honi: 3};
    ['t_cav','t_arc','t_spr'].forEach(function(k){ S.res[k] = 0; });
    if(FULL){ S.qc.heal = 1; S.zones = S.zones || {}; for(var zc = 0; zc < ZC; zc++) for(var zr = 0; zr < ZR; zr++) S.zones[zk(zc, zr)] = 1; }
    q3Mig();
    function up(k){ says.length = 0; giveRes(); S.upg = {}; try{ upgrade(k); }catch(e){ return 'err ' + e; } if(S.upg && S.upg[k]){ delete S.upg[k]; S.bld[k] = (S.bld[k] || 0) + 1; return ''; } return says.slice(-1)[0] || 'ахисангүй'; }
    var log = [], dead = [], n = 0, last = '';
    while(n++ < 200){
      var c = q3Info(); if(!c) break; var M = q3Main().find(function(x){ return x.id === c.id; });
      if(c.id === last){ dead.push(c.t + ': шагнал авч чадсангүй'); break; } last = c.id;
      try{ says.length = 0; q3Go(); }catch(e){ dead.push(c.t + ': Очих алдаа ' + e); break; }
      var why = '';
      if(M.ty === 'b'){ var k = M.k;
        if(!(S.bld[k] > 0)){ if(req(k) > S.bld.ger){ why = 'Гол гэр ' + req(k) + ' хэрэгтэй, одоо ' + S.bld.ger; } else S.bld[k] = 1; }
        while(!why && S.bld[k] < M.g){ why = up(k); } }
      else if(M.ty === 'g'){ if(S.bld.ger !== M.g - 1) why = 'Гол гэр ' + S.bld.ger + ' (хүлээсэн ' + (M.g - 1) + ')';
        else { gerLow().forEach(function(k){ var t = 0; while(!why && S.bld[k] < S.bld.ger && t++ < 30) why = up(k); }); if(!why) why = up('ger'); } }
      else { var P = {sch1: 'school', heal1: 'healer', trp100: 'hureo', trp300: 'hureo', tup1: 'hureo', honi5: 'hashaa', hero1: 'hureo', tat1: 'hureo', trp20: 'hureo', ord1: 'orders', gear1: 'smith', ta1: 'hureo', herem1: 'hureo'};
        if(P[c.id] && !(S.bld[P[c.id]] > 0)) why = P[c.id] + ' баригдаагүй';
        if(c.id === 'tat1' && !Object.keys(S.heroes).length) why = 'баатаргүй';
        if(c.id === 'wsq1' && !['airag','aaruul','tos','esgii','buuz'].some(function(x){ return S.bld[x] > 0; })) why = 'цех алга';
        if(!why){ var A = {met: function(){ S.met = 1; }, honi5: function(){ S.animals.honi = 5; }, hero1: function(){ S.heroes = FULL ? {chinggis: 1, khasar: 1, jelme: 1} : {chinggis: 1}; }, tat1: function(){ S.won = 1; },
          sell1: function(){ S.st.sell = 1; }, ord1: function(){ S.st.ord = 1; }, trp20: function(){ S.res.t_spr = 20; }, gear1: function(){ S.gear2.cav = {helm: 1}; },
          wsq1: function(){ S.qc.wsq = 1; }, res1: function(){ S.rs.done.e1 = 1; }, nd1: function(){ S.st.nd = 1; },
          clan1: function(){ S.clan = 0; }, trp100: function(){ S.res.t_spr = 100; }, trp300: function(){ S.res.t_spr = 300; }, tup1: function(){ S.tt = {t_spr: [299,1,0,0,0,0,0,0,0,0]}; },
          sch1: function(){ S.hsc = {sl: [{id: Object.keys(S.heroes)[0], t: Date.now()}, null, null]}; }, heal1: function(){ S.qc.heal = 1; }, hlv5: function(){ S.hl = {}; S.hl[Object.keys(S.heroes)[0]] = 5; }, hlv10: function(){ S.hl[Object.keys(S.heroes)[0]] = 10; }, ta1: function(){ S.ta = S.ta || {}; S.ta.w = 1; }, wm1: function(){ S.qc.wms = 1; }, herem1: function(){ S.hrm = {lv: 1, hp: 1}; }}; if(A[c.id]) A[c.id](); else why = 'тест мэдэхгүй даалгавар'; } }
      if(why){ dead.push((c.n + 1) + '. ' + c.t + ' → ' + why); break; }
      q3Claim(); log.push(c.id);
    }
    var skip = q3Main().filter(function(x){ return !S.q3.mc[x.id]; }).map(function(x){ return x.id; });
    return JSON.stringify({log: log, dead: dead, ger: S.bld.ger, chap: S.chap, need: CHAP.length, all: q3Main().length, skip: skip}); })()`));
  console.log('Гол даалгавар:', out.log.length + '/' + out.all, '· Гол гэр Lv' + out.ger, '· Шинэ нутгийн нөхцөл (бүлэг):', out.chap + '/' + out.need);
  if(out.skip.length) console.log('Боломжгүй тул алгассан (гацаа биш):', out.skip.join(', '));
  if(out.dead.length || out.ger !== 25 || out.skip.some(id => !/^(ta1|wm1|herem1|heal1)$/.test(id)) || (FULL && out.skip.length)){ console.log('ГАЦАА:', out.dead.join(' | ') || 'дуусаагүй'); process.exit(1); }
  console.log('OK: гол даалгавар гацаагүй'); process.exit(0);
})();
