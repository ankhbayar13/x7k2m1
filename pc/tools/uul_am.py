# Ойн захын "уулын ам": turshilt/env/uul0.png (өөрсдөө тооцоолсон уул)-аас хоёр уулыг авч дундуур нь хавцал үлдээнэ. 140 x 51 м, төв нь Саварын сүүдэр.
# python3 pc/tools/uul_am.py  ->  pc/proj/pc/tex/uul_am.webp
import os
import numpy as np
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
S = Image.open(os.path.join(R, "turshilt/env/uul0.png")).convert("RGBA"); W, H = S.size
def cut(a, b, w, h): return S.crop((int(a * W / 1600), 0, int(b * W / 1600), H)).resize((w, h), Image.LANCZOS)
C = Image.new("RGBA", (2048, 1024)); mid = 1024
def put(a, b, x0, x1, h, flip=False):   # уулын хэсгийг x0..x1 (пиксел)-д, h өндөртэй тавина
    im = cut(a, b, x1 - x0, h); im = im.transpose(Image.FLIP_LEFT_RIGHT) if flip else im; C.alpha_composite(im, (max(x0, 0), 1024 - h + 40), (max(-x0, 0), 0))
put(900, 1190, -60, 470, 760); put(540, 730, 1560, 2048, 800)      # ард нь
put(232, 519, mid - 640, mid - 40, 860); put(6, 236, mid + 40, mid + 640, 880)      # хавцлын хоёр тал
F = np.asarray(C).astype(float); ax = abs(np.arange(2048) - mid)[None, :]; F[824:, :, 3] *= np.clip((ax - 45) / 130, 0, 1) ** 1.5 * (ax < 640) + (ax >= 640); C = Image.fromarray(F.astype('uint8'))
G = cut(300, 420, 420, 860).crop((0, 660, 420, 860)); B = Image.new("RGBA", (2048, 1024)); B.alpha_composite(G, (mid - 210, 824))      # Саварын хөл дэх газар
B.alpha_composite(C); C = B
A = np.asarray(C).astype(float); y = np.linspace(0, 1, 1024)[:, None]; x = np.linspace(-1, 1, 2048)[None, :]
s = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
r = np.random.default_rng(5); k = np.arange(1024)
def jag(q): return sum(np.interp(k, np.linspace(0, 1023, n), q.uniform(-1, 1, n)) * a for n, a in ((9, .012), (28, .006), (90, .0025)))[:, None]
g = np.where(x < 0, .052 + .030 * (1 - y) + jag(r), .054 + .034 * (1 - y) + jag(r)) - .010 * s(.8, 1., y); e = abs(x) - g      # хавцлын ирмэг
A[..., :3] *= np.maximum(.62 + .38 * s(0, .05, e), s(.78, .84, y))[..., None]
A[..., 3] *= s(1.0, .90, y) * s(1.0, .80, abs(x)) * np.maximum(s(0, .004, e), s(.800, .812, y + jag(r) * .4))
d = os.path.join(R, "pc/proj/pc/tex/uul_am.webp"); Image.fromarray(A.clip(0, 255).astype("uint8")).save(d, quality=88); print(os.path.getsize(d))
