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


/* ================= БҮТЭН ДЭЛГЭЦТЭЙ «ДААЛГАВАР» (2026-12-24) =================
   Нэг том «Одоо үүнийг хий» карт (алхам алхмаар), бэлэн шагнал дээр, бусад нь доор. Зөвхөн дэлгэц, дүрэм хуучнаараа.
   Унтраах: localStorage dxx_qshoff=1 (хуучин жижиг цонх). */
var OFF = false; ok(function(){ OFF = localStorage.getItem('dxx_qshoff') === '1'; });
var MORE = 0, last9 = '', on9 = false, hb = function(n){ return 'url(hf/hb/' + n + '.webp?v=1)'; }, IF = 'Inter,system-ui,sans-serif', GF = 'Georgia,"Times New Roman",serif';
var WH = {met:'Тосгонд явж буй Мөнлиг өвгөнийг дар', honi5:'Мал цонхонд хонин дээрх зоосны товчийг дар', hro:'Баатар дуудах цонхонд нэг баатар дууд', tat:'Дайн цонхны «Аймгийн дайн»-д дайр', win:'Дайн цонхны аль нэг тулаанд ял',
  sell:'Зарах цонхонд бараагаа зар', ord:'Захиалгын самбарт бараагаа хүргэ', trp:'Цэргийн хуаранд цэрэг сурга', tup1:'Цэргийн зэргийг сонгоод «Сайжруулах» дар', gear:'Дархны газарт зэвсэг, хуягаа сайжруул', wsq:'Цех рүүгээ ороод захиалга өг',
  rs:'Судалгааны цонхонд нэгийг сонгоод эхлүүл', nd:'Наадмын аль нэг тоглоомыг тогло', hlv:'Баатрын сургуульд баатраа суулга', heal1:'Эмчийн гэрт «Эдгээх» дар', clan1:'Клан сонгоод элсэх хүсэлт явуул', ta:'3v3 аренд орж тулалд',
  wm:'Дэлхийн зурагт дайснаа сонгоод цуваа илгээ', wk:'Дэлхийн зурагт улс сонгоод дайр', herem1:'Хэрмийн цонхонд «Барих» дар', hst:'Баатар цонхонд одыг нь нэм', camp:'Түүхэн аяны бүлгээ дуусга', herd:'Мал цонхонд мал худалдаж ав', col:'Барилга, мал дээр гарсан бөмбөлгийг дар', up:'Аль нэг барилгаа сайжруул'};
var WM = {hero1:'hro', tat1:'tat', won:'tat', sell1:'sell', ord1:'ord', trp20:'trp', trp100:'trp', trp300:'trp', gear1:'gear', wsq1:'wsq', res1:'rs', nd1:'nd', sch1:'hlv', hlv5:'hlv', hlv10:'hlv', ta1:'ta', wm1:'wm'};
function wh(id){ return WH[id] || WH[WM[id]] || ''; }
var DI = {col:'🧺', ord:'📦', up:'🔨', win:'⚔', sell:'💰', nd:'🏇'};
function bimg(k){ var r = ''; ok(function(){ var d = bdims0(k, Math.max(1, lb(k))), s = d && d.spr; r = (SPRDATA[s] && SPRDATA[s][0]) || (SPR[s] && SPR[s].img && SPR[s].img.src) || ''; }); return r; }
function chips(r){ var o = ''; for(var k in r){ if(!r[k]) continue; o += '<span>' + (ITN[k] ? ITN[k] + ' ×' + r[k] : (RN[k] || '') + ' ' + fm(r[k])) + '</span>'; } return '<div class="cp">' + o + '</div>'; }
function pbar(v, g){ var p = Math.max(0, Math.min(100, 100 * v / Math.max(1, g))); return '<div class="pb"><i style="width:' + p + '%"></i><b>' + fm(v) + ' / ' + fm(g) + '</b></div>'; }
function steps(q){ var B = '<b>', E = '</b>';
  if(q.ty === 'g' || (q.ty === 'b' && lb(q.k) >= 1 && lb(q.k) >= G() && G() < q.g)){
    if(S.upg && S.upg.ger) return ['Гол гэр сайжирч байна. Дуусахыг хүлээ', 'Дуусмагц энд ирж шагналаа ав'];
    var low = []; ok(function(){ low = gerLow(); });
    if(low.length){ low.sort(function(a, b){ return lb(a) - lb(b); }); var a = low.slice(0, 3).map(NM).join(', ') + (low.length > 3 ? ' гэх мэт ' + low.length + ' барилгыг' : '-г');
      return ['Эхлээд ' + B + esc(a) + E + ' Lv ' + G() + ' болго', 'Дараа нь ' + B + 'Гол гэр' + E + 'ээ сайжруул', 'Энд ирж шагналаа ав']; }
    return ['Доорх товчийг дар, ' + B + 'Гол гэр' + E + ' нээгдэнэ', B + '«Сайжруулах»' + E + ' товчийг дар', 'Дуусмагц энд ирж шагналаа ав']; }
  if(q.ty === 'b'){ var n = B + esc(NM(q.k)) + E;
    if(lb(q.k) < 1){ if(G() < req(q.k)) return ['Эхлээд ' + B + 'Гол гэр' + E + 'ээ Lv ' + req(q.k) + ' болго', 'Дараа нь ' + n + ' барина'];
      if(S.sites && S.sites[q.k]) return ['Ажилчин ' + n + ' барьж байна. Түр хүлээ', 'Дуусмагц энд ирж шагналаа ав'];
      return ['Доорх товчийг дараад ' + B + '«Барих»' + E + ' дар', 'Газраа сонгоод ' + B + '«Тавих»' + E + ' дар', 'Баригдмагц энд ирж шагналаа ав']; }
    if(S.upg && S.upg[q.k]) return [n + ' сайжирч байна. Дуусахыг хүлээ', 'Дуусмагц энд ирж шагналаа ав'];
    return ['Доорх товчийг дар, ' + n + ' нээгдэнэ', B + '«Сайжруулах»' + E + ' товчийг дар', 'Дуусмагц энд ирж шагналаа ав']; }
  return ['Доорх товчийг дар', wh(q.id) || 'Даалгавраа биелүүл', 'Энд ирж шагналаа ав']; }
function mainCard(R){ var c = mainCur();
  if(!c) return '<div class="mc"><div class="kk">Гол даалгавар</div><h2>Бүх гол даалгавар дууслаа!</h2><p>Доорх нэмэлт даалгавруудаа хийгээрэй.</p></div>';
  var q = c.q, v = Math.min(val(q), q.g), dn = v >= q.g, im = bimg(q.ty === 'g' ? 'ger' : q.k || ({hero1:'hureo', trp20:'hureo', trp100:'hureo', trp300:'hureo', tup1:'hureo', gear1:'smith', ord1:'orders', sch1:'school', hlv5:'school', hlv10:'school', heal1:'healer', honi5:'hashaa'})[q.id] || 'ger');
  var n = MAIN.filter(function(x){ return Q().mc[x.id]; }).length, L = mainList(), nx = ''; for(var i = c.n + 1; i < L.length && !nx; i++) if(!Q().mc[L[i].id] && avl(L[i])) nx = L[i].t;
  if(dn) R.push(W.q3Claim);
  return '<div class="mc' + (dn ? ' ok' : '') + '"><div class="kk">' + (dn ? 'Даалгавар биеллээ!' : 'Одоо үүнийг хий') + '<small>' + (n + 1) + ' / ' + c.all + '</small></div>' +
    '<div class="mt">' + '<div class="im">' + (im ? '<img src="' + im + '" alt="">' : /honi|hashaa/.test(q.id) ? '<span>🐑</span>' : '<img src="hf/gh/t_dq.webp?v=1" alt="">') + '</div>' + '<div><h2>' + esc(q.t) + '</h2>' + pbar(v, q.g) + '</div></div>' +
    (dn ? '' : '<ol>' + steps(q).map(function(x){ return '<li><span>' + x + '</span></li>'; }).join('') + '</ol>') +
    '<div class="q9rl">Шагнал</div>' + chips(balR(rewOf(q))) +
    (dn ? '<button class="b gb" onclick="q3Claim()">Шагналаа авах</button>' : '<button class="b gb" onclick="q3Go()">' + (/байна/.test(steps(q)[0]) ? 'Явцыг харах ›' : 'Хийх газар руу очих ›') + '</button>') +
    (nx ? '<div class="nx">Дараагийнх: ' + esc(nx) + '</div>' : '') + '</div>'; }
function rowH(ic, t, w, v, g, rw9, act, dn, ex){ return '<div class="rr' + (dn ? ' ok' : '') + '"><div class="ic">' + ic + '</div><div class="bd"><h3>' + t + '</h3>' + (w && !dn ? '<p>' + w + '</p>' : '') + (g ? pbar(Math.min(v, g), g) : '') + rw9 + (ex || '') + '</div><button class="b' + (dn ? '' : ' go') + '" onclick="' + act + '">' + (dn ? 'Авах' : 'Очих ›') + '</button></div>'; }
function tabQ(R, o){ var rd = [], go = [], lk = 0, lkL = 99, h = mainCard(R);
  if(cOn()){ var ci = cCur(), t = {}, n = 0, sn = 5; ok(function(){ t = CAMP[ci]; n = chDoneN(ci); sn = CSN(ci); }); var cd = cJoined(ci); if(cd) R.push(W.q3CClaim);
    (cd ? rd : go).push({p:2, h:rowH('<img src="hf/ay/f' + (ci + 1) + '.webp" alt="">', 'Түүхэн аян: ' + esc((t && t.n) || ''), (ci + 1) + '-р бүлгийн ' + sn + ' тулаанд ял', cd ? sn : n, sn, chips(balR(cRew(ci))), cd ? 'q3CClaim()' : 'q3CGo()', cd)}); }
  if(tgOn()){ var x = tgEnt(); if(x){ var dn = tgDone(x), p = entPw(x.e), pw = myPw(); if(dn) R.push(W.q3TClaim);
    if(!dn && (troops() < 100 || pw < p * 0.8)) go.push({p:1.5, h:rowH('🛡', 'Цэргээ бэлд', 'Дэлхийн дайнд гарахын тулд цэрэг сургаж, хүчээ өсгө', Math.min(100, troops()), 100, '', "q3SGo('trp')")});
    else (dn ? rd : go).push({p:1.5, h:rowH('🎯', esc(tgName(x.e)) + ' дайрах', (tgSc(x.e) ? 'Дайсны хүч ' + fm(p) : 'Дайсны хүчийг тагнаж мэднэ') + ' · Таны хүч ' + fm(pw), 0, 0, chips(balR(tgRew())), dn ? 'q3TClaim()' : 'q3TGo()', dn, dn ? '' : '<u onclick="q3TNew()">Өөр дайсан сонгох</u>')}); } }
  SIDE.forEach(function(s){ var i = Q().sc[s.id] || 0; if(i >= s.T.length || (s.show && !s.show())) return; if(G() < s.u){ lk++; lkL = Math.min(lkL, s.u); return; }
    var g = sideGoal(s, i), v = 0; ok(function(){ v = +s.v() || 0; }); var dn = v >= g; if(dn) R.push(function(){ W.q3SClaim(s.id); });
    (dn ? rd : go).push({p:v / g, h:rowH(s.ic, esc(s.t(g)), wh(s.id), v, g, chips(balR(sideRew(s, i))), "q3S" + (dn ? 'Claim' : 'Go') + "('" + s.id + "')", dn)}); });
  if(rd.length) h += '<div class="hh">Шагнал чинь бэлэн<small>' + rd.length + '</small></div>' + rd.map(function(z){ return z.h; }).join('');
  go.sort(function(a, b){ return b.p - a.p; }); var A = go.slice(0, 4), B = go.slice(4);
  if(A.length) h += '<div class="hh">Бас хийж болно</div>' + A.map(function(z){ return z.h; }).join('');
  if(B.length) h += '<button class="mo" onclick="q3More()">' + (MORE ? 'Хураах ▴' : 'Бусад ' + B.length + ' даалгаврыг харах ▾') + '</button>' + (MORE ? B.map(function(z){ return z.h; }).join('') : '');
  if(lk && (MORE || !B.length)) h += '<div class="nt">Гол гэр Lv ' + lkL + '-аас өөр ' + lk + ' даалгавар нээгдэнэ</div>';
  var nn = o.nn || ''; if(nn){ if(G() < 15 && !S.nn) nn = ''; else { var c0 = mainCur(), dc = 0; for(var id in Q().mc) dc++; nn = nn.replace(/(✅|⬜) Бүлэг \d+\/\d+/, (c0 ? '⬜' : '✅') + ' Гол даалгавар ' + Math.min(dc, MAIN.length) + '/' + MAIN.length); } }
  var ex = (o.reg || '') + nn + (o.misc || ''); if(ex) h += '<div class="old">' + ex + '</div>';
  return h; }
/* өдөр, 7 хоног: хуучин картын мөрүүдийг уншиж шинэ загвараар гаргана */
function tabOld(src, R, note){ var t = document.createElement('template'); t.innerHTML = src; var h = '<div class="nt">' + note + '</div>', left = [];
  [].forEach.call(t.content.querySelectorAll('.card'), function(c, ci){ var a = [], n = 0, m = 0;
    [].forEach.call(c.querySelectorAll('.row'), function(r){ var g = r.querySelector('[onclick^="dqGo("]'), b = r.querySelector('button'); if(!g) return; m++;
      var k = (g.getAttribute('onclick').match(/'(\w+)'/) || [])[1] || '', sm = g.querySelector('.sm'), pg = sm ? sm.textContent.replace(/,/g, '').split('/') : [0, 1], tt = g.textContent.replace(sm ? sm.textContent : '', '').replace(/›/, '').trim(), oc = b ? b.getAttribute('onclick') : '', rdy = b && !b.disabled, rw9 = b ? '<div class="cp"><span>' + esc(b.textContent.trim()) + '</span></div>' : '';
      if(!b) n++; if(rdy) R.push(function(){ (new Function(oc))(); });
      var row = b ? rowH(DI[k] || '📜', esc(tt), wh(k), +pg[0] || 0, +pg[1] || 1, rw9, (rdy ? oc : "dqGo('" + k + "')").replace(/"/g, '&quot;'), rdy) : '<div class="rr dn"><div class="ic">' + (DI[k] || '📜') + '</div><div class="bd"><h3>' + esc(tt) + '</h3></div><em>✓ Авсан</em></div>';
      a.push({p:b ? (rdy ? 0 : 1) : 2, h:row}); });
    if(!a.length) return; a.sort(function(x, y){ return x.p - y.p; });
    var bx = c.querySelector('[onclick*="Box("]'), opened = /Сав нээгдсэн|сав нээгдсэн/.test(c.textContent), rb = bx && !bx.disabled; if(rb) R.push(function(){ (new Function(bx.getAttribute('onclick')))(); });
    h += '<div class="hh">' + (c.textContent.indexOf('7 хоногийн') >= 0 ? '7 хоногийн даалгавар' : ci ? 'Нэмэлт 3 даалгавар' : 'Өнөөдрийн 5 даалгавар') + '<small>' + n + ' / ' + m + '</small></div>' +
      '<div class="rr bx' + (rb ? ' ok' : '') + '"><div class="ic"><img src="hf/gh/chest.webp?v=1" alt=""></div><div class="bd"><h3>Шагналын авдар</h3><p>' + (opened ? 'Авдраа нээсэн байна' : rb ? 'Бүгдийг хийлээ! Авдраа нээ' : 'Доорх ' + m + ' даалгаврыг бүгдийг хийж, шагналыг нь авбал нээгдэнэ') + '</p>' + pbar(n, m) + '</div>' + (rb ? '<button class="b" onclick="' + bx.getAttribute('onclick').replace(/"/g, '&quot;') + '">Нээх</button>' : opened ? '<em>✓ Нээсэн</em>' : '') + '</div>' +
      a.map(function(z){ return z.h; }).join(''); });
  return h; }
var RD = [];
function build9(){ var o = {}; try{ o = oldCards(); }catch(e){} mig(); var R = {q:[], d:[], w:[]}, H = {};
  H.q = tabQ(R.q, o); H.d = tabOld((o.d || '') + (o.x || ''), R.d, 'Өдөр бүр шинэчлэгдэнэ. Мөр бүрийн «Очих» товч хийх газар руу нь аваачна.');
  var tl = ((o.w || '').match(/Шинэчлэгдэхэд: ([^.<]+)\./) || [])[1]; H.w = tabOld(o.w || '', R.w, (tl ? 'Шинэчлэгдэхэд <b>' + tl + '</b> үлдсэн. ' : '') + 'Бүгдийг хийвэл том авдарт <b>20 Алт</b>.');
  if(!QT) QT = R.q.length ? 'q' : R.d.length ? 'd' : R.w.length ? 'w' : 'q'; RD = R[QT];
  var tb = function(k, ic, n){ return '<button class="' + (QT === k ? 'on' : '') + '" onclick="q3Tab(\'' + k + '\')"><img src="hf/gh/t_' + ic + '.webp?v=1" alt=""><span>' + n + '</span>' + (R[k].length ? '<i>' + R[k].length + '</i>' : '') + '</button>'; };
  return '<div class="w"><div class="hd"><div class="tl">Даалгавар</div><button class="bk" aria-label="Буцах" onclick="closeM()"></button></div><div class="tb">' + tb('q', 'dq', 'Даалгавар') + tb('d', 'cal', 'Өдөр бүр') + tb('w', 'lv', '7 хоног') + '</div><div class="sc">' + H[QT] + '</div>' +
    (RD.length > 1 ? '<button class="b al" onclick="q3All()">Бүх шагналыг авах (' + RD.length + ')</button>' : '') + '</div>'; }
W.q3More = function(){ MORE = MORE ? 0 : 1; ok(function(){ fillM(); }); };
/* бэлэн бүх шагналыг нэг дор авч, нийлбэрийг нь харуулна */
W.q3All = function(){ var tab = QT, NMR = {gold:'Зоос', alt:'Алт', wood:'Мод', grain:'Тариа', stone:'Чулуу', meat:'Мах', milk:'Сүү', wool:'Ноос'}, a = {}, b0 = {}, k, _s = say, _f = fillM;
  for(k in NMR) a[k] = S.res[k] || 0; for(k in ITN) b0[k] = (S.it && S.it[k]) || 0;
  ok(function(){ say = function(){}; fillM = function(){}; for(var n = 0; n < 60; n++){ QT = tab; build9(); if(!RD.length) break; ok(RD[0]); } }); say = _s; fillM = _f; QT = tab;
  var it = []; for(k in NMR){ var d = Math.round((S.res[k] || 0) - a[k]); if(d > 0) it.push({k:k, n:d, l:NMR[k], img:k === 'stone' && W.STONEI ? W.STONEI : undefined}); } for(k in ITN){ var e = ((S.it && S.it[k]) || 0) - b0[k]; if(e > 0) it.push({k:'item', n:e, l:ITN[k].replace(/^\S+ /, '')}); }
  ok(function(){ fillM(); }); ok(function(){ rwShow({t:'Даалгаврын шагнал', it:it}); }); };
function draw9(){ var o = document.getElementById('hbio'); if(o && !o.classList.contains('qsh')){ o.remove(); o = null; } var h = build9(); if(o && last9 === h) return true;
  var sc = o && o.dataset.t === QT ? o.querySelector('.sc').scrollTop : 0; if(!o){ o = document.createElement('div'); o.id = 'hbio'; o.className = 'qsh'; ['touchstart', 'touchend'].forEach(function(e){ o.addEventListener(e, function(x){ x.stopPropagation(); }, {passive:true}); }); document.body.appendChild(o); }
  o.innerHTML = h; o.dataset.t = QT; o.querySelector('.sc').scrollTop = sc; last9 = h; on9 = true; var mb = document.getElementById('mbody'); if(mb) mb.innerHTML = ''; return true; }
function hide9(){ if(!on9) return; on9 = false; MORE = 0; last9 = ''; var o = document.querySelector('#hbio.qsh'); if(o) o.remove(); }
if(!OFF) ok(function(){
  var _f = fillM; fillM = function(){ if(cur === 'quests' && !(W.GATE && document.getElementById('gate'))){ try{ if(draw9()) return; }catch(e){ console.error('[qsh]', e); } } hide9(); return _f.apply(this, arguments); };
  var _c = closeM; closeM = function(){ hide9(); return _c.apply(this, arguments); };
  var _o = openM; openM = function(k){ if(on9 && k !== 'quests') closeM(); return _o.apply(this, arguments); };
  var F = function(w){ return 'content:"";position:absolute;inset:-1px;border:' + w + 'px solid transparent;border-image:' + hb('frm') + ' 84/' + w + 'px stretch;pointer-events:none;'; };
  var s = document.createElement('style'); s.textContent = [
  '#hbio.qsh{padding:0!important;display:block!important;background:#0d0704!important;color:#f3e6c8;font:14px/1.35 ' + IF + ';overflow:hidden}.qsh *{box-sizing:border-box}',
  '.qsh .w{position:relative;height:100%;max-width:520px;margin:0 auto;display:flex;flex-direction:column;padding:calc(env(safe-area-inset-top,0px) + 8px) 14px calc(env(safe-area-inset-bottom,0px) + 12px);background:linear-gradient(#0d070426,#0d0704b3 26%,#0d0704cc),url(rts/bg_quest.webp?v=1) 50% 0/cover no-repeat}.qsh .w::after{content:"";position:absolute;inset:env(safe-area-inset-top,0px) 0 0;border:26px solid transparent;border-image:' + hb('frm') + ' 84/26px stretch;pointer-events:none;z-index:3}',
  '.qsh .hd{position:relative;flex:none;height:62px}.qsh .tl{position:absolute;left:32px;top:6px;width:236px;height:52px;padding:0 0 3px 44px;display:flex;align-items:center;font:700 23px/1 ' + GF + ';color:#f8d58a;text-shadow:0 2px 2px #000;background:' + hb('ttl') + ' center/100% 100% no-repeat}.qsh .bk{position:absolute;left:4px;top:3px;width:58px;height:58px;padding:0;border:0;background:' + hb('back') + ' center/100% 100% no-repeat;cursor:pointer;z-index:4}',
  '.qsh .tb{flex:none;display:flex;gap:6px;margin:4px 2px 10px}.qsh .tb button{position:relative;flex:1;min-width:0;height:50px;padding:0 4px;border:0;background:none;color:#e6d3a8;display:flex;align-items:center;justify-content:center;gap:4px;font:700 13px/1 ' + IF + ';text-shadow:0 1px 2px #000;isolation:isolate;white-space:nowrap;cursor:pointer}.qsh .tb button::before{content:"";position:absolute;inset:0;z-index:-1;border:13px solid transparent;border-image:url(hf/gh/tb0.webp?v=1) 48 fill/13px stretch}.qsh .tb button.on{color:#fff3cf}.qsh .tb button.on::before{border-image-source:url(hf/gh/tb1.webp?v=1);filter:drop-shadow(0 0 6px #ff9a3c)}.qsh .tb button:first-child{flex:1.22}.qsh .tb img{height:27px;width:auto}.qsh .tb i{position:absolute;right:-2px;top:-6px;min-width:19px;height:19px;border-radius:10px;background:#d8382a;box-shadow:0 0 0 1.5px #ffe9c0;color:#fff;font:700 12px/19px ' + IF + ';text-align:center;padding:0 4px}',
  '.qsh .sc{flex:1;min-height:0;overflow-y:auto;-webkit-overflow-scrolling:touch;padding:1px 3px 10px;display:flex;flex-direction:column;gap:8px}.qsh .sc>*{flex:none}.qsh .sc::-webkit-scrollbar{display:none}',
  '.qsh .b{position:relative;border:0;height:44px;min-width:86px;padding:0 14px 1px;background:' + hb('btn') + ' center/100% 100% no-repeat;color:#2e1704;font:800 14.5px/1.05 ' + IF + ';text-shadow:0 1px 0 #ffe9a888;white-space:nowrap;cursor:pointer}.qsh .b:active{transform:scale(.97)}.qsh .b.go{background-image:' + hb('btx') + ';color:#fff0cc;text-shadow:0 1px 2px #000}.qsh .b.gb{display:block;width:100%;height:54px;margin-top:11px;font-size:17px}.qsh .b.al{flex:none;width:100%;height:54px;font-size:17px;z-index:4}',
  '.qsh .mc{position:relative;padding:15px 16px 13px;border-radius:7px;background:linear-gradient(#5a3513f2,#2a170af2);box-shadow:0 0 14px #ffc65038}.qsh .mc::before{' + F(24) + 'filter:brightness(1.35)}.qsh .mc.ok{background:linear-gradient(#48602af2,#1f2c12f2)}.qsh .kk{display:flex;justify-content:space-between;align-items:baseline;font:800 14px/1.2 ' + IF + ';color:#ffd36b}.qsh .mc.ok .kk{color:#c5f29a}.qsh .kk small{font:600 12px ' + IF + ';color:#d2bd92}',
  '.qsh .mt{display:flex;align-items:center;gap:12px;margin-top:8px}.qsh .mt>div:last-child{flex:1;min-width:0}.qsh .im{flex:none;width:92px;height:82px;display:flex;align-items:center;justify-content:center;background:radial-gradient(closest-side,#ffc96a59,#0000)}.qsh .im span{font-size:52px;line-height:1}.qsh .im span img{height:64px!important;width:auto!important;margin:0!important;vertical-align:middle!important}.qsh .im img{max-width:100%;max-height:100%;object-fit:contain;filter:drop-shadow(0 3px 4px #000a)}.qsh h2{margin:0 0 8px;padding:0;border:0;background:none;text-align:left;font:700 21px/1.2 ' + GF + ';color:#fff3d6;text-shadow:0 2px 2px #000}.qsh h2::before,.qsh h2::after,.qsh h3::before,.qsh h3::after{display:none}',
  '.qsh .pb{position:relative;height:17px;border-radius:9px;background:#0a0503;box-shadow:0 0 0 1px #a87f3f;overflow:hidden}.qsh .pb i{display:block;height:100%;background:linear-gradient(#ffd977,#cf8a1e)}.qsh .pb b{position:absolute;inset:0;text-align:center;font:700 11.5px/17px ' + IF + ';color:#fff;text-shadow:0 1px 2px #000,0 0 3px #000}',
  '.qsh ol{list-style:none;counter-reset:s;margin:11px 0 0;padding:0;display:flex;flex-direction:column;gap:6px}.qsh li{counter-increment:s;display:flex;align-items:flex-start;gap:9px;font:500 15px/1.4 ' + IF + ';color:#f6e8c9}.qsh li::before{content:counter(s);flex:none;width:23px;height:23px;border-radius:50%;background:#ffcf6a;color:#3a1d04;font:800 14px/23px ' + IF + ';text-align:center;margin-top:-1px}.qsh li b{color:#ffd98a}',
  '.qsh .q9rl{margin:11px 0 4px;font:600 12.5px ' + IF + ';color:#d2bd92}.qsh .cp{display:flex;flex-wrap:wrap;gap:3px 11px;font:700 14px/1.5 ' + IF + ';color:#fff1cf}.qsh .cp span{white-space:nowrap}.qsh .nx{margin-top:7px;text-align:center;font:500 12.5px/1.35 ' + IF + ';color:#cdb588}',
  '.qsh .hh{display:flex;justify-content:space-between;align-items:baseline;margin:7px 4px -1px;font:700 17px/1.2 ' + GF + ';color:#ffdf9a;text-shadow:0 2px 2px #000}.qsh .hh small{font:700 13px ' + IF + ';color:#e6d3a8}.qsh .nt{padding:0 8px;text-align:center;font:500 13px/1.4 ' + IF + ';color:#dcc9a0}.qsh .nt b{color:#ffd98a}',
  '.qsh .rr{position:relative;display:flex;align-items:center;gap:10px;padding:11px 12px;border-radius:6px;background:#1c100ae6}.qsh .rr::before{' + F(16) + '}.qsh .rr.ok{background:linear-gradient(90deg,#6b4318f2,#331c0cf2)}.qsh .rr.ok::before{filter:brightness(1.45)}.qsh .rr.dn{opacity:.6}.qsh .ic{flex:none;width:40px;text-align:center;font-size:27px;line-height:1}.qsh .ic img{height:34px!important;width:auto!important;max-width:42px;object-fit:contain;vertical-align:middle!important}.qsh .bd{flex:1;min-width:0}.qsh h3{margin:0;padding:0;border:0;border-image:none;background:none;text-align:left;font:700 15px/1.25 ' + IF + ';color:#fff3d6}.qsh .rr p{margin:1px 0 0;font:500 12.5px/1.35 ' + IF + ';color:#cdb588}.qsh .rr .pb{height:15px;margin:6px 0 4px}.qsh .rr .pb b{line-height:15px;font-size:11px}.qsh .rr .cp{font-size:12.5px;gap:0 9px}.qsh .rr em{flex:none;font:700 13px ' + IF + ';color:#a5dd92}.qsh .rr u{display:inline-block;padding:4px 0 1px;font:600 12.5px ' + IF + ';color:#ffcf6a;cursor:pointer}.qsh .rr .b{flex:none;z-index:1}',
  '.qsh .mo{width:100%;height:44px;border:0;border-radius:8px;background:#1c100ab3;box-shadow:inset 0 0 0 1px #a87f3f80;color:#ffdf9a;font:700 14px ' + IF + ';cursor:pointer}.qsh .old .card{position:relative;margin:0 0 8px;padding:14px;border:0!important;border-image:none!important;border-radius:6px;background:#1c100ae6!important}.qsh .old .card::before{' + F(16) + '}.qsh .old h3{font:700 16px/1.3 ' + GF + ';color:#ffdf9a}.qsh .old .btn{border:0!important;border-image:none!important;background:' + hb('btn') + ' center/100% 100%!important;color:#2e1704!important;height:46px;font:800 15px ' + IF + '!important}.qsh .emj{height:1.25em;vertical-align:-.25em}'
  ].join('\n'); document.head.appendChild(s); });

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
