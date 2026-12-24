/* Тосгоны дэлгэцийн эмхэтгэл (2026-12-24): мэдэгдэл гүйдэг мэдээний доор, улирлын товч «Цэс»-ийн дээр, түвшин ахиулах гоё тэмдэг. */
(function(){
  const $i=id=>document.getElementById(id), st=document.createElement('style');
  st.textContent='#msg{top:var(--msgt,72px);max-width:min(206px,calc(100vw - 180px));box-sizing:border-box}#season{left:auto!important;right:6px!important;top:var(--seat,44px)!important}#rcol{top:var(--rct,78px)!important}#dayph{top:var(--dpt,72px)!important}#tick{right:118px!important}';
  document.head.appendChild(st);
  let last='';
  function place(){ const r=$i('res'); if(!r) return; const b=Math.round(r.getBoundingClientRect().bottom); if(b<20) return; const s=$i('season'), h=s?s.offsetHeight||28:28, k=b+'/'+h; if(k===last) return; last=k;
    const d=document.documentElement.style; d.setProperty('--seat',(b+3)+'px'); d.setProperty('--rct',(b+h+7)+'px'); d.setProperty('--msgt',(b+28)+'px'); d.setProperty('--dpt',(b+h+9)+'px'); }
  place(); setInterval(place,1200); addEventListener('resize',()=>{ last=''; setTimeout(place,60); });
  /* алтан хүрээтэй ногоон сум */
  try{ const S=128, c=document.createElement('canvas'); c.width=c.height=S; const g=c.getContext('2d'), m=S/2;
    const rg=(a,b,x,y,r)=>{ const q=g.createRadialGradient(x,y,2,x,y,r); q.addColorStop(0,a); q.addColorStop(1,b); return q; }, lg=(l)=>{ const q=g.createLinearGradient(0,8,0,S-8); l.forEach((v,i)=>q.addColorStop(i/(l.length-1),v)); return q; };
    g.shadowColor='#000a'; g.shadowBlur=8; g.shadowOffsetY=3; g.fillStyle=lg(['#fff0b0','#e0a030','#8a4f12','#f0c050']); g.beginPath(); g.arc(m,m,56,0,7); g.fill(); g.shadowColor='transparent';
    g.fillStyle='#4a2408'; g.beginPath(); g.arc(m,m,47,0,7); g.fill(); g.fillStyle=rg('#8a2a16','#2c0b06',m,m-18,60); g.beginPath(); g.arc(m,m,44,0,7); g.fill();
    for(let i=0;i<4;i++){ const a=i*Math.PI/2+Math.PI/4; g.fillStyle='#7a3f0c'; g.beginPath(); g.arc(m+Math.cos(a)*51.5,m+Math.sin(a)*51.5,4.4,0,7); g.fill(); g.fillStyle='#fff3c0'; g.beginPath(); g.arc(m+Math.cos(a)*51.5-1,m+Math.sin(a)*51.5-1,2.3,0,7); g.fill(); }
    const ar=k=>{ g.beginPath(); [[0,-34],[31,1],[13,1],[13,31],[-13,31],[-13,1],[-31,1]].forEach(([x,y],i)=>g[i?'lineTo':'moveTo'](m+x*k,m+y*k)); g.closePath(); };
    g.lineJoin='round'; ar(1); g.lineWidth=9; g.strokeStyle='#ffe08a'; g.stroke(); g.lineWidth=3; g.strokeStyle='#6a3208'; g.stroke(); g.fillStyle=lg(['#c8ff7a','#4ec22c','#1c7a18']); g.fill();
    g.save(); ar(1); g.clip(); g.fillStyle='#ffffff55'; g.beginPath(); g.moveTo(m-34,m+2); g.lineTo(m,m-36); g.lineTo(m,m+34); g.lineTo(m-13,m+34); g.lineTo(m-13,m+2); g.fill(); g.restore();
    c.complete=true; c.naturalWidth=S; SPR.arrow={img:c,iw:S,ih:S}; }catch(e){}
})();
