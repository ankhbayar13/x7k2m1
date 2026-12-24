# Pictures of the hero wars: fighters (one sheet each), skill effects, fields, chapters -> /tmp/god/cdata
import struct,json,re,os,io,sys
from PIL import Image
R='/home/claude/x7k2m1/'; O='/tmp/god/cdata/'; os.makedirs(O,exist_ok=True); J={'f':{},'fx':{}}
def rd(n):
    b=open(R+n,'rb').read(); k=struct.unpack('<I',b[:4])[0]; return json.loads(b[4:4+k]),b[4+k:]
def sv(im,n,q=72): im.save(O+n,'WEBP',quality=q,method=6,alpha_quality=80); return os.path.getsize(O+n)
def sheet(name,fr,seq,s,q=70):
    # fr: {key:(image, foot x, foot y)}; seq: {act:[keys]}; frames share a row, height scaled by s
    keys=[]; [keys.append(k) for a in seq.values() for k in a if k not in keys]
    P=[]; x=0; H=0; rows=[]; W=2000
    y=0; h=0
    for k in keys:
        im,fx,fy=fr[k]; im=im.convert('RGBA'); bb=im.getchannel('A').point(lambda v:255 if v>8 else 0).getbbox() or (0,0,1,1); im=im.crop(bb); fx-=bb[0]; fy-=bb[1]
        im=im.resize((max(1,round(im.width*s)),max(1,round(im.height*s))),Image.LANCZOS)
        if x+im.width+2>1100: x=0; y+=h+2; h=0
        P.append((im,x,y,round(fx*s,1),round(fy*s,1))); x+=im.width+2; h=max(h,im.height); 
    S=Image.new('RGBA',(max(p[1]+p[0].width for p in P),max(p[2]+p[0].height for p in P)))
    for im,x,y,_,_ in P: S.paste(im,(x,y))
    sz=sv(S,'f_'+name+'.webp',q); J['f'][name]={'r':[[p[1],p[2],p[0].width,p[0].height,p[3],p[4]] for p in P],'a':{a:[keys.index(k) for k in v] for a,v in seq.items()},'h':0}
    return sz
tot=0
idx=open(R+'index.html',encoding='utf8').read(); m=re.search(r'Object\.assign\(BHN,(\{.*?\})\);',idx); BHN=json.loads(m.group(1)); print(len(BHN))
hd,blob=rd('hero.bin'); by={}
for nm,off,ln,w,h in hd: by.setdefault(nm.split('_')[1],{})[nm.split('_')[2]]=(off,ln)
HS=.8
def hero(id,get,names,ih):
    seq={'idle':['idle0'],'walk':[n for n in ['walk0','walk1','walk2','walk3'] if n in names],'atk':['atk0','atk1','atk2'],'hit':['hit0'],'die':['die0','die1'],'win':['win0']}
    fr={}; key={}
    for a in seq:
        for n in seq[a]:
            k,im=get(n)
            if k not in fr: fr[k]=(im,im.width/2,im.height)
            key[n]=k
    seq={a:[key[n] for n in v] for a,v in seq.items()}
    sz=sheet(id,fr,seq,HS); J['f'][id]['h']=ih*HS; return sz
for id,d in by.items():
    def get(n,d=d): off,ln=d[n]; return off,Image.open(io.BytesIO(blob[off:off+ln]))
    tot+=hero(id,get,d,BHN[id]['ih'])
for id,p in (('shigi','shg'),('sorkhan','srk'),('yesukhei','ysk')):
    fs=[f[3:-5] for f in os.listdir(R+'hf/'+p) if f.startswith('bh_')]; mp={}
    def get(n,p=p): return n,Image.open(R+f'hf/{p}/bh_{n}.webp')
    im=get('idle0')[1]; tot+=hero(id,get,fs,(BHN.get(id) or {}).get('ih',im.height*190/205))
print('heroes',len(J['f']),tot//1024); t0=tot
en=open(R+'hf/lb/en.js',encoding='utf8').read(); M=json.loads(re.search(r'const M=(\{.*?\});',en).group(1))
for k,m in M.items():
    im=Image.open(R+f'hf/lb/en_{k}.webp').convert('RGBA'); b=len(m['f'])==6; fr={i:(im.crop((q[3],m['h']-q[1],q[3]+q[0],m['h'])),q[2],q[1]) for i,q in enumerate(m['f'])}; st=4 if b else 5
    s=.62 if k[0]!='b' or not k[1:].isdigit() else .66
    tot+=sheet('e_'+k,fr,{'idle':[st],'walk':[0,1],'atk':[2,3,4] if b else [2,3,4,5],'hit':[st],'die':[5] if b else [6,7],'win':[st]},s,66); J['f']['e_'+k]['h']=m['s']*s/(1.16 if s==.66 else 1.05)
print('enemies',(tot-t0)//1024); t0=tot
# effects: 6 frames in a row
fxd=json.loads(re.sub(r"(\w+):",r'"\1":',re.search(r'const FXD=(\{.*?\});',idx).group(1)).replace("'",'"'))
for f,w,q in (('fx.bin',132,55),('hfx.bin',104,45)):
    hd,blob=rd(f)
    for k,a in hd.items():
        im=Image.open(io.BytesIO(blob[a[0]:a[0]+a[1]])).convert('RGBA'); s=w/a[2]; im=im.resize((w*6,round(a[3]*s)),Image.LANCZOS); tot+=sv(im,'x_'+k.replace('hfx_','')+'.webp',q); J['fx'][k.replace('hfx_','')]=[w,im.height]
print('fx',(tot-t0)//1024); t0=tot
J['fxd']=fxd
for f in os.listdir(R+'rts'):
    if f.startswith('hb_') and '_wi' not in f or f in('hb_cliff_wi.webp','hb_rus_wi.webp','hb_village_wi.webp'): im=Image.open(R+'rts/'+f).convert('RGB').resize((1200,675),Image.LANCZOS); tot+=sv(im,f,58)
print('fields',(tot-t0)//1024); t0=tot
for i in range(1,31):
    im=Image.open(R+f'hf/ay/e{i}.webp').convert('RGBA'); im=im.resize((round(im.width*.62),round(im.height*.62)),Image.LANCZOS); tot+=sv(im,f'e{i}.webp',62)
    im=Image.open(R+f'hf/ay/f{i}.webp').convert('RGBA'); q=Image.new('RGBA',im.size,(30,15,8,255)); q.alpha_composite(im); im=q.convert('RGB').resize((280,395),Image.LANCZOS); tot+=sv(im,f'c{i}.webp',58)
print('chapters',(tot-t0)//1024); t0=tot
for n,s in (('hf/lb/rb',.4),('hf/lb/rr',.4)):
    im=Image.open(R+n+'.webp').convert('RGBA'); im=im.resize((round(im.width*s),round(im.height*s)),Image.LANCZOS); tot+=sv(im,os.path.basename(n)+'.webp',70)
json.dump(J,open(O+'fr.json','w'),separators=(',',':')); print('total KB',tot//1024)
