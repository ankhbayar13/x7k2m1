class_name HU
# State and rules of the HUD windows: profile, VIP, gifts, shop, friends, clan, menu. Tables come from the current game
# (hud.json, made by tools/hd_*.js). Test data only: nothing is saved, no server, nothing can be bought with real money.
static var D := {}; static var W  # W: win.gd
static var rk := {}; static var ps := {}; static var lg := {}; static var gf := {}; static var x := {}; static var vs := {}; static var once := {}
static func load_all(win) -> void:
	W = win; if D.size(): return
	HS.open()
	Assets._pak("res://hud0.pak"); D = JSON.parse_string(Assets.raw("hud.json").get_string_from_utf8()); Assets._pak("res://hud.pak")
	for k in D.at: GS.D.at[k] = D.at[k]
	reset()
static func reset() -> void:
	sample()
	rk = {p = 10, got = false}; ps = {p = 160, c = 1, vc = 0, vip = false}; lg = {i = 2, got = false}; gf = {d7 = 1, d7t = true, cal = 6, calt = true, lv = {5: 1}}; vs = {pk = false, b = {}}; once = {}
	x = {free = 0.0, pig = 9, sd = 0.0, tp = 0, qx = 3, sold = {}, og = GS.now() + 258000.0}

# Real money: the store gives the price text later (id -> "$4.99"). Until then no number is shown and the button is off.
static var PRICE := {}
static func price(id: String) -> String: return PRICE.get(id, "")
static func can_buy(id: String) -> bool: return PRICE.has(id)
static func buy(_id: String) -> void: pass  # the store's purchase starts here

# ---- numbers
static func K(n: float) -> String: return "%dK" % int(n / 1000) if n >= 1000 and fmod(n, 100) == 0 and fmod(n, 1000) == 0 else "%.1fK" % (n / 1000) if n >= 1000 and fmod(n, 100) == 0 else GS.f(n)
static func bal(r: float) -> bool: return GS.res.alt >= r
static func spend(a: float) -> bool:
	if GS.res.alt < a: GS.say("Алт хүрэлцэхгүй байна"); return false
	GS.res.alt -= a; return true
const NM := {gold = "Зоос", alt = "Алт", meat = "Мах", milk = "Сүү", wool = "Ноос", grain = "Тариа", wood = "Мод", stone = "Чулуу", airag = "Айраг", aaruul = "Ааруул", stn = "Чулуу", sh = "Баатрын хэлтэрхий", fsum = "Үнэгүй дуудлага", hero = "A баатар", exp = "Туршлага"}
const SP := {b = "Барилга", r = "Судалгаа", t = "Цэрэг"}; const ST := {"m5": "5м", "m15": "15м", "m30": "30м", "1": "1ц", "3": "3ц", "6": "6ц", "8": "8ц", "24": "24ц", "72": "72ц"}
# a reward is [kind, how many, extra]: res names, "it" + b1.., "rel" + stars, "stn", "sh", "fsum", "hero"
static func nm(r: Array) -> String:
	match r[0]:
		"it": return ("Хамгаалалт " + ST[r[2].substr(2)]) if r[2].begins_with("sd") else SP[r[2][0]] + " " + ST[r[2].substr(1)]
		"rel": return "%d★ сахиус" % r[2]
	return NM.get(r[0], r[0])
static func pic(r: Array) -> String:
	match r[0]:
		"it": return "u_x_shield" if r[2].begins_with("sd") else "u_g_sp_" + r[2][0]
		"rel": return "u_em_rel"
		"stn": return "u_em_stn"
		"sh": return "u_em_puz"
		"fsum": return "u_g_hbox"
		"hero": return "u_hp_boorchu"
	return "i_" + r[0]
static var hold = null  # "take everything": the prizes are gathered here and shown once
static func give(L: Array, t := "", s := "") -> void:
	for r in L:
		if GS.res.has(r[0]): GS.res[r[0]] += float(r[1])
		elif r[0] == "it": GS.it[r[2]] = int(GS.it.get(r[2], 0)) + int(r[1])
		elif r[0] == "rel":
			for i in int(r[1]): var c = HS.D.R.filter(func(q): return int(q.s) == int(r[2])).pick_random(); HS.rel[c.id] = int(HS.rel.get(c.id, 0)) + 1
		elif r[0] == "sh":  # pieces go to the strongest hero that still needs some
			var hl := HS.order().filter(func(h): return HS.has(h) and HS.star(h) < 6); if hl.size(): HS.sh[hl[0]] = HS.shn(hl[0]) + int(r[1])
		elif r[0] == "fsum": HS.fsum += int(r[1])
		elif x.has(r[0]): x[r[0]] += int(r[1])
	GS.ver += 1
	if hold != null: hold.append_array(L)
	elif t: W.find("rw").show(t, s, L)
static var vic := {}  # titles of the studies window that were taken
static var pt := {t = 0.0, last = []}  # the wheel: once in 24 hours (p32/patrol.js)
const WL := [[14, ["grain", 1500]], [12, ["alt", 30]], [14, ["wood", 1500]], [14, ["milk", 1500]], [8, ["fsum", 1]], [12, ["gold", 1500]], [21, ["gold", 700]], [5, ["alt", 100]]]
static func T2(s: float) -> String: var m := ceili(s / 60); return ("%d цаг " % (m / 60) if m >= 60 else "") + "%d мин" % (m % 60)
static func pleft() -> float: return maxf(0, pt.t + 86400 - GS.now())
static func spin() -> int:  # which part wins; the prize is handed over when the wheel stands still
	var r := randf() * 100; var i := 0; while i < 7 and r >= WL[i][0]: r -= WL[i][0]; i += 1
	pt.t = GS.now(); return i
static func won(i: int) -> void:
	var q: Array = WL[i][1]; var L := ga("wheel", q[1]) if q[0] == "alt" else [q.duplicate()]
	if not q[0] in ["alt", "gold", "fsum"]: var b: float = GS.res[q[0]]; L[0][1] = maxf(0, minf(maxf(b, GS.cap_of(q[0])), b + 1500) - b)
	pt.last = L
	if q[0] == "fsum": give(L); W.open("summon", W.key); GS.say("Үнэгүй дуудлага авлаа"); return
	give(L, "Өдрийн бэлэг", "Эргүүлгийн шагнал")
static func dict(d: Dictionary) -> Array:  # {gold: 5, res: {..}, relic: 3} -> rewards
	var o := []; if d.get("alt", 0): o.append(["alt", d.alt])
	if d.get("gold", 0): o.append(["gold", d.gold])
	for k in d.get("res", {}): o.append([k, d.res[k]])
	if d.has("relic"): o.append(["rel", 1, int(d.relic)])
	return o
static func gl(q: Array) -> Array:  # gift list of the gift centre
	return q.map(func(r): return {g = ["gold", r[1]], a = ["alt", r[1]], w = ["wood", r[1]], m = ["meat", r[1]], h = ["hero", 1]}.get(r[0], ["it", r[1], r[2]] if r[0] == "it" else ["rel", r[1], int(r[2])] if r[0] == "r" else r))

# ---- king's rank (VIP)
static func rlv() -> int:
	var l := 0; for i in D.rk.th.size(): if rk.p >= D.rk.th[i]: l = i
	return l
static func radd(n: int) -> void:
	var a := rlv(); rk.p += n; var b := rlv(); GS.ver += 1
	if b > a: var g: Array = D.rk.g[b][1]; give([["alt", g[0]], ["gold", g[1]]], "Lv %d · %s" % [b, D.rk.n[b]], "Хааны зэрэг ахилаа")
static func rgift() -> void:
	var l := rlv(); if l < 1 or rk.got: return
	rk.got = true; var g: Array = D.rk.g[l][0]; give(([["alt", g[0]]] if g[0] else []) + [["gold", g[1]]], "Өдрийн авдар")
# ---- season ladder
static func reached() -> int: return mini(20, int(ps.p) / 50)
static func pcan() -> bool: return reached() > (mini(ps.c, ps.vc) if ps.vip else ps.c)
static func pclaim() -> void:
	var o := {}; var n := reached()
	for i in n:
		var L := []
		if i >= ps.c: L += dict(D.pass.f[i])
		if ps.vip and i >= ps.vc: L += dict(D.pass.k[i])
		for r in L:
			var k := str(r[0]) + str(r[2] if r.size() > 2 else "")
			if o.has(k): o[k][1] += r[1]
			else: o[k] = r.duplicate()
	ps.c = maxi(ps.c, n); if ps.vip: ps.vc = n
	give(o.values(), "Хааны шагнал", "%d-р шат хүртэл" % n)
static func lclaim() -> void:
	if lg.got: return
	lg.got = true; var d: Dictionary = D.log[lg.i]; ps.p += BN.passn(20); give(dict(d), "%d-р өдрийн шагнал" % (lg.i + 1))
# ---- red dots
static func gcount() -> int:
	var n := (1 if gf.d7t and gf.d7 < 7 else 0) + (1 if gf.calt and gf.cal < 28 else 0)
	for q in D.gift.lv: if EC.pl >= q[0] and not gf.lv.has(int(q[0])): n += 1
	return n
static func vdots() -> Array: return [false, pcan(), not lg.got, rlv() >= 1 and not rk.got]

# ---- the player's card (sample numbers)
static var me := {}
static func sample() -> void:
	me = {id = 100001, sp = "npc1", fr = "0", bg = "0", bn = false, g = "m", name = "Тоглогч", nset = false, pvt = true, ti = "r0", b = 214, w = 139, ms = 4, ta = [46, 27], cp = [38, 33], er = 1240, hc = 16, md = {0: 1, 2: 1, 3: 1}, cl = "Туршилт клан", wr = 2, at = 1, rt = 0, tp = [["chinggis", 92, 61], ["mukhulai", 57, 35], ["khasar", 41, 26]], sg = [], hs = []}; mine()
static func mine() -> void:  # own heroes as they are now
	me.hs = HS.order().filter(func(h): return HS.has(h)); me.hc = me.hs.size(); me.er = CP.er; var L: Array = me.hs.duplicate(); L.sort_custom(func(a, b): return HS.power(a) > HS.power(b)); me.sg = L.slice(0, 3).map(func(h): return [h, roundi(HS.power(h))])
static func hn(id: String) -> String:
	for h in D.hero: if h[0] == id: return h[1]
	return ""
static func rank3(e: int) -> Dictionary:  # arena rank by points: name, step, stars
	var T: Array = D.rkt; var i := 0; for j in T.size(): if e >= T[j][1]: i = j
	var t: Array = T[i]; if i == T.size() - 1: return {i = i, n = t[0], c = t[3], st = 0}
	var a: float = t[1] if i else 850.0; var b: float = T[i + 1][1]; var d := int(t[2]); var ww := (b - a) / d; var dv := clampi(d - int(floorf(maxf(0, e - a) / ww)), 1, d); var d0 := a + (d - dv) * ww
	return {i = i, n = t[0] + " " + ["", "I", "II", "III", "IV", "V"][dv], c = t[3], st = clampi(int(floorf((e - d0) / (ww / 5))), 0, 5)}
# other players: made up for the test, no real people
static var folk := []
static func other(i: int) -> Dictionary: return folk[i]
static func friend(p: Dictionary) -> void:
	match int(p.get("f", 0)):
		0: p.f = 2; GS.say("Хүсэлт явлаа")
		1: p.f = 0; GS.say("Найзаас хаслаа")
		3: p.f = 1; GS.say("Найз боллоо")
	GS.ver += 1
# Gold (Алт) is rare: most rewards keep a share of it and pay the rest in coins (balGA in bal/bal.js)
static func paid(src: String, n: float) -> float:  # handed over at once; returns the gold bars that were kept
	var a := 0.0; for r in ga(src, n): GS.res[r[0]] += r[1]; if r[0] == "alt": a = r[1]
	return a
static func mix(P: Dictionary, src: String) -> Dictionary:  # a prize {gold, alt, ..}: the bars that are not kept become coins
	if P.get("alt", 0.0) > 0: var a: float = P.alt; P.alt = 0.0; for r in ga(src, a): P[r[0]] = P.get(r[0], 0.0) + r[1]
	return P
const GA := {war = 0.0, order = 0.0, winter = 0.0, cw = 0.0, wk = 0.5, once = 0.5, wheel = 0.5, camp = 0.5, dqx = 0.0, wkq = 0.0, gift = 0.0}
static func ga(src: String, n: float) -> Array:
	var k := 0.0 if GA[src] == 0 else minf(n, maxf(1, roundf(n * GA[src]))); return ([["alt", k]] if k > 0 else []) + ([["gold", (n - k) * 300 * maxi(1, GS.lv("ger"))]] if n > k else [])
static func sum(L: Array) -> Array:  # the same thing twice becomes one
	var o := []; for r in L:
		var q := o.filter(func(z): return z[0] == r[0] and z.size() == 2 and r.size() == 2)
		if q: q[0][1] += r[1]
		else: o.append(r.duplicate())
	return o
