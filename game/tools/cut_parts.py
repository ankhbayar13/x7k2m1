#!/usr/bin/env python3
"""art/jangar_parts/*.png -> game/d2/parts/*.png. Саарал дэвсгэрийг арилгаж, хэсэг бүрийг тусад нь тайрна.
python3 game/tools/cut_parts.py   (numpy, scipy, pillow)"""
import numpy as np, os
from PIL import Image
from scipy import ndimage as nd
from concurrent.futures import ProcessPoolExecutor
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = R + '/game/d2/parts/'
# зураг бүр дээр хэсгүүд хэд дэх нь вэ
NAMES = 'tuft head torso fur ribbon tail neck pants skf skl skr btail belt slva slvb bra brb fist hopen grip sword lega legb wrapa wrapb boota bootb scab'.split()
IDX = {'front': [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,16,15,19,20,21,22,23,24,25,26,27,28,29],
 'side': [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,17,15,21,19,20,22,23,24,25,26,27,28,29],
 'threequarter': [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,21,20,19,23,24,22,25,26,27,28,29],
 'back': [0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,21,19,20,24,22,23,25,26,27,28,29]}
HILT = {'f': 160, 's': 172, 'q': 160, 'b': 176}
COLLAR = 'fsq'

def matte(im):
    bg = np.median(im[:6].reshape(-1, 3), 0); d = np.abs(im - bg).max(2); sat = im.max(2) - im.min(2)
    l, _ = nd.label((d < 14) & (sat < 10)); edge = set(np.unique(np.r_[l[0], l[-1], l[:, 0], l[:, -1]])) - {0}
    b = np.isin(l, list(edge))
    # үсний салаа, цагирагийн доторх жижиг саарал нүхнүүд
    for t, s in enumerate(nd.find_objects(l), 1):
        if t in edge: continue
        m = l[s] == t; n = m.sum()
        if 20 < n < 400 and np.abs(im[s][m].mean(0) - bg).max() < 4: b[s] |= m
    b = nd.binary_dilation(b, iterations=8, mask=(d < 34) & (sat < 14)) | b
    lum = im.mean(2); lb = bg.mean(); dist = nd.distance_transform_edt(~b)
    # хүрээний хамгийн бараан өнгө = жинхэнэ өнгө; завсрын пикселийн тунгалгийг түүгээр бодно
    y, x = np.mgrid[-3:4, -3:4]; fp = x * x + y * y <= 10
    F = nd.minimum_filter(lum, footprint=fp); a = np.clip((lb - lum) / np.maximum(lb - F, 25), 0, 1)
    a = np.where(b, 0, np.where(dist > 3, 1, a)); core = (a > .97)
    i = nd.distance_transform_edt(~core, return_distances=False, return_indices=True)
    return np.dstack([im[i[0], i[1]], a * 255]).round().astype('uint8'), b

def run(v):
    im = np.asarray(Image.open(f'{R}/art/jangar_parts/jangar_{v}.png').convert('RGB')).astype(float)
    # хэсгүүдийн дугаарлалт энэ маскаар тогтоно
    bg0 = np.median(np.r_[im[:6].reshape(-1, 3), im[-6:].reshape(-1, 3)], 0); d = np.abs(im - bg0).max(2)
    l, _ = nd.label((d < 14) & (im.max(2) - im.min(2) < 10)); e = set(np.unique(np.r_[l[0], l[-1], l[:, 0], l[:, -1]])) - {0}
    fg = nd.binary_dilation(nd.binary_opening(~np.isin(l, list(e))))
    l, _ = nd.label(fg); full, _ = matte(im); L = []
    for i, s in enumerate(nd.find_objects(l), 1):
        if (l[s] == i).sum() >= 900: L.append((i, s))
    k = {'front': 'f', 'side': 's', 'threequarter': 'q', 'back': 'b'}[v]
    for n, j in zip(NAMES, IDX[v]):
        i, s = L[j]; p = full[s].copy(); p[l[s] != i, 3] = 0
        if n == 'head' and k == 'f': y, x = np.mgrid[:p.shape[0], :p.shape[1]]; p[(y > 262) & (np.abs(x - 150) > 44), 3] = 0
        if n == 'torso' and k in COLLAR:  # захны дотор тал: хүзүү голд нь орно
            c = p[..., :3].astype(int); m = (c.max(2) < 85) & (p[..., 3] > 120) & (np.arange(p.shape[0])[:, None] < 110)
            q, _ = nd.label(nd.binary_opening(m)); m = nd.binary_dilation(q == np.bincount(q.ravel())[1:].argmax() + 1)
            c = p.copy(); c[~nd.binary_dilation(m, iterations=4), 3] = 0; Image.fromarray(c).save(OUT + k + '_collar.png', optimize=True); p[m, 3] = 0
        if n == 'sword': Image.fromarray(p[:, :HILT[k]]).save(OUT + k + '_hilt.png', optimize=True)
        Image.fromarray(p).save(f'{OUT}{k}_{n}.png', optimize=True)
    return v

if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    with ProcessPoolExecutor(4) as e: print(list(e.map(run, IDX)))
