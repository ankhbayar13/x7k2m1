ev(require('/tmp/hx/state.js')); const J=s=>JSON.parse(ev('JSON.stringify('+s+')')||'null'); const D={}, W=G.W;
const P='/tmp/hx/pics/'; fs.rmSync(P,{recursive:true,force:true}); fs.mkdirSync(P); const miss=[];
const put=(n,u)=>{ try{ u=String(u); const b=u.startsWith('data:')?Buffer.from(u.split(',')[1],'base64'):fs.readFileSync(G.ROOT+u.split('?')[0]); fs.writeFileSync(P+n+'.img',b); }catch(e){ miss.push(n+' '+String(u).slice(0,60)); } };
D.RN=J('[1,2,3,4,5].map(i=>RAR[i].n)'); D.RC=J('[1,2,3,4,5].map(i=>RAR[i].g.split(","))');
D.H=J('HEROES').map(h=>{ const id=h.id, q=J(`[hcls("${id}"),htype("${id}")]`), F=J('FACS').find(x=>x.ids.includes(id)); const b=J(`HBIO["${id}"]`)||{};
 const sk=J(`heroSkills("${id}")`).map((s,i)=>({n:s.n,cd:s.cd,d:[]})); for(let L=1;L<=10;L++){ ev(`S.sl=S.sl||{};window.__o=S.sl["${id}"];S.sl["${id}"]=[${L},${L},${L},${L}]`); J(`heroSkills("${id}")`).forEach((s,i)=>sk[i].d.push(s.d)); ev(`if(window.__o)S.sl["${id}"]=window.__o;else delete S.sl["${id}"]`); }
 sk.forEach(s=>{ if(s.d.every(x=>x===s.d[0])) s.d=[s.d[0]]; });
 return {id,n:h.n,s:h.s,lim:h.lim?1:0,c:q[0],t:q[1],f:F?F.n:'',e:ev(`HEPI["${id}"]||""`),b:[b.b||'',b.m||'',b.d||'',b.x||''],k:sk}; });
D.TN=J('TNAME'); D.TR=J('TROW'); D.BT=J('BTDEF'); D.K=J('({dup:DUPSH,stc:STC,jam:stcOf("jamukha",0),stm:STMAX,hl:HLMAX,wm:WMAX,ul:SKUNL,cap:SKCAPS,rates:RATES,sum:SUMMON_COST,rb:RBOXC,rw:RW,pity:50,base:BAL.heroBase,rel:BAL.relCap})'); D.W=J('WPN'); D.R=J('RELICS'); D.pk=J('STNPK'); D.G=J('__g2.G2'); D.free=[["arav"],["boorchu","khubilai","belgutei"]];
D.tb=J('[0.03*1,0.04*1]'); D.S=J('({h:S.heroes,l:S.hl,sh:S.sh,sl:S.sl,hw:S.hw,r:S.relics,q:S.heq,stn:S.stn,sp:S.sp,nw:S.newH,it:__g2.S().it,eq:__g2.S().eq,nx:__g2.S().nx})');
// how much each study adds to the heroes
const nodes=Object.values(JSON.parse(fs.readFileSync('/mnt/project-files/tal-nutgiin-khaan-godot/tools/win.json','utf8')).tal.n).flat(); const z=J('[rsb("mil_atk"),rsb("mil_hp")]'); D.rs={}; const sv=ev('JSON.stringify(S.tal||null)');
for(const n of nodes){ for(const p of ['S.tal']){ ev(`S.tal=S.tal||{l:{}};S.tal.l=S.tal.l||{};S.tal.l["${n.id}"]=5`); const q=J('[rsb("mil_atk"),rsb("mil_hp")]'); if(Math.abs(q[0]-z[0])+Math.abs(q[1]-z[1])>1e-9) D.rs[n.id]=[(q[0]-z[0])/5,(q[1]-z[1])/5]; ev(`delete S.tal.l["${n.id}"]`); } }
D.z=z; D.hk={}; for(const k of ['hk','ls','hs','lsm','hsm','khk']) for(let i=1;i<=5;i++){ const o=ev(`JSON.stringify(S.${k}===undefined?null:S.${k})`); try{ ev(`S.${k}=${i}`); const q=J('[rsb("mil_atk"),rsb("mil_hp")]'); if(Math.abs(q[0]-z[0])+Math.abs(q[1]-z[1])>1e-9) (D.hk[k]=D.hk[k]||{})[i]=[q[0]-z[0],q[1]-z[1]]; }catch(e){} ev(`if(${o==='null'})delete S.${k};else S.${k}=${o}`); }
// numbers to check the Godot rules against
D.T=J('HEROES.filter(h=>S.heroes[h.id]).map(h=>{const r=relicMul(h.id);return [h.id,heroPower(h.id),heroPowerEff(h.id),r.a,r.h,hxA(h.id),hxH(h.id)]})');
for(const h of D.H){ put('th_'+h.id,fs.existsSync(G.ROOT+'hv2/th/'+h.id+'.webp')?'hv2/th/'+h.id+'.webp':ev(`SPRDATA["hp_${h.id}"][0]`)); }
const sb=fs.readFileSync(G.ROOT+'skic.bin'), hl=sb.readUInt32LE(0), hd=JSON.parse(sb.subarray(4,4+hl).toString()); for(const h of D.H) for(let i=0;i<4;i++){ const a=hd[h.id+'_'+i]; if(a) fs.writeFileSync(P+'sk_'+h.id+i+'.img',sb.subarray(4+hl+a[0],4+hl+a[0]+a[1])); else { const u=W.SKP(h.id,i); put('sk_'+h.id+i,u||('hf/sk_'+J(`heroSkills("${h.id}")[${i}].k`)+'.webp')); if(!u) miss.push('generic '+h.id+i); } }
for(const r of D.R) put('rl_'+r.id,ev(`SPRDATA["${r.ic}"][0]`)); for(const s of ['sword','shield','helm','armor','boots']) for(let r=1;r<6;r++) put('g_'+s+r,`rts/it_g5_${s}_${r}.webp`);
for(const w of ['sw','bw','sd']) for(let i=1;i<6;i++) put('w_'+w+i,ev(`SPRDATA["wp_${w}${i}"][0]`)); put('stone',ev('STONEI')); for(const i of [0,1,2]) put('ch'+i,ev(`SPRDATA["chest${i}"][0]`));
for(const c of ['wolf','hawk','arrow','altan']) put('f_'+c,ev(`SPRDATA["f_${c}"][0]`)); fs.writeFileSync('/tmp/hx/hero0.json',JSON.stringify(D)); return [miss,D.rs,D.hk,z,D.T,JSON.stringify(D).length,fs.readdirSync(P).length,G.errs.slice(1,5)];
