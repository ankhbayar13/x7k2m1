// keeps the real game running: node srv.js W H DPR PORT ; POST js -> result. helpers: win(key,name)
const [W,H,D,PORT]=process.argv.slice(2).map(Number); const fs=require('fs'),crypto=require('crypto'),http=require('http'); fs.mkdirSync('w',{recursive:true});
(async()=>{ const g=await require('./h.js')({W,H,dpr:D}); const w=g.w,d=w.document,P=w.Element.prototype;
 P.getBoundingClientRect=function(){ return {x:0,y:0,left:0,top:0,width:W,height:H,right:W,bottom:H}; };
 for(const k of ['offsetWidth','clientWidth','scrollWidth']) Object.defineProperty(w.HTMLElement.prototype,k,{configurable:true,get(){ return W-24; }});
 for(let i=0;i<14;i++){ await g.wait(300); g.frame(performance.now()); }
 console.log(require('./state.js')(g)); try{ d.getElementById('goBtn').click(); }catch(e){}
 const tick=async n=>{ for(let i=0;i<n;i++){ await g.wait(30); g.frame(performance.now()); } }; await tick(60);
 const files=new Map(), ex=s=>s.replace(/url\((['"]?)(data:[^'")]*(?:'[^)]*)?|blob:[^'")]*)\1\)|"(data:[^"]*|blob:[^"]*)"/g,(m,q,a,b)=>{ const u=a||b; let f=files.get(u); if(!f){ f='h'+crypto.createHash('md5').update(u).digest('hex').slice(0,10); files.set(u,f); } return a?`url(http://x/__u/${f})`:`"http://x/__u/${f}"`; });
 const kids=()=>[...d.body.children].filter(e=>!['SCRIPT','STYLE','CANVAS','LINK'].includes(e.tagName));
 const ser=e=>{ const fix={}; for(const [v,q] of g.SID) fix[q]=v; return ex(e.map(x=>x.outerHTML).join('\n').replace(/"#(img\d+)"/g,(m,q)=>'"'+fix[q]+'"').replace(/&quot;/g,"'")); };
 const save=async()=>{ fs.writeFileSync('w/all.css',ex([...d.querySelectorAll('style')].map(s=>s.textContent).join('\n'))); for(const [u,f] of files) if(!fs.existsSync('u/'+f)){ try{ fs.writeFileSync('u/'+f,await g.getBuf(u)); }catch(e){ console.log('nofile',u.slice(0,60)); } } };
 const api={g,w,d,tick,kids,ser,save,fs,W,H,win:async(name,sel)=>{ const e=sel?[...d.querySelectorAll(sel)]:kids(); fs.writeFileSync('w/'+name+'.html',ser(e)); fs.writeFileSync('w/'+name+'.cls',d.body.className); await save(); return e.length; }};
 const AF=Object.getPrototypeOf(async function(){}).constructor;
 http.createServer((q,r)=>{ let b=''; q.on('data',c=>b+=c); q.on('end',async()=>{ let o; try{ o=await new AF('a','ev',b)(api,s=>g.ev(s)); }catch(e){ o='ERR '+(e.stack||e); } r.end(typeof o==='string'?o:JSON.stringify(o,null,1)||'undefined'); }); }).listen(PORT,'127.0.0.1',()=>console.log('ready'));
})();
