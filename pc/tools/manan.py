# Хар манангийн шуугиан (haar.gd): дахин давтагдах 512x512. R бөөн манан, G сэмжин, B том долгио.   python3 manan.py ../proj/pc/tex/manan.png
import sys, numpy as np
from PIL import Image
N = 512; fx = np.fft.fftfreq(N) * N; X, Y = np.meshgrid(fx, fx); F = np.hypot(X, Y)
def noise(seed, p, lo, hi):   # чадал ~ 1/f^p, давтамж lo..hi: ирмэггүй давтагдана
    r = np.random.default_rng(seed); s = np.fft.fft2(r.standard_normal((N, N))); w = np.where((F >= lo) & (F <= hi), 1 / np.maximum(F, 1) ** p, 0); a = np.real(np.fft.ifft2(s * w)); a -= a.mean(); return a / a.std()
def eq(a): r = np.argsort(np.argsort(a.ravel())).reshape(a.shape) / (N * N - 1); return r   # жигд тархалт: босго нь талбайн хувьтай тэнцэнэ
a = noise(1, 2.5, 2, 48); b = noise(2, 2.4, 2, 48)
i, j = np.mgrid[0:N, 0:N]; w1, w2 = noise(5, 2.2, 1, 10) * 22, noise(6, 2.2, 1, 10) * 22   # эргүүлэг: хэлбэрийг нь муруйлгана
warp = lambda m: m[(i + w1).astype(int) % N, (j + w2).astype(int) % N]
R = eq(warp(a) * .8 + np.abs(warp(b)) * -.40); G = eq(warp(noise(3, 2.1, 4, 70))); B = eq(noise(4, 2.0, 1, 12))
from numpy import dstack
Image.fromarray((dstack([R, G, B]) * 255).astype(np.uint8)).save(sys.argv[1], optimize=True)
