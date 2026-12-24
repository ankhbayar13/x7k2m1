import os,json,struct
d='/tmp/god/wdata'; idx={}; blob=bytearray()
for r,_,fs in sorted(os.walk(d)):
    for f in sorted(fs):
        p=os.path.join(r,f); b=open(p,'rb').read(); idx[os.path.relpath(p,d)]=[len(blob),len(b)]; blob+=b
h=json.dumps(idx,separators=(',',':')).encode(); open('/tmp/god/project/war.pak','wb').write(struct.pack('<I',len(h))+h+bytes(blob)); print(len(idx),len(blob))
