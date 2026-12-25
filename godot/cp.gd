class_name CP
# The hero wars: chapters of history, tribe raids, the 3v3 arena. Tables and pictures in camp.pak (tools/war/mk_camp.py, camp_json.py).
# Same numbers as index.html (CAMP, campRwP), bal/rk.js (ayNeed, KB, KN, HK) and hf/lb/aya.js (stars). Sample state only: nothing is saved.
static var D := {}
static var done := [{}, {}]; static var at := 0; static var hard := false; static var team := []; static var stm := 0.0; static var stt := 0.0
const KB := [1.0, 1.0, 1.0, 1.0, 1.18, 1.29, 1.32, 1.51, 2.35, 2.61, 2.02, 2.29, 1.77, 2.98, 2.94, 2.85, 3.3, 2.86, 3.27, 5.13, 4.52, 4.62, 4.2, 4.8, 4.96, 5.29, 4.2, 5.85, 4.89, 4.54]
const KN := [1.0, 1.0, 1.0, 1.0, 1.14, 1.33, 1.56, 1.82, 2.22, 2.46, 2.56, 2.77, 2.85, 2.77, 3.23, 3.4, 3.48, 3.67, 3.67, 4.63, 4.86, 4.71, 5.0, 5.34, 6.06, 5.61, 5.93, 6.59, 6.62, 6.49]
const HK := [9.0, 7.7, 7.7, 6.2, 5.7]; const HI := [0, 7, 14, 22, 29]
static func here() -> bool:
	HS.open(); if D.is_empty() and Assets.has("camp.json"): D = JSON.parse_string(Assets.raw("camp.json").get_string_from_utf8()); _sample()
	return not D.is_empty()
static func _sample() -> void:  # the sample village is in the middle of the story
	for c in 7: for s in ns(c): done[0]["%d:%d" % [c, s]] = 3 if (c * 7 + s) % 5 else 2
	for s in 3: done[0]["7:%d" % s] = 3 - s % 2
	at = 7; bx = {"0:7:2": {a = 0, r = {gold = roundf(D.rw[7][2] * 0.45), meat = roundf(D.rw[7][2] * 0.12)}, x = [["stn", 4.0, ""]], t = ""}}
static func ns(c: int) -> int: return int(D.C[c].ns)
static func st(c: int, s: int, h := false) -> int: return int(done[int(h)].get("%d:%d" % [c, s], 0))
static func cleared(c: int, h := false) -> int:
	var n := 0; while n < ns(c) and st(c, n, h): n += 1
	return n
static func got(c: int, h := false) -> int:
	var n := 0; for s in ns(c): n += st(c, s, h)
	return n
static func opened(c: int, h := false) -> bool: return (all_done() if c == 0 else cleared(c - 1, true) == ns(c - 1)) if h else c == 0 or cleared(c - 1) == ns(c - 1)
static func all_done() -> bool: return cleared(29) == ns(29)
static func sname(c: int, s: int) -> String: return D.C[c].who if s == ns(c) - 1 else "Тэргүүний цэрэг" if s == ns(c) - 2 else D.sn[mini(s, D.sn.size() - 1)]
static func need(c: int, s: int, h := false) -> float: return (D.needh if h else D.need)[c][s]
static func ek(c: int, b: bool, h: bool) -> float:  # how much stronger the army really is than the shown number
	if not h: return (KB if b else KN)[c]
	var j := 0; while j < 3 and c > HI[j + 1]: j += 1
	return lerpf(HK[j], HK[j + 1], clampf(float(c - HI[j]) / (HI[j + 1] - HI[j]), 0, 1)) * (1.05 if not b else 1 / 1.2 if c == 29 else 1.0)
static func pow_(T: Array) -> float:
	var p := 0.0; for id in T: p += HS.power(id)
	return p
# at most two in the back row (archers, helpers), three in front, of them two guards and two attackers
static func why(T: Array, id: String) -> String:
	var n := {b = 0, d = 0, a = 0}
	for x in T + [id]: var k: String = D.cls[x]; n["d" if k == "heavy" else "a" if k == "cav" else "b"] += 1
	var c: String = D.cls[id]
	if n.b > 2 and c != "heavy" and c != "cav": return "Ард эгнээнд 2 хүртэл Нумтан, Дэмжигч"
	if n.d > 2 and c == "heavy": return "Хамгаалагч 2-оос олон болохгүй"
	if n.a > 2 and c == "cav": return "Довтлогч 2-оос олон болохгүй"
	return "Урд эгнээнд 3 хүртэл" if n.d + n.a > 3 and c in ["heavy", "cav"] else ""
static func mine() -> Array: var L := HS.own.keys().filter(func(i) -> bool: return HS.has(i)); L.sort_custom(func(a, b) -> bool: return HS.power(a) > HS.power(b)); return L
static func best(n := 5) -> Array:
	var T := []; for id in mine(): if T.size() < n and (n < 5 or why(T, id) == ""): T.append(id)
	return T
static func _heroes(F: HB, T: Array, bond := 1.0) -> void:
	for id in T: F.hero(id, HS.power0(id) * bond, 0, HS.mul(id), HS.lv(id), HS.star(id), HS.sl.get(id, [1, 1, 1, 1]))
static func fight(c: int, s: int, h: bool, T: Array) -> HB:  # one battle of a chapter
	var F := HB.new(); F.D = D; _heroes(F, T, WG.bond(T)); var b := s == ns(c) - 1; var p := need(c, s, h)
	F.soldiers(p * ek(c, b, h), 5, D.C[c].g, 6 if h else mini(6, (c * 4 + mini(s, 3)) / 4)); if b: F.chief(c, h, D.C[c].who, pow_(T), p)
	F.start(); return F
# ---- strength to fight: 75, each battle takes 15, one comes back in 90 s
const STM := 75.0; const COST := 15.0
static func energy() -> float: var e := STM - stm; return e if e >= STM else minf(STM, e + (GS.now() - stt) / 90)  # stm = how much was missing at stt
static func spend() -> bool:
	var e := energy(); if e < COST: GS.say("Тэнхээ хүрэхгүй: %d / %d" % [e, STM]); return false
	stm = STM - e + COST; stt = GS.now(); return true
static var free_at := 0.0
static func fill(n: float, top: float) -> void: var e := energy(); stm = STM - minf(top, e + n); stt = GS.now()
static func base_pt(c: int, s: int) -> int: return (c + 1) * 10 * (3 if s == ns(c) - 1 else 1)  # rating points of one battle
static func points() -> int:
	var t := 0.0; for c in 30: for s in ns(c): var w := st(c, s, false); if w: t += base_pt(c, s) * (1 + 0.5 + (1 if w > 1 else 0) + (2 if w > 2 else 0))
	return roundi(t)
static func first() -> int:  # the chapter that is being fought now
	for c in 30: if opened(c, false) and cleared(c) < ns(c): return c
	return 29
# ---- prizes of a chapter: a new star brings its own part (2nd 20%, 3rd 30%), without a new one a tenth
# what is won waits in a chest on the board until it is opened: a = stars before, r = gold, meat, gold bars, x = the rest [picture, number, name]
static var bx := {}; static var just := -1
static func _bk(c: int, s: int, h: bool) -> String: return "%d:%d:%d" % [int(h), c, s]
static func box(c: int, s: int, h: bool) -> Dictionary: return bx.get(_bk(c, s, h), {})
static func empty(b: Dictionary) -> bool: return b.is_empty() or (b.x.is_empty() and not b.r.values().any(func(v) -> bool: return v >= 1))
static func _box(c: int, s: int, h: bool) -> Dictionary:
	var k := _bk(c, s, h); if not bx.has(k): bx[k] = {a = st(c, s, h), r = {}, x = [], t = ""}
	return bx[k]
static func _put(b: Dictionary, P: Dictionary) -> void: for k in P: if P[k] >= 1: b.r[k] = b.r.get(k, 0.0) + roundf(P[k])
static func claim(c: int, s: int, h: bool) -> Dictionary:
	var b := box(c, s, h); bx.erase(_bk(c, s, h)); var L := []
	for k in ["gold", "meat", "alt"]: if b.r.get(k, 0.0) >= 1: GS.res[k] = GS.res.get(k, 0.0) + b.r[k]; L.append([{gold = "coin", meat = "meat", alt = "alt"}[k], b.r[k], " Алт" if k == "alt" else ""])
	L.append_array(b.x); GS.ver += 1; return {l = L, note = b.t}
static func crew() -> Array: var T := team.filter(func(i) -> bool: return HS.has(i)); return T if T.size() else best()
static func base(c: int, s: int, h: bool) -> Array:
	if h:
		var a := 0; var o := 0; for i in 30: a += ns(i); if i < c: o += ns(i)
		var p := 400000 * pow(10.4, float(o + s) / (a - 1)) * (1.5 if s == ns(c) - 1 else 1.0); return [roundf(p * 0.12), roundf(p * 0.03)]
	return [roundf(D.rw[c][s] * 0.45), roundf(D.rw[c][s] * 0.12)]
static func stars(F) -> int: var a: int = F.live(0).size(); var n: int = F.side(0).size(); return 3 if a >= n else 2 if a >= ceili(n * 0.6) else 1
static func give(P: Dictionary) -> Array:
	var o := []; for k in P: if P[k] >= 1: GS.res[k] = GS.res.get(k, 0.0) + roundf(P[k]); o.append([k, roundf(P[k])])
	GS.ver += 1; return o
static func win(c: int, s: int, h: bool, F) -> Dictionary:
	HQ.did("win"); var n := stars(F); var o := st(c, s, h); var b := base(c, s, h); var k := (1.0 if o == 0 else 0.0) + (0.2 if o < 2 and n > 1 else 0.0) + (0.3 if o < 3 and n > 2 else 0.0); if k == 0: k = 0.1
	var P := {gold = b[0] * k, meat = b[1] * k, stn = 3.0 + (6 if h else mini(6, (c * 4 + mini(s, 3)) / 4)), alt = 0.0}; var boss := s == ns(c) - 1; var R := {n = n, first = o == 0, end = boss and o == 0 and not h, note = ""}
	if boss and o == 0 and not h: P.gold += 1000 * (c + 1); P.alt = 3.0 + c; HU.mix(P, "camp"); EC.gain(80)
	if o == 0 and not h: EC.gain(15 + 5 * s)
	var rl := {}; if R.end: rl = _end(c, R)
	R.o = o; var B := _box(c, s, h); var stn: float = P.stn; P.erase("stn"); _put(B, P); if stn: GS.res.stn = GS.res.get("stn", 0.0) + stn; B.x.append(["stn", stn, ""])
	if rl: B.x.append(["hrl_" + rl.id, 1.0, " " + rl.n + " " + "★".repeat(int(rl.s))])
	if R.note: B.t = R.note
	just = c if R.end else -1; done[int(h)]["%d:%d" % [c, s]] = maxi(o, n); GS.ver += 1; return R
# the end of a chapter for the first time: its hero, a one-star charm, shards for one of the team; after 16, 20, 25 a hero to choose, after 30 the closing page
static var hpick := {}; static var ended := {}; static var word := ""
static func gift(id: String, k: int) -> bool:  # shards; stars go up by themselves, as in the current game
	HS.sh[id] = HS.shn(id) + k; var up := false
	while HS.can_star(id): HS.sh[id] = HS.shn(id) - HS.stc(id); HS.own[id] = HS.star(id) + 2; up = true
	return up
static func join(id: String) -> void:
	if HS.has(id): gift(id, 3)
	else: HS.own[id] = 1; HS.lvl[id] = 1
static func charm(st_: int) -> Dictionary:
	var P: Array = HS.D.R.filter(func(r) -> bool: return int(r.s) == st_); if P.is_empty(): return {}
	var r: Dictionary = P.pick_random(); HS.rel[r.id] = int(HS.rel.get(r.id, 0)) + 1; return r
static func free3() -> Array:  # three heroes the player has not got, the better ones first
	var L := HS.ids.filter(func(q) -> bool: return not HS.has(q) and q != "jamukha" and q != "yesukhei" and D.cls[q] != "support").map(func(q) -> Array: return [-HS.H[q].s + randf_range(-1.5, 1.5), q]); L.sort(); return L.slice(0, 3).map(func(q) -> String: return q[1])
static func prize(c: int) -> String: return "yesukhei" if c == 29 else D.C[c].hero  # the hero who joins after chapter c; Yesukhei: the winter feast that gave him is not in the app (the player chose this)
static func _end(c: int, R: Dictionary) -> Dictionary:
	var N := ["Үйлдвэрлэл +3%"]; var id := prize(c); word = ""
	if id: N.append(("%s: +3 хэлтэрхий" if HS.has(id) and c == 29 else "%s танд нэгдлээ!") % HS.H[id].n); join(id)
	var j := 1; for q in 30: if q != c and cleared(q) >= ns(q): j += 1
	if j == 8: N.append("8 аймаг нэгдлээ! Их Монгол Улс байгуулагдлаа. Одоо том аймгууд гарч ирлээ.")
	if j == 13: N.append("Бүх аймаг нэгдлээ! Дэлхийн ертөнцийн рейтинг нээгдлээ.")
	R.note = " · ".join(PackedStringArray(N))
	if c in [15, 19, 24]: hpick = {c = c, o = free3()}
	elif c >= 13:
		var L := crew().filter(func(q) -> bool: return HS.star(q) < 6)
		if L: var q: String = L.pick_random(); var k := 3 + (c - 13) / 3; var up := gift(q, k); word = "%s: +%d хэлтэрхий%s" % [HS.H[q].n, k, " · од нэмэгдлээ!" if up else ""]
	if c == 29: HU.paid("once", 500); ended = {r = charm(5)}
	return charm(1) if c < 13 or c in [17, 21, 25] else {}
static func sweep(c: int, s: int, h: bool) -> bool:  # three stars: the prize without a fight
	if st(c, s, h) < 3 or not spend(): return false
	var b := base(c, s, h); _put(_box(c, s, h), {gold = b[0] * 0.3, meat = b[1] * 0.3}); return true
static func camp(main, c: int, s: int, h: bool) -> void:
	if not here() or not opened(c, h) or s > cleared(c, h): return
	if NV.FAC.has(c) and not h: NV.start(main, c, s, "camp"); return  # chapters 23-25 are fought at sea
	if energy() < COST: GS.say("Тэнхээ хүрэхгүй: %d / %d" % [energy(), STM]); return
	var b := s == ns(c) - 1; var T := team.filter(func(i) -> bool: return HS.has(i)); if T.is_empty(): T = best()
	var rq: String = D.C[c].req if b and not h and HS.has(D.C[c].req) else ""
	_open(main, {k = "cm", c = c, s = s, h = h, bg = "camp/hb_" + D.C[c].bg, name = D.C[c].n, sub = sname(c, s), need = need(c, s, h), boss = b, team = T, req = rq, n = 5,
		make = func(L: Array) -> HB: team = L; return fight(c, s, h, L), pay = spend, end = func(F: HB) -> Dictionary: return win(c, s, h, F) if F.won else {}})
static func _open(main, E: Dictionary) -> void: var x = load("res://f_host.gd" if E.k == "cm" else "res://h_host.gd").new(); main.start_war(x); x.open(E); x.relay()

# ---- tribe raids: the beaten tribes of the story and the Tatar camp, three a day; soldiers go along
static func tribes() -> Array:
	var L := GS.lv("ger"); var O := [{n = "Татар отог", p = maxf(120, roundf(0.6 * WG.power())), g = 150.0 + L * 45, m = 40.0 + L * 12, bi = mini(6, L / 6), c = 6}]
	for c in 30: if cleared(c) == ns(c): var p := need(c, ns(c) - 1); O.append({n = D.C[c].n, p = roundf(p * 1.05), g = roundf(D.rw[c][-1] * 0.45), m = roundf(D.rw[c][-1] * 0.12), bi = mini(6, c), c = c})
	return O
static func raid(main, e: Dictionary) -> void:
	if WG.today() < 1: GS.say("Өнөөдрийн 3 дайралт дууссан"); return
	if WG.army() < 1: GS.say("Цэрэг алга. Хуаранд цэрэг сурга"); return
	_open(main, {k = "tr", bg = "camp/hb_" + D.C[e.c].bg, name = e.n, sub = "Аймгийн дайн", need = e.p, boss = false, team = best(), req = "", n = 5, army = true,
		make = func(L: Array) -> HB: return _raid(e, L), pay = func() -> bool: WG.raids += 1; return true, end = _raid_end.bind(e)})
static func _raid(e: Dictionary, T: Array) -> HB:
	var F := HB.new(); F.D = D; _heroes(F, T, WG.bond(T))
	for k in WG.K:
		var p := WG.tpow(k); if p <= 0: continue
		var ty: String = WG.K[k]; var L := F.U.filter(func(u) -> bool: return u.type == ty or (ty == "foot" and u.type == "heavy")); var no := L.is_empty(); if no: L = F.U
		p *= (0.85 if no else 1.1) / L.size(); for u in L: var d: Array = HB.BT[u.type]; u.mx += p * 14 * d[0]; u.hp = u.mx; u.atk += p * 0.5 * d[1]
	F.soldiers(e.p, 5, D.C[e.c].g, e.bi); F.start(); return F
static func _raid_end(F: HB, e: Dictionary) -> Dictionary:
	var hp := 0.0; for u in F.live(0): hp += u.hp
	var fr := hp / maxf(1, F.p0); var my := {inf = {frac = fr}, cav = {frac = fr}, arch = {frac = fr}}; var L := WG.lose(my, F.won); var n := 0
	for k in L: n += L[k]
	if F.won: HQ.did("win"); EC.gain(40); if HQ.c.size(): HQ.c.won = HQ.c.get("won", 0) + 1
	return {prize = give(HU.mix({gold = float(e.g), meat = float(e.m), stn = 3.0 + e.bi, alt = 1.0}, "war")) if F.won else [], note = "Цэрэг алдсан: %s" % GS.f(n) if n else ""}

# ---- «Тэмцээн» of the menu: three opponents a day, fought like a raid but without losses
static func tour(main, o: Dictionary) -> void:
	if WG.army() < 1: GS.say("Цэрэг алга. Хуаранд цэрэг сурга"); return
	_open(main, {k = "to", bg = "camp/hb_" + D.C[o.c].bg, name = o.n, sub = "Тэмцээн", need = o.p, boss = false, team = best(), req = "", n = 5, army = true, make = func(L: Array) -> HB: return _raid(o, L), pay = BN.tpay,
		end = func(F: HB) -> Dictionary: var s := BN.tend(F.won, o); return {prize = give({gold = o.g, meat = o.m, alt = 1.0}) if F.won else [], note = s + " · Нийт %d" % BN.tu.r}})
# ---- 3v3 arena: points (Elo), five free fights and five for gold a day; the opponents are samples
const LG := [["Дайчин", 0, "a8916b"], ["Аравтын дарга", 1100, "c58b4a"], ["Зуутын дарга", 1300, "c9d3dc"], ["Мянгатын дарга", 1500, "ffd24a"], ["Түмэнтийн ноён", 1700, "7fe3d4"], ["Баатар", 1900, "7fb4ff"], ["Их Хаан", 2100, "ff8a5a"]]
const NICK := ["Мөнхбаяр", "Тэмүүлэн", "Хүслэн", "Билгүүн", "Анударь", "Хулгана нь", "Өнөрбаяр", "Сансар", "Энхжин", "Баатарсайхан", "Номин", "Тал нутаг"]
static var er := 1180; static var sn := 6; static var aw := 7; static var al := 4; static var an := 0; static var ad := -1; static var afw := false; static var trio := []; static var opp := []
static func ali() -> int:
	var i := 0; while i < 6 and er >= LG[i + 1][1]: i += 1
	return i
static func aday() -> void: var d := int(GS.now() / 86400); if d != ad: ad = d; an = 0; afw = false
static func tri() -> Array:
	trio = trio.filter(func(i) -> bool: return HS.has(i)); if trio.size() != 3: trio = mine().slice(0, 3)
	return trio
static func tpow3(T: Array) -> float:
	var p := 0.0; for i in T: p += HS.power0(i)
	return maxf(120, p)
static func rivals() -> Array:
	aday(); var P := tpow3(tri()); if opp.size() == 3 and absf(opp[0].P - P) < P * 0.05: return opp
	opp = []; var N := NICK.duplicate(); N.shuffle(); var lv := 0.0
	for i in trio: lv += HS.lv(i) / 3.0
	for j in 3:
		var ids := HS.ids.filter(func(q) -> bool: return q != "yesukhei"); ids.shuffle(); var T := []
		for c in ["heavy", "cav", "archer"]: for i in ids: if D.cls[i] == c or (c == "archer" and D.cls[i] == "support"): T.append(i); break
		var tp: float = roundf(P * [0.85, 1.0, 1.2][j] * randf_range(0.97, 1.03)); var H := []; var w := []; var sw := 0.0
		for i in 3: w.append(randf_range(0.8, 1.2)); sw += w[i]
		for i in 3: H.append({id = T[i], p = tp * w[i] / sw, lv = clampi(int(lv) + [-2, 0, 2][j], 1, 30)})
		opp.append({n = N[j], tp = tp, er = er + [-120, 10, 150][j] + randi() % 40, h = H, P = P, j = j})
	return opp
static func apts(o: Dictionary) -> Array: return [[5, 30], [20, 20], [35, 10]][0 if o.tp / tpow3(tri()) < 0.96 else 1 if o.tp / tpow3(tri()) < 1.06 else 2]
static func afight(o: Dictionary, T: Array) -> HB:
	var F := HB.new(); F.ar = true; F.D = D; F.manual = true; F.slow = [0.15, 0.12, 0.09, 0.06, 0.03, 0.01, 0.0][ali()]
	for id in T: var m := _charm(id); F.hero(id, HS.power0(id), 0, m, HS.lv(id), HS.star(id), HS.sl.get(id, [1, 1, 1, 1]))
	var ms := 0.0; var mk := 0.0; var mc := 0.0  # a rival has stars, skills and charms like the player's own
	for id in T: ms += HS.star(id) / 3.0; mc += (_charm(id)[0] + _charm(id)[1]) / 6.0; for q in HS.sl.get(id, [1, 1, 1, 1]): mk += q / 12.0
	var sk := []; for i in 4: sk.append(maxi(1, roundi(mk)))
	for h in o.h: F.hero(h.id, h.p, 1, [mc, mc], h.lv, roundi(ms), sk)
	F.start(); return F
static func _charm(id: String) -> Array:  # charms help less here
	var a := 1.0; var h := 1.0
	for q in HS.heq.get(id, []):
		if HS.R[q].st == "atk": a += HS.R[q].v / 300.0
		else: h += HS.R[q].v * 0.0047
	return [a, h]
static func arena(main, o: Dictionary) -> void:
	aday(); if an >= 10: GS.say("Өнөөдөр 10 тулаан хийлээ. Маргааш дахин"); return
	if an >= 5 and GS.res.alt < 20: GS.say("Алт хүрэхгүй байна"); return
	_open(main, {k = "ar", bg = "camp/hb_tarena", name = o.n, sub = "3v3 арена", need = o.tp, boss = false, team = tri().duplicate(), req = "", n = 3, make = func(L: Array) -> HB: trio = L.duplicate(); return afight(o, L),
		pay = _apay, end = _aend.bind(o)})
static func _apay() -> bool:
	if an >= 5: GS.res.alt -= 20
	an += 1; sn += 1; HQ.did("ta"); return true
static func _aend(F: HB, o: Dictionary) -> Dictionary:
	var q := apts(o); er = maxi(0, er + (q[0] if F.won else -q[1])); opp = []; HU.me.er = er; BN.best = maxi(BN.best, er); var P := {}
	if F.won:
		HQ.did("win"); aw += 1; P.alt = 1.0; if not afw: afw = true; P.gold = maxf(200, o.tp * 0.3); P.alt = 3.0; EC.passed(10)
	else: al += 1
	return {prize = give(HU.mix(P, "war")), note = ("+%d оноо" % q[0] if F.won else "−%d оноо" % q[1]) + " · Нийт %d" % er}
