# pictures of the menu, the season, Naadam and the guide; texts of the guide, the old book and the help page
import json,re,shutil,urllib.request,base64,os
H='/home/claude/x7k2m1/hf/'; S='/tmp/god/hs/'; im={}
def put(n,f,g,w,h,c=''): shutil.copy(H+f,S+n+'.img'); im[n]=[g,w,h,c]
for i in range(3,28): put('mn%d'%i,'mn/%d.webp'%i,'mn',400,200,'raw')
for i in range(3): put('jc%d'%i,'rk/jc%d.webp'%i,'item',150,150)
put('jr','rk/jr_bg.webp','big',1000,334); put('seas','rk/s1_bg.webp','big',1100,1960,'bg'); put('shigi','shigi.webp','big',330,600)
for k in 'arw': put('ndb_'+k,'nd/%s.webp'%k,'big',900,480)
r=urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:7071',data=b"return ev('JSON.stringify(window.WRB)')")).read().decode(); L=json.loads(json.loads(r) if r[0]=='"' else r)
for i,u in enumerate(L): open(S+'wr%d.img'%i,'wb').write(base64.b64decode(u.split(',')[1])); im['wr%d'%i]=['wr',120,120,'']
json.dump({'d':{},'im':im},open('/tmp/god/hd/d.json','w'))
# ---- guide
g=json.load(open('/tmp/god/guide_c.json')); os.makedirs('/tmp/god/hdx',exist_ok=True); G=[]
DROP=re.compile('[🔒✦🎴✓⬆📜💰🐺🏕🌍👑🕌🌙🏹🏯🔨🐎🤝🦸🏚📦⚔🔬]️?')
ESG=[0]
def cl(s): s=DROP.sub('',s); s=re.sub(r'🌾 (?=[А-Я])','',s).replace('alt','💎').replace(' :',':'); s=s.replace('🧶','🟫') if ESG[0] else s; return re.sub(r' +',' ',s).replace(' · · ',' · ').strip(' ·')
OWN=('Таны түвшин','Танд байгаа')
def blocks(P):
    o=[]
    for b in P:
        if b[0]=='kv' and b[1] in OWN: continue
        if b[0]=='h': b=['h',cl(b[1]),'' if b[2].startswith('Танд') else cl(b[2])]
        elif b[0]=='kv': b=['kv',cl(b[1]),cl(b[2])]
        elif b[0]=='p':
            if b[1].startswith(('Та кланд','Дайн цонхонд')): continue
            b=['p',re.sub(r' Нэгдсэн: \d+/30\.','',cl(b[1]))]
        elif b[0]=='t':
            if b[1][0] in('Улс','Дайсан'): continue
            b=['t',[cl(x) for x in b[1]],[[cl(x) for x in r] for r in b[2]]]
        elif b[0]=='go':
            k=re.sub(r"openM\\?'|'|\\",'',b[1]); b=['go',{'baatar':'hero','ckOpen':'guild'}.get(k,k),re.sub(' руу очих','',cl(b[2]))]
        if b[0]!='t' and not any(b[1:]): continue
        o.append(b)
    return o
MAT=[[200,'100 мод'],[800,'250 мод'],[3000,'500 мод'],[10000,'1000 мод'],[25000,''],[60000,'']]
for c in g:
    if c['id']=='g': continue
    ESG[0]=c['id']=='b'
    q={'id':c['id'],'n':c['n'],'P':{k:blocks(v) for k,v in c['P'].items()}}
    if 'L' in c: q['L']=[[x[0],cl(x[1]),cl(x[2]) if len(x)>2 else ''] for x in c['L']]
    G.append(q)
w=next(c for c in G if c['id']=='w'); w['P'][''].insert(0,['p','Аймгийн дайн: өдөрт 3 удаа дайрна. Шөнө 00:00-д шинэчлэгдэнэ.'])
json.dump(G,open('/tmp/god/hdx/guide.json','w'),ensure_ascii=False,separators=(',',':'))
shutil.copy(H+'nt.json','/tmp/god/hdx/nt.json')
h=open('/home/claude/x7k2m1/web/tuslamj.html').read(); F=[]
for m in re.finditer(r'<details data-c="?(\w+)"?[^>]*>(.*?)</details>',h,re.S):
    if m.group(1) in('bug','clan','other'):
        q=re.search(r'<summary>(.*?)</summary>(.*)',m.group(2),re.S); t=lambda s: re.sub(r'\s+',' ',re.sub(r'<[^>]+>','',s)).strip(); F.append([t(q[1]),t(q[2])])
F=[[a,'Тоглоомоо бүрэн хааж дахин нээнэ.' if a.startswith('Тоглоом гацаж') else b] for a,b in F if not a.startswith('Компьютер')]  # the app has no 2D button and no web address
json.dump(F,open('/tmp/god/hdx/help.json','w'),ensure_ascii=False)
s=json.dumps(G,ensure_ascii=False); print(len(s),sorted(set(ch for ch in s if ord(ch)>0x2100)),[x for x in ('Өвлийн','эвент','Ёлк','openM','₮','$') if x in s],F)
print(set(b[1] for c in G for p in c['P'].values() for b in p if b[0]=='go'))
