"""Тоглолтын товчны дүрс (эзний AI-аар хийсэн): ногоон дэвсгэртэй нэг зураг дээрх 12 чөлөөт дүрс -> tovch.webp (4x3 нүд, нүд нь 176 цэг). Repo нийтэд нээлттэй тул зураг нь энд байхгүй; tools/web.sh env/tovch.bin болгоно.
python3 tools/build_tovch.py эх.png /mnt/project-files/jangar/ehlel/web [багана мөр] [дугаарууд]
Дүрсүүд зүүнээс баруун, дээрээс доош: цохих, бултах, үсрэх, суух, чавх, исгэрээ, хүч, борц, хэрэглэх, эргүүлэх, цүнх, цэс (tovch.gd ICON). Өөр дараалалтай бол «дугаарууд»: ICON бүрд эх зургийн хэд дэх нүд, таслалаар (0-ээс)."""
import os, sys
import numpy as np
from PIL import Image
S, O = sys.argv[1], sys.argv[2]; C, R = (int(sys.argv[3]), int(sys.argv[4])) if len(sys.argv) > 4 else (4, 3); order = [int(x) for x in sys.argv[5].split(',')] if len(sys.argv) > 5 else list(range(12)); Z = 176
im = np.asarray(Image.open(S).convert('RGB')).astype(np.float32); H, W = im.shape[:2]; bg = np.median(np.concatenate([im[:6].reshape(-1, 3), im[-6:].reshape(-1, 3), im[:, :6].reshape(-1, 3), im[:, -6:].reshape(-1, 3)]), 0)
g = im[..., 1] - np.maximum(im[..., 0], im[..., 2]); G = bg[1] - max(bg[0], bg[2]); assert G > 60, 'дэвсгэр нь цэвэр ногоон биш'
a = np.clip(1.15 - g / G * 1.25, 0, 1); a[a < .06] = 0; rgb = (im - bg * (1 - a[..., None])) / np.maximum(a[..., None], .05); rgb = np.clip(rgb, 0, 255); rgb[..., 1] = np.minimum(rgb[..., 1], np.maximum(rgb[..., 0], rgb[..., 2]) * 1.02 + 4)   # ирмэгийн ногоон туяаг авна
P = np.dstack([rgb, a * 255]).astype(np.uint8); out = Image.new('RGBA', (Z * 4, Z * 3))
for i, n in enumerate(order):
    x, y = n % C, n // C; q = P[y * H // R:(y + 1) * H // R, x * W // C:(x + 1) * W // C]; m = q[..., 3] > 40; ys, xs = np.where(m.any(1))[0], np.where(m.any(0))[0]; assert len(ys) and len(xs), f'{i}-р дүрс олдсонгүй'
    if ys[0] < 2 or xs[0] < 2 or ys[-1] > q.shape[0] - 3 or xs[-1] > q.shape[1] - 3: print('анхаар: дүрс нүднийхээ захад хүрч байна', i)
    e = Image.fromarray(q[ys[0]:ys[-1] + 1, xs[0]:xs[-1] + 1]).convert('RGBa'); s = (Z - 12) / max(e.size); e = e.resize((max(1, round(e.width * s)), max(1, round(e.height * s))), Image.LANCZOS).convert('RGBA'); out.alpha_composite(e, ((i % 4) * Z + (Z - e.width) // 2, (i // 4) * Z + (Z - e.height) // 2))
out.save(O + '/tovch.webp', quality=92, method=6, exact=True); print(out.size, os.path.getsize(O + '/tovch.webp'))
