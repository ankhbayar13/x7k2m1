import json
W=json.load(open('/tmp/god/win.json')); K=list(W['bld']); A=['honi','yamaa','uher','aduu','temee']
ex=['ger5','tarialan2','tarialan3','tarialan4','tarialan5','modcex2','modcex3','modcex4','modcex5','khk','lsm','hsm','quarry']
def st(n,L,an,tt,res,pl,extra={}):
    b={k:0 for k in K}
    for k in K:
        if k in ex: continue
        b[k]=min(L,25)
    b.update(extra); return dict(n=n,bld=b,an=dict(zip(A,an)),tt=tt,res=res,pl=pl)
z=lambda *a:list(a)+[0]*(10-len(a))
R=lambda v,g:dict(meat=v,milk=v,wool=v,grain=v,wood=v,stone=v,gold=g,alt=100,aaruul=0,esgii=0,airag=0,tos=0,buuz=0)
S=[]
b={k:0 for k in K}; b['ger']=1; S.append(dict(n='shine',bld=b,an=dict(zip(A,[3,0,0,0,0])),tt=dict(t_spr=z(),t_arc=z(),t_cav=z()),res=dict(R(150,600),stone=0,alt=20),pl=1))
S.append(st('L3',3,[8,4,2,0,0],dict(t_spr=z(30),t_arc=z(10),t_cav=z()),R(3000,2000),4,{k:0 for k in ['ger3','ger4','smith','school','healer','temple','orders','esgii','suvarga','naadamring','hushuu']}))
d={k:W['bld'][k]['lv'] for k in K}; S.append(dict(n='turshilt',bld=d,an=W['animals'],tt=dict(t_spr=z(260),t_arc=z(190),t_cav=z(210)),res=R(12000,49160),pl=18))
S.append(st('L9',9,[40,30,20,20,10],dict(t_spr=z(400,200,100),t_arc=z(300,100,50,20),t_cav=z(300,100,50,40)),R(60000,90000),20,{'tarialan2':9,'modcex2':9}))
S.append(st('L16',16,[60,50,40,40,30],dict(t_spr=z(0,500,400,300,200),t_arc=z(0,300,200,100,100,50),t_cav=z(0,300,200,100,100,80)),dict(R(150000,900000),aaruul=300),32,{'tarialan2':16,'tarialan3':16,'modcex2':16,'modcex3':16,'ger5':16}))
S.append(st('L25',25,[90,90,90,90,90],dict(t_spr=z(0,0,0,0,900,900,600,300,200,100),t_arc=z(0,0,0,0,900,600,300,200,100),t_cav=z(0,0,0,0,900,600,300,200,100,50)),R(400000,9e6),50,{**{f'tarialan{i}':25 for i in range(2,6)},**{f'modcex{i}':25 for i in range(2,6)},'ger5':25}))
json.dump(S,open('/tmp/cmp/states.json','w'))
