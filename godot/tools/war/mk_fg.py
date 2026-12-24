# mk_fg.py: the fight's own pictures of the current game (hf/bu_*, hf/sq, hf/br, hf/gh, arrows, cutin.bin) for the campaign, added to ayd/ay
import re,io,base64,json,os,struct
from PIL import Image
G='/home/claude/x7k2m1'; O='/tmp/god/ayd/ay'; AT=json.load(open(O+'/at.json')); op=lambda n:Image.open(f'{G}/{n}.webp').convert('RGBA')
def fitw(a,w): return a if a.width<=w else a.resize((round(w),round(a.height*w/a.width)),Image.LANCZOS)
def page(name,L,W):
    L=sorted(L,key=lambda q:-q[1].height); x=y=h=0; P=[]
    for k,a in L:
        if x+a.width+4>W: x=0; y+=h+4; h=0
        P.append((k,a,x+2,y+2)); x+=a.width+4; h=max(h,a.height)
    H=(y+h+7)//4*4; S=Image.new('RGBA',(W,H))
    for k,a,x,y in P: S.paste(a,(x,y)); AT[k]=[name,x,y,a.width,a.height]
    S.save(f'{O}/{name}.webp',quality=86,method=6); print(name,S.size,os.path.getsize(f'{O}/{name}.webp'))
s=open(G+'/index.html',encoding='utf8').read(); ar={}
i=s.index('mk(\'g\',\'data:image/webp;base64,'); j=s.index('mk(\'r\',\'data:image/webp;base64,',i)
for k,p in (('g',i),('r',j)): b=s[p+len("mk('g','data:image/webp;base64,"):]; ar[k]=Image.open(io.BytesIO(base64.b64decode(b[:b.index("'")]))).convert('RGBA'); print(ar[k].size)
L=[('u_'+n,op('hf/bu_'+n)) for n in ('top','pan','btn','gear','big','s1','s2','s3','s4','s5')]
L+=[('u_ag',ar['g']),('u_ar',ar['r'])]+[('u_'+n,fitw(op('hf/sq/'+n),264)) for n in ('hb_f','hb_g','hb_r')]+[('u_el_'+n,fitw(op('hf/sq/el_'+n),76)) for n in ('fire','water','wind')]
page('bu',L,952)
page('wn',[('w_rbw',fitw(op('hf/br/rb_w'),640)),('w_rbl',fitw(op('hf/br/rb_l'),640)),('w_ttl',fitw(op('hf/gh/ttl'),480)),('w_tab',op('hf/gh/tab')),('w_tab1',op('hf/gh/tab_on')),('w_rect',op('rts/ui_rect'))],1010)
for a,b in (('bgh_w','win'),('bgh_l','lose')): Image.open(f'{G}/hf/br/{a}.webp').convert('RGB').save(f'{O}/{b}.webp',quality=72,method=6)
Image.open(G+'/rts/ui_felt.webp').convert('RGB').save(O+'/felt.webp',quality=76,method=6)
json.dump(AT,open(O+'/at.json','w'),separators=(',',':'))
d=open(G+'/cutin.bin','rb').read(); n=struct.unpack('<I',d[:4])[0]; hd=json.loads(d[4:4+n]); t=0
for k,(a,l) in hd.items():
    q=d[4+n+a:4+n+a+l]; im=Image.open(io.BytesIO(q)); t+=l; open(f'/tmp/god/project/ay/c_{k}.webp','wb').write(q)
print(len(hd),im.size,t,list(hd)[:30]); os.system(f'ls -la {O}/win.webp {O}/lose.webp {O}/felt.webp')
# round faces: heroes (hv2/th), chiefs (head of hf/ay/e*, 330 % of the circle high), and the four classes
from PIL import ImageDraw
AT=json.load(open(O+'/at.json')); L=[]
def disc(a,n):
    a=a.resize((n,n),Image.LANCZOS); m=Image.new('L',(n*4,n*4)); ImageDraw.Draw(m).ellipse((2,2,n*4-3,n*4-3),fill=255); m=m.resize((n,n),Image.LANCZOS); b=Image.new('RGBA',(n,n),(26,15,6,255)); b.alpha_composite(a); b.putalpha(m); return b
for f in sorted(os.listdir(G+'/hv2/th')): L.append(('o_'+f[:-5],disc(op('hv2/th/'+f[:-5]),116)))
for i in range(1,31):
    a=op(f'hf/ay/e{i}'); z=a.height/3.3; y=.03*(a.height-z); L.append((f'o_e{i}',disc(a.crop((round(a.width/2-z/2),round(y),round(a.width/2+z/2),round(y+z))),76)))
for k in ('heavy','cav','archer','support'): L.append(('o_c_'+k,fitw(op('rts/cls_'+k),72)))
page('hd',L,964); json.dump(AT,open(O+'/at.json','w'),separators=(',',':'))
# the closing page of chapter 30 and its frame
a=Image.open(G+'/hf/splash_mb2.webp').convert('RGB'); a.crop((0,330,934,1130)).save('/tmp/god/project/ay/end.webp',quality=80,method=6); Image.open(G+'/hf/pfc_ya.webp').convert('RGBA').save('/tmp/god/project/ay/ya.webp',quality=86,method=6)
