import sys
from PIL import Image
n=sys.argv[2:]; s=Image.new('RGB',(1690,592*((len(n)+1)//2)))
for i,p in enumerate(n):
  im=Image.open('/tmp/hx/'+p+'.png'); im.thumbnail((844,590)); s.paste(im,(846*(i%2),592*(i//2)))
s.save(sys.argv[1],quality=85)
