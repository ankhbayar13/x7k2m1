"""Ярианы цонхны зураг (эзний цүнхний зургаас тайрсан): hooson_1_huvtsas.png -> yaria.webp. Repo нийтэд нээлттэй тул зураг нь энд байхгүй, tools/web.sh env/yaria.bin болгож хуулна.
python3 tools/build_yaria.py /mnt/project-files/jangar/tsonh_12-30 /mnt/project-files/jangar/ehlel/web
Байрлал нь uge.gd дээрх FRAME, PLATE, FELT, SOFT, KNOT тогтмолтой ижил. Mipmap-гүй (iPhone)"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
S, O = sys.argv[1:3]
F = Image.open(S + '/hooson_1_huvtsas.png').convert('RGB')
T = Image.new('RGBA', (1024, 512))
def big(im, k): return im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
def put(im, x, y):   # захыг нь 2 цэг давхарлана: шугаман шүүлт хөршөөс нь өнгө авахгүй
    a = np.asarray(im.convert('RGBA')); a = np.pad(a, ((2, 2), (2, 2), (0, 0)), 'edge'); T.paste(Image.fromarray(a), (x - 2, y - 2))
def slim(im, l, r, m, c=None):   # голыг нь богиносгоно: зүүн l, баруун r хэвээр, голоос m
    c = im.width // 2 - m // 2 if c is None else c; o = Image.new(im.mode, (l + m + r, im.height)); o.paste(im.crop((0, 0, l, im.height)), (0, 0)); o.paste(im.crop((c, 0, c + m, im.height)), (l, 0)); o.paste(im.crop((im.width - r, 0, im.width, im.height)), (l + m, 0)); return o
# 1. алтан хүрээ: (894..1618, 146..300) самбар, 4 булан 44 цэг. Гадна талын хар модыг дугуй булангаар хасна
f = F.crop((894, 146, 1618, 300)); m = Image.new('L', (f.width * 4, f.height * 4)); ImageDraw.Draw(m).rounded_rectangle((3 * 4, 2 * 4, (f.width - 4) * 4, (f.height - 3) * 4), 20 * 4, fill=255); f.putalpha(m.resize(f.size, Image.LANCZOS)); f = slim(f, 44, 44, 60, 208)
q = np.asarray(f).astype(float); g = np.clip((q[..., 0] - q[..., 2] - 30) / 45, 0, 1) * np.clip((q[..., 0] - 80) / 50, 0, 1); ring = np.ones(g.shape); ring[9:-9, 9:-9] = 0   # дотор нь тунгалаг: эсгийг (SOFT) доогуур нь зурна
g = np.asarray(Image.fromarray((np.maximum(g, ring) * 255).astype('uint8')).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(.8))).astype(float) / 255; q[..., 3] *= g; f = Image.fromarray(q.astype('uint8')); f = big(f, 2); put(f, 2, 2); print('FRAME', f.size)
# 2. нэрийн самбар: алт ба эсгийг хоёр давхар болгоно, эсгий нь хэлж байгаа хүний өнгөөр будагдана
x0, y0, x1, y1 = 1006, 308, 1494, 392; p = np.asarray(F.crop((x0, y0, x1, y1))).astype(float); R, G, B = p[..., 0], p[..., 1], p[..., 2]
def soft(a, r=.7): return np.asarray(Image.fromarray(np.clip(a * 255, 0, 255).astype('uint8')).filter(ImageFilter.GaussianBlur(r))).astype(float) / 255
yy, xx = np.mgrid[0:y1 - y0, 0:x1 - x0].astype(float); xx += x0; yy += y0
felt = np.clip((B - R - 8) / 26, 0, 1); gold = np.clip((R - B - 60) / 50, 0, 1) * np.clip((R - 120) / 50, 0, 1)
def fill(s):   # гаднаас нь холбогдоогүй цоорхойг бөглөнө
    seen = np.zeros_like(s); q = [(y, x) for y in range(s.shape[0]) for x in (0, s.shape[1] - 1)] + [(y, x) for x in range(s.shape[1]) for y in (0, s.shape[0] - 1)]
    while q:
        y, x = q.pop()
        if 0 <= y < s.shape[0] and 0 <= x < s.shape[1] and not seen[y, x] and not s[y, x]: seen[y, x] = True; q += [(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)]
    return ~seen
def blobs(s, n):   # n цэгээс бага толбыг хаяна
    out = np.zeros_like(s); seen = np.zeros_like(s)
    for y, x in zip(*np.nonzero(s)):
        if seen[y, x]: continue
        q = [(y, x)]; c = []
        while q:
            a, b = q.pop()
            if 0 <= a < s.shape[0] and 0 <= b < s.shape[1] and s[a, b] and not seen[a, b]: seen[a, b] = True; c.append((a, b)); q += [(a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)]
        if len(c) >= n: out[tuple(np.array(c).T)] = True
    return out
gold = gold * blobs(gold > .4, 60)
body = fill(blobs((felt > .5) | (gold > .5), 250)); body = blobs(body, 900); mk = np.asarray(Image.fromarray((body * 255).astype('uint8')).filter(ImageFilter.MaxFilter(3))) > 0
g = np.maximum(gold, 0) * mk; ga = soft(np.asarray(Image.fromarray((np.clip(g, 0, 1) * 255).astype('uint8')).filter(ImageFilter.MaxFilter(3))).astype(float) / 255, .6)
lum = (.25 * R + .35 * G + .40 * B); lum = np.clip(lum / np.percentile(lum[(felt > .8) & body], 90) * 200, 0, 255)   # саарал эсгий
A = Image.fromarray(np.dstack([p, ga * 255]).clip(0, 255).astype('uint8')); E = Image.fromarray(np.dstack([lum, lum, lum, soft(mk.astype(float)) * 255]).clip(0, 255).astype('uint8'))
for n, im, y in (('PLATE', A, 2), ('FELT', E, 122)): q = big(slim(im, 178, 178, 34), 1.3); put(q, 306, y); print(n, q.size, y)
# 3. хүрээний доторх эсгий: 604 x 84, цэнхэр товчны эсгий 212 x 46, өлзий хээ
s = F.crop((906, 158, 1610, 288)); a = np.asarray(s).astype(float).copy()
for x in (1083, 1262, 1438): i = x - 906; w = np.linspace(0, 1, 16)[None, :, None]; a[:, i - 8:i + 8] = a[:, i - 24:i - 8] * (1 - w) + a[:, i + 8:i + 24] * w   # хуваагч зураасыг арилгана
s = Image.fromarray(a.astype('uint8')).crop((40, 24, 644, 108)); put(s, 2, 330); print('SOFT', s.size)
b = F.crop((964, 50, 1176, 96)); put(b, 612, 330); print('BLUE', b.size)
k = np.asarray(F.crop((918, 834, 971, 878))).astype(float); v = np.clip((k.max(2) - 110) / 55, 0, 1); v = v * np.asarray(Image.fromarray((blobs(v > .3, 300) * 255).astype('uint8')).filter(ImageFilter.MaxFilter(3))) / 255; k = big(Image.fromarray(np.dstack([k, v * 255]).astype('uint8')), 1.6); put(k, 832, 330); print('KNOT', k.size)
T.save(O + '/yaria.webp', quality=92, method=6, exact=True); print(os.path.getsize(O + '/yaria.webp')); T.save('/tmp/yaria.png')
