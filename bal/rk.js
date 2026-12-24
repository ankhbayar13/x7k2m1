/* Баатрын зэрэглэл (S+ S A B C) ба авто тулааны чадвар — 2026-12-24.
   1) autoCast: авто тулаанд 1→2→3→4 нээгдсэн чадварыг ээлжлэн хэрэглэнэ (өмнө нь зөвхөн 1-рийг).
   2) RKH: баатар бүрийн тулааны үржвэр {a:цохилт, h:амь, q:эдгээлт}.
   Хоёулаа ЗӨВХӨН Түүхэн аянд (back = cmap:). Арена, уралдаан, дээрэм, найзын тулаан хэвээр.
   Тоонууд нь симуляцаар тааруулсан (S+ > S > A > B > C). */
(function(){
  const D=(f)=>({a:f,h:f}), P=(f,q)=>({a:f,h:f,q:q});
  window.RKH={
    /* S+ */ chinggis:{a:1.6}, subeedei:D(2.4), zev:D(2.7), ogodei:D(2.4),
    /* S  */ mukhulai:D(1.8), khasar:D(1.8), borchi:D(1.8), tolui:D(1.8), jochi:D(1.8), chagadai:D(1.8), jamukha:D(1.8), borte:P(1.5,1.25), shigi:P(1.9,1.25), jelme:D(1.15), yesukhei:D(1.3),
    /* A  */ boorchu:D(1.2), belgutei:D(1.5), hulan:P(2,1.3), yelu:P(2,1.3), khubilai:D(0.65), sorkhan:D(0.6), oelun:{q:0.45},
    /* B  */ khukhchu:D(0.55), haiyun:{q:0.4},
    /* C  */ arav:D(0.5)
  };
  const AY=()=>!!(BT&&BT.e&&!BT.e.hbf&&typeof BT.e.back==='string'&&BT.e.back.indexOf('cmap:')===0);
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
    try{ if(AY()&&BT.units){ BT.units.forEach(u=>{ const k=!u.side&&!u.sup&&u.id&&RKH[u.id]; if(!k||u.rkd) return; u.rkd=1; u.max*=k.h||1; u.hp*=k.h||1; u.atk*=k.a||1; u.hq=k.q||1; });
      BT.p0=BT.units.filter(u=>!u.side&&!u.sup).reduce((a,u)=>a+u.max,0); } }catch(e){} return r; };
})();
