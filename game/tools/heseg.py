"""3D хэсэг бүтээх нийтлэг хэрэгслүүд (build_nutag.py): хайрцаг, бөмбөлөг, токарь, хавтгай дүрс."""
import numpy as np, build_env as E
from build_env import A, rgb, add, ico, sweep
r = np.random.RandomState(21); TAU = 2 * np.pi; mix = lambda a, b, t: a * (1 - t) + b * t
BOXF = [(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)]
def rot(x=0, y=0, z=0):
    x, y, z = np.radians([x, y, z]); cx, sx, cy, sy, cz, sz = np.cos(x), np.sin(x), np.cos(y), np.sin(y), np.cos(z), np.sin(z)
    return A([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]]) @ A([[1, 0, 0], [0, cx, -sx], [0, sx, cx]]) @ A([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
def box(m, c, s, col, q=(0, 0, 0)): V = A([(a * s[0] / 2, b * s[1] / 2, d * s[2] / 2) for a in (-1, 1) for b in (-1, 1) for d in (-1, 1)]) @ rot(*q).T + A(c); add(m, V, BOXF, col, ctr=c, flat=True)
def blob(m, c, s, col, sub=1, jag=0., flat=False): V, F = ico(sub); add(m, V * (1 + r.uniform(-jag, jag, (len(V), 1))) * A(s) + A(c), F, A(col) * (.80 + .20 * V[:, 1:2]), ctr=c, flat=flat)
def lathe(m, P, col, c=(0, 0, 0), n=18):   # P: [(радиус, өндөр)]
    P = A(P, float); a = np.arange(n) / n * TAU; k = len(P); V = np.stack([np.outer(P[:, 0], np.cos(a)), np.repeat(P[:, 1:], n, 1), np.outer(P[:, 0], np.sin(a))], -1).reshape(-1, 3) + A(c); i, j = [w.ravel() for w in np.meshgrid(np.arange(k - 1), np.arange(n), indexing='ij')]; q = (j + 1) % n
    F = np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]]; col = A(col, float); add(m, V, F, np.repeat(col, n, 0) if col.ndim == 2 else col)
def tri(P):   # олон өнцөгтийг чих огтлох аргаар
    P = A(P, float); area = lambda a, b, c: (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]); I = list(range(len(P)))
    if sum(P[i][0] * P[i - 1][1] - P[i - 1][0] * P[i][1] for i in I) > 0: I = I[::-1]
    F = []
    while len(I) > 2:
        for k in range(len(I)):
            a, b, c = I[k - 1], I[k], I[(k + 1) % len(I)]
            if area(P[a], P[b], P[c]) <= 1e-9 and len(I) > 3: continue
            if len(I) == 3 or not any(area(P[a], P[b], P[q]) >= 0 and area(P[b], P[c], P[q]) >= 0 and area(P[c], P[a], P[q]) >= 0 for q in I if q not in (a, b, c)): F.append((a, b, c)); I.pop(k); break
        else: break
    return F
def flat(m, P, col, y, k=1., c=(0, 0), at=None):   # xz хавтгайд хэвтэх дүрс: зургийн дээд тал нь -z
    P = A(P, float); P = P * k + A(c); F = A(tri(P)); V = np.c_[P[:, 0], np.full(len(P), y), -P[:, 1]]; V = V if at is None else at(V); add(m, V, F[:, ::-1] if np.cross(V[F[0][1]] - V[F[0][0]], V[F[0][2]] - V[F[0][0]])[1] < 0 else F, col, N=np.tile([0, 1., 0], (len(V), 1)))
def disc(n, a, b=None, c=(0, 0), q=0.): t = np.arange(n) / n * TAU + q; return np.c_[np.cos(t) * a + c[0], np.sin(t) * (b or a) + c[1]]
def star(n, a, b, c=(0, 0), q=0.): t = np.arange(2 * n) / (2 * n) * TAU + q; w = np.where(np.arange(2 * n) % 2, b, a); return np.c_[np.cos(t) * w + c[0], np.sin(t) * w + c[1]]
def arc(P, w): P = A(P, float); T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); S = np.c_[-T[:, 1], T[:, 0]] * A(np.broadcast_to(w, (len(P),)))[:, None]; return np.r_[P + S, (P - S)[::-1]]
box_ = lambda c, s, e=.05: (lambda p: (lambda q: np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - e)(np.abs(p - A(c)) - (A(s) - e)))
