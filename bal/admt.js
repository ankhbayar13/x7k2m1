/* admt.js — Админы туршилтын баг (2026-12-24): баатрын түвшин, од, 4 чадвар, зэвсэг, хуягийг чөлөөтэй нэмж бууруулна.
   Зөвхөн админ. Анхны өөрчлөлтийн өмнө жинхэнэ үзүүлэлтийг S.admBk-д нөөцөлнө, «Жинхэнэ рүү буцаах» дарахад яг хэвэндээ орно. */
(function(){
  var W=window, el=null, SEL='*', ok=function(f,d){ try{ return f(); }catch(e){ return d; } };
  var adm=function(){ return ok(function(){ return admOn(); },false); };
  var own=function(id){ return !!(S.heroes&&S.heroes[id]); }, H=function(id){ return HEROES.find(function(x){ return x.id===id; })||{n:id}; };
  var MXS=typeof STMAX!=='undefined'?STMAX:6, G=['Байхгүй','F','D','C','B','A'];
  var cl=function(v,a,b){ return Math.max(a,Math.min(b,v)); };
  var pack=function(){ return JSON.stringify({hl:S.hl||{},hx:S.hx||{},heroes:S.heroes||{},sh:S.sh||{},sl:S.sl||{},hw:S.hw||{},g:(S.bal&&S.bal.hg2)||null}); };
  function bk(){ if(!S.admBk) S.admBk=pack(); }
  function put(j){ var o=JSON.parse(j); ['hl','hx','heroes','sh','sl','hw'].forEach(function(k){ S[k]=o[k]; }); S.bal=S.bal||{}; if(o.g) S.bal.hg2=o.g; else delete S.bal.hg2; }
  function back(){ if(!S.admBk) return; put(S.admBk); delete S.admBk; }
  /* хуяг: 5 нүдэнд ижил зэрэг, од. Туршилтын хуягийг t:1 гэж тэмдэглэж, солиход нь устгана */
  function gGet(id){ return ok(function(){ var o=W.__g2.S(), e=o.eq[id]||{}, r=5, st=5; W.__g2.G2.sl.forEach(function(s){ var it=o.it.find(function(x){ return x.id===e[s[0]]; }); r=Math.min(r,it?it.r:0); st=Math.min(st,it?it.st||1:1); }); return [r,st]; },[0,1]); }
  function gSet(id,r,st){ ok(function(){ var g=W.__g2, o=g.S(), e=o.eq[id]=o.eq[id]||{}; g.G2.sl.forEach(function(s){ var i=e[s[0]]; o.it=o.it.filter(function(x){ return !(x.id===i&&x.t===1); }); delete e[s[0]]; if(r>0){ var it=g.New(s[0],r,st); it.t=1; e[s[0]]=it.id; } }); }); }
  /* мөр: [нэр, доод, дээд, унших, бичих, харуулах] */
  var sk=function(i){ return ['Чадвар '+(i+1),1,10,function(id){ var a=(S.sl||{})[id]; return (a&&a[i])||1; },function(id,v){ S.sl=S.sl||{}; var a=S.sl[id]=(S.sl[id]||[]).slice(); for(var k=0;k<4;k++) a[k]=a[k]||1; a[i]=v; }]; };
  var wp=function(n,k){ return [n,0,10,function(id){ return ((S.hw||{})[id]||{})[k]||0; },function(id,v){ S.hw=S.hw||{}; (S.hw[id]=S.hw[id]||{})[k]=v; }]; };
  var R=[['Түвшин',1,30,function(id){ return (S.hl||{})[id]||1; },function(id,v){ S.hl=S.hl||{}; S.hl[id]=v; if(S.hx) S.hx[id]=0; }],
    ['Од',0,MXS,function(id){ return cl((S.heroes[id]||1)-1,0,MXS); },function(id,v){ S.heroes[id]=v+1; }],
    sk(0),sk(1),sk(2),sk(3),wp('Сэлэм','sw'),wp('Нум','bw'),wp('Жад','sd'),
    ['Хуяг',0,5,function(id){ return gGet(id)[0]; },function(id,v){ gSet(id,v,gGet(id)[1]); },function(v){ return G[v]; }],
    ['Хуягийн од',1,5,function(id){ return gGet(id)[1]; },function(id,v){ gSet(id,gGet(id)[0],v); }]];
  var ids=function(){ return SEL==='*'?Object.keys(S.heroes||{}):own(SEL)?[SEL]:[]; };
  var done=function(){ ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ if(document.getElementById('hs')&&W.HV2) HV2.render(true); }); draw(); };
  function setR(i,d){ var r=R[i], L=ids(); if(!L.length) return; bk(); L.forEach(function(id){ var v=cl(r[3](id)+d,r[1],r[2]); if(v!==r[3](id)) r[4](id,v); }); done(); }
  function all(mx){ var L=ids(); if(!L.length) return; bk(); L.forEach(function(id){ R.forEach(function(r,i){ if(i<10) r[4](id,mx?r[2]:r[1]); }); gSet(id,mx?5:0,mx?5:1); }); done(); }
  var css='#admt{position:fixed;z-index:2147482000;background:#1d130a;color:#f3e6c8;font:15px/1.25 system-ui,sans-serif;display:flex;flex-direction:column;transform-origin:0 0;overflow:hidden}'+
    '#admt button{font:600 15px system-ui,sans-serif;color:#fff1c8;background:#4a3018;border:1px solid #a8782e;border-radius:8px;min-height:40px;padding:4px 10px;touch-action:manipulation}#admt button:disabled{opacity:.35}'+
    '#admt .t{display:flex;align-items:center;gap:8px;padding:8px 10px;border-bottom:1px solid #6b4a20}#admt .t b{flex:1;font-size:16px}#admt .h{display:flex;gap:6px;overflow-x:auto;padding:8px 10px;flex:none}#admt .h button{flex:none;white-space:nowrap}#admt .h .on{background:#a8782e;color:#1d130a}#admt .h .no{opacity:.5}'+
    '#admt .g{flex:1;overflow-y:auto;display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:4px 18px;padding:4px 10px;align-content:start}#admt .r{display:flex;align-items:center;gap:5px}#admt .r span{flex:1}#admt .r i{font-style:normal;font-weight:700;min-width:58px;text-align:center}#admt .r button{width:42px;padding:0}'+
    '#admt .f{display:flex;flex-wrap:wrap;gap:6px;padding:8px 10px;border-top:1px solid #6b4a20}#admt .f button{flex:1;white-space:nowrap}#admt .f .b{background:#2f6a34}'+
    '#admtb{position:fixed;left:6px;bottom:6px;z-index:100001;font:700 13px system-ui,sans-serif;color:#1d130a;background:#e0b050;border:2px solid #6b4a20;border-radius:10px;min-height:40px;padding:0 10px;opacity:.92}';
  function fit(){ if(!el) return; var c=document.getElementById('chs'), w=innerWidth, h=innerHeight, p=h>w&&((c&&c.classList.contains('lbay'))||document.getElementById('hs')); el.style.top='0'; el.style.left=p?w+'px':'0'; el.style.width=(p?h:w)+'px'; el.style.height=(p?w:h)+'px'; el.style.transform=p?'rotate(90deg)':'none'; }
  function draw(){ if(!el) return; var L=ids(), hs=el.querySelector('.h'), gs=el.querySelector('.g'), x=hs?hs.scrollLeft:0, y=gs?gs.scrollTop:0;
    var P=ok(function(){ return ayPow(); },0);
    el.innerHTML='<div class="t"><b>Туршилтын баг · Багийн хүч '+Math.round(P).toLocaleString('en-US')+(S.admBk?' · <span style="color:#ffb27a">өөрчилсөн</span>':'')+'</b><button data-x="1">Хаах</button></div>'+
      '<div class="h"><button data-h="*" class="'+(SEL==='*'?'on':'')+'">Бүх баатар</button>'+HEROES.slice().sort(function(a,b){ return own(b.id)-own(a.id)||b.s-a.s; }).map(function(h){ return '<button data-h="'+h.id+'" class="'+(SEL===h.id?'on':'')+(own(h.id)?'':' no')+'">'+h.n+'</button>'; }).join('')+'</div>'+
      (L.length?'<div class="g">'+R.map(function(r,i){ var v=L.map(r[3]), a=Math.min.apply(0,v), b=Math.max.apply(0,v), s=r[5]||String, big=r[2]>=10?5:0;
        return '<div class="r"><span>'+r[0]+'</span>'+(big?'<button data-r="'+i+'" data-d="-5"'+(b<=r[1]?' disabled':'')+'>−5</button>':'')+'<button data-r="'+i+'" data-d="-1"'+(b<=r[1]?' disabled':'')+'>−</button><i>'+(a===b?s(a):s(a)+'–'+s(b))+'</i><button data-r="'+i+'" data-d="1"'+(a>=r[2]?' disabled':'')+'>+</button>'+(big?'<button data-r="'+i+'" data-d="5"'+(a>=r[2]?' disabled':'')+'>+5</button>':'')+'</div>'; }).join('')+'</div>'
        :'<div class="g"><div class="r"><span>Энэ баатар танд алга.</span><button data-o="1" style="width:auto;padding:0 14px">Туршилтад нээх</button></div></div>')+
      '<div class="f"><button data-a="1"'+(L.length?'':' disabled')+'>Дээд зэрэг</button><button data-a="0"'+(L.length?'':' disabled')+'>Доод зэрэг</button><button class="b" data-b="1"'+(S.admBk?'':' disabled')+'>Жинхэнэ рүү буцаах</button></div>';
    hs=el.querySelector('.h'); gs=el.querySelector('.g'); if(hs) hs.scrollLeft=x; if(gs) gs.scrollTop=y; fit(); }
  function close(){ if(el) el.remove(); el=null; }
  W.admtOpen=function(){ if(!adm()||el) return; var c=ok(function(){ return document.getElementById('hs')&&HV2.state.sel; }); if(c) SEL=c; el=document.createElement('div'); el.id='admt'; document.body.appendChild(el);
    el.addEventListener('click',function(e){ var b=e.target.closest('button'), d; if(!b||b.disabled) return; e.stopPropagation(); if(!adm()) return close(); d=b.dataset;
      if(d.x) return close(); if(d.h){ SEL=d.h; return draw(); } if(d.r) return setR(+d.r,+d.d); if(d.a) return all(d.a==='1'); if(d.o){ bk(); S.heroes[SEL]=1; return done(); } if(d.b){ back(); return done(); } }); draw(); };
  addEventListener('resize',fit);
  /* товч: админд, аян эсвэл баатрын дэлгэц нээлттэй, тулаангүй үед */
  setInterval(function(){ var c=document.getElementById('chs'), show=adm()&&!el&&!ok(function(){ return BT; })&&!!((c&&c.style.display!=='none'&&c.firstChild)||document.getElementById('hs')), b=document.getElementById('admtb');
    if(show&&!b){ if(!document.getElementById('admtcss')) mk(); b=document.createElement('button'); b.id='admtb'; b.textContent='Туршилтын баг'; b.onclick=W.admtOpen; document.body.appendChild(b); } else if(!show&&b) b.remove(); },500);
  function mk(){ var s=document.createElement('style'); s.id='admtcss'; s.textContent=css; document.head.appendChild(s); }
  mk();
  /* ---- Горим: Админ ⇄ Тоглогч. Тоглогч горимд admOn()=false тул түгжээ, тэнхээ, дараалал бусад тоглогчтой адил; Зоос, Алт хязгааргүй хэвээр (admTick → isAdm).
     Туршилтын баг S.admT-д хадгалагдаж, жинхэнэ үзүүлэлт буцна; Админ горимд эргэж ирнэ. ---- */
  var PK='dxx_plmode', PL=ok(function(){ return localStorage.getItem(PK)==='1'; },false), isA=function(){ return ok(function(){ return isAdm(); },false); };
  var _ao=admOn; admOn=function(){ return !PL&&_ao.apply(this,arguments); };
  W.admMode=function(){ if(!isA()) return; PL=!PL; ok(function(){ localStorage.setItem(PK,PL?'1':'0'); });
    if(PL){ close(); if(S.admBk){ S.admT=pack(); back(); } } else if(S.admT){ bk(); put(S.admT); delete S.admT; }
    ok(function(){ save(); }); ok(function(){ refresh(); }); ok(function(){ if(cur==='menu') fillM(); }); ok(function(){ say(PL?'Тоглогч горим: бусад тоглогчтой адил':'Админ горим: бүгд нээлттэй'); }); };
  /* өөр төхөөрөмж дээр туршилтын багтай үлдсэн бол тоглогч горимд жинхэнэ рүү буцаана */
  setInterval(function(){ if(PL&&isA()&&S.admBk&&!ok(function(){ return BT; })){ S.admT=pack(); back(); ok(function(){ save(); }); ok(function(){ refresh(); }); } },2000);
  var _mh=menuHTML; menuHTML=function(){ var h=_mh.apply(this,arguments); if(!isA()) return h;
    var m='<div class="card" style="display:flex;align-items:center;gap:10px"><div style="flex:1"><b>'+(PL?'Тоглогч горим':'Админ горим')+'</b></div><button class="btn" onclick="admMode()">'+(PL?'Админ болох':'Тоглогч болох')+'</button></div>', i=h.indexOf('</h2>'); return i<0?m+h:h.slice(0,i+5)+m+h.slice(i+5); };
})();
