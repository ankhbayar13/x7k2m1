# Бүх дуу чимээ, хөгжмийг тооцоолж үүсгэнэ (татсан, хуулсан дуу байхгүй): python3 tools/build_duu.py [нэр,нэр... зөвхөн сонсох wav: /tmp/duu]
# Гарах нь: web/duu/duu.mp3 (бүх богино дуу дараалсан), oi, gorhi, gal, calm, fight, boss .mp3, duu.json, ../duu_map.gd. numpy, scipy, ffmpeg хэрэгтэй
import numpy as np, sys, os, json, subprocess, wave
from scipy.signal import butter, sosfilt, fftconvolve
SR = 44100; here = os.path.dirname(os.path.abspath(__file__)); OUT = f'{here}/../web/duu'; R = np.random.RandomState(7); PI2 = 2 * np.pi
T = lambda s: np.arange(int(s * SR)) / SR
def env(n, a, d, p=3.0): t = np.arange(n) / SR; return np.minimum(1, t / max(a, 1e-4)) * np.exp(-np.maximum(0, t - a) * p / d)
def filt(x, lo=None, hi=None, o=2):
    if lo and hi: s = butter(o, [lo, hi], 'band', fs=SR, output='sos')
    elif lo: s = butter(o, lo, 'high', fs=SR, output='sos')
    else: s = butter(o, hi, 'low', fs=SR, output='sos')
    return sosfilt(s, x)
def noise(s): return R.uniform(-1, 1, int(s * SR))
def sweep(f0, f1, s, k=1.0): t = T(s) / s; f = f0 * (f1 / f0) ** (t ** k); return np.cumsum(f) / SR * PI2
def moving(x, f0, f1, q=1.2, k=1.0):   # давтамж нь гулсдаг шүүлтүүр (хэсэгчилсэн)
    n = len(x); out = np.zeros(n); h = 1024; w = np.hanning(2 * h)
    for i in range(0, n, h):
        a = max(0, i - h); b = min(n, i + h); f = f0 * (f1 / f0) ** ((i / n) ** k); y = filt(x[max(0, a - 2048):b], max(30, f / q), min(20000, f * q)); y = y[len(y) - (b - a):]; out[a:b] += y * w[h - (i - a):h - (i - a) + b - a]
    return out
def mix(*L):   # [(дуу, хэзээ, чанга)]
    n = max(int(a * SR) + len(x) for x, a, g in L); o = np.zeros(n)
    for x, a, g in L: i = int(a * SR); o[i:i + len(x)] += x * g
    return o
def pad(x, s): return np.concatenate([x, np.zeros(int(s * SR))])
def room(x, s=.5, wet=.25, hi=5000):   # богино цуурай
    n = int(s * SR); ir = R.randn(n) * np.exp(-np.arange(n) / SR * 6.5 / s); ir = filt(ir, 200, hi, 1); ir /= np.sqrt((ir ** 2).sum()); y = np.zeros(len(x) + n); y[:len(x)] = x; w = fftconvolve(x, ir); y[:len(w)] += wet * w; return y
def bell(f, s, parts=((1, 1), (2.76, .5), (5.4, .25), (8.9, .12))): t = T(s); return sum(g * np.sin(PI2 * f * r * t) * np.exp(-t * (3.0 + 1.6 * r) / s) for r, g in parts) * np.minimum(1, t / .002)
def thump(f0, f1, s):   # утасны жижиг чанга яригч 300 Гц-ээс доошхыг бараг гаргадаггүй: дээд давтамжийг нь нэмж өгнө
    n = int(s * SR); p = sweep(f0, f1, s, .5); return np.sin(p) * env(n, .003, s, 5) + sum(g * np.sin(h * p) * env(n, .002, s * d, 5) for h, g, d in ((2, .55, .8), (3, .5, .65), (5, .38, .5), (7, .25, .4)))
def tone(f, s, a=.01, p=4, h=(1, .4, .2, .1)): t = T(s); return sum(g * np.sin(PI2 * f * (i + 1) * t) for i, g in enumerate(h)) * env(len(t), a, s, p)
def ks(f, s, bright=.5, seed=0):   # татсан утас (товшуур)
    n = int(SR / f); r = np.random.RandomState(seed + int(f)); b = r.uniform(-1, 1, n); b = np.convolve(b, np.ones(3) / 3, 'same') * (1 - bright) + b * bright; N = int(s * SR); o = np.zeros(N + n); o[:n] = b; dec = .5 * .5 ** (1 / (f * s * .5))
    for i in range(n, N, n): p = o[i - n:i]; o[i:i + n] = dec * (p + np.concatenate([[o[i - n - 1] if i > n else 0], p[:-1]]))
    return o[:N] * np.minimum(1, np.arange(N)[::-1] / 800)
S = {}
# [дуу, чанга 0..1, өндөр нь бага зэрэг санамсаргүй өөрчлөгдөх үү]
IMPACT = 'hit hit_big hurt slam crack chop tread land step step_wood step_stone hoof hoofs rolling burst fall roll door chest growl roar stone_put shagai'.split()   # утсан дээр тод сонсогдохоор нягтруулна
def add(n, x, g=1.0, vary=1):
    x = np.asarray(x, float); x = filt(x, 75); x /= np.abs(x).max() + 1e-9
    if n in IMPACT: x = x * .8 + 1.5 * filt(x, 420, None, 1); x = np.tanh(2.4 * x / np.abs(x).max())
    x /= np.abs(x).max() + 1e-9; k = min(len(x), 400); x[-k:] *= np.linspace(1, 0, k); S[n] = (x, g, vary)

def sfx():
    # сэлэм, бие
    def sw(s, f0, f1, q=1.7): x = moving(noise(s), f0, f1, q, .8); e = np.sin(np.linspace(0, np.pi, len(x)) ** 1.0) ** 2.2; return x * e
    add('swing', sw(.20, 900, 3600) + .12 * sw(.20, 5000, 9000), .42); add('swing_big', mix((sw(.32, 500, 3000), 0, 1), (bell(2900, .3) * .10, .06, 1)), .55); add('swing_low', sw(.36, 160, 750, 2.0), .75)
    add('roll', mix((filt(noise(.34), 120, 900) * np.sin(np.linspace(0, np.pi, int(.34 * SR))) ** 1.5, 0, 1), (thump(120, 60, .12), .10, .5), (thump(110, 60, .12), .24, .5)), .5); add('hop', sw(.18, 300, 1400, 2.0), .35)
    ring = lambda f, s: bell(f, s, ((1, 1), (1.51, .7), (2.32, .5), (3.93, .35), (5.1, .2)))
    add('draw', room(mix((moving(noise(.30), 2500, 7500, 1.5) * np.linspace(.2, 1, int(.30 * SR)) ** 2, 0, .8), (ring(2350, .9), .24, .30)), .4, .2, 9000), .5); add('sheath', mix((moving(noise(.24), 6000, 2200, 1.5) * np.linspace(1, .3, int(.24 * SR)), 0, .7), (thump(300, 120, .07), .22, 1), (ring(1500, .15), .22, .2)), .42)
    add('hurt', mix((thump(190, 70, .22), 0, 1), (filt(noise(.09), 400, 2600) * env(int(.09 * SR), .002, .09), 0, .6)), .7); add('fall', mix((thump(120, 45, .3), 0, 1), (filt(noise(.35), 100, 900) * env(int(.35 * SR), .004, .35), 0, .5), (thump(100, 50, .2), .16, .5)), .7)
    c = noise(.26); add('cloth', moving(c, 700, 1800, 2.2) * np.abs(np.sin(np.linspace(0, 3 * np.pi, len(c)))) ** 1.4, .38)
    hitb = lambda f, s, br: mix((thump(f, f * .35, s), 0, 1), (filt(noise(.05), 900, 6000) * env(int(.05 * SR), .001, .05), 0, br), (filt(noise(.16), 150, 1100) * env(int(.16 * SR), .002, .16), .004, .8))
    add('hit', hitb(230, .16, .8), .72); add('hit_big', mix((hitb(170, .30, 1.0), 0, 1), (thump(75, 40, .35), .01, .9), (ring(1250, .22), 0, .10)), .9)
    add('clank', mix((ring(1150, .42), 0, .7), (ring(1730, .25), .004, .4), (thump(260, 140, .08), 0, .8), (filt(noise(.03), 2500) * env(int(.03 * SR), .001, .03), 0, .6)), .5)
    # алхам
    st = lambda lo, hi, s, f: mix((filt(noise(s), lo, hi) * env(int(s * SR), .004, s, 5), 0, .7), (thump(f, f * .5, s * .8), 0, .8)); add('step', mix((st(250, 1700, .11, 95), 0, 1), (filt(noise(.09), 1800, 5200) * env(int(.09 * SR), .02, .09), .015, .22)), .5)
    add('step_wood', mix((thump(210, 150, .10), 0, 1), (tone(330, .07, .002, 6), 0, .4), (st(300, 1500, .05, 120), 0, .4)), .55); add('step_stone', mix((filt(noise(.05), 900, 4200) * env(int(.05 * SR), .001, .05, 6), 0, 1), (thump(260, 130, .06), 0, .6)), .42)
    dr = lambda f, s: np.sin(sweep(f, f * 1.9, s)) * env(int(s * SR), .003, s, 5); add('step_water', mix((filt(noise(.24), 500, 4500) * env(int(.24 * SR), .012, .24, 5), 0, .8), (dr(480, .07), .05, .4), (dr(760, .05), .11, .3), (dr(620, .06), .16, .25)), .5)
    add('land', mix((thump(130, 55, .18), 0, 1), (filt(noise(.14), 200, 1500) * env(int(.14 * SR), .003, .14, 5), 0, .5)), .6); add('jump', mix((sw(.16, 350, 1300, 2.0), 0, .8), (thump(150, 220, .09), 0, .35)), .4)
    # Мөнх: чавх, исгэрээ
    t = T(.24); add('pull', filt(noise(.24), 700, 2500) * (np.sin(PI2 * 46 * t * (1 + t)) > .3) * np.linspace(.3, 1, len(t)) + .25 * np.sin(sweep(180, 330, .24)), .32); add('sling', mix((ks(190, .22, .9), 0, 1), (sw(.16, 1500, 5000), .01, .7), (thump(320, 150, .05), 0, .5)), .55)
    add('bonk', mix((tone(620, .16, .001, 7, (1, .3, .5)), 0, 1), (tone(930, .10, .001, 7), .0, .5), (thump(300, 160, .08), 0, .9)), .7); add('stars', room(mix(*[(bell(f, .30), i * .085, .6) for i, f in enumerate([1568, 1976, 1760, 2093, 1568, 1976])]), .3), .26, 0)
    add('whistle', whistle([(0, .30, 88), (.28, .22, 91), (.48, .62, 93), (1.08, .22, 91), (1.28, .22, 88), (1.48, .85, 86)]), .4, 0)
    # мангасууд
    v = lambda s, f0, f1, rough=30, form=(500, 1100, 2400), breath=.35: _voice(s, f0, f1, rough, form, breath)
    add('leaf', np.concatenate([filt(noise(.36), 2200, 8000) * (.35 + .65 * np.abs(np.interp(T(.36), np.linspace(0, .36, 14), R.uniform(0, 1, 14)))) * np.sin(np.linspace(0, np.pi, int(.36 * SR))) ** .7]), .32)
    add('foe_die', room(mix((v(.55, 330, 110, 24, (600, 1300, 2600)), 0, 1), (moving(noise(.6), 2500, 300, 2.0) * env(int(.6 * SR), .15, .6, 4), .1, .8)), .4, .3), .6); add('alert', mix((tone(660, .09, .004, 3), 0, .8), (tone(990, .2, .004, 5), .09, 1)), .3, 0)
    add('grind', filt(noise(.42), 180, 1300) * (.35 + .65 * (np.interp(T(.42), np.linspace(0, .42, 30), R.uniform(0, 1, 30))) ** 2) * np.sin(np.linspace(0, np.pi, int(.42 * SR))) ** .5, .5); q = np.zeros(int(.85 * SR)); 
    for i in range(9): x = mix((thump(105 + R.uniform(-15, 15), 60, .12), 0, 1), (filt(noise(.08), 200, 1500) * env(int(.08 * SR), .002, .08), 0, .6)); a = int((i * .092) * SR); q[a:a + len(x)] += (x * (1 - i * .05))[:len(q) - a]
    add('rolling', q, .62); t = T(.62); add('charge', np.sin(sweep(260, 1500, .62, 1.4)) * (.6 + .4 * np.sin(PI2 * 22 * t)) * np.linspace(0, 1, len(t)) ** 1.3 + .3 * np.sin(sweep(390, 2250, .62, 1.4)) * np.linspace(0, 1, len(t)) ** 2, .28); add('orb', room(np.sin(sweep(1500, 420, .28, .6)) * env(int(.28 * SR), .004, .28, 4) + .4 * sw(.28, 3000, 900), .3), .42)
    t = T(.5); add('flutter', filt(noise(.5), 250, 2200) * np.maximum(0, np.sin(PI2 * 17 * t)) ** 2 * np.sin(np.linspace(0, np.pi, len(t))) ** .6, .6); add('dig', filt(noise(.42), 90, 750) * (.3 + .7 * np.interp(T(.42), np.linspace(0, .42, 18), R.uniform(0, 1, 18))) * np.sin(np.linspace(0, np.pi, int(.42 * SR))) ** .5, .7)
    rub = lambda n, s, lo, hi: mix(*[(filt(noise(.05), lo, hi) * env(int(.05 * SR), .001, .05, 5) + 0, a, g) for a, g in zip(np.sort(R.uniform(.02, s, n)), R.uniform(.2, .8, n))])
    add('burst', mix((thump(120, 45, .4), 0, 1), (filt(noise(.3), 150, 2200) * env(int(.3 * SR), .002, .3, 5), 0, .9), (rub(12, .5, 500, 3000), .05, .6)), .85); add('hiss', filt(noise(.5), 3500, 9500) * np.sin(np.linspace(0, np.pi, int(.5 * SR))) ** .8 * (.7 + .3 * np.sin(PI2 * 31 * T(.5))), .3)
    add('roar', room(mix((v(1.35, 118, 82, 27, (430, 900, 2300), .55), 0, 1), (v(1.25, 176, 104, 33, (620, 1250, 2700), .4), .05, .6), (thump(70, 42, .9), 0, .5)), .8, .35, 3500), 1.0); add('growl', v(.62, 88, 74, 21, (330, 760, 1900), .4), .72)
    add('slam', room(mix((thump(95, 32, .6), 0, 1.3), (filt(noise(.35), 60, 900) * env(int(.35 * SR), .002, .35, 5), 0, 1), (rub(16, .7, 300, 2600), .06, .5)), .6, .25, 2500), 1.0); add('tread', mix((thump(78, 38, .28), 0, 1), (filt(noise(.18), 80, 600) * env(int(.18 * SR), .004, .18), 0, .5)), .7)
    t = T(.7); cr = np.zeros(len(t)); ph = np.cumsum(38 + 45 * np.interp(t, np.linspace(0, .7, 9), R.uniform(0, 1, 9))) / SR; cr[np.where(np.diff(np.floor(ph)) > 0)[0]] = 1; w = T(.03); ir = np.exp(-w * 160) * (np.sin(PI2 * 340 * w) + .6 * np.sin(PI2 * 790 * w) + .4 * np.sin(PI2 * 1500 * w)); add('creak', fftconvolve(cr, ir)[:len(t)] * np.sin(np.linspace(0, np.pi, len(t))) ** .5, .55)
    add('knot', room(mix((ring(780, .7), 0, .6), (ring(1410, .5), .01, .5), (rub(14, .35, 2500, 9000), 0, .7), (thump(140, 50, .3), 0, 1)), .5, .3, 8000), .85)
    add('heal', reverb(mix(*[(tone(440 * 2 ** ((m - 69) / 12), 2.2, .25, 3, (1, .25, .1)), i * .16, .5) for i, m in enumerate([57, 64, 69, 72, 76, 81])], *[(bell(440 * 2 ** ((m - 69) / 12), .8), .7 + i * .13, .22) for i, m in enumerate([76, 79, 81, 84, 88, 91])]), 1.6, .5), .8, 0)
    # орчин, оньсого, хүмүүс
    add('chop', mix((thump(260, 130, .09), 0, 1), (filt(noise(.06), 700, 4000) * env(int(.06 * SR), .001, .06, 5), 0, .9), (rub(5, .16, 900, 4000), .03, .4)), .72); add('crack', mix((filt(noise(.05), 600, 6000) * env(int(.05 * SR), .001, .05), 0, 1), (rub(22, .5, 500, 4500), .02, 1), (thump(150, 60, .2), .04, .8)), .8)
    add('door', room(mix((filt(noise(1.9), 60, 420) * (.6 + .4 * np.interp(T(1.9), np.linspace(0, 1.9, 60), R.uniform(0, 1, 60))) * np.minimum(1, np.linspace(0, 8, int(1.9 * SR))) * np.minimum(1, np.linspace(8, 0, int(1.9 * SR))), 0, 1), (thump(60, 36, .6), 1.75, 1)), .7, .3, 2000), .9)
    add('mirror', room(mix((bell(1318, 1.0), 0, .8), (bell(1976, .8), .06, .5), (bell(2637, .6), .12, .3)), .6, .35, 9000), .42); add('page', mix((moving(noise(.34), 1400, 5200, 1.8) * np.sin(np.linspace(0, np.pi, int(.34 * SR))) ** 1.2, 0, .6), (reverb(mix(*[(ks(440 * 2 ** ((m - 69) / 12), 1.4, .4), .22 + i * .11, .5) for i, m in enumerate([57, 64, 69, 72, 76])]), 1.0, .3), 0, 1)), .55, 0)
    add('wrong', mix((tone(233, .16, .005, 4), 0, 1), (tone(196, .26, .005, 4), .15, 1)), .35, 0); add('chest', room(mix((S['creak'][0][:int(.5 * SR)], 0, .6), (thump(180, 90, .12), .42, 1), (bell(1568, .6), .55, .3), (bell(2093, .7), .66, .3)), .4), .6)
    hf = mix((thump(190, 85, .08), 0, 1), (filt(noise(.05), 500, 2500) * env(int(.05 * SR), .001, .05), 0, .4)); add('hoof', hf, .5); add('hoofs', mix((hf, 0, .8), (hf, .075, .7), (hf, .15, 1)), .6)
    t = T(1.15); f = np.interp(t, [0, .12, .35, .8, 1.15], [620, 1250, 1050, 700, 380]) * (1 + .075 * np.sin(PI2 * 11.5 * t)); p = np.cumsum(f) / SR * PI2; n = (np.sin(p) + .6 * np.sin(2 * p) + .45 * np.sin(3 * p) + .2 * np.sin(4 * p)) * (.65 + .35 * np.sin(PI2 * 11.5 * t + 1)) + .35 * filt(noise(1.15), 900, 4500); add('neigh', room(n * np.interp(t, [0, .05, .7, 1.15], [0, 1, .8, 0]), .5, .2), .5)
    # шилжилт, товч
    add('fog', room(moving(noise(.75), 200, 1300, 2.2) * np.linspace(0, 1, int(.75 * SR)) ** 1.4 * np.minimum(1, np.linspace(14, 0, int(.75 * SR))), .5, .4, 2500), .6); add('shatter', room(mix(*[(bell(R.uniform(1800, 5200), R.uniform(.12, .4)), a, R.uniform(.15, .5)) for a in np.sort(R.uniform(0, .35, 22))], (filt(noise(.2), 3000) * env(int(.2 * SR), .002, .2, 5), 0, .8), (thump(110, 50, .2), 0, .7)), .4, .25, 9000), .5)
    add('tick', mix((tone(880, .05, .002, 6, (1, .2)), 0, 1), (filt(noise(.012), 2000, 6000), 0, .2)), .28); add('panel', mix((S['cloth'][0], 0, .7), (tone(523, .10, .003, 5), .03, .35), (tone(784, .12, .003, 5), .09, .3)), .4)
    pl = lambda L, s=1.0, st=.1, g=.5: reverb(mix(*[(ks(hz(m), s, .5), i * st, g) for i, m in enumerate(L)], *[(bell(hz(m), s * .7), i * st, g * .35) for i, m in enumerate(L)]), .9, .22)
    add('pickup', pl([76, 81], .5, .07), .5, 0); add('news', pl([69, 76], .7, .13), .4, 0); add('done', pl([69, 72, 76, 81], .9, .09), .55, 0)
    dr2 = mix((thump(120, 60, .3), 0, 1), (filt(noise(.1), 300, 2500) * env(int(.1 * SR), .001, .1), 0, .4)); B = lambda L: khuur(L, 1.0)
    add('win', reverb(mix((B([(0, .22, 69), (.22, .22, 72), (.44, .22, 76), (.66, 1.3, 81)]), 0, .8), (B([(0, .66, 57), (.66, 1.3, 64)]), 0, .5), (dr2, 0, .8), (dr2, .44, .7), (dr2, .66, 1), (pl([69, 72, 76, 81, 84], 1.0, .07), .66, .5)), 1.1, .3), .75, 0)
    add('lose', reverb(mix((B([(0, .6, 69), (.6, .5, 67), (1.1, .5, 64), (1.6, 1.3, 57)]), 0, .8), (dr2, 0, .6), (dr2, 1.6, .6)), 1.2, .35), .6, 0)
    # сахиулын нутаг: цэцгийн нот (өндрийг тоглоомд өөрчилнө), мэлхий, хэрээ, тор, шагай, чулуу
    t = T(1.1); p = PI2 * 784 * t + .5 * np.sin(PI2 * 5.2 * t) * np.clip(t * 3, 0, 1); add('note', reverb((np.sin(p) + .22 * np.sin(2 * p) * np.exp(-t * 4) + .10 * np.sin(3 * p) * np.exp(-t * 7)) * np.interp(t, [0, .03, .25, 1.1], [0, 1, .62, 0]) + .35 * bell(1568, 1.1), 1.0, .35, 7000), .6, 0)
    t = T(.34); cr = lambda f0, f1, rate: _voice(.34, f0, f1, rate, (420, 980, 2100), .15) * np.maximum(0, np.sin(PI2 * rate * t)) ** .6; add('croak', mix((cr(150, 118, 46), 0, 1), (cr(172, 122, 52), .40, .9)), .72)
    add('caw', room(mix((_voice(.30, 620, 430, 74, (1100, 1900, 3300), .55), 0, 1), (_voice(.34, 590, 380, 70, (1000, 1800, 3100), .55), .36, .9)), .4, .25, 6000), .5)
    add('web', mix((filt(noise(.32), 1200, 6500) * env(int(.32 * SR), .01, .32, 4), 0, .8), (np.sin(sweep(900, 260, .26, .6)) * env(int(.26 * SR), .004, .26, 4), 0, .6), (thump(210, 90, .12), .05, .6)), .5)
    bn = lambda f: mix((tone(f, .11, .001, 7, (1, .5, .35)), 0, 1), (thump(f * .6, f * .3, .07), 0, .7), (filt(noise(.02), 2000, 7000) * env(int(.02 * SR), .001, .02), 0, .5)); add('shagai', mix((bn(520), 0, 1), (bn(640), .09, .7), (bn(480), .17, .45)), .6)
    add('stone_put', room(mix((thump(120, 48, .30), 0, 1), (S['grind'][0][:int(.22 * SR)] * .5, 0, .6), (filt(noise(.08), 300, 2600) * env(int(.08 * SR), .001, .08, 5), .0, .7)), .35, .2, 2600), .8)
    add('bloom', reverb(mix(*[(bell(hz(m), 1.2), i * .11, .35) for i, m in enumerate([69, 72, 76, 79, 81, 84, 88])], (moving(noise(1.1), 500, 3800, 2.) * np.sin(np.linspace(0, np.pi, int(1.1 * SR))) ** 1.6, 0, .35)), 1.4, .4, 8000), .6, 0)
    fl = noise(.9); add('flame', mix((moving(fl, 260, 1500, 2.2) * np.interp(T(.9), [0, .10, .3, .9], [0, 1, .5, 0]), 0, 1), (thump(140, 70, .2), .02, .6), (bell(hz(76), .9), .05, .22), (bell(hz(81), .9), .13, .22)), .7, 0)

def _voice(s, f0, f1, rough, form, breath):   # хоолой: хэрчсэн импульс, хэлбэржүүлэгч
    t = T(s); f = f0 * (f1 / f0) ** (t / s) * (1 + .05 * np.interp(t, np.linspace(0, s, int(s * 30) + 2), R.uniform(-1, 1, int(s * 30) + 2))); p = np.cumsum(f) / SR; x = 2 * (p % 1) - 1 + .7 * np.sign(np.sin(p * np.pi)); x += breath * noise(s)[:len(x)] * 1.6; x *= .6 + .4 * np.sin(PI2 * rough * t + 2 * np.sin(PI2 * 3 * t)); y = sum(filt(x, q / 1.35, q * 1.35, 1) * g for q, g in zip(form, (1, .8, .4))) + .25 * filt(x, None, 200)
    return np.tanh(y * 2.2) * np.minimum(1, t / (.10 * s)) * np.minimum(1, (s - t) / (.35 * s))
def reverb(x, s, wet, hi=4500): return room(x, s, wet, hi)
def hz(m): return 440 * 2 ** ((m - 69) / 12)
def glide(L, slide=.05):   # нот бүр рүү бага зэрэг гулсаж орно -> (давтамж, хүч)
    n = int((max(a + d for a, d, m in L) + .25) * SR); f = np.zeros(n); g = np.zeros(n); last = L[0][2]; t = np.arange(n) / SR
    for i, (a, d, m) in enumerate(L):
        i0 = int(a * SR); i1 = int(L[i + 1][0] * SR) if i + 1 < len(L) else n; q = np.clip((t[i0:i1] - a) / slide, 0, 1); q = q * q * (3 - 2 * q); f[i0:i1] = last + (m - last) * q; e = np.interp(t, [a - .001, a + min(.07, d * .3), a + d * .8, a + d + .10], [0, 1, .82, 0]); g = np.maximum(g, e); last = m
    f[:int(L[0][0] * SR)] = L[0][2]; return hz(f), g, t
def khuur(L, bow=1.0, vib=.16, soft=0.0):   # морин хуур: нумын хөрөө долгион, их биеийн хөндий, доргио
    f, g, t = glide(L); dv = np.zeros(len(t))
    for a, d, m in L: dv = np.maximum(dv, np.interp(t, [a + .15, a + .45, a + d, a + d + .1], [0, 1, 1, 0]) if d > .4 else 0)
    f = f * 2 ** (vib * dv * np.sin(PI2 * 5.3 * t + .4 * np.sin(PI2 * .7 * t)) / 12) * (1 + .0012 * np.interp(t, np.linspace(0, t[-1], int(t[-1] * 14) + 2), R.uniform(-1, 1, int(t[-1] * 14) + 2))); p = np.cumsum(f) / SR * PI2; x = np.zeros(len(t))
    for h in range(1, 19): x += np.sin(h * p + h * h * .13) / h ** (1.05 + soft * .5) * (f * h < 9000)
    x += .10 * bow * filt(R.uniform(-1, 1, len(t)), 1200, 5000) * (.6 + .4 * np.sin(p)); y = .45 * x + 1.1 * filt(x, 240, 520, 1) + .8 * filt(x, 800, 1500, 1) + .35 * filt(x, 2200, 3600, 1)
    return y * g * (.92 + .08 * np.sin(PI2 * 4.7 * t)) * .35
def whistle(L): f, g, t = glide(L, .07); f = f * 2 ** (.22 * np.sin(PI2 * 5.6 * t) * np.clip((t % 10) * 2, 0, 1) / 12); p = np.cumsum(f) / SR * PI2; return room((np.sin(p) + .06 * np.sin(2 * p) + .05 * filt(R.uniform(-1, 1, len(t)), 1500, 5000)) * g, .9, .3, 6000)
def limbe(L):   # лимбэ
    f, g, t = glide(L, .04); f = f * 2 ** (.12 * np.sin(PI2 * 5.0 * t) / 12); p = np.cumsum(f) / SR * PI2; return (np.sin(p) + .35 * np.sin(2 * p) + .12 * np.sin(3 * p) + .10 * filt(R.uniform(-1, 1, len(t)), 900, 4000)) * g * .5
def khoomii(m, s, tune):   # хөөмий: дүнгэнэсэн суурь, дээр нь исгэрэх давхар ая (суурийн n дахь хөг)
    t = T(s); f = hz(m); p = PI2 * f * t; at = np.interp(t, *zip(*tune)); x = sum(np.sin(h * p) * (np.exp(-((h - at) / .55) ** 2) * 2.2 + .55 / h) for h in range(1, 15)); return x * np.minimum(1, t / .5) * np.minimum(1, (s - t) / .6) * .22
def wrap(L, s, wet=.3, rv=1.8):   # давтагдах хөгжим: төгсгөлийн сүүл эхэнд нь орно, залгаас сонсогдохгүй
    n = int(s * SR); x = mix(*L); r = room(x, rv, wet, 4200); o = np.zeros(n)
    for i in range(0, len(r), n): q = r[i:i + n]; o[:len(q)] += q
    return o
def drum(k): return {"D": mix((thump(105, 52, .45), 0, 1), (filt(noise(.05), 200, 1600) * env(int(.05 * SR), .001, .05), 0, .35)), "d": mix((thump(150, 85, .2), 0, .7), (filt(noise(.04), 400, 2500) * env(int(.04 * SR), .001, .04), 0, .3)), "t": mix((thump(260, 190, .09), 0, .5), (filt(noise(.05), 1500, 6000) * env(int(.05 * SR), .001, .05), 0, .4)), "s": filt(noise(.07), 5000, 11000) * env(int(.07 * SR), .002, .07) * .5, "B": mix((thump(72, 34, .9), 0, 1.4), (filt(noise(.12), 80, 700) * env(int(.12 * SR), .002, .12), 0, .6))}[k]

def calm():   # 72 секунд: уртын дуу маягийн хуур, лимбэ хариулна, дундаа амсхийнэ. Ээжийн исгэрээний ая (76 79 81 79 76 74) лимбэнд
    L = []; b = 1.0; A = [(0, 2.6, 69), (2.7, .3, 72), (3.0, 3.6, 74), (6.7, .3, 72), (7.0, 1.0, 69), (8.0, 3.4, 67), (12, 1.4, 64), (13.5, .5, 67), (14, 4.2, 69)]
    C = [(24, 1.6, 76), (25.7, .3, 74), (26, 2.6, 72), (28.7, .3, 74), (29, 1.0, 69), (30, 3.6, 72), (34, 1.2, 67), (35.2, .3, 69), (35.5, 1.5, 67), (37, 4.4, 64)]; E_ = [(52, 2.0, 69), (54, 1.0, 72), (55, 3.2, 74), (58.4, .3, 76), (58.7, 1.8, 74), (60.6, .3, 72), (61, 1.5, 69), (62.6, .3, 67), (63, 4.6, 57)]
    for M in (A, C, E_): L.append((khuur([(a - M[0][0], d, m - 12) for a, d, m in M], .8), M[0][0], .62))
    L += [(limbe([(0, .9, 76), (.9, .6, 79), (1.5, 2.0, 81), (3.6, .6, 79), (4.2, .6, 76), (4.8, 2.6, 74)]), 18.6, .16), (limbe([(0, .9, 76), (.9, .6, 79), (1.5, 1.6, 81), (3.2, .3, 84), (3.5, 1.2, 81), (4.8, .6, 79), (5.4, .6, 76), (6.0, 3.0, 74)]), 42.5, .16)]
    for a, m, d in [(0, 45, 12), (12, 43, 6), (18, 45, 12), (30, 41, 6), (36, 40, 8), (44, 45, 11), (55, 38, 7), (62, 45, 10)]: L += [(khuur([(0, d, m)], .5, .05, 1.2), a, .20), (khuur([(0, d, m + 7)], .4, .05, 1.4), a + .15, .12)]
    r = np.random.RandomState(3)
    for a in np.arange(0, 72, 2.0): ch = [57, 64, 69] if (a % 24) < 12 else [55, 62, 67] if (a % 24) < 18 else [57, 60, 64]; L += [(ks(hz(ch[int(a / 2) % 3]), 2.4, .25, int(a)), a + r.uniform(0, .02), .26), (ks(hz(ch[(int(a / 2) + 1) % 3] + (12 if r.rand() < .3 else 0)), 2.0, .2, int(a)), a + 1.0, .15)] if r.rand() < .8 else []
    return wrap(L, 72, .42, 2.6)
def fight():   # 138 bpm, давхих хэмнэл
    q = 60 / 138; bar = 4 * q; N = 24; L = []; t = lambda b, x: b * bar + x * q; root = [57, 57, 60, 55, 57, 57, 62, 64] * 3
    for b in range(N):
        r = root[b] - 12
        for x in range(4): L += [(drum('D' if x in (0, 2) else 'd'), t(b, x), .75), (drum('t'), t(b, x + .5), .34), (drum('t'), t(b, x + .75), .42)]
        if b % 4 == 3: L += [(drum('d'), t(b, 3.25), .6), (drum('d'), t(b, 3.5), .7), (drum('D'), t(b, 3.75), .7)]
        for x, m in zip(np.arange(0, 4, .5), [0, 12, 7, 12, 0, 12, 7, 10]): L.append((ks(hz(r + m), .42, .7, b), t(b, x), .30)); L.append((ks(hz(r + m), .22, .6, b), t(b, x + .25), .14)) if x % 1 else None
        L.append((khuur([(0, bar * .9, r)], 1.2, .03), t(b, 0), .22))
    R1 = [(0, 1, 69), (1, .5, 72), (1.5, .5, 74), (2, 1.5, 76), (3.5, .5, 74), (4, 1, 72), (5, .5, 74), (5.5, .5, 72), (6, 2, 69), (8, 1, 72), (9, .5, 74), (9.5, .5, 76), (10, 1.5, 79), (11.5, .5, 76), (12, .5, 74), (12.5, .5, 72), (13, .5, 69), (13.5, .5, 67), (14, 2, 69)]
    R2 = [(0, 2, 81), (2, 1, 79), (3, 1, 76), (4, 2, 79), (6, 1, 76), (7, 1, 74), (8, .5, 76), (8.5, .5, 74), (9, .5, 72), (9.5, .5, 74), (10, 1, 76), (11, 1, 72), (12, 1.5, 74), (13.5, .5, 72), (14, 2, 69)]
    for b0, M in [(4, R1), (8, R2), (16, R1), (20, R2)]: L.append((khuur([(a * q, d * q * .94, m) for a, d, m in M], 1.3, .14), t(b0, 0), .42)); L.append((khuur([(a * q, d * q * .94, m - 12) for a, d, m in M], 1.3, .10), t(b0, 0), .22)) if b0 >= 16 else None
    L += [(khoomii(45, bar * 4, [(0, 8), (bar, 9), (bar * 2, 10), (bar * 3, 8), (bar * 4, 6)]), t(12, 0), .5)]
    return wrap(L, N * bar, .16, .8)
def boss():   # 104 bpm, хүнд бөмбөр, хөөмий, чичрүүлсэн хуур
    q = 60 / 104; bar = 4 * q; N = 20; L = []; t = lambda b, x: b * bar + x * q; root = [45, 45, 46, 45, 45, 45, 41, 40, 45, 45] * 2
    for b in range(N):
        r = root[b]; L += [(drum('B'), t(b, 0), .7), (drum('B'), t(b, 1.5), .55), (drum('B'), t(b, 2.5), .75), (drum('d'), t(b, 1), .45), (drum('d'), t(b, 3), .55), (drum('d'), t(b, 3.5), .40)] + [(drum('t'), t(b, x), .22) for x in np.arange(0, 4, .5)]
        if b % 5 == 4: L += [(drum('D'), t(b, x), .4 + .1 * i) for i, x in enumerate((2, 2.5, 3, 3.25, 3.5, 3.75))]
        trem = khuur([(0, bar * .97, r)], 1.6, .02) + .8 * khuur([(0, bar * .97, r + 7)], 1.5, .02); tt = np.arange(len(trem)) / SR; L.append((trem * (.45 + .55 * np.maximum(0, np.sin(PI2 * tt * 2 / q))) , t(b, 0), .30))
        for x, m in ((0, 0), (.75, 0), (1.5, 1), (2.5, 0), (3.25, -2)): L.append((ks(hz(r + m), .6, .8, b), t(b, x), .34))
    M1 = [(0, 3, 69), (3, 1, 70), (4, 2, 69), (6, 2, 64), (8, 3, 72), (11, 1, 70), (12, 4, 69)]; M2 = [(0, 2, 76), (2, 1, 77), (3, 1, 76), (4, 3, 72), (7, 1, 74), (8, 2, 76), (10, 1, 72), (11, 1, 70), (12, 4, 69)]
    for b0, M in [(2, M1), (6, M2), (12, M1), (16, M2)]: L.append((khuur([(a * q, d * q * .95, m - 12) for a, d, m in M], 1.4, .20), t(b0, 0), .46)); L.append((khuur([(a * q, d * q * .95, m) for a, d, m in M], 1.2, .24), t(b0, 0), .20)) if b0 in (6, 16) else None
    L += [(khoomii(45, bar * 2, [(0, 6), (bar * .7, 8), (bar * 1.4, 7), (bar * 2, 6)]), t(0, 0), .7), (khoomii(45, bar * 2, [(0, 9), (bar, 8), (bar * 2, 6)]), t(10, 0), .7)]
    return wrap(L, N * bar, .24, 1.4)
def oi():   # ой: салхи, навч, хэдэн шувуу
    s = 26.0; n = int(s * SR); f = 2 * SR; w = noise(s + 2); r = np.random.RandomState(5); v = r.uniform(.35, 1, 9); u = r.uniform(.02, .16, 17); t = (np.arange(n + f) / SR) % s
    x = filt(w, 200, 620)[:n + f] * np.interp(t, np.linspace(0, s, 10), np.append(v, v[0])) + filt(w, 1800, 6500)[:n + f] * np.interp(t, np.linspace(0, s, 18), np.append(u, u[0])); k = np.linspace(0, 1, f) ** .5
    x[:f] = x[:f] * k + x[n:n + f] * k[::-1]; L = [(x[:n] * .16, 0, 1)]
    def chirp(f0, f1, d): t = T(d); return np.sin(sweep(f0, f1, d)) * np.sin(np.linspace(0, np.pi, len(t))) ** 1.3
    for a, kind in [(1.6, 0), (4.9, 1), (8.2, 2), (11.0, 0), (13.8, 1), (17.1, 3), (19.6, 2), (22.8, 0)]:
        g = r.uniform(.05, .10)
        if kind == 0: L += [(chirp(3100, 3900, .09), a + i * .16, g) for i in range(3)] + [(chirp(4100, 2800, .22), a + .50, g)]
        elif kind == 1: L += [(chirp(2300 + 180 * (i % 2), 2350, .12), a + i * .19, g * .9) for i in range(5)]
        elif kind == 2: L += [(tone(620, .28, .05, 2, (1, .08)), a, g * 1.5), (tone(520, .5, .05, 2, (1, .08)), a + .36, g * 1.5)]   # хөхөө маягийн
        else: L += [(chirp(4600, 5200, .035), a + i * .055, g * .7) for i in range(12)]
    return wrap(L, s, .5, 2.2)
def gorhi():   # горхи
    s = 9.0; r = np.random.RandomState(9); L = [(filt(noise(s), 350, 2600) * .22, 0, 1)]
    for a in np.sort(r.uniform(0, s, 260)): f = r.uniform(420, 1700); d = r.uniform(.025, .09); L.append((np.sin(sweep(f, f * r.uniform(1.2, 1.9), d)) * env(int(d * SR), .004, d, 4), a, r.uniform(.05, .24)))
    return wrap(L, s, .2, .4)
def gal():   # гал
    s = 7.0; r = np.random.RandomState(11); L = [(filt(noise(s), 60, 420) * .35, 0, 1)]
    for a in np.sort(r.uniform(0, s, 70)): d = r.uniform(.004, .03); L.append((filt(r.uniform(-1, 1, int(d * SR) + 60), 900, 7000) * env(int(d * SR) + 60, .0005, d, 4), a, r.uniform(.1, .9) ** 2))
    return wrap(L, s, .1, .3)

LOOP = {'calm': (calm, 24000, 48, .80), 'fight': (fight, 24000, 56, .80), 'boss': (boss, 24000, 56, .90), 'oi': (oi, 24000, 40, .80), 'gorhi': (gorhi, 24000, 32, .5), 'gal': (gal, 24000, 32, .5)}
def level(x, rms, peak=.92):   # дундаж чангыг тэгшилж, оргилыг зөөлөн дарна
    x = x / np.sqrt((x ** 2).mean()) * rms; return np.tanh(x / peak) * peak
def wav(p, x, sr=SR): f = wave.open(p, 'wb'); f.setparams((1, 2, sr, 0, 'NONE', '')); f.writeframes((np.clip(x, -1, 1) * 32767).astype('<i2').tobytes()); f.close()
def mp3(p, x, sr, kb): wav('/tmp/duu_t.wav', x); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', '/tmp/duu_t.wav', '-ar', str(sr), '-ac', '1', '-c:a', 'libmp3lame', '-b:a', f'{kb}k', '-map_metadata', '-1', p], check=True)
if __name__ == '__main__':
    only = sys.argv[1].split(',') if len(sys.argv) > 1 else None; os.makedirs('/tmp/duu', exist_ok=True); os.makedirs(OUT, exist_ok=True); PAD = .4
    M = json.load(open(f'{OUT}/duu.json')) if os.path.exists(f'{OUT}/duu.json') else {'sfx': {}, 'loops': {}}
    if not only or 'sfx' in only:
        sfx(); at = .1; L = []; M['sfx'] = {}
        for n in sorted(S): x, g, v = S[n]; L.append((x * .92, at, 1)); wav(f'/tmp/duu/{n}.wav', x * .92 * g); M['sfx'][n] = [round(at + .0, 3), round(len(x) / SR, 3), round(g, 2)]; at += len(x) / SR + .12
        mp3(f'{OUT}/duu.mp3', mix(*L, (np.zeros(10), at, 0)), 32000, 72); print('sfx', len(S), 'seconds', round(at, 1))
        G = ',\n\t'.join(f'"{n}": [{a}, {l}, {"true" if S[n][2] else "false"}]' for n, (a, l, g) in M['sfx'].items())
        open(f'{here}/../duu_map.gd', 'w').write(f'# tools/build_duu.py үүсгэсэн: нэр -> [duu.mp3 дахь эхлэл, урт (сек), өндөр нь бага зэрэг өөрчлөгдөж дуугарах эсэх]\nextends RefCounted\nconst SFX := {{\n\t{G}}}\nconst MUSIC := ["calm", "fight", "boss"]\n')
    for n, (f, sr, kb, g) in LOOP.items():
        if only and n not in only: continue
        x = level(f(), {'calm': .11, 'fight': .16, 'boss': .17, 'oi': .045, 'gorhi': .07, 'gal': .06}[n]); s = len(x) / SR; k = int(PAD * SR); wav(f'/tmp/duu/{n}.wav', x); mp3(f'{OUT}/{n}.mp3', np.concatenate([x[-k:], x, x[:k]]), sr, kb); M['loops'][n] = [f'{n}.mp3', PAD, round(PAD + s, 5), g]; print(n, round(s, 2))
    M['loops'] = {n: M['loops'][n] for n in LOOP if n in M['loops']}; json.dump(M, open(f'{OUT}/duu.json', 'w'), separators=(',', ':'))
