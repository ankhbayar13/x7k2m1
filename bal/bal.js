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
  upkeep: 0.5,                         // цэрэг бүр цагт 0.5·√шат тариа (2026-12-20: шатаар шугаман биш)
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
function upkeepPerH(){ var g = 0; ok(function(){ TR.forEach(function(T){ var a = ttArr(T.k); for(var i=0;i<10;i++) g += (a[i]||0)*BAL.upkeep*Math.sqrt(i+1); }); }); return g; }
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
function carDem(){ var m = lv('market'), d = {}; ok(function(){ ['meat','milk','wool','grain','wood','olz'].forEach(function(k){ d[k] = 60 + 40*m; }); ['airag','aaruul','tos','esgii','buuz'].forEach(function(k){ d[k] = 10 + 6*m; }); (window.WS2K || []).forEach(function(k){ d[k] = Math.max(2, Math.round((10 + 6*m)*Math.min(1, 24/(ITEMS[k].p || 24)))); }); if(car && d[car.want] != null) d[car.want] *= 2; }); return d; }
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
    ['olz','meat','milk','wool','grain','wood','airag','aaruul','tos','esgii','buuz'].concat(window.WS2K || []).forEach(function(k){ var n = Math.floor(S.res[k] || 0), q = Math.min(n, Math.floor(car.dem[k] || 0));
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
    /* Бот: ялах, ялагдах хоёулаа хагас (өмнө нь ялалт хагас, ялагдал бүтэн тул ботуудтай тоглох тусам Эло буурдаг байсан).
       Өдөрт ботыг 5 ялсны дараа эсвэл 1300+ Элод боттой тулаан Эло өөрчлөхгүй (дасгал) */
    if(o && o.bot){ var b = day(S, 'balTB'); if(b.n >= 5 || Rm >= 1300) d = 0; else { if(win) b.n++; d = (d < 0 ? -1 : 1) * Math.max(1, Math.round(Math.abs(d)/2)); } }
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
W.balTaPull = function(){ ok(function(){ if(!fbOn() || !S || !S.ta || Date.now() - taPullT < 15*60*1000) return; try{ if(document.visibilityState === 'hidden') return; }catch(e){} taPullT = Date.now();
  var F = FBM.F, db = FBM.db, uid = CL.uid;
  F.getDocs(F.collection(db, 'taHit', uid, 'h')).then(function(sn){ var docs = sn.docs || []; if(!docs.length) return;
    return Promise.all(docs.map(function(x){ return F.deleteDoc(x.ref).then(function(){ var v = x.data() || {}; return {u: String(v.from || ''), d: Math.max(-40, Math.min(40, Math.round(+v.d || 0)))}; }, function(){ return {d: 0}; }); }))
      .then(function(a){ var sum = 0, n = 0, dd = Math.floor((Date.now() + 8*36e5)/864e5), A = S.ta;
        /* Хамгаалалтын ялалтаас өдөрт +40 Эло хүртэл (хасалт хязгааргүй). Тайланд хадгална (харьцуулан дайрахад) */
        if(A.hgd !== dd){ A.hgd = dd; A.hg = 0; }
        A.dl = A.dl || [];
        a.forEach(function(v){ if(!v || !v.d) return; var d = v.d; if(d > 0){ d = Math.max(0, Math.min(d, 40 - (A.hg || 0))); A.hg = (A.hg || 0) + d; } sum += d; n++;
          if(v.u) A.dl.push({u: v.u, d: v.d, t: Date.now()}); });
        A.dl = A.dl.slice(-10); if(!n) return;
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

/* ================= 9. ХАМГААЛАЛТ, МОДЕРАЦИ, АЛДАА (2026-12-18) =================
   - Хадгалалт ачаалах алдаа: хуучин хадгалалтыг дарж бичихгүй, тоглогчид сонголт өгнө
   - Алдааны бүртгэл: тоглогчдын утсанд гарсан алдаа админы самбарт ирнэ (errs)
   - Хоёр утас: серверийн цаг, төхөөрөмжийн тэмдгээр харьцуулна
   - Админ: бүх нийтийн жагсаалтаас нуугдана, 999 саяыг асааж/унтраана
   - Гомдол, чат хаах, бүртгэл хаах, нэр/зураг цэвэрлэх (mod, rep)
   - Нэр, чатын муу үгийн шүүлтүүр */
var SEC = W.BAL_SEC = { admPid: 436364,
  hideW: {lb:1, duel:1, feed:1, taHit:1, ctm:1, raid:1, ewar:1},   // админ эдгээрт бичихгүй
  hideR: {lb:1, duel:1, feed:1, raid:1},                          // бусад тоглогчид эдгээрээс админыг харахгүй
  outH: '' };
function lsG(k){ try{ return localStorage.getItem(k); }catch(e){ return null; } }
function lsS(k, v){ try{ localStorage.setItem(k, v); }catch(e){} }
function isA(){ try{ return !!isAdm(); }catch(e){ return false; } }
function fbx(){ try{ return (typeof FBM !== 'undefined' && FBM && FBM.F && FBM.db) ? FBM : null; }catch(e){ return null; } }
function clOk(){ try{ return !!(CL && CL.ok && CL.uid); }catch(e){ return false; } }
function tsN(x){ try{ if(!x) return 0; if(typeof x === 'number') return x; if(x.toMillis) return x.toMillis(); return +x || 0; }catch(e){ return 0; } }
function sxE(s){ return String(s == null ? '' : s).replace(/[&<>"']/g, function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); }
function sy(t){ try{ say(t); }catch(e){} }
function pidS(u){ try{ return pidOf(u); }catch(e){ return 0; } }
function sxDt(ms){ try{ var d = new Date(ms); return (d.getMonth()+1)+'/'+d.getDate()+' '+String(d.getHours()).padStart(2,'0')+':'+String(d.getMinutes()).padStart(2,'0'); }catch(e){ return ''; } }
var DEV = (function(){ var v = lsG('dxx_dev'); if(!v){ v = Math.random().toString(36).slice(2, 10) + Date.now().toString(36).slice(-4); lsS('dxx_dev', v); } return v; })();

// 9.1 Алдааны бүртгэл: сесс тутам ≤5, өдөрт ≤15 (утас бүрээс), давхардалгүй
var sxER = {n: 0, seen: {}, q: []};
function erFlush(){ var f = fbx(); if(!f || !sxER.q.length || !clOk()) return; var F = f.F, a = sxER.q.splice(0, sxER.q.length);
  a.forEach(function(x){ try{ F.addDoc(F.collection(f.db, 'errs'), {u: CL.uid, v: String(W.UPDB || '').slice(0, 20), m: x.m, s: x.s, k: x.k, p: pidS(CL.uid), d: String(navigator.userAgent || '').slice(0, 80), t: F.serverTimestamp()}).catch(function(){}); }catch(e){} }); }
W.balErr = function(m, s, k){ try{
  m = String(m || '').slice(0, 200); if(!m) return;
  if(/Script error|ResizeObserver|extension:|webkit-masked-url|permission-denied|Failed to fetch|NetworkError|Load failed|network|offline|unavailable|deadline|quota|AbortError/i.test(m + ' ' + (s || ''))) return;
  var key = m.slice(0, 80); if(sxER.seen[key]) return; sxER.seen[key] = 1; if(++sxER.n > 5) return;
  var day = new Date().toISOString().slice(0, 10), c = {}; try{ c = JSON.parse(lsG('dxx_errc') || '{}') || {}; }catch(e){ c = {}; }
  if(c.d !== day) c = {d: day, n: 0}; if(c.n >= 15) return; c.n++; lsS('dxx_errc', JSON.stringify(c));
  sxER.q.push({m: m, s: String(s || '').slice(0, 600), k: String(k || 'js').slice(0, 10)}); setTimeout(erFlush, 3000);
}catch(e){} };
W.addEventListener('error', function(e){ try{ if(e && e.target && e.target !== W && e.target.tagName) return; var er = e && e.error;
  balErr((e && e.message) || (er && er.message), (er && er.stack) || ((e && e.filename || '') + ':' + (e && e.lineno || 0)), 'js'); }catch(x){} }, true);
W.addEventListener('unhandledrejection', function(e){ try{ var r = e && e.reason; balErr((r && (r.message || r.code)) || String(r), r && r.stack, 'pr'); }catch(x){} });
setInterval(erFlush, 20000);

// 9.2 Хадгалалт ачаалах алдаа: тоглоом шинээр эхэлж хуучныг дарж бичихгүй
var sxLE = {wait: 0};
function leShow(){ if(!W.DXX_LOADERR || document.getElementById('balle')) return;
  balErr('LOADERR ' + String(W.DXX_LOADERR).slice(0, 120), W.DXX_LOADERR, 'load');
  var o = document.createElement('div'); o.id = 'balle';
  o.style.cssText = 'position:fixed;left:0;top:0;right:0;bottom:0;z-index:99998;background:#1b120ae6;display:flex;align-items:center;justify-content:center;padding:18px;font:15px sans-serif';
  o.innerHTML = '<div style="background:#2b1d12;border:3px solid #c9972b;border-radius:12px;padding:16px;max-width:340px;color:#ffe9b0;text-align:center"><div style="font-size:38px">⚠</div><h3 style="color:#ffd770;margin:6px 0">Хадгалалтыг ачаалж чадсангүй</h3><div style="font-size:13px;margin-bottom:12px">Таны тоглоом устаагүй. Хуулбар нь энэ утсанд хадгалагдсан, алдааг админд мэдэгдлээ. Сонгоно уу:</div>'
    + '<button class="btn" style="width:100%;margin:4px 0" onclick="location.reload()">🔄 Дахин ачаалах</button>'
    + '<button class="btn" style="width:100%;margin:4px 0" onclick="balLeCloud()">☁ Cloud-аас сэргээх</button>'
    + '<button class="btn red" style="width:100%;margin:4px 0" onclick="balLeNew()">Шинээр эхлэх</button></div>';
  document.body.appendChild(o); }
W.balLeCloud = async function(){ var f = fbx();
  if(!f || !clOk()){ var o = document.getElementById('balle'); if(o) o.remove(); sxLE.wait = 1; sy('Хөрөг → ☁ Cloud-д нэвтэрнэ үү. Нэвтэрмэгц сэргээх цонх дахин гарна'); return; }
  try{ var sn = await f.F.getDoc(f.F.doc(f.db, 'saves', CL.uid)); var d = sn.exists() ? sn.data().d : null;
    if(!d || !acUnpack(d)){ sy('Cloud дээр уншигдах хадгалалт алга'); return; }
    if(d.dev) lsS('dxx_cts', String(tsN(d.ts))); clAdopt(d, CL.uid); }catch(e){ sy('Сэргээж чадсангүй. Интернетээ шалгана уу'); } };
W.balLeNew = function(){ dxAsk('Шинэ тоглоом эхлэх үү? Хуучин хадгалалтын хуулбар утсанд үлдэнэ. Cloud-д нэвтэрсэн бол cloud дээрх хуучин тоглоом шинээр дарагдана.', 'Тийм, шинээр', function(){
  W.DXX_LOADERR = null; var o = document.getElementById('balle'); if(o) o.remove(); try{ save(); }catch(e){} try{ refresh(); }catch(e){} }); };
setTimeout(leShow, 1200);
setInterval(function(){ if(sxLE.wait && W.DXX_LOADERR && clOk()){ sxLE.wait = 0; leShow(); } }, 3000);

// 9.3 Хоёр утас: хадгалалт бүрт төхөөрөмж (dev) + серверийн цаг (ts) нэмнэ.
var sxSY = {off: null, noF: 0, chk: 0, ask: 0};
function syNewer(d, me){ if(!d || !d.dev || !d.ts || d.dev === DEV) return 0; var ts = tsN(d.ts), base = +(lsG('dxx_cts') || 0) || me || 0; return ts > base + 1000 ? ts : 0; }
W.balSyncNewer = function(d, t, me){ try{ if(d && d.dev && d.ts){ var n = syNewer(d, me); if(n){ lsS('dxx_cts', String(n)); return true; } return false; } }catch(e){} return t > me + 3000; };
async function syAfter(){ try{ if(sxSY.off == null){ var f = fbx(); if(!f || !clOk()) return; var sn = await f.F.getDoc(f.F.doc(f.db, 'saves', CL.uid)); var ts = sn.exists() ? tsN(sn.data().ts) : 0; if(!ts) return; sxSY.off = ts - Date.now(); lsS('dxx_cts', String(ts)); return; }
  lsS('dxx_cts', String(Date.now() + sxSY.off)); }catch(e){} }
function syAsk(d, n){ if(sxSY.ask || document.getElementById('balsy')) return; sxSY.ask = 1;
  var o = document.createElement('div'); o.id = 'balsy'; o.style.cssText = 'position:fixed;left:0;top:0;right:0;bottom:0;z-index:99997;background:#0009;display:flex;align-items:center;justify-content:center;padding:18px;font:15px sans-serif';
  o.innerHTML = '<div style="background:#2b1d12;border:3px solid #c9972b;border-radius:12px;padding:16px;max-width:340px;color:#ffe9b0;text-align:center"><div style="font-size:34px">📱📱</div><div style="margin:8px 0 12px">Энэ бүртгэлээр өөр утсан дээр сүүлд тоглосон байна. Аль утасны тоглоомыг үлдээх вэ?</div>'
    + '<button class="btn" style="width:100%;margin:4px 0" id="balsy1">Тэр утасны тоглоомыг ачаалах</button><button class="btn" style="width:100%;margin:4px 0;background:#5b3d1e" id="balsy2">Энэ утасны тоглоомыг үлдээх</button></div>';
  document.body.appendChild(o);
  o.querySelector('#balsy1').onclick = function(){ o.remove(); lsS('dxx_cts', String(n)); clAdopt(d.d, CL.uid); };
  o.querySelector('#balsy2').onclick = function(){ o.remove(); sxSY.ask = 0; lsS('dxx_cts', String(n)); sxSY.chk = Date.now(); try{ CL.sync = 1; }catch(e){} try{ clPush(true); }catch(e){} }; }
ok(function(){ var _cp = clPush; clPush = async function(){ if(W.DXX_LOADERR || W.DXX_BAN || sxSY.ask) return false;
  try{ var f = fbx(); if(f && clOk() && !W.__BT && !sxSY.noF && Date.now() - sxSY.chk > 300000){ sxSY.chk = Date.now();
    var sn = await f.F.getDoc(f.F.doc(f.db, 'saves', CL.uid)); if(sn.exists()){ var d = sn.data(), n = syNewer(d, +(lsG('dxx_cst') || 0)); if(n && d.d && acUnpack(d.d)){ syAsk(d, n); return false; } } } }catch(e){}
  return _cp.apply(this, arguments); }; });

// 9.4 Firebase давхарга: админы бичилтийг нуух, бусдын уншилтаас админыг шүүх, хадгалалтад dev/ts нэмэх
function rootOf(r){ try{ if(!r) return ''; if(r.__r) return r.__r; if(typeof r.path === 'string') return r.path.split('/')[0]; }catch(e){} return ''; }
function sxPath(r){ try{ return typeof r.path === 'string' ? r.path : ''; }catch(e){ return ''; } }
function admHide(){ try{ return isA() && !(S && S.admHide === 0); }catch(e){ return false; } }
function hideW(ref){ return admHide() && !!SEC.hideW[sxPath(ref).split('/')[0]]; }
function idAdm(id){ id = String(id || ''); if(!id) return false; return pidS(id) === SEC.admPid || pidS(id.replace(/^[a-z]{1,3}_/, '')) === SEC.admPid; }
W.balIdAdm = idAdm;
function sxFilt(snap, rt){ try{ if(!snap || !snap.docs || !SEC.hideR[rt] || isA()) return snap;
  var keep = snap.docs.filter(function(x){ if(idAdm(x.id)) return false; try{ var v = x.data() || {}; if((v.uid && idAdm(v.uid)) || +v.pid === SEC.admPid) return false; }catch(e){} return true; });
  if(keep.length === snap.docs.length) return snap;
  var o = Object.create(snap); Object.defineProperty(o, 'docs', {value: keep}); Object.defineProperty(o, 'size', {value: keep.length}); Object.defineProperty(o, 'empty', {value: !keep.length});
  o.forEach = function(cb, t){ keep.forEach(cb, t); }; return o; }catch(e){ return snap; } }
function wrapF(F){ if(!F || F.__bal) return F; var H = Object.assign({}, F); H.__bal = 1;
  if(F.query) H.query = function(r){ var q = F.query.apply(this, arguments); try{ var rt = rootOf(r); if(rt && q && typeof q === 'object') q.__r = rt; }catch(e){} return q; };
  if(F.getDocs) H.getDocs = function(q){ var rt = rootOf(q); return F.getDocs.apply(this, arguments).then(function(s){ return sxFilt(s, rt); }); };
  if(F.onSnapshot) H.onSnapshot = function(q){ var a = Array.prototype.slice.call(arguments), rt = rootOf(q);
    if(rt && SEC.hideR[rt]) for(var i = 1; i < a.length; i++){ if(typeof a[i] === 'function'){ (function(cb){ a[i] = function(s){ return cb.call(this, sxFilt(s, rt)); }; })(a[i]); break; } }
    return F.onSnapshot.apply(this, a); };
  if(F.setDoc) H.setDoc = function(ref, data){ if(hideW(ref)) return Promise.resolve(); var a = Array.prototype.slice.call(arguments), self = this;
    if(/^saves\//.test(sxPath(ref)) && data && data.d && !sxSY.noF && !W.__BT && F.serverTimestamp){
      var b = a.slice(); b[1] = Object.assign({}, data, {dev: DEV, ts: F.serverTimestamp()});
      return F.setDoc.apply(self, b).then(function(r){ syAfter(); return r; }, function(e){ if(/permission/i.test(String((e && (e.code || e.message)) || ''))){ sxSY.noF = 1; return F.setDoc.apply(self, a); } throw e; }); }
    return F.setDoc.apply(this, a); };
  if(F.updateDoc) H.updateDoc = function(ref){ if(hideW(ref)) return Promise.resolve(); return F.updateDoc.apply(this, arguments); };
  if(F.addDoc) H.addDoc = function(ref){ if(hideW(ref)) return Promise.resolve({id: 'h' + Date.now()}); return F.addDoc.apply(this, arguments); };
  return H; }
var sxADS = {done: 0};
async function admSetup(){ var f = fbx(); if(!f || !clOk() || !admHide()) return; sxADS.done = 1; var F = f.F, db = f.db, u = CL.uid;
  var ds = [['lb', u], ['duel', 'k_' + u], ['duel', 'ta_' + u], ['duel', 'w_' + u], ['duel', 'wc_' + u], ['raid', u]];
  for(var i = 0; i < ds.length; i++){ try{ await F.deleteDoc(F.doc(db, ds[i][0], ds[i][1])); }catch(e){} } }
setInterval(function(){ try{ var f = fbx(); if(f && !f.F.__bal) FBM.F = wrapF(f.F); if(!sxADS.done && f && clOk() && admHide()) admSetup(); }catch(e){} }, 400);

// 9.5 Админы 999 сая нөөц: асаах/унтраах
ok(function(){ var _at = admTick; admTick = function(){ try{ if(S && S.admInf === 0) return; }catch(e){} return _at.apply(this, arguments); }; });

// 9.6 Муу үгийн шүүлтүүр (кирилл, латин, тоо-үсэг солих, давхар үсгийг танина)
var sxTR = {'а':'a','б':'b','в':'v','г':'g','д':'d','е':'e','ё':'e','ж':'j','з':'z','и':'i','й':'i','к':'k','л':'l','м':'m','н':'n','о':'o','ө':'o','п':'p','р':'r','с':'s','т':'t','у':'u','ү':'u','ф':'f','х':'h','ц':'ts','ч':'ch','ш':'sh','щ':'sh','ъ':'','ы':'i','ь':'','э':'e','ю':'iu','я':'ia',
  'x':'h','y':'i','w':'v','q':'k','0':'o','1':'i','3':'e','4':'a','@':'a','$':'s','!':'i'};
var BADS = ['pizd','pisd','gichi','novsh','shalz','ianhan','huja','soiz','ologchin','ulugchin','bliad','bliat','pidor','pidar','mudak','fuck','fuk','bitch','niga','niger','nigr','porn'];
var BADX = ['hui','huts'], BADP = ['suka','dick','shit'], sxRES = ['admin','moder','sistem','gm'];
function sxNrm(w){ w = String(w || '').toLowerCase(); var o = ''; for(var i = 0; i < w.length; i++){ var c = w[i]; o += (sxTR[c] != null) ? sxTR[c] : c; } return o.replace(/[^a-z]/g, '').replace(/(.)\1+/g, '$1'); }
function badTok(w){ var n = sxNrm(w); if(!n) return false; for(var i = 0; i < BADS.length; i++) if(n.indexOf(BADS[i]) >= 0) return true;
  if(BADX.indexOf(n) >= 0) return true; for(var j = 0; j < BADP.length; j++) if(n.indexOf(BADP[j]) === 0 && n.length <= BADP[j].length + 3) return true; return false; }
W.balBad = function(s){ return String(s || '').split(/\s+/).some(badTok) || badTok(String(s || '').replace(/\s+/g, '')) && sxNrm(s).length <= 12; };
W.balRes = function(s){ return String(s || '').split(/[\s_.\-]+/).some(function(w){ var n = sxNrm(w); return sxRES.some(function(r){ return r === 'gm' ? n === 'gm' : n.indexOf(r) === 0; }); }); };
W.balMask = function(s){ return String(s == null ? '' : s).replace(/\S+/g, function(w){ return badTok(w) ? '*'.repeat(w.length) : w; }); };
ok(function(){ var _cc = chClean; chClean = function(){ return balMask(_cc.apply(this, arguments)); }; });
ok(function(){ var _cn = chNm; chNm = function(){ return balMask(_cn.apply(this, arguments)); }; });
ok(function(){ var _sn = setName; setName = async function(v){ if(!isA() && (balBad(v) || balRes(v))){ sy('Энэ нэрийг авах боломжгүй. Өөр нэр сонго'); return false; } return _sn.apply(this, arguments); }; });

// 9.7 Профайл зураг: буруу файлд мэдэгдэнэ, сонгосон зураг шууд хадгалагдана
ok(function(){ pickImg = function(inp){ var fl = inp && inp.files && inp.files[0]; if(!fl) return;
  if(fl.type && !/^image\//.test(fl.type)){ sy('Зөвхөн зураг (JPG, PNG) сонгоно уу'); return; }
  if(fl.size > 20e6){ sy('Зураг хэт том байна (20MB-аас бага)'); return; }
  var rd = new FileReader(); rd.onerror = function(){ sy('Зургийг уншиж чадсангүй'); };
  rd.onload = function(){ var im = new Image(); im.onerror = function(){ sy('Энэ зургийг нээж чадсангүй. JPG эсвэл PNG сонгоно уу'); };
    im.onload = function(){ try{ var c = document.createElement('canvas'); c.width = c.height = 128; var g = c.getContext('2d'), s = Math.min(im.width, im.height);
      g.drawImage(im, (im.width - s)/2, (im.height - s)/2, s, s, 0, 0, 128, 128); S.prof.img = c.toDataURL('image/jpeg', 0.85); S.prof.sp = S.prof.sp || '';
      sy('Зураг хадгалагдлаа'); try{ refresh(); }catch(e){} try{ save(); }catch(e){} setTimeout(function(){ try{ clPushL(true); }catch(e){} }, 1500);
    }catch(e){ sy('Зургийг боловсруулж чадсангүй'); } };
    im.src = rd.result; };
  rd.readAsDataURL(fl); }; });

// 9.8 Модераци: mod/{uid} = {mu: чат хаасан хугацаа, bu: бүртгэл хаасан хугацаа, cl: цэвэрлэсэн цаг, why}
var sxMOD = {d: {}, t: 0};
async function modLoad(){ var f = fbx(); if(!f || !clOk() || isA() || W.__BT) return; try{ var sn = await f.F.getDoc(f.F.doc(f.db, 'mod', CL.uid)); sxMOD.d = sn.exists() ? (sn.data() || {}) : {}; sxMOD.t = Date.now(); modApply(); }catch(e){} }
function banShow(d){ if(document.getElementById('balban')) return; var o = document.createElement('div'); o.id = 'balban';
  o.style.cssText = 'position:fixed;left:0;top:0;right:0;bottom:0;z-index:99999;background:#1b120a;display:flex;align-items:center;justify-content:center;padding:20px;font:16px sans-serif;color:#ffe9b0;text-align:center';
  o.innerHTML = '<div style="max-width:320px"><div style="font-size:44px">⛔</div><h3 style="color:#ffd770">Таны бүртгэлийг хаасан</h3><div>' + sxDt(tsN(d.bu)) + ' хүртэл тоглох боломжгүй.' + (d.why ? '<br>Шалтгаан: ' + sxE(String(d.why).slice(0, 120)) : '') + '</div></div>';
  document.body.appendChild(o); }
function modApply(){ var d = sxMOD.d || {}, now = Date.now();
  W.DXX_BAN = tsN(d.bu) > now ? tsN(d.bu) : 0;
  if(W.DXX_BAN) banShow(d); else { var o = document.getElementById('balban'); if(o) o.remove(); }
  var cl = tsN(d.cl); try{ if(cl && S && S.prof && cl > (S.modClr || 0)){ S.modClr = cl; var nm = (typeof randName === 'function') ? randName() : 'Хаан';
    S.prof.img = ''; S.prof.sp = ''; S.prof.name = nm; S.prof.nameKey = '';
    try{ mailAdd('⚠ Профайл цэвэрлэгдлээ', 'Таны нэр эсвэл зураг дүрэм зөрчсөн тул админ цэвэрлэлээ. Шинэ нэр: ' + nm + '. Хөрөг дотроос өөр нэр, зураг сонгож болно.'); }catch(e){}
    try{ save(); }catch(e){} try{ refresh(); }catch(e){} setTimeout(function(){ try{ clPushL(true); }catch(e){} }, 1500); } }catch(e){} }
var _ml = setInterval(function(){ if(clOk() && fbx()){ clearInterval(_ml); modLoad(); setInterval(modLoad, 600000); } }, 2000);

// 9.9 Чат: хаагдсан бол бичихгүй, ижил зурвас 60 секундэд давтахгүй, гомдол илгээх товч
var sxCS = {t: 0, m: ''};
ok(function(){ var _cs = chatSend; chatSend = async function(){ var i = document.getElementById('chin'), v = i ? String(i.value || '').trim() : '', now = Date.now();
  if(!isA()){ var mu = tsN(sxMOD.d && sxMOD.d.mu); if(mu > now){ sy('Таныг чатаас ' + sxDt(mu) + ' хүртэл хаасан'); return; } if(W.DXX_BAN) return;
    if(v && v === sxCS.m && now - sxCS.t < 60000){ sy('Ижил зурвасыг дахин бүү илгээ'); return; } }
  if(v){ sxCS.m = v; sxCS.t = now; } return _cs.apply(this, arguments); }; });
ok(function(){ var _cd = chatDraw; chatDraw = function(){ var r = _cd.apply(this, arguments); try{
  if(typeof CHT === 'undefined' || !CHT.sel) return r; var m = (CHT.msgs || []).find(function(x){ return x.id === CHT.sel; }); if(!m || m.uid === CL.uid) return r;
  var l = document.getElementById('chl2'); if(!l) return r; var a = l.querySelector('.kA'); if(!a || a.querySelector('.balrep')) return r;
  var b = document.createElement('button'); b.className = 'balrep'; b.textContent = '⚠ Гомдол'; b.onclick = function(e){ e.stopPropagation(); balReport(m.id); }; a.appendChild(b);
  if(isA()){ var c = document.createElement('button'); c.className = 'balrep'; c.textContent = '🔇 1 өдөр'; c.onclick = function(e){ e.stopPropagation(); secMod(m.uid, 'm1'); }; a.appendChild(c); }
}catch(e){} return r; }; });
W.balReport = function(mid){ var m = (CHT.msgs || []).find(function(x){ return x.id === mid; }); if(!m || !clOk()) return;
  var day = new Date().toISOString().slice(0, 10), st = {}; try{ st = JSON.parse(lsG('dxx_rep') || '{}') || {}; }catch(e){}
  if(st.d !== day) st = {d: day, n: 0, g: {}}; st.g = st.g || {};
  if(st.n >= 10){ sy('Өнөөдөр 10 гомдол илгээсэн байна'); return; } if(st.g[m.uid]){ sy('Энэ хүний талаар өнөөдөр гомдол илгээсэн'); return; }
  dxAsk('Энэ зурвасыг админд гомдол болгон илгээх үү? (Муу үг, зохисгүй зураг, спам)', 'Илгээх', async function(){ var f = fbx(); if(!f) return;
    try{ var F = f.F; await F.addDoc(F.collection(f.db, 'rep'), {from: CL.uid, fp: pidS(CL.uid), tg: m.uid, tp: pidS(m.uid), tn: String(chNm(m) || '').slice(0, 20), m: String(m.m || '').slice(0, 120),
        im: (m.im && String(m.im).length < 9000) ? String(m.im) : '', mid: String(m.id), room: (CHT.room == null ? -1 : +CHT.room), t: F.serverTimestamp()});
      st.n++; st.g[m.uid] = 1; lsS('dxx_rep', JSON.stringify(st)); sy('Гомдол илгээгдлээ. Баярлалаа'); }catch(e){ sy('Гомдол илгээж чадсангүй'); } }); };

// 9.10 Supabase DM: өрөөний нэрээр бусдын захиа уншигдах эрсдэлтэй тул асаахгүй
ok(function(){ var _sa = sbApply; sbApply = function(c){ c = Object.assign({}, c || {}); c.dm = 0; return _sa.call(this, c); }; });
ok(function(){ var _ss = sbSet; sbSet = function(k){ if(k === 'dm'){ sy('Supabase DM-ийг асаахгүй: өрөөний нэрээр бусдын захиаг уншиж болох эрсдэлтэй'); return; } return _ss.apply(this, arguments); }; });

// 9.11 Админы самбар: хамгаалалт, гомдол, хаалт, алдаа
function secRe(){ try{ if(typeof cur !== 'undefined' && cur === 'cloud') fillMA(); }catch(e){} }
function secOut(h){ SEC.outH = h; var o = document.getElementById('secOut'); if(o) o.innerHTML = h; else secRe(); }
async function secMod(uid, kind, why){ if(!isA() || !uid) return; var f = fbx(); if(!f) return; var now = Date.now(), d = {t: now};
  if(kind === 'm1') d.mu = now + 864e5; else if(kind === 'm7') d.mu = now + 7*864e5; else if(kind === 'b30') d.bu = now + 30*864e5; else if(kind === 'cl') d.cl = now; else if(kind === 'free'){ d.mu = 0; d.bu = 0; } else return;
  if(why) d.why = String(why).slice(0, 120);
  try{ await f.F.setDoc(f.F.doc(f.db, 'mod', uid), d, {merge: true}); sy('#' + pidS(uid) + ': ' + ({m1: 'чат 1 өдөр хаалаа', m7: 'чат 7 хоног хаалаа', b30: 'бүртгэл 30 хоног хаалаа', cl: 'нэр, зураг цэвэрлэгдэнэ', free: 'хаалтыг цуцаллаа'})[kind]); }
  catch(e){ sy('Алдаа: ' + ((e && e.code) || '') + ' (Firebase дүрэм нэмсэн эсэхийг шалгана уу)'); } }
W.secMod = secMod;
function repRow(id, x){ var t = tsN(x.t);
  return '<div style="border-top:1px solid #5b3d1e;padding:6px 0" id="rp_' + sxE(id) + '"><div class="sm">' + (x.im && /^data:image\/(jpeg|png|webp);base64,/.test(x.im) ? '<img src="' + sxE(x.im) + '" style="width:32px;height:32px;border-radius:6px;vertical-align:middle;margin-right:6px">' : '')
    + '<b>#' + sxE(x.tp) + ' ' + sxE(x.tn) + '</b>: “' + sxE(x.m) + '”<br><span style="opacity:.7">гомдол #' + sxE(x.fp) + ' · ' + sxDt(t) + '</span></div>'
    + '<div style="display:flex;flex-wrap:wrap;gap:4px;margin-top:4px">'
    + '<button class="btn" style="padding:2px 8px" onclick="secA(\'mod\',\'' + sxE(x.tg) + '\',\'m1\')">🔇 1 өдөр</button>'
    + '<button class="btn" style="padding:2px 8px" onclick="secA(\'mod\',\'' + sxE(x.tg) + '\',\'m7\')">🔇 7 хоног</button>'
    + '<button class="btn red" style="padding:2px 8px" onclick="secA(\'mod\',\'' + sxE(x.tg) + '\',\'b30\')">⛔ 30 хоног</button>'
    + '<button class="btn" style="padding:2px 8px" onclick="secA(\'mod\',\'' + sxE(x.tg) + '\',\'cl\')">🧹 Нэр, зураг</button>'
    + '<button class="btn" style="padding:2px 8px" onclick="secA(\'msg\',\'' + sxE(x.mid) + '\',' + (+x.room || 0) + ')">🗑 Зурвас</button>'
    + '<button class="btn" style="padding:2px 8px;background:#5b3d1e" onclick="secA(\'dis\',\'' + sxE(id) + '\')">✓ Хаах</button></div></div>'; }
W.secA = async function(a, x, y){ if(!isA()) return; var f = fbx(), F = f && f.F, db = f && f.db;
  try{
    if(a === 'inf'){ S.admInf = (S.admInf === 0) ? 1 : 0; save(); sy(S.admInf ? 'Хязгааргүй нөөц асаалаа' : 'Хязгааргүй нөөц унтарлаа (одоо байгаа нөөц хэвээр)'); secRe(); return; }
    if(a === 'hide'){ S.admHide = (S.admHide === 0) ? 1 : 0; save(); if(S.admHide){ sxADS.done = 0; } sy(S.admHide ? 'Та бусдаас нуугдлаа' : 'Та жагсаалтад дахин харагдана'); secRe(); return; }
    if(!f){ sy('Интернет холбогдоогүй'); return; }
    if(a === 'rep'){ secOut('<div class="sm">Ачаалж байна…</div>'); var s = await F.getDocs(F.query(F.collection(db, 'rep'), F.orderBy('t', 'desc'), F.limit(30)));
      secOut(s.docs.length ? '<div class="sm"><b>Гомдол (' + s.docs.length + ')</b></div>' + s.docs.map(function(d){ return repRow(d.id, d.data() || {}); }).join('') : '<div class="sm">Гомдол алга</div>'); return; }
    if(a === 'mod'){ await secMod(x, y); return; }
    if(a === 'msg'){ var ref = (+y >= 0) ? F.doc(db, 'clanchat', 'c' + (+y), 'm', String(x)) : F.doc(db, 'chat', String(x)); await F.deleteDoc(ref); sy('Зурвас устгагдлаа'); return; }
    if(a === 'dis'){ await F.deleteDoc(F.doc(db, 'rep', String(x))); var r = document.getElementById('rp_' + x); if(r) r.remove(); SEC.outH = (document.getElementById('secOut') || {}).innerHTML || ''; return; }
    if(a === 'id'){ var p = String(((document.getElementById('sec_id') || {}).value) || '').replace(/\D/g, ''); if(p.length !== 6){ sy('ID 6 оронтой байна'); return; }
      var q = await F.getDocs(F.query(F.collection(db, 'lb'), F.where('pid', '==', +p), F.limit(1))); if(!q.docs.length){ sy('#' + p + ' тоглогч олдсонгүй'); return; }
      var why = String(((document.getElementById('sec_why') || {}).value) || '').trim(); await secMod(q.docs[0].id, x, why); return; }
    if(a === 'mods'){ secOut('<div class="sm">Ачаалж байна…</div>'); var m = await F.getDocs(F.query(F.collection(db, 'mod'), F.orderBy('t', 'desc'), F.limit(30))), now = Date.now();
      var rows = m.docs.map(function(d){ var v = d.data() || {}, mu = tsN(v.mu), bu = tsN(v.bu); if(mu <= now && bu <= now) return '';
        return '<div class="row" style="padding:3px 0"><span class="sm">#' + pidS(d.id) + (bu > now ? ' ⛔ ' + sxDt(bu) : '') + (mu > now ? ' 🔇 ' + sxDt(mu) : '') + (v.why ? ' · ' + sxE(v.why) : '') + '</span><button class="btn" style="padding:2px 8px" onclick="secA(\'mod\',\'' + sxE(d.id) + '\',\'free\')">Чөлөөлөх</button></div>'; }).join('');
      secOut(rows ? '<div class="sm"><b>Хаагдсан тоглогчид</b></div>' + rows : '<div class="sm">Одоо хаагдсан хүн алга</div>'); return; }
    if(a === 'err'){ secOut('<div class="sm">Ачаалж байна…</div>'); var es = await F.getDocs(F.query(F.collection(db, 'errs'), F.orderBy('t', 'desc'), F.limit(60))), G = {};
      SEC.errIds = es.docs.map(function(d){ return d.id; });
      es.docs.forEach(function(d){ var v = d.data() || {}, k = String(v.m || '').slice(0, 80); var g = G[k] || (G[k] = {n: 0, v: {}, u: {}, t: 0, s: v.s || '', k: v.k || ''}); g.n++; g.v[v.v || '?'] = 1; g.u[v.u || '?'] = 1; g.t = Math.max(g.t, tsN(v.t)); });
      var ks = Object.keys(G).sort(function(p, q){ return G[q].n - G[p].n; });
      secOut(ks.length ? '<div class="sm"><b>Алдаа (сүүлийн ' + es.docs.length + ')</b> <button class="btn" style="padding:2px 8px;background:#5b3d1e" onclick="secA(\'errclr\')">Цэвэрлэх</button></div>' + ks.map(function(k){ var g = G[k];
        return '<div style="border-top:1px solid #5b3d1e;padding:4px 0" class="sm"><b>' + g.n + '×</b> ' + sxE(k) + '<br><span style="opacity:.7">' + Object.keys(g.u).length + ' тоглогч · ' + sxE(Object.keys(g.v).join(', ')) + ' · ' + sxDt(g.t) + ' · ' + sxE(g.k) + '</span><div style="opacity:.6;font-size:11px;word-break:break-all">' + sxE(String(g.s).slice(0, 200)) + '</div></div>'; }).join('') : '<div class="sm">Алдаа алга</div>'); return; }
    if(a === 'errclr'){ var ids = SEC.errIds || []; await Promise.all(ids.map(function(id){ return F.deleteDoc(F.doc(db, 'errs', id)).catch(function(){}); })); SEC.errIds = []; secOut('<div class="sm">Цэвэрлэгдлээ</div>'); return; }
  }catch(e){ var c = (e && (e.code || e.message)) || ''; secOut('<div class="sm">Алдаа: ' + sxE(c) + (/permission/.test(c) ? '<br>Firebase-д «Админ, хамгаалалт» дүрмийг нэмэх шаардлагатай.' : '') + '</div>'); } };
function secHTML(){ var inf = !(S && S.admInf === 0), hid = !(S && S.admHide === 0), bs = 'padding:4px 10px;margin:3px 3px 0 0';
  var inp = 'width:100%;font-size:16px;padding:8px;margin-top:6px;border-radius:8px;border:2px solid #c9972b;background:#2b1d12;color:#fff;box-sizing:border-box';
  return '<div class="card" style="border-color:#ff8a7a"><h3>🛡 Хамгаалалт, модераци</h3>'
    + '<div class="sm">Админ UID: <span style="user-select:all;word-break:break-all">' + sxE(CL.uid || '') + '</span></div>'
    + '<div style="margin-top:6px"><button class="btn" style="' + bs + '" onclick="secA(\'inf\')">♾ Хязгааргүй нөөц: ' + (inf ? 'Асаалттай' : 'Унтраалттай') + '</button><button class="btn" style="' + bs + '" onclick="secA(\'hide\')">🙈 Бусдаас нуух: ' + (hid ? 'Асаалттай' : 'Унтраалттай') + '</button></div>'
    + '<div style="margin-top:6px"><button class="btn" style="' + bs + '" onclick="secA(\'rep\')">📋 Гомдлууд</button><button class="btn" style="' + bs + '" onclick="secA(\'mods\')">⛔ Хаагдсан</button><button class="btn" style="' + bs + '" onclick="secA(\'err\')">🐞 Алдаанууд</button></div>'
    + '<input id="sec_id" inputmode="numeric" maxlength="7" placeholder="Тоглогчийн ID (#123456)" style="' + inp + '"><input id="sec_why" maxlength="120" placeholder="Шалтгаан (заавал биш)" style="' + inp + '">'
    + '<div><button class="btn" style="' + bs + '" onclick="secA(\'id\',\'m1\')">🔇 Чат 1 өдөр</button><button class="btn" style="' + bs + '" onclick="secA(\'id\',\'m7\')">🔇 7 хоног</button><button class="btn red" style="' + bs + '" onclick="secA(\'id\',\'b30\')">⛔ 30 хоног</button><button class="btn" style="' + bs + '" onclick="secA(\'id\',\'cl\')">🧹 Нэр, зураг</button><button class="btn" style="' + bs + ';background:#5b3d1e" onclick="secA(\'id\',\'free\')">Чөлөөлөх</button></div>'
    + '<div id="secOut" style="margin-top:8px">' + (SEC.outH || '') + '</div></div>'; }
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()) h = secHTML() + h; }catch(e){} return h; }; });

/* ================= 10. АЛТ ХОВОР (2026-12-19) =================
   Алт = мөнгөөр авдаг ховор зүйл. Үнэгүй Алт 7 хоногт ~100 орчим.
   Тулаан, мини тоглоом, дуэль, дэлхийн дайн → Алтны оронд зоос. Нэг удаагийн шагнал хагас. Топ шагналын Алт зөвхөн 1–3-р байрт.
   Унтраах: админы самбар (ann/bal.gaOff) эсвэл localStorage dxx_gaoff=1 → хуучин дүрэм. */
BAL.ga = { cpa: 300 };
var GA = { war:'c', order:'c', chest:'c', mini:'c', duel:'c', sea:'c', winter:'c', dq:'c', dqx:'c', wkq:'c', rank:'c', hunt:'c', cw:'c', gift:'c', pass:'c',
  wk: 0.5, camp: 0.5, rankup: 0.5, once: 0.5, ssn: 0.5, wheel: 0.5, chap: 0.5, passF: 0.34, top: 't' };
var gaCfg = { off: false };
W.balGAoff = function(){ return !!(gaCfg.off || lsG('dxx_gaoff') === '1'); };
function gaCPA(noMul){ var L = 1; if(!noMul) ok(function(){ L = Math.max(1, (S.bld && S.bld.ger) || 1); }); return BAL.ga.cpa * L; }
function gaKeep(src, n, rank){ var m = GA[src]; if(m == null) return n; if(m === 'c') return 0; if(m === 't') return (rank >= 1 && rank <= 3) ? n : 0; return Math.max(1, Math.round(n * m)); }
var gaT = { g: 0, h: 0 };
function gaToast(g){ gaT.g += g; clearTimeout(gaT.h); gaT.h = setTimeout(function(){ var x = gaT.g; gaT.g = 0; if(x > 0) ok(function(){ sayQ('💎→🪙 Алтны оронд +' + f(x) + ' зоос'); }); }, 900); }
// шууд олгох газар: Алтны үлдсэн хэсгийг зоос болгоно, үлдэх Алтыг буцаана
W.balGA = function(src, n, rank){ n = Math.max(0, +n || 0); if(!n || W.balGAoff()) return n;
  var keep = Math.min(n, gaKeep(src, n, rank)), rest = n - keep;
  if(rest > 0){ var g = Math.round(rest * gaCPA()); ok(function(){ S.res.gold = (S.res.gold || 0) + g; }); gaToast(g); }
  return keep; };
// шагналын объект (харуулах, олгох хоёуланд): хажуугийн нөлөөгүй хувилбар
W.balRw = function(r, src, noMul){ if(!r || !r.alt || W.balGAoff()) return r; var keep = Math.min(r.alt, gaKeep(src, r.alt)), rest = r.alt - keep; if(!rest) return r;
  var o = {}; for(var k in r) o[k] = r[k]; if(keep) o.alt = keep; else delete o.alt; o.gold = (o.gold || 0) + Math.round(rest * gaCPA(noMul)); return o; };
// өмнөх «өдөрт 25» хязгаар → бүх тулааны Алт зоос болно (унтраавал хуучин хязгаар)
var _balAltCap = W.balAlt;
W.balAlt = function(n){ if(W.balGAoff()) return _balAltCap ? _balAltCap(n) : n; return W.balGA('war', n); };
// хүснэгтүүд: анхны утгыг хадгалж, асаах/унтраахад сэргээнэ
function gaApply(){ ok(function(){
  var on = !W.balGAoff();
  if(typeof CHAP !== 'undefined') CHAP.forEach(function(c){ if(!c || !c.r) return; if(c.r.__a0 == null) Object.defineProperty(c.r, '__a0', {value: c.r.alt || 0, writable: true, enumerable: false});
    if(c.r.__a0) c.r.alt = on ? gaKeep('chap', c.r.__a0) : c.r.__a0; });
  if(typeof DQ !== 'undefined' && DQ.forEach) DQ.forEach(function(q){ if(!q || !q.r) return; if(!q.__r0) Object.defineProperty(q, '__r0', {value: q.r, writable: true, enumerable: false});
    q.r = on ? W.balRw(q.__r0, 'dq', true) : q.__r0; });
}); }
ok(function(){ var _pr = passRew; passRew = function(i){ var r = _pr.apply(this, arguments); try{ return W.balRw(r, (i === PASSN - 1) ? 'passF' : 'pass'); }catch(e){ return r; } }; });
// алсаас унтраах: ann/bal { gaOff: true }
async function gaLoad(){ var f = fbx(); if(!f || W.__BT) return; try{ var sn = await f.F.getDoc(f.F.doc(f.db, 'ann', 'bal')); var d = sn.exists() ? (sn.data() || {}) : {}; var o = !!d.gaOff, so = !!d.shopOff; gaCfg.chOff = !!d.chOff; gaCfg.itOff = !!d.itOff; gaCfg.mgOn = !!d.mgOn; gaCfg.tlOff = !!d.tlOff; gaCfg.frOff = !!d.frOff; gaCfg.dnOff = !!d.dnOff; gaCfg.fxOff = !!d.fxOff; gaCfg.mntOn = !!d.mntOn; if(o !== gaCfg.off){ gaCfg.off = o; gaApply(); } if(so !== !!gaCfg.shopOff){ gaCfg.shopOff = so; try{ shpApply(); }catch(e){} } }catch(e){} }
W.balGAset = async function(off, shopOff, chOff, itOff, mgOn, tlOff){ var f = fbx(); if(!f || !isA()) return; var d = {t: Date.now()}; if(off != null) d.gaOff = !!off; if(shopOff != null) d.shopOff = !!shopOff; if(chOff != null) d.chOff = !!chOff; if(itOff != null) d.itOff = !!itOff; if(mgOn != null) d.mgOn = !!mgOn; if(tlOff != null) d.tlOff = !!tlOff; try{ await f.F.setDoc(f.F.doc(f.db, 'ann', 'bal'), d, {merge: true}); if(off != null){ gaCfg.off = !!off; gaApply(); } if(shopOff != null){ gaCfg.shopOff = !!shopOff; shpApply(); } if(chOff != null) gaCfg.chOff = !!chOff; if(itOff != null) gaCfg.itOff = !!itOff; if(mgOn != null) gaCfg.mgOn = !!mgOn; if(tlOff != null) gaCfg.tlOff = !!tlOff; try{ sayQ(tlOff != null ? 'Цол: ' + (tlOff ? 'унтраалаа' : 'асаалаа') : mgOn != null ? 'Карт, шатар: ' + (mgOn ? 'харууллаа' : 'нууллаа') : off != null ? 'Алт ховор: ' + (off ? 'унтраалаа' : 'асаалаа') : shopOff != null ? 'Шинэ дэлгүүр: ' + (shopOff ? 'унтраалаа' : 'асаалаа') : chOff != null ? 'Хайрцаг: ' + (chOff ? 'унтраалаа' : 'асаалаа') : 'Цэргийн хэрэгсэл: ' + (itOff ? 'унтраалаа' : 'асаалаа')); }catch(e){} try{ fillM(); }catch(e){} }catch(e){ try{ sayQ('Алдаа: ' + ((e && e.code) || '')); }catch(x){} } };
gaApply(); setTimeout(gaLoad, 6000); setInterval(gaLoad, 1800000);
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()){ var off = W.balGAoff();
  h = '<div class="card" style="border-color:#ffd770"><h3>💎 Алт ховор</h3><div class="sm">Тулааны Алт → зоос, нэг удаагийн шагнал хагас. Бүх тоглогчид нөлөөлнө.</div><button class="btn" style="margin-top:6px" onclick="balGAset(' + (off ? 'false' : 'true') + ')">' + (off ? 'Унтраалттай · Асаах' : 'Асаалттай · Унтраах') + '</button></div>' + h; } }catch(e){} return h; }; });

/* ================= 11. ДЭЛГҮҮР (2026-12-19) =================
   Алтны багц томрох тусам ашигтай, эхлэлийн багц ~500 Алт, VIP өдөрт 25 Алт + 2-р барилгын дараалал,
   түвшний багц (Lv10/20/30, 72 цаг), домогт баатрыг шууд сонгох, 7 хоног тутмын хямдрал (Алтаар).
   ₮-ийн үнэ, багцын ID хэвээр (төлбөрийн сервер өөрчлөгдөхгүй). Унтраах: ann/bal.shopOff эсвэл dxx_shopoff=1. */
W.balShopOff = function(){ return !!(gaCfg.shopOff || lsG('dxx_shopoff') === '1'); };
var SHP = { packs: [60, 360, 800, 2400, 6600], tags: ['', 'Алдартай · +15%', '+27%', '+52%', 'Хамгийн ашигтай · +111%'],
  st: {alt: 500, gold: 10000, meat: 500, milk: 500, wool: 500}, stSh: 10, stIt: {b8: 2, t8: 2}, vip: 25, vipOld: 50, leg: 6000 };
var shp0 = null;
function shpApply(){ ok(function(){
  if(!shp0) shp0 = { packs: PACKS.map(function(p){ return {alt: p.alt, tag: p.tag}; }), st: JSON.parse(JSON.stringify(STARTER.give)) };
  var on = !W.balShopOff();
  PACKS.forEach(function(p, i){ var o = shp0.packs[i]; if(!o) return; p.alt = on ? (SHP.packs[i] || o.alt) : o.alt; p.tag = on ? (SHP.tags[i] || undefined) : o.tag; if(!p.tag) delete p.tag; });
  var g = on ? SHP.st : shp0.st; for(var k in g) STARTER.give[k] = g[k];
}); }
function shSh(n){ var ids = []; ok(function(){ ids = Object.keys(S.heroes || {}); }); if(!ids.length) return 0; S.sh = S.sh || {}; for(var i = 0; i < n; i++){ var id = ids[Math.floor(Math.random() * ids.length)]; S.sh[id] = (S.sh[id] || 0) + 1; } return n; }
function shIt(o){ S.it = S.it || {}; for(var k in o) S.it[k] = (S.it[k] || 0) + o[k]; }
function vipAmt(){ return W.balShopOff() ? SHP.vipOld : ((S.bal && S.bal.vip50 && Date.now() < S.bal.vip50) ? SHP.vipOld : SHP.vip); }
W.vipAmt = vipAmt;
function vipQ(){ ok(function(){ if(!W.balShopOff() && vipActive()) S.qxt = Math.max(S.qxt || 0, S.vip.end); }); }
ok(function(){ var _gp = grantPack; grantPack = function(id){ var had = !!(S.paid && S.paid.starter); var r = _gp.apply(this, arguments);
  try{ if(!W.balShopOff()){ if(id === 'starter' && !had && S.paid.starter){ shSh(SHP.stSh); shIt(SHP.stIt); try{ save(); }catch(e){} } if(id === 'month') vipQ(); } }catch(e){} return r; }; });
ok(function(){ vipClaim = function(){ if(!vipActive()) return; var d = nowD().toDateString(); if(S.vip.last === d) return; S.vip.last = d; var a = vipAmt(); S.res.alt += a; vipQ(); say('+' + a + ' Алт (Хааны тэтгэмж)'); refresh(); }; });
// түвшний багц: Lv хүрснээс хойш 72 цаг, нэг удаа, Алтаар
var LVP = [
  {lv: 10, p: 100, g: 50000, sh: 10, it: {b8: 2, sd24: 1}, st: 0, rl: 0},
  {lv: 20, p: 250, g: 150000, sh: 25, it: {b8: 3, t8: 3}, st: 30, rl: 0},
  {lv: 30, p: 500, g: 400000, sh: 50, it: {b8: 5, r8: 5}, st: 80, rl: 1}];
function lvpTxt(x){ return f(x.g) + ' 🪙 · ' + x.sh + ' 🧩' + (x.st ? ' · ' + x.st + ' 🔮' : '') + ' · ' + Object.keys(x.it).map(function(k){ return x.it[k] + '× ' + ({b8: 'Барилга 8ц', t8: 'Цэрэг 8ц', r8: 'Судалгаа 8ц', sd24: 'Хамгаалалт 24ц'})[k]; }).join(' · ') + (x.rl ? ' · ★ сахиус' : ''); }
function lvpOpen(){ var L = 0; ok(function(){ L = S.pl || 1; }); S.bal = S.bal || {}; var lp = S.bal.lp = S.bal.lp || {}, now = Date.now(), out = [];
  LVP.forEach(function(x){ if(L >= x.lv && !lp[x.lv]) lp[x.lv] = now; var t = lp[x.lv]; if(t && t > 1 && now - t < 72 * 36e5) out.push({x: x, left: 72 * 36e5 - (now - t)}); }); return out; }
W.balLvp = function(lv){ var x = LVP.find(function(y){ return y.lv === lv; }); if(!x || W.balShopOff()) return; var o = lvpOpen().find(function(y){ return y.x === x; }); if(!o){ say('Энэ багцын хугацаа дууссан'); return; }
  dxAsk('<b>Lv ' + lv + ' багц</b><br>' + lvpTxt(x) + '<br>Үнэ: ' + x.p + ' Алт', 'Авах · ' + x.p + ' Алт', function(){ if((S.res.alt || 0) < x.p){ say('Алт хүрэхгүй байна'); return; }
    S.res.alt -= x.p; S.bal.lp[lv] = 1; S.res.gold += x.g; shSh(x.sh); shIt(x.it); if(x.st) try{ stnGain(x.st); }catch(e){}
    if(x.rl) try{ var P = RELICS.filter(function(r){ return r.s >= 4; }); var r = P[Math.floor(Math.random() * P.length)]; if(r) S.relics[r.id] = (S.relics[r.id] || 0) + 1; }catch(e){}
    try{ sfx('win'); }catch(e){} say('🎁 Lv ' + lv + ' багц авлаа'); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} }); };
// домогт баатар шууд сонгох: 30 хоногт 1 удаа
W.balLeg = function(id){ if(W.balShopOff()) return; var h = HEROES.find(function(x){ return x.id === id && x.s === 5; }); if(!h) return; S.bal = S.bal || {};
  if(S.bal.leg && Date.now() - S.bal.leg < 30 * 864e5){ say('Дараагийн сонголт ' + Math.ceil((30 * 864e5 - (Date.now() - S.bal.leg)) / 864e5) + ' хоногийн дараа'); return; }
  dxAsk('<b>' + h.n + '</b> (домогт баатар)<br>' + (S.heroes[id] ? 'Танд байгаа тул хэлтэрхий болж од ахиулна.' : 'Шууд таны баатар болно.') + '<br>Үнэ: ' + SHP.leg + ' Алт', 'Авах · ' + SHP.leg + ' Алт', function(){
    if((S.res.alt || 0) < SHP.leg){ say('Алт хүрэхгүй байна'); return; } S.res.alt -= SHP.leg; S.bal.leg = Date.now(); giveHero(id); try{ sfx('win'); }catch(e){} say('👑 ' + h.n + ' таных боллоо'); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} }); };
// 7 хоногийн хямдрал: 8 саналаас 3 нь, тус бүр 1 удаа
var WKO = [
  {k: 'sh', n: '20 баатрын хэлтэрхий', p: 120, o: 240, f: function(){ shSh(20); }},
  {k: 'st', n: '100 🔮 ид шидийн чулуу', p: 30, o: 40, f: function(){ stnGain(100); }},
  {k: 'b8', n: '4× Барилга хурдасгах 8ц', p: 160, o: 320, f: function(){ shIt({b8: 4}); }},
  {k: 'r8', n: '4× Судалгаа хурдасгах 8ц', p: 140, o: 280, f: function(){ shIt({r8: 4}); }},
  {k: 't8', n: '4× Цэрэг хурдасгах 8ц', p: 160, o: 320, f: function(){ shIt({t8: 4}); }},
  {k: 'sd', n: 'Хамгаалалт 72 цаг', p: 100, o: 200, f: function(){ shIt({sd72: 1}); }},
  {k: 'g', n: '100,000 🪙 зоос', p: 50, o: 100, f: function(){ S.res.gold += 100000; }},
  {k: 'rl', n: '★ сахиус (энгийн)', p: 150, o: 300, f: function(){ var P = RELICS.filter(function(r){ return r.s <= 2; }); var r = P[0]; if(r) S.relics[r.id] = (S.relics[r.id] || 0) + 1; }}];
function wkId(){ return Math.floor((Date.now() + 8 * 36e5 - 4 * 864e5) / (7 * 864e5)); }
function wkPick(){ var w = wkId(), a = WKO.slice(), out = [], s = (w * 2654435761) >>> 0; for(var i = 0; i < 3; i++){ s = (s * 1103515245 + 12345) >>> 0; out.push(a.splice(s % a.length, 1)[0]); } return out; }
W.balWko = function(k){ if(W.balShopOff()) return; var o = wkPick().find(function(x){ return x.k === k; }); if(!o) return; S.bal = S.bal || {}; var b = S.bal.wk = (S.bal.wk && S.bal.wk.w === wkId()) ? S.bal.wk : {w: wkId(), b: {}};
  if(b.b[k]){ say('Энэ 7 хоногт авсан'); return; } if((S.res.alt || 0) < o.p){ say('Алт хүрэхгүй байна'); return; }
  dxAsk('<b>' + o.n + '</b><br>Үнэ: ' + o.p + ' Алт (ердийн ' + o.o + ')', 'Авах · ' + o.p + ' Алт', function(){ if((S.res.alt || 0) < o.p) return; S.res.alt -= o.p; b.b[k] = 1; try{ o.f(); }catch(e){} try{ sfx('coin'); }catch(e){} say('✔ ' + o.n); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} }); };
function shpCards(){ var h = '', bs = 'padding:5px 10px;font-size:13px';
  lvpOpen().forEach(function(o){ var x = o.x; h += '<div class="card sp"><div class="tagx">' + Math.ceil(o.left / 36e5) + ' цаг үлдлээ</div><h3>🎁 Lv ' + x.lv + ' багц</h3><div class="sm">' + lvpTxt(x) + '</div><button class="btn" style="margin-top:6px" onclick="balLvp(' + x.lv + ')">' + x.p + ' Алт</button></div>'; });
  var b = (S.bal && S.bal.wk && S.bal.wk.w === wkId()) ? S.bal.wk.b : {}, left = 7 * 864e5 - ((Date.now() + 8 * 36e5 - 4 * 864e5) % (7 * 864e5));
  h += '<div class="card"><h3>🏷 7 хоногийн хямдрал</h3><div class="sm">' + Math.ceil(left / 864e5) + ' хоногийн дараа солигдоно · тус бүр 1 удаа</div>';
  wkPick().forEach(function(o){ h += '<div class="row" style="margin-top:6px"><div>' + o.n + ' <span class="sm" style="text-decoration:line-through;opacity:.6">' + o.o + '</span></div><button class="btn" style="' + bs + '" ' + (b[o.k] ? 'disabled' : '') + ' onclick="balWko(\'' + o.k + '\')">' + (b[o.k] ? 'Авсан' : o.p + ' Алт') + '</button></div>'; });
  h += '</div>';
  var cd = (S.bal && S.bal.leg) ? Math.max(0, 30 * 864e5 - (Date.now() - S.bal.leg)) : 0;
  h += '<div class="card"><h3>👑 Домогт баатар сонгох</h3><div class="sm">Санамсаргүй биш: хүссэн баатраа шууд ав. ' + SHP.leg + ' Алт · 30 хоногт 1 удаа' + (cd ? ' · ' + Math.ceil(cd / 864e5) + ' хоног үлдлээ' : '') + '</div><div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:6px">';
  HEROES.filter(function(x){ return x.s === 5; }).forEach(function(x){ h += '<button class="btn" style="' + bs + '" ' + (cd ? 'disabled' : '') + ' onclick="balLeg(\'' + x.id + '\')">' + x.n + (S.heroes[x.id] ? ' ✓' : '') + '</button>'; });
  return h + '</div></div>'; }
ok(function(){ var _sh = shopHTML; shopHTML = function(){ var h = _sh.apply(this, arguments); try{ if(W.balShopOff()) return h; var a = vipAmt();
  h = h.split('150 Алт · 3000 🪙 · 300 мах · 300 сүү · 200 ноос').join('500 Алт · 10,000 🪙 · 500 мах, сүү, ноос · 10 🧩 · 4 хурдасгагч')
       .split('30 хоног: өдөр бүр 50 Алт, үйлдвэрлэл +10%').join('30 хоног: өдөр бүр ' + a + ' Алт, үйлдвэрлэл +10%, барилгын 2-р дараалал')
       .split('Өнөөдрийн 50 Алт авах').join('Өнөөдрийн ' + a + ' Алт авах');
  var m = '<h3 style="margin:12px 4px 4px">Алт худалдан авах</h3>', i = h.indexOf(m); if(i >= 0) h = h.slice(0, i) + shpCards() + h.slice(i); }catch(e){} return h; }; });
shpApply(); vipQ();
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()){ var off = W.balShopOff();
  h = '<div class="card" style="border-color:#ffd770"><h3>🏪 Шинэ дэлгүүр</h3><div class="sm">Багцын урамшуулал, VIP 25, түвшний багц, 7 хоногийн хямдрал.</div><button class="btn" style="margin-top:6px" onclick="balGAset(null,' + (off ? 'false' : 'true') + ')">' + (off ? 'Унтраалттай · Асаах' : 'Асаалттай · Унтраах') + '</button></div>' + h; } }catch(e){} return h; }; });

/* ================= 12. ОЛЗНЫ ХАЙРЦАГ (2026-12-19) =================
   Тулаанаар олдох хайрцаг (худалдаж авахгүй), магадлал нь харагдана. Дайн, эзлэлт, бааз, клан дайн, домогт.
   Домогт хэлтэрхий 50 = хүссэн домогт баатар (баталгаа). 30 хайрцаг тутамд ★4+ сахиус баталгаатай.
   Том зорилго (түвшин, эзлэлт, аян, клан дайн) → домогт хайрцаг. Унтраах: ann/bal.chOff эсвэл dxx_choff=1. */
W.balChOff = function(){ return !!(gaCfg.chOff || lsG('dxx_choff') === '1'); };
var CH = {
  war:  {n: 'Дайны хайрцаг', e: '🧰', ic: 'it_ch_war',  cap: 3, t: [['g', 50, 1500], ['r', 22, 1200], ['it', 12, 1], ['hg', 8, 1], ['ls', 6, 1], ['rl', 2, 3]]},
  conq: {n: 'Эзлэлтийн хайрцаг', e: '🎁', ic: 'it_ch_conq', cap: 0, t: [['g', 35, 4000], ['it', 22, 8], ['ls', 18, 2], ['hg', 10, 2], ['rl', 10, 4], ['alt', 5, 10]]},
  base: {n: 'Баазын хайрцаг', e: '📦', ic: 'it_ch_base', cap: 2, t: [['r', 45, 2000], ['g', 27, 2000], ['hg', 8, 1], ['ls', 15, 1], ['rl', 5, 3]]},
  clan: {n: 'Клан дайны хайрцаг', e: '🛡', ic: 'it_ch_clan', cap: 2, t: [['g', 30, 3000], ['it', 22, 8], ['ls', 23, 2], ['hg', 10, 2], ['rl', 12, 4], ['alt', 3, 10]]},
  leg:  {n: 'Домогт хайрцаг', e: '👑', ic: 'it_ch_leg', cap: 0, t: [['leg', 100, 1]]}};
var CHP = 30, LSN = 50;
var LG = [
  {k: 'pl15', n: 'Түвшин 15', f: function(){ return (S.pl || 1) >= 15; }},
  {k: 'pl25', n: 'Түвшин 25', f: function(){ return (S.pl || 1) >= 25; }},
  {k: 'pl35', n: 'Түвшин 35', f: function(){ return (S.pl || 1) >= 35; }},
  {k: 'cq10', n: '10 улс эзлэх', f: function(){ return chCq() >= 10; }},
  {k: 'cq25', n: '25 улс эзлэх', f: function(){ return chCq() >= 25; }},
  {k: 'won100', n: 'Аяны 100 тулаан', f: function(){ return (S.won || 0) >= 100; }},
  {k: 'cw50', n: 'Клан дайнд 50 ялалт', f: function(){ return (S.cwn || 0) >= 50; }}];
function chCq(){ var n = 0; ok(function(){ var st = S.wm && S.wm.st ? S.wm.st : (typeof wmSt === 'function' ? wmSt().st : {}); for(var k in st) if(/^wk\d+$/.test(k) && st[k] > 0) n++; }); return n; }
function chS(){ S.bal = S.bal || {}; var c = S.bal.ch = S.bal.ch || {}; c.n = c.n || {}; c.pc = c.pc || 0; c.ls = c.ls || 0; c.g = c.g || {}; return c; }
function chLv(){ var L = 1; ok(function(){ L = Math.max(1, (S.bld && S.bld.ger) || 1); }); return L; }
function chIco(k, sz){ var x = CH[k]; return '<img src="' + RVX['ch_' + k] + '" style="width:' + sz + 'px;height:' + sz + 'px;object-fit:contain;vertical-align:middle" onerror="this.outerHTML=\'<span style=&quot;font-size:' + Math.round(sz * 0.7) + 'px&quot;>' + x.e + '</span>\'">'; }
var CHN = {g: 'Зоос', r: 'Мах, тариа', it: 'Хурдасгагч', ls: '🧿 Домогт хэлтэрхий', rl: 'сахиус', alt: 'Алт', leg: '★5 сахиус + A хуяг + 10 🧿', hg: 'Баатрын хуяг'};
function chOdds(k){ return CH[k].t.map(function(r){ return (r[0] === 'rl' ? '★' + r[2] + '+ ' : '') + CHN[r[0]] + (r[0] === 'hg' ? ' (' + (W.balHg2 && W.balHg2() ? ['', 'D', 'C', 'C', 'A'][r[2]] : HG.rn[r[2]]) + ')' : '') + ' ' + r[1] + '%'; }).join(' · '); }
function chRel(minS){ var P = []; ok(function(){ P = RELICS.filter(function(r){ return r.s >= minS; }); if(!P.length) P = RELICS.filter(function(r){ return r.s >= 3; }); }); var r = P[Math.floor(Math.random() * P.length)]; if(!r) return null; S.relics = S.relics || {}; S.relics[r.id] = (S.relics[r.id] || 0) + 1; return r; }
var CHC = ['#d8cfc0', '#d8cfc0', '#6db3ff', '#c58cff', '#ffd770'];   // энгийн, энгийн, ховор, эрхэм, домогт
function chRelI(r, tag){ return {k: 'rl_' + r.id, e: '📿', n: r.n + (tag || ''), c: CHC[Math.min(4, Math.max(1, r.s - 1))], q: 1}; }
function chHgI(r){ var sl = HG.sl[Math.floor(Math.random() * 4)]; hgAdd(sl[0], r); return {k: 'hg_' + sl[0] + r, e: sl[2], n: HG.rn[r] + ' ' + sl[1].toLowerCase(), c: CHC[r] || CHC[1], q: 1}; }
// хайрцаг нэмэх (тулааны дараа)
W.balCh = function(k){ if(W.balChOff() || !CH[k]) return; var c = chS(), d = new Date(Date.now() + 8 * 36e5).toISOString().slice(0, 10);
  if(c.d !== d){ c.d = d; c.dn = {}; } c.dn = c.dn || {};
  if(k === 'war'){ if(Math.random() >= 0.25) return; }
  if(k === 'base'){ if(Math.random() >= 0.4) return; }
  if(CH[k].cap && (c.dn[k] || 0) >= CH[k].cap) return;
  c.dn[k] = (c.dn[k] || 0) + 1; c.n[k] = (c.n[k] || 0) + 1;
  setTimeout(function(){ sayQ('🎁 ' + CH[k].n + ' олдлоо! Дэлгүүр → Хайрцаг'); }, 1500); ok(function(){ save(); }); };
function chGive(k){ var x = CH[k], L = chLv(), c = chS(), roll = Math.random() * 100, a = 0, out = [];
  for(var i = 0; i < x.t.length; i++){ var r = x.t[i]; a += r[1]; if(roll < a || i === x.t.length - 1){
    if(r[0] === 'g'){ var g = r[2] * L; S.res.gold += g; out.push({k: 'g', e: '🪙', n: 'Зоос', c: CHC[1], q: g}); }
    else if(r[0] === 'r'){ var v = r[2] * L; ok(function(){ var cp = typeof cap === 'function' ? cap() : 1e12; S.res.meat = Math.min(cp, (S.res.meat || 0) + v); S.res.grain = Math.min(cp, (S.res.grain || 0) + v); }); out.push({k: 'm', e: '🍖', n: 'Мах', c: CHC[1], q: v}); out.push({k: 'gr', e: '🌾', n: 'Тариа', c: CHC[1], q: v}); }
    else if(r[0] === 'it'){ /* нийт хугацаа үргэлж ижил: 2 цаг эсвэл 8 цаг, зөвхөн хуваагдал нь өөр */
      var ty = 'brt'[Math.floor(Math.random() * 3)], mx = r[2] === 8 ? [[['8', 1]], [['6', 1], ['1', 2]], [['3', 2], ['1', 2]]] : [[['1', 2]], [['m30', 4]], [['m15', 8]], [['1', 1], ['m30', 1], ['m15', 1], ['m5', 3]]], pk = mx[Math.floor(Math.random() * mx.length)];
      pk.forEach(function(q){ var kk = ty + q[0], o = {}; o[kk] = q[1]; shIt(o); out.push({k: kk, e: SPI.ico(kk, 38), n: SPI.T[ty] + ' хурдасгагч ' + SPI.tag(kk), c: r[2] === 8 ? CHC[2] : CHC[1], q: q[1]}); }); }
    else if(r[0] === 'ls'){ c.ls += r[2]; out.push({k: 'ls', e: '🧿', n: 'Домогт хэлтэрхий', c: CHC[3], q: r[2]}); }
    else if(r[0] === 'rl'){ var t = chRel(r[2]); if(t){ out.push(chRelI(t)); if(r[2] >= 4) c.pc = -1; } }
    else if(r[0] === 'alt'){ S.res.alt += r[2]; out.push({k: 'alt', e: '💎', n: 'Алт', c: CHC[4], q: r[2]}); }
    else if(r[0] === 'hg'){ out.push(chHgI(r[2])); }
    else if(r[0] === 'leg'){ var t2 = chRel(5); if(t2) out.push(chRelI(t2)); c.ls += 10; out.push({k: 'ls', e: '🧿', n: 'Домогт хэлтэрхий', c: CHC[3], q: 10}); out.push(chHgI(4)); c.pc = -1; }
    break; } }
  c.pc++; if(c.pc >= CHP){ var t3 = chRel(4); if(t3){ out.push(chRelI(t3, ' (баталгаа)')); } c.pc = 0; }
  return out; }
/* шагналын цонх: эможи биш, тоглоомын өөрийн зураг (зураггүй бол хуучин тэмдэг) */
var RVK = {g: 'gold', m: 'meat', gr: 'grain', alt: 'alt'}, RVX = {stone: 'hf/sq/st_ic.webp?v=1', stn: 'hf/ob/stone.webp?v=1', ls: 'hf/it/ls.webp', ch_war: 'hf/it/ch_war.webp', ch_conq: 'hf/it/ch_conq.webp', ch_base: 'hf/it/ch_base.webp', ch_clan: 'hf/it/ch_clan.webp', ch_leg: 'hf/it/ch_leg.webp'};
function rvPic(it){ var k = String(it.k || ''), im = function(u, c){ return '<img src="' + u + '" alt=""' + (c ? ' class="' + c + '"' : '') + '>'; }, h = '';
  ok(function(){ var m; if(/<(img|svg)/.test(it.e || '')) return; var r = RVK[k] || (/^r_/.test(k) ? k.slice(2) : '');
    if(r && RICON[r]) h = im(RICON[r]); else if(RVX[r || k]) h = im(RVX[r || k]); else if(m = /^rl_(.+)$/.exec(k)) h = im('rts/rl_' + m[1] + '.webp?v=1'); else if(m = /^(he|sh)_(.+)$/.exec(k)) h = (SPRDATA['hp_' + m[2]] ? im(SPRDATA['hp_' + m[2]][0], 'rd') : '') + (m[1] === 'sh' ? '<img class="pz" src="rts/emx_puzzle.webp?v=1" alt="">' : '');
    else if(m = /^hg_(helm|armor|weapon|boots)_?(\d)$/.exec(k)) h = im('rts/it_g5_' + (m[1] === 'weapon' ? 'sword' : m[1]) + '_' + [1, 2, 3, 4, 5][Math.min(4, +m[2])] + '.webp'); });
  return h || it.e; }
function rvHead(ic){ var M = {'🎁': 'hf/ob/gift.webp?v=1', '🏅': 'rts/trophy.webp', '👑': 'hf/gh/t_vip.webp?v=1', '⚔': 'rts/it_g5_sword_4.webp', '🎪': 'hf/ob/chest2.webp?v=1'}; ic = String(ic || ''); if(/<img/.test(ic)) return '<span class="rvt">' + ic + '</span>';
  for(var e in M) if(ic.indexOf(e) >= 0) return '<span class="rvt"><img src="' + M[e] + '" alt=""></span>'; return ic ? '<span class="rvt">' + ic + '</span>' : ''; }
ok(function(){ var u = function(n){ return 'url(hf/hb/' + n + '.webp?v=1)'; }, st = document.createElement('style'), F = 'Inter,system-ui,sans-serif'; st.textContent =
  '#chrv.rvw *{box-sizing:border-box}#chrv .rvb{position:relative;z-index:0;width:100%;max-width:392px;max-height:88vh;display:flex;flex-direction:column;padding:26px 20px 20px;color:#fff1cf;filter:drop-shadow(0 12px 30px #000)}#chrv .rvb::before{content:"";position:absolute;inset:0;z-index:-1;border-style:solid;border-width:34px;border-image:' + u('pan') + ' 84 fill/34px;pointer-events:none}'
  + '#chrv .rvs{overflow-y:auto;min-height:0;scrollbar-width:none}#chrv .rvs::-webkit-scrollbar{display:none}#chrv .rvh{text-align:center}#chrv .rvt{display:block;height:92px}#chrv .rvt img{height:92px!important;width:auto!important;max-width:150px;object-fit:contain;filter:drop-shadow(0 0 16px #ffb84a88) drop-shadow(0 5px 6px #000a)}#chrv .rvh h3{margin:6px 0 2px;padding:0;border:0;border-image:none;background:none;font:700 23px/1.2 Georgia,"Times New Roman",serif;color:#ffdf9a;text-shadow:0 2px 3px #000}#chrv .rvh h3::before,#chrv .rvh h3::after{display:none}#chrv .rvh .sm{font:600 14px/1.3 ' + F + ';color:#dcc79c}'
  + '#chrv .rvl{display:grid;gap:7px;margin-top:12px}#chrv .rvi{display:flex;align-items:center;gap:11px;padding:6px 14px 6px 8px;border-radius:11px;background:linear-gradient(90deg,color-mix(in srgb,var(--c) 22%,#140a05),#140a05e6 45%);box-shadow:inset 0 0 0 1.5px #c99a4a,inset 0 0 0 3px #1a0d06}#chrv .rvp{position:relative;flex:none;width:50px;height:50px;display:flex;align-items:center;justify-content:center;font-size:32px;line-height:1}#chrv .rvp img{width:auto!important;height:auto!important;max-width:50px;max-height:50px;min-height:38px;object-fit:contain;margin:0!important;filter:drop-shadow(0 2px 3px #000a)}#chrv .rvp img.rd{width:46px!important;height:46px!important;border-radius:50%;object-fit:cover;box-shadow:0 0 0 2px #d9a441;filter:none}#chrv .rvp img.pz{position:absolute;right:-5px;bottom:-3px;width:30px!important;min-height:0}'
  + '#chrv .rvn{flex:1;min-width:0;font:800 17px/1.2 ' + F + ';color:var(--c)}#chrv .rvq{font:900 19px/1 ' + F + ';color:#ffe9b0;white-space:nowrap;font-variant-numeric:tabular-nums}#chrvok{flex:none;width:100%;height:58px;margin-top:14px;padding:0 0 2px;border:0;background:' + u('btn') + ' center/100% 100% no-repeat;color:#2e1704;font:900 20px/1 ' + F + ';text-shadow:0 1px 0 #ffe9a888;cursor:pointer}#chrvok:active{transform:scale(.97)}'; document.head.appendChild(st); });
function rvShow(title, icon, items, extra){ var agg = [], idx = {};
  items.forEach(function(it){ if(idx[it.k] != null){ agg[idx[it.k]].q += it.q; } else { idx[it.k] = agg.length; agg.push({k: it.k, e: it.e, n: it.n, c: it.c, q: it.q}); } });
  agg.sort(function(a, b){ return CHC.indexOf(b.c) - CHC.indexOf(a.c); });
  var o = document.getElementById('chrv'); if(o) o.remove(); o = document.createElement('div'); o.id = 'chrv';
  o.style.cssText = 'position:fixed;inset:0;z-index:99990;background:rgba(0,0,0,.78);display:flex;align-items:center;justify-content:center;padding:14px;box-sizing:border-box';
  o.className = 'rvw';
  var rows = agg.length ? '<div class="rvl">' + agg.map(function(it){ return '<div class="rvi" style="--c:' + it.c + '"><span class="rvp">' + rvPic(it) + '</span><b class="rvn">' + it.n + '</b><b class="rvq">' + ((it.q >= 1000 || /^(r_|g$|m$|gr$|alt$|stn$|ls$)/.test(it.k)) ? '+' + f(it.q) : '×' + it.q) + '</b></div>'; }).join('') + '</div>' : '<div class="sm" style="margin-top:8px;text-align:center">Шагнал алга</div>';
  o.innerHTML = '<div class="rvb"><div class="rvs"><div class="rvh">' + rvHead(icon) + '<h3>' + title + '</h3><div class="sm">Таны авсан зүйлс</div></div>' + rows + (extra || '') + '</div><button id="chrvok">Авлаа</button></div>';
  o.onclick = function(e){ if(e.target === o) o.remove(); };
  document.body.appendChild(o); o.querySelector('#chrvok').onclick = function(){ o.remove(); }; }
W.balRv = rvShow;
function chShow(k, m, res){ var c = chS();
  rvShow(CH[k].n + (m > 1 ? ' ×' + m : ''), chIco(k, 64), res,
    '<div class="sm" style="margin-top:10px">🧿 Домогт хэлтэрхий: <b>' + c.ls + '/' + LSN + '</b></div><div style="height:8px;background:#1a120a;border-radius:4px;margin-top:4px"><div style="height:8px;width:' + Math.min(100, Math.round(c.ls / LSN * 100)) + '%;background:#7ac;border-radius:4px"></div></div>'
    + '<div class="sm" style="margin-top:6px;opacity:.8">Дараагийн ★4+ сахиус баталгаа: ' + Math.max(0, CHP - c.pc) + ' хайрцгийн дараа</div>'); }
W.balChO = function(k, all){ if(W.balChOff()) return; var c = chS(), n = c.n[k] || 0; if(!n) return; var m = all ? n : 1, res = [];
  for(var i = 0; i < m; i++){ c.n[k]--; res = res.concat(chGive(k)); }
  try{ save(); }catch(e){} try{ refresh(); }catch(e){} try{ fillM(); }catch(e){} try{ sfx('win'); }catch(e){} chShow(k, m, res); };
// 50 домогт хэлтэрхий = хүссэн домогт баатар
W.balLs = function(id){ if(W.balChOff()) return; var c = chS(), h = HEROES.find(function(x){ return x.id === id && x.s === 5; }); if(!h || c.ls < LSN) return;
  dxAsk('<b>' + h.n + '</b><br>' + LSN + ' 🧿 домогт хэлтэрхийгээр авах уу?' + (S.heroes[id] ? '<br>Танд байгаа тул хэлтэрхий болж од ахиулна.' : ''), 'Авах · ' + LSN + ' 🧿', function(){ if(c.ls < LSN) return; c.ls -= LSN; giveHero(id); try{ sfx('win'); }catch(e){} say('👑 ' + h.n + ' таных боллоо'); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} }); };
// том зорилго → домогт хайрцаг
function chGoals(init){ ok(function(){ if(W.balChOff() || !S || !S.res || (!init && !(S.bal && S.bal.chg))) return; var c = chS(), got = 0;
  LG.forEach(function(g){ if(c.g[g.k]) return; var dn = false; ok(function(){ dn = !!g.f(); }); if(!dn) return; c.g[g.k] = Date.now(); if(!init){ c.n.leg = (c.n.leg || 0) + 1; sayQ('👑 Зорилго биелэв: ' + g.n + '! Домогт хайрцаг авлаа'); } got++; });
  if(init && got){ c.n.leg = (c.n.leg || 0) + 1; ok(function(){ mailAdd('👑 Домогт хайрцаг', 'Та өмнө нь ' + got + ' том зорилго биелүүлсэн тул нэг домогт хайрцаг бэлэглэлээ. Дэлгүүр → Хайрцаг хэсэгт нээнэ үү.'); }); }
  if(got) ok(function(){ save(); }); }); }
function chCards(){ var c = chS(), h = '<div class="card"><h3>🎁 Хайрцаг</h3><div class="sm">Тулаанаар олдоно, худалдаж авахгүй. Магадлал доор харагдана.</div>', bs = 'padding:5px 10px;font-size:13px', any = 0;
  Object.keys(CH).forEach(function(k){ var n = c.n[k] || 0; if(!n && k !== 'war' && k !== 'leg') return; any = 1;
    h += '<div style="border-top:1px solid #5b3d1e;margin-top:6px;padding-top:6px"><div class="row"><div>' + chIco(k, 40) + ' <b>' + CH[k].n + '</b> ×' + n + '</div><div>'
      + '<button class="btn" style="' + bs + '" ' + (n ? '' : 'disabled') + ' onclick="balChO(\'' + k + '\')">Нээх</button>' + (n > 1 ? '<button class="btn" style="' + bs + ';margin-left:4px" onclick="balChO(\'' + k + '\',1)">Бүгд</button>' : '') + '</div></div>'
      + '<div class="sm" style="opacity:.75">' + chOdds(k) + '</div></div>'; });
  h += '<div class="sm" style="margin-top:6px">Дараагийн ★4+ сахиус баталгаа: ' + Math.max(0, CHP - c.pc) + ' хайрцгийн дараа</div>';
  var left = LG.filter(function(g){ return !c.g[g.k]; }).map(function(g){ return g.n; });
  if(left.length) h += '<div class="sm">Домогт хайрцаг авах зорилго: ' + left.join(', ') + '</div>';
  h += '</div><div class="card"><h3>🧿 Домогт хэлтэрхий: ' + c.ls + '/' + LSN + '</h3><div class="sm">' + LSN + ' хуримтлуулбал хүссэн домогт баатраа ав (баталгаатай).</div>';
  if(c.ls >= LSN){ h += '<div style="display:flex;flex-wrap:wrap;gap:6px;margin-top:6px">'; HEROES.filter(function(x){ return x.s === 5; }).forEach(function(x){ h += '<button class="btn" style="' + bs + '" onclick="balLs(\'' + x.id + '\')">' + x.n + (S.heroes[x.id] ? ' ✓' : '') + '</button>'; }); h += '</div>'; }
  else h += '<div style="height:8px;background:#2b1d12;border-radius:4px;margin-top:6px"><div style="height:8px;width:' + Math.round(c.ls / LSN * 100) + '%;background:#7ac;border-radius:4px"></div></div>';
  return h + '</div>'; }
ok(function(){ var _sh = shopHTML; shopHTML = function(){ var h = _sh.apply(this, arguments); try{ if(W.balChOff()) return h; chGoals(); var m = '<h3 style="margin:12px 4px 4px">Алт худалдан авах</h3>', i = h.indexOf(m); var x = chCards(); if(i >= 0) h = h.slice(0, i) + x + h.slice(i); else h += x; }catch(e){} return h; }; });
setInterval(function(){ chGoals(); }, 60000);
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()){ var off = W.balChOff();
  h = '<div class="card" style="border-color:#ffd770"><h3>🎁 Олзны хайрцаг</h3><div class="sm">Тулааны хайрцаг, домогт хэлтэрхий, зорилго.</div><button class="btn" style="margin-top:6px" onclick="balGAset(null,null,' + (off ? 'false' : 'true') + ')">' + (off ? 'Унтраалттай · Асаах' : 'Асаалттай · Унтраах') + '</button></div>' + h; } }catch(e){} return h; }; });

/* ================= 13. ЦЭРГИЙН ХЭРЭГСЭЛ, ЭМ (2026-12-19) =================
   Цэргийн төрөл бүрт хэрэгсэл (явган: хуяг бамбай, морьт: морин хуяг, харваач: нум сум). Хэрэгсэлтэй цэрэг +15% хүч.
   Цэрэг үхэхэд (шархтан биш) хэрэгсэл хамт алга болно. Эмчийн гэр ургамал ургуулна, 5 ургамал = 1 эм, эм шархтныг шууд эдгээнэ.
   Унтраах: ann/bal.itOff эсвэл dxx_itoff=1 (өгөгдөл хадгалагдана). */
W.balItOff = function(){ return !!(gaCfg.itOff || lsG('dxx_itoff') === '1'); };
var TG = { b: 0.15,
  foot: {n: 'Хуяг бамбай', e: '🛡', ic: 'it_tg_foot', m: {wood: 1, wool: 1}, g: 8},
  cav:  {n: 'Морин хуяг', e: '🐎', ic: 'it_tg_cav', m: {wool: 2, meat: 1}, g: 10},
  archer: {n: 'Нум сум', e: '🏹', ic: 'it_tg_arch', m: {wood: 2}, g: 9}};
var RN = {wood: 'мод', wool: 'ноос', meat: 'мах', grain: 'тариа', gold: '🪙'};
function tgS(){ S.bal = S.bal || {}; var t = S.bal.tg = S.bal.tg || {}; return t; }
function tgN(T){ return Math.max(0, Math.floor(tgS()[T.k] || 0)); }
function tgFr(T){ var n = Math.max(0, Math.floor(S.res[T.k] || 0)); return n ? Math.min(1, tgN(T) / n) : 0; }
function tgLv(){ var L = 1; ok(function(){ L = Math.max(1, lv('hureo')); }); return L; }
function tgCost(T, n){ var d = TG[T.ty], c = {gold: d.g * tgLv() * n}; for(var k in d.m) c[k] = d.m[k] * n; return c; }
function tgHas(c){ for(var k in c) if((S.res[k] || 0) < c[k]) return false; return true; }
function tgTxt(c){ return Object.keys(c).map(function(k){ return f(c[k]) + ' ' + RN[k]; }).join(' · '); }
function itIco(ic, e, sz){ return '<img src="' + (ic === 'it_med' ? 'hf/it/med' : ic === 'it_herb' ? 'rts/emx_jar' : 'rts/' + ic) + '.webp" style="width:' + sz + 'px;height:' + sz + 'px;vertical-align:middle" onerror="this.outerHTML=\'<span style=&quot;font-size:' + Math.round(sz * 0.7) + 'px&quot;>' + e + '</span>\'">'; }
// хүч: хэрэгсэлтэй хувь × 15%
ok(function(){ var _tp = trPow; trPow = function(T){ var p = _tp.apply(this, arguments); if(W.balItOff()) return p; return Math.floor(p * (1 + TG.b * tgFr(T))); }; });
// үхсэн цэргийн хэрэгсэл алга болно (шархтан хэрэгсэлээ хадгална)
ok(function(){ var _wa = woundAdd; woundAdd = function(T, lost){ var n0 = 0; ok(function(){ n0 = Math.max(0, Math.floor(S.res[T.k] || 0)); }); var got = _wa.apply(this, arguments);
  ok(function(){ if(W.balItOff()) return; var g = tgN(T); if(!g || !n0) return; var dead = Math.max(0, Math.floor(lost) - (got || 0)), x = Math.min(g, Math.round(g * dead / n0)); if(x > 0) tgS()[T.k] = g - x; }); return got; }; });
W.balTg = function(k, n){ if(W.balItOff()) return; var T = TR.find(function(x){ return x.k === k; }); if(!T) return; var need = Math.max(0, Math.floor(S.res[T.k] || 0) - tgN(T)); n = Math.min(+n || 0, need); if(n <= 0){ say('Бүх цэрэг хэрэгсэлтэй байна'); return; }
  var c = tgCost(T, n); if(!tgHas(c)){ say('Нөөц хүрэхгүй: ' + tgTxt(c)); return; } for(var r in c) S.res[r] -= c[r]; tgS()[T.k] = tgN(T) + n;
  try{ sfx('ok'); }catch(e){} say(TG[T.ty].e + ' ' + n + ' ' + TG[T.ty].n + ' хийлээ'); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} };
function tgCard(T){ var d = TG[T.ty], n = Math.max(0, Math.floor(S.res[T.k] || 0)), g = tgN(T), need = Math.max(0, n - g), bs = 'padding:5px 10px;font-size:13px', h = '';
  h += '<div class="card"><h3>' + itIco(d.ic, d.e, 34) + ' ' + d.n + '</h3><div class="sm">Хэрэгсэлтэй цэрэг +' + Math.round(TG.b * 100) + '% хүч. Цэрэг үхвэл хэрэгсэл хамт алга болно, шархтан бол хадгална.</div>';
  h += '<div class="sm" style="margin-top:4px">Хэрэгсэлтэй: <b>' + f(Math.min(g, n)) + ' / ' + f(n) + '</b>' + (g > n ? ' · агуулахад ' + f(g - n) : '') + '</div>';
  if(need > 0){ [Math.min(need, 10), Math.min(need, 100), need].filter(function(v, i, a){ return v > 0 && a.indexOf(v) === i; }).forEach(function(v){ var c = tgCost(T, v);
    h += '<div class="row" style="margin-top:6px"><div class="sm">' + f(v) + ' ш: ' + tgTxt(c) + '</div><button class="btn" style="' + bs + '" ' + (tgHas(c) ? '' : 'disabled') + ' onclick="balTg(\'' + T.k + '\',' + v + ')">Хийх</button></div>'; }); }
  return h + '</div>'; }
// ургамал, эм
var HB = { mk: 5, mg: 50, cap: 40 };
function hbS(){ S.bal = S.bal || {}; var o = S.bal.hb = S.bal.hb || {n: 0, md: 0, t: Date.now()}; return o; }
function hbRate(){ var L = 0; ok(function(){ L = S.bld.healer || 0; }); return L ? 1 + L * 0.5 : 0; }
function hbTick(){ var o = hbS(), r = hbRate(), now = Date.now(); if(!r){ o.t = now; return o; } var cp = Math.round(HB.cap + 10 * r), add = Math.floor((now - o.t) / 36e5 * r); if(add > 0){ o.n = Math.min(cp, o.n + add); o.t += add / r * 36e5; } if(o.n >= cp) o.t = now; return o; }
function mdHeal(){ var L = 1; ok(function(){ L = Math.max(1, S.bld.healer || 1); }); return 20 + 15 * L; }
W.balMk = function(n){ if(W.balItOff()) return; var o = hbTick(); n = Math.min(+n || 1, Math.floor(o.n / HB.mk)); if(n <= 0){ say('Ургамал хүрэхгүй'); return; } var g = HB.mg * n * tgLv(); if((S.res.gold || 0) < g){ say('Зоос хүрэхгүй'); return; }
  o.n -= HB.mk * n; o.md += n; S.res.gold -= g; try{ sfx('ok'); }catch(e){} say('🧪 ' + n + ' эм хийлээ'); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} };
W.balMd = function(){ if(W.balItOff()) return; var o = hbS(); if(o.md < 1) return; var cap = mdHeal(), tot = 0; ok(function(){ tot = hpTotal(); }); if(tot <= 0){ say('Шархтан цэрэг алга'); return; }
  var left = Math.min(cap, tot), healed = 0;
  ok(function(){ TR.forEach(function(T){ var w = ttArr(T.k, 1), a = ttArr(T.k); ttSync(T); var tw = ttSum(w); if(!tw) return; var take = Math.min(tw, Math.round(left * tw / tot)) || 0;
    for(var i = 0; i < 10 && take > 0; i++){ var x = Math.min(w[i], take); w[i] -= x; a[i] += x; S.res[T.k] = (S.res[T.k] || 0) + x; take -= x; healed += x; } }); });
  o.md--; try{ sfx('win'); }catch(e){} say('🧪 Эм: ' + healed + ' шархтан эдгэрлээ'); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} };
function hbCard(){ var o = hbTick(), r = hbRate(), bs = 'padding:5px 10px;font-size:13px', cp = Math.round(HB.cap + 10 * r), mk = Math.floor(o.n / HB.mk), g = HB.mg * tgLv();
  return '<div class="card"><h3>' + itIco('it_herb', '🌿', 30) + ' Ургамал: ' + o.n + '/' + cp + ' · ' + itIco('it_med', '🧪', 30) + ' Эм: ' + o.md + '</h3>'
    + '<div class="sm">Эмчийн гэр цагт ' + r + ' ургамал ургуулна. ' + HB.mk + ' ургамал + ' + f(g) + ' 🪙 = 1 эм. 1 эм ' + mdHeal() + ' шархтныг шууд эдгээнэ.</div>'
    + '<div style="margin-top:6px"><button class="btn" style="' + bs + '" ' + (mk ? '' : 'disabled') + ' onclick="balMk(1)">Эм хийх</button>' + (mk > 1 ? '<button class="btn" style="' + bs + ';margin-left:4px" onclick="balMk(' + mk + ')">Бүгд (' + mk + ')</button>' : '')
    + '<button class="btn" style="' + bs + ';margin-left:4px" ' + (o.md ? '' : 'disabled') + ' onclick="balMd()">Эм хэрэглэх</button></div></div>'; }
ok(function(){ var _bh = bldHTML; bldHTML = function(k){ var h = _bh.apply(this, arguments); try{ if(W.balItOff()) return h; var x = '', T = TR.find(function(y){ return y.b === k; });
  if(T) x = tgCard(T); else if(k === 'healer') x = hbCard(); if(!x) return h;
  var m = '<div class="card"><div class="row" style="gap:8px;flex-wrap:wrap"><button class="btn" onclick="startMove(', i = h.indexOf(m); h = i >= 0 ? h.slice(0, i) + x + h.slice(i) : h + x; }catch(e){} return h; }; });
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()){ var off = W.balItOff();
  h = '<div class="card" style="border-color:#ffd770"><h3>🛡 Цэргийн хэрэгсэл, эм</h3><div class="sm">Хэрэгсэл +15% хүч, ургамал, эм.</div><button class="btn" style="margin-top:6px" onclick="balGAset(null,null,null,' + (off ? 'false' : 'true') + ')">' + (off ? 'Унтраалттай · Асаах' : 'Асаалттай · Унтраах') + '</button></div>' + h; } }catch(e){} return h; }; });

/* ================= 14. БААТРЫН ХУВЦАС (2026-12-19) =================
   4 нүх: дуулга, хуяг, зэвсэг, гутал. 4 зэрэг: Энгийн, Ховор, Эрхэм, Домогт. Хайрцагнаас олдоно.
   Ижил 3 ширхэгийг нийлүүлж дараагийн зэрэг болгоно. Дуулга, зэвсэг = цохилт; хуяг, гутал = бие.
   Унтраах: itOff (цэргийн хэрэгсэлтэй хамт). */
var HG = { sl: [['helm', 'Дуулга', '⛑', 'a'], ['armor', 'Хуяг', '🥋', 'h'], ['weapon', 'Зэвсэг', '🗡', 'a'], ['boots', 'Гутал', '🥾', 'h']],
  rn: ['', 'Энгийн', 'Ховор', 'Эрхэм', 'Домогт'], v: [0, 0.03, 0.06, 0.10, 0.16], col: ['', '#c98a4a', '#cfd6de', '#6fb0ff', '#ffd23f'] };
function hgS(){ S.bal = S.bal || {}; var o = S.bal.hg = S.bal.hg || {}; o.inv = o.inv || {}; o.eq = o.eq || {}; return o; }
function hgSl(s){ return HG.sl.find(function(x){ return x[0] === s; }); }
function hgAdd(s, r){ if(!s) s = HG.sl[Math.floor(Math.random() * 4)][0]; var o = hgS(), k = s + '_' + r; o.inv[k] = (o.inv[k] || 0) + 1; return HG.rn[r] + ' ' + hgSl(s)[1].toLowerCase(); }
function hgB(id, st){ if(!id || W.balItOff()) return 0; var e = (S.bal && S.bal.hg && S.bal.hg.eq && S.bal.hg.eq[id]) || {}, b = 0; HG.sl.forEach(function(x){ if(x[3] === st && e[x[0]]) b += HG.v[e[x[0]]] || 0; }); return b; }
ok(function(){ var _a = hxA, _h = hxH; hxA = function(id){ return _a.apply(this, arguments) + hgB(id, 'a'); }; hxH = function(id){ return _h.apply(this, arguments) + hgB(id, 'h'); }; });
W.balHgEq = function(id, s){ if(W.balItOff() || !S.heroes[id]) return; var o = hgS(), e = o.eq[id] = o.eq[id] || {}, cur = e[s] || 0, best = 0;
  for(var r = 4; r >= 1; r--) if((o.inv[s + '_' + r] || 0) > 0 && r > cur){ best = r; break; }
  if(!best){ say('Илүү сайн ' + hgSl(s)[1].toLowerCase() + ' алга'); return; }
  o.inv[s + '_' + best]--; if(cur) o.inv[s + '_' + cur] = (o.inv[s + '_' + cur] || 0) + 1; e[s] = best; try{ sfx('ok'); }catch(x){} try{ save(); }catch(x){} try{ heroInfo(id); }catch(x){} refresh(); };
W.balHgOff = function(id, s){ var o = hgS(), e = o.eq[id]; if(!e || !e[s]) return; o.inv[s + '_' + e[s]] = (o.inv[s + '_' + e[s]] || 0) + 1; delete e[s]; try{ save(); }catch(x){} try{ heroInfo(id); }catch(x){} refresh(); };
W.balHgMg = function(s, r){ if(W.balItOff() || r >= 4) return; var o = hgS(), k = s + '_' + r; if((o.inv[k] || 0) < 3) return; o.inv[k] -= 3; hgAdd(s, r + 1); try{ sfx('win'); }catch(x){} say('✨ ' + HG.rn[r + 1] + ' ' + hgSl(s)[1].toLowerCase() + ' болголоо'); try{ save(); }catch(x){} try{ fillM(); }catch(x){} };
function hgIco(s, r, sz){ return itIco('it_hg_' + s + '_' + r, hgSl(s)[2], sz); }
function hgHeroCard(id){ var o = hgS(), e = o.eq[id] || {}, bs = 'padding:4px 8px;font-size:12px', h = '<div class="card"><h3>Баатрын хуяг</h3><div class="sm">Цохилт +' + Math.round(hgB(id, 'a') * 100) + '%, бие +' + Math.round(hgB(id, 'h') * 100) + '%</div>';
  HG.sl.forEach(function(x){ var r = e[x[0]] || 0, av = 0; for(var q = r + 1; q <= 4; q++) av += o.inv[x[0] + '_' + q] || 0;
    h += '<div class="row" style="margin-top:6px"><div>' + (r ? hgIco(x[0], r, 32) : '<span style="font-size:22px;opacity:.4">' + x[2] + '</span>') + ' ' + x[1] + ': <b style="color:' + (HG.col[r] || '#999') + '">' + (r ? HG.rn[r] + ' +' + Math.round(HG.v[r] * 100) + '%' : 'хоосон') + '</b></div><div>'
      + (av ? '<button class="btn" style="' + bs + '" onclick="balHgEq(\'' + id + '\',\'' + x[0] + '\')">Өмсгөх</button>' : '') + (r ? '<button class="btn" style="' + bs + ';margin-left:4px;background:#5b3d1e" onclick="balHgOff(\'' + id + '\',\'' + x[0] + '\')">Тайлах</button>' : '') + '</div></div>'; });
  return h + '</div>'; }
function hgInvCard(){ var o = hgS(), any = 0, bs = 'padding:4px 8px;font-size:12px', h = '<div class="card"><h3>Баатрын хуягны агуулах</h3><div class="sm">Хайрцагнаас олдоно. Ижил 3-ыг нийлүүлбэл дараагийн зэрэг болно. Баатрын «Үзүүлэлт» хэсэгт өмсгөнө.</div>';
  HG.sl.forEach(function(x){ for(var r = 1; r <= 4; r++){ var n = o.inv[x[0] + '_' + r] || 0; if(!n) continue; any = 1;
    h += '<div class="row" style="margin-top:6px"><div>' + hgIco(x[0], r, 30) + ' <span style="color:' + HG.col[r] + '">' + HG.rn[r] + '</span> ' + x[1].toLowerCase() + ' ×' + n + '</div>' + (r < 4 && n >= 3 ? '<button class="btn" style="' + bs + '" onclick="balHgMg(\'' + x[0] + '\',' + r + ')">3 → ' + HG.rn[r + 1] + '</button>' : '') + '</div>'; } });
  return any ? h + '</div>' : ''; }
ok(function(){ var _sh = shopHTML; shopHTML = function(){ var h = _sh.apply(this, arguments); try{ if(W.balItOff() || W.balChOff()) return h; var x = hgInvCard(); if(!x) return h; var m = '<h3 style="margin:12px 4px 4px">Алт худалдан авах</h3>', i = h.indexOf(m); h = i >= 0 ? h.slice(0, i) + x + h.slice(i) : h + x; }catch(e){} return h; }; });

/* ================= 15. КАРТЫН ТУЛААН, ШАТАР НУУХ =================
   Цэснээс хоёр товчийг нуух (index.html menuHTML), нээх гэвэл «түр хаалттай». Код, тоглогчийн өгөгдөл хэвээр.
   Дахин харуулах: админы самбар (ann/bal.mgOn) эсвэл localStorage dxx_mgon=1. */
W.balMgOn = function(){ return !!(gaCfg.mgOn || lsG('dxx_mgon') === '1'); };
['cardOpen', 'chessOpen'].forEach(function(k){ ok(function(){ var o = W[k]; if(typeof o !== 'function') return; W[k] = function(){ if(!W.balMgOn()){ try{ sayQ('Энэ тоглоом түр хаалттай'); }catch(e){} return; } return o.apply(this, arguments); }; }); });
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()){ var on = W.balMgOn();
  h = '<div class="card" style="border-color:#ffd770"><h3>🃏 Картын тулаан, шатар</h3><div class="sm">Цэснээс нуух эсвэл харуулах. Өгөгдөл хадгалагдана.</div><button class="btn" style="margin-top:6px" onclick="balGAset(null,null,null,null,' + (on ? 'false' : 'true') + ')">' + (on ? 'Харагдаж байна · Нуух' : 'Нуусан · Харуулах') + '</button></div>' + h; } }catch(e){} return h; }; });

/* ================= 16. ЦОЛ =================
   Гол цол = 3v3 улирлын зэрэг (нэрийн хажууд rkTag аль хэдийн харуулдаг).
   Нэмэлт цол = авсан цолноосоо нэгийг сонгоно (хуучин хааны зэрэг, бөх, медаль хэвээр + шинэ).
   VIP цол = зөвхөн гоёл, хүчгүй, VIP дуусвал алга болно.
   Профайл дээр: гол цол дээд талд, авсан цол, аваагүй нь саарал + яаж авах.
   Унтраах: ann/bal.tlOff эсвэл dxx_tloff=1 → хуучин цолны карт. */
W.balTlOff = function(){ return !!(gaCfg.tlOff || lsG('dxx_tloff') === '1'); };
var TLD = [
  {id: 'cp10', t: '📜 Аянчин', c: '#e8c07a', how: 'Түүхэн аянд 10 тулалдаан ял', f: function(){ var n = 0; ok(function(){ cpInit(); n = Object.keys(S.camp.done).length; }); return n >= 10; }},
  {id: 'cp30', t: '🏹 Аяны баатар', c: '#ffb04a', how: 'Түүхэн аянд 30 тулалдаан ял', f: function(){ var n = 0; ok(function(){ cpInit(); n = Object.keys(S.camp.done).length; }); return n >= 30; }},
  {id: 'q10', t: '🗺 Газар эзлэгч', c: '#9fe08a', how: 'Дэлхийн дайнд 10 улс эзэл', f: function(){ return chCq() >= 10; }},
  {id: 'q25', t: '🌍 Их байлдан дагуулагч', c: '#5fd0a0', how: 'Дэлхийн дайнд 25 улс эзэл', f: function(){ return chCq() >= 25; }},
  {id: 'c10', t: '🛡 Кланы дайчин', c: '#8fc0ff', how: 'Клан дайнд 10 ялалт', f: function(){ return (S.cwn || 0) >= 10; }},
  {id: 'c50', t: '⚔ Кланы баатар', c: '#5f9fff', how: 'Клан дайнд 50 ялалт', f: function(){ return (S.cwn || 0) >= 50; }},
  {id: 'vm', t: '🏇 Дэлхийн байлдан дагуулагч', c: '#ff8a5a', how: 'Ялалтын зам: аяныг бүтэн дуусга', f: function(){ return !!(S.vic && S.vic.m); }},
  {id: 've', t: '💰 Их эдийн засагч', c: '#ffd24a', how: 'Ялалтын зам: эдийн засаг', f: function(){ return !!(S.vic && S.vic.e); }},
  {id: 'vc', t: '📚 Мэргэн хаан', c: '#c9a0ff', how: 'Ялалтын зам: бүх 15 судалгаа', f: function(){ return !!(S.vic && S.vic.c); }},
  {id: 'kh', t: '🏯 Их Хаан', c: '#ffd770', how: 'Хархорумыг босго', f: function(){ return !!S.title; }},
  {id: 'wk27', t: '❄ Өвлийн хаан', c: '#9fdcff', how: 'Өвлийн баяр 2026-д 1,500 оноо цуглуул', f: function(){ return !!(S.ob26 && S.ob26.m && S.ob26.m.indexOf(4) >= 0); }},
  {id: 'vip', t: '💎 VIP', c: '#ff7bf0', how: 'VIP идэвхтэй үед (гоёл, хүч өгөхгүй)', vip: 1, f: function(){ return vipActive(); }}];
function tlSea(){ var L = []; ok(function(){ var h = (S.sea && S.sea.h) || []; h.forEach(function(x){ if(!x || x.s == null || !W.RK) return; var r = RK.of(x.pk || x.er); L.push({id: 's' + x.s, t: 'S' + x.s + ' · ' + r.t.n, c: r.t.c, sea: 1}); }); }); return L; }
var _ttlOw = null;
function tlOwned(){ var L = []; ok(function(){ if(_ttlOw) L = _ttlOw().slice(); }); L = L.concat(tlSea()); TLD.forEach(function(d){ var y = false; ok(function(){ y = d.f(); }); if(y) L.push({id: d.id, t: d.t, c: d.c, vip: d.vip}); }); return L; }
function tlCur(){ var id = S.prof && S.prof.ti; if(!id) return null; var L = tlOwned(); for(var i = 0; i < L.length; i++) if(L[i].id === id) return L[i]; return null; }
function tlEsc(t){ return String(t || '').replace(/[<>&"]/g, ''); }
function tlChip(x, on, click){ var vip = x.vip ? ';background:linear-gradient(135deg,#5a1b52,#2b0f3a);border-color:#ff7bf0;box-shadow:0 0 8px #ff7bf088' : ''; return '<button ' + (click ? 'onclick="setTitle(\'' + x.id + '\')" ' : '') + 'style="margin:3px;padding:6px 10px;border-radius:14px;border:2px solid ' + (on ? '#ffd770' : '#6b4a24') + ';background:' + (on ? '#5a3b17' : '#2b1d12') + ';color:' + x.c + ';font-weight:bold;font-size:13px' + vip + '">' + tlEsc(x.t) + '</button>'; }
function tlGrey(d){ return '<div style="display:flex;justify-content:space-between;gap:8px;padding:4px 6px;border-bottom:1px solid #fff1;opacity:.55;filter:grayscale(1)"><b style="font-size:12px">' + tlEsc(d.t) + '</b><span class="sm" style="text-align:right">' + tlEsc(d.how) + '</span></div>'; }
function tlMain(er){ if(!W.RK) return ''; var r = RK.of(er || 1000); return '<div style="display:flex;align-items:center;justify-content:center;gap:8px;margin:2px 0 6px">' + RK.badge(r.e, 30) + '<div style="text-align:left"><div class="sm">Гол цол · 3v3 улирал ' + RK.season() + '</div><b style="color:' + r.t.c + ';font-size:16px">' + r.lab + '</b></div></div>'; }
function tlCard(){
  var L = tlOwned(), c = tlCur(), ids = {}; L.forEach(function(x){ ids[x.id] = 1; });
  var h = '<div class="card"><div class="sm" style="margin-bottom:4px">🏷 Цол</div>' + tlMain(RK && RK.my ? RK.my() : 1000)
    + '<div style="text-align:center;margin-bottom:4px">Нэмэлт цол: <b style="color:' + (c ? c.c : '#c9b890') + '">' + (c ? tlEsc(c.t) : 'байхгүй') + '</b></div>'
    + '<div style="display:flex;flex-wrap:wrap;justify-content:center">' + tlChip({id: '', t: 'Цолгүй', c: '#c9b890'}, !c, 1) + L.map(function(x){ return tlChip(x, c && c.id === x.id, 1); }).join('') + '</div>';
  var gr = TLD.filter(function(d){ return !ids[d.id]; });
  if(gr.length) h += '<div class="sm" style="margin:8px 0 2px">Авах боломжтой цол</div>' + gr.map(tlGrey).join('');
  return h + '<div class="sm" style="margin-top:6px;opacity:.8">Чатад гол цол, Хааны зэрэг хоёр өөрөө харагдана. Тусгай цол (❄, 🏹, 🛡 гэх мэт) сонговол нэмж гарна. Медаль зөвхөн профайлд харагдана.</div></div>'; }
ok(function(){
  W.tlAll = function(){ return TLD; };
  _ttlOw = W.ttlOwned;
  var _ts = W.ttlSend, _tc = W.ttlCol, _st = W.setTitle;
  W.ttlOwned = function(){ return W.balTlOff() ? _ttlOw() : tlOwned(); };
  W.ttlSend = function(){ if(W.balTlOff()) return _ts(); var c = tlCur(); return c ? tlEsc(c.t).slice(0, 24) : ''; };
  W.ttlCol = function(){ if(W.balTlOff()) return _tc(); var c = tlCur(); return (c && /^#[0-9a-fA-F]{3,8}$/.test(c.c || '')) ? c.c : ''; };
  W.setTitle = function(id){ if(W.balTlOff()) return _st(id); try{ if(id && !tlOwned().some(function(x){ return x.id === id; })) return; S.prof.ti = id || ''; save(); refresh(); say(id ? 'Цол солигдлоо ✓' : 'Цол авлаа'); }catch(e){} setTimeout(function(){ try{ clPushL(true); }catch(e){} }, 2000); };
});
ok(function(){ var _ph = profHTML; profHTML = function(){ var h = _ph.apply(this, arguments); try{ if(W.balTlOff()) return h;
  var a = h.indexOf('<div class="card"><div class="sm" style="margin-bottom:4px">🏷 Цол тэмдэг'), m = 'сонголт нэмэгдэнэ</div></div>', b = a >= 0 ? h.indexOf(m, a) : -1;
  if(a >= 0 && b > a) h = h.slice(0, a) + tlCard() + h.slice(b + m.length); }catch(e){} return h; }; });
// бусад тоглогч харах: lb.v.tl = [[id, текст, өнгө], ...], v.tc = одоогийн
ok(function(){ var _ss = socSnap; socSnap = function(){ var o = _ss.apply(this, arguments); try{ if(!W.balTlOff()){ o.tl = tlOwned().slice(0, 30).map(function(x){ return [String(x.id).slice(0, 8), tlEsc(x.t).slice(0, 28), /^#[0-9a-fA-F]{3,8}$/.test(x.c || '') ? x.c : '#ffd770']; }); var c = tlCur(); o.tc = c ? String(c.id).slice(0, 8) : ''; } }catch(e){} return o; }; });
function tlOther(r){ var v = (r && r.v) || {}, er = 0; ok(function(){ er = W.rkEr ? rkEr(r) : 0; }); var tl = (Array.isArray(v.tl) ? v.tl : []).map(function(x){ return typeof x === 'string' ? x.split('|') : x; }), ids = {};   /* lb-д 'id|текст|өнгө' мөрөөр хадгална */
  var h = '<div class="card"><div class="sm" style="margin-bottom:4px">🏷 Цол</div>' + (er ? tlMain(er) : '<div class="sm" style="text-align:center">3v3 тоглоогүй</div>');
  if(tl.length){ h += '<div style="display:flex;flex-wrap:wrap;justify-content:center">' + tl.map(function(x){ if(!Array.isArray(x)) return ''; ids[x[0]] = 1; var col = /^#[0-9a-fA-F]{3,8}$/.test(x[2] || '') ? x[2] : '#ffd770'; return tlChip({id: '', t: x[1], c: col, vip: x[0] === 'vip'}, x[0] === v.tc || (!!v.ti && x[1] === v.ti), 0); }).join('') + '</div>'; }
  else h += '<div class="sm" style="text-align:center;opacity:.7">Нэмэлт цол алга</div>';
  var gr = TLD.filter(function(d){ return !ids[d.id] && !d.vip; }); if(tl.length && gr.length) h += '<div class="sm" style="margin:8px 0 2px">Аваагүй цол</div>' + gr.map(tlGrey).join('');
  return h + '</div>'; }
ok(function(){ var _sv = socView; socView = function(){ var h = _sv.apply(this, arguments); try{ if(W.balTlOff() || !CL || !CL.sv || CL.sv.id === CL.uid) return h; h += tlOther(CL.sv); }catch(e){} return h; }; });
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()){ var off = W.balTlOff();
  h = '<div class="card" style="border-color:#ffd770"><h3>🏷 Шинэ цолны систем</h3><div class="sm">3v3 гол цол, нэмэлт цол, VIP цол, профайл дээрх жагсаалт.</div><button class="btn" style="margin-top:6px" onclick="balGAset(null,null,null,null,null,' + (off ? 'false' : 'true') + ')">' + (off ? 'Унтраалттай · Асаах' : 'Асаалттай · Унтраах') + '</button></div>' + h; } }catch(e){} return h; }; });

/* ================= 17. НАЙЗТАЙ 3v3 — ШАГНАЛГҮЙ =================
   Найзын профайлаас эхэлсэн тулаан (e.frd эсвэл e.fr+back='soc'): зоос, мах, Алт, олдвор, мал,
   даалгавар, Pass, XP, хайрцагны ахиц өгөхгүй. Эло, аренагийн тоо аль хэдийн тоологддоггүй.
   Унтраах: ann/bal.frOff эсвэл dxx_froff=1. */
W.balFrOff = function(){ return !!(gaCfg.frOff || lsG('dxx_froff') === '1'); };
function frIs(e){ return !!(e && (e.frd || (e.fr && e.back === 'soc'))); }
var FRK = ['res', 'relics', 'animals', 'st', 'dq', 'pass', 'xp', 'pl', 'stn'];
ok(function(){ var _bf = btFinish; btFinish = function(win){
  var e = (typeof BT !== 'undefined' && BT) ? BT.e : null, fr = !W.balFrOff() && frIs(e) && !BT.done, snap = null, ch = null;
  if(fr){ snap = {}; FRK.forEach(function(k){ if(S[k] !== undefined) snap[k] = JSON.stringify(S[k]); }); ch = S.bal && S.bal.ch ? JSON.stringify(S.bal.ch) : null; }
  var r = _bf.apply(this, arguments);
  if(fr && snap){ ok(function(){ FRK.forEach(function(k){ if(snap[k] !== undefined) S[k] = JSON.parse(snap[k]); }); if(ch && S.bal) S.bal.ch = JSON.parse(ch);
    try{ syncEnts(false); }catch(x){} var b = document.getElementById('bres'); if(b){ b.innerHTML = '<h2>' + (win ? 'Ялалт!' : 'Ялагдлаа') + '</h2><div class="sm">🤝 Нөхөрсөг тулаан — шагналгүй</div><button class="btn" onclick="btEnd()">Үргэлжлүүлэх</button>'; }
    try{ save(); refresh(); }catch(x){} }); }
  return r; }; });

/* ================= 18. «ДАЙН» ТӨВ + ДАВТАН ДАЙРАЛТ + АЯНД ШУУД ҮРГЭЛЖЛЭХ =================
   «Дайн» цэс: дээр нь Түүхэн аян (гол зам), доор нь Дэлхийн дайн, 3v3, Клан дайн товч.
   Санамсаргүй Татар дайралтын оронд ялсан бүлгээ давтан тоглоно (өдрийн хязгаар, шагнал хэвээр).
   Аянд ялахад «Дараагийн тулаан ▶» товчоор тэр бүлгийн дараагийн тулаан руу шууд орно.
   Унтраах: ann/bal.dnOff эсвэл dxx_dnoff=1 → хуучин «Дайн». S.dnw хадгалагдсан хэвээр. */
W.balDnOff = function(){ return !!(gaCfg.dnOff || lsG('dxx_dnoff') === '1'); };
function dnCamp(){ var n = 0, t = 0; ok(function(){ cpInit(); n = Object.keys(S.camp.done).length; t = CAMP.reduce(function(a, _, i){ return a + CSN(i); }, 0); }); return {n: n, t: t}; }
function dnNextSt(){ var r = null; ok(function(){ cpInit(); for(var ci = 0; ci < CAMP.length && !r; ci++){ if(!chOpen(ci)) continue; for(var s = 0; s < CSN(ci); s++) if(!S.camp.done[ci + ':' + s]){ r = {ci: ci, s: s}; break; } } }); return r; }
function dnHub(){
  var c = dnCamp(), nx = dnNextSt(), nm = '';
  ok(function(){ if(nx) nm = CAMP[nx.ci].n + ' · ' + (nx.s === CSN(nx.ci) - 1 ? 'БОСС' : stName(nx.ci, nx.s)); });
  var b = 'style="flex:1;min-width:0;padding:10px 4px;font-size:13px;line-height:1.2"';
  return '<div class="card" style="border-color:#e9c15a;box-shadow:0 0 10px #e9c15a44"><h3>🗺 Түүхэн аян</h3><div class="sm">Гол зам. Овог, аймгуудыг нэгтгэж баатар, Алт ав.</div>'
    + '<div class="sm" style="margin:4px 0">Явц: <b>' + c.n + '/' + c.t + '</b> тулаан' + (nm ? ' · Дараагийнх: <b>' + nm + '</b>' : '') + '</div>'
    + '<button class="btn red" style="width:100%" onclick="' + "openM('camp')" + '//startBattle(0)">⚔ ' + (nx ? 'Аянд орох' : 'Аян нээх') + '</button>'
    + '<button class="btn" style="width:100%;margin-top:4px;background:#5b3d1e" onclick="openM(\'camp\')">📜 Аяны газрын зураг</button></div>'
    + '<div class="card"><div style="display:flex;gap:6px">'
    + '<button class="btn" ' + b + ' onclick="closeM();openM(\'wmap\')">🌍<br>Дэлхийн дайн</button>'
    + '<button class="btn" ' + b + ' onclick="openM(\'tarena\')">🏟<br>3v3 арена</button>'
    + '<button class="btn" ' + b + ' onclick="closeM();openM(\'wmap\');setTimeout(function(){try{cwOpen()}catch(e){}},700)">🛡<br>Клан дайн</button></div></div>'; }
// ялсан бүлгээ давтах (хуучин өдрийн дайралтын хязгаар, шагнал)
function dnBeaten(){ var L = []; ok(function(){ cpInit(); for(var ci = 0; ci < CAMP.length; ci++) if(S.camp.join[ci] || chDoneN(ci) >= CSN(ci)) L.push(ci); }); return L; }
function dnRew(){ var L = S.pl || 1; return {g: Math.round(150 + L * 45), m: Math.round(40 + L * 12), bi: Math.min(6, Math.floor(L / 6))}; }
W.balRaid = function(ci){ try{
  if(!Object.keys(S.heroes || {}).length){ say('Эхлээд баатар дууд'); return; }
  if(dnLeft() <= 0){ say('⚔ Өнөөдрийн ' + DNMAX + ' давтан дайралт дууссан. Шөнө 00:00-д шинэчлэгдэнэ'); return; }
  if(dnBeaten().indexOf(ci) < 0){ say('Эхлээд энэ бүлгийг аянд ял'); return; }
  var t = CAMP[ci], r = dnRew();
  var E = {n: t.n + ' · давтан дайралт', p: stepP(ci, CSN(ci) - 1), fc: t.fc, g: r.g, m: r.m, bi: r.bi, land: 1, back: 'dain',
    cb: function(){ try{ dqInit(); S.dq.dn = (S.dq.dn || 0) + 1; if((S.won || 0) < ENEMIES.length) S.won = (S.won || 0) + 1; save(); }catch(e){} }};
  closeM(); startBattle(0, E); }catch(e){} };
function dnRaidCard(){
  var L = dnBeaten(); if(!L.length) return '';
  var r = dnRew(), P = 0; ok(function(){ P = totalPower(); });
  var h = '<div class="card"><h3>🔁 Давтан дайралт</h3><div class="sm">Ялсан бүлгээ дахин дайрч олз ав. Өдөрт <b>' + dnLeft() + '/' + DNMAX + '</b> · Шагнал: ' + f(r.g) + ' 🪙 · ' + f(r.m) + ' мах · ' + (3 + r.bi) + ' 🔮</div>';
  L.slice(-4).reverse().forEach(function(ci){ var t = CAMP[ci], p = stepP(ci, CSN(ci) - 1), k = P / p;
    h += '<div class="row" style="margin-top:6px"><div><b>' + t.n + '</b><div class="sm">Дайсны хүч ' + f(p) + ' · ' + (k >= 1.3 ? 'Амархан' : k >= 0.9 ? 'Тэнцүү' : 'Хэцүү') + '</div></div><button class="btn red" onclick="balRaid(' + ci + ')">Дайрах</button></div>'; });
  return h + '</div>'; }
ok(function(){ var _dh = W.dnDailyHTML; W.dnDailyHTML = function(){ if(W.balDnOff() || (S.won || 0) < 1) return _dh.apply(this, arguments); return dnRaidCard(); }; });
ok(function(){ var _mc = modalContent; modalContent = function(k){ var h = _mc.apply(this, arguments); try{ if(k === 'dain' && !W.balDnOff() && typeof h === 'string'){
  h = h.replace(/<div class="sm" style="text-align:center;margin:-4px 0 6px">⚔ Өнөөдрийн дайралт:[\s\S]*?<\/div>/, '');
  var i = h.indexOf('<h2>Дайн</h2>'); if(i >= 0 && (S.won || 0) >= 1) h = h.slice(0, i + 13) + dnHub() + h.slice(i + 13); } }catch(e){} return h; }; });
// аянд ялахад дараагийн тулаан руу шууд
var CPC = null;
ok(function(){ var _cs = campStart; campStart = function(ci, s, skip){ CPC = {ci: ci, s: s}; return _cs.apply(this, arguments); }; });
W.balCpNext = function(ci, s){ try{ btEnd(); }catch(e){} setTimeout(function(){ try{ closeM(); }catch(e){} try{ campStart(ci, s, 1); }catch(e){} }, 250); };
ok(function(){ var _bf = btFinish; btFinish = function(win){ var e = (typeof BT !== 'undefined' && BT) ? BT.e : null, cp = !!(e && typeof e.back === 'string' && e.back.indexOf('cmap:') === 0 && !BT.done), cur = CPC;
  var r = _bf.apply(this, arguments);
  ok(function(){ if(!win || !cp || W.balDnOff() || !cur || e.back !== 'cmap:' + cur.ci) return; var ns = cur.s + 1; if(ns >= CSN(cur.ci)) return;
    var b = document.getElementById('bres'); if(!b) return; var p = stepP(cur.ci, ns);
    b.insertAdjacentHTML('beforeend', '<button class="btn red" style="margin-top:6px" onclick="balCpNext(' + cur.ci + ',' + ns + ')">Дараагийн тулаан ▶ <span class="sm">' + (ns === CSN(cur.ci) - 1 ? 'БОСС' : stName(cur.ci, ns)) + ' · ' + f(p) + '</span></button>'); });
  return r; }; });

/* ================= 19. АЛДАА ЗАСВАР: ДУУ, ДАЙН ӨӨРӨӨ ЭХЛЭХ, УДААН АЧААЛАЛТ =================
   1) Эхлэлийн дуу тоглоомд орсны дараа зогсоно; тулаан дууссан бол тулааны дуу тосгоны дуу руу солигдоно.
   2) Тоглоомоо нээхэд газрын зураг дээрх цуваа дайралт өөрөө эхлэхгүй: «Дайнаа үргэлжлүүлэх үү?» гэж асууна.
   3) 3D тулаан (38 MB) удаан ачаалбал «2D тулаанаар эхлэх» / «Болих» товч гарна.
   Унтраах: ann/bal.fxOff эсвэл dxx_fxoff=1. */
W.balFxOff = function(){ return !!(gaCfg.fxOff || lsG('dxx_fxoff') === '1'); };
function fxInBattle(){ var b = false; ok(function(){ b = !!((typeof BT !== 'undefined' && BT) || (typeof RT !== 'undefined' && RT) || document.getElementById('rts') || document.getElementById('btl') || (W.SD && W.SD.st && W.SD.st !== 'idle')); }); return b; }
var FX = {t0: Date.now(), b3: 0, b3r: 0};
setInterval(function(){ if(W.balFxOff()) return; ok(function(){
  // 1) эхлэлийн дуу
  var a = W.DXX_SPL; if(a && !a.paused && (W.DXX_SPLDONE || !document.getElementById('splash') || getComputedStyle(document.getElementById('splash')).display === 'none')){ if(W.DXX_SPLSTOP && !W.DXX_SPLDONE) DXX_SPLSTOP(); else a.pause(); }
  // тулааны дуу тулаангүй үед
  if(W.MUSV && MUSV.a && MUSV.a.battle && !MUSV.a.battle.paused && !fxInBattle()){ MUSV.a.battle.pause(); try{ musPlay('village'); }catch(e){} }
  else if(W.MUSV && MUSV.want === 'battle' && !fxInBattle()){ try{ musPlay('village'); }catch(e){} }
  // 3) 3D ачаалалт
  var el = document.getElementById('rts'); if(el && el.classList.contains('b3')){ if(!FX.b3){ FX.b3 = Date.now(); FX.b3r = 0; } if(!FX.b3r && Date.now() - FX.b3 > 7000 && !document.getElementById('b3slow')){ var d = document.createElement('div'); d.id = 'b3slow'; d.style.cssText = 'position:absolute;left:50%;bottom:16px;transform:translateX(-50%);z-index:9;display:flex;gap:8px;background:#000b;padding:8px 10px;border-radius:12px;align-items:center;color:#ffeab5;font:13px sans-serif'; d.innerHTML = '<span>3D тулаан ачаалж байна…</span><button class="btn red" onclick="balB3Old()">2D тулаанаар эхлэх</button><button class="btn" onclick="balB3Stop()">Болих</button>'; el.appendChild(d); } }
  else { FX.b3 = 0; FX.b3r = 0; }
}); }, 1000);
ok(function(){ var _r = W.b3Ready; if(typeof _r !== 'function') return; W.b3Ready = function(){ FX.b3r = 1; try{ var d = document.getElementById('b3slow'); if(d) d.remove(); }catch(e){} return _r.apply(this, arguments); }; });
W.balB3Old = function(){ try{ if(W.b3Old) b3Old(); }catch(e){} };
W.balB3Stop = function(){ try{ var x = document.getElementById('b3x'); if(x) x.dataset.c = '1'; if(W.b3Exit) b3Exit(); }catch(e){} };
// 2) цуваа ирэхэд асуух
ok(function(){ var _wb = wmBattle; wmBattle = function(e, tc, mm){ var self = this, args = arguments;
  if(W.balFxOff() || !mm || mm.ty === 'camp') return _wb.apply(self, args);
  var away = !document.getElementById('wmap') || (Date.now() - FX.t0 < 90000);
  if(!away) return _wb.apply(self, args);
  var nm = ''; try{ nm = String((e && e.n) || 'Дайсан').replace(/[<>&"]/g, ''); }catch(x){}
  try{ dxAsk('<b>Дайнаа үргэлжлүүлэх үү?</b><br><span class="sm">Таны цуваа ' + nm + ' дээр хүрч ирлээ.</span>', 'Үргэлжлүүлэх', function(){ if(fxInBattle()){ say('Одоо тулаан явж байна'); return; } _wb.apply(self, args); }, 'Дараа'); }
  catch(x){ return _wb.apply(self, args); } }; });

/* ================= 20. ₮-ӨӨР ЗАРАХ: ТҮВШНИЙ БАГЦ, 7 ХОНОГИЙН ХЯМДРАЛ, ДОМОГТ БААТАР (2026-12-19) =================
   Алтны оронд QPay (₮). Төлбөрийг Worker (tnh-qpay) шалгаж, нэхэмжлэхийг бараа+тоглогчтой холбоно,
   нэг удаагийн хязгаарыг сервер барина. Үнэ Worker-ийн PRICES-тэй ижил байх ёстой.
   Асаах: ann/bal.mntOn эсвэл dxx_mnton=1 (/bal/ тест дээр үргэлж асаалттай). Унтраах: dxx_mntoff=1 → Алтаар. */
var MNTP = { lv10: 2900, lv20: 6900, lv30: 12900, wk_sh: 2900, wk_st: 1900, wk_b8: 3900, wk_r8: 3900, wk_t8: 3900, wk_sd: 2900, wk_g: 1900, wk_rl: 3900,
  leg_chinggis: 49900, leg_subeedei: 49900, leg_khubilai: 49900 };
W.balMnt = function(){ if(lsG('dxx_mntoff') === '1') return false; var tp = false; try{ tp = location.pathname.indexOf('/bal/') === 0; }catch(e){}
  return !!(gaCfg.mntOn || lsG('dxx_mnton') === '1' || tp); };
function mntOk(){ var ok2 = W.balMnt() && !W.balShopOff(); ok(function(){ if(!(typeof PAY !== 'undefined' && PAY.ready)) ok2 = false; }); return ok2; }
function mntF(n){ return String(n).replace(/\B(?=(\d{3})+(?!\d))/g, ',') + '₮'; }
function mntUid(){ var u = ''; ok(function(){ u = (typeof CL !== 'undefined' && CL.uid) || ''; }); return /^[A-Za-z0-9_-]{10,64}$/.test(u) ? u : ''; }
function mntGrant(id){ S.bal = S.bal || {}; payInit();
  if(/^lv\d+$/.test(id)){ var lv = +id.slice(2), x = LVP.find(function(y){ return y.lv === lv; }); if(!x || S.paid[id]) return; S.paid[id] = 1; S.bal.lp = S.bal.lp || {}; S.bal.lp[lv] = 1;
    S.res.gold += x.g; shSh(x.sh); shIt(x.it); if(x.st) try{ stnGain(x.st); }catch(e){}
    if(x.rl) try{ var P = RELICS.filter(function(r){ return r.s >= 4; }); var r = P[Math.floor(Math.random() * P.length)]; if(r) S.relics[r.id] = (S.relics[r.id] || 0) + 1; }catch(e){}
    say('🎁 Lv ' + lv + ' багц авлаа'); }
  else if(id.indexOf('wk_') === 0){ var k = id.slice(3), o = WKO.find(function(y){ return y.k === k; }); if(!o) return;
    var b = S.bal.wk = (S.bal.wk && S.bal.wk.w === wkId()) ? S.bal.wk : {w: wkId(), b: {}}; b.b[k] = 1; try{ o.f(); }catch(e){} say('✔ ' + o.n); }
  else if(id.indexOf('leg_') === 0){ var hid = id.slice(4), h = HEROES.find(function(y){ return y.id === hid && y.s === 5; }); if(!h) return; S.bal.leg = Date.now(); giveHero(hid); say('👑 ' + h.n + ' таных боллоо'); }
  try{ sfx('win'); }catch(e){} try{ save(); }catch(e){} try{ refresh(); }catch(e){} try{ fillM(); }catch(e){} }
var MNTE = { login: 'Эхлээд бүртгүүлж нэвтэрнэ үү', once: 'Та үүнийг аль хэдийн авсан байна', week: 'Энэ хямдрал дууссан', item: 'Төлбөрийн систем шинэчлэгдэж байна, түр хүлээнэ үү', kv: 'Төлбөрийн систем шинэчлэгдэж байна, түр хүлээнэ үү' };
async function mntBuy(id){ if(!MNTP[id]) return; var uid = mntUid(); if(!uid){ sayQ(MNTE.login); return; }
  if(PAY.busy) return; PAY.busy = 1; sayQ('Нэхэмжлэх үүсгэж байна...');
  try{ var d = await payPost('/create', {item: id, uid: uid}); PAY.busy = 0; if(!d.ok){ sayQ(MNTE[d.e] || 'Төлбөрийн систем түр ажиллахгүй байна'); return; } payShow(id, d); }
  catch(e){ PAY.busy = 0; sayQ('Интернет холболт шалгана уу'); } }
W.balMntBuy = mntBuy;
ok(function(){ var _gp = grantPack; grantPack = function(id){ if(typeof id === 'string' && MNTP[id]) return mntGrant(id); return _gp.apply(this, arguments); }; });
ok(function(){ var _pn = payName, _pp = payPrice;
  payName = function(id){ if(typeof id === 'string' && MNTP[id]){ if(/^lv/.test(id)) return 'Lv ' + id.slice(2) + ' багц'; if(/^wk_/.test(id)){ var o = WKO.find(function(y){ return y.k === id.slice(3); }); return '7 хоногийн хямдрал · ' + (o ? o.n : ''); }
    var h = HEROES.find(function(y){ return y.id === id.slice(4); }); return 'Домогт баатар · ' + (h ? h.n : ''); } return _pn.apply(this, arguments); };
  payPrice = function(id){ if(typeof id === 'string' && MNTP[id]) return MNTP[id]; return _pp.apply(this, arguments); }; });
// /check-д тоглогчийн id нэмнэ (нэхэмжлэхийг өөр тоглогч ашиглахгүй)
ok(function(){ var _pp2 = payPost; payPost = function(path, obj){ try{ if(path === '/check' && obj && !obj.uid){ var u = mntUid(); if(u) obj.uid = u; } }catch(e){} return _pp2.apply(this, arguments); }; });
// шинэ дэлгүүрт (bal/shp2.js) өгөх мэдээлэл
W.shpApi = { lvp: function(){ return lvpOpen(); }, lvpTxt: lvpTxt, wk: wkPick, wkB: function(){ return (S.bal && S.bal.wk && S.bal.wk.w === wkId()) ? S.bal.wk.b : {}; },
  wkLeft: function(){ return Math.ceil((7 * 864e5 - ((Date.now() + 8 * 36e5 - 4 * 864e5) % (7 * 864e5))) / 864e5); }, legCd: function(){ return (S.bal && S.bal.leg) ? Math.max(0, Math.ceil((30 * 864e5 - (Date.now() - S.bal.leg)) / 864e5)) : 0; },
  get leg(){ return SHP.leg; }, mnt: mntOk, P: MNTP, pr: function(id, alt){ return mntOk() && MNTP[id] ? mntF(MNTP[id]) : f(alt) + ' Алт'; }, stIt: function(){ return W.balShopOff() ? {} : SHP.stIt; }, stSh: function(){ return W.balShopOff() ? 0 : SHP.stSh; } };
// Алтны товчийг ₮ болгоно
var _lvp = W.balLvp, _wko = W.balWko, _leg = W.balLeg;
W.balLvp = function(lv){ if(!mntOk()) return _lvp(lv); var x = LVP.find(function(y){ return y.lv === lv; }); if(!x) return;
  if(!lvpOpen().find(function(y){ return y.x === x; })){ say('Энэ багцын хугацаа дууссан'); return; } var id = 'lv' + lv;
  dxAsk('<b>Lv ' + lv + ' багц</b><br>' + lvpTxt(x) + '<br>Үнэ: ' + mntF(MNTP[id]) + ' (QPay)', 'Авах · ' + mntF(MNTP[id]), function(){ mntBuy(id); }); };
W.balWko = function(k){ if(!mntOk()) return _wko(k); var o = wkPick().find(function(x){ return x.k === k; }); if(!o) return; var id = 'wk_' + k;
  var b = (S.bal && S.bal.wk && S.bal.wk.w === wkId()) ? S.bal.wk.b : {}; if(b[k]){ say('Энэ 7 хоногт авсан'); return; }
  dxAsk('<b>' + o.n + '</b><br>Үнэ: ' + mntF(MNTP[id]) + ' (QPay)', 'Авах · ' + mntF(MNTP[id]), function(){ mntBuy(id); }); };
W.balLeg = function(hid){ if(!mntOk()) return _leg(hid); var h = HEROES.find(function(x){ return x.id === hid && x.s === 5; }); if(!h) return; S.bal = S.bal || {}; var id = 'leg_' + hid; if(!MNTP[id]) return;
  if(S.bal.leg && Date.now() - S.bal.leg < 30 * 864e5){ say('Дараагийн сонголт ' + Math.ceil((30 * 864e5 - (Date.now() - S.bal.leg)) / 864e5) + ' хоногийн дараа'); return; }
  dxAsk('<b>' + h.n + '</b> (домогт баатар)<br>' + (S.heroes[hid] ? 'Танд байгаа тул хэлтэрхий болж од ахиулна.' : 'Шууд таны баатар болно.') + '<br>Үнэ: ' + mntF(MNTP[id]) + ' (QPay)', 'Авах · ' + mntF(MNTP[id]), function(){ mntBuy(id); }); };
// дэлгүүрийн картын үнийн бичиг
var _spc = shpCards;
shpCards = function(){ var h = _spc(); if(!mntOk()) return h;
  LVP.forEach(function(x){ h = h.split('onclick="balLvp(' + x.lv + ')">' + x.p + ' Алт<').join('onclick="balLvp(' + x.lv + ')">' + mntF(MNTP['lv' + x.lv]) + '<'); });
  WKO.forEach(function(o){ h = h.split('onclick="balWko(\'' + o.k + '\')">' + o.p + ' Алт<').join('onclick="balWko(\'' + o.k + '\')">' + mntF(MNTP['wk_' + o.k]) + '<'); });
  h = h.split(SHP.leg + ' Алт · 30 хоногт 1 удаа').join(mntF(49900) + ' · 30 хоногт 1 удаа');
  return h; };

/* ================= 21. ШАГНАЛ ХАРУУЛАХ ДЭЛГЭЦ (2026-12-19) =================
   Үнэгүй сав, өдрийн сав, Pass, Хааны тэтгэмж, админы бэлэг: нээхэд юу авснаа жагсааж харуулна (өмнө нь зөвхөн жижиг бичиг).
   Авахаас өмнөх, дараах өгөгдлийг харьцуулж нэмэгдсэнийг бүгдийг гаргана. Унтраах: dxx_rvoff=1. */
var RVN = {gold: ['🪙', 'Зоос'], alt: ['💎', 'Алт', 4], meat: ['🍖', 'Мах'], milk: ['🥛', 'Сүү'], wool: ['🧶', 'Ноос'], wood: ['🪵', 'Мод'], grain: ['🌾', 'Тариа'], stone: ['🪨', 'Чулуу'], iron: ['⛓', 'Төмөр']};
var RVI = {b1: ['🔨', 'Барилга хурдасгагч 1ц'], b8: ['🏗', 'Барилга хурдасгагч 8ц', 2], r1: ['🔬', 'Судалгаа хурдасгагч 1ц'], r8: ['📚', 'Судалгаа хурдасгагч 8ц', 2], t1: ['⚔', 'Цэрэг хурдасгагч 1ц'], t8: ['🛡', 'Цэрэг хурдасгагч 8ц', 2], tp: ['📍', 'Нүүлгэгч', 2]};
ok(function(){ SPI.D.forEach(function(d){ ['b', 'r', 't'].forEach(function(t){ RVI[t + d[0]] = [SPI.ico(t + d[0], 38), SPI.T[t] + ' хурдасгагч ' + d[1], d[2] >= 10800 ? 2 : 1]; }); }); });
function rvSnap(){ var o = {}; ok(function(){ var b = S.bal || {};
  o.res = JSON.parse(JSON.stringify(S.res || {})); o.stn = S.stn || 0; o.it = JSON.parse(JSON.stringify(S.it || {})); o.rl = JSON.parse(JSON.stringify(S.relics || {}));
  o.sh = JSON.parse(JSON.stringify(S.sh || {})); o.he = JSON.parse(JSON.stringify(S.heroes || {})); o.ls = (b.ch && b.ch.ls) || 0; o.chn = JSON.parse(JSON.stringify((b.ch && b.ch.n) || {}));
  o.hg = JSON.parse(JSON.stringify((b.hg && b.hg.inv) || {})); }); return o; }
function rvDiff(a, b){ var out = [], d = function(x, y){ return (+y || 0) - (+x || 0); };
  ok(function(){
    Object.keys(b.res).forEach(function(k){ var q = Math.floor(d(a.res[k], b.res[k])); if(q > 0 && typeof b.res[k] === 'number'){ var n = RVN[k] || ['✨', k]; out.push({k: 'r_' + k, e: n[0], n: n[1], c: CHC[n[2] || 1], q: q}); } });
    var st = d(a.stn, b.stn); if(st > 0) out.push({k: 'stn', e: '🔮', n: 'Ид шидийн чулуу', c: CHC[2], q: st});
    Object.keys(b.it).forEach(function(k){ var q = d(a.it[k], b.it[k]); if(q > 0){ var n = RVI[k] || (/^sd\d+$/.test(k) ? ['🛡', 'Хамгаалалт ' + k.slice(2) + 'ц', 2] : ['🎒', k]); out.push({k: 'i_' + k, e: n[0], n: n[1], c: CHC[n[2] || 1], q: q}); } });
    Object.keys(b.rl).forEach(function(k){ var q = d(a.rl[k], b.rl[k]); if(q > 0){ var r = (RELICS || []).find(function(x){ return x.id === k; }) || {s: 1, n: k}; out.push({k: 'rl_' + k, e: '📿', n: r.n, c: CHC[Math.min(4, Math.max(1, r.s - 1))], q: q}); } });
    Object.keys(b.he).forEach(function(k){ if(!a.he[k]){ var h = HEROES.find(function(x){ return x.id === k; }) || {n: k, s: 3}; out.push({k: 'he_' + k, e: '🦸', n: h.n + ' (шинэ баатар)', c: CHC[Math.min(4, Math.max(1, h.s - 1))], q: 1}); } });
    Object.keys(b.sh).forEach(function(k){ var q = d(a.sh[k], b.sh[k]); if(q > 0){ var h = HEROES.find(function(x){ return x.id === k; }) || {n: k}; out.push({k: 'sh_' + k, e: '🧩', n: h.n + ' хэлтэрхий', c: CHC[2], q: q}); } });
    var ls = d(a.ls, b.ls); if(ls > 0) out.push({k: 'ls', e: '🧿', n: 'Домогт хэлтэрхий', c: CHC[3], q: ls});
    Object.keys(b.chn).forEach(function(k){ var q = d(a.chn[k], b.chn[k]); if(q > 0 && CH[k]) out.push({k: 'ch_' + k, e: CH[k].e, n: CH[k].n, c: CHC[k === 'leg' ? 4 : 2], q: q}); });
    Object.keys(b.hg).forEach(function(k){ var q = d(a.hg[k], b.hg[k]); if(q > 0){ var p = k.split('_'), sl = HG.sl.find(function(x){ return x[0] === p[0]; }) || ['', k, '🎽'], r = +p[1] || 1; out.push({k: 'hg_' + k, e: sl[2], n: HG.rn[r] + ' ' + String(sl[1]).toLowerCase(), c: CHC[r] || CHC[1], q: q}); } });
  }); return out; }
function rvWrap(fn, title, icon, skip){ ok(function(){ var o = W[fn]; if(typeof o !== 'function' || o.__rv) return;
  var w = function(){ if(lsG('dxx_rvoff') === '1' || (skip && skip.apply(this, arguments))) return o.apply(this, arguments); var a = rvSnap(), r = o.apply(this, arguments), items = rvDiff(a, rvSnap());
    if(items.length) try{ rvShow(typeof title === 'function' ? title() : title, typeof icon === 'function' ? icon() : icon, items); }catch(e){} return r; };
  w.__rv = 1; W[fn] = w; }); }
function rvIco(k, e){ var h = ''; ok(function(){ h = ico(k, 64) || ''; }); return h || '<span style="font-size:46px">' + e + '</span>'; }
rvWrap('shopFree', 'Үнэгүй сав', function(){ return rvIco('shop_free', '🎁'); });
rvWrap('dqBox', 'Өдрийн даалгаврын сав', function(){ return '<img src="hf/ob/chest2.webp?v=1" alt="">'; });
rvWrap('passClaim', 'Pass шагнал', function(){ return '<span style="font-size:46px">🏅</span>'; });
rvWrap('vipClaim', 'Хааны тэтгэмж', function(){ return '<span style="font-size:46px">👑</span>'; });
rvWrap('giftClaim', 'Бэлэг', function(){ return '<span style="font-size:46px">🎁</span>'; }, function(id, q){ return !!q; });
// Үнэгүй сав: хугацаа болоогүй үед дарвал юу гарахыг харуулна
ok(function(){ var _sf = W.shopFree; W.shopFree = function(){ if(lsG('dxx_rvoff') !== '1' && S.shopT > Date.now()){ var m = Math.ceil((S.shopT - Date.now()) / 60000);
    dxAsk('<b>🎁 Үнэгүй сав</b><br>Дотор нь: 150–400 🪙 зоос<br>Нээгдэх хүртэл: ' + (m >= 60 ? Math.floor(m / 60) + ' цаг ' + (m % 60) + ' мин' : m + ' мин'), 'OK', function(){}); return; } return _sf.apply(this, arguments); }; W.shopFree.__rv = 1; });
ok(function(){ var _sh = shopHTML; shopHTML = function(){ var h = _sh.apply(this, arguments); try{ if(lsG('dxx_rvoff') !== '1') h = h.split('disabled onclick="shopFree()"').join('style="opacity:.6" onclick="shopFree()"'); }catch(e){} return h; }; });

/* ================= 22. ТОНОГЛОЛ v2 (2026-12-19) =================
   5 тоноглол: сэлэм, бамбай, дуулга, хуяг, гутал. 3 зэрэг: Энгийн, Ховор, Домогт. Од 1→5 ид шидийн чулуугаар.
   Илүүдлийг хайлуулж чулуу болгоно. Зөвхөн тулаанаас унана (аян, дэлхийн дайн, клан дайн, бааз, хайрцаг). Домогт нь ховор.
   Шинэ баатар гарахад тэр баатрын нэртэй Ховор тоноглол бүх тоглогчид бэлэг (админ). Эвентийн санал (админ, анхдагч унтраалттай).
   Хуучин 4 нүхтэй хуяг алдагдахгүй шилжинэ. Бүх тоглогчид асаалттай. Унтраах: ann/bal.hg2Off эсвэл dxx_hg2off=1. */
var G2 = { sl: [['sword', 'Сэлэм', '🗡', 'a'], ['shield', 'Бамбай', '🛡', 'h'], ['helm', 'Дуулга', '⛑', 'a'], ['armor', 'Хуяг', '🥋', 'h'], ['boots', 'Гутал', '🥾', 'h']],
  rn: ['', 'F', 'D', 'C', 'B', 'A'], col: ['', '#a9a49a', '#7fd66a', '#6db3ff', '#cf8bff', '#ffd04a'], v: [0, 0.02, 0.03, 0.06, 0.09, 0.12], stM: 0.25, hb: 0.05,
  up: [0, 10, 25, 50, 100], upM: [0, 1, 1, 2, 3, 4], melt: [0, 2, 4, 12, 25, 40], drop: 0.20, dr: [60, 28, 10, 1.8, 0.2], boss: [0, 65, 27, 6, 2], stone: [1, 3], fu: [0, 5, 3, 4, 5] };   // 2026-12-22: F D C B A 5 зэрэг; fu = дараагийн зэрэгт хэдэн ширхэг
W.balHg2 = function(){ if(lsG('dxx_hg2off') === '1') return false; return !W.balItOff() && !gaCfg.hg2Off; };   // 2026-12-20: бүх тоглогчид асаалттай (эзний зөвшөөрлөөр); унтраах ann/bal.hg2Off эсвэл dxx_hg2off=1
function g2S(){ S.bal = S.bal || {}; var o = S.bal.hg2 = S.bal.hg2 || {}; o.it = o.it || []; o.eq = o.eq || {}; o.nx = o.nx || 1; o.nh = o.nh || {}; if(!o.mig) g2Mig(o); if(!o.g5){ o.g5 = 1; o.it.forEach(function(x){ x.r = [0, 2, 3, 5][x.r] || x.r || 1; }); } return o; }   // g5: хуучин Энгийн→D, Ховор→C, Домогт→A (хүч хэвээр)
function g2Sl(s){ return G2.sl.find(function(x){ return x[0] === s; }); }
function g2New(s, r, st, h){ var o = g2S(), it = {id: o.nx++, s: s, r: r, st: st || 1}; if(h) it.h = h; o.it.push(it); return it; }
// хуучин хуягнаас шилжүүлэх: зэвсэг→сэлэм, Эрхэм→Ховор 3★, Домогт→Домогт 3★ (хүч буурахгүй)
function g2Mig(o){ o.mig = 1; var v1 = (S.bal && S.bal.hg) || null; if(!v1) return; var map = {weapon: 'sword', helm: 'helm', armor: 'armor', boots: 'boots'}, rr = [0, [1, 1], [2, 1], [2, 3], [3, 3]];
  var mk = function(s1, r1){ var s = map[s1], x = rr[r1]; if(!s || !x) return null; var it = {id: o.nx++, s: s, r: x[0], st: x[1]}; o.it.push(it); return it; };
  Object.keys(v1.inv || {}).forEach(function(k){ var p = k.split('_'), n = v1.inv[k] || 0; for(var i = 0; i < n; i++) mk(p[0], +p[1]); });
  Object.keys(v1.eq || {}).forEach(function(hid){ var e = v1.eq[hid] || {}; Object.keys(e).forEach(function(s1){ var it = mk(s1, e[s1]); if(it){ o.eq[hid] = o.eq[hid] || {}; o.eq[hid][it.s] = it.id; } }); }); }
function g2Get(id){ return g2S().it.find(function(x){ return x.id === id; }); }
function g2Who(id){ var eq = g2S().eq; for(var h in eq) for(var s in eq[h]) if(eq[h][s] === id) return h; return ''; }
function g2Val(it, hid){ if(!it) return 0; var v = (G2.v[it.r] || 0) * (1 + G2.stM * ((it.st || 1) - 1)); if(it.h && it.h === hid) v += G2.hb; return v; }
function g2Name(it){ var sl = g2Sl(it.s) || ['', '?', '?'], hn = ''; if(it.h){ var h = HEROES.find(function(x){ return x.id === it.h; }); hn = (h ? h.n : it.h) + 'ын '; } return hn + sl[1].toLowerCase(); }
function g2Stars(n){ var h = ''; for(var i = 1; i <= 5; i++) h += '<span style="color:' + (i <= n ? '#ffd23f' : '#5a4630') + '">★</span>'; return '<span style="font-size:12px;letter-spacing:-1px">' + h + '</span>'; }
function g2Ico(it, sz){ var sl = g2Sl(it.s) || ['', '', '❔']; return '<span style="display:inline-block;border:2px solid ' + G2.col[it.r] + ';border-radius:8px;padding:1px;line-height:0;vertical-align:middle">' + itIco('it_g5_' + it.s + '_' + it.r, sl[2], sz) + '</span>'; }
function g2B(hid, st){ if(!hid || !W.balHg2()) return 0; var e = g2S().eq[hid] || {}, b = 0; G2.sl.forEach(function(x){ if(x[3] === st && e[x[0]]) b += g2Val(g2Get(e[x[0]]), hid); }); return b; }
// баатрын хүч: v2 асаалттай үед хуучин хуягны оронд
ok(function(){ var _a = hxA, _h = hxH; hxA = function(id){ var v = _a.apply(this, arguments); if(!W.balHg2()) return v; return v - hgB(id, 'a') + g2B(id, 'a'); };
  hxH = function(id){ var v = _h.apply(this, arguments); if(!W.balHg2()) return v; return v - hgB(id, 'h') + g2B(id, 'h'); }; });
function g2Cost(it){ return it.st >= 5 ? 0 : G2.up[it.st] * G2.upM[it.r]; }
W.balG2Up = function(id){ if(!W.balHg2()) return; var it = g2Get(id); if(!it || it.st >= 5) return; var c = g2Cost(it); if((S.stn || 0) < c){ say('Ид шидийн чулуу хүрэхгүй (' + c + ' 🔮)'); return; }
  S.stn -= c; it.st++; try{ sfx('win'); }catch(e){} say('✨ ' + g2Name(it) + ' ' + it.st + '★ боллоо'); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} };
W.balG2Melt = function(id){ if(!W.balHg2()) return; var it = g2Get(id); if(!it || g2Who(id)) return; var back = G2.melt[it.r]; for(var i = 1; i < it.st; i++) back += Math.floor(G2.up[i] * G2.upM[it.r] / 2);
  dxAsk('<b>' + G2.rn[it.r] + ' ' + g2Name(it) + ' ' + it.st + '★</b><br>Хайлуулбал ' + back + ' 🔮 ид шидийн чулуу болно.', 'Хайлуулах', function(){ var o = g2S(), i2 = o.it.indexOf(it); if(i2 < 0 || g2Who(id)) return; o.it.splice(i2, 1); stnGain(back); try{ sfx('coin'); }catch(e){} say('🔮 +' + back); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} }); };
W.balG2Eq = function(hid, id){ if(!W.balHg2() || !S.heroes[hid]) return; var it = g2Get(id); if(!it) return; var o = g2S(), w = g2Who(id); if(w) delete o.eq[w][it.s]; o.eq[hid] = o.eq[hid] || {}; o.eq[hid][it.s] = id;
  try{ sfx('ok'); }catch(e){} try{ save(); }catch(e){} try{ closeAsk && closeAsk(); }catch(e){} var x = document.getElementById('g2pk'); if(x) x.remove(); try{ heroInfo(hid); }catch(e){} refresh(); };
W.balG2Off = function(hid, s){ var o = g2S(); if(o.eq[hid]) delete o.eq[hid][s]; try{ save(); }catch(e){} try{ heroInfo(hid); }catch(e){} refresh(); };
W.balG2Pick = function(hid, s){ var o = g2S(), cur = (o.eq[hid] || {})[s], L = o.it.filter(function(x){ return x.s === s && x.id !== cur; }).sort(function(a, b){ return g2Val(b, hid) - g2Val(a, hid); });
  var p = document.getElementById('g2pk'); if(p) p.remove(); p = document.createElement('div'); p.id = 'g2pk'; p.style.cssText = 'position:fixed;inset:0;z-index:99980;background:rgba(0,0,0,.75);display:flex;align-items:center;justify-content:center;padding:14px';
  p.onclick = function(e){ if(e.target === p) p.remove(); };
  p.innerHTML = '<div style="background:#2b1d12;border:2px solid #c9a24a;border-radius:14px;max-width:380px;width:100%;max-height:80vh;overflow:auto;padding:12px;color:#ffe9b0"><h3>' + g2Sl(s)[1] + ' сонгох</h3>'
    + (L.length ? L.map(function(it){ var w = g2Who(it.id); return '<div class="row" style="margin-top:6px"><div>' + g2Ico(it, 30) + ' <b style="color:' + G2.col[it.r] + '">' + G2.rn[it.r] + ' ' + g2Name(it) + '</b> ' + g2Stars(it.st) + '<div class="sm">+' + Math.round(g2Val(it, hid) * 100) + '%' + (w ? ' · ' + ((HEROES.find(function(x){ return x.id === w; }) || {}).n || '') + ' өмссөн' : '') + '</div></div><button class="btn" style="padding:4px 8px;font-size:12px" onclick="balG2Eq(\'' + hid + '\',' + it.id + ')">Өмсгөх</button></div>'; }).join('') : '<div class="sm">Энэ төрлийн тоноглол алга. Тулаанаас унана.</div>')
    + '<button class="btn" style="width:100%;margin-top:10px" onclick="this.closest(\'#g2pk\').remove()">Хаах</button></div>'; document.body.appendChild(p); };
function g2HeroCard(hid){ var o = g2S(), e = o.eq[hid] || {}, bs = 'padding:4px 8px;font-size:12px', h = '<div class="card"><h3>⚔ Тоноглол</h3><div class="sm">Цохилт +' + Math.round(g2B(hid, 'a') * 100) + '%, бие +' + Math.round(g2B(hid, 'h') * 100) + '%</div>';
  G2.sl.forEach(function(x){ var it = e[x[0]] ? g2Get(e[x[0]]) : null, av = o.it.some(function(y){ return y.s === x[0] && (!it || y.id !== it.id); });
    h += '<div class="row" style="margin-top:6px"><div>' + (it ? g2Ico(it, 30) + ' <b style="color:' + G2.col[it.r] + '">' + G2.rn[it.r] + ' ' + g2Name(it) + '</b> ' + g2Stars(it.st) + ' <span class="sm">+' + Math.round(g2Val(it, hid) * 100) + '%</span>' : '<span style="opacity:.4;filter:grayscale(1)">' + itIco('it_g5_' + x[0] + '_1', x[2], 30) + '</span> ' + x[1] + ': <span class="sm">хоосон</span>') + '</div><div style="white-space:nowrap">'
      + (av ? '<button class="btn" style="' + bs + '" onclick="balG2Pick(\'' + hid + '\',\'' + x[0] + '\')">' + (it ? 'Солих' : 'Өмсгөх') + '</button>' : '')
      + (it && it.st < 5 ? '<button class="btn" style="' + bs + ';margin-left:4px" onclick="balG2Up(' + it.id + ')">★ ' + g2Cost(it) + '🔮</button>' : '')
      + (it ? '<button class="btn" style="' + bs + ';margin-left:4px;background:#5b3d1e" onclick="balG2Off(\'' + hid + '\',\'' + x[0] + '\')">Тайлах</button>' : '') + '</div></div>'; });
  return h + '</div>'; }
function g2InvCard(){ var o = g2S(), bs = 'padding:4px 8px;font-size:12px', L = o.it.slice().sort(function(a, b){ return b.r - a.r || b.st - a.st; });
  var h = '<div class="card"><h3>⚔ Тоноглолын агуулах (' + L.length + ')</h3><div class="sm">Тулаанаас унана. Од ахиулахад 🔮 ид шидийн чулуу хэрэгтэй (танд ' + f(S.stn || 0) + '). Илүүдлийг хайлуулж чулуу болгоно. Баатрын «Хэрэгсэл» хэсэгт өмсгөнө.</div>' + (W.G5 ? '<button class="btn" style="width:100%;margin-top:8px" onclick="G5.forge()">Хуяг хувиргах · 5 F → 1 D</button>' : '');
  if(!L.length) return h + '<div class="sm" style="margin-top:6px">Одоогоор тоноглол алга.</div></div>';
  L.slice(0, 60).forEach(function(it){ var w = g2Who(it.id), wn = w ? ((HEROES.find(function(x){ return x.id === w; }) || {}).n || '') : '';
    h += '<div class="row" style="margin-top:6px"><div>' + g2Ico(it, 30) + ' <b style="color:' + G2.col[it.r] + '">' + G2.rn[it.r] + ' ' + g2Name(it) + '</b> ' + g2Stars(it.st) + (wn ? '<div class="sm">' + wn + ' өмссөн</div>' : '') + '</div><div style="white-space:nowrap">'
      + (it.st < 5 ? '<button class="btn" style="' + bs + '" onclick="balG2Up(' + it.id + ')">★ ' + g2Cost(it) + '🔮</button>' : '') + (w ? '' : '<button class="btn" style="' + bs + ';margin-left:4px;background:#5b3d1e" onclick="balG2Melt(' + it.id + ')">Хайлуулах</button>') + '</div></div>'; });
  return h + '</div>'; }
ok(function(){ var _sh = shopHTML; shopHTML = function(){ var h = _sh.apply(this, arguments); try{ if(!W.balHg2()) return h; var i = h.indexOf('<div class="card"><h3>Баатрын хуягны агуулах</h3>'); if(i >= 0){ var j = h.indexOf('<div class="card">', i + 10); h = h.slice(0, i) + (j > 0 ? h.slice(j) : ''); }
  var m = '<h3 style="margin:12px 4px 4px">Алт худалдан авах</h3>', k = h.indexOf(m), x = g2InvCard() + g2EvCard(); h = k >= 0 ? h.slice(0, k) + x + h.slice(k) : h + x; }catch(e){} return h; }; });
// унах: хайрцагны хуяг v2 болно
function g2Roll(t){ var x = Math.random() * 100, a = 0; for(var r = 1; r <= 5; r++){ a += t[r - 1]; if(x < a) return r; } return 1; }
function g2Item(it){ var sl = g2Sl(it.s); return {k: 'g2_' + it.id, e: itIco('it_g5_' + it.s + '_' + it.r, sl[2], 38), n: G2.rn[it.r] + ' ' + g2Name(it) + ' ' + it.st + '★', c: CHC[[0, 0, 1, 2, 3, 4][it.r]], q: 1}; }
ok(function(){ var _c = chHgI; chHgI = function(r){ if(!W.balHg2()) return _c.apply(this, arguments); var r2 = [0, 2, 3, 3, 5][r] || 1, it = g2New(G2.sl[Math.floor(Math.random() * 5)][0], r2, 1); return g2Item(it); }; });
// тулааны ялалтаас: 10% тоноглол + 1–3 🔮, бүлгийн сүүлийн тулаан (босс) баталгаатай тоноглол. Нөхөрсөг, давталтад үгүй.
ok(function(){ var _bf = btFinish; btFinish = function(win){ var e = (typeof BT !== 'undefined' && BT) ? BT.e : null, done = !!(typeof BT !== 'undefined' && BT && BT.done), cur = CPC, r = _bf.apply(this, arguments);
  try{ if(win && e && !done && W.balHg2() && !frIs(e) && !e.rep){ var got = [], boss = false;
    try{ boss = !!(cur && typeof e.back === 'string' && e.back.indexOf('cmap:') === 0 && cur.s >= CSN(cur.ci) - 1); }catch(x){}
    var sn = G2.stone[0] + Math.floor(Math.random() * (G2.stone[1] - G2.stone[0] + 1)); stnGain(sn); got.push({k: 'stn', e: '🔮', n: 'Ид шидийн чулуу', c: CHC[2], q: sn});
    if(boss || Math.random() < G2.drop){ var it = g2New(G2.sl[Math.floor(Math.random() * 5)][0], g2Roll(boss ? G2.boss : G2.dr), 1); var gi = g2Item(it); gi.lb = G2.rn[it.r] + ' ' + it.st + '★'; got.push(gi); }
    try{ save(); }catch(x){}
    var inP = false; try{ inP = !!(W.brAdd && W.brAdd(got)); }catch(x){}   // олз ялалтын дэлгэцийн «Шагнал» самбарт орно; тэр дэлгэц байхгүй үед л тусдаа цонх
      if(!inP && got.length > 1) setTimeout(function(){ try{ rvShow('Тулааны олз', '<span style="font-size:46px">⚔</span>', got); }catch(x){} }, 900); } }catch(x){} return r; }; });
// шинэ баатрын бэлэг (админ ann/bal.nh = {h, t})
function g2Nh(){ ok(function(){ if(!W.balHg2() || !gaCfg.nh || !gaCfg.nh.h) return; var o = g2S(), hid = gaCfg.nh.h, k = hid + ':' + (gaCfg.nh.t || 0); if(o.nh[k]) return; var hh = HEROES.find(function(x){ return x.id === hid; }); if(!hh) return;
  o.nh[k] = 1; var it = g2New(gaCfg.nh.s || 'sword', 3, 1, hid); try{ mailAdd('🎁 Шинэ баатар: ' + hh.n, hh.n + ' гарч ирсэн баярт зориулж «' + G2.rn[3] + ' ' + g2Name(it) + '» бэлэглэлээ. ' + hh.n + ' өмсвөл +' + Math.round(G2.hb * 100) + '% нэмэлт хүч өгнө. Агуулахад орсон.'); }catch(e){} try{ save(); }catch(e){}
  setTimeout(function(){ try{ rvShow('Шинэ баатрын бэлэг', '<span style="font-size:46px">🎁</span>', [g2Item(it)]); }catch(e){} }, 3000); }); }
// эвентийн санал (админ ann/bal.ev = {on, s, r, st, n, p, lim}) — тогтмол зүйл, санамсаргүй биш, Алтаар
function g2EvR(v){ return v.g ? Math.min(5, Math.max(1, +v.g)) : ([0, 2, 3, 5][v.r] || 3); }
function g2EvCard(){ var v = gaCfg.ev; if(!v || !v.on || !g2Sl(v.s)) return ''; var o = g2S(), key = 'ev:' + (v.t || 0), n = (o.nh[key] || 0), lim = v.lim || 1, r = g2EvR(v), st = Math.min(5, Math.max(1, v.st || 1));
  var it = {s: v.s, r: r, st: st}; return '<div class="card sp"><div class="tagx">Эвент</div><h3>' + g2Ico(it, 36) + ' ' + (v.n || (G2.rn[r] + ' ' + g2Sl(v.s)[1].toLowerCase())) + ' ' + g2Stars(st) + '</h3><div class="sm">Тогтмол зүйл, санамсаргүй биш · ' + n + '/' + lim + ' авсан</div>'
    + '<button class="btn" style="margin-top:6px" ' + (n >= lim ? 'disabled' : '') + ' onclick="balG2Ev()">' + (n >= lim ? 'Авсан' : (v.p || 100) + ' Алт') + '</button></div>'; }
W.balG2Ev = function(){ var v = gaCfg.ev; if(!W.balHg2() || !v || !v.on || !g2Sl(v.s)) return; var o = g2S(), key = 'ev:' + (v.t || 0), lim = v.lim || 1, p = Math.max(1, +v.p || 100); if((o.nh[key] || 0) >= lim) return;
  if((S.res.alt || 0) < p){ say('Алт хүрэхгүй байна'); return; }
  dxAsk('<b>' + (v.n || 'Эвентийн тоноглол') + '</b><br>Үнэ: ' + p + ' Алт', 'Авах · ' + p + ' Алт', function(){ if((S.res.alt || 0) < p || (o.nh[key] || 0) >= lim) return; S.res.alt -= p; o.nh[key] = (o.nh[key] || 0) + 1;
    var it = g2New(v.s, g2EvR(v), Math.min(5, Math.max(1, v.st || 1))); try{ save(); }catch(e){} refresh(); try{ fillM(); }catch(e){} rvShow('Эвентийн тоноглол', '<span style="font-size:46px">🎪</span>', [g2Item(it)]); }); };
// админ: шинэ баатрын бэлэг, эвентийн санал, асаах
async function g2AdmSet(d){ var fb = fbx(); if(!fb || !isA()) return; try{ await fb.F.setDoc(fb.F.doc(fb.db, 'ann', 'bal'), d, {merge: true}); for(var k in d) gaCfg[k] = d[k]; sayQ('Хадгаллаа'); try{ fillM(); }catch(e){} }catch(e){ sayQ('Алдаа: ' + ((e && e.code) || '')); } }
W.balG2Adm = function(a){ if(!isA()) return; if(a === 'on') return g2AdmSet({hg2Off: !gaCfg.hg2Off});
  if(a === 'nh'){ var hid = (document.getElementById('g2nh') || {}).value, s = (document.getElementById('g2nhs') || {}).value || 'sword'; if(!hid) return; g2AdmSet({nh: {h: hid, s: s, t: Date.now()}}); }
  if(a === 'ev'){ var g = function(i){ return (document.getElementById(i) || {}).value; }; g2AdmSet({ev: {on: true, s: g('g2es') || 'sword', g: +g('g2er') || 3, st: +g('g2est') || 1, n: g('g2en') || '', p: +g('g2ep') || 100, lim: +g('g2el') || 1, t: Date.now()}}); }
  if(a === 'evoff') g2AdmSet({ev: {on: false}}); };
ok(function(){ var _ah = adminHTML; adminHTML = function(){ var h = _ah.apply(this, arguments); try{ if(isA()){ var opt = G2.sl.map(function(x){ return '<option value="' + x[0] + '">' + x[1] + '</option>'; }).join(''), I = 'style="width:100%;margin-top:4px"';
  h = '<div class="card" style="border-color:#ffd770"><h3>⚔ Тоноглол v2</h3><div class="sm">5 тоноглол, 5 зэрэг (F D C B A), од. ' + (gaCfg.hg2Off ? 'Унтраалттай (хуучин 4 нүхтэй)' : 'Бүх тоглогчид асаалттай') + '</div><button class="btn" style="margin-top:6px" onclick="balG2Adm(\'on\')">' + (gaCfg.hg2Off ? 'Асаах' : 'Унтраах') + '</button>'
    + '<div class="sm" style="margin-top:8px"><b>Шинэ баатрын бэлэг</b> (C зэрэг, тухайн баатарт +5%)</div><select id="g2nh" ' + I + '>' + HEROES.map(function(x){ return '<option value="' + x.id + '">' + x.n + '</option>'; }).join('') + '</select><select id="g2nhs" ' + I + '>' + opt + '</select><button class="btn" style="margin-top:4px" onclick="balG2Adm(\'nh\')">Бүгдэд бэлэглэх</button>'
    + '<div class="sm" style="margin-top:8px"><b>Эвентийн санал</b> ' + (gaCfg.ev && gaCfg.ev.on ? '(идэвхтэй)' : '(унтраалттай)') + '</div><select id="g2es" ' + I + '>' + opt + '</select><select id="g2er" ' + I + '><option value="3">C</option><option value="1">F</option><option value="2">D</option><option value="4">B</option><option value="5">A</option></select>'
    + '<input id="g2est" type="number" min="1" max="5" value="1" placeholder="Од" ' + I + '><input id="g2en" placeholder="Нэр (заавал биш)" ' + I + '><input id="g2ep" type="number" value="300" placeholder="Үнэ (Алт)" ' + I + '><input id="g2el" type="number" value="1" placeholder="Хүн бүр хэдэн удаа" ' + I + '>'
    + '<button class="btn" style="margin-top:4px" onclick="balG2Adm(\'ev\')">Эвент эхлүүлэх</button> <button class="btn" style="margin-top:4px;background:#5b3d1e" onclick="balG2Adm(\'evoff\')">Зогсоох</button></div>' + h; } }catch(e){} return h; }; });
ok(function(){ var _gl = gaLoad; gaLoad = async function(){ var r = await _gl.apply(this, arguments); try{ var fb = fbx(); if(fb && !W.__BT){ var sn = await fb.F.getDoc(fb.F.doc(fb.db, 'ann', 'bal')); var d = sn.exists() ? (sn.data() || {}) : {}; gaCfg.hg2Off = !!d.hg2Off; gaCfg.nh = d.nh || null; gaCfg.ev = d.ev || null; g2Nh(); } }catch(e){} return r; }; });
setInterval(function(){ try{ g2Nh(); }catch(e){} }, 60000);
// хувиргалт: fu[r] ширхэг ижил зэрэг → 1 дараагийн зэрэг (төрлийг сонгоно). Өмссөн хуяг орохгүй, одны чулууны тал буцна.
function g2Fuse(ids, s){ if(!W.balHg2() || !g2Sl(s)) return null; var o = g2S(), L = [], back = 0; for(var i = 0; i < ids.length; i++){ var it = g2Get(ids[i]); if(!it || L.indexOf(it) >= 0 || g2Who(it.id)) return null; L.push(it); }
  if(!L.length) return null; var r = L[0].r, n = G2.fu[r]; if(!n || L.length !== n || L.some(function(x){ return x.r !== r; })) return null;
  L.forEach(function(x){ for(var j = 1; j < x.st; j++) back += Math.floor(G2.up[j] * G2.upM[x.r] / 2); }); o.it = o.it.filter(function(x){ return L.indexOf(x) < 0; });
  var ni = g2New(s, r + 1, 1); if(back) stnGain(back); return {it: ni, back: back}; }
W.__g2 = {S: g2S, Who: g2Who, Name: g2Name, Nh: g2Nh, G2: G2, cfg: gaCfg, Fuse: g2Fuse, Val: g2Val, Cost: g2Cost, New: g2New};
// шагналын дэлгэцэнд шинэ тоноглолыг харуулах
ok(function(){ var _sn = rvSnap, _df = rvDiff; rvSnap = function(){ var o = _sn(); ok(function(){ o.g2 = ((S.bal && S.bal.hg2 && S.bal.hg2.it) || []).map(function(x){ return x.id; }); }); return o; };
  rvDiff = function(a, b){ var out = _df(a, b); ok(function(){ var was = {}; (a.g2 || []).forEach(function(i){ was[i] = 1; }); (S.bal && S.bal.hg2 && S.bal.hg2.it || []).forEach(function(it){ if(!was[it.id]) out.push(g2Item(it)); }); }); return out; }; });
// /bal/?probe=1 — төлбөрийн Worker-ийг шалгах (нэхэмжлэх үүсгэхгүй шалгалт + хуучин a60 багц). Зөвхөн тест хуудсанд.
(function(){ try{ if(location.pathname.indexOf('/bal/') !== 0 || !/[?&]probe=1\b/.test(location.search)) return; }catch(e){ return; }
  setTimeout(async function(){ var out = [], all = ['sh','st','b8','r8','t8','sd','g','rl'], pk = wkPick().map(function(x){ return x.k; }), off = all.filter(function(k){ return pk.indexOf(k) < 0; })[0];
    var P = function(path, b){ return fetch(PAY.url + path, {method: 'POST', headers: {'Content-Type': 'application/json'}, body: JSON.stringify(b)}).then(function(r){ return r.json(); }).catch(function(e){ return {err: String(e)}; }); };
    out.push('limited(wk_' + off + '): ' + JSON.stringify(await P('/create', {item: 'wk_' + off, uid: 'probeUser0000000001'})));
    out.push('lv10 guest: ' + JSON.stringify(await P('/create', {item: 'lv10', uid: 'guest'})));
    var a = await P('/create', {item: 'a60', uid: 'guest'}); out.push('a60: ok=' + a.ok + ' inv=' + !!a.invoice_id + ' amt=' + a.amount + (a.e ? ' e=' + a.e : ''));
    if(a.invoice_id) out.push('a60 check: ' + JSON.stringify(await P('/check', {item: 'a60', invoice_id: a.invoice_id})));
    if(a.invoice_id) out.push('a60 as lv10: ' + JSON.stringify(await P('/check', {item: 'lv10', invoice_id: a.invoice_id})));
    var d = document.createElement('pre'); d.id = 'probe'; d.style.cssText = 'position:fixed;left:0;right:0;top:0;z-index:999999;background:#000;color:#0f0;font:12px monospace;white-space:pre-wrap;padding:8px';
    d.textContent = 'PROBE\n' + out.join('\n'); document.body.appendChild(d); }, 9000); })();
/* ================= ШИЛЖИЛТ (нэг удаа, зөөлөн) ================= */
function migrate(){ ok(function(){
  if(!S || !S.res) return;
  // шинэ системийн өмнөх хадгалалтын нөөц (нэг удаа, энэ төхөөрөмж дээр)
  if(!(S.bal && S.bal.v)){ try{ if(!localStorage.getItem('dxx_bak_prebal')) localStorage.setItem('dxx_bak_prebal', JSON.stringify({t: Date.now(), s: S})); }catch(e){} }
  S.bal = S.bal || {};
  if(!S.bal.v){
    var mx = 0; ['meat','grain','wood','milk','wool'].forEach(function(k){ mx = Math.max(mx, Math.floor(S.res[k]||0)); });
    S.bal.capF = mx;                       // хуучин нөөцийг хасахгүй
    S.bal.v = BAL.v; S.bal.at = Date.now();
    if(!LOCAL) S.testPay = false;
    try{ mailAdd('⚖ Тоглоомын тэнцвэр шинэчлэгдлээ', 'Хүч, тулаан, эдийн засгийн дүрэм шинэчлэгдлээ. Таны барилга, цэрэг, баатар, нөөц бүгд хэвээр. Хүчний тоо шинэ томьёогоор тоологдоно.'); }catch(e){}
    try{ save(); }catch(e){}
  }
  if(!S.bal.shp){ S.bal.shp = Date.now(); if(S.vip && S.vip.end > Date.now()) S.bal.vip50 = S.vip.end; try{ save(); }catch(e){} }
  if(!S.bal.ga){ S.bal.ga = Date.now();
    try{ mailAdd('💎 Алт одоо ховор', 'Алт бол тоглоомын хамгийн ховор зүйл боллоо. Тулаан, дуэль, мини тоглоом, дэлхийн дайнаас Алтны оронд зоос авна. Өдрийн сав, нэвтрэлтийн бэлгээр Алт авсаар байна. Таны одоо байгаа Алт хэвээр.'); }catch(e){}
    try{ save(); }catch(e){} }
  if(!S.bal.chg){ S.bal.chg = Date.now(); chGoals(true); try{ save(); }catch(e){} }
  arSeason();
}); }
var _mt = setInterval(function(){ if(typeof S !== 'undefined' && S && S.res){ clearInterval(_mt); migrate(); } }, 500);
setInterval(arSeason, 600000);
})();
