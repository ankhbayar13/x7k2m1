class_name WG
# The wars: tables and pictures (war.pak, made by tools/war), what the village's army is worth, who can be attacked, what a war costs and brings.
# Same numbers as index.html (b3Army, wmBattle, rtsEnd) and bal/bal.js. Sample state only: nothing is saved.
static var D := {}
static var cd := {}; static var own := {}; static var raids := 0; static var day := -1; static var stars := {}; static var won := 0
const K := {t_spr = "foot", t_arc = "archer", t_cav = "cav"}; const KIND := {foot = "inf", heavy = "inf", archer = "arch", cav = "cav"}
const RT := {archer = [0.8, 1.1, 1.3], cav = [1.0, 1.0, 0.9], heavy = [1.7, 0.9, 1.3], foot = [1.1, 0.9, 1.0]}
const EB := 1.0326086956521738; const PER := 18.3; const DAY := 3; const SKB := [0, 7, 18, 32, 51, 72, 98]; const SEA := 22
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
static func tpow(k: String) -> float:  # a rank is worth a third more than the one below
	var p := 0.0; for i in GS.tt[k].size(): p += GS.tt[k][i] * PER * pow(1.3, i)
	return p
static func squad(n := 5) -> Array:
	HS.open(); var L := []
	for id in HS.own: L.append(id)
	L.sort_custom(func(a, b) -> bool: return HS.power(a) > HS.power(b)); return L.slice(0, n)
static func power() -> float:
	var p := 0.0
	for id in squad(): p += HS.power(id)
	for k in K: p += tpow(k)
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
		var P := {gold = float(E.get("g", 0)), meat = float(E.get("m", 0)), alt = float(E.get("alt", 0)), stn = 3.0 + mini(6, int(E.get("bi", 0)))}
		for k in P: if P[k] > 0: GS.res[k] = GS.res.get(k, 0.0) + roundf(P[k]); out.prize.append([k, roundf(P[k])])
	for k in L: out.lost[KIND[K[k]]] = L[k]
	return out
static func left(id: String) -> float: return maxf(0, cd.get(id, 0.0) - GS.now())
static func today() -> int:
	var d := int(GS.now() / 86400); if d != day: day = d; raids = 0
	return DAY - raids
static func locked(k: String) -> bool: return k == "se"
static func sub(k: String) -> String:
	match k:
		"cm": return "Аймгуудыг нэгтгэ"
		"tr": return "Өнөөдөр %d / %d дайралт" % [today(), DAY]
		"wm": return "Улс орнуудыг эзэл"
		"ar": return "Гурван баатраараа тулалд"
		"cl": return "Кланаараа нэгдэж тулалд"
	return "Түүхэн аяны 22-р бүлгийн дараа нээгдэнэ"
