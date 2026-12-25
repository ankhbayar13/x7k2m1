class_name EC
# The village works by itself: herds, fields, wood, stone, food and pay of the army, training yards, what gathered while away,
# the player's level, what a level opens, the ages and the daily turn. Rules and numbers of the current game (index.html rate, tick,
# offline, addXP; bal/eco.js, bal/bal.js, bal/wsq.js). Called once a second from GS.step, never every frame. Nothing is saved.
const HERD := ["meat", "milk", "wool", "gold"]; const AWAY_M := 0.3; const AWAY_W := 0.1; const FPL := [0, 1, 2, 4, 6, 8]; const GROW := 45.0
const FIELD := ["tarialan", "tarialan2", "tarialan3", "tarialan4", "tarialan5"]; const WOODS := ["modcex", "modcex2", "modcex3", "modcex4", "modcex5"]
const TRB := {stable = ["t_cav", {meat = 4.0, gold = 6.0}, "Морьт цэрэг"], range = ["t_arc", {wood = 6.0, gold = 8.0}, "Харваач"], yard = ["t_spr", {meat = 3.0, gold = 8.0}, "Явган цэрэг"]}
const HAND := 115.0  # seconds the people need for sowing and harvest together: one harvest in 160 s, what the game itself counts for an absence
const TAKE := {milk = 150.0, wool = 100.0}  # how often the people carry milk and wool in by themselves (measured in the current game)
static var pl := 18; static var xp := 0.0; static var pend := {}; static var farm := {}; static var tr := {}; static var tm := {}
static var hungry := false; static var told := {}; static var touch := 0.0; static var eat := 0.0; static var dk := 0; static var wkk := 0; static var age_seen := 0
static var sea := -1; static var up := {}; static var off := {}; static var q := []; static var gone := {s = 0.0, g = {}}; static var fx: Callable  # fx(building, text): a number that rises over a building

static func reset() -> void:
	pl = 18; xp = 1200.0; pend = {meat = 180.0, milk = 90.0, wool = 60.0, gold = 40.0}; farm = {st = 1, t = 20.0}; tr = {yard = 0.0, stable = 0.0, range = 0.0}; tm = {milk = 0.0, wool = 40.0}
	sea = season(); hungry = false; told = {}; touch = GS.now(); eat = 0.0; cuts = []; up = {}; off = {}; q = []; dk = day(); wkk = CW.week(); age_seen = age(); gone = {s = 0.0, g = {}}
static func fresh() -> void:  # a new player's village (fresh() of the current game)
	for k in GS.res: GS.res[k] = 0.0
	for k in ["meat", "milk", "wool", "grain", "wood"]: GS.res[k] = 150.0
	GS.res.gold = 600.0; GS.res.alt = 20.0; for k in GS.bld: GS.bld[k] = 0
	GS.bld.ger = 1; for k in GS.an: GS.an[k] = 0
	GS.an.honi = 3; for k in GS.tt: GS.tt[k] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	for k in GX.hurt: GX.hurt[k] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	GS.tal.l = {}; GS.tal.ak = 1; GS.it = {}; GS.guards = 0; reset(); pl = 1; xp = 0.0; pend = {meat = 0.0, milk = 0.0, wool = 0.0, gold = 0.0}; farm = {st = 0, t = 0.0}; age_seen = 0; GS.ver += 1

# ---- how much in a minute
static func season() -> int: return int(floor(GX.ct() / GX.SL)) % 4  # 0 spring .. 3 winter
static func joined() -> int:  # tribes united: the finished chapters, all 30 at the very end
	if CP.D.is_empty(): return HQ.chap()
	var c := CP.first(); return c + 1 if CP.cleared(c) >= CP.ns(c) else c
static func mul_no_b() -> float: return 1 + 0.2 * (GS.lv("ger") - 1) + 0.04 * GS.lv("ovoo") + 0.03 * GS.lv("well") + 0.03 * njoin()
static func bon() -> float: return BN.r("eco_prod") + (0.1 if HU.ps.get("vip", false) else 0.0) + (0.02 * HU.rlv() if HU.D.size() else 0.0)
static func mul() -> float: return mul_no_b() + bon()
static var jn := -1  # tests may set the number of joined tribes
static func njoin() -> int: return jn if jn >= 0 else joined()
static func rate() -> Dictionary:
	var r := {}; var m := mul(); var s := season()
	for x in HERD:
		var v := 0.0; for k in GS.an: v += GS.an[k] * float(GS.D.an[k][x])
		r[x] = v * m
	if s == 3: var z := 0.75 if GS.lv("hashaa") > 0 else 0.5; for x in ["meat", "milk", "wool"]: r[x] *= z
	elif s == 1: r.milk *= 1.3
	elif s == 2: r.meat *= 1.25; r.wool *= 1.1
	return r
static func full_s() -> float: return (12 + (HU.rlv() if HU.D.size() else 0)) * 3600.0  # as long as the village works without its master
static func top(x: String, r: Dictionary) -> float: return 150 + r[x] * full_s() / 60
static func awk(s: float, m: float) -> float: return (300 + (s - 300) * m) / s if s > 300 else 1.0
static func wood() -> float:
	var v := 0.0; for k in WOODS: if GS.lv(k) > 0 and not GX.sites.has(k): v += 5 + 5 * GS.lv(k)
	return v
static func stone() -> float: var L := GS.lv("modcex"); return 0.0 if L < 6 else (6.0 + 6 * L) * (2 if L >= 12 else 1)
static func fields() -> float:
	var v := 0.0; for k in FIELD: var L := GS.lv(k); if L > 0 and not GX.sites.has(k): v += FPL[mini(L, 5)] * (1 + 0.25 * (L - 1))
	return v
static func grain_off() -> float: return 10 * fields() * 0.5 * 0.75 * (1 + BN.r("eco_farm"))
static func grain() -> float:  # the average while the player is here
	var s := season(); return 0.0 if s == 3 else 10 * fields() * (1.5 if s == 2 else 1.0) * 60 / (HAND + GROW / ((1.2 if s == 0 else 1.0) * (1 + BN.r("eco_farm"))))
static func foodh() -> float:  # grain the army eats in an hour, the same of meat
	var g := 0.0; for k in GS.tt: for i in 10: g += int(GS.tt[k][i]) * 0.5 * sqrt(i + 1)
	return g
static func payh() -> float:  # gold in an hour: from the 4th grade on
	var g := 0.0; for k in GS.tt: for i in range(3, 10): g += int(GS.tt[k][i]) * (i + 1)
	return g
static func herd_h() -> float:  # what the herd brings in an hour, in gold
	var r := rate(); var v := 0.0; for x in ["meat", "milk", "wool"]: v += r[x] * 60 * GS.price(x) * GS.sell_mult()
	return v
static func quota() -> float: return maxf(20000, roundf(herd_h() * 12))
static func income() -> float: return maxf(1000, herd_h() + rate().gold * 60)

# ---- a second passes; or a long absence at once
static func put(k: String, n: float) -> float:
	var v := clampf(n, 0, maxf(0, GS.cap_of(k) - GS.res[k])); GS.res[k] += v; return v
static func work(s: float) -> void:
	var away := s > 30; s = minf(s, full_s()); var r := rate(); var mn := s / 60; var hr := s / 3600; var kM := awk(s, AWAY_M); var fd := foodh(); var wg := payh()
	for x in HERD: pend[x] = minf(top(x, r), pend[x] + r[x] * mn * kM)
	put("stone", stone() * mn); put("wood", wood() * mn * awk(s, AWAY_W)); yards(s)
	if away: put("grain", grain_off() * mn); GS.res.grain = maxf(0, GS.res.grain - fd * hr)
	else: field(s); eat += s; if eat >= 5: _eat(eat / 3600); eat = 0.0
	_meat(fd * hr * kM); _pay(wg * hr * kM)
static func field(s: float) -> void:
	if GS.lv("tarialan") < 1 or GX.sites.has("tarialan"): return
	var sn := season()
	match int(farm.st):
		0: farm.t += s; if farm.t >= HAND / 2: farm = {st = 1, t = 0.0}
		1: if sn != 3: farm.t += s * (1.2 if sn == 0 else 1.0) * (1 + BN.r("eco_farm")); if farm.t >= GROW: farm = {st = 2, t = 0.0}
		2: farm.t += s; if farm.t >= HAND / 2: var n := put("grain", 10 * fields() * (1.5 if sn == 2 else 1.0) * (0.5 if GS.now() - touch > 300 else 1.0)); farm = {st = 0, t = 0.0}; rise("tarialan", "+%d" % n if n >= 1 else ""); HQ.did("col", int(n))
static func _eat(h: float) -> void:
	var n := foodh() * h; if n <= 0: hungry = false; return
	if GS.res.grain >= n: GS.res.grain -= n; hungry = false; return
	GS.res.grain = 0.0; if not hungry: GS.say("Тариа дууслаа: цэргийн хүч 20% буурна")
	hungry = true
static func _meat(n: float) -> void:
	if n <= 0: return
	var a: float = minf(GS.res.aaruul, n / 10); GS.res.aaruul -= a; n -= a * 10
	if GS.res.meat >= n: GS.res.meat -= n; told.erase("meat"); return
	n -= GS.res.meat; GS.res.meat = 0.0; GS.res.grain = maxf(0, GS.res.grain - n)
	if not told.has("meat"): told.meat = 1; GS.say("Мах дууслаа: цэрэг тариа идэж байна")
static func _pay(n: float) -> void:
	if n <= 0: return
	if GS.res.gold >= n: GS.res.gold -= n; told.erase("pay"); return
	GS.res.gold = 0.0; if not told.has("pay"): told.pay = 1; GS.say("Цэргийн цалин хүрэлцэхгүй байна")
static func men(k: String) -> int: return GX.su(GS.tt[k])
static func ycap(b: String) -> int:  # how many of its soldiers a yard trains by itself
	if hungry or WG.army() >= WG.acap(): return men(TRB[b][0])
	return maxi(60 + 40 * maxi(0, GS.lv(b) - 1), WG.acap() / 3)
static func yper(b: String) -> float: return 24 / (1 + 0.25 * (GS.lv(b) - 1)) / (1 + BN.r("eco_proc"))
static func yards(s: float) -> void:
	for b in TRB:
		if GS.lv(b) < 1 or GX.sites.has(b): continue
		var p := yper(b); var c: Dictionary = TRB[b][1]; tr[b] += s; if tr[b] < p: continue
		var n := mini(2000, int(tr[b] / p)); var m := maxi(0, mini(n, ycap(b) - men(TRB[b][0]))); for x in c: m = mini(m, int(maxf(0, GS.res[x]) / c[x]))
		m = mini(m, maxi(0, WG.acap() - WG.army())); tr[b] = tr[b] - m * p if m == n else p
		if m < 1: continue
		for x in c: GS.res[x] -= c[x] * m
		GS.tt[TRB[b][0]][0] += m; if s < 20: rise(b, "+%d %s" % [m, TRB[b][2]])
static func rise(b: String, t: String) -> void: if t and fx.is_valid(): fx.call(b, t)

# ---- the meat shop: a worker fetches the animal and brings the meat
const BUT := {honi = 25, yamaa = 22, uher = 60, aduu = 90, temee = 140}; static var cuts := []
static func meat_of(k: String) -> int: return roundi(BUT[k] * (1 + 0.15 * (maxi(1, GS.lv("mahcex")) - 1)))
static func slay(k: String) -> void:
	if GS.lv("mahcex") < 1: GS.say("Махны цех баригдаагүй"); return
	if GS.an[k] < 1: GS.say("Мал алга"); return
	if cuts.size() >= 5: GS.say("Чөлөөтэй ажилчин алга"); return
	GS.an[k] -= 1; cuts.append([12.0, meat_of(k)]); GS.ver += 1; GS.say("%s нядлахаар ажилчин явлаа" % GS.D.an[k].n)
static func herd_cost(k: String, have: int) -> float:  # the next animal: never cheaper than its meat
	return maxf(floorf(GS.D.an[k].cost * (1 + have * 0.1)), ceilf(BUT[k] * (1 + 0.15 * (maxi(1, GS.lv("mahcex")) - 1)) * GS.price("meat") * GS.sell_mult() / 0.8))

# ---- collecting
static func take(x: String, quiet := false) -> int:
	var v := floorf(pend[x]); if v < 1: return 0
	if x != "gold":
		var room := floorf(GS.cap() - GS.res[x]); v = minf(v, room)
		if room < 1:
			if not quiet: GS.say("Агуулах дүүрэн. Зар эсвэл агуулахаа ахиул")
			return 0
	pend[x] -= v; GS.res[x] += v; HQ.did("col", int(v)); return int(v)
static func ready_() -> Array:  # what can be taken now
	var o := []; for x in HERD: if floorf(pend[x]) >= 1: o.append(x)
	for k in GS.WS: if GS.lv(k) > 0 and not GX.sites.has(k) and GS.ws[k].ready >= 1: o.append(k)
	return o
static func take_all() -> void:
	for x in ready_():
		var h: bool = x in HERD; var n := take(x) if h else int(GS.wtake(x)); if n: rise("hashaa" if h else x, "+%d %s" % [n, GX.nm(x if h else GS.wdef(x).out)])
static func people(s: float) -> void:
	for x in TAKE:
		tm[x] += s; if tm[x] >= TAKE[x] and pend[x] >= 8 and GS.people().t > 0: tm[x] = 0.0; take(x, true)

# ---- the clock
static func day() -> int: return int((GS.now() + 8 * 3600) / 86400)
static func step(dt: float) -> void:
	if dt > 30: away(dt)
	elif dt > 0: work(dt); people(dt)
	for q in cuts.duplicate(): q[0] -= dt; if q[0] <= 0: cuts.erase(q); rise("mahcex", "+%d Мах" % put("meat", q[1]))
	if day() != dk: dk = day(); newday()
	if CW.week() != wkk: wkk = CW.week(); HQ.newweek()
	if season() != sea: sea = season(); if sea == 0 and GS.an.honi < int(GS.D.pencap[GS.lv("hashaa")]) and GS.lv("hashaa") > 0: GS.an.honi += 1; GS.ver += 1; GS.say("Хавар ирлээ! Хурга төллөлөө")
	var a := age(); if a > age_seen: age_seen = a; q.append("age"); BN.letter("%s үе нээгдлээ" % AGES[a][1], "%s. Шинэ судалгаа нээгдлээ" % AGES[a][0])
	if q.size() and HU.W and HU.W.main and HU.W.skey == "" and HU.W.main.war == null and not HU.W.main.place.on(): HU.W.ask(q.pop_front())
static func newday() -> void:
	GS.sold = 0.0; GS.brd = 0; GS.buyd = 0; GX.feasts = 0; HQ.newday()
	if HU.D.size(): HU.rk.got = false; HU.gf.d7t = true; HU.gf.calt = true; HU.lg.i = (HU.lg.i + 1) % HU.D.log.size() if HU.lg.got else 0; HU.lg.got = false; HU.radd(10)
	GS.ver += 1
# What happened while the player was not here. Saves will call it with the seconds since the last save; now it runs when the phone
# had the game asleep. Six hours and more: a window with everything to take; less: it is in the store at once.
static func away(s: float) -> Dictionary:
	s = minf(s, full_s()); var b: Dictionary = GS.res.duplicate(); var p := pend.duplicate(); work(s); eat = 0.0; var g := {}
	if s >= 21600:
		for k in GS.res: var d: float = GS.res[k] - b.get(k, 0.0); if d >= 1 and k != "alt": g[k] = g.get(k, 0.0) + d; GS.res[k] = b[k]
		for k in pend: var d: float = pend[k] - p[k]; if d >= 1: g[k] = g.get(k, 0.0) + d; pend[k] = p[k]
		if off.is_empty(): off = {s = 0.0, g = {}}
		off.s = minf(full_s(), off.s + s); for k in g: off.g[k] = off.g.get(k, 0.0) + g[k]
		if not q.has("off"): q.append("off")
	else: GS.say("Чамайг байхгүй байхад %s нөөц цугларлаа" % (("%d цаг %d минутын" % [s / 3600, int(s) % 3600 / 60]) if s >= 3600 else "%d минутын" % (s / 60)))
	touch = GS.now(); GS.ver += 1; return g
static func off_take() -> void:
	for k in off.get("g", {}): GS.res[k] += floorf(off.g[k])
	off = {}; GS.ver += 1; GS.say("Нүүдлийн шагнал авлаа")

# ---- experience and level
const XPG := {win = 25, up = 20, ord = 12, nd = 12, sell = 5}
static func need(l := pl) -> float: return floorf(30 + l * l * 14.0)
static func gain(n: float) -> void:
	if n <= 0: return
	xp += roundf(n * (1 + BN.r("cul_xp") + 0.08 * GS.lv("school"))); var a := pl
	while xp >= need():
		xp -= need(); pl += 1; GS.res.gold += 100 * pl; GS.res.alt += 2
		if up.is_empty(): up = {a = pl - 1, b = pl, g = 0, m = 0}
		up.b = pl; up.g += 100 * pl; up.m += 2
	if pl > a: GS.ver += 1; if not q.has("lvl"): q.append("lvl")
static func opened(a: int, b: int) -> Array: return GATE.keys().filter(func(k): return GATE[k][0] > a and GATE[k][0] <= b).map(func(k): return GATE[k][1])
static func passed(n: int) -> void: if HU.D.size(): HU.ps.p += BN.passn(n)  # points of the king's ladder
# windows that open with a level (wgate and the menu's own list)
const GATE := {shop = [3, "Дэлгүүр"], gift = [3, "Өдрийн бэлэг"], fr = [4, "Найз"], chat = [5, "Чат"], wm = [5, "Дэлхийн газар"], zasag = [6, "Засаг"], herem = [6, "Хэрэм"]}
static func shut(k: String) -> bool: return GATE.has(k) and pl < GATE[k][0]
static func why(k: String) -> String: return "%s Lv %d-д нээгдэнэ (одоо Lv %d)" % [GATE[k][1], GATE[k][0], pl]

# ---- the ages
const AGES := [["Хөдөөгийн үе", "I", 1], ["Аймгийн үе", "II", 5], ["Хаант улсын үе", "III", 9], ["Эзэнт гүрний үе", "IV", 13], ["Их Монгол улсын үе", "V", 13], ["Дэлхийн эзэнт гүрний үе", "VI", 13]]
static func age() -> int:
	var a := 0; for i in 4: if GS.lv("ger") >= AGES[i][2]: a = i
	if a == 3 and GS.lv("lsm") >= 5: a = 5 if GS.lv("hsm") >= 5 else 4
	return a
