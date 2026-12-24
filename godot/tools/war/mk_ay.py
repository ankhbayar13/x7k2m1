# mk_ay.py [game folder] [out folder]: pictures and fonts of the campaign screens (hf/ay, hf/lb), as they are in the current game.
# Big pictures stay files of their own; small ones go on pages with a soft shadow mask beside them (css drop-shadow), at.json tells where.
import sys,json,re,base64,io,os
from PIL import Image,ImageFilter
G=sys.argv[1] if len(sys.argv)>1 else '/home/claude/x7k2m1'; O=sys.argv[2] if len(sys.argv)>2 else '/tmp/god/ayd'; A=G+'/hf/ay/'; os.makedirs(O+'/ay',exist_ok=True); os.makedirs(O+'/font',exist_ok=True)
J={k:{a:Image.open(io.BytesIO(base64.b64decode(b.split(',',1)[1]))).convert('RGBA') for a,b in json.load(open(A+k+'.json')).items() if b.startswith('data:')} for k in ('ui','a')}
op=lambda n:Image.open(A+n+'.webp').convert('RGBA')
def save(a,n,q=82): a.save(f'{O}/ay/{n}.webp',quality=q,method=6)
def fitw(a,w): return a if a.width<=w else a.resize((round(w),round(a.height*w/a.width)),Image.LANCZOS)
AT={}
def page(name,L,W=2048):
    "L: [(key, picture, blur or 0)]; the mask of a shadow is kept at a third of the size"
    I=[]
    for k,a,b in L:
        I.append((k,a))
        if b:
            p=int(b*3); m=Image.new('L',(a.width+2*p,a.height+2*p)); m.paste(a.getchannel('A'),(p,p)); m=m.filter(ImageFilter.GaussianBlur(b)); m=m.resize((max(4,m.width//3),max(4,m.height//3)),Image.LANCZOS); t=Image.new('RGBA',m.size,(255,255,255,0)); t.putalpha(m); I.append((k+'~',t)); AT[k+'^']=p
    I.sort(key=lambda q:-q[1].height); x=y=h=0; P=[]
    for k,a in I:
        if x+a.width+4>W: x=0; y+=h+4; h=0
        P.append((k,a,x+2,y+2)); x+=a.width+4; h=max(h,a.height)
    H=(y+h+7)//4*4; S=Image.new('RGBA',(W,H))
    for k,a,x,y in P: S.paste(a,(x,y)); AT[k]=[name,x,y,a.width,a.height]
    save(S,name,84); print(name,S.size)
# --- every chapter: background, chief, banner
for i in range(1,31):
    b=Image.open(f'{A}b{i}.webp').convert('RGB'); b.save(f'{O}/ay/b{i}.webp',quality=70,method=6)
    b.resize((210,118),Image.LANCZOS).filter(ImageFilter.GaussianBlur(.6)).save(f'{O}/ay/s{i}.webp',quality=70,method=6)
    for k in 'ef': os.system(f'cp {A}{k}{i}.webp {O}/ay/{k}{i}.webp')
# --- chapter screen
u=J['ui']; page('ch',[('title',u['title'],0),('green',u['green'],0),('small',u['small'],0),('btn',u['btn'],0),('rib',u['rib'],0),('pole',u['pole'],0),('moon',u['moon'],0),('info',fitw(op('info'),620),0),('arw',fitw(op('arw'),130),4),('n0',fitw(op('n0'),76),0),('n1',fitw(op('n1'),76),0),('n2',fitw(op('n2'),76),0),('n3',fitw(op('n3'),76),0),('b_ba',fitw(op('b_ba'),160),0),('b_mu',fitw(op('b_mu'),160),0),('b_ra',fitw(op('b_ra'),160),0)],1400)
# --- board
a=J['a']; k=245/306; L=[(n,a[n].resize((round(a[n].width*k),245),Image.LANCZOS),6) for n in ('me','P','R1','R2','B1','B2','Q','K')]
F=op('flag'); F2=op('flag2'); w=F.width/16
for q,S in (('g',F),('h',F2)): L+=[(f'{q}{i}',S.crop((round(i*S.width/16),0,round((i+1)*S.width/16),S.height)).resize((160,round(S.height*160/(S.width/16))),Image.LANCZOS),0) for i in range(16)]
page('st',L,2040)
L=[('coin',a['coin'],0),('meat',a['meat'],0)]+[(n,fitw(op(n),w),b) for n,w,b in (('ch_s0',300,8),('ch_s1',300,8),('ch_s02',300,8),('ch_s12',300,8),('ch_b0',400,8),('ch_b1',400,8),('ch_b02',400,8),('ch_b12',400,8),('nm',300,4),('nm2',300,4),('s0',116,0),('s1',116,0),('s02',116,0),('s12',116,0),('t0',210,0),('t02',210,0),('t1',210,0),('t12',210,0),('tk',250,0),('tk2',250,0),('u_bar',620,0),('u_bk',160,0),('u_en',160,0),('u_g',440,0),('u_r',440,0),('ro',150,0),('ro2',150,0),('sw',620,12),('sw2',620,12))]
page('ui',L,2040)
for n,w in (('board',1672),('board2',1672),('scroll',1330),('card',620),('card2',620),('ray',600),('ray2',600)): save(fitw(op(n),w),n,80)
# frame of the message box
fr=Image.open(G+'/hf/hb/frm.webp').convert('RGBA'); save(fr,'frm',85); AT['frm']=['frm',0,0,fr.width,fr.height]
# --- fight frames (hf/lb)
B=lambda n:Image.open(f'{G}/hf/lb/{n}.webp').convert('RGBA')
N=['cl','cr','go','ma','me','ob','ora','orc','ore','s0','s1','t0','t1']; print({n:B(n).size for n in N+['rb','rr']})
page('lb',[('l_'+n,fitw(B(n),{'s0':210,'s1':210,'t0':240,'t1':240,'go':420}.get(n,600)),0) for n in N],1200)
json.dump(AT,open(O+'/ay/at.json','w'),separators=(',',':'))
# --- letters: the parts of the font joined into one file for each weight, old style digits replaced by even ones
from fontTools.ttLib import TTFont; from fontTools.merge import Merger; from fontTools import subset
css=open(A+'font.css').read(); W={}
for w,b in re.findall(r'font-weight:(\d+);src:url\(data:font/woff2;base64,([^)]+)\)',css): W.setdefault(w,[]).append(base64.b64decode(b))
for w,L in W.items():
    fs=[]
    for i,b in enumerate(L):
        f=TTFont(io.BytesIO(b)); f.flavor=None
        if 'GSUB' in f and 'cmap' in f:
            g=f['GSUB'].table; ln={}
            for r in g.FeatureList.FeatureRecord:
                if r.FeatureTag=='lnum':
                    for li in r.Feature.LookupListIndex:
                        for s in g.LookupList.Lookup[li].SubTable:
                            s=getattr(s,'ExtSubTable',s)
                            if hasattr(s,'mapping'): ln.update(s.mapping)
            for t in f['cmap'].tables:
                for c,n in list(t.cmap.items()):
                    if 48<=c<=57 and n in ln: t.cmap[c]=ln[n]
        for t in ('GSUB','GPOS','GDEF','STAT','fvar','HVAR','gvar','avar'): 
            if t in f: del f[t]
        p=f'/tmp/_f{w}_{i}.ttf'; f.save(p); fs.append(p); print(w,i,len(f.getBestCmap()),f['head'].unitsPerEm,f['hhea'].ascent,f['hhea'].descent)
    m=Merger().merge(fs); m.save(f'{O}/font/Al{w}.ttf'); print('font',w,len(m.getBestCmap()),os.path.getsize(f'{O}/font/Al{w}.ttf'))
