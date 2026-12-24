# mk_sea.py [game folder] [out folder]: pictures of the sea war. s.webp = 5 own ships (b), 5 enemy ships (r), 6 orders (i); map, 3 docks.
import sys,json
from PIL import Image
S,O=(sys.argv[1:]+['/home/claude/x7k2m1','/tmp/god/cpk/sea'][len(sys.argv)-1:])[:2]
P=[]
def clean(a):  # drops loose bits of the neighbour picture: only the biggest connected piece stays
    A=a.getchannel('A').point(lambda v:255 if v>24 else 0); w,h=A.size; px=A.load(); seen=bytearray(w*h); best=[]
    for i in range(w*h):
        if seen[i] or not px[i%w,i//w]: continue
        st=[i]; seen[i]=1; L=[]
        while st:
            j=st.pop(); L.append(j); x,y=j%w,j//w
            for X,Y in ((x+1,y),(x-1,y),(x,y+1),(x,y-1)):
                if 0<=X<w and 0<=Y<h and not seen[Y*w+X] and px[X,Y]: seen[Y*w+X]=1; st.append(Y*w+X)
        if len(L)>len(best): best=L
    M=Image.new('L',(w,h)); m=M.load()
    for j in best: m[j%w,j//w]=255
    from PIL import ImageFilter,ImageChops
    M=M.filter(ImageFilter.MaxFilter(3)); a.putalpha(ImageChops.multiply(a.getchannel('A'),M)); return a
for n in ['b0','b1','b2','b3','b4','r0','r1','r2','r3','r4','i0','i1','i2','i3','i4','i5']:
    a=Image.open(f'{S}/hf/nv/{n}.webp').convert('RGBA')
    if n[0]!='i': a=clean(a)
    if n[0]=='i': a=a.resize((116,int(a.height*116/a.width)),Image.LANCZOS)
    P.append((n,a))
A=Image.new('RGBA',(1024,1024)); at={}; x=y=h=0
for n,a in sorted(P,key=lambda q:-q[1].height):
    if x+a.width+4>1024: x=0; y+=h+4; h=0
    A.paste(a,(x+2,y+2)); at['n'+n]=['sea/s',x+2,y+2,a.width,a.height]; x+=a.width+4; h=max(h,a.height)
H=(y+h+7)//4*4; A.crop((0,0,1024,H)).save(O+'/s.webp',quality=84,method=6)
Image.open(S+'/hf/nv/map.webp').convert('RGB').save(O+'/map.webp',quality=80,method=6)
for i in (1,2,3):
    a=Image.open(f'{S}/hf/yd/y{i}.webp').convert('RGBA'); a.save(f'{O}/y{i}.webp',quality=84,method=6); at[f'ny{i}']=[f'sea/y{i}',0,0,a.width,a.height]
print(H,json.dumps(at))
