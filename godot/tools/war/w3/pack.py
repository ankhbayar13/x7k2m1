# pack.py : models, shadows, flags, trees and tables of the world map -> /tmp/god/wdata/map (run bake/export/trees.mjs first; mesh.gd turns models.bin into Godot surfaces)
import json,random,math,struct,numpy as np
from PIL import Image,ImageDraw,ImageFilter
A='/tmp/w3/'; O='/tmp/god/wdata/map/'; J=json.load(open(A+'models.json')); D=json.load(open('/tmp/hx/w1.json')); M=J['models']; C=J['cell']; n=len(M)-1
cols=10; rows=-(-n//cols); S=np.frombuffer(open(A+'shadow.raw','rb').read(),np.uint8).reshape(n,C,C); at=np.zeros((rows*C,cols*C),np.uint8)
for i in range(n):
    q=S[i].copy(); q[:2]=q[-2:]=0; q[:,:2]=q[:,-2:]=0; at[i//cols*C:(i//cols+1)*C, i%cols*C:(i%cols+1)*C]=q
Image.fromarray(at).filter(ImageFilter.GaussianBlur(.9)).convert('RGB').save(O+'shadow.webp',quality=70,method=6)
# flags
EM=dict(euro='cross',nordic='cross',rus='cross',byz='cross',islam='crescent',alamut='crescent',sahel='crescent',india='wheel',tibet='wheel',seasia='wheel',china='sun',japan='sun',oasis='sun',khitan='sun',forest='tree',camp='skull')
key={}; byid={p[7]:(p[4],EM.get(p[6],'flame')) for p in J['place']}
for v in byid.values(): key.setdefault(v,len(key))
def cell(cc,em):
    k=4; W,H=128*k//2,80*k//2; s=k/2; im=Image.new('RGB',(W,H),cc); g=ImageDraw.Draw(im); R=lambda *a,**q:g.rectangle([v*s for v in a],**q); E=lambda x,y,r,**q:g.ellipse([(x-r)*s,(y-r)*s,(x+r)*s,(y+r)*s],**q)
    dk=tuple(int(int(cc[i:i+2],16)*.8) for i in (1,3,5)); R(0,70,128,80,fill=dk); R(3,3,125,77,outline='#e9c46a',width=int(4*s)); cx,cy=58,40; L=cc.lower() in('#ecf0f1','#f1c40f'); f='#8b1e1e' if L else '#fff6dc'
    if em=='cross': R(cx-5,10,cx+5,70,fill=f); R(14,cy-5,108,cy+5,fill=f)
    elif em=='crescent': E(cx,cy,22,fill=f); E(cx+9,cy-4,19,fill=cc)
    elif em=='wheel':
        E(cx,cy,20,outline=f,width=int(5*s)); [g.line([cx*s,cy*s,(cx+math.cos(a*math.pi/4)*20)*s,(cy+math.sin(a*math.pi/4)*20)*s],fill=f,width=int(4*s)) for a in range(8)]
    elif em=='sun': E(cx,cy,18,fill=f); E(cx,cy,26,outline=f,width=int(3*s))
    elif em=='skull': E(cx,cy-6,17,fill='#efe6d0'); R(cx-10,cy+4,cx+10,cy+16,fill='#efe6d0'); E(cx-7,cy-6,5,fill=cc); E(cx+7,cy-6,5,fill=cc)
    elif em=='tree': g.polygon([cx*s,10*s,(cx+18)*s,62*s,(cx-18)*s,62*s],fill=f)
    else:
        E(cx,cy+10,11,fill=f); E(cx,cy-6,9,fill=f)
        for q in(-1,0,1): g.polygon([(cx+q*8-5)*s,(cy-14)*s,(cx+q*8)*s,(cy-32+abs(q)*4)*s,(cx+q*8+5)*s,(cy-14)*s],fill=f)
    return im.resize((64,40),Image.LANCZOS)
fr=-(-len(key)//8); fa=Image.new('RGB',(512,40*fr)); [fa.paste(cell(*k),(i%8*64,i//8*40)) for k,i in key.items()]; fa.save(O+'flags.webp',quality=90)
ids=[p[7] for p in J['place']]; pos={p[7]:p for p in J['place']}; fl=[[*f[:4],key[byid[f[4]]],round(f[0]-pos[f[4]][2],1),round(f[2]-pos[f[4]][3],1)] for f in J['flags']]
# trees
T=json.load(open(A+'trees.json')); ix={}; b=bytearray(); random.seed(3)
for k,L in T.items():
    g=[[],[],[],[]]; [g[t[2]&3].append(t) for t in L]; ix[k]=[len(b)]+[len(q) for q in g]
    for q in g: random.shuffle(q); b+=b''.join(bytes((min(t[0],255),min(t[1],255),t[2]>>2<<2)) for t in q)
open(O+'trees.bin','wb').write(b)
# who is on the map: id, kind, x, y, name, troops, level, power; countries also have flag cell, portrait, territory number
P={p[0]:p for p in J['place']}; ents=[]; NR=['wood','meat','gold','grain']; R4={a.split(':')[0]:NR.index(a.split(':')[1]) for a in json.load(open('/tmp/hx/nodes.json'))}
for e in D['all']:
    p=P.get(e[0]); ents.append(dict(id=e[0],t=e[1],x=round(e[2]),y=round(e[3]),n=e[4] or '',p=e[10] or e[5] or 0,lv=e[6] or 0,ty=e[7] or 'heavy',r=R4.get(e[0],-1),m=p[1] if p else -1,c=p[4] if p else '',kg=p[5] if p else '',k=p[7] if p else -1))
I=Image.open(A+'data/ids.png').convert('L'); used=set()
for e in ents:
    if e['t']!='kingdom': continue
    x=int((e['x']+9600)/15000*1024); y=int((e['y']+2000)/8800*601); q=sorted((dx*dx+dy*dy,I.getpixel((min(1023,max(0,x+dx)),min(600,max(0,y+dy))))) for dx in range(-9,10) for dy in range(-9,10)); e['k']=next((v-1 for _,v in q if v and v-1 not in used),-1); used.add(e['k'])
clans=[dict(i=i,n=q['n'],c=q['c'],x=P['clan%d'%i][2],y=P['clan%d'%i][3]) for i,q in enumerate(D['cl'])]
json.dump(dict(models=[{k:m[k] for k in('n','top','r','hs')} for m in M],cols=cols,rows=rows,ents=ents,clans=clans,clan_m=next(i for i,m in enumerate(M) if m['n']=='clan'),flags=fl,frows=fr,trees=ix),open(O+'map.json','w'),ensure_ascii=False,separators=(',',':'))
import os; print({f:os.path.getsize(O+f) for f in os.listdir(O)}); print(sum(e['t']=='kingdom' and e['k']<0 for e in ents),'countries without land')
