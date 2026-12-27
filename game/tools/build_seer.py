#!/usr/bin/env python3
"""Алтанцээжийн газрын загварууд: game/env/seer.glb. Толин чулуу (toli_s суурь, toli_d эргэдэг толь), гурван чулуун хөшөө (hun, hun2, shuvuu), хаалгатай хад (hana, haalga), гал, аяга.
python3 game/tools/build_seer.py, дараа нь godot --headless --import. Хэрэглэдэг нь game/tseej.gd, байрлал нь field.gd SEER..."""
import numpy as np, build_env as E
from build_env import add, sweep, ico, rgb, A
E.M.clear(); UP = A([0, 1., 0]); mix = lambda a, b, t: a * (1 - t) + b * t; ST, ST2, MOSS0, MOSS1 = rgb(150, 144, 136), rgb(112, 108, 106), rgb(62, 104, 36), rgb(128, 168, 52)
def rock(m, c, s, seed, moss, col=ST, sub=1):
    V, F = ico(sub); r = np.random.RandomState(seed); P = V * r.uniform(.84, 1.14, len(V))[:, None] * A(s) + A(c); f = V[F].mean(1); C = np.repeat(np.where((f[:, 1] + .25 * np.sin(f[:, 0] * 5) > 1 - moss)[:, None], mix(MOSS0, MOSS1, .5 + .5 * f[:, :1]), col * r.uniform(.86, 1.12, len(F))[:, None]), 3, 0); add(m, P[F].reshape(-1, 3), np.arange(len(F) * 3).reshape(-1, 3), C, ctr=c, flat=True)
def lathe(m, P, R, col, n=10, flat=1., ctr=None, off=(0, 0, 0)):   # босоо эргүүлэг: P өндөр, R радиус, flat: зузаан/өргөн
    a = np.arange(n) / n * 2 * np.pi; V = np.concatenate([np.c_[np.cos(a) * r, np.full(n, y), np.sin(a) * r * flat] for y, r in zip(P, R)]) + A(off); k = len(P); i, j = np.meshgrid(np.arange(k - 1), np.arange(n), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % n; F = np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]]; V = np.r_[V, [A([0, P[-1], 0]) + A(off)]]; F = np.r_[F, np.c_[(k - 1) * n + np.arange(n), np.full(n, k * n), (k - 1) * n + (np.arange(n) + 1) % n]]; c = np.asarray(col, float); c = np.r_[np.repeat(c, n, 0), c[-1:]] if c.ndim == 2 else c; add(m, V, F, c, ctr=ctr or (off[0], (P[0] + P[-1]) / 2, off[2]))
def ribbon(m, P, w, col, z): P = A(P, float); T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True) + 1e-9; S = np.c_[-T[:, 1], T[:, 0]] * w; a, b = P - S, P + S; zz = (lambda p: z(p)) if callable(z) else (lambda p: np.full(len(p), z)); V = np.r_[np.c_[a, zz(a)], np.c_[b, zz(b)]]; k = len(P); i = np.arange(k - 1); add(m, V, np.r_[np.c_[i, i + 1, k + i], np.c_[i + 1, k + i + 1, k + i]], col, ctr=(0, V[:, 1].mean(), -5), N=np.tile(A([0, 0, 1.]), (2 * k, 1)))
circ = lambda x, y, r, n=15, a0=0, a1=2 * np.pi: [(x + np.cos(a) * r, y + np.sin(a) * r) for a in np.linspace(a0, a1, n)]
# ---- толин чулуу: суурь + голын эргэн тойронд эргэдэг дугуй толь (нүүр нь +z)
rock('toli_s', (0, .06, 0), (.34, .16, .32), 4, .55); rock('toli_s', (.24, .02, .18), (.15, .11, .14), 5, .5, sub=0); rock('toli_s', (-.25, .02, .12), (.14, .10, .13), 6, .4, sub=0); lathe('toli_s', [.10, .20, .24], [.17, .14, .15], ST2, 10)
BR, BR2, SH = rgb(206, 146, 62), rgb(150, 98, 40), rgb(250, 232, 176)
for s in (-1, 1): sweep('toli_d', [(s * .10, .22, 0), (s * .27, .30, 0), (s * .345, .50, 0), (s * .33, .66, 0)], [.040, .036, .032, .024], BR2, n=6)
n = 22; a = np.arange(n) / n * 2 * np.pi; R = lambda r, z: np.c_[np.cos(a) * r, .58 + np.sin(a) * r, np.full(n, z)]; V = np.r_[R(.27, -.05), R(.315, -.03), R(.315, .03), R(.27, .05), R(.245, .035)]; i, j = np.meshgrid(np.arange(5), np.arange(n), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % n; add('toli_d', np.r_[R(.245, -.035), V], np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]], np.r_[np.tile(BR2, (n, 1)), np.tile(BR * 1.12, (n, 1)), np.tile(BR, (2 * n, 1)), np.tile(BR * 1.12, (n, 1)), np.tile(BR2, (n, 1))], ctr=(0, .58, 0))
for q in (-1, 1): add('toli_g', np.r_[R(.25, .036 * q), [[0, .58, .048 * q]]], np.c_[np.arange(n), (np.arange(n) + 1) % n, np.full(n, n)], SH, ctr=(0, .58, -q))   # шил: хоёр талдаа, шэйдэр нь tseej.gd
for k in range(8): b = k / 8 * 2 * np.pi; V, F = ico(0); [add('toli_d', V * .022 + A([np.cos(b) * .292, .58 + np.sin(b) * .292, z]), F, BR * 1.2, ctr=(np.cos(b) * .292, .58 + np.sin(b) * .292, z)) for z in (-.042, .042)]
sweep('toli_d', [(0, .88, 0), (-.05, .93, 0), (-.01, .985, 0), (.045, .955, 0)], [.038, .032, .024, .008], BR, n=6)
# ---- хүн чулуу: малгайтай, гартаа аяга барьсан; hun2 өндөр малгайтай
def man(m, H, col, hat, seed):
    r = np.random.RandomState(seed); y = A([-.15, .10, .38, .64, .80, .90, .95]) * H; w = A([.250, .235, .225, .230, .205, .125, .100]); lathe(m, y, w, [col * k for k in (.72, .86, 1., 1.05, 1.05, .95, .85)], 12, .72); yh = A([.93, .97, 1.04, 1.12, 1.17]) * H; lathe(m, yh, [.095, .140, .158, .150, .10], [col * k for k in (.85, 1., 1.08, 1.02, .95)], 12, .86); t = 1.14 * H
    if hat: lathe(m, [t - .05, t, t + .05, t + .13, t + .20], [.19, .205, .15, .085, .02], [col * k for k in (.75, .9, .86, .95, 1.)], 12, .9)
    else: lathe(m, [t - .06, t - .01, t + .06, t + .11], [.165, .185, .16, .06], [col * k for k in (.75, .88, .92, 1.)], 12, .9)
    z = lambda p: .158 + 0 * p[:, 0]; D = col * .50; yf = 1.05 * H; ribbon(m, [(-.075, yf + .030), (-.02, yf + .022)], .011, D, .150); ribbon(m, [(.02, yf + .022), (.075, yf + .030)], .011, D, .150); ribbon(m, [(0, yf + .015), (.004, yf - .030)], .012, D * 1.2, .152); ribbon(m, [(-.045, yf - .058), (0, yf - .066), (.045, yf - .058)], .009, D, .146)
    for s in (-1, 1): sweep(m, [(s * .215, .74 * H, .02), (s * .225, .60 * H, .10), (s * .13, .50 * H, .178), (s * .045, .515 * H, .192)], [.050, .046, .040, .034], col * 1.08, n=6)
    lathe(m, [.50 * H, .53 * H, .575 * H], [.030, .052, .060], rgb(120, 112, 104), 9, off=(0, 0, .205)); ribbon(m, [(-.21, .36 * H), (-.1, .352 * H), (0, .35 * H), (.1, .352 * H), (.21, .36 * H)], .020, D * 1.3, lambda p: .170 * np.sqrt(np.clip(1 - (p[:, 0] / .235) ** 2, 0, 1)) + .006)
    rock(m, (.20, .0, .14), (.15, .10, .13), seed, .6, sub=0); rock(m, (-.22, .0, .06), (.13, .11, .14), seed + 1, .5, sub=0)
man('hun', 1.16, ST, 1, 3); man('hun2', 1.18, rgb(140, 136, 140), 0, 9)
# ---- шувуу: нарийн баганан дээр далавчаа дэлгэсэн
C = rgb(158, 150, 138); sweep('shuvuu', [(0, -.15, 0), (0, .5, 0), (.006, 1.0, 0), (0, 1.46, 0)], [.062, .050, .044, .050], [C * .7, C * .9, C, C * .9], n=7); lathe('shuvuu', [1.42, 1.50, 1.62, 1.72], [.05, .11, .10, .045], [C * .9, C * 1.05, C * 1.05, C], 9, .8); lathe('shuvuu', [1.70, 1.76, 1.82, 1.86], [.05, .072, .06, .02], C * 1.1, 8, 1., off=(0, 0, .02)); sweep('shuvuu', [(0, 1.79, .07), (0, 1.775, .13), (0, 1.74, .15)], [.030, .020, .006], C * .7, n=5)
for s in (-1, 1):   # далавч: 3 давхар өд
    x = np.linspace(.06, .80, 8); top = 1.68 - .17 * (x / .8) ** 2; lo = top - (.20 * (1 - x / .86) ** .6 + .055) - .03 * (np.arange(8) % 2); V = np.r_[np.c_[x * s, top, 0 * x + .035], np.c_[x * s, lo, 0 * x + .012], np.c_[x * s, top, 0 * x - .035], np.c_[x * s, lo, 0 * x - .012]]; i = np.arange(7); F = np.r_[np.c_[i, i + 1, 8 + i], np.c_[i + 1, 9 + i, 8 + i], np.c_[16 + i, 24 + i, 17 + i], np.c_[17 + i, 24 + i, 25 + i], np.c_[i, 16 + i, i + 1], np.c_[i + 1, 16 + i, 17 + i], np.c_[8 + i, 9 + i, 24 + i], np.c_[9 + i, 25 + i, 24 + i], [[7, 23, 15], [15, 23, 31]]]; c = np.tile(np.where(np.arange(8) % 2, .84, 1.06), 4)[:, None] * C; add('shuvuu', V, F, c, ctr=(s * .43, 1.56, 0), flat=True)
    ribbon('shuvuu', [(s * q, 1.62 - .17 * (q / .8) ** 2) for q in np.linspace(.12, .66, 6)], .009, C * .55, .040)
for i in range(4): b = i * 1.6 + .4; rock('shuvuu', (np.cos(b) * .13, .02, np.sin(b) * .13), (.13, .13, .12), 20 + i, .4, sub=0)
# ---- хад: урд тал нь (+z) бараг тэгш, голд нь хаалга (|x| < DW, y < DH), цаана нь хонгил
X = np.r_[np.linspace(-3.3, -.72, 11), [-.5, -.25, 0, .25, .5], np.linspace(.72, 3.3, 11)]; Y = A([-.3, .12, .45, .8, 1.15, 1.45, 1.75, 2.05, 2.35]); DW, DH = .5, 1.45; r = np.random.RandomState(7); nx, ny = len(X), len(Y)
hx, hy = np.meshgrid(X, Y); bend = -.75 * np.clip(np.abs(hx) / 3.3, 0, 1) ** 4; crown = 2.30 + .28 * np.sin(X * 1.7 + .6) + .16 * np.sin(X * 4.1) - .75 * (np.abs(X) / 3.3) ** 3; hy2 = np.where(hy > 1.5, 1.45 + (hy - 1.45) * ((crown - 1.45) / .90), hy); fz = bend + r.uniform(-.055, .055, hx.shape) * (np.abs(hx) > 1.05) + r.uniform(-.018, .018, hx.shape); V = np.stack([hx, hy2, fz], -1).reshape(-1, 3); tint = r.uniform(.88, 1.08, (ny, nx, 1)); base = rgb(150, 142, 134) * tint * (.78 + .22 * np.clip(hy[..., None] / 1.2, 0, 1)); moss = np.clip((hy2 - crown + .42) / .36, 0, 1)[..., None]; col = mix(base, rgb(98, 134, 52) * tint, moss * .85).reshape(-1, 3)
F = []; G = []
for j in range(ny - 1):
    for i in range(nx - 1): q = j * nx + i; (G if abs((X[i] + X[i + 1]) / 2) < DW and Y[j + 1] < DH + .01 else F).extend([(q, q + 1, q + nx), (q + 1, q + nx + 1, q + nx)])
add('hana', V, F, col, ctr=(0, 1, -5), flat=True); u = np.unique(A(G)); mp = {k: i for i, k in enumerate(u)}; dv = V[u]; add('haalga', dv, [[mp[k] for k in t] for t in G], col[u], ctr=(0, 1, -5), flat=True); T = -1.05
def box(m, x0, x1, y0, y1, z0, z1, c, skip=()): V = A([(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]); Q = dict(l=(0, 1, 3, 2), r=(4, 6, 7, 5), b=(0, 4, 5, 1), t=(2, 3, 7, 6), k=(0, 2, 6, 4), f=(1, 5, 7, 3)); F = [t for k, q in Q.items() if k not in skip for t in ((q[0], q[1], q[2]), (q[0], q[2], q[3]))]; add(m, V, F, c, ctr=V.mean(0), flat=True)
box('haalga', -DW, DW, -.3, DH, -.22, -.03, rgb(104, 98, 96), skip=('f',))
DK = rgb(96, 88, 86)   # хонгилын хана, тааз (дотогш харсан), ард тал, дээд тал
for s in (-1, 1): add('hana', [(s * DW, -.3, 0), (s * DW, DH, 0), (s * DW, DH, T), (s * DW, -.3, T)], [(0, 1, 2), (0, 2, 3)], [DK, DK, DK * .8, DK * .8], ctr=(s * 9, .6, -.5), flat=True)
add('hana', [(-DW, DH, 0), (DW, DH, 0), (DW, DH, T), (-DW, DH, T)], [(0, 1, 2), (0, 2, 3)], DK * .7, ctr=(0, 9, -.5), flat=True)
bz = T + .35 * np.clip(np.abs(hx) / 3.3, 0, 1) ** 4 * -1 + r.uniform(-.06, .06, hx.shape) * (np.abs(hx) > .6); W = np.stack([hx, hy2 - .12 * (hy > 2), bz], -1).reshape(-1, 3); add('hana', W, F, col * .9, ctr=(0, 1, 5), flat=True); i = np.arange(nx - 1); a = (ny - 1) * nx + i; add('hana', np.r_[V, W], np.r_[np.c_[a, a + 1, nx * ny + a], np.c_[a + 1, nx * ny + a + 1, nx * ny + a]], np.tile(rgb(104, 142, 54), (2 * nx * ny, 1)), ctr=(0, -5, -.5), flat=True)
for e in (0, nx - 1): q = np.arange(ny - 1) * nx + e; add('hana', np.r_[V, W], np.r_[np.c_[q, q + nx, nx * ny + q], np.c_[q + nx, nx * ny + q + nx, nx * ny + q]], np.r_[col, col], ctr=(0, 1, -.5), flat=True)
for k, (x, y, z, s) in enumerate([(-3.35, .3, -.55, .75), (-3.0, .1, .0, .45), (3.3, .35, -.6, .80), (2.9, .1, -.02, .42), (-1.9, .05, .12, .28), (1.75, .04, .12, .25), (-2.4, 2.2, -.5, .42), (2.2, 2.25, -.6, .45)]): rock('hana', (x, y, z), (s, s * .8, s * .85), 40 + k, .55, rgb(146, 140, 134))
# ---- гал: чулуун хүрээ, түлээ; хавтгай чулуун ширээ; аяга
for i in range(8): b = i / 8 * 6.283; rock('gal', (np.cos(b) * .27, .02, np.sin(b) * .27), (.10, .08, .09), 60 + i, .1, rgb(120, 116, 114), sub=0)
for i in range(5): b = i / 5 * 6.283 + .3; sweep('gal', [(np.cos(b) * .20, .02, np.sin(b) * .20), (np.cos(b) * .02, .20, np.sin(b) * .02)], [.034, .026], [rgb(96, 62, 40), rgb(44, 30, 26)], n=5)
rock('shiree', (0, .03, 0), (.40, .07, .20), 71, .0, rgb(142, 136, 130)); W1 = rgb(120, 76, 50)
lathe('ayaga', [0, .012, .035, .055], [.025, .042, .062, .066], [W1 * .7, W1, W1 * 1.25, W1 * 1.35], 12); lathe('ayaga', [.050, .051], [.056, .054], rgb(240, 214, 150), 12)
E.write(E.OUT + 'seer.glb'); print({k: sum(len(x[3]) for x in v) for k, v in E.M.items()})
