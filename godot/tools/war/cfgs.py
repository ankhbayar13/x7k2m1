import json,re
s=open('/tmp/war/src/main.gd').read(); d=re.search(r'const DEMO_CFG:= "(.*)"\n',s).group(1).replace('\\"','"'); d=json.loads(d); d['cat'].pop('tr',0)
json.dump(d,open('/tmp/god/war/siege.json','w'))
f=json.loads(json.dumps(d)); f['siege']=None; f['enemy']='Мэргид'; json.dump(f,open('/tmp/god/war/field.json','w'))
b=json.loads(json.dumps(f))
for k in b['my']: b['my'][k]*=3; b['st']['my'][k]['n']*=3
for k in b['en']: b['en'][k]*=6; b['st']['en'][k]['n']*=6
b['map']=1; json.dump(b,open('/tmp/god/war/big.json','w'))
