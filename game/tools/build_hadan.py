#!/usr/bin/env python3
"""Оньсого 5-8-ын хадан дээрх алтан монгол бичиг -> env/hadan.bin (зураг), env/hadan.json.bin (байр), env/hadan.glb (хөшөө хад had, шагайн хаалганы цаад хад had2). hadan.gd хэрэглэнэ.
python3 game/tools/build_hadan.py bulga-st.ttf   (Bulga, OFL: web/bichig-OFL.txt; fonttools, uharfbuzz, numpy, scipy, pillow, scikit-image), дараа нь godot --headless --import
Зураг (webp, mipmap-гүй RGBA): R = үсгийн захаас хэдий хол (128 зах, их нь дотор тал), G = бичигдэх дараалал 0..1 (багана дагуу дээрээс доош, багана зүүнээс баруун тийш), B = алтны толбо.
Үгийн бичлэгийг толиор шалгасан (/mnt/project-files/jangar/mongol_bichig, gege-toli): үг засвал эндээс засна. Бичиг уншдаг хүн шалгаагүй."""
import sys, os, io, json
H = os.path.dirname(os.path.abspath(__file__)) + "/"; sys.path.insert(0, H)
import numpy as np, uharfbuzz as hb
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as nd
from fontTools.ttLib import TTFont
N_, V_ = "\u202f", "\u180e"   # залгаврын зай, салангид а/э-ийн зай
# оньсого бүр: [кирилл хоёр мөр (хадмал), баганууд (үг хоорондоо зайтай), хоёр дахь мөрийн эхлэх багана, өргөн, өндөр (м)]
LINES = [
    [["Ганц үрийг газарт суулгав,", "Газар дүүрэн ой ургав."], ["ᠭᠠᠭᠴᠠ ᠦᠷ%sᠡ%sᠶᠢ" % (V_, N_), "ᠭᠠᠵᠠᠷ%sᠲᠤ ᠰᠠᠭᠤᠯᠭᠠᠪᠠ᠂" % N_, "ᠭᠠᠵᠠᠷ ᠳᠦᠭᠦᠷᠡᠩ", "ᠣᠢ ᠤᠷᠭᠤᠪᠠ᠃"], 2, 1.50, 1.62],
    [["Өлссөн хүнд жимсээ өгөв,", "Өөрөө сүүдэрт нь суув."], ["ᠥᠯᠦᠰᠦᠭᠰᠡᠨ", "ᠬᠦᠮᠦᠨ%sᠳᠦ" % N_, "ᠵᠢᠮᠢᠰ%sᠢᠶᠡᠨ" % N_, "ᠥᠭᠪᠡ᠂", "ᠥᠪᠡᠷ%sᠢᠶᠡᠨ" % N_, "ᠰᠡᠭᠦᠳᠡᠷ%sᠲᠦ%sᠨᠢ" % (N_, N_), "ᠰᠠᠭᠤᠪᠠ᠃"], 4, 1.84, .92],
    [["Бяцхан хүүгийн унагасныг", "Буцааж өгсөн том гар."], ["ᠪᠢᠴᠢᠬᠠᠨ ᠬᠦᠦ%sᠶᠢᠨ" % N_, "ᠤᠨᠠᠭᠠᠭᠰᠠᠨ%sᠢ" % N_, "ᠪᠤᠴᠠᠭᠠᠵᠤ ᠥᠭᠭᠦᠭᠰᠡᠨ", "ᠲᠣᠮᠤ ᠭᠠᠷ᠃"], 2, 1.50, 1.62],
    [["Айж зугтаагүй нэгэн эх", "Аялан исгэрч амраав."], ["ᠠᠶᠤᠵᠤ", "ᠵᠢᠭᠤᠲᠠᠭ%sᠠ ᠦᠭᠡᠢ" % V_, "ᠨᠢᠭᠡᠨ ᠡᠬᠡ", "ᠠᠶᠠᠯᠠᠨ ᠢᠰᠬᠡᠷᠴᠦ", "ᠠᠮᠠᠷᠠᠭᠠᠪᠠ᠃"], 3, 1.50, 1.62]]
CELL = 512; SS = 4; SOFT = 30; GAP = .32; PITCH = 1.24; EDGE = .11   # нэг оньсогын зургийн тал, нягтруулга, захын зөөлрөл (цэг), үг хоорондын зай, баганы алхам (үсгийн хэмжээгээр), захын зай (м)

def main(ttf):
    f = hb.Font(hb.Face(hb.Blob.from_file_path(ttf))); up = f.face.upem; t = TTFont(ttf); order = t.getGlyphOrder()
    def shape(s):
        b = hb.Buffer(); b.add_str(s); b.direction = "ltr"; b.script = "Mong"; b.language = "mn"; hb.shape(f, b)
        assert all(i.codepoint for i in b.glyph_infos) and not any(p.x_offset or p.y_offset for p in b.glyph_positions), s
        return "".join(chr(0xE000 + i.codepoint) for i, p in zip(b.glyph_infos, b.glyph_positions) if p.x_advance), sum(p.x_advance for p in b.glyph_positions) / up
    t["cmap"].tables = [q for q in t["cmap"].tables if q.platformID == 3 and q.platEncID == 1][:1]; t["cmap"].tables[0].cmap = {0xE000 + i: n for i, n in enumerate(order) if 0xE000 + i < 0xF900}
    for k in ("GSUB", "GPOS", "GDEF"):
        if k in t: del t[k]
    b = io.BytesIO(); t.save(b); face = lambda px: ImageFont.truetype(io.BytesIO(b.getvalue()), px, layout_engine=ImageFont.Layout.BASIC)
    r = np.random.RandomState(7); out = np.zeros((CELL * 2, CELL * 2, 4), "uint8"); out[..., 3] = 255; J = []
    leaf = sum(nd.zoom(r.rand(n + 1, n + 1), CELL * 2 / n, order=1, grid_mode=False)[:CELL * 2, :CELL * 2] * k for n, k in ((14, .3), (50, .3), (160, .4))); out[..., 2] = (np.clip((leaf - .5) * 1.6 + .5, 0, 1) * 15).round() * 17
    for n, (ru, C, second, W, HT) in enumerate(LINES):
        L = [[shape(w) for w in c.split(" ")] for c in C]; tall = [sum(w[1] for w in c) + GAP * (len(c) - 1) for c in L]
        ex = .42 if second else 0; em = min((HT - 2 * EDGE) / max(tall), (W - 2 * EDGE) / ((len(C) - 1) * PITCH + ex + 1.0)); S = CELL / max(W, HT); k = S * SS   # k: нэг метр хэдэн цэг (нягт зурагт)
        px = int(round(em * k)); em = px / k; F = face(px); w, h = int(round(W * k)), int(round(HT * k)); ink = Image.new("L", (w, h)); own = Image.new("L", (w, h)); wide = ((len(C) - 1) * PITCH + ex) * em; top = (HT - max(tall) * em) / 2
        x = [(W - wide) / 2 + (i * PITCH + (ex if i >= second else 0)) * em for i in range(len(C))]; total = sum(tall) + .6 * (len(C) - 1); at = 0.; col = []
        for i, c in enumerate(L):
            y = 0.
            for s, l in c:
                g = Image.new("L", (int(l * px) + px * 2, px * 3)); ImageDraw.Draw(g).text((px, int(px * 1.5)), s, font=F, fill=255, anchor="ls"); g = g.rotate(-90, expand=True)   # мөрийг 90 хэм эргүүлнэ: суурь шугам нь босоо тэнхлэг
                o = (int(x[i] * k) - g.width + int(px * 1.5), int((top + y * em) * k) - px); ink.paste(255, o, g); own.paste(i + 1, o, g.point(lambda v: 255 * (v > 90))); y += l + GAP
            col.append([at / total, (at + tall[i]) / total, x[i], tall[i] * em]); at += tall[i] + .6
        a = np.asarray(ink) > 127; X = np.nonzero(a.any(0))[0]; Y = np.nonzero(a.any(1))[0]; dx = int(round((w - 1 - X[-1] - X[0]) / 2)); dy = int(round((h - 1 - Y[-1] - Y[0]) / 2)); a = np.roll(a, (dy, dx), (0, 1)); own = np.roll(np.asarray(own), (dy, dx), (0, 1)); cx = [q + dx / k for q in x]   # голлуулна
        assert X[0] + dx >= 0 and min(X[0] + dx, Y[0] + dy) > SS * 4, ("захад тулсан", n)
        d = nd.distance_transform_edt(a) - nd.distance_transform_edt(~a); w1, h1 = w // SS, h // SS; d = d[:h1 * SS, :w1 * SS].reshape(h1, SS, w1, SS).mean((1, 3)) / SS
        yy, xx = np.mgrid[:h1, :w1] / S; mid = [(nz[0] + nz[-1]) / 2 / k for i in range(len(C)) for nz in [np.nonzero(a[:, max(0, int((cx[i] - .5 * PITCH * em) * k)):int((cx[i] + .5 * PITCH * em) * k)].any(0))[0] + max(0, int((cx[i] - .5 * PITCH * em) * k))]]
        j = nd.distance_transform_edt(own == 0, return_distances=False, return_indices=True); i = own[j[0], j[1]][:h1 * SS, :w1 * SS][SS // 2::SS, SS // 2::SS].astype(int) - 1; q = np.array(col)[i]; o = q[..., 0] + (q[..., 1] - q[..., 0]) * np.clip((yy - (top + dy / k)) / q[..., 3], 0, 1)
        u, v = n % 2 * CELL, n // 2 * CELL; out[v:v + h1, u:u + w1, 0] = np.clip(128 + d / SOFT * 127, 0, 255); out[v:v + h1, u:u + w1, 1] = np.clip(o * 255, 0, 255)
        J.append({"ru": ru, "rect": [u, v, w1, h1], "size": [W, HT], "second": col[second][0], "pen": [[round(z, 4) for z in (c[0], c[1], mid[j] - W / 2, HT / 2 - top - dy / k, c[3])] for j, c in enumerate(col)]}); print(n, "em %.3f м" % em, w1, h1, [round(z, 2) for z in tall])
    Image.fromarray(out).save(H + "../env/hadan.bin", "WEBP", lossless=True, quality=100, exact=True); json.dump(J, open(H + "../env/hadan.json.bin", "w", encoding="utf8"), ensure_ascii=False, separators=(",", ":")); print("hadan.bin", os.path.getsize(H + "../env/hadan.bin"))

def rock():
    """had: бичээстэй хөшөө хад (урд нүүр z = .05, бичгийн төв y = .96); had2: шагайн хаалганы цаад ханын хад (төв y = .62)"""
    from heseg import E, A, rgb, mix
    from build_foes import ell, body, solid, smooth
    E.M.clear(); r_ = np.random.RandomState(3); lo, hi, mo = rgb(84, 84, 92), rgb(150, 150, 156), rgb(84, 120, 60)
    def wob(a, b): return .5 * np.sin(a * 3.1 + 1.3 * np.sin(b * 2.3)) + .3 * np.sin(a * 7.3 + b * 5.1 + 2.) + .2 * np.sin(a * 13.7 - b * 4.7)
    def face(hx, y0, y1, amp, hz=.19, zc=-.14):   # хавтгай урд нүүртэй, тэгш бус захтай хад
        def f(p):
            x, y, z = p[..., 0], p[..., 1], p[..., 2]; c = (y0 + y1) / 2; hy = (y1 - y0) / 2; s = wob(y * 1.6 + np.sign(x) * 2., z * 3.) * amp; t = wob(x * 1.7 + 4., z * 3. + 1.) * amp; q = np.abs(z - zc) - hz
            dx = np.abs(x) - hx + s + .05 * (y - c); dy = np.abs(y - c) - hy + t; e = np.stack([dx, dy, q], -1) + .07; return np.linalg.norm(np.maximum(e, 0), axis=-1) + np.minimum(e.max(-1), 0) - .07
        return f
    def col(V, N):
        up = smooth(N[:, 1], .1, .9)[:, None]; fr = smooth(N[:, 2], .75, .97)[:, None]; c = mix(mix(rgb(96, 98, 112), hi, up), lo, fr)
        c = c * (1 + .10 * wob(V[:, 0] * 2.6, V[:, 1] * 2.9) + .07 * wob(V[:, 1] * 7, V[:, 0] * 9 + V[:, 2] * 6) + r_.uniform(-.05, .05, len(V)))[:, None]
        m = (smooth(N[:, 1] + .3 * wob(V[:, 0] * 5, V[:, 2] * 7), .55, .95) + .8 * (1 - smooth(V[:, 1] + .10 * wob(V[:, 0] * 4, V[:, 2] * 3), .04, .22)) * (1 - .55 * fr[:, 0])).clip(0, .9)[:, None]; return c * (1 - m) + mo * (1 + .18 * wob(V[:, 0] * 11, V[:, 1] * 9))[:, None] * m
    solid("had", body([(face(.90, -.12, 1.86, .055), 0, 1), (ell((-.52, .02, -.08), (.62, .17, .36)), .08, 1), (ell((.58, .0, -.10), (.55, .20, .33)), .08, 1)]), (-1.26, -.28, -.56), (1.26, 2.02, .36), .045, col)
    solid("had2", face(.99, -.14, 1.20, .022, .10, -.05), (-1.1, -.24, -.22), (1.1, 1.3, .12), .045, col)
    print({k: sum(len(w[3]) for w in v) for k, v in E.M.items()}); E.write(E.OUT + "hadan.glb")
if __name__ == "__main__":
    if sys.argv[1] != "had": main(sys.argv[1])
    rock()
