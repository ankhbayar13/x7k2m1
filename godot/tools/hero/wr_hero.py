# draws a saved window: wr.py W H name scale [keep-id-regex]
import re,sys,json,os
import weasyprint, pypdfium2
W,H=int(sys.argv[1]),int(sys.argv[2]); n=sys.argv[3]; S=float(sys.argv[4]); D=sys.argv[5] if len(sys.argv)>5 else 'w'
NOW=set((os.environ.get('NOW') or '').split(','))
def NW(a):
    k=re.search(r'class="([^"]*)"',a); return not (k and set(k.group(1).split())&NOW)
c=open(D+'/all.css').read(); h=open(f'{D}/{n}.html').read()
def media(c):
    r=[];i=0
    while True:
        j=c.find('@media',i)
        if j<0: r.append(c[i:]); break
        r.append(c[i:j]); k=c.index('{',j); cond=c[j+6:k]; d=1; e=k+1
        while d: ch=c[e]; d+=(ch=='{')-(ch=='}'); e+=1
        ok=True
        for a,b in re.findall(r'\(([\w-]+)\s*(?::\s*([^)]+))?\)',cond):
            b=b.strip(); v=float(re.sub(r'[^\d.]','',b) or 0)
            ok&={'max-width':lambda:W<=v,'min-width':lambda:W>=v,'max-height':lambda:H<=v,'min-height':lambda:H>=v,'orientation':lambda:(b=='portrait')==(H>W),'hover':lambda:b=='none','pointer':lambda:b=='coarse'}.get(a,lambda:False)()
        if ok and 'print' not in cond: r.append(media(c[k+1:e-1]))
        i=e
    return ''.join(r)
c=re.sub(r'/\*.*?\*/','',c,flags=re.S); c=media(c)
fx=lambda s:re.sub(r'env\(\s*[\w-]+\s*(?:,\s*([^()]*))?\)',lambda m:(m.group(1) or '0px'),s)
c=fx(c).replace('dvh','vh'); h=fx(h).replace('dvh','vh')
h=re.sub(r'<button\b([^>]*)>(.*?)</button>',lambda m:'<xbtn%s><u class=zbi>%s</u></xbtn>'%(m.group(1),m.group(2)) if NW(m.group(1)) else '<xbtn%s>%s</xbtn>'%(m.group(1),m.group(2)),h,flags=re.S)
c=re.sub(r'(?<![^{}])([^{}]+)\{',lambda m:re.sub(r'(?<![\w#.\-\[="])button(?![\w\-])','xbtn',m.group(1))+'{',c)
c=re.sub(r'(?<![\w-])Inter\s*,','',c)
def ff(c):
    for a,b in [('sans-serif','Liberation Sans'),('Arial','Liberation Sans'),('Helvetica','Liberation Sans'),('system-ui','Inter'),('-apple-system','Inter')]: c=re.sub(r'(?<![\w-])'+a+r'(?![\w-])',b,c)
    return c
c=ff(c).replace('image-rendering:pixelated','')
css='@page{size:%dpx %dpx;margin:0;background:none}\n'%(W,H)+'xbtn{display:inline-flex;align-items:center;justify-content:center}.zbi{text-decoration:none;display:block;flex:none;max-width:100%}\n'+c+'\nhtml,body{background:#2b1d12!important;width:%dpx;height:%dpx}xbtn{box-sizing:border-box;text-align:center;font-family:Inter;line-height:normal}#modal{display:block!important}#modal .box{position:absolute!important}html body .brh .rmn xbtn.rb{width:120px!important}html body .brh xbtn.rb{display:block!important;text-align:center!important;line-height:38px!important;white-space:nowrap}.brh .zbi{display:inline!important}.brh .rtb xbtn{display:block!important;line-height:42px!important}html body xbtn.khr,html body xbtn.whr,html body #kmup{display:flex!important;align-items:center;justify-content:center}#kmup{position:absolute!important}'%(W,H)
import weasyprint.formatting_structure.boxes as _b
_b.Box.position_x=0; _b.Box.position_y=0
class UF(weasyprint.urls.URLFetcher):
    def fetch(self,url,headers=None):
        if url.startswith('http://x/'):
            q=url[9:].split('?')[0]; p='/tmp/ref/u/'+q[4:] if q.startswith('__u/') else '/home/claude/x7k2m1/'+q; return weasyprint.urls.URLFetcherResponse(url,open(p,'rb').read(),{'Content-Type':'image/webp'})
        raise ValueError('no '+url[:60])
doc=weasyprint.HTML(string='<!doctype html><html><head><meta charset=utf-8><style>'+css+'</style></head><body class="'+open(f'{D}/{n}.cls').read()+'">'+h+'</body></html>',base_url='http://x/',url_fetcher=UF(),media_type='screen').render()
R=[]
def walk(b,d=0):
  try:
    e=getattr(b,'element',None)
    if e is not None and hasattr(b,'border_box_x'):
        try:
            s=b.style; R.append(dict(d=d,tag=b.element_tag,id=e.get('id'),cls=e.get('class'),x=round(b.border_box_x(),1),y=round(b.border_box_y(),1),w=round(b.border_width(),1),h=round(b.border_height(),1),fs=round(float(s['font_size']),2),fw=str(s['font_weight']),ff=s['font_family'][0],col=str(s['color']),t=getattr(b,'text',None),src=e.get('src'),bg=[str(q)[:90] for q in s['background_image'] if q[0]!='none']))
        except Exception as x: pass
  except Exception as x: print('walk',x)
  for q in getattr(b,'children',[]) or []: walk(q,d+1)
walk(doc.pages[0]._page_box); json.dump(R,open(f'{D}/{n}.json','w'),ensure_ascii=False)
doc.write_pdf(f'{D}/{n}.pdf'); pypdfium2.PdfDocument(f'{D}/{n}.pdf')[0].render(scale=S*96/72).to_pil().convert('RGB').save(f'{D}/{n}.png'); print(n,len(doc.pages),len(R))
