import os,sys,json,struct
# python3 -I pack.py data_dir out_dir : assets.pak (village, fonts, what all windows share) and win.pak (window pictures)
d,o=sys.argv[1:3]
def pack(name,ok):
    idx={}; blob=bytearray()
    for r,_,fs in sorted(os.walk(d)):
        for f in sorted(fs):
            p=os.path.join(r,f); k=os.path.relpath(p,d).replace(os.sep,'/')
            if ok(k): b=open(p,'rb').read(); idx[k]=[len(blob),len(b)]; blob+=b
    h=json.dumps(idx,separators=(',',':')).encode(); open(os.path.join(o,name),'wb').write(struct.pack('<I',len(h))+h+bytes(blob)); print(name,len(idx),len(blob))
big=lambda k: k.startswith('win/') and k!='win/core.webp'
pack('assets.pak',lambda k: not big(k)); pack('win.pak',big)
