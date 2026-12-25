/* Шинэ хурдан морины уралдаан (Godot, hf/mr). Одоохондоо ЗӨВХӨН админ: Наадам → Хурдан морь → Орох дарахад шууд нээгдэнэ.
   Бусад тоглогчид хуучин цонх (bal/ndh.js, nd:r) хэвээрээ. Алт, шагналд хүрэхгүй: уралдааны хадгалалт нь localStorage hurdan1.
   Сүүдэр тоглогч, чансаа: Firestore `duel/mr_<uid>` = {a,g:'mr',n,mr:санамсаргүй,h:'6 насны [зүс,зэрэг,хувцас,хурд,ташуурдалт,алдаа]',mk0..mk5:морины айраг,mt:'6 насны шилдэг морь',t} (duel дүрэм: устгаад дахин үүсгэнэ).
   Уралдааны хуудас Firebase ачаалахгүй: эндээс dxx_mrs-д жагсаалт бэлдэж өгөөд, dxx_mrme-д бичсэн дүнг буцаж ирэхэд хадгална. Уншилт: сүүдэр 12 цагт ≤20, чансаа 24 цагт нас бүр ≤6
   iPhone/iPad: санах ой хүрэлцэхгүй тул тусдаа хуудсаар (battle3d-ийн solo шиг), бусад утсанд iframe. Унтраах: localStorage dxx_mroff='1' */
(function(){
  if(typeof openM !== 'function' || typeof isAdm !== 'function') return;
  var VER = '2', W = window, LS = function(k, v){ try{ if(v === undefined) return localStorage.getItem(k); if(v === null) localStorage.removeItem(k); else localStorage.setItem(k, v); return true; }catch(e){ return null; } };
  var adm = function(){ try{ return !!isAdm() && LS('dxx_mroff') !== '1'; }catch(e){ return false; } };
  var can = function(){ try{ return typeof DecompressionStream !== 'undefined' && typeof WebAssembly === 'object' && !!document.createElement('canvas').getContext('webgl2'); }catch(e){ return false; } };
  var ios = /iP(hone|ad|od)/.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1), busy = 0;
  var on = function(){ try{ return !!(CL.ok && CL.uid && typeof FBM !== 'undefined' && FBM && FBM.F); }catch(e){ return false; } };
  var J = function(k){ try{ return JSON.parse(LS(k) || 'null'); }catch(e){ return null; } }, nm = function(x){ return String(x || 'Хаан').replace(/[<>&"]/g, '').slice(0, 14); };
  var arr = function(x){ try{ x = JSON.parse(x); return Array.isArray(x) && x.length === 6 ? x : null; }catch(e){ return null; } }, hid = function(u){ try{ return typeof admHid === 'function' && admHid(u); }catch(e){ return false; } };
  /* миний дүнг серверт: зөвхөн шинэ уралдааны дараа */
  var pq = Promise.resolve();
  function push(){ if(!on() || !adm()) return pq; pq = pq.then(async function(){ var m = J('dxx_mrme'); if(!m || !Array.isArray(m.h) || !m.t || +LS('dxx_mrup') >= m.t) return; var F = FBM.F, ref = F.doc(FBM.db, 'duel', 'mr_' + CL.uid), r = {a: CL.uid, g: 'mr', n: nm(S.prof && S.prof.name), mr: Math.random(), h: JSON.stringify(m.h).slice(0, 600), mt: JSON.stringify(m.k || []).slice(0, 400), t: Date.now()};
    (m.k || []).forEach(function(k, i){ if(k && k[2] > 0) r['mk' + i] = Math.min(1e6, k[2] | 0); });
    try{ await F.deleteDoc(ref); }catch(e){} await F.setDoc(ref, r); LS('dxx_mrup', String(m.t)); }).catch(function(e){ console.warn('[morin] push', e && (e.code || e)); }); return pq; }
  /* сүүдэр тоглогчид + чансаа */
  async function pull(){ if(!on()) return; var o = J('dxx_mrs') || {}, F = FBM.F, col = F.collection(FBM.db, 'duel'), now = Date.now(), ch = 0;
    if(!o.t || now - o.t > (o.a && o.a.length ? 432e5 : 36e5)){ try{ var x = Math.random(), out = {}, take = function(sn){ sn.docs.forEach(function(d){ var v = d.data(), h = v && v.g === 'mr' && v.a !== CL.uid && !hid(v.a) && now - (v.t || 0) < 30 * 864e5 ? arr(v.h) : null; if(h) out[v.a] = {n: nm(v.n), h: h}; }); };
      take(await F.getDocs(F.query(col, F.where('mr', '>=', x), F.limit(20)))); if(Object.keys(out).length < 12) take(await F.getDocs(F.query(col, F.where('mr', '<', x), F.limit(12)))); o.a = Object.keys(out).map(function(k){ return out[k]; }); o.t = now; ch = 1; }catch(e){ console.warn('[morin] pool', e && (e.code || e)); } }
    /* тоглогч цөөн үед: хуучин морин уралдааны бичлэгтэй жинхэнэ тоглогчдын нэр */
    if((o.a || []).length < 12 && (!o.st || now - o.st > 864e5)){ try{ var l = J('dxx_ndl1'); l = l && l.r && l.r.a && l.r.a.length ? l.r.a : (await F.getDocs(F.query(F.collection(FBM.db, 'lb'), F.orderBy('nr', 'asc'), F.limit(40)))).docs.map(function(d){ var v = d.data(); return {id: d.id, n: v.n, val: v.r ? v.nr : 0}; });
      l = l.filter(function(q){ return q.id !== CL.uid && !hid(q.id) && q.val > 0 && q.val < 99999; }).slice(0, 40); o.s = l.map(function(q, i){ return {n: nm(q.n), q: +(i / Math.max(1, l.length - 1)).toFixed(3)}; }); o.st = now; ch = 1; }catch(e){ console.warn('[morin] lb', e && (e.code || e)); } }
    if(!o.tt || now - o.tt > 864e5 || +LS('dxx_mrop') !== ((J('hurdan1') || {}).open | 0)){ try{ var n = Math.min(5, (J('hurdan1') || {}).open | 0), top = [[], [], [], [], [], []]; for(var i = 0; i <= n; i++){ (await F.getDocs(F.query(col, F.orderBy('mk' + i, 'desc'), F.limit(6)))).docs.forEach(function(d){ var v = d.data(), t = arr(v.mt); if(v.g === 'mr' && v.a !== CL.uid && !hid(v.a) && t && t[i] && t[i].length === 4) top[i].push({n: nm(v.n), k: t[i]}); }); }
      o.top = top; o.tt = now; LS('dxx_mrop', String(n)); ch = 1; }catch(e){ console.warn('[morin] top', e && (e.code || e)); } }
    if(ch) LS('dxx_mrs', JSON.stringify(o)); }
  var wait = function(p, ms){ return Promise.race([Promise.resolve(p).catch(function(){}), new Promise(function(r){ setTimeout(r, ms); })]); };
  var bt = 0, bi = setInterval(function(){ if(++bt > 40){ clearInterval(bi); return; } if(on()){ clearInterval(bi); push(); } }, 3000);   /* өмнөх удаа илгээж амжаагүй дүн */
  function mrOpen(){ if(busy) return; busy = 1; LS('dxx_mr', String(Date.now()));
    if(ios && W.parent === W){ LS('dxx_mrp', location.pathname + location.search);
      var c = document.createElement('div'); c.style.cssText = 'position:fixed;inset:0;z-index:2147483600;background:#2b1d12'; document.body.appendChild(c);
      try{ save(); }catch(e){} var p = null; try{ if(typeof clPush === 'function' && CL && CL.ok) p = clPush(true); }catch(e){}
      wait(Promise.all([p, pull()]), 4000).then(function(){ location.replace('hf/mr/index.html?solo=1&v=' + VER); }); return; }
    var o = document.createElement('div'); o.id = 'mrov'; o.style.cssText = 'position:fixed;inset:0;z-index:2147483000;background:#2b1d12'; o.innerHTML = '<iframe title="Хурдан морь" allow="fullscreen;autoplay" style="position:absolute;inset:0;width:100%;height:100%;border:0;display:block"></iframe>'; document.body.appendChild(o); wait(pull(), 4000).then(function(){ var f = o.querySelector('iframe'); if(f && o.isConnected) f.src = 'hf/mr/index.html?v=' + VER; }); }
  W.mrClose = function(){ busy = 0; push(); var o = document.getElementById('mrov'); if(!o) return; var f = o.querySelector('iframe'); try{ if(W.glFree) glFree(f); }catch(e){} setTimeout(function(){ o.remove(); }, 0); };
  var _o = openM; openM = function(k){ if(k === 'nd:r' && adm() && can()){ mrOpen(); return; } return _o.apply(this, arguments); };
  if(typeof updBusy === 'function'){ var _u = updBusy; updBusy = function(){ return !!document.getElementById('mrov') || _u.apply(this, arguments); }; }
  /* тусдаа хуудаснаас буцаж ирэхэд нэвтрэх дэлгэцийг өөрөө дараад Наадам цонхыг нээнэ */
  var t = +LS('dxx_mrb') || 0; if(t){ LS('dxx_mrb', null); if(Date.now() - t < 12e4){ var go = 0, n = 0, iv = setInterval(function(){ try{ if(++n > 160){ clearInterval(iv); return; }
    var sp = document.getElementById('splash'), gb = document.getElementById('goBtn'); if(sp && !sp.classList.contains('off')){ if(!go && gb && gb.style.display === 'block'){ go = 1; gb.click(); } return; }
    if(sp || document.getElementById('gate')) return; if(!(CL && CL.ok) && n < 100) return; clearInterval(iv); setTimeout(function(){ try{ if(typeof cur === 'undefined' || !cur) openM('naadam'); }catch(e){} }, 900); }catch(e){} }, 250); } }
})();
