#!/usr/bin/env python3
"""Харьцуулах зураг: compare.py 2D.png 3D.png гаралтын_хавтас (shot2d.gd, shot3d.gd-ийн 4 талын зураг)"""
import sys, os
from PIL import Image, ImageDraw, ImageFont
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); a2, a3, out = sys.argv[1:4]
F = lambda s: ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', s); BG = (92, 110, 100)
def view(f, i):
    im = Image.open(f).convert('RGBA'); w = im.width // 4; im = im.crop((i * w, 0, (i + 1) * w, im.height)); c = Image.new('RGBA', im.size, BG + (255,)); c.alpha_composite(im); return c.convert('RGB')
def text(d, x, y, s, z): d.text((x, y), s, font=F(z), fill='white', anchor='mm', stroke_width=5, stroke_fill=(26, 18, 18))
ref = Image.open(R + '/art/reference/concept_pixel_jangar_munkh.png').convert('RGB')
# 1: эх зураг, 2D, 3D
W, H = 700, 1100; o = Image.new('RGB', (W * 3, H), BG); d = ImageDraw.Draw(o)
r = ref.crop((465, 100, 609, 338)); r = r.resize((int(r.width * 880 / r.height * 1.02), 898), Image.LANCZOS); o.paste((17, 17, 27), (0, 0, W, H)); o.paste(r, ((W - r.width) // 2, 165))
for i, f in ((1, a2), (2, a3)): v = view(f, 1); v = v.resize((int(v.width * 1000 / v.height), 1000), Image.LANCZOS); o.paste(v.crop(((v.width - W) // 2, 0, (v.width + W) // 2, 1000)), (i * W, 95))
for i, s in enumerate(['Эх зураг', '2D', '3D']): text(d, W * i + W // 2, 60, s, 60)
o.save(out + '/1_eh_2d_3d.png')
# 2: дөрвөн тал
w, h = 520, 700; o = Image.new('RGB', (w * 4, h * 2 + 90), BG); d = ImageDraw.Draw(o)
for j, f in enumerate((a2, a3)):
    for i in range(4): v = view(f, i); v = v.resize((int(v.width * h / v.height), h), Image.LANCZOS); o.paste(v.crop((max(0, (v.width - w) // 2), 0, max(0, (v.width - w) // 2) + w, h)) if v.width >= w else v, (i * w, 90 + j * h))
    text(d, 62, 90 + j * h + 60, ['2D', '3D'][j], 60)
for i, s in enumerate(['Урд', 'Хагас', 'Хажуу', 'Ард']): text(d, w * i + w // 2, 48, s, 46)
o.save(out + '/2_dorvon_tal.png')
