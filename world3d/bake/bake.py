# Дэлхийн газрын зургийн өгөгдлийг бэлтгэнэ: өндөр, өнгө, хил, ой, нуур, гол.
# Эх үүсвэр: Natural Earth (public domain), three-globe earth-topology.png (өндрийн зураг).
import json, sys, gzip, os, numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
sys.path.insert(0, os.path.dirname(__file__))
from geo_map import *

SRC = sys.argv[1]; OUT = sys.argv[2]; WORLDJS = sys.argv[3]
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(7)
C = load_countries(WORLDJS)
G = GeoMap(C, 0.05)

HW, HH = 1024, 601            # өндрийн тор (оройн цэг)
CW, CH = 2048, 1202           # өнгөний зураг
def grid(w, h, centers):
    if centers:
        xs = X0 + (np.arange(w) + 0.5) * (X1 - X0) / w; ys = Y0 + (np.arange(h) + 0.5) * (Y1 - Y0) / h
    else:
        xs = np.linspace(X0, X1, w); ys = np.linspace(Y0, Y1, h)
    return np.meshgrid(xs, ys)
UNIT_H = (X1 - X0) / (HW - 1)

# ---------- lon/lat раструуд ----------
LON0, LON1, LAT0, LAT1, RES = -40.0, 175.0, -15.0, 88.0, 0.04
RW, RH = int((LON1 - LON0) / RES), int((LAT1 - LAT0) / RES)
def ll2r(lon, lat): return ((lon - LON0) / RES, (LAT1 - lat) / RES)
def polys(geom):
    if geom['type'] == 'Polygon': return [geom['coordinates']]
    if geom['type'] == 'MultiPolygon': return geom['coordinates']
    return []
def raster_polys(features, value_fn):
    im = Image.new('L', (RW, RH), 0); dr = ImageDraw.Draw(im)
    for i, f in enumerate(features):
        v = value_fn(i, f)
        if not v: continue
        for p in polys(f['geometry']):
            for k, ring in enumerate(p):
                pts = [ll2r(x, y) for x, y in ring]
                if len(pts) > 2: dr.polygon(pts, fill=(v if k == 0 else 0))
    return np.array(im)
land_f = json.load(open(f'{SRC}/ne_land.json'))['features']
landR = raster_polys(land_f, lambda i, f: 255).astype(np.float32) / 255
lake_f = [f for f in json.load(open(f'{SRC}/ne_lakes.json'))['features']]
def lake_ok(f):
    b = np.array([pt for p in polys(f['geometry']) for pt in p[0]])
    lon, lat = b[:, 0].mean(), b[:, 1].mean()
    area = np.ptp(b[:, 0]) * np.ptp(b[:, 1])
    nm = f['properties'].get('name') or ''
    if any(k in nm for k in ('Reservoir', 'Nasser', 'Volta', 'IJssel', 'Kyoga', 'Albert', 'Turkana')): return False
    return LON0 < lon < LON1 and 0 < lat < 80 and area > 0.35
lake_f = [f for f in lake_f if lake_ok(f)][:250]
lakeR = raster_polys(lake_f, lambda i, f: i + 1)
print('lakes', len(lake_f), [f['properties'].get('name') for f in lake_f][:60])

def sample(R, lon, lat, order=1):
    c, r = ll2r(lon, lat)
    return nd.map_coordinates(R, [r, c], order=order, mode='nearest')

# ---------- өндрийн зураг ----------
topo = np.array(Image.open(f'{SRC}/dl/topo.png').convert('L')).astype(np.float32)
TW, TH = topo.shape[1], topo.shape[0]
topo = nd.gaussian_filter(topo, 0.6)
def topo_at(lon, lat):
    return nd.map_coordinates(topo, [(90 - lat) / 180 * TH - 0.5, (lon + 180) / 360 * TW - 0.5], order=3, mode='nearest')

# ---------- noise ----------
def fbm(w, h, base, octs, gain=0.5, seed=1, ridged=False):
    r = np.random.default_rng(seed); out = np.zeros((h, w), np.float32); amp = 1; tot = 0
    for o in range(octs):
        f = base * 2 ** o
        gw, gh = int(w / f) + 4, int(h / f) + 4
        g = r.standard_normal((gh, gw)).astype(np.float32)
        yy = np.arange(h) / f + 1; xx = np.arange(w) / f + 1
        n = nd.map_coordinates(g, np.meshgrid(yy, xx, indexing='ij'), order=3, mode='wrap')
        n = n / 0.6
        if ridged: n = (1 - np.minimum(np.abs(n), 1)) ** 2
        out += amp * n; tot += amp; amp *= gain
    return out / tot

# ===== Өндөр (HW x HH тор) =====
GX, GY = grid(HW, HH, False)
LL = G.to_ll(np.stack([GX, GY], -1)); LON, LAT = LL[..., 0], LL[..., 1]
land = sample(landR, LON, LAT)
lakeid = sample(lakeR.astype(np.float32), LON, LAT, order=0).astype(np.int32)
# эргийн шугамыг жаахан "амьд" болгоно
cn = fbm(HW, HH, 6, 3, seed=11)
landb = (land + 0.12 * cn) > 0.5
landb = nd.binary_opening(landb, iterations=1) | (land > 0.85)
dl = nd.distance_transform_edt(landb) * UNIT_H        # эргээс хуурай газар руу
ds = nd.distance_transform_edt(~landb) * UNIT_H       # эргээс далай руу
ekm = np.clip(topo_at(LON, LAT) / 255.0, 0, 1) * 6.2   # ойролцоогоор км
ekm = nd.gaussian_filter(ekm, 0.8)
hills = fbm(HW, HH, 10, 5, seed=3)
ridge = fbm(HW, HH, 7, 5, gain=0.5, seed=5, ridged=True)
warp = fbm(HW, HH, 20, 3, seed=6)
ridge = 0.6 * ridge + 0.4 * nd.map_coordinates(ridge, [np.clip(np.arange(HH)[:, None] + 9 * warp, 0, HH - 1), np.clip(np.arange(HW)[None, :] + 9 * fbm(HW, HH, 20, 3, seed=8), 0, HW - 1)], order=1)
mtn = np.clip((ekm - 0.35) / 2.0, 0, 1)
base = 5 + 58 * ekm ** 0.92
hland = base * (1 + 0.4 * mtn * (ridge - 0.4)) + 5 * hills + 45 * mtn ** 1.3 * ridge
hland = np.maximum(hland, 2.0) * np.clip(dl / 45 + 0.25, 0, 1) + 1.2
hsea = -(3 + np.minimum(ds * 0.11, 70) + 4 * np.clip(hills, -1, 1) * np.clip(ds / 200, 0, 1))
H = np.where(landb, hland, hsea).astype(np.float32)

# ---- голууд ----
RIV = {'Danube':3,'Donau':3,'Volga':4,'Kama':2,'Dnipro':3,'Dnepre':3,'Don':2.5,'Dniester':1.5,'Vistula':2,'Oder':1.5,'Elbe':1.5,
 'Rhine':2,'Rhein':2,'Rhin':2,'Seine':1.3,'Loire':1.3,'Rhône':1.3,'Po':1.5,'Ebro':1.3,'Tajo':1.3,'Tejo':1.3,'Duero':1.3,'Thames':1,
 'Daugava':1.3,'Neva':1.5,'Severnaya Dvina':2,'Sukhona':1.2,'Ural':2,'Tigris':2,'Dicle':2,'Euphrates':2.2,'Al Furat':2.2,'Firat':2.2,
 'Shatt al Arab':2.5,'Nile':3,'Rosetta Branch':2,'Damietta Branch':2,'El Bahr el Abyad':2.5,'El Bahr el Azraq':2,'Atbara':1.3,
 'Niger':2.5,'Sénégal':2,'Chari':1.8,'Indus':3,'Sutlej':1.6,'Chenab':1.5,'Ganges':3,'Yamuna':1.6,'Brahmaputra':3,'Dihang':2.4,
 'Yarlung':2,'Narmada':1.5,'Godävari':1.6,'Krishna':1.6,'Amu  Darya':2.5,'Panj':1.6,'Syr Darya':2.2,'Naryn':1.4,'Helmand':1.4,
 'Tarim':1.8,'Yarkant':1.4,'Irtysh':2.5,'Ertis':2.5,'Ertix':2,'Ob':3,'Tobol':1.6,'Yenisey':3,'Verkhniy Yenisey':2,'Kyzyl-Khem':1.5,
 'Angara':2.5,'Selenge (Selenga)':2.2,'Ideriyn':1.4,'Amur':3,'Heilong Jiang':3,'Argun’':1.8,'Hailar':1.4,'Songhua':2,'Liao':1.6,
 'Xiliao':1.3,'Huang':3,'Chang Jiang':3.5,'Yangtze':3.5,'Jinsha':2.2,'Tongtian':1.6,'Xi':2,'Hong':2,'Mekong':3,'Lancang':2.2,
 'Salween':2.2,'Nu':2,'Ayeyarwady':2.8,'Irrawaddy Delta':2.5,'Pechora':2,'Kemijoki':1.3,'Glomma':1.2,'Dalälven':1.2,'Han':1.5,'Mahäna Nadï':1.6}
EXTRA = {  # Монголын голууд (NE-д байхгүй)
 'Хэрлэн': (2.0, [(108.6,48.7),(108.4,48.1),(109.3,47.4),(110.6,47.2),(111.9,47.5),(113.4,47.9),(114.9,48.1),(116.3,48.4),(117.3,48.9)]),
 'Онон': (1.8, [(108.9,49.0),(110.0,49.3),(111.3,49.4),(112.5,50.0),(113.8,50.3),(115.4,50.8),(116.8,51.6),(118.6,52.6),(120.6,53.2)]),
 'Туул': (1.6, [(108.2,48.2),(107.4,47.9),(106.9,47.9),(105.9,47.5),(104.9,47.8),(104.4,48.6),(104.3,49.0)]),
 'Орхон': (2.0, [(101.8,46.8),(102.6,47.3),(103.4,48.1),(104.3,49.0),(105.3,49.7),(106.1,50.2)]),
}
rf = json.load(open(f'{SRC}/ne_rivers.json'))['features']
rivers = []
def lines(geom):
    if geom['type'] == 'LineString': return [geom['coordinates']]
    if geom['type'] == 'MultiLineString': return geom['coordinates']
    return []
for f in rf:
    nm = f['properties'].get('name')
    if nm in RIV:
        for ln in lines(f['geometry']):
            ln = [p for p in ln if LON0 < p[0] < 160 and 5 < p[1] < 80]
            if len(ln) > 1: rivers.append((nm, RIV[nm], ln))
for nm, (w, ln) in EXTRA.items(): rivers.append((nm, w, ln))
riv_out = []
for nm, w, ln in rivers:
    ll = np.array(ln, float)
    # нягтруулна
    seg = [ll[0]]
    for a, b in zip(ll[:-1], ll[1:]):
        n = max(1, int(np.hypot(*(b - a)) / 0.12))
        for t in range(1, n + 1): seg.append(a + (b - a) * t / n)
    ll = np.array(seg)
    g = G.to_game(ll)
    ok = (g[:, 0] > X0) & (g[:, 0] < X1) & (g[:, 1] > Y0) & (g[:, 1] < Y1)
    g = g[ok]
    if len(g) < 3: continue
    riv_out.append({'n': nm, 'w': w, 'p': np.round(g, 1).flatten().tolist()})
# голын сувгийг газарт сийлнэ
rim = Image.new('F', (HW, HH), 0); rd = ImageDraw.Draw(rim)
def to_h(px, py): return ((px - X0) / UNIT_H, (py - Y0) / ((Y1 - Y0) / (HH - 1)))
for r in riv_out:
    p = np.array(r['p']).reshape(-1, 2)
    rd.line([to_h(*q) for q in p], fill=1.0, width=max(1, int(round(r['w'] * 0.8))))
rmask = nd.gaussian_filter(np.array(rim), 1.1)
rmask = np.clip(rmask * 2.2, 0, 1)
H = np.where(landb, np.maximum(H - rmask * (2.5 + 0.12 * np.maximum(H, 0)), 0.6), H)

# ---- нуурууд ----
lakes_out = []
lake_map = np.zeros((HH, HW), np.uint8)
lid = 0
for li in np.unique(lakeid):
    if li == 0: continue
    m = (lakeid == li) & landb
    if m.sum() < 6: continue
    lab, nl = nd.label(m)
    for k in range(1, nl + 1):
        mm = lab == k
        if mm.sum() < 6: continue
        lid += 1
        if lid > 250: break
        ring = nd.binary_dilation(mm, iterations=2) & ~mm
        level = float(np.percentile(H[ring], 15))
        level = max(level, 1.5)
        H[ring] = np.maximum(H[ring], level + 1.8)
        din = nd.distance_transform_edt(mm) * UNIT_H
        H[mm] = (level - (1.5 + np.minimum(din * 0.06, 30)))[mm]
        lake_map[mm] = lid
        nm = lake_f[li - 1]['properties'].get('name') or ''
        lakes_out.append({'id': lid, 'level': round(level, 2), 'n': nm})
print('lakes kept', len(lakes_out), [l['n'] for l in lakes_out])
H = nd.gaussian_filter(H, 0.55)
lm = lake_map > 0
# бөөрөнхийллийн дараа нуурын эрэг усан дээр гарсан эсэхийг баталгаажуулна
for L in lakes_out:
    mm = lake_map == L['id']; ring = nd.binary_dilation(mm, iterations=1) & ~mm & ~lm
    H[ring] = np.maximum(H[ring], L['level'] + 0.8)
    H[mm] = np.minimum(H[mm], L['level'] - 1.0)

# Хот бүрийн доорх газрыг тэгшилнэ (хот газар дээр тогтвортой суух)
allc = [(c['x'], c['y']) for c in C] + [HOME]
for (cx, cy) in allc:
    d = np.hypot(GX - cx, GY - cy)
    m = d < 120
    if not m.any(): continue
    tgt = np.median(H[d < 60])
    tgt = max(tgt, 3.0)
    wgt = np.clip(1 - (d - 55) / 65, 0, 1) ** 1.5
    H = np.where(m & landb, H * (1 - wgt) + tgt * wgt, H)
    H = np.where(m & (H < 2.5) & (d < 70), np.maximum(H, 2.5), H)   # хот усан дотор орохгүй

print('H range', H.min(), H.max(), 'land pct', landb.mean())
hq = np.clip(np.round(H * 8), -32000, 32000).astype('<i2')
u16 = (hq.astype(np.int32) + 32768).astype(np.uint16)
Image.fromarray(np.stack([(u16 >> 8).astype(np.uint8), (u16 & 255).astype(np.uint8), np.zeros_like(u16, dtype=np.uint8)], -1)).save(f'{OUT}/height.png', optimize=True)
Image.fromarray(lake_map).save(f'{OUT}/lakes.png', optimize=True)

# ===== Өнгө (CW x CH) =====
cx_, cy_ = grid(CW, CH, True)
CLL = G.to_ll(np.stack([cx_, cy_], -1)); CLON, CLAT = CLL[..., 0], CLL[..., 1]
up = lambda a, o=1: nd.zoom(a, (CH / a.shape[0], CW / a.shape[1]), order=o)
Hc = up(H, 3); landc = up(landb.astype(np.float32)) > 0.5
lakec = up(lm.astype(np.float32), 0) > 0.5
dlc = up(dl)
gy, gx = np.gradient(Hc, (X1 - X0) / CW)
slope = np.hypot(gx, gy)
riverc = up(rmask)
def blob(lon0, lat0, rl, rb, ang=0):
    a = np.radians(ang); x = CLON - lon0; y = CLAT - lat0
    u = x * np.cos(a) + y * np.sin(a); v = -x * np.sin(a) + y * np.cos(a)
    return np.exp(-((u / rl) ** 2 + (v / rb) ** 2) ** 1.4)
n1 = up(fbm(HW, HH, 8, 5, seed=21)); n2 = up(fbm(HW, HH, 3, 4, seed=22)); n3 = fbm(CW, CH, 4, 4, seed=23)
desert = np.maximum.reduce([
    blob(5, 23, 30, 8.5), blob(-8, 22, 12, 9), blob(25, 26, 16, 7), blob(45, 23, 10, 7, -20), blob(52, 20, 6, 4),
    blob(55, 33, 6, 3.5), blob(61, 30, 5, 3.5), blob(61, 40.5, 9, 3.2, 15), blob(84, 39, 6, 2.2), blob(104, 42.8, 12, 3.0, 10),
    blob(71, 27, 3.2, 3), blob(37, 33, 3, 2.5), blob(98, 39.5, 5, 2.2), blob(66, 43.5, 6, 2.2), blob(76, 45.5, 4.5, 1.5)])
desert = np.clip(desert * 1.25 + 0.25 * n1 - 0.05, 0, 1)
steppe = np.clip(blob(70, 47, 52, 5.5) + 1.3 * blob(106, 46.8, 14, 4.2) + blob(35, 47, 12, 3) - desert * 0.6 + 0.2 * n2, 0, 1)
lat = CLAT
taiga = np.clip((lat - 53.5) / 4 + 0.3 * n2, 0, 1) * np.clip((CLON - 22) / 6, 0, 1) + np.clip((lat - 58) / 3, 0, 1) * np.clip((22 - CLON) / 3, 0, 1)
taiga = np.clip(taiga + blob(100, 50.5, 6, 2.2) * 0.9 + blob(109.5, 49.2, 3, 1.6) * 0.8 + blob(125, 49, 8, 4) * 0.9, 0, 1)
temperate = np.clip(blob(10, 50, 22, 8) + blob(118, 33, 12, 9) + blob(127, 37, 4, 3) + blob(137, 36, 6, 4) + blob(43, 42, 6, 1.8), 0, 1)
tropic = np.clip(blob(102, 16, 14, 9) + blob(88, 24, 5, 3) + blob(77, 12, 4, 4) + blob(10, 7, 40, 4) + blob(38, 9, 4, 3), 0, 1)
tundra = np.clip((lat - 66.5) / 3 + 0.2 * n1, 0, 1)
# өнгө
def col(h): h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255
def mix(a, b, t): t = np.clip(t, 0, 1)[..., None]; return a * (1 - t) + b * t
grass = mix(col('#6f9e45'), col('#86ab4f'), 0.5 + 0.6 * n1)
img = np.broadcast_to(grass, (CH, CW, 3)).copy()
img = mix(img, mix(col('#a9ac5e'), col('#c4b46c'), 0.5 + n2), steppe * 0.9)
img = mix(img, mix(col('#4f7f37'), col('#3e6e2f'), 0.5 + n3), temperate * 0.55)
img = mix(img, mix(col('#3b6e33'), col('#2e5f2e'), 0.5 + n3), tropic * 0.85)
img = mix(img, mix(col('#3d5f3a'), col('#4c6a40'), 0.5 + n3), taiga * 0.8)
img = mix(img, mix(col('#d9bd84'), col('#ecd29a'), 0.5 + n1 + 0.4 * n3), desert)
img = mix(img, col('#c9a874'), desert * np.clip(Hc / 120 - 0.3, 0, 1) * 0.6)            # хадархаг цөл
img = mix(img, mix(col('#8c9776'), col('#a4a88c'), 0.5 + n3), tundra)
# уул: хад, цас
rock = np.clip((Hc - 70) / 90 + slope * 2.2 - 0.6 + 0.25 * n3, 0, 1)
# уулгүй хувилбар: хад будахгүй
snowline = 300 - 7.2 * np.clip(lat - 28, 0, 40)
snow = np.clip((Hc - snowline) / 28 + 0.35 * n3 - slope * 0.8, 0, 1)
snow = np.maximum(snow, np.clip((lat - 72) / 3, 0, 1) * 0.45 * (0.5 + n3))
snow = snow * 0  # уулгүй хувилбар: цас будахгүй
# эрэг, гол
beach = np.clip(1 - dlc / 28, 0, 1) * (Hc < 12) * (1 - snow) * (1 - tundra)
img = mix(img, col('#e3cf9a'), beach * 0.85)
img = mix(img, col('#3f7a3a'), np.clip(riverc * 1.2, 0, 1) * (1 - desert * 0.3) * 0.55)
# усан доорх газар
sea_col = mix(col('#c8b98a'), col('#5c7d74'), np.clip(np.where(lakec, 0.6, -Hc / 25), 0, 1))
img = np.where((~landc | lakec)[..., None], sea_col, img)
img *= (0.93 + 0.07 * n3)[..., None]
Image.fromarray(np.clip(img * 255, 0, 255).astype(np.uint8)).save(f'{OUT}/color.jpg', quality=86, optimize=True, progressive=True)

# ===== Ургамал (модны нягтрал) 512x301 =====
def down(a, w=512, h=301): return nd.zoom(a, (h / a.shape[0], w / a.shape[1]), order=1)
forest_noise = np.clip(0.55 + 0.9 * fbm(CW, CH, 22, 4, seed=31), 0, 1)
ok = landc & ~lakec & (Hc > 1.5)
con = (taiga * 0.95 + np.clip((Hc - 90) / 80, 0, 1) * (1 - desert) * 0.45 * (1 - snow)) * forest_noise * ok * (1 - desert)
dec = (temperate * 0.85 + steppe * 0.05 + np.clip(riverc, 0, 1) * 0.5 * (1 - desert) + desert * np.clip(riverc * 1.5, 0, 1) * (lat >= 37) * 0.7) * forest_noise * ok * (1 - desert) * (1 - taiga * 0.7)
pal = tropic * 0.95 * forest_noise * ok + desert * np.clip(riverc * 1.5, 0, 1) * ok * 0.9 * (lat < 37)
veg = np.stack([down(con), down(dec), down(pal)], -1)
Image.fromarray(np.clip(veg * 255, 0, 255).astype(np.uint8)).save(f'{OUT}/veg.png', optimize=True)

# ===== Хил ба нутаг (CW x CH) =====
pts = [(c['x'], c['y'], c['p'], c.get('mn', 0)) for c in C] + [(HOME[0], HOME[1], 40000, 1)]
best = np.full((CH, CW), np.inf, np.float32); bid = np.full((CH, CW), -1, np.int16)
for i, (px, py, p, mn) in enumerate(pts):
    wgt = 0.65 + 0.35 * np.sqrt(min(p, 30000) / 15000) if not mn else 0.8
    if i == len(pts) - 1: wgt = 1.05
    d = np.hypot(cx_ - px, cy_ - py) / wgt
    lim = 640 if not mn else 420
    m = (d < best) & (d < lim)
    best[m] = d[m]; bid[m] = i
water = (~landc) | lakec
bid[water] = -1
# жижиг арлуудыг цэвэрлэнэ
bid_f = nd.median_filter(bid, size=5); bid = np.where(water, -1, bid_f)
cols = [col(c['c']) for c in C] + [col('#ffd770')]
terr = np.zeros((CH, CW, 4), np.float32)
for i, cc in enumerate(cols):
    m = bid == i; terr[m, :3] = cc
edge = np.zeros((CH, CW), bool)
for sh in [(0, 1), (1, 0), (0, -1), (-1, 0)]:
    nb = np.roll(bid, sh, (0, 1)); nw = np.roll(water, sh, (0, 1))
    edge |= (nb != bid) & ~nw & (bid >= 0)
edge = nd.binary_dilation(edge, iterations=1)
alpha = np.where(bid >= 0, 0.30, 0.0)
alpha = np.where(edge & (bid >= 0), 1.0, alpha)
terr[..., 3] = alpha
Image.fromarray(np.clip(terr * 255, 0, 255).astype(np.uint8), 'RGBA').save(f'{OUT}/terr.png', optimize=True)
ids = np.where(bid >= 0, bid + 1, 0).astype(np.uint8)
Image.fromarray(down(ids.astype(np.float32), 1024, 601).round().astype(np.uint8) if False else ids[::2, ::2]).save(f'{OUT}/ids.png', optimize=True)


# ===== Усан онгоц, жингийн замууд (lon/lat -> тоглоомын координат) =====
SEA_ROUTES = [
 [(-3.0,36.1),(-1,36.8),(4,38.2),(9,38.6),(12.4,37.4),(16,36.2),(20,35.4),(24,35.2),(27.5,35.9),(31,34.4),(33.8,33.6),(32.5,32.2),(29,32.6),(24,33.4),(19,33.9),(14,35.2),(9,37.5),(4.5,37.0),(-0.5,36.2)],
 [(29.2,41.6),(31,43),(33.5,44.0),(36.5,43.6),(39.4,42.2),(37,41.6),(33.5,42.2),(31,41.9)],
 [(12.5,55.3),(15.2,55.5),(18.2,56.4),(20.4,57.6),(22.5,59.3),(25.5,59.9),(22.4,59.6),(19.6,58.4),(17.5,56.6),(14.6,54.9)],
 [(1.5,51.2),(3.3,52.4),(5.0,53.7),(7.5,54.5),(6.0,56.5),(3.0,56.5),(0.6,54.8),(2.3,52.6)],
 [(57.5,24.2),(60,22.4),(64,22.5),(67.5,23.2),(70,20.2),(72.0,17.5),(73.2,14),(74.5,11),(71,13),(68,18),(63,21),(59.6,23.4)],
 [(33.8,27.3),(36.2,24),(38.3,20.5),(40.3,17),(42.0,14.3),(43.3,12.7),(41.2,15.6),(39.4,19),(37.3,22.6),(35.0,26)],
 [(87.8,20.6),(89.8,18.6),(92.5,17),(94.0,14.5),(91.0,15.5),(88.5,17.5),(86.8,19.4)],
 [(106.8,19.8),(108.3,17.2),(109.9,14.5),(111.5,13.5),(112.5,16.5),(114.5,20.8),(117,23.3),(120.0,26.2),(122.3,29.8),(119.6,25.4),(115.0,21.8),(110.5,18.3),(107.8,20.5)],
 [(122.3,31.7),(124.5,33.8),(127.5,34.0),(129.8,34.6),(131.5,33.8),(134.5,33.2),(137.5,34.1),(139.8,34.7),(136,33.4),(132,33.2),(128.5,33.4),(125,32.7)],
]
LAND_ROUTES = [
 [(44.4,33.3),(46.8,34.4),(48.5,34.8),(51.4,35.6),(54.4,36.8),(58.8,36.2),(61.8,37.6),(64.4,39.8),(66.9,39.65),(69.2,41.3),(72.0,40.6),(75.9,39.5),(80.3,41.2),(84.0,41.7),(89.2,42.9),(93.5,42.8),(95.8,40.1),(98.5,39.7),(103.8,36.1),(108.9,34.3)],
 [(102.8,47.2),(104.5,46.0),(106.0,44.2),(107.5,43.2),(109.5,42.0),(111.5,41.0),(113.5,40.5),(116.4,39.9)],
]
def conv(route):
    g = G.to_game(np.array(route, float))
    return np.round(g, 1).flatten().tolist()
def onland(gx, gy):
    i = int(round((gx - X0) / UNIT_H)); j = int(round((gy - Y0) / ((Y1 - Y0) / (HH - 1))))
    if not (0 <= i < HW and 0 <= j < HH): return False
    return bool(landb[j, i])
sea_out = [conv(r) for r in SEA_ROUTES]
for k, r in enumerate(sea_out):
    p = np.array(r).reshape(-1, 2); bad = [i for i, q in enumerate(p) if onland(*q) or (lake_map[int(round((q[1]-Y0)/((Y1-Y0)/(HH-1)))), int(round((q[0]-X0)/UNIT_H))] > 0)]
    if bad: print('sea route', k, 'points on land', bad)
land_out = [conv(r) for r in LAND_ROUTES]

json.dump({'X0': X0, 'X1': X1, 'Y0': Y0, 'Y1': Y1, 'HW': HW, 'HH': HH, 'hscale': 8, 'lakes': lakes_out, 'rivers': riv_out, 'sea': sea_out, 'caravan': land_out},
          open(f'{OUT}/world.json', 'w'), ensure_ascii=False, separators=(',', ':'))
print('done')
