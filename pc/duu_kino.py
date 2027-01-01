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
    if old(o, f'{D}/duu.mp3', __file__): ff('-i', f'{D}/duu.mp3', '-af', f'atrim=start={at}:duration={s},asetpts=PTS-STARTPTS,afade=t=out:st={max(0, s - .03):.3f}:d=0.03', '-ac', 1, '-ar', 44100, '-c:a', 'libvorbis', '-q:a', 5, o); n += 1
for k, m in J['loops'].items():
    o = f'{O}/pc/duu/~{k}.ogg'
    if old(o, f'{D}/{m[0]}'): ff('-i', f'{D}/{m[0]}', '-t', m[2], '-ar', 44100, '-c:a', 'libvorbis', '-q:a', 5, o); n += 1
shutil.copy(f'{G}/web/duu/duu.json', f'{O}/pc/duu/duu.json')
# яриа: yaria.gd LINE. Файл нь duu_web/yaria/нэр.mp3; алга бол төслийн yaria_duu_12-31/heseg1/zaigui/-аас (b1_NN = 26 + NN-р мөр)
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
if os.path.exists(f'{K}/tovch.webp'): shutil.copy(f'{K}/tovch.webp', f'{O}/env/tovch.bin')   # товчны дүрс (game/tools/build_tovch.py)
if os.path.exists(f'{K}/huree.webp'): shutil.copy(f'{K}/huree.webp', f'{O}/env/huree.bin')   # Жангарын зургийн хүрээ (game/tools/build_huree.py)
for f in ['kino.jpg', 'nuur.jpg', 'logo.webp'] + sorted(x for x in os.listdir(K) if x.startswith('t_')):   # нэрийн дэлгэц: game/tools/ner_zurag.py
    if old(f'{O}/pc/kino/{f}', f'{K}/{f}'): shutil.copy(f'{K}/{f}', f'{O}/pc/kino/{f}'); n += 1
    q = f'{O}/pc/kino/{f}.import'
    if f != 'kino.jpg' and not os.path.exists(q): open(q, 'w').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=0\nmipmaps/generate=true\n')   # жижиг цонхонд бичиг, хээ нь сэвсийхгүй
if old(f'{O}/pc/kino/kino.ogv', f'{K}/kino.mp4'): ff('-i', f'{K}/kino.mp4', '-c:v', 'libtheora', '-q:v', 9, '-g', 30, '-c:a', 'libvorbis', '-q:a', 6, f'{O}/pc/kino/kino.ogv'); n += 1
# «Өрхөө тат» олс, үсэг: web/-ээс
t = open(f'{G}/web/index.html').read(); i = t.index('<svg viewBox="0 0 40 412"'); s = t[i:t.index('</svg>', i) + 6].replace('<svg ', '<svg xmlns="http://www.w3.org/2000/svg" width="120" height="1236" ').replace(' aria-hidden="true"', '')
open(f'{O}/pc/kino/ols.svg', 'w').write(s)
shutil.copy(f'{G}/web/ner.woff2', f'{O}/pc/kino/ner.woff2'); print('дуу, кино:', n, 'шинэ')
