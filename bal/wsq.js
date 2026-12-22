/* bal/wsq.js — Цехийн захиалгат үйлдвэрлэл (2026-12-20). Бүх тоглогчид (index.html, 2026-12-20).
   Айраг, ааруул, тос, эсгий, бууз автоматаар биш, тоглогчийн захиалгаар хийгдэнэ:
   - Тоглогч хэмжээгээ сонгоод «Захиалах»: түүхий эд нэг дор хасагдана, бүтээгдэхүүн нэг нэгээрээ хугацаагаар гарна.
   - Нэг ширхэгийн хугацаа хуучнаараа (түвшин, судалгаа, ажилчдаар хурдасна). Оффлайн ч үргэлжилнэ.
   - Дараалал: Lv1–4 8 цаг, Lv5–9 10 цаг, Lv10+ 12 цаг. Ажиллаж байхад нэмж захиалж болно (дарааллын зай хүртэл).
   - «Давтах» өмнөх хэмжээг дахин захиална. Дууссаныг «Хураах» эсвэл газрын зураг дээрх бөмбөлгөөр авна.
   - Хурдасгах: Цэргийн хурдасгагч (1ц, 8ц), зоос (барилгын хурдасгалтай нэг өдрийн 120 мин), Алтаар шууд дуусгах.
   - Түвшний шагнал: Lv5 дараалал 10ц, Lv10 12ц + 15% нэмэлт гарц, Lv15 орц 25% хямд.
   Хуучин бэлэн бүтээгдэхүүн, агуулахын нөөц хэвээр. Цэргийн барилга (морь, харваа, явган) хэвээр автомат.
   Цонх: том зураг, дүрс, цөөн бичиг; дэлгэрэнгүй ⓘ дотор. Унтраах: localStorage dxx_wsqoff=1. */
(function(){
'use strict';
var W = window;
if(W.__wsq) return; W.__wsq = 1;
try{ if(localStorage.getItem('dxx_wsqoff') === '1') return; }catch(e){}
function ok(f){ try{ return f(); }catch(e){ try{ console.warn('[wsq]', e); }catch(x){} } }

var WS = ['airag', 'aaruul', 'tos', 'esgii', 'buuz'];
var Q = W.WSQ = { hrs: [[1, 8], [5, 10], [10, 12]], bonus10: 0.15, save15: 0.25, altSec: 360, spd: 0.1, capL: 250, spdItems: SPI.keys('t'), resH: 12 };

function lv(k){ return Math.max(0, +((S && S.bld && S.bld[k]) || 0) || 0); }
function isWS(k){ return WS.indexOf(k) >= 0; }
function st(k){ S.proc = S.proc || {}; return S.proc[k] || (S.proc[k] = {t: 0, ready: 0}); }
function sh(n){ n = Math.floor(n || 0); if(n >= 1e9) return (n/1e9).toFixed(n < 1e10 ? 1 : 0).replace(/\.0$/, '') + 'B'; if(n >= 1e6) return (n/1e6).toFixed(n < 1e7 ? 1 : 0).replace(/\.0$/, '') + 'M'; if(n >= 1e4) return Math.floor(n/1e3) + 'K'; if(n >= 1e3) return (n/1e3).toFixed(1).replace(/\.0$/, '') + 'K'; return String(n); }
function tm(s){ s = Math.max(0, Math.ceil(s)); var h = Math.floor(s/3600), m = Math.floor(s%3600/60), c = s%60; return h ? h + 'ц ' + m + 'м' : (m ? m + 'м ' + c + 'с' : c + 'с'); }
function ic(k, px){ var h = ''; ok(function(){ h = iconHTML(k, px); }); return h; }
function im(k, px){ var h = ''; ok(function(){ h = ico(k, px) || ''; }); return h; }
function say2(t){ ok(function(){ (window.sayAny && document.querySelector('#hbio.wsx') ? window.sayAny : say)(t); }); }   /* цехийн цонхон дээр ч харагдана */
function sfx2(t){ ok(function(){ sfx(t); }); }
function upd(){ ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ if(typeof cur !== 'undefined' && cur && String(cur).indexOf('bld:') === 0) fillM(); }); }

/* хугацаа */
function per(k){ var b = BUILD[k].proc, L = lv(k) || 1, pr = 0, wk = (W.ECO && W.ECO.wsK) || 0, e = 1;
  ok(function(){ pr = rsb('eco_proc') || 0; }); ok(function(){ if(W.wrkEff) e = W.wrkEff(k) || 1; });
  var q = S.proc && S.proc[k] && S.proc[k].q, old = q && !q.v;   /* шинэчлэлээс өмнө эхэлсэн захиалга хуучин хурдаараа дуусна */
  return b.t/(old ? (1 + 0.25*(L - 1))*(1 + wk*Math.max(0, L - 1)) : 1 + Q.spd*(L - 1))/(1 + pr)/Math.max(0.3, e); }
/* багтаамж: нэг захиалга = түвшин × 250 (хураагаагүйг оруулна); агуулахын зайнаас хэтрэхгүй */
function capN(k){ return Q.capL*Math.max(1, lv(k)); }
function used(k){ var s = st(k), q = s.q; return Math.floor(s.ready || 0) + (q ? q.n - q.d : 0); }
function whRoom(k){ var r = Infinity; ok(function(){ r = Math.floor(capRoom(BUILD[k].proc.out)) - used(k); }); return Math.max(0, r); }
function roomN(k){ var s = st(k); if(s.q && !s.q.v) return 0; return Math.max(0, Math.min(capN(k) - used(k), whRoom(k))); }
function maxH(k){ var L = lv(k), h = 8; Q.hrs.forEach(function(x){ if(L >= x[0]) h = x[1]; }); return h; }
function left(k){ var s = st(k), q = s.q; if(!q) return 0; return Math.max(0, (q.n - q.d)*per(k) - (s.t || 0)); }
function room(k){ return Math.max(0, maxH(k)*3600 - left(k)); }

/* орц: Lv15 25% хямд; бууз армийн 12ц нөөцийг үлдээнэ */
function unitIn(k){ var b = BUILD[k].proc.in, o = {}, m = lv(k) >= 15 ? 1 - Q.save15 : 1; for(var x in b) o[x] = b[x]*m; return o; }
function reserve(x){ var r = 0; ok(function(){ if(x === 'grain' && W.upkeepPerH) r = W.upkeepPerH()*Q.resH; if(x === 'meat' && W.ecoMeatH) r = W.ecoMeatH()*Q.resH; }); return r; }
function afford(k){ var u = unitIn(k), n = Infinity; for(var x in u){ var have = Math.max(0, (S.res[x] || 0) - (k === 'buuz' ? reserve(x) : 0)); n = Math.min(n, Math.floor(have/u[x])); } return n === Infinity ? 0 : Math.max(0, n); }
function costOf(k, n){ var u = unitIn(k), o = {}; for(var x in u) o[x] = Math.ceil(u[x]*n); return o; }
function maxN(k){ return Math.max(0, Math.min(afford(k), roomN(k), Math.floor(room(k)/per(k)))); }

/* захиалга, явц */
function addOrder(k, n){
  if(!st(k).q && (st(k).ready || 0) >= 1){ say2('Эхлээд бэлэн болсноо хураа'); sfx2('err'); return false; }
  n = Math.floor(n); var mx = maxN(k); if(n > mx) n = mx;
  if(n < 1){ say2(whRoom(k) < 1 ? 'Агуулах дүүрэн' : (roomN(k) < 1 || room(k) < per(k)) ? 'Цехийн багтаамж дүүрсэн' : 'Түүхий эд хүрэхгүй'); sfx2('err'); return false; }
  var c = costOf(k, n); for(var x in c) S.res[x] = Math.max(0, (S.res[x] || 0) - c[x]);
  var s = st(k); if(!s.q){ s.q = {n: 0, d: 0, b: 0, v: 2}; s.t = 0; } s.q.n += n; s.last = n;
  sfx2('tap'); return true; }
function wqTick(secs){
  WS.forEach(function(k){ var s = S.proc && S.proc[k], q = s && s.q; if(!q || !lv(k) || (S.sites && S.sites[k])) return;
    var p = per(k); s.t = (s.t || 0) + (+secs || 0);
    var u = Math.min(Math.floor(s.t/p), q.n - q.d); if(u > 0){ q.d += u; s.t -= u*p; s.ready = (s.ready || 0) + u;
      if(lv(k) >= 10){ q.b = (q.b || 0) + u*Q.bonus10; var e = Math.floor(q.b); if(e > 0){ s.ready += e; q.b -= e; } } }
    if(q.d >= q.n){ s.q = null; s.t = 0; if(secs < 20){ say2('✅ ' + BUILD[k].n + ': захиалга бэлэн'); sfx2('coin'); ok(function(){ if(cur === 'bld:' + k) fillM(); }); } } }); }
W.wqTick = wqTick;

/* автомат үйлдвэрлэлийг унтрааж, захиалгаар явуулна */
ok(function(){ var _pt = prodTick; prodTick = function(secs){
  var hid = []; ok(function(){ WS.forEach(function(k){ if(lv(k) > 0 && !(S.sites && S.sites[k])){ S.sites[k] = true; hid.push(k); } }); });
  var r; try{ r = _pt.apply(this, arguments); } finally{ hid.forEach(function(k){ delete S.sites[k]; }); }
  ok(function(){ wqTick(+secs || 0); }); return r; }; });
ok(function(){ var _pm = prodMax; prodMax = function(k){ return isWS(k) ? 1e12 : _pm.apply(this, arguments); }; });
ok(function(){ var _pw = prodWarn; prodWarn = function(k){
  if(!isWS(k)) return _pw.apply(this, arguments);
  if(!S.bld[k] || (S.sites && S.sites[k]) || !S.pos[k]) return '';
  var s = st(k); if((s.ready || 0) >= 1 || s.q) return '';
  return BUILD[k].n + ': захиалга алга. Цехээ дарж захиал'; }; });

/* товчнууд */
W.wqSel = function(k, i){ W.__wqS = W.__wqS || {}; W.__wqS[k] = i; sfx2('tap'); upd(); };
W.wqOrder = function(k){ var o = opts(k), i = (W.__wqS || {})[k]; if(i == null || !o[i] || o[i].n < 1) i = bestOpt(o); if(i < 0){ say2('Түүхий эд хүрэхгүй'); sfx2('err'); return; } if(addOrder(k, o[i].n)) upd(); };
W.wqRepeat = function(k){ var s = st(k); if(!s.last) return; if(addOrder(k, s.last)) upd(); };
W.wqCollect = function(k){ ok(function(){ collectProd(k); }); upd(); };
W.wqInfo = function(k){ W.__wqI = W.__wqI === k ? null : k; sfx2('tap'); upd(); };
W.wqSpdOpen = function(k){ W.__wqP = W.__wqP === k ? null : k; sfx2('tap'); upd(); };
W.wqCancel = function(k){ var s = st(k), q = s.q; if(!q) return; var rest = q.n - q.d, c = costOf(k, rest); for(var x in c) S.res[x] = (S.res[x] || 0) + c[x];
  s.q = null; s.t = 0; say2('Захиалга цуцлагдлаа: үлдсэн түүхий эд буцлаа'); sfx2('tap'); upd(); };
function cut(k, sec){ var s = st(k); if(!s.q) return; s.t = (s.t || 0) + Math.min(sec, left(k) + 1); wqTick(0); }
/* хурдасгагч (Цэрэг 1ц, 8ц) */
var ITS = {}; SPI.keys('t').forEach(function(x){ ITS[x] = SPI.sec(x); });
W.wqUseIt = function(k, it){ var n = (S.it && S.it[it]) || 0; if(n < 1 || !st(k).q){ say2('Хурдасгагч алга'); sfx2('err'); return; } var L = left(k), rest = Math.floor(ITS[it] - L); S.it[it] = n - 1; cut(k, ITS[it]);
  if(rest >= 60){ S.wqBk = (+S.wqBk || 0) + rest; say2('⏩ ' + tm(L) + ' хэрэглэлээ, ' + tm(rest) + ' үлдлээ'); } else say2('⏩ ' + tm(ITS[it]) + ' хурдаслаа'); upd(); };
/* хурдасгагчийн үлдэгдэл цаг (2026-12-23): 8 цагийнхаас 4 цаг хэрэглэвэл 4 цаг нь S.wqBk-д үлдэж, дараа аль ч цехэд яг хэрэгтэй хэмжээгээрээ ашиглагдана */
W.wqBank = function(){ return Math.max(0, Math.floor(+S.wqBk || 0)); };
W.wqUseBk = function(k){ var b = W.wqBank(), L = Math.ceil(left(k)); if(b < 1 || !st(k).q){ say2('Үлдэгдэл цаг алга'); sfx2('err'); return; } var u = Math.min(b, L); S.wqBk = b - u; if(S.wqBk < 60) S.wqBk = 0; cut(k, u >= L ? u + 1 : u); say2('⏩ ' + tm(u) + ' хурдаслаа' + (S.wqBk ? ', ' + tm(S.wqBk) + ' үлдлээ' : '')); upd(); };
/* зоос: барилгын зоосон хурдасгалтай нэг өдрийн хязгаар */
function dayK(){ return new Date(Date.now() + 8*36e5).toISOString().slice(0, 10); }
function spdDay(){ S.eco = S.eco || {}; var d = dayK(); if(!S.eco.sp || S.eco.sp.d !== d) S.eco.sp = {d: d, n: 0}; return S.eco.sp; }
function spdMax(){ return (W.ECO && W.ECO.spdMax) || 120; }
function incomeH(){ var v = 0; ok(function(){ var r = rate(); ['meat', 'milk', 'wool'].forEach(function(x){ v += (r[x] || 0)*60*ITEMS[x].p; }); v += (r.gold || 0)*60; }); return Math.max(1000, v); }
function spdCost(min){ return Math.round(incomeH()*((W.ECO && W.ECO.spdK) || 1/30)*min/10)*10; }
W.wqGold = function(k, min){ var d = spdDay(); min = Math.min(min, spdMax() - d.n, Math.ceil(left(k)/60)); if(min < 1){ say2('Өнөөдрийн зоосны хурдасгал дууссан'); sfx2('err'); return; }
  var c = spdCost(min); if((S.res.gold || 0) < c){ ok(function(){ noGold(); }); return; }
  S.res.gold -= c; d.n += min; cut(k, min*60); say2('⏩ ' + min + ' мин хурдаслаа'); upd(); };
/* Алтаар дуусгах */
function altCost(k){ return Math.max(1, Math.ceil(left(k)/Q.altSec)); }
W.wqAlt = function(k){ if(!st(k).q) return; var c = altCost(k); if((S.res.alt || 0) < c){ say2('Алт хүрэхгүй байна'); sfx2('err'); return; }
  S.res.alt -= c; cut(k, left(k) + 1); upd(); };

/* хэмжээний сонголт: 1ц, 4ц, 8ц, Макс */
function opts(k){ var p = per(k), rm = room(k), af = Math.min(afford(k), roomN(k)), o = [];
  [1, 4, 8].forEach(function(h){ if(h < maxH(k)) o.push({l: h + 'ц', n: Math.min(af, Math.floor(Math.min(h*3600, rm)/p))}); });
  o.push({l: 'Макс', n: Math.min(af, Math.floor(rm/p))}); return o; }
function bestOpt(o){ for(var i = o.length - 1; i >= 0; i--) if(o[i].n >= 1) return i; return -1; }

/* цонх */
function recipe(k, n, big){ var u = unitIn(k), b = BUILD[k].proc, px = big ? 30 : 22;
  return Object.keys(u).map(function(x){ var need = Math.ceil(u[x]*n), g = (S.res[x] || 0) >= need;
    return '<span class="wq-in' + (g ? '' : ' no') + '">' + ic(x, px) + '<b>' + sh(need) + '</b></span>'; }).join('<span class="wq-pl">+</span>')
    + '<span class="wq-ar">➜</span><span class="wq-in">' + ic(b.out, px + 4) + '<b>' + sh(n) + '</b></span>'; }
function infoHTML(k){ var b = BUILD[k].proc, out = ITEMS[b.out] || {p: 0}, u = unitIn(k), inV = 0, L = lv(k), s = st(k);
  for(var x in u) inV += (ITEMS[x] ? ITEMS[x].p : 0)*u[x];
  var h = '<div class="wq-info">';
  h += '<div class="wq-ir"><span>' + ic(b.out, 22) + ' 1</span><span>⏱ ' + tm(per(k)) + '</span><span>🪙 ' + out.p + '</span><span style="color:#9be07a">+' + Math.round(out.p - inV) + '</span></div>';
  h += '<div class="wq-ir"><span>' + im('ui_worker', 18) + ' ' + (function(){ var e = 1; ok(function(){ e = W.wrkEff ? W.wrkEff(k) : 1; }); return Math.round(e*100); })() + '%</span><button class="btn wq-sb" onclick="openM(\'wk\')">Хүн</button>'
    + '<span>' + ic(b.out, 18) + ' ' + sh(S.res[b.out] || 0) + '</span><button class="btn wq-sb" ' + ((S.res[b.out] || 0) < 1 ? 'disabled' : '') + ' onclick="sellItem(\'' + b.out + '\')">Зарах</button></div>';
  [[5, '⏳ 10ц'], [10, '⏳ 12ц · +15%'], [15, '−25% ' + Object.keys(b.in).map(function(x){ return ic(x, 16); }).join('')]].forEach(function(m){
    h += '<div class="wq-lv' + (L >= m[0] ? ' on' : '') + '"><b>Lv' + m[0] + '</b> ' + m[1] + (L >= m[0] ? ' ✔' : ' 🔒') + '</div>'; });
  if(s.q) h += '<div style="text-align:center;margin-top:6px"><button class="btn wq-sb" style="background:#8a4a3a;color:#fff" onclick="wqCancel(\'' + k + '\')">Цуцлах</button></div>';
  return h + '</div>'; }
function spdHTML(k){ var h = '<div class="wq-spd">', d = spdDay(), sl = spdMax() - d.n, g = S.res.gold || 0;
  Q.spdItems.forEach(function(it){ var n = (S.it && S.it[it]) || 0;
    h += '<button class="wq-sp" ' + (n < 1 ? 'disabled' : '') + ' onclick="wqUseIt(\'' + k + '\',\'' + it + '\')">' + SPI.img('t', '', 28) + '<b>' + SPI.tag(it) + '</b><span>×' + n + '</span></button>'; });
  [10, 60].forEach(function(m){ var c = spdCost(m);
    h += '<button class="wq-sp" ' + (sl < m || g < c ? 'disabled' : '') + ' onclick="wqGold(\'' + k + '\',' + m + ')"><span style="font-size:22px">🪙</span><b>' + m + 'м</b><span>' + sh(c) + '</span></button>'; });
  var a = altCost(k);
  h += '<button class="wq-sp alt" ' + ((S.res.alt || 0) < a ? 'disabled' : '') + ' onclick="wqAlt(\'' + k + '\')">' + im('ui_gem', 24) + '<b>Дуусгах</b><span>' + a + '</span></button>';
  return h + '</div>'; }
/* агуулахын дүүргэлт: орц, гарц тус бүр «байгаа / багтаамж» */
function whHTML(k){ var b = BUILD[k].proc, L = Object.keys(b.in).concat([b.out]), h = '';
  ok(function(){ h = '<div class="wq-wh"><span class="wq-wt">Агуулахад</span>' + L.map(function(x){ var n = Math.floor(S.res[x] || 0), c = capItem(x), p = c ? n/c : 0; return '<span class="wq-wi' + (p >= 1 ? ' fl' : p >= .9 ? ' hi' : '') + '">' + ic(x, 18) + ' <b>' + sh(n) + '</b>/' + sh(c) + '</span>'; }).join('') + '</div>'
    + '<div class="wq-wh"><span class="wq-wt">Цехийн багтаамж</span><span class="wq-wi"><b>' + f(used(k)) + '</b>/' + f(capN(k)) + '</span></div>'; });
  return h; }
ok(function(){ if(typeof UPEFF === 'undefined') return; WS.forEach(function(k){ UPEFF[k] = function(L){ var o = S.bld[k], p = 0; try{ S.bld[k] = L; p = per(k); } finally { S.bld[k] = o; } return 'Багтаамж ' + f(Q.capL*L) + ' · 1 ширхэг ' + (p < 10 ? p.toFixed(1) : Math.round(p)) + 'с · Үнэ ' + W.wsQual(k, L); }; }); });
function panel(k){
  var b = BUILD[k].proc, s = st(k), q = s.q, rd = Math.floor(s.ready || 0), o = opts(k), sel = (W.__wqS || {})[k];
  if(sel == null || !o[sel] || o[sel].n < 1) sel = bestOpt(o);
  var h = '<div class="card wq" id="wq-' + k + '"><button class="wq-i" onclick="wqInfo(\'' + k + '\')">ⓘ</button>';
  h += '<div class="wq-top"><div class="wq-pic">' + ic(b.out, 64) + '</div><div class="wq-rc">' + recipe(k, 1, 1) + '</div></div>';
  h += whHTML(k);
  if(rd >= 1) h += '<div class="wq-row"><button class="btn wq-big wq-go" onclick="wqCollect(\'' + k + '\')">' + ic(b.out, 26) + ' Хураах ×' + sh(rd) + '</button></div>';
  if(q){ var pc = Math.min(100, Math.round(100*(q.d + (s.t || 0)/per(k))/Math.max(1, q.n)));
    h += '<div class="wq-bar"><i id="wqb-' + k + '" style="width:' + pc + '%"></i><span id="wqt-' + k + '">' + sh(q.d) + '/' + sh(q.n) + ' · ' + tm(left(k)) + '</span></div>';
    h += '<div class="wq-row"><button class="btn wq-big" onclick="wqSpdOpen(\'' + k + '\')">⚡ Хурдасгах</button></div>';
    if(W.__wqP === k) h += spdHTML(k); }
  if(!q && rd >= 1) h += '<div class="wq-full">Хураасны дараа шинэ захиалга өгнө</div>';
  else if(sel >= 0 && room(k) >= per(k)){
    h += '<div class="wq-ch">' + o.map(function(x, i){ return '<button class="wq-c' + (i === sel ? ' on' : '') + '" ' + (x.n < 1 ? 'disabled' : '') + ' onclick="wqSel(\'' + k + '\',' + i + ')"><b>' + x.l + '</b><span>×' + sh(x.n) + '</span></button>'; }).join('') + '</div>';
    h += '<div class="wq-cost">' + recipe(k, o[sel].n, 0) + '</div>';
    h += '<div class="wq-row"><button class="btn wq-big wq-go" onclick="wqOrder(\'' + k + '\')">' + (q ? '＋ Нэмж захиалах' : 'Захиалах') + '</button>'
      + (!q && s.last && maxN(k) >= s.last ? '<button class="btn wq-big" onclick="wqRepeat(\'' + k + '\')">↻ Давтах ×' + sh(s.last) + '</button>' : '') + '</div>';
  } else if(!q) h += '<div class="wq-row" style="opacity:.8">' + Object.keys(unitIn(k)).map(function(x){ return ic(x, 26); }).join(' ') + ' ✖</div>';
  else h += '<div class="wq-full">' + (whRoom(k) < 1 ? 'Агуулах дүүрэн' : roomN(k) < 1 ? 'Цехийн багтаамж дүүрсэн' : '⏳ ' + maxH(k) + 'ц ✔') + '</div>';
  if(W.__wqI === k) h += infoHTML(k);
  return h + '</div>'; }
W.wqPanel = panel;
W.WSQI = {per: per, maxH: maxH, costOf: costOf, afford: afford, left: left, WS: WS, st: st, opts: opts, best: bestOpt, maxN: maxN, whRoom: whRoom, roomN: roomN, add: addOrder, used: used, capN: capN, alt: altCost, spdCost: spdCost, spdLeft: function(){ return spdMax() - spdDay().n; }, spdItems: Q.spdItems};
/* Чанар (2026-12-23): цехийн түвшин бүр бүтээгдэхүүнийхээ үнийг +3% өсгөнө (дээд тал нь Lv 25). ITEMS[x].p-г уншдаг бүх газарт (агуулах, караван, захиалга, солилцоо) үйлчилнэ */
Q.qual = 0.03;
function qmul(L){ return 1 + Q.qual*(Math.max(1, Math.min(25, L || 1)) - 1); }
W.wsQual = function(k, L){ var o = BUILD[k].proc.out; return Math.round((BASEP[o] || 0)*qmul(L == null ? lv(k) : L)*10)/10; };
var BASEP = {};
ok(function(){ WS.forEach(function(k){ var o = BUILD[k].proc.out; BASEP[o] = ITEMS[o].p; Object.defineProperty(ITEMS[o], 'p', {configurable: true, enumerable: true, get: function(){ var v = BASEP[o]; ok(function(){ v = W.wsQual(k); }); return v; }, set: function(v){ BASEP[o] = v; }}); }); });
ok(function(){ var _pp = prodPanel; prodPanel = function(k){ if(isWS(k) && lv(k) > 0){ var h = ''; ok(function(){ h = panel(k); }); if(h) return h; } return _pp.apply(this, arguments); }; });

/* явцын мөрийг секунд бүр шинэчилнэ */
setInterval(function(){ ok(function(){ WS.forEach(function(k){ var t = document.getElementById('wqt-' + k); if(!t) return; var s = st(k), q = s.q;
  if(!q){ if(cur === 'bld:' + k) fillM(); return; }
  var pc = Math.min(100, Math.round(100*(q.d + (s.t || 0)/per(k))/Math.max(1, q.n))), bar = document.getElementById('wqb-' + k);
  if(bar) bar.style.width = pc + '%'; t.textContent = sh(q.d) + '/' + sh(q.n) + ' · ' + tm(left(k)); }); }); }, 1000);

ok(function(){ var css = document.createElement('style'); css.textContent =
  '.wq{position:relative;padding:12px 10px}'
  + '.wq-i{position:absolute;right:8px;top:6px;width:32px;height:32px;border-radius:50%;border:2px solid #c9972b;background:#2c1d0f;color:#ffd770;font-size:18px;line-height:26px;padding:0}'
  + '.wq-top{display:flex;align-items:center;gap:10px;margin-right:34px}.wq-pic{flex:none;width:78px;height:78px;border-radius:14px;background:radial-gradient(#6b4a24,#2c1d0f);border:2px solid #c9972b;display:flex;align-items:center;justify-content:center}.wq-pic img{max-height:64px}'
  + '.wq-rc{display:flex;align-items:center;flex-wrap:wrap;gap:4px;font-size:18px}'
  + '.wq-in{display:inline-flex;align-items:center;gap:2px}.wq-in b{color:#ffe9b0}.wq-in.no b{color:#ff9a8a}.wq-pl{color:#c9b58a;margin:0 2px}.wq-ar{color:#ffd770;margin:0 4px;font-size:20px}'
  + '.wq-wh{display:flex;flex-wrap:wrap;align-items:center;justify-content:center;gap:4px 12px;margin-top:8px;font-size:14px}.wq-wt{font-weight:800;opacity:.75}.wq-wi{display:inline-flex;align-items:center;gap:3px}.wq-wi.hi b{color:#c98a00}.wq-wi.fl b{color:#d0301e}'
  + '.wq-row{display:flex;gap:8px;margin-top:10px}.wq-big{flex:1;font-size:17px;padding:12px 8px;border-radius:12px}.wq-go{background:linear-gradient(#ffd770,#c9972b);box-shadow:0 2px 0 #6b4a1f}'
  + '.wq-bar{position:relative;height:30px;margin-top:12px;background:#1a0f06;border:2px solid #6b4a1e;border-radius:15px;overflow:hidden}.wq-bar i{position:absolute;left:0;top:0;bottom:0;background:linear-gradient(#ffd770,#d9a431);transition:width 1s linear}'
  + '.wq-bar span{position:relative;display:block;text-align:center;line-height:26px;font-weight:bold;color:#fff;text-shadow:0 1px 2px #000;font-size:15px}'
  + '.wq-ch{display:flex;gap:6px;margin-top:12px}.wq-c{flex:1;background:#2c1d0f;border:2px solid #6b4a1f;border-radius:12px;padding:6px 2px;color:#ffe9b0}.wq-c b{display:block;font-size:17px}.wq-c span{font-size:12px;color:#c9b58a}.wq-c.on{border-color:#ffd770;background:#4a3214;box-shadow:0 0 0 2px rgba(255,215,112,.35)}.wq-c:disabled{opacity:.4}'
  + '.wq-cost{display:flex;justify-content:center;align-items:center;flex-wrap:wrap;gap:3px;margin-top:8px;font-size:15px}'
  + '.wq-full{text-align:center;margin-top:10px;color:#8fe39a;font-weight:bold}'
  + '.wq-spd{display:flex;gap:5px;margin-top:8px;flex-wrap:wrap}.wq-sp{flex:1;min-width:56px;background:#2c1d0f;border:2px solid #2a8f86;border-radius:12px;padding:5px 2px;color:#ffe9b0;display:flex;flex-direction:column;align-items:center}.wq-sp b{font-size:14px}.wq-sp span{font-size:12px;color:#c9b58a}.wq-sp.alt{border-color:#b77be0}.wq-sp:disabled{opacity:.4}'
  + '.wq-info{margin-top:12px;border-top:1px dashed #6b4a24;padding-top:8px}.wq-ir{display:flex;align-items:center;justify-content:space-around;gap:6px;margin:4px 0;font-size:15px}.wq-sb{padding:5px 10px;font-size:13px}'
  + '.wq-lv{font-size:14px;color:#c9b890;margin:3px 4px}.wq-lv.on{color:#8fe39a}';
  document.head.appendChild(css); });
})();
