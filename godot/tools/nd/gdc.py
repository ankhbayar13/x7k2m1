# reads the compiled scripts of the user's own game builds back to text
import struct,sys,os,zstandard,math
T='''EMPTY ANNOTATION IDENT LIT < <= > >= == != and or not && || ! & | ~ ^ << >> + - * ** / % = += -= *= **= /= %= <<= >>= &= |= ^= if elif else for while break continue pass return match when as assert await breakpoint class class_name const enum extends func in is namespace preload self signal static super trait var void yield [ ] { } ( ) , ; . .. ... : $ -> _ NL IN DE PI TAU INF NAN VCS ` ? ERR EOF'''.split()
class R:
    def __init__(s,b): s.b=b; s.p=0
    def u(s): v,=struct.unpack_from('<I',s.b,s.p); s.p+=4; return v
    def f(s,c):
        v=struct.unpack_from('<'+c,s.b,s.p)[0]; s.p+=struct.calcsize(c); return v
    def st(s):
        n=s.u(); v=s.b[s.p:s.p+n].decode(); s.p+=n+(-n%4); return v
def fl(v,single=False):
    if v!=v: return 'NAN'
    if v in(math.inf,-math.inf): return 'INF' if v>0 else '-INF'
    r=repr(v)
    return r if ('.' in r or 'e' in r) else r+'.0'
def q(s): return '"'+s.replace('\\','\\\\').replace('"','\\"').replace('\n','\\n').replace('\t','\\t').replace('\r','\\r')+'"'
def var(r):
    h=r.u(); t=h&0xff; w=h&(1<<16)
    if t==0: return 'null'
    if t==1: return 'true' if r.u() else 'false'
    if t==2: return str(r.f('q') if w else r.f('i'))
    if t==3: return fl(r.f('d')) if w else fl(r.f('f'))
    if t==4: return q(r.st())
    if t==21: return '&'+q(r.st())
    if t==22:
        # NodePath new format
        n=r.u()&0x7fffffff; m=r.u(); f=r.u(); a=[r.st() for _ in range(n+m)]
        return '^'+q(('/' if f&1 else '')+'/'.join(a[:n])+''.join(':'+x for x in a[n:]))
    raise Exception('variant %d'%t)
def dec(path):
    b=open(path,'rb').read(); assert b[:4]==b'GDSC'; v,sz=struct.unpack('<II',b[4:12]); c=b[12:]
    if sz: c=zstandard.ZstdDecompressor().decompress(c,max_output_size=sz)
    r=R(c); ni,nc,nl=r.u(),r.u(),r.u()
    if v==100: r.u()
    nt=r.u(); ids=[]
    for _ in range(ni):
        n=r.u(); ids.append(''.join(chr(struct.unpack('<I',bytes(x^0xb6 for x in c[r.p+4*i:r.p+4*i+4]))[0]) for i in range(n))); r.p+=4*n
    cs=[var(r) for _ in range(nc)]
    ln={}; co={}
    for _ in range(nl): a=r.u(); ln[a]=r.u()
    for _ in range(nl): a=r.u(); co[a]=r.u()
    out={}; cur=None; toks=[]
    for i in range(nt):
        if c[r.p]&0x80: x=r.u(); t=x&0x7f; d=x>>8
        else: t=c[r.p]; r.p+=1; d=None
        L=r.u(); n=T[t]; s=ids[d] if n in('IDENT','ANNOTATION') else cs[d] if n=='LIT' else n
        if n=='EOF': continue
        if n in('NL','IN','DE'): continue
        toks.append((n,s))
        if i in ln: cur=(ln[i]); out[cur]=[co[i],[]]
        if cur is None: cur=L; out[cur]=[1,[]]
        out[cur][1].append((n,s))
    return v,ids,out,toks
WORD=set(x for x in T if x.isalpha())
def text(out):
    L=[]; last=0
    for l in sorted(out):
        col,ts=out[l]
        while last+1<l and False: L.append(''); last+=1
        s='\t'*((col-1)//4); p=None
        for n,x in ts:
            sp=False
            if p:
                a,ax=p; w=lambda n:n in('IDENT','LIT','ANNOTATION','_','PI','TAU','INF','NAN') or n.isalpha()
                if w(a) and w(n): sp=True
                elif n in(',',';',':',')',']','.','}'): sp=False
                elif a in(',',';',':'): sp=True
                elif a in('(','[','.','$','~','!','{'): sp=False
                elif n in('(','['): sp= not (a in('IDENT',')',']','LIT','preload','assert','super','self','func','}','ANNOTATION','await'))
                elif n in('{','}'): sp=False
                else: sp=True
                if a==':' and n=='=': sp=False
                if a in('IDENT','ANNOTATION') and n=='.': sp=False
                if a=='LIT' and n=='.' : sp=False
                if a=='-' and un: sp=False
            un= n in('-','+') and (p is None or p[0] in('(','[',',','=','return','{',':','<','>','<=','>=','==','!=','*','/','+','-','and','or','if','else','in','not','+=','-=','*=','/=','%'))
            s+=(' ' if sp else '')+x; p=(n,x)
        L.append(s)
    return '\n'.join(L)+'\n'
if __name__=='__main__':
    for f in sys.argv[2:]:
        v,ids,out,_=dec(f); o=os.path.join(sys.argv[1],os.path.basename(f)[:-1]); open(o,'w').write(text(out)); print(f,'v',v,'lines',len(out))
