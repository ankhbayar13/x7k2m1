"""Эзний зурсан хувцас (түвшин 1, 2), сахиулын бугуйвч: env/huvtsas.png (1024 x 256, 126 px нүд 128-ын торонд, tex.gd CLOTH дараалал).
Эх зураг repo-д байхгүй: python3 tools/build_huvtsas.py <malgai_1.png ... байгаа хавтас>. Mipmap-гүй, RGBA (iPhone). (531, 208) цагаан цэг: шэйдэр зураг ачаалагдсаныг мэднэ"""
import colorsys, os, sys
import numpy as np
from PIL import Image
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); S = sys.argv[1]; L = ['malgai_1', 'malgai_2', 'huyag_1', 'huyag_2', 'bugui_1', 'bugui_2', 'bus_1', 'bus_2', 'gutal_1', 'gutal_2', 'sahiul']
T = Image.new('RGBA', (1024, 256), (0, 0, 0, 0))
for i, n in enumerate(L):
    a = Image.open('%s/%s.png' % (S, n if n != 'sahiul' else 'bugui_2')).convert('RGBA'); a = a.crop(a.getbbox())
    if n == 'sahiul':   # сахиулын: улаан бүсийг ногоон, төмрийг хүрэл болгоно
        q = np.asarray(a).astype(float) / 255; h = np.array([colorsys.rgb_to_hsv(*p) for p in q[..., :3].reshape(-1, 3)]).reshape(q.shape[:2] + (3,)); red = (h[..., 1] > .6) & ((h[..., 0] < .03) | (h[..., 0] > .97)) & (h[..., 2] > .4); iron = (h[..., 1] < .22) & (h[..., 2] > .3) & (h[..., 2] < .78)
        h[red, 0] = .38; h[red, 1] *= .85; h[iron, 0] = .30; h[iron, 1] = .38; h[iron, 2] *= 1.05; r = np.array([colorsys.hsv_to_rgb(*np.clip(p, 0, 1)) for p in h.reshape(-1, 3)]).reshape(q.shape[:2] + (3,)); a = Image.fromarray((np.dstack([r, q[..., 3]]) * 255).round().astype('uint8'))
    p = np.asarray(a).astype(float); p[..., :3] *= p[..., 3:] / 255; k = 122 / max(a.size); z = (max(1, round(a.width * k)), max(1, round(a.height * k)))   # ирмэг хар болохгүй: үржүүлээд жижигрүүлнэ
    b = np.dstack([np.asarray(Image.fromarray(p[..., c].astype('float32'), 'F').resize(z, Image.LANCZOS)) for c in range(4)]); al = np.clip(b[..., 3:], 0, 255); c = np.where(al > 1, b[..., :3] * 255 / np.maximum(al, 1), 0); T.paste(Image.fromarray(np.clip(np.dstack([c, al]), 0, 255).round().astype('uint8')), (i % 8 * 128 + 1 + (126 - z[0]) // 2, i // 8 * 128 + 1 + (126 - z[1]) // 2))
T.paste((255, 255, 255, 255), (520, 196, 552, 228)); T.save(G + '/env/huvtsas.png', optimize=True); print(T.size, os.path.getsize(G + '/env/huvtsas.png'))
