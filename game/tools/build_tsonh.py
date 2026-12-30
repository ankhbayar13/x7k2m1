"""Цүнхний цонхны зураг (эзний AI-аар хийсэн): гурван png -> tsonh_0..2.webp. Repo нийтэд нээлттэй тул зураг нь энд байхгүй, tools/web.sh env/tsonh0..2.bin болгож хуулна.
python3 tools/build_tsonh.py /mnt/project-files/jangar/tsonh_12-30 /mnt/project-files/jangar/ehlel/web
0: дүрс, эд зүйл (бүрэн зургаас тайрсан, tsonh.gd PIC-тэй ижил дараалал), 1: «Хувцас» хоосон хуудас, 2: «Чадвар» хоосон хуудас. Хэмжээ 1671 x 941: tsonh.gd-ийн бүх байрлал энэ зургийн цэгээр"""
import os, sys
import numpy as np
from PIL import Image, ImageFilter
S, O = sys.argv[1:3]
F = Image.open(S + '/ezen_huvtsas_12-30.png').convert('RGB')
CUT = [('hp', (966, 155, 1026, 207)), ('atk', (1143, 155, 1203, 207)), ('def', (1320, 155, 1380, 207)), ('spd', (1496, 155, 1556, 207)), ('on', (98, 133, 123, 158)), ('off', (98, 157, 123, 182)), None, None,
       ('deel', (112, 600, 264, 728)), ('tulhuur', (1125, 410, 1210, 488)), ('zoos', (1300, 410, 1384, 490)), ('borts', (1480, 408, 1570, 490)), ('bugui2', (935, 410, 1036, 488))]
T = np.zeros((256, 1024, 4), 'uint8')   # 128-ын тор, дотор нь 126
for i, c in enumerate(CUT):
    if not c: continue
    n, b = c; a = F.crop(b); k = 122 / max(a.size); z = (round(a.width * k), round(a.height * k)); p = np.asarray(a).astype(float)
    if n in ('on', 'off'): y, x = np.mgrid[0:a.height, 0:a.width]; r = np.hypot(x - 11.8, y - 11.8); al = np.clip(11.6 - r, 0, 1)
    else:   # хар арьс, цэнхэр дэвсгэрээс ялгана: тод хэсгийг олж, цоорхойг бөглөж, хүрээний хар зураастай нь 2 цэг тэлнэ
        blue = b[1] == 155; d = p[..., 0] - p[..., 2] * .4 if blue else p.max(2) - 6; m = Image.fromarray(((d > (55 if blue else 62)) * 255).astype('uint8')).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.MinFilter(3))
        s = np.asarray(m) > 0; seen = np.zeros_like(s); q = [(y, x) for y in range(s.shape[0]) for x in (0, s.shape[1] - 1)] + [(y, x) for x in range(s.shape[1]) for y in (0, s.shape[0] - 1)]
        while q:   # гаднаас нь: үлдсэн нь дүрс
            y, x = q.pop()
            if 0 <= y < s.shape[0] and 0 <= x < s.shape[1] and not seen[y, x] and not s[y, x]: seen[y, x] = True; q += [(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)]
        al = np.asarray(Image.fromarray((~seen * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(.8))).astype(float) / 255
    e = np.dstack([p * al[..., None], al * 255]); e = np.dstack([np.asarray(Image.fromarray(e[..., j].astype('float32')).resize(z, Image.LANCZOS)) for j in range(4)]); A = np.clip(e[..., 3:], 0, 255); C = np.where(A > 1, e[..., :3] * 255 / np.maximum(A, 1), 0)
    x = i % 8 * 128 + 1 + (126 - z[0]) // 2; y = i // 8 * 128 + 1 + (126 - z[1]) // 2; T[y:y + z[1], x:x + z[0]] = np.clip(np.dstack([C, A]), 0, 255).round()
# дэлгэц зургаас өргөн үед хоёр захыг үргэлжлүүлэх бүдэг хэсэг: толин тусгал, хаах товчийг арилгаад бүдгэрүүлнэ. 4 ширхэг 64 x 126 (хуудас 1 зүүн, баруун, хуудас 2 зүүн, баруун), 380 зургийн цэг тус бүр
PG = [Image.open('%s/%s.png' % (S, n)).convert('RGB') for n in ('hooson_1_huvtsas', 'hooson_2_chadvar')]
for i in range(4):
    a = np.asarray(PG[i // 2]).astype(float).copy(); a[:118, 1548:] = a[118:236, 1548:][::-1]; e = a[:, :380] if i % 2 == 0 else a[:, -380:][:, ::-1]   # e[0] = зургийн ирмэг
    e = np.concatenate([e[:, ::-1], e, e[:, ::-1]], 1); e = np.concatenate([e[60:0:-1], e, e[-2:-62:-1]], 0); im = Image.fromarray(e.astype('uint8')).filter(ImageFilter.GaussianBlur(24)).crop((380, 60, 760, 60 + a.shape[0]))
    x = 640 + i * 64; T[129:255, x:x + 64, :3] = np.asarray(im.resize((64, 126), Image.BOX)); T[128, x:x + 64] = T[129, x:x + 64]; T[255, x:x + 64] = T[254, x:x + 64]; T[128:256, x:x + 64, 3] = 255
Image.fromarray(T).save(O + '/tsonh_0.webp', quality=92, method=6, exact=True)
for i in (1, 2): PG[i - 1].save('%s/tsonh_%d.webp' % (O, i), quality=84, method=6)
for i in range(3): print(i, os.path.getsize('%s/tsonh_%d.webp' % (O, i)))
