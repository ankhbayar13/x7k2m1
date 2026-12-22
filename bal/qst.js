/* bal/qst.js — Даалгаврын шинэ систем (2026-12-22, v2: барилга ахиулах алхам, клан/3v3/дэлхий/хэрэм, тохирох дайсан, түүхэн аян бүлгээр).
   1) «Даалгавар» цонх 3 хуудас: 🎯 Даалгавар (гол даалгавар + нэмэлт), 📅 Өдөр, 🏆 7 хоног.
   2) Гол даалгавар: нэг том карт, явц (2/5), шагнал, «Очих». Дараалал нь барилга нээгдэх түвшнээр
      эрэмбэлэгдэнэ, тиймээс хэзээ ч гацахгүй (аймаг нэгтгэх зэрэг нь нэмэлт рүү шилжсэн).
   3) Нэмэлт даалгавар: дайн, цэрэг, баатар, дархан, судалгаа, тэмцээн, клан, дэлхий, аян, худалдаа, мал, наадам — шат шаттай.
   4) «Очих» яг тэр цонхыг нээж, барих карт / товчийг алтан хүрээгээр тодруулна (хуруу, гэрэлгүй).
   5) Шагнал: мод, тариа, чулуу, хурдасгагч голдуу, бага зоос; Алт ховор.
   6) Газрын зураг дээрх мөрөнд одоогийн гол даалгавар явцтайгаа.
   Хуучин тоглогч: өмнө хийсэн даалгавар шагналгүйгээр ✅ болж тооцогдоно (эдийн засаг хөөрөхгүй), авсан шагнал хэвээр.
   Унтраах: localStorage dxx_qstoff=1. Буцаах: index.html-ээс qst.js мөрийг хасах. */
(function(){
'use strict';
var W = window;
if(W.__qst) return; W.__qst = 1;
try{ if(localStorage.getItem('dxx_qstoff') === '1') return; }catch(e){}
function ok(fn){ try{ return fn(); }catch(e){ try{ console.warn('[qst]', e); }catch(x){} } }
function esc(t){ return String(t == null ? '' : t).replace(/[&<>"']/g, function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); }
function fm(n){ var r = String(n); ok(function(){ r = f(n); }); return r; }
function sayQ(m){ ok(function(){ say(m); }); }

/* ---------- төлөв ---------- */
function lb(k){ return (S && S.bld && S.bld[k]) || 0; }
function G(){ return lb('ger') || 1; }
function stt(t){ return (S.st && S.st[t]) || 0; }
function qc(k){ return (S.qc && S.qc[k]) || 0; }
function qcAdd(k, n){ S.qc = S.qc || {}; S.qc[k] = (S.qc[k] || 0) + (n || 1); }
function req(k){ if(k === 'quarry') return 6; var r = 1; ok(function(){ r = (BREQ && BREQ[k]) || 1; }); return r; }
function heroN(){ return Object.keys(S.heroes || {}).length; }
function heroStar(){ var m = 0; ok(function(){ for(var k in S.heroes){ m = Math.max(m, +S.heroes[k] || 0); } }); return m; }
function troops(){ var n = 0; ok(function(){ ['t_cav','t_arc','t_spr'].forEach(function(k){ n += Math.floor(S.res[k] || 0); }); }); return n; }
function gearN(){ var n = 0; ok(function(){ var g = S.gear2 || {}; ['cav','archer','foot'].forEach(function(t){ var o = g[t] || {}; for(var k in o) n += (+o[k] || 0); }); }); return n; }
function resN(){ var n = 0; ok(function(){ n = Object.keys((S.rs && S.rs.done) || {}).length; }); return n; }
function herd(){ var n = 0; ok(function(){ n = herdCount(); }); return n; }
function camp(){ var n = 0; ok(function(){ n = joinedN(); }); return n; }
function campAll(){ var n = 17; ok(function(){ n = CAMP.length; }); return n; }
function kingN(){ var n = 0; ok(function(){ var s = wmSt().st; for(var k in s) if(/^wk\d+$/.test(k) && (+s[k] || 0) >= 1) n++; }); return n; }
function inClan(){ var r = 0; ok(function(){ r = wmClanId() >= 0 ? 1 : 0; }); return r; }
function arW(){ return (S.ar && S.ar.w) || 0; }
function taN(){ return ((S.ta && S.ta.w) || 0) + ((S.ta && S.ta.l) || 0); }
function wallOK(){ var o = true; ok(function(){ for(var c = 0; c < ZC; c++) for(var r = 0; r < ZR; r++) if(!zoneOpen(c, r)) o = false; }); return o; }
function wOpen(){ var r = false; ok(function(){ r = (S.pl || 1) >= 5 || worldOpen(); }); return r; }
function wounded(){ var n = 0; ok(function(){ n = hpTotal(); }); return n; }
function tierUp(){ var r = 0; ok(function(){ if(S.uj) r = 1; ['t_cav','t_arc','t_spr'].forEach(function(k){ var a = (S.tt && S.tt[k]) || []; for(var i = 1; i < a.length; i++) if(a[i] > 0) r = 1; }); }); return r; }
function schSeat(){ var r = 0; ok(function(){ if(S.hsc && (S.hsc.sl || []).some(Boolean)) r = 1; }); return r || (maxHl() >= 2 ? 1 : 0); }
function maxHl(){ var m = 1; ok(function(){ Object.keys(S.heroes || {}).forEach(function(id){ m = Math.max(m, (S.hl && S.hl[id]) || 1); }); }); return m; }
function NM(k){ var M = {hashaa:'Малын хашаа', ger2:'Жижиг гэр', ger:'Гол гэр', hureo:'Цэргийн хуаран'}; if(M[k]) return M[k]; var n = k; ok(function(){ n = BUILD[k].n; }); return n; }
var ENM = ['Татар отог','Тайчууд отог','Мэргид отог','Хэрэйд отог','Жамуха','Найман','Хорезм улс'];
ok(function(){ ENM = ENEMIES.map(function(e){ return String(e.n).replace(/\s*\(.*\)$/, ''); }); });

/* ---------- тодруулах (алтан хүрээ) ---------- */
var css = document.createElement('style'); css.id = 'qstcss';
css.textContent =
'#tline{display:none!important}' +
'.q3hl{outline:3px solid #ffd770!important;outline-offset:2px;box-shadow:0 0 0 5px #ffd77044,0 0 16px #ffd770!important;animation:q3p .9s ease-in-out 6;position:relative;z-index:3}' +
'@keyframes q3p{0%,100%{outline-color:#ffd770}50%{outline-color:#fff6c8}}' +
'.q3tabs{display:flex;gap:5px;margin:0 0 8px}.q3tabs button{flex:1;position:relative;padding:9px 2px;border-radius:9px;border:2px solid #6b4a24;background:#3b2815;color:#e8d4a8;font:800 13px sans-serif;cursor:pointer}' +
'.q3tabs button.on{background:linear-gradient(#c9902a,#8a5a10);color:#fff;border-color:#ffd770}.q3tabs i{position:absolute;top:-7px;right:-5px;min-width:16px;height:16px;border-radius:8px;background:#d33;color:#fff;font:bold 10px/16px sans-serif;font-style:normal;padding:0 3px}' +
'.q3m{border:2px solid #ffd770!important;background:linear-gradient(#3a2812,#24180b)!important}.q3m .k{font:800 11px sans-serif;color:#ffd770;letter-spacing:.5px}' +
'.q3m .t{font:900 19px/1.25 sans-serif;color:#fff;margin:4px 0 2px}.q3m .s{font-size:12.5px;color:#ffcf9a;margin-bottom:4px}' +
'.q3bar{height:9px;border-radius:5px;background:#0009;overflow:hidden;margin:6px 0 3px}.q3bar i{display:block;height:100%;background:linear-gradient(90deg,#c9972b,#ffd770)}' +
'.q3pn{display:flex;justify-content:space-between;font-size:12px;color:#e8d4a8}.q3rw{font-size:12.5px;color:#f1e4c4;margin-top:4px}.q3rw b{color:#ffd770}' +
'.q3big{width:100%;margin-top:8px;padding:11px!important;font-size:16px!important}.q3nx{font-size:12px;color:#cdb98e;margin:2px 2px 8px}' +
'.q3h{font:800 13px sans-serif;color:#ffd770;margin:10px 0 2px}.q3r{display:flex;align-items:center;gap:8px;padding:7px 4px;border-bottom:1px solid #ffffff12}' +
'.q3r .ic{font-size:20px;flex:none;width:26px;text-align:center}.q3r .bd{flex:1;min-width:0}.q3r .tt{font-size:13px;font-weight:700;color:#fff}.q3r .sm2{font-size:11.5px;color:#cdb98e}' +
'.q3r .q3bar{height:6px;margin:4px 0 0}.q3r .btn{flex:none;padding:6px 9px!important;font-size:12.5px!important}.q3r.dn .tt{color:#9fe08a}' +
'.q3lk{font-size:12px;color:#b8a27a;margin-top:6px}' +
/* одоогийн даалгаврын самбар: hf/qline.webp хүрээ (хуйлмал бичиг зурагтаа бий тул .ic нуугдана) */
'#q3line{position:fixed;left:2px;z-index:4;width:232px;height:73px;box-sizing:border-box;display:none;align-items:center;background:url(hf/qline.webp?v=1) center/100% 100% no-repeat;border:0;padding:17px 24px 11px 68px;color:#ffe9b0;font:700 12.5px/1.2 sans-serif;text-shadow:0 1px 2px #000;filter:drop-shadow(0 2px 3px #0009);cursor:pointer;pointer-events:auto}' +
'#q3line .ic{display:none}#q3line .tx{min-width:0;width:100%;max-height:45px;overflow:hidden;text-overflow:ellipsis;display:-webkit-box;-webkit-line-clamp:3;-webkit-box-orient:vertical}#q3line .pg{color:#ffd24a;font-size:11.5px}#q3line.lg{font-size:11px;line-height:1.15}#q3line.lg .pg{font-size:10.5px}' +
'#q3line i{position:absolute;top:4px;right:6px;min-width:17px;height:17px;border-radius:9px;background:#d33;color:#fff;font:bold 10.5px/17px sans-serif;text-align:center;font-style:normal;text-shadow:none;padding:0 3px;box-sizing:border-box}' +
'#q3line.rdy{animation:q3l 1.2s ease-in-out infinite}@keyframes q3l{0%,100%{filter:drop-shadow(0 2px 3px #0009)}50%{filter:drop-shadow(0 0 7px #ffd770) drop-shadow(0 2px 3px #0009)}}';
document.head.appendChild(css);

function vis(e){ if(!e || !e.isConnected) return false; if(!e.getClientRects) return true; var r = e.getClientRects(); return r.length > 0 || !(document.body && document.body.getClientRects().length); }
function byOn(sub, root, dis){ var L = (root || document).querySelectorAll('[onclick]'), best = null;
  for(var i = 0; i < L.length; i++){ var a = L[i].getAttribute('onclick') || ''; if(a.indexOf(sub) >= 0 && vis(L[i]) && (dis || !L[i].disabled)){ best = L[i]; if((L[i].closest && L[i].closest('#upw5,#mbody'))) return L[i]; } }
  return best; }
function byTxt(t){ var L = document.querySelectorAll('#mbody button, #mbody .btn, button'); for(var i = 0; i < L.length; i++){ if(vis(L[i]) && (L[i].textContent || '').indexOf(t) >= 0) return L[i]; } return null; }
var HLT = 0;
function hl(find, cardIt){ var n = 0; clearTimeout(HLT);
  (function step(){ var e = null; ok(function(){ e = find(); }); if(e && cardIt && e.closest) e = e.closest('.bcard') || e;
    if(e){ ok(function(){ document.querySelectorAll('.q3hl').forEach(function(x){ x.classList.remove('q3hl'); }); });
      e.classList.add('q3hl'); ok(function(){ e.scrollIntoView({block:'center', behavior:'smooth'}); });
      setTimeout(function(){ ok(function(){ e.classList.remove('q3hl'); }); }, 7000); return; }
    if(++n < 30) HLT = setTimeout(step, 120); })(); }
function cls(){ ok(function(){ if(typeof cur !== 'undefined' && cur) closeM(); }); ok(function(){ W.upw5Close && W.upw5Close(); }); }
function om(k){ ok(function(){ openM(k); }); }

/* ---------- Очих: барилга ---------- */
var GRP = {tarialan:'grp:tar', modcex:'grp:mod', ger2:'grp:ger', ger3:'grp:ger', ger4:'grp:ger', ger5:'grp:ger'};
function tabOf(k){ var t = 'life'; ok(function(){ var x = BTABS.find(function(b){ return b[2].indexOf(k) >= 0; }); if(x) t = x[0]; }); return t; }
function goUp(k){ cls();
  if(typeof W.upw5Open === 'function'){ ok(function(){ W.upw5Open(k); }); hl(function(){ return byOn("upw5Go(") || byOn("upw5Up('" + k + "')", null, 1); }); return; }
  om('bld:' + k); hl(function(){ return byOn("upgrade('" + k + "')"); }); }
function goG(L, quiet){
  if(S.upg && S.upg.ger){ cls(); om('bld:ger'); sayQ('👉 Гол гэр сайжирч байна, түр хүлээгээрэй'); return; }
  var low = []; ok(function(){ low = gerLow(); });
  if(low.length){ low.sort(function(a, b){ return lb(a) - lb(b); }); var k = low[0];
    sayQ('👉 Эхлээд ' + NM(k) + ' Lv' + G() + ' болго (' + low.length + ' барилга дутуу)'); goB(k, G()); return; }
  if(!quiet) sayQ('👉 Гол гэрийг сайжруул'); goUp('ger'); }
function goB(k, lv){ lv = lv || 1;
  if(k === 'ger'){ goG(lv); return; }
  var L = lb(k);
  if(L < 1){
    var r = req(k); if(G() < r){ sayQ('👉 ' + NM(k) + ' Гол гэр Lv' + r + '-д нээгдэнэ. Эхлээд Гол гэрээ ахиул'); goG(G() + 1, 1); return; }
    if(S.sites && S.sites[k]){ cls(); ok(function(){ var b = brect(k); if(b){ cam.x = b.x + b.w/2 - (W.innerWidth/Z)/2; cam.y = b.y - (W.innerHeight/Z)/2; clampCam(); } }); sayQ('👉 ' + NM(k) + ': ажилчин барьж байна'); return; }
    if(k === 'hashaa'){ cls(); ok(function(){ bTab = 'life'; }); om('barilga'); hl(function(){ return byOn("penAct("); }, 1); sayQ('👉 Малын хашаа → «Барих»'); return; }
    if(k === 'herem'){ cls(); om('herem'); return; }
    cls(); if(GRP[k]) om(GRP[k]); else { ok(function(){ bTab = tabOf(k); }); om('barilga'); }
    hl(function(){ return byOn("startPlace('" + k + "')"); }, 1); sayQ('👉 ' + NM(k) + ' → «Барих» → газраа сонгоод «Тавих»'); return; }
  if(S.upg && S.upg[k]){ cls(); om('bld:' + k); sayQ('👉 ' + NM(k) + ' сайжирч байна'); return; }
  if(L >= G()){ sayQ('👉 Эхлээд Гол гэрийг Lv' + (G() + 1) + ' болго'); goG(G() + 1, 1); return; }
  goUp(k); }

/* ---------- Очих: бусад ---------- */
function needHureo(){ if(lb('hureo') < 1){ sayQ('👉 Эхлээд Цэргийн хуаран бариарай'); goB('hureo'); return true; } return false; }
var GO = {
  met: function(){ cls(); ok(function(){ var e = (ents || []).find(function(x){ return x.kind === 'person' && x.idx === 0; }); if(e){ cam.x = e.x - (W.innerWidth/Z)/2; cam.y = e.y - (W.innerHeight/Z)/2; clampCam(); } }); sayQ('👉 Тосгонд явж буй Мөнлиг өвгөнийг дар'); },
  honi: function(){ if(lb('hashaa') < 1){ goB('hashaa'); return; } cls(); om('mal'); hl(function(){ return byOn("buy('honi'"); }); sayQ('👉 Хонь дээрх зоосны товчийг дар'); },
  herd: function(){ if(lb('hashaa') < 1){ goB('hashaa'); return; } cls(); om('mal'); hl(function(){ return byOn("buy("); }); },
  hero: function(){ if(needHureo()) return; cls(); om('summon'); hl(function(){ return byOn('summon(1,1)') || byOn('summon(1)'); }); },
  star: function(){ if(needHureo()) return; cls(); om('baatar'); },
  dain: function(i, tr){ if(needHureo()) return; if(!heroN()){ GO.hero(); return; } cls(); om('dain'); if(tr && (S.won || 0) >= 1 && W.warhList) ok(function(){ W.warhList(1); });
    var n = 0; ok(function(){ n = dnLeft(); }); if(n < 1) sayQ('⚔ Өнөөдрийн дайралт дууссан, маргааш дахин');
    hl(function(){ return byOn('q3Tat(') || byOn('tatRaid(') || byOn('dnDaily(') || byOn('startBattle('); }); },
  troops: function(){ if(needHureo()) return; cls(); om('bld:hureo'); hl(function(){ return byTxt('Сургах') || byTxt('сургах'); }); },
  tup: function(){ if(needHureo()) return; cls(); ok(function(){ campOpen('t_spr'); }); hl(function(){ return document.getElementById('hzcbtn') || byTxt('Сайжруул') || byOn('trnSel(1)'); }); sayQ('👉 Цэргийн зэргийг сонгоод тоог нь нэмж «Сайжруул»'); },
  heal: function(){ if(lb('healer') < 1){ goB('healer'); return; } cls(); ok(function(){ hospOpen(); }); hl(function(){ return document.getElementById('emhb') || document.getElementById('hbtn') || byTxt('Эдгээх'); }); },
  school: function(){ if(lb('school') < 1){ goB('school'); return; } cls(); om('bld:school'); hl(function(){ return byOn('hscPick(') || byOn('kmPick(') || byTxt('Суулгах'); }); },
  sell: function(){ cls(); om('agh'); hl(function(){ return byOn('aghSellAll') || byOn('agh5Sell'); }); },
  ord: function(){ if(lb('orders') < 1){ goB('orders'); return; } cls(); om('orders'); hl(function(){ return byOn('oqGo(') || byTxt('Хүргэх'); }); },
  gear: function(){ if(lb('smith') < 1){ goB('smith'); return; } cls(); om('gear'); hl(function(){ return byOn('gearUp('); }); },
  wsq: function(){ var k = ['airag','aaruul','tos','esgii','buuz'].filter(function(x){ return lb(x) > 0; })[0]; if(!k){ goB('airag'); return; }
    cls(); om('bld:' + k); hl(function(){ return byOn("wqOrder('" + k + "')") || byOn("wshGo('" + k + "')"); }); },
  res: function(){ cls(); om('res'); hl(function(){ return byOn('rsStart(') || byOn('rsTab(0)'); }); },
  nd: function(){ cls(); om('naadam'); hl(function(){ return byOn("openM('nd:") || byOn('archOpen(') || byOn('runNaadam('); }); },
  camp: function(){ cls(); om('camp'); },
  arena: function(){ cls(); om('arena'); },
  ta: function(){ cls(); om('tarena'); },
  clan: function(){ cls(); ok(function(){ ckOpen(); }); },
  wm: function(){ cls(); om('wmap'); },
  col: function(){ cls(); sayQ('👉 Барилга, мал дээр гарсан бөмбөлгийг дарж хураа'); },
  herem: function(){ if(!wallOK()){ sayQ('👉 Хэрэм тосгоны 15 газар бүгд нээгдэхэд гарна'); return; } goB('herem'); },
  up: function(){ var k = null, m = 99; ok(function(){ Object.keys(S.bld).forEach(function(x){ var L = lb(x); if(x !== 'ger' && L >= 1 && L < G() && L < m && !(S.upg && S.upg[x]) && BUILD[x]){ m = L; k = x; } }); });
    if(k) goB(k, lb(k) + 1); else goG(G() + 1); }
};

/* ---------- шагнал ---------- */
var GC = {};
function gcost(L){ if(GC[L]) return GC[L]; var o = S.bld.ger, r = 0; try{ S.bld.ger = L; r = upCost('ger'); }catch(e){} S.bld.ger = o; return (GC[L] = r || 100 * L * L); }
function rnd(x){ x = Math.max(10, x); var p = Math.pow(10, Math.max(1, Math.floor(Math.log10(x)) - 1)); return Math.round(x / p) * p; }
function rw(L, m, ex){ var K = 1; ok(function(){ K = lvK(L); }); var r = {wood: rnd(15 * K * m), grain: rnd(10 * K * m)};
  if(L >= 6) r.stone = rnd(3 * K * m); r.gold = rnd(Math.max(gcost(L) * 0.02, 40 * L) * m);
  for(var k in (ex || {})) r[k] = ex[k]; return r; }
var RN = {wood:'🪵', grain:'🌾', stone:'🪨', gold:'🪙', alt:'💎', meat:'🥩', stn:'🔮'}, ITN = {b1:'⏩ Барилга 1ц', r1:'⏩ Судалгаа 1ц', t1:'⏩ Цэрэг 1ц', b8:'⏩ Барилга 8ц', t8:'⏩ Цэрэг 8ц', r8:'⏩ Судалгаа 8ц'};
function rwTxt(r){ var o = []; for(var k in r){ if(!r[k]) continue; o.push(ITN[k] ? ITN[k] + (r[k] > 1 ? ' ×' + r[k] : '') : (RN[k] || k) + ' ' + fm(r[k])); } return o.join(' · '); }
function give(r){ for(var k in r){ var v = r[k]; if(!v) continue;
  if(ITN[k]){ S.it = S.it || {}; S.it[k] = (S.it[k] || 0) + v; }
  else if(k === 'stn'){ ok(function(){ stnGain(v); }); }
  else S.res[k] = (S.res[k] || 0) + v; } }
function balR(r){ var o = r; ok(function(){ if(r.alt && W.balRw) o = W.balRw(r, 'once'); }); return o; }

/* ---------- ГОЛ ДААЛГАВАР ----------
   key = хэдэн түвшинд хийх боломжтой (эрэмбэлэх); req нь BREQ-ээс ажиллах үед уншина → хэзээ ч гацахгүй. */
var MAIN = [];
function mB(k, lv, t){ MAIN.push({id:'b_' + k + (lv > 1 ? '_' + lv : ''), k:k, ty:'b', t:t || (lv > 1 ? NM(k) + ' Lv' + lv + ' болгох' : NM(k) + ' барих'), g:lv || 1,
  v:function(){ return lb(k); }, key:function(){ return req(k) + 0.1; }, go:function(){ goB(k, lv || 1); }, m:2, it:{b1:1}}); }
function mG(L){ MAIN.push({id:'g' + L, ty:'g', t:'Гол гэрийг Lv' + L + ' болгох', g:L, v:G, key:function(){ return L - 1 + 0.9; }, go:function(){ goG(L); }, m:4, it:{b1:L >= 10 ? 2 : 1}, alt:(L % 5 === 0 ? 3 : 0), lv:L}); }
function mX(id, t, g, v, key, go, m, it, av, nw){ MAIN.push({id:id, ty:'x', t:t, g:g, v:v, key:function(){ return key; }, go:go, m:m || 1.5, it:it || {}, av:av, nw:nw}); }
mX('met', 'Мөнлиг өвгөнтэй танилцах', 1, function(){ return S.met ? 1 : 0; }, 0.01, GO.met, 1);
mB('hashaa', 1, 'Малын хашаа барих');
mX('honi5', 'Хонь 5 болгох', 5, function(){ return (S.animals && S.animals.honi) || 0; }, 1.15, GO.honi, 1);
mB('tarialan'); mB('horgo'); mB('well');
mB('market'); mB('modcex'); mB('mahcex'); mB('hureo'); mB('ger2', 1, 'Жижиг гэр барих');
mX('hero1', 'Баатар дуудах', 1, heroN, 2.5, GO.hero, 1.5);
mX('tat1', 'Татар отгийг ялах', 1, function(){ return Math.min(1, S.won || 0); }, 2.6, function(){ GO.dain(0); }, 2, {t1:1});
mB('airag'); mB('aaruul'); mB('ovoo');
mX('sell1', 'Агуулахаас бараа зарах', 1, function(){ return stt('sell'); }, 3.5, GO.sell, 1);
mB('orders');
mX('ord1', '1 захиалга хүргэх', 1, function(){ return stt('ord'); }, 4.6, GO.ord, 1.5);
mX('trp20', '20 цэрэг сургах', 20, troops, 4.5, GO.troops, 1.5, {t1:1});
mB('tos'); mB('esgii'); mB('smith');
mX('gear1', 'Зэр зэвсэг хийх (Дархан)', 1, gearN, 5.5, GO.gear, 2);
mX('wsq1', 'Цехэд захиалга өгөх', 1, function(){ return qc('wsq'); }, 5.5, GO.wsq, 1.5);
mX('res1', '1 судалгаа дуусгах', 1, resN, 5.6, GO.res, 1.5, {r1:1});
mB('naadamring'); mB('buuz'); MAIN.push({id:'b_quarry', k:'modcex', ty:'b', t:'Модны цех Lv6 болгох (чулуу нээгдэнэ)', g:6, v:function(){ return lb('modcex'); }, key:function(){ return 6.1; }, go:function(){ goB('modcex', 6); }, m:2, it:{b1:1}});
mX('nd1', 'Наадамд 1 удаа тоглох', 1, function(){ return stt('nd'); }, 6.5, GO.nd, 1.5);
/* v3: дэлхий рүү гарахаас өмнө цэрэг бэлдэх, баатрын сургууль */
mX('trp100', 'Армиа 100 цэрэгтэй болгох', 100, troops, 5.2, GO.troops, 1.5, {t1:1}, null, 3);
mX('tup1', 'Цэргээ II зэрэгт ахиулах', 1, tierUp, 5.3, GO.tup, 1.5, {t1:1}, null, 3);
mX('trp300', 'Армиа 300 цэрэгтэй болгох', 300, troops, 5.75, GO.troops, 1.5, {t1:1}, null, 3);
mX('sch1', 'Баатрын сургуульд баатар суулгах', 1, schSeat, 7.2, GO.school, 1.5, {}, function(){ return heroN() > 0; }, 3);
mX('heal1', 'Шархтай цэргээ эмчлэх', 1, function(){ return qc('heal'); }, 7.3, GO.heal, 1.5, {t1:1}, function(){ return lb('healer') > 0 && (wounded() > 0 || qc('heal') > 0); }, 3);
MAIN.push({id:'b3_school_8', k:'school', ty:'b', t:'Баатрын сургууль Lv8 болгох', g:8, v:function(){ return lb('school'); }, key:function(){ return 8.55; }, go:function(){ goB('school', 8); }, m:1.5, it:{}, lv:8, nw:3});
mX('hlv5', 'Нэг баатрыг Lv5 хүргэх', 5, maxHl, 10.6, GO.school, 2, {}, function(){ return heroN() > 0; }, 3);
mX('hlv10', 'Нэг баатрыг Lv10 хүргэх', 10, maxHl, 15.6, GO.school, 2, {}, function(){ return heroN() > 0; }, 3);
/* v2: клан, 3v3, дэлхий, хэрэм (боломжтой болмогц л гарна, бусад үед алгасна → гацахгүй) */
mX('clan1', 'Кланд элсэх', 1, inClan, 3.6, GO.clan, 1.5, {}, null, 2);
mX('ta1', 'Багийн аренад (3v3) 1 удаа тулалдах', 1, taN, 5.7, GO.ta, 1.5, {}, function(){ return heroN() >= 3; }, 2);
mX('wm1', 'Дэлхийн газрын зурагт цуваа илгээх', 1, function(){ return qc('wms'); }, 5.8, GO.wm, 1.5, {t1:1}, wOpen, 2);
mX('herem1', 'Хэрэм барих', 1, function(){ return (S.hrm && S.hrm.lv > 0) ? 1 : 0; }, 6.3, GO.herem, 2, {b1:1}, wallOK, 2);
mB('school'); mB('healer'); mB('tower'); mB('suvarga'); mB('temple'); mB('hushuu');
for(var gl = 2; gl <= 25; gl++) mG(gl);
/* v2: бусад барилгыг ахиулах алхам (түвшин бүрт 2). Барилга Lv N болохын тулд Гол гэр Lv N байх ёстой → key = N + 0.5 */
var ROT = ['hashaa','tarialan','hureo','market','horgo','modcex','smith','quarry','mahcex','well','airag','school','tower','healer'], RP = 0;
for(var ul = 2; ul <= 25; ul++){ var got = 0, tries = 0;
  while(got < 2 && tries++ < ROT.length){ var bk = ROT[RP++ % ROT.length]; if(req(bk) >= ul) continue;
    (function(k0, lv){ var k = k0 === 'quarry' ? 'modcex' : k0; MAIN.push({id:'u_' + k0 + '_' + lv, k:k, ty:'b', t:NM(k) + ' Lv' + lv + ' болгох', g:lv, v:function(){ return lb(k); },
      key:function(){ return lv + 0.5; }, go:function(){ goB(k, lv); }, m:1.5, it:{}, lv:lv, nw:2}); })(bk, ul); got++; } }
MAIN.forEach(function(q, i){ q.i = i; });
function avl(q){ if(!q.av) return true; var r = false; ok(function(){ r = !!q.av(); }); return r; }
function mainList(){ return MAIN.slice().sort(function(a, b){ return (a.key() - b.key()) || (a.i - b.i); }); }

/* ---------- НЭМЭЛТ ДААЛГАВАР (шат шаттай) ---------- */
var SIDE = [
  {id:'tat', c:'⚔ Дайн', ic:'⚔', t:function(g){ return 'Татар отгийг ' + g + ' удаа ялах'; }, T:[3,10,30,100], v:function(){ return qc('tat'); }, u:2, go:function(){ GO.dain(0, 1); }, it:{t1:1}},
  {id:'won', c:'⚔ Дайн', ic:'🏹', t:function(g){ return '«Дайн» цонхонд ' + g + ' удаа ялах'; }, T:[2,3,4,5,6,7], v:function(){ return S.won || 0; }, u:3, go:function(){ GO.dain(Math.min(6, S.won || 0), 1); }, it:{t1:1}},
  {id:'win', c:'⚔ Дайн', ic:'🏆', t:function(g){ return 'Тулалдаанд нийт ' + fm(g) + ' удаа ялах'; }, T:[10,50,200,1000], v:function(){ return stt('win'); }, u:2, go:function(){ GO.dain(Math.min(6, S.won || 0)); }, it:{t1:2}},
  {id:'trp', c:'🛡 Цэрэг, баатар', ic:'🛡', t:function(g){ return 'Армиа ' + fm(g) + ' цэрэгтэй болгох'; }, T:[100,500,2000,8000,30000], v:troops, u:3, go:GO.troops, it:{t1:1}},
  {id:'hro', c:'🛡 Цэрэг, баатар', ic:'🦸', t:function(g){ return 'Баатар ' + g + ' болгох'; }, T:[2,4,6,10,15], v:heroN, u:2, go:GO.hero, it:{}},
  {id:'hlv', c:'🛡 Цэрэг, баатар', ic:'🎓', t:function(g){ return 'Нэг баатрыг Lv' + g + ' хүргэх'; }, T:[5,10,20,30], v:maxHl, u:3, go:GO.school, it:{}},
  {id:'hst', c:'🛡 Цэрэг, баатар', ic:'⭐', t:function(g){ return 'Нэг баатрыг ' + g + ' од болгох'; }, T:[2,3,4,5,6], v:heroStar, u:3, go:GO.star, it:{}},
  {id:'gear', c:'⚒ Дархан', ic:'⚒', t:function(g){ return 'Зэр зэвсэг, хуяг ' + g + ' удаа хийх/сайжруулах'; }, T:[3,8,15,30,54], v:gearN, u:5, go:GO.gear, it:{}},
  {id:'rs', c:'🔬 Судалгаа', ic:'🔬', t:function(g){ return g + ' судалгаа дуусгах'; }, T:[3,6,10,15,20,30,38], v:resN, u:4, go:GO.res, it:{r1:1}},
  {id:'ta', c:'🏟 Тэмцээн', ic:'👥', t:function(g){ return 'Багийн аренад (3v3) ' + g + ' удаа тулалдах'; }, T:[1,5,20,50,150], v:taN, u:6, go:GO.ta, it:{}},
  {id:'wm', c:'🌍 Дэлхий', ic:'🐎', t:function(g){ return 'Дэлхийн газрын зурагт ' + g + ' удаа цуваа илгээх'; }, T:[1,5,20,60], v:function(){ return qc('wms'); }, u:5, go:GO.wm, it:{t1:1}, show:wOpen},
  {id:'wk', c:'🌍 Дэлхий', ic:'🏰', t:function(g){ return g + ' улс эзлэх'; }, T:[1,3,6,10], v:kingN, u:8, go:GO.wm, it:{t1:2}, show:wOpen},
  {id:'camp', c:'🗺 Түүхэн аян', ic:'🗺', t:function(g){ return g >= campAll() ? 'Бүх аймгийг нэгтгэх' : g + ' аймаг нэгтгэх'; }, T:[1,4,8,10,999], v:camp, u:2, go:GO.camp, it:{}},
  {id:'sell', c:'💰 Худалдаа', ic:'💰', t:function(g){ return 'Бараа ' + g + ' удаа зарах'; }, T:[5,20,100,300], v:function(){ return stt('sell'); }, u:3, go:GO.sell, it:{}},
  {id:'ord', c:'💰 Худалдаа', ic:'📦', t:function(g){ return fm(g) + ' захиалга хүргэх'; }, T:[5,20,100,300], v:function(){ return stt('ord'); }, u:4, go:GO.ord, it:{}},
  {id:'wsq', c:'💰 Худалдаа', ic:'🏭', t:function(g){ return 'Цехэд ' + g + ' захиалга өгөх'; }, T:[3,10,40,150], v:function(){ return qc('wsq'); }, u:3, go:GO.wsq, it:{b1:1}},
  {id:'herd', c:'🐑 Мал, нөөц', ic:'🐑', t:function(g){ return 'Малаа ' + g + ' болгох'; }, T:[10,30,60,100,200], v:herd, u:1, go:GO.herd, it:{}},
  {id:'col', c:'🐑 Мал, нөөц', ic:'🧺', t:function(g){ return fm(g) + ' нөөц хураах'; }, T:[300,3000,30000,300000], v:function(){ return stt('col'); }, u:1, go:GO.col, it:{}},
  {id:'nd', c:'🏇 Наадам', ic:'🏇', t:function(g){ return 'Наадамд ' + g + ' удаа тоглох'; }, T:[3,10,40,150], v:function(){ return stt('nd'); }, u:6, go:GO.nd, it:{}}
];
SIDE.forEach(function(s){ s.T = s.T.map(function(x){ return x; }); });
function sideGoal(s, i){ var g = s.T[i]; if(s.id === 'camp' && g === 999) g = campAll(); return g; }

/* ---------- хадгалах, шилжүүлэх ---------- */
function Q(){ if(!S.q3) S.q3 = {v:1, mc:{}, sc:{}}; S.q3.mc = S.q3.mc || {}; S.q3.sc = S.q3.sc || {}; return S.q3; }
function mainCur(){ var L = mainList(), q = Q(); for(var i = 0; i < L.length; i++) if(!q.mc[L[i].id] && avl(L[i])) return {q:L[i], n:i, all:L.length}; return null; }
function val(q){ var v = 0; ok(function(){ v = +q.v() || 0; }); return v; }
function oldTips(){ ok(function(){ S.story = S.story || {}; if(S.story.q3t) return; for(var i = 0; i < TASKS.length; i++) S.story['t' + i] = 1; S.story.q3t = 1; }); }
function mig2(){ var q = Q(); if((q.v || 0) >= 2) return; q.cc = q.cc || {};
  /* шинэ алхам: өмнө биелсэн бол шагналгүй ✅ */
  MAIN.forEach(function(x){ if(x.nw === 2 && !q.mc[x.id] && val(x) >= x.g) q.mc[x.id] = 1; });
  ok(function(){ for(var c in (S.camp && S.camp.join) || {}) q.cc[c] = 1; });
  ok(function(){ var t = tgPick(); if(t) q.tg = t; });
  q.v = 2; }
function mig3(){ var q = Q(); if((q.v || 0) >= 3) return; MAIN.forEach(function(x){ if(x.nw === 3 && !q.mc[x.id] && val(x) >= x.g) q.mc[x.id] = 1; });
  ok(function(){ var s0 = SIDE.find(function(z){ return z.id === 'hlv'; }), v = maxHl(), t = 0; while(t < s0.T.length && v >= s0.T[t]) t++; if(t && !q.sc.hlv) q.sc.hlv = t; }); q.v = 3; }
function mig(){ if(!S || !S.bld) return; oldTips(); if(S.q3 && S.q3.v){ mig2(); mig3(); return; }
  var q = Q(), n = 0; S.qc = S.qc || {};
  /* хуучин тоглогч: өмнө биелсэн нь ✅ (шагналгүй) */
  var L = mainList(); for(var i = 0; i < L.length; i++){ if(val(L[i]) >= L[i].g){ q.mc[L[i].id] = 1; n++; } }
  SIDE.forEach(function(s){ var v = 0; ok(function(){ v = +s.v() || 0; }); var t = 0; while(t < s.T.length && v >= sideGoal(s, t)) t++; if(t){ q.sc[s.id] = t; n++; } });
  q.old = n > 2 ? 1 : 0;
  if(!mainCur()) ok(function(){ S.chap = Math.max(S.chap || 0, CHAP.length); });
  q.v = 1; mig2(); mig3();
}
function rewOf(q){ var L = q.lv || Math.max(1, Math.floor(q.key())); L = Math.max(L, 1); var r = rw(L, q.m || 1, q.it); if(q.alt) r.alt = q.alt; return r; }
function sideRew(s, i){ var L = Math.max(s.u, G()); var r = rw(L, 0.8 + 0.4 * i, null); var it = s.it || {}; for(var k in it) r[k] = it[k] * (1 + Math.floor(i / 2)); if(i >= 3) r.alt = 1; return r; }

W.q3Claim = function(){ ok(function(){ var c = mainCur(); if(!c || val(c.q) < c.q.g) return;
  var r = balR(rewOf(c.q)); give(r); Q().mc[c.q.id] = 1; ok(function(){ addXP(15 + 2 * G()); });
  if(!mainCur()) ok(function(){ S.chap = Math.max(S.chap || 0, CHAP.length); });
  sayQ('✅ ' + c.q.t + ' · ' + rwTxt(r)); ok(function(){ sfx('win'); }); ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ fillM(); }); upLine(1); }); };
W.q3Go = function(){ ok(function(){ var c = mainCur(); if(c) c.q.go(); }); };
W.q3SClaim = function(id){ ok(function(){ var s = SIDE.find(function(x){ return x.id === id; }); if(!s) return; var i = Q().sc[id] || 0; if(i >= s.T.length) return;
  var v = 0; ok(function(){ v = +s.v() || 0; }); if(v < sideGoal(s, i)) return;
  var r = balR(sideRew(s, i)); give(r); Q().sc[id] = i + 1; ok(function(){ addXP(10 + G()); });
  sayQ('✅ ' + s.t(sideGoal(s, i)) + ' · ' + rwTxt(r)); ok(function(){ sfx('ok'); }); ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ fillM(); }); upLine(1); }); };
W.q3SGo = function(id){ ok(function(){ var s = SIDE.find(function(x){ return x.id === id; }); if(s) s.go(); }); };
W.q3Tab = function(t){ QT = t; ok(function(){ fillM(); }); };
W.q3Info = function(){ var c = mainCur(); return c ? {id:c.q.id, t:c.q.t, v:val(c.q), g:c.q.g, n:c.n, all:c.all} : null; };
W.q3Main = function(){ return mainList().map(function(q){ return {id:q.id, t:q.t, g:q.g, key:q.key(), ty:q.ty, k:q.k || null}; }); };
W.q3GoId = function(id){ var q = MAIN.find(function(x){ return x.id === id; }); if(q) q.go(); };
W.q3Side = function(){ return SIDE.map(function(s){ return {id:s.id, i:Q().sc[s.id] || 0, n:s.T.length}; }); };
W.q3SideGo = W.q3SGo;
W.q3Mig = mig;
W.q3GoB = function(k, lv){ goB(k, lv || 1); };

/* ---------- тоологч ---------- */
ok(function(){ var _bf = btFinish; btFinish = function(win){ var e = null, done = false; ok(function(){ e = BT && BT.e; done = !!(BT && BT.done); });
  var r = _bf.apply(this, arguments);
  ok(function(){ if(win && !done && e && !(BT && BT.duel) && /Татар/.test(String(e.n || ''))) qcAdd('tat'); });
  return r; }; });
ok(function(){ var _ws = wmSend; wmSend = function(){ var n0 = 0; ok(function(){ n0 = (wmSt().m || []).length; }); var r = _ws.apply(this, arguments);
  ok(function(){ if((wmSt().m || []).length > n0) qcAdd('wms'); }); return r; }; });
function wsqWrap(n){ if(typeof W.wqOrder !== 'function'){ if(n < 40) setTimeout(function(){ wsqWrap(n + 1); }, 500); return; } if(W.wqOrder.__q3) return;
  ['wqOrder','wqRepeat'].forEach(function(fn){ var _o = W[fn]; if(typeof _o !== 'function') return;
    W[fn] = function(k){ var a = null; ok(function(){ a = S.proc && S.proc[k] && S.proc[k].q; a = a ? a.n + ':' + a.d + ':' + (a.t0 || a.t || '') : ''; });
      var r = _o.apply(this, arguments);
      ok(function(){ var b = S.proc && S.proc[k] && S.proc[k].q; b = b ? b.n + ':' + b.d + ':' + (b.t0 || b.t || '') : ''; if(b && b !== a) qcAdd('wsq'); }); return r; };
    W[fn].__q3 = 1; }); }
wsqWrap(0);
ok(function(){ var _cg = campGo; campGo = function(k){ var a = !!S.uj; var r = _cg.apply(this, arguments); ok(function(){ if(!a && S.uj) qcAdd('tup'); }); return r; }; });
ok(function(){ var _hg = hospGo; hospGo = function(){ var a = !!S.hj; var r = _hg.apply(this, arguments); ok(function(){ if(!a && S.hj) qcAdd('heal'); }); return r; }; });
/* хүч сул бол дайрахын өмнө анхааруулна (дэлхийн улс, дээрэмчдийн бааз, эхний Татар) */
function weakAsk(pw, p, go){ ok(function(){ dxAsk('⚠ <b>Хүч хүрэлцэхгүй байна</b><br>Таны хүч ' + fm(pw) + ' · ' + (p == null ? 'Дайсан чамаас хүчтэй байж магадгүй. Эхлээд тагна.' : 'Дайсны хүч ' + fm(p)) + '<br><span class="sm">Эхлээд цэргээ сургаж, зэргийг нь ахиул (Цэргийн хуаран).</span>', 'Тэгсэн ч дайрах', go, 'Болих'); }); }
ok(function(){ var _w2 = wmSend; wmSend = function(id){ var me = this, a = arguments, e = null; ok(function(){ e = wmEnt(id); });
  if(!W.__q3ok && e && (e.t === 'kingdom' || e.t === 'camp')){ var p = 0, pw = 0; ok(function(){ p = e.t === 'kingdom' ? wmPw(e) : (typeof campPw === 'function' ? campPw(e) : e.p); pw = totalPower(); });
    if(p > 0 && pw < p * 0.8){ weakAsk(pw, tgSc(e) ? p : null, function(){ W.__q3ok = 1; try{ _w2.apply(me, a); } finally { W.__q3ok = 0; } }); return; } }
  return _w2.apply(this, arguments); }; });
W.q3Tat = function(){ var p = 120, pw = 0; ok(function(){ p = ENEMIES[0].p; pw = totalPower(); }); var go = function(){ ok(function(){ if(dnUse()){ closeM(); startBattle(0); } }); };
  if(pw < p * 0.8) weakAsk(pw, p, go); else go(); };
ok(function(){ var _mc = modalContent; modalContent = function(k){ var h = _mc.apply(this, arguments); if(k === 'dain' && typeof h === 'string') h = h.split('if(dnUse()){closeM();startBattle(0)}').join('q3Tat()'); return h; }; });
/* цехийн «Хураах» ч «нөөц хураах» даалгаварт тоологдоно */
ok(function(){ var _cp = collectProd; collectProd = function(k){ var n = 0; ok(function(){ n = (S.proc[k] && S.proc[k].ready) || 0; }); var r = _cp.apply(this, arguments);
  ok(function(){ var m = (S.proc[k] && S.proc[k].ready) || 0; if(n >= 1 && m < n) qh('col', Math.floor(n - m)); }); return r; }; });

/* ---------- өдрийн даалгаврын «Очих» ---------- */
ok(function(){ var _dg = W.dqGo; W.dqGo = function(k){ var m = {col:GO.col, ord:GO.ord, up:GO.up, win:function(){ GO.dain(Math.min(6, S.won || 0)); }, sell:GO.sell, nd:GO.nd};
  if(m[k]){ ok(m[k]); return; } if(_dg) return _dg.apply(this, arguments); }; });


/* ---------- v2: ХҮЧИНД ТААРАХ ДАЙСАН (дэлхийн газрын зураг) ---------- */
function myPw(){ var p = 0; ok(function(){ p = totalPower(); }); return p; }
function entPw(e){ var p = e.p || 0; ok(function(){ p = e.t === 'kingdom' ? wmPw(e) : (e.t === 'camp' && typeof campPw === 'function' ? campPw(e) : e.p); }); return p || 0; }
function tgEnts(){ var a = []; ok(function(){ var D = wmGen(); a = D.ks.concat(D.camps); }); return a; }
function tgName(e){ return e.t === 'kingdom' ? e.n + ' улс' : 'Дээрэмчдийн бааз Lv' + e.lv; }
function tgPick(ex, minP){ if(!wOpen()) return null; var pw = myPw(), L = tgEnts().filter(function(e){ var cd = 0; ok(function(){ cd = wmCd(e.id); }); return !cd && e.id !== ex; });
  if(!L.length) return null; L.forEach(function(e){ e._p = entPw(e); });
  var fit = L.filter(function(e){ return e._p <= pw * 0.95; }).sort(function(a, b){ return b._p - a._p; });
  var isNew = function(e){ var w = 0; ok(function(){ w = wmSt().st['w' + e.id] || 0; }); return e.t === 'kingdom' && !w; };
  var e = null;
  /* ялсны дараа: өмнөхөөсөө арай хүчтэйг (хүчинд таарвал), эзлээгүй улсыг түрүүлж */
  if(minP){ var up = fit.filter(function(x){ return x._p > minP; }).sort(function(a, b){ return a._p - b._p; }); e = up.filter(isNew)[0] || up[0] || null; }
  if(!e) e = fit.filter(isNew)[0] || fit[0] || L.sort(function(a, b){ return a._p - b._p; })[0];
  var w0 = 0; ok(function(){ w0 = wmSt().st['w' + e.id] || 0; });
  return {id:e.id, w0:w0, t0:Date.now(), p:e._p}; }
function tgEnt(){ var q = Q(), t = q.tg; if(!t){ if(!wOpen()) return null; t = q.tg = tgPick(); if(!t) return null; } var e = null; ok(function(){ e = wmEnt(t.id); }); if(!e){ q.tg = tgPick(); return null; } return {t:t, e:e}; }
function tgDone(x){ var st = {}; ok(function(){ st = wmSt().st; }); if(x.e.t === 'kingdom') return (st['w' + x.e.id] || 0) > x.t.w0; return (st[x.e.id] || 0) > x.t.t0; }
function tgRew(){ return rw(Math.max(2, G()), 1.2, {t1:1}); }
function tgOn(){ return wOpen() && heroN() > 0 && lb('hureo') > 0; }
W.q3TGo = function(){ ok(function(){ var x = tgEnt(); if(!x) return; cls(); om('wmap');
  var n = 0, hit = 0; (function step(){ var c = document.getElementById('wmc'), on = false; ok(function(){ on = !!(c && WMV && WMV.on); });
    if(on){ ok(function(){ WMV.z = 0.7; WMV.x = x.e.x - c.clientWidth / WMV.z / 2; WMV.y = x.e.y - c.clientHeight / WMV.z / 2; wmClamp(); WMS = x.e.id; wmSheet(); }); if(++hit >= 3) return; }
    if(++n < 30) setTimeout(step, hit ? 400 : 150); })(); }); };
W.q3TClaim = function(){ ok(function(){ var x = tgEnt(); if(!x || !tgDone(x)) return; var r = balR(tgRew()); give(r); ok(function(){ addXP(12 + G()); });
  var q = Q(); q.tgn = (q.tgn || 0) + 1; q.tg = tgPick(x.e.id, x.t.p || entPw(x.e)); sayQ('✅ ' + tgName(x.e) + ' ялагдлаа · ' + rwTxt(r)); ok(function(){ sfx('win'); }); ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ fillM(); }); }); };
W.q3TNew = function(){ ok(function(){ var q = Q(), x = tgEnt(); q.tg = tgPick(x ? x.e.id : null); fillM(); }); };
function tgRdy(){ if(!tgOn()) return 0; var x = tgEnt(); return x && tgDone(x) ? 1 : 0; }
function tgSc(e){ var r = false; ok(function(){ r = wmScouted(e); }); return r; }   /* тагнаагүй дайсны хүчийг харуулахгүй */
function tgHTML(){ if(!tgOn()) return ''; var x = tgEnt(); if(!x) return ''; var dn = tgDone(x), p = entPw(x.e), pw = myPw(), r = balR(tgRew());
  if(!dn && (troops() < 100 || pw < p * 0.8)) return '<div class="card" style="border:1px solid #ff9a7a"><div class="row" style="align-items:center;gap:8px"><div style="font-size:26px">🛡</div><div style="flex:1;min-width:0">' +
    '<div class="sm" style="color:#ffb59a;font-weight:800">ТОХИРОХ ДАЙСАН</div><b>Эхлээд цэргээ бэлд</b><div class="sm">Таны хүч ' + fm(pw) + (troops() < 100 ? ' · цэрэг ' + fm(troops()) + '/100' : ' · тохирох дайсан чамаас хүчтэй байна') + '. Цэрэг сургаж, зэргийг нь ахиулаарай.</div></div></div>' +
    '<button class="btn red" style="width:100%;margin-top:6px" onclick="q3SGo(\'trp\')">Очих ›</button></div>';
  return '<div class="card" style="border:1px solid #c9972b"><div class="row" style="align-items:center;gap:8px"><div style="font-size:26px">🎯</div><div style="flex:1;min-width:0">' +
    '<div class="sm" style="color:#ffd770;font-weight:800">ТОХИРОХ ДАЙСАН' + (Q().tgn ? ' · ' + Q().tgn + ' ялсан' : '') + '</div><b>' + esc(tgName(x.e)) + '</b>' +
    '<div class="sm">' + (tgSc(x.e) ? 'Хүч ' + fm(p) + ' · Таны хүч <b style="color:' + (pw >= p ? '#8fe07a' : '#ff9a8a') + '">' + fm(pw) + '</b>' : '🔒 Хүч: тагнаж мэднэ · Таны хүч <b>' + fm(pw) + '</b>') + '</div><div class="sm">🎁 ' + rwTxt(r) + '</div></div></div>' +
    (dn ? '<button class="btn" style="width:100%;margin-top:6px" onclick="q3TClaim()">🎁 Шагнал авах</button>' :
      '<div style="display:flex;gap:6px;margin-top:6px"><button class="btn red" style="flex:2" onclick="q3TGo()">Очих ›</button><button class="btn" style="flex:1;background:#5b3d1e" onclick="q3TNew()">↻ Өөр</button></div>') + '</div>'; }

/* ---------- v2: ТҮҮХЭН АЯН — нэг удаад нэг бүлэг ---------- */
function cN(){ var n = 14; ok(function(){ n = CAMP.length; }); return n; }
function cCur(){ var q = Q(); q.cc = q.cc || {}; for(var i = 0; i < cN(); i++) if(!q.cc[i]) return i; return -1; }
function cJoined(ci){ var r = false; ok(function(){ r = !!(S.camp && S.camp.join && S.camp.join[ci]); }); return r; }
function cOn(){ return heroN() > 0 && lb('hureo') > 0 && cCur() >= 0; }
function cRew(ci){ return rw(Math.max(2, G()), 1 + 0.08 * ci, {t1:1 + Math.floor(ci / 4)}); }
W.q3CGo = function(){ ok(function(){ var ci = cCur(); if(ci < 0) return; cls(); var op = false; ok(function(){ op = chOpen(ci); }); if(op) om('cmap:' + ci); else om('camp'); }); };
W.q3CClaim = function(){ ok(function(){ var ci = cCur(); if(ci < 0 || !cJoined(ci)) return; var r = balR(cRew(ci)); give(r); Q().cc[ci] = 1; ok(function(){ addXP(15 + 2 * ci); });
  sayQ('✅ Түүхэн аян ' + (ci + 1) + '-р бүлэг · ' + rwTxt(r)); ok(function(){ sfx('win'); }); ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ fillM(); }); }); };
function cRdy(){ if(!cOn()) return 0; var ci = cCur(); return cJoined(ci) ? 1 : 0; }
function cHTML(){ if(!cOn()) return ''; var ci = cCur(), t = {}, n = 0, sn = 5; ok(function(){ t = CAMP[ci]; n = chDoneN(ci); sn = CSN(ci); }); var dn = cJoined(ci), r = balR(cRew(ci));
  return '<div class="card" style="border:1px solid #9b7bd6"><div class="row" style="align-items:center;gap:8px"><div style="font-size:26px">📜</div><div style="flex:1;min-width:0">' +
    '<div class="sm" style="color:#c9b0ff;font-weight:800">ТҮҮХЭН АЯН · ' + (ci + 1) + '/' + cN() + '-р бүлэг</div><b>' + esc((t && t.n) || '') + ' аймгийг нэгтгэх</b>' +
    bar(dn ? sn : n, sn) + '<div class="sm">Тулаан ' + (dn ? sn : n) + '/' + sn + ' · 🎁 ' + rwTxt(r) + '</div></div></div>' +
    (dn ? '<button class="btn" style="width:100%;margin-top:6px" onclick="q3CClaim()">🎁 Шагнал авах</button>' : '<button class="btn red" style="width:100%;margin-top:6px" onclick="q3CGo()">Очих ›</button>') + '</div>'; }
W.q3Extra = function(){ var x = tgEnt(); return {tg:x ? {id:x.e.id, n:tgName(x.e), done:tgDone(x)} : null, tgOn:tgOn(), ci:cCur(), cOn:cOn(), cRdy:cRdy()}; };

/* ---------- зурах ---------- */
var QT = null;
function bar(v, g){ var p = Math.max(0, Math.min(100, Math.round(100 * v / Math.max(1, g)))); return '<div class="q3bar"><i style="width:' + p + '%"></i></div>'; }
function subOf(q){ var s = '';
  ok(function(){
    if(q.ty === 'b' && lb(q.k) < 1){ var r = req(q.k); if(G() < r) s = '🔒 Гол гэр Lv' + r + ' хэрэгтэй'; else if(S.sites && S.sites[q.k]) s = '🔨 Барьж байна'; }
    else if(q.ty === 'b' && S.upg && S.upg[q.k]) s = '🔨 Сайжирч байна';
    else if(q.ty === 'g' && G() < q.g){ var low = gerLow(); if(S.upg && S.upg.ger) s = '🔨 Гол гэр сайжирч байна'; else if(low.length) s = 'Эхлээд ' + low.length + ' барилгыг Lv' + G() + ' болго'; }
  }); return s; }
function mainHTML(){ var c = mainCur();
  if(!c) return '<div class="card q3m"><div class="k">ГОЛ ДААЛГАВАР</div><div class="t">🎉 Бүх гол даалгавар дууслаа!</div><div class="s">Нэмэлт даалгавраа хийгээрэй.</div></div>';
  var q = c.q, v = val(q), dn = v >= q.g, r = balR(rewOf(q)), s = dn ? '' : subOf(q), L = mainList(), nx = [];
  for(var i = c.n + 1; i < L.length && nx.length < 2; i++) if(!Q().mc[L[i].id] && avl(L[i])) nx.push(L[i].t);
  var dnN = MAIN.filter(function(x){ return Q().mc[x.id]; }).length;
  return '<div class="card q3m"><div class="k">🎯 ГОЛ ДААЛГАВАР · ' + (dnN + 1) + '/' + c.all + '</div>' +
    '<div class="t">' + esc(q.t) + '</div>' + (s ? '<div class="s">' + esc(s) + '</div>' : '') +
    bar(Math.min(v, q.g), q.g) + '<div class="q3pn"><span>Явц</span><b>' + fm(Math.min(v, q.g)) + '/' + fm(q.g) + '</b></div>' +
    '<div class="q3rw">🎁 <b>' + rwTxt(r) + '</b></div>' +
    (dn ? '<button class="btn q3big" onclick="q3Claim()">🎁 Шагнал авах</button>' : '<button class="btn q3big" onclick="q3Go()">Очих ›</button>') + '</div>' +
    (nx.length ? '<div class="q3nx">Дараа нь: ' + nx.map(esc).join(' · ') + '</div>' : ''); }
function sideRows(){ var rd = [], go = [], lk = 0, lkL = 99, done = 0;
  SIDE.forEach(function(s){ var i = Q().sc[s.id] || 0; if(i >= s.T.length){ done++; return; }
    if(s.show && !s.show()){ return; }
    if(G() < s.u){ lk++; lkL = Math.min(lkL, s.u); return; }
    var g = sideGoal(s, i), v = 0; ok(function(){ v = +s.v() || 0; }); var dn = v >= g, r = balR(sideRew(s, i));
    var h = '<div class="q3r' + (dn ? ' dn' : '') + '"><div class="ic">' + s.ic + '</div><div class="bd"><div class="tt">' + esc(s.t(g)) + '</div>' +
      '<div class="sm2">' + fm(Math.min(v, g)) + '/' + fm(g) + ' · ' + rwTxt(r) + '</div>' + bar(Math.min(v, g), g) + '</div>' +
      (dn ? '<button class="btn" onclick="q3SClaim(\'' + s.id + '\')">🎁 Авах</button>' : '<button class="btn red" onclick="q3SGo(\'' + s.id + '\')">Очих ›</button>') + '</div>';
    (dn ? rd : go).push({c:s.c, h:h}); });
  var h = '<div class="card"><h3>📋 Нэмэлт даалгавар</h3><div class="sm">Дуртай дарааллаараа хий. Шат бүрт шагнал.</div>';
  if(rd.length) h += '<div class="q3h">🎁 Шагнал авах (' + rd.length + ')</div>' + rd.map(function(x){ return x.h; }).join('');
  var lastC = '';
  go.forEach(function(x){ if(x.c !== lastC){ h += '<div class="q3h">' + x.c + '</div>'; lastC = x.c; } h += x.h; });
  if(lk) h += '<div class="q3lk">🔒 ' + lk + ' даалгавар Гол гэр Lv' + lkL + '-аас нээгдэнэ</div>';
  return h + '</div>'; }
function sideRdy(){ var n = 0; SIDE.forEach(function(s){ var i = Q().sc[s.id] || 0; if(i >= s.T.length || G() < s.u || (s.show && !s.show())) return; var v = 0; ok(function(){ v = +s.v() || 0; }); if(v >= sideGoal(s, i)) n++; }); return n; }
function mainRdy(){ var c = mainCur(); return c && val(c.q) >= c.q.g ? 1 : 0; }

/* хуучин цонхноос өдөр, 7 хоног, бусад картыг авна */
function oldCards(){ var h = '';
  ok(function(){ var _fm = fillM; fillM = function(){}; try{ W.qwTab && W.qwTab('dq'); } finally { fillM = _fm; } h = PREV(); });
  var i = h.indexOf('<div class="card"'); if(i < 0) return {}; h = h.slice(i);
  var parts = h.split('<div class="card').filter(function(x){ return x.length; }).map(function(x){ return '<div class="card' + x; });
  var o = {d:'', x:'', w:'', nn:'', reg:'', inv:'', misc:''};
  parts.forEach(function(p){
    if(p.indexOf('Өдрийн даалгавар</h3>') >= 0) o.d += p;
    else if(p.indexOf('Өдрийн нэмэлт даалгавар') >= 0) o.x += p;
    else if(p.indexOf('7 хоногийн даалгавар') >= 0) o.w += p;
    else if(p.indexOf('Шинэ нутаг') >= 0) o.nn += p;
    else if(p.indexOf('Бүртгүүлэх') >= 0) o.reg += p;
    else if(p.indexOf('Найзаа урь') >= 0) o.inv += p;
    else o.misc += p; });
  return o; }
function cntBtn(h, re){ var m = h.match(re); return m ? m.length : 0; }
var PREV = questsHTML;
questsHTML = function(){
  var o = {}; try{ o = oldCards(); }catch(e){ o = {}; }
  try{ mig();
    var dR = cntBtn((o.d || '') + (o.x || ''), /<button class="btn"\s+onclick="(dqClaim|x2Claim\('d'|dqBox|x2Box\('d')/g),
        wR = cntBtn(o.w || '', /<button class="btn"\s+onclick="(x2Claim\('w'|x2Box\('w')/g),
        mR = mainRdy() + sideRdy() + tgRdy() + cRdy();
    if(!QT) QT = mR ? 'q' : dR ? 'd' : wR ? 'w' : 'q';
    var b = function(k, n, c){ return '<button class="' + (QT === k ? 'on' : '') + '" onclick="q3Tab(\'' + k + '\')">' + n + (c ? '<i>' + c + '</i>' : '') + '</button>'; };
    var h = '<h2>Даалгавар</h2><div class="q3tabs">' + b('q', '🎯 Даалгавар', mR) + b('d', '📅 Өдөр', dR) + b('w', '🏆 7 хоног', wR) + '</div>';
    if(QT === 'd') h += (o.d || '') + (o.x || '');
    else if(QT === 'w') h += (o.w || '');
    else { h += mainHTML() + cHTML() + tgHTML();
      if(Q().old && !Q().oldSeen) h += '<div class="sm" style="margin:-2px 2px 8px;color:#9fe08a">✅ Өмнө хийсэн даалгаврууд хийгдсэнээр тооцогдлоо.</div>';
      var nn = o.nn || ''; if(nn){ if(G() < 15 && !S.nn) nn = ''; else { var c0 = mainCur(), all = MAIN.length, dn = 0; for(var id in Q().mc) dn++; nn = nn.replace(/(✅|⬜) Бүлэг \d+\/\d+/, (c0 ? '⬜' : '✅') + ' Гол даалгавар ' + Math.min(dn, all) + '/' + all); } }
      h += sideRows() + (o.reg || '') + nn + (o.misc || ''); }
    return h;
  }catch(e){ ok(function(){ console.warn('[qst] render', e); }); return PREV.apply(this, arguments); } };
ok(function(){ var _om = openM; openM = function(k){ if(k === 'quests' && cur !== 'quests'){ QT = null; ok(function(){ if(S.q3 && S.q3.old && !S.q3.oldSeen) setTimeout(function(){ ok(function(){ S.q3.oldSeen = 1; }); }, 4000); }); } return _om.apply(this, arguments); }; });

/* улаан тэмдэг: хуучин бүлгийн оронд шинэ гол + нэмэлт */
ok(function(){ var _qb = qBadge; qBadge = function(){ var n = 0; ok(function(){ n = _qb.apply(this, arguments); var c = chCur(); if(c && chDone(c)) n--; }); ok(function(){ mig(); n += mainRdy() + sideRdy() + tgRdy() + cRdy(); }); return Math.max(0, n); }; });

/* ---------- газрын зураг дээрх мөр ---------- */
var LH = '';
function upLine(force){ ok(function(){
  var el = document.getElementById('q3line'); if(!el){ el = document.createElement('div'); el.id = 'q3line'; el.setAttribute('onclick', "openM('quests')"); document.body.appendChild(el); }
  var hud = document.getElementById('res'), md = document.getElementById('modal');
  var on = S && S.bld && hud && hud.getClientRects().length && !document.body.classList.contains('decOn') && !(md && /flex/.test(md.style.display)) && !document.getElementById('upw5');
  var jf0 = document.getElementById('jfeed'); if(!jf0 || jf0.style.display === 'none' || !jf0.style.display) on = false; /* чатын самбартай ХАМТ гарч, хамт нуугдана */
  el.style.display = on ? 'flex' : 'none'; if(!on) return;
  mig(); var c = mainCur(), n = 0; ok(function(){ n = qBadge(); });
  var ic = '🎯', tx = 'Даалгавар', pg = '', rdy = false;
  if(c){ var v = val(c.q); tx = c.q.t; pg = fm(Math.min(v, c.q.g)) + '/' + fm(c.q.g); if(v >= c.q.g){ ic = '🎁'; rdy = true; pg = 'Шагнал авах!'; } }
  var html = '<span class="ic">' + ic + '</span><span class="tx">' + esc(tx) + (pg ? '<br><span class="pg">' + pg + '</span>' : '') + '</span>' + (n ? '<i>' + n + '</i>' : '');
  if(force || LH !== html){ LH = html; el.innerHTML = html; }
  el.classList.toggle('rdy', rdy); el.classList.toggle('lg', String(tx).length > 21);
  var lim = W.innerHeight; ok(function(){ var jf = document.getElementById('jfeed'), mn = document.getElementById('menu');
    if(jf && jf.style.display !== 'none' && jf.getClientRects().length) lim = Math.min(lim, jf.getBoundingClientRect().top);
    if(mn && mn.getClientRects().length) lim = Math.min(lim, mn.getBoundingClientRect().top); });
  el.style.top = Math.round(lim - (el.offsetHeight || 73) - 2) + 'px'; }); }
W.q3Up = upLine;
setInterval(function(){ upLine(0); }, 1500);
setInterval(function(){ ok(mig); }, 2000);
})();
