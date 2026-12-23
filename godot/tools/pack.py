import os,sys,json,struct
# python3 -I pack.py data_dir out.pak : one file with every picture, font and village.json
d,o=sys.argv[1:3]; idx={}; blob=bytearray()
for r,_,fs in sorted(os.walk(d)):
    for f in sorted(fs):
        p=os.path.join(r,f); b=open(p,'rb').read(); idx[os.path.relpath(p,d).replace(os.sep,'/')]=[len(blob),len(b)]; blob+=b
h=json.dumps(idx,separators=(',',':')).encode(); open(o,'wb').write(struct.pack('<I',len(h))+h+bytes(blob)); print(len(idx),len(blob))
