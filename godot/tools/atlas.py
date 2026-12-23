# atlas.py src dst : people and animal frames cut out, brought to the size the closest zoom needs, and packed into 2048 pages
import json,os,sys,shutil,glob,math
from PIL import Image
S,D=sys.argv[1:3]; shutil.rmtree(D,ignore_errors=True); shutil.copytree(S,D,ignore=shutil.ignore_patterns('rec'))
v=json.load(open(D+'/village.json')); keys=set(e['k'] for e in v['ents'])
for f in glob.glob(D+'/days/*.json'): keys|=set(json.load(open(f))['K'])
keys={k for k in keys if k in v['spr']}; ew={}
for f in [None]+glob.glob(D+'/days/*.json'):
    es=v['ents'] if f is None else json.load(open(f))['ents']
    for e in es:
        if not e['base']: ew[e['type']]=e['w']
imgs={}; frames={}
for k in sorted(keys):
    n,x,y,w,h,ds,dh,ax=v['spr'][k]; im=imgs.setdefault(n,Image.open(f'{S}/tex/{n}.webp').convert('RGBA'))
    u=dh if dh else ds*h/w; q=min(1,16*u/h) if u else 1; W,H=max(1,round(w*q)),max(1,round(h*q)); frames.setdefault((n,x,y,w,h),[W,H,[]])[2].append(k)
P=[]; 
def page(): P.append([Image.new('RGBA',(2048,2048)),4,68,0]); return P[-1]
disc=Image.open(S+'/tex/trees.webp').convert('RGBA').crop((28,720,228,920)).resize((64,64),Image.LANCZOS)
cur=page(); cur[0].paste(disc,(0,0))
for f,(W,H,ks) in sorted(frames.items(),key=lambda t:-t[1][1]):
    n,x,y,w,h=f
    if cur[1]+W+4>2048: cur[1]=4; cur[2]+=cur[3]+4; cur[3]=0
    if cur[2]+H+4>2048: cur=page(); cur[0].paste(disc,(0,0))
    c=imgs[n].crop((int(x),int(y),int(x+w),int(y+h))); c=c.convert('RGBa').resize((W,H),Image.LANCZOS).convert('RGBA') if (W,H)!=(w,h) else c
    cur[0].paste(c,(cur[1],cur[2]))
    for k in ks: v['spr'][k]=[f'ents{len(P)-1}',cur[1],cur[2],W,H,*v['spr'][k][5:]]
    cur[1]+=W+4; cur[3]=max(cur[3],H)
used={s[0] for s in v['spr'].values()}
P[-1][0]=P[-1][0].crop((0,0,2048,min(2048,(P[-1][2]+P[-1][3]+4+255)//256*256)))
for i,p in enumerate(P): p[0].save(f'{D}/tex/ents{i}.webp',quality=90,method=4)
for n in imgs:
    if n not in used: os.remove(f'{D}/tex/{n}.webp')
m=Image.open(D+'/tex/road_mask.webp'); a=m.getchannel('A') if m.mode=='RGBA' else m.getchannel('R'); Image.merge('RGB',(a,a,a)).save(D+'/tex/road_mask.webp',lossless=True) # road strength as grey, read as one channel
v['disc_e']=[1.3,1.3,61.4,61.4]
json.dump(v,open(D+'/village.json','w'),ensure_ascii=False,separators=(',',':')); print(len(frames),'frames',len(P),'pages',[p[0].size for p in P])

# panel pictures: one page
U={os.path.basename(f)[:-5]:Image.open(f).convert('RGBA') for f in glob.glob(D+'/ui/*.webp')}; W=2048; x=y=8; rh=0; R={}
for n,im in sorted(U.items(),key=lambda t:-t[1].height):
    if x+im.width+8>W: x=8; y+=rh+16; rh=0
    R[n]=[x,y,im.width,im.height]; x+=im.width+16; rh=max(rh,im.height)
pg=Image.new('RGBA',(W,(y+rh+8+63)//64*64))
for n,im in U.items(): pg.paste(im,(R[n][0],R[n][1])); os.remove(f'{D}/ui/{n}.webp')
pg.save(D+'/ui/page.webp',quality=94,method=4); v['ui']=R
json.dump(v,open(D+'/village.json','w'),ensure_ascii=False,separators=(',',':')); print('ui',pg.size)
