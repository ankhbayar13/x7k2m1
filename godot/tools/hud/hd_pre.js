const fs=a.fs, D={}, IM={}; const J=s=>JSON.parse(ev('JSON.stringify('+s+')')||'null');
const wait=n=>a.tick(n);
// put(name, source, [group, width, height, cut]) : name in the pack; source: path, data or html with an <img>
const put=(n,src,g,w,h,c)=>{ src=String(src||''); if(src.includes('<')){ const m=/src="([^"]+)"/.exec(src); src=m?m[1]:''; if(/^#img/.test(src)) src=([...a.g.SID].find(x=>'#'+x[1]===src)||[''])[0]; } if(!src){ miss.push(n); return ''; } IM[n]=[src,g||'hud',w||150,h||150,c||'']; return n; };
const miss=[]; const ico=(k,n,g,w,h)=>put(n||'i_'+k,ev('(()=>{try{return ico("'+k+'",96)||""}catch(e){return ""}})()'),g,w,h);
const emo=(ch,n,g)=>put(n,ev('(()=>{const c='+JSON.stringify(ch)+';const x=window.EMXU&&EMXU[c];if(x)return x;if(EMJ[c]==="stone"&&window.STONEI)return STONEI;return IC["gi_"+EMJ[c]]||""})()'),g,110,110);
const spr=(k,n,g,w,h,c)=>put(n,ev('(SPRDATA['+JSON.stringify(k)+']||[""])[0]'),g,w,h,c);
const txt=h=>{ const e=a.d.createElement('div'); e.innerHTML=h; return e.textContent.replace(/\s+/g,' ').trim(); };
const fin=async p=>{ const L={}; for(const [n,q] of Object.entries(IM)){ try{ fs.writeFileSync('/tmp/god/hs/'+n+'.img',await a.g.getBuf(q[0].replace(/\?v=.*$/,''))); L[n]=q.slice(1); }catch(e){ miss.push(n+' '+String(q[0]).slice(0,60)); } } fs.writeFileSync('/tmp/god/hd/'+p+'.json',JSON.stringify({d:D,im:L})); return p+' '+Object.keys(L).length+' pictures, missing: '+miss.join(' ')+' json '+JSON.stringify(D).length; };
