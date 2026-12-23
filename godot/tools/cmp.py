import sys
from PIL import Image,ImageChops
a=Image.open('/tmp/ref/r390c.png').convert('RGB').crop((0,0,780,1688));b=Image.open(sys.argv[1]).convert('RGB')
if len(sys.argv)>2:
    c=tuple(map(int,sys.argv[2].split(','))); a=a.crop(c);b=b.crop(c); s=int(sys.argv[3]); a=a.resize((a.width*s,a.height*s),0); b=b.resize((b.width*s,b.height*s),0)
v=a.width>a.height*1.3
o=Image.new('RGB',(a.width,a.height*2+10) if v else (a.width*2+20,a.height),(255,0,255));o.paste(a,(0,0));o.paste(b,(0,a.height+10) if v else (a.width+20,0));o.save('/tmp/god/cmp.png')
