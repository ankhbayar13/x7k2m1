class_name NV
# The sea war: rules of the ship battle (navy.js) and the dock (shipyard.js). One object is one battle; it only counts, n_host.gd shows it.
# Sample state only: nothing is saved. Pictures: camp.pak, sea/ (tools/war/mk_sea.py).
const AT := {nr2 = ["sea/s", 2, 2, 334, 303], nb2 = ["sea/s", 340, 2, 315, 266], nr1 = ["sea/s", 659, 2, 238, 217], nr4 = ["sea/s", 2, 309, 234, 211], nb1 = ["sea/s", 240, 309, 223, 207], nb4 = ["sea/s", 467, 309, 213, 207], nr3 = ["sea/s", 684, 309, 231, 181], nr0 = ["sea/s", 2, 524, 225, 179], nb3 = ["sea/s", 231, 524, 227, 173], nb0 = ["sea/s", 462, 524, 219, 170], ni5 = ["sea/s", 685, 524, 116, 119], ni4 = ["sea/s", 805, 524, 116, 113], ni2 = ["sea/s", 2, 707, 116, 110], ni1 = ["sea/s", 122, 707, 116, 106], ni3 = ["sea/s", 242, 707, 116, 106], ni0 = ["sea/s", 362, 707, 116, 95], ny1 = ["sea/y1", 0, 0, 304, 281], ny2 = ["sea/y2", 0, 0, 415, 366], ny3 = ["sea/y3", 0, 0, 544, 426]}
const TY := [{n = "Эскорт", hp = 50, at = 1.0, d = "Хурдан"}, {n = "Дунд хөлөг", hp = 60, at = 1.1, d = "Дунд хүчтэй"}, {n = "Флагман", hp = 90, at = 1.4, d = "Хамгийн хүчтэй"}, {n = "Тээврийн хөлөг", hp = 70, at = 0.6, d = "Хөлөг засна"}, {n = "Хөнгөн хөлөг", hp = 40, at = 0.9, d = "Хямд"}]
const ACT := [{id = "arrow", n = "Галт сум", tg = true, cd = 0}, {id = "pot", n = "Гал асаагуур", tg = true, cd = 2}, {id = "hook", n = "Дэгээ", tg = true, cd = 2}, {id = "shield", n = "Бамбай", tg = false, cd = 0}, {id = "move", n = "Байрлал", tg = false, cd = 0}, {id = "scope", n = "Ажиглалт", tg = true, cd = 2}]
const SKI := {arrow = 0, pot = 1, hook = 2, shield = 3, scope = 4}
const FAC := {22: ["Дай Вьет", Color.WHITE], 23: ["Ява", Color(0.62, 1.0, 0.7)], 24: ["Япон", Color(0.7, 0.78, 1.05)]}
static func here() -> bool:
	if not CP.here(): return false
	if not GS.D.at.has("nb0"): GS.D.at.merge(AT)
	return true

# ---- the dock: sample state = second level, five ships
const DN := ["Зогсоолгүй", "Жижиг зогсоол", "Хөлгийн үйлдвэр", "Эзэнт гүрний үйлдвэр"]
const HM := [0.85, 1.0, 1.2, 1.4]; const AM := [0.95, 1.0, 1.1, 1.2]; const HL := [1.0, 1.0, 1.25, 1.5]; const AL := [1.0, 1.0, 1.1, 1.2]
const DC := [{}, {wood = 200, gold = 300, t = 300}, {wood = 600, gold = 900, alt = 3, t = 1800}, {wood = 1500, gold = 2500, alt = 10, t = 7200}]
const SC := [[{}, {}, {wood = 150, gold = 200, t = 240}, {wood = 400, gold = 700, alt = 2, t = 900}], [{}, {wood = 250, gold = 400, t = 420}, {wood = 500, gold = 800, alt = 2, t = 1200}, {wood = 900, gold = 1600, alt = 5, t = 3000}], [{}, {wood = 500, gold = 900, alt = 3, t = 1200}, {wood = 900, gold = 1800, alt = 6, t = 3000}, {wood = 1600, gold = 3500, alt = 12, t = 6000}], [{}, {wood = 300, gold = 500, t = 600}, {wood = 600, gold = 1000, alt = 2, t = 1500}, {wood = 1000, gold = 2000, alt = 5, t = 3600}], [{}, {wood = 200, gold = 300, t = 300}, {wood = 400, gold = 700, alt = 1, t = 900}, {wood = 700, gold = 1300, alt = 3, t = 2400}]]
const KC := [{}, {}, {gold = 600, alt = 1}, {gold = 2000, alt = 5}]
static var lv := 2; static var sh := [2, 1, 1, 1, 1]; static var eq := [true, true, true, true, true]; static var sk := [1, 1, 1, 1, 1]; static var job := {}  # job: what is being built {k: -1 the dock or a ship, lv, end}
static func tick() -> void:
	if job and GS.now() >= job.end:
		if job.k < 0: lv = job.lv
		else: sh[job.k] = job.lv
		GS.say("%s Lv %d бэлэн" % [DN[lv] if job.k < 0 else TY[job.k].n, job.lv]); job = {}; GS.ver += 1
static func left() -> float: return maxf(0, job.end - GS.now()) if job else 0.0
static func cost(k: int) -> Dictionary: return DC[lv + 1] if k < 0 and lv < 3 else SC[k][sh[k] + 1] if k >= 0 and sh[k] < 3 else {}
static func can(c: Dictionary) -> bool:
	for k in ["wood", "gold", "alt"]: if GS.res.get(k, 0.0) < c.get(k, 0): return false
	return true
static func _pay(c: Dictionary) -> bool:
	if not can(c): GS.say("Нөөц хүрэхгүй"); return false
	for k in ["wood", "gold", "alt"]: if c.has(k): GS.res[k] -= c[k]
	GS.ver += 1; return true
static func build(k: int) -> void:
	var c := cost(k); if c.is_empty(): return
	if job: GS.say("Нэг зүйл баригдаж байна"); return
	if k >= 0 and sh[k] >= lv: GS.say("Эхлээд зогсоолоо Lv %d болго" % (lv + 1)); return
	if _pay(c): job = {k = k, lv = (lv if k < 0 else int(sh[k])) + 1, end = GS.now() + c.t}
static func rush() -> int: return maxi(1, ceili(left() / 180))
static func hurry() -> void:
	if not job: return
	if GS.res.alt < rush(): GS.say("Алт хүрэхгүй"); return
	GS.res.alt -= rush(); job.end = GS.now(); tick(); GS.ver += 1
static func turn(k: int) -> void:
	if eq[k] and range(5).filter(func(i) -> bool: return eq[i] and sh[i] > 0).size() < 2: GS.say("Дор хаяж 1 хөлөг тулаанд орно"); return
	eq[k] = not eq[k]
static func learn(i: int) -> void:
	if sk[i] > 2: return
	if sk[i] >= lv: GS.say("Эхлээд зогсоолоо Lv %d болго" % (lv + 1)); return
	if _pay(KC[sk[i] + 1]): sk[i] += 1
static func tell(id: String, n := 0) -> String:
	var k: int = (n if n else int(sk[SKI[id]])) - 1 if SKI.has(id) else 0
	match id:
		"arrow": return "%d хохирол, аль ч хөлөгт" % (14 + 3 * k)
		"pot": return "%d хохирол, 2 тойрог шатна" % (11 + 3 * k)
		"hook": return "%d хохирол, 1 ээлж алгасна" % (9 + 2 * k)
		"shield": return "Цохилтыг %d%% бууруулна" % (50 + 10 * k)
		"scope": return "2 тойрог +%d%% хохирол авна" % (40 + 15 * k)
	return "Урд, ар мөрөө солино"

# ---- one battle
class Sh:
	var side := 0; var t := 0; var hp := 0.0; var mx := 0.0; var am := 1.0; var front := true; var sh := false; var cd := {pot = 0, hook = 0, scope = 0}; var burn := 0; var bd := 0.0; var stun := false; var mark := 0; var acted := false
	var x := 0.0; var y := 0.0; var hx := 0.0; var hy := 0.0; var hurt := 0.0; var go := 0.0; var dead := 0.0; var z := 1.0; var dd := 0.0
var ps: Array[Sh] = []; var es: Array[Sh] = []; var c := 22; var s := 0; var dm := 1.0; var em := 1.0; var round_ := 1; var mine := true; var out := []; var over := false; var won := false
static func make(ch: int, st: int, need: float, boss: bool) -> NV:
	var B := NV.new(); B.c = ch; B.s = st; var r := maxf(0.05, WG.power() / need); B.dm = clampf(sqrt(r), 0.6, 2.2) * AM[lv]; B.em = clampf(sqrt(1 / r), 0.55, 2.0)
	for k in 5: if sh[k] > 0 and eq[k]: B._add(0, k, HM[lv] * HL[sh[k]], AL[sh[k]])
	var f := float(st) / maxf(1, CP.ns(ch) - 1); for k in ([0, 1, 2, 3, 4] if boss else [0, 4] if f < 0.25 else [0, 1, 4] if f < 0.5 else [0, 1, 3, 4]): B._add(1, k, 1.25 if boss else 1.0, 1.0)
	B.begin(); return B
func _add(sd: int, t: int, hm: float, am: float) -> void:
	var u := Sh.new(); u.side = sd; u.t = t; u.mx = roundf(TY[t].hp * hm); u.hp = u.mx; u.am = am; u.front = t < 3; (es if sd else ps).append(u)
func side(sd: int) -> Array: return es if sd else ps
func live(sd: int) -> Array: return side(sd).filter(func(u) -> bool: return u.hp > 0)
func all() -> Array: return Array(ps) + Array(es)
func close(a: Sh, b: Sh) -> bool: return a.front and (b.front or not live(1 - a.side).any(func(u) -> bool: return u.front))
func usable(a: Sh, id: String) -> bool:
	if a == null or a.hp <= 0 or a.acted or a.cd.get(id, 0) > 0: return false
	return live(1 - a.side).any(func(u) -> bool: return close(a, u)) if id in ["pot", "hook"] else true
func valid(a: Sh, id: String, b: Sh) -> bool: return a != null and b.side != a.side and b.hp > 0 and (close(a, b) if id in ["pot", "hook"] else id in ["arrow", "scope"])
func begin() -> void:  # my turn
	mine = true
	for u in ps: u.sh = false; u.acted = false; if u.hp > 0 and u.stun: u.acted = true; u.stun = false
func next_() -> Sh:
	for u in ps: if u.hp > 0 and not u.acted: return u
	return null
func theirs() -> void:
	mine = false
	for u in es: u.sh = false
func _dmg(a: Sh, b: Sh, v: float) -> float:
	var d: float = v * TY[a.t].at * a.am * (em if a.side else dm) * randf_range(0.88, 1.12) * (1 + maxi(0, round_ - 10) * 0.2)
	if b.sh: d *= 0.5 if b.side else [0.5, 0.4, 0.3][sk[3] - 1]
	if b.mark > 0: d *= [1.4, 1.55, 1.7][sk[4] - 1] if b.side else 1.4
	return maxf(1, roundf(d))
func _hit(b: Sh, d: float, a: Sh = null) -> void:
	b.hp = maxf(0, b.hp - d); b.hurt = 0.3; out.append([b, d, 0]); if a: a.dd += d
func act(a: Sh, id: String, b: Sh) -> String:  # what happens; the words for it
	a.acted = true; var k: int = (int(sk[SKI[id]]) if a.side == 0 and SKI.has(id) else 1) - 1; var nm: String = TY[a.t].n; if a.cd.has(id): a.cd[id] = 2
	match id:
		"arrow": var d := _dmg(a, b, 14 + 3 * k); _hit(b, d, a); return "%s: галт сум −%d" % [nm, d]
		"pot":
			var d := _dmg(a, b, 11 + 3 * k); _hit(b, d, a)
			if b.hp > 0: b.burn = 2; b.bd = maxf(2, roundf(6 * TY[a.t].at * a.am * (em if a.side else dm * [1.0, 1.3, 1.6][k])))
			return "%s: гал −%d, шатааж байна" % [nm, d]
		"hook":
			var d := _dmg(a, b, 9 + 2 * k); _hit(b, d, a); if b.hp > 0: b.stun = true
			return "%s: дэгээ −%d, ээлж алгасна" % [nm, d]
		"shield":
			a.sh = true; if a.t != 3: return "%s: бамбай" % nm
			var L := live(a.side); L.sort_custom(func(p, q) -> bool: return p.hp / p.mx < q.hp / q.mx); var u: Sh = L[0]; if u.hp >= u.mx: return "%s: бамбай" % nm
			var h := roundf(18 * [1.0, 1.33, 1.67][k]); u.hp = minf(u.mx, u.hp + h); out.append([u, h, 1]); return "%s: бамбай, засвар +%d" % [nm, h]
		"move": a.front = not a.front; return "%s: %s мөр рүү" % [nm, "урд" if a.front else "ар"]
	b.mark = 2; return "%s: ажиглалт, илүү хохирол авна" % nm
func ai(a: Sh) -> Array:
	var F := live(1 - a.side); var r := randf(); var M := F.filter(func(u) -> bool: return close(a, u))
	var one := func(L: Array) -> Sh:
		if randf() < 0.55: return L.reduce(func(p, q) -> Sh: return p if p.hp <= q.hp else q)
		return L.pick_random()
	if not a.front and r < 0.8 and not live(a.side).any(func(u) -> bool: return u.front): return ["move", null]
	if a.hp / a.mx < 0.3 and r < 0.4: return ["shield", null]
	if M.size() and a.cd.pot == 0 and r < 0.45: return ["pot", one.call(M)]
	if M.size() and a.cd.hook == 0 and r < 0.68: return ["hook", one.call(M)]
	if a.cd.scope == 0 and r > 0.88: return ["scope", one.call(F)]
	return ["arrow", one.call(F)]
func close_round() -> bool:  # fires burn, waits get shorter; true when something burned
	var f := false
	for u in all():
		if u.hp > 0 and u.burn > 0: u.burn -= 1; _hit(u, u.bd); f = true
		for k in u.cd: u.cd[k] = maxi(0, u.cd[k] - 1)
		u.mark = maxi(0, u.mark - 1)
	round_ += 1; return f
func ended() -> bool:
	if not over: over = live(0).is_empty() or live(1).is_empty(); won = over and live(1).is_empty()
	return over

# ---- who is fought: the sea chapters 23-25, and a practice fight against a fleet as strong as the army
static func stage(ch: int) -> int: return mini(CP.cleared(ch), CP.ns(ch) - 1)
static func start(main, ch: int, st: int, from := "fleet") -> void:  # a battle of the story
	if not here(): return
	if not range(5).any(func(k) -> bool: return sh[k] > 0 and eq[k]): GS.say("Эхлээд хөлөг барь"); return
	if CP.energy() < CP.COST: GS.say("Тэнхээ хүрэхгүй: %d / %d" % [CP.energy(), CP.STM]); return
	var boss := st == CP.ns(ch) - 1; var nd := CP.need(ch, st)
	_open(main, {from = from, c = ch, s = st, name = FAC[ch][0], sub = CP.sname(ch, st), need = nd, col = FAC[ch][1], make = func() -> NV: return make(ch, st, nd, boss), pay = CP.spend, end = func(B: NV) -> Dictionary: return CP.win(ch, st, false, B) if B.won else {}})
static func drill(main) -> void:
	if not here(): return
	var p := WG.power(); _open(main, {from = "fleet", c = -1, s = 0, name = "Дасгал", sub = "Адил хүчтэй флот", need = p, col = Color.WHITE, make = func() -> NV: return make(22, CP.ns(22) - 1, p, true), pay = func() -> bool: return true, end = func(B: NV) -> Dictionary: return {n = CP.stars(B)} if B.won else {}})
static func _open(main, E: Dictionary) -> void: var h = load("res://n_host.gd").new(); main.start_war(h); h.open(E); h.relay()
