# detail texture for the ground and the castle stones: R grass grain, G smooth noise (64 cells, repeats), B flat stones
import numpy as np
from PIL import Image
N=512; g=np.random.default_rng(5)
def vn(c,seed):
    r=np.random.default_rng(seed).random((c,c)); x=np.arange(N)*c/N; i=x.astype(int); f=x-i; f=f*f*(3-2*f); a=r[i][:,i]; b=r[i][:,(i+1)%c]; d=r[(i+1)%c][:,i]; e=r[(i+1)%c][:,(i+1)%c]
    fx=f[None,:]; fy=f[:,None]; return (a*(1-fx)+b*fx)*(1-fy)+(d*(1-fx)+e*fx)*fy
R=vn(35,1)*.55+vn(88,2)*.45
n=13; P=(np.stack(np.meshgrid(np.arange(n),np.arange(n)),-1).reshape(-1,2)+g.random((n*n,2))*.8+.1)/n
y,x=np.mgrid[0:N,0:N]/N; D=np.stack([np.hypot((x-p[0]+.5)%1-.5,(y-p[1]+.5)%1-.5) for p in P]); D.sort(0); B=np.clip((D[1]-D[0])*n/.16,0,1)
im=np.stack([(R-R.min())/(R.max()-R.min()),vn(64,3),B],-1); Image.fromarray((im*255).astype('uint8')).save('/tmp/god/war/grain.webp',quality=92,method=6)
import os; print(os.path.getsize('/tmp/god/war/grain.webp'))
