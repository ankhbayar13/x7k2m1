# Тоглолтын бичгийн алтан үсэг, хүрээгүй товчны хээ (bichees.gd уншина): env/useg.bin (хэмжээс), env/useg_<хэмжээ>_<a|t|s>.bin (зураг: a алтан, t цайвар: өнгөөр будна, s зөөлөн сүүдэр), env/hee.bin
#   python3 tools/build_useg.py Alegreya.ttf        (pillow+raqm, numpy, fonttools). Alegreya Bold, OFL (web/Alegreya-OFL.txt), хувьсах жинтэй эх файл
# Үсэг бүрийг өнгөний шилжилттэй нь урьдчилж зурна: утсанд шэйдэргүй, нэг бичвэр хоёр дуудлага.
import sys, os, io, json
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
H = os.path.dirname(os.path.abspath(__file__)); E = f'{H}/../env'; T = sys.argv[1]
CH = ''.join(map(chr, range(0x410, 0x450))) + 'ЁёӨөҮү' + ''.join(map(chr, range(0x21, 0x7f))) + '«»„“”‘’…–—№°×•'
def webp(im, p): im.save(p, 'WEBP', lossless=True, method=6, exact=False)
info = {}; K = {'features': ['lnum']}
for S in (20, 36, 56):
    Q = 4; F = ImageFont.truetype(T, S * Q, layout_engine=ImageFont.Layout.RAQM); F.set_variation_by_axes([700]); pad = round(S * .26); asc, desc = F.getmetrics(); G = {}; W = 1024 if S == 56 else (512 if S == 36 else 256); x = y = 2; row = 0; cells = []
    ad = lambda s: F.getlength(s, **K) / Q
    for c in CH:
        b = F.getbbox(c, anchor='ls', **K); l, t, r, d = [v / Q for v in b]; x0 = int(np.floor(l)) - pad; y0 = int(np.floor(t)) - pad; w = int(np.ceil(r)) + pad - x0; h = int(np.ceil(d)) + pad - y0
        if x + w + 2 > W: x = 2; y += row + 2; row = 0
        cells.append((c, x, y, x0, y0, w, h)); G[ord(c)] = [round(ad(c), 3), x0, y0, w, h, x, y]; x += w + 2; row = max(row, h)
    hh = y + row + 2; hh = (hh + 3) // 4 * 4; al = np.zeros((hh, W)); sh = np.zeros((hh, W)); gy = np.zeros((hh, W))
    for c, x, y, x0, y0, w, h in cells:
        m = Image.new('L', (w * Q, h * Q)); ImageDraw.Draw(m).text((-x0 * Q, -y0 * Q), c, font=F, fill=255, anchor='ls', **K); s = m.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(S * Q * .065))
        al[y:y + h, x:x + w] = np.asarray(m.resize((w, h), Image.BOX)); sh[y:y + h, x:x + w] = np.minimum(255, np.asarray(s.resize((w, h), Image.BOX)).astype(float) * 1.9) * (230 / 255); gy[y:y + h, x:x + w] = np.clip((np.arange(h) + .5 + y0 + S * .68) / (S * .68), 0, 1)[:, None]
    def img(a, b, alpha): o = np.zeros((hh, W, 4), np.uint8); o[..., :3] = np.array(a) * (1 - gy[..., None]) + np.array(b) * gy[..., None]; o[..., 3] = alpha; return Image.fromarray(o, 'RGBA')
    for n, im in (('a', img((255, 247, 214), (250, 204, 112), al)), ('t', img((255, 255, 255), (214, 210, 204), al)), ('s', img((255, 255, 255), (255, 255, 255), sh))): webp(im, f'{E}/useg_{S}_{n}.bin')
    if S == 56:
     kern = []; one = {c: ad(c) for c in CH}
     L = [c for c in CH if c.isalpha() or c in '.,!?»«']
     for a in L:
        for b in L:
            if (a < '\x80') != (b < '\x80') and a.isalpha() and b.isalpha(): continue
            k = ad(a + b) - one[a] - one[b]
            if abs(k) > S * .012: kern += [ord(a), ord(b), round(k / S, 4)]
    info[S] = {'g': [[k] + v for k, v in G.items()], 'asc': asc / Q, 'desc': desc / Q}; print(S, W, hh, len(G))
info['k'] = kern; json.dump(info, open(f'{E}/useg.bin', 'w'), separators=(',', ':'))

# ---- хээ, туяа: нэг зураг 512x256
A = np.zeros((256, 512, 4), np.uint8); A[..., :3] = 255
def put(x, y, a, rgb=None): h, w = a.shape; A[y:y + h, x:x + w, 3] = np.clip(a, 0, 1) * 255; (A.__setitem__((slice(y, y + h), slice(x, x + w), slice(0, 3)), rgb) if rgb is not None else None)
u = lambda n: (np.arange(n) + .5) / n * 2 - 1
put(2, 2, np.exp(-(u(60)[:, None] * 1.18) ** 4) * np.clip(1 - np.abs(u(252)) ** 2.2, 0, 1) * np.clip((1 - np.abs(u(60)[:, None])) * 5, 0, 1))          # band 252x60: торгон туяа
d = np.hypot(u(124)[:, None], u(124)[None]); put(2, 66, np.clip(1 - d, 0, 1) ** 1.35)                                                              # glow 124x124
put(260, 2, np.repeat(np.clip(1 - np.abs(u(248)), 0, 1)[None] ** .7, 6, 0), (250, 206, 110))                                                       # line 248x6: хоёр тийш бүдгэрнэ
put(260, 12, np.repeat(np.clip(1 - (u(248) + 1) / 2, 0, 1)[None] ** .7, 6, 0), (250, 206, 110))                                                    # tail 248x6: баруун тийш бүдгэрнэ
n = 60; im = Image.new('RGBA', (n * 4,) * 2); D = ImageDraw.Draw(im); c = n * 2
for q, col in ((.96, (30, 14, 14)), (.81, (252, 212, 118)), (.50, (156, 20, 22)), (.20, (255, 232, 160))): r = c * q; D.polygon([(c, c - r), (c + r, c), (c, c + r), (c - r, c)], fill=col + (255,))
A[66:126, 132:192] = np.asarray(im.resize((n, n), Image.LANCZOS))                                                                                  # dia 60x60
im = Image.new('RGBA', (60 * 4, 60 * 4)); D = ImageDraw.Draw(im); pts = [(30, 3), (52, 55), (30, 44), (8, 55)]; D.polygon([(a * 4, b * 4) for a, b in pts], fill=(252, 212, 118, 255)); D.polygon([(a * 4, b * 4) for a, b in pts[:3]], fill=(214, 150, 58, 255)); A[66:126, 196:256] = np.asarray(im.resize((60, 60), Image.LANCZOS))   # arrow 60x60, дээшээ
webp(Image.fromarray(A, 'RGBA'), f'{E}/hee.bin'); print({f: os.path.getsize(f'{E}/{f}') // 1024 for f in sorted(os.listdir(E)) if f.startswith(('useg', 'hee'))})
