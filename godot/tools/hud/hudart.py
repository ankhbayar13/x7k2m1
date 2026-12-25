# hudart.py hs hd out repo : pictures and numbers of the HUD windows. hud0.pak = numbers + small common pictures, hud.pak = the rest (loaded when shown).
import sys,json,glob,os,struct,io
from PIL import Image,ImageDraw,ImageChops
S,J,O,R=sys.argv[1:5]; D={}; IM={}
for f in sorted(glob.glob(J+'/*.json')): q=json.load(open(f)); D.update(q['d']); IM.update(q['im'])
def fit(im,w,h): q=min(1,w/im.width,h/im.height); return im.convert('RGBa').resize((max(1,round(im.width*q)),max(1,round(im.height*q))),Image.LANCZOS).convert('RGBA') if q<1 else im
def trim(im): b=im.getchannel('A').point(lambda v:255 if v>8 else 0).getbbox(); return im.crop(b) if b else im
def disc(im,q=.98):
    w,h=im.size; m=Image.new('L',(w*4,h*4)); ImageDraw.Draw(m).ellipse((w*4*(1-q)/2,h*4*(1-q)/2,w*4*(1+q)/2,h*4*(1+q)/2),fill=255); im=im.copy(); im.putalpha(ImageChops.multiply(im.getchannel('A'),m.resize((w,h),Image.LANCZOS))); return im
G={}; F={}; at={}
def out(im,k,q):
    b=io.BytesIO(); im.save(b,'webp',quality=q,method=4,alpha_quality=84); F[k+'.webp']=b.getvalue()
for n,(g,w,h,c) in IM.items():
    im=Image.open(f'{S}/{n}.img').convert('RGBA')
    if c=='top': im=trim(im); m=min(im.width,im.height); x=(im.width-m)//2; im=disc(fit(im.crop((x,0,x+m,m)),w,h))
    elif c=='sq': m=min(im.size); x=(im.width-m)//2; y=(im.height-m)//2; im=disc(fit(im.crop((x,y,x+m,y+m)),h,h))
    elif c=='raw': im=fit(im,w,h)
    elif c=='ofbg': im=im.crop((0,300,941,300+530))
    elif g!='big' or n.startswith('hf_'): im=fit(trim(im),w,h)
    if n=='g_ofar': G.setdefault(g,[]).append(('g_ofal',im.transpose(Image.FLIP_LEFT_RIGHT)))
    if n in('pbg_0','pbg_s1') or c=='bg':
        H=round(im.width*.56); t=round(max(0,im.height-H)*(.3 if n=='pbg_0' else .02 if g=='bgt' else .6)); out(im.convert('RGB').crop((0,t,im.width,t+H)).resize((800,448) if g=='bgt' else (1024,574),Image.LANCZOS),'win/bg_u_'+n,82)
    elif g=='big':
        im=fit(im,w,h); im=im if im.getextrema()[3][0]<250 else im.convert('RGB'); out(im,'win/u/'+n,82); at['u_'+n]=['win/u/'+n,0,0,im.width,im.height]
    else: G.setdefault(g,[]).append((n,im))
def rows(L,W):
    A=[];C=[];y=4
    for n,im in L:
        r=next((r for r in A if r[0]+im.width+5<=W and im.height<=r[2]),None)
        if r is None: r=[4,y,im.height]; A.append(r); y+=im.height+8
        C.append((n,im,r[0],r[1])); r[0]+=im.width+8
    return C,y
for g,L in G.items():
    L.sort(key=lambda t:-t[1].height); P=[[]]; s=0
    for t in L:
        k=(t[1].width+8)*(t[1].height+8)/1e6
        if s+k>.7: P.append([]); s=0
        P[-1].append(t); s+=k
    for i,L in enumerate(P):
        C,y=rows(L,1024); W=max(x+im.width for _,im,x,_ in C)+4; pg=Image.new('RGBA',(W,y)); k='win/u_'+g+(str(i+1) if i else '')
        for n,im,x,yy in C: pg.paste(im,(x,yy)); at['u_'+n]=[k,x,yy,im.width,im.height]
        out(pg,k,86)
def pack(name,K):
    idx={}; blob=bytearray()
    for k in K: idx[k]=[len(blob),len(F[k])]; blob+=F[k]
    h=json.dumps(idx,separators=(',',':')).encode(); open(O+'/'+name,'wb').write(struct.pack('<I',len(h))+h+bytes(blob)); print(name,len(idx),len(blob)//1000,'kB')
for f in sorted(glob.glob(J+'x/*.json')): F['tx/'+os.path.basename(f)]=open(f,'rb').read()  # long texts of the guide and the old book
D['at']=at; F['hud.json']=json.dumps(D,ensure_ascii=False,separators=(',',':')).encode()
E=[k for k in F if k=='hud.json' or k.startswith('win/u_hud')]; pack('hud0.pak',E); pack('hud.pak',[k for k in F if k not in E])
print({k[4:-5]:len(v)//1000 for k,v in F.items() if len(v)>60000})
