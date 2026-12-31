"""Мод, бут, ойм: мөчрийн тунгалаг зураг (mod.png, 2048x2048) + загвар (mod.glb). Бүгд тооцоолсон, гадны зураггүй.
Нэр, хэмжээ нь ../../game/env/forest.glb-ийнхтэй ижил тул тоглоомын байрлал, мөргөлдөх хэмжээ хэвээр. COLOR: r гэрэлтэлт, g 1 навч / 0 холтос, b AO, a найгах.
python3 mod.py   (numpy scipy pillow). Дараа нь build.sh-г NEW=1-тэй ажиллуулна"""
import os, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as ND
H = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, H + '/../../turshilt/tools')
import gazar as G
from gazar import A, sm, mix, pf
G.O = H + '/../proj/pc/tex/'; os.makedirs(G.O, exist_ok=True); S = 2048
IM = Image.new('RGB', (S, S), (90, 90, 50)); AL = Image.new('L', (S, S), 0)
class Pen:   # нэг хэсэгт зурна
    def __init__(s, x, y, w, h, seed): s.b = (x, y, w, h); s.im = Image.new('RGB', (w, h), (0, 0, 0)); s.al = Image.new('L', (w, h), 0); s.d = ImageDraw.Draw(s.im); s.e = ImageDraw.Draw(s.al); s.r = np.random.RandomState(seed)
    def ln(s, L, c, w): s.d.line(L, tuple(int(q) for q in np.clip(c, 0, 255)), w); s.e.line(L, 255, w)
    def pg(s, L, c): s.d.polygon(L, tuple(int(q) for q in np.clip(c, 0, 255))); s.e.polygon(L, 255)
    def done(s):
        a = np.asarray(s.im); m = np.asarray(s.al); ii = ND.distance_transform_edt(m < 128, return_distances=False, return_indices=True); IM.paste(Image.fromarray(a[tuple(ii)]), s.b[:2]); AL.paste(s.al, s.b[:2])
def twig(p, x0, y0, a, l, w, dep, tip, deps, bark, curl=.06, sub=(.55, 1.0), rat=.40, side=8):
    L = [(x0, y0)]
    for i in range(8): a += p.r.randn() * curl; L.append((L[-1][0] + np.cos(a) * l / 8, L[-1][1] + np.sin(a) * l / 8))
    p.ln(L, bark, w)
    if dep < deps:
        for i in range(1, side + 1):
            for s in ((-1, 1) if dep == 0 else (p.r.choice([-1, 1]),)): twig(p, *L[min(i, 8)], a + s * p.r.uniform(*sub), l * rat * (1.15 - i / 11) * p.r.uniform(.8, 1.2), max(2, w // 2), dep + 1, tip, deps, bark, curl, sub, rat, side)
    tip(p, L, dep)
def larch(p, L, dep):
    for x, y in L[1:]:
        for _ in range(2 if dep < 2 else 3):
            b = p.r.rand() * 6.283; c = mix(A([150, 132, 62]), A([232, 212, 120]), p.r.rand()) * p.r.uniform(.8, 1.05)
            for k in range(11): f = b + k * .571; r = p.r.uniform(12, 25); p.ln([(x, y), (x + np.cos(f) * r, y + np.sin(f) * r)], c * p.r.uniform(.85, 1.1), 3)
def spruce(p, L, dep):   # зүү мөчрөө дагаж, урагшаа налсан
    for (x, y), (X, Y) in zip(L[:-1], L[1:]):
        a = np.arctan2(Y - y, X - x); n = 13
        for k in range(n):
            t = k / n; q = p.r.rand(); c = mix(A([38, 58, 34]), A([104, 130, 66]), q * (.45 + .55 * (dep > 0))) * p.r.uniform(.85, 1.1)
            for s in (-1, 1): f = a + s * p.r.uniform(.45, 1.0); r = p.r.uniform(17, 27); u, v = x + (X - x) * t, y + (Y - y) * t; p.ln([(u, v), (u + np.cos(f) * r, v + np.sin(f) * r)], c, 3)
def scots(p, L, dep):   # урт зүүний баглаа, мөчрийн үзүүрт
    if dep == 0: return
    for x, y in L[3:]:
        b = p.r.rand() * 6.283; c = mix(A([62, 88, 58]), A([142, 160, 96]), p.r.rand())
        for k in range(20): f = b + k * .314 + p.r.randn() * .1; r = p.r.uniform(30, 48); p.ln([(x, y), (x + np.cos(f) * r, y + np.sin(f) * r)], c * p.r.uniform(.8, 1.15), 3)
def leafy(cols, size, asp):
    def f(p, L, dep):
        if dep == 0: return
        for x, y in L[1:]:
            for _ in range(2):
                a = p.r.rand() * 6.283; r = p.r.uniform(*size); w = r * asp; o = A([x, y]) + p.r.randn(2) * r * .5; u = A([np.cos(a), np.sin(a)]); v = A([-u[1], u[0]]); c = mix(A(cols[0]), A(cols[1]), p.r.rand()) * p.r.uniform(.85, 1.1)
                P = [o, o + u * r * .3 + v * w * .5, o + u * r * .6 + v * w * .42, o + u * r, o + u * r * .6 - v * w * .42, o + u * r * .3 - v * w * .5]; p.pg([tuple(q) for q in P], c); p.ln([tuple(o), tuple(o + u * r * .85)], c * .82, 2)
    return f
def art():
    p = Pen(0, 0, 1024, 640, 3); twig(p, 8, 320, 0., 860, 10, 0, larch, 2, (92, 62, 38)); p.done()
    p = Pen(1024, 0, 1024, 640, 5); twig(p, 8, 320, 0., 930, 10, 0, spruce, 2, (74, 54, 38), .035, (.55, .8), .42); p.done()
    p = Pen(0, 640, 1024, 640, 7); twig(p, 8, 320, 0., 820, 13, 0, scots, 2, (128, 84, 52), .10, (.5, 1.0), .42, 7); p.done()
    p = Pen(1024, 640, 1024, 640, 9); twig(p, 8, 320, 0., 860, 9, 0, leafy(((112, 128, 48), (206, 196, 92)), (26, 44), .72), 2, (110, 92, 78), .07); p.done()
    p = Pen(1536, 1280, 512, 512, 11)   # бут: дугуй сагс
    for i in range(7): twig(p, 256, 505, -1.57 + (i - 3) * .36, 400 * (1 - abs(i - 3) * .06), 7, 0, leafy(((84, 104, 44), (170, 172, 82)), (30, 46), .62), 1, (96, 72, 50), .08, (.4, .9), .36, 7)
    p.done()
    p = Pen(1024, 1280, 512, 512, 13)   # ойм: нэг навч, доороосоо дээшээ
    for i in range(34):
        t = i / 34; y = 500 - t * 480; w = 215 * np.sin(np.pi * min(1, t * .9 + .13)) ** .8 * (1 - t * .35)
        for s in (-1, 1):
            c = mix(A([74, 104, 44]), A([156, 172, 78]), p.r.rand()) * p.r.uniform(.9, 1.08); e = (256 + s * w, y - 34); p.pg([(256, y + 7), (256 + s * w * .55, y - 26), e, (256 + s * w * .5, y - 6)], c); p.ln([(256, y), e], c * .8, 2)
    p.ln([(256, 510), (256, 22)], (104, 96, 48), 6); p.done()
    a = np.asarray(IM, 'f4').copy() / 255; m = np.asarray(AL, 'f4').copy() / 255; n = 1024
    u, v = np.meshgrid(np.arange(n) / n, np.arange(n) / n); q = lambda s: s[:384]
    b = 1 - np.abs(2 * pf(u, v * .25, 14, 4, 200) - 1); bark = mix(A([62, 46, 38]) / 255, A([146, 112, 88]) / 255, (sm(b, .35, .9) * (.7 + .6 * pf(u, v, 6, 3, 210)))[..., None]); a[1280:1664, :1024] = q(bark)
    f = pf(u * 1., v, 10, 4, 220); pl = mix(A([112, 66, 40]) / 255, A([204, 134, 82]) / 255, sm(f, .3, .7)[..., None]) * (.62 + .38 * sm(np.abs(pf(u, v * .5, 12, 3, 230) - .5), .02, .09))[..., None]; a[1664:2048, :1024] = q(pl)
    w = A([226, 218, 202]) / 255 * (.86 + .2 * pf(u, v, 8, 3, 240))[..., None]; k = sm(pf(u * .5, v * 2., 16, 3, 250), .60, .68) * sm(pf(u, v, 6, 2, 260), .45, .6); w = mix(w, A([48, 42, 40]) / 255, k[..., None]); a[1792:2048, 1024:] = w[:256]
    m[1280:, :1024] = 1; m[1792:, 1024:] = 1; Image.fromarray((np.clip(np.dstack([a, m]), 0, 1) * 255 + .5).astype('u1')).save(G.O + 'mod.png')
R_ = dict(larch=(0, 0, 1024, 640), spruce=(1024, 0, 1024, 640), scots=(0, 640, 1024, 640), birch=(1024, 640, 1024, 640), bush=(1536, 1280, 512, 512), fern=(1024, 1280, 512, 512), bark=(4, 1284, 1016, 376), plate=(4, 1668, 1016, 376), white=(1028, 1796, 1016, 248))
def uv(n, s, t): x, y, w, h = R_[n]; return [(x + 2 + (w - 4) * s) / S, (y + 2 + (h - 4) * t) / S]
class M:
    def __init__(s): s.V, s.N, s.U, s.C, s.F = [], [], [], [], []
    def trunk(s, hh, r0, k, rows, bend, n, rt=.012, y0=-.15, flare=.05):
        for i, y in enumerate(np.linspace(y0, hh, rows)):
            r = r0 * (1 - max(y, 0) / hh) ** .8 + rt + flare * np.exp(-max(y, 0) * 7)
            for j in range(k + 1): a_ = j / k * 2 * np.pi; o = A([np.cos(a_), .1, np.sin(a_)]); s.V.append(o * [r, 0, r] + [0, y, 0] + bend(y)); s.N.append(o); s.U.append(uv(n, j / k * .6, i / (rows - 1))); s.C.append([1, 0, .8, 0])
        for i in range(rows - 1):
            for j in range(k): q = i * (k + 1) + j; s.F += [[q, q + k + 1, q + 1], [q + 1, q + k + 1, q + k + 2]]
    def card(s, at, o, sd, l, w, dr, up, n, lit, mid, sway=1., seg=((0, 0), (.5, .55), (1., 1.)), g0=0., g1=1.):   # мөчир: at-аас o зүгт l урт, sd өргөн тал
        b0 = len(s.V)
        for i, (_, t) in enumerate(seg):
            p0 = at + o * l * t + A([0, 1, 0]) * l * (dr * t + up * t * t)
            for g in (-1, 1): p = p0 + sd * g * w; s.V.append(p); nn = p - mid + [0, .25, 0]; s.N.append(nn / np.linalg.norm(nn)); s.U.append(uv(n, t, g0 + (g1 - g0) * (.5 + g * .5))); s.C.append([mix(.45, 1., np.clip(t * .75 + .25 * lit, 0, 1)), 1, .9, sway * (.2 + l * t)])
        for i in range(len(seg) - 1): q = b0 + i * 2; s.F += [[q, q + 1, q + 2], [q + 1, q + 3, q + 2]]
    def out(s): return A(s.V), A(s.N), A(s.U), A(s.C, float), A(s.F)
Y = A([0, 1., 0])
def conifer(seed, HH, n, lv, nb, y0, L0, pw, dr, wd, r0, bark, lo=False, shape=None, up=.22):
    rs = np.random.RandomState(seed); m = M(); bend = lambda y: A([np.sin(y * .7 + seed) * .05, 0, np.cos(y * .6 + seed) * .05]) * min(1, max(y, 0)); m.trunk(HH, r0, 4 if lo else 7, 3 if lo else 7, bend, bark); lv = max(5, int(lv * .42)) if lo else lv
    for i in range(lv):
        f = i / (lv - 1); y = y0 + (HH - y0 - .12) * f; k = max(3, int(round((nb if f < .8 else nb * .66) * (.62 if lo else 1)))); L = (shape(f) if shape else L0 * (1 - f) ** pw + .15) * (1.04 if lo else 1)
        for j in range(k):
            a_ = j / k * 2 * np.pi + i * 1.1 + rs.randn() * .15; l = L * rs.uniform(.82, 1.14); d = dr[0] + dr[1] * (1 - f) + rs.randn() * .05; o = A([np.cos(a_), 0, np.sin(a_)]); sd = A([-np.sin(a_), 0, np.cos(a_)]); w = l * wd * (1.35 if lo else 1); ti = rs.randn() * .25; at = A([0, y, 0]) + bend(y); mid = A([0, y - .5, 0])
            m.card(at, o, sd * np.cos(ti) + Y * np.sin(ti), l, w, d, up, n, f, mid, seg=((0, 0), (1, 1.)) if lo else ((0, 0), (.5, .55), (1., 1.)))
            if not lo or j % 2 == 0: m.card(at, o, sd * -np.sin(ti) * .5 + Y * .8, l, w, d, up, n, f, mid, seg=((0, 0), (1, 1.)) if lo else ((0, 0), (.5, .55), (1., 1.)))
    return m
def bush(seed):
    rs = np.random.RandomState(seed); m = M()
    for j in range(9):
        a_ = j / 9 * 6.283 + rs.randn() * .2; o = A([np.cos(a_), 0, np.sin(a_)]); q = .16 if j % 3 else .02; c = o * q; sd = A([-np.sin(a_), 0, np.cos(a_)]); h = rs.uniform(.46, .60); w = rs.uniform(.30, .38); b0 = len(m.V); ln = o * rs.uniform(.10, .26)
        for t in (0, 1.):
            for g in (-1, 1): p = c + sd * g * w + Y * (h * t - .05) + ln * t; m.V.append(p); nn = p - A([0, .02, 0]); m.N.append(nn / np.linalg.norm(nn)); m.U.append(uv('bush', .5 + g * .5, 1 - t)); m.C.append([mix(.4, 1, t), 1, mix(.55, 1, t), .5 * t])
        m.F += [[b0, b0 + 1, b0 + 2], [b0 + 1, b0 + 3, b0 + 2]]
    return m
def fern(seed):
    rs = np.random.RandomState(seed); m = M()
    for j in range(8):
        a_ = j / 8 * 6.283 + rs.randn() * .15; o = A([np.cos(a_), 0, np.sin(a_)]); sd = A([-np.sin(a_), 0, np.cos(a_)]); l = rs.uniform(.30, .42); b0 = len(m.V)
        for t in (0, .5, 1.):
            for g in (-1, 1): p = o * l * t + Y * (l * (1.0 * t - .80 * t * t)) + sd * g * .10; m.V.append(p); m.N.append((Y + o * .4) / 1.08); m.U.append(uv('fern', .5 + g * .5, 1 - t)); m.C.append([mix(.5, 1, t), 1, mix(.6, 1, t), .4 * t])
        for i in (0, 1): q = b0 + i * 2; m.F += [[q, q + 1, q + 2], [q + 1, q + 3, q + 2]]
    return m
def crown(seed, lo): # хатсан модонд буцаж ургах навч (leaf)
    rs = np.random.RandomState(seed); m = M()
    for j in range(22 if lo else 44):
        a_ = j * 2.4; y = 1.3 + 1.9 * (j + .5) / (22 if lo else 44); o = A([np.cos(a_), rs.uniform(-.1, .4), np.sin(a_)]); o /= np.linalg.norm(o); sd = A([-np.sin(a_), rs.randn() * .3, np.cos(a_)]); l = (1.0 - .5 * abs(y - 2.1) / 1.) * rs.uniform(.8, 1.05); m.card(A([0, y, 0]) + o * .12, o, sd, l, l * (.62 if lo else .46), 0, .05, 'birch', .8, A([0, 2., 0]))
    return m
def bare(seed, HH, r0, n, cards, lo):   # хатсан мод (dead), навч нь унаж буй хатсан шинэс (husk)
    rs = np.random.RandomState(seed); m = M(); bend = lambda y: A([np.sin(y * 1.1 + seed) * .10, 0, np.cos(y * .9 + seed) * .08]) * min(1, max(y, 0)); m.trunk(HH, r0, 5 if lo else 8, 5 if lo else 11, bend, 'bark', .010, -.15, .09)
    def limb(p, d, l, r, dep):
        k = 3 if lo or dep else 5; rows = 3 if lo else 5; b0 = len(m.V); q = p.copy(); L = []
        for i in range(rows):
            t = i / (rows - 1); x = np.cross(d, Y); x /= np.linalg.norm(x) + 1e-6; y = np.cross(x, d)
            for j in range(k + 1): a = j / k * 6.283; o = x * np.cos(a) + y * np.sin(a); m.V.append(q + o * r * (1 - t * .85)); m.N.append(o); m.U.append(uv('bark', j / k * .25, t)); m.C.append([1, 0, .85, .25 * t])
            L.append((q.copy(), d.copy())); d = d + rs.randn(3) * .16 + [0, .10 if dep else -.02, 0]; d /= np.linalg.norm(d); q = q + d * l / (rows - 1)
        for i in range(rows - 1):
            for j in range(k): z = b0 + i * (k + 1) + j; m.F += [[z, z + k + 1, z + 1], [z + 1, z + k + 1, z + k + 2]]
        if dep < (0 if lo else 1):
            for i in range(1, rows - 1):
                for s_ in (-1, 1)[:rs.randint(1, 3)]: v = L[i][1] + np.cross(L[i][1], Y) * s_ * rs.uniform(.6, 1.) + [0, rs.uniform(.1, .5), 0]; limb(L[i][0], v / np.linalg.norm(v), l * rs.uniform(.35, .55), r * .45, dep + 1)
        if cards and rs.rand() < cards:
            for i in range(1, rows, 2 if lo else 1): o = L[i][1] * [1, .2, 1] + rs.randn(3) * .3; o /= np.linalg.norm(o); sd = np.cross(o, Y); m.card(L[i][0], o, sd, l * .55, l * .24, -.35, 0, 'larch', .5, p)
    for i in range(n):
        f = (i + .5) / n; y = HH * (.26 + .68 * f); a = i * 2.4 + rs.randn() * .3; d = A([np.cos(a), rs.uniform(.05, .55), np.sin(a)]); limb(A([0, y, 0]) + bend(y), d / np.linalg.norm(d), (1.0 - .72 * f) * rs.uniform(.75, 1.1) * HH / 3.6, .040 * (1 - .6 * f) * HH / 3.4, 0)
    return m
def stone(seed, size, n, moss, tall=0., sub=3):   # хад: цавчигдсан тал + шуугиан, цэгийн өнгөтэй (тоглоомын шэйдэр хэвээр)
    import trimesh; rs = np.random.RandomState(seed); s = trimesh.creation.icosphere(sub, 1.); V = A(s.vertices); F = A(s.faces)
    for i in range(n): d = rs.randn(3); d[1] *= .7; d /= np.linalg.norm(d); h = rs.uniform(.60, .88); k = np.maximum(V @ d - h, 0); V = V - d * k[:, None] * .97
    q = V * 2.3 + seed * 7; w = sum(np.sin(q @ rs.randn(3) * 2 ** i + rs.rand() * 6) * .5 ** i for i in range(4)); V = V * (1 + w[:, None] * .022)
    if tall: V[:, [0, 2]] *= (1 - tall * np.clip(V[:, 1:2] * .5 + .5, 0, 1))
    V = V / np.abs(V).max(0) * size; N = G.tri_normals(V, F); up = sm(N[:, 1] + w * .10, .62, .92) * moss; g = A([.50, .485, .47]) * (.88 + .16 * w[:, None] + .16 * (V[:, 1:2] / size[1])); c = mix(g, A([.42, .40, .23]), up[:, None]); c = c * mix(.62, 1., sm(V[:, 1], -.1, .35 * size[1]))[:, None]
    return V, N, np.zeros((len(V), 2)), np.c_[np.clip(c, 0, 1), np.zeros(len(V))], F
if __name__ == '__main__':
    art(); J = {}; round_ = lambda f: .95 * np.sin(np.pi * (.16 + .80 * f)) ** .75
    for lo in (False, True):
        s = '_lo' if lo else ''
        J['pine' + s] = conifer(61, 3.93, 'spruce', 17, 7, .55, 1.12, .86, (-.16, -.30), .33, .095, 'bark', lo)
        J['larchy' + s] = conifer(62, 3.74, 'larch', 16, 6, .75, 1.10, .74, (-.20, -.16), .46, .10, 'bark', lo)
        J['larchg' + s] = conifer(65, 3.83, 'larch', 16, 6, .75, 1.08, .74, (-.18, -.16), .46, .10, 'bark', lo)
        J['scots' + s] = conifer(63, 4.31, 'scots', 10, 6, 2.0, 1., 1., (.05, .10), .50, .12, 'plate', lo, lambda f: 1.08 * np.sin(np.pi * (.22 + .70 * f)) ** .6, -.05)
        J['birch' + s] = conifer(64, 3.79, 'birch', 14, 6, 1.05, 1., 1., (.42, .10), .46, .062, 'white', lo, round_, -.55)
        J['leaf' + s] = crown(66, lo)
    for lo in (False, True):
        s = '_lo' if lo else ''; J['dead' + s] = bare(71, 3.1, .085, 7 if lo else 11, 0, lo); J['husk' + s] = bare(73, 3.45, .090, 8 if lo else 13, .75, lo)
    J['bush'] = bush(67); J['fern'] = fern(68); J = {k: v.out() for k, v in J.items()}
    J['rock'] = stone(81, A([.58, .46, .46]), 16, .9); V = J['rock'][0]; V[:, 1] += .02; J['step'] = stone(82, A([.30, .10, .25]), 10, .5, 0, 2); J['crag'] = stone(83, A([1.0, 1.75, .78]), 22, .35, .55, 4); J['crag'][0][:, 1] += .85
    J['stump'] = None; del J['stump']; G.glb('mod.glb', J)
