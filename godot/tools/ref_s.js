// two-pass reference: node ref.js W H DPR OUT
const [W,H,D,OUT]=[+process.argv[2],+process.argv[3],+process.argv[4],process.argv[5]]; const fs=require('fs'),cp=require('child_process'),crypto=require('crypto');
(async()=>{ const g=await require('./h.js')({W,H,dpr:D}); const w=g.w,d=w.document; const P=w.Element.prototype; let RC={};
 const rc=e=>{ if(e.id==='cv'||e===d.body||e===d.documentElement) return [0,0,W,H]; const k=e.getAttribute&&e.getAttribute('data-lx'); return k&&RC[k]||[0,0,0,0]; };
 P.getBoundingClientRect=function(){ const [x,y,a,b]=rc(this); return {x,y,left:x,top:y,width:a,height:b,right:x+a,bottom:y+b}; };
 for(const [k,i] of [['offsetWidth',2],['offsetHeight',3],['clientWidth',2],['clientHeight',3],['scrollWidth',2],['scrollHeight',3]]) Object.defineProperty(w.HTMLElement.prototype,k,{configurable:true,get(){ return Math.round(rc(this)[i])-(this.id==='res'&&k==='clientWidth'?48:0); }});
 for(const [k,i] of [['offsetLeft',0],['offsetTop',1]]) Object.defineProperty(w.HTMLElement.prototype,k,{configurable:true,get(){ let p=this.parentElement; const a=rc(this)[i]; while(p&&!['res','pcard','rcol','lcol','menu','tasks'].includes(p.id)) p=p.parentElement; return Math.round(a-(p?rc(p)[i]:0)); }});
 for(let i=0;i<14;i++){ await g.wait(300); g.frame(performance.now()); }
 console.log(require('./state.js')(g)); d.getElementById('goBtn').click();
 const tick=async n=>{ for(let i=0;i<n;i++){ await g.wait(50); g.frame(performance.now()); } }; await tick(60);
 let lx=0; const ser=()=>{ d.querySelectorAll('body *').forEach(e=>{ if(!e.hasAttribute('data-lx')) P.setAttribute.call(e,'data-lx',++lx); });
  const fix={}; for(const [v,k] of g.SID) fix[k]=v; let st=[...d.querySelectorAll('style')].map(s=>s.textContent).join('\n'); let h=[...d.body.children].filter(e=>!['SCRIPT','STYLE','CANVAS'].includes(e.tagName)).map(e=>e.outerHTML).join('\n').replace(/"#(img\d+)"/g,(m,k)=>'"'+fix[k]+'"').replace(/&quot;/g,"'"); return [st,h]; };
 const files=new Map(); const ex=s=>s.replace(/url\((['"]?)(data:[^'")]*(?:'[^)]*)?|blob:[^'")]*)\1\)|"(data:[^"]*|blob:[^"]*)"/g,(m,q,a,b)=>{ const u=a||b; let f=files.get(u); if(!f){ f='h'+crypto.createHash('md5').update(u).digest('hex').slice(0,10); files.set(u,f); } return a?`url(http://x/__u/${f})`:`"http://x/__u/${f}"`; });
 { const o=w.getComputedStyle; w.getComputedStyle=e=>e.id==='res'?new Proxy(e.style,{get:(t,k)=>k==='paddingLeft'||k==='paddingRight'?'16px':typeof t[k]==='function'?t[k].bind(t):(t[k]||(k==='display'?'flex':t[k]))}):o(e); }
 const pass=async(n)=>{ let [st,h]=ser(); st=ex(st); h=ex(h); for(const [u,f] of files) if(!fs.existsSync('u/'+f)){ try{ fs.writeFileSync('u/'+f,await g.getBuf(u)); }catch(e){ console.log('nofile',u.slice(0,60)); } }
  fs.writeFileSync(OUT+'.css',st); fs.writeFileSync(OUT+'.body.html',h); fs.writeFileSync(OUT+'.cls',d.body.className); const r=cp.spawnSync('python3',['hud.py',W,H,OUT,D],{encoding:'utf8'}); console.log('pass',n,r.stdout.trim().replace(/\n/g,' '),r.status?r.stderr.slice(-800):''); RC={}; for(const q of JSON.parse(fs.readFileSync(OUT+'.json'))) if(q.lx&&!RC[q.lx]) RC[q.lx]=[q.x,q.y,q.w,q.h]; };
 await pass(1); g.ev(`window.dispatchEvent(new Event('resize')); try{ refresh(); }catch(e){}`); await tick(70); await pass(2); { const now=Date.now(), T=Math.floor(now/7.2e6)*7.2e6+(+process.env.SE)*1.8e6+5*150000+(+process.env.PH)*150000; let n=T-120000, p=performance.now(); w.__D=()=>n; g.ev('Date.now=()=>__D(); performance.now=()=>__P();'); w.__P=()=>p; for(let i=0;i<2400;i++){ n+=50; p+=50; g.ev('try{update(0.05)}catch(e){}'); } g.T=()=>p; g.ev('ents.forEach(e=>{e.say=null}); S.pend={meat:9,milk:9,wool:9,gold:9}; refresh(); try{car=null}catch(e){}'); } g.ev(`window.dispatchEvent(new Event('resize'));`); { for(let i=0;i<30;i++){ await g.wait(40); g.frame(g.T()); } }
 g.ev(process.env.CAM||`Z=1; cam.x=S.pos.ger.x-(W/2-36); cam.y=S.pos.ger.y-(H/2-10); clampCam();`); if(process.env.PRE) console.log(g.ev(process.env.PRE)); 
 g.ev('update=function(){}; ents.forEach(e=>{e.say=null})'); g.w.FPS_FULL=1; g.frame(g.T()); fs.writeFileSync(OUT+'.cv.png',g.cvOf(d.getElementById('cv')).toBuffer('image/png'));
 const VW=[['a',0.4,100,40],['b',0.18,0,0],['c',2.2,340,840]]; const keep=g.ev('JSON.stringify([Z,cam.x,cam.y])');
 for(const [n,z,x,y] of VW){ g.ev(`Z=${z};cam.x=${x};cam.y=${y};clampCam()`); g.frame(g.T()+n.charCodeAt(0)*100); fs.writeFileSync(OUT+'.v'+n+'.png',g.cvOf(d.getElementById('cv')).toBuffer('image/png')); }
 g.ev(`[Z,cam.x,cam.y]=${keep}`);
 if(process.env.DUMP) await require('./dump.js')(g,OUT,files); await pass(3); fs.writeFileSync(OUT+'.errs',[...new Set(g.errs)].join('\n'));
 process.exit(0); })().catch(e=>{ console.log(e); process.exit(1); });
