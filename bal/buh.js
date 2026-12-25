/* Шинэ үндэсний бөх (Godot, hf/bu). Одоохондоо ЗӨВХӨН админ: Наадам → Үндэсний бөх → Орох дарахад шууд нээгдэнэ.
   Бусад тоглогчид хуучин цонх (bal/ndh.js, nd:w) хэвээрээ. Зоос, Алт, цол, серверт хүрэхгүй: хадгалалт нь localStorage bukh1 (туршилтын түрийвч).
   iPhone/iPad: санах ой хүрэлцэхгүй тул тусдаа хуудсаар (battle3d-ийн solo шиг), бусад утсанд iframe. Унтраах: localStorage dxx_buoff='1' */
(function(){
  if(typeof openM !== 'function' || typeof isAdm !== 'function') return;
  var VER = '6', W = window, LS = function(k, v){ try{ if(v === undefined) return localStorage.getItem(k); if(v === null) localStorage.removeItem(k); else localStorage.setItem(k, v); return true; }catch(e){ return null; } };
  var adm = function(){ try{ return !!isAdm() && LS('dxx_buoff') !== '1'; }catch(e){ return false; } };
  var can = function(){ try{ return typeof DecompressionStream !== 'undefined' && typeof WebAssembly === 'object' && !!document.createElement('canvas').getContext('webgl2'); }catch(e){ return false; } };
  var ios = /iP(hone|ad|od)/.test(navigator.userAgent) || (/Macintosh/.test(navigator.userAgent) && navigator.maxTouchPoints > 1), busy = 0;
  function buOpen(){ if(busy) return; busy = 1; LS('dxx_bu', String(Date.now()));
    if(ios && W.parent === W){ LS('dxx_bup', location.pathname + location.search);
      var c = document.createElement('div'); c.style.cssText = 'position:fixed;inset:0;z-index:2147483600;background:#1d2a3a'; document.body.appendChild(c);
      try{ save(); }catch(e){} var p = null; try{ if(typeof clPush === 'function' && CL && CL.ok) p = clPush(true); }catch(e){}
      Promise.race([Promise.resolve(p).catch(function(){}), new Promise(function(r){ setTimeout(r, 2500); })]).then(function(){ location.replace('hf/bu/index.html?solo=1&v=' + VER); }); return; }
    var o = document.createElement('div'); o.id = 'buov'; o.style.cssText = 'position:fixed;inset:0;z-index:2147483000;background:#1d2a3a'; o.innerHTML = '<iframe title="Үндэсний бөх" allow="fullscreen;autoplay" style="position:absolute;inset:0;width:100%;height:100%;border:0;display:block" src="hf/bu/index.html?v=' + VER + '"></iframe>'; document.body.appendChild(o); }
  W.buClose = function(){ busy = 0; var o = document.getElementById('buov'); if(!o) return; var f = o.querySelector('iframe'); try{ if(W.glFree) glFree(f); }catch(e){} setTimeout(function(){ o.remove(); }, 0); };
  var _o = openM; openM = function(k){ if((k === 'nd:w' || k === 'ndbokh') && adm() && can()){ buOpen(); return; } return _o.apply(this, arguments); };
  if(typeof updBusy === 'function'){ var _u = updBusy; updBusy = function(){ return !!document.getElementById('buov') || _u.apply(this, arguments); }; }
  /* тусдаа хуудаснаас буцаж ирэхэд нэвтрэх дэлгэцийг өөрөө дараад Наадам цонхыг нээнэ */
  var t = +LS('dxx_bub') || 0; if(t){ LS('dxx_bub', null); if(Date.now() - t < 12e4){ var go = 0, n = 0, iv = setInterval(function(){ try{ if(++n > 160){ clearInterval(iv); return; }
    var sp = document.getElementById('splash'), gb = document.getElementById('goBtn'); if(sp && !sp.classList.contains('off')){ if(!go && gb && gb.style.display === 'block'){ go = 1; gb.click(); } return; }
    if(sp || document.getElementById('gate')) return; if(!(CL && CL.ok) && n < 100) return; clearInterval(iv); setTimeout(function(){ try{ if(typeof cur === 'undefined' || !cur) openM('naadam'); }catch(e){} }, 900); }catch(e){} }, 250); } }
})();
