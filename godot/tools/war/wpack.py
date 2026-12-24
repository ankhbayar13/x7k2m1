import os,json,struct
import sys; d,o=(sys.argv[1:]+['/tmp/god/wdata','/tmp/god/project/war.pak'])[:2] if len(sys.argv)>2 else ('/tmp/god/wdata','/tmp/god/project/war.pak'); idx={}; blob=bytearray()
for r,_,fs in sorted(os.walk(d)):
    for f in sorted(fs):
        p=os.path.join(r,f); b=open(p,'rb').read(); idx[os.path.relpath(p,d)]=[len(blob),len(b)]; blob+=b
h=json.dumps(idx,separators=(',',':')).encode(); open(o,'wb').write(struct.pack('<I',len(h))+h+bytes(blob)); print(len(idx),len(blob))
