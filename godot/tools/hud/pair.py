import sys
from PIL import Image,ImageDraw,ImageFont
# pair.py out "title|old|new" .. : old window (upright) beside the new one
o=sys.argv[1]; R=[a.split('|') for a in sys.argv[2:]]; H=400; F=ImageFont.truetype('/usr/share/fonts/opentype/inter/Inter-Bold.otf',30); W=1700; s=Image.new('RGB',(W,(H+64)*((len(R)+1)//2)+10),'#140c06'); d=ImageDraw.Draw(s); cw=W//2
for i,(t,a,b) in enumerate(R):
    x,y=i%2*cw+12,i//2*(H+64)+8; d.text((x,y),t,font=F,fill='#ffd770'); y+=46
    if a: im=Image.open(f'/tmp/god/out/{a}.png').convert('RGB'); im=im.resize((round(im.width*392/im.height),392),Image.LANCZOS); s.paste(im,(x,y)); x+=im.width+10
    im=Image.open(f'/tmp/god/out/{b}.png').convert('RGB'); w=i%2*cw+cw-10-x; im=im.resize((w,round(im.height*w/im.width)),Image.LANCZOS); s.paste(im,(x,y))
s.save(o)
