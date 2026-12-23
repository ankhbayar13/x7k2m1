// builds a developed demo village inside the original game, using the game's own freeSpot()
module.exports=function(g){ return g.ev(`(function(){
 const LV={ger:12,ger2:4,ger3:4,ger4:3,hashaa:8,modcex:8,mahcex:7,horgo:9,market:6,hureo:8,tarialan:5,airag:4,aaruul:4,tos:3,esgii:3,buuz:4,hushuu:1,ovoo:2,naadamring:1,suvarga:1,stable:7,range:7,yard:7,well:3,smith:6,school:5,healer:4,tower:5,temple:3,orders:3};
 S.pl=18; S.zones=S.zones||{}; for(let c=0;c<3;c++) for(let r=1;r<4;r++) S.zones[c+'_'+r]=1; S.zones['1_4']=1;
 S.bld.ger=12; Object.assign(S.animals,{honi:9,yamaa:6,uher:4,aduu:5,temee:3}); S.met=true;
 Object.assign(S.res,{meat:12450,milk:8320,wool:6140,grain:9870,wood:15200,stone:7400,gold:48250,alt:365});
 S.prof.name='Тоглогч';
 const C=S.pos.ger, bad=[]; const order=Object.keys(LV).filter(k=>k!=='ger').sort((a,b)=>{const A=bdims(a,LV[a]),B=bdims(b,LV[b]);return B.w*B.h-A.w*A.h;});
 order.forEach(k=>{ if(!BUILD[k]) return; S.bld[k]=LV[k]; const d=bdims(k); let best=null;
  for(let y=360;y<1380;y+=8) for(let x=6;x<WW-d.w-4;x+=8){ const q=Math.hypot(x+d.w/2-C.x-20,(y+d.h/2-C.y-20)*0.8); if(best&&q>=best.q) continue;
    let ok=true; const rc={x:x-7,y:y-10,w:d.w+14,h:d.h+16}; for(const j of BKEYS){ if(S.pos[j]&&ovl(rc,brect(j),4)){ ok=false; break; } }
    const o1=bdims; if(ok&&freeSpot(k,x,y)) best={x,y,q}; }
  if(best) S.pos[k]={x:best.x,y:best.y}; else { S.bld[k]=0; bad.push(k); } });
 try{ syncEnts(true); }catch(e){ bad.push('ents '+e); } try{ refresh(); }catch(e){ bad.push('refresh '+e); }
 return JSON.stringify({bad,n:Object.keys(S.pos).length}); })()`); };
