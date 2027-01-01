# ElevenLabs-ийн 88 дууг тоглоомд бэлдэнэ: python3 tools/build_eleven.py [эх_хавтас] [гаралт]   (numpy, scipy, ffmpeg; 1 минут орчим)
# Эх: /mnt/project-files/jangar/duu_12-30/*.mp3 (өөрчлөхгүй). Гаралт: /mnt/project-files/jangar/duu_web/*.mp3 (repo нийтэд нээлттэй тул тэнд хадгалахгүй), web/duu/duu.json, duu_map.gd.
# SFX: нэр -> [эх файл, утсан дээрх чанга (dB), өндөр нь өөрчлөгдөх үү, тайрах тохиргоо]. from, to: эхлэл, төгсгөл сек; rate: өндөр. PART: дууны нэг хэсгийг тусад нь нэрлэнэ (файл нэмэхгүй).
# CODE: шинэ дуу нь байхгүй тул build_duu.py-ийн кодоор хийсэн хэвээр.
import os; os.environ['OPENBLAS_NUM_THREADS'] = '1'
import numpy as np, sys, json, subprocess, tempfile
from concurrent.futures import ProcessPoolExecutor
from scipy.signal import butter, sosfilt, sosfiltfilt, resample
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); import build_duu as B
SR = 44100; IN = sys.argv[1] if len(sys.argv) > 1 else '/mnt/project-files/jangar/duu_12-30'; OUT = sys.argv[2] if len(sys.argv) > 2 else '/mnt/project-files/jangar/duu_web'; W = f'{here}/../web/duu'
SFX = {
    # сэлэм, бие
    'swing': ['savalt', -20, 1, {}], 'swing_big': ['savalt_tom', -17, 1, {}], 'swing_low': ['savalt_tom', -17, 1, {'rate': .72}], 'draw': ['selem_gargah', -19, 1, {}], 'sheath': ['selem_hiih', -24, 1, {}],
    'hit': ['tsohilt_hungun', -17, 1, {}], 'hit_big': ['tsohilt_hund', -14.5, 1, {}], 'clank': ['haalt', -19, 1, {'to': .5}], 'last': ['tugsgul_tsohilt', -13, 0, {}],
    'shout': ['jangar_hashhirah', -17, 1, {}], 'far_shout': ['jangar_urt_hashhiraan', -14, 0, {}], 'hurt': ['jangar_uvduh', -17.5, 1, {}], 'jump': ['usreh', -24, 1, {}], 'hop': ['usreh', -22, 1, {'rate': 1.15}], 'land': ['buuh', -21, 1, {}], 'roll': ['unhruh', -19, 1, {}],
    'step': ['alham_uvs', -22, 1, {'to': .40}], 'step_stone': ['alham_chuluu', -23.5, 1, {}], 'step_wood': ['alham_mod', -21.5, 1, {}], 'step_water': ['alham_us', -20, 1, {}], 'climb': ['aviraa', -22, 1, {'to': .75}], 'rope': ['olson_shat', -22, 1, {'to': 1.1}], 'cloth': ['huvtsas_umsuh', -21, 1, {}],
    # Мөнх
    'sling': ['chavh', -20, 1, {}], 'bonk': ['chavh_onoh', -20, 1, {}], 'whistle': ['isgeree', -15, 0, {}], 'scared': ['munkh_aih', -20, 1, {}],
    # мангасууд
    'alert': ['mangas_anzaarah', -21, 1, {}], 'foe_die': ['mangas_unah', -18, 1, {}], 'navch': ['shulmas', -17, 1, {}], 'yast': ['yast_bodon', -18, 1, {}], 'ervee': ['ervee', -20, 1, {}], 'mogoi': ['mogoi', -17.5, 1, {}], 'hojuul': ['hojuul', -17, 1, {}], 'aalz': ['aalz', -18.5, 1, {}], 'caw': ['heree', -18, 1, {}], 'croak': ['melhii', -19, 1, {}],
    'flutter': ['dalavch', -20.5, 1, {}], 'web': ['aalz_tor', -20, 1, {}], 'burrow': ['mogoi_uhah', -18, 1, {}], 'burst': ['chuluu_butrah', -15.5, 1, {}],
    'roar': ['tom_mangas_arhiraa', -11, 1, {}], 'rage': ['boss_uurlah', -11.5, 1, {}], 'slam': ['borohoi_gazar', -13.5, 1, {}], 'avarga': ['oin_avarga', -12, 1, {}], 'tread': ['avarga_alham', -18.5, 1, {'to': 1.1}], 'treefly': ['mod_niseh', -15, 0, {}],
    'howl': ['chono_ulih', -18, 0, {}], 'pup': ['beltreg', -21, 1, {}], 'owl': ['shar_shuvuu', -22, 1, {}],
    # эд зүйл, оньсого, зам
    'chop': ['undes_tsavchih', -18.5, 1, {}], 'crack': ['mod_hugarah', -15.5, 1, {'from': .95}], 'grind': ['bul_chuluu_loop', -20, 1, {'to': .8, 'body': 1}], 'rolling': ['bul_chuluu_loop', -20.5, 1, {'from': .8, 'to': 2.0, 'body': 1}], 'boulder': ['bul_chuluu_loop', -16, 1, {'body': 1}],
    'door': ['chuluun_haalga', -15.5, 1, {}], 'chest': ['avdar', -16, 1, {}], 'key': ['tulhuur', -19, 0, {}], 'coin': ['zoos', -19, 0, {}], 'pickup': ['olz_avah', -19, 0, {}], 'mirror': ['toli', -19, 1, {}], 'stone_put': ['chuluu_tavih', -17, 1, {}], 'shagai': ['shagai', -18, 1, {}],
    'fog': ['manan_zamhrah', -17, 1, {}], 'splash': ['us_tsalgih', -17.5, 1, {}], 'heal': ['oi_sergeh', -14, 0, {}], 'neigh': ['mori_yantsgaah', -17, 1, {}],
    # цэс, даалгавар
    'tick': ['tovch', -27, 1, {}], 'page': ['huudas', -20, 0, {}], 'news': ['shine_daalgavar', -20.5, 0, {}], 'done': ['zuv', -19, 0, {}], 'wrong': ['buruu', -23, 0, {}], 'win': ['yalalt', -17, 0, {}], 'lose': ['yalagdal', -17, 0, {}]}
PART = {'growl': ['roar', .0, .85, -17], 'yelp': ['navch', .0, .55, -20], 'croak_s': ['croak', .20, .70, -21], 'aalz_s': ['aalz', .15, .65, -21], 'mogoi_s': ['mogoi', .05, .60, -20], 'hojuul_s': ['hojuul', .0, .60, -19.5], 'caw_s': ['caw', .0, .50, -20], 'ervee_s': ['ervee', .55, .70, -22], 'yast_s': ['yast', .20, .70, -20], 'avarga_s': ['avarga', 1.05, 1.3, -16.5], 'dig': ['burrow', .0, .42, -19], 'bloom': ['heal', .75, 2.4, -17]}
# MIX: байгаа дуунуудаас давхарлаж хийсэн нь (кредит зарцуулаагүй): нэр -> [бэлдэх функц, чанга, өндөр нь өөрчлөгдөх үү]. Хуучин дуунуудын байрлал хөдлөхгүй тул хамгийн сүүлд залгана.
def lay(parts, sec):   # [[дуу, хэдэн сек дээр, чанга], ...]
    y = np.zeros(int(sec * SR))
    for x, at, g in parts: i = int(at * SR); x = x[:len(y) - i]; y[i:i + len(x)] += x * g
    k = int(.05 * SR); y[-k:] *= np.linspace(1, 0, k); return y / np.abs(y).max()
def uut_buuh():   # арьсан уут газарт пид хийж буугаад, дотор нь хувцас сэрчигнэнэ
    land = cut('buuh', {'from': .05, 'rate': .86}); soft = sosfilt(butter(2, 1400, 'low', fs=SR, output='sos'), cut('tsohilt_hungun', {'rate': .62})); return lay([[land, 0, 1.0], [body(soft, 1), 0, .55], [cut('huvtsas_umsuh', {'rate': 1.1}), .05, .55], [cut('buuh', {'rate': 1.25, 'to': .3}), .24, .30]], .85)
def uut_neeh():   # уяа тайлагдаж, арьс дэлгэгдээд, олз гялсхийнэ (uut.gd: .20 сек дээр ам нь нээгдэнэ)
    return lay([[cut('olson_shat', {'to': .55, 'rate': 1.5}), 0, .75], [cut('huvtsas_umsuh', {'rate': 1.15}), .16, .9], [cut('olz_avah', {}), .34, .8]], 1.75)
def gust():   # салхины нэг давалгаа: холоос бүдэг исгэрч ирээд, хажуугаар навч сэрчигнүүлж өнгөрөөд, цааш замхарна (salhi.gd: 1.3 сек орчимд баатар дээр ирнэ)
    sec = 6.4; n = int(sec * SR); t = np.arange(n) / SR; x = read('salhi_loop')[0]; x = np.concatenate([x[int(1.0 * SR):], x])[:n]; x = x / (np.sqrt(np.convolve(x ** 2, np.ones(13230) / 13230, 'same')) + 1e-4) ** .7
    near = np.interp(t, [0, .5, 1.0, 1.55, 2.1, 2.6, 3.1, 3.8, 4.8, 6.4], [0, .10, .42, 1.0, .74, .50, .62, .34, .12, 0]); far = sosfilt(butter(2, [140, 620], 'band', fs=SR, output='sos'), x); mid = sosfilt(butter(2, [350, 1900], 'band', fs=SR, output='sos'), x); air = sosfilt(butter(2, [1500, 7000], 'band', fs=SR, output='sos'), x); q = lambda y: y / rms(y)
    lf = B.S['leaf'][0]; lf = lf / np.abs(lf).max(); r = np.random.RandomState(5); rus = np.zeros(n)
    for k in range(26):   # навчис: салхи өнгөрөх үед олноор
        a = float(np.clip(r.normal(2.1, .75), .7, 4.6)); z = resample(lf, int(len(lf) / r.uniform(.8, 1.5))); i = int(a * SR); z = z[:n - i]; rus[i:i + len(z)] += z * r.uniform(.25, 1) * np.interp(a, t[::4410], near[::4410])
    y = q(far) * near ** .8 * .8 + q(mid) * near ** 1.3 * 1.0 + q(air) * near ** 2.2 * .42; y = y / np.abs(y).max() + rus / np.abs(rus).max() * .28; k = int(.5 * SR); y[-k:] *= np.linspace(1, 0, k); return y / np.abs(y).max()
MIX = {'gust': [gust, -21.5, 1], 'uut_buuh': [uut_buuh, -17, 1], 'uut_neeh': [uut_neeh, -18, 0]}
CODE = 'charge creak fall flame hoof knot leaf note orb panel pull shatter stars'.split()
# нэр -> [эх, дундаж чанга дБ, утасны (350 Гц+) чангын дээд хэр, 1 хөгжим, 0 чимээ, 2 хэмнэлтэй чимээ, 0 биш бол утасны чангыг энэ хүртэл дээд авиагаар нэмнэ]
LOOP = {'calm': ['hogjim_oi_amgalan', -20, -24.5, 1, 0], 'manan': ['hogjim_oi_manan', -19, -26, 1, -28.5], 'fight': ['hogjim_jijig_tulaan', -16.5, -22.5, 1, 0], 'suuder': ['hogjim_suuder', -17, -24, 1, -25], 'boss': ['hogjim_boss', -15.5, -22, 1, 0], 'sahiul': ['hogjim_sahiul_nutag', -20, -23.5, 1, 0], 'end': ['hogjim_tugsgul', -18.5, -24.5, 1, -25], 'tuulch': ['hogjim_tuulch', -19.5, -25, 1, -26],
        'shuvuu': ['shuvuu_loop', -30, -29, 0, 0], 'salhi': ['salhi_loop', -30, -30, 0, 0], 'har': ['har_manan_loop', -27, -27, 0, 0], 'gol': ['gol_loop', -25, -25.5, 0, 0], 'gorhi': ['gorhi_loop', -28, -28, 0, 0], 'sal': ['sal_loop', -27, -27, 0, 0], 'namag': ['namag_loop', -28, -28, 0, 0], 'gal': ['gal_loop', -29, -29, 0, 0], 'zurh': ['zurh_loop', -20, -25, 2, -26], 'mori': ['mori_davhih_loop', -23, -25, 2, -27]}
READY = {}; READY_SFX = {}   # хараахан тоглоомд ордоггүй: beldsen/ дотор
PAD = .4; HP = butter(2, 350, 'high', fs=SR, output='sos')
def read(n, ch=1): r = subprocess.run(['ffmpeg', '-v', 'error', '-i', f'{IN}/{n}.mp3', '-ac', str(ch), '-ar', str(SR), '-f', 'f32le', '-'], capture_output=True, check=True).stdout; return np.frombuffer(r, '<f4').astype(float).reshape(-1, ch).T
db = lambda v: 20 * np.log10(v + 1e-9); amp = lambda d: 10 ** (d / 20); rms = lambda x: np.sqrt((x ** 2).mean())
def loud(x): y = sosfilt(HP, x) ** 2; w = int(.08 * SR); c = np.cumsum(np.concatenate([[0], y, np.zeros(w)])); return 10 * np.log10((c[w:] - c[:-w]).max() / w + 1e-12)   # утасны яригчид сонсогдох хамгийн чанга 80 мс
def env(x, s=.005): h = int(s * SR); return np.sqrt(np.add.reduceat(x ** 2, np.arange(0, x.shape[-1], h), axis=-1) / h)
def body(x, k): lo = sosfilt(butter(2, [45, 320], 'band', fs=SR, output='sos'), x); lo = lo / (np.abs(lo).max(axis=-1, keepdims=True) + 1e-9); return x + k * np.abs(x).max() * .5 * sosfilt(butter(2, [300, 2600], 'band', fs=SR, output='sos'), np.tanh(5 * lo) + .5 * np.abs(lo))   # жижиг яригч бүдүүн дууг гаргадаггүй: дээд давтамжийг нь нэмнэ
def lift(x, full, phone):   # бүдүүн хөгжим, зүрхний цохилт: утсан дээр сонсогдохын тулд 300-2600 Гц-ийн авиаг phone хүртэл нэмнэ
    lo = sosfilt(butter(2, [45, 330], 'band', fs=SR, output='sos'), x); m = np.sqrt(np.convolve((lo ** 2).mean(0), np.ones(8820) / 8820, 'same')) + 1e-4; q = np.clip(lo / (2.2 * m), -1.5, 1.5); h = sosfilt(butter(2, [300, 2600], 'band', fs=SR, output='sos'), (np.tanh(2.5 * q) + .6 * np.abs(q)) * m); have = rms(sosfilt(HP, x)); want = rms(x) * amp(phone - full)
    return x + h * np.sqrt(max(0, want ** 2 - have ** 2)) / (rms(sosfilt(HP, h)) + 1e-9)
def cut(n, o):
    x = read(n)[0]; x = sosfilt(butter(2, 60, 'high', fs=SR, output='sos'), x); a = int(o.get('from', 0) * SR); x = x[a:]
    e = env(x); p = e.max(); i = max(0, int(np.argmax(e > p * .06)) - 1); j = len(e) - int(np.argmax(e[::-1] > p * .012)); x = x[int(i * .005 * SR):int(j * .005 * SR) + 1]
    if 'to' in o: x = x[:int((o['to'] - (o.get('from', 0))) * SR)]
    if 'body' in o: x = body(x, o['body'])
    if 'rate' in o: x = resample(x, int(len(x) / o['rate']))
    k = min(len(x) // 4, int(.06 * SR)); x = x.copy(); x[-k:] *= np.linspace(1, 0, k) ** 1.5; x[:44] *= np.linspace(0, 1, 44); return x / np.abs(x).max()
def reach(x, want, g=1.0):   # чанга нь хүрэхгүй бол оргилыг зөөлөн дарж өсгөнө -> (дуу, чанга)
    k = 1.0
    while loud(np.tanh(k * x) / np.tanh(k)) < want and k < 40: k *= 1.15
    y = np.tanh(k * x) / np.tanh(k) if k > 1 else x; return y * .92, min(1.0, amp(want - loud(y * .92)))
def even(x, win, k):   # удаан дундажлаж намхан, өндрийг нь ойртуулна
    n = int(win * SR); m = np.sqrt(np.convolve(np.pad((x ** 2).mean(0), n, 'wrap'), np.ones(n) / n, 'same')[n:-n]) + 1e-7; g = (np.median(m) / m) ** k; g = np.minimum(g, amp(14)); return x * g
def seam(x, music):   # давталтын залгаас: төгсгөлийн өмнөх нь эхлэлийн өмнөхтэй хамгийн төстэй газраар үсэрнэ -> [оршил + давталт], эхлэх, төгсөх сек
    n = x.shape[1]; m = x.mean(0); h = 512
    if music != 1: c = int((.35 if music == 0 else .01) * SR); f = np.sqrt(np.linspace(0, 1, c)); y = x[:, c:].copy(); y[:, -c:] = x[:, -c:] * f[::-1] + x[:, :c] * f; return np.concatenate([y[:, -int(PAD * SR):], y, y[:, :int(PAD * SR)]], 1), PAD, PAD + y.shape[1] / SR
    e = env(m, .05); a = int(np.argmax(e > .06 * e.max())) * .05; b = (len(e) - int(np.argmax(e[::-1] > .06 * e.max()))) * .05; x = x[:, int(max(0, a - .1) * SR):int(b * SR)]; m = x.mean(0); n = len(m)
    F = np.abs(np.fft.rfft(np.lib.stride_tricks.sliding_window_view(m, 2048)[::h] * np.hanning(2048), axis=1)); q = np.geomspace(3, 700, 41).astype(int); M = np.log(np.stack([F[:, i:max(i + 1, j)].mean(1) for i, j in zip(q[:-1], q[1:])], 1) + 1e-3); O = np.maximum(0, np.diff(M, axis=0, prepend=M[:1])); Z = np.concatenate([(M - M.mean(0)) / (M.std() + 1e-6), 2.0 * O / (O.std() + 1e-6)], 1)
    fr = SR / h; w = int(2.5 * fr); best = (1e9, 0, 0)
    for s in range(int(3.0 * fr), int(16 * fr), 2):
        E = np.arange(int(len(Z) - 9 * fr), len(Z) - 2); d = np.zeros(len(E))
        for k in range(0, w, 5): d += ((Z[E - k] - Z[s - k]) ** 2).mean(1)
        i = int(d.argmin())
        if d[i] < best[0]: best = (d[i], s, E[i])
    s, t = best[1] * h, best[2] * h; c = int(.8 * SR); lag = max(range(-h, h, 4), key=lambda l: float(m[t + l - 4096:t + l] @ m[s - 4096:s]) if t + l <= n else -1e9); t += lag; f = np.linspace(0, 1, c); r = float(np.corrcoef(m[t - c:t], m[s - c:s])[0, 1]); p = 1.0 if r > .5 else .5; y = x[:, :t].copy(); y[:, -c:] = x[:, t - c:t] * f[::-1] ** p + x[:, s - c:s] * f ** p
    return np.concatenate([y, x[:, s:s + int(PAD * SR)]], 1), s / SR, t / SR
def enc(p, x, sr, kb):
    with tempfile.NamedTemporaryFile(suffix='.raw') as t: np.clip(x, -1, 1).T.astype('<f4').tofile(t.name); subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', str(x.shape[0]), '-i', t.name, '-ar', str(sr), '-c:a', 'libmp3lame', '-b:a', f'{kb}k', '-map_metadata', '-1', p], check=True)
def loop(n, L, dir_):
    src, full, phone, music, more = L; x = read(src, 2); x = sosfilt(butter(2, 35, 'high', fs=SR, output='sos'), x)
    if more: x = lift(x, full, more)
    if music == 0: x = even(x, 1.0, .6)
    y, a, b = seam(x, music); g = min(full - db(rms(y)), phone - db(rms(sosfilt(HP, y)))); y = y * amp(g + 3); y = np.where(np.abs(y) > .7, np.sign(y) * (.7 + .28 * np.tanh((np.abs(y) - .7) / .28)), y)   # файлд 3 dB чанга, тоглуулахдаа буцааж намсгана
    ch = y if music == 1 else y.mean(0, keepdims=True); f = {'zurh': 32, 'mori': 48}.get(n, 48); enc(f'{dir_}/{n}.mp3', ch, 32000 if music == 1 else 24000, 80 if music == 1 else f)
    i = int(b * SR); j = int(a * SR); q = ch.mean(0); k = int(.05 * SR); jump = db(rms(q[i:i + k])) - db(rms(q[i - k:i])); print(f'{n:7} {a:6.2f}..{b:6.2f} s  дундаж {db(rms(y)) - 3:.1f}  утас {db(rms(sosfilt(HP, y))) - 3:.1f}  залгаас {jump:+.1f} dB  зөрүү {np.abs(q[i:i + int(.3 * SR)] - q[j:j + int(.3 * SR)]).max():.4f}')
    return [f'{n}.mp3', round(a, 5), round(b, 5), round(amp(-3), 3), int(music == 1)]
if __name__ == '__main__':
    os.makedirs(f'{OUT}/beldsen', exist_ok=True); B.sfx(); at = .1; X = []; M = {'sfx': {}, 'loops': {}}; vary = {}; clip = {}
    for n in sorted(list(SFX) + CODE):
        if n in CODE: x, g, v = B.S[n]; x = x * .92
        else: s, want, v, o = SFX[n]; x, g = reach(cut(s, o), want); clip[n] = (x, at)
        X += [x, np.zeros(int(.12 * SR))]; M['sfx'][n] = [round(at, 3), round(len(x) / SR, 3), round(g, 3)]; vary[n] = v; at += (len(x) + int(.12 * SR)) / SR
    for n, (f, want, v) in MIX.items(): x, g = reach(f(), want); X += [x, np.zeros(int(.12 * SR))]; M['sfx'][n] = [round(at, 3), round(len(x) / SR, 3), round(g, 3)]; vary[n] = v; at += (len(x) + int(.12 * SR)) / SR
    for n, (o, a, l, want) in PART.items(): x, t0 = clip[o]; y = x[int(a * SR):int((a + l) * SR)]; M['sfx'][n] = [round(t0 + a, 3), round(len(y) / SR, 3), round(min(1.0, amp(want - loud(y))), 3)]; vary[n] = SFX[o][2]
    enc(f'{OUT}/duu.mp3', np.concatenate([np.zeros(int(.1 * SR))] + X)[None], 32000, 72); print('богино дуу', len(M['sfx']), 'нийт', round(at, 1), 'сек')
    for n, w in READY_SFX.items(): x, g = reach(cut(n, {}), w); enc(f'{OUT}/beldsen/{n}.mp3', x[None] * g, 32000, 72)
    with ProcessPoolExecutor(4) as P:
        R = {n: P.submit(loop, n, L, OUT) for n, L in LOOP.items()}; Q = {n: P.submit(loop, n, L, f'{OUT}/beldsen') for n, L in READY.items()}; M['loops'] = {n: r.result() for n, r in R.items()}; json.dump({n: r.result() for n, r in Q.items()}, open(f'{OUT}/beldsen/duu.json', 'w'))
    M['sfx'] = {n: M['sfx'][n] for n in sorted(M['sfx'])}; json.dump(M, open(f'{W}/duu.json', 'w'), separators=(',', ':'))
    G = ',\n\t'.join(f'"{n}": [{a}, {l}, {"true" if vary[n] else "false"}]' for n, (a, l, g) in M['sfx'].items())
    open(f'{here}/../duu_map.gd', 'w').write(f'# tools/build_eleven.py үүсгэсэн: нэр -> [duu.mp3 дахь эхлэл, урт (сек), өндөр нь бага зэрэг өөрчлөгдөж дуугарах эсэх]\nextends RefCounted\nconst SFX := {{\n\t{G}}}\nconst MUSIC := {json.dumps([n for n in LOOP if LOOP[n][3] == 1])}\nconst LOOPS := {json.dumps([n for n in LOOP if LOOP[n][3] != 1])}\n')
