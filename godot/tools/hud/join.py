import sys
from PIL import Image
I=[Image.open(f'/tmp/god/out/{n}.png') for n in sys.argv[2:]]; s=Image.new('RGB',(max(i.width for i in I),sum(i.height for i in I))); y=0
for i in I: s.paste(i,(0,y)); y+=i.height
s.save(f'/tmp/god/out/{sys.argv[1]}.png')
