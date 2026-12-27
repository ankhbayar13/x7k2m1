#!/usr/bin/env python3
"""Жангар, Мөнх хоёрын хувирдаг царай: эзний зургаас (art/tsarai) нүд, хөмсөг, амыг тус тусад нь салгаж, ирмэг хүртэлх зай (SDF) болгон game/env/tsarai.png-д хийнэ.
SDF тул ойроос ч хурц харагдана, хоёр хэлбэрийн хооронд зөөлөн хувирна. Нэгж: build3d.py-ийн толгойн пиксел (x голоос, y эрүүнээс дээш).
Зураг 2048x1024:  дээд талын 2 эгнээ нүд+хөмсөг (R нүдний ангал, G сормуус, B хөмсөг; тольдож хоёр нүдэнд), дараагийн 3 эгнээ ам (R гадна хэлбэр, G шүд, B хэл), доор нь суурь арьс (хамар, хацар, сэвх), Алтанцээжийн 6 нүд x=1152, арьс x=1300 (face_tseej.py), Хонгорын 6 нүд x=1152, y=156 (face_hongor.py), x=2000,y=1000 цагаан шалгах цэг.
python3 game/tools/build_face.py [шалгах зургийн хавтас]"""
import os, sys, json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); ART = R + '/art/tsarai/'
A = np.array; Z = 5; PX = 2   # Z: эх зургийг томруулах, PX: SDF-ийн нэг нэгж дэх пиксел
FACES = 'calm happy laugh sad cry angry wow scared'.split()
TALK = 'm a o u e i'.split()              # яриа: хаасан, А, О, У, Э, И
UW, UY0, UY1 = 72, 62, 140                # нүдний нүд: |x| 0..72, y 62..140
MW, MY0, MY1 = 44, 4, 62                  # амны нүд: x -44..44, y 4..62
UC, MC = (UW * PX, (UY1 - UY0) * PX), (2 * MW * PX, (MY1 - MY0) * PX)
SPAN = 8.0                                # SDF: 0..255 = -8..8 нэгж
# эх зургийн голын x, нүдний y, масштаб (нэгж/пиксел), нүдний өндөр (нэгж)
WHO = {'jangar': dict(cx=[81, 80, 76, 75, 79.5, 79.7, 77.4, 74.6], ey=[76, 75, 74, 77, 76, 81, 76, 74], s=.86, y=90., am='jangar_am.png'),
       'munkh': dict(cx=[78, 81.5, 80, 88, 80.5, 85, 83.5, 91], ey=[91, 89, 91, 98, 92, 101, 93, 95], s=1.06, y=87., am='munkh_am.png')}
# уурласан нүд хөмсөгтэйгөө нийлсэн тул ангал, солонгыг нь гараар: цэгүүд (480 томруулсан), солонго (x, y, r)
ANGRY = {'jangar': ([(306, 173), (313, 160), (345, 151), (385, 138), (426, 126), (433, 128), (424, 150), (408, 172), (384, 187), (345, 189), (318, 183)], (360, 152, 30)),
         'munkh': ([(310, 226), (314, 212), (340, 203), (375, 188), (398, 176), (409, 192), (410, 215), (398, 243), (370, 260), (338, 256), (317, 242)], (352, 213, 30))}

def up(im): return np.asarray(im.resize((im.width * Z, im.height * Z), Image.BICUBIC)).astype(float)
def comp(m, seed=None, big=True):   # seed-д хамгийн ойр (эсвэл хамгийн том) хэсэг
    l, n = nd.label(m)
    if n == 0: return m
    if seed is not None:
        i = nd.distance_transform_edt(l == 0, return_distances=False, return_indices=True); return l == l[i[0][seed[1], seed[0]], i[1][seed[1], seed[0]]]
    return l == 1 + np.argmax(nd.sum(m, l, range(1, n + 1)))
def sdf(m): return (nd.distance_transform_edt(m) - nd.distance_transform_edt(~m)) / Z   # эх зургийн пикселээр
def soft(m, k=2.2): return nd.gaussian_filter(m.astype(float), k) > .5
def pack(d, s, X, Y):   # d: эх зургийн SDF, X, Y: түүн дээрх цэгүүд -> 0..255
    v = nd.map_coordinates(nd.gaussian_filter(d, 2.4), [Y * Z, X * Z], order=1, mode='nearest') * s; return np.clip(127.5 + v / SPAN * 127.5, 0, 255).astype('uint8')
def lum(a): return a @ A([.30, .59, .11])

def eye(a, ex, w):
    """нэг царайн зурагны баруун талын нүд, хөмсөг -> SDF 3 суваг, солонгын [x, y, rx, ry]"""
    L = lum(a); H, W = L.shape; yy, xx = np.mgrid[:H, :W]; cx, ey = w['cx'] * Z, w['ey'] * Z; who = w['who']; k = Z / w['s']
    dark = (L < 105) & (xx > cx + 6 * k); dark &= xx < cx + (62.5 if who == 'jangar' else 69) * k
    white = (a[..., 2] > 168) & (np.abs(yy - ey) < 24 * k) & (xx > cx + 12 * k) & (xx < cx + 66 * k); ec = (int(cx + 40 * k), int(ey))
    if ex in ('laugh', 'cry'):
        lash = comp(dark & (np.abs(yy - ey) < 14 * k), ec); op = np.zeros_like(lash); iris = [38, w['y'], 1, 1]
        bd = dark & ~nd.binary_dilation(lash, iterations=4)
    elif ex == 'angry':
        P, (ix, iy, ir) = ANGRY[who]; q = lambda x, y: (x / 3 * Z, (y / 3 + 30) * Z); g = Image.new('L', (W, H)); ImageDraw.Draw(g).polygon([q(*p) for p in P], fill=255); op = soft(np.asarray(g) > 0, 4); x_, y_ = q(ix, iy); iris = [(x_ - cx) / k, w['y'] - (y_ - ey) / k, ir / 3 * w['s'], ir / 3 * w['s'] * 1.14]
        c = np.where(op.any(0))[0]; tp = np.full(W, 0.); tp[c] = [np.where(op[:, x])[0].min() for x in c]; tp[:c.min()] = tp[c.min()]; tp[c.max():] = tp[c.max()]; bt = np.zeros(W); bt[c] = [np.where(op[:, x])[0].max() for x in c]
        bd = dark & ~op; lash = bd & (yy > tp - 3.4 * k) & (yy < np.where(bt > 0, bt - 2 * k, tp + 6 * k)) & nd.binary_dilation(op, iterations=int(5 * k)); bd &= yy < tp + 1.5 * k
    else:
        l, n = nd.label(white); sz = nd.sum(white, l, range(1, n + 1)); white = np.isin(l, [i + 1 for i in range(n) if sz[i] > (3.2 * Z) ** 2]); c = np.where(white.any(0))[0]; x0, x1 = c.min(), c.max(); top = A([np.where(white[:, x])[0].min() for x in c]); bot = A([np.where(white[:, x])[0].max() for x in c])
        # солонго голын баганад цагаан тасардаг: дээд, доод зовхийг захын баганаар нь гүйцээнэ
        u = (c - x0) / (x1 - x0) * 2 - 1
        def edge(v):   # гүдгэр бүрхүүлд хүрсэн баганууд л зовхины ирмэг, бусад нь солонгын завсар
            h = []
            for q in zip(c, v):
                while len(h) > 1 and (h[-1][0] - h[-2][0]) * (q[1] - h[-2][1]) <= (q[0] - h[-2][0]) * (h[-1][1] - h[-2][1]): h.pop()
                h.append(q)
            ok = v - np.interp(c, *zip(*h)) < .5 * Z; return np.polyfit(u[ok], v[ok], 4 if ok.mean() > .5 else 3)
        ft, fb = edge(top), -edge(-bot)
        ux = (xx - x0) / (x1 - x0) * 2 - 1; op = (np.abs(ux) <= 1) & (yy >= np.polyval(ft, ux)) & (yy <= np.polyval(fb, ux)); op = soft(op | nd.binary_fill_holes(white), 3)
        near = nd.binary_dilation(op, iterations=int((9 if ex != 'sad' else 5) * k)); topline = np.polyval(ft, np.clip(ux, -1, 1)); lash = dark & ~op & near
        lash = comp(lash | False, (int((x0 + x1) / 2), int(np.polyval(ft, 0) - 1.2 * k))) & (yy < np.polyval(fb, np.clip(ux, -1, 1)) - 1.5 * k)
        lash = nd.binary_closing(lash, iterations=3); ir = dark & op & nd.binary_erosion(op, iterations=3); ir = comp(nd.binary_opening(ir, iterations=6)); iy, ix = np.where(ir); rx = np.percentile(ix, 99.5) - np.percentile(ix, .5); b_ = np.percentile(iy, 99.7); rx = rx / 2 / k; ry = rx * 1.14
        iris = [(np.percentile(ix, 99.5) + np.percentile(ix, .5)) / 2, b_, rx, ry]; iris = [(iris[0] - cx) / k, w['y'] - (iris[1] - ey) / k + ry, rx, ry]
        bd = dark & ~op & ~nd.binary_dilation(lash, iterations=3)
    bd &= yy < ey - (9 if ex != 'angry' else -4) * k; bd = nd.binary_opening(bd, iterations=5); l, n = nd.label(bd); sz = nd.sum(bd, l, range(1, n + 1)); bd = np.isin(l, [i + 1 for i in range(n) if sz[i] > (6 * Z) ** 2]); brow = comp(bd, (int(cx + 36 * k), int(ey - 26 * k)))
    if iris[2] > 1: op |= nd.binary_closing(op | lash | brow, iterations=int(4 * k)) & ~lash & ~brow & nd.binary_dilation(op, iterations=int(4 * k)) & (yy < ey); by = np.where(brow)[0]
    X = (np.arange(UC[0]) + .5) / PX; Y = UY1 - (np.arange(UC[1]) + .5) / PX; X, Y = np.meshgrid(X, Y); X = w['cx'] + X / w['s']; Y = w['ey'] + (w['y'] - Y) / w['s']
    return np.stack([pack(sdf(soft(m)) if m.any() else np.full(m.shape, -99.), w['s'], X, Y) for m in (op, lash, brow)], -1), [round(float(v), 2) for v in iris]

def mouth(a, cx, cy, s, box, uy, ref=None, line=False):
    """a: томруулсан зураг, (cx, cy): амны төв (эх пиксел), s: нэгж/пиксел, uy: төвийн өндөр нэгжээр"""
    L = lum(a); H, W = L.shape; yy, xx = np.mgrid[:H, :W]; bg = ref if ref is not None else np.median(a[int((cy + box[1]) * Z):int((cy + box[1] + 3) * Z), int((cx - 8) * Z):int((cx + 8) * Z)].reshape(-1, 3), 0)
    inn = (np.abs(xx - cx * Z) < box[0] * Z) & (np.abs(yy - cy * Z) < box[1] * Z); red = (a[..., 0] - a[..., 1] > 95) & (a[..., 1] < 135) & (a[..., 0] > 150) & (a[..., 2] < 110); wht = (a[..., 2] > (158 if ref is None else 168)) & (a[..., 0] > 200); dark = L < (lum(bg) * (.74 if line else .47))
    if ref is not None: wht &= np.abs(a - bg).sum(-1) > 26
    o = comp((nd.binary_closing(dark | red | wht, iterations=4) if not line else dark) & inn); o = nd.binary_fill_holes(nd.binary_closing(o, iterations=4) & inn); tee = soft(wht & nd.binary_erosion(o, iterations=4), 1.6) if not line else o & False; ton = soft(red & o, 1.6) if not line else o & False
    X = -MW + (np.arange(MC[0]) + .5) / PX; Y = MY1 - (np.arange(MC[1]) + .5) / PX; X, Y = np.meshgrid(X, Y); X = cx + X / s; Y = cy + (uy - Y) / s
    return np.stack([pack(sdf(soft(m, 1.8)) if m.any() else np.full(m.shape, -99.), s, X, Y) for m in (o, tee, ton)], -1)
def drawn(outer, teeth=None, tongue=None):   # өөрөө зурах хэлбэр: цэгүүд нэгжээр
    im = []
    for P in (outer, teeth, tongue):
        g = Image.new('L', (2 * MW * Z, (MY1 - MY0) * Z));
        if P is not None: ImageDraw.Draw(g).polygon([((x + MW) * Z, (MY1 - y) * Z) for x, y in P], fill=255)
        im.append(np.asarray(g) > 0)
    X = (np.arange(MC[0]) + .5) / PX; Y = (np.arange(MC[1]) + .5) / PX; X, Y = np.meshgrid(X, Y); return np.stack([pack(sdf(m) if m.any() else np.full(m.shape, -99.), 1., X, Y) for m in im], -1)
ell = lambda cx, cy, rx, ry, a0=0, a1=2 * np.pi: [(cx + rx * np.cos(t), cy + ry * np.sin(t)) for t in np.linspace(a0, a1, 60)]

def base(who):
    """нүд, хөмсөг, амгүй суурь арьс 480x360 (76..236, 120..240): хамар, хацар, сүүдэр"""
    K = 3; W, H = 480 * K, 360 * K; f = 3 * K; T = lambda P: [((x + 80) * f, (133 - y) * f) for x, y in P]; sk = (255, 184, 122) if who == 'jangar' else (255, 186, 124); im = Image.new('RGB', (W, H), sk)
    def blob(P, col, blur, al, both=True):
        m = Image.new('L', (W, H)); d = ImageDraw.Draw(m); d.polygon(T(P), fill=int(255 * al));
        if both: d.polygon(T([(-x, y) for x, y in P]), fill=int(255 * al))
        im.paste(Image.new('RGB', (W, H), col), (0, 0), Image.fromarray(nd.gaussian_filter(np.asarray(m), blur * f)))
    if who == 'jangar':
        blob([(12, 108), (24, 108), (52, 104), (62, 98), (50, 96), (24, 98), (14, 98)], (240, 146, 88), 1.6, .45); blob(ell(43, 62, 15, 8), (255, 156, 104), 4, .40)   # зовхи, хацар
        blob(ell(0, 60, 13, 7), (240, 150, 96), 1.6, .55, False); blob([(-9, 61), (-4, 63), (0, 62.4), (4, 63), (9, 61), (7, 57.4), (0, 55), (-7, 57.4)], (226, 128, 82), .5, .95, False); blob(ell(5.6, 60.2, 2.6, 1.3), (134, 58, 40), .25, .95); blob(ell(0, 66, 4.4, 2.2), (255, 200, 146), .7, .9, False)
        blob(ell(0, 26.5, 10, 2.4), (232, 138, 88), .8, .75, False)
    else:
        blob([(14, 106), (26, 110), (50, 108), (62, 98), (50, 98), (26, 100)], (246, 152, 96), 1.6, .40); blob(ell(47, 60, 17, 10), (255, 138, 94), 4.5, .55)
        blob(ell(0, 61, 11, 9), (246, 150, 98), 1.4, .45, False); blob([(-8, 58.5), (-5, 61.5), (-1, 60.5), (-2, 56.5), (-6, 56)], (222, 112, 70), .35, .85, False)
        blob([(5.0, 71.5), (8.4, 68), (9.6, 62), (7.4, 57.2), (2.2, 56.2), (5.4, 58.6), (6.8, 62.4), (6.4, 67)], (206, 92, 56), .28, .95, False); blob(ell(.4, 65, 4.6, 2.6), (255, 208, 152), .7, .95, False)
        blob(ell(0, 29, 9, 2.0), (240, 146, 94), .9, .6, False)
        for x, y, r in [(37, 68, 1.9), (44, 70.5, 2.4), (51, 67.5, 1.9), (40.5, 62.5, 2.2), (48, 62, 2.5), (55, 62.5, 1.7), (43, 56, 1.6), (59, 68.5, 1.5)]: blob(ell(x, y, r, r * .86), (238, 116, 72), .30, .80)   # сэвх
    return im.resize((480, 360), Image.LANCZOS)

def build():
    T = np.zeros((1024, 2048, 4), 'uint8'); T[..., 3] = 255; irises = {}; shapes = {}
    for wi, (who, w) in enumerate(WHO.items()):
        src = Image.open(ART + who + '_8.png').convert('RGB'); irises[who] = []
        for i, ex in enumerate(FACES):
            w = dict(WHO[who], who=who, cx=WHO[who]['cx'][i], ey=WHO[who]['ey'][i]); a = up(src.crop((i * 160, 0, i * 160 + 160, 190))); c, ir = eye(a, ex, w); irises[who].append(ir); x, y = i * UC[0], wi * UC[1]; T[y:y + UC[1], x:x + UC[0], :3] = c
            cy = {'jangar': [131, 134, 137, 138, 130, 136, 140, 135], 'munkh': [135, 139, 140, 146, 131, 139, 137, 136]}[who][i]; line = ex in ('calm', 'sad'); m = mouth(a, w['cx'], cy, w['s'], (MW / w['s'], 11 if line else 26), w['y'] - (cy - w['ey']) * w['s'], line=line); shapes[who, ex] = m
        # ярианы амнууд: тусдаа зурсан эгнээнээс. [төв x, төв y, хагас өргөн, хагас өндөр, өндөр нэгж]
        am = up(Image.open(ART + w['am']).convert('RGB')); q = {'jangar': dict(s=.335, m=(132, 84, 95, 30, 41, 1), a=(419, 282, 95, 75, 38, .80), o=(702, 289, 60, 66, 38, .86), e=(133, 289, 85, 40, 40, 1), i=(990, 294, 100, 42, 40, .86)), 'munkh': dict(s=.60, m=(221, 56, 60, 20, 40, .92), a=(985, 57, 60, 48, 36, .82), o=(1126, 62, 36, 42, 36, .84), e=(836, 62, 54, 26, 39, 1), i=(1269, 61, 66, 28, 39, .84))}[who]
        for k in TALK:
            if k == 'u': shapes[who, k] = drawn(ell(0, 38, 8.2, 6.2), None, ell(0, 35.2, 4.6, 2.2)); continue
            x, y, bw, bh, uy, z = q[k]; a = am[max(0, (y - bh - 6)) * Z:(y + bh + 6) * Z, (x - bw - 6) * Z:(x + bw + 6) * Z]; shapes[who, k] = mouth(a, bw + 6, y - max(0, y - bh - 6), q['s'] * z, (bw, bh), uy, ref=np.median(a[:30, :30].reshape(-1, 3), 0), line=k == 'm')
        b = base(who); T[664:1024, wi * 484:wi * 484 + 480, :3] = np.asarray(b); T[664:784, 970 + wi * 164:970 + wi * 164 + 160, :3] = np.asarray(b.resize((160, 120), Image.BOX))
    names = [(who, k) for who in WHO for k in FACES + TALK]
    for i, n in enumerate(names): x, y = i % 11 * MC[0], 2 * UC[1] + i // 11 * MC[1]; T[y:y + MC[1], x:x + MC[0], :3] = shapes[n]
    import face_tseej as TS; C_, irises['tseej'] = TS.cells(UC, PX, UY1, UY0, Z, sdf, pack); b = TS.skin(); T[664:1024, 1300:1780, :3] = np.asarray(b); T[664:784, 1784:1944, :3] = np.asarray(b.resize((160, 120), Image.BOX))   # Алтанцээж: баруун талын сул зайд
    for i, c in enumerate(C_): T[:UC[1], 1152 + i * UC[0]:1152 + (i + 1) * UC[0], :3] = c
    import face_hongor as HG; C_, irises['hongor'] = TS.cells(UC, PX, UY1, UY0, Z, sdf, pack, HG.EYE, HG.BROW, HG.FACES, HG.WIDE)   # Хонгор: Мөнхийн нүдний баруун талын сул зайд
    for i, c in enumerate(C_): T[UC[1]:2 * UC[1], 1152 + i * UC[0]:1152 + (i + 1) * UC[0], :3] = c
    T[984:1016, 1984:2016] = 255
    Image.fromarray(T).save(R + '/game/env/tsarai.png', optimize=True); print('tsarai.png', os.path.getsize(R + '/game/env/tsarai.png'), 2 * UC[1] + 3 * MC[1])
    g = '# tools/build_face.py үүсгэсэн: царай бүрийн солонго [x, y, rx, ry] нэгжээр\nconst FACES := %s\nconst TALK := %s\nconst IRIS := %s\n' % (json.dumps(FACES), json.dumps(TALK), json.dumps({k: v for k, v in irises.items()}))
    g += 'const OWN := %s   # өөрийн царайтай дүр: дараалал\n' % json.dumps({'tseej': TS.FACES, 'hongor': HG.FACES})
    open(R + '/game/d3/tsarai.gd', 'w').write(g); return T, irises
def preview(T, irises, out):   # шэйдэртэй ижил аргаар зурж шалгана: дээр эх зураг, доор нь энэ
    k = 3; O = Image.new('RGB', (8 * 160 * 2, 4 * 380));
    for wi, (who, w) in enumerate(WHO.items()):
        src = Image.open(ART + who + '_8.png').convert('RGB')
        for i in range(14):
            Y, X = np.mgrid[:360, :480]; ux = X / 3. - 80; uy = 133 - Y / 3.; c = T[664:1024, wi * 484:wi * 484 + 480, :3].astype(float); mir = np.abs(ux); e = i if i < 8 else 0
            smp = lambda x0, y0, u, v, ch: (nd.map_coordinates(T[..., ch].astype(float), [y0 + v, x0 + u], order=1) - 127.5) / 127.5 * SPAN
            cu, cv = np.clip(mir * PX, .5, UC[0] - 1), np.clip((UY1 - uy) * PX, .5, UC[1] - 1); ins = (mir < UW) & (uy > UY0) & (uy < UY1); cov = lambda d: (np.clip(.5 + d * 3, 0, 1) * ins)[..., None]
            op, la, br = [cov(smp(e * UC[0], wi * UC[1], cu, cv, ch)) for ch in range(3)]; ir = irises[who][e]; r = np.hypot((mir - ir[0]) / ir[2], (uy - ir[1]) / ir[3]); hl = np.hypot((ux - np.sign(ux) * ir[0] - ir[2] * .30) / (ir[2] * .28), (uy - ir[1] - ir[3] * .24) / (ir[2] * .28))
            eyec = np.where(r[..., None] < 1, A([44., 26, 22]), A([250., 244, 236])); eyec = np.where(hl[..., None] < 1, 255., eyec); c = c * (1 - op) + eyec * op; c = c * (1 - la) + A([22, 14, 14]) * la; c = c * (1 - br) + A([36, 24, 24]) * br
            n = wi * 14 + i; ins = (np.abs(ux) < MW) & (uy > MY0) & (uy < MY1); cu, cv = np.clip((ux + MW) * PX, .5, MC[0] - 1), np.clip((MY1 - uy) * PX, .5, MC[1] - 1); o, t, g = [cov(smp(n % 11 * MC[0], 2 * UC[1] + n // 11 * MC[1], cu, cv, ch)) for ch in range(3)]
            c = c * (1 - o) + A([62, 20, 18]) * o; c = c * (1 - g) + A([224, 86, 62]) * g; c = c * (1 - t) + A([252, 244, 234]) * t
            f = Image.fromarray(c.astype('uint8')).crop(tuple(int(q) for q in (240 - 240 * w['s'], (133 - w['y'] - 46 * w['s']) * 3, 240 + 240 * w['s'], (133 - w['y'] + 114 * w['s']) * 3))).resize((320, 320));
            if i < 8: O.paste(src.crop((int(i * 160 + w['cx'][i] - 80), int(w['ey'][i] - 46), int(i * 160 + w['cx'][i] + 80), int(w['ey'][i] + 114))).resize((320, 320), 3), (i * 320, wi * 700)); O.paste(f, (i * 320, wi * 700 + 330))
            else: O.paste(f.crop((50, 150, 270, 315)), (30 + (i - 8) * 210 + wi * 1280, 1390))
    O.save(out + '/tsarai.png')
if __name__ == '__main__':
    T, ir = build(); print(json.dumps(ir))
    if len(sys.argv) > 1: preview(T, ir, sys.argv[1])
