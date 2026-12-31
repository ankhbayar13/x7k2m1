# Ойн захын "уулын ам": turshilt/env/uul0.png (өөрсдөө тооцоолсон уул)-аас хоёр уулыг авч дундуур нь манантай хавцал, Саварын зогсох дов гаргана. 140 x 51 м, төв нь Саварын сүүдэр.
# python3 pc/tools/uul_am.py  ->  pc/proj/pc/tex/uul_am.webp
import os
import numpy as np
from PIL import Image, ImageFilter
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
S = Image.open(os.path.join(R, "turshilt/env/uul0.png")).convert("RGBA"); W, H = S.size; mid = 1024; N = 2048
def cut(a, b, w, h): return S.crop((int(a * W / 1600), 0, int(b * W / 1600), H)).resize((w, h), Image.LANCZOS)
def s(a, b, v): t = np.clip((v - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def arr(im): return np.asarray(im).astype(float) / 255
def over(C, A):   # A-г C дээр
    a = A[..., 3:]; b = C[..., 3:]; o = a + b * (1 - a); C[..., :3] = (A[..., :3] * a + C[..., :3] * b * (1 - a)) / np.maximum(o, 1e-4); C[..., 3:] = o
def put(a, b, x0, x1, h):   # уулын хэсгийг x0..x1 (пиксел)-д, h өндөртэй тавина
    im = Image.new("RGBA", (N, 1024)); im.alpha_composite(cut(a, b, x1 - x0, h), (max(x0, 0), 1024 - h + 40), (max(-x0, 0), 0)); return arr(im)
y = np.linspace(0, 1, 1024)[:, None]; px = np.arange(N)[None, :]; dx = px - mid; r = np.random.default_rng(5); k = np.arange(1024)
def jag(q, L, p): return sum(np.interp(np.arange(L), np.linspace(0, L - 1, n), q.uniform(-1, 1, n)) * a for n, a in p)
C = np.zeros((1024, N, 4))
over(C, put(900, 1190, -60, 470, 760)); over(C, put(540, 730, 1560, 2048, 800))      # ард нь
# хавцлын гүн: алсын нуруу мананд ууссан, доошоо гэрэлтэй
F = put(1050, 1230, mid - 260, mid + 260, 980); F[..., :3] = F[..., :3] * .22 + np.array([.80, .74, .66]) * .78; F[..., 3] *= s(260, 150, abs(dx)); over(C, F)
M = np.zeros((1024, N, 4)); M[..., :3] = [.86, .79, .67]; M[..., 3] = s(230, 90, abs(dx)) * s(.42, .74, y) * .95; over(C, M)
# хоёр хана: ирмэг нь хадархаг, мананд зөөлөн орно
for im, q in ((put(232, 519, mid - 640, mid - 20, 860), -1), (put(6, 236, mid + 20, mid + 640, 880), 1)):
    e = dx * q - (38 + 190 * (1 - y) ** 1.3 + jag(r, 1024, ((8, 16), (26, 9), (80, 4)))[:, None]); a = s(-2, 26, e); im[..., :3] *= (.70 + .30 * s(0, 120, e))[..., None]
    h = (1 - s(0, 90, e)) * s(.45, .75, y) * .45; im[..., :3] = im[..., :3] * (1 - h[..., None]) + np.array([.86, .79, .67]) * h[..., None]; im[..., 3] *= a; over(C, im)
# дов: голдоо өндөр, хоёр тийш намсаж уулын хормойд нийлнэ
top = .803 + .085 * (abs(dx) / 330) ** 1.7 + jag(r, N, ((40, .004), (150, .0022), (500, .0008)))[None, :]
G = arr(cut(250, 520, 760, 1100).crop((0, 800, 760, 1050)).filter(ImageFilter.GaussianBlur(.6))); D = np.zeros((1024, N, 4)); D[774:1024, mid - 380:mid + 380] = G
D[..., :3] *= (.62 + .22 * s(0, .012, .012 - (y - top)) + .30 * s(.02, .14, y - top))[..., None]; D[..., 3] = s(0, .004, y - top) * s(370, 240, abs(dx)); over(C, D)
C[..., 3] *= s(1.0, .93, y) * s(1.0, .80, abs(dx) / 1024)
d = os.path.join(R, "pc/proj/pc/tex/uul_am.webp"); Image.fromarray((C * 255).clip(0, 255).astype("uint8")).save(d, quality=88); print(os.path.getsize(d))
