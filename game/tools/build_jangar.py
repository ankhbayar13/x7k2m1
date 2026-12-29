#!/usr/bin/env python3
"""Жангарын одоогийн загвар (game/d3/jangar.glb): гар, нүүр, чих, үс, дээл, зах, бүс, гутал. 2026-12-29-нд эзэн зургийг нь хараад зөвшөөрсөн.
build3d.py-ийн яс, хэрэгсэл, будгийг хэрэглэнэ; өөр дүр (Хонгор, Мөнх ...) build3d.py-ийн хуучин хэлбэрээр үлдэнэ. Торыг Blender-ээр цөөлж, нугалааны сүүдрийг цэгийн өнгөнд шингээнэ.
python3 game/tools/build_jangar.py   (pip install bpy; numpy, scipy, pillow, scikit-image). Дараа нь godot --headless --import"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, bpy
import build3d as B
from build3d import *
OLD = {k: list(v) for k, v in M.items()}; M.clear(); M.update({k: [] for k in OLD})
BONE = lambda x: BN[int(x[4][0, 0])]
def mesh(n):
    global CUR; CUR = B.CUR = n

# ---------- толгой, чих, үс
def ear(s):
    """чих: гадна нугалаа, дотор нугалаа, хонхор, урд товгор, дэлбээ. th: 0 ар, 90 дээш, 180 урд"""
    nt = 40; th = np.arange(nt) / nt * 2 * np.pi; c, q = np.cos(th), np.sin(th); rr = [.0, .16, .30, .42, .52, .61, .70, .78, .85, .91, .965, 1.0]
    low = smooth(-q, .45, .85); fr = smooth(-c, .55, .92) * (1 - smooth(abs(q), .25, .6)); Rz = 17.5 * (1 + .10 * q) * np.where(q < 0, 1 - .30 * low, 1); Ry = np.where(q > 0, 28., 29.)
    rows = []; col = []; ol = []
    for i, r in enumerate(rr):
        rim = 8.5 * np.exp(-((r - .905) / .085) ** 2) * (1 - low) * (1 - .55 * fr); anti = 6.0 * np.exp(-((r - .60) / .10) ** 2) * smooth(c, -.35, .25) * (1 - low * .8); trag = 6.5 * np.exp(-((r - .62) / .15) ** 2) * fr
        h = 1.2 + rim + anti + trag + low * 6.0 * smooth(np.full(nt, r), .35, .62) - 5.0 * np.exp(-(r / .40) ** 2); h = np.where(r >= 1, 3.0 + low * 1.5, h)
        rows.append(np.stack([c * Rz * r - 1.5 * (1 - r), q * Ry * r - 1.5 * (1 - r), h], -1)); d = np.clip((7.0 - h) / 9.5, 0, 1) * (r < .95); d = d * (1 - .5 * low); col.append(SKIN * (1 - d[:, None]) + SKIN2 * .93 * d[:, None]); ol.append(np.full(nt, 1. if r > .93 else 0.))
    for r, h in ((.93, -3.), (.66, -9.), (.42, -24.)): rows.append(np.stack([c * Rz * r, q * Ry * r, np.full(nt, h)], -1)); col.append(np.tile(SKIN * .93, (nt, 1))); ol.append(np.ones(nt))
    L = np.concatenate(rows); F = grid(len(rows), nt); a = np.radians(26); lean = np.radians(9); bk, up = L[:, 0] * np.cos(lean) + L[:, 1] * np.sin(lean), L[:, 1] * np.cos(lean) - L[:, 0] * np.sin(lean)
    x = 74.5 + bk * np.sin(a) + L[:, 2] * np.cos(a); z = -13 - bk * np.cos(a) + L[:, 2] * np.sin(a); add(hp(x * s, 72 + up, z), F, np.concatenate(col), 'head', shade=.62, out=hp(60 * s, 72, -20), skin=1, ol=np.concatenate(ol))
def head():
    yy = np.unique(np.r_[[-3, 0, 4, 9, 15], np.linspace(22, 50, 6), np.linspace(50, 104, 14), np.linspace(114, 219, 8 if HAIR != 'kekul' else 13)]); n = 60 if HAIR == 'kekul' else 44; V = []; V_ = []
    if HAIR == 'kekul': yy = np.unique(np.r_[[-3, 0, 4, 9, 15], np.linspace(21, 104, 25), np.linspace(111, 219, 15)])
    t = np.arange(n) / n * 2 * np.pi
    if HAIR == 'kekul': t = np.pi / 2 + t - .45 * np.sin(t)
    for y in yy:
        c0 = min(20., (zf(y) + zb(y)) / 2 + 8); ex = 2.12 + .25 * np.exp(-((y - 88) / 26) ** 2) if y < 170 else 2.0
        c, s = np.cos(t), np.sin(t); x = np.sign(c) * abs(c) ** (2 / ex) * wx(y); z = np.sign(s) * abs(s) ** (2 / ex); z = c0 + np.where(z > 0, z * (zf(y) - c0), z * (c0 - zb(y)))
        if y > 0:  # хамар, уруул, нүдний хонхор
            f = np.where(s > 0, 1, 0); z = z + f * (NOSE * np.exp(-(x / 9.5) ** 2 - ((y - 60) / np.where(y > 60, 15, 7)) ** 2) + 5 * np.exp(-(x / 8) ** 2 - ((y - 82) / 14) ** 2) + 4 * np.exp(-(x / 20) ** 2 - ((y - 40) / 7) ** 2) + 3 * np.exp(-(x / 40) ** 2 - ((y - 116) / 10) ** 2) - 4 * np.exp(-((abs(x) - 34) / 18) ** 2 - ((y - 88) / 12) ** 2))
        V_.append(np.stack([x, np.full(n, y), z], -1))
        if HAIR == 'kekul' and y > 0:   # хамрын нуруу, самсаа, хацрын яс, хацрын хонхор, эрүү
            g = lambda cx, cy, wx_, wy: np.exp(-((abs(x) - cx) / wx_) ** 2 - ((y - cy) / wy) ** 2) * f
            z = z + 2.4 * g(0, 82, 6.0, 13) + 1.4 * g(8, 58, 4.5, 5) + 2.6 * g(0, 9, 13, 8) - 1.8 * g(0, 26, 15, 5)
            q = 3.6 * g(47, 70, 13, 10) - 3.0 * g(49, 42, 13, 13); x = x + np.sign(x) * q * .55; z = z + q * .75
        V.append(np.stack([x, np.full(n, y), z], -1))
    P = np.concatenate(V); F = grid(len(yy), n); o = len(P); cap2 = A([[0, -3.2, 66], [0, 220, 4]]); P = np.r_[P, cap2]; P_ = np.r_[np.concatenate(V_), cap2]
    j = np.arange(n); F = np.r_[F, np.c_[(len(yy) - 1) * n + j, (len(yy) - 1) * n + (j + 1) % n, np.full(n, o + 1)], np.c_[(j + 1) % n, j, np.full(n, o)]]
    px, py = P[:, 0] + 156, 253 - P[:, 1]; u = (px - FBOX[0]) / (FBOX[2] - FBOX[0]); v = (py - FBOX[1]) / (FBOX[3] - FBOX[1])
    SNH = (P - A([0, 78, -30])) * A([1., .55, 1.05]) + A([0, 34, 26]); neck = smooth(-P[:, 1], -16, 2)[:, None]; uv = np.stack([u, v], -1); bald = np.zeros((len(P), 1))
    if HAIR == 'kekul': bald = (smooth(P[:, 1], np.interp(P[:, 2], [-40, 0], [6, 84]), np.interp(P[:, 2], [-40, 0], [24, 112])) * smooth(-(P[:, 2] - np.interp(P[:, 1], [90, 130, 160, 195, 220], [10, 16, 26, 40, 52])), -26, 22))[:, None]; bald = bald ** 1.15
    tone = SKIN
    if HAIR == 'kekul':   # гадаргын шинэ хэлбэрийн зөөлөн сүүдэр (будаг дээр)
        def vn(Q): fn = np.cross(Q[F[:, 1]] - Q[F[:, 0]], Q[F[:, 2]] - Q[F[:, 0]]); m = np.zeros_like(Q); [np.add.at(m, F[:, i], fn) for i in range(3)]; m *= np.sign((m * (Q - A([0, 100, 0]))).sum(1, keepdims=True)); return m / (np.linalg.norm(m, axis=1, keepdims=True) + 1e-9)
        dl = np.clip(-((vn(P) - vn(P_)) @ A([0, .75, .45])), 0, 1); dl = smooth(dl, .03, .50)[:, None] * .40; X_, Y_ = abs(P[:, 0]), P[:, 1]; G_ = lambda cx, cy, a_, b_: np.exp(-((X_ - cx) / a_) ** 2 - ((Y_ - cy) / b_) ** 2) * (P[:, 2] > 0); dl = np.clip(dl + (.50 * G_(10.5, 80, 4.5, 13) + .55 * G_(52 - (Y_ - 50) * -.35, 50, 9, 13) + .30 * G_(0, 49, 6, 3.5) + .35 * G_(0, 21, 12, 4))[:, None], 0, .8); tone = SKIN * (1 - dl) + A((236, 146, 92)) / 255 * dl
    fr = (P[F][:, :, 2] > 14).all(1)   # нүүрний UV: 0..1 = FBOX, build_face.py-ийн суурь зураг
    add(hp(*P.T), F[fr], tone * (1 - bald) + SHAVE * bald, 'head', mesh='face', uv=uv, shade=.42, out=hp(0, 100, 0), skin=1, sn=SNH, ol=1. * (P[:, 1] > 5)); add(hp(*P.T), F[~fr], (tone * (1 - bald) + SHAVE * bald) * (1 - neck) + SKIN2 * neck, 'head', shade=.42, out=hp(0, 100, 0), skin=1, sn=SNH, ol=1. * (P[:, 1] > 5))
    # эрүүний тасралтгүй хар зураас: чихний доороос эрүү хүртэл (зургийнх шиг)
    L_ = []
    for q in np.linspace(0, 1, 21):
        y = 46 * (1 - q) ** 2.7 - 1.8; c0 = min(20., (zf(y) + zb(y)) / 2 + 8); g = (-.10 + 1.10 * q ** 1.7) if HAIR != 'kekul' else (-.42 + 1.42 * q ** 1.30); ex = 2.12; L_.append(hp(wx(y) * max(0, 1 - abs(g) ** ex) ** (1 / ex) * (1.005 if HAIR != 'kekul' else 1.03), y - (HAIR == 'kekul') * .4, c0 + (zf(y) - c0) * g * (1. if HAIR != 'kekul' else 1.012) + (2.4 * np.exp(-((wx(y) * max(0, 1 - abs(g) ** ex) ** (1 / ex)) / 13) ** 2) if HAIR == 'kekul' else 0)))
    L_ = A(L_); L_ = np.r_[L_, mirror(L_[:-1])[::-1]]; kk = np.linspace(0, 1, len(L_)); pipe(L_, .0004 + .0013 * smooth(np.minimum(kk, 1 - kk), 0, .18), A((.13, .07, .06)), 'head'); M[CUR][-1][7][:, 0] = 0
    for s in (1, -1):  # чих
        if HAIR == 'kekul':
            ear(s)
        else:
            a = np.radians(24) * s; rot = A([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); 
            V, F = ball((0, 0, 0), (9, 30 * EAR, 20 * EAR), 26, 18, rot); V[:, 1] *= 1 + .1 * np.sign(V[:, 1]); add(hp(V[:, 0] + (76 + EARX) * s, V[:, 1] + 72, V[:, 2] - 14), F, SKIN, 'head', shade=.7, out=hp((76 + EARX) * s, 72, -14), skin=1)
            V, F = ball((0, 0, 0), (6.5, 20, 12), 18, 13, rot); add(hp(V[:, 0] + (80.5 + EARX) * s, V[:, 1] + 75, V[:, 2] - 11), F, SKIN2 * .93, 'head', shade=.7, out=hp((80.5 + EARX) * s, 75, -11), skin=1, ol=0)
            V, F = ball((0, 0, 0), (6, 9, 6), 12, 9, rot); add(hp(V[:, 0] + (82.5 + EARX) * s, V[:, 1] + 70, V[:, 2] - 8), F, SKIN * .97, 'head', shade=.7, out=hp((82.5 + EARX) * s, 70, -8), skin=1, ol=0)
    V, F, _, k = tube((0, .69, -.012), (0, .79, -.006), .047, .043, 20, 6); add(V, F, np.where(k[:, None] > .4, SKIN2, SKIN * .95), 'head', shade=.6, skin=1)
def kekul():
    """духан дээрх кекүл: оройноос эхэлж урагш унжаад нэг үзүүрт нийлнэ; чихний дээгүүр богино үс, чихний араас мөр хүртэл сүлжээ, мөнгөн боолт"""
    ctr = hp(0, 150, 10); rng = np.random.RandomState(7); px = lambda L: [hp(*map(float, q)) for q in L]; T1 = A([.86, .86, .95])
    top = lambda k: (.34 + .66 * np.sin(np.clip(k / .52, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 2.5, 0, 1) ** 1.0 + .003
    # дотор тал нь: завсраар арьс цухуйлгахгүй бөөн
    k = np.linspace(0, 1, 9); C = A(px([(0, 212, -6), (0, 213, 24), (0, 206, 54), (0, 192, 80), (0, 172, 98), (0, 153, 105), (0, 138, 106), (0, 127, 105), (0, 119, 104)])); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); X = np.tile(A([1., 0, 0]), (9, 1)); w = A([6, 24, 35, 40, 38, 31, 21, 11, 3]) * U; V, F, t, _ = loft(C, X, np.cross(X, T), w, A([4, 12, 17, 19, 17, 13, 9, 6, 2]) * U, A([4, 12, 17, 19, 17, 13, 9, 6, 2]) * U, 16); add(V, F, HB * .62, 'head', sn=V - ctr, ol=0)
    def lk(L, w, tex='hair', c=1., th=.36, m=14, soft=.60, ol=(.35, 1.)): strand(px(L), w * U, 'head', ctr, tex=tex, c=T1 * c, th=th, m=m, n=8, ol=ol, soft=soft, prof=top)
    for sd in (1, -1):
        lk([(sd * 5, 212, -14), (sd * 26, 211, 24), (sd * 41, 196, 54), (sd * 45, 174, 76), (sd * 41, 149, 87)], 19, 'hair2')      # захын богино, салаа үзүүртэй
        lk([(sd * 4, 217, -12), (sd * 21, 222, 28), (sd * 34, 211, 66), (sd * 36, 182, 96), (sd * 24, 134, 103)], 20, c=.96)
        lk([(sd * 2, 219, -10), (sd * 11, 229, 30), (sd * 17, 220, 75), (sd * 18, 187, 112), (sd * 8, 120, 110)], 19)
    lk([(0, 220, -10), (-3, 232, 34), (-2, 226, 82), (1, 189, 118), (0, 111, 111)], 16, c=1.05)
    # дээд нарийн давхарга
    thin = lambda L, w, c: lk(L, w, c=c, th=.42, m=14, soft=.5, ol=(.0, .9))
    thin([(3, 221, -6), (9, 236, 34), (13, 229, 82), (13, 194, 119), (5, 127, 114)], 6.5, 1.16); thin([(-3, 221, -6), (-12, 235, 32), (-15, 227, 80), (-13, 190, 118), (-7, 130, 113)], 6, 1.10)
    for sd in (1, -1): thin([(sd * 8, 219, -8), (sd * 26, 226, 28), (sd * 37, 212, 66), (sd * 39, 182, 96), (sd * 31, 143, 101)], 6.5, 1.12); thin([(sd * 14, 215, -10), (sd * 38, 209, 24), (sd * 48, 190, 54), (sd * 50, 168, 73), (sd * 48, 143, 82)], 6.5, 1.06)
    # чихний дээгүүр, урдуур богино үс
    sp = lambda k: (.70 + .30 * np.sin(np.clip(k / .4, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 3.2, 0, 1) ** .8 + .003
    for sd in (1, -1):
        q = lambda L: [hp(sd * x, y, z) for x, y, z in L]; E = lambda L, w, c=1., th=.32, tex='hair2', ol=(.3, .9), m=9, n=6, soft=.6: strand(q(L), w * U, 'head', ctr, nr=(sd, .05, 0), tex=tex, c=T1 * c, th=th, m=m, n=n, ol=ol, soft=soft, prof=sp)
        E([(83, 126, 4), (81, 106, 10), (77, 84, 14), (70.5, 56, 21)], 16)                                      # сахал үс
        cb = lambda k: (.10 + .90 * np.sin(np.clip(k / .45, 0, 1) * np.pi / 2)) * (1 - .35 * smooth(k, .6, 1.)) + .003
        for L, w, c in [([(80, 98, 24), (84, 113, 6), (87, 114, -18), (89, 105, -38)], 12, .92), ([(79, 110, 29), (85, 124, 6), (88, 122, -20), (89, 107, -40)], 10, 1.0), ([(79, 121, 27), (86, 133, 2), (88, 128, -24), (89, 108, -42)], 8.5, 1.06), ([(82, 131, 18), (86, 139, -6), (88, 130, -29), (88, 108, -44)], 7, .96)]:
            strand(q(L), w * U, 'head', ctr, nr=(sd, .05, 0), tex='hair2', c=T1 * c, th=.42, m=12, n=8, ol=(.0, .75), soft=.55, prof=cb)
        # сүлжээ: зөрж давхарласан гогцоо
        bn = lambda V: (lambda a: [('brL1' if sd > 0 else 'brR1', 1 - a + 1e-6), ('brL2' if sd > 0 else 'brR2', a)])(smooth(-V[:, 1], -.800, -.748))
        path = lambda f: A([np.interp(f, [0, .3, .7, 1], [88, 97, 98, 94]), 108 - 70 * f, np.interp(f, [0, .4, 1], [-40, -41, -30])])
        N_ = 5
        for i in range(N_):
            f = (i + .35) / N_; w = np.interp(f, [0, .35, 1], [13, 13, 9.5])
            for a in (1, -1):
                c_ = path(min(1, f + (.5 / N_ if a < 0 else 0))) + A([a * w * .30 * sd, 0, a * w * .42]); an = np.radians(38 * a); rx = A([[1, 0, 0], [0, np.cos(an), -np.sin(an)], [0, np.sin(an), np.cos(an)]]); V, F = ball((0, 0, 0), (w * .74, w * .98, w * .62), 14, 11, rx); W_ = hp(V[:, 0] * 1. + c_[0] * sd, V[:, 1] + c_[1], V[:, 2] + c_[2]); u = np.arctan2(V @ rx[:, 0], V @ rx[:, 2]) / np.pi * .5 + .5; add(W_, F, T1 * .92, bn(W_), uv=uvr('hair', u, .5 - (V @ rx[:, 1]) / (w * 2.3)), out=hp(c_[0] * sd, c_[1], c_[2]), ol=.8, shade=.8)
        # боолт, үзүүрийн сэвлэг
        o, e = hp(94 * sd, 39, -30), hp(95 * sd, 17, -29); b2 = 'brL2' if sd > 0 else 'brR2'; pr = curve([0, .10, .22, .30, .70, .78, .90, 1], [10.6, 12.2, 12.2, 11.0, 11.0, 12.2, 12.2, 10.6]); V, F, t, k = tube(o, e, 0, 0, 22, 12, lambda k: pr(k) * U); eng = (np.sin(t * 7) > .55) * (np.abs(k - .5) < .20); add(V, F, SIL_ * (1 - .50 * eng - .34 * (np.exp(-((k - .27) / .05) ** 2) + np.exp(-((k - .73) / .05) ** 2)))[:, None], b2, shade=.6, ol=.9)
        tl = lambda k: (.42 + .58 * np.sin(np.clip(k / .55, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 2.4, 0, 1) ** .9 + .003; c2 = hp(95 * sd, -4, -31)
        for dx, dz, L_, w in [(0, 0, -39, 13), (7, 5, -28, 9), (-7, 4, -30, 9), (3, -8, -33, 9)]: strand([hp((95 + dx * .3) * sd, 21, -30 + dz * .3), hp((96 + dx) * sd, 7, -31 + dz), hp((96 + dx) * sd, -11, -32 + dz), hp((96 + dx * .2) * sd, L_, -34 + dz * .3)], w * U, b2, c2, nr=(.6 * sd, 0, 1), tex='hair', c=T1, th=.80, m=9, n=8, ol=(.4, 1.), soft=.5, prof=tl)

# ---------- дээл, зах, ханцуй, бүс, хормой, гутал
def torso():
    y = np.linspace(.440, .712, 13); k = A([.440, .458, .49, .54, .60, .645, .672, .692, .704, .712])
    rx = curve(k, [.098, .100, .103, .106, .112, .114, .106, .080, .058, .046])(y); zF = curve(k, [.070, .073, .078, .083, .084, .078, .070, .058, .050, .044])(y); zB = curve(k, [.066, .068, .071, .077, .080, .077, .070, .056, .048, .042])(y)
    m = len(y); P = np.c_[np.zeros(m), y, np.full(m, -.004)]; n = 40
    V, F, t, K = loft(P, np.tile(A([1., 0, 0]), (m, 1)), np.tile(A([0, 0, 1.]), (m, 1)), rx, zF, zB, n, 2.35)
    # урд, арын зургийг тус тусад нь наана: заагийн цэгүүдийг давхарлана
    c = V[F].mean(1)[:, 2] >= -.004
    for f, im, sx, cx in ((F[c], 'tf', 1, 134), (F[~c], 'tb', -1, 120)):
        w, h = RECT[im][2:]; u = (sx * V[:, 0] / 1.0e-3 * .96 + cx) / w; v = 1 - (V[:, 1] - .437) / (.292 * 1.0); q = smooth(V[:, 1], .47, .54); add(V, f, 1., [('belly', 1 - q + 1e-6), ('chest', q)], uv=uvr(im, u, v), out=(0, .58, 0), shade=.85)
    # зах
    n = 34; a = np.linspace(np.radians(90 + 21), np.radians(450 - 21), n); hs = np.linspace(-.35, 1, 7); fe = lambda a: np.exp(-((np.abs(np.angle(np.exp(1j * (a - np.pi / 2)))) - np.radians(21)) / .22) ** 2)
    def cp(a, h, o):   # h: 0 суурь, 1 дээд ирмэг
        rx_ = .0525 + .0095 * h + .0018 * np.sin(np.clip(h, 0, 1) * np.pi) + o; rz = np.where(np.sin(a) > 0, .0565 + .004 * h, .0540 + .006 * h) + o; return np.stack([np.cos(a) * rx_, .698 + .046 * h + .010 * h * -np.sin(a) - .0065 * fe(a) * np.clip(h, 0, 1) ** 3, np.sin(a) * rz - .006], -1)
    ctr = A([0, .72, -.006])
    for o, col, flip in ((.0042, BLUE, 1), (-.0034, DBLUE, 0)):
        V = np.concatenate([cp(a, h, o) for h in hs]); F = grid(7, n, False); H_ = np.repeat(hs, n); q = V[F].mean(1); a_, b_, c_ = [V[F[:, i]] for i in range(3)]; d = (np.cross(b_ - a_, c_ - a_) * ((q - ctr) * A([1, 0, 1]))).sum(1); F = np.where((d < 0)[:, None] == bool(flip), F[:, ::-1], F)
        sh = 1 - .16 * smooth(H_, .55, .95) - .14 * smooth(-H_, -.2, .25); add(V, F, col * sh[:, None], 'chest', out=ctr if flip else None, ol=(1 - smooth(H_, .35, .7)) if flip else 0)
        if not flip: x = M[CUR][-1]; M[CUR][-1] = (x[0], -x[1] if (x[1] * ((x[0] - ctr) * A([1, 0, 1]))).sum() > 0 else x[1]) + x[2:6] + (F,) + x[7:]
    # алтан хөвөө: энгэрийн уулзвараас V-ээр өгсөж, захыг тойроод буцаж ирнэ
    def onf(x, y): yy_ = np.asarray(y, float); return np.c_[x, yy_, curve(k, [.070, .073, .078, .083, .084, .078, .070, .058, .050, .044])(yy_) * np.clip(1 - np.abs(np.asarray(x) / rx_f(yy_)) ** 2.35, 0, 1) ** (1 / 2.35) - .004]
    rx_f = curve(k, [.098, .100, .103, .106, .112, .114, .106, .080, .058, .046]); kv = np.linspace(0, 1, 6); vy = .640 + (.692 - .640) * kv; vx = .0008 + .0165 * kv ** .85; vz = onf(vx, vy) + A([0, 0, .0016]); up_ = cp(np.full(4, a[-1]), np.linspace(.15, .86, 4), .0004); up_ = up_[np.argsort(up_[:, 1])]
    side = lambda sg: np.r_[vz, up_] if sg > 0 else mirror(np.r_[vz, up_]); rt_, lf_ = side(1), side(-1)
    if up_[0, 0] < 0: rt_, lf_ = lf_ * 1., rt_ * 1.; rt_[:6], lf_[:6] = vz * A([-1, 1, 1]), vz
    E_ = np.r_[lf_, cp(a, 1., .0004)[2:-2] if cp(a[:1], 1., 0)[0, 0] * lf_[-1, 0] > 0 else cp(a, 1., .0004)[2:-2][::-1], rt_[::-1]]
    for _ in range(2): E_ = np.r_[E_[:1], np.stack([E_[:-1] * .75 + E_[1:] * .25, E_[:-1] * .25 + E_[1:] * .75], 1).reshape(-1, 3), E_[-1:]]
    sl = np.r_[0, np.cumsum(np.linalg.norm(np.diff(E_, axis=0), axis=1))]; g_ = np.linspace(0, sl[-1], 64); E_ = np.stack([np.interp(g_, sl, E_[:, i]) for i in range(3)], -1); rr_ = .0060 - .0012 * np.exp(-(np.minimum(g_, sl[-1] - g_) / .02) ** 2); pipe(E_, rr_, GOLD, 'chest', n=7)
def arm(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; d = (b - a) / np.linalg.norm(b - a); ref = (0, 0, 1)
    top = a - d * .030; L_ = np.linalg.norm(b - a) + .030 + .012; bot = top + d * L_
    pr = curve([0, .1, .25, .5, .78, 1], [.012, .036, .049, .053, .060, .066]); V, F, t, k = tube(top, bot, 0, 0, 38, 13, pr, ref, .95)
    en = smooth(k, .16, .36) * (1 - smooth(k, .60, .73)); ph = np.sin(t * 2 + k * 13 + .6) * .6 + np.sin(t * 3 - k * 8) * .4; ax_ = top + np.outer((V - top) @ d, d); rd = V - ax_; rd /= np.linalg.norm(rd, axis=1, keepdims=True) + 1e-9; V = V + rd * (ph * en * .0034)[:, None]   # үрчлээ
    
    band = (k > .74); add(V * m, F, BLUE * (1 - .12 * smooth(-ph * en, .05, .85) + .06 * smooth(ph * en, .3, .9))[:, None], [('uarm' + S_, .02 + .98 * smooth(k, .0, .28)), ('chest', 1 - smooth(k, .0, .28) + 1e-6)], out=(top + bot) / 2 * m)
    # ханцуйн хээ: тусдаа нимгэн цагираг
    k0, k1 = .755, .90; n = 36; tt = np.linspace(0, 2 * np.pi, n + 1); x = np.cross(d, ref); x /= np.linalg.norm(x); z = np.cross(x, d); ks = np.linspace(k0, k1, 3)
    V = np.concatenate([top + d * L_ * q + (np.cos(tt)[:, None] * x + np.sin(tt)[:, None] * z * .95) * (pr(q) + .0042) for q in ks]); uv = np.concatenate([uvr('mea', tt / (2 * np.pi), np.full(n + 1, i / 2)) for i in range(3)]); add(V * m, grid(3, n + 1, False), 1., 'uarm' + S_, uv=uv, out=(top + d * L_ * .82) * m, ol=0)
    V, F, _, _ = ring(bot - d * .006, d, .0635, .006, .011, 28, .95); add(V * m, F, GOLD, 'uarm' + S_, out=(bot - d * .006) * m)
    V, F, _, _ = tube(bot + d * .0052, bot + d * .0056, .0625, .0625, 24, 2, None, ref, .95); add(V * m, F, DBROWN * .8, 'uarm' + S_)
    # шуу, бугуйвч
    e = (c - b) / np.linalg.norm(c - b); V, F, _, _ = tube(b - d * .03, b + e * .05, .036, .036, 18, 6); add(V * m, F, BROWN * .85, [('uarm' + S_, .35), ('farm' + S_, .65)])
    b0 = b + e * .010; V, F, t, k = tube(b0, c - e * .002, .044, .032, 40, 8, lambda k: .044 - .012 * k ** .85 + .0012 * np.sin(k * np.pi * 3), ref, .98); add(V * m, F, BROWN * (1.08 - .26 * np.exp(-((k - .02) / .09) ** 2) - .24 * np.exp(-((k - .66) / .05) ** 2) - .22 * np.exp(-((k - .96) / .07) ** 2) - .26 * np.exp(-((np.abs(np.angle(np.exp(1j * (t - np.pi / 2)))) - 1.15) / .10) ** 2))[:, None], 'farm' + S_)
    for q, r, h in ((.05, .0436, .0085), (.66, .0362, .0042), (.95, .0328, .0078)): p = b0 + (c - b0) * q; V, F, _, _ = ring(p, e, r, .0058 if q != .66 else .0040, h, 40, .98); add(V * m, F, GOLD if q != .66 else GOLD * .93, 'farm' + S_, out=p * m)
    p = b0 + (c - b0) * .34 + z * .0385; V, F = ball(p - z * .0012, (.0112, .0112, .0045), 18, 8); add(V * m, F, DBROWN * 1.15, 'farm' + S_, out=p * m, ol=0); V, F = ball(p, (.0082, .0082, .0066), 16, 9); add(V * m, F, GOLD, 'farm' + S_, out=p * m)
    V, F, _, _ = tube(c - e * .012, c + e * .014, .028, .029, 16, 4); add(V * m, F, DBROWN, 'hand' + S_)
def cloth_strip(P, w, th, col, bones, fold=None, nu=9, slant=0.):   # нугалаатай даавууны зурвас: P төв шугам, w хагас өргөн
    m = len(P); k = np.linspace(0, 1, m); u = np.linspace(-1, 1, nu); K, U_ = np.meshgrid(k, u, indexing='ij'); f = fold(K, U_) if fold else 0 * K; w = np.broadcast_to(w, (m,))
    C = P[:, None] + np.stack([U_ * w[:, None], -slant * U_ * K ** 3, f], -1); B_ = C - A([0, 0, th]); C = C.reshape(-1, 3); B_ = B_.reshape(-1, 3); G = grid(m, nu, False); ed = np.r_[np.arange(m) * nu, (m - 1) * nu + np.arange(1, nu), (np.arange(m)[::-1] * nu + nu - 1)[1:], np.arange(nu)[::-1][1:]]; o = len(C)
    F = np.r_[G, G[:, ::-1] + o, np.stack([np.r_[ed[:-1], ed[1:]], np.r_[ed[1:], ed[1:] + o], np.r_[ed[:-1] + o, ed[:-1] + o]], -1)]; fr = 1 - .34 * smooth(-f / (np.abs(f).max() + 1e-9), .1, .9); c_ = np.r_[fr.ravel(), fr.ravel() * .7]
    q = smooth(np.r_[K.ravel(), K.ravel()], .4, .8); add(np.r_[C, B_], F, col * c_[:, None], bones(q))
def belt():
    y0 = .452; m = 14; k = np.linspace(0, 1, m); env = (1 - np.abs(2 * k - 1) ** 5) ** .5; P = np.c_[np.zeros(m), y0 - .038 + .076 * k, np.full(m, -.004)]; bl = .001 + .0095 * env
    V, F, t, K = loft(P, np.tile(A([1., 0, 0]), (m, 1)), np.tile(A([0, 0, 1.]), (m, 1)), .1025 + bl, .0800 + bl, .0850 + bl, 62, 2.3)
    fr = np.exp(-((np.angle(np.exp(1j * (t - np.pi / 2 - .12)))) / .50) ** 2); ph = K * 3.2 + .22 * np.sin(t * 2 + .5) + .12 * np.sin(t * 3 + 1.); fd = np.abs(np.sin(ph * np.pi)) ** .55; ee = 1 - np.abs(2 * K - 1) ** 6
    o = V - np.c_[np.zeros(len(V)), V[:, 1], np.full(len(V), -.004)]; o /= np.linalg.norm(o, axis=1, keepdims=True) + 1e-9; V = V + o * ((fd - .5) * .0062 * ee)[:, None]; V[:, 1] = y0 + (V[:, 1] - y0) * (1 - .22 * fr) + np.sin(t * 2) * .0025
    W2 = [('pelvis', .5), ('belly', .5)]; add(V, F, RED * (1 - .24 * (1 - smooth(fd, .05, .80)) * ee + .05 * smooth(fd, .85, 1))[:, None], W2, out=(0, y0, 0)); c = A([-.012, y0 - .001, .095])
    # зангилаа: дотогш эргэсэн ороолт
    V, F = ball(c, (.0315, .0310, .0215), 30, 18); add(V, F, RED * (1 - .22 * smooth(-(V[:, 1] - c[1]) / .031, .1, .9))[:, None], W2, out=c)
    for an, w_, of, cc in ((58, .0125, .004, 1.04), (118, .0095, -.013, .93)):   # дээгүүр нь ороосон хоёр давхар даавуу
        g = np.radians(np.linspace(-8, 188, 13)); dr = A([np.cos(np.radians(an)), np.sin(np.radians(an)), 0]); sd = A([-dr[1], dr[0], 0]); C = c + np.outer(np.cos(g) * .0325, dr) + np.outer(np.sin(g) * (.0245 if an < 90 else .0225), A([0, 0, 1.])) + sd * of; Z = np.outer(np.cos(g), dr) + np.outer(np.sin(g), A([0, 0, 1.])); V, F, t, q = loft(C, np.tile(sd, (13, 1)), Z, w_ * (.55 + .45 * np.sin(np.clip(g, 0, np.pi))), np.full(13, .0052), np.full(13, .004), 18, 2.2); add(V, F, RED * (cc - .16 * smooth(np.abs(np.cos(t)), .75, 1))[:, None], W2, out=C.mean(0))
    for sg, dy, w, l_ in ((1, .006, .0135, .050), (-1, -.004, .0135, .046)):   # зангилаанаас гарсан нугалаа
        kk = np.linspace(0, 1, 7); C = np.stack([c[0] + sg * (.018 + l_ * kk), c[1] + dy + .004 * np.sin(kk * 3), c[2] - .002 - .010 * kk ** 1.5], -1); V, F, t, q = loft(C, np.tile(A([0, 1., 0]), (7, 1)), np.tile(A([0, 0, 1.]), (7, 1)), w * (1 - .93 * kk ** 1.7), .010 * (1 - .8 * kk), np.full(7, .004), 16, 2.); add(V, F, RED * (.97 - .22 * (np.abs(np.cos(t)) > .8))[:, None], W2, out=C.mean(0))
    kn = np.linspace(0, 1, 13); bn = lambda q: [('sash1', 1 - q + 1e-6), ('sash2', q)]
    for x, dxx, L_, w, z, sl, cc, f1 in ((-.024, .022, .100, .0185, .094, -.012, .84, 1.4), (-.040, -.020, .132, .0215, .100, .014, 1., .3)):
        P = np.c_[x + dxx * kn ** 1.2, y0 - .018 - L_ * kn, z + .033 * kn]; cloth_strip(P, w * (.55 + .62 * kn ** .8), .0034, RED * cc, bn, lambda K, U_, f1=f1: .0042 * np.sin(U_ * 5.2 + f1 + K * .8) * (.45 + .55 * K), 11, sl)
def skirt():
    y1, y0 = .446, .194; m, n = 9, 13
    def panel(ac, wt, wb, bone, rt, rb, z1=1.0):  # ac: голын өнцөг; wt, wb: дээд, доод хагас өнцөг
        v = np.linspace(0, 1, m); u = np.linspace(0, 1, n); V = np.zeros((m, n, 3)); SH = np.ones((m, n))
        for i, q in enumerate(v):
            a = ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u); r = rt + (rb - rt) * q ** (.9 if bone in ('skL', 'skR') else 1.18); fo = np.sin(u * np.pi * 5 - np.pi / 2) * np.sin(u * np.pi) ** .6; w = .0050 * fo * q ** 1.3; SH[i] = 1 - .20 * np.clip(-fo, 0, 1) * smooth(q, .10, .55) * (np.abs(2 * u - 1) < .74)
            V[i] = np.stack([np.cos(a) * (r + w), np.full(n, y1 + (y0 - y1) * q) + .012 * q * (np.abs(2 * u - 1) ** 2), np.sin(a) * (r * z1 + w) - .004], -1)
        V = V.reshape(-1, 3); uv = np.stack(np.meshgrid(v, u, indexing='ij')[::-1], -1).reshape(-1, 2); uv = uvr('skirt', 1 - uv[:, 0] if bone != 'x' else uv[:, 0], uv[:, 1]); F = grid(m, n, False); ctr = A([0, .3, 0])
        q = np.repeat(smooth(v, 0, .35), n); W = [(bone, q + 1e-6), ('pelvis', 1 - q)]; add(V, F, SH.reshape(-1, 1) * A([1., 1., 1.]), W, uv=uv, out=ctr, shade=.85, sn=V * A([1., 0, 1.]) / (np.linalg.norm(V * A([1., 0, 1.]), axis=1, keepdims=True) + 1e-9) + A([0, .22, 0]))
        nn = M[CUR][-1][1]; I = V - nn * .0045; add(I, F, DBLUE * .8, W, out=ctr); x = M[CUR].pop(); M[CUR].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
        # ирмэгийн зузаан
        E_ = np.r_[np.arange(m) * n, (m - 1) * n + np.arange(1, n), (np.arange(m)[::-1] * n + n - 1)[1:]]; ne = len(E_); add(np.r_[V[E_], I[E_]], grid(2, ne, False), GOLD * .8, [(bone, np.tile(q[E_], 2) + 1e-6), ('pelvis', 1 - np.tile(q[E_], 2))], out=ctr)
    pi = np.pi
    panel(0, 52, 47.5, 'skL', .0925, .162, .87); panel(pi, 52, 47.5, 'skR', .0925, .162, .87); panel(pi / 2, 56, 42.5, 'skF', .1000, .172, .87); panel(-pi / 2, 56, 42.5, 'skB', .1000, .172, .87)
def leg(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = J['thighL'], J['shinL'], J['footL']
    y = np.linspace(.42, .165, 9); xx = np.interp(y, [c[1], b[1], a[1]], [c[0], b[0], a[0]]); zz = np.interp(y, [c[1], b[1], a[1]], [c[2], b[2], a[2]]); r = curve([.16, .185, .22, .28, .36, .42], [.044, .054, .061, .060, .048, .042])(y); r = r * .96
    V, F, t, k = loft(np.c_[xx, y, zz], np.tile(A([1., 0, 0]), (9, 1)), np.tile(A([0, 0, 1.]), (9, 1)), r, r * 1.02, r * 1.02, 22); q = smooth(V[:, 1], .20, .27); add(V * m, F, NAVY * (1 - .15 * smooth(np.sin(t * 2 + k * 7), .5, 1))[:, None], [('thigh' + S_, q + 1e-6), ('shin' + S_, 1 - q)])
    # түрий
    y = np.linspace(.194, .040, 17); xx = np.interp(y, [c[1], b[1]], [c[0], b[0]]); zz = np.interp(y, [c[1], b[1]], [c[2], b[2]]); wr = curve([.03, .06, .085, .105, .135, .165, .194], [.049, .046, .0455, .050, .0545, .060, .066]); rr = wr(y) + .0030 * np.sin(y * 170) * smooth(-y, -.150, -.105) * smooth(y, .052, .066)
    V, F, t, k = loft(np.c_[xx, y, zz], np.tile(A([1., 0, 0]), (17, 1)), np.tile(A([0, 0, 1.]), (17, 1)), rr, rr * 1.05, rr * 1.06, 34); q = smooth(V[:, 1], .05, .09); fold = smooth(-np.sin(V[:, 1] * 170 + np.cos(t) * .8), .0, .95) * smooth(-V[:, 1], -.158, -.110) * smooth(V[:, 1], .052, .066)
    front = V[:, 2] > np.interp(V[:, 1], y[::-1], zz[::-1]); V[:, 1] -= .018 * np.exp(-((t - np.pi / 2) / .42) ** 2) * smooth(V[:, 1], .145, .194)   # урд захын V ангал
    add(V * m, F, BROWN * (1.12 - .30 * fold - .22 * smooth(-V[:, 1], -.10, -.05) + .10 * smooth(V[:, 1], .13, .18))[:, None], [('shin' + S_, q + 1e-6), ('foot' + S_, 1 - q)])
    a_ = np.linspace(0, 2 * np.pi, 21)[:-1]; ax = lambda h: np.interp(h, [c[1], b[1]], [c[0], b[0]]); az = lambda h: np.interp(h, [c[1], b[1]], [c[2], b[2]])
    top_ = lambda a: .192 - .020 * np.exp(-((((a + np.pi) % (2 * np.pi) - np.pi) - np.pi / 2) / .42) ** 2)
    P = np.stack([ax(.21) + np.cos(a_) * .0665, top_(a_), az(.21) + np.sin(a_) * .0665 * 1.05], -1); V, F, _, _ = closed(P, .0072, .0095); add(V * m, F, GOLD, 'shin' + S_, out=None)
    yy = np.linspace(.174, .078, 7); pipe(np.c_[ax(yy), yy, az(yy) + wr(yy) * 1.05 + .0015] * m, .0078, GOLD, 'shin' + S_)
    # ул мөр: нүүр хэсэг. Хошуу нь тусдаа давхарга, шагайн урд үрчлээтэй
    f = np.unique(np.r_[np.linspace(0, .40, 8), np.linspace(.44, .62, 7), [.645, .662, .678], np.linspace(.74, 1, 7)]); nf = len(f); z = f * .17 - .052; w_ = curve([0, .05, .15, .35, .62, .82, .94, 1], [.014, .036, .045, .048, .056, .0555, .044, .016]); tp_ = curve([0, .06, .2, .42, .6, .8, .93, 1], [.044, .074, .088, .088, .073, .066, .052, .026])
    cap_ = smooth(f, .648, .676) * (1 - .6 * smooth(f, .85, 1.)); cr = np.sin((f - .44) / .18 * np.pi * 3) * (f > .43) * (f < .63); w = w_(f) + .0022 * cap_; top = tp_(f) + .0030 * cap_ + .0022 * cr
    toe = lambda V: np.c_[V[:, 0] + (V[:, 2] - c[2]) * .10, V[:, 1:]]
    P = np.c_[np.full(nf, c[0]), np.full(nf, .016), z + c[2] + .008]; V, F, t, k = loft(P, np.tile(A([1., 0, 0]), (nf, 1)), np.tile(A([0, 1., 0]), (nf, 1)), w, top - .016, np.full(nf, .006), 32, 2.2); V = toe(V); ix = np.minimum((k * (nf - 1)).round().astype(int), nf - 1); fz = f[ix]; up = smooth(V[:, 1], .030, .062)
    add(V * m, F, BROWN * (1.04 + .13 * smooth(fz, .66, .68) - .30 * np.exp(-((fz - .645) / .018) ** 2) - .24 * smooth(-cr[ix], .1, .9) * up - .20 * (1 - smooth(V[:, 1], .018, .034)))[:, None], 'foot' + S_)
    def seam(q, r, lift, lean=0.):   # гутлын гадаргууг дагасан алтан судал
        g = np.linspace(np.radians(4), np.radians(176), 21); e2 = 2 / 2.2; ww, hh = float(np.interp(q, f, w)) + lift, float(np.interp(q, f, top)) - .016 + lift; pipe(toe(np.c_[c[0] + np.cos(g) * np.abs(np.cos(g)) ** (e2 - 1) * ww, .016 + np.sin(g) ** e2 * hh, np.full(21, q * .17 - .052 + c[2] + .008) - lean * np.sin(g)]) * m, r, GOLD, 'foot' + S_, n=6)
    seam(.655, .0040, .0016); seam(.445, .0058, .0020, .010)
    # ул: доод тал нь бараан, дээгүүрээ алтан хөвөөтэй
    n = 40; a_ = np.arange(n) / n * 2 * np.pi; zc, xc = np.sin(a_), np.cos(a_); zz_ = .032 + zc * .092; fw = np.interp((zz_ + .06) / .184, [0, .1, .3, .6, .85, 1], [.034, .049, .052, .062, .060, .044]); base = np.stack([c[0] + np.sign(xc) * np.abs(xc) ** .75 * fw, np.zeros(n), zz_ + c[2] + .008], -1); mid = base.mean(0) * A([1, 0, 1]); LV = [(0., .985), (.0095, 1.), (.0100, 1.03), (.0150, 1.035), (.0195, 1.0)]; V = np.concatenate([mid + (base - mid) * q + A([0, h, 0]) for h, q in LV]); nl = len(LV); V = toe(V); o = len(V); V = np.r_[V, [V[:n].mean(0), V[-n:].mean(0)]]; j = np.arange(n); F = np.r_[grid(nl, n), np.c_[(j + 1) % n, j, np.full(n, o)], np.c_[(nl - 1) * n + j, (nl - 1) * n + (j + 1) % n, np.full(n, o + 1)]]
    add(V * m, F, np.where((V[:, 1] > .0097)[:, None], GOLD * .97, DBROWN * 1.05), 'foot' + S_, out=(c * A([1, 0, 1]) + A([0, .01, .03])) * m)
    for x in (1, -1): p = A([c[0] + x * .053, .044, c[2] - .012]); V, F = ball(p, (.007, .012, .012), 10, 8); add(V * m, F, GOLD, 'foot' + S_, out=p * m)

# ---------- гар: нударга 0, сэлэм барих 1, нээлттэй 2. Орон нутгийн тэнхлэг: -y хурууны зүг, +x эрхий хуруу, +z гарын ар
NAIL = A([255, 204, 160]) / 255
def cap(P,a,b,r0,r1):
    a,b=A(a,float),A(b,float);ab=b-a;t=np.clip(((P-a)@ab)/(ab@ab),0,1);return np.linalg.norm(P-a-t[...,None]*ab,axis=-1)-(r0+(r1-r0)*t)
def smin(a,b,k): h=np.clip(.5+.5*(b-a)/k,0,1);return b+(a-b)*h-k*h*(1-h)
def ell(P,c,r): q=(P-A(c,float))/A(r,float);k=np.linalg.norm(q,axis=-1);return (k-1)*min(r)
FX=[20,6.6,-6.6,-19];LN=[.94,1.05,.98,.78];RR=[1,1.02,.98,.86]
def bones(form):
    L=[]
    for x,l,r in zip(FX,LN,RR):
        i=len(L)
        if form==2:
            fan=[.30,.06,-.13,-.36][i];cu=[.10,.16,.22,.30][i];p=A([x,-47-(1 if i in(1,2) else -2),3.]);pts=[p];an=cu*.4
            for s in (24,16.5,12):
                d=A([fan,-np.cos(an),-np.sin(an)]);d/=np.linalg.norm(d);p=p+d*s*l;pts.append(p);an+=cu
        elif form==0:
            dy=[0,-2,-1,3][i];pts=[A([x,-45,5]),A([x*.97,-67+dy,-4]),A([x*.93,-59+dy,-25]),A([x*.9,-43+dy,-19])]
        else:
            dy=[0,-1,0,2][i];z=-.11*x;pts=[A([x,-44,5]),A([x*.98,-70+dy,-2+z]),A([x*.95,-68+dy,-30+z]),A([x*.92,-47+dy,-35+z])]
        L.append((pts,[8.6*r,8.0*r,7.5*r,6.6*r]))
    T={2:[(17,-12,-4),(31,-30,-9),(41,-47,-13),(46,-61,-15)],0:[(17,-12,-6),(32,-31,-16),(25,-49,-32),(6,-56,-37)],1:[(17,-12,-6),(35,-29,-19),(27,-41,-39),(9,-47,-47)]}[form]
    L.append(([A(p,float) for p in T],[11,9.4,8.6,7.2]));return L
def field(P,form,B=None):
    B=B or bones(form)
    q=P.copy();w=np.interp(-P[...,1],[0,46],[.80,1.0]);q=np.stack([P[...,0]/w,P[...,1],P[...,2]],-1)
    b=np.abs(q-A([0,-27,0]))-A([17,17,4]);D=np.linalg.norm(np.maximum(b,0),axis=-1)+np.minimum(b.max(-1),0)-10.5
    wr=P*A([1,1,1.18]);D=smin(D,cap(wr,(0,40,0),(0,-8,0),20.5,18.5),12)
    D=smin(D,cap(P,(13,-12,-7),(20,-28,-8),11,9),7);D=smin(D,cap(P,(-15,-10,-6),(-17,-32,-6),9.5,8.5),7)
    for x in FX: D=smin(D,ell(P,(x,-45,7.5),(6.6,7.5,6.8)),4)
    if form==0: D=smin(D,ell(P,(1,-49,-9),(23,13,12)),2)
    fs=[]
    for pts,r in B:
        f=1e3
        for i in range(3): f=smin(f,cap(P,pts[i],pts[i+1],r[i],r[i+1]*.93),1.2) if i else cap(P,pts[0],pts[1],r[0],r[1]*.93)
        for i in (1,2): f=smin(f,np.linalg.norm(P-pts[i],axis=-1)-r[i]*1.03,2.0)
        fs.append(f)
    F=A(fs) if P.ndim==2 else np.stack(fs)
    fin=smin(smin(smin(F[0],F[1],1.0),F[2],1.0),F[3],1.0);D=smin(D,fin,4.5);D=smin(D,F[4],3.0 if form<2 else 5.0);return D,F
def grad(P,form,B,e=.35):
    G=np.stack([field(P+e*d,form,B)[0]-field(P-e*d,form,B)[0] for d in np.eye(3)],-1);return G/(np.linalg.norm(G,axis=1,keepdims=True)+1e-9)
def make(form,target):
    B=bones(form);st=2.;ax=[np.arange(-52,70,st),np.arange(-124,24.1,st),np.arange(-62,34,st)]
    P=np.stack(np.meshgrid(*ax,indexing='ij'),-1);D=field(P,form,B)[0];V,F,_,_=measure.marching_cubes(D,0);V=V*st+A([-52,-124,-62])
    me=bpy.data.meshes.new('h');me.from_pydata(V.tolist(),[],F.tolist());me.validate();o=bpy.data.objects.new('h',me);bpy.context.scene.collection.objects.link(o)
    m=o.modifiers.new('d','DECIMATE');m.ratio=target/len(F);bpy.context.view_layer.update()
    ev=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();ev.calc_loop_triangles()
    V=A([v.co[:] for v in ev.vertices]);F=A([t.vertices[:] for t in ev.loop_triangles]);edge=V[:,1]>23.5
    for _ in range(2):
        g=grad(V,form,B);d=field(V,form,B)[0];V=np.where(edge[:,None],V,V-g*np.clip(d,-1,1)[:,None])
    G=grad(V,form,B);fn=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])
    if (fn*G[F[:,0]]).sum()<0: F=F[:,::-1]
    d,f=field(V,form,B);s=np.sort(f,0);cr=np.exp(-((s[1]-s[0])/2.0)**2)*(s[0]<2.5)
    ao=np.mean([np.clip(field(V+G*h,form,B)[0]/h,0,1) for h in (4,9)],0);dark=np.clip(np.maximum(cr*.75,(1-ao)*.9),0,.85)
    warm=np.zeros(len(V))
    for pts,r in B:
        for i in (1,2,3): warm=np.maximum(warm,np.exp(-(np.linalg.norm(V-pts[i],axis=1)/(r[i]*1.25))**4)*(.24 if i<3 else .30))
    for x in FX: warm=np.maximum(warm,.26*np.exp(-(np.linalg.norm(V-A([x,-46,13]),axis=1)/7)**2))
    C=SKIN+(A([1.,.60,.42])-SKIN)*warm[:,None];C=C+(SKIN2*.78-C)*dark[:,None]
    # хумс: тусдаа муруй ялтас
    VV,FF,GG,CC=[V],[F],[G],[C];n=len(V)
    for k,(pts,r) in enumerate(B):
        t=pts[3]-pts[2];t/=np.linalg.norm(t)
        if k<4: pr=pts[2]-pts[1];side=A([1.,0,0]);up=np.cross(side,t);up=up if up@(pts[2]-(pts[1]+pts[3])/2)>0 or form==2 and up[2]>0 else -up
        else:
            up={2:A([.55,0,.8]),0:A([.25,-.25,-1.]),1:A([.25,-.25,-1.])}[form]
        up=up-t*(up@t);up/=np.linalg.norm(up);side=np.cross(up,t);R=r[3];c=pts[3]+t*R*.12
        a=np.linspace(0,2*np.pi,12,endpoint=False);uu=[0*a[:1],np.cos(a)*.62,np.cos(a)*.74];vv=[0*a[:1],np.sin(a)*.66,np.sin(a)*.80]
        u=np.concatenate(uu)*R;v=np.concatenate(vv)*R;Q=c+np.outer(u,side)+np.outer(v,t)+up*R*1.6
        for _ in range(14): Q=Q-up*np.clip(field(Q,form,B)[0]-.0,-2,2)[:,None]*.8
        lift=np.r_[.95,np.full(12,.75),np.full(12,-.25)];Q=Q+up*lift[:,None]
        fc=[[0,1+i,1+(i+1)%12] for i in range(12)]+[x for i in range(12) for x in ([1+i,13+i,13+(i+1)%12],[1+i,13+(i+1)%12,1+(i+1)%12])];fc=A(fc)
        w=np.cross(Q[fc[0,1]]-Q[0],Q[fc[0,2]]-Q[0]);fc=fc if w@up>0 else fc[:,::-1]
        g=up+np.outer(u/R,side)*.7;g/=np.linalg.norm(g,axis=1,keepdims=True)
        VV.append(Q);FF.append(fc+n);GG.append(g);CC.append(np.r_[np.tile(NAIL,(13,1)),np.tile(SKIN*.9+SKIN2*.1,(12,1))]);n+=len(Q)
    return np.concatenate(VV),np.concatenate(FF),np.concatenate(GG),np.clip(np.concatenate(CC),0,1)
def hands():
    c = J['handL'] * 1.; e = c - J['farmL']; e /= np.linalg.norm(e); ax = A([.18, 0, 1.]); ax -= e * (ax @ e); ax /= np.linalg.norm(ax); oz = np.cross(ax, -e); oz = oz if oz[0] > 0 else -oz; RT = np.stack([ax, -e, oz])
    for form, target in enumerate((2300, 2300, 2500)):
        V, F, G, C = make(form, target)
        for S_, s in (('L', 1), ('R', -1)):
            m = A([s, 1, 1]); W = (c + e * .012 + V * 1.02e-3 @ RT) * m; N = G @ RT * m; fn = np.cross(W[F[:, 1]] - W[F[:, 0]], W[F[:, 2]] - W[F[:, 0]]); f = F if (fn * N[F[:, 0]]).sum() > 0 else F[:, ::-1]; n = len(W); bi = np.zeros((n, 4), int); bi[:, 0] = BI['hand' + S_]; w = np.zeros((n, 4)); w[:, 0] = 1
            M['hand%s%d' % (S_, form)] = [(W, N, np.c_[C, np.full(n, .8)], np.zeros((n, 2)) + WHITE, bi, w, f, np.ones((n, 2)), N)]

# ---------- Blender: зөөлөн сүүдэр, хөнгөлөлт
def ao(meshes=('face', 'body'), rays=40, far=.055):
    """Blender-ийн туяагаар нугалаа, үсний доорх зөөлөн сүүдрийг цэгийн өнгөнд шингээнэ (зөвхөн толгой)"""
    from mathutils.bvhtree import BVHTree
    hd = [x for k in meshes for x in M[k] if (x[4][:, 0] == BI['head']).any() or (x[4][:, 0] >= BI['brL1']).any()]; o = 0; VV = []; FF = []
    for x in hd: VV.append(x[0]); FF.append(x[6] + o); o += len(x[0])
    T = BVHTree.FromPolygons(np.concatenate(VV).tolist(), np.concatenate(FF).tolist()); i = np.arange(rays) + .5; ph = np.arccos(1 - i / rays); g = np.pi * (1 + 5 ** .5) * i; H = np.stack([np.cos(g) * np.sin(ph), np.sin(g) * np.sin(ph), np.cos(ph)], -1)
    OS = []
    for x in hd:
        OC = np.zeros(len(x[0]))
        for v in np.unique(x[6]):
            n = x[1][v]; a = np.cross(n, (0.3, 1, .2) if abs(n[1]) < .9 else (1, 0, 0)); a /= np.linalg.norm(a) + 1e-9; b = np.cross(n, a); p = x[0][v] + n * .0012; occ = 0.
            for h in H:
                d = a * h[0] + b * h[1] + n * h[2]; t = T.ray_cast(p.tolist(), d.tolist(), far)[3]
                if t is not None: occ += (1 - t / far) * h[2]
            OC[v] = min(1., occ / (rays * .5) * 1.5)
        OS.append(OC)
    # арьсан дээр жигдэлнэ: давхацсан цэгүүдийг нэгтгэдэг тул нүүр, дагзын заагт зураас гарахгүй
    si = [i for i, x in enumerate(hd) if x[7][:, 1].max() > .5]; o = 0; P_ = []; F_ = []; Q_ = []
    for i in si: P_.append(hd[i][0]); F_.append(hd[i][6] + o); Q_.append(OS[i]); o += len(OS[i])
    P_, F_, Q_ = map(np.concatenate, (P_, F_, Q_)); us = np.zeros(len(P_)); us[np.unique(F_)] = 1; w = np.unique((P_ * 5e4).round().astype(int), axis=0, return_inverse=True)[1].ravel(); c = np.bincount(w, us) + 1e-9; q = np.bincount(w, Q_ * us) / c
    E_ = np.concatenate([F_[:, [0, 1]], F_[:, [1, 2]], F_[:, [2, 0]]]); E_ = np.unique(np.sort(w[E_], 1), axis=0); E_ = np.r_[E_, E_[:, ::-1]]; dg = np.bincount(E_[:, 0], minlength=len(q)) + 1e-9
    for _ in range(4): q = q * .4 + .6 * np.where(dg > .5, np.bincount(E_[:, 0], q[E_[:, 1]], len(q)) / dg, q)
    q = q[w]; o = 0
    for i in si: OS[i] = q[o:o + len(OS[i])]; o += len(OS[i])
    for i, x in enumerate(hd): x[2][:, :3] *= 1 - (.38 * OS[i][:, None] * A([.55, 1., 1.15]) if i in si else .30 * OS[i][:, None])
def ao_deel(rays=32, far=.034, amt=.34):
    from mathutils.bvhtree import BVHTree
    L_ = M['deel']; mv = [BI[q + S_] for q in ('uarm', 'farm', 'hand') for S_ in 'LR'] + [BI['scab']]; al = [x for x in L_ + M['body'] + M['face'] if not np.isin(x[4][:, 0], mv).mean() > .5]; o = 0; VV = []; FF = []
    for x in al: VV.append(x[0]); FF.append(x[6] + o); o += len(x[0])
    T = BVHTree.FromPolygons(np.concatenate(VV).tolist(), np.concatenate(FF).tolist()); i = np.arange(rays) + .5; ph = np.arccos(1 - i / rays); g = np.pi * (1 + 5 ** .5) * i; H = np.stack([np.cos(g) * np.sin(ph), np.sin(g) * np.sin(ph), np.cos(ph)], -1)
    for x in L_:
        if x[4][0, 0] in (BI['handL'], BI['handR']): continue
        q = np.zeros(len(x[0]))
        for v in np.unique(x[6]):
            n = x[1][v]; a = np.cross(n, (0.3, 1, .2) if abs(n[1]) < .9 else (1, 0, 0)); a /= np.linalg.norm(a) + 1e-9; b = np.cross(n, a); p = x[0][v] + n * .0015; occ = 0.
            for h in H:
                t = T.ray_cast(p.tolist(), (a * h[0] + b * h[1] + n * h[2]).tolist(), far)[3]
                if t is not None: occ += (1 - t / far) * h[2]
            q[v] = min(1., occ / (rays * .5) * 1.4)
        E_ = np.concatenate([x[6][:, [0, 1]], x[6][:, [1, 2]], x[6][:, [2, 0]]]); E_ = np.r_[E_, E_[:, ::-1]]; dg = np.bincount(E_[:, 0], minlength=len(q)) + 1e-9
        for _ in range(3): q = q * .45 + .55 * np.where(dg > .5, np.bincount(E_[:, 0], q[E_[:, 1]], len(q)) / dg, q)
        x[2][:, :3] *= 1 - amt * q[:, None]
def thin_line(x, ratio=.5):   # хүрээ: хэлбэр нь ойролцоо, цэгийн мэдээллийг ойрын цэгээс авна
    import bpy
    from scipy.spatial import cKDTree
    V, N, F = x[0], x[1], x[6]
    if len(F) < 90: return x
    us = np.unique(F); w, inv = np.unique((V[us] * 5e4).round().astype(int), axis=0, return_inverse=True); inv = inv.ravel(); mp = np.zeros(len(V), int); mp[us] = inv; W_ = np.zeros((len(w), 3)); W_[inv] = V[us]
    me = bpy.data.meshes.new('l'); me.from_pydata(W_.tolist(), [], mp[F].tolist()); me.validate(); o = bpy.data.objects.new('l', me); bpy.context.scene.collection.objects.link(o); m = o.modifiers.new('d', 'DECIMATE'); m.ratio = ratio; bpy.context.view_layer.update(); ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); ev.calc_loop_triangles()
    P = A([v.co[:] for v in ev.vertices]); T = A([t.vertices[:] for t in ev.loop_triangles]); fn = np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]); n = np.zeros_like(P); [np.add.at(n, T[:, i], fn) for i in range(3)]; n /= np.linalg.norm(n, axis=1, keepdims=True) + 1e-12
    i = us[cKDTree(V[us] + N[us] * .003).query(P + n * .003)[1]]; bpy.data.objects.remove(o); return (P, N[i], x[2][i], x[3][i], x[4][i], x[5][i], T, x[7][i], x[8][i])

if __name__ == '__main__':
    mesh('body'); head(); kekul(); M['body'] += [x for x in OLD['body'] if not (BONE(x) == 'head' or BONE(x)[:2] == 'br')]   # хуй хэвээр
    mesh('deel'); torso(); [arm(s) for s in (1, -1)]; belt(); skirt(); [leg(s) for s in (1, -1)]; B.fur()
    for k in ('har', 'hilt', 'sword'): M[k] = OLD[k]
    ao(); ao_deel(); hands()
    def thin():
        for k in ('body', 'deel', 'har'): M[k + '_l'] = [thin_line(x) for x in M[k + '_l']]
        M['deel'] = [thin_line(x, .68) if len(x[6]) > 300 and np.ptp(x[3], 0).max() < 1e-6 and not (x[4][:, 0] == BI['chest']).all() else x for x in M['deel']]
    write(OUT + 'jangar.glb', own=False, line=thin); atlas.save(OUT + 'atlas.png', optimize=True); import runpy; runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pack_tex.py'))
