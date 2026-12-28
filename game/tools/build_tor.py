#!/usr/bin/env python3
"""Хар үндэс: баригдсан хүмүүсийн тор (netF урд тал, netB ард тал), морийг орооцолдуулсан ороонго (vine0-2, морины байрлалаас), үндэсний зангилаа (root), тайрсны дараах (stub): game/env/tor.glb.
Байрлалыг field.gd HORSE, THORN, NET_R-ээс уншина: тэдгээрийг өөрчилбөл дахин ажиллуул. Өнгө нь цэгт, a = гэрэлтэх. python3 game/tools/build_tor.py, дараа нь godot --headless --import"""
import numpy as np, re, build_env as E
from build_env import A, rgb, sweep, add, ico
from scipy.interpolate import CubicSpline
src = open(E.OUT + '../field.gd').read(); vec = lambda n: [A([float(a), float(b)]) for a, b in re.findall(r'Vector2\((-?[\d.]+), (-?[\d.]+)\)', next(l for l in src.splitlines() if re.match('const ' + n + '\\b', l)))]; num = lambda n: float(re.search(r'const ' + n + r' := (-?[\d.]+)', src).group(1))
E.M.clear(); B0, B1, GL = rgb(52, 40, 60), rgb(108, 82, 118), rgb(206, 104, 255); r = np.random.RandomState(8)
def vine(m, P, w0, w1, n=16, k=6, thorns=7, seed=0, glow=.8):
    """Мушгирсан үндэс, өргөстэй. P: дамжих цэгүүд"""
    q = np.random.RandomState(seed); P = A(P, float); t = np.linspace(0, 1, len(P)); f = CubicSpline(t, P); x = np.linspace(0, 1, n); V = f(x); w = np.linspace(w0, w1, n) * (1 + .16 * np.sin(np.arange(n) * 2.1 + seed)); sweep(m, V, list(w), [B0 * (1 - z) + B1 * z for z in (np.arange(n) % 2) * .75], n=k)
    for i in range(thorns):
        z = (i + .5) / thorns + q.uniform(-.03, .03); p = f(z); d = f(z, 1); d /= np.linalg.norm(d) + 1e-9; u = np.cross(d, q.normal(size=3)); u /= np.linalg.norm(u) + 1e-9; u[1] = abs(u[1]) * .8 + .2 if p[1] < .15 else u[1]; W = np.interp(z, x, w); L = W * 1.5 + .035
        sweep(m, [p + u * W * .5, p + u * (W + L * .55) + d * L * .2, p + u * (W + L) + d * L * .55], [W * .55 + .006, W * .28 + .004, .001], [B1, GL * .75, GL], n=4, sway=glow)
# ---- тор: өндгөвч шиг дээшээ нийлсэн үндэс, хоёр цагираг. Урд нь +z
R = num('NET_R'); H = 1.34; N = 13
for i in range(N):
    a = (i + .5) / N * 2 * np.pi; m = 'netF' if np.cos(a) > .12 else 'netB'; b = a + .34 * (1 if i % 2 else -1); at = lambda a, q, y: (np.sin(a) * R * q, y, np.cos(a) * R * q)
    vine(m, [at(a, 1.12, -.12), at(a, 1.04, .22), at(a * .7 + b * .3, 1.0, .62), at(a * .3 + b * .7, .74, 1.05), at(b, .30, H - .03), at(b + 1.2, .10, H + .06)], .060, .034, n=13, thorns=6, seed=i)
for y, q, c in ((.36, 1.03, 0.), (.80, .93, .9)):
    for m, lo, hi in (('netF', -1.62, 1.62), ('netB', 1.55, 4.73)): vine(m, [(np.sin(a) * R * q, y + .05 * np.sin(a * 5 + c), np.cos(a) * R * q) for a in np.linspace(lo, hi, 9)], .032, .032, n=22, thorns=9, seed=30 + int(y * 10) + len(m) + (m == 'netB'))
for s in (1, -1): vine('netF', [(s * .42, .20, R * 1.02), (s * .10, .52, R * 1.10), (-s * .22, .86, R * .95), (-s * .5, 1.02, R * .62)], .040, .026, n=10, thorns=5, seed=50 + s)
V, F = ico(1); add('netF', V * A([.15, .15, .10]) + A([0, .56, R * 1.06]), F, np.where(V[:, 2:] > .3, GL, B1), sway=np.where(V[:, 2] > .3, .9, .2), ctr=(0, .56, R * 1.06))   # зангилаа: энд цохино
for i in range(5): a = -1.0 + i * .5; vine('netS', [(np.sin(a) * R * 1.12, -.1, np.cos(a) * R * 1.12), (np.sin(a) * R * 1.06, .08, np.cos(a) * R * 1.06), (np.sin(a) * R * 1.10, .17 + .05 * (i % 2), np.cos(a) * R * 1.12)], .055, .040, n=5, thorns=1, seed=70 + i)   # тайрсны үлдэгдэл
# ---- ороонгын зангилаа, тайрсан нь
for i in range(5): a = i / 5 * 6.283 + .3; vine('root', [(np.cos(a) * .44, -.06, np.sin(a) * .44), (np.cos(a) * .26, .09, np.sin(a) * .26), (np.cos(a + .8) * .13, .24, np.sin(a + .8) * .13), (np.cos(a + 1.9) * .10, .40, np.sin(a + 1.9) * .10), (np.cos(a + 2.8) * (.16 + .03 * i), .54 + .04 * (i % 3), np.sin(a + 2.8) * (.16 + .03 * i))], .060, .020, n=10, thorns=5, seed=90 + i)
V, F = ico(1); add('root', V * .135 + A([0, .22, 0]), F, np.where((np.arange(len(V)) % 3 == 0)[:, None], GL, B1), sway=np.where(np.arange(len(V)) % 3 == 0, .9, .25), ctr=(0, .22, 0))
for i in range(5): a = i / 5 * 6.283 + .3; vine('stub', [(np.cos(a) * .44, -.07, np.sin(a) * .44), (np.cos(a) * .26, .05, np.sin(a) * .26), (np.cos(a + .6) * .12, .10, np.sin(a + .6) * .12)], .050, .045, n=5, thorns=1, seed=110 + i, glow=.0)
# ---- морь руу очсон ороонго (дэлхийн чигээр, морины байрлалаас)
Y = np.radians(num('HORSE_YAW')); HO = vec('HORSE')[0]; TH = vec('THORN'); W = lambda x, y, z: A([x * np.cos(Y) + z * np.sin(Y), y, -x * np.sin(Y) + z * np.cos(Y)])
def coil(c, rad, y0, y1, turns, k, a0=0.): return [W(c[0] + np.cos(a0 + a) * rad, y0 + (y1 - y0) * a / (turns * 6.283), c[1] + np.sin(a0 + a) * rad) for a in np.linspace(0, turns * 6.283, k)]
LEG = [(-.112, -.36), (.112, -.36), (.108, .33), (-.108, .33)]
pick = [(-.108, .33), (-.112, -.36), (.108, .33)]
for i, t in enumerate(TH):
    o = A([t[0] - HO[0], 0, t[1] - HO[1]]); leg = min(LEG, key=lambda l: np.linalg.norm(W(l[0], 0, l[1]) - o) + (9 if l in [q for q, _ in globals().get('used', [])] else 0)); used = globals().setdefault('used', []); used.append((leg, i)); c = W(leg[0], 0, leg[1]); s = A([-(c - o)[2], 0, (c - o)[0]]); s /= np.linalg.norm(s)
    vine('vine%d' % i, [o + A([0, .16, 0]), o * .78 + c * .22 + s * .22 + A([0, .20, 0]), o * .52 + c * .48 - s * .16 + A([0, .05, 0]), o * .26 + c * .74 + s * .14 + A([0, .17, 0])] + coil(leg, .088, .10, .40, 1.8, 9, 1.5 * i), .050, .026, n=40, k=5, thorns=15, seed=130 + i)
    vine('vine%d' % i, [o + A([0, .12, 0]), o * .7 + c * .3 - s * .30 + A([0, .10, 0]), o * .4 + c * .6 - s * .10 + A([0, .28, 0]), o * .2 + c * .8 - s * .25 + A([0, .06, 0])], .036, .014, n=16, k=5, thorns=6, seed=140 + i)
L = lambda *P: [W(*p) for p in P]
vine('vine1', L((-.34, .02, -.62), (-.225, .34, -.46), (-.185, .70, -.36), (0, .825, -.33), (.185, .70, -.30), (.225, .36, -.24), (.33, .02, -.20)), .034, .024, n=24, k=5, thorns=10, seed=150)
vine('vine0', L((.40, .02, .62), (.235, .40, .50), (.165, .70, .47), (0, .90, .385), (-.165, .68, .44), (-.235, .40, .40), (-.36, .02, .30)), .034, .024, n=24, k=5, thorns=10, seed=151)
n = {k: sum(len(w[3]) for w in v) for k, v in E.M.items()}; E.write(E.OUT + 'tor.glb'); print(n, sum(n.values()))
