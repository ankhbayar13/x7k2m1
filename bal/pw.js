/* bal/pw.js — Шударга хүч (2026-12-21). Бүх тоглогчид (index.html).
   1 Армийн хязгаар бүгдэд адил: хязгаараас илүү цэрэг устахгүй, «Нөөц» рүү шилжинэ (хамгийн доод шатнаас нь).
     Хязгаар өсөх эсвэл тулаанд цэрэг хорогдоход нөөцөөс (хамгийн дээд шатнаас нь) армид буцаж орно.
     Ингэснээр хүч, тулаан, бүх тооцоо зөвхөн хязгаар хүртэлх цэргийг тоолно. Сургалт, эмнэлэг, багц хязгаарыг давж чадахгүй.
   2 Топ жагсаалтын хүч = тулааны хүч (баатар + хязгаар хүртэлх цэрэг) + барилга + түүхэн аян + эзэлсэн улс.
     Барилга: түвшин L бүрт 30·L², Түүхэн аян: аяны оноо ×2, Эзэлсэн улс: улсын хүч ×20,
     Судалгаа (2026-12-21): дууссан судалгаа бүр 1000·шат² (шат 1–6, 1-р шат 1,000 … 6-р шат 36,000).
   Тулааны тооцоо (totalPower) өөрчлөгдөхгүй. Унтраах: localStorage dxx_pwoff=1. */
(function(){
'use strict';
var W = window;
if(W.__pw) return; W.__pw = 1;
try{ if(localStorage.getItem('dxx_pwoff') === '1') return; }catch(e){}
function ok(f){ try{ return f(); }catch(e){ try{ console.warn('[pw]', e); }catch(x){} } }
var P = W.PWR = {bld: 30, camp: 2, conq: 20, res: 1000};

/* ---------- 1. нөөц ---------- */
function rsv(k){ S.rsv = S.rsv || {}; if(!S.rsv[k] || S.rsv[k].length !== 10) S.rsv[k] = [0,0,0,0,0,0,0,0,0,0]; return S.rsv[k]; }
function sum(a){ var s = 0; for(var i = 0; i < a.length; i++) s += a[i] || 0; return s; }
function rsvTotal(){ var n = 0; ok(function(){ TR.forEach(function(T){ if(S.rsv && S.rsv[T.k]) n += sum(S.rsv[T.k]); }); }); return n; }
function cnt(T){ return Math.max(0, Math.floor(S.res[T.k] || 0)); }
function balance(){
  if(!S || !S.res || typeof armyCap !== 'function') return false;
  var cap = armyCap(), tot = 0, ch = false; TR.forEach(function(T){ ttSync(T); tot += cnt(T); });
  if(tot > cap){ var ex = tot - cap;
    TR.forEach(function(T, j){ var n = cnt(T); if(!n || ex <= 0) return; var take = j === TR.length - 1 ? ex : Math.min(ex, Math.ceil((tot - cap)*n/tot));
      take = Math.min(take, n); var a = ttArr(T.k), r = rsv(T.k), left = take;
      for(var i = 0; i < 10 && left > 0; i++){ var m = Math.min(a[i], left); a[i] -= m; r[i] += m; left -= m; }
      var moved = take - left; S.res[T.k] = n - moved; ex -= moved; if(moved) ch = true; });
  } else if(tot < cap && rsvTotal() > 0){ var room = cap - tot;
    for(var i = 9; i >= 0 && room > 0; i--) TR.forEach(function(T){ if(room <= 0 || !S.rsv || !S.rsv[T.k]) return; var r = S.rsv[T.k], m = Math.min(r[i], room); if(m > 0){ r[i] -= m; ttArr(T.k)[i] += m; S.res[T.k] = cnt(T) + m; room -= m; ch = true; } });
  }
  return ch; }
W.pwBalance = balance; W.pwReserve = rsvTotal;
setInterval(function(){ ok(function(){ if(balance()) ok(function(){ refresh(); }); }); }, 3000);
setTimeout(function(){ ok(balance); }, 1500);
/* барилгын цонхонд нөөцийн мөр */
ok(function(){ var _bh = bldHTML; bldHTML = function(k){ var h = _bh.apply(this, arguments);
  ok(function(){ if(k !== 'hureo' && !TR.some(function(T){ return T.b === k; })) return; var n = rsvTotal();
    var line = '<div class="card" style="text-align:center"><b>⚔ Арми: ' + f(troopsTotal()) + ' / ' + f(armyCap()) + '</b>'
      + (n > 0 ? '<div class="sm" style="margin-top:4px">🛡 Нөөцөд: <b>' + f(n) + '</b> цэрэг. Цэргийн хүрээгээ ахиулах, эсвэл тулаанд цэрэг хорогдоход армид орно.</div>' : '') + '</div>';
    var i = h.indexOf('</h2>'); h = i > 0 ? h.slice(0, i + 5) + line + h.slice(i + 5) : line + h; });
  return h; }; });

/* ---------- 2. Топ жагсаалтын хүч ---------- */
function bldPts(){ var s = 0; ok(function(){ Object.keys(S.bld || {}).forEach(function(k){ var L = +S.bld[k] || 0; if(L > 0 && BUILD[k]) s += P.bld*L*L; }); }); return s; }
function campP(){ var s = 0; ok(function(){ s = (typeof campPts === 'function' ? campPts() : 0)*P.camp; }); return s; }
function conqP(){ var s = 0; ok(function(){ var st = wmSt().st || {}; Object.keys(st).forEach(function(x){ var m = /^wk(\d+)$/.exec(x); if(!m || !(st[x] >= 1)) return; var i = +m[1], p = (typeof WM_P !== 'undefined' && WM_P[i]) || (i === 11 ? 9500 : 0); s += P.conq*p; }); }); return s; }
function resP(){ var s = 0; ok(function(){ var d = (S.rs && S.rs.done) || {}; TECH.forEach(function(t){ if(d[t.id]){ var T = (+t.age || 0) + 1; s += P.res*T*T; } }); }); return s; }
function battleP(){ var s = 0; ok(function(){ s = totalPower(); }); return s; }
W.rankPower = function(){ ok(balance); return Math.floor(battleP() + bldPts() + campP() + conqP() + resP()); };
/* 2026-12-23: Supabase-ийн мөрд зөвхөн тулааны хүч (totalPower) очиж, Топ дээр нэг хүн 152K, профайл дээр 1.48M гэж зөрдөг байсан. Одоо карт бүрд Топ хүч бичнэ. */
ok(function(){ var _lo = lbObj; lbObj = function(){ var o = _lo.apply(this, arguments); ok(function(){ o.p = W.rankPower(); }); return o; }; });
W.rankParts = function(){ return {battle: battleP(), bld: bldPts(), camp: campP(), conq: conqP(), res: resP()}; };
var hooked = 0;
setInterval(function(){ ok(function(){ if(hooked || typeof FBM === 'undefined' || !FBM || !FBM.F || !FBM.F.setDoc) return;
  var F = FBM.F, _sd = F.setDoc;
  F.setDoc = function(ref, data){ try{ var p = ref && ref.path; if(typeof p === 'string' && p.indexOf('lb/') === 0 && data && typeof data.p === 'number') data.p = W.rankPower(); }catch(e){}
    return _sd.apply(this, arguments); };
  hooked = 1; }); }, 1000);
})();
