# decopak.py repo wsrc out.pak : pictures of decorations (from index.html DEC_D), the village wall and its guards (hf/hr) -> deco.pak
import re,json,sys,base64,io,struct
from PIL import Image
R,S,O=sys.argv[1:4]
l=next(x for x in open(R+'/index.html',encoding='utf8') if x.startswith('const DEC_D=')); d=json.loads(l[len('const DEC_D='):].rstrip().rstrip(';'))
def sheet(L,W,q):  # [(name, picture)] -> one page and the places in it
    L=sorted(L,key=lambda a:-a[1].height); x=y=2; h=0; at={}
    for n,im in L:
        if x+im.width+4>W: x=2; y+=h+4; h=0
        at[n]=[x,y,im.width,im.height]; x+=im.width+4; h=max(h,im.height)
    pg=Image.new('RGBA',(W,y+h+2)); 
    for n,im in L: pg.paste(im,at[n][:2])
    f=io.BytesIO(); pg.save(f,'WEBP',quality=q,method=6); return f.getvalue(),at
files={}; meta={}; L=[]
for g,c in (('tiles','t'),('fences','f'),('props','p')):
    meta[g]=[]
    for i,m in enumerate(d[g]):
        L.append((c+str(i),Image.open(io.BytesIO(base64.b64decode(m.pop('u').split(',',1)[1]))).convert('RGBA'))); meta[g].append(m)
for n,k,w in (('stupa','b_nb_suvarga1',150),('tower','b_twr1',150)):
    im=Image.open(S+'/'+k+'.img').convert('RGBA'); L.append((n,im.resize((w,round(w*im.height/im.width)),Image.LANCZOS)))
b,at=sheet(L,1000,88); files['deco/page.webp']=b; meta['at']=at
for t in '123': b,at=sheet([(n,Image.open(R+'/hf/hr/t'+t+n+'.webp').convert('RGBA')) for n in 'abcde'],700,86); files['deco/w'+t+'.webp']=b; meta['w'+t]=at
M=[]; half=lambda im,k:im.resize((round(im.width*k),round(im.height*k)),Image.LANCZOS)
for k in 'frbl':
    im=Image.open(R+'/hf/hr/arch_'+k+'.webp').convert('RGBA')
    for i in range(4): M.append((k+str(i),half(im.crop((i*150,0,i*150+150,212)),.7)))
im=Image.open(R+'/hf/hr/guard.webp').convert('RGBA')
for i in range(2): M.append(('g'+str(i),half(im.crop((i*160,0,i*160+160,320)),.55)))
b,at=sheet(M,480,86); files['deco/men.webp']=b; meta['men']=at
files['deco/meta.json']=json.dumps(meta,separators=(',',':')).encode()
ix={}; blob=b''
for k,v in files.items(): ix[k]=[len(blob),len(v)]; blob+=v
h=json.dumps(ix).encode(); open(O,'wb').write(struct.pack('<I',len(h))+h+blob); print({k:len(v) for k,v in files.items()}); print(meta['at']['stupa'],meta['at']['tower'],meta['w1'],Image.open(io.BytesIO(files['deco/page.webp'])).size)
