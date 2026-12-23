import re,json,glob
R='/home/claude/x7k2m1/'; D=json.load(open(R+'lang/en.json',encoding='utf8'))
cy=re.compile('[А-Яа-яӨөҮүЁё]'); tot={}
fs=['index.html','hv2/hv2.js']+['bal/'+x for x in re.findall(r'src="bal/([a-z0-9]+\.js)',open(R+'index.html',encoding='utf8').read())]
for f in fs:
    s=open(R+f,encoding='utf8').read(); s=re.sub(r'/\*[\s\S]*?\*/','',s); s=re.sub(r'(?m)(?:^|\s)//[^\n]*','',s)
    for t in re.split(r"[<>'\"`{}\n\\]",s):
        t=t.strip()
        if 1<len(t)<2000 and cy.search(t): tot.setdefault(t,f)
miss=[t for t in tot if t not in D]
print('strings',len(tot),'missing',len(miss),'done',round(100*(1-len(miss)/len(tot))),'%')
from collections import Counter
print(Counter(tot[t] for t in miss).most_common(12))
