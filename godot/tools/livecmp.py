# compares the page folder with the list of live files (list_files saved as json)
import json,sys,hashlib,os,glob
t=json.load(open(sys.argv[1])); L=None
for q in t:
    try: d=json.loads(q['text'])
    except Exception: continue
    if 'files' in d: L={f['path']:f.get('sha256') for f in d['files']}
P='/home/user/godot-page'; H={}
for r,_,fs in os.walk(P):
    for f in fs: p=os.path.join(r,f); H[os.path.relpath(p,P)]=hashlib.sha256(open(p,'rb').read()).hexdigest()
print('live',len(L),'here',len(H)); inv={v:k for k,v in L.items()}
print('new/changed',[ (k,inv.get(v,'')) for k,v in sorted(H.items()) if L.get(k)!=v]); print('only live',[k for k in L if k not in H])
