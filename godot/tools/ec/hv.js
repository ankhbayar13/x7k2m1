// Original game harness: runs index.html in jsdom + Skia canvas. usage: require('./h.js')({W,H,dpr})
const {JSDOM,ResourceLoader,VirtualConsole}=require('jsdom'); const C=require('@napi-rs/canvas'); const fs=require('fs'),path=require('path'); const {performance}=require('perf_hooks');
const ROOT='/home/claude/x7k2m1';
for(const f of ['Inter-Regular','Inter-Bold','Inter-ExtraBold','Inter-Black','Inter-SemiBold','Inter-Medium']) C.GlobalFonts.registerFromPath('/usr/share/fonts/opentype/inter/'+f+'.otf','Inter');
for(const f of ['Regular','Bold']) C.GlobalFonts.registerFromPath('/usr/share/fonts/truetype/liberation/LiberationSans-'+f+'.ttf','LSans');
C.GlobalFonts.registerFromPath('/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf','DJM'); C.GlobalFonts.registerFromPath('/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf','DJM');
module.exports=async function(o){
  const W=o.W||500,H=o.H||992,dpr=o.dpr||1; const blobs=new Map(); let bid=0; const errs=[];
  const vc=new VirtualConsole(); vc.on('jsdomError',e=>{ errs.push(String(e.detail&&e.detail.stack||e.stack||e).slice(0,500)); }); vc.on('error',e=>errs.push('E '+String(e).slice(0,300)));
  const local=u=>{ try{ const q=new URL(u,'https://talnutgiinhaan.com/'); if(q.hostname!=='talnutgiinhaan.com') return null; const p=path.join(ROOT,decodeURIComponent(q.pathname)); return fs.existsSync(p)&&fs.statSync(p).isFile()?p:null; }catch(e){ return null; } };
  class RL extends ResourceLoader{ fetch(u){ const p=local(u); return p?Promise.resolve(fs.readFileSync(p)):Promise.reject(new Error('blocked '+u)); } }
  let html=fs.readFileSync(ROOT+'/index.html','utf8');
  const raf=[]; let pend=0; const drawCalls=[]; const api={errs,drawCalls,rec:false};
  const dom=new JSDOM(html,{url:'https://talnutgiinhaan.com/',runScripts:'dangerously',resources:new RL({userAgent:'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1'}),virtualConsole:vc,pretendToBeVisual:false,beforeParse(w){
    const def=(k,v)=>Object.defineProperty(w,k,{value:v,writable:true,configurable:true});
    def('innerWidth',W);def('innerHeight',H);def('outerWidth',W);def('outerHeight',H);def('devicePixelRatio',dpr);
    api.now=null; w.requestAnimationFrame=f=>{ raf.push(f); return raf.length; }; w.cancelAnimationFrame=()=>{};
    w.matchMedia=q=>({matches:/portrait/.test(q)?H>W:/coarse/.test(q),media:q,addListener(){},removeListener(){},addEventListener(){},removeEventListener(){}});
    w.getComputedStyle=el=>new Proxy(el.style,{get(t,k){ if(k==='getPropertyValue') return p=>t.getPropertyValue(p); const v=t[k]; if(typeof v==='function') return v.bind(t); if(v) return v; if(k==='display') return ['modal','pop','rpop','lvup','payinfo','rotov','bar','msg'].includes(el.id)?'none':'block'; if(k==='fontSize') return '14px'; if(k==='opacity') return '1'; if(k==='visibility') return 'visible'; return v; }}); w.DOMMatrix=C.DOMMatrix; w.DOMPoint=C.DOMPoint; w.Path2D=C.Path2D; w.ImageData=C.ImageData; w.Element.prototype.animate=()=>({cancel(){},finished:Promise.resolve(),pause(){},play(){}}); w.TextDecoder=TextDecoder; w.TextEncoder=TextEncoder; w.scrollTo=()=>{}; w.ResizeObserver=class{observe(){}disconnect(){}unobserve(){}}; w.IntersectionObserver=w.ResizeObserver;
    // virtual clock: api.vt is 'now' in ms; api.adv(ms, step) runs timers and frames in order
    if(o.virtual){ api.vt=o.t0||Date.now(); api.pt=1000; const L=api.timers=new Map(); let id=1; const add=(f,ms,rep)=>{ if(typeof f!=='function'){ const c=String(f); f=()=>w.eval(c); } ms=Math.max(1,+ms||1); L.set(id,{f,ms,rep,at:api.vt+ms}); return id++; };
      w.setInterval=(f,ms,...a)=>add(a.length?()=>f(...a):f,ms,true); w.setTimeout=(f,ms,...a)=>add(a.length?()=>f(...a):f,ms,false); w.clearInterval=w.clearTimeout=i=>{ L.delete(i); };
      const D0=w.Date; const now=()=>api.vt; w.Date=class extends D0{ constructor(...a){ if(a.length) super(...a); else super(now()); } static now(){ return now(); } }; w.performance.now=()=>api.pt;
      api.run=()=>{ for(const [i,q] of [...L].sort((a,b)=>a[1].at-b[1].at)) if(q.at<=api.vt&&L.has(i)){ if(q.rep) q.at=Math.max(q.at+q.ms,api.vt-q.ms); else L.delete(i); try{ q.f(); }catch(e){ if(errs.length<60) errs.push('timer '+(e.stack||e)); } } };
      api.adv=(ms,st=50,frames=true)=>{ const e=api.vt+ms; while(api.vt<e-1e-6){ api.vt+=st; api.pt+=st; api.run(); if(frames) api.frame(api.pt); } }; }
    w.Response=Response; w.HTMLMediaElement.prototype.play=function(){return Promise.resolve();}; w.HTMLMediaElement.prototype.pause=()=>{}; w.HTMLMediaElement.prototype.load=()=>{};
    w.URL.createObjectURL=b=>{ const id='blob:x/'+(++bid); blobs.set(id,b); return id; }; w.URL.revokeObjectURL=()=>{};
    w.fetch=async(u,op)=>{ const s=String(u&&u.url||u); const p=local(s); if(!p) throw new TypeError('blocked '+s); let b=fs.readFileSync(p); const rg=op&&op.headers&&op.headers.Range; let st=200; if(rg){ const m=/bytes=(\d+)-(\d+)/.exec(rg); b=b.subarray(+m[1],+m[2]+1); st=206; }
      const ab=()=>{ const A=new w.ArrayBuffer(b.length); new w.Uint8Array(A).set(b); return A; };
      return {ok:true,status:st,headers:{get:()=>null},body:null,arrayBuffer:async()=>ab(),text:async()=>b.toString('utf8'),json:async()=>w.JSON.parse(b.toString('utf8')),blob:async()=>new w.Blob([ab()])}; };
    // images
    const IP=w.HTMLImageElement.prototype; const getBuf=async s=>{ if(s.startsWith('data:')){ const i=s.indexOf(','), hd=s.slice(5,i); return /base64/.test(hd)?Buffer.from(s.slice(i+1),'base64'):Buffer.from(decodeURIComponent(s.slice(i+1))); } if(s.startsWith('blob:')){ const b=blobs.get(s); return await new Promise((r,j)=>{ const fr=new w.FileReader(); fr.onload=()=>r(Buffer.from(new w.Uint8Array(fr.result))); fr.onerror=j; fr.readAsArrayBuffer(b); }); } const p=local(s); if(!p) throw new Error('noimg '+s.slice(0,100)); return fs.readFileSync(p); };
    api.getBuf=getBuf;
    Object.defineProperty(IP,'src',{configurable:true,get(){ return this.__s||''; },set(v){ v=String(v); this.__s=v; this.__im=null; this.__ok=false; const me=this; w.Element.prototype.setAttribute.call(this,'src',v.length>300?('#'+(this.__sid=api.sid(v))):v); pend++; getBuf(v).then(b=>C.loadImage(b)).then(im=>{ if(me.__s!==v) return; me.__im=im; me.__ok=true; pend--; me.dispatchEvent(new w.Event('load')); }).catch(e=>{ pend--; me.__ok=true; me.dispatchEvent(new w.Event('error')); }); }});
    const SID=new Map(); api.SID=SID; api.sid=v=>{ if(!SID.has(v)) SID.set(v,'img'+SID.size); return SID.get(v); };
    for(const [k,f] of [['naturalWidth',m=>m.__im?m.__im.width:0],['naturalHeight',m=>m.__im?m.__im.height:0],['complete',m=>!m.__s||!!m.__ok]]) Object.defineProperty(IP,k,{configurable:true,get(){ return f(this); }});
    IP.decode=function(){ const m=this; return new Promise((r,j)=>{ if(m.__im) r(); else { m.addEventListener('load',()=>r()); m.addEventListener('error',j); } }); };
    // canvas
    const CP=w.HTMLCanvasElement.prototype; const cvOf=el=>{ if(!el.__cv){ el.__cv=C.createCanvas(Math.max(1,el.__w??300),Math.max(1,el.__h??150)); } return el.__cv; }; api.cvOf=cvOf;
    for(const [k,p] of [['width','__w'],['height','__h']]) Object.defineProperty(CP,k,{configurable:true,get(){ return this[p]??(k==='width'?300:150); },set(v){ this[p]=v|0; if(this.__cv){ this.__cv[k]=Math.max(1,v|0); } }});
    const un=x=>x&&x.__im?x.__im:(x&&x.tagName==='CANVAS')?cvOf(x):x;
    CP.getContext=function(t){ if(t!=='2d') return null; if(this.__ctx) return this.__ctx; const cv=cvOf(this), g=cv.getContext('2d'), el=this; const dI=g.drawImage.bind(g), cP=g.createPattern.bind(g);
      g.drawImage=function(im,...a){ if(api.rec&&el.id==='cv') drawCalls.push([im,a,g.getTransform(),g.globalAlpha,g.imageSmoothingEnabled]); const u=un(im); if(!u||u.tagName) return; return dI(u,...a); }; g.createPattern=(im,r)=>cP(un(im),r||'repeat');
      const fd=Object.getOwnPropertyDescriptor(Object.getPrototypeOf(g),'font'); Object.defineProperty(g,'font',{get(){return fd.get.call(g);},set(v){ v=String(v).replace(/sans-serif|Arial|serif/g,'LSans').replace(/system-ui|-apple-system|Georgia/g,'Inter').replace(/monospace/g,'DJM'); fd.set.call(g,v); }});
      try{ Object.defineProperty(g,'canvas',{value:el,configurable:true}); }catch(e){} return this.__ctx=g; };
    CP.toDataURL=function(t,q){ return cvOf(this).toDataURL(t||'image/png'); }; CP.toBlob=function(cb,t){ cb(new w.Blob([new w.Uint8Array(cvOf(this).toBuffer('image/png'))])); };
  }});
  const w=dom.window; api.w=w; api.C=C; api.pend=()=>pend; api.ev=s=>w.eval(s);
  api.frame=t=>{ const q=raf.splice(0); for(const f of q){ try{ f(t); }catch(e){ errs.push('raf '+(e.stack||e)); } } };
  api.wait=ms=>new Promise(r=>setTimeout(r,ms));
  await new Promise(r=>w.addEventListener('load',r));
  return api;
};
