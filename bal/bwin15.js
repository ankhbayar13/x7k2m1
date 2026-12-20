/* bal/bwin11.js (bw2.js-ийн шинэ нэр, CDN кэшээс зайлсхийх) — Барилгын цонхны шинэ загвар (2026-12-20).
   1) Дээд талын нөөцийн самбар хуучнаараа (өөрчлөхгүй).
   2) Барилгын цонх (bld:*) бүтэн дэлгэцээр, хуучин хүрээгүй: нөөцийн самбар үргэлж дээр харагдана,
      хавтгай толгой (← буцах, нэр, түвшин, ⓘ), урт бичиг ⓘ дотор, «Байрлал зөөх» товч хасагдана
      (газрын зураг дээр барилгыг дарахад зөөх товч бий).
   3) Сайжруулах карт: Одоо → Дараа том тоогоор, хугацаа, түгжээ, нэг том товч.
   4) Цэргийн хуаран дарахад шууд «Цэрэг сургах» дэлгэц нээгдэнэ (Клан, Зэр зэвсэг, Нүүлгэх товчгүй);
      сургах дэлгэц өөрчлөгдөхгүй, хуарангийн түвшин газрын зураг дээрх ⬆ товчоор.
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
function isB(){ return typeof cur !== 'undefined' && cur && (String(cur).indexOf('bld:') === 0 || cur === 'orders' || (WKON && (cur === 'wk' || cur === 'wrk'))); }
var WKON = (function(){ try{ return localStorage.getItem('dxx_bw2wk') === '1' || (location.pathname.indexOf('/bal/') >= 0); }catch(e){ return false; } })();
function bk(){ return (cur === 'orders' || cur === 'wk' || cur === 'wrk') ? cur : String(cur).slice(4); }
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
/* барилгын цонх: бүтэн дэлгэц, Явган цэргийн талбайн өнгө (цайвар шаргал, хүрэн толгой, хөх/нил товч) */
'body.bw2on #modal{background:rgba(0,0,0,.35)!important;align-items:stretch!important;justify-content:stretch!important}' +
'body.bw2on #modal .box{position:fixed!important;left:0!important;right:0!important;top:var(--bw2t,54px)!important;bottom:0!important;width:100%!important;max-width:none!important;height:auto!important;max-height:none!important;margin:0!important;border:0!important;border-image:none!important;border-radius:0!important;background:linear-gradient(#e9dcc2,#d9c7a2)!important;box-shadow:none!important;padding:0 0 env(safe-area-inset-bottom,0px)!important;display:flex!important;flex-direction:column!important;transform:none!important;overflow:hidden!important;animation:none!important;color:#2a1c10!important;font-family:system-ui,-apple-system,sans-serif!important}' +
'body.bw2on #modal .box:before,body.bw2on #modal .box:after{display:none!important;content:none!important}' +
'body.bw2on #modal .box>.x,body.bw2on #mback{display:none!important}' +
'body.bw2on #modal #mbody{flex:1 1 auto!important;min-height:0!important;overflow-y:auto!important;overflow-x:hidden!important;padding:8px 10px 18px!important;background:none!important;-webkit-overflow-scrolling:touch}' +
'body.bw2on #modal #mbody>h2{display:none!important}' +
/* бичгийн өнгө: бараан; ногоон/улаан/шар тэмдэглэгээг цайвар дэвсгэрт тохируулна */
'body.bw2on #modal #mbody,body.bw2on #modal #mbody *{color:#2a1c10!important;text-shadow:none!important}' +
'body.bw2on #modal #mbody [style*="color:#8f"],body.bw2on #modal #mbody [style*="color:#9b"],body.bw2on #modal #mbody [style*="color:#7d"],body.bw2on #modal #mbody [style*="color:#6d"],body.bw2on #modal #mbody [style*="color:#9a"],body.bw2on #modal #mbody .wq-full,body.bw2on #modal #mbody .wq-lv.on{color:#1f7a1f!important}' +
'body.bw2on #modal #mbody [style*="color:#ff9"],body.bw2on #modal #mbody [style*="color:#ffb"],body.bw2on #modal #mbody [style*="color:#ff6"],body.bw2on #modal #mbody .wq-in.no b{color:#b3261e!important}' +
'body.bw2on #modal #mbody [style*="color:#ffd"],body.bw2on #modal #mbody .wq-ar{color:#9a6a10!important}' +
/* хуучин бараан дэвсгэртэй мөрүүдийг цайвар болгоно */
'body.bw2on #modal #mbody [style*="background:rgba(0,0,0"],body.bw2on #modal #mbody [style*="background: rgba(0, 0, 0"],body.bw2on #modal #mbody [style*="background:#1"],body.bw2on #modal #mbody [style*="background:#2"],body.bw2on #modal #mbody [style*="background:#3"],body.bw2on #modal #mbody [style*="background:#4"]{background:#efe4cc!important;border-color:#b08a4a!important}' +
/* самбар */
'body.bw2on #modal #mbody .card,body.bw2on #modal #mbody .wq{border:2px solid #b08a4a!important;border-image:none!important;background:#f6efe0!important;background-image:none!important;filter:none!important;opacity:1!important;border-radius:10px!important;box-shadow:none!important;padding:10px!important;margin:0 0 8px!important;outline:0!important}' +
'body.bw2on #modal #mbody .card::before,body.bw2on #modal #mbody .card::after{display:none!important;content:none!important}' +
'body.bw2on #modal #mbody h3{background:none!important;border:0!important;border-image:none!important;font:900 17px system-ui,sans-serif!important;text-align:left!important;padding:0!important;margin:0 0 6px!important;height:auto!important;min-height:0!important;box-shadow:none!important;width:auto!important}' +
'body.bw2on #modal #mbody h3::before,body.bw2on #modal #mbody h3::after{display:none!important;content:none!important}' +
'body.bw2on #modal #mbody .sm{font-weight:600}' +
/* товч: хөх, Алт/шууд — нил ягаан */
'body.bw2on #modal #mbody button,body.bw2on #modal #mbody .btn{background:linear-gradient(#4f7fd0,#24519a)!important;border:2px solid #1b3a70!important;border-image:none!important;border-radius:10px!important;box-shadow:0 2px 0 #12284f!important;font-weight:800!important}' +
'body.bw2on #modal #mbody button,body.bw2on #modal #mbody button *,body.bw2on #modal #mbody .btn,body.bw2on #modal #mbody .btn *{color:#fff!important}' +
'body.bw2on #modal #mbody button[onclick*="Gold("],body.bw2on #modal #mbody button[onclick*="upRush"],body.bw2on #modal #mbody button[onclick*="Alt"],body.bw2on #modal #mbody .wq-sp.alt{background:linear-gradient(#8a5ad8,#5a2f9e)!important;border-color:#3e1f70!important}' +
'body.bw2on #modal #mbody button:disabled,body.bw2on #modal #mbody .btn:disabled{background:#b9ad98!important;border-color:#9a8f7a!important;box-shadow:none!important;opacity:.85}' +
/* цехийн жижиг сонголтууд цайвар */
'body.bw2on #modal #mbody .wq-c,body.bw2on #modal #mbody .wq-sp,body.bw2on #modal #mbody .wq-i{background:#efe4cc!important;border:2px solid #b08a4a!important;box-shadow:none!important}' +
'body.bw2on #modal #mbody .wq-c *,body.bw2on #modal #mbody .wq-sp *,body.bw2on #modal #mbody .wq-c,body.bw2on #modal #mbody .wq-sp,body.bw2on #modal #mbody .wq-i{color:#2a1c10!important}' +
'body.bw2on #modal #mbody .wq-c.on{background:#fff6dc!important;border-color:#2fa89a!important;box-shadow:0 0 0 2px rgba(47,168,154,.35)!important}' +
'body.bw2on #modal #mbody .wq-pic{background:#efe4cc!important;border-color:#b08a4a!important}' +
'body.bw2on #modal #mbody .wq-bar{background:#5a4a3a!important;border-color:#3a2a1c!important}body.bw2on #modal #mbody .wq-bar span{color:#fff!important;text-shadow:0 1px 2px #000!important}' +
'body.bw2on #modal #mbody .wq-info{border-top-color:#b08a4a!important}' +
'body.bw2on:not(.bw2info) #modal #mbody .bw2-long{display:none!important}' +
'body.bw2on #modal #mbody .bw2-hide{display:none!important}' +
/* цех: том зургийг хасаж, орц ➜ гарц нэг мөрөнд жижиг, ижил хэмжээтэй дүрсээр */
'body.bw2on #modal #mbody .wq-pic{display:none!important}' +
'body.bw2on #modal #mbody .wq-top{justify-content:center!important;margin:0 34px!important;min-height:40px}' +
'body.bw2on #modal #mbody .wq-rc,body.bw2on #modal #mbody .wq-cost{justify-content:center!important;font:800 20px system-ui,sans-serif!important;gap:6px!important}' +
'body.bw2on #modal #mbody .wq-rc img,body.bw2on #modal #mbody .wq-cost img,body.bw2on #modal #mbody .wq-ir img{width:28px!important;height:28px!important;max-width:28px!important;max-height:28px!important;object-fit:contain!important;vertical-align:middle;image-rendering:auto}' +
'body.bw2on #modal #mbody .wq-rc canvas,body.bw2on #modal #mbody .wq-cost canvas{width:28px!important;height:28px!important}' +
/* Ажилчид цонх: цайвар, авсаархан */
'body.bw2on #modal #mbody .w2root{background:none!important;padding:0!important;margin:0!important}' +
'body.bw2on #modal #mbody .w2root .sm{background:transparent!important;border:0!important;box-shadow:none!important;color:#6b5636!important}' +
'body.bw2on #modal #mbody .w2-top{border:2px solid #b08a4a!important;border-image:none!important;background:#f6efe0!important;box-shadow:none!important;border-radius:10px!important;padding:8px!important;margin:0 0 8px!important;display:flex!important;flex-wrap:wrap!important;align-items:center!important;gap:6px!important}' +
'body.bw2on #modal #mbody .w2-big{display:flex!important;align-items:center!important;gap:6px!important;background:#efe4cc;border:2px solid #b08a4a;border-radius:8px;padding:3px 10px!important;margin:0!important}' +
'body.bw2on #modal #mbody .w2-big img{width:28px!important;height:28px!important}body.bw2on #modal #mbody .w2-big b{font:900 18px system-ui,sans-serif!important;display:inline!important}body.bw2on #modal #mbody .w2-big span{font:700 12px system-ui,sans-serif!important;margin-left:4px}' +
'body.bw2on #modal #mbody .w2-mini{display:flex!important;gap:6px!important;margin:0!important;flex:1;min-width:0}' +
'body.bw2on #modal #mbody .w2-mini>div{flex:1;background:#efe4cc!important;border:2px solid #b08a4a!important;border-radius:8px!important;padding:3px 2px!important;text-align:center;box-shadow:none!important;border-image:none!important}' +
'body.bw2on #modal #mbody .w2-mini b{font:900 16px system-ui,sans-serif!important;display:block}body.bw2on #modal #mbody .w2-mini span{font:700 11px system-ui,sans-serif!important}' +
'body.bw2on #modal #mbody .w2-bar,body.bw2on #modal #mbody .w2-cap{display:none!important}' +
'body.bw2on #modal #mbody .w2-h{display:flex;align-items:center;gap:8px;margin:10px 2px 6px!important;background:none!important;border:0!important}body.bw2on #modal #mbody .w2-h i{display:none!important}body.bw2on #modal #mbody .w2-h span{font:900 16px system-ui,sans-serif!important;background:none!important;padding:0!important}' +
'body.bw2on #modal #mbody .w2-p,body.bw2on #modal #mbody .w2-wb .card{border:2px solid #b08a4a!important;border-image:none!important;background:#f6efe0!important;border-radius:10px!important;padding:6px 8px!important;margin:0 0 6px!important;box-shadow:none!important}' +
'body.bw2on #modal #mbody .w2-wb .wk-sum{display:none!important}' +
'body.bw2on #modal #mbody .wk-r{gap:8px!important}body.bw2on #modal #mbody .wk-i{width:46px!important;height:40px!important}body.bw2on #modal #mbody .wk-i img{max-width:46px!important;max-height:40px!important}' +
'body.bw2on #modal #mbody .wk-m b{font:800 15px system-ui,sans-serif!important}body.bw2on #modal #mbody .wk-p img{width:18px!important;height:18px!important}' +
'body.bw2on #modal #mbody .wk-c button{width:36px!important;height:36px!important;min-width:0!important;padding:0!important;font:900 20px system-ui,sans-serif!important}' +
'body.bw2on #modal #mbody .w2-wb .btn{border-image:none!important;min-width:0!important;padding:10px 16px!important}' +
'body.bw2on #modal #mbody .w2-av{width:44px!important;height:44px!important;overflow:hidden;border-radius:50%;flex:none}body.bw2on #modal #mbody .w2-av img{width:44px!important;height:44px!important}' +
'body.bw2on #modal #mbody .w2-tg em{background:#efe4cc!important;border:1px solid #b08a4a!important}body.bw2on #modal #mbody .w2-st{background:#efe4cc!important;border:1px solid #b08a4a!important}' +
'body.bw2on #modal #mbody .w2-tip{background:#f6efe0!important;border:2px solid #b08a4a!important;border-image:none!important;border-radius:10px!important}' +
/* толгой */
'.bw2-hd{flex:none;display:flex;align-items:center;gap:10px;padding:8px 10px 6px;background:#4a3826;color:#fff;position:relative;z-index:2}' +
'.bw2-bk{width:42px;height:42px;border-radius:50%;border:3px solid #c9a24a;background:radial-gradient(circle at 40% 35%,#4f74c4,#24407e);color:#ffd770;font:900 22px/1 sans-serif;flex:none;display:flex;align-items:center;justify-content:center;padding:0;cursor:pointer}' +
'.bw2-tt{flex:1;min-width:0;font:900 20px/1.15 Georgia,"Times New Roman",serif;color:#fff;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}' +
'.bw2-lv{flex:none;font:400 14px system-ui,sans-serif;color:#fff;opacity:.75}' +
'.bw2-ib{width:38px;height:38px;border-radius:50%;border:2px solid #c9a24a;background:#5a4a3a;color:#fff;font:900 19px/1 Georgia,serif;flex:none;padding:0;cursor:pointer}.bw2-ib.on{background:#c9a24a;color:#2a1c10}' +
/* сайжруулах карт */
'.bw2-up{border:2px solid #b08a4a;border-radius:10px;background:#f6efe0;padding:10px;margin:0 0 8px;color:#2a1c10}' +
'.bw2-uh{display:flex;align-items:center;justify-content:center;gap:10px;font:900 19px system-ui,sans-serif;color:#2a1c10;margin-bottom:8px}.bw2-uh i{font-style:normal;color:#9a6a10}' +
'.bw2-nx{display:flex;align-items:stretch;gap:8px;margin-bottom:8px}.bw2-nx>div{flex:1;min-width:0;background:#efe4cc;border:2px solid #b08a4a;border-radius:8px;padding:6px;text-align:center}' +
'body.bw2on #modal #mbody .bw2-nx small{display:block;font:700 12px system-ui,sans-serif;color:#6a5236!important}.bw2-nx b{display:block;font:900 17px/1.2 system-ui,sans-serif;overflow-wrap:anywhere}body.bw2on #modal #mbody .bw2-nx b.g{color:#1f7a1f!important}.bw2-nx>i{flex:none;align-self:center;font:900 22px sans-serif;font-style:normal}' +
'.bw2-rq{display:flex;flex-wrap:wrap;gap:6px;justify-content:center;margin-bottom:10px}.bw2-rq img{height:18px;width:auto}.bw2-rq span{display:inline-flex;align-items:center;gap:5px;background:#efe4cc;border:2px solid #b08a4a;border-radius:8px;padding:5px 10px;font:800 14px system-ui,sans-serif}body.bw2on #modal #mbody .bw2-rq .y{color:#1f7a1f!important}body.bw2on #modal #mbody .bw2-rq .n{color:#b3261e!important}' +
'#mbody .bw2-go{position:relative!important;left:auto!important;top:auto!important;right:auto!important;bottom:auto!important;transform:none!important;margin:0!important;z-index:auto!important;display:block;width:100%;padding:12px 8px!important;font:900 19px system-ui,sans-serif!important;border-radius:12px!important}' +
'.bw2-mx{text-align:center;font:900 17px system-ui,sans-serif}' +
/* сургах дэлгэц дээрх хуарангийн жижиг түвшний товч */
'#trn .bw2-tu{margin-left:auto;flex:none;border:2px solid #c9a24a;border-radius:16px;background:#2f6b2a;color:#fff;font:800 13px system-ui,sans-serif;padding:5px 10px;cursor:pointer;white-space:nowrap}';
document.head.appendChild(css);
/* нөөцийн самбарыг хуучнаар нь үлдээнэ (эзэн 2026-12-20): bw2bar класс нэмэхгүй */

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
  var k = bk(), d = BUILD[k] || ({wk: {n: 'Ажилчид'}, wrk: {n: 'Ажилчид'}})[k] || {}, L = (k === 'wk' || k === 'wrk') ? 0 : lv(k);
  var longs = mb.querySelectorAll('.bw2-long').length;
  hd.innerHTML = '<button class="bw2-bk" onclick="closeM()" aria-label="Буцах">←</button><div class="bw2-tt">' + esc(d.n || '') + '</div>' +
    (L ? '<span class="bw2-lv">Түв. ' + L + '</span>' : '') +
    (longs ? '<button class="bw2-ib' + (document.body.classList.contains('bw2info') ? ' on' : '') + '" onclick="bw2Info()" aria-label="Мэдээлэл">i</button>' : '');
}
W.bw2Info = function(){ document.body.classList.toggle('bw2info'); ok(function(){ chrome(true); }); };
function tidy(){
  var mb = document.getElementById('mbody'); if(!mb) return;
  /* сайжруулах карт хамгийн доор (барилгын үндсэн ажил эхэнд) */
  if(cur === 'orders' && !mb.querySelector('.bw2-up') && lv('orders') > 0){ var uh = ''; ok(function(){ uh = upCardNew('orders'); }); if(uh) mb.insertAdjacentHTML('beforeend', uh); }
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
    if(k === 'bld:orders' && lv('orders') > 0 && !(S.sites && S.sites.orders) && !(S.upg && S.upg.orders)) k = 'orders';
    if(k === 'bld:hureo' && !UPHU && hureoOK()){
      ok(function(){ radClose(); });
      ok(function(){ if(typeof cur !== 'undefined' && cur) closeM(); });
      var done = false; ok(function(){ W.bw2TrnOpen && W.bw2TrnOpen(); campOpen('t_spr'); done = true; });
      if(done) return;
    }
    return _om.call(this, k);
  };
});
/* сайжруулах цонхны «Очих» хуаран руу бол түвшний цонхыг нээнэ */
(function wrapGo(n){
  if(typeof W.upw5Go !== 'function'){ if(n < 40) setTimeout(function(){ wrapGo(n + 1); }, 500); return; }
  if(W.upw5Go.__bw2) return;
  var _g = W.upw5Go;
  W.upw5Go = function(x){ if((x === 'hureo' && hureoOK()) || (x === 'orders' && lv('orders') > 0)){ ok(function(){ W.upw5Close(); }); upGo(x); return; } return _g.apply(this, arguments); };
  W.upw5Go.__bw2 = 1;
})(0);
W.bw2HuUp = function(){
  ok(function(){ var b = document.querySelector('#trn .zbk'); if(b) b.click(); });
  setTimeout(function(){ if(typeof W.upw5Open === 'function') upGo('hureo'); else { UPHU = 1; ok(function(){ openM('bld:hureo'); }); UPHU = 0; } }, 60);
};
/* сургах дэлгэцэнд товч нэмэхгүй (толгой эвдэрдэг байсан). Хуарангийн түвшинг газрын зураг дээрх ⬆ товчоор нэмнэ. */
ok(function(){ document.querySelectorAll('#trn .bw2-tu').forEach(function(b){ b.remove(); }); });

/* ---------- сургах дэлгэц: шатны мөрийг гүйлгэсэн байрлал хадгална ---------- */
(function(){
  var SL = 0, last = null;
  document.addEventListener('scroll', function(e){ var t = e.target; if(t && t.classList && t.classList.contains('ztr') && t.closest && t.closest('#trn')) SL = t.scrollLeft; }, true);
  function fix(){ var r = document.querySelector('#trn .ztr'); if(!r || r === last) return; last = r;
    if(SL > 0) r.scrollLeft = SL;
    var on = r.querySelector('.zon'); if(on){ var a = on.offsetLeft, b = a + on.offsetWidth;
      if(a < r.scrollLeft) r.scrollLeft = a - 4; else if(b > r.scrollLeft + r.clientWidth) r.scrollLeft = b - r.clientWidth + 4; }
    SL = r.scrollLeft; }
  try{ new MutationObserver(function(){ ok(fix); }).observe(document.body, {childList: true, subtree: true}); }catch(e){}
  W.bw2TrnOpen = function(){ SL = 0; };
})();

/* ---------- сургах дэлгэц: «Мэдээлэл» товч харагдах цонх гаргана (өмнө нь мэдэгдэл дэлгэцийн ард гарч харагддаггүй байв) ---------- */
(function(){
  var st = document.createElement('style');
  st.textContent = '#bw2ti{position:fixed;inset:0;z-index:100001;background:rgba(0,0,0,.45);display:flex;align-items:center;justify-content:center;padding:20px}' +
    '#bw2ti>div{background:#f6efe0;border:2px solid #b08a4a;border-radius:12px;max-width:360px;width:100%;padding:14px 14px 12px;color:#2a1c10;font:600 15px/1.4 system-ui,sans-serif;text-align:center}' +
    '#bw2ti h3{margin:0 0 6px;font:900 19px system-ui,sans-serif}#bw2ti p{margin:6px 0}#bw2ti button{margin-top:10px;width:100%;border:2px solid #1b3a70;border-radius:10px;background:linear-gradient(#4f7fd0,#24519a);color:#fff;font:800 17px system-ui,sans-serif;padding:10px}';
  document.head.appendChild(st);
  function show(){
    var t = document.getElementById('trn'); if(!t) return false;
    var c = t.querySelector('.znc'), h = c && c.querySelector('h3'), d = c && c.querySelector('p'), z = c && c.querySelector('.zst');
    var o = document.getElementById('bw2ti'); if(o) o.remove();
    o = document.createElement('div'); o.id = 'bw2ti';
    o.innerHTML = '<div><h3></h3><p class="a"></p><p class="b"></p><p>I–X шат. Шат ахих тусам хүч өснө. Хуарангийн түвшин ахихад шинэ шат нээгдэнэ.</p><button type="button">Ойлголоо</button></div>';
    var hn = ''; if(h){ [].slice.call(h.childNodes).forEach(function(n){ if(n.nodeType === 3) hn += n.textContent; }); var em = h.querySelector('em'); hn = hn.trim() + (em ? ' ' + em.textContent.trim() : ''); }
    o.querySelector('h3').textContent = hn || 'Цэрэг';
    o.querySelector('.a').textContent = d ? d.textContent : '';
    o.querySelector('.b').textContent = z ? z.textContent : '';
    o.addEventListener('click', function(e){ if(e.target === o || e.target.tagName === 'BUTTON') o.remove(); });
    document.body.appendChild(o); return true;
  }
  function wrap(n){ if(typeof W.trnInfo !== 'function'){ if(n < 40) setTimeout(function(){ wrap(n + 1); }, 500); return; }
    if(W.trnInfo.__bw2) return; var _t = W.trnInfo;
    W.trnInfo = function(){ var okk = false; ok(function(){ okk = show(); }); if(!okk) return _t.apply(this, arguments); };
    W.trnInfo.__bw2 = 1; }
  wrap(0);
})();

/* ---------- ТЕСТ хуудас: #bw2t — бүх барилгын цонхыг нээж шалгах товчнууд ---------- */
ok(function(){
  if(location.pathname.indexOf('/bal/') < 0 || location.hash.indexOf('bw2t') < 0) return;
  setTimeout(function(){ ok(function(){
    var p = document.createElement('div'); p.id = 'bw2dbg';
    p.style.cssText = 'position:fixed;left:4px;right:4px;bottom:4px;z-index:2147483000;display:flex;flex-wrap:wrap;gap:3px;background:rgba(0,0,0,.75);padding:4px;border-radius:8px;max-height:30vh;overflow:auto';
    var ks = Object.keys(BUILD);
    var h = '<button onclick="bw2Hide()">T</button><button onclick="bw2Lv()">Lv20</button><button onclick="bw2Ov()">Ov✕</button><button onclick="openM(\'wk\')">wk</button>';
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

/* ---------- «📊 Миний бонус» товчийг цэснээс нуух (код хэвээр; буцаах: localStorage dxx_bonusbtn=1) ---------- */
(function(){
  try{ if(localStorage.getItem('dxx_bonusbtn') === '1') return; }catch(e){}
  var st = document.createElement('style');
  st.textContent = '[onclick*="openM(\'bonus\')"]{display:none!important}';
  document.head.appendChild(st);
  function strip(n){
    try{
      if(typeof MENU === 'undefined'){ if(n < 40) setTimeout(function(){ strip(n + 1); }, 500); return; }
      MENU.forEach(function(g){ if(g && g.i) g.i = g.i.filter(function(it){ return !(it && String(it[2]).indexOf("openM('bonus')") >= 0); }); });
    }catch(e){}
  }
  strip(0);
})();
