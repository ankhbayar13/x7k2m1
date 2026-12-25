# what the link needs: changed files, files to take away; writes the new state to link.new.json
import json,hashlib,os
R='/home/user/godot-page'; L=json.load(open('/tmp/god/link.json')); N={}
for r,_,fs in os.walk(R):
    for f in fs: p=os.path.join(r,f); b=open(p,'rb').read(); N[os.path.relpath(p,R)]=[hashlib.sha256(b).hexdigest(),len(b)]
ch=[k for k in N if L.get(k,[0])[0]!=N[k][0]]; rm=[k for k in L if k not in N]
json.dump(N,open('/tmp/god/link.new.json','w')); print(len(N),'files; changed',len(ch),sum(N[k][1] for k in ch)/1e6,'MB'); print(json.dumps([{'as':k,'path':R+'/'+k} for k in ch])); print(json.dumps(rm))
