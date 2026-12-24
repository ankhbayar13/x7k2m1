# land.py : the flat world picture (colour as the 3D map of the web game draws it by day in summer), the coast/grass mask, territory borders, the small map
import numpy as np, json
from PIL import Image, ImageFilter, ImageDraw
from scipy import ndimage as nd
A='/tmp/w3/'; O='/tmp/god/wdata/map/'; X0,X1,Y0,Y1=-9600,5400,-2000,6800; W,H=2048,1202; HW,HH=1024,601
b=np.frombuffer(open(A+'col.rgba','rb').read(),np.uint8).reshape(H,W,4)[:,:,:3].astype(np.float32)/255; h=np.frombuffer(open(A+'H.f32','rb').read(),np.float32).reshape(HH,HW)
lin=lambda c: np.asarray(c,np.float32)**2.2
xs=np.linspace(X0,X1,W); zs=np.linspace(Y0,Y1,H); PX,PZ=np.meshgrid(xs,zs)
def hsh(i,j): p=np.stack([np.modf(i*.1031)[0],np.modf(j*.1031)[0],np.modf(i*.1031)[0]],-1); p=p-np.floor(p); d=(p*(p[...,[1,2,0]]+33.33)).sum(-1,keepdims=True); p=p+d; v=(p[...,0]+p[...,1])*p[...,2]; return v-np.floor(v)
def vn(x,y): i=np.floor(x);j=np.floor(y);f=x-i;g=y-j;u=f*f*(3-2*f);v=g*g*(3-2*g); return (hsh(i,j)*(1-u)+hsh(i+1,j)*u)*(1-v)+(hsh(i,j+1)*(1-u)+hsh(i+1,j+1)*u)*v
def fbm(x,y): return vn(x,y)*.55+vn(x*2.03+7.1,y*2.03+7.1)*.3+vn(x*4.1+3.7,y*4.1+3.7)*.15
ss=lambda a,b,x: (lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
mix=lambda a,b,t: a*(1-t)+b*t
b0=lin(b); n1=fbm(PX*.011,PZ*.011); n2=vn(PX*.085,PZ*.085); n3=vn(PX*.03,PZ*.03)
gK=ss(.012,.1,b0[...,1]-b0[...,0]); sK=ss(.03,.13,b0[...,0]-b0[...,1]); dK=(1-gK)*(1-sK); snK=ss(1150,1450,-PZ+(n1-.5)*-260)
E=lambda k:k[...,None]
c=b0*E(.86+.28*fbm(PX*.0035,PZ*.0035)); f45=fbm(PX*.045,PZ*.045)
g=mix(c*[.8,.96,.76],c*[1.16,1.08,.8],E(ss(.28,.76,f45))); g=mix(g,c*[1.3,1.08,.66],E(ss(.7,.9,n2)*.3))
gl=(g*[.3,.55,.15]).sum(-1); viv=mix(lin([.36,.62,.14]),lin([.55,.74,.2]),E(ss(.25,.8,fbm(PX*.006+3,PZ*.006+3))))*E(.86+.28*n2)
g=mix(g,viv*E(np.clip(.35+.75*gl/.12,.45,1.05)),.62)
dune=np.sin(PX*.28*.045*3+PZ*.96*.045+n1*7); sand=mix(c*E(.93+.09*dune),lin([.9,.74,.46])*E(.88+.12*dune),.45); dry=c*E(.84+.32*n2)
l=g*E(gK)+sand*E(sK)+dry*E(dK); snow=np.array([.86,.9,.98])*E(.92+.08*n3); snow=mix(snow,np.array([.62,.8,.95]),E(ss(.55,.75,fbm(PX*.02+7,PZ*.02+7))*.45)); l=mix(l,snow,E(snK))
# woods: the ground under trees is darker
v=np.asarray(Image.open(A+'data/veg.png').convert('RGB').resize((W,H),Image.BICUBIC),np.float32)/255; wood=np.clip(v.sum(-1)*1.1,0,1); l*=E(1-.38*wood*(1-snK))
# coast
land=(h>=.3); up=np.asarray(Image.fromarray(((np.clip(h,-3,3)+3)/6*65535).astype(np.uint16)).resize((HW*2,HH*2),Image.BICUBIC),np.float32)/65535*6-3; up=nd.gaussian_filter(up,1.3); La=up>=.25
sd=nd.distance_transform_edt(La)-nd.distance_transform_edt(~La); sd=nd.gaussian_filter(sd,1.2)/2; sd=np.asarray(Image.fromarray(sd.astype(np.float32)).resize((HW,HH),Image.BOX))
sdW=np.asarray(Image.fromarray(sd.astype(np.float32)).resize((W,H),Image.BICUBIC)); beach=ss(1.4,.1,sdW+(n2-.5)*.8); l=mix(l,lin([.86,.77,.55])*E(.9+.2*n3),E(beach*.75*(1-snK*.6)))
# land colours grow a little into the sea so that no dark edge shows at the coast
idx=nd.distance_transform_edt(sdW<.2,return_distances=False,return_indices=True); l=l[idx[0],idx[1]]
def aces(c):
    c=c/.6; a=c@np.array([[.59719,.35458,.04823],[.076,.90834,.01566],[.0284,.13383,.83777]]).T; a=(a*(a+.0245786)-.000090537)/(a*(.983729*a+.432951)+.238081); a=a@np.array([[1.60475,-.53108,-.07367],[-.10208,1.10813,-.00605],[-.00327,-.07276,1.07602]]).T; return np.clip(a,0,1)
L=np.array([1,.95,.84])*1.114*.643+np.array([.62,.74,.98])*.36; out=aces(l*L*1.18); out=np.where(out<=.0031308,out*12.92,1.055*out**(1/2.4)-.055)
im=Image.fromarray((out*255+.5).astype(np.uint8)); im.save(O+'land.webp',quality=88,method=6)
# mask: R coast distance (128 = coast, 6 steps a cell), G grass, B depth
dep=np.clip(-h/60,0,1); gm=np.asarray(Image.fromarray((gK*(1-snK)*255).astype(np.uint8)).resize((HW,HH),Image.BOX)); m=np.stack([np.clip(sd*8+128,0,255),gm//8*8,nd.gaussian_filter(dep,2)*255],-1).astype(np.uint8); Image.fromarray(m).save(O+'mask.webp',lossless=True,method=6)
t=Image.open(A+'data/terr.png').convert('RGBA'); q=np.asarray(t,np.float32); al=nd.gaussian_filter(q[...,3],1.1); rgb=np.stack([nd.gaussian_filter(q[...,k]*(q[...,3]>0),1.1)/np.maximum(nd.gaussian_filter((q[...,3]>0).astype(np.float32),1.1),.02) for k in range(3)],-1); t=Image.fromarray(np.concatenate([np.clip(rgb,0,255),al[...,None]],-1).astype(np.uint8)); t.save(O+'terr.webp',quality=90,method=6); Image.open(A+'data/ids.png').convert('L').convert('RGB').save(O+'ids.webp',lossless=True)
# small map
S=(380,round(380*(Y1-Y0)/(X1-X0))); mm=np.asarray(im.resize(S,Image.LANCZOS),np.float32); sm=np.asarray(Image.fromarray(sdW.astype(np.float32)).resize(S,Image.BICUBIC)); ta=np.asarray(t.resize(S,Image.LANCZOS),np.float32); k=np.clip(sm*1.2+.5,0,1)[...,None]; tk=(ta[...,3:]/255); mm=mm*(1-.55*tk)+ta[...,:3]*.55*tk; sea=np.array([46,108,150]); Image.fromarray(np.clip(mm*k+sea*(1-k),0,255).astype(np.uint8)).save(O+'mini.webp',quality=88)
# repeating noise: R fine blades, G soft patches, B waves
rng=np.random.default_rng(5); N=256
def tile(s,seed): r=np.random.default_rng(seed).normal(size=(N,N)); q=nd.gaussian_filter(r,s,mode='wrap'); q-=q.min(); return q/q.max()
R=tile((2.2,.9),1)*.65+tile(.8,2)*.35; G=tile(9,3)*.6+tile(4,4)*.4; B=tile((3,7),6)*.55+tile((2,4),7)*.45
nrm=lambda q:(np.clip((q-q.mean())/q.std()*.17+.5,0,1)*255).astype(np.uint8); Image.fromarray(np.stack([nrm(R),nrm(G),nrm(B)],-1)).save(O+'noise.webp',quality=92)
import os; print({f:os.path.getsize(O+f) for f in os.listdir(O)}); im.resize((1300,763)).save('/tmp/god/out/land.jpg')
