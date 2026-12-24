from PIL import ImageFilter
KG={}
for f in sorted(glob.glob(R+'world3d/data/kg/*.webp')): KG['kg_'+os.path.basename(f)[:-5]]=Image.open(f).convert('RGBA').resize((150,150),Image.LANCZOS)
KG['m_horse']=fit(crop(op('rts/rl_horse')),96)
sheet('war_k',KG,612,85)

im=Image.open(O+'map/mini.webp').convert('RGB'); single('m_mini',im,88)
