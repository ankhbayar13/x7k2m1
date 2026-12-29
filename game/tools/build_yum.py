#!/usr/bin/env python3
"""Оньсого, замын эд зүйлс -> game/env/yum.glb (зураггүй, өнгө цэгт). ruin нурсан гүүр, sal сал, gal хуучин түүдэг.
python3 game/tools/build_yum.py, дараа нь godot --headless --import"""
import numpy as np, build_env as E
from build_env import add, sweep, ico, rgb, A
E.M.clear(); UP = A([0, 1., 0]); P1 = rgb(150, 104, 62); BOXF = [(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)]
def rot(x=0, y=0, z=0):
    x, y, z = np.radians([x, y, z]); cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z)
    return A([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ A([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]) @ A([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
def box(m, c, s, col, r=(0, 0, 0), ctr=None):   # c төв, s бүтэн хэмжээ
    V = A([(a * s[0] / 2, b * s[1] / 2, d * s[2] / 2) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)]) @ rot(*r).T + A(c); add(m, V, BOXF, col, ctr=c, flat=True)
def log(m, a, b, q, col, n=6): a, b = A(a, float), A(b, float); sweep(m, [a, (a + b) / 2, b], [q, q * 1.04, q * .94], col, n=n); [sweep(m, [p, p + (p - o) / np.linalg.norm(p - o) * .012], [q * .8, .004], rgb(206, 164, 104), n=n) for p, o in ((a, b), (b, a))]
r = np.random.RandomState(6)
# нурсан гүүр: хоёр эргээс цухуйсан үлдэгдэл, дунд нь тасарсан. Урт нь z дагуу, голын төв (0, 0, 0)
for s in (-1, 1):
    for x in (-.62, .62): sweep('ruin', [(x, -.55, s * 2.55), (x + r.uniform(-.05, .05), .62, s * 2.6)], [.060, .050], P1 * .75, n=5); sweep('ruin', [(x, -1.1, s * 1.35), (x * 1.1, r.uniform(.12, .42), s * 1.30)], [.060, .046], P1 * .66, n=5); sweep('ruin', [(x * .8, .06, s * 2.9), (x * .8, .03, s * 2.0), (x * .8, -.08 - .1 * r.rand(), s * r.uniform(1.0, 1.3))], [.07, .065, .03], P1 * .7, n=5)
    sweep('ruin', [(-.62, .46, s * 2.6), (-.62, .28, s * 1.9), (-.66, -.02, s * 1.45)], .020, rgb(176, 148, 96), n=4)
    for i, z in enumerate((2.85, 2.6, 2.35, 2.1, 1.85, 1.6, 1.3)):
        if (i, s) in ((3, 1), (5, 1), (2, -1), (5, -1)): continue
        box('ruin', (r.uniform(-.05, .05), .10 - .035 * i, s * z), (1.34 * r.uniform(.8, 1.), .045, .21), P1 * r.uniform(.72, 1.05), (r.uniform(-4, 4) - s * 3 * i * .5, r.uniform(-7, 7), r.uniform(-3, 3) * i * .8))
box('ruin', (.35, -.20, .35), (1.1, .045, .20), P1 * .7, (6, 54, 8)); box('ruin', (-.5, -.22, -.4), (.9, .045, .20), P1 * .8, (-5, -30, -6)); sweep('ruin', [(-1.0, -.35, .1), (-.2, -.16, .3), (.5, -.30, .6)], [.05, .045, .02], P1 * .6, n=5)
# сал: дүнзнүүд, хоёр хөндлөвч, олс, гишгүүр. Урт нь z дагуу
for i in range(6): x = -.55 + i * .22; log('sal', (x, 0, -.95 + r.uniform(-.09, .07)), (x + r.uniform(-.02, .02), 0, .95 + r.uniform(-.07, .09)), .105, P1 * r.uniform(.78, 1.05))
for z in (-.62, .62): log('sal', (-.70, .135, z), (.70, .135, z), .045, P1 * .8, 5); [sweep('sal', [(x, .02, z - .055), (x, .195, z), (x, .02, z + .055)], .016, rgb(204, 178, 120), n=4) for x in np.linspace(-.55, .55, 6)]
sweep('sal', [(.50, .10, .55), (.51, .95, .52), (.52, 1.55, .50)], [.026, .022, .016], P1 * .9, n=5)   # шурга мод
# хуучин түүдэг: чулуун тойрог, шатсан мод, үнс
add('gal', [(0, .035, 0)] + [(np.cos(b) * .34, .012, np.sin(b) * .34) for b in np.arange(12) / 12 * 6.283], [(0, (i + 1) % 12 + 1, i + 1) for i in range(12)], [rgb(120, 114, 112)] + [rgb(66, 58, 58)] * 12, ctr=(0, -1, 0))
V, F = ico(1); V, F = A(V), A(F)
for i in range(9): b = i / 9 * 6.283; s = r.uniform(.085, .13); add('gal', V * (1 + r.uniform(-.14, .14, (len(V), 1))) * s * A([1.1, .8, 1.]) + A([np.cos(b) * .40, .04, np.sin(b) * .40]), F, rgb(126, 124, 130) * r.uniform(.75, 1.1), ctr=(np.cos(b) * .40, .04, np.sin(b) * .40), flat=True)
for b in (.3, 1.5, 2.6, 4.2): d = A([np.cos(b), 0, np.sin(b)]); sweep('gal', [d * .30 + UP * .03, d * .05 + UP * .10, d * -.10 + UP * .16], [.040, .036, .022], rgb(48, 38, 36), n=5)
E.write(E.OUT + 'yum.glb')
