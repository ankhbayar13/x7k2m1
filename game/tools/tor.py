"""Хэлбэрийн функцээс тор гаргах (surface nets), scikit-image суугаагүй үед build_foes.py, build3d.py үүнийг хэрэглэнэ. Зөвхөн numpy."""
import numpy as np
def marching_cubes(D, level=0., spacing=(1., 1., 1.), **_):
    D = np.asarray(D, float) - level; s = D < 0; n = np.array(D.shape) - 1; sx, sy, sz = [slice(0, k) for k in n]
    C = [(i, j, k) for i in (0, 1) for j in (0, 1) for k in (0, 1)]; at = lambda M, c: M[c[0]:c[0] + n[0], c[1]:c[1] + n[1], c[2]:c[2] + n[2]]
    cnt = sum(at(s, c).astype(int) for c in C); on = (cnt > 0) & (cnt < 8); idx = np.full(tuple(n), -1); idx[on] = np.arange(on.sum()); I = np.argwhere(on); P = np.zeros((len(I), 3)); W = np.zeros(len(I))
    for a in range(8):   # ирмэг бүрийн огтлолцлын дундаж
        for ax in range(3):
            if C[a][ax]: continue
            c0, c1 = np.array(C[a]), np.array(C[a]); c1[ax] = 1; d0, d1 = D[tuple((I + c0).T)], D[tuple((I + c1).T)]; x = (d0 < 0) != (d1 < 0); t = np.where(x, d0 / np.where(x, d0 - d1, 1), 0)
            p = c0 + np.eye(3)[ax] * t[:, None]; P += p * x[:, None]; W += x
    V = (I + P / W[:, None]) * np.array(spacing); F = []
    for ax in range(3):
        u, v = (ax + 1) % 3, (ax + 2) % 3; a = np.take(s, range(D.shape[ax] - 1), ax); b = np.take(s, range(1, D.shape[ax]), ax); q = np.argwhere(a != b); q = q[(q[:, u] > 0) & (q[:, v] > 0) & (q[:, u] < n[u]) & (q[:, v] < n[v])]; e = np.eye(3, dtype=int); fl = a[tuple(q.T)]
        A, B, C_, E_ = [idx[tuple((q - w).T)] for w in (0 * e[u], e[u], e[u] + e[v], e[v])]; f1 = np.r_[np.c_[A, B, C_], np.c_[A, C_, E_]]; r = np.r_[fl, fl]; F.append(np.where(r[:, None], f1, f1[:, ::-1]))
    F = np.concatenate(F); return V, F[:, ::-1], np.zeros_like(V), None
