const fs=a.fs, D={}, IM={}; const J=s=>JSON.parse(ev('JSON.stringify('+s+')')||'null');
const SRC=k=>ev('(()=>{const x=SPRDATA['+JSON.stringify(k)+'];return x?x[0]:""})()');
const put=(n,src)=>{ if(src) IM[n]=src; return src?n:''; };
ev('closeM();closeM()'); const KEEP=ev('JSON.stringify([S.bld,S.res,S.upg])');
D.maxb=ev('MAXB'); D.order=J('BKEYS'); D.breq=J('BREQ'); D.res=J('S.res'); D.animals=J('S.animals'); D.bld={};
const KS=Object.keys(J('BUILD')); const SN={hushuu:'Хөшөө',school:'Сургууль',tower:'Цамхаг',smith:'Дархан',suvarga:'Суварга',modcex:'Мод, чулуу',orders:'Караван'};
for(const k of KS){ const b={n:ev('BUILD["'+k+'"].n'),sn:SN[k]||ev('BUILD["'+k+'"].n'),d:ev('BUILD["'+k+'"].desc||""'),base:ev('BUILD["'+k+'"].cost||0'),lv:ev('S.bld["'+k+'"]||0'),c:[],w:[],s:[],e:[],t:[],f:[],p:[]};
 const L0=b.lv; for(let L=0;L<=25;L++){ ev('S.bld["'+k+'"]='+L); const j=e=>{ try{ return J(e); }catch(x){ return null; } }; const q=j('upNeedRes("'+k+'")')||{}, en=j('window.ecoNeed?ecoNeed("'+k+'"):{}')||{};
  if(k==='ger'){ const g=j('gerNeed()'); q.wood=g.wood; b.g=b.g||[]; b.g.push(g.grain); }
  b.c.push(j('upCost("'+k+'")')||0); b.w.push(q.wood||0); b.s.push(q.stone||0); b.e.push(en.esgii||0); b.t.push(j('upNeed("'+k+'")')||0); b.f.push(String(j('UPEFF["'+k+'"]?UPEFF["'+k+'"]('+Math.max(1,L)+'):""')||'').replace(/<[^>]*>/g,''));
  const sp=k==='hashaa'?'pen_honi':ev('(()=>{try{return bdims("'+k+'",'+Math.max(1,L)+').spr}catch(e){return BUILD["'+k+'"].spr||""}})()'); let src=SRC(sp)||SRC(ev('BUILD["'+k+'"].spr||""'))||''; if(!src) src=ev('(()=>{try{const h=window.brhPic?brhPic("'+k+'"):"";const m=/src="([^"]+)"/.exec(h);return m?m[1]:""}catch(e){return ""}})()'); b.p.push(src?put('b_'+(sp||k),src):''); }
 ev('S.bld["'+k+'"]='+L0); D.bld[k]=b; }
D.hm=J('["ger","ger2"].map(k=>Array.from({length:26},(_,L)=>hmCapAt(k,Math.max(1,L))))');
D.gerlow=J('gerLow()'); { const s=J('S.bld'); }
D.cap=[]; for(let L=0;L<=25;L++) D.cap.push(ev('(()=>{const o=S.bld.horgo;S.bld.horgo='+L+';const r=cap();S.bld.horgo=o;return r})()'));
D.sell=[]; for(let L=0;L<=25;L++) D.sell.push(ev('(()=>{const o=S.bld.market;S.bld.market='+L+';const r=sellMult();S.bld.market=o;return r})()'));
D.items=J('Object.fromEntries(Object.entries(ITEMS).map(([k,v])=>[k,[v.n,v.p]]))');
for(const k of ['meat','milk','wool','grain','wood','gold','alt','stone','airag','aaruul','tos','esgii','buuz','arkhi','eezgii','boortsog','shirdeg','guril','olz']){ let s=ev('RICON["'+k+'"]||""'); if(!s){ const h=ev('(()=>{try{return iconHTML("'+k+'",54)}catch(e){return ""}})()'); const m=/src="([^"]+)"/.exec(h); s=m?m[1]:''; } put('i_'+k,s); }
D.ws=J('Object.fromEntries(["airag","aaruul","tos","esgii","buuz"].map(k=>[k,{in:BUILD[k].proc.in,out:BUILD[k].proc.out,t:BUILD[k].proc.t,alt:WS2.D[k],eff:wrkEff(k),slots:wrkSlots(k),per:WSQI?0:0}]))'); D.wslv=ev('WS2.LV');
D.wk=J('wrkAlloc()'); D.wkmod=J('({eff:wrkEff("modcex"),slots:wrkSlots("modcex")})'); D.wkeff=J('Object.fromEntries(["modcex","airag","aaruul","tos","esgii","buuz"].map(k=>[k,Array.from({length:wrkSlots(k)+1},(_,i)=>0)]))');
D.pop=J('({t:popTotal(),m:popCap(),g:popGuardLim(gPostList().length),P:gPostList().length})'); D.npc=J('NPCS.map(n=>[n.n,n.role])');
D.tr=J('TR'); D.pw={}; for(const T of D.tr) D.pw[T.k]=J('Array.from({length:10},(_,i)=>balUnitPow(TR.find(x=>x.k==="'+T.k+'"),i))'); D.upu=J('Object.fromEntries(TR.map(T=>[T.k,Array.from({length:10},(_,i)=>upUnit(T,i))]))'); D.tt=J('Object.fromEntries(TR.map(T=>[T.k,ttArr(T.k)]))');
D.an=J('ANIMALS'); D.penlv=J('Object.fromEntries(Object.keys(PEN).map(t=>[t,penLv(t)]))'); D.pencap=[]; for(let L=0;L<=25;L++) D.pencap.push(L?5+5*Math.min(L,ev('PMAX'))+3*Math.max(0,L-ev('PMAX')):0); D.penreq=J('Object.fromEntries(Object.entries(PEN).map(([k,v])=>[k,v.req]))');
D.quota=ev('window.ecoQuota?ecoQuota():0'); D.brlim=J('[brLim(),brLoss()]');
for(let i=1;i<=ev('NPCS.length');i++) put('f_n'+i,SRC('npc'+i)); for(const x of ['honi','yamaa','uher','aduu','temee']) put('an_'+x,SRC('an_'+x));
for(const [k,v] of Object.entries(J('window.GIMG'))) put('g_'+k.replace(':','_'),v[0]);
for(const k of ['info','move','up','ger','war','horse','barter','sheep']){ const s=ev('(typeof IC!=="undefined"&&IC["rb_'+k+'"])||""'); if(s) put('rb_'+k,s); } D.rad=J('Object.fromEntries(Object.keys(BUILD).map(k=>{try{return [k,radBtns(k).map(b=>[b.im||"",b.a,b.t||""])]}catch(e){return [k,[]]}}))');
// research
const t=a.w.__tal; ev('S.bld.ger=12'); const NO=t.build(); t.buildW(); const nodes={}; for(const b of ['m','e','c','w']) nodes[b]=NO[b].map(n=>{ const o={id:n.id,n:n.n,x:n.x,y:n.y,cc:n.cc||'#fff',ic:n.wd?'wd_'+n.wd+n.st:'r_'+n.ic,tier:n.tier||0,par:n.par?n.par.id:null,par2:(n.par2||[]).map(p=>p.id),hub:n.hub?1:0,ci:n.ci==null?-1:n.ci,wd:n.wd||'',st:n.st||0};
  if(n.wd){ const q=t.wSt(n.wd)[n.st]; o.d=q.d; o.c=[q.c]; o.nm=t.wNm(n.wd); put(o.ic,t.wSrc(n.wd,n.st)); } else { o.c=[0,1,2,3,4].map(l=>t.cost(n,l)); o.s=[0,1,2,3,4].map(l=>t.secs(n,l)); o.f=[1,2,3,4,5].map(l=>t.effTxt(n,l)); put(o.ic,t.IC(n.ic)); } return o; });
D.tal={n:nodes,cols:Object.fromEntries(['m','e','c','w'].map(b=>[b,NO['_c'+b]])),h:Object.fromEntries(['m','e','c','w'].map(b=>[b,NO['_h'+b]])),tabs:t.TABS.map(x=>({b:x.b,n:x.n,ic:'r_'+x.ic})),ak:[1,2,3].map(l=>({c:t.akCost(l),s:t.akSecs(l),g:t.akGer(l)})),ic:'r_c6'}; for(const x of t.TABS) put('r_'+x.ic,t.IC(x.ic)); put('r_c6',t.IC('c6'));
// cards of the building list
D.cards={}; for(const tb of ['life','fac','army','stat']){ ev('openM("barilga");setBTab("'+tb+'")'); await a.tick(4); D.cards[tb]=[...a.d.querySelectorAll('#hbio .rmn,#hbio .rc')].map(c=>{ const q=s=>{ const e=c.querySelector(s); return e?e.textContent:''; }, im=c.querySelector('.bkpic img'); const n=q('h3'), oc=(c.querySelector('.bkpic').getAttribute('onclick')||c.getAttribute('onclick')||''); let src=im?im.getAttribute('src'):''; if(src&&src[0]==='#') src=[...a.g.SID].find(x=>x[1]===src.slice(1))[0]; const id='c_'+tb+'_'+c.parentNode.children.length+n; const key='cp'+Object.keys(D.cards).length+'_'+[...c.parentNode.children].indexOf(c); return {n,oc,lv:q('.rlv'),tx:q('.rs'),bt:[...c.querySelectorAll('.rb')].map(b=>[b.textContent,b.getAttribute('onclick')]),lk:c.classList.contains('lk9')?1:0,nw:q('.rnw'),ar:q('.rar'),im:put(key,src)}; }); }
ev('closeM();'); const k0=JSON.parse(KEEP); a.w.__k=KEEP; ev('(()=>{const k=JSON.parse(window.__k);S.bld=k[0];S.res=k[1];S.upg=k[2]})()');
const G=a.g; let miss=[]; for(const [n,s] of Object.entries(IM)){ try{ fs.writeFileSync('/tmp/god/wsrc/'+n+'.img',await G.getBuf(s)); }catch(e){ miss.push(n+' '+String(s).slice(0,50)); } }
fs.writeFileSync('/tmp/god/win.json',JSON.stringify(D)); return [Object.keys(IM).length,miss,Object.keys(D),JSON.stringify(D).length];
