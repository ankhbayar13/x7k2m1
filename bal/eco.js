/* bal/eco.js — Материал, зоосны тэнцвэр (2026-12-20)
   Судалгаа: «Материалын урсгал ба шийдэл» (Claude Doc 1ciFAFdvJQwf8qjXvWZm2K). Засвар 1–9, зоосны зарцуулалт З1–З5.
   Хуучин нөөц, барилга, цэргийг огт хасахгүй: зөвхөн цаашдын урсгалд үйлчилнэ.
   Бүх тоглогчид (2026-12-20). Унтраах: localStorage dxx_ecooff=1, бүрэн буцаах: энэ commit-ийг revert.
   1  Тэжээл: цэрэг цагт 0.5·шат мах иднэ (эхлээд ааруул, дараа нь мах, дутвал тариа), оффлайн ч. Тарианы тэжээл оффлайн ч.
   2  Цех (айраг, ааруул, тос, эсгий, бууз): хүчин чадал 1+0.15(L−1), тавиур 12 цагийн бүтээгдэхүүн, оффлайн ажиллана.
      Айраг+бууз → Найр, ааруул → тэжээл, тос → эм, эсгий → гэр.
   3  Гэр ахиулахад эсгий (2026-12-21-ээс гол гэр Lv6-аас 20·(L−5)², жижиг гэр 5·L² гол гэр ≥6 үед). Жижиг гэр гол гэрийг ахиулахад саад болохгүй. Цэрэг ахиулахад ноос 1·шат/цэрэг.
   4  Тариалан оффлайн ч ургаж хураана (онлайны 50%, өвлийг тооцож ×0.75). Талбайн ургац түвшин бүрт +25%.
   5  Модны цех бүр (5+5·L)/мин мод олборлоно (оффлайн 12 цаг хүртэл). Онлайн модчин хэвээр.
   6  Карьер (6+6·L)/мин, Lv12-оос 2 дахь уурхайн ам нээгдэж ×2.
   7  Зарах: өдөрт 12 цагийн сүргийн үйлдвэрлэлтэй тэнцэх зоос бүтэн үнээр, түүнээс дээш 50%. Караван хэвээр.
      «Бүгдийг зарах» тариа, мод, эсгий, ааруул, тос болон 12 цагийн тэжээлийн махыг үлдээнэ.
   8  Солилцоо: өдөрт 15,000 + 6,000·(зах−1), чулуу нэмэгдсэн.
   9  Алтны жижиг багц: 15 минутын үйлдвэрлэл (дор хаяж хуучин 200).
   З1 Захаас зоосоор мод, чулуу, тариа авна (зарах үнийн 4×), өдөрт 20,000 + 5,000·(зах−1).
   З2 Барилга, судалгааг зоосоор хурдасгана: өдөрт 120 мин, 1 мин = цагийн орлогын 1/30.
   З3 Цэргийн цалин: 4-р шатнаас дээш цэрэг цагт 1·шат зоос (оффлайн ч).
   З4 Барилгын зоосны үнэ судалгаа, бонусын өсөлтийг дагана (×1 … ×1.6).
   З5 Найр: зоос + айраг + бууз → 1 Ид шидийн чулуу + туршлага, өдөрт 5, үнэ ×1.2 өснө. */
(function(){
'use strict';
var W = window;
if(W.ECO) return;
function lsG(k){ try{ return localStorage.getItem(k); }catch(e){ return null; } }
if(lsG('dxx_ecooff') === '1') return;
function ok(f){ try{ return f(); }catch(e){ try{ console.warn('[eco]', e); }catch(x){} } }

var E = W.ECO = { v: 1,
  offK: 12*3600,
  meatUp: 0.5, aaruulMeat: 10,
  wsK: 0.15, wsHrs: 12,
  esgGer: 20, esgFrom: 3, esgSmall: 5, woolUp: 1,
  farmOff: 0.5, farmWin: 0.75,
  woodA: 5, woodB: 5,
  stA: 6, stB: 6, st2: 12,
  sellHrs: 12, sellLow: 0.5, sellMin: 20000,
  brA: 15000, brB: 6000,
  dealMin: 15,
  buyK: 4, buyA: 20000, buyB: 5000,
  spdMax: 120, spdK: 1/30,
  wage: 1, wageFrom: 3,
  bonMax: 1.6,
  feastMax: 5, feastG: 0.25, feastGrow: 1.2, feastAir: 10, feastBuuz: 5, feastXP: 30,
  tosMd: 2
};

/* ---------- туслах ---------- */
function lv(k){ return Math.max(0, +((S && S.bld && S.bld[k]) || 0) || 0); }
function dayK(){ return new Date(Date.now() + 8*36e5).toISOString().slice(0, 10); }
function eco(){ S.eco = S.eco || {}; return S.eco; }
function dayO(k){ var o = eco(), d = dayK(); if(!o[k] || o[k].d !== d) o[k] = {d: d, n: 0}; return o[k]; }
function capOf(){ var c = 1e12; ok(function(){ c = cap(); }); return c; }
function room(k){ return Math.max(0, capOf() - (S.res[k] || 0)); }
function addCap(k, v){ v = Math.max(0, Math.min(v, room(k))); S.res[k] = (S.res[k] || 0) + v; return v; }
function fm(n){ try{ return f(n); }catch(e){ return String(Math.floor(n)); } }
function sayQ(t){ ok(function(){ say(t); }); }
function upd(){ ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ fillM(); }); }
function ic(k, px){ var h = ''; ok(function(){ h = iconHTML(k, px || 22); }); return h || ({stone: '🪨', gold: '🪙', esgii: '🧶'}[k] || ''); }

/* ---------- хурд ---------- */
var WCX = ['modcex', 'modcex2', 'modcex3', 'modcex4', 'modcex5'];
function woodRate(){ var r = 0; if(W.idleF && W.idleF() === 0) return 0; WCX.forEach(function(k){ var L = lv(k); if(L > 0 && !(S.sites && S.sites[k])) r += E.woodA + E.woodB*L; }); return r; }
function farmRateOff(){ if(lv('tarialan') < 1) return 0; var n = 0, fb = 0; ok(function(){ n = farmTot(); }); ok(function(){ fb = rsb('eco_farm') || 0; }); return 10*n*E.farmOff*E.farmWin*(1 + fb); }
function upkeepH(){ var g = 0; ok(function(){ g = W.upkeepPerH ? W.upkeepPerH() : 0; }); return g || 0; }
function meatH(){ var b = (W.BAL && W.BAL.upkeep) || 0.5; return upkeepH()*E.meatUp/b; }
function wageH(){ var g = 0; ok(function(){ TR.forEach(function(T){ var a = ttArr(T.k); for(var i = E.wageFrom; i < 10; i++) g += (a[i] || 0)*E.wage*(i + 1); }); }); return g; }
W.ecoWoodRate = woodRate; W.ecoMeatH = meatH; W.ecoWageH = wageH;

/* ---------- 1. тэжээл, З3. цалин, 4. тариа, 5. мод (минут бүр биш, tick бүрт) ---------- */
function eatMeat(need){
  if(need <= 0) return;
  var a = S.res.aaruul || 0, ua = Math.min(a, need/E.aaruulMeat); if(ua > 0){ S.res.aaruul = a - ua; need -= ua*E.aaruulMeat; }
  var m = S.res.meat || 0; if(m >= need){ S.res.meat = m - need; eco().mhW = 0; return; }
  need -= m; S.res.meat = 0;
  S.res.grain = Math.max(0, (S.res.grain || 0) - need);
  if(!eco().mhW){ eco().mhW = 1; sayQ('🍖 Мах дууслаа: цэрэг тариа идэж байна'); }
}
function payWage(g){
  if(g <= 0) return; var have = S.res.gold || 0;
  if(have >= g){ S.res.gold = have - g; eco().wgW = 0; return; }
  S.res.gold = 0; if(!eco().wgW){ eco().wgW = 1; sayQ('🪙 Цэргийн цалин хүрэлцэхгүй байна'); }
}
function ecoTick(secs){
  if(!S || !S.res || !(secs > 0)) return;
  var off = secs > 30; ok(function(){ secs = Math.min(secs, Math.max(E.offK, rkOffS())); }); var mins = secs/60, hrs = secs/3600, kM = 1, kW = 1; ok(function(){ kM = awayK(secs, AWAY_M); kW = awayK(secs, AWAY_W); });   /* байхгүй үе: AWAY_M/AWAY_W (index.html) */
  var w = woodRate()*mins*kW; if(w > 0) addCap('wood', w);
  if(off){ var gr = farmRateOff()*mins; if(gr > 0) addCap('grain', gr);
    var ug = upkeepH()*hrs; if(ug > 0) S.res.grain = Math.max(0, (S.res.grain || 0) - ug); }
  eatMeat(meatH()*hrs*kM);
  payWage(wageH()*hrs*kM);
}
ok(function(){ var _t = tick; tick = function(secs){ var r = _t.apply(this, arguments); ok(function(){ ecoTick(+secs || 0); }); return r; }; });

/* ---------- 4б. тариалангийн ургац түвшинтэй өснө: талбай бүр ×(1+0.25(L−1)) (2026-12-20) ---------- */
E.farmK = 0.25;
ok(function(){ farmTot = function(){ var n = farmPlots()*(1 + E.farmK*Math.max(0, lv('tarialan') - 1));
  MG.tarialan.forEach(function(k){ if(S.bld[k] > 0 && S.pos[k] && !(S.sites && S.sites[k])) n += farmPlK(k)*(1 + E.farmK*Math.max(0, lv(k) - 1)); }); return n; }; });

/* ---------- 6. чулуу ---------- */
function stRate(L){ return L > 0 ? (E.stA + E.stB*L)*(L >= E.st2 ? 2 : 1) : 0; }
ok(function(){ W.stoneRate = function(){ var L = lv('modcex'); return L >= 6 ? stRate(L) : 0; }; W.stRateAt = stRate; });
ok(function(){ if(typeof UPEFF !== 'undefined') UPEFF.horgo = function(L){ var c = 0, h = S.bld.horgo; try{ S.bld.horgo = L; c = cap(); } finally { S.bld.horgo = h; } return 'Багтаамж ' + f(c) + ' (цехийн бүтээгдэхүүн ' + f(Math.round(c/10)) + ')'; }; if(typeof UPEFF !== 'undefined') UPEFF.quarry = function(L){ return 'Чулуу +' + stRate(L) + '/мин' + (L >= E.st2 ? ' (2 уурхай)' : ''); }; });

/* ---------- 2. цех ---------- */
var WSK = {airag: 1, aaruul: 1, tos: 1, esgii: 1, buuz: 1};
function wsMul(k){ return WSK[k] ? 1 + E.wsK*Math.max(0, lv(k) - 1) : 1; }
function wsPer(k){ var b = BUILD[k].proc, L = lv(k) || 1, pr = 0; ok(function(){ pr = rsb('eco_proc') || 0; }); return b.t/(1 + 0.25*(L - 1))/(1 + pr)/wsMul(k); }
ok(function(){ var _pm = prodMax; prodMax = function(k){ var o = _pm.apply(this, arguments); if(!WSK[k]) return o; return Math.max(o, Math.ceil(E.wsHrs*3600/wsPer(k))); }; });
function wsBusy(){ var b = false; Object.keys(WSK).forEach(function(k){ var st = S.proc && S.proc[k]; if(!st || !lv(k) || (S.sites && S.sites[k])) return; ok(function(){ if(st.t >= wsPer(k) && st.ready < prodMax(k) && canPay(BUILD[k].proc.in)) b = true; }); }); return b; }
ok(function(){ var _pt = prodTick; prodTick = function(secs){
  ok(function(){ Object.keys(WSK).forEach(function(k){ if(!lv(k) || (S.sites && S.sites[k])) return; var st = S.proc[k] || (S.proc[k] = {t: 0, ready: 0}); st.t += (+secs || 0)*(wsMul(k) - 1); }); });
  // бууз армийн 12 цагийн тарианы нөөцөд хүрэхгүй үед тариа идэхгүй (арми өлсөхөөс хамгаална)
  var bz = lv('buuz') > 0 && !(S.sites && S.sites.buuz) && (S.res.grain || 0) < upkeepH()*12; if(bz) S.sites.buuz = true;
  try{ var r = _pt.apply(this, arguments);
    if(secs > 30) ok(function(){ for(var i = 0; i < 12 && wsBusy(); i++) _pt.call(this, 0); });
  } finally{ if(bz) delete S.sites.buuz; }
  return r; }; });

/* ---------- 3. эсгий гэрт, ноос цэрэгт ---------- */
var GERS = {ger: 1, ger2: 1, ger3: 1, ger4: 1, ger5: 1};
/* 2026-12-21: эсгий зөвхөн гол гэр Lv6-аас (Эсгийн талбай Lv5-д нээгдэнэ): гол гэр 20·(L−5)², жижиг гэр 5·L² (гол гэр ≥6 үед) */
E.esgFrom = 6;
W.ecoNeed = function(k){ var L = lv(k), G = lv('ger'); if(!GERS[k] || G < E.esgFrom) return {};
  if(k === 'ger') return {esgii: E.esgGer*(L - E.esgFrom + 1)*(L - E.esgFrom + 1)};
  return L >= 1 ? {esgii: E.esgSmall*L*L} : {}; };
function esgHint(){ var b = (typeof BREQ !== 'undefined' && BREQ.esgii) || 5; return lv('esgii') > 0 ? 'Эсгийн талбайд ноосоор хийнэ' : 'Эсгийн талбай барьж ноосоор хийнэ (Гол гэр Lv' + b + '-д нээгдэнэ)'; }
/* жижиг гэр гол гэрийг ахиулахад саад болохгүй (гэрт зай дутвал зөвлөгөө гарна) */
var GKS = {ger2: 1, ger3: 1, ger4: 1, ger5: 1};
ok(function(){ var _gl = gerLow; gerLow = function(){ return _gl.apply(this, arguments).filter(function(x){ return !GKS[x]; }); }; });
ok(function(){ var _up = upgrade; upgrade = function(k){
  var e = (W.ecoNeed(k) || {}).esgii || 0, had = !!(S.upg && S.upg[k]);
  if(e && !had && (S.res.esgii || 0) < e){ sayQ('Эсгий ' + fm(e) + ' хэрэгтэй (одоо ' + fm(S.res.esgii || 0) + '). ' + esgHint()); ok(function(){ sfx('err'); }); return; }
  var r = _up.apply(this, arguments);
  if(e && !had && S.upg && S.upg[k]){ S.res.esgii = (S.res.esgii || 0) - e; ok(function(){ refresh(); }); }
  return r; }; });
ok(function(){ if(typeof campGo !== 'function') return; var _cg = campGo; campGo = function(k){
  var n = 0, t = 0; ok(function(){ n = CPSEL.n | 0; t = CPSEL.tier | 0; });
  var need = n*E.woolUp*(t + 1), had = !!S.uj;
  if(need > 0 && !had && (S.res.wool || 0) < need){ sayQ('Ноос ' + fm(need) + ' хэрэгтэй (цэргийн хуяг)'); return; }
  var r = _cg.apply(this, arguments);
  if(need > 0 && !had && S.uj){ S.res.wool = (S.res.wool || 0) - need; sayQ('Хуягт ' + fm(need) + ' ноос зарцууллаа'); }
  return r; }; });

/* ---------- 7. зарах ---------- */
var SELLC = 0, _sm = sellMult;
function sellVal0(){ var v = 0; ok(function(){ var r = rate(), m = _sm(); ['meat', 'milk', 'wool'].forEach(function(k){ v += (r[k] || 0)*60*ITEMS[k].p*m; }); }); return v; }
function quota(){ return Math.max(E.sellMin, Math.round(sellVal0()*E.sellHrs)); }
function soldO(){ return dayO('sd'); }
W.ecoSellInfo = function(){ return {sold: soldO().n, quota: quota()}; };
ok(function(){ sellMult = function(){ var m = _sm.apply(this, arguments); if(SELLC > 0 && soldO().n >= quota()) m *= E.sellLow; return m; }; });
function track(fn){ return function(){
  SELLC++; var g0 = S.res.gold || 0, before = soldO().n, q = quota();
  try{ return fn.apply(this, arguments); }
  finally{ SELLC--; ok(function(){ var d = (S.res.gold || 0) - g0; if(d <= 0) return;
    if(before < q && before + d > q){ var cut = Math.floor((before + d - q)*(1 - E.sellLow)); S.res.gold -= cut; d -= cut; }
    soldO().n += d; }); } }; }
function wrapCtx(fn){ return function(){ SELLC++; try{ return fn.apply(this, arguments); } finally{ SELLC--; } }; }
// «Бүгдийг зарах» хэрэгтэй нөөцийг үлдээнэ
var KEEP = ['grain', 'wood', 'esgii', 'aaruul', 'tos'], HID = null, HD = 0;
function keepAmt(k){ var v = S.res[k] || 0; if(k === 'grain' || k === 'wood') return v;
  if(k === 'aaruul') return Math.min(v, Math.ceil(meatH()*12/E.aaruulMeat)); if(k === 'tos') return Math.min(v, E.tosMd*20);
  if(k === 'esgii'){ var e = 0; ['ger', 'ger2', 'ger3', 'ger4', 'ger5'].forEach(function(g){ e += (W.ecoNeed(g) || {}).esgii || 0; }); return Math.min(v, e); } return v; }
function hide(){ if(HD++ > 0) return; HID = {}; KEEP.forEach(function(k){ var v = keepAmt(k); if(v > 0){ HID[k] = v; S.res[k] = (S.res[k] || 0) - v; } });
  var km = Math.min(S.res.meat || 0, Math.ceil(meatH()*12)); if(km > 0){ HID.meat = km; S.res.meat -= km; } }
function unhide(){ if(--HD > 0) return; var h = HID || {}; HID = null; Object.keys(h).forEach(function(k){ S.res[k] = (S.res[k] || 0) + h[k]; }); }
function keepWrap(fn){ return function(){ hide(); try{ return fn.apply(this, arguments); } finally{ unhide(); } }; }
ok(function(){ sellItem = track(sellItem); });
ok(function(){ aghSellAll = track(keepWrap(aghSellAll)); });
ok(function(){ aghTotal = wrapCtx(keepWrap(aghTotal)); });
ok(function(){ var _ah = aghHTML; aghHTML = wrapCtx(function(){ var h = _ah.apply(this, arguments); return ok(function(){
  var o = W.ecoSellInfo(), full = o.sold >= o.quota;
  var c = '<div class="card"><div class="sm" style="text-align:center">Өнөөдөр бүтэн үнээр: <b style="color:' + (full ? '#ff8a7a' : '#ffd770') + '">' + fm(Math.min(o.sold, o.quota)) + ' / ' + fm(o.quota) + ' 🪙</b>'
    + (full ? '<br>Хязгаар хүрсэн: одоо ' + Math.round(E.sellLow*100) + '% үнээр. Караван бүтэн үнээр авна' : '<br>Түүнээс дээш ' + Math.round(E.sellLow*100) + '% үнээр')
    + '<br>«Бүгдийг зарах» тариа, мод, 12 цагийн тэжээлийн мах, ааруул, гэрт хэрэгтэй эсгий, 20 эмийн тосыг үлдээнэ</div></div>';
  var i = h.indexOf('</h2>'); return i < 0 ? c + h : h.slice(0, i + 5) + c + h.slice(i + 5); }) || h; }); });

/* ---------- 8. солилцоо ---------- */
ok(function(){ brLim = function(){ return E.brA + E.brB*Math.max(0, lv('market') - 1); }; });
ok(function(){ if(!ITEMS.stone) ITEMS.stone = {n: 'Чулуу', e: '🪨', p: 1.5}; if(BRK.indexOf('stone') < 0) BRK.push('stone'); });

/* ---------- 9. Алтны багц ---------- */
function prodMin(k){ var r = 0; ok(function(){ if(k === 'meat' || k === 'milk' || k === 'wool') r = rate()[k] || 0; else if(k === 'wood') r = woodRate(); else if(k === 'grain') r = lv('tarialan') ? 10*farmTot() : 0; }); return r; }
ok(function(){ DEALS.forEach(function(B){ var k = Object.keys(B.give)[0], base = B.give[k];
  Object.defineProperty(B, 'give', {configurable: true, enumerable: true, get: function(){ var o = {}; o[k] = Math.max(base, Math.round(prodMin(k)*E.dealMin/100)*100); return o; }}); }); });

/* ---------- З4. барилгын зоосны үнэ бонусыг дагана ---------- */
// BAL_INC аль хэдийн гэр, обоо, худгийн өсөлтийг тооцсон тул зөвхөн судалгаа, цол, VIP-ийн нэмэлтийг тооцно (2026-12-20 засвар)
function bonusF(){ var b = 1; ok(function(){ var m = prodMul(), x = (rsb('eco_prod') || 0); ok(function(){ x += rkProd(); }); ok(function(){ if(vipActive()) x += 0.1; }); b = m/Math.max(1, m - x); }); return Math.max(1, Math.min(E.bonMax, b || 1)); }
ok(function(){ var _bg = W.balUpGold; if(typeof _bg !== 'function') return; W.balUpGold = function(k, L){ var g = _bg.apply(this, arguments); return g ? Math.round(g*bonusF()/10)*10 : g; }; });

/* ---------- З1. зоосоор нөөц авах ---------- */
var BUYK = ['wood', 'stone', 'grain'];
function buyPrice(k){ var p = (ITEMS[k] && ITEMS[k].p) || 1, m = 1; ok(function(){ m = _sm(); }); return p*m*E.buyK; }
function buyLim(){ return E.buyA + E.buyB*Math.max(0, lv('market') - 1); }
W.ecoBuy = function(k, n){
  if(BUYK.indexOf(k) < 0) return; var d = dayO('by'), left = buyLim() - d.n, rm = k === 'stone' ? 1e12 : room(k);
  n = Math.floor(Math.min(n, left, rm)); if(n < 1){ sayQ(left < 1 ? 'Өнөөдрийн худалдан авах хязгаар дүүрсэн. Маргааш дахин' : 'Агуулах дүүрэн'); return; }
  var c = Math.ceil(n*buyPrice(k)); if((S.res.gold || 0) < c){ ok(function(){ noGold(); }); return; }
  S.res.gold -= c; S.res[k] = (S.res[k] || 0) + n; d.n += n; sayQ('+' + fm(n) + ' ' + ITEMS[k].n + ' · −' + fm(c) + ' 🪙'); ok(function(){ sfx('coin'); }); upd(); };

/* ---------- З2. зоосоор хурдасгах ---------- */
function incomeH(){ var v = sellVal0(); ok(function(){ v += (rate().gold || 0)*60; }); return Math.max(1000, v); }
function spdCost(min){ return Math.round(incomeH()*E.spdK*min/10)*10; }
W.ecoSpd = function(kind, k, min){
  var d = dayO('sp'); min = Math.min(min, E.spdMax - d.n); if(min < 1){ sayQ('Өнөөдрийн зоосны хурдасгал (' + E.spdMax + ' мин) дууссан'); return; }
  var c = spdCost(min); if((S.res.gold || 0) < c){ ok(function(){ noGold(); }); return; }
  if(kind === 'b'){ var u = S.upg && S.upg[k]; if(!u) return; S.res.gold -= c; d.n += min; u.p += min*60; if(u.p >= u.need){ u.p = u.need; ok(function(){ upDone(k); }); } }
  else if(kind === 'r'){ var r = S.rs && S.rs.cur; if(!r) return; S.res.gold -= c; d.n += min; r.left -= min*60; }
  else return;
  sayQ('⏩ ' + min + ' мин хурдаслаа · −' + fm(c) + ' 🪙'); ok(function(){ sfx('click'); }); upd(); };

/* ---------- З5. найр, 2. тосоор эм ---------- */
function feastCost(){ var d = dayO('fs'), G = Math.max(1, lv('ger')); return {gold: Math.round(incomeH()*E.feastG*Math.pow(E.feastGrow, d.n)/10)*10, airag: E.feastAir*G, buuz: E.feastBuuz*G}; }
W.ecoFeast = function(){
  var d = dayO('fs'); if(d.n >= E.feastMax){ sayQ('Өнөөдөр ' + E.feastMax + ' найр хийсэн. Маргааш дахин'); return; }
  var c = feastCost(), miss = Object.keys(c).filter(function(k){ return (S.res[k] || 0) < c[k]; });
  if(miss.length){ sayQ('Хүрэхгүй: ' + miss.map(function(k){ return k === 'gold' ? 'зоос' : ITEMS[k].n; }).join(', ')); return; }
  Object.keys(c).forEach(function(k){ S.res[k] -= c[k]; }); d.n++;
  var G = Math.max(1, lv('ger')); ok(function(){ stnGain(1); }); ok(function(){ addXP(E.feastXP*G); });
  sayQ('🎉 Найр боллоо: +1 Ид шидийн чулуу, туршлага'); ok(function(){ sfx('win'); }); upd(); };
W.ecoTos = function(n){
  n = Math.max(1, n | 0); if(W.balItOff && W.balItOff()) return;
  var need = E.tosMd*n, L = Math.max(1, lv('hureo')), g = 50*n*L;
  if((S.res.tos || 0) < need){ sayQ('Тос ' + need + ' хэрэгтэй'); return; } if((S.res.gold || 0) < g){ ok(function(){ noGold(); }); return; }
  S.res.tos -= need; S.res.gold -= g; S.bal = S.bal || {}; var hb = S.bal.hb = S.bal.hb || {n: 0, md: 0, t: Date.now()}; hb.md = (hb.md || 0) + n;
  sayQ('🧪 Тосоор ' + n + ' эм хийлээ'); upd(); };

/* ---------- захын цонх: З1, З2, З5, тос, тэжээл ---------- */
function btn(on, js, t){ return '<button class="btn" style="padding:5px 9px;font-size:13px" ' + (on ? '' : 'disabled') + ' onclick="' + js + '">' + t + '</button>'; }
function ecoHTML(){
  var h = '', g = S.res.gold || 0;
  // З1
  var bd = dayO('by'), bl = buyLim() - bd.n;
  h += '<div class="card"><h3 class="rb">Зоосоор нөөц авах</h3><div class="sm" style="text-align:center">Өнөөдөр: <b>' + fm(bd.n) + ' / ' + fm(buyLim()) + '</b> · Зах түвшин бүрт +' + fm(E.buyB) + '</div>';
  BUYK.forEach(function(k){ var p = buyPrice(k), c1 = Math.ceil(1000*p), c2 = Math.ceil(10000*p);
    h += '<div class="row" style="margin-top:6px"><div>' + ic(k, 22) + ' <b>' + ITEMS[k].n + '</b> <span class="sm">(' + fm(S.res[k] || 0) + ')</span></div><div style="display:flex;gap:4px">'
      + btn(bl >= 1000 && g >= c1, "ecoBuy('" + k + "',1000)", '1,000<br><span class="sm">' + fm(c1) + ' 🪙</span>')
      + btn(bl >= 10000 && g >= c2, "ecoBuy('" + k + "',10000)", '10,000<br><span class="sm">' + fm(c2) + ' 🪙</span>') + '</div></div>'; });
  h += '</div>';
  // З2
  var sd = dayO('sp'), sl = E.spdMax - sd.n, c10 = spdCost(10), c60 = spdCost(60), any = false, rows = '';
  Object.keys(S.upg || {}).forEach(function(k){ var u = S.upg[k]; if(!u || !BUILD[k]) return; any = true;
    rows += '<div class="row" style="margin-top:6px"><div><b>' + BUILD[k].n + '</b><div class="sm">Үлдсэн ' + fm(Math.max(0, (u.need - u.p)/60)) + ' мин</div></div><div style="display:flex;gap:4px">'
      + btn(sl >= 10 && g >= c10, "ecoSpd('b','" + k + "',10)", '−10 мин<br><span class="sm">' + fm(c10) + ' 🪙</span>')
      + btn(sl >= 60 && g >= c60, "ecoSpd('b','" + k + "',60)", '−60 мин<br><span class="sm">' + fm(c60) + ' 🪙</span>') + '</div></div>'; });
  ok(function(){ var r = S.rs && S.rs.cur; if(!r) return; any = true; var t = (typeof TECH !== 'undefined' && TECH.find(function(x){ return x.id === r.id; })) || {n: 'Судалгаа'};
    rows += '<div class="row" style="margin-top:6px"><div><b>' + t.n + '</b><div class="sm">Үлдсэн ' + fm(Math.max(0, r.left/60)) + ' мин</div></div><div style="display:flex;gap:4px">'
      + btn(sl >= 10 && g >= c10, "ecoSpd('r','',10)", '−10 мин<br><span class="sm">' + fm(c10) + ' 🪙</span>')
      + btn(sl >= 60 && g >= c60, "ecoSpd('r','',60)", '−60 мин<br><span class="sm">' + fm(c60) + ' 🪙</span>') + '</div></div>'; });
  h += '<div class="card"><h3 class="rb">Зоосоор хурдасгах</h3><div class="sm" style="text-align:center">Өнөөдөр: <b>' + sd.n + ' / ' + E.spdMax + ' мин</b></div>' + (any ? rows : '<div class="sm" style="text-align:center;margin-top:6px">Барилга, судалгаа явагдаагүй байна</div>') + '</div>';
  // З5
  var fd = dayO('fs'), fc = feastCost(), fok = fd.n < E.feastMax && Object.keys(fc).every(function(k){ return (S.res[k] || 0) >= fc[k]; });
  h += '<div class="card"><h3 class="rb">🎉 Найр</h3><div class="sm">Айраг, бууз, зоосоор найр хийж Ид шидийн чулуу, туршлага авна. Өдөрт ' + E.feastMax + ' (өнөөдөр ' + fd.n + ').</div>'
    + '<div class="row" style="margin-top:6px"><div class="sm">' + fm(fc.gold) + ' 🪙 · ' + ic('airag', 18) + ' ' + fm(fc.airag) + ' · ' + ic('buuz', 18) + ' ' + fm(fc.buuz) + '</div>' + btn(fok, 'ecoFeast()', 'Найр хийх') + '</div></div>';
  // тос → эм
  if(!(W.balItOff && W.balItOff())){ var L = Math.max(1, lv('hureo')), tg = 50*L;
    h += '<div class="card"><h3 class="rb">🧪 Тосоор эм</h3><div class="row"><div class="sm">' + ic('tos', 18) + ' ' + E.tosMd + ' тос + ' + fm(tg) + ' 🪙 → 1 эм (шархтныг шууд эдгээнэ). Тос: ' + fm(S.res.tos || 0) + '</div>'
      + btn((S.res.tos || 0) >= E.tosMd && g >= tg, 'ecoTos(1)', '1 эм') + btn((S.res.tos || 0) >= E.tosMd*10 && g >= tg*10, 'ecoTos(10)', '10 эм') + '</div></div>'; }
  // тэжээл, цалин
  var mh = meatH(), gh = upkeepH(), wh = wageH();
  if(mh || wh) h += '<div class="card"><div class="sm" style="text-align:center">Армийн зардал цагт: 🍖 ' + fm(mh) + ' мах (эхлээд ааруул) · 🌾 ' + fm(gh) + ' тариа' + (wh ? ' · 🪙 ' + fm(wh) + ' цалин' : '') + '</div></div>';
  return h;
}
W.ecoHTML = ecoHTML;
ok(function(){ var _bh = barterHTML; barterHTML = function(){ var h = _bh.apply(this, arguments); ok(function(){ h = h.replace('Зах түвшин бүрт +2,000', 'Зах түвшин бүрт +' + fm(E.brB)); }); return h + (ok(ecoHTML) || ''); }; });

/* ---------- HUD: модны хурд ---------- */
ok(function(){ var _h = updateHUD; updateHUD = function(){ var r = _h.apply(this, arguments); ok(function(){
  var el = document.getElementById('res'), wr = woodRate(); if(!el || !wr) return; var c = el.children[4], rv = c && c.querySelector('.rv'); if(!rv || rv.querySelector('small')) return;
  rv.insertAdjacentHTML('beforeend', '<small>+' + Math.round(wr) + '/м</small>'); }); return r; }; });
})();
