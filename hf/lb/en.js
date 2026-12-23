/* Монгол аймгийн шинэ цэрэг (явган, харваач, бөө) ба 1–3-р бүлгийн босс. Кадр: [өргөн, өндөр, хөлийн төв, x] */
(function(){
  const M={"f":{"h":260,"s":250,"f":[[154,251,87,0],[152,252,78,158],[171,237,76,314],[156,260,78,489],[279,217,188,649],[150,250,84,932],[215,191,36,1086],[277,66,138,1305]]},"a":{"h":258,"s":250,"f":[[146,247,70,0],[153,246,72,150],[163,241,92,307],[173,258,102,474],[180,253,104,651],[136,250,51,835],[205,222,32,975],[260,79,130,1184]]},"s":{"h":253,"s":250,"f":[[142,251,68,0],[156,249,74,146],[140,246,70,306],[146,253,66,450],[212,243,131,600],[123,250,52,816],[202,228,35,943],[273,90,136,1149]]},"b1":{"h":282,"s":270,"f":[[220,270,112,0],[216,268,102,224],[214,282,92,444],[255,251,156,662],[169,270,83,921],[259,94,130,1094]]},"b2":{"h":298,"s":270,"f":[[197,269,89,0],[198,277,84,201],[207,298,98,403],[277,250,159,614],[166,270,82,895],[266,112,133,1065]]},"b3":{"h":293,"s":270,"f":[[200,276,105,0],[176,269,80,204],[193,293,98,384],[263,252,158,581],[167,270,92,848],[259,114,130,1019]]}};
  const LD={},OK={};
  function one(k,key,cb){if(LD[k]){return OK[k]&&cb&&cb();}LD[k]=1;const m=M[k],im=new Image();
    im.onload=()=>{const fr=m.f.map(q=>{const hw=Math.max(q[2],q[0]-q[2]),c=document.createElement('canvas');c.width=hw*2;c.height=q[1];c.getContext('2d').drawImage(im,q[3],m.h-q[1],q[0],q[1],hw-q[2],0,q[0],q[1]);return {img:c,iw:c.width,ih:q[1]};});
      const b=m.f.length===6,set=(a,l)=>l.forEach((i,j)=>{SPR['be_'+key+'_'+a+j]=fr[i];}),st=b?4:5;
      set('idle',[st,st]);set('walk',[0,1]);set('run',[0,1]);set('atk',b?[2,2,3,4]:[2,3,4,5]);set('hit',[st]);set('die',b?[5,5]:[6,7]);set('win',[st]);set('blk',[st]);
      const H=m.s/(b?1.16:1.05);BEN[key]={idle:2,walk:2,run:2,atk:4,hit:1,die:2,win:1,blk:1,ih:H,H:H,W:fr[st].iw,fh:H};OK[k]=1;cb&&cb();};
    im.onerror=()=>{LD[k]=0;};im.src='hf/lb/en_'+k+'.webp?v=1';}
  window.lbEnSt=function(cb){let n=0;['f','a','s'].forEach(k=>one(k,'xst'+k,()=>{if(++n===3)cb();}));};
  const ch=()=>{const e=BT&&BT.e;return e&&typeof e.back==='string'&&e.back.indexOf('cmap:')===0&&/БОСС/.test(e.n||'')?+e.back.slice(5):-1;};
  /* боссыг бэлтгэл дээр шууд таниулна (тулаан эхлэхэд бодит код яг энэ нэгжийг босс болгодог: хамгийн их цустай нь) */
  window.lbBoss=function(){if(ch()<0)return null;let b=BT.units.find(u=>u.boss||u.lbB);if(b)return b;const E=BT.units.filter(u=>u.side&&!u.sup&&u.hp>0);if(!E.length)return null;b=E.reduce((a,u)=>u.max>a.max?u:a,E[0]);b.lbB=1;return b;};
  const _d=btDraw;btDraw=function(){try{const c=BT?ch():-1;if(c>=0){const k='b'+(c+1),g=window.enGrpOf&&window.enGrpOf(c);if(M[k])one(k,'x'+k);
        if((!g||BT.xg)&&!BT.xb&&(!M[k]||OK[k])){const b=window.lbBoss();if(b){BT.xb=1;if(M[k]){b.ev='x'+k;b.bsz=1.16;}b.name='👑 '+String((CAMP[c]||{}).who||'Босс').replace(/\s*\(.*$/,'');}}}}catch(e){}
    return _d.apply(this,arguments);};
})();
