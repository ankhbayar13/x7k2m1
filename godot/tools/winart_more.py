# run inside winart.py: pictures of the smaller windows (orders, caravan, bag, healer, winter) and of buildings placed later
import base64,re
from PIL import ImageFont
def op(p): return Image.open(R+'/'+p).convert('RGBA')
def crop(im): b=im.getbbox(); return im.crop(b) if b else im
def emo(ch,px=110): # the current game shows these as letters of the emoji font
    f=ImageFont.truetype('/usr/share/fonts/truetype/noto/NotoColorEmoji.ttf',109); im=Image.new('RGBA',(150,150)); ImageDraw.Draw(im).text((8,8),ch,font=f,embedded_color=True); return fit(crop(im),px,px)
for i in range(8): put('ord','o_firm%d'%i,round_(fit(op('hf/firm/f%d.webp'%i),130,130)))
for k in ('ox','horse','camel'): im=op('hf/sq/ord_%s.webp'%k); put('ord','cart_'+k,crop(im.crop((0,0,im.width//4,im.height))))
im=Image.open(D+'/tex/caravan.webp').convert('RGBA'); put('ord','caravan',fit(im,520,260))
for k in 'brt': put('bag','sp_'+k,fit(crop(op('hf/it/sp_%s.webp'%k)),130,130))
s=re.search(r'window\.STONEI="data:image/webp;base64,([^"]+)"',open(R+'/index.html',encoding='utf8').read()); open('/tmp/_st.webp','wb').write(base64.b64decode(s.group(1))); put('bag','stn',crop(Image.open('/tmp/_st.webp').convert('RGBA')))
for n,ch in (('herb','🌿'),('med','🧪'),('snow','❄'),('wolf','🐺')): put('bag',n,emo(ch))
for r in d['rel']:
    if r['s']<=3: put('rel','rl_'+r['id'],fit(crop(op('rts/rl_%s.webp'%r['id'])),110,110))
# buildings that can be placed: drawn in the village, kept in win.pak
os.makedirs(D+'/win/v',exist_ok=True)
for n,p in [('khk%d'%i,'hf/khk/k%d'%i) for i in range(1,6)]+[('%sm%d'%(a,i),'hf/wd/%s%d'%(a,i)) for a in ('ls','hs') for i in range(1,6)]: op(p+'.webp').save(D+'/win/v/%s.webp'%n,quality=84,method=4)
Image.open(S+'/b_mod1.img').convert('RGBA').save(D+'/win/v/mod1.webp',quality=86,method=4)
