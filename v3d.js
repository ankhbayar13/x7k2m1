/* Тал нутгийн хаан — тосгоны 3D демо (v3d.js)
   Тоглоомын өөрийн зураг, барилга, мод, хүн, шошго, цэсийг яг хэвээр нь ашиглана.
   Зөвхөн харагдах байдал өөрчлөгдөнө: газар налуу (перспектив) болж, барилга/мод/хүн
   босоо зогсоно. Тоглоомын тооцоо, хадгалалт, цэс, товчинд хүрэхгүй. */
(function(){
'use strict';
if(window.V3D) return;
const V={on:true, mode:0, modes:[{n:'3D',p:52},{n:'3D',p:38},{n:'2D',p:0}], fov:36, err:null, fails:0, seen:0};
/* сонгосон горимыг санах; ?v3d=0 бол 3D бүр унтарна */
try{ if(/[?&]v3d=0/.test(location.search)) return; const m=parseInt(localStorage.getItem('v3dMode'),10); if(m>=0&&m<3){ V.mode=m; V.on=V.modes[m].p>0; } }catch(e){}
window.V3D=V;
const PROTO=CanvasRenderingContext2D.prototype;
const PNAMES=Object.getOwnPropertyNames(PROTO).filter(n=>n!=='constructor');
const METH={}; PNAMES.forEach(n=>{ const d=Object.getOwnPropertyDescriptor(PROTO,n); if(d&&typeof d.value==='function') METH[n]=d.value; });
let RC=null, CUR=null;

/* ---------- ctx-г дамжуулагч: CUR тавигдсан үед зураг өөр газар очно ---------- */
function installForward(){
  RC=ctx;
  PNAMES.forEach(name=>{
    const d=Object.getOwnPropertyDescriptor(PROTO,name); if(!d) return;
    if(typeof d.value==='function'){
      const fn=d.value;
      Object.defineProperty(RC,name,{configurable:true,writable:true,value:function(){ const c=CUR; return c?c[name].apply(c,arguments):fn.apply(RC,arguments); }});
    } else if(d.get){
      const g=d.get, s=d.set;
      Object.defineProperty(RC,name,{configurable:true,get:function(){ const c=CUR; return c?c[name]:g.call(RC); },set:function(v){ const c=CUR; if(c) c[name]=v; else if(s) s.call(RC,v); }});
    }
  });
}

/* ---------- бичигч: зурах үйлдлийг бичиж авч, хэмжээг нь тооцно ---------- */
const SCR=document.createElement('canvas'); SCR.width=SCR.height=8; const SX=SCR.getContext('2d');
const XF={setTransform:1,transform:1,translate:1,scale:1,rotate:1,resetTransform:1,save:1,restore:1};
const PATH={beginPath:1,moveTo:1,lineTo:1,arc:1,arcTo:1,ellipse:1,rect:1,roundRect:1,quadraticCurveTo:1,bezierCurveTo:1,closePath:1};
const DRAWS={drawImage:1,fillRect:1,strokeRect:1,fillText:1,strokeText:1};
const QUERY={getTransform:1,measureText:1,isPointInPath:1,isPointInStroke:1,createLinearGradient:1,createRadialGradient:1,createConicGradient:1,createPattern:1,getImageData:1,createImageData:1,getLineDash:1,isContextLost:1,getContextAttributes:1};
const REC={ops:null, gb:null, ovl:false, pg:-1, m:[1,0,0,1,0,0]};
function recReset(ovl){ REC.ops=[]; REC.gb=[]; REC.ovl=ovl; REC.pg=-1; const t=SX.getTransform(); REC.m=[t.a,t.b,t.c,t.d,t.e,t.f]; REC.m0=REC.m; }
function newG(){ if(!REC.ovl){ if(!REC.gb.length) REC.gb.push([1e9,1e9,-1e9,-1e9]); return 0; } REC.gb.push([1e9,1e9,-1e9,-1e9]); return REC.gb.length-1; }
function addPt(g,x,y){ const m=REC.m, X=m[0]*x+m[2]*y+m[4], Y=m[1]*x+m[3]*y+m[5], b=REC.gb[g]; if(!(X===X&&Y===Y)) return; if(X<b[0]) b[0]=X; if(Y<b[1]) b[1]=Y; if(X>b[2]) b[2]=X; if(Y>b[3]) b[3]=Y; }
function addRect(g,x,y,w,h){ addPt(g,x,y); addPt(g,x+w,y); addPt(g,x,y+h); addPt(g,x+w,y+h); }
function fontPx(){ const m=/(\d+(?:\.\d+)?)px/.exec(SX.font); return m?+m[1]:10; }
function recCall(name,a){
  if(XF[name]){ SX[name].apply(SX,a); const t=SX.getTransform(); REC.m=[t.a,t.b,t.c,t.d,t.e,t.f]; REC.ops.push([2,name,REC.m]); return; }
  if(QUERY[name]) return SX[name].apply(SX,a);
  if(PATH[name]){
    let g;
    if(name==='beginPath'){ g=REC.pg=newG(); }
    else { if(REC.pg<0) REC.pg=newG(); g=REC.pg;
      if(name==='moveTo'||name==='lineTo') addPt(g,a[0],a[1]);
      else if(name==='arc'){ const r=a[2]; addRect(g,a[0]-r,a[1]-r,2*r,2*r); }
      else if(name==='ellipse'){ const r=Math.max(a[2],a[3]); addRect(g,a[0]-r,a[1]-r,2*r,2*r); }
      else if(name==='rect'||name==='roundRect') addRect(g,a[0],a[1],a[2],a[3]);
      else if(name==='arcTo'){ addPt(g,a[0],a[1]); addPt(g,a[2],a[3]); }
      else if(name==='quadraticCurveTo'){ addPt(g,a[0],a[1]); addPt(g,a[2],a[3]); }
      else if(name==='bezierCurveTo'){ addPt(g,a[0],a[1]); addPt(g,a[2],a[3]); addPt(g,a[4],a[5]); }
    }
    REC.ops.push([3,name,a,g]); return;
  }
  if(name==='fill'||name==='stroke'||name==='clip'){ let g=REC.pg; if(g<0) g=REC.pg=newG(); REC.ops.push([3,name,a,g]); return; }
  if(DRAWS[name]){
    const g=newG();
    if(name==='drawImage'){ const n=a.length, im=a[0]; let x,y,w,h;
      if(n>=9){ x=a[5]; y=a[6]; w=a[7]; h=a[8]; } else if(n>=5){ x=a[1]; y=a[2]; w=a[3]; h=a[4]; } else { x=a[1]; y=a[2]; w=(im&&(im.naturalWidth||im.width))||0; h=(im&&(im.naturalHeight||im.height))||0; }
      addRect(g,x,y,w,h); }
    else if(name==='fillRect'||name==='strokeRect') addRect(g,a[0],a[1],a[2],a[3]);
    else { let w=0; try{ w=SX.measureText(String(a[0])).width; }catch(e){} if(a[3]!=null&&w>a[3]) w=a[3]; const h=fontPx(), al=SX.textAlign, bl=SX.textBaseline;
      let x0=a[1]; if(al==='center') x0-=w/2; else if(al==='right'||al==='end') x0-=w;
      let y0=a[2]-h; if(bl==='middle') y0=a[2]-h/2; else if(bl==='top'||bl==='hanging') y0=a[2]; else if(bl==='bottom'||bl==='ideographic') y0=a[2]-h;
      addRect(g,x0-1,y0-1,w+2,h*1.25+2); }
    REC.ops.push([3,name,a,g]); return;
  }
  if(name==='clearRect'||name==='putImageData'||name==='drawFocusIfNeeded'||name==='scrollPathIntoView') return;
  try{ if(SX[name]) SX[name].apply(SX,a); }catch(e){}
  REC.ops.push([4,name,a]);
}
const RFN={};
const RPROXY=new Proxy({},{
  get:function(o,name){ if(name==='canvas') return cv; if(METH[name]){ return RFN[name]||(RFN[name]=function(){ return recCall(name,arguments); }); } return SX[name]; },
  set:function(o,name,v){ try{ SX[name]=v; }catch(e){} REC.ops.push([1,name,v]); return true; }
});

/* ---------- матриц ---------- */
function mul(A,B){ return [A[0]*B[0]+A[2]*B[1], A[1]*B[0]+A[3]*B[1], A[0]*B[2]+A[2]*B[3], A[1]*B[2]+A[3]*B[3], A[0]*B[4]+A[2]*B[5]+A[4], A[1]*B[4]+A[3]*B[5]+A[5]]; }
function inv(A){ const d=A[0]*A[3]-A[1]*A[2]; if(!d) return null; const a=A[3]/d, b=-A[1]/d, c=-A[2]/d, e=A[0]/d; return [a,b,c,e,-(a*A[4]+c*A[5]),-(b*A[4]+e*A[5])]; }
function ap(A,x,y){ return [A[0]*x+A[2]*y+A[4], A[1]*x+A[3]*y+A[5]]; }

/* бичсэнийг жинхэнэ дэлгэц рүү (эсвэл өөр ctx) буулгах. AF(g) → логик→дэлгэц матриц эсвэл null */
function replay(ops,AF,T){
  T=T||RC; let cg=-99, A=null, m=REC.m0||[1,0,0,1,0,0], depth=0;
  const setT=()=>{ if(!A) return; const r=mul(A,m); METH.setTransform.call(T,r[0],r[1],r[2],r[3],r[4],r[5]); };
  const call=(n,a)=>{ const f=METH[n]; if(f) f.apply(T,a); };
  for(let i=0;i<ops.length;i++){ const o=ops[i];
    try{
      if(o[0]===1){ T[o[1]]=o[2]; }
      else if(o[0]===2){ if(o[1]==='save'){ METH.save.call(T); depth++; } else if(o[1]==='restore'){ if(depth>0){ METH.restore.call(T); depth--; } } m=o[2]; setT(); }
      else if(o[0]===3){ if(o[3]!==cg){ cg=o[3]; A=AF(cg); setT(); } if(A) call(o[1],o[2]); }
      else { call(o[1],o[2]); }
    }catch(e){}
  }
  while(depth-->0) METH.restore.call(T);
}

/* ---------- камер ---------- */
const CAMS={};
function camCalc(){
  const Wd=cv.width, Hd=cv.height, th=V.modes[V.mode].p*Math.PI/180, st=Math.sin(th), ct=Math.cos(th);
  const f=(Hd/2)/Math.tan(V.fov*Math.PI/360), s0=SC*Z*DPR, d=f/s0, vw=W/Z, vh=H/Z, tx=cam.x+vw/2, ty=cam.y+vh/2;
  const Cy=d*st, Cz=ty+d*ct;
  return {Wd,Hd,st,ct,f,s0,d,tx,ty,Cy,Cz};
}
function projG(c,x,y){ const dz=y-c.Cz, z=c.Cy*c.st-dz*c.ct, yc=-c.Cy*c.ct-dz*c.st; if(z<=1e-3) return null; return [c.Wd/2+c.f*(x-c.tx)/z, c.Hd/2-c.f*yc/z, z]; }
function unprojG(c,sx,sy){ const u=(sx-c.Wd/2)/c.f, v=-(sy-c.Hd/2)/c.f; const dy=-c.st+v*c.ct, dz=-c.ct-v*c.st; if(dy>=-1e-4) return null; const t=-c.Cy/dy; return [c.tx+t*u, c.Cz+t*dz, t]; }
/* босоо (камерт харсан) хавтгайн матриц: суурь yb */
function bbA(c,yb){ const p=projG(c,c.tx,yb); if(!p||p[2]<c.d*0.08) return null; const a=c.f/p[2]; return [a,0,0,a,c.Wd/2-a*c.tx,p[1]-a*yb]; }
function gA(c,x,y){ const p0=projG(c,x,y), p1=projG(c,x+1,y), p2=projG(c,x,y+1); if(!p0||!p1||!p2) return null; const A=[p1[0]-p0[0],p1[1]-p0[1],p2[0]-p0[0],p2[1]-p0[1],0,0]; A[4]=p0[0]-A[0]*x-A[2]*y; A[5]=p0[1]-A[1]*x-A[3]*y; return A; }

/* ---------- газрын зураг ---------- */
const GC=document.createElement('canvas'); GC.width=2048; GC.height=2048; const GX=GC.getContext('2d');

/* ---------- хүрээлэх функцүүд ---------- */
let GP=false, CAP=null, RAN=false, IN3D=false, INTAP=false, INRAD=false;
const TAGS=[];
const W_={};
function wrap(name,mk){ const cur=window[name]; if(typeof cur!=='function') return; if(W_[name]&&cur===W_[name]) return; const w=mk(cur); W_[name]=w; window[name]=w; }
function wrapAll(){
  wrap('nameTag',o=>function(){ if(GP){ TAGS.push(Array.prototype.slice.call(arguments)); return; } return o.apply(this,arguments); });
  ['drawOverlay','drawFx','drawSpeech','drawWeather'].forEach(n=>wrap(n,o=>function(){ if(GP) return; return o.apply(this,arguments); }));
  wrap('drawFog',o=>function(){ if(GP) RAN=true; return o.apply(this,arguments); });
  wrap('tap',o=>function(x,y){ if(!V.on||INTAP||!LAST) return o.apply(this,arguments); INTAP=true; let p=null; try{ p=pick((x-cam.x)*SC*Z*DPR,(y-cam.y)*SC*Z*DPR); }catch(e){ p=null; } try{ return p?o.call(this,p[0],p[1]):o.apply(this,arguments); } finally{ INTAP=false; } });
  wrap('radDraw',o=>function(){ if(!V.on||INRAD||typeof RADK==='undefined'||!RADK) return o.apply(this,arguments); INRAD=true; const sx=cam.x, sy=cam.y, sz=Z;
    try{ const r=brect(RADK); const c=camCalc(), A=r&&bbA(c,r.y+r.sh); if(A){ const a=A[0]; Z=a/(DPR*SC); cam.x=-A[4]/a; cam.y=-A[5]/a; } return o.apply(this,arguments); }
    finally{ cam.x=sx; cam.y=sy; Z=sz; INRAD=false; } });
  wrap('draw',o=>function(t){ V.seen=Date.now(); if(!V.on||IN3D) return o.apply(this,arguments); IN3D=true; let ok=true, r;
    try{ r=render(o,t,this,arguments); } catch(e){ ok=false; V.err=String(e&&e.stack||e); }
    finally{ IN3D=false; GP=false; CUR=null; if(SV){ cam.x=SV.x; cam.y=SV.y; W=SV.W; H=SV.H; DPR=SV.DPR; SV=null; } }
    if(ok){ V.fails=0; return r; }
    /* алдаа гарвал энэ кадрыг энгийн 2D-ээр зурна; дараалан 3 удаа бол 2D руу шилжинэ */
    if(++V.fails>=3){ V.on=false; V.mode=2; LAST=null; try{ V.lab&&V.lab(); }catch(_){} }
    return o.apply(this,arguments); });
}

/* ---------- нэг кадр ---------- */
let LAST=null, SV=null;
function render(prev,t,self,args){
  const c=camCalc(), Wd=c.Wd, Hd=c.Hd;
  /* дэлгэцийн 4 өнцөгт харагдах газар */
  const tl=unprojG(c,0,0)||unprojG(c,0,Hd*0.15), tr=unprojG(c,Wd,0)||unprojG(c,Wd,Hd*0.15), bl=unprojG(c,0,Hd), br=unprojG(c,Wd,Hd);
  if(!tl||!tr||!bl||!br) return prev.apply(self,args);
  let fx0=Math.min(tl[0],bl[0])-12, fx1=Math.max(tr[0],br[0])+12, fy0=tl[1]-8, fy1=bl[1]+110;
  fx0=Math.max(fx0,-40); fx1=Math.min(fx1,WW+40); fy0=Math.max(fy0,-40); fy1=Math.min(fy1,WH+140);
  const fw=Math.max(20,fx1-fx0), fh=Math.max(20,fy1-fy0);
  const gp=Math.min(2048/fw,2048/fh,c.s0*1.1);
  const sv=SV={x:cam.x,y:cam.y,W:W,H:H,DPR:DPR};
  const restore=()=>{ cam.x=sv.x; cam.y=sv.y; W=sv.W; H=sv.H; DPR=sv.DPR; };
  /* 1) газар: тоглоомын өөрийн draw-ийг газрын canvas руу; барилга/мод/хүний жагсаалтыг авна */
  CAP=[]; TAGS.length=0; RAN=false; const fl=floats.splice(0);
  const srt=Array.prototype.sort;
  Array.prototype.sort=function(cmp){ if(GP&&this.length&&this[0]&&typeof this[0].f==='function'&&typeof this[0].y==='number'){ const r=srt.call(this,cmp); CAP.push(r); return {forEach:function(){}}; } return srt.apply(this,arguments); };
  cam.x=fx0; cam.y=fy0; W=fw*Z; H=fh*Z; DPR=gp/(SC*Z);
  GX.setTransform(1,0,0,1,0,0); GX.clearRect(0,0,Math.min(2048,Math.ceil(fw*gp)+2),Math.min(2048,Math.ceil(fh*gp)+2));
  GP=true; CUR=GX;
  try{ prev.apply(self,args); }
  finally{ GP=false; CUR=null; Array.prototype.sort=srt; Array.prototype.push.apply(floats,fl); restore(); }
  if(!RAN) return; /* тоглоом энэ удаа зураагүй (цэс нээлттэй гэх мэт) */

  /* 2) дэлгэц: тэнгэр/хүрээ + налуу газар */
  RC.setTransform(1,0,0,1,0,0); RC.globalAlpha=1; RC.globalCompositeOperation='source-over'; RC.filter='none'; RC.shadowBlur=0; RC.shadowColor='rgba(0,0,0,0)';
  RC.fillStyle='#2b1d12'; RC.fillRect(0,0,Wd,Hd);
  RC.imageSmoothingEnabled=true;
  const gw=Math.min(2048,fw*gp), gh=Math.min(2048,fh*gp), hb=Math.max(2,Math.round(Hd/520));
  for(let r0=0;r0<Hd;r0+=hb){ const r1=Math.min(Hd,r0+hb), a=unprojG(c,0,r0), b=unprojG(c,0,r1); if(!a||!b) continue;
    const mid=unprojG(c,0,(r0+r1)/2), mr=unprojG(c,Wd,(r0+r1)/2); if(!mid||!mr) continue;
    let sx0=(mid[0]-fx0)*gp, sx1=(mr[0]-fx0)*gp, sy0=(a[1]-fy0)*gp, sy1=(b[1]-fy0)*gp; if(sy1<=sy0) continue;
    const ns0=Math.max(0,sx0), ns1=Math.min(gw,sx1), nt0=Math.max(0,sy0), nt1=Math.min(gh,sy1);
    const dx0=Wd*(ns0-sx0)/(sx1-sx0), dx1=Wd*(ns1-sx0)/(sx1-sx0), dy0=r0+(r1-r0)*(nt0-sy0)/(sy1-sy0), dy1=r0+(r1-r0)*(nt1-sy0)/(sy1-sy0);
    sx0=ns0; sx1=ns1; sy0=nt0; sy1=nt1;
    if(sx1-sx0<0.5||sy1-sy0<0.05||dx1-dx0<0.5||dy1-dy0<0.05) continue;
    try{ METH.drawImage.call(RC,GC,sx0,sy0,sx1-sx0,sy1-sy0,dx0,dy0,dx1-dx0,dy1-dy0+0.6); }catch(e){}
  }

  /* 3) барилга, мод, хүн, амьтан: босоо хавтгай, 2D-тэй яг ижил дарааллаар */
  const P=1, cO=[fx0,fy0], T0=[1,0,0,1,fx0,fy0]; /* логик → ертөнц */
  cam.x=fx0; cam.y=fy0; W=fw*Z; H=fh*Z; DPR=1/(SC*Z);
  const IT=[];
  try{
    SX.setTransform(1,0,0,1,-fx0,-fy0); SX.globalAlpha=1; SX.globalCompositeOperation='source-over'; SX.imageSmoothingEnabled=true;
    RC.globalAlpha=1; RC.imageSmoothingEnabled=true;
    const items=[]; CAP.forEach(l=>{ for(let i=0;i<l.length;i++) items.push(l[i]); });
    for(const it of items){
      let yb=it.y; if(yb>5e5) yb-=1e6;
      CUR=RPROXY; recReset(false);
      try{ it.f(); }catch(e){}
      CUR=null;
      const ops=REC.ops, m0=REC.m0, b=REC.gb[0]; if(!ops.length||!b) continue;
      const wb=[b[0]+fx0,b[1]+fy0,b[2]+fx0,b[3]+fy0];
      const cx=(wb[0]+wb[2])/2;
      try{ if(!zoneOpenAt(Math.max(0,Math.min(WW-1,cx)),Math.max(0,Math.min(WH-1,yb-0.5)))) continue; }catch(e){}
      const A=bbA(c,yb); if(!A) continue;
      const AT=mul(A,T0);
      REC.m0=m0; replay(ops,()=>AT);
      IT.push({x0:wb[0],x1:wb[2],top:wb[1],yb:yb,A:A,AT:AT,ops:ops,m0:m0});
    }
  } finally { CUR=null; }

  /* 4) шошго, бөмбөлөг, сум, эффект: харгалзах барилгынхаа дээр */
  const OG=[]; let oops=null, ogb=null, om0=null;
  try{
    SX.setTransform(1,0,0,1,-fx0,-fy0); SX.globalAlpha=1; SX.globalCompositeOperation='source-over';
    CUR=RPROXY; recReset(true);
    for(const a of TAGS){ try{ nameTag.apply(window,a); }catch(e){} }
    try{ drawOverlay(t); }catch(e){}
    try{ drawFx(t); }catch(e){}
    try{ drawSpeech(); }catch(e){}
    floats.forEach(fl=>{ ctx.globalAlpha=Math.max(0,1-fl.t/1.8); ctx.font='bold 6px monospace'; ctx.textAlign='center'; ctx.fillStyle='#000'; ctx.fillText(fl.txt,fl.x+0.5,fl.y+0.5); ctx.fillStyle=fl.col; ctx.fillText(fl.txt,fl.x,fl.y); });
    ctx.globalAlpha=1;
    CUR=null; oops=REC.ops; ogb=REC.gb; om0=REC.m0;
  } finally { CUR=null; restore(); }
  const Afull=[Wd/fw,0,0,Hd/fh,-fx0*Wd/fw,-fy0*Hd/fh];
  const anchors=ogb.map(b=>{
    const wb=[b[0]+fx0,b[1]+fy0,b[2]+fx0,b[3]+fy0]; if(!(wb[2]>=wb[0])) return null;
    let A=null;
    if(wb[2]-wb[0]>fw*0.5||wb[3]-wb[1]>fh*0.5) A=Afull;
    else {
      const cx=(wb[0]+wb[2])/2, cy=wb[3]; let best=null, bd=1e9;
      for(let i=IT.length-1;i>=0;i--){ const it=IT[i]; if(cx<it.x0-1||cx>it.x1+1||cy<it.top-26||cy>it.yb+1) continue;
        const hgt=it.yb-it.top, d=(cy<it.top+hgt*0.35)?Math.abs(cy-it.top):50+(IT.length-i)*0.001; if(d<bd){ bd=d; best=it; } }
      A=best?best.A:gA(c,cx,cy);
    }
    if(!A) return null; const AT=mul(A,T0); OG.push({wb:wb,AT:AT,full:A===Afull}); return AT;
  });
  RC.globalAlpha=1;
  REC.m0=om0; replay(oops,g=>anchors[g]);
  RC.setTransform(1,0,0,1,0,0); RC.globalAlpha=1;
  /* 5) цаг агаар (дэлгэцийн дээр, 2D-тэй ижил) */
  try{ drawWeather(t); }catch(e){}
  RC.setTransform(1,0,0,1,0,0); RC.globalAlpha=1;
  LAST={c:c,IT:IT,OG:OG,fx0:fx0,fy0:fy0};
}

/* ---------- дарах цэгийг 2D зурган дээрх байрлал руу хөрвүүлэх ---------- */
const PK=document.createElement('canvas'); PK.width=PK.height=9; const PX=PK.getContext('2d',{willReadFrequently:true});
function pick(sx,sy){
  const L=LAST; if(!L) return null; const T0=[1,0,0,1,L.fx0,L.fy0];
  for(let i=L.OG.length-1;i>=0;i--){ const o=L.OG[i]; if(o.full) continue; const p0=ap(o.AT,o.wb[0]-L.fx0,o.wb[1]-L.fy0), p1=ap(o.AT,o.wb[2]-L.fx0,o.wb[3]-L.fy0);
    if(sx>=Math.min(p0[0],p1[0])-3&&sx<=Math.max(p0[0],p1[0])+3&&sy>=Math.min(p0[1],p1[1])-3&&sy<=Math.max(p0[1],p1[1])+3){ const I=inv(o.AT); if(I){ const q=ap(I,sx,sy); return [q[0]+L.fx0,q[1]+L.fy0]; } } }
  for(let i=L.IT.length-1;i>=0;i--){ const it=L.IT[i]; const p0=ap(it.AT,it.x0-L.fx0,it.top-L.fy0), p1=ap(it.AT,it.x1-L.fx0,it.yb+4-L.fy0);
    if(sx<p0[0]-3||sx>p1[0]+3||sy<p0[1]-3||sy>p1[1]+3) continue;
    try{ PX.setTransform(1,0,0,1,0,0); PX.clearRect(0,0,9,9); const A=mul([1,0,0,1,4-sx,4-sy],it.AT); REC.m0=it.m0; replay(it.ops,()=>A,PX);
      const d=PX.getImageData(0,0,9,9).data; let hit=false; for(let j=3;j<d.length;j+=4) if(d[j]>40){ hit=true; break; }
      if(!hit) continue; }catch(e){ continue; }
    const I=inv(it.AT); if(!I) continue; const q=ap(I,sx,sy); return [q[0]+L.fx0,q[1]+L.fy0];
  }
  const c=camCalc(), g=unprojG(c,sx,sy); return g?[g[0],g[1]]:null;
}

/* ---------- 3D / 2D товч ---------- */
function button(){
  const b=document.createElement('button'); b.id='v3db';
  b.style.cssText='position:fixed;left:6px;top:50%;z-index:9990;padding:6px 9px;border-radius:10px;border:2px solid #c9972b;background:#3b2815ee;color:#ffe9b0;font:bold 13px system-ui,sans-serif;box-shadow:0 2px 0 #1a0f06;touch-action:manipulation';
  const lab=()=>{ const m=V.modes[V.mode]; b.textContent=m.n+(m.p?(' '+m.p+'°'):''); };
  V.lab=lab;
  b.onclick=function(e){ e.stopPropagation(); V.mode=(V.mode+1)%V.modes.length; V.on=V.modes[V.mode].p>0; V.fails=0; if(!V.on) LAST=null; lab(); try{ localStorage.setItem('v3dMode',String(V.mode)); }catch(_){} try{ if(typeof RADK!=='undefined'&&RADK) radDraw(); }catch(_){} };
  lab(); b.style.display='none'; document.body.appendChild(b);
  /* товч зөвхөн тосгон зурагдаж байх үед харагдана (дэлхийн газрын зураг, тулаан дээр нуугдана) */
  setInterval(function(){ const v=Date.now()-V.seen<700?'':'none'; if(b.style.display!==v) b.style.display=v; },250);
}

function start(){
  try{ if(typeof ctx==='undefined'||typeof draw!=='function'){ setTimeout(start,300); return; } }catch(e){ setTimeout(start,300); return; }
  installForward(); wrapAll(); button();
  /* хожим ачаалагдсан скрипт эдгээр функцийг дахин орлуулбал бид дахин хамгийн гадна талд орно */
  setInterval(wrapAll,1000);
}
if(document.readyState==='complete') start(); else window.addEventListener('load',start);
})();
