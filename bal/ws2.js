/* Цех бүрийн 2 дахь бүтээгдэхүүн (2026-12-23): цех Lv 10-аас. Энгийн бараа: зарна, караван, захиалгад өгнө. Хүч, хурдасгуур зэрэг давуу тал өгөхгүй.
   Нэг цех нэг удаад нэг жор: S.proc[k].m (0 = үндсэн, 1 = шинэ). BUILD[k].proc нь сонгосон жорыг буцаадаг тул wsq.js, хураах, бөмбөлөг, агуулах бүгд өөрөө дагана.
   Ашиг/секунд нь үндсэн бараанаас бараг ижил (0.26–0.40), тиймээс зоосны орлогыг огцом өсгөхгүй. bal/wsq.js-ийн дараа ачаална. */
(function(){
  /* цонхон дотроос дарсан үйлдлийн хариу: жирийн say() цонх нээлттэй үед дуугардаггүй тул sayAny */
  var say = function(t){ return (window.sayAny || window.say)(t); };
  if(!window.WSQI || typeof BUILD === 'undefined' || window.WS2) return;
  /* Гинж: сүү → айраг → шимийн архи; сүү + айраг (хөрөнгө) → ээзгий; тариа → гурил; тос + гурил → боорцог; ноос → эсгий; эсгий + ноос (утас) → ширдэг */
  var LV = 10, D = {
    airag:  {id: 'arkhi',    n: 'Шимийн архи', e: '🍶', p: 80,  t: 115, in: {airag: 5}},
    aaruul: {id: 'eezgii',   n: 'Ээзгий',      e: '🥣', p: 33,  t: 36,  in: {milk: 10, airag: 1}},
    tos:    {id: 'boortsog', n: 'Боорцог',     e: '🥐', p: 66,  t: 60,  in: {tos: 1, guril: 2}},
    esgii:  {id: 'shirdeg',  n: 'Ширдэг',      e: '🧣', p: 190, t: 160, in: {esgii: 5, wool: 4}},
    buuz:   {id: 'guril',    n: 'Гурил',       e: '🍚', p: 13,  t: 18,  in: {grain: 4}}};
  var K = Object.keys(D), ID = K.map(function(k){ return D[k].id; });
  window.WS2 = {D: D, LV: LV}; window.WS2K = ID;
  var lv = function(k){ try{ return (S && S.bld && S.bld[k]) || 0; }catch(e){ return 0; } };
  var mode = function(k){ try{ return S && S.proc && S.proc[k] && S.proc[k].m && lv(k) >= LV ? 1 : 0; }catch(e){ return 0; } };
  K.forEach(function(k){ var d = D[k], base = BUILD[k].proc, alt = {in: d.in, out: d.id, t: d.t};
    ITEMS[d.id] = {n: d.n, e: d.e}; Object.defineProperty(ITEMS[d.id], 'p', {configurable: true, enumerable: true, get: function(){ var L = Math.max(1, Math.min(25, lv(k) || 1)); return Math.round(d.p * (1 + ((window.WSQ && WSQ.qual) || 0.03) * (L - 1)) * 10) / 10; }, set: function(v){ d.p = v; }});
    if(typeof RESN !== 'undefined') RESN[d.id] = d.n.toLowerCase(); CAPG.push(d.id); if(AGHK.indexOf(d.id) < 0) AGHK.push(d.id);
    WS2.D[k].base = base; Object.defineProperty(BUILD[k], 'proc', {configurable: true, enumerable: true, get: function(){ return mode(k) ? alt : base; }, set: function(v){ base = v; WS2.D[k].base = v; }}); });
  /* эзний AI зураг: hf/it/<id>.webp (200×200). Шинэ бараа нэмбэл ART-д нэмнэ */
  var ART = ['airag', 'aaruul', 'tos', 'esgii', 'buuz', 'arkhi', 'eezgii', 'boortsog', 'shirdeg', 'guril'];
  ART.forEach(function(x){ var k = 'it_' + x, u = 'hf/it/' + x + '.webp?v=1', im = new Image(); im.src = u; SPRDATA[k] = [u, 200, 200]; if(typeof SPR !== 'undefined') SPR[k] = {img: im, iw: 200, ih: 200}; if(ITEMS[x]) ITEMS[x].ic = k; });
  /* үнийг (чанар) өөр жор сонгосон үед ч үндсэн бараагаар бодно */
  var _q = wsQual; window.wsQual = function(k, L){ var d = D[k]; if(!d) return _q.apply(this, arguments); var o = S && S.proc && S.proc[k], m = o && o.m; if(m) o.m = 0; try{ return _q.apply(this, arguments); }finally{ if(m) o.m = m; } };
  window.wsMode = mode;
  /* жор солих: ажиллаж байхад болон хураагаагүй бараатай үед болохгүй */
  window.wsPick = function(k, m){ var s = WSQI.st(k); m = m ? 1 : 0; if(mode(k) === m) return; if(m && lv(k) < LV){ say(D[k].n + ': цех Lv ' + LV + ' болоход нээгдэнэ'); try{ sfx('err'); }catch(e){} return; } if(s.q){ say('Одоогийн захиалга дуусаад солино'); try{ sfx('err'); }catch(e){} return; } if((s.ready || 0) >= 1){ say('Эхлээд бэлэн болсноо хураа'); try{ sfx('err'); }catch(e){} return; }
    s.m = m; s.t = 0; s.ready = 0; s.last = 0; try{ sfx('tap'); }catch(e){} try{ save(); }catch(e){} if(typeof cur !== 'undefined' && cur) fillM(); };
  /* захиалгын байр: Lv 10 цехтэй бол шинэ бараа ч асууна. Үнэтэй барааны тоог үнэд нь тааруулж цөөлнө (шагнал нь бусадтайгаа ижил хэмжээнд) */
  if(typeof orderPool === 'function'){ var _op = orderPool; orderPool = function(){ var p = _op.apply(this, arguments); K.forEach(function(k){ if(lv(k) >= LV) p.push(D[k].id); }); return p; }; }
  if(typeof genOrder === 'function'){ var _go = genOrder; genOrder = function(){ var o = _go.apply(this, arguments); try{ var ch = 0; ID.forEach(function(x){ if(o.need[x]){ o.need[x] = Math.max(1, Math.round(o.need[x] * Math.min(1, 24 / D[K[ID.indexOf(x)]].p))); ch = 1; } }); if(ch){ var v = 0; for(var q in o.need) v += o.need[q] * ITEMS[q].p; if(o.val != null) o.val = v; else o.gold = Math.round(v * 1.5 + 10); } }catch(e){} return o; }; }
})();
