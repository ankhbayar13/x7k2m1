# Тоглоомын (x,y) координат <-> бодит (lon,lat) хооронд гөлгөр хувиргалт (thin-plate spline).
import json, re, numpy as np

X0, X1, Y0, Y1 = -9600.0, 5400.0, -2000.0, 6800.0

def load_countries(path):
    s = open(path, encoding='utf-8').read()
    m = re.search(r'COUNTRIES\s*=\s*(\[.*?\]);', s, re.S)
    return json.loads(m.group(1))

# Улс бүрийн нийслэлийн бодит байрлал (ойролцоо). Монгол овгуудыг зориуд оруулаагүй.
ANCH = {
 "Кастиль": (-4.0, 39.9), "Арагон": (-0.9, 41.65), "Франц": (2.35, 48.86), "Англи": (-0.1, 51.5),
 "Ариун Ромын": (10.0, 50.3), "Сицили": (14.6, 40.6), "Папын улс": (12.5, 41.9), "Дани": (9.4, 55.6),
 "Норвег": (9.5, 61.5), "Швед": (16.5, 59.5), "Польш": (19.5, 51.6), "Унгар": (19.0, 47.5),
 "Болгар": (25.6, 43.1), "Литва": (25.0, 54.7), "Ливон": (24.1, 56.95), "Новгород": (31.3, 58.5),
 "Владимир-Суздаль": (40.4, 56.1), "Рязань": (40.5, 54.5), "Киев": (30.5, 50.45), "Галич-Волынь": (24.7, 49.1),
 "Волгийн Булгар": (49.6, 54.9), "Баруун Кипчак": (37.5, 47.6), "Дорнод Кипчак": (55.5, 47.8), "Гүрж": (44.8, 41.7),
 "Азербайжан": (46.3, 38.1), "Киликийн Армен": (35.8, 37.4), "Трапезунд": (39.7, 40.9), "Никей (Византи)": (29.7, 40.3),
 "Сэлжүк Рум": (32.5, 37.9), "Аббасид": (44.4, 33.3), "Аюбид (Египет)": (31.2, 30.0), "Аюбид (Сири)": (36.3, 33.5),
 "Хижаз": (39.8, 21.4), "Йемен": (44.2, 15.4), "Аламут": (50.6, 36.4), "Хорезм": (59.1, 42.3),
 "Мавераннахр": (66.9, 39.7), "Хорасан": (58.8, 36.2), "Фарс": (52.5, 29.6), "Герат": (62.2, 34.35),
 "Газни": (68.4, 33.55), "Хар Хятан": (75.3, 42.75), "Альмохад": (-8.0, 31.6), "Тлемсен": (-1.3, 34.9),
 "Хафсид": (10.2, 36.8), "Нуби": (30.5, 18.2), "Эфиоп": (39.0, 12.0), "Мали": (-8.4, 11.4), "Канем": (14.5, 14.0),
 "Дели": (77.2, 28.6), "Бенгал": (88.1, 24.9), "Гуджарат": (72.1, 23.85), "Ядава": (75.2, 19.95), "Пандья": (78.1, 9.9),
 "Төвд (Сакья)": (88.0, 28.9), "Паган": (94.9, 21.2), "Кхмер": (103.9, 13.4), "Дай Вьет": (105.85, 21.03),
 "Дали": (100.2, 25.6), "Чампа": (109.0, 13.9), "Корё": (126.55, 37.97), "Япон (Камакура)": (139.55, 35.32),
 "Югра": (66.0, 61.0), "Уйгур": (89.5, 42.85), "Тангуд": (106.2, 38.5), "Алтан улс": (116.4, 39.9),
 "Найман": (91.0, 47.3), "Хэрэйд": (106.0, 47.6), "Татар": (117.5, 47.9), "Мэргид": (106.5, 50.8),
}
HOME = (1500.0, 2700.0)
HOME_LL = (109.0, 47.3)

class TPS:
    def __init__(self, src, dst, lam):
        self.c = src.copy(); n = len(src)
        K = self._U(self._d(src, src)) + lam * np.eye(n)
        P = np.hstack([np.ones((n, 1)), src])
        A = np.zeros((n + 3, n + 3)); A[:n, :n] = K; A[:n, n:] = P; A[n:, :n] = P.T
        b = np.zeros((n + 3, dst.shape[1])); b[:n] = dst
        self.w = np.linalg.solve(A, b)
    @staticmethod
    def _d(a, b): return np.sqrt(((a[:, None, :] - b[None, :, :]) ** 2).sum(-1))
    @staticmethod
    def _U(r):
        with np.errstate(divide='ignore', invalid='ignore'):
            u = r * r * np.log(r)
        return np.nan_to_num(u)
    def __call__(self, p):
        p = np.asarray(p, float); sh = p.shape; p = p.reshape(-1, 2)
        out = np.empty((len(p), self.w.shape[1]))
        n = len(self.c)
        for i in range(0, len(p), 200000):
            q = p[i:i+200000]
            U = self._U(self._d(q, self.c))
            out[i:i+200000] = U @ self.w[:n] + self.w[n] + q @ self.w[n+1:]
        return out.reshape(sh[:-1] + (self.w.shape[1],))

S = 1000.0  # нормчлол
class GeoMap:
    def __init__(self, countries, lam=0.05):
        src, dst = [], []
        for c in countries:
            if c['n'] in ANCH: src.append((c['x'], c['y'])); dst.append(ANCH[c['n']])
        src.append(HOME); dst.append(HOME_LL)
        self.src = np.array(src) / S; self.dst = np.array(dst)
        self.fwd = TPS(self.src, self.dst, lam)          # game -> lonlat
        self.inv = TPS(self.dst / 10.0, self.src, lam)   # lonlat -> game (эхний таамаг)
    def to_ll(self, xy):
        return self.fwd(np.asarray(xy, float) / S)
    def to_game(self, ll, iters=6):
        ll = np.asarray(ll, float)
        g = self.inv(ll / 10.0)
        e = 1e-3
        for _ in range(iters):
            f = self.fwd(g)
            fx = self.fwd(g + [e, 0]); fy = self.fwd(g + [0, e])
            J = np.stack([(fx - f) / e, (fy - f) / e], -1)  # [...,2(out),2(in)]
            r = ll - f
            dg = np.linalg.solve(J, r[..., None])[..., 0]
            g = g + dg
        return g * S
