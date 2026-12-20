/* bal/clh.js — Кланы тусламжийг ажиллуулах. ЗӨВХӨН /bal/ тест хуудсанд (post.js).
   Өмнө нь кланы хүсэлтүүд зөвхөн Клан → Тусламж хуудсыг нээхэд ачаалагддаг байсан тул гишүүд хүсэлт байгааг мэддэггүй байв.
   1) Кланд байвал 60 секунд тутам (апп нээлттэй үед) хүсэлтүүдийг уншина.
   2) Туслах хүсэлт байвал тосгоны дэлгэц дээр «🤝 Туслах ×n» товч гарна: нэг дарахад бүгдэд тусална (хуучин aliHelpDo).
   3) Хүсэлт гаргасан тоглогчийн хурдасгах цонхонд «Тусламж n/дээд» явц харагдаж, ирсэн тусламжийг шууд хугацаандаа тооцно (хуучин aliHelpSync).
      4) Нэг хүсэлтэд хамгийн ихдээ 5 гишүүн тусална (MX).
   Firebase-ийн дүрэм өөрчлөгдөхгүй: хуучин cxh/{c}/r/{uid} бичлэгийг ашиглана. Унтраах: localStorage dxx_clhoff=1. */
(function(){
'use strict';
var W = window;
if(W.__clh5) return; W.__clh5 = 1;
function off(){ try{ return localStorage.getItem('dxx_clhoff') === '1'; }catch(e){ return false; } }
function ok(fn){ try{ return fn(); }catch(e){ try{ console.warn('[clh5]', e); }catch(x){} } }
function inClan(){ try{ return S && S.clan != null && S.clan >= 0 && ckOn() && CL.uid; }catch(e){ return false; } }
var L = [], T = 0, busy = 0, MX = 5;
function mxOf(r){ return Math.min(MX, (r && r.mx) || 10); }
function valid(r){ try{ return aliHvalid(r); }catch(e){ return r && r.t && Date.now() - r.t < 12 * 3600e3 && Array.isArray(r.h); } }
function openList(){ var me = CL.uid; return L.filter(function(r){ return valid(r) && r.id !== me && r.h.indexOf(me) < 0 && r.h.length < mxOf(r); }); }
function mine(){ var me = CL.uid; return L.find(function(r){ return r.id === me && valid(r); }) || null; }
async function load(force){ if(off() || !inClan() || document.hidden) return; var now = Date.now(); if(!force && now - T < 55000) return; T = now;
  try{ L = await ALD.list(['cxh', 'c' + S.clan, 'r'], 80) || []; L.forEach(function(x){ x.mx = mxOf(x); }); }catch(e){ return; }
  ok(function(){ if(typeof ALI !== 'undefined' && ALI.k === S.clan){ ALI.hp = L.slice(); ALI.hpT = now; } });
  draw(); try{ if(mine()) aliHelpSync(); }catch(e){} }
function draw(){ var b = document.getElementById('clh5b'), n = 0;
  ok(function(){ if(!off() && inClan()) n = openList().length; });
  var hide = !n || (typeof cur !== 'undefined' && cur);
  if(hide){ if(b) b.style.display = 'none'; return; }
  if(!b){ b = document.createElement('button'); b.id = 'clh5b'; b.onclick = function(e){ e.stopPropagation(); W.clh5All(); }; document.body.appendChild(b); }
  b.innerHTML = '🤝 Туслах <b>×' + n + '</b>'; b.style.display = 'flex'; }
W.clh5All = async function(){ if(busy || !inClan()) return; var a = openList(); if(!a.length) return; busy = 1; var nn = 0;
  for(var i = 0; i < a.length; i++){ try{ if(await aliHelpDo(a[i].id, true)){ nn++; if(a[i].h.indexOf(CL.uid) < 0) a[i].h.push(CL.uid); } }catch(e){} }
  busy = 0; if(nn){ try{ say('🤝 ' + nn + ' гишүүнд тусаллаа'); sfx('ok'); }catch(e){} try{ aliLog('help', S.prof.name || '', nn); }catch(e){} }
  else { try{ say('Тусалж чадсангүй'); sfx('err'); }catch(e){} }
  draw(); load(true); };
/* хүсэгчийн хурдасгах цонхонд явц харуулна */
ok(function(){ var o = W.spd5Panel; if(typeof o !== 'function') return;
  W.spd5Panel = function(k){ var h = o.apply(this, arguments); if(!h || off()) return h;
    return ok(function(){ var q = aliMe().rq; if(!q || q.jk !== 'b:' + k) return h; var r = mine(), got = r ? r.h.length : (q.ap || 0), mx = r ? mxOf(r) : MX;
      var row = '<div class="spd5-r"><span class="spd5-ic" style="font-size:26px">🤝</span><div><b>Кланаас тусламж ирж байна</b><div class="sm">' + got + ' / ' + mx + ' гишүүн тусалсан. Тусламж бүр хугацааг богиносгоно.</div></div><button class="sh2-ub" onclick="clh5Check()">Шалгах</button></div>';
      var i = h.indexOf('<div class="spd5-ft">'); return i < 0 ? h + row : h.slice(0, i) + '<div class="spd5-bx">' + row + '</div>' + h.slice(i); }) || h; }; });
W.clh5Check = async function(){ await load(true); try{ await aliHelpSync(); }catch(e){} try{ if(W.upw5Open && document.getElementById('upw5')){ var q = aliMe().rq; if(q) W.upw5Open(q.jk.slice(2)); } }catch(e){} try{ fillM(); }catch(e){} };
/* хүсэлт гаргасны дараа жагсаалтыг шинэчилнэ */
ok(function(){ var o = W.aliHelpAsk; if(typeof o !== 'function') return; W.aliHelpAsk = async function(){ var r = await o.apply(this, arguments);
  try{ var q = aliMe().rq; if(q && !off()) await ALD.set(['cxh', 'c' + S.clan, 'r', CL.uid], {mx: MX}, true); }catch(e){}
  load(true); return r; }; });
/* хуучин хүсэлт ч 5-аас олон тусламж авахгүй: жагсаалтад дээд тоог 5 болгоно */
ok(function(){ var o = W.aliLoad; if(typeof o !== 'function') return; W.aliLoad = async function(){ var r = await o.apply(this, arguments); try{ if(!off() && typeof ALI !== 'undefined' && ALI.hp) ALI.hp.forEach(function(x){ x.mx = mxOf(x); }); }catch(e){} return r; }; });
setInterval(function(){ load(false); }, 5000);
setInterval(draw, 1000);
setTimeout(function(){ load(true); }, 4000);
document.addEventListener('visibilitychange', function(){ if(!document.hidden) load(true); });
ok(function(){ var st = document.createElement('style'); st.id = 'clh5css';
  st.textContent = '#clh5b{position:fixed;left:10px;bottom:calc(env(safe-area-inset-bottom,0px) + 230px);z-index:60;display:none;align-items:center;gap:6px;border:2px solid #ffd770;border-radius:22px;background:linear-gradient(#6fd6c4,#2a9d8f);color:#fff;font:bold 15px sans-serif;padding:8px 14px;box-shadow:0 3px 10px #0009;animation:clh5p 1.6s ease-in-out infinite}'
    + '#clh5b b{color:#ffe9a0}@keyframes clh5p{0%,100%{transform:scale(1)}50%{transform:scale(1.07)}}';
  document.head.appendChild(st); });
})();
