#!/usr/bin/env python3
"""Хатаж буй ой, хавцал, сахиулын нутгийн ургамал, чулуу -> game/env/shine.glb (зураггүй, өнгө цэгт). Байрлалыг build_map.py тавина.
crag хар чулуун шон; broot газраас цухуйсан хар үндэс; avmod аварга мод; husk хагас хатсан нарс; stump хожуул; reed зэгс; cone холын мод (давааны оройгоос)
python3 game/tools/build_shine.py, дараа нь godot --headless --import"""
import numpy as np, build_env as E
from build_env import add, sweep, ico, rgb, A
E.M.clear(); UP = A([0, 1., 0]); mix = lambda a, b, t: a * (1 - t) + b * t
def fn(V, F): n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); return n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-9)
def facet(m, V, F, col, ctr, moss=0., g0=rgb(58, 84, 40), g1=rgb(112, 130, 58), seed=0, sway=0.):   # талтай, тал бүр өөр өнгөтэй
    V = A(V, float); F = A(F); r = np.random.RandomState(seed); d = (np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]) * (V[F].mean(1) - A(ctr))).sum(1) < 0; F = np.where(d[:, None], F[:, ::-1], F); n = fn(V, F); k = np.asarray(col) * r.uniform(.84, 1.14, (len(F), 1)); g = n[:, 1] > 1 - moss; k = np.where(g[:, None], mix(g0, g1, r.uniform(0, 1, (len(F), 1))), k)
    add(m, V[F].reshape(-1, 3), np.arange(len(F) * 3).reshape(-1, 3), np.repeat(k, 3, 0), sway=sway, N=np.repeat(n, 3, 0))
# хар чулуун шон: хэд хэдэн налуу призм
def shard(m, x, z, w, h, lean, seed, col, n=5, moss=.18):
    r = np.random.RandomState(seed); a = np.arange(n) / n * 6.283 + r.uniform(0, 6); R = [(0., 1.18), (.38, 1.), (.74, .80), (1., .34)]; V = []
    for t, q in R: V += [(x + lean[0] * t + np.cos(b) * w * q * k, -.35 + (h + .35) * t + (r.uniform(-.10, .10) * h if t == 1. else 0), z + lean[1] * t + np.sin(b) * w * q * k * .85) for b, k in zip(a, r.uniform(.86, 1.14, n))]
    V.append((x + lean[0] * 1.02, h + .02, z + lean[1] * 1.02)); F = []
    for k in range(3):
        for i in range(n): j = (i + 1) % n; F += [(k * n + i, k * n + n + i, k * n + j), (k * n + j, k * n + n + i, k * n + n + j)]
    F += [(3 * n + i, 4 * n, 3 * n + (i + 1) % n) for i in range(n)]; facet(m, V, F, col, (x, h * .4, z), moss, seed=seed)
RK = rgb(104, 102, 112); shard('crag', 0, 0, .62, 2.5, (.16, -.10), 3, RK); shard('crag', .62, .18, .42, 1.55, (.18, .06), 4, RK * .92); shard('crag', -.55, .22, .40, 1.15, (-.20, .10), 5, RK * 1.04); shard('crag', .10, .62, .34, .62, (.02, .12), 6, RK * .96, moss=.3)
# хар үндэс: газраас гарч нуман дахин шигдэнэ, өргөстэй, үзүүр нь нил гэрэлтэй
BK, PU = rgb(34, 26, 38), rgb(96, 40, 130)
for i, (a, l, h, w) in enumerate([(.2, .95, .62, .085), (2.4, .80, .44, .070), (4.3, .70, .86, .060)]):
    d = A([np.cos(a), 0, np.sin(a)]); s = A([-d[2], 0, d[0]]); T = np.linspace(0, 1, 9); P = [d * l * (t - .35) + UP * (h * np.sin(np.pi * min(t * 1.08, 1.)) - .10) + s * .16 * np.sin(t * 5 + i) for t in T]; sweep('broot', P, [w * (1.15 - .75 * t) for t in T], [mix(BK, PU, .55 * max(0, t - .55)) * (1. + .25 * (k % 2)) for k, t in enumerate(T)], n=5)
    for k in (2, 4, 6): q = A(P[k]); e = s * (1 if k % 4 else -1) * .5 + UP * .8; sweep('broot', [q, q + e * .10, q + e * .20 + d * .04], [.022, .014, .002], BK * 1.3, n=4)
# аварга мод: зөвхөн иш, үндэс нь харагдана, титэм нь дэлгэцээс дээш. Ёроолд нь гэрэлтдэг хаг
B2 = rgb(96, 74, 62); r = np.random.RandomState(4); n = 13; a = np.arange(n) / n * 6.283; ridge = 1 + .16 * np.cos(a * 4 + .6) + .08 * np.cos(a * 7); V = []; C = []
for y, q in ((-.4, 1.75), (.10, 1.30), (.55, 1.00), (1.4, .84), (3.2, .76), (6.0, .70), (9.5, .62)): V += [(np.cos(b) * q * k * .9, y, np.sin(b) * q * k * .9) for b, k in zip(a, ridge)]; C += [B2 * (.72 + .5 * (i % 2)) * (.9 if y < .2 else 1.) for i in range(n)]
F = [t for k in range(6) for i in range(n) for t in ((k * n + i, k * n + n + i, k * n + (i + 1) % n), (k * n + (i + 1) % n, k * n + n + i, k * n + n + (i + 1) % n))]; add('avmod', V, F, C, ctr=(0, 2, 0))
for i in range(7): b = i / 7 * 6.283 + r.uniform(-.2, .2); l = r.uniform(1.5, 2.1); sweep('avmod', [(np.cos(b + w) * q, y, np.sin(b + w) * q) for q, y, w in ((.75, .75, 0), (1.1, .36, .06), (l, .14, .14), (l + .55, -.14, .22))], [.26, .20, .13, .05], [B2 * x for x in (.85, 1.15, .9, 1.1)], n=5)
for i in range(9):   # гэрэлтдэг хаг: COLOR.a
    b = r.uniform(.3, 2.8); y = r.uniform(.5, 2.4); q = .80; w = r.uniform(.07, .13); p = A([np.cos(b) * q, y, np.sin(b) * q]); d = A([np.cos(b), 0, np.sin(b)]); s = A([-d[2], 0, d[0]]); m = [p + s * np.cos(u) * w + d * (.10 + abs(np.cos(u * .5)) * .02 + .10 * np.sin(u)) + UP * (.02 * np.sin(u)) for u in np.linspace(0, np.pi, 6)]; add('avmod', [p + UP * .05] + m, [(0, k, k + 1) for k in range(1, 6)], rgb(90, 220, 230), sway=1., N=np.tile(UP + d * .4, (7, 1))); add('avmod', [p - UP * .03] + m, [(0, k + 1, k) for k in range(1, 6)], rgb(30, 110, 130), sway=.4, N=np.tile(-UP + d * .4, (7, 1)))
# хагас хатсан нарс: сийрэг, унжсан бор мөчир
N0, N1 = rgb(92, 66, 34), rgb(176, 132, 62); BR = rgb(112, 80, 58)
for s_ in ('', '_lo'):
    m = 'husk' + s_; r = np.random.RandomState(12); sweep(m, [(0, -.15, 0), (.03, 1.1, .02), (-.03, 2.3, 0), (.02, 3.5, 0)], [.15, .11, .075, .015], [BR * .8, BR, BR * .9, BR], n=5 if s_ else 7, sway=.1)
    for i in range(7 if s_ else 13):
        f = i / (6 if s_ else 12); a = i * 2.4; y = .85 + 2.35 * f; l = (1.05 - .72 * f) * r.uniform(.8, 1.15); d = A([np.cos(a), 0, np.sin(a)]); e = A([-d[2], 0, d[0]]); p = [UP * y, d * l * .5 + UP * (y + .06), d * l + UP * (y - .16)]; sweep(m, p, [.030, .020, .006], BR * .9, n=3 if s_ else 4, sway=.2)
        if i % 3 != 1:
            w = l * .30; V = [p[0] + d * l * .25, p[1] + e * w - UP * .16, p[2] - UP * .20, p[1] - e * w - UP * .16, p[1] + UP * .05]; c = [N0, N1, N1 * .9, N1, N0 * 1.1]; tone = r.uniform(.8, 1.12); add(m, V, [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], [q * tone for q in c], sway=.4, N=np.tile(UP + d * .3, (5, 1))); add(m, V, [(1, 0, 4), (2, 1, 4), (3, 2, 4), (0, 3, 4)], [q * tone * .55 for q in c], sway=.4, N=np.tile(-UP, (5, 1)))
# хожуул
n = 9; a = np.arange(n) / n * 6.283; r = np.random.RandomState(9); V = [(np.cos(b) * .30, -.1, np.sin(b) * .30) for b in a] + [(np.cos(b) * .20, .30 + (.18 if i % 4 == 1 else r.uniform(0, .08)), np.sin(b) * .20) for i, b in enumerate(a)] + [(0, .26, 0)]; facet('stump', V, [t for i in range(n) for t in ((i, n + i, (i + 1) % n), ((i + 1) % n, n + i, n + (i + 1) % n))], rgb(110, 78, 54), (0, .1, 0)); add('stump', V, [(n + i, 2 * n, n + (i + 1) % n) for i in range(n)], rgb(196, 152, 98), N=np.tile(UP, (2 * n + 1, 1)))
for b in (.4, 2.3, 4.4): sweep('stump', [(np.cos(b) * .2, .10, np.sin(b) * .2), (np.cos(b) * .42, .04, np.sin(b) * .42), (np.cos(b) * .6, -.06, np.sin(b) * .6)], [.08, .06, .02], rgb(100, 70, 50), n=4)
# зэгс
r = np.random.RandomState(3)
for i in range(9):
    b = r.uniform(0, 6.283); q = r.uniform(.02, .20); h = r.uniform(.45, .85); x, z = np.cos(b) * q, np.sin(b) * q; d = A([np.cos(b), 0, np.sin(b)]); s = A([-d[2], 0, d[0]]) * .014; P = A([x, 0, z]); add('reed', [P - s, P + s, P + d * .06 + UP * h * .6 + s * .8, P + d * .06 + UP * h * .6 - s * .8, P + d * .16 + UP * h], [(0, 1, 2), (0, 2, 3), (3, 2, 4)], [rgb(70, 92, 40)] * 2 + [rgb(118, 134, 58)] * 2 + [rgb(170, 160, 84)], sway=A([0, 0, .5, .5, 1.]), N=np.tile(UP, (5, 1)))
    if i % 3 == 0: sweep('reed', [P, P + UP * h * .7, P + UP * h * .98], .007, rgb(120, 118, 60), n=3, sway=.6); sweep('reed', [P + UP * h * .82, P + UP * h * .94, P + UP * h * 1.04], [.022, .026, .012], rgb(112, 66, 34), n=5, sway=.9)
# холын мод
for y, q, h, c in ((.0, .95, 1.9, rgb(28, 78, 58)), (1.1, .66, 2.2, rgb(52, 112, 60))): V = [(np.cos(b) * q, y, np.sin(b) * q) for b in np.arange(5) / 5 * 6.283] + [(0, y + h, 0)]; add('cone', V, [((i + 1) % 5, i, 5) for i in range(5)], [c * .8] * 5 + [c * 1.25], ctr=(0, y + .5, 0))
E.write(E.OUT + 'shine.glb')
