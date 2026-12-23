import re,sys,json,base64
import weasyprint, pypdfium2
from PIL import Image
W,H=int(sys.argv[1]),int(sys.argv[2]); out=sys.argv[3]; S=float(sys.argv[4]) if len(sys.argv)>4 else 1
ids=['res','pcard','season','rcol','tasks','lcol','menu','jfeed','tick','zb','tskh','wmk','dayph']
c=open(out+'.css').read(); h=open(out+'.body.html').read()
def cut(i):
    m=re.search(r'<(\w+)[^>]*\bid="%s"'%i,h)
    if not m: return ''
    # balanced tag scan
    t=m.group(1); d=0; p=m.start()
    for k in re.finditer(r'<(/?)%s\b'%t,h[p:]):
        d+= -1 if k.group(1) else 1
        if d==0: e=h.index('>',p+k.end()); return h[p:e+1]
    return h[p:]
body='\n'.join(cut(i) for i in ids)
# css: evaluate media, env
def media(c):
    r=[];i=0
    while True:
        j=c.find('@media',i)
        if j<0: r.append(c[i:]); break
        r.append(c[i:j]); k=c.index('{',j); cond=c[j+6:k]; d=1; e=k+1
        while d: 
            ch=c[e]; d+= (ch=='{')-(ch=='}'); e+=1
        inner=c[k+1:e-1]; ok=True
        for a,b in re.findall(r'\(([\w-]+)\s*(?::\s*([^)]+))?\)',cond):
            b=b.strip(); n=float(re.sub(r'[^\d.]','',b) or 0)
            ok&= {'max-width':lambda:W<=n,'min-width':lambda:W>=n,'max-height':lambda:H<=n,'min-height':lambda:H>=n,'orientation':lambda:(b=='portrait')==(H>W),'prefers-reduced-motion':lambda:False,'hover':lambda:b=='none','pointer':lambda:b=='coarse'}.get(a,lambda:False)()
        if ok and 'print' not in cond: r.append(media(inner))
        i=e
    return ''.join(r)
c=re.sub(r'/\*.*?\*/','',c,flags=re.S); c=media(c)
fx=lambda s:re.sub(r'env\(\s*[\w-]+\s*(?:,\s*([^()]*))?\)',lambda m:(m.group(1) or '0px'),s)
c=fx(c); body=fx(body)
body=re.sub(r'<(/?)button\b',r'<\1xbtn',body)
def ren(m):
    sel=re.sub(r'(?<![\w#.\-\[="])button(?![\w\-])','xbtn',m.group(1)); return sel+'{'
c=re.sub(r'(?<![^{}])([^{}]+)\{',ren,c)
body=re.sub(r'(<xbtn onclick="menuGo[^>]*?background-image:url\(([^)]*)\)[^>]*>)',r'\1<img src="\2" style="position:absolute;left:0;top:0;width:100%;height:100%">',body)
_jw=min(W-4,480); body+='<div style="position:fixed;z-index:4;left:2px;bottom:89px;width:%.1fpx;height:%.2fpx;background:url(http://x/hf/chat2_fr.webp) 0 0/100%% 100%% no-repeat"></div>'%(_jw,_jw*206/1180)  # jf2
bw=(W-8-8)/5
HID=','.join('#'+x for x in ['nope'])
EXTRA='''#rcol xbtn em{width:18px!important}#menu xbtn{height:%.2fpx!important}#hudp{height:106.05px!important}xbtn{box-sizing:border-box;cursor:pointer;text-align:center;font-family:Inter;line-height:normal}#jfeed{width:%.1fpx!important;height:%.1fpx!important}
xbtn[style*="display: none"]:not(#ghbtn):not(#ofbtn):not(#obb){display:none!important}#lcol xbtn{display:none!important}'''%(bw*209/200,min(W-4,480),min(W-4,480)*206/1180)

c=re.sub(r'(?<![\w-])Inter\s*,','',c)
for a,b in [('sans-serif','Liberation Sans'),('Arial','Liberation Sans'),('Helvetica','Liberation Sans'),('system-ui','Inter'),('-apple-system','Inter')]: c=re.sub(r'(?<![\w-])'+a+r'(?![\w-])',b,c)
c=c.replace('image-rendering:pixelated','')
body=re.sub(r'>([^<>]+)<br[^>]*>([^<>]+)<',r'><u style="text-decoration:none;display:block">\1<br>\2</u><',body)
css='@page{size:%dpx %dpx;margin:0;background:none}\n'%(W,H)+c+'\nhtml,body{background:none!important;width:%dpx;height:%dpx}#lcol{display:%s}'%(W,H,'grid')+EXTRA
class UF(weasyprint.urls.URLFetcher):
    def fetch(self,url,headers=None):
        if url.startswith('http://x/'):
            q=url[9:].split('?')[0]; p='/tmp/ref/u/'+q[4:] if q.startswith('__u/') else '/home/claude/x7k2m1/'+q; return weasyprint.urls.URLFetcherResponse(url,open(p,'rb').read(),{'Content-Type':'image/webp'})
        return super().fetch(url,headers)
fetch=UF()
from PIL import ImageFont
_f=ImageFont.truetype('/usr/share/fonts/opentype/inter/Inter-Bold.otf',1050)
tx=re.findall(r'<div class="rv[^>]*>\s*<span[^>]*>([^<]*)</span>',cut('res')); av=W-12-48-32; k=1.0; tw=[_f.getlength(t)/100 for t in tx]
for _ in range(4):
    tot=sum((20+t)*k for t in tw)+len(tw)*(1+k)
    if tot<=av+0.5: break
    k=max(0.62,k*av/tot*0.98); k=round(k,3)
print('k',k)
css+='#res{--k:%.3f!important}'%k+''.join('#res .rc:nth-child(%d){width:%.2fpx!important}'%(i+1,(20+t)*k+.05) for i,t in enumerate(tw))
body=re.sub(r'(<div id="res" style=")[^"]*',r'\1--k:%.3f'%k,body)
doc=weasyprint.HTML(string='<!doctype html><html><head><meta charset=utf-8><style>'+css+'</style></head><body class="'+open(out+'.cls').read()+'">'+body+'</body></html>',base_url='http://x/',url_fetcher=fetch,media_type='screen').render()
doc.write_pdf(out+'.pdf'); print('pages',len(doc.pages))
R=[]
def walk(b,d=0):
    e=getattr(b,'element',None)
    if e is not None and hasattr(b,'position_x'):
        try: R.append(dict(d=d,tag=b.element_tag,id=e.get('id'),cls=e.get('class'),lx=e.get('data-lx'),x=round(b.border_box_x(),2),y=round(b.border_box_y(),2),w=round(b.border_width(),2),h=round(b.border_height(),2),fs=float(b.style['font_size']),fw=str(b.style['font_weight']),t=getattr(b,'text',None),src=e.get('src')))
        except Exception: pass
    for q in getattr(b,'children',[]) or []: walk(q,d+1)
walk(doc.pages[0]._page_box); json.dump(R,open(out+'.json','w'),ensure_ascii=False)
pg=pypdfium2.PdfDocument(out+'.pdf')[0]; im=pg.render(scale=S*96/72,fill_color=(0,0,0,0)).to_pil().convert('RGBA'); im.save(out+'.png'); print(im.size)

import os
if os.path.exists(out+'.cv.png'):
    bg=Image.open(out+'.cv.png').convert('RGBA'); bg.alpha_composite(im.crop((0,0)+bg.size)); bg.convert('RGB').save(out+'c.png')
