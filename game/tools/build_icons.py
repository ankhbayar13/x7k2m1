"""Хувцас, түлхүүр, цүнхний жижиг зураг: env/items.png (126 px нүд, items.gd-ийн ICON дараалал). Дараа нь pack_tex.py ажиллуулна. Түр зураг: эзэн жинхэнэ зургаа өгвөл солино."""
import os, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); N = 126; K = 5; Z = N * K / 100.0; INK = (34, 20, 18)
BLUE = (47, 98, 178); RED = (196, 48, 38); FUR = (240, 232, 214); GOLD = (238, 184, 66); BROWN = (134, 84, 46); DARK = (92, 56, 34); GREEN = (74, 124, 96)
def smooth(P, n=10):
    out = []; m = len(P)
    for i in range(m):
        a, b, c, d = [np.array(P[(i + k - 1) % m], float) for k in range(4)]
        for t in np.linspace(0, 1, n, endpoint=False): out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return out
def furry(P, amp=3.2, step=5.0, seed=1):   # үслэг ирмэг
    r = random.Random(seed); S = smooth(P, 24); L = [0]
    for i in range(len(S)): L.append(L[-1] + math.dist(S[i], S[(i + 1) % len(S)]))
    n = int(L[-1] / step); out = []; c = np.mean(S, 0)
    for k in range(2 * n):
        s = L[-1] * k / (2 * n); i = min(len(S) - 1, np.searchsorted(L, s, 'right') - 1); p = np.array(S[i]); d = p - c; d /= np.linalg.norm(d) + 1e-6; out.append(tuple(p + d * (amp * r.uniform(.7, 1.3) if k % 2 else -amp * .4)))
    return out
class Pic:
    def __init__(s): s.im = Image.new('RGBA', (N * K, N * K), INK + (0,))
    def mask(s, P):
        m = Image.new('L', s.im.size, 0); ImageDraw.Draw(m).polygon([(x * Z, y * Z) for x, y in P], fill=255); return m
    def add(s, P, col, sm=True, ink=2.6, sh=7):
        s.put(s.mask(smooth(P) if sm else P), col, ink, sh)
    def put(s, m, col, ink=2.6, sh=7):
        r = int(ink * Z) | 1; o = m
        for _ in range(3): o = o.filter(ImageFilter.MaxFilter((r // 3 * 2 + 1) | 1))
        o = o.filter(ImageFilter.GaussianBlur(K * .8)).point(lambda v: 255 if v > 127 else 0); s.im.paste(INK + (255,), (0, 0), o)
        a = np.asarray(m, float) / 255; q = int(sh * Z); lit = np.zeros_like(a); lit[q:, q:] = 0; b = np.pad(a, q)[2 * q:, 2 * q:][:a.shape[0], :a.shape[1]]; e = np.pad(a, q)[:a.shape[0], :a.shape[1]]
        c = np.ones(a.shape + (3,)) * np.array(col, float); c *= np.where((a > .5) & (b < .5), .72, 1.)[..., None]; c = np.where(((a > .5) & (e < .5))[..., None], c + (255 - c) * .22, c)
        s.im.paste(Image.fromarray(np.clip(c, 0, 255).astype('uint8')), (0, 0), m)
    def line(s, P, w, col=INK):
        ImageDraw.Draw(s.im).line([(x * Z, y * Z) for x, y in P], fill=col + (255,), width=int(w * Z), joint='curve')
        for x, y in (P[0], P[-1]): ImageDraw.Draw(s.im).ellipse([(x - w / 2) * Z, (y - w / 2) * Z, (x + w / 2) * Z, (y + w / 2) * Z], fill=col + (255,))
    def dot(s, x, y, r, col, ink=2.6): s.add([(x + r * math.cos(t), y + r * math.sin(t)) for t in np.linspace(0, 6.283, 20, endpoint=False)], col, False, ink, 3)
    def out(s): return s.im.resize((N, N), Image.LANCZOS)
def malgai():
    p = Pic(); p.add([(27, 58), (30, 38), (42, 23), (50, 14), (58, 23), (70, 38), (73, 58)], BLUE); p.line([(50, 20), (50, 48)], 2.2); p.dot(50, 14, 5.5, RED)
    p.put(p.mask(furry([(15, 58), (30, 50), (50, 47), (70, 50), (85, 58), (84, 84), (72, 86), (67, 68), (50, 65), (33, 68), (28, 86), (16, 84)], 3, 6, 3)), FUR); return p
def deel():
    p = Pic(); p.add([(34, 18), (12, 50), (8, 62), (22, 68), (38, 42)], BLUE, False); p.add([(66, 18), (88, 50), (92, 62), (78, 68), (62, 42)], BLUE, False); p.line([(9, 60), (22, 66)], 5, GOLD); p.line([(91, 60), (78, 66)], 5, GOLD)
    p.add([(34, 16), (66, 16), (71, 54), (80, 90), (50, 94), (20, 90), (29, 54)], BLUE, False); p.line([(41, 16), (62, 34), (69, 38)], 5, GOLD); p.line([(22, 87), (50, 91), (78, 87)], 4.5, GOLD); p.line([(59, 62), (63, 90)], 2)
    p.add([(28, 50), (72, 50), (73, 61), (27, 61)], RED, False); p.add([(40, 13), (50, 21), (60, 13), (56, 9), (44, 9)], FUR, False); return p
def bugui():
    p = Pic()
    for dx, dy in ((0, 0), (40, 10)):
        f = lambda *L: [(x + dx, y + dy) for x, y in L]; p.add(f((14, 24), (48, 18), (43, 72), (22, 76)), BROWN, False); p.line(f((17, 40), (45, 35)), 4.5, DARK); p.line(f((20, 58), (44, 53)), 4.5, DARK); p.dot(31 + dx, 38 + dy, 3.4, GOLD, 1.4); p.dot(32 + dx, 56 + dy, 3.4, GOLD, 1.4)
        p.put(p.mask(furry(f((12, 20), (30, 15), (50, 14), (51, 25), (31, 28), (13, 31)), 2, 5, 4)), FUR, 2.4, 4)
    return p
def bus():
    p = Pic(); p.add([(44, 50), (34, 88), (47, 92), (55, 54)], RED, False); p.add([(54, 50), (58, 90), (72, 85), (62, 50)], RED, False); p.add([(8, 34), (30, 40), (50, 42), (70, 40), (92, 34), (93, 52), (70, 60), (50, 62), (30, 60), (7, 52)], RED); p.line([(12, 43), (32, 49), (43, 50)], 2); p.line([(88, 43), (68, 49), (58, 50)], 2); p.add([(41, 38), (59, 38), (63, 52), (57, 65), (43, 65), (37, 52)], (222, 72, 52)); return p
def boots(col, top):
    p = Pic()
    for dx, dy in ((34, -6), (0, 4)):
        f = lambda *L: [(x + dx, y + dy) for x, y in L]; p.add(f((20, 20), (46, 20), (45, 58), (56, 66), (64, 62), (60, 82), (18, 82), (19, 58)), col, False); p.line(f((18, 80), (59, 80)), 5, DARK); p.line(f((22, 54), (44, 54)), 3, DARK)
        if top: p.put(p.mask(furry(f((17, 14), (33, 12), (49, 14), (49, 26), (33, 28), (17, 26)), 2, 5, 6)), FUR, 2.4, 4)
        else: p.add(f((18, 15), (48, 15), (48, 25), (18, 25)), GOLD, False, 2.4, 4)
    return p
def muruvch():
    p = Pic(); p.put(p.mask(furry([(50, 26), (64, 20), (82, 30), (94, 54), (92, 74), (76, 72), (64, 58), (50, 54), (36, 58), (24, 72), (8, 74), (6, 54), (18, 30), (36, 20)], 4, 6, 8)), FUR, 2.6, 9)
    for a, b in (((24, 42), (20, 54)), ((76, 42), (80, 54)), ((36, 38), (34, 48)), ((64, 38), (66, 48)), ((50, 38), (50, 47))): p.line([a, b], 2, (176, 160, 138))
    p.dot(50, 28, 5.5, GOLD); return p
def tulhuur():
    p = Pic(); m = p.mask([(50 + 22 * math.cos(t), 30 + 22 * math.sin(t)) for t in np.linspace(0, 6.283, 60)]); d = ImageDraw.Draw(m)
    for b in ((45, 48, 55, 92), (55, 72, 70, 79), (55, 84, 66, 91)): d.rectangle([v * Z for v in b], fill=255)
    d.ellipse([39 * Z, 19 * Z, 61 * Z, 41 * Z], fill=0); p.put(m, GOLD, 2.6, 3); return p
def tsunh():
    p = Pic(); p.add([(34, 30), (28, 12), (42, 17), (50, 10), (58, 17), (72, 12), (66, 30)], (164, 106, 58)); p.add([(36, 30), (64, 30), (84, 56), (86, 78), (68, 93), (32, 93), (14, 78), (16, 56)], BROWN); p.line([(33, 31), (67, 31)], 8); p.line([(33, 31), (67, 31)], 4.5, GOLD)
    p.add([(57, 33), (66, 36), (72, 54), (64, 56)], GOLD, False, 2.2, 3); p.line([(34, 44), (28, 58)], 2, DARK); p.line([(50, 44), (50, 56)], 2, DARK); return p
def har():   # эзний зургийн дээлийг жижигрүүлнэ (art/har_suudriin/biye.png, толгойгүй бие)
    a = Image.open(G + '/../art/har_suudriin/biye.png').convert('RGBA').crop((0, 0, 362, 500)); q = np.asarray(a).astype(float); q[..., :3] = np.clip(255 * (q[..., :3] / 255) ** .62 * 1.05, 0, 255); a = Image.fromarray(q.astype('uint8')); a.thumbnail((N - 6, N - 6), Image.LANCZOS); im = Image.new('RGBA', (N, N), INK + (0,)); im.paste(a, ((N - a.width) // 2, (N - a.height) // 2)); return im
def zoos():   # алтан зоос: дөрвөлжин нүхтэй, хээтэй
    p = Pic(); c = lambda r, n=48: [(50 + r * math.cos(t), 50 + r * math.sin(t)) for t in np.linspace(0, 6.283, n, endpoint=False)]
    p.add(c(39), GOLD, False, 3, 5); p.add(c(32), (248, 206, 92), False, 1.6, 3)
    for k in range(4): a = k * math.pi / 2 + math.pi / 4; p.line([(50 + 25 * math.cos(a + d), 50 + 25 * math.sin(a + d)) for d in np.linspace(-.42, .42, 7)], 3.4, (176, 112, 24)); p.dot(50 + 24 * math.cos(a + .785), 50 + 24 * math.sin(a + .785), 3, (176, 112, 24), 0.8)
    m = p.mask([(41, 41), (59, 41), (59, 59), (41, 59)]); p.put(m, (92, 56, 20), 2.4, 3); p.line([(26, 30), (34, 22)], 4, (255, 246, 206)); return p
def baatar():   # баатрын дээл: улаан хүрэн, алтан хээтэй
    M = (150, 34, 40); p = Pic(); p.add([(34, 18), (10, 50), (6, 64), (23, 71), (38, 42)], M, False); p.add([(66, 18), (90, 50), (94, 64), (77, 71), (62, 42)], M, False); p.line([(7, 61), (23, 68)], 7, GOLD); p.line([(93, 61), (77, 68)], 7, GOLD)
    p.add([(34, 16), (66, 16), (71, 54), (82, 91), (50, 95), (18, 91), (29, 54)], M, False); p.line([(41, 16), (62, 34), (69, 38)], 6, GOLD); p.line([(20, 87), (50, 91), (80, 87)], 7, GOLD); p.line([(59, 62), (64, 88)], 3, GOLD)
    p.add([(28, 49), (72, 49), (73, 61), (27, 61)], (36, 60, 120), False); p.dot(50, 55, 6, GOLD, 2); p.add([(40, 13), (50, 21), (60, 13), (56, 9), (44, 9)], FUR, False)
    for x, y in ((40, 76), (50, 80), (60, 76)): p.dot(x, y, 2.8, GOLD, .8)
    p.dot(43, 38, 6.5, GOLD, 1.6); p.dot(43, 38, 3, M, .6); return p
def chuluu():   # хүнд чулуу
    p = Pic(); p.add([(18, 58), (30, 28), (56, 17), (80, 34), (86, 62), (66, 84), (34, 82)], (112, 116, 128), False, 3, 9); p.line([(56, 18), (50, 44), (30, 56)], 2.2, (70, 72, 84)); p.line([(50, 44), (72, 58), (66, 82)], 2.2, (70, 72, 84)); p.line([(36, 34), (48, 26)], 4, (206, 212, 222)); return p
def borts():   # борц: хатаасан махны хэрчим, оосортой
    p = Pic()
    for x, h, c in ((26, 80, (128, 52, 38)), (47, 90, (150, 64, 44)), (68, 78, (118, 46, 36))): p.add([(x - 9, 24), (x + 9, 22), (x + 12, h * .6), (x + 7, h), (x - 5, h + 4), (x - 11, h * .62)], c, True, 2.6, 6); p.line([(x - 3, 34), (x - 1, h * .55), (x - 3, h - 10)], 2.4, (206, 128, 92))
    p.line([(12, 22), (86, 18)], 5, DARK); p.line([(12, 22), (86, 18)], 2.6, (204, 170, 110)); return p
def sahius():   # хүмүүсийн бэлэг: өлзийтэй сахиус
    p = Pic(); p.line([(50, 28), (34, 8), (66, 8), (50, 28)], 3, RED); p.add([(50, 22), (80, 50), (50, 78), (20, 50)], (44, 92, 168), False, 3, 6)
    for a in ((50, 34, 66, 50), (66, 50, 50, 66), (50, 66, 34, 50), (34, 50, 50, 34), (42, 42, 58, 58), (58, 42, 42, 58)): p.line([a[:2], a[2:]], 4.2, GOLD)
    for x in (42, 50, 58): p.line([(x, 78), (x + (x - 50) * .4, 95)], 3.4, RED)
    return p
L = [malgai(), muruvch(), deel(), bugui(), bus(), boots(BROWN, False), boots(GREEN, True), tulhuur(), tsunh(), har(), zoos(), baatar(), chuluu(), borts(), sahius()]
im = Image.new('RGBA', (N * len(L), N))
for i, p in enumerate(L): im.paste(p if isinstance(p, Image.Image) else p.out(), (i * N, 0))
im.save(G + '/env/items.png', optimize=True); print(im.size)
