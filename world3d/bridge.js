/* world3d/bridge.js — Дэлхийн газрын зургийг 3D-ээр харуулна (world3d/index.html, Three.js).
   Тоглоомын бүх логик хэвээр: өгөгдөл wmGen()/wmAll()-оос, дарахад тоглоомын өөрийн wmTap → wmSheet → Дайрах (wmSend) → тулаан.
   3D нь зөвхөн дүрслэл; 2D зураг доор нь хэвээр (сүүлдээ 1 секундэд 1 удаа л зурна).
   2D нөөц: газрын зураг дээрх «2D» товч, эсвэл WebGL2 байхгүй / 3D ачаалж чадаагүй бол автоматаар 2D.
   Бүх тоглогч 3D харна. Унтраах: ?w3d=0 эсвэл 2D товч. */
(function(){
  if(typeof wmOpen!=='function'||typeof wmGen!=='function'||typeof wmTap!=='function'||typeof wmAll!=='function') return;
  const VER='28';
  const $i=id=>document.getElementById(id);
  const W=window.W3D={on:false,ready:false,fr:null,fails:0};
  // ?w3d=1 нь 3D-г дахин асаана.
  try{ if(/[?&]w3d=1\b/.test(location.search)){ localStorage.setItem('dxx_w3dt','1'); localStorage.setItem('dxx_w3d','1'); } }catch(e){}
  const tester=()=>true; // Бүх тоглогчид нээлттэй (2D товч, автомат 2D нөөц хэвээр).
  const pref=()=>{ try{ if(!tester()) return false; if(/[?&]w3d=0\b/.test(location.search)) return false; if(/[?&]w3d=1\b/.test(location.search)) return true; return localStorage.getItem('dxx_w3d2')!=='0'; }catch(e){ return false; } };
  let CAN=null;
  const can=()=>{ if(CAN===null){ try{ CAN=!!document.createElement('canvas').getContext('webgl2'); }catch(e){ CAN=false; } } return CAN; };

  const st=document.createElement('style'); st.textContent=
    '#wmap.w3d #wmmini,#wmap.w3d #wmmf{display:none!important}'+
    '#w3df{position:absolute;left:0;top:0;width:100%;height:100%;border:0;display:block;background:#101820}'+
    '#wmap #w3dt{display:none;position:absolute;right:auto!important;bottom:auto!important;width:38px!important;min-width:0!important;height:26px!important;min-height:0!important;box-sizing:border-box;border-radius:8px;background:#3b2815ee;border:2px solid #c9972b;color:#ffd770;font:bold 13px system-ui,sans-serif!important;padding:0!important;z-index:2}'+
    '#wmap #w3dt:before{content:"";position:absolute;inset:-8px}';
  document.head.appendChild(st);

  /* 3D горимд интерфэйсийг цэгцэлнэ: ирмэг дагуу, жижиг; газрын зургийг халхлахгүй. (Зөвхөн #wmap.w3d) */
  const ui=document.createElement('style'); ui.textContent=[
    '#wmap.w3d #wmfr{display:none!important}',
    '#wmap.w3d #wmx{left:8px!important;top:8px!important;width:40px!important;height:43px!important}',
    '#wmap.w3d #wmbar{position:absolute!important;left:54px!important;top:12px!important;width:150px!important;height:30px!important;right:auto!important}',
    '#wmap.w3d #wmheroes{left:212px!important;top:8px!important;right:262px!important;transform:scale(.82);transform-origin:0 0}',
    '#wmap.w3d #wmqb1{left:8px!important;top:58px!important;bottom:auto!important;width:40px!important;height:43px!important}',
    '#wmap.w3d #wmqb2{left:8px!important;top:106px!important;bottom:auto!important;width:40px!important;height:43px!important}',
    '#wmap.w3d #wmcl{left:10px!important;top:154px!important;bottom:auto!important;width:36px!important;height:62px!important}',
    '#wmap.w3d #wmcll{left:6px!important;top:216px!important;bottom:auto!important}',
    '#wmap.w3d .wmz{display:none!important;left:auto!important;right:8px!important;bottom:auto!important;width:40px!important;height:43px!important}',
    '#wmap.w3d .wmz.k-pl{top:98px!important}#wmap.w3d .wmz.k-mn{top:148px!important}#wmap.w3d .wmz.k-bl{top:198px!important}', /* баруун дээд буланд 3D жижиг зураг */
    '#wmap.w3d #wmhome{left:6px!important;right:auto!important;top:236px!important;bottom:auto!important;width:44px!important;height:49px!important}',
    '#wmap.w3d #wmmr{top:auto!important;bottom:8px!important;left:64px!important;right:auto!important}'
  ].join('');
  document.head.appendChild(ui);

  /* 2D/3D товч: жижиг зургийн баруун доод буланд */
  function btn(){ const b=$i('w3dt'); if(!b) return; b.textContent=W.on?'2D':'3D'; let m=null;
    try{ if(W.on){ m=W.fr&&W.fr.contentDocument&&W.fr.contentDocument.getElementById('mini'); } else m=$i('wmmf')||$i('wmmini'); }catch(e){}
    if(!m||!m.offsetWidth){ const w=$i('wmap'); if(!w){ b.style.display='none'; return; } m={offsetLeft:w.clientWidth-52,offsetTop:80,offsetWidth:44,offsetHeight:40}; } /* ачаалж байх үед */
    const p=W.on?3:12, bw=38, bh=26; b.style.display='block';
    [['left',(m.offsetLeft+m.offsetWidth-bw-p)+'px'],['top',(m.offsetTop+m.offsetHeight-bh-p)+'px']].forEach(q=>{ if(b.style.getPropertyValue(q[0])!==q[1]) b.style.setProperty(q[0],q[1],'important'); }); }
  setInterval(()=>{ if($i('w3dt')) btn(); },500);
  function addBtn(el){ let b=$i('w3dt'); if(!b){ b=document.createElement('button'); b.id='w3dt'; b.onclick=toggle; const sh=$i('wmsheet'); el.insertBefore(b,(sh&&sh.parentNode===el)?sh:null); } btn(); }
  function unmount(){ clearTimeout(W.to); if(W.fr){ try{ if(window.glFree) glFree(W.fr); }catch(e){} try{ W.fr.remove(); }catch(e){} } W.fr=null; W.on=false; W.ready=false; const el=$i('wmap'); if(el) el.classList.remove('w3d'); btn(); }
  function mount(force){
    const el=$i('wmap'), cv=$i('wmc'); if(!el||!cv) return; addBtn(el);
    if(W.fr&&W.fr.isConnected) return; W.fr=null;
    if(!pref()||!can()||(!force&&W.fails>=2)){ W.on=false; W.ready=false; el.classList.remove('w3d'); btn(); return; }
    const f=document.createElement('iframe'); f.id='w3df'; f.title='Дэлхийн газрын зураг 3D'; f.setAttribute('scrolling','no');
    f.src='world3d/index.html?game=1&v='+VER; cv.after(f);
    W.fr=f; W.on=true; W.ready=false; el.classList.add('w3d'); btn();
    clearTimeout(W.to); W.to=setTimeout(()=>{ if(W.fr===f&&!W.ready) W.fail('timeout'); },60000);
  }
  function toggle(){
    const on=!W.on; try{ localStorage.setItem('dxx_w3d2',on?'1':'0'); }catch(e){}
    if(on) mount(true);
    else { unmount(); try{ WMV.z=Math.max(wmZmin(),Math.min(window.WMZMAX||1.8,WMV.z)); wmClamp(); }catch(e){} }
  }

  const _o=wmOpen; wmOpen=function(){ const r=_o.apply(this,arguments); try{ mount(false); }catch(e){ console.error('w3d',e); } return r; };
  const _s=wmShut; wmShut=function(){ try{ unmount(); }catch(e){} return _s.apply(this,arguments); };
  /* 3D харагдаж байхад 2D зургийг дэмий зурахгүй (секундэд 1 удаа) */
  if(typeof wmLoop==='function'){ const _L=wmLoop; let t=0;
    wmLoop=function(){ if(W.on&&W.ready&&typeof WMV!=='undefined'&&WMV&&WMV.on&&$i('wmc')){ const n=performance.now(); if(n-t<1000){ requestAnimationFrame(wmLoop); return; } t=n; } return _L.apply(this,arguments); }; }

  /* ---- 3D (iframe) ашиглах функцууд ---- */
  W.ready_=function(){ W.ready=true; clearTimeout(W.to); };
  W.fail=function(msg){ try{ console.warn('w3d fail',msg); }catch(e){} W.fails++; const was=!!W.fr; unmount(); if(was){ try{ say('3D газрын зураг нээгдсэнгүй — 2D-ээр харууллаа'); }catch(e){} } };
  const clean=s=>String(s==null?'':s).replace(/<[^>]*>/g,'').replace(/&amp;/g,'&').replace(/&lt;/g,'<').replace(/&gt;/g,'>').replace(/&quot;/g,'"').replace(/&#39;/g,"'").slice(0,40);
  /* ---- бусад тоглогчид: Firestore 'lb'-ээс (хүч өндрөөрөө 60), 5 минут тутамд шинэчилнэ. Өөрийн кланы нутгийн орчимд тогтмол байрлана ---- */
  W.pl=[]; W.plT=0; W.plBusy=false;
  function hsh(str){ let h=2166136261; for(let i=0;i<str.length;i++){ h^=str.charCodeAt(i); h=Math.imul(h,16777619); } return (h>>>0)/4294967296; }
  W.loadPl=async function(){
    if(W.plBusy||Date.now()-W.plT<300000) return; W.plBusy=true;
    try{ const {F,db}=FBM; const q=F.query(F.collection(db,'lb'),F.orderBy('p','desc'),F.limit(60)); const sn=await F.getDocs(q);
      const seen={}, out=[]; sn.docs.forEach(d=>{ const x=d.data(); if(!x||!x.r||d.id===CL.uid) return; const nm=String(x.n||'').trim(); if(!nm) return; const k=nm.toLowerCase(); if(seen[k]) return; seen[k]=1;
        out.push({id:d.id,n:nm,p:+x.p||0,l:Math.max(1,Math.min(999,+x.l||1)),cl:(x.cl==null?-1:+x.cl),df:(Array.isArray(x.df)?x.df.slice(0,3).map(v=>Math.max(0,Math.min(5,+v||0))):[0,0,0])}); });
      try{ placeAll(out); }catch(e){ console.error('w3d place',e); } W.pl=out; W.plT=Date.now(); }catch(e){ W.plT=Date.now()-240000; }
    W.plBusy=false; };
  /* Тоглогч бүрийн байрлалыг нэг удаа тооцно (тогтмол): кланы нутгийн орчим, бусад нутаг/улс/кланы төвөөс 130+ зайтай */
  function placeAll(list){
    const D=wmGen(), avoid=[[D.C.x,D.C.y,190]];
    CLN.forEach(q=>avoid.push([q.x,q.y,110]));
    try{ wmAll().forEach(e=>{ if(e&&(e.t==='kingdom'||e.t==='camp'||e.t==='clan')&&isFinite(e.x)&&isFinite(e.y)) avoid.push([e.x,e.y,150]); }); }catch(e){}
    const placed=[];
    list.slice().sort((a,b)=>a.id<b.id?-1:1).forEach(o=>{
      const q=(o.cl>=0&&CLN[o.cl])?CLN[o.cl]:null, cx=q?q.x:D.C.x, cy=q?q.y:D.C.y; let best=null, bd=-1;
      for(let k=0;k<60;k++){ const a=hsh(o.id+'a'+k)*Math.PI*2, r=(q?150:420)+hsh(o.id+'r'+k)*(q?200:300)+k*9;
        const x=Math.round(cx+Math.cos(a)*r), y=Math.round(cy+Math.sin(a)*r);
        let m=1e9; placed.forEach(g=>{ m=Math.min(m,Math.hypot(g.x-x,g.y-y)-130); }); avoid.forEach(g=>{ m=Math.min(m,Math.hypot(g[0]-x,g[1]-y)-g[2]); });
        if(m>=0){ best={x:x,y:y}; break; } if(m>bd){ bd=m; best={x:x,y:y}; } }
      o.x=best.x; o.y=best.y; placed.push(o); });
  }
  W.data=function(){
    const D=wmGen(), st=wmSt(), my=wmClanId(), ents=[];
    const SCU={}; const scd=e=>{ try{ return !!wmScouted(e); }catch(x){ return false; } };
    wmAll().forEach(e=>{ if(!e||!isFinite(e.x)||!isFinite(e.y)) return; const sc=scd(e); if(e.uid&&sc) SCU[e.uid]=1; if(e.kg) return; let p=0; try{ p=e.t==='kingdom'?wmPw(e):(e.p||0); }catch(x){ p=e.p||0; }
      let cd=0; try{ cd=wmCd(e.id)||0; }catch(x){}
      ents.push({id:String(e.id),t:String(e.t||''),x:+e.x,y:+e.y,n:clean(e.n),nm:clean(e.nm),p:Math.round(+p||0),lv:+e.lv||0,rt:String(e.rt||''),c:String(e.c||''),ty:String(e.ty||''),cd:cd,w:(st.st&&st.st['w'+e.id])||0,hq:!!e.hq,nf:!!e.nf,cwb:!!e.cwb,sc:sc}); });
    const clans=CLN.map((q,i)=>{ let s=null; try{ s=(typeof wmS==='function')?wmS('wm_hq'+i):null; }catch(x){} const mine=(i===my&&s); return {i:i,n:clean(q.n),c:String(q.c||''),x:q.x,y:q.y,hx:mine?q.x-190:q.x,hy:mine?q.y-175:q.y,my:i===my}; });
    const marches=[], now=Date.now(); (st.m||[]).forEach(m=>{ let e=null; try{ e=wmEnt(m.tid)||m.tg; }catch(x){} if(!e||!isFinite(e.x)||!isFinite(m.t0)||!isFinite(m.d)) return; marches.push({id:String(m.id),fx:D.C.x,fy:D.C.y,tx:e.x,ty:e.y,t0:m.t0,d:m.d,k:String(m.ty||''),n:Math.max(8,Math.min(40,8+6*((Array.isArray(m.hs)&&m.hs.length)||1)))}); });
    try{ W.loadPl(); }catch(e){}
    const pls=[]; (W.pl||[]).forEach(o=>{ if(!isFinite(o.x)) return; const q=(o.cl>=0&&CLN[o.cl])?CLN[o.cl]:null; pls.push({id:o.id,n:clean(o.n),p:o.p,l:o.l||1,x:o.x,y:o.y,c:q?String(q.c||''):'',df:o.df||[0,0,0],sc:!!SCU[o.id]}); });
    return {C:{x:D.C.x,y:D.C.y},ents:ents,clans:clans,pls:pls,me:{lv:(typeof S!=='undefined'&&S.pl)||1,df:(function(){ try{ const d=dfn(); return [d.t||0,d.w||0,d.f||0]; }catch(e){ return [0,0,0]; } })()},marches:marches,sel:(typeof WMS!=='undefined'&&WMS!=null)?String(WMS):null,now:now};
  };
  W.view=function(){ const c=$i('wmc'); if(typeof WMV==='undefined'||!WMV||!c) return null; return {x:WMV.x,y:WMV.y,z:WMV.z,cw:c.clientWidth,ch:c.clientHeight}; };
  W.setView=function(cx,cy,z){ const c=$i('wmc'); if(typeof WMV==='undefined'||!WMV||!c||!(z>0)) return null; WMV.z=z; WMV.x=cx-c.clientWidth/z/2; WMV.y=cy-c.clientHeight/z/2; return {x:WMV.x,y:WMV.y,z:WMV.z}; };
  function tapAt(wx,wy){ if(typeof WMV==='undefined'||!WMV) return; wmTap((wx-WMV.x)*WMV.z,(wy-WMV.y)*WMV.z); }
  W.tapEnt=function(id){ window.__uT=Date.now(); const e=wmAll().find(q=>q&&String(q.id)===String(id)); if(e) tapAt(e.x,e.y-14); };
  W.tapClan=function(i){ window.__uT=Date.now(); const q=CLN[i]; if(!q) return; let s=null; try{ s=(typeof wmS==='function')?wmS('wm_hq'+i):null; }catch(x){}
    const my=wmClanId(), ww=s?0.85*s.iw:150, hh=s?ww*s.ih/s.iw:150, qx=(i===my&&s)?q.x-190:q.x, qy=(i===my&&s)?q.y-175:q.y; tapAt(qx,qy-hh*0.4); };
  W.tapGround=function(x,y){ window.__uT=Date.now(); tapAt(x,y); };
  W.tapPl=function(id,n){ window.__uT=Date.now(); try{
    const e=wmAll().find(q=>q&&q.uid&&String(q.uid)===String(id));
    if(e){ WMS=e.id; wmSheet(); return; }
    const o=(W.pl||[]).find(q=>String(q.id)===String(id))||{n:n,p:0,l:1,cl:-1};
    let my=-1; try{ my=wmClanId(); }catch(x){}
    const H=v=>clean(v).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c])), q=(o.cl>=0&&CLN[o.cl])?CLN[o.cl]:null, fm=v=>String(Math.round(v||0)).replace(/\B(?=(\d{3})+(?!\d))/g,',');
    const why=(o.cl>=0&&o.cl===my)?'Манай кланы гишүүн тул дайрахгүй.':'Одоо дайрах боломжгүй. Кланы дайнд таарсан клан эсвэл клангүй тоглогчийг л дайрна.';
    wmPanel('<h3>🏯 '+H(o.n||n)+'</h3><div class="qc"><div>Lv '+(o.l||1)+' · ⚔ ❓ тагнаагүй</div>'+(q?'<div class="qs">Клан: '+clean(q.n)+'</div>':'')+'</div>'
      +'<div class="qc" style="display:flex;gap:8px"><button class="btn" disabled style="flex:1;opacity:.5">Дайрах</button><button class="btn" disabled style="flex:1;opacity:.5">Тагнах</button></div><div class="qd">'+why+'</div>');
  }catch(e){ console.error('w3d pl',e); } };
})();
