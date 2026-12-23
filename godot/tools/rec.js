// records one full day (150 s) of the real game's people and animals: SE=season node rec.js OUTDIR
const fs=require('fs'); const [OUT]=[process.argv[2]], SE=+process.env.SE;
(async()=>{ const t0=Date.now(); const g=await require('./h.js')({W:390,H:844,dpr:2}); const w=g.w;
 for(let i=0;i<14;i++){ await g.wait(300); g.frame(performance.now()); }
 console.log(require('./state.js')(g)); for(let i=0;i<40;i++){ await g.wait(50); g.frame(performance.now()); }
 let n=Math.floor(Date.now()/7.2e6)*7.2e6+SE*1.8e6+2*150000, p=performance.now(); w.__D=()=>n; w.__P=()=>p; g.ev('Date.now=()=>__D(); performance.now=()=>__P();');
 const up=k=>{ for(let i=0;i<k;i++){ n+=50; p+=50; g.ev('try{update(0.05)}catch(e){}'); } };
 const cut=+(process.env.CUT||1); const t1=Date.now(); up(3000*cut|0); console.log('warm',Date.now()-t1,'boot',t1-t0);
 g.ev(`car=null; window.__L=ents.filter(e=>!e.raid); window.__K=[]; window.__I=['']; window.__X=[];
  window.__meta=()=>JSON.stringify(__L.map(q=>({kind:q.kind,type:q.type||'',fr:!!q.friend,idx:q.idx??-1,base:entBase(q)||'',cx:entCx(q),w:entW(q),h:entH(q),hx:q.hx||0,nm:q.kind==='person'?NPCS[q.idx].n:(q.name||''),role:q.kind==='person'?NPCS[q.idx].role:(q.role||'')})));
  window.__snap=()=>{ const o=[]; for(const e of __L){ const on=ents.includes(e)&&!e._in; let f={k:''}; try{ f=entFrame(e)||f; }catch(x){} let i=__K.indexOf(f.k); if(i<0) i=__K.push(f.k)-1; let c=__I.indexOf(e.icon||''); if(c<0) c=__I.push(e.icon)-1;
    const s=e.say?(typeof e.say==='string'?e.say:(e.say.t||e.say.s||JSON.stringify(e.say))):''; if(s!==(e.__s||'')){ e.__s=s; __X.push([o.length/7,s]); }
    o.push(e.x,e.y,i,(f.fl?1:0)|(f.br?2:0)|(f.bob?4:0)|(f.fly?8:0)|(on?16:0)|(e.moving?32:0)|((e.dir<0)?64:0),f.sb==null?0:1+f.sb*100,c,f.sb==null?0:1); } const x=__X; __X=[]; return JSON.stringify([o,x]); };`);
 const N=1500*cut|0, rows=[], say=[]; for(let i=0;i<N;i++){ const [o,x]=JSON.parse(g.ev('__snap()')); rows.push(o); x.forEach(q=>say.push([i,...q])); up(2); }
 const meta=JSON.parse(g.ev('__meta()')), K=JSON.parse(g.ev('JSON.stringify(__K)')), I=JSON.parse(g.ev('JSON.stringify(__I)')), m=meta.length;
 // columns per being, delta coded: x,y (1/16 unit) k flags step icon
 const cols=[]; const q=[v=>Math.round((v+64)*16),v=>Math.round((v+64)*16),v=>v,v=>v,v=>Math.round(v),v=>v]; const buf=Buffer.alloc(m*6*N*2); let at=0;
 for(let c=0;c<6;c++) for(let e=0;e<m;e++){ let pv=0; for(let i=0;i<N;i++){ const v=q[c](rows[i][e*7+c])&65535; buf.writeUInt16LE((v-pv)&65535,at); at+=2; pv=v; } }
 const lo=Buffer.alloc(buf.length); const half=buf.length/2; for(let i=0;i<half;i++){ lo[i]=buf[2*i]; lo[half+i]=buf[2*i+1]; }
 fs.mkdirSync(OUT+'/rec',{recursive:true}); fs.writeFileSync(OUT+'/rec/day'+SE+'.bin',lo);
 // pictures that the day needs and the village does not have yet
 const V=JSON.parse(fs.readFileSync(OUT+'/village.json')), SPR=g.ev('SPR'), NWAX=g.ev('NWAX'), szOf=g.ev('szOf'), sprH=g.ev('sprH'), add={};
 for(const k of K){ if(!k||V.spr[k]) continue; const s=SPR[k]; if(!s) { console.log('no',k); continue; } let tn=null; for(const o in V.spr) if(SPR[o]&&SPR[o].img===s.img){ tn=V.spr[o][0]; break; }
  if(!tn){ let fk=k; for(const o in SPR) if(SPR[o].img===s.img){ fk=o; break; } tn=fk.replace(/(_[flbr])0$/,'$1'); const im=s.img.tagName==='CANVAS'?g.cvOf(s.img):s.img.__im, c=g.C.createCanvas(im.width,im.height); c.getContext('2d').drawImage(im,0,0); fs.writeFileSync(OUT+'/tex/'+tn+'.webp',c.toBuffer('image/webp',90)); }
  add[k]=[tn,s.sx||0,s.sy||0,s.iw,s.ih,szOf(k)||0,sprH(k)||0,NWAX[k]??-1]; }
 const ic={}; for(const c of I) if(c){ const v=w.NICN&&w.NICN[c]; if(v){ const f='ic'+[...c].map(z=>z.codePointAt(0).toString(16)).join('_'); fs.writeFileSync(OUT+'/ui/'+f+'.webp',Buffer.from(v[0].split(',')[1],'base64')); ic[c]=[f,v[1],v[2]]; } else ic[c]=null; }
 fs.writeFileSync(OUT+'/rec/day'+SE+'.json',JSON.stringify({n:N,ents:meta,K,I,ic,say,add})); console.log('done',m,N,K.length,'add',Object.keys(add).length,I.join(' '),'say',say.length,'gz',require('zlib').gzipSync(lo,{level:9}).length,(Date.now()-t0)/1e3+'s'); process.exit(0); })().catch(e=>{console.log(e);process.exit(1)});
