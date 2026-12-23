# heroart.py pics hero0.json out.pak repo : hero pictures -> hero.pak and the tables -> hero_data.pak. Same format and names as win.pak (assets.gd).
import sys,json,glob,os,struct,io
from PIL import Image,ImageDraw,ImageChops
S,J,O,R=sys.argv[1:5]; d=json.load(open(J)); H=R+'/hf/'; F={}
def op(p): return Image.open(p).convert('RGBA')
def fit(im,w,h): q=min(1,w/im.width,h/im.height); return im.resize((max(1,round(im.width*q)),max(1,round(im.height*q))),Image.LANCZOS) if q<1 else im
def webp(im,q=90): b=io.BytesIO(); im.save(b,'WEBP',quality=q,method=4); return b.getvalue()
def disc(im,q=.98):
    w,h=im.size; m=Image.new('L',(w*4,h*4)); a,b=w*4*(1-q)/2,h*4*(1-q)/2; ImageDraw.Draw(m).ellipse((a,b,w*4-a,h*4-b),fill=255); m=m.resize((w,h),Image.LANCZOS); im=im.copy(); im.putalpha(ImageChops.multiply(im.getchannel('A'),m)); return im
def hexa(im): # portrait cut to the frame's six corners
    w,h=im.size; m=Image.new('L',(w*4,h*4)); ImageDraw.Draw(m).polygon([(w*2,0),(w*4,h*.96),(w*4,h*3.04),(w*2,h*4),(0,h*3.04),(0,h*.96)],fill=255); im=im.copy(); im.putalpha(ImageChops.multiply(im.getchannel('A'),m.resize((w,h),Image.LANCZOS))); return im
def page(name,P,W):
    cur=Image.new('RGBA',(W,2048)); x,y,rh=6,6,0
    for n,im in sorted(P.items(),key=lambda t:-t[1].height):
        if x+im.width+6>W: x=6; y+=rh+12; rh=0
        cur.paste(im,(x,y)); d['at'][n]=['hero/'+name,x,y,im.width,im.height]; x+=im.width+12; rh=max(rh,im.height)
    cur=cur.crop((0,0,W,(y+rh+8+63)//64*64)); F['hero/'+name+'.webp']=webp(cur,92); print(name,cur.size,len(P))
d['at']={}; U={}; G={}
for f in glob.glob(S+'/*.img'):
    n=os.path.basename(f)[:-4]; im=op(f)
    if n.startswith('th_'):
        w,h=im.size; cw=round(h*.852); U['hx_'+n[3:]]=hexa(im.crop(((w-cw)//2,0,(w-cw)//2+cw,h))); U['hd_'+n[3:]]=fit(disc(im),84,84)
    elif n.startswith('w_') or n.startswith('f_') or n=='stone': U['i_stn' if n=='stone' else 'h'+n]=im
    elif n=='rb_war': U[n]=fit(im,110,110)
    elif n.startswith('ch'): G['h'+n]=fit(im,260,260)
    elif n.startswith('g_'): G['h'+n]=fit(im,150,150)
    elif n.startswith('rl_'): G['h'+n]=fit(im,130,130)
for i in range(1,6): U[f'hf{i}']=fit(op(H+f'hb/f{i}.webp'),190,250); U[f'gr{i}']=fit(op(H+f'gr{i}.webp'),150,150)
for a,b,z in (('hi1','i1',150),('hi2','i2',150),('hi3','i3',150),('hsk','sk',180),('hring','ring',200),('st1','st1',72),('st0','st0',72)): U[a]=fit(op(H+'hb/'+b+'.webp'),z,z)
for a in 'SL': G['bk'+a]=fit(op(R+'/rts/shu_scroll'+a+'.webp'),220,220)
page('hu',U,1024); page('hg',G,1024)
for h in d['H']:
    i=h['id']; m=Image.new('RGBA',(4*120,112))
    for q in range(4): m.paste(disc(fit(op(f'{S}/sk_{i}{q}.img').resize((112,112),Image.LANCZOS),112,112)),(q*120,0))
    F[f'hero/s_{i}.webp']=webp(m,88); F[f'hero/a_{i}.webp']=open(H+i+'.webp','rb').read(); a=Image.open(H+i+'.webp'); d['at']['ha_'+i]=['hero/a_'+i,0,0,a.width,a.height]
    for q in range(4): d['at'][f'hs_{i}{q}']=['hero/s_'+i,q*120,0,112,112]
def bg(n,p,box,sz,q=86): F['win/'+n+'.webp']=webp(Image.open(p).convert('RGB').crop(box).resize(sz,Image.LANCZOS),q)
bg('bg_hero',H+'hb/bg.webp',(120,0,1600,830),(1024,574))
bg('bg_sum',H+'sum_bg.webp',(0,850,851,1327),(1024,574)); bg('bg_hall',H+'sr_sum.webp',(0,120,830,585),(1024,574)); bg('bg_sky',H+'sr_bgw.webp',(90,40,1540,600),(1024,574))
def one(n,im,q=88): F['hero/'+n+'.webp']=webp(im,q); d['at'][n]=['hero/'+n,0,0,im.width,im.height]
one('khan',Image.open(H+'sum_panel.webp').convert('RGB').crop((262,146,918,802)))
for a in ('sr_dl','sr_dr'): one(a,op(H+a+'.webp'),90)
one('rays',op(H+'rays.webp').resize((512,512),Image.LANCZOS),80)
def pack(o,F):
    idx={}; blob=b''
    for k,v in F.items(): idx[k]=[len(blob),len(v)]; blob+=v
    h=json.dumps(idx,separators=(',',':')).encode(); open(o,'wb').write(struct.pack('<I',len(h))+h+blob); print(o,len(F),round(len(blob)/1e6,2),'MB')
# hero.pak = pictures (can arrive late), hero_data.pak = tables (comes with the game)
pack(O,F); pack(O.replace('.pak','_data.pak'),{'hero.json':json.dumps(d,ensure_ascii=False,separators=(',',':')).encode()})
