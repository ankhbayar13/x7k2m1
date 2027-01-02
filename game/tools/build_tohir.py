# «Тохиргоо» бүтэн дэлгэцийн ар тал (menu.gd, tohir.gd): env/tohir.bin манантай шөнийн тал (овоо, хөшөө чулуу, өвс), env/tohir_m.bin урсах манангийн үүл (давтагддаг)
#   python3 tools/build_tohir.py [зураг.png]     numpy, pillow. Бүгд тооцоогоор зурагдсан, эх зураг ашиглаагүй
import sys, os, io
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
E = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'env'); W, H = 1600, 900; rng = np.random.default_rng(13)
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
mix = lambda a, b, t: a * (1 - t) + b * t
blur = lambda a, r: np.asarray(Image.fromarray((np.clip(a, 0, 1) * 65535).astype('uint16')).convert('I').convert('F').filter(ImageFilter.GaussianBlur(r))) / 65535
def noise(w, h, fx, fy, oct=5, gain=.5, seed=0, tile=False):
    r = np.random.default_rng(seed); out = np.zeros((h, w)); amp = 1; tot = 0
    for o in range(oct):
        nx, ny = max(1, round(fx * 2 ** o)), max(1, round(fy * 2 ** o)); g = r.random((ny + 2, nx + 2))
        if tile: g[:, nx] = g[:, 0]; g[:, nx + 1] = g[:, 1]; g[ny] = g[0]; g[ny + 1] = g[1]
        x = np.arange(w) / w * nx; y = np.arange(h) / h * ny; xi = x.astype(int); yi = y.astype(int); u = x - xi; v = y - yi; u = u * u * u * (u * (u * 6 - 15) + 10); v = (v * v * v * (v * (v * 6 - 15) + 10))[:, None]
        out += amp * ((g[yi][:, xi] * (1 - u) + g[yi][:, xi + 1] * u) * (1 - v) + (g[yi + 1][:, xi] * (1 - u) + g[yi + 1][:, xi + 1] * u) * v); tot += amp; amp *= gain
    return out / tot
def warp(a, dx, dy):
    y, x = np.mgrid[0:a.shape[0], 0:a.shape[1]]; return a[np.clip(y + dy, 0, a.shape[0] - 1).astype(int), np.clip(x + dx, 0, a.shape[1] - 1).astype(int)]
Y, X = np.mgrid[0:H, 0:W]; u = X / W; v = Y / H; C = lambda *c: np.array(c) / 255.
# ---- тэнгэр: дээр нь гүн хөх, доор нь унтарч байгаа галын туяа
HZ = .60                                         # тэнгэрийн хаяа
sky = mix(C(17, 18, 36), C(38, 31, 54), ss(0, .42, v)[..., None]); sky = mix(sky, C(80, 50, 54), ss(.22, .60, v)[..., None]); gl = np.exp(-((u - .80) / .34) ** 2 - ((v - HZ) / .17) ** 2)[..., None]; sky = sky + C(150, 78, 30) * gl * .78
n1 = noise(W, H, 3, 4, 7, .56, 3); n2 = noise(W, H, 2, 3, 6, .5, 4); cl = warp(noise(W, H, 2.6, 5, 8, .55, 5), (n1 - .5) * 420, (n2 - .5) * 170); cl2 = warp(noise(W, H, 3.5, 9, 7, .55, 6), (n2 - .5) * 360, (n1 - .5) * 90)
d = ss(.40, .64, cl); rim = np.clip(cl - np.roll(cl, (9, 7), (0, 1)), 0, .08) / .08; sky = mix(sky, C(13, 13, 25), (d * .80 * ss(.66, .25, v))[..., None]); sky += C(170, 96, 44) * (rim * d * (.22 + .60 * ss(.15, .85, u)) * ss(-.25, .45, v) * ss(.66, .5, v) * .50)[..., None]
d2 = ss(.52, .72, cl2) * ss(.28, .52, v); sky = mix(sky, C(26, 20, 34), (d2 * .55)[..., None]); img = sky
# ---- уулс
def ridge(base, amp, seed, f, sharp=1.0):
    n = noise(W, 1, f, 1, 8, .5, seed)[0]; r = 1 - np.abs(n * 2 - 1); return base - amp * (.55 * n + .45 * r ** sharp)
for base, amp, seed, f, col, k in [(.640, .17, 21, 4, (58, 44, 56), .0), (.655, .12, 23, 6, (37, 30, 43), .25), (.672, .075, 29, 8, (22, 20, 31), .45)]:
    t = ridge(base, amp, seed, f); m = ss(0, 2.2 / H, v - t[None]); dep = np.clip((v - t[None]) / .16, 0, 1); c = mix(C(*col), C(88, 62, 62), (dep * .62)[..., None]) + C(120, 62, 26) * (np.exp(-((u - .80) / .30) ** 2) * dep * .40)[..., None]; c = c * (1 + (noise(W, H, 40, 60, 4, .55, seed + 50)[..., None] - .5) * .22); img = mix(img, c, m[..., None])
# ---- тал: алс нь манан, ойр нь хар
gt = .655 + .012 * (noise(W, 1, 5, 1, 4, .5, 41)[0] - .5); g = ss(0, 4 / H, v - gt[None]); dep = np.clip((v - gt[None]) / (1 - .655), 0, 1); tex = noise(W, H, 50, 120, 5, .6, 42); gc = mix(C(70, 51, 55), C(13, 13, 20), ss(0, .55, dep)[..., None]) + C(110, 58, 24) * (np.exp(-((u - .78) / .24) ** 2) * np.exp(-dep * 7) * .55)[..., None]; gc = gc * (1 + (tex[..., None] - .5) * mix(.1, .9, dep)[..., None]); img = mix(img, gc, g[..., None])
def fogband(y0, h, seed, col, a): global img; f = noise(W, H, 3, 7, 5, .5, seed); m = np.exp(-((v - y0) / h) ** 2) * ss(.30, .72, f) * a; img = mix(img, C(*col) + C(70, 34, 12) * np.exp(-((u - .8) / .3) ** 2)[..., None], m[..., None])
fogband(.665, .05, 51, (92, 72, 80), .85)
# ---- бараан дүрсүүд (4 дахин том зураад жижигрүүлнэ)
def shape(f, soft=0):
    im = Image.new('L', (W * 2, H * 2)); f(ImageDraw.Draw(im), lambda x, y: (x * 2, y * 2)); im = im.resize((W, H), Image.LANCZOS)
    if soft: im = im.filter(ImageFilter.GaussianBlur(soft))
    return np.asarray(im) / 255.
def lay(m, col, light=.0):
    global img; e = np.clip(m - np.roll(m, (1, -2), (0, 1)), 0, 1); img = mix(img, C(*col), m[..., None]); img += C(200, 116, 52) * (e * light)[..., None]
def stone(dr, P, x, y, w, h, lean, seed):       # буган хөшөө: налуу, дээд тал нь ташуу
    r = np.random.default_rng(seed); L = []; Rr = []
    for i in range(9): k = i / 8; ww = w * (1 - .22 * k) / 2; cx = x + lean * k * h; L.append(P(cx - ww + r.normal(0, w * .018), y - h * k)); Rr.append(P(cx + ww + r.normal(0, w * .018), y - h * k * (1 if i < 8 else .93)))
    dr.polygon(L + Rr[::-1], fill=255)
def ovoo(dr, P, x, y, w, h, seed):              # овоо: чулуу, модод, хадаг
    r = np.random.default_rng(seed)
    dr.polygon([P(x + w * .47 * (2 * j / 24 - 1), y - h * .84 * (1 - abs(2 * j / 24 - 1) ** 1.45) + r.normal(0, h * .018)) for j in range(25)], fill=255)
    for i in range(300): k = r.random() ** .8; hw = w / 2 * (1 - k) ** .78; px = x + r.uniform(-1, 1) * hw; py = y - h * k * .92; s = w * r.uniform(.022, .050) * (1 - .45 * k); a = r.uniform(0, 3); pts = [P(px + np.cos(a + j * 1.05) * s * r.uniform(.8, 1.2), py + np.sin(a + j * 1.05) * s * .66 * r.uniform(.8, 1.2)) for j in range(6)]; dr.polygon(pts, fill=255)
    for lean, hh, flags in [(-.30, 1.05, 2), (-.12, 1.35, 3), (.03, 1.62, 4), (.17, 1.28, 3), (.34, .98, 2)]:
        b = (x + lean * w * .22, y - h * .74); t = (x + lean * w * .62, y - h * (.74 + hh * .62)); dr.line([P(*b), P(*t)], fill=255, width=max(3, int(w * .016)))
        for q in range(flags):
            k = .96 - q * .17; fx = mix(b[0], t[0], k); fy = mix(b[1], t[1], k); ln = w * r.uniform(.20, .36); ph = r.uniform(0, 6); up = []; dn = []
            for j in range(15): s = j / 14; yy = fy + np.sin(ph + s * 5.5) * w * .020 * (.3 + s) + s * s * w * .07; xx = fx - ln * s; wd = w * .020 * (1 - .75 * s); up.append(P(xx, yy - wd)); dn.append(P(xx, yy + wd))
            dr.polygon(up + dn[::-1], fill=255)
def tug(dr, P, x, y, h, lean):                  # хөх сүлдний туг: унжсан дэл
    t = (x + lean * h, y - h); dr.line([P(x, y), P(*t)], fill=255, width=7); dr.polygon([P(t[0] - 5, t[1]), P(t[0] + lean * h * .11, t[1] - h * .11), P(t[0] + 5, t[1])], fill=255); dr.ellipse([P(t[0] - 11, t[1] - 3), P(t[0] + 11, t[1] + 7)], fill=255); r = np.random.default_rng(5)
    for i in range(70): a = r.uniform(-1, 1); L = h * r.uniform(.20, .33); pts = [P(t[0] + a * 9 + (a * 11 - 12 * s) * s, t[1] + 4 + L * s) for s in np.linspace(0, 1, 6)]; dr.line(pts, fill=255, width=2)
# алс
lay(shape(lambda d, P: [stone(d, P, x, y, w, h, l, s) for x, y, w, h, l, s in [(1010, 612, 13, 44, .06, 1), (1046, 614, 11, 34, -.10, 2), (1180, 616, 12, 40, .03, 3)]], .8), (52, 38, 45), .10)
fogband(.69, .028, 52, (84, 66, 76), .55)
# дунд: овоо баруун талд, туг
lay(shape(lambda d, P: ovoo(d, P, 1330, 672, 250, 118, 7), .5), (22, 18, 26), .46)
fogband(.745, .030, 53, (62, 50, 62), .62)
# ойр: хөшөө чулуунууд зүүн, баруун захад
lay(shape(lambda d, P: [stone(d, P, x, y, w, h, l, s) for x, y, w, h, l, s in [(132, 772, 62, 232, .10, 11), (232, 764, 44, 150, -.13, 12)]], .6), (14, 13, 20), .22); lay(shape(lambda d, P: tug(d, P, 372, 770, 250, .07), .5), (13, 12, 18), .28)
fogband(.845, .035, 54, (44, 38, 50), .55)
# өвс
def grass(dr, P, y, n, hh, seed, sway):
    r = np.random.default_rng(seed)
    for i in range(n): x = r.uniform(-20, W + 20); h = hh * r.uniform(.35, 1) * (.55 + .9 * noise(W, 1, 7, 1, 3, .5, seed)[0][int(np.clip(x, 0, W - 1))]); b = r.normal(sway, .22) * h; w = r.uniform(1.4, 3.0); p = [(x + b * s * s, y - h * s) for s in np.linspace(0, 1, 6)]; dr.polygon([P(px - w * (1 - k / 5), py) for k, (px, py) in enumerate(p)] + [P(px + w * (1 - k / 5), py) for k, (px, py) in reversed(list(enumerate(p)))], fill=255)
import functools; noise_ = noise; noise = functools.lru_cache(None)(noise)
lay(np.maximum(shape(lambda d, P: (grass(d, P, 842, 900, 62, 61, -.34), d.rectangle([P(0, 838), P(W, H)], fill=255)), .8), 0), (11, 11, 17), .16)
lay(shape(lambda d, P: (grass(d, P, 906, 700, 104, 62, -.40), d.rectangle([P(0, 894), P(W, H)], fill=255)), 1.6), (5, 5, 9), .05)
# ---- бүдгэрүүлэлт: бичиг уншигдана
img *= (1 - .52 * ss(.52, 1.12, np.hypot((u - .55) / .78, (v - .50) / .72)))[..., None]; img = img * (1 - .30 * ss(.62, .10, u))[..., None]
im8 = Image.fromarray((np.clip(img + (rng.random((H, W, 1)) - .5) / 255 * 1.6, 0, 1) * 255).round().astype('uint8')).crop((16, 12, W - 16, H - 8)).resize((W, H), Image.LANCZOS); im8.save(E + '/tohir.bin', 'WEBP', quality=86, method=6)
m = noise_(256, 256, 3, 3, 6, .55, 71, True); m = (m - m.min()) / (m.max() - m.min()); Image.fromarray((m * 255).astype('uint8')).save(E + '/tohir_m.bin', 'WEBP', quality=90, method=6)
if len(sys.argv) > 1: im8.save(sys.argv[1])
print('tohir', os.path.getsize(E + '/tohir.bin'), os.path.getsize(E + '/tohir_m.bin'))
