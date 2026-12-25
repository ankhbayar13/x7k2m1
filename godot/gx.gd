class_name GX
# Rules of the smaller windows, taken from the current game: placing buildings, orders, the caravan's trade, winter,
# far pasture, feast and medicine, hospital, speed-up items, the player's seal. Test village only, nothing is saved.
static var world  # world.gd
static var shift := 0.0  # seconds added to the clock of the seasons, for tests
static var sites := {}; static var placed := {}
static var orders := []; static var trips := []; static var ord_t := 0.0
static var otor = null; static var otlog = null; static var who := -1
static var prep := {yr = -1, pts = 0.0}; static var zdone := -1; static var zlog = null
static var hurt := {}; static var heal = null; static var pick := {}
static var herb := 26.0; static var med := 1; static var feasts := 0; static var bank := 0.0;
static var seal := PackedByteArray(); static var seal_on := true

static func start() -> void:
	sites = {}; orders = []; trips = []; otor = null; heal = null; ord_t = 0.0
	# things to try the windows with
	GS.it = {bm5 = 6, bm15 = 3, bm30 = 2, b1 = 3, b3 = 1, b8 = 1, rm5 = 4, rm30 = 2, r1 = 2, r8 = 1, tm5 = 5, tm15 = 2, t1 = 3, t3 = 1, t8 = 1}
	hurt = {t_spr = [14, 0, 0, 0, 0, 0, 0, 0, 0, 0], t_arc = [9, 0, 0, 0, 0, 0, 0, 0, 0, 0], t_cav = [6, 0, 0, 0, 0, 0, 0, 0, 0, 0]}
	GS.res.airag = maxf(GS.res.airag, 260); GS.res.buuz = maxf(GS.res.buuz, 130); GS.res.tos = maxf(GS.res.tos, 60)
	zdone = yr() if ph() == "winter" else -1
	while orders.size() < 3: orders.append(new_order())
static func now() -> float: return GS.now()
static func nm(k: String) -> String: return GS.D.items[k][0] if GS.D.items.has(k) else {gold = "Зоос", stone = "Чулуу", alt = "Алт"}.get(k, k)
static func upd() -> void: GS.ver += 1

# ---- placing and moving buildings
static func breq(k: String) -> int: return int(GS.D.breq.get(k, 1))
static func bcost(k: String) -> Dictionary:
	var c: float = GS.D.bld[k].base; var o := {gold = c}
	if breq(k) >= 5: o.wood = roundf(c * 0.2)
	if breq(k) >= 9: o.stone = roundf(c * 0.2)
	return o
static func bwhy(k: String) -> String:
	 # why it cannot be placed now
	if placed.has(k): return "Энэ барилга аль хэдийн байна"
	if GS.lv("ger") < breq(k): return "Гол гэр Lv %d" % breq(k)
	var p := {lsm = "khk", hsm = "lsm"}
	if p.has(k):
		var q: String = p[k]; if not placed.has(q) or sites.has(q): return "Эхлээд %s барь" % ("Хархорум" if q == "khk" else "Лалын сүм")
		if GS.lv(q) < 5: return "%s 5/5 болгоно" % ("Хархорум" if q == "khk" else "Лалын сүм")
	return ""
static func black(k: String) -> String:
	var c := bcost(k); for q in c: if GS.res[q] < c[q]: return nm(q) + " дутуу"
	return ""
static func btime(k: String) -> float: return roundf((20 + GS.D.bld[k].base * 0.5) / (1 + BN.r("bld_spd")))
static func put(k: String) -> void:
	GS.pay(bcost(k)); sites[k] = {start = now(), end = now() + btime(k)}; upd(); GS.say("Ажилчин барьж эхэллээ")
static func site_rush(k: String) -> void:
	var c := GS.rush_cost(sites[k].end - now()); if GS.res.alt < c: GS.say("Алт хүрэхгүй байна"); return
	GS.res.alt -= c; sites[k].end = 0.0; upd(); step(0.0)
static func site_done(k: String) -> void:
	sites.erase(k); var L := 1; for q in GS.mates(k): L = maxi(L, GS.lv(q))
	GS.bld[k] = maxi(L, GS.lv(k)); upd(); GS.say("%s баригдлаа" % GS.D.bld[k].n); if world: world.ready_b(k)

# ---- order house
const FIRM := ["Бишбалыгийн уйгур пүүс", "Бухарын арилжаачид", "Янжоугийн худалдааны пүүс", "Табризын дэлгүүр", "Кашгарын лангуу", "Кайсоны наймааны пүүс", "Хотаны худалдаачид", "Самаркандын дэлгүүр"]
static func ol() -> int: return GS.lv("orders")
static func steps(a: int, b: int) -> int: return (1 if ol() >= a else 0) + (1 if ol() >= b else 0)
static func cart() -> String: return "ox" if ol() <= 5 else "horse" if ol() <= 12 else "camel"
static func carts() -> int: return 1 + steps(10, 20)
static func omax() -> int: return 3 + steps(10, 20)
static func trip() -> float: return maxf(30, roundf(110 - 3.2 * ol()))
static func new_order() -> Dictionary:
	var pool := ["meat", "milk", "wool", "grain", "wood"]; for k in GS.WS: if GS.lv(k) > 0: pool.append(k)
	pool.shuffle(); var need := {}; var val := 0.0; var mul := (1 + (GS.lv("ger") - 1) / 2) * (1 + 0.1 * maxi(0, ol() - 1))
	for i in 1 + steps(6, 13): need[pool[i]] = roundf((randi_range(10, 25) if GS.price(pool[i]) < 3 else randi_range(2, 5)) * mul)
	for k in need: val += need[k] * GS.price(k)
	return {firm = randi() % 8, need = need, val = val, alt = (2 if ol() >= 13 else 1) if randf() < 0.18 else 0}
static func gain(o: Dictionary) -> float: return roundf(o.val * GS.sell_mult() * 2.2 * (1 + 0.025 * (ol() - 1)) + 10)
static func send(o: Dictionary) -> void:
	if not GS.has(o.need): GS.say("Бараа дутуу"); return
	if trips.size() >= carts(): GS.say("Тэрэг замд явж байна"); return
	GS.pay(o.need); trips.append({firm = o.firm, gold = gain(o), alt = o.alt, start = now(), end = now() + trip()}); orders.erase(o); ord_t = 30.0; upd(); HQ.did("ord"); GS.say("Тэрэг гарлаа")

# ---- the visiting caravan. m: who came, how much more for the wanted thing, charms for sale
const M := [["Алтан улсын наймаачин", ["meat", "wool", "tos"], 1.9, 0.12, 0.0, [24000, 30000], [56000, 62000], [0, 0]], ["Уйгур, Хорезмын наймаачин", ["esgii", "wool", "aaruul"], 2.0, 0.18, 0.03, [24000, 30000], [56000, 62000], [160000, 180000]],
	["Арабын наймаачин", ["airag", "tos", "buuz"], 2.3, 0.30, 0.08, [24000, 30000], [56000, 62000], [160000, 180000]], ["Европын наймаачин", ["airag", "tos", "buuz"], 2.5, 1.0, 0.15, [30000, 36000], [68000, 76000], [200000, 230000]]]
const TR := ["meat", "milk", "wool", "grain", "wood", "airag", "aaruul", "tos", "esgii", "buuz", "arkhi", "eezgii", "boortsog", "shirdeg", "guril"]
static func caravan_in(i: int) -> Dictionary:
	var m: Array = M[i]; var o := []
	for s in [1, 2, 3]:
		if s > 1 and randf() >= m[1 + s]: continue
		var L: Array = GS.D.rel.filter(func(r): return int(r.s) == s); var c: Array = m[4 + s]; o.append({r = L.pick_random(), price = roundf(randf_range(c[0], c[1]) / 100) * 100, sold = false})
	return {n = m[0], want = m[1].pick_random(), hi = m[2], offers = o}
static func tprice(k: String) -> float: var g: Dictionary = world.caravan.g; return GS.price(k) * (g.hi if k == g.want else 1.35) * GS.sell_mult()
static func tsell(k: String) -> void:
	var v := floorf(floorf(GS.res[k]) * tprice(k)); if v < 1: return
	GS.res[k] = 0.0; GS.res.gold += v; GS.say("+%s зоос" % GS.f(v))
static func tbuy(o: Dictionary) -> void:
	if o.sold or GS.res.gold < o.price: return
	GS.res.gold -= o.price; o.sold = true; HS.open(); HS.rel[o.r.id] = int(HS.rel.get(o.r.id, 0)) + 1; GS.say(o.r.n + " авлаа")

# ---- winter. A game year is 2 hours, everyone has the same winters
const SL := 1800.0; const ZN := ["Хэвийн өвөл", "Хөнгөн зуд", "Дунд зуд", "Хар зуд"]; const ZB := [0.0, 0.12, 0.25, 0.40]; const GIVE := {grain = [20.0, 20.0], wool = [20.0, 12.0], esgii = [5.0, 20.0]}
static func ct() -> float: return now() + shift
static func yr() -> int: return int(floor(ct() / (4 * SL)))
static func sev() -> int: var h := sin((yr() + 7) * 12.9898) * 43758.5453; var r := h - floorf(h); return 0 if r < 0.25 else 1 if r < 0.60 else 2 if r < 0.88 else 3
static func wstart() -> float: return (yr() * 4 + 3) * SL
static func ph() -> String: var i := int(floor(ct() / SL)) % 4; return "winter" if i == 3 else ("warn" if wstart() - ct() <= 450 else "autumn") if i == 2 else "far"
static func herd() -> int: return sum(GS.an)
static func need() -> float: return maxf(30, sev() * (40 + 4 * herd()))
static func pts() -> float: return prep.pts if prep.yr == yr() else 0.0
static func loss(q: float) -> int:
	var pr: float = ZB[sev()] * (0.6 if GS.lv("hashaa") > 0 else 1.0) * (1 - 0.85 * q); var n := 0
	for k in GS.an: n += int(floor(GS.an[k] * pr))
	return n
static func give(k: String, all: bool) -> void:
	var g: Array = GIVE[k]; var nd := need(); if sev() < 1 or not ph() in ["autumn", "warn"] or pts() >= nd: return
	if GS.res[k] < g[0]: GS.say(nm(k) + " дутуу"); return
	if prep.yr != yr(): prep = {yr = yr(), pts = 0.0}
	var x := minf(ceilf((nd - prep.pts) / g[1]), floorf(GS.res[k] / g[0])) if all else 1.0
	GS.res[k] -= g[0] * x; prep.pts = minf(nd, prep.pts + g[1] * x); GS.say("Бэлтгэл %d%%" % roundi(100 * prep.pts / nd))
static func winter() -> void:
	if zdone == yr(): return
	zdone = yr(); var s := sev(); if s < 1: zlog = {sev = 0, lost = 0, saved = 0, q = 0}; GS.say("Хэвийн өвөл боллоо. Зуд болохгүй"); return
	var q := minf(1, pts() / need()); var l := loss(q); var l0 := loss(0.0); var pr: float = ZB[s] * (0.6 if GS.lv("hashaa") > 0 else 1.0) * (1 - 0.85 * q); for k in GS.an: GS.an[k] -= int(floor(GS.an[k] * pr))
	var t := "%s. %d мал үхлээ" % [ZN[s], l]
	if s >= 2 and randf() < (0.15 if GS.lv("ger") >= 3 else 0.35) * (1 - q) and GS.D.pop.t > 2: GS.D.pop.t -= 1; t += ", 1 хүн даарч нас барлаа"
	if q >= 1: GS.res.alt += 1; t += ". Бэлтгэл бүрэн: +1 Алт"
	zlog = {sev = s, lost = l, saved = maxi(0, l0 - l), q = roundi(q * 100)}; upd(); GS.say(t)

# ---- far pasture
const PM := {meat = 3.37, milk = 4.4, wool = 3.37, gold = 3.37}; const OT := {2: [0.10], 8: [0.25], 24: [0.5]}
static func sent() -> Dictionary:
	var o := {}; for k in GS.an: if GS.an[k] > 0: o[k] = maxi(1, roundi(GS.an[k] * 0.4))
	return o
static func sum(o: Dictionary) -> int:
	var n := 0; for k in o: n += int(o[k])
	return n
static func ot_why() -> String:
	if GS.lv("hashaa") < 1: return "Эхлээд малын хашаа барь"
	if herd() < 3: return "Дор хаяж 3 мал хэрэгтэй"
	return "Дор хаяж 2 хүн хэрэгтэй" if GS.people().w < 2 else ""
static func ot_go(h: int) -> void:
	if otor != null or ot_why() != "": return
	var s := sent(); otor = {t0 = now(), t1 = now() + h * 3600, h = h, who = who, sent = s}; upd(); GS.say("%d мал отор явлаа" % sum(s))
static func ot_cost() -> int: return maxi(1, ceili((otor.t1 - now()) / 3600)) * 2
static func ot_rush() -> void:
	var c := ot_cost(); if GS.res.alt < c: GS.say("Алт хүрэхгүй байна"); return
	GS.res.alt -= c; ot_end()
static func ot_end() -> void:
	var O: Dictionary = otor; otor = null; var n := sum(O.sent); var r := randf(); var pw := 0.08 if GS.lv("hureo") > 0 else 0.18; var kind := "wolf" if r < pw else "great" if r < pw + 0.22 else "ok"
	var fr: float = {wolf = 0.10, great = 0.40, ok = 0.25}[kind]; var lim := roundf((4 * GS.cap() + 600) * {wolf = 0.4, great = 1.0, ok = 0.7}[kind]); var g := {}
	for x in PM:
		var v := 0.0; for k in O.sent: v += GS.D.an[k][x] * O.sent[k] * PM[x]
		g[x] = minf(lim, roundf(v * O.h * 60 * fr)); GS.res[x] += g[x]
	var born := 0; var lost := 0; var cap1 := int(GS.D.pencap[GS.lv("hashaa")])
	if kind == "wolf":
		for i in maxi(1, roundi(n * 0.15)): for k in O.sent: if O.sent[k] > 0 and GS.an[k] > 0: GS.an[k] -= 1; O.sent[k] -= 1; lost += 1; break
	else:
		for i in int(n * OT[int(O.h)][0]) + (1 if kind == "great" else 0): for k in GS.an: if GS.an[k] < cap1 and GS.an[k] > 0: GS.an[k] += 1; born += 1; break
	otlog = {who = O.who, kind = kind, gain = g, born = born, lost = lost}; upd()
	GS.say({wolf = "Чоно дайрч %d мал алдлаа" % lost, great = "Сайхан бэлчээр таарлаа. %d төл" % born, ok = "Отороос ирлээ. %d төл" % born}[kind])

# ---- feast, medicine, hospital
static func income() -> float:
	 # gold in an hour
	var v := 0.0; for k in GS.an: v += GS.an[k] * (GS.D.an[k].meat * PM.meat * GS.price("meat") + GS.D.an[k].milk * PM.milk * GS.price("milk") + GS.D.an[k].wool * PM.wool * GS.price("wool")) * 60 * GS.sell_mult() + GS.an[k] * GS.D.an[k].gold * PM.gold * 60
	return maxf(1000, v)
static func fcost() -> Dictionary: var G := maxi(1, GS.lv("ger")); return {gold = roundf(income() * 0.25 * pow(1.2, feasts) / 10) * 10, airag = 10.0 * G, buuz = 5.0 * G}
static func feast() -> void:
	if feasts >= 5 or not GS.has(fcost()): return
	GS.pay(fcost()); feasts += 1; HS.open(); GS.res.stn += 1; GS.say("Найр боллоо. +1 Ид шидийн чулуу")
static func mcost(n: int) -> Dictionary: return {tos = 2.0 * n, gold = 50.0 * n * maxi(1, GS.lv("hureo"))}
static func make(n: int) -> void: GS.pay(mcost(n)); med += n; GS.say("%d эм хийлээ" % n)
static func herbs() -> float: return 1 + GS.lv("healer") * 0.5
static func hcap() -> int: return roundi(40 + 10 * herbs())
static func hgold(n: int) -> float: return 50.0 * n * maxi(1, GS.lv("hureo"))
static func brew(n: int) -> void: herb -= 5 * n; GS.res.gold -= hgold(n); med += n; GS.say("%d эм хийлээ" % n)
static func mheal() -> int: return 20 + 15 * maxi(1, GS.lv("healer"))
static func su(a: Array) -> int:
	var s := 0; for v in a: s += int(v)
	return s
static func hsum() -> int:
	var s := 0; for k in hurt: s += su(hurt[k])
	return s
static func hroom() -> int: return maxi(100 + 300 * GS.lv("healer"), roundi(0.3 * WG.acap()))
static func cure() -> void:
	var tot := hsum(); if med < 1: return
	if tot < 1: GS.say("Шархтан алга"); return
	var left := mini(mheal(), tot); var n := 0
	for k in hurt:
		var tk := mini(su(hurt[k]), roundi(float(left) * su(hurt[k]) / tot))
		for i in 10: var x := mini(hurt[k][i], tk); hurt[k][i] -= x; GS.tt[k][i] += x; tk -= x; n += x
	med -= 1; GS.say("%d шархтан эдгэрлээ" % n)
static func hcalc() -> Dictionary:
	var c := {gold = 0.0, meat = 0.0, wood = 0.0}; var t := 0.0; var n := 0
	for k in hurt:
		var tw := su(hurt[k]); var q: int = pick.get(k, 0); if q < 1 or tw < 1: continue
		for i in 10:
			var m := roundi(float(q) * hurt[k][i] / tw); var f := 1 + 0.4 * i; c.gold += m * 2 * f; c["wood" if k == "t_arc" else "meat"] += m * f; t += m * 0.5 * f; n += m
	for k in c: c[k] = ceilf(c[k])
	return {c = c, n = n, t = maxf(1, ceilf(t / (1 + 0.2 * maxi(0, GS.lv("healer") - 1))))}
static func hgo() -> void:
	var q := hcalc(); if heal != null or q.n < 1 or not GS.has(q.c): return
	HQ.did("heal"); var A := {}
	for k in hurt:
		var tw := su(hurt[k]); var want: int = pick.get(k, 0); A[k] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
		for i in 10: var x := mini(mini(hurt[k][i], want), ceili(float(pick.get(k, 0)) * hurt[k][i] / maxi(1, tw))); A[k][i] = x; hurt[k][i] -= x; want -= x
	GS.pay(q.c); heal = {arr = A, n = q.n, start = now(), end = now() + q.t}; pick = {}; upd()
static func hskip() -> int: return maxi(1, ceili((heal.end - now()) / 300))
static func hnow() -> void:
	var c := hskip(); if GS.res.alt < c: GS.say("Алт хүрэхгүй байна"); return
	GS.res.alt -= c; heal.end = 0.0; step(0.0)

# ---- speed-up items: b building, r research, t soldiers and workshops
const SZ := [["m5", "5м", 300], ["m15", "15м", 900], ["m30", "30м", 1800], ["1", "1ц", 3600], ["3", "3ц", 10800], ["6", "6ц", 21600], ["8", "8ц", 28800]]; const ST := {b = "Барилга", r = "Судалгаа", t = "Цэрэг, цех"}
# a job: "b:ger" "s:khk"(site) "r:q" "t:trj" "t:uj" "h:" (hospital) "w:airag" (workshop)
static func kind(j: String) -> String: return {b = "b", s = "b", r = "r"}.get(j[0], "t")
static func job(j: String):
	var k := j.substr(2)
	match j[0]:
		"b": return GS.upg.get(k)
		"s": return sites.get(k)
		"r": return GS.tal[k]
		"h": return heal
		"t": return GS.trj if k == "trj" else GS.uj
	return null
static func left(j: String) -> float:
	if j[0] == "w": return GS.wleft(j.substr(2))
	var q = job(j); return maxf(0, q.end - now()) if q != null else 0.0
static func cut(j: String, s: float) -> void:
	var L := left(j)
	if j[0] == "w": GS.wcut(j.substr(2), s)
	else: job(j).end -= s
	if s > L and j[0] == "w" and s - L >= 60: bank += s - L
	upd(); GS.step()
static func jobs(t: String) -> Array:
	var o := []; for k in GS.upg: o.append("b:" + k)
	for k in sites: o.append("s:" + k)
	for q in ["q", "q2"]: if GS.tal[q] != null: o.append("r:" + q)
	if GS.trj != null: o.append("t:trj")
	if GS.uj != null: o.append("t:uj")
	if heal != null: o.append("h:")
	for k in GS.WS: if GS.ws[k].n > 0: o.append("w:" + k)
	return o.filter(func(j): return kind(j) == t and left(j) > 1)
static func jname(j: String) -> String:
	var k := j.substr(2)
	match j[0]:
		"b": return "%s Lv %d" % [GS.D.bld[k].sn, GS.lv(k) + 1]
		"s": return GS.D.bld[k].n
		"r": return "Академи" if GS.tal[k].id == "ak" else GS.tnode(GS.tal[k].id).n
		"h": return "Эмчилгээ"
		"w": return GS.D.items[GS.wdef(k).out][0]
	return "Цэрэг сургалт" if k == "trj" else "Цэрэг ахиулалт"
static func use(j: String, i: int) -> void:
	var k := kind(j) + str(SZ[i][0]); if GS.it.get(k, 0) < 1 or left(j) <= 0: return
	GS.it[k] -= 1; GS.say("%s хурдаслаа" % SZ[i][1]); cut(j, SZ[i][2])
static func usebank(j: String) -> void:
	var u := minf(bank, ceilf(left(j))); bank -= u
	if bank < 60: bank = 0.0
	GS.say("%s хурдаслаа" % GS.tm(u)); GS.wcut(j.substr(2), u + 1); upd()
static func plan(t: String, rem: float, free: float) -> Dictionary:
	 # the fewest items that finish it
	var r := rem; var h := []; var u := [0, 0, 0, 0, 0, 0, 0]; for q in SZ: h.append(int(GS.it.get(t + str(q[0]), 0)))
	for i in range(6, -1, -1): while r > free and h[i] > 0 and r >= SZ[i][2]: h[i] -= 1; u[i] += 1; r -= SZ[i][2]
	while r > free:
		var b := -1; for i in 7: if h[i] > 0 and SZ[i][2] >= r - free: b = i; break
		if b < 0: for i in range(6, -1, -1): if h[i] > 0: b = i; break
		if b < 0: break
		h[b] -= 1; u[b] += 1; r -= SZ[b][2]
	var s := []; for i in range(6, -1, -1): if u[i]: s.append("%s ×%d" % [SZ[i][1], u[i]])
	return {use = u, left = maxf(0, r), txt = "  ".join(PackedStringArray(s))}
static func doplan(j: String) -> void:
	var t := kind(j); var p := plan(t, left(j), 0.0); var s := 0.0; for i in 7: s += p.use[i] * SZ[i][2]; GS.it[t + str(SZ[i][0])] = GS.it.get(t + str(SZ[i][0]), 0) - p.use[i]
	if s > 0: GS.say("Хурдаслаа"); cut(j, s)

static func step(dt: float) -> void:
	var t := now(); for k in sites.keys(): if t >= sites[k].end: site_done(k)
	for q in trips.filter(func(x): return t >= x.end): trips.erase(q); GS.res.gold += q.gold; GS.res.alt += q.alt; upd(); GS.say("Захиалга хүрлээ. +%s зоос" % GS.f(q.gold))
	while orders.size() < 2: orders.append(new_order())
	if orders.size() < omax(): ord_t += dt; if ord_t >= 45: ord_t = 0.0; orders.append(new_order()); upd()
	if otor != null and t >= otor.t1: ot_end()
	if heal != null and t >= heal.end:
		for k in heal.arr: for i in 10: GS.tt[k][i] += heal.arr[k][i]
		GS.say("%d цэрэг эдгэрлээ" % heal.n); heal = null; upd()
	herb = minf(hcap(), herb + herbs() * dt / 3600)
	if ph() == "winter": winter()
	if world and world.main_full(): world.caravan.step(dt)
