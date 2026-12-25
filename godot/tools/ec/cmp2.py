import json
o=json.load(open('/tmp/cmp/old2.json')); a=json.load(open('/tmp/cmp/app2.json')); n=b=0
from collections import Counter
C=Counter(); B=Counter()
for k in a:
    A=[a[k]['mul']]+a[k]['r']; O=[o[k]['mul']]+o[k]['r']; g=k.split()[0]
    for i,(x,y) in enumerate(zip(A,O)):
        n+=1; C[g]+=1
        if abs(x-y)>1e-6: B[g]+=1; b+=1; (b<25) and print(k,i,'app',round(x,4),'old',round(y,4))
print(n,'numbers',b,'differ',dict(C),dict(B))
