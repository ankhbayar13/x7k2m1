/* bal/bal.js — Хүч, тулаан, эдийн засгийн тэнцвэр (v2)
   Судалгааны баримт бичгийн дагуу: аюулгүй байдал → хүч/тулаан → цэрэг → эдийн засаг → шагнал.
   Хуучин хадгалалтыг огт тэглэхгүй: нөөц, барилга, цэрэг хасагдахгүй, зөвхөн цаашдын өсөлтөд дүрэм үйлчилнэ.
   index.html-ийн төгсгөлд ачаална. Тоонуудыг BAL дотроос тохируулна. */
(function(){
'use strict';
var W = window;
if(W.BAL) return;
var BAL = W.BAL = {
  v: 1, on: true,
  // хүч
  ptBase: 10, ptGrow: 1.28,            // нэг цэргийн хүч P_t = 10·(шатны үржвэр 1, 1.5, … 9.5)
  bMax: 1.5,                           // нэмэлтийн сан B-ийн дээд хязгаар
  heroLead: 0.04, heroLeadMax: 0.4,    // баатрын удирдлага: од тутам +4%, нийт ≤ 40%
  heroBase: 400,                       // баатрын өөрийн хүч H = 400·(1+0.15(түвшин−1))·(1+0.2(од−1))
  // тулаан
  ctrAdv: 1.3, ctrDis: 0.8,            // эсрэг төрөл
  enemyK: 0.95,                        // бүх горимын дайсны коэффициент
  exitLoss: 0.35,                      // тулаанаас гарвал оролцсон цэргийн хэсэг унана (ялагдлын дүрэм)
  woundWin: 0.9, woundLose: 0.6,       // унасан цэргийн шархдах хувь
  hospK: 0.3,                          // эмнэлэг = армийн хязгаарын 30%
  // цэрэг
  armyK: 100, armyP: 1.5,              // армийн хязгаар 100·L^1.5 (L = цэргийн хүрээ)
  upkeep: 0.5,                         // цэрэг бүр цагт 0.5·түвшин тариа
  hungerK: 0.8,                        // тариа дуусвал хүч ×0.8
  // эдийн засаг
  sellMax: 1.5, sellTax: 0.9, sellRs: 0.25, relCap: 0.9, upT0: 0.2, upTg: 1.12, upFrom: 4,          // захын үржвэр ≤ 1.5, 10% татвар
  butcherK: 0.8,                       // нядалгааны мах ≤ малын үнийн 80%
  carPerDay: 12,                       // жингийн цуваа өдөрт (захын түвшнээр ойр ирнэ)
  skipSec: 300,                        // 5 минут = 1 Алт
  // шагнал
  winFull: 24, winLate: 0.2,           // өдрийн эхний 24 ялалт бүтэн, дараа нь 20%
  aiDays: 28,                          // AI овгийн өсөлт 28 хоногоор хязгаарлагдана
  arSeasonDays: 28,                    // соло аренын улирал
  // дээрэм
  raidMax: 15, raidProt: 0.5, raidShieldH: 8, raidPerDay: 3
};
var LOCAL = /^(localhost|127\.)/.test(location.hostname);
function ok(f){ try{ return f(); }catch(e){ try{ console.warn('[bal]', e); }catch(x){} } }
function has(n){ return typeof W[n] === 'function'; }
function dayK(){ return new Date(Date.now() + 8*36e5).toISOString().slice(0,10); }
function day(o, k){ var d = dayK(); if(!S[k] || S[k].d !== d) S[k] = {d: d, n: 0}; return S[k]; }
function lv(k){ return Math.max(0, +((S.bld && S.bld[k]) || 0) || 0); }
function sayQ(t){ ok(function(){ say(t); }); }

/* ================= 1. АЮУЛГҮЙ БАЙДАЛ ================= */
// 1а. Төлбөргүй тест горим зөвхөн localhost дээр
ok(function(){ if(!LOCAL && S && S.testPay) S.testPay = false; });
ok(function(){ var _st = shopTitleTap; shopTitleTap = function(){ if(!LOCAL) return; return _st.apply(this, arguments); }; });
ok(function(){ var _br = buyReal; buyReal = function(){ if(!LOCAL && S.testPay) S.testPay = false; return _br.apply(this, arguments); }; });

// 1б. Дээрэм: хохирогчийн тал хязгаарлана (өөрчилсөн клиент хэдэн ч хувь бичсэн ч)
function raidLoad(pct){ return Math.max(0, Math.min(BAL.raidMax, +pct || 0)); }
function carryCap(){ var c = 0; ok(function(){ TR.forEach(function(T){ var a = ttArr(T.k); for(var i=0;i<10;i++) c += (a[i]||0)*(i+1)*10; }); }); return c; }
ok(function(){ var _lp = wmLootPct; wmLootPct = function(e){ var p = _lp.apply(this, arguments); return p >= 50 ? BAL.raidMax : p >= 25 ? 8 : Math.min(BAL.raidMax, p); }; });
ok(function(){
  cwRaidDo = async function(e, pct){
    try{ if(e && e.nf){ var d = nfDay(); if(!S.nfd || S.nfd.d !== d) S.nfd = {d: d, n: 0}; S.nfd.n++; } }catch(x){}
    try{
      var F = FBM.F, db = FBM.db; if(!F.arrayUnion) throw 0; pct = raidLoad(pct); if(pct <= 0) return;
      try{ var s = await F.getDoc(F.doc(db, 'raid', e.uid)); var lt = s.exists() ? +(s.data().lt || 0) : 0;
        if(lt && wmNow() - lt < BAL.raidShieldH*36e5){ CWD.rd = CWD.rd || {}; CWD.rd[e.uid] = wmNow(); sayQ('🛡 '+e.n+' бамбайтай байна. Дараа дахин оролдоорой'); return; } }catch(x){}
      var ent = {t: wmNow(), an: esc2(String((S.prof && S.prof.name) || 'Хаан').slice(0,14)), acl: wmClanId(), pct: pct};
      await F.setDoc(F.doc(db, 'raid', e.uid), {vcl: e.cl, vn: e.n, lt: wmNow(), log: F.arrayUnion(ent)}, {merge: true});
      CWD.rd = CWD.rd || {}; CWD.rd[e.uid] = wmNow();
      var rs = e.rs || [0,0,0,0], g = {}, tot = 0;
      RS_KEYS.forEach(function(k, i){ var v = Math.floor((+rs[i]||0) * BAL.raidProt * pct/100); if(v > 0){ g[k] = v; tot += v; } });
      var cc = carryCap(), f2 = (tot > cc && tot > 0) ? cc/tot : 1, got = [];
      RS_KEYS.forEach(function(k){ var v = Math.floor((g[k]||0)*f2); if(k !== 'gold') v = Math.min(v, Math.max(0, cap() - (S.res[k]||0))); if(v > 0){ S.res[k] = (S.res[k]||0) + v; got.push(RS_ICO[k]+f(v)); } });
      var tx = got.length ? got.join(' ') : 'нөөц цөөн байлаа';
      sayQ('💰 Дээрэмдлээ ('+e.n+', '+pct+'%): '+tx);
      mailAdd('💰 Дээрэм', 'Та '+(e.cl >= 0 && CLN[e.cl] ? CLN[e.cl].n+' клангийн ' : 'клангүй ')+esc2(e.n)+'-ыг дээрэмдлээ ('+pct+'%): '+tx+(f2 < 1 ? ' (цэргийн даац хүрэлцсэнгүй)' : ''));
      refresh(); try{ save(); }catch(x){}
    }catch(err){ sayQ('Дээрмийн сервер идэвхгүй байна'); }
  };
});
ok(function(){
  cwRaidCheck = async function(force){
    if(typeof CL === 'undefined' || !CL.ok || !CL.uid || typeof FBM === 'undefined' || !FBM || CWD.rb) return;
    if(!force && Date.now() - (CWD.rbT||0) < 300000) return; CWD.rbT = Date.now(); CWD.rb = 1;
    try{
      var F = FBM.F, db = FBM.db, s = await F.getDoc(F.doc(db, 'raid', CL.uid));
      if(s.exists()){
        var now = wmNow(), seen = +S.raidSeen || 0;
        var log = (s.data().log || []).filter(function(x){ return x && +x.t > seen && +x.t <= now + 600000; }).sort(function(a,b){ return a.t - b.t; });
        if(log.length){
          log.forEach(function(x){
            var an = (x.acl >= 0 && CLN[x.acl] ? CLN[x.acl].n+' клангийн ' : (x.acl === -1 ? 'Клангүй ' : '')) + esc2(String(x.an||'').slice(0,14));
            var dd = day(S, 'raidD');
            if((S.raidSh && +x.t < S.raidSh) || dd.n >= BAL.raidPerDay){ mailAdd('🛡 Бамбай', an+' таныг дээрэмдэх гэсэн ч бамбай хамгааллаа.'); return; }
            var pct = raidLoad(x.pct), lost = [];
            RS_KEYS.forEach(function(k){ var l = Math.floor(Math.max(0, S.res[k]||0) * BAL.raidProt * pct/100); if(l > 0){ S.res[k] -= l; lost.push(RS_ICO[k]+'-'+f(l)); } });
            dd.n++; S.raidSh = +x.t + BAL.raidShieldH*36e5;
            mailAdd('⚠ Дээрэм', 'Таныг '+an+' дээрэмдлээ ('+pct+'%): '+(lost.join(' ') || 'нөөц байсангүй')+'. Нөөцийн тал хувь хамгаалагдсан. Одоо '+BAL.raidShieldH+' цагийн бамбайтай.');
            sayQ('⚠ '+an+' таныг дээрэмдлээ! ('+pct+'%)');
          });
          S.raidSeen = Math.min(now, log[log.length-1].t); refresh(); try{ save(); }catch(x){}
        }
      }
    }catch(e){}
    CWD.rb = 0;
  };
});

/* ================= 2. ХҮЧ ================= */
function tierP(i){ var m = null; try{ m = ttMults(); }catch(e){} return BAL.ptBase * (m && m[i] ? m[i] : Math.pow(BAL.ptGrow, i)); }
function trAvgP(T){ var a, tot = 0, s = 0; try{ ttSync(T); a = ttArr(T.k); for(var i=0;i<10;i++){ tot += a[i]||0; s += (a[i]||0)*tierP(i); } }catch(e){} return tot > 0 ? s/tot : tierP(0); }
function heroStars(id){ return Math.max(1, +S.heroes[id] || 1); }
function heroLv(id){ return Math.max(1, +((S.hl && S.hl[id]) || 1)); }
var _bc = {t: 0, v: {}};
function balB(T){
  var now = Date.now(), key = T ? T.ty : '_';
  if(now - _bc.t < 400 && _bc.v[key] != null) return _bc.v[key];
  if(now - _bc.t >= 400){ _bc = {t: now, v: {}}; }
  var b = 0;
  ok(function(){
    b += 0.02*Math.max(0, lv('hureo') - 1);                              // цэргийн хүрээ
    if(T) b += 0.02*Math.max(0, lv(T.b) - 1);                           // хуаран
    b += 0.01*lv('hushuu');                                              // хөшөө
    b += 0.03*lv('temple');                                              // сүм
    var r = rsb('mil_troop') + rsb('mil_all') + (T ? rsb('tr_'+T.ty) : 0) + (rsb('mil_atk') + rsb('mil_hp'))/2;
    b += Math.min(0.6, Math.max(0, r));                                  // судалгаа ≤ 60%
    var ld = 0; squad().forEach(function(id){ ld += BAL.heroLead*(heroStars(id) - 1 + 1); });
    b += Math.min(BAL.heroLeadMax, ld);                                  // баатрын удирдлага ≤ 40%
    var g = gearMul(); b += Math.min(0.2, Math.max(0, (g.a + g.h)/2));   // хуяг
    b += Math.max(0, facBonus().m - 1);                                  // овгийн нэгдэл
  });
  b = Math.max(0, Math.min(BAL.bMax, b));
  _bc.v[key] = b; return b;
}
function hungry(){ return !!(S && S.bal && S.bal.hungry); }
function troopsTotal(){ var n = 0; ok(function(){ TR.forEach(function(T){ n += Math.max(0, Math.floor(S.res[T.k]||0)); }); }); return n; }
function armyCap(){ return Math.round(BAL.armyK * Math.pow(Math.max(1, lv('hureo')), BAL.armyP)); }
W.balB = balB; W.armyCap = armyCap; W.troopsTotal = troopsTotal;

ok(function(){
  trPow = function(T){ var n = Math.max(0, S.res[T.k]||0); if(!n) return 0; return Math.floor(n * trAvgP(T) * (1 + balB(T)) * (hungry() ? BAL.hungerK : 1)); };
});
ok(function(){
  heroPower = function(id){
    try{ var h = S.heroes[id]; if(!h) return 0; var def = HEROES.find(function(x){ return x.id === id; }); if(!def) return 0;
      var rar = 0.5 + 0.1*Math.max(1, Math.min(5, +def.s || 3));
      var gear = 1 + Math.min(0.5, Math.max(0, hxP(id) || 0));
      return Math.floor(BAL.heroBase * rar * (1 + 0.15*(heroLv(id) - 1)) * (1 + 0.2*(heroStars(id) - 1)) * gear);
    }catch(e){ return 0; }
  };
});
ok(function(){
  totalPower = function(){ var p = 0; ok(function(){ squad().forEach(function(id){ p += heroPower(id); }); TR.forEach(function(T){ p += trPow(T); }); }); return Math.floor(p); };
});
ok(function(){ wmSentPow = function(sx){ var q = sx || wmSelEff(), p = 0; q.hs.forEach(function(id){ p += heroPower(id); }); TR.forEach(function(T){ p += trPow(T)*(q.pc[T.ty]||0); }); return Math.floor(p); }; });
// цэргийн хуяг/судалгаа B санд орсон тул тулаанд дахин үржүүлэхгүй (баатрын сахиус хэвээр)
ok(function(){ var _rm = relicMul; relicMul = function(hid){ if(!hid && BAL.on) return {a: 1, h: 1}; return _rm.apply(this, arguments); }; });

/* ================= 3. ТУЛААН ================= */
W.balCtr = function(a, b){ try{ if(BTBEAT[a] === b) return BAL.ctrAdv; if(BTBEAT[b] === a) return BAL.ctrDis; }catch(e){} return 1; };
ok(function(){ if(typeof RTEB !== 'undefined') RTEB = BAL.enemyK/0.92; });

// шархдалт: ялагч 90%, ялагдагч 60%; эмнэлэг = армийн хязгаарын 30%
ok(function(){ var _hc = hpCap; hpCap = function(){ return Math.max(_hc(), Math.round(BAL.hospK*armyCap())); }; });
BAL._win = null;
ok(function(){
  woundAdd = function(T, lost){ try{
    lost = Math.floor(lost); if(lost <= 0) return 0; ttSync(T); var a = ttArr(T.k), w = ttArr(T.k, 1), tot = ttSum(a); if(tot <= 0) return 0;
    var r = BAL._win === true ? BAL.woundWin : BAL.woundLose;
    var li = a.map(function(v){ return Math.floor(lost*v/tot); }), d = lost - ttSum(li);
    for(var i=0; d > 0 && i < 400; i++){ var j = i%10; if(li[j] < a[j]){ li[j]++; d--; } }
    var room = Math.max(0, hpCap() - hpTotal()), got = 0;
    for(var k=0;k<10;k++){ var n = Math.min(li[k], a[k]); a[k] -= n; var wn = Math.min(Math.floor(n*r + 0.0001), room); if(wn > 0){ w[k] += wn; room -= wn; got += wn; } }
    return got; }catch(e){ return 0; } };
});

// тулаанаас гарах = ялагдал
function exitLoss(E, frac){
  var txt = '';
  ok(function(){
    BAL._win = false;
    TR.forEach(function(T){ var pc = (E && E.pc && E.pc[T.ty] != null) ? E.pc[T.ty] : 1, n = Math.floor((S.res[T.k]||0)*pc), l = Math.floor(n*frac);
      if(l > 0){ var wd = woundAdd(T, l); S.res[T.k] = Math.max(0, Math.floor(S.res[T.k]||0) - l); txt += T.n+' -'+l+(wd ? ' (шархтан '+wd+')' : '')+'  '; } });
    BAL._win = null;
  });
  if(txt){ sayQ('Тулаанаас гарсан тул ялагдал: '+txt); ok(function(){ save(); refresh(); }); }
}
W.balExitLoss = function(E){ if(E && E.fr) return; exitLoss(E, BAL.exitLoss); };
ok(function(){
  var _be = btEnd;
  btEnd = function(force){
    try{ if(force && BT && !BT.done && !BT.duel && BT.e && !BT.e.fr && BT.t > 3){ var fr = 0.35; try{ fr = btLossRate(false); }catch(e){} exitLoss(BT.e, Math.max(BAL.exitLoss*0.5, Math.min(1, fr))); } }catch(e){}
    var r = _be.apply(this, arguments); winEnd(); return r;
  };
});
ok(function(){
  var _re = rtsEnd;
  rtsEnd = function(force){
    try{ if(force && RT && !RT.done && RT.E && !RT.E.fr && RT.t > 3) exitLoss(RT.E, BAL.exitLoss); }catch(e){}
    var r = _re.apply(this, arguments); winEnd(); return r;
  };
});

/* ================= 5. ШАГНАЛ: өдрийн 24 ялалтын дараа 20% ================= */
var _snap = null;
function winStart(){ ok(function(){ var d = day(S, 'balW'); d.n++; _snap = d.n > BAL.winFull ? {r: JSON.parse(JSON.stringify(S.res)), t: Date.now()} : null; }); }
function winEnd(){
  if(!_snap) return; var s0 = _snap; _snap = null; if(Date.now() - s0.t > 300000) return; var s = s0.r;
  ok(function(){ var cut = 0; for(var k in S.res){ if(k.indexOf('t_') === 0) continue; var d = (S.res[k]||0) - (s[k]||0); if(d > 0){ var c = d - Math.floor(d*BAL.winLate); S.res[k] -= c; cut += c; } }
    if(cut > 0) sayQ('Өнөөдрийн '+BAL.winFull+' ялалтаас хойш шагнал '+Math.round(BAL.winLate*100)+'%'); refresh(); });
}
ok(function(){ var _bf = btFinish; btFinish = function(win){ BAL._win = !!win; if(win && !(BT && BT.duel)) winStart(); try{ return _bf.apply(this, arguments); } finally{ BAL._win = null; } }; });
ok(function(){ var _rr = rtsResult; rtsResult = function(){ var win = !!(RT && RT.win); BAL._win = win; if(win) winStart(); try{ return _rr.apply(this, arguments); } finally{ BAL._win = null; } }; });
ok(function(){ aiPower = function(i){ S.wstart = S.wstart || Date.now(); var days = Math.min(BAL.aiDays, (Date.now() - S.wstart)/864e5); return Math.round(AICL[i][1]*(1 + 0.04*days)); }; });
// соло арена: 28 хоногийн улирал, зөвхөн оноо хагас болно (барилга, цэрэг хэвээр)
function arSeason(){ ok(function(){ if(!S.ar) return; var sn = Math.floor(Date.now()/864e5/BAL.arSeasonDays); if(S.ar.sn == null){ S.ar.sn = sn; return; } if(S.ar.sn !== sn){ S.ar.sn = sn; var o = S.ar.r||0; S.ar.r = Math.round(o*0.5); if(o > 0) mailAdd('🏆 Аренын шинэ улирал', 'Шинэ улирал эхэллээ. Таны аренын оноо '+o+' → '+S.ar.r+'. Барилга, цэрэг, баатар хэвээр.'); } }); }

/* ================= 4. ЦЭРЭГ: хязгаар, тэжээл ================= */
ok(function(){
  var _tc = trCap;
  trCap = function(k){
    var T = null; try{ T = TR.find(function(x){ return x.b === k; }); }catch(e){}
    var cur = T ? Math.floor(S.res[T.k]||0) : 0;
    if(T && (hungry() || troopsTotal() >= armyCap())) return cur;
    return Math.max(_tc(k), Math.floor(armyCap()/3));
  };
});
ok(function(){
  if(typeof W.trnTrain !== 'function') return; var _tt = W.trnTrain;
  W.trnTrain = function(){ if(troopsTotal() >= armyCap()){ sayQ('Армийн хязгаар дүүрсэн ('+f(armyCap())+'). Цэргийн хүрээгээ ахиул'); return; } if(hungry()){ sayQ('Тариа дууссан тул цэрэг сургахгүй'); return; } return _tt.apply(this, arguments); };
});
function upkeepPerH(){ var g = 0; ok(function(){ TR.forEach(function(T){ var a = ttArr(T.k); for(var i=0;i<10;i++) g += (a[i]||0)*BAL.upkeep*(i+1); }); }); return g; }
W.upkeepPerH = upkeepPerH;
var _ut = Date.now();
setInterval(function(){ ok(function(){
  if(!S || !S.res) return; var n = Date.now(), dt = Math.min(60, Math.max(0, (n - _ut)/1000)); _ut = n;
  S.bal = S.bal || {}; var need = upkeepPerH()*dt/3600;
  if(need > 0){ var g = S.res.grain||0; if(g >= need){ S.res.grain = g - need; S.bal.hungry = 0; } else { S.res.grain = 0; if(!S.bal.hungry) sayQ('🌾 Тариа дууслаа: цэргийн хүч −20%, шинэ цэрэг сургахгүй'); S.bal.hungry = 1; } }
  else S.bal.hungry = 0;
}); }, 5000);

/* ================= 6. ЭДИЙН ЗАСАГ ================= */
// агуулах: шинэ хязгаар, гэхдээ одоо байгаа нөөцийг хэзээ ч хасахгүй (floor)
ok(function(){
  cap = function(){ var h = lv('horgo'), c = Math.round(3000*Math.pow(1 + h, 1.6) + (rsb('eco_cap')||0)); return Math.max(c, (S.bal && S.bal.capF) || 0); };
});
// судалгааны «зарах үнэ» тусдаа: захын хязгаарт идэгдэхгүй, гэхдээ дээд тал нь +25% (аажмаар)
ok(function(){ var _sm = sellMult; sellMult = function(){ var r = Math.max(0, +rsb('eco_sell') || 0), m = _sm()/(1 + r); return Math.min(BAL.sellMax, m) * (1 + BAL.sellRs*(1 - Math.exp(-r/0.6))) * BAL.sellTax; }; });
function meatVal(id){ var y = 0; ok(function(){ y = BUT[id]*(1 + 0.15*(Math.max(1, lv('mahcex')) - 1)) * ITEMS.meat.p * sellMult(); }); return y; }
ok(function(){ var _bq = bqCost1; bqCost1 = function(id, have){ var o = _bq(id, have), m = BUT[id] ? Math.ceil(meatVal(id)/BAL.butcherK) : 0; return Math.max(o, m); }; });
// жингийн цуваа: хугацаа хадгална, өдөрт 4
ok(function(){
  var _cs = carStep, init = 0;
  carStep = function(dt){
    if(!init){ init = 1; if(S.carT != null && typeof carT !== 'undefined') carT = Math.max(0, +S.carT || 0); }
    if(!car){ var dd = day(S, 'carD'); if(dd.n >= BAL.carPerDay){ carT = Math.min(carT, 440); S.carT = carT; return; } }
    var had = !!car; _cs.apply(this, arguments); if(!had && car) day(S, 'carD').n++; S.carT = carT;
  };
});
// хугацаа алгасах: бүх газар 5 минут = 1 Алт
ok(function(){ hsSkipCost = function(end){ return Math.max(1, Math.ceil((end - Date.now())/1000/BAL.skipSec)); }; });
ok(function(){ rushC = function(u){ var r = u.need - u.p; return r <= 180 ? 0 : Math.ceil(r/BAL.skipSec); }; });
// барилгын хугацаа: 60·L^2.3 сек, одоогийнхоос урт болгохгүй
ok(function(){ var _un = upNeed; upNeed = function(k){ var o = _un(k), L = Math.max(1, lv(k) + 1); return Math.min(o, Math.round(60*Math.pow(L, 2.3))); }; });

/* ================= 7. ТОГЛООМ ХӨГЖҮҮЛЭГЧИЙН ШАЛГАЛТЫН ЗАСВАР ================= */
// 7а. Цэргийн дэлгэц: харуулдаг хүч = тулааны хүч
W.balUnitPow = function(T, i){ var p = 0; ok(function(){ p = tierP(i)*(1 + balB(T))*(hungry() ? BAL.hungerK : 1); }); return p; };

// 7б. Барилга: материал логиктой (мод Lv2-оос, чулуу Lv9-өөс), тайлбар зөв
ok(function(){
  W.upNeedRes = function(k){ var c = (W.balUpCost0 || upCost)(k), n = lv(k) + 1; if(!c || !BUILD[k] || !BUILD[k].up || k === 'ger') return {wood: 0, stone: 0};
    var w = n >= 13 ? 0.12 : n >= 5 ? 0.15 : n >= 2 ? 0.1 : 0, st = n >= 13 ? 0.08 : n >= 9 ? 0.04 : 0;
    return {wood: Math.round(c*w), stone: Math.round(c*st)}; };
});
ok(function(){
  BUILD.horgo.desc = 'Нөөцийн багтаамжийг ихэсгэнэ';
  BUILD.market.desc = 'Зарах үнэ өснө, караван ойр ойрхон ирж илүү их бараа авна';
  // гурван цэрэг ижил үнэтэй (≈14 зоос), ижил хугацаатай
  BUILD.stable.proc = {in: {meat: 4, gold: 6}, out: 't_cav', t: 24}; BUILD.stable.desc = 'Морьт цэрэг бэлтгэнэ (4 мах + 6🪙 → 1)';
  BUILD.range.proc = {in: {wood: 6, gold: 8}, out: 't_arc', t: 24}; BUILD.range.desc = 'Харваач бэлтгэнэ (6 мод + 8🪙 → 1)';
  BUILD.yard.proc = {in: {meat: 3, gold: 8}, out: 't_spr', t: 24}; BUILD.yard.desc = 'Явган цэрэг бэлтгэнэ (3 мах + 8🪙 → 1)';
});

// 7в. Олзны бараа: дайнд ялахад олз авч, зах эсвэл караванд зарна
ok(function(){ if(!ITEMS.olz) ITEMS.olz = {n: 'Олзны бараа', e: '🎁', p: 6}; if(SELL && SELL.olz == null) SELL.olz = 6; });
function olzGive(E){ ok(function(){ if(!E || E.fr || (BT && BT.duel)) return; var n = Math.max(1, Math.min(500, Math.round((+E.p || 0)/60)));
  S.res.olz = (S.res.olz || 0) + n; sayQ('🎁 Олз: +'+n+' бараа (зах, караванд зарна)'); }); }
ok(function(){ var _bf = btFinish; btFinish = function(win){ var E = BT && BT.E; var r = _bf.apply(this, arguments); if(win) olzGive(E); return r; }; });
ok(function(){ var _rr = rtsResult; rtsResult = function(){ var E = RT && RT.E, win = !!(RT && RT.win); var r = _rr.apply(this, arguments); if(win) olzGive(E); return r; }; });

// 7г. Караван: захын түвшнээс хамаарч ойр ирнэ, ирэх бүрд хэмжээтэй бараа авна
function carDem(){ var m = lv('market'), d = {}; ok(function(){ ['meat','milk','wool','grain','wood','olz'].forEach(function(k){ d[k] = 60 + 40*m; }); ['airag','aaruul','tos','esgii','buuz'].forEach(function(k){ d[k] = 10 + 6*m; }); if(car && d[car.want] != null) d[car.want] *= 2; }); return d; }
ok(function(){
  var _cs = carStep;
  carStep = function(dt){ ok(function(){ if(!car){ var iv = Math.max(150, 450 - 40*lv('market')); carT += dt*(450/iv - 1); } });
    var had = !!car; var r = _cs.apply(this, arguments); if(!had && car) ok(function(){ car.dem = carDem(); }); return r; };
});
ok(function(){
  var _ts = tradeSell;
  tradeSell = function(k){ if(!car) return; if(!car.dem) car.dem = carDem(); var have = Math.floor(S.res[k] || 0), q = Math.min(have, Math.floor(car.dem[k] || 0));
    if(q < 1){ sayQ('Наймаачин '+ITEMS[k].n+' дахиж авахгүй'); return; }
    var rest = (S.res[k] || 0) - q; S.res[k] = q; var r = _ts.apply(this, arguments); S.res[k] = (S.res[k] || 0) + rest; car.dem[k] -= q; ok(function(){ refresh(); }); return r; };
});
ok(function(){
  tradeHTML = function(){
    if(!car || car.state !== 'stay') return '<h2>Караван</h2><div class="card"><div class="sm">Караван явсан байна.</div></div>';
    if(!car.dem) car.dem = carDem();
    var m = car.m || {n: 'Караван', from: '', goods: '', hi: 1.9}, left = Math.max(0, Math.ceil(100 - car.t));
    var h = '<h2>'+ico('or_caravan',40)+' '+m.n+'</h2><div class="card"><div class="sm">'+(m.from ? m.from+'<br>' : '')+(m.goods ? 'Бараа: '+m.goods+'.<br>' : '')+ITEMS[car.want].n+' ихээр авна (×'+m.hi+'). Бусад нь ×1.35. Наймаачин бараа бүрээс хязгаартай авна, зах ахиулбал илүү авна. Явахад '+left+'с үлдсэн.</div></div>';
    if(car.offers && car.offers.length){ h += '<div class="card"><h3>Сахиус</h3>';
      car.offers.forEach(function(o, i){ var r = RELICS.find(function(x){ return x.id === o.id; }); if(!r) return; var can = !o.sold && (S.res.gold || 0) >= o.price;
        h += '<div class="row" style="margin-top:6px"><div>'+ico(r.ic,40)+' <b>'+r.n+'</b> '+stars(r.s)+'<div class="sm">'+(r.st === 'atk' ? 'Цохилт' : 'Бие')+' +'+r.v+'%</div></div><button class="btn" '+(can ? '' : 'disabled')+' onclick="silkBuy('+i+')">'+(o.sold ? 'Авсан' : f(o.price)+' 🪙')+'</button></div>'; });
      h += '</div>'; }
    h += '<div class="card"><h3>Нөөц зарах</h3></div>';
    ['olz','meat','milk','wool','grain','wood','airag','aaruul','tos','esgii','buuz'].forEach(function(k){ var n = Math.floor(S.res[k] || 0), q = Math.min(n, Math.floor(car.dem[k] || 0));
      if(k === 'olz' && n < 1) return;
      h += '<div class="card"><div class="row"><div>'+iconHTML(k,26)+' <b>'+ITEMS[k].n+'</b>: '+f(n)+(k === car.want ? ' ⭐' : '')+'<div class="sm">Авах: '+f(Math.floor(car.dem[k] || 0))+'</div></div><button class="btn" '+(q < 1 ? 'disabled' : '')+' onclick="tradeSell(\''+k+'\')">'+f(q)+' → '+f(q*tradePrice(k))+' 🪙</button></div></div>'; });
    return h;
  };
});

// 7д. Катапульт: хүч нь таны армиас хамаарна (дайсны хүчнээс биш), түвшин бүр +3%
W.balCatDmg = function(e0, myHP, cl){ if(myHP == null) ok(function(){ myHP = totalPower()*14; }); var b = Math.min(+e0 || 1000, +myHP || 0)*0.005*(1 + 0.03*(+cl || 0)); return Math.max(5, b); };

// 7д2. 3D бүслэлт: хуцын цохилт = катапультын хүч × 0.55 (Godot доторх томьёо), хаалганы амь дайсны хүчнээс хамаарна.
// Тиймээс 3D-д дайсны хүчинд харьцангуй хэвээр үлдээж, өөрийн арми сул бол удааширна. Түвшин бүр +3%.
W.balCatDmg3 = function(e0, myHP, cl){ e0 = +e0 || 1000; var r = Math.max(0.4, Math.min(1, (+myHP || 0)/e0)); return Math.max(5, e0*0.012*(1 + 0.03*(+cl || 0))*r); };

// 7е. Дэлхийн зураг: харуулах тоо = тулаанд гарах тоо
function eMix(ty){ return ty === 'cav' ? {cav: 0.5, foot: 0.25, archer: 0.25} : ty === 'archer' ? {archer: 0.5, foot: 0.25, cav: 0.25} : {heavy: 0.4, foot: 0.35, archer: 0.25}; }
W.balEMix = eMix;
ok(function(){
  wmPowLine = function(e){
    var my = {foot: [0,0], archer: [0,0], cav: [0,0]}, hp = 0;
    ok(function(){ TR.forEach(function(T){ my[T.ty][0] += Math.floor(S.res[T.k] || 0); my[T.ty][1] += trPow(T); }); squad().forEach(function(id){ hp += heroPower(id); }); });
    var ep = e.t === 'kingdom' ? wmPw(e) : e.p, d;
    if(wmScouted(e)){ var mx = eMix(wmEty(e)), rest = ep*0.92, nm = {heavy: '🛡', foot: '🗡', archer: '🏹', cav: '🐎'};
      d = Object.keys(mx).map(function(t){ return nm[t]+f(Math.max(3, Math.round(rest*mx[t]/8))); }).join(' · ')+' · хүч '+f(ep); }
    else d = '❓ тагнаагүй';
    return '<div class="sm">Таны цэрэг: 🗡'+f(my.foot[0])+' · 🏹'+f(my.archer[0])+' · 🐎'+f(my.cav[0])+' · хүч '+f(my.foot[1]+my.archer[1]+my.cav[1]+hp)+'</div><div class="sm">Дайсны цэрэг: '+d+'</div>';
  };
});
// Улсууд: тоглогчоос үл хамааран өөрсдөө өснө (өдөрт 3%, ×3 хүртэл), том улс таныхаас хүчтэй байж болно
ok(function(){
  if(typeof W.wmScaleBase !== 'function') return;
  W.wmScaleBase = function(e){ var P = 0; ok(function(){ P = totalPower() || 0; }); S.wstart = S.wstart || Date.now();
    var days = Math.max(0, (Date.now() - S.wstart)/864e5), g = Math.min(3, 1 + 0.03*days), rel = Math.min(1, (e.p || 0)/30000), F = 0.3 + 1.2*Math.pow(rel, 1.5);
    return Math.max(Math.round((e.p || 0)*g), Math.round(F*P)); };
});
// Эзэлсэн улс 7 хоног харьяат: цаг тутам алба (зоос, тариа) өгнө, энэ хугацаанд дахин дайрахгүй
BAL.vasDays = 7; BAL.vasMax = 8; BAL.vasGold = 0.005; BAL.vasGrain = 0.003;
function vasS(){ S.bal = S.bal || {}; S.bal.vas = S.bal.vas || {}; return S.bal.vas; }
function vasAlive(id){ var v = vasS()[id]; return v && Date.now() - v.t < BAL.vasDays*864e5 ? v : null; }
W.balVassal = vasAlive;
function vasTick(){ ok(function(){
  if(!S || !S.res || typeof wmSt !== 'function') return; var st = wmSt().st || {}, V = vasS(), seen = S.bal.vw;
  if(!seen){ seen = S.bal.vw = {}; Object.keys(st).forEach(function(k){ if(/^wk\d+$/.test(k)) seen[k] = st[k]; }); }
  Object.keys(st).forEach(function(k){ if(!/^wk\d+$/.test(k)) return; if((st[k] || 0) > (seen[k] || 0)){ seen[k] = st[k]; var id = k.slice(1), e = null; try{ e = wmEnt(id); }catch(x){}
    var p = e ? (e.p || 0) : 0; ok(function(){ if(e) p = wmScaleBase(e); }); V[id] = {t: Date.now(), p: p, n: e ? (e.n || '') : ''};
    var ids = Object.keys(V).sort(function(a, b){ return V[a].t - V[b].t; }); while(ids.length > BAL.vasMax){ delete V[ids.shift()]; }
    sayQ('🏳 '+(V[id].n || 'Улс')+' таны харьяат боллоо: '+BAL.vasDays+' хоног алба өгнө'); } });
  var now = Date.now(), last = S.bal.vt || now, hrs = Math.min(12, Math.max(0, (now - last)/36e5)); S.bal.vt = now; if(hrs <= 0) return;
  var g = 0, gr = 0; Object.keys(V).forEach(function(id){ var v = V[id]; if(now - v.t >= BAL.vasDays*864e5){ delete V[id]; return; } g += v.p*BAL.vasGold*hrs; gr += v.p*BAL.vasGrain*hrs; });
  S.bal.vg = (S.bal.vg || 0) + g; S.bal.vr = (S.bal.vr || 0) + gr;
  if(S.bal.vg >= 1){ var a = Math.floor(S.bal.vg); S.res.gold += a; S.bal.vg -= a; } if(S.bal.vr >= 1){ var b = Math.floor(S.bal.vr); S.res.grain = (S.res.grain || 0) + b; S.bal.vr -= b; }
}); }
setInterval(vasTick, 10000); W.balVasTick = vasTick;
ok(function(){ var _wb = wmBattle; wmBattle = function(e, tc, mm){ var v = e && e.t === 'kingdom' && vasAlive(e.id);
  if(v){ var dl = Math.ceil((BAL.vasDays*864e5 - (Date.now() - v.t))/864e5); sayQ('🏳 '+(e.n || 'Энэ улс')+' таны харьяат ('+dl+' хоног). Алба өгч байна, дайрах шаардлагагүй'); ok(function(){ refresh(); }); return; }
  return _wb.apply(this, arguments); }; });

// 7ж. Алт (бодит мөнгөөр авдаг): давтагддаг тулааны Алт өдөрт 25 хүртэл
BAL.altDay = 25;
W.balAlt = function(n){ n = Math.max(0, +n || 0); if(!n) return 0; var d = null; ok(function(){ d = day(S, 'balAD'); }); if(!d) return n;
  var g = Math.max(0, Math.min(n, BAL.altDay - d.n)); d.n += g; if(g < n && !d.w){ d.w = 1; sayQ('Өнөөдрийн тулааны Алт '+BAL.altDay+'-д хүрлээ. Маргааш дахин'); } return g; };

// 7з. 3v3: жинхэнэ Эло, ботоос оноо хязгаартай
W.balTaD = function(o, P, win, pt){ var d = win ? pt[0] : -pt[1];
  ok(function(){ var X = W.TA_ELO; if(!X) return; var Rm = X.get(), Ro = X.opp(o, P), K = ((S.ta && S.ta.en) || 0) < 10 ? 40 : 32, r = X.delta(Rm, Ro, K); d = win ? r[0] : -r[1];
    if(o && o.bot && win){ var b = day(S, 'balTB'); if(b.n >= 5 || Rm >= 1300) d = 0; else { b.n++; d = Math.max(1, Math.round(d/2)); } }
    if(o && !o.bot && o.u){ var dr = X.delta(Ro, Rm, 32); balTaHit(o.u, win ? -dr[1] : dr[0]); } });
  return d; };

// 7з2. Хамгаалагчийн Эло: дайрагч хамгаалагчид «оноо»-ны бичлэг үлдээнэ (taHit/{хамгаалагч}/h/{дайрагч}_{өдөр}),
// хамгаалагч орж ирэхдээ нийлбэрийг өөрийн Элод нэмээд бичлэгийг устгана. Firebase дүрэм зөвшөөрөөгүй бол чимээгүй алгасна.
function fbOn(){ try{ return typeof CL !== 'undefined' && CL.ok && CL.uid && typeof FBM !== 'undefined' && FBM && FBM.F; }catch(e){ return false; } }
W.balTaHit = function(def, dd){ ok(function(){ if(!fbOn() || !def || def === CL.uid) return; dd = Math.max(-40, Math.min(40, Math.round(+dd || 0))); if(!dd) return;
  var F = FBM.F, db = FBM.db, dn = Math.floor(Date.now()/864e5);
  F.setDoc(F.doc(db, 'taHit', def, 'h', CL.uid + '_' + dn), {from: CL.uid, d: dd}).catch(function(){}); }); };
function balTaHit(def, dd){ W.balTaHit(def, dd); }
var taPullT = 0;
W.balTaPull = function(){ ok(function(){ if(!fbOn() || !S || !S.ta || Date.now() - taPullT < 5*60*1000) return; taPullT = Date.now();
  var F = FBM.F, db = FBM.db, uid = CL.uid;
  F.getDocs(F.collection(db, 'taHit', uid, 'h')).then(function(sn){ var docs = sn.docs || []; if(!docs.length) return;
    return Promise.all(docs.map(function(x){ return F.deleteDoc(x.ref).then(function(){ var v = x.data() || {}; return Math.max(-40, Math.min(40, Math.round(+v.d || 0))); }, function(){ return 0; }); }))
      .then(function(a){ var sum = 0, n = 0; a.forEach(function(v){ if(v){ sum += v; n++; } }); if(!n) return;
        var X = W.TA_ELO; if(X) X.get(); S.ta.er = Math.max(0, (S.ta.er || 1000) + sum);
        sayQ('Хамгаалалт: '+n+' дайралт, Эло '+(sum >= 0 ? '+' : '−')+Math.abs(sum)+' → '+S.ta.er); ok(function(){ save(); }); }); }).catch(function(){}); }); };
setInterval(function(){ W.balTaPull(); }, 60*1000);

// 7и. Аян дайн: 13 ба 14-р бүлгийн хооронд үсрэлтгүй
ok(function(){ var _sp = stepP; stepP = function(ci, s){ if(ci < 13) return _sp.apply(this, arguments); var n = CSN(ci), b = Math.round(stepP0(12,3)*Math.pow(1.0285, CPOFF(ci) + s + 1)); return s === n - 1 ? Math.round(b*1.5) : b; }; });

// 8в. Сахиус: нэг баатарт олон сахиус зүүхэд нэмэгдэл аажмаар өснө (дээд тал нь +90%, 3 хүчтэй сахиус ≈ +60%).
//     Сахиус бүр ашигтай хэвээр, зөвхөн овоолохын хэт хүч багасна. Авсан сахиус хэвээр.
W.balRelSoft = function(x){ x = Math.max(0, +x || 0); return BAL.relCap*(1 - Math.exp(-x/BAL.relCap)); };
ok(function(){ var _rm = relicMul; relicMul = function(hid){ var o = _rm.apply(this, arguments); if(!hid || !BAL.on) return o;
  var a = 0, h = 0; try{ (S.heq && S.heq[hid] || []).forEach(function(id){ var r = RELICS.find(function(x){ return x.id === id; }); if(r){ if(r.st === 'atk') a += r.v/100; else h += r.v/100; } }); }catch(e){}
  return Object.assign({}, o, {a: o.a - a + balRelSoft(a), h: o.h - h + balRelSoft(h)}); }; });

// 8д. Барилгын зоосны үнэ: тухайн түвшний бүтэн сүргийн орлогын T(L) цагтай тэнцүү (Lv4-өөс: ~20 мин → 3 цаг; эхний 3 түвшин хуучнаараа).
//     Өмнө нь хамгийн үнэтэй гол гэр ч 1–25 минутын орлого байсан тул зоос ямар ч утгагүй байв.
//     I(L) = бүтэн сүрэг, бүх бараа зарсан үеийн цагийн орлого (sim, 2026-12-19). Хуучнаас хямдрахгүй.
W.BAL_INC = [3586,16108,30049,65039,117978,144703,218713,259552,303869,351666,402941,457695,515927,577639,642830,711499,783647,859274,938380,1020965,1107028,1196570,1289592,1386092,1486071];
W.balUpGold = function(k, L){ try{ var b = BUILD[k], g = BUILD.ger; if(!b || !b.up || !g || !g.up) return 0; L = Math.max(1, Math.min(25, Math.round(+L || 1))); if(L < BAL.upFrom) return 0;
  return Math.round(b.up/g.up*BAL_INC[L-1]*BAL.upT0*Math.pow(BAL.upTg, L-1)/10)*10; }catch(e){ return 0; } };
ok(function(){ var _uc = upCost; W.balUpCost0 = _uc; upCost = function(k){ var o = _uc.apply(this, arguments); if(!BAL.on || !o) return o; return Math.max(o, balUpGold(k, S.bld[k] || 1)); }; });

/* ================= ШИЛЖИЛТ (нэг удаа, зөөлөн) ================= */
function migrate(){ ok(function(){
  if(!S || !S.res) return; S.bal = S.bal || {};
  if(!S.bal.v){
    var mx = 0; ['meat','grain','wood','milk','wool'].forEach(function(k){ mx = Math.max(mx, Math.floor(S.res[k]||0)); });
    S.bal.capF = mx;                       // хуучин нөөцийг хасахгүй
    S.bal.v = BAL.v; S.bal.at = Date.now();
    if(!LOCAL) S.testPay = false;
    try{ mailAdd('⚖ Тоглоомын тэнцвэр шинэчлэгдлээ', 'Хүч, тулаан, эдийн засгийн дүрэм шинэчлэгдлээ. Таны барилга, цэрэг, баатар, нөөц бүгд хэвээр. Хүчний тоо шинэ томьёогоор тоологдоно.'); }catch(e){}
    try{ save(); }catch(e){}
  }
  arSeason();
}); }
var _mt = setInterval(function(){ if(typeof S !== 'undefined' && S && S.res){ clearInterval(_mt); migrate(); } }, 500);
setInterval(arSeason, 600000);
})();
