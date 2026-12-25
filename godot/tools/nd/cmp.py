# cmp.py out.jpg a b [a b ..] : pictures side by side (own build | app) and how much they differ
import sys; from PIL import Image,ImageChops,ImageStat
L=sys.argv[2:]; W,H=844,390; o=Image.new('RGB',(W*2,H*(len(L)//2)))
for i in range(0,len(L),2):
    a,b=(Image.open(p).convert('RGB').resize((W,H)) for p in L[i:i+2]); o.paste(a,(0,i//2*H)); o.paste(b,(W,i//2*H)); print(L[i+1],'mean diff %.2f of 255'%(sum(ImageStat.Stat(ImageChops.difference(a,b)).mean)/3))
o.save(sys.argv[1],quality=82)
