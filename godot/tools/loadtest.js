// node loadtest.js SCENARIO [page folder] : runs the page's loader against a net that breaks (tools/page.html); no browser, no phone
const http=require('http'),fs=require('fs'),crypto=require('crypto'),zlib=require('zlib'),P=process.argv[3]||'/home/user/godot-page',WB=process.env.WEB||'/mnt/project-files/tal-nutgiin-khaan-godot/web',SC=process.argv[2];
const T0=Date.now(),sec=()=>(Date.now()-T0)/1000,RATE=+process.env.RATE||12e6; // bytes a second for the whole net
let net=true,sent={},hits={},socks=new Set(),rangeSeen=0,faults=0;
const S={
 clean:{range:1}, slowseq:{range:1,seq:1,rate:700e3},
 drop:{range:1,cut:(f,n)=>n<=3?300e3+n*200e3:0}, dropnorange:{range:0,cut:(f,n)=>n<=2?900e3:0}, badrange:{range:'bad',cut:(f,n)=>n<=1?900e3:0}, short:{range:1,short:1,cut:(f,n)=>n<=1?500e3:0},
 stall:{range:1,hang:(f,n)=>n==1&&/engine|ents1/.test(f)?700e3:0}, hanghead:{range:1,nohead:(f,n)=>n==1&&/game/.test(f)}, 
 offline:{range:1,off:[[.9,9]],rate:9e6}, longoff:{range:1,off:[[.9,45]],rate:9e6,noonline:1}, press:{range:1,off:[[.9,31]],rate:9e6,noonline:1,press:33},
 starthang:{range:1,off:[[0,6]]}, missing:{range:1,miss:/game-v\d+\.2/}, missjs:{range:1,miss:/^index\.js/}, e503:{range:1,busy:(f,n)=>n<=2}, big:{range:1,extra:/ents2/}, old:{range:1,unsupported:1},
}[SC]; let rate=S.rate||RATE;
const srv=http.createServer(async(q,r)=>{ const f=decodeURIComponent(q.url.slice(1)); hits[f]=(hits[f]||0)+1; const n=hits[f]; socks.add(q.socket); q.socket.on('close',()=>socks.delete(q.socket));
 if(!net){ q.socket.destroy(); return; }
 if(S.miss&&S.miss.test(f)){ r.writeHead(404); return r.end('no'); } if(S.busy&&S.busy(f,n)){ r.writeHead(503); return r.end(); }
 let p=P+'/'+f; if(!fs.existsSync(p)) p=WB+'/'+f; if(!fs.existsSync(p)){ r.writeHead(404); return r.end(); } let b=fs.readFileSync(p); if(S.extra&&S.extra.test(f)) b=Buffer.concat([b,Buffer.from('xx')]);
 if(S.nohead&&S.nohead(f,n)) return; let a=0; const g=/bytes=(\d+)-/.exec(q.headers.range||''); if(g) rangeSeen++;
 if(g&&S.range){ a=+g[1]; r.writeHead(206,{'Content-Range':`bytes ${S.range=='bad'?a+7:a}-${b.length-1}/${b.length}`,...(S.short?{}:{'Content-Length':b.length-a})}); if(S.range=='bad') a+=7; } else r.writeHead(200,S.short?{}:{'Content-Length':b.length});
 const cut=S.cut&&S.cut(f,n)||0,hang=S.hang&&S.hang(f,n)||0; let k=0;
 while(a<b.length){ if(!net||r.destroyed) return; if(cut&&k>cut){ faults++; if(S.short) return r.end(); q.socket.destroy(); return; } if(hang&&k>hang){ faults++; return; }
  await turn(f); const c=b.subarray(a,a+65536); r.write(c); a+=c.length; k+=c.length; sent[f]=(sent[f]||0)+c.length; } r.end(); });
let free=Date.now(),act=[]; async function turn(f){ if(S.seq){ if(!act.includes(f)) act.push(f); while(act[0]!==f) await new Promise(s=>setTimeout(s,20)); clearTimeout(turn.t); turn.t=setTimeout(()=>act.shift(),60); } const t=Math.max(Date.now(),free); free=t+65536/rate*1000; await new Promise(s=>setTimeout(s,Math.max(0,t-Date.now()))); }
srv.listen(0,'127.0.0.1',async()=>{ const base='http://127.0.0.1:'+srv.address().port+'/'; const L={},DL={}; const log=[]; let pc=-1,mono=true;
 const el=n=>{ const e={style:{},hidden:n==='again'}; let t=''; Object.defineProperty(e,'textContent',{get:()=>t,set:v=>{ if(v!==t&&n==='st'){ t=v; const m=/(\d+)%/.exec(v); if(m){ if(+m[1]<pc||+m[1]>100) mono=false; pc=+m[1]; if(+m[1]%20&&!/Инт|Нээ|чад/.test(log.at(-1)||'x')) return; } log.push(sec().toFixed(1)+' '+v); } }}); return e; };
 const E={st:el('st'),load:el('load'),again:el('again'),bar:el('bar')}; let hid=true; Object.defineProperty(E.again,'hidden',{get:()=>hid,set:v=>{ if(v!==hid){ hid=v; log.push(sec().toFixed(1)+(v?' [button away]':' [BUTTON]')); } }});
 const nav={onLine:true}; const sha=b=>crypto.createHash('sha1').update(b).digest('hex').slice(0,10); let ran=null,pics={};
 class Eng{ static getMissingFeatures(){ return S.unsupported?['WebGL2']:[]; } preloadFile(b,p){ pics[p]=sha(Buffer.from(b)); } copyToFS(){} async startGame(){ const w=await win.fetch('index.wasm'),k=await win.fetch('index.pck'); const wb=Buffer.from(await w.arrayBuffer()),kb=Buffer.from(await k.arrayBuffer()); ran={wasm:sha(wb),pck:sha(kb)}; } }
 const rf=(u,i)=>fetch(/^http/.test(u)?u:base+u,i); const win={fetch:rf};
 const doc={hidden:false,getElementById:n=>E[n],querySelector:()=>E.bar,addEventListener:(k,f)=>{ (DL[k]=DL[k]||[]).push(f); },createElement:()=>({}),body:{appendChild:e=>{ rf(e.src).then(r=>r.ok?r.arrayBuffer():Promise.reject()).then(()=>{ globalThis.Engine=Eng; e.onload(); },()=>e.onerror()); }}};
 if(SC==='old') ; for(const [a,z] of S.off||[]){ setTimeout(()=>{ net=false; faults++; if(!S.noonline) nav.onLine=false; for(const s of socks) s.destroy(); },a*1000); setTimeout(()=>{ net=true; if(!S.noonline){ nav.onLine=true; (L.online||[]).forEach(f=>f()); } log.push(sec().toFixed(1)+' (net back)'); },z*1000); }
 if(S.press) setTimeout(()=>{ log.push(sec().toFixed(1)+' (pressed, button '+(hid?'hidden':'shown')+')'); E.again.onclick(); },S.press*1000);
 const page=fs.readFileSync(P+'/index.html','utf8'),code=[...page.matchAll(/<script>([\s\S]*?)<\/script>/g)][0][1].replace('return quietly()','return').replace(/quietly\(\);/,'');
 if(/src="index.js"/.test(page)) globalThis.Engine=Eng;
 console.warn=()=>{}; const ce=console.error; console.error=()=>{};
 new Function('window','document','navigator','location','addEventListener',code)(win,doc,nav,{hash:''},(k,f)=>{ (L[k]=L[k]||[]).push(f); });
 let mem=0; const t=setInterval(()=>{ mem=Math.max(mem,process.memoryUsage().rss); if(E.load.style.display==='none'||/чадсангүй|дэмжих/.test(E.st.textContent)||sec()>110){ clearInterval(t); setTimeout(fin,1500); } },100);
 const end=()=>{}; function fin(){ let ok='-'; if(ran){ const W=sha(zlib.gunzipSync(Buffer.from(fs.readFileSync(WB+'/engine.wasm.gz.b64.txt','latin1'),'base64'))),K=sha(fs.readFileSync('/tmp/god/web/index.pck')); const pk=Object.entries(pics); ok=ran.wasm===W&&ran.pck===K&&pk.length===5&&pk.every(([p,h])=>h===sha(fs.readFileSync(P+p))); }
  const tot=Object.values(sent).reduce((a,b)=>a+b,0); console.log(`== ${SC}: opened ${E.load.style.display==='none'} at ${(sec()-1.5).toFixed(1)}s, data right ${ok}, bar only forward ${mono}, faults ${faults}, range asked ${rangeSeen}, sent ${(tot/1e6).toFixed(1)} MB\n   `+log.join(' | ')); process.exit(); }
});
