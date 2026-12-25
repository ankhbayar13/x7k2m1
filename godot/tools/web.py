# web.py N : the web version of the project. Pictures become files of their own (page folder w/), fetched one by one when they are needed;
# what is left (rules, letters, the start of the village) stays in the game pack; the 3D battle and the world land are packs opened late.
import os,sys,json,struct,shutil,subprocess,re,base64,glob,hashlib
N=sys.argv[1]; J='/tmp/god/project'; X='/tmp/god/wx'; P='/home/user/godot-page'; W=P+'/w'; os.makedirs(W,exist_ok=True); shutil.rmtree('/tmp/god/wx',ignore_errors=True)
shutil.copytree(J,X,ignore=shutil.ignore_patterns('*.pak','ay','test','tools'))
def rd(p):
    b=open(f'{J}/{p}.pak','rb').read(); n=struct.unpack('<I',b[:4])[0]; return {k:b[4+n+a:4+n+a+l] for k,(a,l) in json.loads(b[4:4+n]).items()}
def wr(d,o):
    idx={}; bl=bytearray()
    for k,v in d.items(): idx[k]=[len(bl),len(v)]; bl+=v
    h=json.dumps(idx,separators=(',',':')).encode(); open(o,'wb').write(struct.pack('<I',len(h))+h+bytes(bl))
A,I,H,C,R,Q=(rd(p) for p in ('assets','win','hero','camp','war','deco')); S={}; BOOT=['tex/ents1.webp','tex/ents2.webp','tex/ents3.webp','ui/page.webp','win/core.webp']; BOOT=[k for k in A if k in BOOT or k.startswith('tex/ents')]
for k in BOOT: S[k]=A.pop(k)
base=dict(A); BG=[]; FX={}
for d in (I,H):
    for k,v in d.items(): S[k]=v; BG.append(k)
base['deco/meta.json']=Q.pop('deco/meta.json')
for k,v in Q.items(): S[k]=v; BG.append(k)  # decorations and the village wall
for d in (C,R):
    for k,v in d.items():
        if (k.startswith(('camp/x_','camp/c','camp/rb','camp/rr')) or (k.startswith('camp/f_') and not k.startswith('camp/f_e_b'))) and k.endswith('.webp'): FX[k]=v
        elif k.endswith('.webp'): S[k]=v
        elif k.startswith(('war/','map/')): pass
        else: base[k]=v
for f in sorted(os.listdir(J+'/ay')):
    if f.endswith('.webp'): (base if f[0]=='s' else S)['ay/'+f]=open(J+'/ay/'+f,'rb').read()
for i in range(1,31): S[f'ay/m{i}.mp3']=open(f'/home/claude/x7k2m1/hf/ay/m{i}.mp3','rb').read()
V='/tmp/god/bgm.mp3'  # the village's tune: ffmpeg -i bgm.m4a -codec:a libmp3lame -b:a 96k bgm.mp3
if not os.path.exists(V): subprocess.run(['ffmpeg','-v','error','-y','-i','/home/claude/x7k2m1/bgm.m4a','-codec:a','libmp3lame','-b:a','96k',V],check=True)
S['ay/v.mp3']=open(V,'rb').read()
wr(FX,'/tmp/god/web/fx.pak'); wr(base,X+'/assets.pak'); shutil.copy(J+'/hero_data.pak',X); shutil.copy(J+'/hud0.pak',X); shutil.copy(J+'/hud.pak','/tmp/god/web/'); wr({k:v for k,v in R.items() if k.startswith('war/') and not k.endswith('.webp')},'/tmp/god/web/fight.pak'); wr({k:v for k,v in R.items() if k.startswith('map/') and not k.endswith('.webp')},'/tmp/god/web/land.pak')
json.dump({k:len(v) for k,v in S.items()},open(X+'/files.json','w'),separators=(',',':'))
ch=[]; old=set()
for r,_,fs in os.walk(W): old|={os.path.relpath(os.path.join(r,f),W) for f in fs}
for k,v in S.items():
    p=W+'/'+k; os.makedirs(os.path.dirname(p),exist_ok=True)
    if not os.path.exists(p) or open(p,'rb').read()!=v: open(p,'wb').write(v); ch.append(k)
for k in old-set(S): os.remove(W+'/'+k)
q=open(X+'/export_presets.cfg').read().replace('include_filter="*.pak,','include_filter="*.pak,files.json,').replace(',win.pak,hero.pak,war.pak,camp.pak',''); open(X+'/export_presets.cfg','w').write(q)
r=subprocess.run(['timeout','90','/tmp/gd/Godot_v4.5.1-stable_linux.x86_64','--headless','--path',X,'--export-pack','Web','/tmp/god/web/index.pck'],capture_output=True,text=True); print([l for l in (r.stdout+r.stderr).split('\n') if 'rror' in l][:5])
# ---- the Naadam games leave the game pack and become packs of their own (ndg.gd NDG.have): what each needs is brought when it is opened
import gzip; sys.path.insert(0,'/tmp/god/nd'); import pck
hd,FI=pck.load('/tmp/god/web/index.pck'); ND={}; AG=['daaga','shudlen','hyazaalan','soyolon','ihnas','azarga']
for k in [k for k in FI if k.startswith('nd/') and k!='nd/map.json']:
    d,r=k[3:].split('/',1); m=re.match(r'm/(r_)?(\w+?)_(hi|lo)\.',r) if d=='mr' else None
    ND.setdefault('mr%d'%AG.index(m[2]) if m and not (m[2]=='ihnas' and m[3]=='lo') else d,{})[k]=FI.pop(k)
pck.save('/tmp/god/web/index.pck',FI)
for k,v in ND.items(): pck.save(f'/tmp/god/web/nd_{k}.pck',v); open(f'/tmp/god/web/nd_{k}.gz','wb').write(gzip.compress(open(f'/tmp/god/web/nd_{k}.pck','rb').read(),9,mtime=0))
LK=json.load(open('/tmp/god/link.json')) if os.path.exists('/tmp/god/link.json') else {}  # what the link holds now: path -> [sha256, size]
def b64(src,name):
    t=base64.b64encode(open(src,'rb').read()); m=[k for k,v in LK.items() if v[0]==hashlib.sha256(t).hexdigest()]
    if m: open(P+'/'+m[0],'wb').write(t); return m[0]
    o=glob.glob(f'{P}/{name}-v*.b64.txt')
    if o and open(o[0],'rb').read()==t: return os.path.basename(o[0])
    for f in o: os.remove(f)
    f=f'{name}-v{N}.b64.txt'; open(P+'/'+f,'wb').write(t); return f
def cut(t,name,v,n=4):  # a start-up file in n parts, so a lost connection never costs all of it (page.html grab)
    k=-(-len(t)//n//4)*4; T=[t[i:i+k] for i in range(0,len(t),k)]; m=[[q for q,w in LK.items() if q.startswith(name+'-') and w[0]==hashlib.sha256(p).hexdigest()] for p in T]
    F=[q[0] for q in m] if all(m) else [f'{name}-{v}.{i+1}.txt' for i in range(len(T))]
    for o in glob.glob(f'{P}/{name}-*.txt'): os.remove(o)
    for q,p in zip(F,T): open(P+'/'+q,'wb').write(p)
    return F
u=b64(J+'/hud.pak','hud'); x=b64('/tmp/god/web/fx.pak','fx'); g=cut(base64.b64encode(open('/tmp/god/web/index.pck','rb').read()),'game','v'+N); e=cut(open('/mnt/project-files/tal-nutgiin-khaan-godot/web/engine.wasm.gz.b64.txt','rb').read(),'engine','4.5.1'); f,l=b64('/tmp/god/web/fight.pak','fight'),b64('/tmp/god/web/land.pak','land'); z=lambda n:os.path.getsize(P+'/'+n)
NF={k:b64(f'/tmp/god/web/nd_{k}.gz','nd_'+k) for k in sorted(ND)}
E=sum(z(q) for q in e); G=sum(z(q) for q in g); bs=sum(len(S[k]) for k in BOOT); s=open('/tmp/god/page.html').read()
for a,b in {'@GAME@':json.dumps(g),'@ENGINE@':json.dumps(e),'@SIZE@':json.dumps({**{q:z(q) for q in e+g+[f,l,x,u]+list(NF.values())},**{'w/'+k:len(S[k]) for k in BOOT}},separators=(',',':')),'@PCK@':os.path.getsize('/tmp/god/web/index.pck'),'@TOTAL@':E+G+bs,'@BOOT@':json.dumps(BOOT),'@BG@':json.dumps(sorted(BG,key=lambda k:(not k.startswith('win/v'),not k.startswith('win/bg'),not k.startswith('win/'),k)),separators=(',',':')),'@FIGHT@':f,'@LAND@':l,'@FX@':x,'@HUD@':u,'@ND@':json.dumps({f'nd_{k}.pck':[f,z(f)] for k,f in NF.items()},separators=(',',':'))}.items(): s=s.replace(a,str(b))
open(P+'/index.html','w').write(s); json.dump(ch,open('/tmp/god/changed.json','w'))
sz=lambda f:sum(len(v) for k,v in S.items() if f(k))/1e6
print(f'before play {(E+G+bs)/1e6:.1f} MB, then quietly {sum(len(S[k]) for k in BG)/1e6:.1f}; battle {z(f)/1e6:.1f}, land {z(l)/1e6:.1f}, effects {z(x)/1e6:.1f}, HUD windows {z(u)/1e6:.1f}; one by one: campaign {sz(lambda k:k.startswith("ay/") and not k.endswith("mp3")):.1f}, music {sz(lambda k:k.endswith("mp3")):.1f}, fights {sz(lambda k:k.startswith("camp/")):.1f}; files {len(S)}, changed {len(ch)}')
print('Naadam games, MB on the way:',{k:round(z(f)/1e6,2) for k,f in NF.items()})
