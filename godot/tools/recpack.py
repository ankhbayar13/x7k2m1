# recpack.py data_dir : day*.bin (deltas) -> absolute u16 columns, gzip; merges the extra pictures into village.json
import sys,json,gzip,os
import numpy as np
D=sys.argv[1]; v=json.load(open(D+'/village.json')); O=D+'/days'; os.makedirs(O,exist_ok=True)
for s in range(4):
    m=json.load(open(f'{D}/rec/day{s}.json')); b=np.fromfile(f'{D}/rec/day{s}.bin',dtype=np.uint8); h=len(b)//2
    a=(b[:h].astype(np.uint32)|(b[h:].astype(np.uint32)<<8)).reshape(6,len(m['ents']),m['n']); a=(np.cumsum(a,axis=2)&65535).astype('<u2')
    v['spr'].update(m.pop('add')); raw=a.tobytes(); g=gzip.compress(raw,9); open(f'{O}/{s}.gz','wb').write(g); m['size']=len(raw); m.pop('I0',0)
    json.dump(m,open(f'{O}/{s}.json','w'),ensure_ascii=False,separators=(',',':')); x=a[0]/16-64; print(s,a.shape,len(g),x.min(),x.max(),'max step',np.abs(np.diff(x,axis=1)).max())
json.dump(v,open(D+'/village.json','w'),ensure_ascii=False)
