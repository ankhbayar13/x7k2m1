import sys
from PIL import Image
n=sys.argv[1:]; im=Image.new('RGB',(1300,600*len(n)))
for i,k in enumerate(n): im.paste(Image.open(f'/tmp/god/out/{k}.png').convert('RGB').resize((1300,600)),(0,i*600))
im.save('/tmp/god/out/s.jpg',quality=88)
