#!/usr/bin/env python3
"""Урт цагаан мангасын хавцлын чимэг -> game/env/havtsal.glb (зураггүй, өнгө цэгт): tereg хугарсан тэрэг, tug унасан туг, yas яс, gutal хаягдсан гутал, husk_ эвдэрхий бамбай.
Байрлалыг boss3.gd DECOR. python3 game/tools/build_havtsal.py, дараа нь godot --headless --import"""
import numpy as np, build_env as E
from build_env import add, sweep, ico, rgb, A
E.M.clear(); UP = A([0, 1., 0]); r = np.random.RandomState(5); BOXF = [(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)]
def rot(x=0, y=0, z=0):
    x, y, z = np.radians([x, y, z]); cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z)
    return A([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ A([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]) @ A([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
def box(m, c, s, col, q=(0, 0, 0)): V = A([(a * s[0] / 2, b * s[1] / 2, d * s[2] / 2) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)]) @ rot(*q).T + A(c); add(m, V, BOXF, col, ctr=c, flat=True)
def blob(m, c, s, col, sub=1, jag=0., flat=False): V, F = ico(sub); add(m, V * (1 + r.uniform(-jag, jag, (len(V), 1))) * A(s) + A(c), F, A(col) * (.80 + .20 * V[:, 1:2]), ctr=c, flat=flat)
def put(fn, c, q): return lambda P: (A(P, float) @ rot(*q).T) + A(c)
W0, W1, IR, BONE, GOLD, BLUE, RED = rgb(104, 72, 44), rgb(138, 100, 62), rgb(70, 66, 72), rgb(214, 204, 178), rgb(206, 158, 62), rgb(44, 72, 132), rgb(134, 34, 34)
def wheel(m, c, q, R=.44, broken=0):   # монгол тэрэгний дугуй: мөөр, хигээс, бул
    T = put(None, c, q); n = 20; lost = range(2, 2 + broken); a = np.arange(n + 1) / n * 2 * np.pi
    for i in range(0, n, 2):
        if i // 2 in lost: continue
        b = np.linspace(a[i] + .03, a[i + 2] - .03, 4); sweep(m, T(np.c_[np.cos(b) * R, np.sin(b) * R, b * 0]), .034, W0 * r.uniform(.85, 1.15), n=5)
    for i in range(10):
        if i in lost and i % 2: continue
        b = a[i * 2] + .16; k = .55 if i in lost else 1.; sweep(m, T([(np.cos(b) * .05, np.sin(b) * .05, 0), (np.cos(b) * R * k, np.sin(b) * R * k, 0)]), .017, W1 * r.uniform(.85, 1.1), n=4)
    sweep(m, T([(0, 0, -.085), (0, 0, -.04), (0, 0, .04), (0, 0, .085)]), [.045, .066, .066, .045], W0 * .8, n=8)
# тэрэг: нэг дугуй дээрээ хазайсан, нөгөө нь тусдаа хэвтэнэ
wheel('tereg', (.02, .42, .44), (0, 0, 8)); wheel('tereg', (-.95, .055, -.75), (84, 20, 0), broken=3)
T = put(None, (0, .30, 0), (24, 0, 3)); Q = (24, 0, 3)
for z in (-.27, .27): sweep('tereg', T([(-.62, .02, z), (.55, .02, z), (1.45, .06, z * .82)] if z > 0 else [(-.62, .02, z), (.55, .02, z), (.98, .05, z * .9)]), [.032, .032, .022], W0, n=5)
sweep('tereg', T([(0, .0, -.50), (0, .0, .46)]), .034, W0 * .75, n=6)
for i, x in enumerate(np.linspace(-.54, .48, 7)):
    if i in (2, 5): continue
    p = T([(x, .055, r.uniform(-.04, .04))])[0]; box('tereg', p, (.135, .026, .62 if i != 3 else .36), W1 * r.uniform(.8, 1.12), (Q[0], r.uniform(-4, 4), Q[2]))
for x in (-.55, -.18): sweep('tereg', T([(x, .04, -.30), (x - .02, .34, -.32)]), .018, W0, n=4)
sweep('tereg', T([(-.60, .32, -.32), (.12, .30, -.33)]), .017, W1, n=4); box('tereg', (.98, .02, -.62), (.52, .024, .11), W1 * .9, (2, 38, 4)); box('tereg', (-.30, .02, .98), (.40, .024, .10), W1, (0, -24, -3))
for c in ((-.35, .10, -.98), (.42, .08, -.88)): blob('tereg', c, (.17, .12, .14), rgb(122, 104, 74), jag=.12, flat=True)   # уут
# туг: хугарсан иш, сарвайсан дэл, урагдсан хөх даавуу алтан тойрогтой
sweep('tug', [(-1.35, .03, .05), (-.2, .05, .0), (.62, .16, -.04)], [.022, .024, .024], W0, n=6); sweep('tug', [(.70, .20, -.02), (1.18, .08, .22)], [.024, .020], W0 * 1.1, n=6)
sweep('tug', [(-1.35, .03, .05), (-1.46, .04, .056), (-1.60, .05, .064), (-1.74, .05, .072)], [.026, .046, .030, .002], IR * 1.25, n=4)
for i in range(11): b = i / 11 * 6.283; e = A([-1.36, .06, .05]) + A([.02, abs(np.cos(b)) * .05, np.sin(b) * .06]); sweep('tug', [e, e + A([.12, .03 * np.cos(b), np.sin(b) * .13]), e + A([.32, -.045, np.sin(b) * .20])], [.022, .018, .003], rgb(38, 32, 40) * r.uniform(.8, 1.5), n=4)
nx, nz = 9, 6; V = []; F = []; C = []
for i in range(nx):
    for j in range(nz):
        x = -.95 + i * .135; z = .06 + j * .125; tear = (i == nx - 1) * .07 * (j % 2) + (j == nz - 1) * .10 * (i % 2); V.append((x - (i == nx - 1) * tear, .035 + .035 * abs(np.sin(i * 1.3 + j * .9)) + .05 * max(0, 1 - j) , z - (j == nz - 1) * tear)); d = np.hypot(x + .42, z - .36); C.append(GOLD if .13 < d < .22 else BLUE * (1. + .16 * np.sin(i * 2.1 + j)))
        if i < nx - 1 and j < nz - 1 and not (i, j) in ((6, 3), (2, 4)): q = i * nz + j; F += [(q, q + 1, q + nz), (q + 1, q + nz + 1, q + nz)]
V = A(V); C = A(C); add('tug', np.r_[V, V], F + [(a + len(V), c + len(V), b + len(V)) for a, b, c in F], np.r_[C, C * .7], N=np.r_[np.tile(UP, (len(V), 1)), np.tile(-UP, (len(V), 1))])
# яс: үхрийн гавал, хавирга, шаант
blob('yas', (0, .115, 0), (.115, .10, .13), BONE, 2); sweep('yas', [(0, .10, .08), (0, .08, .22), (0, .055, .36)], [.080, .060, .046], BONE * .96, n=7)
for s in (-1, 1): sweep('yas', [(s * .08, .17, -.03), (s * .22, .22, -.05), (s * .32, .36, .0), (s * .33, .47, .06)], [.034, .030, .020, .003], BONE * .72, n=5); blob('yas', (s * .078, .125, .075), (.030, .032, .032), rgb(26, 18, 26))
for i in range(5): z = -.32 - i * .15; h = .36 - .03 * i; [sweep('yas', [(s * .02 + .05, .02, z), (s * .20 + .05, h * .62, z - .02), (s * .20 + .05, h, z - .02), (s * .06 + .05, h * 1.16, z - .03)], [.020, .020, .017, .006], BONE * r.uniform(.82, 1.04), n=4) for s in ((-1, 1) if i != 2 else (1,))]
sweep('yas', [(.05, .03, -.24), (.05, .04, -1.0)], .032, BONE * .85, n=5); sweep('yas', [(.42, .03, .10), (.74, .03, -.12)], [.030, .024], BONE * .92, n=5); [blob('yas', c, (.045, .034, .040), BONE * .92) for c in ((.41, .035, .09), (.44, .035, .13), (.74, .03, -.14), (.77, .03, -.10))]
# гутал: хажуу тийш унасан, хоншоор нь ээтэн
T = put(None, (0, .085, 0), (0, 0, 78)); BR = rgb(112, 62, 34)
sweep('gutal', T([(0, .34, -.02), (0, .20, -.02), (0, .06, .0), (0, .0, .02)]), [.082, .070, .066, .062], BR, n=8); sweep('gutal', T([(0, .02, -.02), (0, .0, .08), (0, -.005, .19), (0, .03, .26), (0, .085, .29)]), [.060, .058, .046, .026, .004], BR * .94, n=7); sweep('gutal', T([(0, .335, -.02), (0, .365, -.02)]), [.088, .088], GOLD, n=8); sweep('gutal', T([(0, .355, -.02), (0, .372, -.02)]), [.070, .066], rgb(30, 18, 18), n=8); sweep('gutal', T([(0, -.052, -.05), (0, -.058, .10), (0, -.045, .20)]), [.046, .050, .034], rgb(60, 36, 26), n=6)
# бамбай: газарт хатгагдсан, хагас хугарсан
n = 16; R = .34; V = [(0, 0, .085)]; C = [GOLD]
for q, z in ((.35, .07), (.75, .035), (1., 0.)): V += [(np.cos(b) * R * q, np.sin(b) * R * q, z) for b in np.arange(n) / n * 6.283]; C += [RED if q < .5 else (RED * .85 if q < .9 else GOLD * .8)] * n
F = [(0, 1 + i, 1 + (i + 1) % n) for i in range(n)] + [f for k in (0, 1) for i in range(n) if not (k == 1 and i in (2, 3)) for f in ((1 + k * n + i, 1 + k * n + n + i, 1 + k * n + (i + 1) % n), (1 + k * n + (i + 1) % n, 1 + k * n + n + i, 1 + k * n + n + (i + 1) % n))]
V = put(None, (0, .20, 0), (-28, 0, 20))(V); C = A(C); add('husk_', np.r_[V, V], F + [(a + len(V), c + len(V), b + len(V)) for a, b, c in F], np.r_[C, C * .5], N=np.r_[np.tile(A([0, .47, .88]), (len(V), 1)), np.tile(A([0, -.47, -.88]), (len(V), 1))])
E.write(E.OUT + 'havtsal.glb')
