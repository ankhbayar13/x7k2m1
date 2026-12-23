# winart.py wsrc win.json data_a repo : window pictures -> pages win0.. , backgrounds, soldiers; adds win.json (data + places) to the data folder
import sys,json,glob,os
from PIL import Image
S,J,D,R=sys.argv[1:5]; d=json.load(open(J)); os.makedirs(D+'/win',exist_ok=True)
for f in glob.glob(D+'/win/*'): os.remove(f)
now={b['p'][max(1,b['lv'])] for b in d['bld'].values()}
P={}
def fit(im,w,h): q=min(1,w/im.width,h/im.height); return im.resize((max(1,round(im.width*q)),max(1,round(im.height*q))),Image.LANCZOS) if q<1 else im
for f in glob.glob(S+'/*.img'):
    n=os.path.basename(f)[:-4]; im=Image.open(f).convert('RGBA'); bb=im.getbbox(); 
    if n[:2] in('b_','cp'): im=im.crop(bb) if bb else im
    if n.startswith('b_'): im=fit(im,460,340) if n in now else fit(im,300,220)
    elif n.startswith('cp') or n.startswith('wd_'): im=fit(im,280,210)
    elif n.startswith('f_'): w=im.width; im=fit(im.crop((0,0,w,w)).resize((104,104),Image.LANCZOS),104,104)
    elif n.startswith('r_'): im=fit(im,150,150)
    elif n.startswith('i_'): im=fit(im,150,130)
    P[n]=im
for a,b in (('hk','khk/k'),('ls','wd/ls'),('hs','wd/hs')):
    for i in range(5):
        im=Image.open(f'{R}/hf/{b}{i+1}.webp').convert('RGBA'); im=im.crop(im.getbbox()); P[f'wd_{a}{i}']=fit(im,280,210)
h=R+'/hf/hb/'
for n,q in (('back',1),('btn',.8),('btx',.8),('ttl',.8),('lvb',.66),('pan',.6),('frm',.6)):
    im=Image.open(h+n+'.webp').convert('RGBA'); 
    if n in('pan','frm'): # only the corners and a short middle are needed
        w,H=im.size; m=Image.new('RGBA',(w,400)); m.paste(im.crop((0,0,w,200)),(0,0)); m.paste(im.crop((0,H-200,w,H)),(0,200)); im=m if n=='frm' else im
    P['h_'+n]=im.resize((round(im.width*q),round(im.height*q)),Image.LANCZOS)
P['i_stone']=fit(Image.open(R+'/hf/sq/st_ic.webp').convert('RGBA'),150,130)
for x in glob.glob(R+'/hf/tr/h_*.webp')+glob.glob(R+'/hf/tr/i_*.webp'): P['t'+os.path.basename(x)[:-5]]=fit(Image.open(x).convert('RGBA'),150,150)
for x in ('hammer','ok','no','clock','home','queue'):
    f=f'{S}/../wemj/{x}.png'
    if os.path.exists(f): P['e_'+x]=Image.open(f).convert('RGBA')
from PIL import ImageDraw,ImageChops
def round_(im,q=.98): # cut to a circle, four times finer and scaled down
    w,h=im.size; m=Image.new('L',(w*4,h*4)); a,b=w*4*(1-q)/2,h*4*(1-q)/2; ImageDraw.Draw(m).ellipse((a,b,w*4-a,h*4-b),fill=255); m=m.resize((w,h),Image.LANCZOS); im=im.copy(); im.putalpha(ImageChops.multiply(im.getchannel('A'),m)); return im.crop((round(w*(1-q)/2),round(h*(1-q)/2),round(w-w*(1-q)/2),round(h-h*(1-q)/2)))
for n in list(P):
    if n.startswith(('r_','f_n')) or n[:4] in('th_f','th_a','th_c','th_s'):
        im=round_(P[n])
        if n not in('r_c6','f_n8'): del P[n]
        P['o_'+n]=im
# white shapes, coloured when drawn: full disc and rings of a few thicknesses, 72 px, and a flat spot
SH=[]
for t in (0,.11,.16,.23,.32):
    z=72*8; m=Image.new('L',(z,z)); g=ImageDraw.Draw(m); g.ellipse((0,0,z-1,z-1),fill=255)
    if t: q=t*z/2; g.ellipse((q,q,z-1-q,z-1-q),fill=0)
    im=Image.new('RGBA',(72,72),(255,255,255,0)); im.putalpha(m.resize((72,72),Image.LANCZOS)); SH.append(im)
SH.append(Image.new('RGBA',(16,16),(255,255,255,255)))
W=2048; pages=[]; pl={}; x=y=6; rh=0; cur=None
for n,im in sorted(P.items(),key=lambda t:-t[1].height):
    if cur is None or x+im.width+6>W: x=6; y+=rh+12 if cur else 0; rh=0
    if cur is None or y+im.height+6>W: cur=Image.new('RGBA',(W,W)); pages.append([cur,0]); [cur.paste(s,(8+i*88,8)) for i,s in enumerate(SH)]; x=6; y=96; rh=0
    cur.paste(im,(x,y)); pl[n]=[len(pages)-1,x,y,im.width,im.height]; x+=im.width+12; rh=max(rh,im.height); pages[-1][1]=y+rh+8
for i,(p,b) in enumerate(pages): p=p.crop((0,0,W,min(W,(b+63)//64*64))); p.save(f'{D}/win/page{i}.webp',quality=92,method=4); print(i,p.size)
BG={'build':.30,'life':.30,'fac':.35,'army':.12,'trade':.35,'field':.35,'mal':.35,'khan':.35,'steppe':.42,'summer':.42,'agh':.40,'bag':.35,'quest':.35,'treasure':.35}
for n,c in BG.items():
    im=Image.open(f'{R}/rts/bg_{n}.webp').convert('RGB'); w,H=im.size; hh=round(w*0.56); t=round((H-hh)*c); im=im.crop((0,t,w,t+hh)).resize((1024,574),Image.LANCZOS); im.save(f'{D}/win/bg_{n}.webp',quality=86,method=4)
for t in 'face'.replace('e','').replace('f','f')+'s':
    for i in range(1,8):
        p=f'{R}/hf/tr/{"tr_" if t=="s" else "n_"}{t}{i}.webp'
        if os.path.exists(p): im=Image.open(p).convert('RGBA'); im=im.crop(im.getbbox()); fit(im,760,760).save(f'{D}/win/tr_{t}{i}.webp',quality=88,method=4)
d['at']=pl; d['now']=sorted(now); json.dump(d,open(D+'/win.json','w'),ensure_ascii=False,separators=(',',':')); print(len(pl),sum(os.path.getsize(f) for f in glob.glob(D+'/win/*'))/1e6)
