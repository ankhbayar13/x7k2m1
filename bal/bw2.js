/* bal/bw2.js — Барилгын цонхны шинэ загвар (2026-12-20).
   1) Дээд талын нөөцийн самбар: цэгцтэй, бүх нөөц ижил нүдэнд (дүрс дээр, тоо доор).
   2) Барилгын цонх (bld:*) бүтэн дэлгэцээр, хуучин хүрээгүй: нөөцийн самбар үргэлж дээр харагдана,
      хавтгай толгой (← буцах, нэр, түвшин, ⓘ), урт бичиг ⓘ дотор, «Байрлал зөөх» товч хасагдана
      (газрын зураг дээр барилгыг дарахад зөөх товч бий).
   3) Сайжруулах карт: Одоо → Дараа том тоогоор, хугацаа, түгжээ, нэг том товч.
   4) Цэргийн хуаран дарахад шууд «Цэрэг сургах» дэлгэц нээгдэнэ (Клан, Зэр зэвсэг, Нүүлгэх товчгүй);
      хуарангийн түвшин нэмэх жижиг товч сургах дэлгэцийн толгойд.
   Тоглоомын логик (сайжруулах, үйлдвэрлэл, захиалга, эмнэлэг, зах) өөрчлөгдөхгүй, зөвхөн харагдах байдал.
   Унтраах: localStorage dxx_bw2off=1. Буцаах: index.html-ээс bw2.js мөрийг хасах. */
(function(){
'use strict';
var W = window;
if(W.__bw2) return; W.__bw2 = 1;
function off(){ try{ return localStorage.getItem('dxx_bw2off') === '1'; }catch(e){ return false; } }
if(off()) return;
function ok(fn){ try{ return fn(); }catch(e){ try{ console.warn('[bw2]', e); }catch(x){} } }
function esc(t){ return String(t == null ? '' : t).replace(/[&<>"']/g, function(c){ return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]; }); }
function isB(){ return typeof cur !== 'undefined' && cur && String(cur).indexOf('bld:') === 0; }
function bk(){ return String(cur).slice(4); }
function lv(k){ return (S && S.bld && S.bld[k]) || 0; }
function tt(s){ var r = ''; ok(function(){ r = fmtT(s); }); return r || (Math.round(s/60) + ' мин'); }
var RENDER = 0; /* bldHTML зурж байх үед 1 */

/* ---------- CSS ---------- */
var css = document.createElement('style'); css.id = 'bw2css';
css.textContent =
/* нөөцийн самбар */
'body.bw2bar #res{left:6px!important;right:6px!important;top:calc(env(safe-area-inset-top,0px) + 4px)!important;display:grid!important;grid-auto-flow:column!important;grid-auto-columns:minmax(0,1fr)!important;gap:3px!important;padding:3px!important;height:auto!important;min-height:0!important;background:linear-gradient(#4a3018,#24160a)!important;border:2px solid #d9a43a!important;border-image:none!important;border-radius:12px!important;box-shadow:0 2px 0 #1a0f06,0 4px 10px rgba(0,0,0,.55)!important;justify-content:stretch!important}' +
'body.bw2bar #res::before,body.bw2bar #res::after{display:none!important;content:none!important}' +
'body.bw2bar #res>*{min-width:0!important}' +
'body.bw2bar #res .rc{margin:0!important;display:flex!important;flex:none!important;flex-direction:column!important;align-items:center!important;justify-content:center!important;gap:1px!important;background:#160c05!important;border:1px solid #6b4a22!important;border-radius:8px!important;padding:2px 1px 1px!important;min-width:0!important;width:auto!important;height:auto!important;box-shadow:none!important}' +
'body.bw2bar #res .ri{width:20px!important;height:20px!important;margin:0!important}body.bw2bar #res .ri img{width:100%!important;height:100%!important;object-fit:contain!important}' +
'body.bw2bar #res .rv{align-items:center!important;display:flex!important;flex-direction:column!important;min-width:0!important}' +
'body.bw2bar #res .rv span{font:800 11px/1.15 system-ui,-apple-system,sans-serif!important;color:#fff3d0!important;letter-spacing:0!important;white-space:nowrap!important}' +
'body.bw2bar #res .rv small{display:none!important}' +
'body.bw2bar #res .rc:nth-last-child(-n+2){border-color:#d9a43a!important;background:#3a2408!important}' +
/* барилгын цонх: бүтэн дэлгэц */
'body.bw2on #modal{background:#1c1209!important;align-items:stretch!important;justify-content:stretch!important}' +
'body.bw2on #modal .box{position:fixed!important;left:0!important;right:0!important;top:var(--bw2t,54px)!important;bottom:0!important;width:100%!important;max-width:none!important;height:auto!important;max-height:none!important;margin:0!important;border:0!important;border-image:none!important;border-radius:0!important;background:#2a1b0e!important;box-shadow:none!important;padding:0 0 env(safe-area-inset-bottom,0px)!important;display:flex!important;flex-direction:column!important;transform:none!important;overflow:hidden!important;animation:none!important}' +
'body.bw2on #modal .box:before,body.bw2on #modal .box:after{display:none!important;content:none!important}' +
'body.bw2on #modal .box>.x,body.bw2on #mback{display:none!important}' +
'body.bw2on #mbody{flex:1 1 auto!important;min-height:0!important;overflow-y:auto!important;overflow-x:hidden!important;padding:10px 10px 18px!important;background:none!important;-webkit-overflow-scrolling:touch}' +
'body.bw2on #mbody>h2{display:none!important}' +
'body.bw2on #mbody .card{border:1px solid #6b4a22!important;border-image:none!important;background:rgba(0,0,0,.28)!important;border-radius:12px!important;box-shadow:none!important;padding:10px!important;margin:0 0 10px!important;outline:0!important}' +
'body.bw2on #mbody .card::before,body.bw2on #mbody .card::after{display:none!important;content:none!important}' +
'body.bw2on #mbody h3.rb{background:none!important;border:0!important;border-image:none!important;color:#ffd770!important;font:800 15px system-ui,sans-serif!important;text-align:left!important;padding:0!important;margin:0 0 6px!important;height:auto!important;min-height:0!important;box-shadow:none!important;text-shadow:none!important}' +
'body.bw2on #mbody h3.rb::before,body.bw2on #mbody h3.rb::after{display:none!important;content:none!important}' +
'body.bw2on:not(.bw2info) #mbody .bw2-long{display:none!important}' +
'body.bw2on #mbody .bw2-hide{display:none!important}' +
'.bw2-hd{flex:none;display:flex;align-items:center;gap:10px;padding:7px 10px;background:linear-gradient(#5e3b1a,#3f2810);border-bottom:2px solid #d9a43a;box-shadow:0 3px 8px rgba(0,0,0,.6);position:relative;z-index:2}' +
'.bw2-bk{width:42px;height:42px;border-radius:50%;border:3px solid #c9a24a;background:radial-gradient(circle at 40% 35%,#4f74c4,#24407e);color:#ffd770;font:900 22px/1 sans-serif;flex:none;display:flex;align-items:center;justify-content:center;padding:0;cursor:pointer}' +
'.bw2-tt{flex:1;min-width:0;font:900 20px/1.15 Georgia,"Times New Roman",serif;color:#fff1c8;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;text-shadow:0 2px 3px #000}' +
'.bw2-lv{flex:none;font:700 14px system-ui,sans-serif;color:#ffd770;background:rgba(0,0,0,.35);border:1px solid #8a6420;border-radius:10px;padding:3px 9px}' +
'.bw2-ib{width:38px;height:38px;border-radius:50%;border:2px solid #c9a24a;background:#3a2410;color:#ffd770;font:900 19px/1 Georgia,serif;flex:none;padding:0;cursor:pointer}.bw2-ib.on{background:#ffd770;color:#3a2410}' +
/* сайжруулах карт */
'.bw2-up{border:1px solid #8a6420;border-radius:14px;background:rgba(0,0,0,.32);padding:12px;margin:0 0 10px;color:#fff1c8}' +
'.bw2-uh{display:flex;align-items:center;justify-content:center;gap:10px;font:900 18px system-ui,sans-serif;color:#ffd770;margin-bottom:10px}.bw2-uh i{font-style:normal;color:#9be07a}' +
'.bw2-nx{display:flex;align-items:stretch;gap:8px;margin-bottom:10px}.bw2-nx>div{flex:1;min-width:0;background:#160c05;border:1px solid #6b4a22;border-radius:10px;padding:7px 6px;text-align:center}' +
'.bw2-nx small{display:block;font:700 12px system-ui,sans-serif;color:#c9b58a}.bw2-nx b{display:block;font:900 17px/1.2 system-ui,sans-serif;color:#fff;overflow-wrap:anywhere}.bw2-nx b.g{color:#9be07a}.bw2-nx>i{flex:none;align-self:center;font:900 22px sans-serif;color:#ffd770;font-style:normal}' +
'.bw2-rq{display:flex;flex-wrap:wrap;gap:6px;justify-content:center;margin-bottom:10px}.bw2-rq img{height:18px;width:auto}.bw2-rq span{display:inline-flex;align-items:center;gap:5px;background:#160c05;border:1px solid #6b4a22;border-radius:16px;padding:5px 11px;font:800 14px system-ui,sans-serif;color:#fff1c8}.bw2-rq .y{color:#7dff5a}.bw2-rq .n{color:#ff6a5a}' +
'#mbody .bw2-go{position:relative!important;left:auto!important;top:auto!important;right:auto!important;bottom:auto!important;transform:none!important;margin:0!important;z-index:auto!important}.bw2-go{display:block;width:100%;border:0;border-radius:12px;padding:13px 8px;font:900 18px system-ui,sans-serif;color:#3a2208;background:linear-gradient(#ffe08a,#e0a82a);border-bottom:4px solid #9a6a10;cursor:pointer}.bw2-go.bw2-lk{background:linear-gradient(#6fa8ff,#2f5fb3);color:#fff;border-bottom-color:#1f3d7a}.bw2-go[disabled]{filter:grayscale(.8);opacity:.7}' +
'.bw2-mx{text-align:center;font:900 17px system-ui,sans-serif;color:#ffd770}' +
/* сургах дэлгэц дээрх хуарангийн жижиг түвшний товч */
'#trn .bw2-tu{margin-left:auto;flex:none;border:2px solid #c9a24a;border-radius:16px;background:#2f6b2a;color:#fff;font:800 13px system-ui,sans-serif;padding:5px 10px;cursor:pointer;white-space:nowrap}';
document.head.appendChild(css);
ok(function(){ document.body.classList.add('bw2bar'); });

/* ---------- сайжруулах карт ---------- */
function upGo(k){ ok(function(){ if(typeof W.upw5Open === 'function'){ try{ radClose(); }catch(e){} W.upw5Open(k); } else upgrade(k); }); }
W.bw2Up = upGo;
function upCardNew(k){
  var L = lv(k), mx = 0, g = S.upg && S.upg[k], blk = '', eff = null, c = 0;
  ok(function(){ mx = MAXB; }); ok(function(){ blk = upBlock(k) || ''; }); ok(function(){ c = upCost(k); });
  ok(function(){ if(typeof UPEFF !== 'undefined' && UPEFF[k]) eff = [UPEFF[k](L), UPEFF[k](L + 1)]; });
  if(L >= mx) return '<div class="bw2-up"><div class="bw2-mx">✔ Дээд түвшин (' + L + ')</div></div>';
  var h = '<div class="bw2-up"><div class="bw2-uh">Түвшин ' + L + ' <i>➜</i> ' + (L + 1) + '</div>';
  if(eff) h += '<div class="bw2-nx"><div><small>Одоо</small><b>' + esc(eff[0]) + '</b></div><i>›</i><div><small>Дараа</small><b class="g">' + esc(eff[1]) + '</b></div></div>';
  var rq = '<span>⏱ ' + esc(tt(upNeedS(k))) + '</span>';
  var gold = (S.res.gold || 0) >= c;
  if(blk){ var bt = String(blk), m = bt.match(/Гэр\S*\s*Lv\s*(\d+)/);
    rq += '<span class="n">' + (m ? '🏠 Гэр Lv ' + m[1] : '🔒 ' + esc(bt.replace(/^Эхлээд\s*/, ''))) + ' ✖</span>'; }
  rq += '<span class="' + (gold ? 'y' : 'n') + '">🪙 ' + esc(fmN(c)) + ' ' + (gold ? '✔' : '✖') + '</span>';
  var rr = {}; ok(function(){ rr = (typeof upNeedRes === 'function' && upNeedRes(k)) || {}; });
  [['wood', '🪵'], ['stone', '🪨']].forEach(function(x){ var need = +rr[x[0]] || 0; if(need <= 0) return; var have = (S.res[x[0]] || 0) >= need;
    var ic = ''; ok(function(){ ic = iconHTML(x[0], 18); }); rq += '<span class="' + (have ? 'y' : 'n') + '">' + (ic || x[1]) + ' ' + esc(fmN(need)) + ' ' + (have ? '✔' : '✖') + '</span>'; });
  h += '<div class="bw2-rq">' + rq + '</div>';
  if(blk) h += '<button class="bw2-go bw2-lk" onclick="openM(\'bld:ger\')">🏠 Гэр рүү ›</button>';
  else h += '<button class="bw2-go" onclick="bw2Up(\'' + k + '\')">⬆ Сайжруулах</button>';
  return h + '</div>';
}
function upNeedS(k){ var n = 0; ok(function(){ n = upNeed(k); }); return n; }
function fmN(v){ var r = ''; ok(function(){ r = f(v); }); return r || Math.floor(v || 0).toLocaleString('en-US'); }
ok(function(){
  var _uc = upCard;
  upCard = function(k, sh){
    if(RENDER && sh && k !== 'ger' && !(S.upg && S.upg[k])){ var h = ''; ok(function(){ h = upCardNew(k); }); if(h) return h; }
    return _uc.apply(this, arguments);
  };
});

/* ---------- цонхны толгой, бичиг цэгцлэх ---------- */
function chrome(on){
  var box = document.querySelector('#modal .box'), mb = document.getElementById('mbody'); if(!box || !mb) return;
  var hd = document.getElementById('bw2hd');
  if(!on){ if(hd) hd.remove(); return; }
  if(!hd){ hd = document.createElement('div'); hd.id = 'bw2hd'; hd.className = 'bw2-hd'; box.insertBefore(hd, mb); }
  else if(hd.nextSibling !== mb) box.insertBefore(hd, mb);
  var k = bk(), d = BUILD[k] || {}, L = lv(k);
  var longs = mb.querySelectorAll('.bw2-long').length;
  hd.innerHTML = '<button class="bw2-bk" onclick="closeM()" aria-label="Буцах">←</button><div class="bw2-tt">' + esc(d.n || '') + '</div>' +
    (L ? '<span class="bw2-lv">Түв. ' + L + '</span>' : '') +
    (longs ? '<button class="bw2-ib' + (document.body.classList.contains('bw2info') ? ' on' : '') + '" onclick="bw2Info()" aria-label="Мэдээлэл">i</button>' : '');
}
W.bw2Info = function(){ document.body.classList.toggle('bw2info'); ok(function(){ chrome(true); }); };
function tidy(){
  var mb = document.getElementById('mbody'); if(!mb) return;
  /* сайжруулах карт хамгийн доор (барилгын үндсэн ажил эхэнд) */
  var up = mb.querySelector('.bw2-up'); if(up && up.parentNode === mb && mb.lastElementChild !== up) mb.appendChild(up);
  /* Байрлал зөөх товч хасна */
  mb.querySelectorAll('button[onclick*="startMove("]').forEach(function(b){ b.classList.add('bw2-hide');
    var c = b.closest('.card'); if(c && c !== mb){ var vis = [].slice.call(c.querySelectorAll('button,input,select,img,canvas')).filter(function(x){ return !x.classList.contains('bw2-hide'); });
      var txt = (c.textContent || '').replace(b.textContent || '', '').trim(); if(!vis.length && txt.length < 2) c.classList.add('bw2-hide'); } });
  /* урт тайлбар ⓘ дотор */
  mb.querySelectorAll('.sm,p').forEach(function(e){ if(e.closest('.bw2-up')) return; if(e.querySelector('button,input,select,.wq-bar')) return;
    var t = (e.textContent || '').trim(); if(t.length > 70) e.classList.add('bw2-long'); });
  /* хоосон болсон картыг нууна */
  mb.querySelectorAll('.card').forEach(function(c){ if(c.querySelector('img,canvas,input,select,.wq-bar')) return;
    var vis = [].slice.call(c.querySelectorAll('button')).filter(function(x){ return !x.classList.contains('bw2-hide'); });
    if(vis.length) return;
    var t = c.textContent || '';
    [].slice.call(c.querySelectorAll('.bw2-long,.bw2-hide')).forEach(function(x){ t = t.replace(x.textContent || '', ''); });
    if(!t.trim()) c.classList.add(c.querySelector('.bw2-long') ? 'bw2-long' : 'bw2-hide'); });
}
function topVar(){ ok(function(){ var r = document.getElementById('res'); if(!r) return; var b = r.getBoundingClientRect(); if(b.height > 0) document.documentElement.style.setProperty('--bw2t', Math.round(b.bottom + 4) + 'px');
  var m = document.getElementById('modal'), z = m ? parseInt(getComputedStyle(m).zIndex, 10) || 8 : 8; r.style.setProperty('z-index', String(z + 1), 'important'); }); }
function apply(){
  var on = isB() && !off() && !document.body.classList.contains('sh2fs');
  var was = document.body.classList.contains('bw2on');
  document.body.classList.toggle('bw2on', !!on);
  if(!on){ if(was){ document.body.classList.remove('bw2info'); ok(function(){ var r = document.getElementById('res'); if(r) r.style.removeProperty('z-index'); }); } chrome(false); return; }
  topVar(); tidy(); chrome(true);
}
ok(function(){
  var _f = fillM;
  fillM = function(){
    RENDER = isB() ? 1 : 0;
    var r; try{ r = _f.apply(this, arguments); } finally { RENDER = 0; }
    ok(apply);
    return r;
  };
});
ok(function(){
  var _c = closeM;
  closeM = function(){ var r = _c.apply(this, arguments); ok(apply); return r; };
});
/* modal-ыг өөр замаар хаасан ч классыг цэвэрлэнэ */
setInterval(function(){ ok(function(){ var m = document.getElementById('modal'); var vis = m && getComputedStyle(m).display !== 'none';
  if(document.body.classList.contains('bw2on') && (!vis || !isB())) apply(); }); }, 700);

/* ---------- Цэргийн хуаран → шууд Цэрэг сургах ---------- */
var UPHU = 0;
function hureoOK(){ return lv('hureo') > 0 && !(S.sites && S.sites.hureo) && typeof campOpen === 'function'; }
ok(function(){
  var _om = openM;
  openM = function(k){
    if(k === 'bld:hureo' && !UPHU && hureoOK()){
      ok(function(){ radClose(); });
      ok(function(){ if(typeof cur !== 'undefined' && cur) closeM(); });
      var done = false; ok(function(){ campOpen('t_spr'); done = true; });
      if(done) return;
    }
    return _om.apply(this, arguments);
  };
});
/* сайжруулах цонхны «Очих» хуаран руу бол түвшний цонхыг нээнэ */
(function wrapGo(n){
  if(typeof W.upw5Go !== 'function'){ if(n < 40) setTimeout(function(){ wrapGo(n + 1); }, 500); return; }
  if(W.upw5Go.__bw2) return;
  var _g = W.upw5Go;
  W.upw5Go = function(x){ if(x === 'hureo' && hureoOK()){ ok(function(){ W.upw5Close(); }); upGo('hureo'); return; } return _g.apply(this, arguments); };
  W.upw5Go.__bw2 = 1;
})(0);
W.bw2HuUp = function(){
  ok(function(){ var b = document.querySelector('#trn .zbk'); if(b) b.click(); });
  setTimeout(function(){ if(typeof W.upw5Open === 'function') upGo('hureo'); else { UPHU = 1; ok(function(){ openM('bld:hureo'); }); UPHU = 0; } }, 60);
};
setInterval(function(){ ok(function(){
  var t = document.getElementById('trn'); if(!t || t.style.display === 'none') return;
  var h = t.querySelector('.zh'); if(!h || h.querySelector('.bw2-tu') || !hureoOK()) return;
  var L = lv('hureo'), mx = 99; ok(function(){ mx = MAXB; });
  var b = document.createElement('button'); b.className = 'bw2-tu'; b.type = 'button';
  b.textContent = L >= mx ? 'Хуаран ' + L : '⬆ Хуаран ' + (L + 1);
  b.onclick = function(e){ e.stopPropagation(); W.bw2HuUp(); };
  h.appendChild(b);
}); }, 500);

/* ---------- ТЕСТ хуудас: #bw2t — бүх барилгын цонхыг нээж шалгах товчнууд ---------- */
ok(function(){
  if(location.pathname.indexOf('/bal/') < 0 || location.hash.indexOf('bw2t') < 0) return;
  setTimeout(function(){ ok(function(){
    var p = document.createElement('div'); p.id = 'bw2dbg';
    p.style.cssText = 'position:fixed;left:4px;right:4px;bottom:4px;z-index:2147483000;display:flex;flex-wrap:wrap;gap:3px;background:rgba(0,0,0,.75);padding:4px;border-radius:8px;max-height:30vh;overflow:auto';
    var ks = Object.keys(BUILD);
    var h = '<button onclick="bw2Hide()">T</button><button onclick="bw2Lv()">Lv20</button><button onclick="bw2Ov()">Ov✕</button>';
    ks.forEach(function(k){ h += '<button onclick="openM(\'bld:' + k + '\')">' + esc(k) + '</button>'; });
    p.innerHTML = h; document.body.appendChild(p);
  }); }, 4000);
  W.bw2Lv = function(){ ok(function(){ Object.keys(BUILD).forEach(function(k){ if(!/^ger\d$/.test(k) && (S.bld[k] || 0) < 20) S.bld[k] = 20; }); S.res.gold = Math.max(S.res.gold || 0, 5e6); refresh(); }); };
  W.bw2Hide = function(){ var p = document.getElementById('bw2dbg'); if(!p) return; var c = p.dataset.c === '1'; p.dataset.c = c ? '' : '1';
    [].slice.call(p.children).forEach(function(b, i){ if(i) b.style.display = c ? '' : 'none'; }); p.style.right = c ? '4px' : 'auto'; };
  W.bw2Ov = function(){ [].slice.call(document.querySelectorAll('body *')).forEach(function(e){ if(e.children.length > 40) return; var t = e.textContent || '';
    if(t.indexOf('цагийн ашиг цугларна') >= 0 && getComputedStyle(e).position === 'fixed') e.style.display = 'none'; }); };
});
})();
