/* Шинэ сур харваа (Godot, hf/su). Одоохондоо ЗӨВХӨН админ: Наадам → Сур харваа → Орох дарахад шууд нээгдэнэ.
   Бусад тоглогчид хуучин цонх (bal/ndh.js, nd:a) хэвээрээ. Унтраах: localStorage dxx_suoff='1'.
   Харвааны хуудас үндсэн тоглоомыг ачаалахгүй: эндээс dxx_sui-д {alt: Алт, off: серверийн цагийн зөрүү, sv: S.sur, nm, sh: сүүдэр, top: чансаа} бэлдэнэ,
   буцаж ирэхэд dxx_suo-г {sid, u, sp: зарцуулсан Алт, sv: хадгалалт, rec: өөрийн хуулбар} уншиж S.res.alt, S.sur-д буулгана. Нэг sid-ийн зарцуулалт давхар хасагдахгүй (S.sus).
   Сүүдэр, чансаа: Firestore `duel/su_<uid>` = {a,g:'su',n,su:санамсаргүй,spt:чансаа,h:'{rk,pt,ab,lk}',t}. Уншилт: сүүдэр 12 цагт ≤32, чансаа 24 цагт ≤40, нэр 24 цагт ≤40 (dxx_ndl1 байвал 0)
   iPhone/iPad: санах ой хүрэлцэхгүй тул тусдаа хуудсаар, бусад утсанд iframe (buh.js, morin.js шиг) */
(function(){
  if(typeof openM !== 'function' || typeof isAdm !== 'function') return;
  var VER = '1', W = window, LS = function(k, v){ try{ if(v === undefined) return localStorage.getItem(k); if(v === null) localStorage.removeItem(k); else localStorage.setItem(k, v); return true; }catch(e){ return null; } };
  var adm = function(){ try{ return !!isAdm() && LS('dxx_suoff') !== '1'; }catch(e){ return false; } };
  var can = function(){ try{ return typeof DecompressionStream !== 'undefined' && typeof WebAssembly === 'object' && !!document.createElement('canvas').getContext('webgl2'); }catch(e){ return false; } };
  var ios = /iP(hone|ad|od)/.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1), busy = 0;
  var on = function(){ try{ return !!(CL.ok && CL.uid && typeof FBM !== 'undefined' && FBM && FBM.F); }catch(e){ return false; } };
  var J = function(k){ try{ return JSON.parse(LS(k) || 'null'); }catch(e){ return null; } }, nm = function(x){ return String(x || 'Хаан').replace(/[<>&"]/g, '').slice(0, 14); }, hid = function(u){ try{ return typeof admHid === 'function' && admHid(u); }catch(e){ return false; } };
  /* харваанаас ирсэн дүнг тоглоомд буулгана */
  function take(){ try{ var o = J('dxx_suo'); if(!o || !o.sid || !o.sv || !S || !S.res || !CL.uid || o.u !== CL.uid) return false;
    var a = S.sus || {}, was = a.i === o.sid ? (a.n | 0) : 0, sp = Math.max(0, o.sp | 0), d = Math.max(0, sp - was);
    if(d > 0) S.res.alt = Math.max(0, (S.res.alt || 0) - d);
    S.sur = o.sv; S.sus = {i: o.sid, n: Math.max(was, sp)}; save(); LS('dxx_suo', null); if(o.rec) LS('dxx_sume', JSON.stringify({r: o.rec, t: o.t || Date.now(), u: o.u}));
    try{ refresh(); }catch(e){} try{ if(d > 0 && typeof clPush === 'function') clPush(true); }catch(e){} push(); return true; }catch(e){ console.warn('[sur] take', e); return false; } }
  var pq = Promise.resolve();
  function push(){ if(!on() || !adm()) return pq; pq = pq.then(async function(){ var m = J('dxx_sume'); if(!m || !m.r || m.u !== CL.uid || +LS('dxx_suup') >= m.t) return; var h = JSON.stringify(m.r); if(h.length > 900) return;
    var F = FBM.F, ref = F.doc(FBM.db, 'duel', 'su_' + CL.uid); try{ await F.deleteDoc(ref); }catch(e){} await F.setDoc(ref, {a: CL.uid, g: 'su', n: nm(S.prof && S.prof.name), su: Math.random(), spt: Math.max(0, Math.min(1e5, m.r.pt | 0)), h: h, t: Date.now()}); LS('dxx_suup', String(m.t)); }).catch(function(e){ console.warn('[sur] push', e && (e.code || e)); }); return pq; }
  var rec = function(v){ try{ var h = JSON.parse(v.h); return h && Array.isArray(h.ab) && h.ab.length === 4 && h.lk ? h : null; }catch(e){ return null; } };
  /* сүүдэр тоглогчид + чансаа + нэрс */
  async function pull(){ var o = J('dxx_sus') || {}; if(!on()) return; var F = FBM.F, col = F.collection(FBM.db, 'duel'), now = Date.now(), ch = 0;
    if(!o.t || now - o.t > (o.sh && o.sh.length ? 432e5 : 36e5)){ try{ var x = Math.random(), out = {}, get = function(sn){ sn.docs.forEach(function(d){ var v = d.data(), h = v && v.g === 'su' && v.a !== CL.uid && !hid(v.a) && now - (v.t || 0) < 30 * 864e5 ? rec(v) : null; if(h) out[v.a] = {n: nm(v.n), rk: h.rk | 0, ab: h.ab, lk: h.lk}; }); };
      get(await F.getDocs(F.query(col, F.where('su', '>=', x), F.limit(20)))); if(Object.keys(out).length < 12) get(await F.getDocs(F.query(col, F.where('su', '<', x), F.limit(12)))); o.sh = Object.keys(out).map(function(k){ return out[k]; }); o.t = now; ch = 1; }catch(e){ console.warn('[sur] pool', e && (e.code || e)); } }
    /* тоглогч цөөн үед сүүдэрт хуучин сур харваанд орсон жинхэнэ тоглогчдын нэр */
    if(!o.nt || now - o.nt > 864e5){ try{ var l = J('dxx_ndl1'); l = l && l.a && l.a.a && l.a.a.length ? l.a.a : (await F.getDocs(F.query(F.collection(FBM.db, 'lb'), F.orderBy('na', 'desc'), F.limit(40)))).docs.map(function(d){ return {id: d.id, n: d.data().n}; });
      var sn = {}; o.nm = l.filter(function(q){ return q && q.id !== CL.uid && !hid(q.id); }).map(function(q){ return nm(q.n); }).filter(function(q){ return q !== 'Хаан' && !sn[q] && (sn[q] = 1); }).slice(0, 40); o.nt = now; ch = 1; }catch(e){ console.warn('[sur] lb', e && (e.code || e)); } }
    if(!o.tt || now - o.tt > 864e5){ try{ o.top = (await F.getDocs(F.query(col, F.orderBy('spt', 'desc'), F.limit(40)))).docs.map(function(d){ var v = d.data(), h = v.g === 'su' && v.a !== CL.uid && !hid(v.a) ? rec(v) : null; return h ? [nm(v.n), v.spt | 0, h.rk | 0] : null; }).filter(Boolean); o.tt = now; ch = 1; }catch(e){ console.warn('[sur] top', e && (e.code || e)); } }
    if(ch) LS('dxx_sus', JSON.stringify(o)); }
  var wait = function(p, ms){ return Promise.race([Promise.resolve(p).catch(function(){}), new Promise(function(r){ setTimeout(r, ms); })]); };
  function give(){ var o = J('dxx_sus') || {}, off = 0; try{ off = SRV.off | 0; }catch(e){}
    return LS('dxx_sui', JSON.stringify({sid: Date.now().toString(36) + Math.random().toString(36).slice(2, 7), u: CL.uid, alt: Math.floor((S.res && S.res.alt) || 0), off: off, sv: S.sur || null, nm: o.nm || [], sh: o.sh || [], top: o.top || []})); }
  function suOpen(){ if(busy) return; busy = 1; take(); LS('dxx_su', String(Date.now()));
    if(ios && W.parent === W){ LS('dxx_sup', location.pathname + location.search);
      var c = document.createElement('div'); c.style.cssText = 'position:fixed;inset:0;z-index:2147483600;background:#1d2a3a'; document.body.appendChild(c);
      try{ save(); }catch(e){} var p = null; try{ if(typeof clPush === 'function' && CL && CL.ok) p = clPush(true); }catch(e){}
      wait(Promise.all([p, pull()]), 4000).then(function(){ give(); location.replace('hf/su/index.html?solo=1&v=' + VER); }); return; }
    var o = document.createElement('div'); o.id = 'suov'; o.style.cssText = 'position:fixed;inset:0;z-index:2147483000;background:#1d2a3a'; o.innerHTML = '<iframe title="Сур харваа" allow="fullscreen;autoplay" style="position:absolute;inset:0;width:100%;height:100%;border:0;display:block"></iframe>'; document.body.appendChild(o); wait(pull(), 4000).then(function(){ give(); var f = o.querySelector('iframe'); if(f && o.isConnected) f.src = 'hf/su/index.html?v=' + VER; }); }
  W.suClose = function(){ busy = 0; take(); var o = document.getElementById('suov'); if(!o) return; var f = o.querySelector('iframe'); try{ if(W.glFree) glFree(f); }catch(e){} setTimeout(function(){ o.remove(); }, 0); };
  var _o = openM; openM = function(k){ if(k === 'nd:a' && adm() && can()){ suOpen(); return; } return _o.apply(this, arguments); };
  if(typeof updBusy === 'function'){ var _u = updBusy; updBusy = function(){ return !!document.getElementById('suov') || _u.apply(this, arguments); }; }
  /* тоглоомд орсны дараа: дутуу дүнг буулгана; тусдаа хуудаснаас буцаж ирсэн бол нэвтрэх дэлгэцийг өөрөө дараад Наадам цонхыг нээнэ */
  var t = +LS('dxx_sub') || 0, back = t && Date.now() - t < 12e4; if(t) LS('dxx_sub', null);
  if(back || LS('dxx_suo') || LS('dxx_sume')){ var go = 0, n = 0, iv = setInterval(function(){ try{ if(++n > (back ? 160 : 2400)){ clearInterval(iv); return; }
    var sp = document.getElementById('splash'), gb = document.getElementById('goBtn'); if(sp && !sp.classList.contains('off')){ if(back && !go && gb && gb.style.display === 'block'){ go = 1; gb.click(); } return; }
    if(sp || document.getElementById('gate')) return; if(!(CL && CL.ok) && (!back || n < 100)) return; clearInterval(iv); setTimeout(function(){ if(!document.getElementById('suov') && !take()) push(); try{ if(back && (typeof cur === 'undefined' || !cur)) openM('naadam'); }catch(e){} }, 900); }catch(e){} }, 250); }
})();
