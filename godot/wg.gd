class_name WG
# The wars: tables and pictures (war.pak, made by tools/war), what the village's army is worth, who can be attacked, what a war costs and brings.
# Same numbers as index.html (b3Army, wmBattle, rtsEnd) and bal/bal.js. Sample state only: nothing is saved.
static var D := {}
static var cd := {}; static var own := {}; static var raids := 0; static var day := -1; static var stars := {}; static var won := 0
const K := {t_spr = "foot", t_arc = "archer", t_cav = "cav"}; const KIND := {foot = "inf", heavy = "inf", archer = "arch", cav = "cav"}
const RT := {archer = [0.8, 1.1, 1.3], cav = [1.0, 1.0, 0.9], heavy = [1.7, 0.9, 1.3], foot = [1.1, 0.9, 1.0]}
const EB := 1.0326086956521738; const DAY := 3; const SKB := [0, 7, 18, 32, 51, 72, 98]; const SEA := 22
const FACS := [["chinggis", "khasar", "belgutei", "oelun", "ogodei", "tolui", "jochi", "chagadai", "yesukhei"], ["mukhulai", "borchi", "boorchu"], ["jelme", "subeedei", "zev", "khubilai"], ["borte", "khukhchu", "arav", "harvaach"], ["sorkh", "hulan", "yelu", "haiyun"]]
static func open() -> void:
	Assets.more()
	if D.is_empty() and Assets.has("war.json"): D = JSON.parse_string(Assets.raw("war.json").get_string_from_utf8()); GS.D.at.merge(D.at)
static func here() -> bool: open(); return not D.is_empty()
static func men(k: String) -> int:
	var n := 0.0
	for x in GS.tt[k]: n += x
	return int(n)
static func army() -> int: return men("t_spr") + men("t_arc") + men("t_cav")
# what adds to the soldiers' strength (bal/bal.js balB, same names as bal/pwh.js): at most 150%
const TP := [10.0, 15.0, 21.0, 28.0, 36.0, 45.0, 55.0, 67.0, 80.0, 95.0]; const YARD := {t_spr = "yard", t_arc = "range", t_cav = "stable"}; const BMAX := 1.5
static func study(k: String) -> float: return clampf(BN.r("mil_troop") + BN.r("mil_all") + BN.r({t_spr = "tr_foot", t_cav = "tr_cav", t_arc = "tr_archer"}[k]) + (BN.r("mil_atk") + BN.r("mil_hp")) / 2, 0, 0.6)
static func smith() -> float:
	var v := 0.0; var A := load("res://w_army.gd"); for ty in A.SL: for s in A.SL[ty]: var l := int(GS.gear[ty].get(s[0], 0)); if l: v += A.GV[l - 1] / 100.0
	return clampf(v / 6, 0, 0.2)
static func lead(L: Array) -> float:
	var v := 0.0; for h in L: v += 0.04 * (HS.star(h) + 1)
	return minf(0.4, v)
static func plus(k: String, L := squad()) -> float: return clampf(0.02 * maxf(0, GS.lv("hureo") - 1) + 0.02 * maxf(0, GS.lv(YARD[k]) - 1) + 0.01 * GS.lv("hushuu") + 0.03 * GS.lv("temple") + study(k) + lead(L) + smith() + bond(L) - 1, 0, BMAX)
static func bonus() -> Dictionary:  # one by one, for the power window
	var q := squad(); var y := 0.0; var s := 0.0; var r := 0.0; for k in K: y += 0.02 * maxf(0, GS.lv(YARD[k]) - 1) / 3; s += study(k) / 3; r += plus(k, q) / 3
	var L := [["Цэргийн хуаран Lv %d" % GS.lv("hureo"), 0.02 * maxf(0, GS.lv("hureo") - 1)], ["Цэргийн барилгууд", y], ["Хөшөө Lv %d" % GS.lv("hushuu"), 0.01 * GS.lv("hushuu")], ["Сүм Lv %d" % GS.lv("temple"), 0.03 * GS.lv("temple")], ["Судалгаа", s], ["Баатрын од", lead(q)], ["Хуяг", smith()], ["Овгийн нэгдэл", bond(q) - 1]]
	var t := 0.0; for x in L: t += x[1]
	return {L = L, s = t, r = r, mx = BMAX}
static func tpow(k: String, L := squad()) -> float:
	var p := 0.0; for i in GS.tt[k].size(): p += GS.tt[k][i] * TP[i]
	return floorf(p * (1 + plus(k, L)) * (0.8 if EC.hungry else 1.0))
static func acap() -> int: return roundi(100 * pow(maxi(1, GS.lv("hureo")), 1.5))
static func kinds() -> Array: return [["Морьт цэрэг", men("t_cav"), tpow("t_cav"), "ti_w5"], ["Харваач", men("t_arc"), tpow("t_arc"), "ti_w6"], ["Явган цэрэг", men("t_spr"), tpow("t_spr"), "ti_w4"]]
# strength of the top list (bal/pw.js): the battle strength and what was built, won, taken and learned
static func fame() -> Array:
	var b := 0.0; for x in GS.bld: b += 30.0 * GS.lv(x) * GS.lv(x)
	var q := 0.0; for id in own: if str(id).substr(1).is_valid_int() and str(id)[0] == "k" and own[id] > 0: q += 20 * KP[int(str(id).substr(1))]
	var r := 0.0; for x in HU.D.get("tech", []): if int(GS.tal.l.get(x[0], 0)) >= 5: r += 1000.0 * (x[2] + 1) * (x[2] + 1)
	return [["Барилга", b], ["Түүхэн аян", 2.0 * CP.points() if CP.here() else 0.0], ["Эзэлсэн улс", q], ["Судалгаа", r]]
const KP := [150, 300, 500, 800, 1200, 1700, 2300, 3000, 4000, 5200, 6800, 9500]
static func rank() -> float:
	var v := power(); for x in fame(): v += x[1]
	return floorf(v)
static func squad(n := 5) -> Array:
	HS.open(); var L := []
	for id in HS.own: L.append(id)
	var w := {}; for id in L: w[id] = HS.power(id)
	L.sort_custom(func(a, b) -> bool: return w[a] > w[b]); var o := []  # two in the back row, three in front
	for id in L: if o.size() < mini(n, seats()) and place_(o, id): o.append(id)
	return o
static func seats() -> int: return 5 if GS.lv("ger") >= 2 else 3
static func place_(T: Array, id: String) -> bool:
	var n := {h = 0, c = 0, b = 0}; for x in T + [id]: var k: String = HS.H[x].c; n["h" if k == "heavy" else "c" if k == "cav" else "b"] += 1
	var c: String = HS.H[id].c; return not (n.b > 2 and c != "heavy" and c != "cav" or n.h > 2 and c == "heavy" or n.c > 2 and c == "cav" or n.h + n.c > 3 and c in ["heavy", "cav"])
static func power() -> float:
	var p := 0.0
	var L := squad(); for id in L: p += HS.power(id)
	for k in K: p += tpow(k, L)
	return floorf(p)
static func bond(L: Array) -> float:  # heroes of one clan together
	var m := 1.0
	for F in FACS: var c := L.filter(func(id) -> bool: return F.has(id)).size(); m = maxf(m, 1.35 if c >= 4 else 1.2 if c >= 3 else 1.08 if c >= 2 else 1.0)
	return m
static func cfg(E: Dictionary) -> Dictionary:  # E {n, p, ty, kt, bi}: both armies for the 3D battle, {} without soldiers
	var L := squad(); var h: String = L[0]; var ph := HS.power(h) * bond(L); var PT := 0.0; var my := {inf = 0, cav = 0, arch = 0}; var st := {my = {}, en = {}}
	for k in K: PT += tpow(k)
	if army() < 1: return {}
	var M := 1 + ph * 0.9 / maxf(1, PT)
	for k in K:
		var n := men(k); if n < 1: continue
		var d: Array = RT[K[k]]; var p := tpow(k); my[KIND[K[k]]] = n; st.my[KIND[K[k]]] = {n = n, hp = p * 14 * d[0] * M, atk = p * 0.5 * d[1] * M, cd = d[2]}
	var mix: Dictionary = {cav = {cav = 0.5, foot = 0.25, archer = 0.25}, archer = {archer = 0.5, foot = 0.25, cav = 0.25}}.get(E.get("ty", "heavy"), {heavy = 0.4, foot = 0.35, archer = 0.25})
	var rest: float = E.p * 0.92; var e0 := 0.0; var en := {inf = 0, cav = 0, arch = 0}
	if mix.has("heavy"): mix = {foot = 0.35, heavy = 0.4, archer = 0.25}
	for t in mix:
		var p: float = rest * mix[t]; var d: Array = RT[t]; var hp: float = p * 14 * d[0] * EB; e0 += hp; var g: String = "heavy" if t == "heavy" else KIND[t]
		en[g] = int(roundf(maxf(3, p / 8))); st.en[g] = {n = maxf(3, p / 8), hp = hp, atk = p * 0.5 * d[1] * EB, cd = d[2]}
	var mu: Array = HS.mul(h); var sk := []; var ku: Array = HS.H[h].k
	for i in 2: sk.append({k = ["might", "ward"][i], n = str(ku[i].n), cd = [14.0, 20.0][i], m = 1.0, c = [4, 7][i]})
	var my_all := (PT + ph * 0.9) * 14; var c := {n = 1, tr = 1, hp = maxf(50, e0 * 0.05), dmg = maxf(5, e0 * 0.012 * clampf(my_all / e0, 0.4, 1))}
	return {map = E.get("map", randi() % 3), hero = HS.H[h].n, hid = h, lv = HS.lv(h), enemy = E.n, my = my, en = en, mypow = PT + ph * 0.9, enpow = maxf(1, rest * EB), st = st, e0 = e0, hq = roundf(e0 * 0.3), hatk = ph * 0.5 * mu[0],
		sk = sk, skb = SKB[HS.star(h)], cat = c, dm = 0.26, tmax = 300, siege = {lv = clampi(int(E.get("bi", 0)), 0, 6)} if E.get("kt", "") == "kingdom" else null}
static func lose(my: Dictionary, win: bool) -> Dictionary:  # the fallen of each kind; three in five of them are only wounded
	var out := {}
	for k in K:
		var g: String = KIND[K[k]]; if not my.has(g): continue
		var fr: float = clampf(my[g].frac, 0, 1); var lf := maxf(0.03, (1 - fr) * 0.6) if win else maxf(0.1, 1 - fr); var n := men(k); var l := mini(n, int(ceilf(n * lf))) if n else 0; out[k] = l; var left := l
		for i in 10:
			var q := mini(left, int(GS.tt[k][i])); GS.tt[k][i] -= q; left -= q; var room := int(GX.hroom()) - int(GX.hsum())
			if q and GX.hurt.has(k): GX.hurt[k][i] += mini(maxi(0, room), int(q * 0.6))
	return out
static func fight(main, E: Dictionary, done: Callable) -> bool:
	var c := cfg(E); if c.is_empty(): main.win.say("Цэрэг алга. Хуаранд цэрэг сурга"); return false
	var h = load("res://b_host.gd").new(); main.start_war(h); h.prize = after.bind(E); h.open(c, done); h.relay(); return true
static func after(r: Dictionary, E: Dictionary) -> Dictionary:  # once, when the battle is over: the prize and the fallen
	var L := lose(r.my, r.win); var out := {prize = [], lost = {}}; GS.ver += 1
	if r.win:
		HQ.did("win"); var P := {gold = float(E.get("g", 0)), meat = float(E.get("m", 0)), alt = float(E.get("alt", 0)), stn = 3.0 + mini(6, int(E.get("bi", 0)))}; HU.mix(P, "war")
		for k in P: if P[k] > 0: GS.res[k] = GS.res.get(k, 0.0) + roundf(P[k]); out.prize.append([k, roundf(P[k])])
	for k in L: out.lost[KIND[K[k]]] = L[k]
	return out
static func left(id: String) -> float: return maxf(0, cd.get(id, 0.0) - GS.now())
static func today() -> int:
	var d := int(GS.now() / 86400); if d != day: day = d; raids = 0
	return DAY - raids
static func locked(_k: String) -> bool: return false  # in the real game the fleet opens after chapter 22; here everything can be tried
static func sub(k: String) -> String:
	match k:
		"cm": return "Аймгуудыг нэгтгэ"
		"tr": return "Өнөөдөр %d / %d дайралт" % [today(), DAY]
		"wm": return "Улс орнуудыг эзэл"
		"ar": return "Гурван баатраараа тулалд"
		"cl": return "Кланаараа нэгдэж тулалд"
	return "Хөлгүүдээрээ далайд тулалд"

# ---- marches on the world map. A trip in this sample is FAST times shorter than in the real game.
static var last := []; static var mar := []; static var seen := {}; static var yam := {}; static var mid := 0; const FAST := 8.0
const NODE := {wood = ["Модны хаш", 34], meat = ["Ан агнуурын газар", 30], gold = ["Алтны уурхай", 60], grain = ["Тариан талбай", 28]}; const NR := ["wood", "meat", "gold", "grain"]
const TYN := {heavy = "Хүнд явган", cav = "Морьт", archer = "Харваач", foot = "Явган"}
static func mmax() -> int: return 2 + GS.lv("ger") / 5
static func trip(e: Dictionary, c: Dictionary) -> float:  # seconds, one way
	var d := Vector2(e.x - c.x, e.y - c.y).length(); var s := 40 + minf(1, pow(d / 2300, 1.1)) * 560 if e.t == "kingdom" else d / 55
	for y in yam: if Vector2(yam[y].x - e.x, yam[y].y - e.y).length() < 700: s *= 0.88; break
	return maxf(4, s / FAST)
static func str_of(e: Dictionary) -> float:  # its strength now
	if e.t == "kingdom": return roundf(e.p * (1 + 0.08 * own.get(e.id, 0)))
	return maxf(e.p, roundf(power() * 0.02 * e.lv)) if e.t == "camp" else 0.0
static func send(e: Dictionary, c: Dictionary) -> String:
	if mar.size() >= mmax(): return "Бүх цуваа гарсан (%d/%d)" % [mar.size(), mmax()]
	if left(e.id) > 0: return "Одоохондоо боломжгүй"
	if mar.any(func(m) -> bool: return m.e.id == e.id): return "Энд цуваа очиж байна"
	if e.t in ["kingdom", "camp"] and army() < 1: return "Цэрэг алга. Хуаранд цэрэг сурга"
	HQ.did("wms"); mid += 1; mar.append({id = mid, e = e, x = e.x, y = e.y, t0 = GS.now(), d = trip(e, c), k = {node = "get", yam = "yam"}.get(e.t, "att"), here = false}); return ""
static func stay(m: Dictionary) -> bool: var s: float = GS.now() - m.t0; return s >= m.d and (m.k != "get" or s < m.d + 20 / FAST)
static func back(m: Dictionary) -> bool: return m.k == "get" and GS.now() - m.t0 > m.d + 20 / FAST
static func along(m: Dictionary) -> float: var s: float = GS.now() - m.t0; return clampf((2 * m.d + 20 / FAST - s) / m.d, 0, 1) if back(m) else clampf(s / m.d, 0, 1)
static func rest(m: Dictionary) -> float: var s: float = GS.now() - m.t0; return maxf(0, (2 * m.d + 20 / FAST if m.k == "get" else m.d) - s)
static func tick() -> Dictionary:  # once in a while; returns a march that has just reached its enemy
	var hit := {}; var keep := []
	for m in mar:
		if m.k == "att":
			keep.append(m); if rest(m) <= 0 and not m.here: m.here = true; hit = m
		elif rest(m) > 0: keep.append(m)
		elif m.k == "yam": yam[m.e.id] = m.e; var g := 150 + roundf(minf(2000, power() * 0.05)); GS.add("gold", g); EC.gain(10); GS.say("Ям нээгдлээ: ойрын зам 12% богиносно, +%s зоос" % GS.f(g)); GS.ver += 1
		else: var r: String = NR[int(m.e.r)]; var g := roundf(NODE[r][1] * m.e.lv * (1 + minf(2, power() / 1500))); GS.add(r, g); EC.gain(8); cd[m.e.id] = GS.now() + 240; GS.say("%s: +%s" % [NODE[r][0], GS.f(g)]); GS.ver += 1
	mar = keep; return hit
static func gain(e: Dictionary) -> Dictionary: var p := str_of(e); return {gold = roundf(p * (0.6 if e.t == "kingdom" else 0.5)), meat = roundf(p * 0.12), bi = mini(6, int(e.k) / 2 if e.t == "kingdom" and e.k < 12 else 4 if e.t == "kingdom" else int(e.lv))}
static func battle(main, m: Dictionary, done: Callable) -> bool:
	var e: Dictionary = m.e; var g := gain(e); var first: bool = e.t == "kingdom" and not own.has(e.id); mar.erase(m)
	var alt := (6.0 if first else 1.0) if e.t == "kingdom" else 1.0 if e.lv >= 4 else 0.0
	return fight(main, {n = e.n if e.n else "Дээрэмчид", p = str_of(e), ty = e.ty, kt = e.t, bi = g.bi, g = g.gold + (roundf(e.p) if first else 0.0), m = g.meat, alt = alt}, func(r: Dictionary) -> void:
		if r.win: cd[e.id] = GS.now() + (6 * 3600.0 if e.t == "kingdom" else 480.0); EC.gain(40 + 6 * int(e.k) if e.t == "kingdom" else 15 * int(e.lv)); if e.t == "kingdom": own[e.id] = own.get(e.id, 0) + 1
		done.call(r))
static var warned := false  # the warning for players without a clan comes first, every time
static func map(main) -> void:
	if EC.shut("wm"): main.win.say(EC.why("wm")); return
	if not here(): main.win.say("Зураг ачаалж байна"); return
	HC.open()
	if HC.my < 0 and not warned: warned = true; main.win.ask("nocl"); return
	warned = false; var h = load("res://m_host.gd").new(); main.start_war(h); h.open(); h.relay()
