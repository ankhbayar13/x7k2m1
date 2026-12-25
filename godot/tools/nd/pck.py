# reads and writes Godot 4.5 packs (format 3)
import struct,hashlib,gzip,os,sys
def load(p):
    b=open(p,'rb').read(); b=gzip.decompress(b) if b[:2]==b'\x1f\x8b' else b; assert b[:4]==b'GDPC'
    ver,ma,mi,pa,fl=struct.unpack('<5I',b[4:24]); fb,q=struct.unpack('<QQ',b[24:40]); assert ver==3
    n,=struct.unpack('<I',b[q:q+4]); q+=4; o={}
    for _ in range(n):
        l,=struct.unpack('<I',b[q:q+4]); q+=4; k=b[q:q+l].rstrip(b'\0').decode(); q+=l; a,s=struct.unpack('<QQ',b[q:q+16]); q+=36; v=b[fb+a:fb+a+s]
        assert hashlib.md5(v).digest()==b[q-20:q-4],k; o[k.replace('res://','')]=v
    return (ver,ma,mi,pa,fl),o
def save(p,d):
    H=112; bl=bytearray(); E=[]
    for k in sorted(d): bl+=b'\0'*(-len(bl)%32); E.append((k,len(bl),d[k])); bl+=d[k]
    bl+=b'\0'*(-len(bl)%32); h=b'GDPC'+struct.pack('<5I',3,4,5,1,2)+struct.pack('<QQ',H,H+len(bl)); h+=b'\0'*(H-len(h)); t=struct.pack('<I',len(E))
    for k,a,v in E: n=k.encode(); n+=b'\0'*(-len(n)%4); t+=struct.pack('<I',len(n))+n+struct.pack('<QQ',a,len(v))+hashlib.md5(v).digest()+struct.pack('<I',0)
    open(p,'wb').write(h+bytes(bl)+t)
