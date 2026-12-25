// node oldv.js PORT : the current game on a virtual clock
const http=require('http');
(async()=>{ const g=await require('./hv.js')({W:1688,H:780,dpr:1,virtual:true,t0:+process.argv[3]||undefined}); for(let i=0;i<90;i++){ await g.wait(60); g.adv(60,30); }
 const AF=Object.getPrototypeOf(async function(){}).constructor; const a={g,w:g.w,d:g.w.document,wait:g.wait};
 http.createServer((q,r)=>{ let b=''; q.on('data',c=>b+=c); q.on('end',async()=>{ let o; try{ o=await new AF("a","ev","require",b)(a,s=>g.ev(s),require); }catch(e){ o='ERR '+(e.stack||e); } r.end(typeof o==='string'?o:JSON.stringify(o)||'undefined'); }); }).listen(+process.argv[2]||7802,'127.0.0.1',()=>console.log('ready',g.errs.length)); })();
