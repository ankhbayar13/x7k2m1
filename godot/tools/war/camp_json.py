import json
o=json.load(open('/tmp/god/war/camp_raw.json')); fr=json.load(open('/tmp/god/cdata/fr.json')); f1=lambda k:k
SK={}
for h,L in o['sk'].items():
    SK[h]=[{'n':k['n'],'k':k['k'],**{a:b for a,b in k['sp'].items() if a!='f'},'fx':[[x[0].replace('hfx_',''),x[1]]+x[2:] for x in k['sp'].get('f',[])]} for k in L]
KIT={h:[{'n':a,'k':('heal' if ('heal' in s or 'rv' in s or 'cl' in s) else 'guard' if 'arm' in s else 'rally'),**{x:y for x,y in s.items() if x!='f'},'fx':[y for y in s['f']]} for a,s in L] for h,L in o['kit'].items()}
C=o['C']
J={'C':C,'need':o['need'],'needh':o['needh'],'rw':o['rw'],'sn':o['sn'],'boss':o['boss'],'sk':SK,'kit':KIT,'rkh':o['rkh'],'rka':o['rka'],'el':o['el'],'cls':o['cls'],'en':o['en'],'fr':fr['f'],'fx':fr['fx'],'fxd':fr['fxd']}
J['hk']=json.loads(open('/tmp/god/war/hsk.txt').read().split('\n')[0]); json.dump(J,open('/tmp/god/cdata/camp.json','w'),ensure_ascii=False,separators=(',',':')); print(len(json.dumps(J))); print(SK['chinggis'][0],SK['shigi'][0]); print(set(x[0] for L in SK.values() for k in L for x in k['fx'] if x[0] not in fr['fx']))
