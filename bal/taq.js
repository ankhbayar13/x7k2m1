/* bal/taq.js — 3v3 Багийн арена: тулаан дундаа апп хаавал ЯЛАГДАЛ гэж тооцно.
   «Эхлэх» дармагц S.ta.pend = {t, o, P} хадгална (тулаанаас өмнө «Гарах» дарвал тоологдохгүй — хуучнаараа).
   Тулаан дуусахад (btFinish) үр дүнг pend.res-д бичнэ, «Үргэлжлүүлэх» дарахад (cb/cbl) pend арилна.
   Дараа нь тоглоом нээгдэхэд pend үлдсэн байвал: дүн нь ялалт байсан бол ялалт, бусад үед ялагдал гэж Эло-г тооцно.
   Серверт нэмэлт унших/бичих байхгүй (зөвхөн хуучин pushMe). Нөхөрсөг тулаанд хамаарахгүй.
   Унтраах: localStorage dxx_taqoff=1 */
(function(){
  var W = window;
  function off(){ try{ return localStorage.getItem('dxx_taqoff') === '1'; }catch(e){ return false; } }
  function mi(){ var d = new Date(Date.now() + 8*36e5), m = d.getUTCFullYear()*12 + d.getUTCMonth(), z = 2026*12 + 11; return m < z ? m : z + 2*Math.floor((m - z)/2); }
  function sv(){ try{ save(); }catch(e){} }

  /* Хадгалагдсан тулааныг тооцох (taFight доторх apply-тай ижил) */
  function resolve(win){
    var A = S && S.ta, p = A && A.pend; if(!p) return;
    delete A.pend;
    try{
      var X = W.TA_ELO, o = p.o || {}, P = Math.max(120, +p.P || 120);
      var Rm = X ? X.get() : (A.er || 1000), pt = X ? X.pt(o, P) : [20, 20];
      var d = W.balTaD ? W.balTaD(o, P, win, pt) : (win ? pt[0] : -pt[1]);
      if(o.rv){ if(win) d = Math.min(d, Math.max(1, Math.round(o.rv*0.5))); (A.dl || []).forEach(function(x){ if(x.u === o.u && x.d < 0) x.used = 1; }); }
      A.er = Math.max(0, Rm + d); A.pk = Math.max(A.pk || A.er, A.er); A.en = (A.en || 0) + 1;
      if(!A.m || A.m.mi !== mi()) A.m = {mi: mi(), p: 0, n: 0};
      A.m.n = (A.m.n || 0) + 1; A.m.p = Math.max(0, (A.m.p || 0) + d);
      if(!o.bot && o.u){ A.rm = A.rm || {}; A.rm[o.u] = Date.now(); }
      if(o.bot && typeof o.i === 'number'){ try{ W.TA_BD && W.TA_BD.learn(o.i, win); }catch(e){} }
      if(win){ A.w = (A.w || 0) + 1; S.res.alt = (S.res.alt || 0) + (W.balAlt ? W.balAlt(1) : 1); try{ passAdd(5); }catch(e){} }
      else A.l = (A.l || 0) + 1;
      sv();
      var msg = win ? '3v3: өмнөх тулаан ялалтаар тоологдлоо · +' + Math.abs(d) + ' Эло · ' + A.er
                    : '3v3: өмнөх тулаанаа дуусгаагүй тул ялагдал гэж тооцлоо · −' + Math.abs(d) + ' Эло · ' + A.er;
      try{ say(msg); }catch(e){}
      try{ W.TASH && W.TASH.pushMe(); }catch(e){}
    }catch(e){ sv(); }
  }
  W.taqResolve = resolve;

  /* «Эхлэх»: тулаан эхэлсэн мөчид pend хадгална */
  function hookGo(){
    if(typeof W.taGo !== 'function' || W.taGo.__taq) return false;
    var _go = W.taGo;
    W.taGo = function(){
      var E = (typeof BT !== 'undefined' && BT) ? BT.e : null, was = !!(E && E.prep);
      var r = _go.apply(this, arguments);
      try{
        if(off() || !E || !was || E.prep || E.frd || !E.fr || E.back !== 'tarena' || E._taq) return r;
        var TS = W.TASH && W.TASH.TS, o = TS && TS.opp && TS.opp[TS.pki];
        if(!o) return r;
        var P = 120; try{ P = Math.max(120, W.TAX.teamPow()); }catch(e){}
        var t = Date.now(); E._taq = t;
        S.ta.pend = {t: t, P: P, o: {u: o.u, n: String(o.n || '').slice(0, 20), tp: o.tp, er: (typeof o.er === 'number' ? o.er : null), bot: o.bot ? 1 : 0, i: o.i, rv: o.rv || 0}};
        var cb = E.cb, cbl = E.cbl;
        E.cb = function(){ try{ if(S.ta.pend && S.ta.pend.t === t) delete S.ta.pend; }catch(e){} return cb && cb.apply(this, arguments); };
        E.cbl = function(){ try{ if(S.ta.pend && S.ta.pend.t === t) delete S.ta.pend; }catch(e){} return cbl && cbl.apply(this, arguments); };
        sv();
      }catch(e){}
      return r; };
    W.taGo.__taq = 1; return true; }

  /* Тулаан дуусахад дүнг тэмдэглэнэ (дүнгийн дэлгэц дээр хаасан ч ялалт алдагдахгүй) */
  function hookFin(){
    if(typeof btFinish !== 'function' || btFinish.__taq) return false;
    var _bf = btFinish;
    btFinish = function(win){
      var e = (typeof BT !== 'undefined' && BT) ? BT.e : null, dn = !!(BT && BT.done);
      var r = _bf.apply(this, arguments);
      try{ if(e && e._taq && !dn && BT && BT.done && S.ta.pend && S.ta.pend.t === e._taq){ S.ta.pend.res = win ? 1 : 0; sv(); } }catch(x){}
      return r; };
    btFinish.__taq = 1; return true; }

  /* Энэ тулаан одоо явж байгаа эсэх (явж байвал хөндөхгүй) */
  function live(p){ try{ return !!(typeof BT !== 'undefined' && BT && BT.e && BT.e._taq === p.t); }catch(e){ return false; } }
  function check(){ try{ if(!S || !S.ta || !S.ta.pend || live(S.ta.pend)) return; resolve(S.ta.pend.res === 1); }catch(e){} }

  var n = 0, iv = setInterval(function(){ n++; var a = hookGo(), b = hookFin(); if((W.taGo && W.taGo.__taq && btFinish.__taq) || n > 60) clearInterval(iv); }, 500);
  hookGo(); hookFin();
  setTimeout(check, 6000); setInterval(check, 15000);
})();
