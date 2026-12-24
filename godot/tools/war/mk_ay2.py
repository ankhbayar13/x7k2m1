# mk_ay2.py [out folder]: light effects of the board that css draws by itself (ring and glow under a piece, beam, shades), as pictures
import sys,json
import numpy as np
from PIL import Image
O=(sys.argv[1] if len(sys.argv)>1 else '/tmp/god/ayd')+'/ay/'
def hx(s): return np.array([int(s[i:i+2],16) for i in (0,2,4)],float)
def grad(t,S):  # S: [(pos,rgb,alpha)]; colours are mixed premultiplied like css
    r=np.zeros(t.shape+(4,)); P=[s[0] for s in S]
    for c in range(3): r[...,c]=np.interp(t,P,[s[1][c]*s[2] for s in S])
    r[...,3]=np.interp(t,P,[s[2] for s in S]); return r
def over(a,b): return b+a*(1-b[...,3:4])
def img(p):
    a=np.clip(p[...,3:4],1e-4,1); return Image.fromarray(np.uint8(np.clip(np.concatenate([p[...,:3]/a,p[...,3:4]*255],-1),0,255)),'RGBA')
P=[]; Z=np.zeros(3)
for k,C,E in (('r',hx('ff2a1a'),hx('ffc2a8')),('b',hx('3f9bff'),hx('c9e8ff'))):
    n=218; y,x=np.mgrid[0:n,0:n]+.5-n/2; r=np.hypot(x,y)
    P.append(('gl'+k,img(grad(r/109,[(0,E,1),(.38,C,.85),(.66,C,.4),(1,Z,0)]))))
    a=(np.degrees(np.arctan2(x,-y))%360)/360; R=grad(a,[(0,E,1),(.14,Z,0),(.3,C,1),(.46,Z,0),(.62,E,1),(.78,Z,0),(.9,C,1),(1,E,1)]); q=np.interp(r/81,[.82,.85,.95,.98],[0,1,1,0]); P.append(('rg'+k,img(R*q[...,None])))
    h,w=210,148; y,x=np.mgrid[0:h,0:w]+.5; t=1-y/h; B=grad(t,[(0,C,.62),(.45,C,.22),(.92,Z,0)]); u=x/w; m=np.interp(u,[0,.28,.72,1],[0,1,1,0]); lo=.16*t; m*=np.clip((np.minimum(u,1-u)-.16*(y/h))*w/2,0,1); P.append(('bm'+k,img(B*m[...,None])))
n=96; y,x=np.mgrid[0:n,0:n]+.5-n/2; r=np.hypot(x,y)/(n/2); W=np.ones(3)*255
P.append(('soft',img(grad(r,[(0,W,1),(1,Z,0)])))); P.append(('spark',img(grad(r,[(0,W,1),(.24,W,1),(.36,W,.55),(1,Z,0)])))); P.append(('disc',img(grad(r,[(0,W,1),(.95,W,1),(1,Z,0)]))))
P.append(('boom',img(grad(r,[(0,W,1),(.14,hx('ffe9a0'),.87),(.34,hx('ffab3a'),.53),(.7,Z,0)])))); P.append(('boom2',img(grad(r,[(0,W,1),(.14,hx('ffb08a'),.87),(.36,hx('ff3a1a'),.6),(.7,Z,0)]))))
A=json.load(open(O+'at.json')); S=Image.new('RGBA',(1100,660)); x=y=h=0
for k,a in P:
    if x+a.width+4>1100: x=0;y+=h+4;h=0
    S.paste(a,(x+2,y+2)); A[k]=['li',x+2,y+2,a.width,a.height]; x+=a.width+4; h=max(h,a.height)
S=S.crop((0,0,1100,(y+h+7)//4*4)); S.save(O+'li.webp',quality=88,method=6); print(S.size)
# shade over the blurred background: radial (#0002,#0009) on linear (#0007,#0000 22%); the hard one has a red sky
h,w=54,96; y,x=np.mgrid[0:h,0:w]+.5; v=y/h; far=np.hypot(48,27); r=np.hypot((x-48)/48,(y-27)/27)/np.sqrt(2)
for n,L in (('shade',[grad(v,[(0,Z,.467),(.22,Z,0)]),grad(r,[(0,Z,.133),(1,Z,.6)])]),('shade2',[grad(v,[(0,hx('22031d'),.816),(.55,hx('4a0814'),.66),(1,hx('22030c'),.847)]),grad(np.hypot(x-w*.8,y-h*.08)/np.hypot(w*.8,h*.92),[(0,hx('ff5a2a'),.267),(.32,Z,0)])])):
    q=np.zeros((h,w,4)); 
    for g in L: q=over(q,g)
    img(q).save(O+n+'.webp',lossless=True)
json.dump(A,open(O+'at.json','w'),separators=(',',':'))
