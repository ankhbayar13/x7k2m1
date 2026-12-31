# Холбоосны хуудсыг угсарна (web.sh дуудна). Тоглоом өөрчлөгдөөгүй бол ганцаараа хангалттай:
#   python3 tools/page.py гаралтын_хавтас кинотой_хавтас pck_хэмжээ wasm_хэмжээ
# Хавтсанд engine.wasm.gz.b64.txt, game.pck.gz.b64.txt байхгүй бол 5, 6-р утгаар хэмжээг нь өгнө
import sys, os, json, base64, shutil, urllib.parse as U
here = os.path.dirname(os.path.abspath(__file__)); O, K, pck, wasm = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
size = lambda i, n: int(sys.argv[i]) if len(sys.argv) > i else os.path.getsize(f'{O}/{n}')
for f in ('kino.mp4', 'kino.jpg', 'ner.jpg', 'ner.mp4', 'manan_oir.webp', 'manan_hol.webp', 'thumb.jpg'):
    if os.path.abspath(O) != os.path.abspath(K): shutil.copy(f'{K}/{f}', f'{O}/{f}')
def plate(a, b, rim='#ffd368'):   # логоны туузтай ижил булантай самбар
    o = 'M22 3H298L303 16Q305 24 317 27L309 40L317 53Q305 56 303 64L298 77H22L17 64Q15 56 3 53L11 40L3 27Q15 24 17 16Z'
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 320 80" preserveAspectRatio="none"><defs><linearGradient id="g" x2="0" y2="1"><stop stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient></defs><path d="{o}" fill="url(#g)" stroke="#2a0d08" stroke-width="6" stroke-linejoin="round"/><path d="{o}" fill="none" stroke="{rim}" stroke-width="3.4" stroke-linejoin="round"/><path d="M30 10H290M30 70H290" stroke="{rim}" stroke-width="1.2" opacity=".6"/></svg>'''
play = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><circle cx="50" cy="50" r="46" fill="#7d1015" stroke="#ffd368" stroke-width="5"/><path d="M40 29L73 50L40 71Z" fill="#ffe08a"/></svg>'
uri = lambda s: 'data:image/svg+xml,' + U.quote(s, safe="=:/ ,;'()")
font = f"@font-face{{font-family:Ner;font-display:block;src:url(data:font/woff2;base64,{base64.b64encode(open(f'{here}/../web/ner.woff2', 'rb').read()).decode()}) format('woff2')}}"
# дуу: mp3-ууд төслийн хавтаст (repo нийтэд нээлттэй), тоо нь web/duu/duu.json (tools/build_eleven.py). index.js: тоглоомын цаг, зургийн дараалал хоёрыг л хуудас барьж чадахаар нэрийг нь сольно
W = f'{here}/../web'
DUU = os.environ.get('JANGAR_DUU', '/mnt/project-files/jangar/duu_web')
for f in ['duu.mp3'] + [q[0] for q in json.load(open(f'{W}/duu/duu.json'))['loops'].values()]: shutil.copy(f'{DUU}/{f}', f'{O}/{f}')
V = sorted(f[:-4] for f in os.listdir(f'{DUU}/yaria') if f.endswith('.mp3')) if os.path.isdir(f'{DUU}/yaria') else []   # дүрүүдийн яриа (yaria.gd, tools/build_yaria_duu.py)
if V: os.makedirs(f'{O}/yaria', exist_ok=True)
else: print('duu_web/yaria алга: яриа дуугүй гарна')
for f in V: shutil.copy(f'{DUU}/yaria/{f}.mp3', f'{O}/yaria/{f}.mp3')
if os.path.exists(f'{O}/index.js'):
    j = open(f'{O}/index.js').read(); old, new = 'if(typeof requestAnimationFrame=="function"){requestAnimationFrame(func);return}', 'jangarRaf(func);return;'
    if 'jangarRaf' not in j:
        assert j.count(old) == 1 and j.count('_emscripten_get_now=()=>performance.now()') == 1, 'index.js changed'
        open(f'{O}/index.js', 'w').write(j.replace(old, new).replace('_emscripten_get_now=()=>performance.now()', '_emscripten_get_now=()=>jangarNow()'))
t = open(f'{W}/index.html').read().replace('@JANGAR@', open(f'{W}/jangar.js').read().rstrip().replace('@DUU@', open(f'{W}/duu/duu.json').read().strip()).replace('@YARIA@', json.dumps(V)))
w, g = 'engine.wasm.gz.b64.txt', 'game.pck.gz.b64.txt'
for a, b in {'@FONT@': font, '@RED@': uri(plate('#b3202a', '#6d0d14')), '@BLUE@': uri(plate('#1f4c86', '#10264c')), '@PLAY@': uri(play), '@KINO@': str(os.path.getsize(f'{O}/kino.mp4')),
             '@FILES@': f"{{ 'index.wasm': ['{w}', {size(6, w)}], 'index.pck': ['{g}', {size(5, g)}] }}", '@SIZES@': f"{{ 'index.pck': {pck}, 'index.wasm': {wasm} }}"}.items(): t = t.replace(a, b)
open(f'{O}/index.html', 'w').write(t); print('index.html', len(t))
