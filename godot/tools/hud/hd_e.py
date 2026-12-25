# effects of every study (per level), wonder step; from the live game's own rsb()
import json,sys; sys.path.insert(0,'/tmp/ref')
import urllib.request
def ev(x): return json.loads(urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:7071',data=('return ev('+json.dumps(x)+')').encode())).read())
K=["eco_prod","eco_proc","eco_sell","eco_farm","eco_cap","eco_herd","eco_heal","mil_troop","tr_cav","tr_archer","tr_foot","mil_all","mil_atk","mil_hp","mil_def","mil_hunt","cul_xp","cul_cd","cul_pass","cul_pop","bld_spd","rs_spd"]
t=json.load(open('/home/claude/gdt/godot/tools/win.json'))['tal']['n']; ids=[n['id'] for b in 'mec' for n in t[b]]
A=ev('(function(){ var K=%s, ids=%s, o={}, s=S.tal.l; ids.forEach(function(id){ var g=function(l){ S.tal.l={}; S.tal.l[id]=l; return K.map(function(k){ return rsb(k)||0; }); }; S.tal.l={}; var z=K.map(function(k){ return rsb(k)||0; }); var a=g(1), c=g(3), b=g(5); o[id]={}; K.forEach(function(k,i){ var x=b[i]-z[i]; if(Math.abs(x)>1e-9) o[id][k]=[+(a[i]-z[i]).toFixed(5),+(c[i]-z[i]).toFixed(5),+x.toFixed(5)]; }); }); S.tal.l=s; return JSON.stringify(o); })()'%(json.dumps(K),json.dumps(ids)))
bad=[(i,k,v) for i,e in A.items() for k,v in e.items() if abs(v[0]*3-v[1])>2e-4 or abs(v[0]*5-v[2])>2e-4]; print('not even',bad[:5],len(bad)); print('no effect',[i for i,e in A.items() if not e][:20])
ef={i:{k:round(v[2]/5,6) for k,v in e.items()} for i,e in A.items() if e}
W=ev('JSON.stringify({hk:WSTG.map(function(x){return x.ef}),ls:WD2.ls.st.map(function(x){return x.ef}),hs:WD2.hs.st.map(function(x){return x.ef})})')
j=json.load(open('/tmp/god/hd/c.json')); j['d'].update(ef=ef,wef=W); j['d'].pop('rsb',0); json.dump(j,open('/tmp/god/hd/c.json','w'),ensure_ascii=False); print(len(ef),W['hk'],sorted({k for e in ef.values() for k in e}))
