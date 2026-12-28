# Нэрийн дэлгэцийн зөөлөн манан (хажуугаараа тасралтгүй давтагдана): python3 tools/build_manan.py гаралтын_хавтас
import sys, numpy as np
from PIL import Image
W, H = 1200, 260
def fbm(seed, sx, sy, p):   # давтагддаг үүлэн шуугиан, хэвтээ тийш сунасан
    r = np.random.default_rng(seed); f = np.fft.fft2(r.normal(size=(H * 2, W)))
    k = np.hypot(np.fft.fftfreq(H * 2)[:, None] * sy, np.fft.fftfreq(W)[None] * sx); k[0, 0] = 1; k = np.maximum(k, 1.0) ** -p; k[0, 0] = 0
    v = np.fft.ifft2(f * k).real[:H]; return (v - v.min()) / (v.max() - v.min())
for name, seed, col, a, lo, hi in [('manan_oir', 4, (244, 200, 218), .92, .36, .74), ('manan_hol', 11, (206, 140, 226), .70, .42, .80)]:
    v = np.clip((fbm(seed, 620, 230, 2.1) - lo) / (hi - lo), 0, 1); v = v * v * (3 - 2 * v); y = np.linspace(0, 1, H)[:, None]
    env = np.clip(y / .45, 0, 1) ** 1.5 * np.clip((1 - y) / .30, 0, 1); env = env * env * (3 - 2 * env)
    al = v * env * a; rgb = np.broadcast_to(np.float32(col), (H, W, 3))
    Image.fromarray(np.dstack([rgb, al * 255]).round().astype(np.uint8), 'RGBA').save(f'{sys.argv[1]}/{name}.webp', quality=80, method=6)
