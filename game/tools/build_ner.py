# Нэрийн дэлгэцийн ТҮР өргөн зураг: таслагдсан зургийн хоёр талыг тольдож нөхнө. Лого, үсэгт хүрэхгүй.
# python3 tools/build_ner.py ner_delgets_tailbar.png гаралт.jpg      (эзний 16:9 эх зураг ирвэл энэ хэрэггүй)
import sys, numpy as np, cv2
S = cv2.imread(sys.argv[1]).astype(np.float32); H, W = S.shape[:2]; PAD = 612
def poly(*q): m = np.zeros((H, W), np.uint8); [cv2.fillPoly(m, [np.array(p, np.int32)], 255) for p in q]; return m
# логоны бүдүүн хүрээ (зөвхөн хажуу талын дэвсгэрт арилгана)
logo = poly([(0, 412), (12, 350), (90, 335), (110, 175), (150, 180), (300, 180), (420, 92), (740, 92), (850, 215), (900, 180), (1040, 190), (1072, 260), (1065, 340), (1125, 345), (1135, 400), (1174, 430), (1174, 460), (1000, 582), (860, 565), (700, 560), (585, 600), (470, 560), (300, 560), (180, 582), (0, 490)],
    [(400, 775), (540, 640), (590, 540), (730, 540), (800, 650), (960, 775)])   # уул ганцаараа байх ёстой
CX, CY, R1, R2, R3 = -12.5, 157.7, 128, 139, 151   # сар: төв, дискний, цагирагийн радиус
def felt(w):   # эсгийн ширхэг: цэвэр хэсгээс санамсаргүй нөхөөс, давтагдахгүй
    p = S[4:88, 520:690]; p = p - cv2.GaussianBlur(p, (0, 0), 9); n = 56; r = np.random.default_rng(3)
    h = np.hanning(n + 2)[1:-1]; h = np.outer(h, h)[..., None].astype(np.float32); o = np.zeros((H + n * 2, w + n * 2, 3), np.float32); q = np.zeros(o.shape[:2] + (1,), np.float32)
    for y in range(0, H + n, n // 2):
        for x in range(0, w + n, n // 2):
            i, j = r.integers(0, p.shape[0] - n), r.integers(0, p.shape[1] - n); c = p[i:i + n, j:j + n]
            if r.random() < .5: c = c[:, ::-1]
            if r.random() < .5: c = c.transpose(1, 0, 2)
            o[y:y + n, x:x + n] += c * h; q[y:y + n, x:x + n] += h * h
    return (o / np.sqrt(np.maximum(q, 1e-3)))[n // 2:n // 2 + H, n // 2:n // 2 + w]
def clean():
    k = 8; s = cv2.resize(S, (W // k, H // k), interpolation=cv2.INTER_AREA); m = cv2.resize(logo, (W // k, H // k)) > 0
    yy, xx = np.mgrid[0:H // k, 0:W // k] * k + k / 2; m |= (np.hypot(xx - CX, yy - CY) < R3 + 10) & (xx < 175); f = s.copy(); f[m] = 0; w = (~m).astype(np.float32)
    # хоосныг эргэн тойрны өнгөөр (Лаплас) жигд дүүргэнэ
    a = cv2.GaussianBlur(f, (0, 0), 14) / np.maximum(cv2.GaussianBlur(w, (0, 0), 14), 1e-4)[..., None]; x = np.where(m[..., None], a, s)
    for _ in range(3000): x = np.where(m[..., None], cv2.blur(x, (3, 3), borderType=cv2.BORDER_REPLICATE), s)
    x = cv2.resize(x, (W, H), interpolation=cv2.INTER_CUBIC)
    t = felt(W)
    a = cv2.GaussianBlur(logo, (0, 0), 7).astype(np.float32)[..., None] / 255; a = np.clip(a * 1.6, 0, 1)
    o = S * (1 - a) + (x + t * 1.1) * a
    # Ж үсгийн ард далдлагдсан сарны захыг нөхнө
    X, Y = np.meshgrid(np.arange(W), np.arange(H)); d = np.hypot(X - CX, Y - CY)[..., None]; near = np.clip(a * 3, 0, 1) * np.clip((Y - 166) / 3, 0, 1)[..., None] * (X < 160)[..., None]
    s = lambda e: np.clip(e - d + .5, 0, 1); red = np.median(S[177:186, 113:119], (0, 1)); cream = S[230:270, 5:70].mean((0, 1)); ring = S[285:296, 40:60].mean((0, 1))
    m = (o - t * .7) * (1 - s(R3)) + ring * (s(R3) - s(R2)) + red * (s(R2) - s(R1)) + cream * s(R1)
    return o * (1 - near) + (m + t * .7) * near
e = np.zeros((H, W), np.uint8); e[640:965, :16] = 255; S = cv2.inpaint(S.astype(np.uint8), e, 9, cv2.INPAINT_TELEA).astype(np.float32)   # зүүн ирмэгийн тасархай шар хээ
C = clean()
# залгаасаас холдох тусам сунгаж, босоогоор бага зэрэг гулсуулна: яг толь мэт харагдахгүй
def wing(img, lift, moon=False):
    d, y = np.meshgrid(np.arange(PAD, dtype=np.float32), np.arange(H, dtype=np.float32)); k = d / PAD; k = k * k * (3 - 2 * k)
    if moon: g = -2 * CX * np.clip((400 - y) / 90, 0, 1); d = np.maximum(d - g, 0)   # сарны төв ирмэгийн цаана байгаа
    return cv2.remap(img, d - d * d * .00036, y + lift * k * np.clip(y / 500, 0, 1), cv2.INTER_CUBIC, borderMode=cv2.BORDER_REFLECT)
L = wing(C, 60, True)[:, ::-1]; R = wing(C[:, ::-1], -45)
out = np.concatenate([L, S, R], 1)
# сарны голд сунасан судлыг ширхэгтэй болгох
i = PAD - 26; z = out[:400, i:PAD].copy(); out[:400, i:PAD] = cv2.GaussianBlur(z, (0, 0), sigmaX=6, sigmaY=.8) + felt(26)[:400] * .6
# логоны зүүн үзүүрийн үүлэн хээ зургийн ирмэгт таслагдсан: дугуй төгсгөл
k = 8; cap = np.zeros((60 * k, 40 * k, 3), np.float32); al = np.zeros((60 * k, 40 * k), np.float32); ey = lambda y: int((y - 422) * k)
cv2.ellipse(al, (40 * k, ey(452)), (17 * k, 20 * k), 0, 0, 360, 1, -1); cap[:] = S[461:468, 2:12].mean((0, 1)); cv2.ellipse(cap, (40 * k, ey(446.5)), (8 * k, 6 * k), 0, 0, 360, S[443:450, 2:8].mean((0, 1)).tolist(), -1)
cap = cv2.resize(cap, (40, 60), interpolation=cv2.INTER_AREA); al = cv2.resize(al, (40, 60), interpolation=cv2.INTER_AREA)[..., None]; q = out[422:482, PAD - 40:PAD]
sh = cv2.GaussianBlur(np.pad(al[..., 0], ((0, 0), (0, 40)), mode='edge'), (0, 0), 6)[:, :40, None]; out[422:482, PAD - 40:PAD] = (q * (1 - .55 * sh)) * (1 - al) + (cap + felt(40)[:60] * .5) * al
if len(sys.argv) > 3: cv2.imwrite(sys.argv[3], C)
# захыг бага зэрэг бараан болгож, нүдийг төв рүү татна
x = np.abs(np.linspace(-1, 1, out.shape[1])); v = 1 - .42 * np.clip((x - .5) / .5, 0, 1) ** 1.5
out *= v[None, :, None]
cv2.imwrite(sys.argv[2], np.clip(out, 0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 86]); print(out.shape)
