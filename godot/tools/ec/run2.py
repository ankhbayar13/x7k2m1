import json,urllib.request
s=json.load(open('/tmp/cmp/states.json'))[2]; A=json.load(open('/tmp/cmp/app2.json'))
b=open('/tmp/ref/c5.txt').read().split('\n',2)[2]
b='a.w.__st=%s; a.w.__nm=%s;\n'%(json.dumps(json.dumps(s)),json.dumps(json.dumps(list(A))))+b
b=b.replace("try{ if(S.zsg) S.zsg.on={}; if(window.zsOff) zsOff(); }catch(e){}","S.zs={on:{}};").replace("if(p[0]=='law'&&window.__law) __law(p[1]);","if(p[0]=='law') S.zs.on[p[1]]=1;")
open('/tmp/cmp/old2.json','wb').write(urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:7801',b.encode()),timeout=60).read())
