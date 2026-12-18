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
  ["navigator.serviceWorker.register('sw.js')", "navigator.serviceWorker.register('sw.js',{updateViaCache:'none'})", 1]
];
