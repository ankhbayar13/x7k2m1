"""Жангараас бусад хүний гар: Жангарын шинэ гарын (build_jangar.py) хэлбэр, дүр бүрийн биед таарсан хэмжээтэй, илүү энгийн. 2027-01-01, эзэн: «бие биенээс нь хамаарсан, нарийн, энгийн, жижигхэн».
build_munkh.py hands(нэр) дуудна. Тохируулга бүгд STYLE-д. Нэг гар 1100 орчим гурвалжин, зураггүй (өнгө нь цэгт).
Орон нутгийн тэнхлэг: -y хурууны зүг, +x эрхий хурууны зүг (урагш), +z гарын ар; нэг нэгж = s метр. Хэлбэр: 0 нударга, 1 юм атгах, 2 нээлттэй"""
import numpy as np, build3d as B
from build3d import A, smin, smooth, measure
# s хэмжээ, w өргөн, l хурууны урт, r хурууны бүдүүн, th алганы зузаан, wr бугуйн бүдүүн (м), off бугуйнаас зай (м), old үений товгор (хөгшин гар), n гурвалжин
BASE = dict(s=.95e-3, w=1., l=1., r=1., th=1., wr=.0185, off=.010, old=0., n=1050, hold=None)
STYLE = {k: {**BASE, **v} for k, v in dict(
    hongor=dict(s=.91e-3, w=1.10, l=.95, r=1.04, th=1.10, wr=.0215, off=.012, n=1250, hold=((-.012, .062, .047), (.05, .10, 1.), .0112)),   # хоёр сэлмийн иш: build_hongor.py swords()
    munkh=dict(s=.80e-3, w=.88, l=.90, r=.90, th=.92, wr=.0155, off=.006, hold=((-.016, .047, .006), (.05, .10, 1.), .0128)),               # чавхны бариул
    tseej=dict(s=.90e-3, w=.84, l=1.08, r=.75, th=.82, wr=.0155, old=1., hold=((-.015, .056, .004), (.02, .02, 1.), .0125)),                # таяг
    hun0=dict(s=.86e-3, w=.80, l=1.08, r=.74, th=.80, wr=.0142), hun1=dict(s=.90e-3, w=.85, l=1.03, r=.76, th=.83, wr=.0152, old=.8),
    hun2=dict(s=.74e-3, w=.86, l=.92, r=.87, th=.90, wr=.0135), hun3=dict(s=.87e-3, w=.98, l=.97, r=.95, th=1.02, wr=.0188)).items()}
NAIL = A([1., .80, .64]); FX = A([20, 6.6, -6.6, -19]); LN = [.94, 1.05, .98, .78]; RR = [1, 1.02, .98, .86]
def frame():   # гарын тэнхлэгүүд (зүүн гар): мөр нь +x эрхий -> урагш, +y шуу руу, +z ар -> гадагш
    c = B.J['handL'] * 1.; e = c - B.J['farmL']; e /= np.linalg.norm(e); ax = A([.18, 0, 1.]); ax -= e * (ax @ e); ax /= np.linalg.norm(ax); oz = np.cross(ax, -e); oz = oz if oz[0] > 0 else -oz; return c, e, np.stack([ax, -e, oz])
def hold_at(q):
    """атгах зүйлийн тэнхлэг дэлхийн байрлалаар (зүүн гарт): төв, зүг"""
    c, e, _ = frame(); (x, dn, z), d, r = q['hold']; d = A(d, float); d -= e * (d @ e); return c + e * dn + A([x, 0, z]), d / np.linalg.norm(d)
def cap(P, a, b, r0, r1): a, b = A(a, float), A(b, float); d = b - a; t = np.clip(((P - a) @ d) / (d @ d), 0, 1); return np.linalg.norm(P - a - t[..., None] * d, axis=-1) - (r0 + (r1 - r0) * t)
def ell(P, c, r): q = (P - A(c, float)) / A(r, float); return (np.linalg.norm(q, axis=-1) - 1) * min(r)
def bones(q, form):
    w, l_, r_ = q['w'], q['l'], q['r']; L = []; H = None
    if form == 1 and q['hold']:
        c, e, R = frame(); o, d = hold_at(q); p = (o - c - e * q['off']) @ R.T / q['s']; g = d @ R.T; H = lambda x: p + g * ((x - p[0]) / g[0]); rh = q['hold'][2] / q['s']
    for i, (x, l, r) in enumerate(zip(FX * w, LN, RR)):
        r = r * r_
        if form == 2:
            f = [.22, .05, -.11, -.30][i]; cu = [.12, .17, .22, .29][i]; p = A([x, -47 - (1 if i in (1, 2) else -2), 3.]); pts = [p]; an = cu * .5
            for s in (24, 16.5, 12): d = A([f, -np.cos(an), -np.sin(an)]); p = p + d / np.linalg.norm(d) * s * l * l_; pts.append(p); an += cu
        elif H is not None:   # иш, бариулыг тойрч атгана
            C = H(x); k = rh + 8 * r * .93; pts = [A([x, -44, 5 * q['th']]), C + k * A([0, -.74, .66]), C + k * A([0, -.72, -.74]), C + k * A([0, .46, -.98])]; pts[1][0] = x * .98; pts[2][0] = x * .96; pts[3][0] = x * .94
        else: dy = [0, -2, -1, 3][i]; pts = [A([x, -45, 5]), A([x * .97, -67 + dy, -4]), A([x * .93, -59 + dy, -25]), A([x * .9, -43 + dy, -19])]
        L.append((pts, [8.6 * r, 8.0 * r, 7.4 * r, 6.4 * r]))
    if form == 2: T = [(17 * w, -12, -4), (30 * w, -29, -9), (30 * w + 8 * l_, -45, -13), (30 * w + 12 * l_, -45 - 13 * l_, -15)]
    elif H is not None: C = H(18 * w); k = rh + 8 * r_; T = [(17 * w, -12, -6), (33 * w, C[1] + 22, C[2] + k * .1), (25 * w, C[1] + 8, C[2] - k * 1.18), (7 * w, C[1] - 1, C[2] - k * 1.36)]
    else: T = [(17 * w, -12, -6), (32 * w, -31, -16), (25 * w, -49, -32), (6 * w, -56, -37)]
    L.append(([A(p, float) for p in T], [11 * r_, 9.4 * r_, 8.5 * r_, 7. * r_])); return L
def field(P, q, form, L):
    w, th, r_ = q['w'], q['th'], q['r']; x = P[..., 0] / np.interp(-P[..., 1], [0, 46], [.80, 1.]) / w; Q = np.stack([x * w, P[..., 1], P[..., 2]], -1)
    b = np.abs(Q - A([0, -27, 0])) - A([27.5 * w - 9.5 * th, 18, 14.5 * th - 9.5 * th]); D = np.linalg.norm(np.maximum(b, 0), axis=-1) + np.minimum(b.max(-1), 0) - 9.5 * th
    wr = q['wr'] / q['s']; D = smin(D, cap(P * A([1, 1, 1.15]), (0, 40, 0), (0, -6, 0), wr, min(wr, 18.5 * w)), 12)
    D = smin(D, cap(P, (13 * w, -12, -6 * th), (20 * w, -28, -7 * th), 10.8 * max(r_, .9), 9. * max(r_, .9)), 9)
    for x in FX * w: D = smin(D, ell(P, (x, -45, 6.5 * th), (6.6 * r_, 7.5, 6.4 * r_ + 1.2 * q['old'])), 4)
    F = []
    for pts, r in L:
        f = cap(P, pts[0], pts[1], r[0], r[1] * .95)
        for i in (1, 2): f = smin(f, cap(P, pts[i], pts[i + 1], r[i], r[i + 1] * .95), 1.5)
        for i in (1, 2): f = smin(f, np.linalg.norm(P - pts[i], axis=-1) - r[i] * (1.02 + .10 * q['old']), 2.)
        F.append(f)
    fin = F[0]
    for f in F[1:4]: fin = smin(fin, f, 1.2)
    D = smin(D, fin, 4.); return smin(D, F[4], 5. if form == 2 else 2.5), np.stack(F)
def grad(P, q, form, L, e=.35): G = np.stack([field(P + e * d, q, form, L)[0] - field(P - e * d, q, form, L)[0] for d in np.eye(3)], -1); return G / (np.linalg.norm(G, axis=1, keepdims=True) + 1e-9)
def make(q, form):
    import bpy
    L = bones(q, form); st = 2.; lo = A([-50, -126, -84]); ax = [np.arange(a, b, st) for a, b in zip(lo, (72, 20.1, 34))]; D = field(np.stack(np.meshgrid(*ax, indexing='ij'), -1), q, form, L)[0]; V, F = measure.marching_cubes(D, 0)[:2]; V = V * st + lo
    me = bpy.data.meshes.new('h'); me.from_pydata(V.tolist(), [], F.tolist()); me.validate(); o = bpy.data.objects.new('h', me); bpy.context.scene.collection.objects.link(o); m = o.modifiers.new('d', 'DECIMATE'); m.ratio = q['n'] / len(F); bpy.context.view_layer.update()
    ev = o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); ev.calc_loop_triangles(); V = A([v.co[:] for v in ev.vertices]); F = A([t.vertices[:] for t in ev.loop_triangles]); bpy.data.objects.remove(o); edge = V[:, 1] > 17.5
    E = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]); E = np.r_[E, E[:, ::-1]]; dg = np.bincount(E[:, 0], minlength=len(V))[:, None] + 1e-9
    for i in range(7):   # гурвалжнуудыг гадаргуу дээрээ жигдэлнэ: нимгэн зүсэм үлдвэл хар хүрээ цухуйдаг
        if i < 5: g = grad(V, q, form, L); d = np.stack([np.bincount(E[:, 0], V[E[:, 1], j], len(V)) for j in range(3)], -1) / dg - V; V = np.where(edge[:, None], V, V + .35 * (d - g * (g * d).sum(1, keepdims=True)))
        V = np.where(edge[:, None], V, V - grad(V, q, form, L) * np.clip(field(V, q, form, L)[0], -1, 1)[:, None])
    G = grad(V, q, form, L); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    if (fn * G[F[:, 0]]).sum() < 0: F = F[:, ::-1]
    for i in range(12):   # урвуу эргэсэн нимгэн гурвалжны цэгийг хөршүүдийнх нь дунд тавина (үгүй бол хар цэг цухуйна)
        G = grad(V, q, form, L); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); fn /= np.linalg.norm(fn, axis=1, keepdims=True) + 1e-9; bad = (fn * G[F].mean(1)).sum(1) < .15
        if not bad.any(): break
        v = np.setdiff1d(np.unique(F[bad]), np.where(edge)[0]); V[v] = (np.stack([np.bincount(E[:, 0], V[E[:, 1], j], len(V)) for j in range(3)], -1) / dg)[v]
    print('   урвуу гурвалжин', bad.sum(), 'бүгд', len(F))
    # өнгө: хурууны завсар бага зэрэг бараан, үе ба үзүүр улаавтар
    f = np.sort(field(V, q, form, L)[1], 0); cr = np.exp(-((f[1] - f[0]) / 2.) ** 2) * (f[0] < 2.5); ao = np.mean([np.clip(field(V + G * h, q, form, L)[0] / h, 0, 1) for h in (4, 9)], 0); dark = np.clip(np.maximum(cr * .55, (1 - ao) * .75), 0, .7); warm = np.zeros(len(V))
    for pts, r in L: warm = np.maximum(warm, .20 * np.exp(-(np.linalg.norm(V - pts[3], axis=1) / (r[3] * 1.3)) ** 4))
    for x in FX * q['w']: warm = np.maximum(warm, .16 * np.exp(-(np.linalg.norm(V - A([x, -46, 12 * q['th']]), axis=1) / 7) ** 2))
    C = B.SKIN + (A([1., .60, .42]) - B.SKIN) * warm[:, None]; C = C + (B.SKIN2 * .82 - C) * dark[:, None]; VV, FF, GG, CC = [V], [F], [G], [C]; n = len(V); K = 9
    for k, (pts, r) in enumerate(L):   # хумс: нимгэн ялтас, 9 гурвалжин
        t = pts[3] - pts[2]; t /= np.linalg.norm(t)
        if k < 4: up = np.cross(A([1., 0, 0]), t); up = up if up @ (pts[2] - (pts[1] + pts[3]) / 2) > 0 or form == 2 and up[2] > 0 else -up
        else: up = A([.55, 0, .8]) if form == 2 else A([.25, -.25, -1.])
        up = up - t * (up @ t); up /= np.linalg.norm(up); sd = np.cross(up, t); R = r[3]; a = np.arange(K) / K * 2 * np.pi; u = np.r_[0, np.cos(a) * .62] * R; v = np.r_[0, np.sin(a) * .70] * R; Q = pts[3] + t * R * .15 + np.outer(u, sd) + np.outer(v, t) + up * R * 1.6
        for _ in range(14): Q = Q - up * np.clip(field(Q, q, form, L)[0], -2, 2)[:, None] * .8
        Q = Q + up * np.r_[.9, np.full(K, .25)][:, None]; fc = A([[0, 1 + i, 1 + (i + 1) % K] for i in range(K)]); fc = fc if np.cross(Q[1] - Q[0], Q[2] - Q[0]) @ up > 0 else fc[:, ::-1]; g = up + np.outer(u / R, sd) * .7
        VV.append(Q); FF.append(fc + n); GG.append(g / np.linalg.norm(g, axis=1, keepdims=True)); CC.append(np.tile(NAIL, (K + 1, 1))); n += len(Q)
    return np.concatenate(VV), np.concatenate(FF), np.concatenate(GG), np.clip(np.concatenate(CC), 0, 1)
def hands(who, forms=(0, 1, 2)):
    """B.M-д handL0..2, handR0..2. forms: хэрэглэдэг хэлбэрүүд; бусад нь нэг гурвалжин (тоглоом нэрээр нь хайдаг)"""
    q = STYLE[who]; c, e, R = frame()
    for form in range(3):
        V, F, G, C = make(q, form if form in forms else forms[0])
        if form not in forms: F = F[:1]
        for S_, s in (('L', 1), ('R', -1)):
            m = A([s, 1, 1]); W = (c + e * q['off'] + V * q['s'] @ R) * m; N = G @ R * m; f = F if s * np.linalg.det(R) > 0 else F[:, ::-1]; n = len(W); b = np.zeros((n, 4), int); b[:, 0] = B.BI['hand' + S_]; w = np.zeros((n, 4)); w[:, 0] = 1
            B.M['hand%s%d' % (S_, form)] = [(W, N, np.c_[C, np.full(n, .8)], np.zeros((n, 2)) + B.WHITE, b, w, f, np.tile(A([min(1., q['s'] / 1e-3), 1.]), (n, 1)), N)]   # хүрээ нь гарынхаа хэмжээгээр нимгэн
