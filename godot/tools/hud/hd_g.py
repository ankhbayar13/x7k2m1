# the guide of the live game (bal/wiki.js, gd.js), its help page and the Secret History: words and tables only -> hd/guide.json
import json,re,urllib.request,html.parser,glob
def ev(x): return urllib.request.urlopen(urllib.request.Request('http://127.0.0.1:7071',data=('return ev('+json.dumps(x)+')').encode())).read().decode()
def page(c,i): return ev("(function(){ wkGo(%s,%s); var d=document.createElement('div'); d.innerHTML=modalContent('gd'); return d.innerHTML; })()"%(json.dumps(c),json.dumps(i)))
T=lambda s: re.sub(r'\s+',' ',re.sub(r'<[^>]+>','',s.replace('&lt;','‹').replace('&gt;','›').replace('&amp;','&').replace('&nbsp;',' '))).strip()
def blocks(h):
    h=h[h.find('<div class="card">')+18:]; o=[]; pos=0
    pat=re.compile(r'<h3>(?P<h>.*?)</h3>(?:<div class="sm">(?P<hs>.*?)</div>)?|<div class="wk-kv"><span>(?P<a>.*?)</span><b>(?P<b>.*?)</b></div>|<div class="wk-p"[^>]*>(?P<p>.*?)</div>|<table[^>]*>(?P<t>.*?)</table>|<button class="btn wk-go" onclick="(?P<g>.*?)">(?P<gt>.*?)</button>',re.S)
    for m in pat.finditer(h):
        if m['h'] is not None: o.append(['h',T(m['h']),T(m['hs'] or '')])
        elif m['a'] is not None: o.append(['kv',T(m['a']),T(m['b'])])
        elif m['p'] is not None: o+= [['p',T(x)] for x in re.split(r'<br>',m['p']) if T(x)]
        elif m['t'] is not None:
            R=[re.findall(r'<t[hd][^>]*>(.*?)</t[hd]>',r,re.S) for r in re.findall(r'<tr[^>]*>(.*?)</tr>',m['t'],re.S)]; o.append(['t',[T(x) for x in R[0]],[[T(x) for x in r] for r in R[1:]]])
        else: o.append(['go',re.sub(r'.*?(openM|cwOpen|ckOpen)\((.*?)\).*',lambda z:z[1]+z[2],m['g'].replace('&quot;','"').replace('&#39;',"'")),T(m['gt'])])
    return o
C=[]
for c,n in [('b','Барилга'),('t','Цэрэг'),('h','Баатар'),('g','Зэр зэвсэг, хуяг'),('s','Ид шидийн чулуу'),('st','Од ахиулах'),('r','Судалгаа'),('w','Дайн'),('m','Худалдаа'),('c','Клан')]:
    h=page(c,None); L=re.findall(r"onclick=\"wkGo\('\w+','(\w+)'\)\">.*?<b>(.*?)</b><div class=\"sm\">(.*?)</div>",h,re.S); q={'id':c,'n':n}
    if L: q['L']=[[i,T(a),T(b)] for i,a,b in L]; q['P']={i:blocks(page(c,i)) for i,_,_ in L}
    else: q['P']={'':blocks(h)}
    C.append(q)
S=open('/tmp/cmp/b/bal/gd.js').read(); print(len(json.dumps(C,ensure_ascii=False)))
json.dump(C,open('/tmp/god/hd/../guide_c.json','w'),ensure_ascii=False)
for q in C: print(q['id'],q.get('L',[])[:2],json.dumps(list(q['P'].values())[0],ensure_ascii=False)[:500])
