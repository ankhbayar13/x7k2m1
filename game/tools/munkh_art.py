"""Мөнхийн хувцасны зургууд: эзний зургаар (art/tsarai/munkh_biye.png, chavh.png) цэвэр зурсан. build3d.py эдгээрийг atlas.png-ийн (0..480, 0..360) хэсэгт тавина."""
import numpy as np
from PIL import Image, ImageDraw
TAN, TAN2, TAN3, CRM, CRM2 = (212, 140, 62), (180, 110, 44), (226, 158, 80), (244, 204, 146), (214, 164, 104)
BAG, BAG2, BAG3, LEA, GLD, INK = (146, 86, 46), (108, 58, 30), (172, 108, 60), (122, 68, 36), (226, 172, 84), (58, 30, 18)
K = 4
class C:
    def __init__(s, w, h, col): s.w, s.h = w, h; s.im = Image.new('RGB', (w * K, h * K), col); s.d = ImageDraw.Draw(s.im)
    def poly(s, P, col): s.d.polygon([(x * K, y * K) for x, y in P], fill=col)
    def line(s, P, col, w): s.d.line([(x * K, y * K) for x, y in P], fill=col, width=int(w * K), joint='curve'); [s.d.ellipse(((x - w / 2) * K, (y - w / 2) * K, (x + w / 2) * K, (y + w / 2) * K), fill=col) for x, y in (P[0], P[-1])]
    def fold(s, x0, y0, x1, y1, w, col):   # үзүүр рүүгээ нарийссан нугалаа
        t = np.linspace(0, 1, 14); a = np.array([x0, y0]) + np.outer(t, [x1 - x0, y1 - y0]); n = np.array([y1 - y0, x0 - x1]) / (np.hypot(x1 - x0, y1 - y0) + 1e-6); r = (w * np.sin(t * np.pi) ** .8 * (1 - .4 * t))[:, None]; s.poly([tuple(p) for p in np.r_[a + n * r, (a - n * r)[::-1]]], col)
    def out(s): return s.im.resize((s.w, s.h), Image.LANCZOS)
def torso():   # u: x -.105..+.105, v: өндөр .715..=.465
    W, H = 176, 208; c = C(W, H, TAN); q = lambda x, y: ((x + .105) / .21 * W, (.715 - y) / .25 * H)
    for x0, y0, x1, y1, w in [(-.07, .64, -.045, .52, 3), (.075, .62, .05, .50, 3.4), (.03, .56, .015, .49, 2.6), (-.02, .55, -.03, .49, 2.4)]: c.fold(*q(x0, y0), *q(x1, y1), w, TAN2)
    c.poly([q(-.03, .72), q(.034, .72), q(.0, .655)], (222, 138, 84))             # хүзүүний ан
    # зүүн энгэр доогуур, баруун тийш ташуу том зах дээгүүр
    c.line([q(-.046, .722), q(-.010, .660)], INK, 21); c.line([q(-.046, .722), q(-.010, .660)], CRM, 18.5)
    P = [q(.044, .722), q(.018, .668), q(-.028, .600), q(-.074, .528)]; c.line(P, INK, 22); c.line(P, CRM, 19.5); c.line([(x + 6, y + 4) for x, y in P], CRM2, 2.2)
    c.poly([q(-.120, .56), q(-.120, .46), q(-.02, .46), q(-.068, .530)], TAN); c.line([q(-.078, .522), q(-.110, .47)], CRM, 14)
    return c.out()
def skirt(front):
    W, H = 144, 208; c = C(W, H, TAN)
    for x, w in ((36, 4), (72, 3.4), (108, 4.2)): c.fold(x, 6, x + (x - 72) * .18, 150, w, TAN2)
    c.fold(56, 30, 52, 140, 2.4, TAN3); c.fold(94, 20, 98, 140, 2.4, TAN3)
    y = H - 13; c.d.rectangle((0, (H - 26) * K, W * K, H * K), fill=CRM); c.d.rectangle((0, (H - 28) * K, W * K, (H - 26) * K), fill=TAN2)
    m = lambda x: (W - x if not front else x); b = H - 40   # алхан хээ
    x0 = 30 if front else -4
    for L in ([(x0 + 8, b), (W + 4 if front else W - x0 - 8, b)],): c.line(L, CRM, 5)
    for k, s in ([(x0 + 8, 1)] if front else [(40, 1), (104, -1)]): c.line([(k, b), (k, b - 32), (k + s * 26, b - 32), (k + s * 26, b - 14), (k + s * 12, b - 14)], CRM, 5)
    if front: c.line([(W - 34, b), (W - 34, b - 26), (W - 12, b - 26), (W - 12, b - 12)], CRM, 5)
    if front: c.d.rectangle((0, 0, 21 * K, H * K), fill=CRM); c.d.rectangle((21 * K, 0, 23 * K, (H - 26) * K), fill=TAN2)
    return c.out()
def roll():
    c = C(100, 100, (206, 152, 96)); t = np.linspace(0, 1, 120); a = t * 2 * np.pi * 2.6; r = 6 + 40 * t; c.line([(50 + np.cos(q) * w, 50 + np.sin(q) * w) for q, w in zip(a, r)], (124, 76, 42), 5.5); return c.out()
def stitch(c, P, col=GLD, n=16, w=2.2):
    P = np.array(P, float); s = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]; f = lambda q: (np.interp(q, s, P[:, 0]), np.interp(q, s, P[:, 1]))
    for i in range(n): a = (i + .2) / n * s[-1]; b = (i + .75) / n * s[-1]; c.line([f(a), f(b)], col, w)
def pack():   # үүргэвчний ар тал: таглаа, хоёр оосор, арал
    W, H = 156, 136; c = C(W, H, BAG); c.poly([(0, 92), (W, 92), (W, H), (0, H)], BAG2); c.poly([(10, 100), (W - 10, 100), (W - 16, H - 8), (16, H - 8)], BAG); stitch(c, [(16, 104), (20, H - 14), (W - 20, H - 14), (W - 16, 104)], n=20)
    c.poly([(8, 0), (W - 8, 0), (W - 12, 74), (W - 24, 86), (24, 86), (12, 74)], INK); c.poly([(11, 0), (W - 11, 0), (W - 15, 72), (W - 26, 83), (26, 83), (15, 72)], BAG3); stitch(c, [(18, 2), (21, 68), (30, 77), (W - 30, 77), (W - 21, 68), (W - 18, 2)], n=24)
    for x in (44, W - 44): c.d.rectangle(((x - 10) * K, 0, (x + 10) * K, H * K), fill=INK); c.d.rectangle(((x - 8) * K, 0, (x + 8) * K, H * K), fill=LEA); c.line([(x - 11, 42), (x + 11, 42), (x + 11, 66), (x - 11, 66), (x - 11, 41)], GLD, 5); c.line([(x, 52), (x, 66)], GLD, 4)
    return c.out()
def pouch():   # чулууны уут: таглаатай, шар оёдолтой, эвэр хээтэй
    W, H = 100, 124; c = C(W, H, (112, 62, 40)); t = np.linspace(-1.1, 1.1, 30); c.poly([(50 + 50 * np.sin(q * .9), 4 + 52 * np.cos(q * .9) ** .6 if np.cos(q * .9) > 0 else 4) for q in t] + [(100, 0), (0, 0)], INK); c.poly([(50 + 47 * np.sin(q * .9), 1 + 50 * np.cos(q * .9) ** .6) for q in t] + [(100, 0), (0, 0)], (134, 76, 48))
    stitch(c, [(50 + 40 * np.sin(q * .9), -4 + 47 * np.cos(q * .9) ** .6) for q in t], n=11, w=3); stitch(c, [(9, 58), (10, 96), (26, 114), (74, 114), (90, 96), (91, 58)], n=16, w=3)
    for s in (-1, 1): c.line([(50, 22), (50 + s * 9, 16), (50 + s * 16, 20), (50 + s * 16, 28), (50 + s * 8, 30), (50, 36)], GLD, 3); c.line([(50, 60), (50 + s * 9, 78)], GLD, 4)
    c.d.ellipse((44 * K, 50 * K, 56 * K, 62 * K), fill=GLD); return c.out()
ART = {'mt': (torso(), 0, 0), 'msf': (skirt(True), 182, 0), 'msb': (skirt(False), 332, 0), 'mr': (roll(), 0, 216), 'mb': (pack(), 106, 216), 'mp': (pouch(), 268, 216)}
if __name__ == '__main__':
    import sys; o = Image.new('RGB', (480, 360)); [o.paste(a[0], a[1:]) for a in ART.values()]; o.resize((960, 720)).save(sys.argv[1])
