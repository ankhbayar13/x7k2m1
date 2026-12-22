/* bal/pop.js — Хүн ам: ажилчин + харуул нэг тоо, бүгд гэрт амьдарна (24-ийн хязгаар авсан).
   Хүн ам = бүх гэрийн суудал (popCap). Харуул = харуулын байр (модчин-анчин, мал хамгаалагч), үлдсэн нь ажилчин.
   Хуучин тоглогч суудлаасаа олон хүнтэй байвал (S.pop.pk) хэнийг ч хасахгүй, зөвхөн шинээр нэмэхгүй.
   Ажилчид цонх: Ажилчин / Харуул таб, харуулыг +/− шилжүүлнэ, «Сул» хүн. Гэр дүүрвэл Шиги Хутуг «Очих».
   Унтраах: localStorage dxx_popoff=1 */
(function(){
  'use strict';
  var W = window;
  try{ if(localStorage.getItem('dxx_popoff') === '1') return; }catch(e){}
  var GERS = ['ger', 'ger2', 'ger3', 'ger4', 'ger5'];
  var WKS = ['modcex', 'airag', 'aaruul', 'tos', 'esgii', 'buuz'];
  function ok(f){ try{ return f(); }catch(e){ return undefined; } }
  function built(k){ return !!(S && S.bld && S.bld[k] > 0 && !(S.sites && S.sites[k])); }
  function im(k, px){ return ok(function(){ return ico(k, px) || ''; }) || ''; }
  function esc(t){ return String(t == null ? '' : t).replace(/[&<>"]/g, function(c){ return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]; }); }

  function seats(){ return ok(function(){ return popCap(); }) || 2; }
  function posts(){ var n = ok(function(){ return W.gPostList ? gPostList().length : -1; }); if(n == null || n < 0) n = Object.keys(W.GPOST || {}).length; return n; }
  /* харуулын байрны жагсаалт бэлэн болохоос өмнө (ачаалах үед) хуучин дүрмээр тоолно */
  function ready(){ return !!(W.gPostList && S && S.bld && S.pos && S.pos.ger); }
  function st(){
    if(!S.pop || S.pop.v !== 2){
      var M = seats(), old = Math.min(M, 24) + posts(), keepG = (S.pop && S.pop.g != null) ? S.pop.g : null;
      /* шинэ тоглогч (гол гэр Lv1-2) шинэ дүрмээр эхэлнэ */
      S.pop = {v: 2, g: keepG, pk: (old > M && (S.bld.ger || 1) >= 3) ? old : 0};
    }
    return S.pop;
  }
  function dead(){ return (S.dead || []).length; }
  function total(){ var p = st(), M = seats(); if(p.pk && M >= p.pk) p.pk = 0; return Math.max(1, Math.max(M, p.pk || 0) - dead()); }
  function guardN(P){ if(P == null) P = posts(); var p = st(), T = total(), w = p.g == null ? P : Math.min(P, p.g); return Math.max(0, Math.min(w, T - 1)); }
  function workers(){ return Math.max(1, total() - guardN()); }
  function assigned(){ return ok(function(){ var A = wrkAlloc(); return Object.keys(A).reduce(function(s, k){ return s + (A[k] || 0); }, 0); }) || 0; }
  /* цехийг 100% ажиллуулах үндсэн хүн (Lv1-5: 1, 6-11: 2, 12+: 3); илүү суудал нь нэмэлт тул тоолохгүй */
  function slotsTot(){ return WKS.filter(built).reduce(function(s, k){ var L = S.bld[k] || 1; return s + 1 + (L >= 6 ? 1 : 0) + (L >= 12 ? 1 : 0); }, 0); }
  function idle(){ return Math.max(0, workers() - assigned()); }
  /* хүн хүрэхгүй байгаа байр, суудал */
  function need(){ var P = posts(), g = guardN(P), free = idle(); var sl = Math.max(0, slotsTot() - assigned()); return {g: Math.max(0, P - g), w: free > 0 ? 0 : sl}; }

  function oldWorkers(){ return Math.max(1, Math.min(seats(), 24) - dead()); }
  W.popWorkers = function(){ if(!ready()) return oldWorkers(); return ok(workers) || 1; };
  W.popGuardLim = function(P){ var v = ok(function(){ return guardN(P); }); return v == null ? P : v; };
  W.popTotal = function(){ return ok(total) || 1; };
  W.popHud = function(){ if(!ready()) return '<b id="pwk">…</b>'; var T = ok(total) || 0, M = seats(); return '<b id="pwk"' + (T > M ? ' style="color:#ffb347"' : '') + '>' + T + '/' + M + '</b>'; };

  /* ---------- Гэр дүүрсэн: Шиги Хутуг + Очих ---------- */
  function goTarget(){
    var nx = GERS.find(function(k){ return !built(k) && !(S.sites && S.sites[k]); });
    var req = nx ? ((typeof BREQ !== 'undefined' && BREQ[nx]) || 0) : 99;
    if(nx && (S.bld.ger || 1) >= req) return 'barilga';
    var gs = GERS.slice(1).filter(built).sort(function(a, b){ return (S.bld[a] || 1) - (S.bld[b] || 1); });
    return 'bld:' + (gs[0] || 'ger');
  }
  W.popGo = function(){ var el = document.getElementById('gdpop'); if(el) el.remove(); var t = goTarget();
    ok(function(){ closeM(); }); setTimeout(function(){ ok(function(){ openM(t); }); }, 60); };
  W.popFull = function(){
    var el = document.getElementById('gdpop'); if(el) el.remove(); el = document.createElement('div'); el.id = 'gdpop';
    el.innerHTML = '<div class="gd-box"><div class="gd-who"><img src="hf/shigi.webp?v=2"><b>Шиги Хутуг</b></div><h3>Гэр дүүрсэн</h3><p>Хаан минь, гэрт сул суудал алга. Шинэ гэр барь эсвэл гэрээ ахиул.</p>' +
      '<button class="btn gd-ok" onclick="popGo()">Очих</button><button class="btn gd-ok" style="margin-top:6px;opacity:.85" onclick="document.getElementById(\'gdpop\').remove()">Ойлголоо</button></div>';
    document.body.appendChild(el);
  };
  var lastNeed = -1, lastPop = 0, t0 = Date.now();
  setInterval(function(){ ok(function(){
    if(!S || !S.bld || Date.now() - t0 < 20000) return;
    var n = need(), v = n.g + n.w;
    if(lastNeed >= 0 && v > lastNeed && Date.now() - lastPop > 600000 && !document.getElementById('gdpop') && !(typeof cur !== 'undefined' && cur)){ lastPop = Date.now(); W.popFull(); }
    lastNeed = v;
  }); }, 6000);

  /* цехэд + дарахад сул хүн алга бол */
  (function wrap(n){ if(typeof W.wrkAdj !== 'function'){ if(n < 40) setTimeout(function(){ wrap(n + 1); }, 500); return; }
    if(W.wrkAdj.__pop) return; var _a = W.wrkAdj;
    W.wrkAdj = function(k, d){ var stop = d > 0 && ok(function(){ var A = wrkAlloc(); return (A[k] || 0) < wrkSlots(k) && idle() < 1; }); if(stop){ ok(function(){ sfx('err'); }); W.popFull(); return; } return _a.apply(this, arguments); };
    W.wrkAdj.__pop = 1; })(0);

  /* ---------- Харуул +/− ---------- */
  function applyG(){ ok(function(){ ensureGuards(); }); ok(function(){ save(); }); ok(function(){ fillM(); }); }
  W.popGd = function(d){ var p = st(), P = posts(), g = guardN(P);
    if(d > 0){ if(g >= P){ say('Бүх харуулын байр дүүрэн байна'); return; } if(total() - g <= 1){ ok(function(){ sfx('err'); }); W.popFull(); return; } p.g = g + 1; }
    else { if(g <= 0) return; p.g = g - 1; }
    if(p.g >= P) p.g = null; ok(function(){ sfx('tap'); }); applyG(); };
  W.popGdAuto = function(){ st().g = null; ok(function(){ sfx('lvl'); }); applyG(); };
  W.popTab = function(t){ W.POPTAB = t; ok(function(){ fillM(); }); };

  /* ---------- Ажилчид цонх: нэг тоо, 2 таб ---------- */
  function topHTML(){
    var T = total(), M = seats(), P = posts(), g = guardN(P), w = T - g, fr = idle();
    var h = '<div class="w2-top"><div class="w2-big">' + im('ui_worker', 46) + '<div><b>' + T + '<i>/' + M + '</i></b><span>Хүн ам (гэрийн суудал)</span></div></div>' +
      '<div class="w2-mini"><div><b>' + w + '</b><span>Ажилчин</span></div><div><b>' + g + '<i>/' + P + '</i></b><span>Харуул</span></div><div><b>' + fr + '</b><span>Сул</span></div></div></div>';
    if(T > M) h += '<div class="card pop-note">⚠ Гэргүй ' + (T - M) + ' хүн. Шинэ гэр барьж эсвэл гэрээ ахиулж байрлуул.</div>';
    var n = need();
    if(n.g + n.w > 0) h += '<div class="card pop-full"><b>Гэр дүүрсэн</b><div class="sm">Хүн хүрэхгүй: ' +
      [n.g ? 'харуулын байр ' + n.g + ' хоосон' : '', n.w ? 'цехэд ' + n.w + ' хүн дутуу' : ''].filter(Boolean).join(', ') + '. Шинэ гэр барь эсвэл гэрээ ахиул.</div><button class="btn" onclick="popGo()">Очих</button></div>';
    return h;
  }
  function guardCtl(){
    var P = posts(), g = guardN(P), p = st();
    return '<div class="card pop-gd"><div class="pop-gr"><div class="pop-gl"><b>Харуулын байр</b><div class="sm">Харуул нэмбэл ажилчнаас нэг хүн шилжинэ</div></div>' +
      '<div class="wk-c"><button onclick="popGd(-1)" ' + (g < 1 ? 'disabled' : '') + '>−</button><b>' + g + '/' + P + '</b><button onclick="popGd(1)" ' + (g >= P ? 'disabled' : '') + '>+</button></div></div>' +
      (p.g != null ? '<div style="text-align:center;margin-top:6px"><button class="btn" onclick="popGdAuto()">Бүх байрыг дүүргэх</button></div>' : '') + '</div>';
  }
  function build(h){
    var d = document.createElement('div'); d.innerHTML = h;
    var root = d.querySelector('.w2root'); if(!root) return h;
    var sec = {}, curK = '_pre'; sec[curK] = [];
    [].slice.call(root.children).forEach(function(c){
      if(c.classList.contains('w2-top')) return;
      if(c.classList.contains('w2-h')){ curK = (c.textContent || '').trim(); sec[curK] = [c.outerHTML]; return; }
      (sec[curK] = sec[curK] || []).push(c.outerHTML); });
    var S2 = function(k){ return (sec[k] || []).join(''); };
    var tab = W.POPTAB === 'g' ? 'g' : 'w', T = total(), g = guardN(), w = T - g;
    var tabs = '<div class="pop-tb"><button class="' + (tab === 'w' ? 'on' : '') + '" onclick="popTab(\'w\')">Ажилчин ' + w + '</button><button class="' + (tab === 'g' ? 'on' : '') + '" onclick="popTab(\'g\')">Харуул ' + g + '</button></div>';
    var body = tab === 'w' ? S2('Цехийн хуваарилалт') + S2('Тосгоны хүмүүс') : guardCtl() + (S2('Харуул, анчин') || '<div class="w2-e">Харуул алга</div>');
    var out = d.innerHTML.slice(0, d.innerHTML.indexOf('<div class="w2root"'));
    return out + '<div class="w2root">' + topHTML() + tabs + body + S2('Зөвлөмж') + '</div>';
  }
  (function wrapMC(n){ if(typeof modalContent !== 'function'){ if(n < 40) setTimeout(function(){ wrapMC(n + 1); }, 500); return; }
    var _mc = modalContent;
    modalContent = function(k){ var h = _mc.apply(this, arguments); if(k !== 'wk') return h; var r = ok(function(){ return build(h); }); return r || h; };
  })(0);

  /* ---------- Гэр дээр: «6/6 суудал» хүний дүрстэй ---------- */
  function gerOcc(){ var gs = GERS.filter(built), T = total(), g = guardN(), o = {}, left = T, gl = g;
    gs.forEach(function(k){ var c = ok(function(){ return hmCap(k); }) || 2, n = Math.min(c, left), ng = Math.min(n, gl); o[k] = {cap: c, n: n, g: ng}; left -= n; gl -= ng; });
    return {o: o, homeless: Math.max(0, left)}; }
  function gerCard(k){
    var R = gerOcc(), x = R.o[k]; if(!x) return '';
    var ic = ''; for(var i = 0; i < x.cap; i++){ var occ = i < x.n, gd = i < x.g; ic += '<span class="pop-s' + (occ ? '' : ' e') + '">' + im(gd ? 'ui_shield' : 'ui_worker', 24) + '</span>'; }
    var L = S.bld[k] || 1, MX = (typeof MAXB !== 'undefined') ? MAXB : 20, nx = null;
    for(var lv = L + 1; lv <= MX; lv++){ var c = ok(function(){ return hmCapAt(k, lv); }); if(c > (ok(function(){ return hmCapAt(k, L); }) || 0)){ nx = {lv: lv, c: c}; break; } }
    var full = x.n >= x.cap, n = need();
    var tip = nx ? '<div class="sm">Гэрээ ' + nx.lv + '-р түвшинд ахиулбал ' + nx.c + ' суудал болно.</div>' : '<div class="sm">Энэ гэр дээд түвшинд хүрсэн.</div>';
    var fl = (full && (n.g + n.w > 0 || R.homeless)) ? '<div class="sm pop-red">Бүх гэр дүүрсэн. Шинэ гэр барь эсвэл гэрээ ахиул.</div><button class="btn" onclick="popGo()">Очих</button>' : '';
    return '<div class="card pop-gc"><div class="row"><b>Энэ гэрт ' + x.n + '/' + x.cap + ' суудал</b></div><div class="pop-ic">' + ic + '</div>' +
      '<div class="sm">Бүх гэр: ' + total() + '/' + seats() + ' хүн · Ажилчин ' + (total() - guardN()) + ' · Харуул ' + guardN() + '</div>' + tip + fl + '</div>';
  }
  W.popGerCard = gerCard;
  (function wrapB(n){ if(typeof bldHTML !== 'function'){ if(n < 40) setTimeout(function(){ wrapB(n + 1); }, 500); return; }
    var _bh = bldHTML;
    bldHTML = function(k){ var h = _bh.apply(this, arguments);
      ok(function(){ if(GERS.indexOf(k) < 0 || !built(k)) return; var mine = gerCard(k); if(!mine) return;
        var old = W.gerResCard ? gerResCard(k) : ''; if(old && h.indexOf(old) >= 0) h = h.replace(old, mine); else h = h.replace('</h2>', '</h2>' + mine); });
      return h; };
  })(0);

  var css = document.createElement('style');
  css.textContent = '.pop-tb{display:flex;gap:6px;margin:8px 0}' +
    'body #modal #mbody .pop-tb button{flex:1;padding:9px 4px!important;border-radius:10px!important;border:2px solid #b08a4a!important;background:#efe4cc!important;color:#2a1c10!important;font:800 15px system-ui,sans-serif!important;box-shadow:none!important;text-shadow:none!important;min-width:0!important;border-image:none!important}' +
    'body #modal #mbody .pop-tb button.on{background:linear-gradient(#4f7fd0,#24519a)!important;color:#fff!important;border-color:#1b3a70!important}' +
    '.pop-gr{display:flex;align-items:center;gap:8px}.pop-gl{flex:1;min-width:0}' +
    '.pop-full{text-align:center}.pop-full b{color:#b3261e}.pop-full .btn{margin-top:6px}.pop-note{color:#b3261e;font-weight:700;font-size:13px}' +
    '.pop-ic{display:flex;flex-wrap:wrap;gap:3px;margin:6px 0}.pop-s.e{opacity:.25;filter:grayscale(1)}.pop-red{color:#b3261e!important;font-weight:700;margin-top:4px}.pop-gc .btn{margin-top:6px}';
  document.head.appendChild(css);
})();
