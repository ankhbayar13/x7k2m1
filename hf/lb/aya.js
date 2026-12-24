/* Түүхэн аян (хэвтээ): бүлэг сонгох (hf/ay/ch.html), үеийн шатрын самбар (hf/ay/st.html), авдрын шагнал, Хэцүү горим, бүлгийн хөгжим.
   Ахиц: S.camp.done / join / rs хуучнаараа. Нэмэлт: S.camp.bx = нээгээгүй авдар, S.camp.hd = Хэцүү горимын ахиц {done,rs}. */
(function(){
  const VER='7',$i=id=>document.getElementById(id),num=v=>Math.max(0,Math.round(v||0));
  const STL={P:'Хүү',R:'Тэрэг',B:'Тэмээ',Q:'Бэрс',K:'Ноён'};
  const HT={};let CI=0,HD=0,RES=null,scr='';
  const C=()=>{cpInit();S.camp.rs=S.camp.rs||{};S.camp.bx=S.camp.bx||{};return S.camp;};
  const H=()=>{const c=C();return c.hd=c.hd||{done:{},rs:{}};};
  const st=h=>h?H():C(), key=(ci,s)=>ci+':'+s, bk=(ci,s,h)=>(h?'h':'')+key(ci,s);
  const off=ci=>{let o=0;for(let k=0;k<ci;k++)o+=CSN(k);return o;};
  /* Хэцүү горимын шагналын суурь (зоос 48 мянга → ~500 мянга); дайсны хүч нь ayNeed */
  const hP=(ci,s)=>Math.round(400000*Math.pow(10.4,(off(ci)+s)/(off(30)-1))*(s===CSN(ci)-1?1.5:1));
  const P=(ci,s,h)=>ayNeed(ci,s,h);
  const G=(ci,s,h)=>h?Math.round(hP(ci,s)*.12):Math.round(campRwP(ci,s)*.45), M=(ci,s,h)=>h?Math.round(hP(ci,s)*.03):Math.round(campRwP(ci,s)*.12);
  const doneN=(ci,h)=>{const d=st(h).done;let n=0;while(n<CSN(ci)&&d[key(ci,n)])n++;return n;};
  const tell=t=>{try{say(t);}catch(e){}}, sv=()=>{try{refresh();}catch(e){try{save();}catch(x){}}};
  /* ---- хөгжим: 30 бүлэг тус бүр өөрийн аятай (файлын эхэн, төгсгөлд 0.25 сек илүүдэлтэй тул завсаргүй эргэнэ) ---- */
  const LEN={1:57.4,2:56.2,3:57.4,4:57.4,5:57.4,6:57.4,7:55.2,8:56.4,9:48.6,10:55.85,11:57.4,12:57.4,13:57.4,14:57.35,15:57.35,16:57.4,17:57.35,18:57.4,19:57.4,20:57.4,21:57.4,22:57.4,23:57.25,24:57.4,25:53.45,26:57.4,27:57.4,28:54.4,29:57.4,30:57.4},BUF={};let AC=null,mcur=null,want=0;
  const mOn=()=>{try{return MUSV.on&&localStorage.getItem('aymu')!=='0';}catch(e){return true;}};
  const vol=()=>{let v=.3;try{v=MUSV.vol;}catch(e){}return v<=0?0:Math.min(.8,Math.max(.12,v*1.6));};
  function stopM(){want=0;if(!mcur)return;const c=mcur,t=AC.currentTime;mcur=null;try{c.g.gain.cancelScheduledValues(t);c.g.gain.setValueAtTime(c.g.gain.value,t);c.g.gain.linearRampToValueAtTime(0,t+.5);c.s.stop(t+.55);}catch(e){}}
  async function playM(ci){const k=ci+1;if(!mOn()||!LEN[k]){if(mcur){stopM();try{musPlay('village');}catch(e){}}want=0;return;}if(mcur&&mcur.k===k)return;stopM();want=k;
    try{if(!AC){const A=window.AudioContext||window.webkitAudioContext;if(!A)return;try{AC=new A({sampleRate:32000});}catch(e){AC=new A();}}if(AC.state!=='running')await AC.resume();if(!BUF[k]){await new Promise(o=>setTimeout(o,650));if(want!==k)return;for(const q in BUF)delete BUF[q];}
      const b=await(BUF[k]||(BUF[k]=fetch('hf/ay/m'+k+'.mp3').then(r=>{if(!r.ok)throw 0;return r.arrayBuffer();}).then(a=>new Promise((o,x)=>AC.decodeAudioData(a,o,x))).catch(e=>{delete BUF[k];throw e;})));
      for(const q in BUF)if(+q!==want&&+q!==k)delete BUF[q];if(want!==k||mcur||!frame())return;
      try{Object.keys(MUSV.a).forEach(x=>MUSV.a[x].pause());}catch(e){}
      const s=AC.createBufferSource(),g=AC.createGain(),t=AC.currentTime;s.buffer=b;s.loop=true;s.loopStart=.25;s.loopEnd=.25+LEN[k];g.gain.setValueAtTime(0,t);g.gain.linearRampToValueAtTime(vol(),t+.9);s.connect(g).connect(AC.destination);s.start(t,.25);mcur={s,g,k};}catch(e){}}
  document.addEventListener('visibilitychange',()=>{if(AC)try{document.hidden?AC.suspend():AC.resume();}catch(e){}});
  /* ---- давхарга ---- */
  const css=document.createElement('style');css.textContent='body:has(#chs.lbay:not([style*="none"])) #dayph{visibility:hidden}#chs.lbay{background:#0c0a10}#chs.lbay iframe{position:absolute;inset:0;width:100%;height:100%;border:0;display:block}';document.head.appendChild(css);
  const frame=()=>{const e=$i('chs');return e&&e.classList.contains('lbay')&&e.style.display!=='none'?e:null;};
  /* iPhone санах ой: хаагдсан дэлгэцийн canvas, зургийг шууд чөлөөлнө (үгүй бол Safari хуудсыг хааж, тоглоом эхнээсээ ачаалдаг байсан) */
  const freeC=l=>{l.forEach(c=>{try{c.width=c.height=0;}catch(e){}});};
  function drop(e){try{const d=e.firstChild&&e.firstChild.contentDocument;if(d){freeC(d.querySelectorAll('canvas'));d.querySelectorAll('img').forEach(i=>i.removeAttribute('src'));}}catch(x){}e.remove();}
  let KH=0,KC=-1;   /* KH: тулаанаас буцахад Хэцүү горим хэвээр; KC: Баатраас буцах бүлэг */
  function shut(){stopM();const e=$i('chs');if(e)drop(e);scr='';KH=0;}
  function hide(){stopM();const e=$i('chs');if(!e)return;KH=scr==='st'?1:0;drop(e);scr='';}
  function show(p){try{closeM();}catch(e){}let e=$i('chs');if(e&&!e.classList.contains('lbay')){e.remove();e=null;}
    if(!e){e=document.createElement('div');e.id='chs';e.className='lbay';document.body.appendChild(e);}
    e.style.display='';if(scr===p&&e.firstChild)return false;scr=p;if(e.firstChild){drop(e);document.body.appendChild(e);e.innerHTML='';}const f=document.createElement('iframe');e.appendChild(f);
    /* srcdoc: хуудас шилжилт биш тул service worker үүнийг нүүр хуудас гэж кэшлэхгүй */
    (HT[p]||(HT[p]=fetch('hf/ay/'+p+'.html?v='+VER).then(r=>{if(!r.ok)throw 0;return r.text();}).catch(x=>{delete HT[p];throw x;}))).then(h=>{if(f.isConnected)f.srcdoc=h.replace('<head>','<head><base href="'+new URL('hf/ay/',location.href.split('#')[0]).href+'">');}).catch(()=>{tell('Интернэт холболтоо шалгаад дахин оролдоно уу');shut();});return true;}
  function openCh(){try{cancelPlace();deselect();}catch(e){}C();show('ch');}
  let JC=-1,JJ=0;   /* самбараас гарахад орсон бүлэг дээрээ үлдэнэ; тэр бүлгийг дөнгөж дуусгасан бол дараагийнх */
  function openSt(ci){CI=ci;if(ci!==JC){JC=ci;JJ=!!C().join[ci];}const r=RES&&RES.ci===ci?RES:null;if(r)HD=r.h;else if(scr!=='st'&&!KH)HD=0;KH=0;if(!show('st')){const f=$i('chs').firstChild,w=f&&f.contentWindow;RES=null;if(w&&w.rdyy)w.back(ci,HD,r);else{RES=r;}}playM(ci);}
  ['wmOpen'].forEach(n=>{try{const f=window[n];if(typeof f==='function'){const w=function(){if($i('chs')&&$i('chs').classList.contains('lbay'))shut();return f.apply(this,arguments);};window[n]=w;}}catch(e){}});
  chsOpen=function(){openCh();};window.chsOpen=chsOpen;
  const _om=openM;openM=function(k){if(k==='camp'&&!(typeof wLocked==='function'&&wLocked(k))){try{radClose();}catch(e){}openCh();return;}
    if(typeof k==='string'&&k.indexOf('cmap:')===0){try{radClose();}catch(e){}window.CPNEXT=null;openSt(+k.slice(5));return;}return _om.apply(this,arguments);};
  /* хаанаас ч дуудсан хуучин бичигтэй цонх гарахгүй: шатрын самбар нээнэ (тулаан зөвхөн самбараас, skip=1) */
  const _st=campStart;campStart=function(ci,s,skip){if(!skip){openM('cmap:'+ci);return;}return _st.apply(this,arguments);};
  /* ---- «Баатар» руу орж гарахад яг орхисон бүлэг рүүгээ буцна: дэлгэцийг устгахгүй, нууна ---- */
  let RT=0;
  function toHero(){if(!$i('chs')||RT)return;const ci=CI;shut();openM('baatar');let n=0;
    const free=()=>typeof cur==='undefined'||!cur,back=()=>{KC=ci;openCh();};
    if(free()){back();return;}
    RT=setInterval(()=>{const w=$i('wmap');if($i('chs')||(typeof BT!=='undefined'&&BT)||(w&&w.style.display!=='none'&&w.offsetWidth>0)){clearInterval(RT);RT=0;return;}
      if(free()&&!$i('hs')){if(++n>1){clearInterval(RT);RT=0;back();}}else n=0;},90);}
  /* ---- аяны үед «Рейтинг» хэвтээ ---- */
  css.textContent+=`#modal.lbq,#cplb.lbq{right:auto!important;bottom:auto!important;top:0!important;transform-origin:0 0}#modal.lbq .box{max-height:100%!important}#cplb.lbq{padding:8px 14px!important;transform-origin:0 0}#cplb.lbq .cpl-w{width:min(760px,94%)!important;max-width:none!important;height:94%!important;max-height:none!important;box-sizing:border-box}
#cplb.lbq .cpl-b{display:block!important;margin-left:226px;height:100%;padding-top:4px}#cplb.lbq .cpl-h,#cplb.lbq .cpl-tb,#cplb.lbq .cpl-me{position:absolute;left:10px;width:210px!important;box-sizing:border-box;margin:0!important}
#cplb.lbq .cpl-h{top:4px;font-size:17px!important}#cplb.lbq .cpl-tb{top:78px;flex-direction:column;gap:3px!important}#cplb.lbq .cpl-tb button{flex:none;width:150px;height:44px;margin:0 auto}#cplb.lbq .cpl-me{bottom:8px}#cplb.lbq .cpl-r{padding:6px 10px;margin:3px 0}#cplb.lbq .cpl-sc{overflow:visible}`;
  const fitQ=o=>{if(!o||!frame())return;o.classList.add('lbq');const w=innerWidth,h=innerHeight,p=h>w;o.style.left=p?w+'px':'0';o.style.width=(p?h:w)+'px';o.style.height=(p?w:h)+'px';o.style.transform=p?'rotate(90deg)':'none';};
  const _cp=window.cpLbOpen;window.cpLbOpen=function(){const r=_cp.apply(this,arguments);try{fitQ($i('cplb'));}catch(e){}return r;};addEventListener('resize',()=>{document.querySelectorAll('#cplb.lbq,#modal.lbq').forEach(fitQ);});
  function sup(){_om('sup');const o=$i('modal');fitQ(o);const t=setInterval(()=>{if(cur==='sup'&&frame())return;clearInterval(t);o.classList.remove('lbq');['left','width','height','transform'].forEach(k=>o.style[k]='');},60);}
  /* ---- тулаан эхлэх ---- */
  const watch=()=>{let n=0;const t=setInterval(()=>{if((typeof BT!=='undefined'&&BT)||$i('nvy')){hide();clearInterval(t);}else if(++n>20)clearInterval(t);},50);};
  function hard(ci,s,lv){if(!stmSpend())return;const t=CAMP[ci],b=s===CSN(ci)-1,k=key(ci,s),fst=!H().done[k],m=1,g=1;try{closeM();}catch(e){}
    startBattle(0,{n:t.n+' · Хэцүү: '+(b?'БОСС · '+t.who:(s+1)+'-р үе'),fc:t.fc,p:Math.round(P(ci,s,1)*m),g:Math.round((G(ci,s,1)+(b?G(ci,s,1):0))*g),m:Math.round(M(ci,s,1)*g),bi:6,req:null,hb:cpHb(ci),rep:false,hdm:1,cb:()=>{const h=H();h.done[k]=1;h.rs[k]=Math.max(h.rs[k]||0,1);},back:'cmap:'+ci,map:ci===5?5:BIOMAP[t.bio]});
    if(BT&&BT.e){BT.e.rep=true;BT.e.rgf=1;BT.lbk={ci,s,h:1,first:fst};}}
  /* ---- Админ туршилт: өмнөх үеийг ялаагүй ч шууд орно. Ахиц, од, шагнал юу ч хадгалахгүй: S-ийг тулааны төгсгөлийн өмнөх байдалд нь буцаана ---- */
  let NT=null;
  const snapS=()=>{const o={};for(const k in S)o[k]=JSON.stringify(S[k]);return o;};
  const backS=o=>{for(const k in S)if(!(k in o))delete S[k];for(const k in o)if(o[k]!==undefined&&JSON.stringify(S[k])!==o[k])S[k]=JSON.parse(o[k]);sv();try{refresh();}catch(e){}};
  const isT=(ci,s,h)=>admOn()&&s>doneN(ci,h)&&!st(h).done[key(ci,s)];
  function test(ci,s,h){const t=CAMP[ci],b=s===CSN(ci)-1;tell('Туршилт: ахиц, шагнал хадгалахгүй');
    if(!h&&ci>=22&&ci<=24&&s<4){NT={ci,s};campStart(ci,s,1);return;}
    try{closeM();}catch(e){}
    startBattle(0,{n:t.n+(h?' · Хэцүү: ':': ')+(b?'БОСС · '+t.who:h?(s+1)+'-р үе':stName(ci,s)),fc:t.fc,p:P(ci,s,h),g:0,m:0,bi:h?6:Math.min(6,Math.floor((ci*4+Math.min(s,3))/4)),req:!h&&b?t.req:null,hb:cpHb(ci),rep:false,hdm:h?1:0,cb:()=>{},back:'cmap:'+ci,map:ci===5?5:BIOMAP[t.bio]});
    if(BT)BT.ayt={ci,s,h:h?1:0};}
  const go=(ci,s,lv,h)=>{watch();RES=null;NT=null;if(isT(ci,s,h)){test(ci,s,h);return;}if(h){hard(ci,s,lv);return;}const d=!!C().done[key(ci,s)];if(d)campRp(ci,s,1,1);else campStart(ci,s,1);if(BT)BT.lbk={ci,s,h:0,first:!d};};
  /* ---- шагнал авдарт ---- */
  const box=(ci,s,h)=>{const c=C(),k=bk(ci,s,h);return c.bx[k]||(c.bx[k]={a:st(h).done[key(ci,s)]?Math.max(1,st(h).rs[key(ci,s)]||1):0,r:{},x:[]});};
  const put=(b,k,n)=>{if(n>0)b.r[k]=(b.r[k]||0)+n;};
  /* Од: ялалт 1, 3+ баатар (60%) амьд 2, бүгд амьд 3. Шинэ од бүр шагналын хувиа (2-р 20%, 3-р 30%) нэг удаа өгнө; шинэ одгүй давталт 10%. */
  const starsOf=()=>{const u=BT.units.filter(x=>!x.side&&!x.sup&&!x.tk),a=u.filter(x=>x.hp>0).length;return a>=u.length?3:a>=Math.ceil(u.length*.6)?2:1;};
  const _bf=btFinish;btFinish=function(win){const B=BT,q=B&&B.lbk;if(!q||!win||B.done)return _bf.apply(this,arguments);const n=starsOf(),k=key(q.ci,q.s),o=q.first?0:(st(q.h).rs[k]||1),nw=(o<2&&n>1?.2:0)+(o<3&&n>2?.3:0);
    if(!q.first)B.e.rgf=nw||.1;const b=box(q.ci,q.s,q.h),g=S.res.gold||0,m=S.res.meat||0;const r=_bf.apply(this,arguments);if(!B.done)return r;
    try{q.n=n;q.o=o;if(q.first&&nw){put(b,'gold',Math.round(G(q.ci,q.s,q.h)*nw));put(b,'meat',Math.round(M(q.ci,q.s,q.h)*nw));}st(q.h).rs[k]=Math.max(st(q.h).rs[k]||0,n);}catch(e){}
    try{const dg=num(S.res.gold-g),dm=num(S.res.meat-m);S.res.gold-=dg;S.res.meat-=dm;put(b,'gold',dg);put(b,'meat',dm);q.b=b;save();}catch(e){}return r;};
  const IC={'🔮':['hf/ob/stone.webp','Ид шидийн чулуу']};
  const _be0=btEnd,_be=function(){const l=[...document.querySelectorAll('#btl canvas')],r=_be0.apply(this,arguments);setTimeout(()=>freeC(l.filter(c=>!c.isConnected)),0);return r;};btEnd=function(){const B=BT,q=B&&B.lbk;if(!q)return _be.apply(this,arguments);
    try{if(B.win&&q.b)((B.br&&B.br.tiles)||[]).forEach(t=>{if(t.ic==='🪙'||t.ic==='🥩')return;const z=IC[t.ic]||[];q.b.x.push({ic:/</.test(t.ic)?'':t.ic,im:z[0]||((/src="([^"]+)"/.exec(t.ic)||[])[1]||''),n:t.n||1,l:z[1]||t.lb||''});});}catch(e){}
    RES={ci:q.ci,s:q.s,h:q.h,win:!!B.win,first:q.first,n:q.n||0,o:q.o||0};return _be.apply(this,arguments);};
  {const f0=btFinish;btFinish=function(){const B=BT;if(!B||!B.ayt||B.done)return f0.apply(this,arguments);const o=snapS();try{return f0.apply(this,arguments);}finally{backS(o);document.querySelectorAll('#btl [onclick*="balCpNext"]').forEach(x=>x.remove());}};
  const e0=btEnd;btEnd=function(){const q=BT&&BT.ayt;if(!q)return e0.apply(this,arguments);const o=snapS();try{return e0.apply(this,arguments);}finally{backS(o);RES={ci:q.ci,s:q.s,h:q.h,win:false};}};}
  let HOLD=null;const _rw=window.rwShow;window.rwShow=function(o){if(HOLD){HOLD.push(o);return;}return _rw&&_rw.apply(this,arguments);};
  const _cw=campWin;campWin=function(ci,s){if(NT&&NT.ci===ci&&NT.s===s){NT=null;setTimeout(()=>{delete C().rs[key(ci,s)];sv();},0);return;}const c=C(),was=!!c.done[key(ci,s)];if(was)return _cw.apply(this,arguments);
    const b=box(ci,s,0),g=S.res.gold||0,a=S.res.alt||0;HOLD=[];let r;try{r=_cw.apply(this,arguments);}finally{const h=HOLD;HOLD=null;
      try{const dg=num(S.res.gold-g),da=num(S.res.alt-a);S.res.gold-=dg;S.res.alt-=da;put(b,'gold',dg);put(b,'alt',da);h.forEach(o=>{(o.it||[]).forEach(i=>{if(i.k==='relic')b.x.push({ic:'🏺',im:/^data:/.test(i.img||'')?'':i.img||'',n:1,l:i.l||''});});if(o.note)b.t=(b.t?b.t+' ':'')+o.note.replace(/<[^>]+>/g,' ');});if(!Object.keys(b.r).length&&!b.x.length)delete c.bx[bk(ci,s,0)];if(!RES)RES={ci,s,h:0,win:true,first:true};sv();}catch(e){}}return r;};
  function claim(ci,s,h){const c=C(),k=bk(ci,s,h),b=c.bx[k];if(!b)return null;delete c.bx[k];const l=[];['gold','meat','alt'].forEach(q=>{const n=num(b.r[q]);if(n){S.res[q]=(S.res[q]||0)+n;l.push({k:q,n,ic:q==='alt'?'🟡':'',l:q==='alt'?'Алт':''});}});(b.x||[]).forEach(x=>l.push(x));sv();return {l,note:b.t||''};}
  window.LBA={
    list:()=>CAMP.map((t,i)=>[t.n,String(t.who).replace(/ \(.*/,''),t.river,CSN(i),ayNeed(i,CSN(i)-1),chOpen(i),chDoneN(i)]),
    at:()=>{if(KC>=0){const k=KC;KC=-1;return k;}for(let i=0;i<CAMP.length;i++)if(chOpen(i)&&!C().join[i])return i;return CAMP.length-1;},
    en:()=>stmGet().v+'/'+STM_MAX, mus:mOn, musT:()=>{const o=mOn();try{localStorage.setItem('aymu',o?'0':'1');if(!o&&!MUSV.on)musToggle();}catch(e){}if(o){stopM();}else playM(CI);}, play:ci=>{CI=ci;playM(ci);}, say:tell,
    close:()=>{shut();try{musPlay('village');}catch(e){}}, camp:()=>{RES=null;KC=!JJ&&C().join[CI]&&CI+1<CAMP.length?CI+1:CI;JC=-1;openCh();}, heroes:toHero, rank:()=>{try{window.cpLbOpen();}catch(e){shut();openM('world');}}, sup,
    enter:ci=>{if(!chOpen(ci)){tell('Өмнөх бүлгийг ялснаар нээгдэнэ');return;}CHI=ci;chsEnter();},
    ci:()=>CI, hd0:()=>HD, res:()=>{const r=RES;RES=null;return r;}, adm:()=>admOn(), hardOpen:()=>!!C().join[CAMP.length-1]||admOn(),
    stage:(ci,h)=>{HD=h?1:0;const t=CAMP[ci],n=CSN(ci),d=doneN(ci,h),z=st(h),c=C(),k=(typeof CHST!=='undefined'&&CHST[ci])||{},o={n,q:ci+1,t:t.n,who:String(t.who).replace(/ \(.*/,''),done:d,rs:{},x:{},P:[],G:[],M:[],me:ayPow(),rc:ayRec(ci),B:h?G(ci,n-1,1):Math.round(1000*(ci+1))};
      o.h=t.st+(k.why?'<br><br><b>Яагаад дайн болов?</b><br>'+k.why:'')+(k.bio?'<br><br><b>Түүхэн хүн</b><br>'+k.bio:'');
      for(let s=0;s<n;s++){if(s<d)o.rs[s]=Math.max(1,z.rs[key(ci,s)]||1);const b=c.bx[bk(ci,s,h)];if(b&&s<d&&(num(b.r.gold)+num(b.r.meat)+num(b.r.alt)+(b.x||[]).length))o.x[s]={a:b.a||0};o.P.push(P(ci,s,h));o.G.push(G(ci,s,h));o.M.push(M(ci,s,h));}return o;},
    can:(ci,s,h)=>{if(!admOn()&&stmGet().v<STM_COST){tell('⚡ Тэнхээ хүрэхгүй байна');try{sfx('err');}catch(e){}sup();return false;}if(!Object.keys(S.heroes).length){tell('Эхлээд баатар дууд');return false;}try{sfx('horn');}catch(e){}return true;},
    start:go, claim, snd:()=>{try{sfx('win');vib([40,30,60]);}catch(e){}},
    sweep:(ci,s,h)=>{const k=key(ci,s);if((st(h).rs[k]||0)<3||!stmSpend())return false;const b=box(ci,s,h);put(b,'gold',Math.round(G(ci,s,h)*.3));put(b,'meat',Math.round(M(ci,s,h)*.3));sv();return true;}
  };
})();
