# winart.py wsrc win.json data repo : window pictures. Small common ones go on one page that is always loaded (win/core);
# the rest goes to win/<group>.webp or, for big single pictures, win/s/<name>.webp, loaded when a window shows them.
import sys,json,glob,os,shutil
from PIL import Image,ImageDraw,ImageChops
S,J,D,R=sys.argv[1:5]; d=json.load(open(J)); shutil.rmtree(D+'/win',ignore_errors=True); os.makedirs(D+'/win/s')
now={b['p'][max(1,b['lv'])] for b in d['bld'].values()}|{'b_nb_buuz1'}
P={}; core=set(); G={}
def fit(im,w,h): q=min(1,w/im.width,h/im.height); return im.convert('RGBa').resize((max(1,round(im.width*q)),max(1,round(im.height*q))),Image.LANCZOS).convert('RGBA') if q<1 else im
def round_(im,q=.98): # cut to a circle, four times finer and scaled down
    w,h=im.size; m=Image.new('L',(w*4,h*4)); a,b=w*4*(1-q)/2,h*4*(1-q)/2; ImageDraw.Draw(m).ellipse((a,b,w*4-a,h*4-b),fill=255); m=m.resize((w,h),Image.LANCZOS); im=im.copy(); im.putalpha(ImageChops.multiply(im.getchannel('A'),m)); return im.crop((round(w*(1-q)/2),round(h*(1-q)/2),round(w-w*(1-q)/2),round(h-h*(1-q)/2)))
def put(g,n,im): P[n]=im; G.setdefault(g,[]).append(n)
single={}
tab={}
for t in d['cards']:
    for q in d['cards'][t]: tab[q['im']]=t
for f in sorted(glob.glob(S+'/*.img')):
    n=os.path.basename(f)[:-4]; im=Image.open(f).convert('RGBA'); bb=im.getbbox()
    if n[:2] in('b_','cp') or n.startswith('wd_'): im=im.crop(bb) if bb else im
    if n.startswith('b_'):
        single[n]=fit(im,460,340)
        if n in now: put('list_'+tab.get(n,'life'),'s_'+n,fit(im,300,220))
    elif n.startswith('cp'): put('list_'+tab.get(n,'life'),n,fit(im,280,210))
    elif n.startswith('wd_'): pass
    elif n.startswith('f_'): w=im.width; im=fit(im.crop((0,0,w,w)),104,104); put('core','o_'+n,round_(im)); n=='f_n8' and put('core',n,im)
    elif n.startswith('r_'): im=fit(im,150,150); put('core' if n=='r_c6' else 'res_'+{'w':'m','m':'m'}.get(n[2],n[2]) if n!='r_cat' else 'res_m','o_'+n,round_(im)); n=='r_c6' and put('core',n,im)
    elif n.startswith('i_'): put('core',n,fit(im,150,130))
    elif n.startswith('g_'): put('gear',n,im)
    elif n.startswith('rb_'): n in('rb_ger','rb_info') and put('core',n,im)
    else: put('core',n,im)
for a,b in (('hk','khk/k'),('ls','wd/ls'),('hs','wd/hs')):
    for i in range(5):
        im=Image.open(f'{R}/hf/{b}{i+1}.webp').convert('RGBA'); put('res_w','wd_%s%d'%(a,i),fit(im.crop(im.getbbox()),252,228))
h=R+'/hf/hb/'
for n,q in (('back',1),('btn',.8),('btx',.8),('ttl',.8),('lvb',.66),('pan',.6),('frm',.6)):
    im=Image.open(h+n+'.webp').convert('RGBA')
    if n in('pan','frm'): # only the corners and a short middle are needed
        w,H=im.size; m=Image.new('RGBA',(w,400)); m.paste(im.crop((0,0,w,200)),(0,0)); m.paste(im.crop((0,H-200,w,H)),(0,200)); im=m if n=='frm' else im
    put('core','h_'+n,im.resize((round(im.width*q),round(im.height*q)),Image.LANCZOS))
put('core','i_stone',fit(Image.open(R+'/hf/sq/st_ic.webp').convert('RGBA'),150,130))
for x in glob.glob(R+'/hf/tr/h_*.webp'): n='t'+os.path.basename(x)[:-5]; put('army_'+n[3],'o_'+n,round_(fit(Image.open(x).convert('RGBA'),150,150)))
for x in glob.glob(R+'/hf/tr/i_*.webp'): put('core','t'+os.path.basename(x)[:-5],fit(Image.open(x).convert('RGBA'),150,150))
for x in ('hammer','ok','no','clock','home','queue'):
    f=f'{S}/../wemj/{x}.png'
    if os.path.exists(f): put('core','e_'+x,Image.open(f).convert('RGBA'))
EX=os.path.join(os.path.dirname(os.path.abspath(__file__)),'winart_more.py')
if os.path.exists(EX): exec(open(EX).read())
# white shapes, coloured when drawn: full disc and rings of a few thicknesses, 72 px, and a flat spot
SH=[]
for t in (0,.11,.16,.23,.32):
    z=72*8; m=Image.new('L',(z,z)); g=ImageDraw.Draw(m); g.ellipse((0,0,z-1,z-1),fill=255)
    if t: q=t*z/2; g.ellipse((q,q,z-1-q,z-1-q),fill=0)
    im=Image.new('RGBA',(72,72),(255,255,255,0)); im.putalpha(m.resize((72,72),Image.LANCZOS)); SH.append(im)
SH.append(Image.new('RGBA',(16,16),(255,255,255,255)))
pl={}; tot={}
def save(im,p,q): im.save(p,quality=q,method=4,**({"alpha_quality":82} if "/s/" in p else {})); tot[os.path.basename(p)]=(im.size,os.path.getsize(p)//1000)
def layout(IM,W,y0): # rows, tallest first; each picture goes to the first row with room
    R=[]; C=[]; y=y0
    for n,im in IM:
        r=next((r for r in R if r[0]+im.width+6<=W and im.height<=r[2]),None)
        if r is None: r=[6,y,im.height]; R.append(r); y+=im.height+12
        C.append((n,im,r[0],r[1])); r[0]+=im.width+12
    return C,y
for g,N in list(G.items()):
    IM=sorted(((n,P[n]) for n in N),key=lambda t:-t[1].height); parts=[[]]; s=0
    for n,im in IM: # files of at most 0.7 million points, so that opening one never holds up a picture frame for long
        k=(im.width+12)*(im.height+12)/1e6
        if g!='core' and s+k>.7: parts.append([]); s=0
        parts[-1].append((n,im)); s+=k
    for i,IM in enumerate(parts):
        W=1024; C,y=layout(IM,W,96 if g=='core' else 6); pg=Image.new('RGBA',(W,(y+31)//32*32)); name=g+(str(i+1) if i else '')
        if g=='core': [pg.paste(s,(8+j*88,8)) for j,s in enumerate(SH)]
        for n,im,x,yy in C: pg.paste(im,(x,yy)); pl[n]=['win/'+name,x,yy,im.width,im.height]
        save(pg,f'{D}/win/{name}.webp',92 if g=='core' else 86)
for n,im in single.items(): save(im,f'{D}/win/s/{n}.webp',81); pl[n]=['win/s/'+n,0,0,im.width,im.height]
BG={'build':.30,'life':.30,'fac':.35,'army':.12,'trade':.35,'field':.35,'mal':.35,'khan':.35,'steppe':.42,'summer':.42,'agh':.40,'bag':.35,'quest':.35,'treasure':.35}
for n,c in BG.items():
    im=Image.open(f'{R}/rts/bg_{n}.webp').convert('RGB'); w,H=im.size; hh=round(w*0.56); t=round((H-hh)*c); save(im.crop((0,t,w,t+hh)).resize((1024,574),Image.LANCZOS),f'{D}/win/bg_{n}.webp',82)
for t in 'facs':
    for i in range(1,8):
        p=f'{R}/hf/tr/{"tr_" if t=="s" else "n_"}{t}{i}.webp'
        if os.path.exists(p): im=Image.open(p).convert('RGBA'); im=fit(im.crop(im.getbbox()),760,760); n=f'tr_{t}{i}'; save(im,f'{D}/win/s/{n}.webp',81); pl[n]=['win/s/'+n,0,0,im.width,im.height]
d['at']=pl; d['now']=sorted(now); json.dump(d,open(D+'/win.json','w'),ensure_ascii=False,separators=(',',':'))
print({k[:-5]:v for k,v in tot.items() if '_' in k and k[:3] not in('bg_','tr_') and k[:2]!='b_'})
print(len(pl),'pictures, kB',sum(v[1] for v in tot.values()),'core',tot['core.webp'])
