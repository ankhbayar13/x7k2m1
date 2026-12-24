/* mskin.js — Цэс ба түүнээс нээгддэг цонхнууд Судалгаатай нэг загвартай (2026-12-24): дугуй буцах товч, улаан гарчиг (hf/hb/ttl, back),
   хөдөлгөөнгүй дэвсгэр зураг, алтан хүрээтэй карт (pan), алтан товч (btn/btx). Зөвхөн харагдац: агуулга, функц хэвээр. body.mfs үед л үйлчилнэ.
   Шинэ цонх нэмэхдээ түлхүүрийг KY-д, хүсвэл гарчгийг T-д, дэвсгэрийг B-д нэмнэ. */
(function(){
  var KY=/^(menu|cloud|zasag|hural|sup|patrol|mail|gd|bonus|world|fam|rbox|herem)$/, u=function(n){ return 'url(hf/hb/'+n+'.webp?v=1)'; }, G='Georgia,"Times New Roman",serif', I='Inter,system-ui,sans-serif', M='body.mfs #modal ';
  var T={menu:'Цэс',cloud:'Cloud'}, B={menu:'khan',cloud:'khan',zasag:'quest',hural:'friend',sup:'war',patrol:'treasure',mail:'mail',gd:'quest',bonus:'stat',world:'war',fam:'life',rbox:'treasure',herem:'build'};
  var css=document.createElement('style'); css.id='mskincss'; css.textContent=[
  'html body.mfs #modal{background:linear-gradient(#0f0804d9,#0f0804b8 40%,#0f0804d9),var(--mbg,url(rts/bg_khan.webp?v=1)) center/cover no-repeat #160b04!important}',
  'html '+M+'.box{position:fixed!important;left:0!important;right:0!important;top:env(safe-area-inset-top,0px)!important;bottom:0!important;width:100%!important;max-width:560px!important;height:auto!important;max-height:none!important;margin:0 auto!important;border:0!important;border-image:none!important;border-radius:0!important;background:none!important;box-shadow:none!important;box-sizing:border-box!important;padding:0 12px calc(20px + env(safe-area-inset-bottom,0px))!important;transform:none!important}',
  M+'.box:before,'+M+'.box:after{display:none!important}', M+'.box>.x,'+M+'#mback,'+M+'.bkb{display:none!important}', M+'#mbody>h2:first-of-type{display:none!important}',
  M+'.mh{position:sticky;top:0;z-index:6;height:80px;margin:0 -12px;background:linear-gradient(#0f0804f2 70%,#0f080400);display:none}body.mfs #modal .mh{display:block}#modal .mh{display:none}',
  M+'.mh button{position:absolute;left:10px;top:7px;width:62px;height:62px;padding:0;border:0;background:'+u('back')+' center/100% 100% no-repeat;filter:drop-shadow(0 3px 5px #000b);z-index:1;touch-action:manipulation}',
  M+'.mh span{position:absolute;left:36px;top:10px;width:240px;height:56px;padding:0 48px 3px 46px;box-sizing:border-box;display:flex;align-items:center;white-space:nowrap;font:700 25px/1 '+G+';color:#f8d58a;text-shadow:0 2px 2px #000;background:'+u('ttl')+' center/100% 100% no-repeat}',
  M+'.mh em{position:absolute;right:14px;top:27px;font:800 17px/24px '+I+';color:#ffe08a;text-shadow:0 1px 2px #000}',
  M+'.card{border-style:solid!important;border-width:16px!important;border-image:'+u('pan')+' 84 fill/24px/0 stretch!important;background:none!important;border-radius:0!important;box-shadow:none!important;padding:6px 7px!important;margin:0 0 9px!important;color:#f3e6c8}',
  M+'.card h3{background:none!important;border:0!important;border-bottom:1px solid #c99a4a66!important;border-image:none!important;display:block!important;width:auto!important;height:auto!important;min-height:0!important;margin:0 0 9px!important;padding:0 0 7px!important;text-align:left!important;font:700 19px/1.2 '+G+'!important;color:#f8d58a!important;text-shadow:0 2px 2px #000!important}', M+'.card h3:before,'+M+'.card h3:after{display:none!important}',
  M+'#mbody .btn:not(.red){border:0!important;border-image:none!important;border-radius:0!important;box-shadow:none!important;background:'+u('btn')+' center/100% 100% no-repeat!important;color:#2e1704!important;text-shadow:0 1px 0 #ffe9a888!important;font-family:'+I+'!important;font-weight:800!important;min-height:44px;padding-left:18px!important;padding-right:18px!important}',
  M+'#mbody .btn:not(.red):disabled{background-image:'+u('btx')+'!important;color:#f1e4c6!important;text-shadow:0 1px 2px #000!important;opacity:.85}'
  ].join('\n'); document.head.appendChild(css);
  var ok=function(f){ try{ return f(); }catch(e){} };
  function back(){ var b=document.querySelector('#mbody .bkb:not([onclick*="mBk"])'); if(b){ b.click(); return; } /* цонхны өөрийн дотоод «Буцах» (Заавар г.м.) */ if(W().length) return mBk(); if(cur!=='menu'&&MBACK===1){ window.__mret=1; try{ openM('menu'); } finally{ window.__mret=0; } return; } closeM(); }
  function W(){ return (window.MH||[]).filter(function(k){ return k!=='menu'; }); }
  function set(){ ok(function(){ var on=KY.test(cur||''), bx=document.querySelector('#modal .box'), h=bx.querySelector('.mh'); document.body.classList.toggle('mfs',on); if(!on) return;
    if(!h){ h=document.createElement('div'); h.className='mh'; h.innerHTML='<button type="button" aria-label="Буцах"></button><span></span><em></em>'; h.firstChild.onclick=back; bx.insertBefore(h,bx.firstChild); }
    document.getElementById('modal').style.setProperty('--mbg','url(rts/bg_'+(B[cur]||'khan')+'.webp?v=1)');
    var h2=document.querySelector('#mbody>h2'), t=T[cur]||(h2?h2.textContent:'').replace(/[^\p{L}\p{N}\s.,/·:%()-]/gu,'').replace(/\s+/g,' ').trim(), m=t.match(/^(.*?)\s+(\d+\s*\/\s*\d+)$/), sp=h.children[1];
    var n=m?m[1]:t; if(sp.textContent!==n){ sp.textContent=n; sp.style.fontSize=''; var c=set.c||(set.c=document.createElement('canvas').getContext('2d')); c.font='700 25px '+G; var w=c.measureText(n).width; if(w>120) sp.style.fontSize=Math.max(14,Math.floor(25*120/w))+'px'; }
    var r=m?m[2]:''; if(h.children[2].textContent!==r) h.children[2].textContent=r; }); }
  var _f=fillM; fillM=function(){ var r=_f.apply(this,arguments); set(); return r; };
  var _c=closeM; closeM=function(){ var r=_c.apply(this,arguments); set(); return r; };
})();
