class_name GS
# The village's state and the rules the windows need. Tables come from the current game (win.json, made by tools/wd.js).
# Test village only: nothing is saved and no server is asked (step 4).
static var D := {}
static var res := {}; static var bld := {}; static var upg := {}; static var an := {}; static var it := {}
static var ws := {}; static var tt := {}; static var trj = null; static var uj = null; static var gear := {}; static var tal := {}
static var sold := 0.0; static var brd := 0; static var buyd := 0; static var wk := {}; static var guards := 99; static var dead := 0; static var dead_t := 0.0; static var wauto := true; static var ver := 0
static var note: Callable   # shows a short message
static var changed: Callable  # a building got a new level
const GERS := ["ger", "ger2", "ger3", "ger4", "ger5"]; const WS := ["airag", "aaruul", "tos", "esgii", "buuz"]; const SUB := ["yard", "stable", "range"]

static func load_all() -> void:
	D = JSON.parse_string(Assets.raw("win.json").get_string_from_utf8())
	for k in D.res: res[k] = float(D.res[k])
	res.stone = float(D.res.get("stone", 7400)); res.meat = 12450.0; res.milk = 8320.0; res.wool = 6140.0; res.grain = 9870.0; res.wood = 15200.0; res.gold = 49160.0; res.alt = 5365.0
	for k in ["airag", "aaruul", "tos", "esgii", "buuz", "arkhi", "eezgii", "boortsog", "shirdeg", "guril"]: res[k] = 0.0
	for k in D.bld: bld[k] = int(D.bld[k].lv)
	D.bld.orders.sn = "Захиалгын байр"
	for k in D.animals: an[k] = int(D.animals[k])
	for k in WS: ws[k] = {m = 0, ready = 0.0, t = 0.0, n = 0, d = 0, b = 0.0}
	for k in D.wk: wk[k] = int(D.wk[k])
	for k in ["t_spr", "t_arc", "t_cav"]: tt[k] = [{t_spr = 260, t_arc = 190, t_cav = 210}[k], 0, 0, 0, 0, 0, 0, 0, 0, 0]
	for t in ["cav", "archer", "foot"]: gear[t] = {}
	tal = {l = {}, q = null, q2 = null, q2u = 0.0, ak = 4}
	dead = 0; dead_t = 0.0; guards = 99; wauto = true; EC.reset(); GX.start()

static var warp := 0.0  # tests move the clock forward
static func now() -> float: return Time.get_unix_time_from_system() + warp
static func lv(k: String) -> int: return bld.get(k, 0)
static func say(s: String) -> void:
	if note.is_valid(): note.call(s)

# ---- numbers and times, written as in the game
static func f(n: float) -> String:
	var s := str(int(floor(n))); var o := ""; var neg := s.begins_with("-"); if neg: s = s.substr(1)
	while s.length() > 3: o = "," + s.right(3) + o; s = s.left(-3)
	return ("-" if neg else "") + s + o
static func cn(n: float) -> String:
	n = floor(n)
	if n >= 999950: return "%.1fM" % (n / 1e6)
	if n >= 1e3: return ("%.0fK" if n >= 99950 else "%.1fK") % (n / 1e3)
	return str(int(n))
static func N(n: float) -> String: return f(n) if n < 1e5 else cn(n)
static func T(s: float) -> String:
	var q := int(maxf(0, ceil(s))); var h := q / 3600; var m := q % 3600 / 60
	return ("%d цаг" % h + (" %d мин" % m if m else "")) if h else ("%d мин" % m if m else "%d сек" % q)
static func tm(s: float) -> String:
	var q := int(maxf(0, ceil(s))); var h := q / 3600; var m := q % 3600 / 60; var c := q % 60
	return "%dц %dм %dс" % [h, m, c] if h else ("%dм %dс" % [m, c] if m else "%dс" % c)

# ---- store
static func cap() -> float: return roundf(D.cap[lv("horgo")] + BN.r("eco_cap"))
static func cap_of(k: String) -> float:
	if k in ["meat", "milk", "wool", "grain", "wood", "stone"]: return cap()
	return INF if k in ["gold", "alt"] else round(cap() / 10)
static func has(c: Dictionary) -> bool:
	for k in c: if res.get(k, 0.0) < c[k]: return false
	return true
static func pay(c: Dictionary) -> void: for k in c: res[k] -= c[k]
static func add(k: String, n: float) -> void: res[k] = minf(maxf(cap_of(k), res.get(k, 0.0)), res.get(k, 0.0) + n)
static func price(k: String) -> float: return D.items[k][1]
static func sell_mult() -> float: return D.sell[lv("market")] * BN.sell()
static func quota() -> float: return EC.quota()
static func sell(k: String, n: float) -> void:
	n = minf(floor(n), floor(res[k])); if n < 1: return
	var g := floorf(n * price(k) * sell_mult()); var left := maxf(0, quota() - sold)
	if g > left: g = left + floor((g - left) * 0.5)
	res[k] -= n; res.gold += g; sold += g; HQ.did("sell"); say("+%s зоос" % f(g))

# ---- buildings
static func upq() -> int: return 1 + (1 if lv("ger") >= 3 else 0) + (1 if lv("ger") >= 5 else 0)
static func bonus() -> float: var m := EC.mul(); return clampf(m / maxf(0.1, EC.mul_no_b()), 1, 1.6)  # the price of buildings follows the lasting bonuses of the income
static func costs(k: String) -> Dictionary:
	var L := lv(k); var b: Dictionary = D.bld[k]; var c := {}
	for q in [["gold", b.c], ["wood", b.w], ["stone", b.s], ["grain", b.get("g", [])], ["esgii", b.e]]:
		if q[1].size() > L and q[1][L] > 0: c[q[0]] = float(q[1][L])
	if lv("ger") < 6: c.erase("esgii")
	var g := mates(k); if k != "hureo" and (g.size() > 1 or not k in ["ger", k.rstrip("2345")] or k in ["modcex", "tarialan"]):  # fields, wood shops and small gers are raised together: the more there are, the dearer
		var o: float = (1 + 0.5 * (g.size() - 1)) / (2.5 if k == "ger5" else 2.0 if k.begins_with("ger") else 1.5 if k[-1] in "2345" else 1.0); if o != 1: for x in c: c[x] = roundf(c[x] * o)
	if c.has("gold") and L >= 4: c.gold = roundf(c.gold * bonus() / 10) * 10
	return c
static func up_time(k: String) -> float: return D.bld[k].t[lv(k)] / (1 + BN.r("bld_spd"))
static func low() -> Array:  # buildings below the main ger, lowest first; the three yards rise with the barracks, so they do not count
	var L := lv("ger"); var o := []
	for k in D.gerlow: if lv(k) > 0 and lv(k) < L and not k in SUB: o.append(k)
	o.sort_custom(func(a, b): return [upg.has(a), lv(a), D.gerlow.find(a)] < [upg.has(b), lv(b), D.gerlow.find(b)])
	return o
static func block(k: String) -> String:
	if k == "ger": var n := low().size(); return "Бусад %d барилга Lv %d болсон байх ёстой" % [n, lv("ger")] if n else ""
	if k in ["khk", "lsm", "hsm"]: return "Судалгаа"
	if mates(k).any(func(q): return q != k and upg.has(q)): return "Хамт сайжирч байна"
	return "Эхлээд Гэрээ Lv %d болго" % (lv("ger") + 1) if lv(k) >= lv("ger") else ""
static func lack(k: String) -> String:
	var L := lv(k); if L >= D.maxb: return "max"
	if k == "ger":
		var n := low().size(); if n: return "%d барилгыг Lv %d болго" % [n, L]
	elif mates(k).any(func(q): return q != k and upg.has(q)): return "Хамт сайжирч байна"
	elif L >= lv("ger"): return "Гол гэр Lv %d хэрэгтэй" % (L + 1)
	if upg.size() >= upq(): return "Барилгачин завгүй"
	var c := costs(k); var N2 := {gold = "Зоос", wood = "Мод", stone = "Чулуу", grain = "Тариа", esgii = "Эсгий"}
	for x in c: if res[x] < c[x]: return N2[x] + " дутуу"
	return ""
static func upgrade(k: String) -> bool:
	var w := lack(k)
	if w != "" or upg.has(k): say(w if w != "max" else "Дээд түвшинд хүрсэн"); return false
	pay(costs(k)); var t := now(); upg[k] = {start = t, end = t + up_time(k)}; ver += 1; return true
static func rush_cost(sec: float) -> int: return 0 if sec <= 180 else int(ceil(sec / 300))
static func rush(k: String) -> bool:
	if not upg.has(k): return false
	var c := rush_cost(upg[k].end - now())
	if res.alt < c: say("Алт хүрэхгүй байна"); return false
	res.alt -= c; upg[k].end = 0.0; step(); return true
# same buildings (fields, wood shops, small gers) have one level: raising one raises all built ones; the three army yards follow the barracks
static func mates(k: String) -> Array:
	if k == "hureo": return ["hureo", "yard", "stable", "range"]
	for g in [["tarialan", "tarialan2", "tarialan3", "tarialan4", "tarialan5"], ["modcex", "modcex2", "modcex3", "modcex4", "modcex5"], ["ger2", "ger3", "ger4", "ger5"]]:
		if k in g: return g.filter(func(q): return lv(q) > 0)
	return [k]
static func eff(k: String, L: int) -> Array:  # [[name, value]]
	var o := []; var s: String = D.bld[k].f[L] if L < D.bld[k].f.size() else ""
	var r := RegEx.create_from_string("\\([^)]*\\)"); s = r.sub(s, "", true)
	var v := RegEx.create_from_string("[+\\-]?\\d[\\d,.]*(/\\d+)?(%|/мин)?")
	for x in s.replace(", ", " · ").split(" · "):
		if x.begins_with("1 ширхэг "): o.append(["Нэгийг хийх", x.substr(9).replace("с", " сек")]); continue
		var m := v.search(x); if m == null: continue
		var t := (x.left(m.get_start()) + x.substr(m.get_end())).replace("  ", " ").strip_edges()
		o.append([t.left(1).to_upper() + t.substr(1), m.get_string()])
	return o
static func hm(k: String, L: int) -> int: return int(D.hm[0 if k == "ger" else 1][L])
static func people() -> Dictionary:
	var M := 0; for k in GERS: if lv(k) > 0: M += hm(k, lv(k))
	M = maxi(2, M + int(BN.r("cul_pop"))); var t := maxi(1, M - dead); var P := posts(); var g := clampi(mini(P, guards), 0, t - 1); return {t = t, m = M, g = g, P = P, w = maxi(1, t - g) - (1 if GX.otor != null else 0)}
static func posts() -> int:  # places for guards: the herds and every wood shop
	var ty := 0; for k in an: ty += int(an[k] > 0)
	var n := clampi(maxi(1 + lv("ger") / 3, ty), 1, 7); for k in EC.WOODS: if lv(k) > 0 and not GX.sites.has(k): n += 1
	return n
const WKS := ["modcex", "airag", "aaruul", "tos", "esgii", "buuz"]
static func staff() -> void:  # the free people go to the shop that is emptiest; with fewer people the fullest shop gives one back
	var L := WKS.filter(func(k): return lv(k) > 0 and not GX.sites.has(k)); var w: int = people().w; var s := 0
	for k in WKS:
		if wauto or not k in L: wk[k] = 0
		wk[k] = mini(int(wk.get(k, 0)), wslots(k)); s += wk[k]
	while s > w:
		var b := ""; for k in L: if wk[k] > 0 and (b == "" or wk[k] > wk[b]): b = k
		if b == "": break
		wk[b] -= 1; s -= 1
	while wauto and s < w:
		var b := ""; for k in L: if wk[k] < wslots(k) and (b == "" or wk[k] / float(wslots(k)) < wk[b] / float(wslots(b))): b = k
		if b == "": break
		wk[b] += 1; s += 1
static func pic(k: String) -> String: return D.bld[k].p[clampi(lv(k), 0, 25)]

# ---- workshops
static func wdef(k: String, m := -1) -> Dictionary:
	if m < 0: m = ws[k].m
	var d: Dictionary = D.ws[k]; return {inp = d.alt["in"], out = d.alt.id, t = float(d.alt.t)} if m else {inp = d["in"], out = d.out, t = float(d.t)}
static func wper(k: String) -> float: return wdef(k).t / (1 + 0.1 * (lv(k) - 1)) / (1 + BN.r("eco_proc")) / maxf(0.3, wspeed(k))
static func wbase(k: String) -> float: return 1.0 + (1 if lv(k) >= 6 else 0) + (1 if lv(k) >= 12 else 0)  # people for the full speed
static func wspeed(k: String) -> float:
	var bs := wbase(k); var n: float = wk.get(k, 0); return maxf(0.3, minf(1, n / bs)) + 0.12 * maxf(0, n - bs)
static func wslots(k: String) -> int: return 3 + (1 if lv(k) >= 6 else 0) + (1 if lv(k) >= 12 else 0)
static func wcost(k: String, n: float, m := -1) -> Dictionary:
	var u: Dictionary = wdef(k, m).inp; var o := {}; for x in u: o[x] = ceil(u[x] * n * (0.75 if lv(k) >= 15 else 1.0))
	return o
static func wleft(k: String) -> float: var s: Dictionary = ws[k]; return maxf(0, (s.n - s.d) * wper(k) - s.t) if s.n else 0.0
static func wmax(k: String) -> int:
	var s: Dictionary = ws[k]; var u := wcost(k, 1); var n := INF
	for x in u: n = minf(n, floor(maxf(0, res[x] - (EC.foodh() * 12 if k == "buuz" and x in ["grain", "meat"] else 0.0)) / u[x]))  # dumplings leave the army its food
	var used: float = floor(s.ready) + s.n - s.d; n = minf(n, 250 * lv(k) - used); n = minf(n, cap_of(wdef(k).out) - res[wdef(k).out] - used)
	var h := 12 if lv(k) >= 10 else 10 if lv(k) >= 5 else 8
	return int(maxf(0, minf(n, floor((h * 3600 - wleft(k)) / wper(k)))))
static func wstate(k: String) -> String: return "rdy" if ws[k].ready >= 1 else "run" if ws[k].n else "idle" if wmax(k) >= 1 else "lack"
static func wtake(k: String) -> float:
	var o: String = wdef(k).out; var n := minf(floor(ws[k].ready), floor(cap_of(o) - res[o])); if n > 0: res[o] += n; ws[k].ready -= n; HQ.did("col", int(n))
	return maxf(0, n)
static func worder(k: String, n := -1) -> int:
	var m := wmax(k); if n >= 0: m = mini(m, n)
	if m < 1 or (ws[k].ready >= 1 and not ws[k].n): return 0
	pay(wcost(k, m)); if not ws[k].n: ws[k].t = 0.0; ws[k].d = 0
	ws[k].n += m; HQ.did("wsq"); return m
static func wgo(k: String, n := -1) -> void:
	var a := wtake(k) if ws[k].ready >= 1 else 0.0; var b := worder(k, n); var nm: String = D.items[wdef(k).out][0]
	if a > 0 or b: say(nm + ": " + ", ".join(PackedStringArray((["+%s авлаа" % f(a)] if a > 0 else []) + (["дахин захиаллаа"] if b else []))))
	else: say(wlack(k))
static func wlack(k: String) -> String:
	if cap_of(wdef(k).out) - res[wdef(k).out] < 1: return "Агуулах дүүрэн"
	var c := wcost(k, 1); for x in c: if res[x] < c[x]: return D.items[x][0] + " дутуу"
	return "Цех дүүрэн ажиллаж байна"
static func wcancel(k: String) -> void:
	var s: Dictionary = ws[k]; var c := wcost(k, s.n - s.d); for x in c: res[x] += c[x]
	s.n = 0; s.d = 0; s.t = 0.0; say("Захиалга цуцлагдлаа: үлдсэн түүхий эд буцлаа")
static func wcut(k: String, sec: float) -> void: ws[k].t += minf(sec, wleft(k) + 1); wstep(k, 0)
static func wstep(k: String, dt: float) -> void:
	var s: Dictionary = ws[k]; if not s.n: return
	var p := wper(k); s.t += dt; var u := mini(int(s.t / p), s.n - s.d)
	if u > 0: s.d += u; s.t -= u * p; s.ready += u * (1.15 if lv(k) >= 10 else 1.0)
	if s.d >= s.n: s.n = 0; s.d = 0; s.t = 0.0; say("%s: захиалга бэлэн" % D.bld[k].n); ver += 1

# ---- time
static var last := 0.0; static var sv := -1
static func step() -> void:
	var t := now(); var dt := t - last if last else 0.0; last = t
	for k in upg.keys():
		if t >= upg[k].end:
			upg.erase(k); var L1: int = bld[k] + 1; for q in mates(k): bld[q] = L1
			ver += 1; HQ.did("up"); say("%s Lv %d боллоо" % [D.bld[k].n, bld[k]]); if changed.is_valid(): changed.call(k)
	for k in WS: wstep(k, dt)
	if trj != null and t >= trj.end: tt[trj.k][0] += trj.n; say("Сургалт дууслаа: +%d" % trj.n); trj = null; ver += 1
	if uj != null and t >= uj.end: tt[uj.k][uj.i] += uj.n; say("%d цэрэг ахилаа" % uj.n); uj = null; ver += 1
	for q in ["q", "q2"]: if tal[q] != null and t >= tal[q].end: tdone(q)
	if dead: dead_t += dt; if dead_t > 600: dead_t = 0.0; dead -= 1; ver += 1; say("Гэр бүлийн нэг хүн эргэн нэгдлээ")
	if sv != ver: sv = ver; staff()
	GX.step(dt); EC.step(dt)

# ---- research. A node: 5 levels; the Kharkhorum ones are single steps of a building
const WDB := {hk = "khk", ls = "lsm", hs = "hsm"}
static var tix := {}
static func tnode(id: String) -> Dictionary:
	if tix.is_empty():
		for b in D.tal.n: for n in D.tal.n[b]: tix[n.id] = n
	return tix[id]
static func tlv(n: Dictionary) -> int:
	if n.wd: return 5 if lv(WDB[n.wd]) > n.st else 0
	return int(tal.l.get(n.id, 0))
static func tpts(b: String) -> int:
	var s := 0; for n in D.tal.n[b]: s += (1 if tlv(n) else 0) if b == "w" else tlv(n)
	return s
static func twhy(n: Dictionary) -> String:
	if n.wd:
		if lv("ger") < 9: return "Гол гэр Lv 9 хэрэгтэй"
		var p := {ls = "hk", hs = "ls"}; if p.has(n.wd) and lv(WDB[p[n.wd]]) < 5: return "Эхлээд %s 5/5" % ("Хархорум" if n.wd == "ls" else "Лалын сүм")
		return "Өмнөх шатаа барь" if lv(WDB[n.wd]) < n.st else ""
	if tal.ak < n.tier + 1: return "Академи Lv %d хэрэгтэй" % (n.tier + 1)
	if n.par != null and tlv(n) < 1 and tlv(tnode(n.par)) < 1: return "Эхлээд: " + tnode(n.par).n
	return ""
static func tfast() -> float:  # research speed
	var v := 0.0; for i in 4: v += 0.01 * (1 + i * 0.6) * int(tal.l.get("tc5_%d" % i, 0))
	return 1.0 - minf(0.5, v)
static func tsecs(n: Dictionary) -> float: return maxf(10, roundf(n.s[tlv(n)] * tfast()))
static func tbusy(id: String) -> String:
	for q in ["q", "q2"]: if tal[q] != null and tal[q].id == id: return q
	return ""
static func tq2() -> bool: return tal.q2u > now()
static func tfree() -> String: return "q" if tal.q == null else "q2" if tal.q2 == null and tq2() else ""
static func tstart(id: String) -> bool:
	var a := id == "ak"; var c: Dictionary; var s: float
	if a: var k: Dictionary = D.tal.ak[tal.ak - 1]; c = k.c; s = roundf(k.s * tfast())
	else: var n := tnode(id); c = n.c[tlv(n)]; s = tsecs(n)
	if tfree() == "": say("Чөлөөтэй дараалал алга"); return false
	if not has(c): say("Нөөц хүрэхгүй байна"); return false
	pay(c); var q := tfree(); tal[q] = {id = id, end = now() + s, tot = s}; ver += 1; return true
static func trush(q: String) -> int: return maxi(1, ceili((tal[q].end - now()) / 300))
static func tnow(q: String) -> void:
	if tal[q] == null: return
	var c := trush(q); if res.alt < c: say("Алт хүрэхгүй байна"); return
	res.alt -= c; tal[q].end = 0.0; step()
static func tdone(q: String) -> void:
	var id: String = tal[q].id; tal[q] = null; ver += 1
	if id == "ak": tal.ak += 1; EC.passed(10); say("Академи Lv %d боллоо" % tal.ak); return
	tal.l[id] = int(tal.l.get(id, 0)) + 1; EC.gain(5); EC.passed(5); say("%s %d/5" % [tnode(id).n, tal.l[id]])
static func tbuild(n: Dictionary) -> void:
	var c: Dictionary = n.c[0]; if twhy(n) != "" or tlv(n): return
	if not has(c): say("Нөөц хүрэхгүй байна"); return
	pay(c); var k: String = WDB[n.wd]; bld[k] = lv(k) + 1; ver += 1; EC.passed(25); say("%s %d/5" % [n.nm, bld[k]]); if changed.is_valid(): changed.call(k)
static func tnext(b: String):  # first study that can start now
	for n in D.tal.n[b]: if tlv(n) < 5 and twhy(n) == "" and tbusy(n.id) == "": return n
	return null
