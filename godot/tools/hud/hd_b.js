// quests, day and week, wheel, season, laws, clan council, clan
const IDX=fs.readFileSync('/tmp/ref/idx.html','utf8'); const lit=(n,from)=>{ let i=IDX.indexOf(n,from?IDX.indexOf(from):0); i=IDX.indexOf('[',i); let d=0,q='',j=i; for(;;j++){ const c=IDX[j]; if(q){ if(c==='\\') j++; else if(c===q) q=''; continue; } if("'\"`".includes(c)){ q=c; continue; } if(c==='['||c==='{') d++; if(c===']'||c==='}'){ d--; if(!d) break; } } return Function('return '+IDX.slice(i,j+1))(); };
let src=fs.readFileSync('/home/claude/x7k2m1/bal/qst.js','utf8').replace('W.q3Mig = mig;','W.q3Mig = mig; W.__q={M:mainList,R:rewOf,S:SIDE,sg:sideGoal,gc:gcost,c:cRew,av:avl,rq:req,NM:NM,bal:balR}; return;');
a.w.__qsrc=src; ev('window.__qst=0; (0,eval)(window.__qsrc)');
D.q={M:J('__q.M().map(q=>({id:q.id,t:q.t,g:q.g,ty:q.ty,k:q.k||"",key:q.key(),r:__q.R(q)}))'),S:J('__q.S.map(s=>({id:s.id,c:s.c.replace(/^\\S+ /,""),u:s.u,T:s.T.map((x,i)=>__q.sg(s,i)),t:s.T.map((x,i)=>s.t(__q.sg(s,i))),it:s.it||{}}))'),
 lvk:J('[...Array(26)].map((_,i)=>i?lvK(i):0)'),gc:J('[...Array(26)].map((_,i)=>i?__q.gc(i):0)'),camp:J('CAMP.map(c=>c.n)'),alt1:J('__q.bal({alt:1}).alt||0'),req:J('Object.keys(BUILD).map(k=>[k,__q.rq(k),__q.NM(k)])'),nms:J('ENEMIES.map(e=>e.n)')};
D.q.dq=J('DQ.map(q=>[q.k,q.n,q.g,q.r.gold,q.r.alt||0])');
D.law=lit('var LAWS=['); D.dec=lit('DEC=[','Клан чуулган')||[]; if(!D.dec[0]||!D.dec[0].n) D.dec=lit('DEC=[');
D.clan={n:J('CLN.map(q=>[q.n,q.c,q.x,q.y])'),te:J('ALTN.map(t=>({tab:t.tab,id:t.id,row:t.row,n:t.n,e:t.e,mx:t.mx,k:t.k,v:t.v,f:[...Array(t.mx+1)].map((_,l)=>l?t.fmt(t.v*l):"")}))'),it:J('aliShopItems().map(x=>[x.id,x.e,x.n,x.c,x.lim])')};
D.sup=J('SUP'); D.mail=J('S.mail.map(m=>[m.t.replace(/^[^А-Яа-яЁёӨөҮүA-Za-z0-9]+/,""),m.b])');
D.tips=J('typeof TIPS!=="undefined"?TIPS:[]');
for(const i of [0,1,2]) spr('pack'+i,'sup'+i,'hud',170,170);
const E={met:'👋',tat:'⚔',won:'🏹',win:'🏆',trp:'🛡',hro:'🦸',hlv:'🎓',hst:'⭐',gear:'⚒',rs:'🔬',ta:'👥',wm:'🐎',wk:'🏰',camp:'🗺',sell:'💰',ord:'📦',wsq:'🏭',herd:'🐑',col:'🧺',nd:'🏇',war:'⚔',help:'🤝',gift:'🎁',shop:'🏪',king:'👑',log:'📜',chat:'💬',door:'🚪',ann:'📢',set:'⚙',law:'⚖',coin:'🏅',vote:'🗳',box:'📦',mail:'✉',find:'🔍',flag:'🚩',list:'📋',ppl:'👥',day:'📅',q:'🎯',sick:'✚',up:'⬆',bow:'🎯',nav:'🧭',vase:'🏺',pick:'⛏',heart:'❤',sword:'🗡',tri:'🔱',book:'📚',camel:'🐪',spd:'⚡',card:'🎴',star:'⭐',yes:'👍',no:'👎',one:'👤',inv:'📣',mus:'🎵',cld:'☁',hlp:'❓',man:'📖',pow:'⚡'};
for(const [k,e] of Object.entries(E)) emo(e,'e_'+k,'hud');
for(const k of ['q_daily','q_letter','q_ch1','q_ch2','q_ch3','q_weekly']) ico(k,'i_'+k,'hud',110,110);
put('pt_wheel','rts/pt_wheel.webp','hud',560,560); put('pt_ptr','rts/pt_ptr.webp','hud',90,150);
D.q.cs=J('CAMP.map((c,i)=>CSN(i))'); D.q.tg=J('(()=>{const g=wmGen();return g.ks.concat(g.camps).map(e=>({id:e.id,t:e.t,n:e.n||"",p:e.p,lv:e.lv||0}))})()');
const FLG=[11,1,6,2,7,8,14,3,17,9,4,5,10,12,13,15,16,18,19,20]; FLG.forEach((n,i)=>put('flag'+i,'rts/flag'+String(n).padStart(2,'0')+'.webp','flag',110,166));
for(const i of [1,2,3]) put('medal'+i,'rts/medal'+i+'.webp','flag',90,110); put('trophy','rts/trophy.webp','flag',170,170);
for(const [k,n] of [['met','emx_elder'],['wk','trophy'],['wsq','emx_jar'],['vote','emx_order'],['hp','emx_clinic'],['shop','shu_yurt'],['pers','emx_person'],['mail2','emx_inmail']]) put('e_'+k,'rts/'+n+'.webp','hud',100,100);
for(const k of ['clan','friend','chat','mail','login']) put('b'+k,'rts/bg_'+k+'.webp','bgt',1024,574,'bg');
