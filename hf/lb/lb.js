/* Тулааны самбар (хэвтээ): 1) «Баатраа сонго» = доод нимгэн зурвас  2) боссын нэр дээд улаан самбарт  3) ур чадварын нэр бүтэн.
   Тулааны дүрэмд нөлөөлөхгүй — зөвхөн харагдац. Босоо дэлгэцэд хуучнаараа. */
(function(){
  const P='#btl.lb ', V='?v=1', im=n=>'url(hf/lb/'+n+'.webp'+V+')';
  const css=`
#btl.lb #btpan{position:absolute!important;left:8px;right:8px;bottom:5px;height:92px;padding:0!important;border:0!important;background:none!important;display:grid!important;grid-template-columns:96px minmax(0,1fr) 186px;grid-template-rows:44px 44px;gap:3px 8px;align-items:center}
#btl.lb #btpan #bmatch{display:none!important}#btl.lb #bact{display:contents!important}
#btl.lb #bthd{position:absolute;left:104px;right:194px;top:-41px;display:flex;justify-content:center!important;gap:10px;align-items:center;height:22px;pointer-events:none}
#btl.lb #bthd span{font:800 15px/1 MnA,Alegreya,Georgia,serif;color:#ffe9b0;text-shadow:0 1px 2px #000,0 0 6px #000}#btl.lb #bthd small{display:none}
#btl.lb #bthd b{font:800 13px/18px system-ui,sans-serif;padding:0 10px;border-radius:10px;background:#1c0d04e6;border:1.5px solid #d99b35;color:#ffd77a}#btl.lb #bthd b.ok{color:#b6f59a}
#btl.lb #btray{grid-area:1/2/3/3;height:113px!important;box-sizing:border-box!important;align-self:end;display:flex!important;align-items:flex-start;gap:2px;padding:8px 58px 0!important;margin:0;overflow-x:auto;overflow-y:hidden;scrollbar-width:none;background:${im('u_bar')} 0 100%/100% 92px no-repeat}#btl.lb #btray::-webkit-scrollbar{display:none}
#btl.lb #btray::before,#btl.lb #btray::after{content:"";flex:1}
#btl.lb .bc{position:relative;flex:none;width:64px!important;min-width:64px!important;height:78px!important;min-height:0!important;padding:0!important;margin:0;border:0!important;background:none!important;box-shadow:none!important;display:block;text-align:center;opacity:1!important;overflow:visible}
#btl.lb .bc::before{content:"";position:absolute;left:4px;top:-3px;width:56px;height:56px;background:${im('ring')} center/100% 100%;z-index:2;filter:grayscale(.75) brightness(.72)}#btl.lb .bc.on::before{filter:drop-shadow(0 0 6px #ffc93c)}
#btl.lb .bc img:not(.emj){position:absolute;left:12px;top:5px;width:40px!important;height:40px!important;max-width:none!important;max-height:none!important;border-radius:50%;object-fit:cover;object-position:50% 20%;filter:brightness(.62) saturate(.7);z-index:1;margin:0;border:0}#btl.lb .bc.on img:not(.emj){filter:none}
#btl.lb .bc>b{position:absolute;left:-4px;right:-4px;top:51px;font:800 12px/13px MnA,Alegreya,Georgia,serif!important;color:#c9b58a;white-space:nowrap;text-shadow:0 1px 2px #000}#btl.lb .bc.on>b{color:#fff1c8}
#btl.lb .bc>span{position:absolute;left:-6px;right:-6px;top:64px;font:700 10px/12px system-ui,sans-serif!important;color:#c9a65c;white-space:nowrap}#btl.lb .bc.on>span{color:#ffd24a}#btl.lb .bc>span .emj{width:10px!important;height:10px!important;vertical-align:-1px}
#btl.lb .bc .bn{left:auto;right:3px;top:-5px;width:19px;height:19px;border-radius:50%;background:radial-gradient(#4db455,#1c5a24);border:1.5px solid #ffe08a;font:800 11px/16px system-ui,sans-serif;color:#fff;z-index:3;padding:0;text-align:center;font-style:normal;position:absolute}
#btl.lb #btpan button{min-height:0!important;border:0!important;border-radius:0!important;box-shadow:none!important;padding:0!important;margin:0;font:800 13px/1 MnA,Alegreya,Georgia,serif!important;color:#ffe9bd;text-shadow:0 1px 2px #000;animation:none}
#btl.lb #bexit,#btl.lb #bq{width:88px;height:46px;background:${im('t0')} center/100% 100% no-repeat!important}#btl.lb #bq{grid-area:1/1}#btl.lb #bexit{grid-area:2/1}#btl.lb #bq .emj{width:11px!important;height:13px!important;vertical-align:-2px}
#btl.lb #bstart{grid-area:1/3/3/4;width:186px;height:52px;background:${im('go')} center/100% 100% no-repeat!important;font-size:24px!important;color:#ffd77a!important;text-transform:none;text-shadow:0 2px 2px #1c2c00,0 0 6px #0008!important}#btl.lb #bstart .emj{display:none}#btl.lb #bstart.off{filter:grayscale(1) brightness(.7);font-size:16px!important}#btl.lb #bstart.rdy{animation:lbg 1.5s ease-in-out infinite!important}@keyframes lbg{50%{filter:brightness(1.18) drop-shadow(0 0 9px #ffcf5a)}}
#btl.lb~#bossui .bb,#btl.lb #bossui .bb{left:auto!important;right:calc(50% - 212px)!important;top:56px!important;transform:none!important;width:auto!important;padding:2px 9px 3px!important;border-width:1.5px!important;background:#1c0d04e0!important}#btl.lb #bossui .bb b,#btl.lb #bossui .bb .bh{display:none!important}#btl.lb #bossui .bb small{display:block;font:700 10px/13px system-ui,sans-serif!important;color:#ffb48a;white-space:nowrap}
#btl.lb #bossui .bsk{top:100px!important}
#btl.lb #bu-rn .lbc{display:inline-block;width:13px;height:11px;margin-right:3px;vertical-align:-1px;fill:#ffd24a}
#btl.lb .bu-sks{bottom:13px!important}#btl.lb .bu-sk small{white-space:normal!important;overflow:visible!important;text-overflow:clip!important;display:block!important;height:19px;font-size:8.5px!important;line-height:9.5px!important;margin:1px -1px 0!important}
`;
  const st=document.createElement('style');st.id='lbcss';st.textContent=css;document.head.appendChild(st);
  const L=()=>document.getElementById('btl'), wide=()=>!!(BT&&BT.W>BT.H*1.25);
  const tag=()=>{const e=L();if(e)e.classList.toggle('lb',wide()&&!(BT.e&&BT.e.hbf));};
  /* сонгох үед баатрууд, дайсан доод зурвасны дээр бүтэн харагдана (эхлэхэд goSpread буцааж байрлуулна) */
  const lift=()=>{const B=BT;if(!B||!B.wait||!L()||!L().classList.contains('lb'))return;const U=B.units;if(!U.length)return;const top=B.H*.43,bot=B.H*.70,ys=U.map(u=>u.hy),a=Math.min(...ys),b=Math.max(...ys);if(b<=bot+1)return;
    U.forEach(u=>{u.hy=top+(b>a?(u.hy-a)/(b-a):.5)*(bot-top);u.y=u.hy;});};
  const _r=btRedeploy;btRedeploy=function(){const r=_r.apply(this,arguments);try{tag();lift();}catch(e){}return r;};
  const _t=btTray;btTray=function(){try{tag();}catch(e){}return _t.apply(this,arguments);};
  const CR='<svg class="lbc" viewBox="0 0 24 20"><path d="M1 4l6 5 5-8 5 8 6-5-3 15H4z"/></svg>';
  /* товчлуур дээрх «Хурц цох…» → бүтэн нэр */
  const full=()=>{document.querySelectorAll('#bu-sks .bu-sk small').forEach(e=>{const t=e.textContent;if(t.slice(-1)!=='…')return;const i=+e.parentNode.dataset.i,a=t.slice(0,-1);
    for(const u of BT.units){if(u.side||!u.id)continue;const x=heroSkills(u.id).find(k=>k.i===i&&k.n.indexOf(a)===0);if(x){e.textContent=x.n;return;}}});};
  const _d=btDraw;btDraw=function(){const r=_d.apply(this,arguments);try{const e=L();if(e&&e.classList.contains('lb'))full();const n=e&&e.classList.contains('lb')&&document.getElementById('bu-rn');
      if(n&&BT.e&&typeof BT.e.back==='string'&&BT.e.back.indexOf('cmap:')===0){const p=String(BT.e.n||''),b=p.indexOf('БОСС')>=0,t=(b?p.split('БОСС · ')[1]:p.split(': ').pop())||p,s=t.replace(/ \([^)]*\)/,'');
        if(n._t!==s||!n.firstChild||n.textContent!==s){n._t=s;n.innerHTML=(b?CR:'')+s.replace(/</g,'&lt;');n.style.fontSize=s.length>13?'9px':'';}}}catch(x){}return r;};
})();
