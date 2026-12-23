/* Тулааны самбар (хэвтээ): 1) «Баатраа сонго» = доод нимгэн зурвас  2) боссын нэр дээд улаан самбарт  3) ур чадварын нэр бүтэн.
   Тулааны дүрэмд нөлөөлөхгүй — зөвхөн харагдац. Босоо дэлгэцэд хуучнаараа. */
(function(){
  const P='#btl.lb ', V='?v=1', im=n=>'url(hf/lb/'+n+'.webp'+V+')';
  const css=`
#btl.lb #btpan{position:absolute!important;left:8px;right:8px;bottom:5px;height:92px;padding:0!important;border:0!important;background:none!important;display:grid!important;grid-template-columns:96px minmax(0,1fr) 186px;grid-template-rows:44px 44px;gap:3px 8px;align-items:center}
#btl.lb #btpan #bmatch{display:none!important}#btl.lb #bact{display:contents!important}
#btl.lb #bthd{position:absolute;left:0;right:0;bottom:var(--hb,120px);display:flex;justify-content:center!important;gap:10px;align-items:center;height:22px;pointer-events:none}
#btl.lb #bthd span{font:800 15px/1 MnA,Alegreya,Georgia,serif;color:#ffe9b0;text-shadow:0 1px 2px #000,0 0 6px #000}#btl.lb #bthd small{display:none}
#btl.lb #bthd b{font:800 13px/18px system-ui,sans-serif;padding:0 10px;border-radius:10px;background:#1c0d04e6;border:1.5px solid #d99b35;color:#ffd77a}#btl.lb #bthd b.ok{color:#b6f59a}
#btl.lb #btray{position:absolute!important;grid-area:auto!important;left:var(--tl)!important;right:auto!important;top:auto!important;bottom:0!important;width:var(--tw)!important;max-width:none!important;height:calc(var(--sw)*1.288 + 8px)!important;box-sizing:border-box!important;display:flex!important;align-items:flex-end;gap:0;padding:0!important;margin:0;border:0;background:none;overflow-x:auto;overflow-y:hidden;scrollbar-width:none;scroll-snap-type:x mandatory}#btl.lb #btray::-webkit-scrollbar{display:none}
#btl.lb #btray .bc,#btl.lb .lbe{position:relative;flex:none;width:var(--sw)!important;min-width:0!important;max-width:none!important;height:calc(var(--sw)*1.288)!important;min-height:0!important;padding:0!important;margin:0!important;border:0!important;border-radius:0!important;background:none!important;box-shadow:none!important;display:block;opacity:1!important;overflow:visible;scroll-snap-align:start;filter:none!important;transform:none!important}
#btl.lb .bc::before,#btl.lb .lbe::before{content:"";position:absolute;inset:0;background:${im('s0')} 0 0/100% 100% no-repeat;z-index:3;pointer-events:none}#btl.lb .bc.on::before{background-image:${im('s1')}}
#btl.lb .lbp{position:absolute;left:5%;right:5%;top:4%;bottom:9%;z-index:1;background:var(--h) 50% 3%/auto 178% no-repeat,radial-gradient(circle at 50% 35%,#5a3a20,#1a0d06);filter:brightness(.55) saturate(.6)}#btl.lb .bc.on .lbp{filter:none;background:var(--h) 50% 3%/auto 178% no-repeat,radial-gradient(circle at 50% 35%,#a8702c,#2a1408)}#btl.lb .lbe .lbp{background:#140a05cc;filter:none}
#btl.lb .bc img:not(.emj){display:none!important}
#btl.lb .bc>b{position:absolute;left:5%;right:5%;bottom:17%;z-index:2;padding:10px 0 3px;background:linear-gradient(transparent,#120803e6 60%);font:800 calc(var(--sw)*.155)/1 MnA,Alegreya,Georgia,serif!important;color:#d9c7a0;text-align:center;white-space:nowrap;text-shadow:0 1px 2px #000}#btl.lb .bc.on>b{color:#fff1c8}
#btl.lb .bc>span{position:absolute;left:20%;right:20%;bottom:2.5%;height:13%;z-index:4;display:flex;align-items:center;justify-content:center;gap:2px;font:800 calc(var(--sw)*.128)/1 system-ui,sans-serif!important;color:#e0c48a;white-space:nowrap;letter-spacing:0}#btl.lb .bc.on>span{color:#ffd95e}#btl.lb .bc>span .emj{width:calc(var(--sw)*.12)!important;height:calc(var(--sw)*.12)!important;flex:none;margin:0}#btl.lb .bc.rq>span .emj{display:none}#btl.lb .bc.rq>span{font-size:calc(var(--sw)*.108)!important}
#btl.lb .bc .bn{display:none!important}
#btl.lb #btpan .lbc1,#btl.lb #btpan .lbc2{position:absolute;grid-area:auto;bottom:calc(var(--sw)*.075);width:calc(var(--sw)*.495);height:calc(var(--sw)*1.185);z-index:2;padding:0}#btl.lb #btpan .lbc1{left:calc(var(--tl) - var(--sw)*.49);background:${im('cl')} 0 0/100% 100% no-repeat!important}#btl.lb #btpan .lbc2{left:calc(var(--tl) + var(--tw) - var(--sw)*.005);background:${im('cr')} 0 0/100% 100% no-repeat!important}#btl.lb #btpan .no{filter:brightness(.72) saturate(.7)}
#btl.lb #btpan button{min-height:0!important;border:0!important;border-radius:0!important;box-shadow:none!important;padding:0!important;margin:0;font:800 13px/1 MnA,Alegreya,Georgia,serif!important;color:#ffe9bd;text-shadow:0 1px 2px #000;animation:none}
#btl.lb #bexit,#btl.lb #bq{width:88px;height:46px;background:${im('t0')} center/100% 100% no-repeat!important}#btl.lb #bq{grid-area:1/1}#btl.lb #bexit{grid-area:2/1}#btl.lb #bq .emj{width:11px!important;height:13px!important;vertical-align:-2px}
#btl.lb #bstart{grid-area:1/3/3/4;width:186px;height:52px;background:${im('go')} center/100% 100% no-repeat!important;font-size:24px!important;color:#ffd77a!important;text-transform:none;text-shadow:0 2px 2px #1c2c00,0 0 6px #0008!important}#btl.lb #bstart .emj{display:none}#btl.lb #bstart.off{filter:grayscale(1) brightness(.7);font-size:16px!important}#btl.lb #bstart.rdy{animation:lbg 1.5s ease-in-out infinite!important}@keyframes lbg{50%{filter:brightness(1.18) drop-shadow(0 0 9px #ffcf5a)}}
#btl.lb~#bossui .bb,#btl.lb #bossui .bb{left:calc(50% + 214px)!important;right:auto!important;top:14px!important;transform:none!important;width:auto!important;padding:2px 9px 3px!important;border-width:1.5px!important;background:#1c0d04e0!important}#btl.lb #bossui .bb b,#btl.lb #bossui .bb .bh{display:none!important}#btl.lb #bossui .bb small{display:block;font:700 10px/13px system-ui,sans-serif!important;color:#ffb48a;white-space:nowrap}
#btl.lb #bossui .bsk{top:100px!important}
#btl.lb.cmp #bres .br2-tb button:first-child{display:none!important}#btl.lb.cmp #bres .br3-av{display:none!important}#btl.lb.cmp #bres .br3-rb{width:270px!important;margin:0 auto!important}#btl.lb.cmp #bres .br2-hd{justify-content:center!important;height:88px!important}
#btl.lb.cmp #bres .br2-tb{justify-content:center!important;gap:10px!important;margin:0 auto!important;width:auto!important}#btl.lb.cmp #bres .br2-tb button{flex:none!important;width:158px!important;height:56px!important;padding:0!important;margin:0!important;border:0!important;border-radius:0!important;background:${im('t0')} center/100% 100% no-repeat!important;font:800 14px/1 MnA,Alegreya,Georgia,serif!important;color:#e9d3a0!important;text-shadow:0 1px 2px #000!important;white-space:nowrap}#btl.lb.cmp #bres .br2-tb button.on{background-image:${im('t1')}!important;color:#3a1c02!important;text-shadow:0 1px 0 #ffe9a0!important;filter:drop-shadow(0 0 7px #ffb93a99)}#btl.lb.cmp #bres .br2-tb button img{display:none!important}
#btl.lb.cmp #bres .br2-bx{width:auto!important;max-width:none!important;align-self:stretch!important;margin:0!important;padding:6px 0 0!important;border:0!important;background:none!important;box-shadow:none!important;overflow:visible!important;display:flex;align-items:center;justify-content:center}#btl.lb.cmp #bres .br2-bx::before,#btl.lb.cmp #bres .br2-bx::after{display:none!important}#btl.lb.cmp #bres .br3-in{width:auto!important;max-width:none!important;height:auto!important;max-height:none!important;margin:0!important;padding:0!important;overflow:visible!important;background:none!important;border:0!important;flex:none}
#btl.lb.cmp .lbd{display:flex;justify-content:center;gap:9px;--sw:88px}#btl.lb.cmp .lbk{position:relative;flex:none;width:var(--sw);height:calc(var(--sw)*1.288);margin-bottom:12px}#btl.lb.cmp .lbk::before{content:"";position:absolute;inset:0;background:${im('s0')} 0 0/100% 100% no-repeat;z-index:3}#btl.lb.cmp .lbk.top::before{background-image:${im('s1')};filter:drop-shadow(0 0 8px #ffc93c)}#btl.lb.cmp .lbk .lbp{filter:none;background:var(--h) 50% 3%/auto 178% no-repeat,radial-gradient(circle at 50% 35%,#a8702c,#2a1408)}
#btl.lb.cmp .lbk>b{position:absolute;left:5%;right:5%;bottom:17%;z-index:2;padding:12px 0 3px;background:linear-gradient(transparent,#120803e6 60%);font:800 14px/1 MnA,Alegreya,Georgia,serif;color:#fff1c8;text-shadow:0 1px 2px #000;white-space:nowrap}#btl.lb.cmp .lbk>span{position:absolute;left:20%;right:20%;bottom:2.5%;height:13%;z-index:4;display:flex;align-items:center;justify-content:center;font:800 13px/1 system-ui,sans-serif;color:#ffd95e}
#btl.lb.cmp .lbk>u{position:absolute;left:3px;right:3px;bottom:-11px;height:7px;border-radius:4px;background:#120803;border:1px solid #a8782e;overflow:hidden}#btl.lb.cmp .lbk>u s{display:block;height:100%;background:linear-gradient(#ffe07a,#e08a1c)}#btl.lb.cmp .lbk>u.k2 s{background:linear-gradient(#ff8a72,#c42e20)}#btl.lb.cmp #bres .br2-ls{margin-top:3px;font-size:12px}
#btl.lb.cmp #bres #brc{width:214px!important;min-width:0!important;max-width:none!important;flex:none!important;height:54px!important;min-height:0!important;margin:0 auto!important;padding:0 0 3px!important;border:0!important;border-radius:0!important;box-shadow:none!important;background:${im('go')} center/100% 100% no-repeat!important;font:800 20px/1 MnA,Alegreya,Georgia,serif!important;color:#ffe08a!important;text-shadow:0 2px 2px #1c2c00,0 0 6px #0008!important}#btl.lb.cmp #bres #brc::before,#btl.lb.cmp #bres #brc::after{display:none!important}#btl.lb.cmp #bres #brc:active{filter:brightness(1.2)}
#btl.lb #bu-rn .lbc{display:inline-block;width:13px;height:11px;margin-right:3px;vertical-align:-1px;fill:#ffd24a}
#btl.lb .bu-sks{bottom:13px!important}#btl.lb .bu-sk small{white-space:normal!important;overflow:visible!important;text-overflow:clip!important;display:block!important;height:19px;font-size:8.5px!important;line-height:9.5px!important;margin:1px -1px 0!important}
`;
  const st=document.createElement('style');st.id='lbcss';st.textContent=css;document.head.appendChild(st);
  const L=()=>document.getElementById('btl'), wide=()=>!!(BT&&BT.W>BT.H*1.25);
  const tag=()=>{const e=L();if(e)e.classList.toggle('lb',wide()&&!(BT.e&&BT.e.hbf));};
  /* ТОГТМОЛ БАЙРЛАЛ (сонголт, тулаан хоёуланд): урд 1 · дунд 2 · ард 2. Дайсан толин тусгал. Харваачид ард талын байрнаас эхэлж авна. */
  const FP=[[.395,.61],[.255,.52],[.295,.705],[.115,.52],[.155,.705],[.05,.61],[.2,.61]];
  const lift=()=>{const B=BT;if(!B||!L()||!L().classList.contains('lb'))return;[0,1].forEach(sd=>{const free=[0,1,2,3,4,5,6],own=B.units.filter(u=>(u.side?1:0)===sd&&!u.sup),ar=own.filter(u=>u.type==='archer'),ot=own.filter(u=>u.type!=='archer');
    const put=(u,o)=>{const i=o.find(k=>free.includes(k));if(i==null)return;free.splice(free.indexOf(i),1);const x=B.W*(sd?1-FP[i][0]:FP[i][0]),y=B.H*FP[i][1];u.hx=x;u.hy=y;if(B.wait&&!B.vs){u.x=u.sx=x;u.y=u.sy=y;}};
    ar.forEach(u=>put(u,[3,4,2,1,0,5,6]));ot.forEach(u=>put(u,[0,1,2,3,4,5,6]));});};
  const _r=btRedeploy;btRedeploy=function(){const r=_r.apply(this,arguments);try{tag();lift();}catch(e){}return r;};
  /* баатрын 5 нүд + хоёр талын гүйлгэх сум */
  let SX=0,SB=null;
  const slots=()=>{const e=L(),pn=document.getElementById('btpan'),t=document.getElementById('btray');if(!e||!e.classList.contains('lb')||!pn||!t)return;
    const pw=pn.clientWidth,sw=Math.floor(Math.max(54,Math.min(80,(pw-96-186-14)/6))*10)/10,tw=sw*5,mid=(96+pw-186)/2;
    pn.style.setProperty('--sw',sw+'px');pn.style.setProperty('--hb',(e.clientHeight-5-86)+'px');pn.style.setProperty('--tw',tw+'px');pn.style.setProperty('--tl',(mid-tw/2)+'px');
    const cs=[...t.querySelectorAll('.bc')];
    cs.forEach(c=>{const m=/btPick\('([^']+)'\)/.exec(c.getAttribute('onclick')||'');if(!m)return;const d=document.createElement('i');d.className='lbp';d.style.setProperty('--h','url(hf/'+m[1]+'.webp)');c.prepend(d);c.classList.toggle('rq',m[1]===BT.req);});
    for(let i=cs.length;i<5;i++){const d=document.createElement('div');d.className='lbe';d.innerHTML='<i class="lbp"></i>';t.appendChild(d);}
    const st=()=>{const a=pn.querySelector('.lbc1'),b=pn.querySelector('.lbc2');if(!a||!b)return;SX=t.scrollLeft;a.classList.toggle('no',SX<4);b.classList.toggle('no',SX>t.scrollWidth-t.clientWidth-4);};
    if(!pn.querySelector('.lbc1'))[['lbc1',-1,'Өмнөх'],['lbc2',1,'Дараах']].forEach(x=>{const k=document.createElement('button');k.className=x[0];k.setAttribute('aria-label',x[2]);k.onclick=()=>{const q=document.getElementById('btray');if(q)q.scrollBy({left:x[1]*parseFloat(pn.style.getPropertyValue('--sw'))*3,behavior:'smooth'});};pn.appendChild(k);});
    if(SB!==BT){SB=BT;SX=0;}t.scrollLeft=SX;t.onscroll=st;st();};
  const _t=btTray;btTray=function(){try{tag();}catch(e){}const r=_t.apply(this,arguments);try{slots();}catch(e){}return r;};
  const _g=goSpread;goSpread=function(){const r=_g.apply(this,arguments);try{lift();}catch(e){}return r;};
  /* хөл доорх эргэлддэг цагираг (манайх цэнхэр, дайсан улаан) + толгой дээр: нэр → [элемент][цус] */
  const I={},pic=(k,u)=>{let i=I[k];if(!i){i=I[k]=new Image();i.src=u;}return i.complete&&i.naturalWidth?i:null;};
  window.lbOn=()=>{const e=L();return !!(e&&BT&&e.classList.contains('lb'));};
  window.lbRing=function(c,u,t){if(u.hp<=0||u.sup)return;const m=pic(u.side?'r':'b','hf/lb/'+(u.side?'rr':'rb')+'.webp'+V);if(!m)return;
    const r=49;c.save();c.translate(u.x,u.y);c.scale(1,.4);c.rotate((u.side?-1:1)*t*.9);c.drawImage(m,-r,-r,r*2,r*2);c.restore();};
  window.lbHead=function(c,u){if(u.hp<=0||u.sup||u.tk)return;const k=window.uEl&&window.uEl(u),e=k&&pic('el'+k,'hf/sq/el_'+k+'.webp?v=1'),W=66,E=k?21:0,x=u.x-(W+E-4)/2,y=u.y-STDH-1;
    c.save();c.globalAlpha=1;if(!(window.hbBar&&window.hbBar(c,u,x+E-4,y,W))){c.fillStyle='#000';c.fillRect(x+E,y-7,W-8,6);c.fillStyle=u.side?'#d9382c':'#6fd04a';c.fillRect(x+E+1,y-6,(W-10)*Math.max(0,u.hp/u.max),4);}
    if(e)c.drawImage(e,x,y-17,22,22);
    if(u.name){c.font='bold 11px sans-serif';c.textAlign='center';c.textBaseline='alphabetic';c.lineJoin='round';c.lineWidth=3;c.strokeStyle='#000';c.strokeText(u.name,u.x+E/2,y-15);c.fillStyle=u.side?'#ffb0a0':'#ffe9b0';c.fillText(u.name,u.x+E/2,y-15);}
    c.restore();};
  /* Түүхэн аяны дүн: зөвхөн өгсөн / авсан хохирол (шагнал авдраас), ногоон товч */
  const cmp=()=>window.lbOn()&&BT.e&&String(BT.e.back||'').indexOf('cmap:')===0;
  const cards=()=>{try{const q=document.querySelector('#bres .br3-in'),R=BT.br;if(!cmp()||!q||!R||!R.tab)return;const k=R.tab===1?'dd':'tk',mx=Math.max(0,...R.heroes.map(h=>h[k]));
    q.innerHTML='<div class="lbd">'+R.heroes.map(h=>{const v=h[k],n=(HEROES.find(x=>x.id===h.id)||{n:h.id}).n.split(' ')[0];return '<div class="lbk'+(mx&&v===mx?' top':'')+'"><i class="lbp" style="--h:url(hf/'+h.id+'.webp)"></i><b>'+n+'</b><span>'+String(v).replace(/\B(?=(\d{3})+(?!\d))/g,',')+'</span><u class="k'+R.tab+'"><s style="width:'+(mx?Math.round(v/mx*100):0)+'%"></s></u></div>';}).join('')+'</div>'+(R.loss?'<div class="br2-ls">Цэрэг алдсан: '+R.loss+'</div>':'');}catch(e){}};
  const _ts=window.brTabSet;window.brTabSet=function(i){const r=_ts.call(this,cmp()&&i===0?1:i);cards();return r;};
  const _au=window.brAutoSet;window.brAutoSet=function(){const r=_au.apply(this,arguments);cards();return r;};
  const _bf=btFinish;btFinish=function(){const r=_bf.apply(this,arguments);try{const e=L();if(cmp()&&BT.br){e.classList.add('cmp');window.brTabSet(1);}}catch(e){}return r;};
  const CR='<svg class="lbc" viewBox="0 0 24 20"><path d="M1 4l6 5 5-8 5 8 6-5-3 15H4z"/></svg>';
  /* товчлуур дээрх «Хурц цох…» → бүтэн нэр */
  const full=()=>{document.querySelectorAll('#bu-sks .bu-sk small').forEach(e=>{const t=e.textContent;if(t.slice(-1)!=='…')return;const i=+e.parentNode.dataset.i,a=t.slice(0,-1);
    for(const u of BT.units){if(u.side||!u.id)continue;const x=heroSkills(u.id).find(k=>k.i===i&&k.n.indexOf(a)===0);if(x){e.textContent=x.n;return;}}});};
  const _d=btDraw;btDraw=function(){const r=_d.apply(this,arguments);try{const e=L();if(e&&e.classList.contains('lb'))full();const n=e&&e.classList.contains('lb')&&document.getElementById('bu-rn');
      if(n&&BT.e&&typeof BT.e.back==='string'&&BT.e.back.indexOf('cmap:')===0){const p=String(BT.e.n||''),b=p.indexOf('БОСС')>=0,t=(b?p.split('БОСС · ')[1]:p.split(': ').pop())||p,s=t.replace(/ \([^)]*\)/,'');
        if(n._t!==s||!n.firstChild||n.textContent!==s){n._t=s;n.innerHTML=(b?CR:'')+s.replace(/</g,'&lt;');n.style.fontSize=s.length>13?'9px':'';}}}catch(x){}return r;};
})();
