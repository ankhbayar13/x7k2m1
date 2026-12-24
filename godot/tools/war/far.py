# far.py <units dir> <tris infantry,archer,cavalry>: makes <kind>_far.bin, a much lighter body for soldiers seen from afar (and for their shadows)
import sys,heapq,numpy as np
D=sys.argv[1]; T=dict(zip(('infantry','archer','cavalry'),map(int,sys.argv[2].split(','))))
for kind,goal in T.items():
    b=open(f'{D}/{kind}_lod.bin','rb').read(); nv,nt=np.frombuffer(b,'<u4',2); o=8
    P=np.frombuffer(b,'<f4',nv*3,o).reshape(-1,3).astype(float); o+=nv*12
    C=np.frombuffer(b,'<f4',nv*4,o).reshape(-1,4).copy(); o+=nv*16
    B=np.frombuffer(b,'<f4',nv,o).copy(); o+=nv*4; F=np.frombuffer(b,'<u4',nt*3,o).reshape(-1,3)
    key={}; W=np.zeros(nv,int); pos=[]; bone=[]
    for i in range(nv):
        k=(*np.round(P[i],3),B[i])
        if k not in key: key[k]=len(pos); pos.append(P[i]); bone.append(B[i])
        W[i]=key[k]
    pos=np.array(pos); n=len(pos); faces=[list(W[f]) for f in F]; fc=[C[f].mean(0) for f in F]; alive=[len(set(f))==3 for f in faces]
    Q=np.zeros((n,4,4)); vf=[set() for _ in range(n)]
    def nrm(f): a,b_,c=pos[f]; m=np.cross(b_-a,c-a); return m
    for i,f in enumerate(faces):
        if not alive[i]: continue
        m=nrm(f); l=np.linalg.norm(m)
        if l<1e-12: alive[i]=False; continue
        q=np.append(m/l,-np.dot(m/l,pos[f[0]])); K=np.outer(q,q)*l
        for v in f: Q[v]+=K; vf[v].add(i)
    # open borders keep their outline
    ec={}
    for i,f in enumerate(faces):
        if alive[i]:
            for a,b_ in ((0,1),(1,2),(2,0)): ec.setdefault(tuple(sorted((f[a],f[b_]))),[]).append(i)
    for (a,b_),fs in ec.items():
        if len(fs)==1:
            m=nrm(faces[fs[0]]); e=pos[b_]-pos[a]; c=np.cross(e,m); l=np.linalg.norm(c)
            if l>0: q=np.append(c/l,-np.dot(c/l,pos[a])); K=np.outer(q,q)*np.dot(e,e)*2; Q[a]+=K; Q[b_]+=K
    ver=[0]*n; H=[]; colv=[np.mean([fc[i] for i in vf[v]],0) if vf[v] else np.zeros(4) for v in range(n)]
    def push(a,b_):
        for u,v in ((a,b_),(b_,a)):  # u goes into v
            p=np.append(pos[v],1); c=p@(Q[u]+Q[v])@p + (0.004 if bone[u]!=bone[v] else 0)+0.0015*np.abs(colv[u]-colv[v]).sum()*np.dot(pos[u]-pos[v],pos[u]-pos[v])+1e-5*np.dot(pos[u]-pos[v],pos[u]-pos[v]); heapq.heappush(H,(c,u,v,ver[u],ver[v]))
    for a,b_ in ec: push(a,b_)
    left=sum(alive); dead=[False]*n
    while left>goal and H:
        c,u,v,x,y=heapq.heappop(H)
        if dead[u] or dead[v] or ver[u]!=x or ver[v]!=y: continue
        bad=False
        for i in vf[u]:
            f=faces[i]
            if v in f: continue
            g=[v if q==u else q for q in f]; m0=nrm(f); m1=nrm(g)
            if np.dot(m0,m1)<0.1*np.linalg.norm(m0)*np.linalg.norm(m1): bad=True;break
        if bad: continue
        for i in list(vf[u]):
            f=faces[i]
            if v in f:
                alive[i]=False; left-=1
                for q in f: vf[q].discard(i)
            else: faces[i]=[v if q==u else q for q in f]; vf[v].add(i)
        Q[v]+=Q[u]; dead[u]=True; ver[v]+=1
        for q in {q for i in vf[v] for q in faces[i]}-{v}: push(v,q)
    vx={}; V=[]; I=[]
    for i,f in enumerate(faces):
        if not alive[i]: continue
        for q in f:
            k=(q,tuple(np.round(fc[i],2)))
            if k not in vx: vx[k]=len(V); V.append((pos[q],fc[i],bone[q]))
            I.append(vx[k])
    out=np.array([len(V),len(I)//3],'<u4').tobytes()+np.array([v[0] for v in V],'<f4').tobytes()+np.array([v[1] for v in V],'<f4').tobytes()+np.array([v[2] for v in V],'<f4').tobytes()+np.array(I,'<u4').tobytes()
    open(f'{D}/{kind}_far.bin','wb').write(out); print(kind,'lod',nv,nt,'far',len(V),len(I)//3)
