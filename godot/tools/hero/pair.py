# pair.py out.png title1:old.png:new.png ... : old | new pictures, one pair in a row
import sys
from PIL import Image,ImageDraw,ImageFont
F=lambda z:ImageFont.truetype('/usr/share/fonts/opentype/inter/Inter-Bold.otf',z)
R=[q.split('|') for q in sys.argv[2:]]; w=1266; h=585; s=Image.new('RGB',(w*2+60,(h+74)*len(R)+20),(24,16,9)); d=ImageDraw.Draw(s)
for i,(t,a,b) in enumerate(R):
    y=(h+74)*i+14
    for j,(p,n) in enumerate(((a,'Одоо'),(b,'Шинэ'))):
        im=Image.open(p).convert('RGB').resize((w,h),Image.LANCZOS); x=20+j*(w+20); s.paste(im,(x,y+50)); d.text((x+4,y+4),t+' · '+n,font=F(30),fill=(255,215,112) if j else (214,196,160))
s.save(sys.argv[1])
