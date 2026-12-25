# port.py : the three new Naadam games of the current game (main: hf/bu wrestling, hf/mr horse race, hf/su archery) -> nd/ of this project.
# In: the unpacked builds /tmp/nd/x/<g>/ (pck.py) and their scripts read back to text /tmp/nd/s/<g>/ (gdc.py). Game rules, numbers, pictures stay as they are.
# Changed: file places (nd/c shared by two or three games, nd/<g> own), class names become names of the file only, saves/wallet/exit go to NDG (ndg.gd).
import os,re,json,struct,hashlib,shutil,glob
X='/tmp/nd/x/'; S='/tmp/nd/s/'; O='/tmp/god/project/nd/'
shutil.rmtree(O,ignore_errors=True)
for d in ('c','d','bu','mr','su'): os.makedirs(O+d)
rd=lambda p:open(p,'rb').read()
def wr(p,b): os.makedirs(os.path.dirname(O+p),exist_ok=True); open(O+p,'wb').write(b)
SRC={'bu':['body','bokh','gym','hat','main','rise','ui'],'su':['archer','body','bokh','bow','gear','hat','lite','sbody','sur','sur_ui','uib','wall'],'mr':['actor','body','folk','gear','hat','hud','land','lite','main','meta','sim']}
BIN={g:{os.path.basename(p)[:-4]:rd(p) for p in glob.glob(X+g+('/a' if g=='mr' else '')+'/*.bin')} for g in SRC}
for g,l in {'bu':['silk'],'su':['silk','statue']}.items():
    for k in l: BIN[g].pop(k)
# ---- bodies: every part once; c = all three games, d = wrestling and archery
MAIN={'bu':'wrestler','su':'wrestler','mr':'abody'}; parts={}; H={}
for g,n in MAIN.items():
    b=BIN[g].pop(n); hl,=struct.unpack('<I',b[:4]); h=json.loads(b[4:4+hl]); H[g]=h
    for p in h['parts']:
        # layout: v,n 12+12, ao 4, uv 8, uv2 8, bones 16, weights 16 = 76 a point, 12 a triangle
        raw=b[4+hl+p['o']:][:p['v']*76+p['t']*12]; k=hashlib.sha1(raw).hexdigest(); p['k']=k; parts.setdefault(k,[raw,set()])[1].add(g)
F={'c':b'','d':b'','bu':b'','su':b'','mr':b''}; at={}
where=lambda s:'c' if len(s)==3 else 'd' if s=={'bu','su'} else sorted(s)[0] if len(s)==1 else 'c'
for k,(raw,s) in parts.items(): w=where(s); at[k]=[w,len(F[w])]; F[w]+=raw
for w,b in F.items(): wr(w+'/parts.bin',b)
for g,h in H.items():
    for p in h['parts']: p['f'],p['o']=at[p.pop('k')]
    wr(g+'/body.json',json.dumps(h,separators=(',',':')).encode())
# ---- other data files
by={}
for g in BIN:
    for n,b in BIN[g].items(): by.setdefault((n,hashlib.sha1(b).hexdigest()),[b,set()])[1].add(g)
FL={g:{} for g in SRC}
for (n,_),(b,s) in by.items():
    w=where(s); wr(f'{w}/{n}.bin',b)
    for g in s: FL[g][n]=w
# ---- the horse race's own resources: what Godot made of the pictures, sounds, letters and models
def imp(p):  # res path -> made file
    t=open(X+'mr/'+p+'.import').read(); return re.search(r'path(?:\.\w+)?="res://([^"]+)"',t).group(1)
AGES=['daaga','shudlen','hyazaalan','soyolon','ihnas','azarga']
for r,_,fs in os.walk(X+'mr'):
    for f in fs:
        if not f.endswith('.import') or '.godot' in r: continue
        p=os.path.relpath(os.path.join(r,f),X+'mr')[:-7]; m=imp(p); wr('mr/'+os.path.splitext(p)[0]+'.'+m.rsplit('.',1)[1],rd(X+'mr/'+m))
for f in glob.glob(X+'mr/*.gdshader')+[X+'mr/info.json']: wr('mr/'+os.path.basename(f),rd(f))
# ---- scripts
CLS={g:{} for g in SRC}
for g in SRC:
    for f in SRC[g]:
        m=re.search(r'^class_name (\w+)',open(S+f'{g}/{f}.gd').read(),re.M)
        if m: CLS[g][m.group(1)]=f
def code(t,fn):  # fn on code outside of strings
    return ''.join(x if x[:1]=='"' else fn(x) for x in re.split(r'("(?:\\.|[^"\\])*")',t))
def port(g,f):
    t=open(S+f'{g}/{f}.gd').read(); R=f'res://nd/{g}/'
    me=(re.search(r'^class_name (\w+)',t,re.M) or [0,''])[1] if re.search(r'^class_name',t,re.M) else ''
    t=re.sub(r'^class_name \w+ (extends)',r'\1',t,flags=re.M); t=re.sub(r'^class_name \w+\n','',t,flags=re.M)
    t=re.sub(r'^extends "res://(\w+)\.gd"',rf'extends "{R}\1.gd"',t); base=''
    m=re.match(r'extends (\w+)',t)
    if m and m.group(1) in CLS[g]: base=CLS[g][m.group(1)]; t=t.replace(m.group(0),f'extends "{R}{base}.gd"',1)
    m=re.match(r'extends "'+re.escape(R)+r'(\w+)\.gd"',t); base=m.group(1) if m else ''
    used=lambda q:{c for c in CLS[g] if re.search(rf'\b{c}\b',code(open(S+f'{g}/{q}.gd').read(),lambda z:z).__class__(re.sub(r'"(?:\\.|[^"\\])*"','',open(S+f'{g}/{q}.gd').read())))}
    u=used(f)
    if base: u-=used(base)-({c for c,q in CLS[g].items() if q==base}); 
    if base=='body': u-=used('body')-{'Body'}
    if not me and not re.search(rf'\b{me}\b',t): pass
    n=re.sub(r'"(?:\\.|[^"\\])*"','',t)
    u={c for c in u if re.search(rf'\b{c}\b',n)}
    head=''.join(f'const {c} = preload("{R}{CLS[g][c]}.gd")\n' for c in sorted(u))
    a,b=t.split('\n',1); 
    assert not a.startswith('extends') or ';' not in a,a
    t=a+'\n'+head+b if a.startswith('extends') else head+t
    t=t.replace('OS.get_cmdline_user_args()','NDG.args()')
    return t
def sub(t,a,b,n=1):
    assert t.count(a)==n,(a,t.count(a)); return t.replace(a,b)
out={}
for g in SRC:
    for f in SRC[g]: out[g,f]=port(g,f)
for g in SRC:
    A='res://a/' if g=='mr' else 'res://'
    t=out[g,'body']
    t=sub(t,f'\tvar b:= FileAccess.get_file_as_bytes("{A}{MAIN[g]}.bin")\n\tvar hl:= b.decode_u32(0)\n\tdata = JSON.parse_string(b.slice(4, 4 + hl).get_string_from_utf8())\n\tvar base:= 4 + hl\n',f'\tdata = JSON.parse_string(FileAccess.get_file_as_string("res://nd/{g}/body.json")); var fb:={{}}; for q in data.parts: if not fb.has(q.f): fb[q.f] = FileAccess.get_file_as_bytes("res://nd/%s/parts.bin" % q.f)\n')
    t=sub(t,'var o: int = base + int(p.o);','var b: PackedByteArray = fb[p.f]; var o:= int(p.o);')
    t=sub(t,f'FileAccess.get_file_as_bytes("{A}" + n + ".bin")',f'FileAccess.get_file_as_bytes(NDG.at("{g}", n))')
    t=sub(t,'"res://shape.bin"',f'NDG.at("{g}", "shape")'); out[g,'body']=t
out['bu','hat']=sub(out['bu','hat'],'"res://hat2.bin" if v2 else "res://hat.bin"','NDG.at("bu", "hat2" if v2 else "hat")')
out['su','hat']=sub(out['su','hat'],'"res://hat.bin"','NDG.at("su", "hat")')
out['mr','hat']=sub(out['mr','hat'],'"res://a/hat.bin"','NDG.at("mr", "hat")')
out['su','lite']=sub(out['su','lite'],'"res://lite.bin"','NDG.at("su", "lite")')
out['mr','lite']=sub(out['mr','lite'],'"res://a/lite.bin"','NDG.at("mr", "lite")')
# wrestling
t=out['bu','main']; t=sub(t,'preload("res://ui.gd")','load("res://nd/bu/ui.gd")'); t=sub(t,'"res://statue.bin"','NDG.at("bu", "statue")'); t=sub(t,'"res://snd.bin"','NDG.at("bu", "snd")')
t=sub(t,'\tif not OS.has_feature("web"): return\n\tvar j = JavaScriptBridge','\treturn  # other players: after login\n\tvar j = JavaScriptBridge')
t=sub(t,'if simming or demo or not OS.has_feature("web"): return','return  # other players: after login')
t=sub(t,'''	if OS.has_feature("web"): JavaScriptBridge.eval("try{localStorage.setItem('bukh1'," + JSON.stringify(f.encode_to_text()) + ")}catch(e){}", true)
	else: f.save("user://bukh.cfg")''','\tNDG.save.bu = f.encode_to_text()')
i=t.index('\tif OS.has_feature("web"):\n\t\tvar tx = '); j=t.index('\n\telif f.load("user://bukh.cfg")',i); j2=t.index('\n',j+1); t=t[:i]+'\tif not NDG.save.has("bu") or f.parse(NDG.save.bu) != OK: return'+t[j2:]
t=sub(t,'get_viewport().scaling_3d_scale = q3','NDG.sharp(q3)',2); t=sub(t,'if OS.has_feature("web"): JavaScriptBridge.eval("window.BUS=\'" + g + "\'", true)','NDG.stage = g')
t=sub(t,'if OS.has_feature("web"): JavaScriptBridge.eval("try{window.BUKH_OUT()}catch(e){}", true)','NDG.out(); return'); t=sub(t,"\t\tst = \"end\"; t = 0.0; et = 0.0;","\t\tNDG.played(); st = \"end\"; t = 0.0; et = 0.0;"); t+='func nd_title() -> String: return rname(rk[0])\n'; out['bu','main']=t
# archery: the wallet is the app's, the save stays with ND while the app is open
t=out['su','sur']; t=sub(t,'preload("res://sur_ui.gd")','load("res://nd/su/sur_ui.gd")'); t=sub(t,'"res://%s.bin" % n','NDG.at("su", n)'); t=sub(t,'"res://%s.bin" % fn','NDG.at("su", fn)')
t=sub(t,'JavaScriptBridge.eval("window.SUR_OUT()", true)','NDG.out()'); t=sub(t,'\t\t"home": save_(); get_tree().change_scene_to_file("res://naadam.tscn")\n','\t\t"home": NDG.out()\n'); t=sub(t,'\thitn = res.count(1); passed = win == -1; goto_("end");','\tNDG.played(); hitn = res.count(1); passed = win == -1; goto_("end");'); t=sub(t,'Color(COLS[look.deel][1])','Color(Gear.DL[look.deel][2])')  # own build: COLS has only the 8 free coats, so the game did not open again after buying another one
t+='func nd_title() -> String: return RK[rk[0]]\n'; out['su','sur']=t
t=out['su','gear']; t=sub(t,'\t\tif a == "--live" and OS.has_feature("web"): s = str(JavaScriptBridge.eval("window.SURNET?window.SURNET.get():\'\'", true)); live = true\n','\t\tif a == "--live": s = NDG.su_get(); live = true\n')
t=sub(t,'\tif OS.has_feature("web"): JavaScriptBridge.get_interface("SURNET").put(sent)','\tif live: NDG.su_put(sent)'); out['su','gear']=t
# horse race
M='res://nd/mr/'
def mr(f,*q):
    t=out['mr',f]
    for a,b in q: t=sub(t,a,b)
    out['mr',f]=t
mr('actor',('static var HS: Shader = preload("res://horse.gdshader"); static var RS: Shader = preload("res://rider.gdshader"); static var DT: Texture2D = preload("res://a/dust.png")',f'static var HS: Shader = null; static var RS: Shader = null; static var DT: Texture2D = null'),
 ('\thi = detailed;',f'\tif HS == null: HS = load("{M}horse.gdshader"); RS = load("{M}rider.gdshader"); DT = load("{M}a/dust.ctex")\n\thi = detailed;'),('"_hi.glb" if hi else "_lo.glb"','"_hi.scn" if hi else "_lo.scn"'),('"res://m/" + age',f'"{M}m/" + age'),('"res://m/r_"',f'"{M}m/r_"'),('preload("res://a/blob.png")',f'load("{M}a/blob.ctex")'))
mr('folk',('"res://hadag.gdshader"',f'"{M}hadag.gdshader"'))
mr('hud',('preload("res://a/k.ttf")',f'load("{M}a/k.fontdata")'),('preload("res://a/b.ttf")',f'load("{M}a/b.fontdata")'),*[(f'preload("res://a/{x}.webp")',f'load("{M}a/{x}.ctex")') for x in ('th','dl','sk','icons')],('load("res://a/k/" + n + ".webp")',f'load("{M}a/k/" + n + ".ctex")'))
mr('land',('"res://" + s',f'"{M}" + s'),('"res://a/nz.png"',f'"{M}a/nz.ctex"'),('"res://a/ger.webp"',f'"{M}a/ger.ctex"'),('"res://a/k.ttf"',f'"{M}a/k.fontdata"'))
mr('main',('"res://info.json"',f'"{M}info.json"'),('load("res://a/" + n + ".wav")',f'load("{M}a/" + n + ".sample")'),('"res://sky.gdshader"',f'"{M}sky.gdshader"'),('"res://a/sky.webp"',f'"{M}a/sky.ctex"'),
 ('mt.save(); JavaScriptBridge.eval("window.MORI_OUT&&MORI_OUT()", true)','mt.save(); NDG.out()'),('get_viewport().scaling_3d_scale = 0.75','NDG.sharp(0.75)'),('get_viewport().scaling_3d_scale = 0.6','NDG.sharp(0.6)'))
mr('main',('elif v != age: age = v; _spawn()','elif not NDG.age(v): _pop("Адуу ачаалж байна, түр хүлээ")\n\t\t\telif v != age: age = v; _spawn()'),('if rew.get("age", -1) > 0: age = rew.age','if rew.get("age", -1) > 0 and NDG.age(rew.age): age = rew.age'),('mt.save(); mt.share()','mt.save(); mt.share(); NDG.played()'))
t=out['mr','main']; t+='func nd_title() -> String: return "Нээгдсэн нас: " + Sim.NAMES[clampi(mt.open, 0, 5)]\n'; i=t.index('\tvar s = JavaScriptBridge.eval('); j=t.index('\tif typeof(s) != TYPE_STRING',i); t=t[:i]+'\tvar s = FileAccess.get_file_as_string("/tmp/pool.json") if shot != "" and FileAccess.file_exists("/tmp/pool.json") else ""  # other players: after login\n'+t[j:]; out['mr','main']=t
t=out['mr','meta']; t=sub(t,'\tif not keep or not OS.has_feature("web"): return\n\tvar o:= [];','\treturn  # other players: after login\n\tvar o:= [];'); t=sub(t,'\tif not keep or not OS.has_feature("web"): return\n','\tif not keep: return\n')
t=sub(t,'''	JavaScriptBridge.eval("try{localStorage.setItem('hurdan1'," + JSON.stringify(s) + ")}catch(e){}", true)''','\tNDG.save.mr = s'); t=sub(t,'\tif not OS.has_feature("web"): return\n','')
i=t.index('\tvar s = JavaScriptBridge.eval('); j=t.index('\n',i); t=t[:i]+'\tvar s = NDG.save.get("mr", "")'+t[j:]; out['mr','meta']=t
# ---- static data is let go when the game is left: every file gets nd_free()
DEF={'int':'0','float':'0.0','bool':'false','String':'""','Array':'[]','Dictionary':'{}'}
frees={}
for (g,f),t in out.items():
    L=[]
    for m in re.finditer(r'(?:^|; )static var (\w+)(?::\s*([\w\[\]]+))?\s*(?::?=\s*((?:"(?:\\.|[^"\\])*"|[^;\n])*))?',t,re.M):
        n,ty,i=m.groups()
        if n=='FACE': continue
        L.append(f'{n} = {(i or "null").strip()}')
    if L: t+='static func nd_free() -> void: '+'; '.join(L)+'\n'; frees.setdefault(g,[]).append(f)
    out[g,f]=t
    left=[l for l in t.split('\n') if re.search(r'"res://(?!nd/)|JavaScriptBridge|user://|has_feature',l)]
    for l in left: print('LEFT',g,f,l[:170])
    open(O+f'{g}/{f}.gd','w').write('# '+{'bu':'Naadam: wrestling','su':'Naadam: archery','mr':'Naadam: horse race'}[g]+', from the user\'s own build on main; made by tools/nd/port.py, see ndg.gd\n'+t)
print('at:',json.dumps(FL)); print('free:',frees)
json.dump({'at':FL,'free':frees},open(O+'map.json','w'),separators=(',',':'))
for d in ('c','d','bu','su','mr'): print(d,sum(os.path.getsize(os.path.join(r,x)) for r,_,fs in os.walk(O+d) for x in fs)/1e6,'MB')
