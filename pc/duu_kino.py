# Дуу, кино, хэрэглэгчийн зургийг компьютерын хувилбарт бэлдэнэ (build.sh дуудна). Repo нийтэд нээлттэй тул зөвхөн түр төсөл, zip-д орно, git-д ордоггүй.
#   python3 duu_kino.py төслийн_хавтас киноны_хавтас дууны_хавтас ярианы_хавтас        (ffmpeg: libtheora, libvorbis)
# duu.mp3-ийг нэг нэгээр нь хэрчиж ogg болгоно (web/jangar.js хөтөч дээр хэрчдэг); хөгжим, орчны дууны давтах цэгүүд duu.json-ийнх
import sys, os, re, json, shutil, subprocess
O, K, D, Y = sys.argv[1:5]; here = os.path.dirname(os.path.abspath(__file__)); G = f'{here}/../game'
def ff(*a): subprocess.run(['ffmpeg', '-v', 'error', '-y', *map(str, a)], check=True)
def old(o, *src): return not os.path.exists(o) or any(os.path.getmtime(s) > os.path.getmtime(o) for s in src)
for d in ('duu', 'yaria', 'kino'): os.makedirs(f'{O}/pc/{d}', exist_ok=True)
J = json.load(open(f'{G}/web/duu/duu.json')); n = 0
for k, (at, s, v) in J['sfx'].items():
    o = f'{O}/pc/duu/{k}.ogg'
    if old(o, f'{D}/duu.mp3'): ff('-i', f'{D}/duu.mp3', '-ss', at, '-t', s, '-af', f'afade=t=out:st={max(0, s - .03):.3f}:d=0.03', '-ac', 1, '-ar', 44100, '-c:a', 'libvorbis', '-q:a', 5, o); n += 1
for k, m in J['loops'].items():
    o = f'{O}/pc/duu/~{k}.ogg'
    if old(o, f'{D}/{m[0]}'): ff('-i', f'{D}/{m[0]}', '-t', m[2], '-ar', 44100, '-c:a', 'libvorbis', '-q:a', 5, o); n += 1
shutil.copy(f'{G}/web/duu/duu.json', f'{O}/pc/duu/duu.json')
# яриа: yaria.gd LINE. Файл нь duu_web/yaria/b1_01.mp3, эсвэл төслийн yaria_duu_12-31/heseg1/zaigui/yaria_027_*.mp3 (b1_NN = 26 + NN-р мөр)
for q in sorted(set(re.findall(r'"(b\d+_\d+)"', open(f'{G}/yaria.gd').read()))):
    src = f'{D}/yaria/{q}.mp3'
    if not os.path.exists(src):
        c = [f for f in (os.listdir(Y) if os.path.isdir(Y) else []) if q.startswith('b1_') and f.startswith(f'yaria_{26 + int(q[3:]):03d}_')]; src = f'{Y}/{c[0]}' if c else ''
    if not src: print('яриа алга:', q); continue
    o = f'{O}/pc/yaria/{q}.ogg'
    if old(o, src): ff('-i', src, '-ac', 1, '-ar', 44100, '-c:a', 'libvorbis', '-q:a', 6, o); n += 1
for i in 1, 2, 3: shutil.copy(f'{K}/togsgol_{i}.webp', f'{O}/env/ger{i}.bin')
for i in 0, 1, 2: shutil.copy(f'{K}/tsonh_{i}.webp', f'{O}/env/tsonh{i}.bin')
shutil.copy(f'{K}/yaria.webp', f'{O}/env/yaria.bin')
for f in ('ner.jpg', 'kino.jpg', 'manan_oir.webp', 'manan_hol.webp'):
    if old(f'{O}/pc/kino/{f}', f'{K}/{f}'): shutil.copy(f'{K}/{f}', f'{O}/pc/kino/{f}')
if old(f'{O}/pc/kino/kino.ogv', f'{K}/kino.mp4'): ff('-i', f'{K}/kino.mp4', '-c:v', 'libtheora', '-q:v', 9, '-g', 30, '-c:a', 'libvorbis', '-q:a', 6, f'{O}/pc/kino/kino.ogv'); n += 1
if old(f'{O}/pc/kino/ner.ogv', f'{K}/ner.mp4'): ff('-i', f'{K}/ner.mp4', '-an', '-c:v', 'libtheora', '-q:v', 10, '-g', 15, f'{O}/pc/kino/ner.ogv'); n += 1
# «Өрхөө тат» олс, товчны самбар, үсэг: web/-ээс
t = open(f'{G}/web/index.html').read(); i = t.index('<svg viewBox="0 0 40 412"'); s = t[i:t.index('</svg>', i) + 6].replace('<svg ', '<svg xmlns="http://www.w3.org/2000/svg" width="120" height="1236" ').replace(' aria-hidden="true"', '')
open(f'{O}/pc/kino/ols.svg', 'w').write(s)
def plate(a, b): return f'<svg xmlns="http://www.w3.org/2000/svg" width="960" height="240" viewBox="0 0 320 80"><defs><linearGradient id="g" x2="0" y2="1"><stop stop-color="{a}"/><stop offset="1" stop-color="{b}"/></linearGradient></defs><path d="M22 3H298L303 16Q305 24 317 27L309 40L317 53Q305 56 303 64L298 77H22L17 64Q15 56 3 53L11 40L3 27Q15 24 17 16Z" fill="url(#g)" stroke="#ffd368" stroke-width="3" stroke-linejoin="round"/></svg>'
open(f'{O}/pc/kino/ulaan.svg', 'w').write(plate('#b3202a', '#6d0d14')); open(f'{O}/pc/kino/huh.svg', 'w').write(plate('#1f4c86', '#10264c'))
shutil.copy(f'{G}/web/ner.woff2', f'{O}/pc/kino/ner.woff2'); print('дуу, кино:', n, 'шинэ')
