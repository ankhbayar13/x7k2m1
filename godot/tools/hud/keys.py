# keys.py files.. : picture names used in the code that no table has
import re,json,struct,sys
def rd(p,k):
    f=open('/tmp/god/project/'+p,'rb'); n=struct.unpack('<I',f.read(4))[0]; h=json.loads(f.read(n)); 
    if k not in h: return {}
    o,l=h[k]; f.seek(4+n+o); return json.loads(f.read(l))
at=set(rd('hud0.pak','hud.json')['at'])
for p,k in (('assets.pak','win.json'),('win.pak','win.json'),('hero_data.pak','hero.json'),('hero.pak','hero.json')): at|=set(rd(p,k).get('at',{}))
for f in sys.argv[1:]: print(f,sorted(k for k in set(re.findall(r'"((?:u|i|o|b|h|ha)_\w+)"',open('/tmp/god/project/'+f+'.gd').read())) if k not in at))
