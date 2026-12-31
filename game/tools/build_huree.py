# Тулааны дэлгэцийн Жангарын зураг, амь: хүрээ (huree.gd, эзний хүсэлт 2027-01-01). Бүхэлдээ НЭГ зураг тул эзэн өөрөө зурвал шууд солино.
# python3 tools/build_huree.py /mnt/project-files/jangar -> ehlel/web/huree.webp (git-д ордоггүй: эзний зургийн хэсэгтэй), tools/web.sh, pc/duu_kino.py env/huree.bin болгоно
# Зураг 1040x360 цэг (4 цэг = дэлгэцийн 1 нэгж), доор нь хагас хэмжээ. Нүүрний нүх: төв (158,158) радиус 106. Амийн нүх: x 268..890, y 136..180. Нүхнүүд тунгалаг байна.
# Эзний зургаас: логоны доод улаан хээ (ner_zurag_2027-01-01/Jangar_ner_logo.png), ярианы нэрний хавтангийн үзүүрийн зангилаа (ehlel/web/yaria.webp). Давтсан алт, хөх зурвас, алхан хээ нь логоных шиг, энд тооцож зурна.
import sys, os, numpy as np
from PIL import Image, ImageDraw, ImageFilter
J = sys.argv[1]; OUT = sys.argv[2] if len(sys.argv) > 2 else J + '/ehlel/web'; W, H, S = 1040, 360, 2; C = (158, 158); R = (150, 137, 117, 106); BAR = (268, 136, 890, 180)
rng = np.random.default_rng(7); y, x = np.mgrid[0:H * S, 0:W * S].astype(np.float32) / S + .25
# давтсан алт: олон талт жижиг хавтгай (логоны үсэг шиг)
n = 5200; P = np.stack([rng.uniform(0, W, n), rng.uniform(0, H, n)], 1); lab = np.full(x.shape, 0, np.int32); best = np.full(x.shape, 1e9, np.float32)
for i, (a, b) in enumerate(P):
    x0, x1, y0, y1 = [int(max(0, v)) for v in ((a - 24) * S, (a + 24) * S, (b - 24) * S, (b + 24) * S)]; d = (x[y0:y1, x0:x1] - a) ** 2 + (y[y0:y1, x0:x1] - b) ** 2; m = d < best[y0:y1, x0:x1]; best[y0:y1, x0:x1][m] = d[m]; lab[y0:y1, x0:x1][m] = i
tone = rng.normal(0, .085, n)[lab]
ramp = lambda v: np.stack([np.interp(v, [0, .25, .5, .75, 1], c) for c in ([70, 158, 226, 252, 255], [32, 92, 156, 204, 242], [8, 14, 34, 74, 168])], -1)
out = np.zeros((H * S, W * S, 4), np.float32)
def over(rgb, a):
    a = np.clip(a, 0, 1)[..., None]; A = out[..., 3:4]; na = a + A * (1 - a); out[..., :3] = np.where(na > 0, (rgb * a + out[..., :3] * A * (1 - a)) / np.maximum(na, 1e-6), 0); out[..., 3:4] = na
edge = lambda d: np.clip(d * S + .5, 0, 1)                     # d: дотогш эерэг зай
def bevel(d, w, nx, ny): t = np.clip(d / w, 0, 1); s = np.cos(t * np.pi); return .56 + .34 * s * (nx * .55 + ny * .83) * -1 + .13 * np.sin(t * np.pi) + tone    # d гаднаас, w өргөн; гэрэл зүүн дээрээс
r = np.hypot(x - C[0], y - C[1]); nx, ny = (x - C[0]) / np.maximum(r, 1), (y - C[1]) / np.maximum(r, 1); BROWN = np.array([44, 20, 10], np.float32)
def box(l, t, rr, b, cut): dx = np.maximum(l - x, x - rr); dy = np.maximum(t - y, y - b); return -np.maximum(np.maximum(dx, dy), (dx + dy + cut) * .7071), dx, dy      # огтолсон булантай
# сүүдэр
sh = Image.fromarray(((np.maximum(edge(R[0] + 5 - r), edge(box(200, BAR[1] - 13, BAR[2] + 24, BAR[3] + 13, 12)[0]))) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9)); over(np.array([8, 4, 8], np.float32), np.roll(np.asarray(sh), 6, 0) / 255. * .72)
# амийн хүрээ
d, dx, dy = box(200, BAR[1] - 13, BAR[2] + 14, BAR[3] + 13, 12); over(BROWN, edge(d + 4)); up = np.where(np.abs(dy) < np.abs(dx), np.where(y < 158, -1., 1.), 0.); side = np.where(up == 0, 1., 0.); over(ramp(np.clip(bevel(d, 11, side, up), 0, 1)), edge(d))
d2 = box(BAR[0] - 20, BAR[1] - 3, BAR[2] + 3, BAR[3] + 3, 7)[0]; over(BROWN * .7, edge(d2)); hole = edge(box(BAR[0] - 20, BAR[1], BAR[2], BAR[3], 6)[0]) * (r > R[1])
out[..., 3] *= 1 - hole
# дугуй: гадна алт, хөх зурвас дотор алхан хээ, дотор алт
over(BROWN, edge(R[0] + 5 - r)); over(ramp(np.clip(bevel(R[0] - r, R[0] - R[1], nx, ny), 0, 1)), edge(R[0] - r)); over(BROWN, edge(R[1] + 1 - r))
navy = np.stack([16 + 40 * tone, 40 + 90 * tone, 104 + 190 * tone], -1) * (1 - .30 * np.clip((ny + 1) / 2, 0, 1))[..., None]; over(navy, edge(R[1] - 1.5 - r))
N = 16; cw, ch = 220, 110; st = Image.new('L', (cw * N, ch), 0); g = ImageDraw.Draw(st)
for i in range(N):
    q = [(0, 92), (22, 92), (22, 18), (176, 18), (176, 74), (92, 74), (92, 48), (132, 48)]; q = [(a + i * cw, b) for a, b in q]; g.line(q, fill=255, width=19, joint='curve'); g.line([(22 + i * cw, 92), (cw + i * cw, 92)], fill=255, width=19)
st = np.asarray(st.filter(ImageFilter.GaussianBlur(2)), np.float32) / 255; th = (np.arctan2(x - C[0], -(y - C[1])) / (2 * np.pi)) % 1; v = (R[1] - 2.5 - r) / (R[1] - R[2] - 4)
band = np.where((v > 0) & (v < 1), st[np.clip(v * ch, 0, ch - 1).astype(int), np.clip(th * cw * N, 0, cw * N - 1).astype(int)], 0); over(ramp(np.clip(.60 + tone - .12 * ny, 0, 1)), band)
over(BROWN, edge(R[2] + 1.5 - r)); over(ramp(np.clip(bevel(R[2] - r, R[2] - R[3], nx, ny), 0, 1)), edge(R[2] - r)); over(BROWN * .6, edge(R[3] + 2 - r)); out[..., 3] *= 1 - edge(R[3] - r)
im = Image.fromarray(np.clip(np.dstack([out[..., :3], out[..., 3] * 255]), 0, 255).astype(np.uint8), 'RGBA').resize((W, H), Image.LANCZOS)
# эзний хээ: доор нь логоны улаан унжлага
L = Image.open(J + '/ner_zurag_2027-01-01/Jangar_ner_logo.png').convert('RGBA').crop((500, 380, 760, 500)); K = 4; M = Image.new('L', (L.width * K, L.height * K), 0)
ImageDraw.Draw(M).polygon([(500 * 0 + a / 3 * K, (b - 600) / 3 * K) for a, b in [(80, 738), (112, 698), (205, 680), (280, 690), (375, 663), (465, 690), (545, 680), (640, 698), (674, 738), (642, 786), (545, 812), (498, 806), (494, 834), (375, 936), (258, 834), (252, 806), (208, 812), (112, 786)]], fill=255)
def edge_(a, w=3, c=(44, 20, 10)): b = Image.new('RGBA', a.size, c + (0,)); b.putalpha(a.split()[3].filter(ImageFilter.MaxFilter(w * 2 + 1)).filter(ImageFilter.GaussianBlur(.8))); b.alpha_composite(a); return b
L.putalpha(M.resize(L.size, Image.LANCZOS)); z = .92; L = edge_(L.resize((round(L.width * z), round(L.height * z)), Image.LANCZOS)); im.alpha_composite(L, (round(C[0] - 125 * z), round(C[1] + 118 - 22 * z)))
# амийн үзүүрт ярианы хавтангийн зангилаа, логоны шаргал алтанд ойртуулсан
Y = Image.open(J + '/ehlel/web/yaria.webp').convert('RGBA').crop((640, 8, 752, 104)); a = np.asarray(Y).astype(np.float32); lum = a[..., :3].max(-1) / 255; a[..., :3] = ramp(np.clip(lum * .92 - .12 + (a[..., 1] / 255) * .10, 0, 1)); a[:, :6, 3] *= np.linspace(0, 1, 6); a[..., 3] *= a[..., 3] > 60
Y = edge_(Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')); im.alpha_composite(Y, (BAR[2] + 2, C[1] - 49))
full = Image.new('RGBA', (W, H * 3 // 2)); full.paste(im, (0, 0)); full.paste(im.convert('RGBa').resize((W // 2, H // 2), Image.BOX).convert('RGBA'), (0, H)); full.save(OUT + '/huree.webp', quality=93, method=6); print(full.size, os.path.getsize(OUT + '/huree.webp'))
