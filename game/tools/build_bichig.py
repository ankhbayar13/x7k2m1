# Ярианы монгол бичиг: tools/bichig.tsv (кирилл мөр <TAB> монгол бичиг) -> env/bichig.bin (өгүүлбэр -> дүрсний мөр), env/bichigf.bin (фонт).
# python3 tools/build_bichig.py bulga-st.ttf      (Bulga, OFL: web/bichig-OFL.txt; fonttools, uharfbuzz хэрэгтэй)
# Үсгийн эхэн, дунд, адаг, залгаврын хэлбэрийг ЭНД HarfBuzz-аар сонгож, дүрс бүрийг нэг тэмдэгт (U+E000..) болгоно. Тиймээс тоглоом дотор ямар ч хэлбэржүүлэлт хийхгүй, утас компьютер дээр ижил гарна.
# Үг хооронд зай; залгавар үгэндээ наалдсан. ! ? болон тоо ердийн фонтоор босоо зурагдана (uge.gd columns). Хүснэгт, эх сурвалж: төслийн mongol_bichig/ хавтас.
import sys, re, json, os, io
import uharfbuzz as hb
from fontTools.ttLib import TTFont
from fontTools import subset
H = os.path.dirname(os.path.abspath(__file__)) + "/"; F = sys.argv[1]
hf = hb.Font(hb.Face(hb.Blob.from_file_path(F))); ids = {}
def shape(s):
    b = hb.Buffer(); b.add_str(s); b.direction = "ltr"; b.script = "Mong"; b.language = "mn"; hb.shape(hf, b); o = ""
    for i, p in zip(b.glyph_infos, b.glyph_positions):
        assert i.codepoint and not p.x_offset and not p.y_offset and p.x_advance == hf.get_glyph_h_advance(i.codepoint), s
        if p.x_advance: o += chr(0xE000 + ids.setdefault(i.codepoint, len(ids)))
    return o
def word(u): return "".join(q if re.match(r"[!?]|%d", q) else shape(q) for q in re.split(r"([!?]|%d)", u) if q)
CUT = re.compile(r"(?<=[.!?…»]) (?=[А-ЯӨҮЁ…«%])")   # uge.gd sentences() яг ингэж хуваана
M = {}
for l in open(H + "bichig.tsv", encoding="utf8"):
    c, m = l.rstrip("\n").split("\t"); C = CUT.split(c); P = m.split("\x1f")   # \x1f: өгүүлбэрийн зааг; assert len(P) == len(C), c
    for a, b in zip(C, P):
        s = " ".join(word(u) for u in b.strip().split(" ")); assert M.get(a, s) == s, "хоёр өөр бичлэг: " + a; M[a] = s
json.dump(M, open(H + "../env/bichig.bin", "w", encoding="utf8"), ensure_ascii=False, separators=(",", ":"))
f = TTFont(F); order = f.getGlyphOrder(); o = subset.Options(); o.layout_features = []; o.hinting = False; o.notdef_outline = True; o.name_IDs = [0, 13, 14]
f["cmap"].tables = [t for t in f["cmap"].tables if t.platformID == 3 and t.platEncID == 1][:1]; f["cmap"].tables[0].cmap = {0xE000 + n: order[g] for g, n in ids.items()}
for t in ("GSUB", "GPOS", "GDEF", "vhea", "vmtx", "DSIG"):
    if t in f: del f[t]
s = subset.Subsetter(o); s.populate(unicodes=[0xE000 + n for n in ids.values()]); s.subset(f)
for n, v in ((1, "Jangar Bichig"), (2, "Regular"), (4, "Jangar Bichig"), (6, "JangarBichig")): f["name"].setName(v, n, 3, 1, 0x409)   # өөрчилсөн фонт өөр нэртэй байна
f.save(H + "../env/bichigf.bin")
print(len(M), "өгүүлбэр,", len(ids), "дүрс,", os.path.getsize(H + "../env/bichig.bin"), os.path.getsize(H + "../env/bichigf.bin"), "байт")
