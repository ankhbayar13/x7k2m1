"""Алтанцээжийн 6 царай: эзний зургаар (art/tsarai/altantseej.png) нүд, хөмсгийг цэгээр зурж SDF болгоно. Амыг нь Жангарын амнаас шэйдэр дахин хэрэглэнэ (сахал дор).
build_face.py дуудна. Нэгж: x голоос, y эрүүнээс дээш (build3d.py-ийн толгойн пиксел)"""
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from scipy.interpolate import PchipInterpolator
A = np.array
FACES = 'calm happy laugh angry wow sleep'.split()
def line(P, n=40): P = A(P, float); return (lambda x: np.c_[x, PchipInterpolator(P[:, 0], P[:, 1])(x)])(np.linspace(P[0, 0], P[-1, 0], n))
def band(P, w): C = line(P); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); N = np.c_[-T[:, 1], T[:, 0]]; r = PchipInterpolator(np.linspace(0, 1, len(w)), w)(np.linspace(0, 1, len(C)))[:, None]; return np.r_[C + N * r, (C - N * r)[::-1]]
def lens(top, bot): return np.r_[line(top), line(bot)[::-1]]
EYE = {   # [ангал, сормуус, солонго]
    'calm': (lens([(17, 87.5), (23, 95), (31, 98), (38, 96.5), (44, 91)], [(17, 87.5), (25, 85.6), (33, 85.2), (40, 87), (44, 91)]), band([(15.5, 87), (22, 95), (31, 98.6), (39, 97.2), (48, 90.5)], [.6, 1.6, 2.0, 2.0, .5]), [30.6, 92.0, 7.2, 8.0]),
    'angry': (lens([(18, 85.5), (25, 89.5), (33, 93.5), (40, 95.5), (44.5, 93)], [(18, 85.5), (26, 83.6), (34, 84), (41, 87), (44.5, 93)]), band([(15, 85), (24, 90.5), (33, 94.8), (41, 96.8), (48.5, 94)], [.8, 1.9, 2.2, 2.0, .5]), [31.0, 88.6, 6.9, 7.6]),
    'wow': (lens([(17, 92), (22, 101), (31, 105.5), (40, 101.5), (45.5, 92.5)], [(17, 92), (22, 83.5), (31, 79.5), (40, 83), (45.5, 92.5)]), band([(15.5, 92), (22, 102), (31, 106.3), (40, 102.6), (47.5, 92)], [.5, 1.3, 1.7, 1.4, .5]), [31.2, 92.0, 6.6, 7.4]),
    'happy': (None, band([(15.5, 88), (23, 94), (31, 96), (39, 94), (47.5, 87)], [.5, 1.6, 2.1, 1.8, .5]), None),
    'laugh': (None, band([(14.5, 86), (22, 94), (31, 97.5), (40, 95), (48, 87.5)], [.6, 1.8, 2.3, 1.9, .5]), None),
    'sleep': (None, band([(15.5, 91), (23, 87), (31, 85.6), (39, 87), (48, 92)], [.5, 1.5, 2.0, 1.8, .6]), None)}
BROW = {'calm': [(13, 111), (24, 117.5), (38, 119), (54, 111)], 'happy': [(13, 113), (24, 120), (38, 121.5), (54, 113)], 'laugh': [(12, 116), (23, 125), (38, 126), (54, 115)], 'angry': [(11, 101), (22, 107), (38, 117.5), (54, 114)], 'wow': [(13, 121), (24, 129), (38, 130), (54, 121)], 'sleep': [(13, 110), (24, 115), (38, 116.5), (54, 110)]}
def cells(UC, PX, UY1, UY0, Z, sdf, pack, EYE=EYE, BROW=BROW, FACES=FACES, W_=(3.2, 5.0, 5.2, 4.0, .8)):   # face_hongor.py ч хэрэглэнэ
    out = []; ir = []; W, H = 72 * Z, (UY1 - UY0) * Z; X, Y = np.meshgrid((np.arange(UC[0]) + .5) / PX, (np.arange(UC[1]) + .5) / PX)
    for k in FACES:
        o, l, i = EYE[k]; ch = []
        for P in (o, l, band(BROW[k], W_)):
            if P is None: ch.append(np.zeros((UC[1], UC[0]), 'uint8')); continue
            g = Image.new('L', (W, H)); ImageDraw.Draw(g).polygon([(x * Z, (UY1 - y) * Z) for x, y in P], fill=255); ch.append(pack(sdf(np.asarray(g) > 0), 1., X, Y))
        out.append(np.stack(ch, -1)); ir.append(i or [38, 88, 1., 1.])
    return out, ir
def skin():   # нүд, хөмсөг, амгүй арьс 480x360: хацрын яс, духны үрчлээ, хамар
    K = 3; W, H = 480 * K, 360 * K; f = 3 * K; T = lambda P: [((x + 80) * f, (133 - y) * f) for x, y in P]; im = Image.new('RGB', (W, H), (255, 188, 128)); ell = lambda cx, cy, rx, ry: [(cx + rx * np.cos(t), cy + ry * np.sin(t)) for t in np.linspace(0, 2 * np.pi, 60)]
    def blob(P, col, blur, al, both=True):
        m = Image.new('L', (W, H)); d = ImageDraw.Draw(m); d.polygon(T(P), fill=int(255 * al)); both and d.polygon(T([(-x, y) for x, y in P]), fill=int(255 * al)); im.paste(Image.new('RGB', (W, H), col), (0, 0), Image.fromarray(nd.gaussian_filter(np.asarray(m), blur * f)))
    D = (226, 138, 84)
    blob([(12, 106), (24, 110), (48, 109), (56, 101), (46, 100), (24, 101)], (238, 150, 94), 1.6, .42); blob([(40, 74), (58, 82), (58, 60), (44, 44), (36, 40)], (238, 150, 94), 2.2, .42)   # зовхи, хацрын хонхор
    blob(band([(38, 77), (46, 72), (55, 71.5)], [.2, .8, .2]), D, .3, .75); blob(band([(48.5, 84), (53, 81.5), (58, 81)], [.2, .6, .2]), D, .25, .7); blob(band([(49.5, 88.5), (54, 88), (58, 89)], [.2, .6, .2]), D, .25, .7)
    for y, w in ((131, 30), (126.5, 18)): blob(band([(-w, y - .8), (0, y + .6), (w, y - .8)], [.1, .55, .1]), D, .3, .55, False)
    blob(ell(0, 58, 13, 7), (240, 150, 96), 1.6, .55, False); blob([(-10, 59), (-4, 61.5), (0, 60.8), (4, 61.5), (10, 59), (7.5, 55), (0, 52.4), (-7.5, 55)], (218, 122, 76), .45, .95, False); blob(ell(6.0, 57.6, 2.6, 1.3), (128, 56, 40), .25, .95); blob(ell(0, 65, 4.6, 2.6), (255, 206, 152), .7, .9, False)
    blob([(5, 92), (8, 78), (10.5, 64), (8.5, 62), (6.6, 74), (4.4, 88)], (236, 148, 94), .6, .55, False); blob(ell(0, 25, 9, 2.2), (232, 138, 88), .8, .6, False); return im.resize((480, 360), Image.LANCZOS)
