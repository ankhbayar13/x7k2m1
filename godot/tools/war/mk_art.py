# pictures of the war windows and of the battle buttons -> wdata/win/*.webp + wdata/war.json (where each sits)
import json,os,glob
from PIL import Image,ImageDraw
R='/home/claude/x7k2m1/'; O='/tmp/god/wdata/'; os.makedirs(O+'win',exist_ok=True); at={}
def op(p): return Image.open(R+p+'.webp').convert('RGBA')
def crop(im): b=im.getbbox(); return im.crop(b) if b else im
def fit(im,w,h=None):
    h=h or w; k=min(w/im.width,h/im.height); return im.resize((max(1,round(im.width*k)),max(1,round(im.height*k))),Image.LANCZOS) if k<1 else im
def disc(im,s):
    im=im.resize((s,s),Image.LANCZOS); m=Image.new('L',(s*4,s*4),0); ImageDraw.Draw(m).ellipse((4,4,s*4-5,s*4-5),fill=255); m=m.resize((s,s),Image.LANCZOS); a=im.split()[3]; from PIL import ImageChops; im.putalpha(ImageChops.multiply(a,m)); return im
def sheet(name,P,W=1024,q=88):
    P=sorted(P.items(),key=lambda k:-k[1].height); x=y=rh=0; pos=[]
    for n,im in P:
        if x+im.width+2>W: x=0; y+=rh+2; rh=0
        pos.append((n,im,x,y)); x+=im.width+2; rh=max(rh,im.height)
    H=y+rh; s=Image.new('RGBA',(W,H))
    for n,im,x,y in pos: s.paste(im,(x,y)); at[n]=['win/'+name,x,y,im.width,im.height]
    s.save(O+'win/%s.webp'%name,quality=q,method=6); print(name,W,H,os.path.getsize(O+'win/%s.webp'%name)//1024,'KB')
def single(n,im,q=84): im.save(O+'win/%s.webp'%n,quality=q,method=6); at[n]=['win/'+n,0,0,im.width,im.height]
B={}
for n,p in (('b_att','hf/ay/n1'),('b_hold','rts/emx_hand'),('b_back','rts/emx_whiteflag'),('b_horn','rts/emx_horn2'),('b_arch','rts/cls_archer'),('b_inf','rts/cls_heavy'),('b_cav','rts/cls_cav')): B[n]=fit(crop(op(p)),110)
B['b_flag']=fit(crop(op('rts/flag01')),110); B['b_ram']=fit(crop(op('hf/rs/rs_cat')),110)
for k in ('charge','haste','heal','might','volley','ward'): im=op('hf/rt_k_'+k); s=min(im.size); l=(im.width-s)//2; t=(im.height-s)//2; B['k_'+k]=disc(im.crop((l,t,l+s,t+s)),110)
sheet('war_b',B,700)
exec(open('/tmp/god/war/mk_art2.py').read()) if os.path.exists('/tmp/god/war/mk_art2.py') else None
for k in ('cm','tr','wm','ar','cl','se'):
    im=op('hf/hb/w_'+k); h=im.height; w=min(im.width,round(h*1.74)); x=(im.width-w)*(.62 if k!='cm' else .75); im=im.crop((round(x),0,round(x)+w,h)); single('w_'+k,im.resize((592,340),Image.LANCZOS).convert('RGB'),82)
Image.open(R+'battle3d/load.webp').convert('RGB').resize((1024,round(1024*Image.open(R+'battle3d/load.webp').height/Image.open(R+'battle3d/load.webp').width)),Image.LANCZOS).save(O+'win/bg_bload.webp',quality=80,method=6)
im=Image.open(R+'battle3d/load.webp').convert('RGB'); at['bg_bload']=['win/bg_bload',0,0,1024,576]
json.dump({'at':at},open(O+'war.json','w'),separators=(',',':'))
