# Нэрийн дэлгэцийн зураг бэлдэнэ: дэвсгэр, лого, товчнууд. Утасны хуудас (page.py), компьютерын хувилбар (pc/duu_kino.py) хоёул эндээс авна.
#   python3 ner_zurag.py зургийн_хавтас гарах_хавтас        (numpy, pillow, fonttools, brotli)
# Хэрэглэгчийн зураг, лого, эндээс гарсан зургууд нийтийн repo-д ОРОХГҮЙ. Бүх тоо 1920x1080 зургийн нэгжээр.
#   nuur.jpg   дэвсгэр: зүүн талд нь EXT нэгж тэнгэр нэмсэн (өргөн дэлгэцэнд баатар, уулыг таслахгүйн тулд). 2560x1080
#   logo.webp  лого, сүүдэртэйгээ: 760x360 нэгж, логоны зүүн дээд өнцөг (30, 30)-д
#   t_нэр_1/_0.webp  товч: 1 = сонгосон (улаан торгон туяа, алтан зураас, хээ), 0 = энгийн. 600x100 нэгж, голд нь
import sys, os, io
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from fontTools.ttLib import TTFont
I, O = sys.argv[1:3]; here = os.path.dirname(os.path.abspath(__file__)); S = 4; EXT = 640; X2 = 2
f = TTFont(f'{here}/../web/ner.woff2'); f.flavor = None; buf = io.BytesIO(); f.save(buf)

# ---- дэвсгэр
bg = Image.open(f'{I}/ezen_zurag_2.png').convert('RGB').resize((1920, 1080), Image.LANCZOS); a = np.asarray(bg).astype(float)
q = np.arange(1, EXT + 1) % 880; side = a[:, np.minimum(q, 880 - q)][:, ::-1]   # тэнгэр, манан: толин тусгал. Баатрын бүс 480-аас эхэлдэг тул 440-өөс цааш авахгүй
sm = np.asarray(Image.fromarray(np.concatenate([side, a[:, :EXT]], 1).astype(np.uint8)).filter(ImageFilter.GaussianBlur(26))).astype(float)[:, :EXT]
w = np.clip(1 - np.arange(EXT) / EXT, 0, 1)[None, :, None] ** .5   # заадлаас холдох тусам бүдгэрнэ: хуулбар нь мэдэгдэхгүй
full = np.concatenate([side * (1 - w) + sm * w, a], 1).round().clip(0, 255).astype(np.uint8); full = Image.fromarray(full); full.save(f'{O}/nuur.jpg', quality=88, optimize=True, progressive=True, subsampling=0)

# ---- лого
L = Image.open(f'{I}/Jangar_ner_logo.png').convert('RGBA'); K = 1.6; w = round(700 * K); L = L.resize((w, round(w * L.height / L.width)), Image.LANCZOS)
p = round(30 * K); lg = Image.new('RGBA', (round(760 * K), round(360 * K))); sh = Image.new('RGBA', lg.size, (4, 10, 30, 0)); al = Image.new('L', lg.size); al.paste(L.split()[3].point(lambda v: v * 200 // 255), (p + round(4 * K), p + round(10 * K))); sh.putalpha(al.filter(ImageFilter.GaussianBlur(14 * K)))
lg.alpha_composite(sh); lg.alpha_composite(L, (p, p)); lg.save(f'{O}/logo.webp', quality=90, alpha_quality=95, method=6)

# ---- товч
def text(t, size, hot):
    F = ImageFont.truetype(io.BytesIO(buf.getvalue()), size * S)
    try: F.set_variation_by_axes([800])
    except Exception: pass
    x1 = F.getbbox(t)[2]; p = 16 * S; asc = F.getmetrics()[0]; W, H = x1 + 2 * p, int(size * 1.5) * S + 2 * p
    m, o = Image.new('L', (W, H)), Image.new('L', (W, H)); ImageDraw.Draw(m).text((p, p), t, font=F, fill=255, stroke_width=2); ImageDraw.Draw(o).text((p, p), t, font=F, fill=255, stroke_width=3 * S)
    top, bot = p + asc - int(size * .72 * S), p + asc; r = np.clip((np.arange(H) - top) / (bot - top), 0, 1)[:, None]
    c0, c1 = ((255, 246, 200), (250, 186, 70)) if hot else ((238, 226, 196), (222, 190, 130)); g = np.repeat((np.array(c0) * (1 - r) + np.array(c1) * r)[:, None, :], W, 1).astype(np.uint8)
    im = Image.new('RGBA', (W, H)); im.paste((28, 14, 14, 235), (0, 0), o); im.paste(Image.fromarray(g), (0, 0), m); bb = im.getbbox(); return im.crop(bb), (top + bot) // 2 - bb[1]
def knot(sz):
    n = sz * S; im = Image.new('RGBA', (n, n)); d = ImageDraw.Draw(im); c = n / 2
    for q, col in ((.98, (28, 14, 14)), (.82, (244, 190, 84)), (.5, (150, 18, 20)), (.2, (255, 226, 140))): r = c * q; d.polygon([(c, c - r), (c + r, c), (c, c + r), (c - r, c)], fill=col + (255,))
    return im
def item(name, t, size, half, red, hot):   # half, red: энгийн товчны бараан, сонгосны улаан туяаны хагас өргөн
    W, H = 600 * X2, 100 * X2; yy, xx = np.mgrid[0:H, 0:W]; y = (yy + .5) / X2 - 50; x = (xx + .5) / X2 - 300; im = Image.new('RGBA', (W, H))
    def band(h, col, amax, w): A = np.zeros((H, W, 4), np.uint8); A[..., :3] = col; A[..., 3] = np.exp(-(y / h) ** 4) * np.clip(1 - np.abs(x / w) ** 2.2, 0, 1) * amax; im.alpha_composite(Image.fromarray(A, 'RGBA'))
    if hot:
        band(40, (128, 14, 18), 225, red); e = np.zeros((H, W, 4), np.uint8); e[..., :3] = (250, 204, 104)
        for at in (-39, 39): e[..., 3] = np.maximum(e[..., 3], (np.abs(y - at - 1) < 1) * np.clip(1 - np.abs(x) / (red * .87), 0, 1) ** .7 * 255)
        im.alpha_composite(Image.fromarray(e, 'RGBA'))
    else: band(34 * size / 42, (6, 12, 32), 120, half)
    T, mid = text(t, size + (4 if hot else 0) if size > 32 else size, hot); k = X2 / S; T2 = T.resize((round(T.width * k), round(T.height * k)), Image.LANCZOS); im.alpha_composite(T2, (round(W / 2 - T2.width / 2), round(H / 2 - mid * k)))
    if hot:
        n = knot(22).resize((22 * X2,) * 2, Image.LANCZOS)
        for s in (-1, 1): im.alpha_composite(n, (round(W / 2 + s * (T.width / S / 2 + 26) * X2 - 11 * X2), round(H / 2 - 11 * X2)))
    im.save(f'{O}/t_{name}_{int(hot)}.webp', quality=88, alpha_quality=92, method=6)
for n, t, s, h, q in (('urgel', 'Үргэлжлүүлэх', 42, 270, 270), ('ehle', 'Эхлэх', 42, 230, 270), ('kino', 'Кино үзэх', 30, 150, 170), ('shine', 'Шинээр эхлэх', 42, 270, 270), ('bolih', 'Болих', 42, 230, 200), ('selem', 'Сэлмээ ав', 42, 230, 270)):
    for hot in (True, False)[:1 if n == 'selem' else 2]: item(n, t, s, h, q, hot)

# ---- холбоосын жижиг зураг
th = full.crop((EXT, 0, EXT + 1920, 1080)).convert('RGBA')
l2 = lg.resize((760, 360), Image.LANCZOS); th.alpha_composite(l2, (0, 4))
for n, y in (('urgel_1', 440), ('ehle_0', 542)): b = Image.open(f'{O}/t_{n}.webp').convert('RGBA').resize((600, 100), Image.LANCZOS); th.alpha_composite(b, (80, y - 50))
th.convert('RGB').resize((1200, 675), Image.LANCZOS).crop((0, 20, 1200, 650)).save(f'{O}/ner_thumb.jpg', quality=86, optimize=True)
print({x: os.path.getsize(f'{O}/{x}') // 1024 for x in sorted(os.listdir(O)) if x[:2] in ('nu', 'lo', 't_', 'ne')})
