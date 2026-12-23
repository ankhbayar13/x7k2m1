import sys
from PIL import Image
# stack.py out a b c d : pictures in two columns, smaller
n=sys.argv[2:]; W=844; c=2 if len(n)>2 else 1; r=-(-len(n)//c); I=[Image.open(f'/tmp/god/out/{q}.png').convert('RGB') for q in n]
f=1.0 if c==1 else (.55 if len(n)<5 else .5)
w,h=int(I[0].width*f),int(I[0].height*f); s=Image.new('RGB',((w+6)*c,(h+6)*r))
for i,q in enumerate(I): s.paste(q.resize((w,h),Image.LANCZOS),((w+6)*(i%c),(h+6)*(i//c)))
s.save('/tmp/god/out/'+sys.argv[1]+'.png')
