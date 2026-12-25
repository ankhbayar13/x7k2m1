import json
O=[json.loads(x) for x in json.load(open('/tmp/cmp/old1.json'))]; A=json.load(open('/tmp/cmp/app1.json')); n=bad=0
def c(p,x,y,tol=0.012):
    global n,bad
    if isinstance(x,dict):
        for k in set(x)|set(y if isinstance(y,dict) else {}): c(p+'.'+k,x.get(k,0),(y or {}).get(k,0),tol)
        return
    if isinstance(x,list):
        for i,(a,b) in enumerate(zip(x,y)): c(p+'.%d'%i,a,b,tol)
        return
    n+=1
    if abs(x-y)>max(1.01,tol*abs(x)): bad+=1; print(f'{p}: old {x:.1f} app {y:.1f}')
for o,a in zip(O,A):
    for k in ('mul','rate','wood','stone','farm','cap','food','wage','acap','pop','sm','quota','trc','need','cost','beast','wk','post','off','xp'): c(o['n']+'.'+k,o[k],a[k])
print(n,'numbers,',bad,'differ')
