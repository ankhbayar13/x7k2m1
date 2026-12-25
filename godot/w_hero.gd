extends Page
# Heroes: list, the chosen hero, and the sheets (numbers and level, skill, gear, weapon, charm, story).
const LW := 176.0
var id := "chinggis"; var rf := 0; var only := false; var ws := ""; var rq := 0; var sk := 0
func has(k: String) -> bool: return k == "hero" or k.begins_with("h:")
func title(_k: String) -> String: return "Баатар"
func bg(_k: String) -> String: return "hero"
func enter(_k: String) -> void:
	load("res://hwatch.gd").on(w)
func hero_tick(t: float, _dt: float) -> void:
	if w.key != "hero" or w.panes.is_empty(): return
	var p: Pane = w.panes[0]; var s := 1.0 + 0.008 * (1 - cos(t * TAU / 4)); p.k.scale = Vector2(1 + (s - 1) * 0.6, s); p.k.position = p.size * Vector2(0.5, 1) * (Vector2.ONE - p.k.scale)
func list() -> Array: return HS.order().filter(func(i): return (rf == 0 or HS.H[i].s == rf) and (not only or HS.red(i)))
func pick(i: String) -> void: id = i; HS.newh.erase(i); w.redraw()
func filt(r: int) -> void:
	rf = r; var L := list(); if L.size() and not id in L: id = L[0]
	w.build(true)
func header(c: Kit, _k: String, r: Rect2) -> void:
	var x := r.position.x + 4; var y := r.position.y + 23; var n := 0; for i in HS.ids: n += 1 if HS.has(i) else 0
	var b := Rect2(x, y - 20, 58, 40); c.hit(b, filt.bind(0)); if rf == 0: c.ring(b, 2, Color("ffd770"), 10, Color("6b1c10"))
	else: c.ring(b, 1.5, Color("a8742c"), 10, Color("1a0d06cc"))
	c.tx(Kit.B9, "%d/%d" % [n, HS.ids.size()], b.get_center().x, y, 15, Color.WHITE, 0); x += 64
	for g in [5, 4, 3, 2, 1]:
		var q := Rect2(x, y - 20, 40, 40); c.hit(q, filt.bind(0 if rf == g else g)); if rf == g: c.dot(q.get_center(), 21, Color("ffc85a88"))
		c.im("gr%d" % g, q if rf == g else q.grow(-2), Color.WHITE if rf in [0, g] else Color(0.55, 0.55, 0.55)); x += 43
	var q := Rect2(x + 3, y - 19, 38, 38); c.hit(q.grow(2), func(): only = not only; filt(rf)); if only: c.dot(q.get_center(), 22, Color("9bf07a99"))
	c.im("hi2", q); x += 48
	c.btn(Rect2(r.end.x - 104, y - 20, 104, 40), "Дуудах", go("summon"), 0, 15); if HS.fsum > 0: dotr(c, Vector2(r.end.x - 6, y - 17))
	if r.end.x - 110 - x > 150: c.row([["i_stn", 24], [Kit.B9, GS.N(HS.stn()), 16, Color.WHITE], ["i_gold", 22], [Kit.B9, GS.cn(GS.res.gold), 16, Color.WHITE]], r.end.x - 114, y, 6, 1)
static func dotr(c: Kit, p: Vector2) -> void: c.dot(p, 7, Color("fff1cf")); c.dot(p, 5.4, Color("e0301e"))
func layout(k: String, r: Rect2) -> Array:
	if k.begins_with("h:"): return sheet(k, r.size)
	var RW := clampf(r.size.x * 0.35, 268, 300); var B: float = r.end.y + w.sb; var S := Rect2(r.position.x + LW, 50, r.size.x - LW - RW, B - 50); var P := Rect2(r.position.x, r.position.y, LW, r.size.y)
	return [[S, _art], [S, _stage], [P, func(c: Kit): c.panel(Rect2(Vector2.ZERO, c.size), 18)], [P.grow_individual(-11, -11, -11, -11), _list], [Rect2(r.end.x - RW, r.position.y, RW, r.size.y), _info]]
func _art(c: Kit) -> void:
	var s := c.dim("ha_" + id); var S := c.size; var q := minf((S.x - 40) / s.x, (S.y - 60) / s.y); var z := s * q; c.im("ha_" + id, Rect2((S.x - 58 - z.x) / 2, S.y - 26 - z.y, z.x, z.y), Color.WHITE if HS.has(id) else Color(0.16, 0.16, 0.18))
func _stage(c: Kit) -> void:
	var S := c.size; var cx := (S.x - 58) / 2; var o := HS.has(id)
	if o:
		var q := Rect2(maxf(5, cx - 108), S.y - 40, 216, 34); c.nine("h_lvb", q, 43, 17); c.tx(Kit.B9, "Lv %d" % HS.lv(id), q.position.x + 18, q.get_center().y, 17, Color.WHITE)
		for i in 6: c.im("st1" if i < HS.star(id) else "st0", Rect2(q.position.x + 76 + i * 21, q.position.y + 6, 21, 21))
		c.row([["rb_war", 26], [Kit.B9, GS.f(HS.power(id)), 23, Color("ffe08a")]], cx, 17, 5)
	else: var q := Rect2(cx - 76, S.y - 40, 152, 34); c.nine("h_lvb", q, 43, 17); c.tex(Assets.lock(), Rect2(q.position.x + 14, q.position.y + 6, 21, 21)); c.tx(Kit.B9, "Түгжээтэй", q.position.x + 40, q.get_center().y, 16, Color.WHITE)
	var L := [["hi1", "Үзүүлэлт", "h:stat", false]]
	if o: L.append(["hi2", "Lv %d" % (HS.lv(id) + 1) if HS.lv(id) < 30 else "Lv 30", "h:stat", HS.can_lv(id)]); L.append(["hi3", "Хэрэгсэл", "h:gear", false])
	var y := 34.0; for b in L: rnd(c, Vector2(S.x - 36, y + 27), b[0], b[1], w.ask.bind(b[2]), b[3]); y += 82
func rnd(c: Kit, p: Vector2, ic: String, s: String, cb: Callable, red := false) -> void:
	var dn := c.hit(Rect2(p.x - 36, p.y - 30, 72, 78), cb); c.im(ic, Rect2(p - Vector2(27, 27), Vector2(54, 54)).grow(-2 if dn else 0)); c.tx(Kit.B8, s, p.x, p.y + 37, 14, Kit.CRM, 0); if red: dotr(c, p + Vector2(20, -20))
func card(c: Kit, i: String, r: Rect2, cb: Callable) -> void:  # portrait in its frame, 72 x 86
	var h: Dictionary = HS.H[i]; var o := HS.has(i); if cb.is_valid(): c.hit(r.grow_individual(2, 0, 2, 20), cb)
	var k := r.size.x / 72.0; var g := Color.WHITE if o else Color(0.42, 0.42, 0.45)
	c.im("hx_" + i, Rect2(r.position + Vector2(8, 11) * k, Vector2(56, 64) * k), Color.WHITE if o else Color(0.3, 0.3, 0.32)); c.im("hf%d" % h.s, r, g)
	c.im("gr%d" % h.s, Rect2(r.position + Vector2(-3, -1) * k, Vector2(28, 28) * k), g)
func _list(c: Kit) -> float:
	var W := c.size.x; var g := (W - 144) / 3; var x := 0; var y := 2.0; var lk := false; var L := list()
	for i in L:
		var o := HS.has(i)
		if not o and not lk:
			lk = true; if x: x = 0; y += 112
			c.flat(Rect2(6, y + 11, W - 12, 1), Color("c99a4a77")); c.tex(Assets.lock(), Rect2(W / 2 - 11, y, 22, 22)); y += 30
		var r := Rect2(g + x * (72 + g), y, 72, 88); if i == id: c.shape(0, r.grow_individual(3, 2, 3, 18 if o else 2), 12, Color("ffc85a55"))
		card(c, i, r, pick.bind(i))
		if o:
			var q := Rect2(r.get_center().x - 18, r.end.y - 16, 36, 19); c.box(q, Color("1b6a33"), 1.5, Color("a6e6a6"), 9.5); c.tx(Kit.B9, str(HS.lv(i)), q.get_center().x, q.get_center().y, 13.5, Color.WHITE, 0)
			var n := HS.star(i); for s in n: c.im("st1", Rect2(r.get_center().x - n * 6 + s * 12, r.end.y + 3, 13, 13))
			if HS.red(i): dotr(c, r.position + Vector2(62, 14))
			if HS.newh.has(i): c.tag(Rect2(r.position + Vector2(28, 32), Vector2(44, 17)), "Шинэ", 12)
		x += 1; if x > 1: x = 0; y += 112 if o else 94
	if L.is_empty(): c.tx(Kit.B7, "Баатар алга", W / 2, 60, 15, Kit.SM, 0)
	return y + (112 if x else 0)
func _info(c: Kit) -> void:
	var S := c.size; var e := clampf(324 - S.y, 0, 34); c.panel(Rect2(Vector2.ZERO, S)); var h: Dictionary = HS.H[id]; var o := HS.has(id); var x := 20.0; var W := S.x - 40
	c.im("gr%d" % h.s, Rect2(x - 4, 12, 52, 52)); c.tx(Kit.TI, h.n, x + 54, 32, c.fpx(Kit.TI, h.n, 25, W - 90), Color("ffb964")); c.im("rb_info", Rect2(S.x - 50, 16, 32, 32)); c.hit(Rect2(S.x - 60, 6, 56, 52), w.ask.bind("h:bio"))
	var T: String = "Хаадын хаан" if id == "chinggis" else str(HS.D.TN[h.c]); c.tx(Kit.B7, "%s · %s" % [T, HS.D.TR[h.t]], x + 54, 54, 13, Color.WHITE)
	if h.f: c.tx(Kit.B7, h.f, x + 54, 71, 13, Kit.SM)
	var g := W / 4; for i in 4: skill(c, i, Vector2(x + g * (i + 0.5), 122 - e * 0.3), w.ask.bind("h:sk%d" % i))
	c.flat(Rect2(x, 186 - e * 0.75, W, 1), Color("d9a24a66"))
	var y := 220.0 - e; var mx := HS.star(id) >= 6; var n := HS.shn(id); c.im("hd_" + id, Rect2(x + 2, y - 25, 50, 50), Color.WHITE if o else Color(0.4, 0.4, 0.4)); c.im("hsk", Rect2(x - 6, y - 33, 66, 66))
	var need := 0 if not o or mx else HS.stc(id); c.tx(Kit.B7, "Хэлтэрхий", x + 68, y - 14, 14, Kit.CRM)
	c.tx(Kit.B9, "MAX" if mx else "%d/%d" % [n, need] if need else str(n), S.x - 20, y - 14, 17, Kit.GRN if mx or (need and n >= need) else Color.WHITE, 1)
	c.bar(Rect2(x + 68, y + 4, W - 70, 11), 1.0 if mx else float(n) / need if need else 0.0, Color("7ed957") if need and n >= need else Color("eeb33f"))
	var b := Rect2(x - 2, S.y - 70, W + 4, 54)
	if mx and HS.extra(id): c.btn(b, "Илүү хэлтэрхий · %d" % n, w.ask.bind("h:shx"), 0, 19)
	elif mx: c.btn(b, "Дээд од", Callable(), 0, 20, "", true)
	elif not o and id == "yesukhei": c.btn(b, "Аяны 30-р бүлгээс", func() -> void: w.main.camp_at = ["ch", 29]; w.open("camp"), 0, 18)
	elif not o: c.btn(b, "Дуудах", go("summon"), 0, 21)
	elif n >= need: c.btn(b, "Од нэмэх", w.act(HS.star_up.bind(id)), 0, 21, "", false, "st1")
	else: c.btn(b, "Хэлтэрхий олох", go("summon"), 1, 19)
func skill(c: Kit, i: int, p: Vector2, cb: Callable) -> void:
	var on := HS.skopen(id, i); var r := Rect2(p - Vector2(30, 30), Vector2(60, 60)); var dn := c.hit(Rect2(p.x - 32, p.y - 34, 64, 86), cb); if dn: r = r.grow(-2)
	if i == 3 and on: c.dot(p, 34, Color("ffb02c66"))
	icon(c, i, r.grow(-7), Color.WHITE if on else Color(0.3, 0.3, 0.32)); c.im("hsk", r, Color.WHITE if on else Color(0.62, 0.6, 0.58))
	if not on: c.tex(Assets.lock(), Rect2(p - Vector2(12, 13), Vector2(24, 24)))
	c.tx(Kit.B9 if on else Kit.B8, "Lv %d" % (HS.skl(id, i) if on else int(HS.D.K.ul[i])), p.x, p.y + 41, 14, Color.WHITE if on else Kit.ORG, 0)
	if HS.can_sk(id, i): dotr(c, p + Vector2(22, -22))
func icon(c: Kit, i: int, r: Rect2, col := Color.WHITE) -> void: c.im("hs_%s%d" % [id, i], r, col)

# ---- sheets
func sheet(k: String, S: Vector2) -> Array:
	var z: Vector2 = {"h:stat": Vector2(640 if HS.has(id) else 330, 330), "h:gear": Vector2(706, 340), "h:w": Vector2(430, 336), "h:r": Vector2(620, 344), "h:bio": Vector2(620, 336), "h:shx": Vector2(560, 336)}.get(k, Vector2(470, 322)); var r := Rect2((S - z) / 2, z)
	if k == "h:r": return [[r, _charms], [Rect2(r.position + Vector2(16, 120), z - Vector2(32, 194)), _clist]]
	if k == "h:bio": return [[r, _bio], [Rect2(r.position + Vector2(24, 82), z - Vector2(48, 104)), _btext]]
	return [[r, {"h:stat": _stat, "h:gear": _gear, "h:w": _wup, "h:shx": _shx}.get(k, _skill)]]
func frame(c: Kit, t: String, back := "") -> void:
	c.panel(Rect2(Vector2.ZERO, c.size)); if t: c.tx(Kit.TI, t, c.size.x / 2, 30, 22, Kit.GLD, 0)
	var x := Vector2(c.size.x - 30, 30); c.hit(Rect2(x - Vector2(28, 28), Vector2(56, 56)), w.unsheet); c.box(Rect2(x - Vector2(15, 15), Vector2(30, 30)), Color("2a1709"), 2, Color("c9973a"), 15); c.tx(Kit.B9, "×", x.x, x.y - 1, 22, Kit.CRM, 0)
	if back: c.im("h_back", Rect2(12, 10, 40, 40)); c.hit(Rect2(4, 2, 60, 56), w.ask.bind(back))
func _shx(c: Kit) -> void:  # shards a six star hero no longer needs
	var S := c.size; var n := HS.extra(id); var k: int = HS.D.K.sx[HS.H[id].s - 1]; frame(c, "Илүү хэлтэрхий · %d" % n); var y := 62.0
	if n < 1: c.tx(Kit.B8, "Илүү хэлтэрхий алга", S.x / 2, S.y / 2, 17, Kit.CRM, 0); return
	var B := [10, n] if n > 10 else [n]; var W := (S.x - 44 - 10 * (B.size() - 1)) / B.size()
	for i in B.size(): var q: int = B[i]; c.btn(Rect2(22 + i * (W + 10), y, W, 50), "%d → %d" % [q, q * k], w.act(HS.to_stone.bind(id, q)), 0, 19, "i_stn")
	c.tx(Kit.B7, "Ид шидийн чулуу болговол буцаах боломжгүй", S.x / 2, y + 66, 13.5, Kit.CRM, 0); y += 88
	if HS.limited(id): return
	var L := HS.same(id); var m := n / 10 * 10; c.flat(Rect2(24, y, S.x - 48, 1), Color("c99a4a66")); y += 20
	c.tx(Kit.B8, "Эсвэл %s зэргийн баатарт" % HS.D.RN[HS.H[id].s - 1] + (": %d → %d" % [m, m / 2] if m else ""), S.x / 2, y, 16, Kit.GLD, 0); y += 18
	if m < 10 or L.is_empty(): c.tx(Kit.B7, "10 хэлтэрхий хэрэгтэй" if m < 10 else "Ижил зэргийн баатар алга", S.x / 2, y + 34, 15, Kit.CRM, 0); return
	var w1 := minf(92, (S.x - 44) / L.size()); var x := S.x / 2 - w1 * L.size() / 2
	for i in L: var r := Rect2(x + 3, y, w1 - 6, 112); c.panel(r, 14); c.im("hd_" + i, Rect2(r.get_center().x - 28, y + 10, 56, 56)); c.tx(Kit.B8, HS.H[i].n, r.get_center().x, y + 78, c.fpx(Kit.B8, HS.H[i].n, 13, w1 - 18), Color.WHITE, 0); c.tx(Kit.B9, "%d/%d" % [HS.shn(i), HS.stc(i)], r.get_center().x, y + 95, 13, Kit.GLD, 0); c.hit(r, w.act(HS.to_hero.bind(id, i))); x += w1
func arrow(c: Kit, a: String, b: String, cx: float, cy: float, px := 18.0, n := "") -> void: c.row(([[Kit.B7, n, px * 0.8, Kit.CRM]] if n else []) + [[Kit.B9, a, px, Color.WHITE], [Kit.B8, "→", px, Kit.GLD], [Kit.B9, b, px, Kit.GRN]], cx, cy, 6)
func up(c: Kit, cost: Dictionary, x: float, y: float, W: float, th: float, s: String, cb: Callable) -> void:  # price tiles, button, and a way to get stones when short
	var lack: bool = HS.stn() < cost.stn; c.coststile(cost, Rect2(x, y, W, th))
	if lack:
		var P: Array = HS.D.pk; var g := (W - 8) / 2; for i in 2: var p: Dictionary = P[i]; c.btn(Rect2(x + i * (g + 8), y + th + 6, g, 46), "+%d чулуу" % p.n, w.act(HS.buy_stone.bind(p)), 0, 15, "%d Алт" % p.a, GS.res.alt < p.a, "", "i_alt")
	else: c.btn(Rect2(x, y + th + 5, W, 48), s, w.act(cb), 0, 20, "", not GS.has(cost))
func _stat(c: Kit) -> void:
	frame(c, HS.H[id].n); var o := HS.has(id); var s := HS.stats(id); var x := 26.0; var W := (c.size.x - 78) / 2 if o else c.size.x - 52
	c.row([["rb_war", 30], [Kit.B9, GS.f(s.p), 28, Color("ffe08a")]], x + W / 2, 76, 7); var y := 114.0; var mA := 5 * 50 * 2.5 * 1.87 * 0.5 * 1.1 * 1.6; var mH := 5 * 50 * 2.5 * 1.87 * 14 * 1.7 * 1.6
	for q in [["Цохилт", s.a, mA, "ff6a4a"], ["Амь", s.h, mH, "8fe08a"], ["Хурд", s.s, 46, "62aef5"], ["Зай", s.r, 120, "ffd24a"]]:
		c.tx(Kit.B7, q[0], x, y, 15); c.tx(Kit.B9, GS.f(q[1]), x + W, y, 17, Color.WHITE, 1); c.bar(Rect2(x + 74, y - 5, W - 158, 10), clampf(q[1] / q[2], 0.04, 1), Color(q[3])); y += 36
	c.tx(Kit.B7, "%s · %s" % [HS.D.TN[HS.H[id].c], HS.D.TR[HS.H[id].t]], x + W / 2, y + 8, 14, Kit.SM, 0)
	if not o: return
	x += W + 26; c.flat(Rect2(x - 13, 60, 1, c.size.y - 84), Color("d9a24a55")); var l := HS.lv(id)
	if l >= 30: c.tx(Kit.B9, "Lv 30", x + W / 2, 130, 30, Color.WHITE, 0); c.tx(Kit.B8, "Дээд түвшин", x + W / 2, 166, 17, Kit.GLD, 0); return
	arrow(c, "Lv %d" % l, "%d" % (l + 1), x + W / 2, 76, 24); arrow(c, GS.f(s.p), GS.f(HS.next_power(id)), x + W / 2, 108, 17, "Хүч"); arrow(c, "+%d%%" % roundi(3 * (l - 1)), "+%d%%" % roundi(3 * l), x + W / 2, 134, 17, "Түвшний хүч")
	up(c, HS.lvcost(id), x, 154, W, 100, "Ахиулах", HS.level.bind(id))
func _skill(c: Kit) -> void:
	var i := int(w.skey.right(1)); var K: Dictionary = HS.H[id].k[i]; var o := HS.has(id); var on := HS.skopen(id, i); var L := HS.skl(id, i); var W := c.size.x - 48; var x := 24.0
	frame(c, ""); icon(c, i, Rect2(x + 7, 25, 62, 62)); c.im("hsk", Rect2(x, 18, 76, 76)); c.tx(Kit.TI, K.n, x + 88, 42, c.fpx(Kit.TI, K.n, 22, W - 130), Kit.GLD); c.tx(Kit.B7, ("Сэрэлтийн ур чадвар · " if i == 3 else "") + "Хүлээлт %dс" % K.cd, x + 88, 68, 14, Kit.ORG)
	var y := c.para(Kit.B7, HS.sktext(id, i) + ".", x, 104, 15.5, W, Kit.WH, -1, 1.28); var cap := mini(10, HS.skcap(id)); var cx := c.size.x / 2; var b := Rect2(x, c.size.y - 70, W, 52); y = maxf(y + 22, 182)
	if not o: c.tx(Kit.B8, "Баатраа дуудаж олсны дараа нээгдэнэ", cx, y + 20, 16, Kit.ORG, 0); return
	if not on: c.tex(Assets.lock(), Rect2(cx - 15, y, 30, 30)); c.tx(Kit.B8, "Баатар Lv %d болоход нээгдэнэ" % HS.D.K.ul[i], cx, y + 50, 16, Kit.ORG, 0); return
	if L >= 10: c.tx(Kit.B9, "Lv 10  +%d%%" % 108, cx, y, 20, Color.WHITE, 0); c.tx(Kit.B8, "Дээд түвшин", cx, y + 32, 16, Kit.GLD, 0); return
	arrow(c, "Lv %d" % L, "%d / %d" % [L + 1, cap], x + W * 0.25, y, 19); arrow(c, "+%d%%" % (12 * (L - 1)), "+%d%%" % (12 * L), x + W * 0.74, y, 19, "Хүч"); c.bar(Rect2(x + 2, y + 18, W - 4, 9), L / 10.0)
	if L >= cap: c.tx(Kit.B8, "Баатар %d одтой болох хэрэгтэй" % (HS.star(id) + 1), cx, y + 46, 15.5, Kit.ORG, 0); c.btn(b, "Од нэмэх", w.unsheet, 0, 19); return
	var n := HS.skcost(id, i)
	if HS.stn() >= n: c.btn(b, "Ахиулах", w.act(HS.skill_up.bind(id, i)), 0, 19, "%d / %s" % [n, GS.f(HS.stn())], false, "", "i_stn")
	else:
		c.row([["i_stn", 22], [Kit.B8, "%d дутуу" % (n - HS.stn()), 15.5, Kit.RED]], cx, b.position.y - 14, 5); var g := (W - 8) / 2; for j in 2: var p: Dictionary = HS.D.pk[j]; c.btn(Rect2(x + j * (g + 8), b.position.y + 2, g, 50), "+%d чулуу" % p.n, w.act(HS.buy_stone.bind(p)), 0, 15, "%d Алт" % p.a, GS.res.alt < p.a, "", "i_alt")
func slot(c: Kit, r: Rect2, ic: String, s: String, on: bool, cb: Callable, bc := Color("d9a441"), t := "", mark := false) -> void:
	var dn := c.hit(r, cb); if dn: r = r.grow(-2)
	c.ring(r, 2, bc if on else Color("7a5a2c"), 11, Color("0d0704cc")); var p := Rect2(r.position + Vector2(8, 6), Vector2(r.size.x - 16, r.size.y - 30))
	if ic: c.fit(ic, p, Color.WHITE if on else Color(0.5, 0.5, 0.5, 0.45))
	else: c.tx(Kit.B9, "+", p.get_center().x, p.get_center().y, 32, Color("c9973a"), 0)
	var L := c.lines(Kit.B7, s, 12, r.size.x - 8) if c.tw(Kit.B7, s, 12) > r.size.x - 8 else PackedStringArray([s]); if L.size() > 1: c.flat(Rect2(r.position.x + 3, r.end.y - 31, r.size.x - 6, 27), Color("0d0704cc"))
	for j in L.size(): c.tx(Kit.B7, L[j], r.get_center().x, r.end.y - 13 - (L.size() - 1 - j) * 12.5, 13.0 if L.size() < 2 else 12.0, Kit.CRM if on else Kit.SM, 0)
	if t: var q := Rect2(r.position + Vector2(-2, -2), Vector2(26, 20)); c.box(q, bc, 0, bc, 6); c.tx(Kit.B9, t, q.get_center().x, q.get_center().y, 14, Color("1a0d04"), 0, false)
	if mark: var q := r.position + Vector2(r.size.x - 9, 9); c.dot(q, 9, Color("4fae3a")); c.tx(Kit.B9, "↑", q.x, q.y, 14, Color.WHITE, 0, false)
func _gear(c: Kit) -> void:
	frame(c, ""); var S := c.size; var h: Dictionary = HS.H[id]; var m := HS.mul(id); card(c, id, Rect2(34, 26, 104, 126), Callable()); c.tx(Kit.TI, h.n, 86, 172, c.fpx(Kit.TI, h.n, 19, 140), Color("ffb964"), 0)
	for i in 2: c.tx(Kit.B7, ["Цохилт", "Бие"][i], 22, 206 + i * 28, 14); c.tx(Kit.B9, "+%d%%" % roundi((m[i] - 1) * 100), 152, 206 + i * 28, 17, Kit.GRN, 1)
	c.btn(Rect2(20, 264, 134, 44), "Түүх", w.ask.bind("h:bio"), 1, 15)
	var x := 236.0; var z := Vector2(82, 92); var y := 20.0; for t in ["Зэвсэг", "Сахиус", "Хуяг"]: c.tx(Kit.TI, t, 168, y + 46, 17, Kit.GLD); y += 101
	for i in 3: var q: Dictionary = HS.D.W[i]; var l := HS.wl(id, q.k); slot(c, Rect2(Vector2(x + i * 89, 20), z), "hw_%s%d" % [q.k, clampi(ceili(l / 2.0), 1, 5)], "%s · %d" % [q.n, l], l > 0, func(): ws = q.k; w.ask("h:w"))
	var R: Array = HS.heq.get(id, [])
	for i in 3: var on := i < R.size(); slot(c, Rect2(Vector2(x + i * 89, 121), z), "hrl_" + R[i] if on else "", HS.R[R[i]].n if on else "Хоосон", on, func(): rq = i; w.ask("h:r"))
	for i in 5:
		var s: Array = HS.D.G.sl[i]; var a = HS.worn(id, s[0]); var v := HS.val(a, id); var better: bool = HS.it.any(func(q): return q.s == s[0] and HS.who(q.id) == "" and HS.val(q, id) > v)
		slot(c, Rect2(Vector2(x + i * 89, 222), z), "hg_%s%d" % [s[0], a.r if a else 1], s[1], a != null, go("arm:%s:%s" % [id, s[0]]), Color(HS.D.G.col[a.r]) if a else Color("d9a441"), HS.D.G.rn[a.r] if a else "", better)
	c.btn(Rect2(x + 3 * 89 + 6, 44, 168, 46), "Хуяг хувиргах", go("forge"), 1, 15); c.btn(Rect2(x + 3 * 89 + 6, 144, 168, 46), "Сахиус дуудах", go("rbox"), 1, 15)
func _wup(c: Kit) -> void:
	var q: Dictionary = HS.D.W.filter(func(a): return a.k == ws)[0]; var l := HS.wl(id, ws); var cx := c.size.x / 2; frame(c, q.n, "h:gear"); c.fit("hw_%s%d" % [ws, clampi(ceili(l / 2.0), 1, 5)], Rect2(cx - 32, 50, 64, 64)); var n := "Цохилт" if q.st == "a" else "Бие"
	if l >= 10: c.tx(Kit.B9, "Lv 10 / 10", cx, 140, 22, Color.WHITE, 0); c.tx(Kit.B8, "%s +%d%%" % [n, q.v * l], cx, 170, 17, Kit.GRN, 0); c.tx(Kit.B8, "Дээд түвшин", cx, 204, 17, Kit.GLD, 0); return
	arrow(c, "Lv %d" % l, "%d / 10" % (l + 1), cx - 88, 134, 18); arrow(c, "+%d%%" % (q.v * l), "+%d%%" % (q.v * (l + 1)), cx + 84, 134, 18, n); up(c, HS.wcost(l), 24, 156, c.size.x - 48, 104, "Ахиулах", HS.weapon_up.bind(id, ws))
func rl(c: Kit, r: Rect2, q: Dictionary, sub: String, b: String, cb: Callable, k := 0) -> void:
	c.tile(r); c.fit("hrl_" + q.id, Rect2(r.position + Vector2(6, 5), Vector2(r.size.y - 10, r.size.y - 10))); var x := r.position.x + r.size.y + 4; var W := r.size.x - r.size.y - 88
	c.tx(Kit.B8, q.n, x, r.position.y + 16, c.fpx(Kit.B8, q.n, 14.5, W), Kit.WH); for i in int(q.s): c.im("st1", Rect2(x + i * 13, r.position.y + 25, 13, 13))
	c.tx(Kit.B7, "%s +%d%%%s" % ["Цохилт" if q.st == "atk" else "Бие", q.v, sub], x, r.end.y - 11, 13, Kit.GRN); c.btn(Rect2(r.end.x - 80, r.get_center().y - 19, 74, 38), b, cb, k, 14)
func _charms(c: Kit) -> void:
	frame(c, "Сахиус сонгох", "h:gear"); var S := c.size; var R: Array = HS.heq.get(id, [])
	if rq < R.size(): rl(c, Rect2(S.x / 2 - 150, 54, 300, 58), HS.R[R[rq]], "", "Тайлах", func(): HS.rel_off(id, rq); w.ask("h:gear"), 1)
	else: c.tx(Kit.B7, "Хоосон нүд", S.x / 2, 84, 15, Kit.SM, 0)
	c.btn(Rect2(S.x / 2 - 120, S.y - 64, 240, 48), "Сахиус дуудах", go("rbox"), 0, 17)
func _clist(c: Kit) -> float:
	var L: Array = HS.D.R.filter(func(q): return HS.rel_free(q.id) > 0); L.sort_custom(func(a, b): return a.s * 100 + a.v > b.s * 100 + b.v); var W := (c.size.x - 8) / 2
	for i in L.size(): var q: Dictionary = L[i]; rl(c, Rect2((i % 2) * (W + 8), (i / 2) * 64, W, 58), q, " · %d ш" % HS.rel_free(q.id), "Зүүх", func(): HS.rel_on(id, rq, q.id); w.ask("h:gear"))
	if L.is_empty(): c.tx(Kit.B7, "Чөлөөт сахиус алга", c.size.x / 2, 50, 15, Kit.SM, 0)
	return ceilf(L.size() / 2.0) * 64
func _bio(c: Kit) -> void: frame(c, HS.H[id].n); c.tx(Kit.B7, HS.H[id].e, c.size.x / 2, 58, 14.5, Kit.ORG, 0)
func _btext(c: Kit) -> float:
	var y := 2.0; var B: Array = HS.H[id].b
	for i in 4:
		if B[i] in ["", "—"]: continue
		c.tx(Kit.TI, ["Гарал", "Чингистэй уулзсан", "Үйлс", "Өнгөрсөн"][i], 0, y + 9, 16, Kit.GLD); y = c.para(Kit.B6, B[i], 0, y + 20, 15, c.size.x, Kit.WH, -1, 1.32) + 10
	return c.para(Kit.B6, "Зарим он, гарал эх сурвалжаас хамаарч өөр байж болно.", 0, y, 12.5, c.size.x, Kit.SM) + 4
