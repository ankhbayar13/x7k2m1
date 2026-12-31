"""Тэнгэр (HDRI) ба алсын уулын зургийг тооцоолж зурна: гадны зураг ашиглаагүй.
Гаралт env/tenger.hdr (гэрэл, 1024x512), env/tenger.webp (камерт харагдах, 4096x1024, дээд хагас бөмбөрцөг), env/uul.png (уул, 4096x512, тунгалаг)."""
import os, sys, time
import numpy as np
from scipy import ndimage as ND
from PIL import Image
O = os.path.dirname(os.path.abspath(__file__)) + '/../env/'; A = np.array; T0 = time.time()
SUN = A([-.70, .50, -.44]); SUN = SUN / np.linalg.norm(SUN)          # taiz.gd-ийн SUN-тай ижил
def sm(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a + (b - a) * t
def lin(*c): c = A(c) / 255.; return c ** 2.2
R = np.random.RandomState(11).rand(256, 256).astype('f4')
from concurrent.futures import ThreadPoolExecutor
POOL = ThreadPoolExecutor(4)
def mc(im, y, x, order=1, mode='nearest'):   # map_coordinates 4 урсгалаар
    if y.ndim < 2 or y.size < 4e5: return ND.map_coordinates(im, [y, x], order=order, mode=mode, prefilter=False)
    k = np.array_split(np.arange(len(y)), 4); return np.concatenate(list(POOL.map(lambda i: ND.map_coordinates(im, [y[i[0]:i[-1] + 1], x[i[0]:i[-1] + 1]], order=order, mode=mode, prefilter=False), k)))
R3 = ND.zoom(np.pad(R, 8, 'wrap'), 6, order=3).astype('f4')   # гөлгөр тор: шугаман уншилт хангалттай
RK = (R3.shape[1] - 1) / (256 + 16 - 1)
def vn(x, y): return mc(R3, ((y % 256) + 8) * RK, ((x % 256) + 8) * RK)   # гөлгөр шуугиан
def fbm(x, y, n=6, g=.5): return sum((vn(x * 2.03 ** i + 17.7 * i, y * 2.03 ** i - 9.1 * i) - .5) * g ** i for i in range(n)) / sum(g ** i for i in range(n)) + .5

def sky(w, h, el0, el1, bg):
    az = (np.arange(w) + .5) / w * 2 * np.pi - np.pi; el = np.radians(np.linspace(el1, el0, h)); a, e = np.meshgrid(az, el); d = np.stack([np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)], -1); u = np.clip(d[..., 1], 0, 1); mu = np.clip(d @ SUN, -1, 1)
    c = mix(lin(250, 214, 158), lin(166, 196, 218), sm(u, .0, .20)[..., None]); c = mix(c, lin(82, 134, 190), sm(u, .10, .52)[..., None]); c = mix(c, lin(44, 88, 152), sm(u, .45, 1.)[..., None])
    c = c + lin(255, 196, 110) * (.55 * np.exp(-(1 - mu) * 9) + .28 * np.exp(-(1 - mu) * 2.2))[..., None] * mix(1.0, .55, u)[..., None]
    # үүл: хавтгай давхарга дээрх нягт, нар руу хэд алхаж сүүдрийг нь тооцно
    v = np.maximum(d[..., 1], .035) + .055; x = d[..., 0] / v; y = d[..., 2] / v; S = 1.15
    def den(x, y): b = fbm(x * S + 3.1, y * S + 8.2, 2); w_ = fbm(x * S * 2.2 + 40, y * S * 2.2, 2) - .5; return b * .62 + fbm(x * S * 2.6 + w_ * .8, y * S * 2.6 + w_ * .8, 7, .56) * .38
    D = den(x, y); cov = .535; k = sm(D, cov, cov + .115); sx, sy = SUN[0] / SUN[1], SUN[2] / SUN[1]; o = 0.
    for i, st in enumerate((.05, .11, .19, .30)): o = o + np.clip(den(x + sx * st, y + sy * st) - cov + .01, 0, .2) * (1.5, 1.3, 1., .8)[i]
    lit = np.exp(-o * 9.5) ; edge = 1 - sm(D, cov + .02, cov + .16)
    cc = mix(lin(120, 132, 164), lin(255, 240, 212), lit[..., None]) + lin(255, 200, 130) * (edge * np.exp(-(1 - mu) * 5) * .9)[..., None]; far = sm(u, .02, .16)[..., None]; cc = mix(lin(252, 220, 176), cc, .25 + .75 * far)
    c = mix(c, cc * 1.12, (k * (.35 + .65 * far[..., 0]) * .96)[..., None])
    c = mix(c, lin(238, 206, 160), sm(-d[..., 1], -.02, .03)[..., None])
    if not bg: gnd = lin(168, 138, 78) * .55; c = mix(c, gnd, sm(-d[..., 1], .0, .12)[..., None])
    return c.astype('f4')
def hdr(f, im):   # Radiance RGBE, шахалтгүй
    m = im.max(2); e = np.ceil(np.log2(np.maximum(m, 1e-9))); s = 256. / 2 ** e; q = np.dstack([np.clip(im * s[..., None], 0, 255), np.clip(e + 128, 0, 255)]).astype('u1')
    open(f, 'wb').write(b'#?RADIANCE\nFORMAT=32-bit_rle_rgbe\n\n-Y %d +X %d\n' % im.shape[:2] + q.tobytes())

# ---------------- уул: үүлдэрлэсэн өндрийн талбай, цацрагаар урдаас хойш
def erode(N, scale, oct_, seed):   # налуу ихтэй газар нарийн хэсэг нь багасдаг шуугиан (уулын хяр, жалга гарна)
    rs = np.random.RandomState(seed); L = rs.rand(256, 256).astype('f4'); y, x = np.mgrid[0:N, 0:N].astype('f4') / N * scale; a = np.zeros((N, N), 'f4'); b = 1.; dx = np.zeros_like(a); dy = np.zeros_like(a)
    for i in range(oct_):
        ix = np.floor(x).astype(int); iy = np.floor(y).astype(int); fx = x - ix; fy = y - iy; ux = fx ** 3 * (fx * (fx * 6 - 15) + 10); uy = fy ** 3 * (fy * (fy * 6 - 15) + 10); wx = 30 * fx * fx * (fx * (fx - 2) + 1); wy = 30 * fy * fy * (fy * (fy - 2) + 1)
        g = lambda i, j: L[(iy + j) % 256, (ix + i) % 256]; k0, k1, k2 = g(0, 0), g(1, 0) - g(0, 0), g(0, 1) - g(0, 0); k4 = g(0, 0) - g(1, 0) - g(0, 1) + g(1, 1); n = k0 + k1 * ux + k2 * uy + k4 * ux * uy
        dx += wx * (k1 + k4 * uy); dy += wy * (k2 + k4 * ux); a += b * n / (1 + dx * dx + dy * dy); b *= .5; x, y = (1.6 * x - 1.2 * y) + 5.3, (1.2 * x + 1.6 * y) + 2.7
    return a
def field():
    N = 3600; EXT = 26.; H2 = erode(N, 26, 9, 9); H2 = (H2 - H2.min()) / (H2.max() - H2.min())
    yy, xx = np.mgrid[0:N, 0:N].astype('f4') / N * 2 * EXT - EXT; r = np.hypot(xx, yy); an = np.arctan2(xx, -yy)
    wx = (fbm(xx * .16 + 5, yy * .16, 3) - .5) * 5; wy = (fbm(xx * .16, yy * .16 + 9, 3) - .5) * 5; X = (xx + wx) * .30; Y = (yy + wy) * .30; H = np.zeros_like(X); w_ = np.ones_like(X); am = 1.   # хяртай уул: нэг нь дараагийнхаа хярыг жинлэнэ
    for i in range(8): q = 1 - np.abs(2 * vn(X * 2.05 ** i + 31.7 * i, Y * 2.05 ** i + 11.3 * i) - 1); q = q * q * w_; w_ = np.clip(q * 1.9, 0, 1); H += q * am; am *= .50
    H = ND.gaussian_filter(H, .6) / 1.55; ring = sm(r, 5.0, 11.5); arc = .82 + .22 * np.sin(an * 2 + .7) + .13 * np.sin(an * 5 + 2.)   # өндөр, нам хэсэг ээлжилнэ
    Z = (.55 * ring + np.clip(H - .10, 0, 2) ** 1.15 * 3.9 * ring) * arc + H2 * .50 * sm(r, 1.4, 6.0) + .05 * H2 * r / 4; E3 = erode(N, 75, 7, 21); E3 = (E3 - E3.min()) / (E3.max() - E3.min()); Z = 2.9 * (1 - np.exp(-Z / 2.1)); Z = Z + (E3 - .5) * .42 * sm(Z, .35, 1.5)      # км
    st = 2 * EXT / N; gy, gx = np.gradient(ND.gaussian_filter(Z, 1.1), st); n = np.stack([-gx, np.ones_like(gx), -gy], -1); n /= np.linalg.norm(n, axis=2, keepdims=True); l = np.clip(n @ SUN, 0, 1); up = n[..., 1]
    print('  хэлбэр', round(time.time() - T0, 1), flush=True)   # одоо сүүдэр: нар руу алхана
    sh = np.ones_like(Z); sd = A([SUN[0], SUN[2]]) / np.hypot(SUN[0], SUN[2]); tn = SUN[1] / np.hypot(SUN[0], SUN[2]); jy, jx = np.mgrid[0:N, 0:N].astype('f4')
    for k in range(1, 26): t = k * 6.2; q = mc(Z, jy + sd[1] * t, jx + sd[0] * t); sh = np.minimum(sh, 1 - sm(q - Z - t * st * tn, 0, .10))
    nz = H2; rock = mix(lin(78, 68, 78), lin(158, 128, 106), sm(E3, .25, .75)[..., None]); grass = mix(lin(172, 142, 84), lin(132, 124, 74), sm(nz, .3, .7)[..., None]); wood = lin(66, 78, 50); c = mix(grass, rock, sm(Z + (nz - .5) * .7, 1.0, 1.7)[..., None]); c = mix(c, rock, sm(1 - up, .16, .30)[..., None])
    c = mix(c, wood, (sm(nz, .50, .62) * sm(Z, .30, .55) * (1 - sm(Z, 1.0, 1.5)) * .8)[..., None]); c = c * (1 - .34 * sm(vn(xx * 13., yy * 13.), .45, .75) * (Z < 1.4))[..., None]; snow = sm(Z + (nz - .5) * .9 + (E3 - .5) * .8 + up * .6, 2.05, 2.60); c = mix(c, lin(240, 240, 246), snow[..., None])
    col = c * (l * sh * 1.9)[..., None] * A([1.0, .86, .66]) + c * A([.36, .46, .66]) * (.45 + .55 * up)[..., None]
    return Z.astype('f4'), col.astype('f4'), st, EXT
def mountains(Z, col, st, EXT, part, w=4096, h=1024, el0=-1.5, el1=20.5):   # part 0: баруун тал (-180..0), 1: зүүн тал (0..180)
    out = np.zeros((h, w, 4), 'f4'); az = (np.arange(w) + .5) / w * np.pi - np.pi + part * np.pi; top = np.full(w, float(h)); rs = np.geomspace(.35, EXT * .985, 2000); eye = .012; haze = lin(226, 196, 168); hz2 = lin(150, 172, 204)
    cx = np.arange(w); rows = np.arange(h)[:, None]
    for r_ in rs:
        X = (np.sin(az) * r_ + EXT) / st; Y = (-np.cos(az) * r_ + EXT) / st; z = ND.map_coordinates(Z, [Y, X], order=1, mode='nearest'); el = np.degrees(np.arctan2(z - eye, r_)); row = np.clip((el1 - el) / (el1 - el0) * h, 0, h); m = row < top
        if not m.any(): continue
        cc = np.stack([ND.map_coordinates(col[..., i], [Y[m], X[m]], order=1, mode='nearest') for i in range(3)], 1); f = 1 - np.exp(-(r_ / 24.) ** 1.3); lo = np.exp(-z[m] / 1.1)[:, None]; hz = mix(hz2, haze, np.clip(lo + .15, 0, 1)); cc = mix(cc, hz, f * (.62 + .38 * lo))
        a, b = row[m], top[m]; ix = cx[m]; cov = np.clip(np.minimum(rows + 1, b) - np.maximum(rows, a), 0, 1); s = cov.max(1) > 0; i0 = np.argmax(s); i1 = h - np.argmax(s[::-1]); cv = cov[i0:i1, :, None]; out[i0:i1, ix, :3] += cv * cc[None]; out[i0:i1, ix, 3:] += cv; top[m] = a
    al = np.clip(out[..., 3:], 0, 1); rgb = out[..., :3] / np.maximum(out[..., 3:], 1e-4); ii = ND.distance_transform_edt(al[..., 0] < .02, return_distances=False, return_indices=True); rgb = rgb[tuple(ii)]
    return np.dstack([np.clip(rgb, 0, 1) ** (1 / 2.2), al])
if __name__ == '__main__':
    if 'uul' in sys.argv or len(sys.argv) < 2: 
        import tempfile; from concurrent.futures import ThreadPoolExecutor
        D = field(); print('талбай', round(time.time() - T0, 1), flush=True); L = ThreadPoolExecutor(2).map(lambda p: Image.fromarray((mountains(*D, p) * 255 + .5).astype('u1')).save(O + 'uul%d.png' % p), (0, 1)); list(L)
    if 'sky' in sys.argv or len(sys.argv) < 2:
        hdr(O + 'tenger.hdr', sky(1024, 512, -90, 90, False)); s = sky(4096, 1024, 0, 90, True); Image.fromarray((np.clip(s, 0, 1) ** (1 / 2.2) * 255 + .5).astype('u1')).save(O + 'tenger.webp', quality=93)
    print('бэлэн', round(time.time() - T0, 1))
