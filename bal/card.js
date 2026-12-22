/* bal/card.js — Тоглогчийн нэг профайл карт (2026-12-21). Бүх тоглогчид (index.html).
   Карт = lb/{uid} баримт (Топ, клан, газрын зураг аль хэдийн үүнээс уншдаг). Энэ файл:
   1 Картанд цол, цолны өнгө, VIP нэмнэ (нэр, түвшин, зураг, хүрээ, клан өмнө нь байсан).
   2 Нэр, түвшин, зураг, хүрээ, цол, VIP, клан солигдмогц картыг тэр дор нь шинэчилнэ (минутад 1-ээс олонгүй), нэвтрэх бүрт 1 удаа.
   3 Бусад тоглогчийн картыг дэлгэцэнд байгаа ID-аар нь нэг дор уншиж 5 минут утсандаа хадгална (PXC кэш, чаттай нэг).
   4 Хуучин баримтад хадгалагдсан нэр, түвшин, зураг, цолыг картаар солино: чат, кланы чат, найзын хүсэлт, кланы түүх,
     кланы туслалцаа, кланы тэмцээн, 3v3/тулаан, тосгоны доод мэдээний мөр (feed), кланд элсэх хүсэлт, дээрэм (v2).
     Карт олдохгүй бол хадгалсан нэрээ харуулна. v2: зөвшөөрөгдсөн гишүүн кланы жагсаалтад шууд гарна.
   Серверийн ачаалал: шинэ уншилт нь зөвхөн 5 минутад нэг удаа, дэлгэцэн дээрх тоглогч бүрт 1 (нэг дор ≤20).
   Унтраах: localStorage dxx_cardoff=1. */
(function(){
'use strict';
var W = window;
if(W.__card) return; W.__card = 1;
try{ if(localStorage.getItem('dxx_cardoff') === '1') return; }catch(e){}
function ok(f){ try{ return f(); }catch(e){ try{ console.warn('[card]', e); }catch(x){} } }
var TTL = 300000, TTLF = 1800000, MAXB = 20;   /* Supabase карт 5 минут, Firebase карт 30 минут */
var SBSINCE = '2026-12-22T01:00:00Z';   /* үүнээс хойш бүх тоглогчийн карт Supabase profiles руу давхар бичигддэг */
var UIDRE = /^[A-Za-z0-9]{20,40}$/;
function PX(){ return W.PXC || (W.PXC = {}); }
function me(){ return (typeof CL !== 'undefined' && CL && CL.uid) || ''; }

/* ---------- 1. карт: цол, VIP ---------- */
function myTi(){ var t = ''; ok(function(){ t = W.ttlSend ? W.ttlSend() : ''; }); return t; }
function myTc(){ var t = ''; ok(function(){ t = W.ttlCol ? W.ttlCol() : ''; }); return t; }
ok(function(){ var _ss = socSnap; socSnap = function(){ var o = _ss.apply(this, arguments);
  ok(function(){ o.ti = myTi(); o.tc = myTc(); o.vl = +S.vipLux || 0; o.vt = +((S.vip && S.vip.end) || 0); o.kz = rkLv(); }); return o; }; });

/* ---------- 2. өөрчлөгдмөгц картыг шинэчлэх ---------- */
function sig(){ var s = ''; ok(function(){ var p = S.prof || {}, now = Date.now();
  s = [p.name || '', S.pl || 1, p.sp || '', (p.img || '').length, S.pfx || '', myTi(), myTc(), (typeof wmClanId === 'function' ? wmClanId() : S.clan), (+S.vipLux || 0) > now ? 1 : 0, (+((S.vip && S.vip.end) || 0)) > now ? 1 : 0, rkLv()].join('|'); }); return s; }
var lastPush = 0, sessDone = 0;
setInterval(function(){ ok(function(){
  if(typeof CL === 'undefined' || !CL.ok || !CL.uid || CL.busy || typeof clPush !== 'function') return;
  var k = 'dxx_card_' + CL.uid, s = sig(), old = ''; try{ old = localStorage.getItem(k) || ''; }catch(e){}
  if(sessDone && s === old) return; if(Date.now() - lastPush < 60000) return;
  lastPush = Date.now(); CL.lbT = 0; CL.lbK = '';
  Promise.resolve(clPush(true)).then(function(r){ if(r){ sessDone = 1; try{ localStorage.setItem(k, s); }catch(e){} } }).catch(function(){}); }); }, 5000);

/* ---------- 3. картын кэш, нэг дор унших ---------- */
var raw = null;   /* жинхэнэ getDoc (өөрийн давхаргаас өмнөх) */
function fresh(u){ var c = PX()[u]; return c && c._t && Date.now() - c._t < (c._fb ? TTLF : TTL) && c._c; }
var inflight = {};
function cardGet(uids){
  uids = (uids || []).filter(function(u, i, a){ return u && UIDRE.test(u) && u !== me() && a.indexOf(u) === i && !fresh(u) && !inflight[u]; }).slice(0, MAXB);
  if(!uids.length || !raw || typeof FBM === 'undefined' || !FBM) return Promise.resolve(0);
  var db = FBM.db, F = FBM.F, got = 0;
  uids.forEach(function(u){ inflight[u] = 1; var o = PX()[u] || {}; o._t = Date.now(); PX()[u] = o; });   /* pxFetch давхар уншихгүй */
  function put(u, n, l, v, cl, fb){ PX()[u] = {_t: Date.now(), _c: 1, _fb: fb, n: String(n || '').slice(0, 14), l: (+l | 0) || 0, px: (typeof v.px === 'string' && v.px.length < 30) ? v.px : '',
    vl: +v.vl || 0, vt: +v.vt || 0, kz: Math.max(0, Math.min(10, +v.kz || 0)), sp: (typeof v.sp === 'string' && v.sp.length < 40) ? v.sp : '', im: (typeof v.im === 'string' && v.im.length < 9000) ? v.im : '',
    ti: typeof v.ti === 'string' ? v.ti.slice(0, 24) : undefined, tc: typeof v.tc === 'string' ? v.tc : '', cl: cl}; got++; delete inflight[u]; }
  return sbCards(uids).then(function(R){ R.forEach(function(x){ if(inflight[x.uid]) put(x.uid, x.n, x.l, x, undefined, 0); });
    return Promise.all(uids.filter(function(u){ return inflight[u]; }).map(function(u){ return raw.getDoc(F.doc(db, 'lb', u)).then(function(s){
      if(s && s.exists && s.exists()){ var d = s.data() || {}; put(u, d.n, d.l, Object.assign({kz: d.rk}, d.v || {}), d.cl, 1); }
      else { var o = PX()[u] || {}; o._t = Date.now(); o._c = 1; o._fb = 1; o.none = 1; PX()[u] = o; } }).catch(function(){}).then(function(){ delete inflight[u]; }); })); }).then(function(){ if(got) keep(); return got; }); }
/* бүх картыг Supabase-ээс НЭГ асуулгаар; олдоогүйг л Firebase-ээс */
var sbBad = 0;
function sbCards(uids){ try{ if(typeof SBX === 'undefined' || !SBX.chat || !SBX.cli || Date.now() - sbBad < 600000) return Promise.resolve([]);
  var p = Promise.resolve(SBX.cli.from('profiles').select('uid,n,l,upd,px:v->>px,sp:v->>sp,im:v->>im,vl:v->>vl,vt:v->>vt,ti:v->>ti,tc:v->>tc,kz:v->>kz').in('uid', uids).gte('upd', SBSINCE).order('upd', {ascending: false}).limit(80)).then(function(r){
    if(r.error){ sbBad = Date.now(); return []; } var h = {}; return (r.data || []).filter(function(x){ if(!x || !x.uid || !x.n || h[x.uid]) return false; h[x.uid] = 1; return true; }); }).catch(function(){ sbBad = Date.now(); return []; });
  return Promise.race([p, new Promise(function(r){ setTimeout(function(){ r([]); }, 4000); })]); }catch(e){ return Promise.resolve([]); } }
/* картыг утсанд хадгална: дахин ороход дахин уншихгүй */
var kt = 0; function keep(){ clearTimeout(kt); kt = setTimeout(function(){ ok(function(){ var P = PX(), o = {}, n = 0, k = Object.keys(P).filter(function(u){ return P[u] && P[u]._c && !P[u].none; }).sort(function(a, b){ return P[b]._t - P[a]._t; });
  for(var i = 0; i < k.length && i < 120 && n < 150000; i++){ o[k[i]] = P[k[i]]; n += 200 + String(P[k[i]].im || '').length; } localStorage.setItem('dxx_pxc', JSON.stringify(o)); }); }, 2000); }
W.cardGet = cardGet; W.cardOf = function(u){ return u === me() ? null : PX()[u]; };

/* ---------- 4. хуучин баримтыг картаар засах ---------- */
var RULES = {
  chat: {id: 'uid', f: {n: 'n', lv: 'l', sp: 'sp', im: 'im', ti: 'ti', tc: 'tc'}},
  clanchat: {id: 'uid', f: {n: 'n', lv: 'l', sp: 'sp', im: 'im', ti: 'ti', tc: 'tc'}},
  freq: {id: 'from', f: {fn: 'n', fl: 'l'}},
  clanlog: {id: 'u', f: {n: 'n'}},
  rshelp: {id: '@id', f: {n: 'n'}},
  ctm: {id: '@id_', f: {n: 'n'}},
  duel: {id: 'u|k', f: {kn: 'n'}},
  feed: {id: 'u', f: {n: 'n'}},
  clanreq: {id: 'u', f: {n: 'n', l: 'l'}},
  raid: {id: '@id', f: {vn: 'n'}, sub: {k: 'log', id: 'au', f: {an: 'n'}}}
};
function uidOf(rule, id, d){ if(!d) return ''; if(rule.id === '@id') return id; if(rule.id === '@id_'){ var i = String(id || '').indexOf('_'); return i >= 0 ? String(id).slice(i + 1) : ''; }
  var ks = rule.id.split('|'); for(var j = 0; j < ks.length; j++){ if(typeof d[ks[j]] === 'string' && d[ks[j]]) return d[ks[j]]; } return ''; }
function myCard(){ var c = {}; ok(function(){ var p = S.prof || {}; c = {n: String(p.name || 'Хаан').slice(0, 14), l: S.pl || 1, sp: (typeof chSp === 'function' ? chSp() : p.sp || ''), ti: myTi(), tc: myTc()}; }); return c; }
function patch(root, id, d, need){ var r = RULES[root]; if(!r || !d || typeof d !== 'object') return d; var u = uidOf(r, id, d); if(!u) return d;
  var c = u === me() ? myCard() : PX()[u]; if(!c || !c._c && u !== me()){ if(need) need.push(u); return d; } if(c.none || !c.n) return d;
  var o = Object.assign({}, d); Object.keys(r.f).forEach(function(k){ var v = c[r.f[k]]; if(v === undefined || v === null) return; if((k === 'sp' || k === 'im') && !v && !c.sp && !c.im) return; o[k] = v; });
  if(r.f.im && c.sp && !c.im) o.im = ''; return o; }
function patchSub(r, o, need){ if(!r.sub || !o || !Array.isArray(o[r.sub.k])) return o; var sb = r.sub; o = Object.assign({}, o);
  o[sb.k] = o[sb.k].map(function(e){ var u = e && e[sb.id]; if(!u || typeof u !== 'string') return e; var c = u === me() ? myCard() : PX()[u]; if(!c || (!c._c && u !== me())){ if(need) need.push(u); return e; } if(c.none || !c.n) return e;
    var x = Object.assign({}, e); Object.keys(sb.f).forEach(function(k){ var v = c[sb.f[k]]; if(v !== undefined && v !== null) x[k] = v; }); return x; }); return o; }
var patch0 = patch; patch = function(root, id, d, need){ var o = patch0(root, id, d, need); var r = RULES[root]; return r && r.sub ? patchSub(r, o, need) : o; };
W.cardPatch = patch;
function rootOf(x){ try{ if(!x) return ''; var p = ''; if(typeof x.path === 'string') p = x.path; else if(x._query && x._query.path && x._query.path.canonicalString) p = x._query.path.canonicalString();
  else if(x._query && x._query.collectionGroup) p = x._query.collectionGroup; return String(p || '').split('/')[0]; }catch(e){ return ''; } }
function wrapDoc(d, root, need){ if(!d) return d; var cache;
  return {id: d.id, ref: d.ref, metadata: d.metadata, exists: function(){ return d.exists ? d.exists() : true; },
    data: function(){ if(cache === undefined){ var x = d.data.apply(d, arguments); cache = x === undefined ? x : patch(root, d.id, x, need); } return cache; },
    get: function(f){ var x = this.data(); return x ? x[f] : undefined; }}; }
function wrapQS(s, root, need){ if(!s || !s.docs) return s; var docs = s.docs.map(function(d){ return wrapDoc(d, root, need); });
  return {docs: docs, size: s.size, empty: s.empty, metadata: s.metadata, query: s.query, forEach: function(fn, t){ docs.forEach(fn, t); },
    docChanges: function(o){ var ch = []; try{ ch = s.docChanges(o) || []; }catch(e){} return ch.map(function(c){ return {type: c.type, oldIndex: c.oldIndex, newIndex: c.newIndex, doc: wrapDoc(c.doc, root, need)}; }); }}; }
function preUids(s, root){ var r = RULES[root], out = []; if(!r || !s) return out; ok(function(){ (s.docs || [s]).forEach(function(d){ var x = d.data && d.data(); var u = uidOf(r, d.id, x); if(u && u !== me() && !fresh(u)) out.push(u);
    if(r.sub && x && Array.isArray(x[r.sub.k])) x[r.sub.k].forEach(function(e){ var v = e && e[r.sub.id]; if(v && v !== me() && !fresh(v)) out.push(v); }); }); }); return out; }
function hook(){ if(typeof FBM === 'undefined' || !FBM || !FBM.F || FBM.F.__card) return false; var F = FBM.F;
  raw = {getDoc: F.getDoc, getDocs: F.getDocs, onSnapshot: F.onSnapshot};
  F.getDocs = function(q){ var root = rootOf(q); var p = raw.getDocs.apply(this, arguments); if(!RULES[root]) return p;
    return p.then(function(s){ var u = preUids(s, root); var w = u.length ? Promise.race([cardGet(u), new Promise(function(r){ setTimeout(r, 1500); })]) : Promise.resolve();
      return w.then(function(){ return wrapQS(s, root, null); }); }); };
  F.getDoc = function(ref){ var root = rootOf(ref); var p = raw.getDoc.apply(this, arguments); if(!RULES[root]) return p;
    return p.then(function(s){ var u = preUids(s, root); var w = u.length ? Promise.race([cardGet(u), new Promise(function(r){ setTimeout(r, 1500); })]) : Promise.resolve();
      return w.then(function(){ return wrapDoc(s, root, null); }); }); };
  F.onSnapshot = function(q){ var root = rootOf(q), a = [].slice.call(arguments); if(!RULES[root]) return raw.onSnapshot.apply(this, a);
    for(var i = 1; i < a.length; i++){ if(typeof a[i] === 'function'){ (function(cb, idx){ a[idx] = function(s){ var need = []; var w = wrapQS(s, root, need); if(!s.docs) w = wrapDoc(s, root, need);
      var r = cb.call(this, w); try{ var u = preUids(s, root); if(u.length) cardGet(u).then(function(n){ if(n) ok(function(){ if(CHT && CHT.on) chSoon(); }); }); }catch(e){} return r; }; })(a[i], i); break; } }
    return raw.onSnapshot.apply(this, a); };
  F.__card = 1; return true; }
var ht = setInterval(function(){ ok(function(){ if(hook()) clearInterval(ht); }); }, 700);

/* ---------- чат: цол, нэр картаас (Supabase чат ч энд дамжина) ---------- */
ok(function(){ var _cd = chatDraw; chatDraw = function(){
  ok(function(){ if(!CHT || !CHT.msgs) return; var need = [];
    CHT.msgs.forEach(function(m){ if(!m || !m.uid) return; var c = m.uid === me() ? myCard() : PX()[m.uid];
      if(m.uid === me()){ m.ti = c.ti; m.tc = c.tc; return; }
      if(c && c._c && !c.none && c.n){ if(c.ti !== undefined){ m.ti = c.ti; m.tc = c.tc; } } else if(!fresh(m.uid)) need.push(m.uid); });
    if(need.length) cardGet(need).then(function(n){ if(n) ok(function(){ chSoon(); }); }); });
  return _cd.apply(this, arguments); }; });

/* ---------- урт зурвас: нэг зурвас = нэг бөмбөлөг ----------
   Серверийн дүрэм нэг бичлэгийг 120 тэмдэгтээр хязгаарладаг тул урт зурвасыг хэсэгчлэн илгээдэг (өмнө нь 3 хэсэг, 360 тэмдэгт).
   Одоо 5 хэсэг (600 тэмдэгт) хүртэл илгээж, нэг хүний 10 секундийн дотор дараалан ирсэн хэсгүүдийг нэг бөмбөлөгт нийлүүлж харуулна. */
var CHMAX = 600, CHPART = 5;
ok(function(){ chSplit = function(t){ var s = String(t || '').replace(/[<>&"]/g, '').replace(/\s+/g, ' ').trim().slice(0, CHMAX), out = [];
  while(s && out.length < CHPART){ if(s.length <= 120){ out.push(s); break; } var k = s.lastIndexOf(' ', 120); if(k < 60) k = 120; out.push(s.slice(0, k).trim()); s = s.slice(k).trim(); }
  return out.map(function(x){ try{ return chClean(x); }catch(e){ return x; } }).filter(Boolean); }; });
setInterval(function(){ ok(function(){ var i = document.getElementById('chin'); if(i && i.maxLength !== CHMAX) i.maxLength = CHMAX; }); }, 1500);
function tms(t){ try{ if(!t) return Date.now(); if(typeof t.toMillis === 'function') return t.toMillis(); if(typeof t.seconds === 'number') return t.seconds*1000; if(typeof t === 'number') return t; var d = Date.parse(t); return isNaN(d) ? 0 : d; }catch(e){ return 0; } }
function mergeParts(L){ var out = [];
  L.forEach(function(m){ var p = out[out.length - 1];
    if(p && m && p.uid && m.uid === p.uid && !p._sys && typeof p.m === 'string' && typeof m.m === 'string' && p._len >= 60 && p._len % 1 === 0 && (p._n || 1) < CHPART
      && Math.abs(tms(m.t) - p._t1) <= 10000 && String(p.m).length < CHMAX){ p.m = p.m + ' ' + m.m; p._n = (p._n || 1) + 1; p._len = m.m.length; p._t1 = tms(m.t); p._ids = (p._ids || [p.id]).concat([m.id]); return; }
    var c = Object.assign({}, m); if(typeof c.m === 'string'){ c._len = c.m.length; } c._t1 = tms(c.t); out.push(c); });
  return out; }
W.chMerge = mergeParts;
ok(function(){ var _cd2 = chatDraw; chatDraw = function(){
  ok(function(){ if(!CHT || !CHT.msgs || CHT.tab === 'ay') return; var R = CHT.rxm; CHT.msgs = mergeParts(CHT.msgs); if(R) CHT.rxm = R; /* emoji-г арилгахгүй */ });
  return _cd2.apply(this, arguments); }; });

/* ---------- кланы гишүүд: зөвшөөрөгдсөн хүсэлт шууд гишүүнээр харагдана ----------
   Гишүүнчлэл нь тоглогч бүрийн картын «клан»-аар тодорхойлогддог тул шинэ гишүүн өөрөө тоглоомоо нээтэл жагсаалтад гардаггүй байсан.
   Одоо удирдагч зөвшөөрмөгц (st=1) тэр хүн гишүүдийн жагсаалт, тоонд шууд орно. Хүсэлтээ 1 минут тутам шалгана (өмнө 4 мин). */
var ACC = {}, ACCT = {};
function accFetch(k){ if(ACCT[k] && Date.now() - ACCT[k] < 45000) return Promise.resolve(ACC[k] || []); ACCT[k] = Date.now();
  if(typeof FBM === 'undefined' || !FBM || !FBM.F) return Promise.resolve([]); var F = FBM.F, db = FBM.db;
  return F.getDocs(F.query(F.collection(db, 'clanreq', 'c' + k, 'r'), F.where('st', '==', 1), F.limit(30))).then(function(s){ ACC[k] = s.docs.map(function(d){ return Object.assign({id: d.id}, d.data()); }); return ACC[k]; }).catch(function(){ return ACC[k] || []; }); }
ok(function(){ if(typeof ckMem !== 'function') return; var _cm = ckMem; ckMem = async function(k, force){ var L = await _cm.apply(this, arguments);
  try{ if(force) ACCT[k] = 0; var A = await accFetch(k), have = {}; (L || []).forEach(function(x){ have[x.id] = 1; });
    A.forEach(function(r){ var u = r.u || r.id; if(!u || have[u]) return; var c = PX()[u] || {}; L.push({id: u, n: c.n || r.n, l: c.l || r.l || 1, p: r.p || 0, cl: k, t: r.t || 0, v: {sp: c.sp || '', px: c.px || '', vl: c.vl || 0}, _pend: 1}); have[u] = 1; });
    if(typeof CKD !== 'undefined' && CKD.mem) CKD.mem[k] = L; }catch(e){}
  return L; }; });
setInterval(function(){ ok(function(){ if(!document.hidden && S && S.ckRq && typeof ckReqPoll === 'function') ckReqPoll(); }); }, 60000);

/* ---------- найзын хүсэлт (одоо байгаа жагсаалт) ---------- */
ok(function(){ var _sh = socHTML; socHTML = function(){
  ok(function(){ var L = (CL && CL.rin) || [], need = []; L.forEach(function(x, i){ var u = x && (x.from || x.id); if(!u) return; var c = PX()[u];
      if(c && c._c && !c.none && c.n){ x.fn = c.n; if(c.l) x.fl = c.l; } else if(!fresh(u)) need.push(u); });
    if(need.length) cardGet(need).then(function(n){ if(n) ok(function(){ if(cur === 'soc') fillM(); }); }); });
  return _sh.apply(this, arguments); }; });
})();
