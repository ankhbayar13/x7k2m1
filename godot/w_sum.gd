extends Page
# Calling heroes ("summon"), the charm box ("rbox") and the scene that shows what came ("reveal").
const TC := ["c3cad3", "5aa8ff", "c07aff", "ffd24a"]
var got := []; var charm := false; var ph := ""; var at := 0; var t := 0.0; var seed_ := 0; var stop := PackedFloat64Array()
func has(k: String) -> bool: return k in ["summon", "rbox", "reveal", "s:odds"]
func title(k: String) -> String: return {"summon": "Баатар дуудах", "rbox": "Сахиус дуудах"}.get(k, "")
func bg(k: String) -> String: return ("sum" if ph in ["reel", "", "box"] else "hall" if ph == "sum" else "sky") if k == "reveal" else "sum"
func enter(_k: String) -> void: load("res://hwatch.gd").on(w)
static func tier(s: int) -> int: return 3 if s >= 5 else 2 if s == 4 else 1 if s == 3 else 0
func tc(g) -> Color: return Color(TC[tier(int(g.s))])
func header(c: Kit, k: String, q: Rect2) -> void:
	if k == "reveal": return
	var y := q.position.y + 3; var x := q.end.x; c.btn(Rect2(x - 112, y, 112, 40), "Баатрууд", func(): w.open("hero"), 1, 15)
	if k == "summon": c.btn(Rect2(x - 212, y, 94, 40), "Сахиус", go("rbox"), 1, 15)
	else: c.btn(Rect2(x - 222, y, 104, 40), "Алт авах", w.later, 1, 15)
	c.row([["i_alt", 25], [Kit.B9, GS.f(GS.res.alt), 18, Color.WHITE]], x - 236, y + 20, 6, 1)
func call_h(n: int, free := false) -> void: start(HS.summon(n, free), false)
func call_r(n: int) -> void: start(HS.rbox(n), true)
func start(L: Array, r: bool) -> void:
	if L.is_empty(): return
	got = L; charm = r; at = 0; t = 0.0; ph = "reel"; seed_ = randi(); stop.clear(); for i in L.size(): stop.append(randf_range(-0.28, 0.28))
	w.open("reveal", w.key); w.head.visible = false; if not r: for g in L: Assets.pic("hero/a_" + g.id)
func layout(k: String, q: Rect2) -> Array:
	var o := q.position; var S := q.size
	if k == "s:odds": var z := Vector2(420, 270); return [[Rect2((S - z) / 2, z), _odds]]
	if k == "summon": var A := minf(S.y, S.x * 0.42); return [[Rect2(o, Vector2(A, S.y)), _khan], [Rect2(o.x + A + 7, o.y, S.x - A - 7, S.y), _call]]
	if k == "rbox": var A := clampf(S.x * 0.42, 300, 350); return [[Rect2(o, Vector2(A, S.y)), _box], [Rect2(o.x + A + 7, o.y, S.x - A - 7, S.y), func(c: Kit): c.panel(Rect2(Vector2.ZERO, c.size))], [Rect2(o + Vector2(A + 21, 14), Vector2(S.x - A - 35, S.y - 28)), _mine]]
	var F := Rect2(Vector2.ZERO, w.size); var L := []
	if ph == "reel":
		L = [[F, _reel]]; var n := 1 if charm else got.size(); var W := minf(520, F.size.x - 120); var h := rowh(); var y := (F.size.y - n * h) / 2 - (20 if n == 1 else 8)
		for i in n: L.append([Rect2((F.size.x - W) / 2, y + i * h, W, h), _strip.bind(i), true])
		L.append([F, _reel2.bind(y, n * h, W)])
	elif ph == "show":
		var X := F.size.x * 0.5; var W := F.size.x - X - maxf(12, w.sr); L = [[F, _hero], [Rect2(X, 14, W, F.size.y - 28), _tell], [Rect2(X + 24, 142, W - 48, F.size.y - 28 - 218), _story]]
	else: L = [[F, _all]]
	if t < 0.9 and ph in ["show", "sum"] and at == 0 and not charm: L.append([Rect2(0, 0, F.size.x / 2, F.size.y), _door.bind(0)]); L.append([Rect2(F.size.x / 2, 0, F.size.x / 2, F.size.y), _door.bind(1)])
	return L
# ---- windows
func _khan(c: Kit) -> void:
	var S := c.size; var z := c.dim("khan"); var a := c.pick("hero/khan"); var r := Rect2(4, 4, S.x - 8, S.y - 8); var q := S.x / S.y
	if a: c.tex(a, r, Color.WHITE, Rect2((z.x - z.y * q) / 2, 0, z.y * q, z.y))
	c.nine("h_frm", Rect2(Vector2.ZERO, S), 50.4, 22, false)
func _call(c: Kit) -> void:
	var S := c.size; var e := clampf(320 - S.y, 0, 34); c.panel(Rect2(Vector2.ZERO, S)); var W := S.x - 40; var x := 20.0; var g := W / 5; var O := {5: 2, 4: 6, 3: 14, 2: 28, 1: 50}; for q in HS.D.K.rates: O[int(q[0])] = int(q[1])
	for i in 5: var cx := x + g * (i + 0.5); c.im("gr%d" % (5 - i), Rect2(cx - 30, 18 - e * 0.25, 60, 60)); c.tx(Kit.B9, "%d%%" % O[5 - i], cx, 92 - e * 0.4, 19, Color.WHITE, 0)
	c.flat(Rect2(x, 114 - e * 0.65, W, 1), Color("d9a24a55")); var left := int(HS.D.K.pity) - HS.sp; c.row([[Kit.B7, "Баталгаат", 15, Kit.CRM], ["gr5", 30], [Kit.B9, str(left), 21, Color("ffd84a")], [Kit.B7, "дуудлага дотор", 15, Kit.CRM]], x, 136 - e * 0.75, 6, -1); c.bar(Rect2(x + 2, 157 - e * 0.95, W - 4, 9), HS.sp / float(HS.D.K.pity)); c.im("rb_info", Rect2(S.x - 50, 122 - e * 0.75, 28, 28)); c.hit(Rect2(S.x - 64, 112 - e * 0.75, 60, 46), w.ask.bind("s:odds"))
	var b := S.y - 74
	if HS.fsum > 0: c.ring(Rect2(x, b - 72, W, 60), 1.5, Color("7fe08a"), 10, Color("16300fdd")); c.row([[Kit.B8, "Үнэгүй дуудлага", 16, Kit.WH], [Kit.B9, "×%d" % HS.fsum, 19, Kit.GRN]], x + 14, b - 42, 7, -1); c.btn(Rect2(x + W - 132, b - 67, 126, 50), "Дуудах", call_h.bind(1, true), 0, 17)
	else: c.tx(Kit.B7, "Давхцвал +%d хэлтэрхий" % HS.D.K.dup, S.x / 2, b - 40, 15, Kit.SM, 0)
	two(c, Rect2(x - 4, b, W + 8, 58), HS.D.K.sum, call_h)
func two(c: Kit, r: Rect2, one: float, f: Callable) -> void:
	var W := (r.size.x - 10) / 2; for i in 2: var n: int = [1, 5][i]; var p := HS.price(n, one); c.btn(Rect2(r.position.x + i * (W + 10), r.position.y, W, r.size.y), "%d удаа" % n, f.bind(n), 0, 19, "%d Алт" % p, GS.res.alt < p, "", "i_alt")
	c.tag(Rect2(r.end.x - 52, r.position.y - 9, 48, 21), "-10%", 13)
func _odds(c: Kit) -> void:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Гарах магадлал", S.x / 2, 34, 21, Kit.GLD, 0); var y := 66.0
	c.row([[Kit.B9, "S+ 2%  ·  S 6%  ·  A 14%  ·  B 28%  ·  C 50%", 15.5, Color.WHITE]], S.x / 2, y + 4, 0)
	y = c.para(Kit.B7, "Давхцсан баатар %d хэлтэрхий өгнө. Хэлтэрхий хүрмэгц од өөрөө нэмэгдэнэ." % HS.D.K.dup, 28, y + 32, 15.5, S.x - 56, Kit.WH, 0, 1.35); c.para(Kit.B7, "%d дуудлага дотор S+ баатар заавал гарна." % HS.D.K.pity, 28, y + 10, 15.5, S.x - 56, Kit.WH, 0, 1.35)
	c.btn(Rect2(S.x / 2 - 90, S.y - 66, 180, 48), "Ойлголоо", w.unsheet, 0, 17)
func _box(c: Kit) -> void:
	var S := c.size; var e := clampf(318 - S.y, 0, 40); c.panel(Rect2(Vector2.ZERO, S)); c.im("rays", Rect2(S.x / 2 - 110, 0, 220, 220), Color(1, 1, 1, 0.5)); c.fit("hch0", Rect2(S.x / 2 - 90, 30 - e * 0.4, 180, 140 - e * 0.6)); var g := (S.x - 36) / 5
	for i in 5:
		var cx := 18 + g * (i + 0.5); var n := i + 1; c.row([[Kit.B9, str(n), 16, Kit.CRM], ["st1", 16]], cx, 192 - e, 2)
		c.tx(Kit.B9, "%d%%" % HS.D.K.rw[str(n)], cx, 214 - e, 17, Color.WHITE, 0)
	two(c, Rect2(16, S.y - 74, S.x - 32, 58), HS.D.K.rb, call_r)
func _mine(c: Kit) -> float:
	var L: Array = HS.D.R.filter(func(q): return int(HS.rel.get(q.id, 0)) > 0); L.sort_custom(func(a, b): return a.s * 100 + a.v > b.s * 100 + b.v); var K := 2 if c.size.x >= 408 else 1; var W := (c.size.x - 8 * (K - 1)) / K
	for i in L.size():
		var q: Dictionary = L[i]; var r := Rect2((i % K) * (W + 8), (i / K) * 66, W, 60); var n := int(HS.rel[q.id]); var u := n - HS.rel_free(q.id); c.tile(r); c.fit("hrl_" + q.id, Rect2(r.position + Vector2(5, 5), Vector2(50, 50))); var x := r.position.x + 62; c.tx(Kit.B8, q.n, x, r.position.y + 15, c.fpx(Kit.B8, q.n, 14, W - 100), Kit.WH); c.tx(Kit.B9, "×%d" % n, r.end.x - 8, r.position.y + 15, 15, Color.WHITE, 1)
		for j in int(q.s): c.im("st1", Rect2(x + j * 12, r.position.y + 25, 12, 12))
		c.tx(Kit.B7, "%s +%d%%" % ["Цохилт" if q.st == "atk" else "Бие", q.v], x, r.end.y - 11, 13, Kit.GRN); if u: c.tx(Kit.B7, "зүүсэн %d" % u, r.end.x - 8, r.end.y - 11, 12, Kit.SM, 1)
	if L.is_empty(): c.tx(Kit.B7, "Сахиус алга", c.size.x / 2, 60, 15, Kit.SM, 0)
	return ceilf(L.size() / float(K)) * 66

# ---- the scene. ph: reel (pictures run by) -> show (each hero, best one last) -> sum (all); charms go from reel to sum
const N := 34; const WI := 27
func rowh() -> float: return 104.0 if charm or got.size() == 1 else minf(62, (w.size.y - 76) / got.size())
func dur(i: int) -> float: return (4.2 if charm or got.size() == 1 else 2.6 + i * 0.5)
func turn(p: String) -> void: ph = p; t = 0.0; w.bg.texture = Assets.now("win/bg_" + bg("reveal")); w.build(true); w.head.visible = false
func hero_tick(_a: float, dt: float) -> void:
	if w.key != "reveal": return
	w.head.visible = false; var b := t; t += dt
	if ph == "reel":
		var n := 1 if charm else got.size(); var h := rowh(); for i in n:
			var P: Pane = w.panes[1 + i]; var u := clampf((t - 0.25) / dur(i), 0, 1); u = 1 - pow(1 - u, 4); P.off = 0; P.v = 0; P.k.position.x = -((WI + 0.5 + stop[i]) * h - P.size.x / 2) * u
		if t > dur(n - 1) + 0.75: turn("sum" if charm else "show")
	elif w.panes.size() > 1 and w.panes[-1].size.x < w.size.x * 0.6 and not charm and at == 0 and w.panes[-1].position.y == 0:  # doors: shut, then open
		var u := clampf((t - 0.25) / 0.55, 0, 1); u = u * u; var W: float = w.size.x / 2; w.panes[-2].position.x = -W * 1.05 * u; w.panes[-1].position.x = W + W * 1.05 * u
		if t > 0.9: w.build(); w.head.visible = false
	if ph == "show":
		if b < 0.5 and t >= 0.5: w.panes[1].k.queue_redraw()
		var u := clampf(t / 0.5, 0, 1); u = 1 - pow(1 - u, 3); var P: Pane = w.panes[0]; P.k.scale = Vector2.ONE * (1.12 - 0.12 * u); P.k.position = P.size * Vector2(0.27, 0.6) * (1 - P.k.scale.x)
func g_at() -> Dictionary: return got[got.size() - 1 - at]
func next() -> void:
	if t < 0.5: return
	if at < got.size() - 1: at += 1; turn("show"); t = 0.0
	elif got.size() > 1: turn("sum")
func skip() -> void: at = 0; turn("sum" if got.size() > 1 or charm else "show")
func to_hero() -> void: var p = w.find("hero"); p.id = got[0].id; p.rf = 0; p.only = false; w.open("hero")
func _reel(c: Kit) -> void: c.hit(Rect2(Vector2.ZERO, c.size), Callable()); c.flat(Rect2(Vector2.ZERO, c.size), Color(0, 0, 0, 0.25))
func _reel2(c: Kit, y: float, h: float, W: float) -> void:
	var S := c.size; var r := Rect2((S.x - W) / 2, y, W, h); c.nine("h_frm", r.grow(9), 50.4, 20, false); c.flat(Rect2(S.x / 2 - 1.5, y, 3, h), Color("ffd35a")); c.btn(Rect2(S.x / 2 - 80, S.y - 56, 160, 46), "Алгасах", skip, 1, 16)
func _strip(c: Kit, i: int) -> float:
	var h := rowh(); var R := RandomNumberGenerator.new(); R.seed = seed_ + i * 77; c.flat(Rect2(0, 0, N * h, h), Color("120a05dd")); var all: Array = HS.D.R if charm else HS.ids.filter(func(a): return not HS.H[a].lim)
	for j in N:
		var g: Dictionary = got[i] if j == WI else (all[R.randi() % all.size()] if charm else HS.H[all[R.randi() % all.size()]]); var q := Rect2(j * h + 3, 3, h - 6, h - 6); c.box(q, Color("2b1d12"), 2.5, tc(g), 9); c.fit(("hrl_" if charm else "hd_") + g.id, q.grow(-5))
	return N * h
func _door(c: Kit, i: int) -> void:
	var S := c.size; var z := Vector2(S.y * 220 / 350, S.y); c.panel(Rect2(-20 if i else 0, -20, S.x + 20, S.y + 40), 20); var p := c.pick("hero/sr_dr" if i else "hero/sr_dl"); if p: c.tex(p, Rect2(Vector2(0 if i else S.x - z.x, 0), z), Color.WHITE, Rect2(0, 234, 220, 350))
func _hero(c: Kit) -> void:
	c.hit(Rect2(Vector2.ZERO, c.size), next); var g := g_at(); var S := c.size; var o := Vector2(S.x * 0.27, S.y * 0.5); var R := S.y * 0.75; c.im("rays", Rect2(o - Vector2(R, R), Vector2(R, R) * 2), Color(tc(g), 0.75 if g.s >= 4 else 0.4))
	var z := c.dim("ha_" + g.id); z *= minf((S.y - 30) / z.y, S.x * 0.44 / z.x); c.im("ha_" + g.id, Rect2(o.x - z.x / 2, S.y - 12 - z.y, z.x, z.y))
func status(g: Dictionary) -> Array: return ["Шинэ баатар!", Kit.GRN] if g.nw else ["%d одтой боллоо" % g.st, Color("ffd770")] if g.up else ["+%d хэлтэрхий" % HS.D.K.dup, Kit.CRM]
func _tell(c: Kit) -> void:
	var g := g_at(); var S := c.size; var h: Dictionary = HS.H[g.id]; c.panel(Rect2(Vector2.ZERO, S)); c.hit(Rect2(Vector2.ZERO, S), next); c.im("gr%d" % h.s, Rect2(18, 12, 70, 70)); c.tx(Kit.TI, h.n, 98, 34, c.fpx(Kit.TI, h.n, 26, S.x - 170), Color("ffb964")); var s := status(g); c.tx(Kit.B9, s[0], 98, 64, 17, s[1])
	if got.size() > 1: c.tx(Kit.B9, "%d/%d" % [at + 1, got.size()], S.x - 22, 30, 16, Kit.SM, 1)
	c.row([["rb_war", 25], [Kit.B9, GS.f(HS.power(g.id)), 19, Color("ffe08a")]] + range(HS.star(g.id)).map(func(_i): return ["st1", 18]), 24, 102, 5, -1); c.flat(Rect2(22, 121, S.x - 44, 1), Color("d9a24a55")); var b := S.y - 64; var W := (S.x - 40) / 2
	if at < got.size() - 1: c.btn(Rect2(16, b, W, 50), "Алгасах", func(): turn("sum"), 1, 16); c.btn(Rect2(24 + W, b, W, 50), "Дараагийнх", next, 0, 17, "", t < 0.5)
	elif got.size() > 1: c.btn(Rect2(16, b, S.x - 32, 50), "Үргэлжлүүлэх", next, 0, 18, "", t < 0.5)
	else: c.btn(Rect2(16, b, W, 50), "Баатар руу", to_hero, 1, 16); c.btn(Rect2(24 + W, b, W, 50), "Болсон", w.close, 0, 18)
func _story(c: Kit) -> float:
	var h: Dictionary = HS.H[g_at().id]; var y := c.para(Kit.B7, h.e, 0, 2, 15, c.size.x, Kit.ORG, 0) + 6
	for i in [0, 2]: if not h.b[i] in ["", "—"]: c.tx(Kit.TI, "Гарал" if i == 0 else "Үйлс", 0, y + 9, 15.5, Kit.GLD); y = c.para(Kit.B6, h.b[i], 0, y + 19, 14.5, c.size.x, Kit.WH, -1, 1.3) + 8
	return y
func _all(c: Kit) -> void:
	c.hit(Rect2(Vector2.ZERO, c.size), Callable()); var S := c.size; var n := got.size(); c.flat(Rect2(Vector2.ZERO, S), Color(0, 0, 0, 0.35)); c.tx(Kit.TI, "Гарсан сахиус" if charm else "Дуудсан баатрууд", S.x / 2, 40, 27, Kit.GLD, 0); var g := minf(150, (S.x - 60) / n); var k := minf(1.5, g / 82) if n > 1 else 1.7
	for i in n:
		var q: Dictionary = got[i]; var cx := S.x / 2 + (i - (n - 1) / 2.0) * g; var y := S.y / 2 - 20; c.dot(Vector2(cx, y), 52 * k * 0.8, Color(tc(q), 0.28))
		if charm:
			c.fit("hrl_" + q.id, Rect2(cx - 40 * k, y - 40 * k, 80 * k, 80 * k)); for j in int(q.s): c.im("st1", Rect2(cx - q.s * 8.5 + j * 17, y + 46 * k, 17, 17))
			name(c, q.n, cx, y + 46 * k + 32, g); c.tx(Kit.B8, "%s +%d%%" % ["Цохилт" if q.st == "atk" else "Бие", q.v], cx, y + 46 * k + 56, 15, Kit.GRN, 0)
		else: w.find("hero").card(c, q.id, Rect2(cx - 36 * k, y - 46 * k, 72 * k, 88 * k), Callable()); name(c, HS.H[q.id].n, cx, y + 60 * k, g); var s := status(q); c.tx(Kit.B8, s[0], cx, y + 60 * k + 22, c.fpx(Kit.B8, s[0], 14.5, g - 8), s[1], 0)
	if charm: c.btn(Rect2(S.x / 2 - 110, S.y - 66, 220, 52), "Болсон", w.close, 0, 19)
	else: c.btn(Rect2(S.x / 2 - 206, S.y - 66, 200, 52), "Баатар руу", to_hero, 1, 18); c.btn(Rect2(S.x / 2 + 6, S.y - 66, 200, 52), "Болсон", w.close, 0, 19)
func name(c: Kit, s: String, cx: float, y: float, g: float) -> void: c.tx(Kit.B8, s, cx, y, c.fpx(Kit.B8, s, 15.5, g - 14), Color.WHITE, 0)
