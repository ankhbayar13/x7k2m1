/* bal/adm.js — Админ «Бүх тоглогч» бүтэн дэлгэц (2026-12-22).
   Жагсаалт = нийтийн карт (lb) + хадгалалт (saves, сүүлийн 3 хоног; «Дутууг шалгах» дарвал бүгд) + Supabase profiles.
   Карт нь бичигдэж чадаагүй ч хадгалалттай тоглогч одоо энд харагдана («карт алга» тэмдэгтэй).
   Нэмэлт мөрүүд CL.admX-д тусдаа: устгах, кланд хуваарилах хэрэгслүүд зөвхөн lb-ийн жагсаалтыг (CL.act) хэвээр ашиглана. */
(function(){
  if(typeof actHTML!=='function' || typeof adminHTML!=='function') return;
  var H = null, R = null, Q = '', SO = 't', FI = 'all', SC = {busy: 0, msg: '', n: 0, done: 0, err: ''}, TOOLS = 0;
  var e2 = function(s){ return String(s == null ? '' : s).replace(/[&<>"']/g, function(c){ return {'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]; }); };
  var nf = function(n){ return Math.round(+n || 0).toLocaleString('en-US'); };
  var kf = function(n){ n = +n || 0; return n >= 1e9 ? (n/1e9).toFixed(1) + 'B' : n >= 1e6 ? (n/1e6).toFixed(1) + 'M' : n >= 1e4 ? (n/1e3).toFixed(n >= 1e5 ? 0 : 1) + 'K' : nf(n); };
  var tm = function(t){ if(!t) return '—'; var d = new Date(t + 8*36e5), z = function(x){ return String(x).padStart(2, '0'); }; return z(d.getUTCMonth()+1) + '/' + z(d.getUTCDate()) + ' ' + z(d.getUTCHours()) + ':' + z(d.getUTCMinutes()); };
  var ago = function(t){ if(!t) return ''; var m = Math.floor(Math.max(0, wmNow() - t)/60000); return m < 1 ? 'сая' : m < 60 ? m + ' мин' : m < 1440 ? Math.floor(m/60) + ' цаг' : Math.floor(m/1440) + ' өдөр'; };
  var min = function(x){ return (wmNow() - (+x.t || 0))/60000; };
  var pid = function(x){ return x.pid || pidOf(x.id); };

  /* ---------- Алтны эх үүсвэр (тоглогчийн хадгалалт доторх S.alog, S.paidInv, S.paid-аас) ---------- */
  function cls(k){ return /QPay|Багц|payCheck|grantPack/.test(k) ? 'pay' : /Админы бэлэг|giftClaim|giftAuto/.test(k) ? 'adm' : 'game'; }
  function money(o){ var L = o && o.alog, m = {inv: ((o && o.paidInv) || []).length, items: Object.keys((o && o.paid) || {}), alt: o && o.res ? Math.floor(+o.res.alt || 0) : 0, log: !!L, b: 0, t0: 0, pay: 0, adm: 0, game: 0, out: 0, i: [], o: [], L: []};
    if(!L) return m; m.b = +L.b || 0; m.t0 = +L.t0 || 0; m.i = Object.keys(L.i || {}).map(function(k){ return [k, +L.i[k] || 0]; }).sort(function(a, b){ return b[1] - a[1]; }); m.o = Object.keys(L.o || {}).map(function(k){ return [k, +L.o[k] || 0]; }).sort(function(a, b){ return b[1] - a[1]; });
    m.i.forEach(function(r){ m[cls(r[0])] += r[1]; }); m.o.forEach(function(r){ m.out += r[1]; }); m.L = (L.L || []).slice(-60).reverse(); m.e = Math.round(m.b + m.pay + m.adm + m.game - m.out); m.bad = Math.abs(m.alt - m.e) > 1; return m; }
  function mon(x){ return (CL.admM || {})[x.id] || null; }
  function paid(x){ var m = mon(x); return !!(m && (m.inv || m.pay)); }
  async function save1(u){ var d = await FBM.F.getDoc(FBM.F.doc(FBM.db, 'saves', u)); if(!d.exists()) return null; var v = d.data() || {}, k = acUnpack(v.d); return k && k.o ? {o: k.o, t: +v.t || 0} : null; }
  var LB = {lvUp: '⬆ Түвшин ахих', claimChap: '📖 Бүлгийн шагнал', admTick: '🛠 Админы нөөц', campWin: '🗺 Түүхэн аян', btFinish: '⚔ Тулаан', rtsResult: '⚔ Дэлхийн дайн', wmProcess: '🌍 Дэлхийн зураг', wmSend: '🌍 Нэмэлт дайралт', mntGrant: '💳 QPay төлбөр'};
  function lab(k){ if(k === '🎁 Багц') return '💳 QPay төлбөр'; if(!/^[\w$‹?]+$/.test(k)) return k; var a = k.split('‹'); for(var i = 0; i < a.length; i++) if(LB[a[i]]) return LB[a[i]]; return k === '?' ? 'Тодорхойгүй' : 'Бусад (' + a.filter(function(x, j){ return a.indexOf(x) === j; }).join(', ') + ')'; }
  async function gold(u){ var x = all().find(function(a){ return a.id === u; }); if(!x || !R) return; var P = R.querySelector('.g'); if(P) P.remove(); P = document.createElement('div'); P.className = 'g'; R.querySelector('.w').appendChild(P);
    var head = '<div class="h"><button class="bk" data-k="gx">‹</button><b>💎 ' + e2(x.n || 'Нэргүй') + ' <i>#' + pid(x) + '</i></b></div>'; P.innerHTML = head + '<div class="e">Ачаалж байна…</div>';
    var s = null, err = ''; try{ s = await save1(u); if(!s) err = 'Серверт хадгалалт алга эсвэл уншигдсангүй'; }catch(e){ err = 'Алдаа: ' + ((e && (e.code || e.message)) || ''); }
    if(!P.isConnected) return; if(err){ P.innerHTML = head + '<div class="e">' + e2(err) + '</div>'; return; }
    var m = money(s.o); (CL.admM = CL.admM || {})[u] = m; var W = function(c, a, b, n){ return '<div class="gc"><small>' + a + '</small><b style="color:' + c + '">' + b + '</b>' + (n ? '<small>' + n + '</small>' : '') + '</div>'; };
    var pc = function(v){ var t = m.pay + m.adm + m.game + m.b; return t > 0 ? Math.round(v/t*100) + '%' : ''; };
    var rw = function(a, c, sg){ return a.length ? a.map(function(r){ return '<div class="gr"><span>' + e2(lab(r[0])) + '</span><b style="color:' + c + '">' + sg + nf(r[1]) + '</b></div>'; }).join('') : '<div class="gr"><span>Алга</span></div>'; };
    var h = head + '<div class="gl"><div class="gb">Одоо байгаа: <b>' + nf(m.alt) + ' Алт</b>' + (m.log ? (m.bad ? '<br><span class="x">⚠ Бүртгэлээр ' + nf(m.e) + ' байх ёстой, зөрүү ' + nf(m.alt - m.e) + '</span>' : '<br><span style="color:#6fd86a">✔ Бүртгэлтэйгээ таарч байна</span>') : '') + '<br><span class="c">Сүүлд хадгалсан: ' + tm(s.t) + '</span></div>';
    if(m.log) h += '<h4>Хаанаас ирсэн</h4><div class="g4">' + W('#8fd0ff', '💳 Мөнгөөр авсан', nf(m.pay), pc(m.pay)) + W('#6fd86a', '🎮 Тоглоомоос', nf(m.game), pc(m.game)) + W('#ffd770', '🎁 Админы бэлэг', nf(m.adm), pc(m.adm)) + W('#c9b88f', '❔ Бүртгэлээс өмнөх', nf(m.b), tm(m.t0)) + '</div>';
    else h += '<div class="gb x">Алтны бүртгэл алга. Тоглогч шинэ хувилбараар ороогүй байна.</div>';
    var nm = function(k){ try{ var n = payName(k); return n; }catch(e){ return k; } };
    h += '<h4>Худалдан авалт</h4><div class="gr"><span>QPay-ээр төлсөн удаа</span><b>' + m.inv + '</b></div>' + m.items.map(function(k){ return '<div class="gr"><span>' + e2(nm(k)) + '</span></div>'; }).join('');
    if(m.log){ h += '<h4>Орлого, дэлгэрэнгүй</h4>' + rw(m.i, '#6fd86a', '+') + '<h4>Зарлага: ' + nf(m.out) + '</h4>' + rw(m.o, '#ff9a7a', '−');
      h += '<h4>Сүүлийн гүйлгээ</h4>' + (m.L.length ? m.L.map(function(r){ return '<div class="gr"><span><i>' + tm(r[0]) + '</i> ' + e2(lab(String(r[2]))) + '</span><b style="color:' + (r[1] > 0 ? '#6fd86a' : '#ff9a7a') + '">' + (r[1] > 0 ? '+' : '−') + nf(Math.abs(r[1])) + '</b></div>'; }).join('') : '<div class="gr"><span>Алга</span></div>'); }
    P.innerHTML = h + '</div>'; }
  async function hero(u){ var x = all().find(function(a){ return a.id === u; }); if(!x) return; if(!x.hg) try{ var s = await save1(u), H1 = s && s.o.hlog; if(H1){ var SS = {}, un = 0; HEROES.forEach(function(h){ if((s.o.heroes || {})[h.id] && h.s >= 3){ SS[h.id] = H1[h.id] || [0, '?']; } }); Object.keys(H1).forEach(function(k){ if(/бүртгэлгүй/.test(H1[k][1])) un++; }); x.hg = {u: un, s: SS}; } }catch(e){} admHero(u); }

  /* ---------- өгөгдөл ---------- */
  function all(){ var L = CL.act || [], X = CL.admX || {}, has = {}; L.forEach(function(x){ has[x.id] = 1; }); return L.concat(Object.keys(X).filter(function(k){ return !has[k]; }).map(function(k){ return X[k]; })); }
  function put(id, o){ var x = (CL.act || []).find(function(a){ return a.id === id; }); if(x){ if((o.t || 0) > (x.t || 0)) x.t = o.t; return; }
    var X = CL.admX = CL.admX || {}, p = X[id]; if(!p){ X[id] = Object.assign({id: id, miss: 1}, o); return; }
    Object.keys(o).forEach(function(k){ if(k === 't'){ p.t = Math.max(p.t || 0, o.t || 0); return; } if(o[k] != null && (p[k] == null || o.sv)) p[k] = o[k]; }); }
  function fromSave(d){ var v = d.data() || {}, id = d.id, t = +v.t || 0;
    var o = null; try{ var u = acUnpack(v.d); o = u && u.o; }catch(e){} o = o || {};
    (CL.admM = CL.admM || {})[id] = money(o);
    if((CL.act || []).some(function(a){ return a.id === id; })){ put(id, {t: t}); return; }
    put(id, {sv: 1, t: t, n: (o.prof && o.prof.name) || 'Хаан', l: +o.pl || 1, r: (o.reg || o.regBonus || (o.rg && o.rg.ok)) ? 1 : 0, cl: o.clan, alt: o.res ? +o.res.alt || 0 : null, hc: Object.keys(o.heroes || {}).length}); }
  /* full=0: сүүлийн 3 хоног; full=1: бүгд, 25-аар */
  async function scan(full){ if(SC.busy || !isAdm() || !CL.ok || !CL.act) return; SC.busy = 1; SC.err = ''; SC.n = 0; draw();
    var F = FBM.F, db = FBM.db, last = null, since = wmNow() - 3*864e5;
    try{ for(var i = 0; i < 400; i++){ var a = [F.collection(db, 'saves')]; if(full) a.push(F.orderBy(F.documentId())); else a.push(F.where('t', '>', since), F.orderBy('t', 'desc')); a.push(F.limit(25)); if(last) a.push(F.startAfter(last));
        var s = await F.getDocs(F.query.apply(F, a)); s.docs.forEach(fromSave); SC.n += s.docs.length; if(!R) break; stat(); if(s.docs.length < 25) break; last = s.docs[s.docs.length - 1]; }
      if(full && s && s.docs.length < 25) SC.done = 1; }
    catch(e){ SC.err = (e && (e.code || e.message)) || 'алдаа'; }
    try{ var c = typeof sbLoad === 'function' ? await sbLoad() : null; if(c) for(var j = 0; j < 20; j++){ var r = await c.from('profiles').select('uid,n,l,p,pid,r,t,upd').order('uid').range(j*1000, j*1000 + 999); if(r.error) break;
        (r.data || []).forEach(function(p){ if(p.uid) put(p.uid, {t: Math.max(+p.t || 0, Date.parse(p.upd) || 0), n: p.n, l: p.l, p: p.p, pid: p.pid, r: p.r}); }); if((r.data || []).length < 1000) break; } }catch(e){}
    SC.busy = 0; draw(); }
  async function load(){ if(ACT.busy) return; CL.admX = {}; SC.done = 0; var p = actFetch('btn'); draw(); await p; draw(); if(!CL.actErr) scan(0); }

  /* ---------- дэлгэц ---------- */
  var CSS = ':host{all:initial}*{box-sizing:border-box;-webkit-tap-highlight-color:transparent}'
    + '.w{position:absolute;inset:0;display:flex;flex-direction:column;background:#17110b;color:#eadfc6;font:12px/1.3 -apple-system,system-ui,sans-serif}'
    + '.h{flex:none;display:flex;align-items:center;gap:8px;padding:calc(env(safe-area-inset-top,0px) + 6px) 10px 6px;background:#241a10;border-bottom:1px solid #6b4f24}'
    + '.h b{flex:1;font-size:15px;color:#ffd770}button{font:600 12px/1 -apple-system,system-ui,sans-serif;color:#f3e4bd;background:#3a2a18;border:1px solid #6b4f24;border-radius:7px;padding:0 9px;height:30px;cursor:pointer}button:disabled{opacity:.5}'
    + 'button.on{background:#d9a83a;color:#251704;border-color:#ffe08a}button.red{background:#6d2018;border-color:#a8463a}.bk{width:34px;font-size:18px;padding:0}'
    + '.st{flex:none;display:grid;grid-template-columns:repeat(4,1fr);gap:4px;padding:6px 8px 4px}.st div{background:#221910;border-radius:6px;padding:4px 6px;white-space:nowrap;overflow:hidden}.st small{display:block;font-size:10px;color:#a8977a}.st b{font-size:14px;color:#fff3d0}'
    + '.f{flex:none;display:flex;gap:5px;padding:3px 8px;overflow-x:auto;scrollbar-width:none}.f button{flex:none;height:27px}.f span{align-self:center;color:#a8977a;font-size:11px}'
    + 'input{flex:1;min-width:0;height:32px;font-size:16px;color:#fff3d0;background:#0f0b07;border:1px solid #6b4f24;border-radius:7px;padding:0 9px;outline:none}'
    + '.m{flex:none;padding:2px 10px;font-size:11px;color:#c9b88f;display:flex;align-items:center;gap:8px;min-height:22px}.m span{flex:1}.m button{height:24px;font-size:11px}'
    + '.l{flex:1;min-height:0;overflow:auto;-webkit-overflow-scrolling:touch;padding-bottom:calc(env(safe-area-inset-bottom,0px) + 16px)}'
    + '.r{display:flex;align-items:center;gap:6px;padding:5px 8px;border-bottom:1px solid #2e2216;content-visibility:auto;contain-intrinsic-size:auto 52px;cursor:pointer}.r:active{background:#2a1e12}'
    + '.d{flex:none;width:8px;height:8px;border-radius:50%}.i{flex:1;min-width:0}.i p{margin:0;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}.i .a{font-size:12.5px;font-weight:700;color:#fff3d0}.i .a i{font:400 11px sans-serif;color:#d9a83a;margin-left:5px}.i .b{font-size:11px;color:#c9b88f}.i .c{font-size:10.5px;color:#8f8066}'
    + '.x{color:#ff9a7a}.a1{color:#8fd0ff}.ac{flex:none;display:flex;gap:3px}.ac button{width:29px;height:29px;padding:0;font-size:14px}.e{padding:24px;text-align:center;color:#a8977a}'
    + '.g{position:absolute;inset:0;z-index:3;background:#17110b;display:flex;flex-direction:column}.g .h i{font:400 12px sans-serif;color:#d9a83a}.gl{flex:1;min-height:0;overflow:auto;-webkit-overflow-scrolling:touch;padding:8px 10px calc(env(safe-area-inset-bottom,0px) + 24px)}.gb{background:#221910;border-radius:8px;padding:8px 10px;line-height:1.5}.gb b{font-size:15px;color:#ffd770}.gb .c{font-size:11px;color:#8f8066}.g h4{margin:12px 0 4px;font-size:12.5px;color:#ffd770}.g4{display:grid;grid-template-columns:1fr 1fr;gap:5px}.gc{background:#221910;border-radius:8px;padding:6px 9px}.gc small{display:block;font-size:10.5px;color:#a8977a}.gc b{font-size:16px}.gr{display:flex;justify-content:space-between;gap:10px;padding:4px 2px;border-bottom:1px solid #2a1f14;font-size:12px}.gr span{min-width:0;overflow-wrap:anywhere}.gr b{flex:none}.gr i{font-style:normal;font-size:10.5px;color:#8f8066;margin-right:4px}'
    + '.t{padding:8px 10px;font-size:12px}.t .card{border:1px solid #6b4f24!important;border-radius:8px;padding:8px;margin:0 0 8px!important}.t h3{font-size:13px;color:#ffd770;margin:0 0 4px}.t .row{display:flex;justify-content:space-between;gap:8px;padding:2px 0}.t .sm{font-size:11.5px;color:#c9b88f}';
  function open(){ if(!isAdm()) return; close(); H = document.createElement('div'); H.id = 'admfs'; H.style.cssText = 'position:fixed;inset:0;z-index:9000;background:#17110b;pointer-events:auto'; document.body.appendChild(H);
    R = H.attachShadow({mode: 'open'}); R.innerHTML = '<style>' + CSS + '</style><div class="w"><div class="h"><button class="bk" data-k="x">‹</button><b>Бүх тоглогч</b><button data-k="tools">Хэрэгсэл</button><button data-k="re">↻ Шинэчлэх</button></div><div class="st"></div>'
      + '<div class="f" style="padding-top:4px"><input placeholder="Нэр, ID эсвэл клан хайх"></div><div class="f fi"></div><div class="f so"></div><div class="m"></div><div class="l"></div></div>';
    ['pointerdown','touchstart','touchmove','wheel'].forEach(function(t){ H.addEventListener(t, function(e){ e.stopPropagation(); }, {passive: true}); });
    var q = R.querySelector('input'); q.value = Q; q.addEventListener('input', function(){ Q = q.value.trim(); list(); });
    R.addEventListener('click', click); TOOLS = 0; sig = ''; if(!CL.act) load(); else { draw(); if(!CL.admX) scan(0); } }
  function close(){ if(H) H.remove(); H = R = null; }
  function click(ev){ var b = ev.target.closest('[data-k]'); if(!b) return; var k = b.dataset.k, u = b.dataset.u;
    if(k === 'x') close(); else if(k === 're') load(); else if(k === 'tools'){ TOOLS = !TOOLS; draw(); } else if(k === 'full') scan(1);
    else if(k === 'fi'){ FI = b.dataset.v; draw(); if(FI === 'pay' && !SC.done) scan(1); } else if(k === 'so'){ SO = b.dataset.v; draw(); }
    else if(k === 'row'){ if(u) detail(u); }
    else if(k === 'alt') gold(u); else if(k === 'gx'){ var g = R.querySelector('.g'); if(g) g.remove(); list(); } else if(k === 'hero') hero(u); else if(k === 'gift'){ close(); admTo(+u || u); }
    else if(k === 'del') del(u); }
  /* дэлгэрэнгүй: жагсаалтад картгүй тоглогч ч нээгдэнэ */
  async function detail(u){ var x = all().find(function(a){ return a.id === u; }), add = x && x.miss && CL.act; if(add) CL.act.push(x); try{ var p = window.admPl(u); }finally{ if(add) CL.act.splice(CL.act.indexOf(x), 1); } try{ await p; }catch(e){} }
  function del(u){ var x = all().find(function(a){ return a.id === u; }); if(!x || !isAdm()) return;
    dxAsk('<b>#' + pid(x) + ' ' + e2(x.n) + '</b><br>Нийтийн картыг устгах уу?<br><span style="font-size:12px">Тоглоомын хадгалалт нь үлдэнэ. Дахин орвол карт нь буцаж үүснэ.</span>', 'Устгах', async function(){
      try{ await FBM.F.deleteDoc(FBM.F.doc(FBM.db, 'lb', u)); CL.act = (CL.act || []).filter(function(a){ return a.id !== u; }); CL.admAll = (CL.admAll || []).filter(function(a){ return a.id !== u; }); say('Устгагдлаа'); draw(); }catch(e){ say('Алдаа: ' + ((e && e.code) || '')); } }, 'Болих'); }
  function dot(x){ var m = min(x); return m <= 5 ? '#37d04a' : m <= 60 ? '#f2cc2f' : m <= 1440 ? '#f08a24' : '#6b6256'; }
  var FL = {all: ['Бүгд', function(){ return true; }], on: ['Онлайн', function(x){ return min(x) <= 5; }], d: ['24 цаг', function(x){ return min(x) <= 1440; }], w: ['7 хоног', function(x){ return min(x) <= 10080; }], pay: ['💳 Төлсөн', paid], r: ['Имэйлтэй', function(x){ return !!x.r; }], g: ['Зочин', function(x){ return !x.r; }], m: ['Картгүй', function(x){ return !!x.miss; }]};
  var ST = {t: 'Сүүлд', p: 'Хүч', l: 'Түвшин', a: 'Алт', m: '💳 Мөнгөөр'};
  var altOf = function(x){ return x.ag && x.ag.c != null ? x.ag.c : x.alt; }, cln = function(x){ try{ return x.cl != null && x.cl >= 0 && CLN[x.cl] ? String(CLN[x.cl].n).replace(/<[^>]*>/g, '') : ''; }catch(e){ return ''; } };
  function row(x){ var v = x.v || {}, a = altOf(x), hc = x.hc != null ? x.hc : (v.pf && v.pf.hc != null ? v.pf.hc : (v.h ? Object.keys(v.h).length : null)), vl = +x.vl || +v.vl || 0, c = cln(x), id = e2(x.id), p = pid(x);
    return '<div class="r" data-k="row" data-u="' + id + '"><span class="d" style="background:' + dot(x) + '"></span><div class="i"><p class="a">' + e2(x.n || 'Нэргүй') + (x.id === CL.uid ? ' (та)' : '') + '<i>#' + p + '</i></p>'
      + '<p class="b">' + (paid(x) ? '<span class="a1">💳 ' + (mon(x).pay ? nf(mon(x).pay) + ' Алт' : mon(x).inv + ' удаа') + '</span> · ' : '') + 'Lv ' + (x.l || 1) + ' · ⚔ ' + (x.p == null ? '—' : nf(x.p)) + (a != null ? ' · 💎 ' + kf(a) : '') + (hc != null ? ' · Баатар ' + hc : '') + (vl ? ' · VIP ' + vl : '') + '</p>'
      + '<p class="c">' + (x.t ? tm(x.t) + ' (' + ago(x.t) + (ago(x.t) === 'сая' ? '' : ' өмнө') + ')' : 'Цаг алга') + ' · ' + (x.r ? '<span class="a1">Имэйлтэй</span>' : 'Зочин') + ' · ' + (c ? e2(c) : 'Клангүй') + (x.miss ? ' · <span class="x">карт алга</span>' : '') + '</p></div>'
      + '<div class="ac">' + '<button data-k="alt" data-u="' + id + '"' + ((mon(x) ? mon(x).bad : x.ag && x.ag.c !== x.ag.e) ? ' class="red"' : '') + '>💎</button>' + (x.miss ? '' : '<button data-k="hero" data-u="' + id + '"' + (x.hg && x.hg.u ? ' class="red"' : '') + '>🦸</button>') + '<button data-k="gift" data-u="' + p + '">🎁</button>' + (x.miss ? '' : '<button class="red" data-k="del" data-u="' + id + '">✕</button>') + '</div></div>'; }
  function list(){ if(!R) return; var el = R.querySelector('.l'); if(TOOLS){ el.innerHTML = '<div class="t">' + tools() + '</div>'; return; }
    if(!CL.act){ el.innerHTML = '<div class="e">' + (CL.actErr ? 'Ачаалж чадсангүй: ' + e2(CL.actErr) : 'Ачаалж байна…') + '</div>'; return; }
    var q = Q.replace('#', '').toLowerCase(), L = all().filter(FL[FI][1]).filter(function(x){ return !q || String(x.n || '').toLowerCase().indexOf(q) >= 0 || String(pid(x)).indexOf(q) >= 0 || cln(x).toLowerCase().indexOf(q) >= 0; });
    var g = SO === 'p' ? function(x){ return +x.p || 0; } : SO === 'l' ? function(x){ return +x.l || 1; } : SO === 'a' ? function(x){ return +altOf(x) || 0; } : SO === 'm' ? function(x){ var m = mon(x); return m ? m.pay*1000 + m.inv : 0; } : function(x){ return +x.t || 0; };
    L.sort(function(a, b){ return g(b) - g(a) || (+b.t || 0) - (+a.t || 0); }); R.__n = L.length; el.innerHTML = L.length ? L.map(row).join('') : '<div class="e">Олдсонгүй</div>'; stat(); }
  function stat(){ if(!R) return; var L = CL.act ? all() : [], c = function(m){ return L.filter(function(x){ return min(x) <= m; }).length; }, ms = L.filter(function(x){ return x.miss; }).length, S1 = function(a, b){ return '<div><small>' + a + '</small><b>' + nf(b) + '</b></div>'; };
    R.querySelector('.st').innerHTML = S1('Нийт', L.length) + S1('Имэйлтэй', L.filter(function(x){ return x.r; }).length) + S1('Онлайн', c(5)) + S1('1 цаг', c(60)) + S1('24 цаг', c(1440)) + S1('7 хоног', c(10080)) + S1('30 хоног', c(43200)) + S1('Картгүй', ms).replace('<div>', '<div data-k="fi" data-v="' + (FI === 'm' ? 'all' : 'm') + '" style="cursor:pointer;' + (FI === 'm' ? 'outline:1px solid #ffd770' : '') + '">');
    R.querySelector('.m').innerHTML = '<span>' + (ACT.busy ? 'Ачаалж байна…' : SC.busy ? 'Дутуу тоглогч шалгаж байна… ' + SC.n : SC.err ? '<span class="x">Шалгаж чадсангүй: ' + e2(SC.err) + '</span>' : 'Харагдаж байгаа: ' + (R.__n || 0) + ' · ' + tm(ACT.t)) + '</span>' + (CL.act ? '<button data-k="full" ' + (SC.busy || SC.done ? 'disabled' : '') + '>' + (SC.done ? 'Бүгдийг шалгасан ✓' : 'Дутууг шалгах') + '</button>' : ''); }
  /* хуучин картын хэрэгслүүд: кланд хуваарилах, сэжигтэй хүч, орхисон тоглогч */
  function tools(){ if(!CL.act) return 'Эхлээд жагсаалтыг ачаална уу'; var d = document.createElement('div'), ar = window.actRows; try{ window.actRows = function(){ return ''; }; d.innerHTML = _full(); }finally{ window.actRows = ar; }
    var c = d.children[0], h = ''; if(c) [].forEach.call(c.children, function(e){ if(/border-top/.test(e.getAttribute('style') || '')) h += '<div class="card">' + e.innerHTML + '</div>'; }); for(var i = 1; i < d.children.length; i++) h += d.children[i].outerHTML; return h || 'Хэрэгсэл алга'; }
  var sig = '';
  function draw(){ if(!R) return; var ch = function(o, cur, k){ return Object.keys(o).map(function(v){ return '<button data-k="' + k + '" data-v="' + v + '" class="' + (v === cur ? 'on' : '') + '">' + (k === 'fi' ? o[v][0] : o[v]) + '</button>'; }).join(''); };
    R.querySelector('.fi').innerHTML = ch(FL, FI, 'fi'); R.querySelector('.so').innerHTML = '<span>Эрэмбэ:</span>' + ch(ST, SO, 'so'); R.querySelector('[data-k=tools]').className = TOOLS ? 'on' : ''; R.querySelector('[data-k=re]').disabled = !!ACT.busy; list(); stat(); }
  /* хэрэгслийн явц өөрчлөгдвөл дахин зурна */
  setInterval(function(){ if(!R) return; var g = window.GSTD || {}, s = [ACT.busy, ACT.t, (CL.act || []).length, g.busy, g.msg, g.ok && g.ok.length, CL.rndRes].join('|'); if(s !== sig){ sig = s; draw(); } }, 500);

  /* ---------- админ цэсэнд зөвхөн нээх товч ---------- */
  var _full = actHTML;
  actHTML = function(){ return '<div class="card" style="margin:8px 0;border-color:#6fd04a"><h3 style="margin:0 0 4px">👥 Бүх тоглогч</h3><div class="sm">Жагсаалт, хайлт, хэрэгслүүд тусдаа бүтэн дэлгэцээр нээгдэнэ.' + (CL.act ? ' Нийт: <b>' + all().length + '</b>' : '') + '</div><button class="btn" style="width:100%;margin-top:6px" onclick="admFs()">Нээх</button></div>'; };
  window.admFs = open; window.admFsX = close; window.__admfs = {scan: scan, all: all, load: load};
  var st = document.createElement('style'); st.textContent = '#apov{z-index:9400!important}'; document.head.appendChild(st);
})();

/* Карт (lb) нь огт үүсээгүй тоглогч өөрөө дахин үүсгэнэ: 10 минутад 1 удаа шалгана */
(function(){ var last = 0;
  setInterval(function(){ try{ if(document.hidden || window._clR || window.dxxMaintOn || typeof CL === 'undefined' || !CL.ok || !CL.uid || !CL.sync || isAdm() || Date.now() - last < 600000) return; last = Date.now();
    if(!CL.lbErr) return; CL.lbT = 0; clPush(true); }catch(e){} }, 30000); })();
