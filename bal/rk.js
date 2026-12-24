/* Баатрын зэрэглэл ба Түүхэн аян 5 vs 5 — 2026-12-24.
   1) heroPower: зэрэглэлийн үржвэр S+ 1.1, S 0.95, A 0.82, B 0.72, C 0.62 (өмнө 1.0/0.9/0.8/0.7/0.6). Хаа сайгүй: аян, 3v3, харагдах тоо.
   2) Аян (back = cmap:) цэрэггүй: зөвхөн баатрууд тулалдана, цэрэг алдахгүй. Хүчийг ayPow() (од, түвшин, зэвсэг, хуяг, сахиус орсон).
   3) autoCast: аяны авто тулаанд нээгдсэн 1→2→3→4 чадвараа ээлжилнэ. */
(function(){
  const RK={5:1.1,4:0.95,3:0.82,2:0.72,1:0.62};
  const _hp=heroPower; heroPower=function(id){ const p=_hp.apply(this,arguments); if(!p) return p; const d=HEROES.find(x=>x.id===id), s=Math.max(1,Math.min(5,+(d&&d.s)||3)); return Math.floor(p*RK[s]/(0.5+0.1*s)); };
  window.ayPow=function(ids){ try{ return Math.round((ids||squad()).reduce((a,id)=>a+heroPowerEff(id),0)); }catch(e){ return 0; } };
  const isAy=e=>!!(e&&!e.hbf&&typeof e.back==='string'&&e.back.indexOf('cmap:')===0), AY=()=>!!(BT&&isAy(BT.e));
  /* ---- Дайсны хүч: ayNeed = дэлгэцэнд харагдах «хэрэгтэй хүч». Таны хүч ≥ энэ тоо бол ихэвчлэн ялна (N-р бүлэг ≈ 5 баатар Lv N).
     KB/KN: тухайн бүлгийн босс / энгийн үеийн хэцүүг тэгшлэх дотоод үржвэр (sim: 30 бүлэг, S зэрэглэлийн 5 баатар). Шагнал энэ тооноос хамаарахгүй. ---- */
  const KB=[1.0, 1.0, 1.0, 1.0, 1.18, 1.29, 1.32, 1.51, 2.35, 2.61, 2.02, 2.29, 1.77, 2.98, 2.94, 2.85, 3.3, 2.86, 3.27, 5.13, 4.52, 4.62, 4.2, 4.8, 4.96, 5.29, 4.2, 5.85, 4.89, 4.54], KN=[1.0, 1.0, 1.0, 1.0, 1.14, 1.33, 1.56, 1.82, 2.22, 2.46, 2.56, 2.77, 2.85, 2.77, 3.23, 3.4, 3.48, 3.67, 3.67, 4.63, 4.86, 4.71, 5.0, 5.34, 6.06, 5.61, 5.93, 6.59, 6.62, 6.49], HK=[9,7.7,7.7,6.2,5.7], HI=[0,7,14,22,29];
  const boss=(ci,s)=>s===CSN(ci)-1, bN=ci=>ci<8?stepP(ci,CSN(ci)-1):7500*Math.pow(45000/7500,(ci-8)/21), rnd=v=>v<1000?Math.round(v):v<1e4?Math.round(v/10)*10:Math.round(v/100)*100;
  window.ayNeed=function(ci,s,h){
    if(h){ let a=0,o=0; for(let k=0;k<30;k++){ if(k<ci) o+=CSN(k); a+=CSN(k); } const x=(o+s)/(a-1); return rnd(1.2*43000*Math.pow(112000/43000,Math.pow(x,0.6))*(boss(ci,s)?1.07:1)); }
    if(ci<8) return stepP(ci,s); const b=bN(ci), p=bN(ci-1); return rnd(boss(ci,s)?b:0.88*(p+(b-p)*(s+1)/CSN(ci))); };
  const ayK=(ci,b,h)=>{ if(!h) return (b?KB:KN)[ci]||1; let j=0; while(j<3&&ci>HI[j+1]) j++; const t=(ci-HI[j])/(HI[j+1]-HI[j]); /* 2026-12-24: Хэцүү горим +20%; 30-р бүлгийн босс дээд зэргийн багт ч давагдахгүй болсон тул жинхэнэ хүч нь хэвээр */ return (HK[j]+(HK[j+1]-HK[j])*Math.max(0,Math.min(1,t)))*(b?(ci===29?1/1.2:1):1.05); };
  window.ayRec=ci=>({lv:Math.min(30,ci+1),sk:ci<4?1:ci<9?2:ci<19?3:4});
  const _sb=startBattle; startBattle=function(i,E){ if(isAy(E)&&!E.ayk){ const ci=+E.back.slice(5); E.ayk=1; E.pc={cav:0,archer:0,foot:0}; E.pd=E.p; E.p=Math.round(E.p*ayK(ci,/БОСС/.test(E.n||''),!!E.hdm)); } return _sb.apply(this,arguments); };
  /* аяны үүргийн засвар {a:цохилт, h:амь, q:эдгээлт}: довтлогч S+ дутуу, эдгээгч ба зарим хамгаалагч илүү байсныг тэгшилнэ (sim) */
  const D=f=>({a:f,h:f});
  window.RKH={ chinggis:D(1.08), subeedei:D(1.5), zev:D(1.45), ogodei:D(1.4),
    mukhulai:D(1.15), khasar:D(1.1), borchi:D(1.15), tolui:D(1.15), jochi:D(1.1), chagadai:D(1.1), jamukha:D(1.15),
    khubilai:D(0.8), sorkhan:D(0.75), khukhchu:D(0.85), arav:D(0.75), sorkh:{q:0.85}, oelun:{a:0.8,h:0.7,q:0.5}, haiyun:{a:0.7,h:0.55,q:0.35} };
  /* 3v3 арена: хоёр талд адил. Зэрэглэлээсээ гажсан баатрыг тэгшилнэ (sim) */
  window.RKA={ zev:1.12, ogodei:1.12, borte:1.25, yesukhei:1.2, jelme:1.12, mukhulai:1.15, khasar:1.08, jochi:1.12, chagadai:1.15, sorkh:1.2, shigi:0.75, boorchu:0.88, belgutei:0.88, oelun:0.88, khukhchu:0.95, arav:0.9 };
  window.autoCast=function(u){ if(!AY()) return castSkill(u); try{
      const L=heroSkills(u.id).filter(k=>skOpen(u.id,k.i)); if(!L.length) return castSkill(u);
      const al=BT.units.filter(x=>!x.side&&!x.sup&&x.hp>0), en=BT.units.filter(x=>x.side&&!x.sup&&x.hp>0), hurt=al.some(a=>a.hp<a.max*0.85), dead=BT.units.some(x=>!x.side&&!x.sup&&x.id&&x.hp<=0);
      const st=u.ski||0;
      for(let n=0;n<L.length;n++){ const j=(st+n)%L.length, k=L[j], sp=(k.arr&&k.arr[5])||{};
        if(sp.heal&&!sp.e&&!sp.atkb&&!sp.arm&&!hurt&&!(sp.rv&&dead)) continue;
        const lo=sp.ex?en.filter(e=>e.hp<=e.max*sp.ex[0]).sort((a,b)=>b.hp-a.hp)[0]:null;
        if(castWith(u,k,lo||null)){ u.ski=(j+1)%L.length; return true; } }
      return castSkill(u);
    }catch(e){ return castSkill(u); } };
  const _r=btRedeploy; btRedeploy=function(){ const r=_r.apply(this,arguments);
    try{ if(AY()&&BT.units){ if(BT.req&&!S.heroes[BT.req]){ const u=BT.units.find(x=>!x.side&&x.id===BT.req), o=BT.sel.filter(x=>S.heroes[x]); if(u&&o.length&&!u.rkl){ u.rkl=1; const w=Math.max(1,ayPow(o)/o.length/Math.max(1,hpL(BT.req))/1.05); u.max*=w; u.hp*=w; u.atk*=w; } }
      BT.units.forEach(u=>{ const k=!u.side&&!u.sup&&u.id&&RKH[u.id]; if(!k||u.rkd) return; u.rkd=1; u.max*=k.h||1; u.hp*=k.h||1; u.atk*=k.a||1; u.hq=k.q||1; });
      BT.p0=BT.units.filter(u=>!u.side&&!u.sup).reduce((a,u)=>a+u.max,0); } }catch(e){} return r; };
})();
