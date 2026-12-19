/* bal/patches.js — index.html-д хийх жижиг текст засварууд (const → let, тулааны хэдэн мөр).
   Тест холбоос эдгээрийг хуудсыг ачаалахдаа хэрэглэнэ; live-д оруулахдаа index.html дээр шууд хийнэ. */
window.BAL_PATCHES = [
  ["const trPow=T=>", "let trPow=T=>", 1],
  ["const capL = () => 300 + 300 * S.bld.horgo + rsb('eco_cap'); const cap = () => 1e12;", "let capL = () => 300 + 300 * S.bld.horgo + rsb('eco_cap'); let cap = () => 1e12;", 1],
  ["const sellMult = () =>", "let sellMult = () =>", 1],
  ["const upNeed=k=>", "let upNeed=k=>", 1],
  ["const rushC=u=>", "let rushC=u=>", 1],
  // эсрэг төрөл ×1.3 / ×0.8
  ["const big=BTBEAT[u.type]===tg.type; if(big) dmg*=1.5;", "const big=BTBEAT[u.type]===tg.type; dmg*=(window.balCtr?window.balCtr(u.type,tg.type):(big?1.5:1));", 3],
  ["(BTBEAT[u.type]===tg.type?1.5:1)", "(window.balCtr?window.balCtr(u.type,tg.type):(BTBEAT[u.type]===tg.type?1.5:1))", 1],
  // Өэлүн: нийт эмчлэлт тулаанд нэг удаа, армийн HP-ийн 10%
  ["U.forEach(u=>{ if(!u.side&&!u.sup&&u.hp>0) u.hp=Math.min(u.max,u.hp+u.max*0.025); });", "U.forEach(u=>{ if(!u.side&&!u.sup&&u.hp>0){ if(BT.hb==null) BT.hb=U.filter(x=>!x.side&&!x.sup).reduce((s,x)=>s+x.max,0)*0.1; const _a=Math.min(u.max-u.hp,u.max*0.025,BT.hb); if(_a>0){ u.hp+=_a; BT.hb-=_a; } } });", 1],
  // Бөртэ: +12% → +6% (үлдсэн нь B санд)
  ["if(sup==='borte') U.forEach(u=>{ if(!u.side){ u.hp*=1.12; u.max*=1.12; u.atk*=1.12; } });", "if(sup==='borte') U.forEach(u=>{ if(!u.side){ u.hp*=1.06; u.max*=1.06; u.atk*=1.06; } });", 1],
  // өдрийн дайн: баатар + цэрэг (нийт хүч)
  ["function myPow(){ let p=0; try{ const fb=facBonus().m; squad().forEach(id=>{ p+=heroPower(id)*fb; }); }catch(e){} return Math.max(100,Math.round(p)); }", "function myPow(){ let p=0; try{ p=totalPower(); }catch(e){} return Math.max(100,Math.round(p)); }", 1],
  // малын бүтээгдэхүүн офлайн 12 цаг
  ["S.pend[x] = Math.min(150+r[x]*120,", "S.pend[x] = Math.min(150+r[x]*720,", 1],
  // 3D-ээс гарах = ялагдал
  ["const E=B.E; b3Close(); try{ musPlay('village'); }catch(e){}", "const E=B.E; try{ if(window.balExitLoss) window.balExitLoss(E); }catch(e){} b3Close(); try{ musPlay('village'); }catch(e){}", 1],
  // цэргийн дэлгэцийн хүч = тулааны хүч
  ["function unitPow(T,i){ const m=ttMults(); return T.pw*m[i]*(1+0.35*Math.max(0,(S.bld[T.b]||1)-1))*(1+rsb('mil_troop')+rsb('tr_'+T.ty)); }", "function unitPow(T,i){ if(window.balUnitPow) return balUnitPow(T,i); const m=ttMults(); return T.pw*m[i]*(1+0.35*Math.max(0,(S.bld[T.b]||1)-1))*(1+rsb('mil_troop')+rsb('tr_'+T.ty)); }", 1],
  // газрын зурагт харуулсан дайсны төрөл = тулаан
  ["kt:e.t,dh:e.dh,ty:e.ty,", "kt:e.t,dh:e.dh,ty:wmEty(e),", 2],
  // катапульт 2D
  ["R.catDmg=Math.max(5,(R.e0||1000)*0.012*(1+lv*0.05));", "R.catDmg=(window.balCatDmg?balCatDmg(R.e0||1000,null,lv):Math.max(5,(R.e0||1000)*0.012*(1+lv*0.05)));", 1],
  // катапульт 3D
  ["dmg:Math.max(5,e0*0.012*(1+cl*0.05))", "dmg:(window.balCatDmg3?balCatDmg3(e0,(PT+ph*0.9)*14,cl):Math.max(5,e0*0.012*(1+cl*0.05)))", 1],
  // Алт: улс
  ["S.res.alt+=1+(wmRI(e)>6?1:0); addXP(40+wmRI(e)*6);", "S.res.alt+=(window.balAlt?balAlt(1+(wmRI(e)>6?1:0)):1+(wmRI(e)>6?1:0)); addXP(40+wmRI(e)*6);", 1],
  // Алт: клан дайн
  ["if(lp>0) cwRaidDo(e,lp); } S.res.alt+=1;", "if(lp>0) cwRaidDo(e,lp); } S.res.alt+=(window.balAlt?balAlt(1):1);", 1],
  // Алт: бааз
  ["if(e.lv>=4&&campAltOk()) S.res.alt+=1;", "if(e.lv>=4&&campAltOk()) S.res.alt+=(window.balAlt?balAlt(1):1);", 2],
  // Алт: овог
  ["S.res.alt+=1; addXP(40); say('Ялав! +10 оноо, +1 Алт')", "S.res.alt+=(window.balAlt?balAlt(1):1); addXP(40); say('Ялав! +10 оноо')", 1],
  // Алт: арена
  ["A.r+=pts; A.w++; S.res.alt+=1;", "A.r+=pts; A.w++; S.res.alt+=(window.balAlt?balAlt(1):1);", 1],
  // Алт: тэмцээн
  ["A.r+=o.pts; A.w++; S.res.alt+=1;", "A.r+=o.pts; A.w++; S.res.alt+=(window.balAlt?balAlt(1):1);", 2],
  // Алт: 3v3
  ["if(win){ A.w++; S.res.alt+=1;", "if(win){ A.w++; S.res.alt+=(window.balAlt?balAlt(1):1);", 1],
  // Алт: захиалга
  ["if(o.alt) S.res.alt+=o.alt;", "if(o.alt) S.res.alt+=(window.balAlt?balAlt(o.alt):o.alt);", 2],
  // Алт: захиалга 2
  ["if(t.alt) S.res.alt+=t.alt;", "if(t.alt) S.res.alt+=(window.balAlt?balAlt(t.alt):t.alt);", 1],
  // 3v3 Эло
  ["d=win?pt[0]:-pt[1];", "d=window.balTaD?balTaD(o,P,win,pt):(win?pt[0]:-pt[1]);", 1]
  ,
  // 8а. Судалгааг зоосоор дуусгах: үнэ нь судалгааны өөрийн зоосны үнээс хамаарна (үлдсэн хугацааны 60%), хуучин доод хэмжээ хэвээр
  ["const coinCost=s=>Math.max(100,Math.ceil(s/60)*100);", "const coinCost=(s,q)=>{ let c=Math.max(100,Math.ceil(s/60)*100); try{ const n=q&&byId(q.id); if(n&&!n.wd){ const c0=cost(n,lvOf(n)); c=Math.max(c,Math.round(0.6*(c0.gold||0)*s/Math.max(1,q.tot)/10)*10); } }catch(e){} return c; };", 1],
  ["c=coinCost(left);", "c=coinCost(left,q);", 1],
  ["'+coinCost(left)+'", "'+coinCost(left,q)+'", 1],
  // 8б. Хурдасгагчийн үнэ: шууд алгасахаас (цагт 12 Алт) хэзээ ч үнэтэй биш
  ["{k:'b1',t:'b',n:'Барилга 1ц',s:3600,p:15,e:'🔨'},{k:'b8',t:'b',n:'Барилга 8ц',s:28800,p:100,e:'🏗'},", "{k:'b1',t:'b',n:'Барилга 1ц',s:3600,p:10,e:'🔨'},{k:'b8',t:'b',n:'Барилга 8ц',s:28800,p:80,e:'🏗'},", 1],
  ["{k:'t1',t:'t',n:'Цэрэг 1ц',s:3600,p:15,e:'⚔'},{k:'t8',t:'t',n:'Цэрэг 8ц',s:28800,p:100,e:'🛡'}", "{k:'t1',t:'t',n:'Цэрэг 1ц',s:3600,p:10,e:'⚔'},{k:'t8',t:'t',n:'Цэрэг 8ц',s:28800,p:80,e:'🛡'}", 1],
  // 8г. Кланы 7 хоногийн шагнал: 1-р клан 800 Алт нь бусад бүх үнэгүй Алтнаас их байсан
  ["const PRIZE=[{a:800,c:1000},{a:500,c:800},{a:300,c:500},{a:100,c:300},{a:80,c:150},{a:80,c:150},{a:80,c:150},{a:80,c:150},{a:80,c:150},{a:80,c:150}];", "const PRIZE=[{a:300,c:1000},{a:200,c:800},{a:150,c:500},{a:100,c:300},{a:60,c:150},{a:60,c:150},{a:60,c:150},{a:60,c:150},{a:60,c:150},{a:60,c:150}];", 1]
  ,
  // 9а. Хадгалалтыг ачаалахад алдаа гарвал хуучин хадгалалтыг шинэ (хоосон) тоглоомоор дарж бичихгүй: _crash хуулбар үлдээж, хадгалалтыг зогсооно
  ["  }catch(e){}\n  S = fresh();\n}\nfunction save(){ acHook(); acWrite(); }", "  }catch(e){ try{ window.DXX_LOADERR=String((e&&(e.stack||e.message))||e).slice(0,400); }catch(_){ window.DXX_LOADERR='load'; } }\n  try{ if(!window.DXX_LOADERR){ const _r0=localStorage.getItem(SAVE_KEY)||'', _r1=localStorage.getItem(SAVE_KEY+'_b')||''; if(_r0.length>50||_r1.length>50) window.DXX_LOADERR='unreadable'; } if(window.DXX_LOADERR&&!localStorage.getItem(SAVE_KEY+'_crash')){ const _r=localStorage.getItem(SAVE_KEY)||localStorage.getItem(SAVE_KEY+'_b'); if(_r) localStorage.setItem(SAVE_KEY+'_crash',_r); } }catch(_){}\n  S = fresh();\n}\nfunction save(){ if(window.DXX_LOADERR) return; acHook(); acWrite(); }", 1],
  ["async function clPush(quiet){ if(!CL.ok||CL.busy||window._clR) return false;", "async function clPush(quiet){ if(!CL.ok||CL.busy||window._clR||window.DXX_LOADERR||window.DXX_BAN) return false;", 1],
  // 9б. Хоёр утас: серверийн цагаар харьцуулна (утасны цаг зөрсөн ч зөв)
  ["if(t>me+3000&&d.d&&acUnpack(d.d)){", "if((window.balSyncNewer?balSyncNewer(d,t,me):t>me+3000)&&d.d&&acUnpack(d.d)){", 1],
  // 9в. Профайл зураг солиход ч cloud руу шууд хадгална
  ["(S.prof&&S.prof.name)||''].join('|')", "(S.prof&&S.prof.name)||'',(S.prof&&S.prof.sp)||'',((S.prof&&S.prof.img)||'').length].join('|')", 1],
  // 9г. Service worker файлыг HTTP кэшгүй шалгана (шинэчлэлт шууд хүрнэ)
  ["navigator.serviceWorker.register('sw.js')", "navigator.serviceWorker.register('sw.js',{updateViaCache:'none'})", 1],
  // 10. Алт ховор (2026-12-19)
  ["irst?1:0.5)); S.res.gold+=g; S.res.alt+=a; if(t.hero&&first) ", "irst?1:0.5)); S.res.gold+=g; S.res.alt+=(window.balGA?balGA('camp',a):a); if(t.hero&&first) ", 1],
  ["dom()*2*e.v); S.res.gold+=g; S.res.alt+=al; let rt2=''; if(Mat", "dom()*2*e.v); S.res.gold+=g; S.res.alt+=(window.balGA?balGA('chest',al):al); let rt2=''; if(Mat", 1],
  ["); passAdd(25); if(S.hk>=5){ S.res.alt+=500; S.title='Их Хаан';", "); passAdd(25); if(S.hk>=5){ S.res.alt+=(window.balGA?balGA('once',500):500); S.title='Их Хаан';", 1],
  [".vic[k]) return; S.vic[k]=1; S.res.alt+=x.r; sfx('win'); vib([6", ".vic[k]) return; S.vic[k]=1; S.res.alt+=(window.balGA?balGA('once',x.r):x.r); sfx('win'); vib([6", 1],
  ["н'); return; } S.medal[i]=1; S.res.alt+=10; say('Медаль: +10 А", "н'); return; } S.medal[i]=1; S.res.alt+=(window.balGA?balGA('once',10):10); say('Медаль: +10 А", 1],
  ["{ for(let l=l0+1;l<=l1;l++){ S.res.alt+=5*l; S.res.gold+=500*l;", "{ for(let l=l0+1;l<=l1;l++){ S.res.alt+=(window.balGA?balGA('rankup',5*l):5*l); S.res.gold+=500*l;", 1],
  [" r.g=d; const g=rkGiftOf(l); S.res.alt+=g.alt; S.res.gold+=g.gold", " r.g=d; const g=rkGiftOf(l); S.res.alt+=(window.balGA?balGA('rank',g.alt):g.alt); S.res.gold+=g.gold", 1],
  ["45&&!a.alt){ a.alt=1; alt=1; S.res.alt+=1; }\n  const nb=tot>(", "45&&!a.alt){ a.alt=1; alt=1; S.res.alt+=(window.balGA?balGA('mini',1):1); }\n  const nb=tot>(", 1],
  ["=1&&!a.alt){ a.alt=1; alt=1; S.res.alt+=1; }\n  const nb=(!a.b", "=1&&!a.alt){ a.alt=1; alt=1; S.res.alt+=(window.balGA?balGA('mini',1):1); }\n  const nb=(!a.b", 1],
  ["=0&&!a.alt){ a.alt=1; alt=1; S.res.alt+=1; } if(win) a.tw=(a.", "=0&&!a.alt){ a.alt=1; alt=1; S.res.alt+=(window.balGA?balGA('mini',1):1); } if(win) a.tw=(a.", 1],
  [".round(8*KH); S.res.gold+=g; S.res.alt+=al; let rt=''; if(Math", ".round(8*KH); S.res.gold+=g; S.res.alt+=(window.balGA?balGA('cw',al):al); let rt=''; if(Math", 1],
  ["S.hClaim.t=t; S.res.gold+=g; S.res.alt+=al; passAdd(10*t); sfx", "S.hClaim.t=t; S.res.gold+=g; S.res.alt+=(window.balGA?balGA('hunt',al):al); passAdd(10*t); sfx", 1],
  ["s.bd[b]=1;\n    S.res.alt=(S.res.alt||0)+100; try{ mailAdd('Салб", "s.bd[b]=1;\n    S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',100):100); try{ mailAdd('Салб", 1],
  ["gold||0)+gold; S.res.alt=(S.res.alt||0)+alt; } return {got:got,", "gold||0)+gold; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',alt):alt); } return {got:got,", 1],
  [",P*1.5)*0.1); S.res.gold+=g; S.res.alt+=1; passAdd(5); rw='<d", ",P*1.5)*0.1); S.res.gold+=g; S.res.alt+=(window.balGA?balGA('duel',1):1); passAdd(5); rw='<d", 1],
  ["ry{ addXP(60); S.res.alt=(S.res.alt||0)+1; t+=' 🏆 Алдарт өвөл", "ry{ addXP(60); S.res.alt=(S.res.alt||0)+(window.balGA?balGA('winter',1):1); t+=' 🏆 Алдарт өвөл", 1],
  ["  if(t==='d'){ S.res.alt=(S.res.alt||0)+2; S.res.gold=(S.res.", "  if(t==='d'){ S.res.alt=(S.res.alt||0)+(window.balGA?balGA('dqx',2):2); S.res.gold=(S.res.", 1],
  ["0*pl()), a=20; S.res.alt=(S.res.alt||0)+a; S.res.gold=(S.res.", "0*pl()), a=20; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('wk',a):a); S.res.gold=(S.res.", 1],
  [" S.hpick=null; S.res.alt=(S.res.alt||0)+30; say('Бүх баатар та", " S.hpick=null; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',30):30); say('Бүх баатар та", 1],
  [",a:'30',n:'💎 30 Алт',f:()=>{ S.res.alt+=30; }},\n    {w:14,e:'🪵", ",a:'30',n:'💎 30 Алт',f:()=>{ S.res.alt+=(window.balGA?balGA('wheel',30):30); }},\n    {w:14,e:'🪵", 1],
  [":'100',n:'💎 100 Алт',f:()=>{ S.res.alt+=100; }}\n  ];\n  const NO", ":'100',n:'💎 100 Алт',f:()=>{ S.res.alt+=(window.balGA?balGA('wheel',100):100); }}\n  ];\n  const NO", 1],
  ["wood+=w; if(a) S.res.alt=(S.res.alt||0)+a; save(); updateHUD(", "wood+=w; if(a) S.res.alt=(S.res.alt||0)+(window.balGA?balGA('sea',a):a); save(); updateHUD(", 1],
  ["S.res.gold+=g; S.res.alt=(S.res.alt||0)+1; try{ passAdd(5); }", "S.res.gold+=g; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('duel',1):1); try{ passAdd(5); }", 1],
  ["res.gold+=p.g; S.res.alt=(S.res.alt||0)+p.a;\n    try{ save(); u", "res.gold+=p.g; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('ssn',p.a):p.a);\n    try{ save(); u", 1],
  ["t al=R([2,5]); S.res.alt=(S.res.alt||0)+al; out.push('💎 '+al);", "t al=R([2,5]); S.res.alt=(S.res.alt||0)+(window.balGA?balGA('gift',al):al); out.push('💎 '+al);", 1],
  ["al=R([10,25]); S.res.alt=(S.res.alt||0)+al; out.push('💎 '+al);", "al=R([10,25]); S.res.alt=(S.res.alt||0)+(window.balGA?balGA('gift',al):al); out.push('💎 '+al);", 1],
  ["); }catch(e){} return; }\n    S.res.alt+=a; try{ if(c>0) aliCo", "); }catch(e){} return; }\n    S.res.alt+=(window.balGA?balGA('ssn',a):a); try{ if(c>0) aliCo", 1],
  ["[P.rank-1]||0; S.res.alt=(S.res.alt||0)+n;\n    let fr=null, n", "[P.rank-1]||0; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('top',n,P.rank):n);\n    let fr=null, n", 1],
  [".pz=R.prev.mo; S.res.alt=(S.res.alt||0)+R.prev.prize;\n    const pv=R.pre", ".pz=R.prev.mo; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('top',R.prev.prize,R.prev.rank):R.prev.prize);\n    const pv=R.pre", 1],
  ["р түвшин)'; }\n        else { S.res.alt+=150; gtxt='зэр зэвсэг б", "р түвшин)'; }\n        else { S.res.alt+=(window.balGA?balGA('once',150):150); gtxt='зэр зэвсэг б", 1],
  ["=r.alt+' Алт'; S.res.alt=(S.res.alt||0)+r.alt;\n    ['grain','wood", "=r.alt+' Алт'; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',r.alt):r.alt);\n    ['grain','wood", 1],
  ["ank-1]+' Алт'; S.res.alt=(S.res.alt||0)+PRIZE[p.rank-1];\n    if(p.rank<=3){", "ank-1]+' Алт'; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('top',PRIZE[p.rank-1],p.rank):PRIZE[p.rank-1]);\n    if(p.rank<=3){", 1],
  [" const a=ar(); S.res.alt=(S.res.alt||0)+rw.alt; a.cl[rw.mk]=1; con", " const a=ar(); S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',rw.alt):rw.alt); a.cl[rw.mk]=1; con", 1],
  ["urn; s.r[i]=1; S.res.alt=(S.res.alt||0)+3; try{ addXP(40); }c", "urn; s.r[i]=1; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',3):3); try{ addXP(40); }c", 1],
  ["h(e){}\n    if(S.wdx[id]>=5){ S.res.alt+=W.alt; say(W.n+' дууслаа!", "h(e){}\n    if(S.wdx[id]>=5){ S.res.alt+=(window.balGA?balGA('once',W.alt):W.alt); say(W.n+' дууслаа!", 1],
  ["t=1; alt+=3; } S.res.alt=(S.res.alt||0)+alt;\n    var nb=tot>(a.", "t=1; alt+=3; } S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',alt):alt);\n    var nb=tot>(a.", 1],
  ["d+=extra+cons; S.res.alt=(S.res.alt||0)+alt;\n    var r0=_rf.app", "d+=extra+cons; S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',alt):alt);\n    var r0=_rf.app", 1],
  [" c.push(k); S.res.gold+=j.g; S.res.alt+=j.a; try{ sfx('ok'); }c", " c.push(k); S.res.gold+=j.g; S.res.alt+=(window.balGA?balGA('once',j.a):j.a); try{ sfx('ok'); }c", 1],
  ["n:n}); S.res.gold+=rw[0]+jg; S.res.alt+=rw[1]+ja;\n      try{ mailAdd", "n:n}); S.res.gold+=rw[0]+jg; S.res.alt+=(window.balGA?balGA('ssn',rw[1]+ja):rw[1]+ja);\n      try{ mailAdd", 1],
  ["ate.now();\n    S.res.alt=(S.res.alt||0)+500;\n    let rl=null; t", "ate.now();\n    S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',500):500);\n    let rl=null; t", 1],
  [",o:pool}; else S.res.alt=(S.res.alt||0)+100; save(); } }catch(e", ",o:pool}; else S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',100):100); save(); } }catch(e", 1],
  ["'.webp'});\n    S.res.alt=(S.res.alt||0)+450; it.push({k:'alt',n", "'.webp'});\n    S.res.alt=(S.res.alt||0)+(window.balGA?balGA('once',450):450); it.push({k:'alt',n", 1],
  ["const wRew=q=>({gold:Math.round(500*pl()+1000),alt:2});", "const wRew=q=>(window.balRw?balRw({gold:Math.round(500*pl()+1000),alt:2},'wkq'):{gold:Math.round(500*pl()+1000),alt:2});", 1],
  ["{id:'s3',e:'💎',n:'Алт ×20',c:3000,lim:3,give:()=>{ S.res.alt=(S.res.alt||0)+20; return true; }},", "{id:'s3',e:'🧩',n:'Баатрын хэлтэрхий ×3',c:3000,lim:3,give:()=>{ const ids=Object.keys(S.heroes||{}); if(!ids.length){ say('Баатар алга'); return false; } S.sh=S.sh||{}; for(let i=0;i<3;i++){ const id=ids[Math.floor(Math.random()*ids.length)]; S.sh[id]=(S.sh[id]||0)+1; } say('🧩 Баатрын хэлтэрхий +3'); return true; }},", 1],
  // 12. Олзны хайрцаг (2026-12-19)
  ["addXP(40+wmRI(e)*6);\n        if(first){", "addXP(40+wmRI(e)*6); try{ window.balCh&&balCh(first?'conq':'war'); }catch(_){}\n        if(first){", 1],
  ["addXP(30); passAdd(8); say('⚔ Клан дайн:", "addXP(30); passAdd(8); try{ window.balCh&&balCh('clan'); }catch(_){} say('⚔ Клан дайн:", 1],
  ["addXP(15*e.lv); say('Бааз устгагдлаа!'+tt);", "addXP(15*e.lv); try{ window.balCh&&e.lv>=3&&balCh('base'); }catch(_){} say('Бааз устгагдлаа!'+tt);", 1],
  ["if(win){ qh('win',1); passAdd(10); const rp=!!e.rep,", "if(win){ qh('win',1); passAdd(10); try{ window.balCh&&!e.rep&&!e.kt&&balCh('war'); }catch(_){} const rp=!!e.rep,", 1],
  // Тоглогчийн түвшин: цуглуулга (мах, сүү, ноос, зоос) туршлага өгөхөө болино; баатар авах, од нэмэх, сайжруулахад туршлага өгнө
  ["const XPG={col:0.2,", "const XPG={col:0,", 1],
  ["if(!S.heroes[id]){ S.heroes[id]=1; return true; }", "if(!S.heroes[id]){ S.heroes[id]=1; try{ const _h=HEROES.find(x=>x.id===id); addXP(({5:80,4:40,3:20})[_h&&_h.s]||20); }catch(e){} return true; }", 1],
  ["S.heroes[id]=s+2; LASTUP++;", "S.heroes[id]=s+2; LASTUP++; try{ addXP(20*(s+1)); }catch(e){}", 1],
  ["S.sh[id]-=c; S.heroes[id]=s+2; sfx('lvl');", "S.sh[id]-=c; S.heroes[id]=s+2; try{ addXP(20*(s+1)); }catch(e){} sfx('lvl');", 1],
  ["S.stn-=c.s; S.hl[id]=l+1; sfx('lvl');", "S.stn-=c.s; S.hl[id]=l+1; try{ addXP(3); }catch(e){} sfx('lvl');", 1],
  ["S.hl=S.hl||{}; S.hl[id]=l; S.hx[id]=x; S.it[k]--;", "S.hl=S.hl||{}; S.hl[id]=l; S.hx[id]=x; S.it[k]--; try{ if(l>l0) addXP(3*(l-l0)); }catch(e){}", 1],
];
