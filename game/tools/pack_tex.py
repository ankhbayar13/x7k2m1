"""Дүрийн будаг, өвсөн хээ, хөргийг нэг зурагт (game/env/tex.png) нийлүүлнэ.
iPhone-ы хөтөч дээр mipmap-тай тусдаа зургууд хар гарсан тул: нэг л RGBA зураг, mipmap-гүй; жижигрүүлсэн хувилбаруудыг нь дотор нь өөрсдөө тавьж, шэйдэр өөрөө сонгоно (game/tex.gd).
Байрлал: атлас 1024 (0,0), 512 (1024,0), 256 (1024,512), 128 (1280,512); өвс 508+2+2 (1536,0), 252+2+2 (1536,512); хөрөг 160 (1300,700); цагаан шалгах цэг 64 (1030,800); хувцасны зураг 126 (ITEM_AT, game/tex.gd ITEMS-тэй ижил)"""
import os
import numpy as np
from PIL import Image
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); a = Image.open(G + '/d3/atlas.png').convert('RGB'); g = Image.open(G + '/env/grass.png').convert('L'); f = Image.open(G + '/env/face.png').convert('RGBA')
T = np.zeros((1024, 2048, 4), 'uint8'); T[..., 3] = 255; T[800:864, 1030:1094] = 255
for n, x, y in [(1024, 0, 0), (512, 1024, 0), (256, 1024, 512), (128, 1280, 512)]: T[y:y + n, x:x + n, :3] = np.asarray(a.resize((n, n), Image.BOX))
for n, x, y in [(508, 1536, 0), (252, 1536, 512)]: T[y:y + n + 4, x:x + n + 4, :3] = np.pad(np.asarray(g.resize((n, n), Image.LANCZOS)), 2, 'wrap')[..., None]
T[700:860, 1300:1460] = np.asarray(f)
it = np.asarray(Image.open(G + '/env/items.png').convert('RGBA'))
ITEM_AT = [(1538 + i % 4 * 127, 769 + i // 4 * 127) for i in range(8)] + [(1102, 772), (1793, 512), (1920, 512), (1793, 640), (1920, 640), (1102, 898), (1300, 866), (1409, 512)]   # tex.gd MORE
for i, (x, y) in enumerate(ITEM_AT[:it.shape[1] // 126]): T[y:y + 126, x:x + 126] = it[:, i * 126:i * 126 + 126]
Image.fromarray(T).save(G + '/env/tex.png', optimize=True); print('tex.png', os.path.getsize(G + '/env/tex.png'))
