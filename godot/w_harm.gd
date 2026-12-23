extends Page
# Hero armour: choosing it for a hero ("arm:hero:kind") and joining pieces into a better grade ("forge").
var id := ""; var s := "sword"; var pk = null
var r := 1; var fl := 0; var ty := "sword"; var L := []; var got = null; var fa := -1.0; var pop := 1.0; var ask := {}
func has(k: String) -> bool: return k.begins_with("arm:") or k in ["forge", "f:ask", "f:where"]
func title(k: String) -> String: return "Хуяг хувиргах" if k == "forge" else HS.H[id].n
func bg(_k: String) -> String: return "hero"
func enter(k: String) -> void:
	load("res://hwatch.gd").on(w); fa = -1.0
	if k == "forge":
		r = 1
		for q in [1, 2, 3, 4]: if HS.easy(q).size() >= HS.need(q): r = q; break
		fl = 0; grade(r)
	else: var a := k.split(":"); id = a[1]; s = a[2]; pk = null
func hero_tick(_t: float, dt: float) -> void:
	if w.key != "forge": return
	if fa >= 0.0:
		fa += dt / 0.42
		if fa >= 1.0: fa = -1.0; done()
		w.panes[2].k.queue_redraw()
	elif pop < 1.0: pop = minf(1.0, pop + dt / 0.45); w.panes[2].k.queue_redraw()
func header(c: Kit, k: String, q: Rect2) -> void:
	var R := [["i_stn", 25], [Kit.B9, GS.f(HS.stn()), 17, Color.WHITE]]; if k != "forge": R = [["rb_war", 27], [Kit.B9, GS.f(HS.power(id)), 19, Color("ffe08a")], [Kit.B7, " ", 14, Color.WHITE]] + R
	c.row(R, q.end.x - 8, q.position.y + 23, 6, 1)
func gc(g) -> Color: return Color(HS.D.G.col[int(g)])
func gn(g) -> String: return HS.D.G.rn[int(g)]
func kind() -> String:
	for x in HS.D.G.sl: if x[0] == s: return "Цохилт" if x[3] == "a" else "Бие"
	return ""
func cell(c: Kit, x: Dictionary, q: Rect2, cb := Callable(), sel := false, faint := false, face := true) -> void:  # one piece: {s, r, st, id?}
	if cb.is_valid() and c.hit(q, cb): q = q.grow(-2)
	var g := gc(x.r); var al := 0.45 if faint else 1.0; if sel: c.shape(0, q.grow(4), 13, Color("fff3c4"))
	c.box(q, g.darkened(0.78), 2, g if al == 1.0 else g.darkened(0.5), 10); c.fit("hg_%s%d" % [x.s, x.r], q.grow(-q.size.x * 0.1), Color(1, 1, 1, al))
	var z := clampf(q.size.x * 0.34, 17, 24); var t := Rect2(q.position - Vector2(1, 1), Vector2(z, z)); c.box(t, g if al == 1.0 else g.darkened(0.5), 0, g, 6); c.tx(Kit.B9, gn(x.r), t.get_center().x, t.get_center().y, z * 0.66, Color("1a0d04"), 0, false)
	var n := int(x.st); if n > 1: for i in n: c.im("st1", Rect2(q.get_center().x - n * 5.5 + i * 11, q.end.y - 14, 12, 12))
	if face and x.has("id"):
		var o := HS.who(x.id); if o: var f := Rect2(q.end.x - 18, q.position.y - 5, 24, 24); c.dot(f.get_center(), 13.5, Color("ffd777")); c.dot(f.get_center(), 12, Color("46230c")); c.im("hd_" + o, f)
	if x.get("h", ""): c.tx(Kit.B9, "♥", q.position.x + 9, q.end.y - 10, 13, Color("ff7b8a"), 0)
func hole(c: Kit, q: Rect2, k: String, cb := Callable(), sel := false) -> void:
	if cb.is_valid(): c.hit(q, cb)
	if sel: c.shape(0, q.grow(4), 13, Color("fff3c4"))
	c.box(q, Color("160b04"), 2, Color("7a5a2c"), 10)
	if k: c.fit("hg_%s1" % k, q.grow(-q.size.x * 0.12), Color(0.5, 0.5, 0.5, 0.4))
	else: c.tx(Kit.B9, "+", q.get_center().x, q.get_center().y - 1, q.size.x * 0.5, Color("c9973a"), 0)

func layout(k: String, q: Rect2) -> Array:
	if k == "f:ask": var z := Vector2(430, 214); return [[Rect2((q.size - z) / 2, z), _ask]]
	if k == "f:where": var z := Vector2(420, 306); return [[Rect2((q.size - z) / 2, z), _where]]
	var o := q.position; var S := q.size
	if k == "forge":
		var A := clampf(S.x * 0.31, 218, 262); var B := clampf(S.x * 0.25, 184, 214)
		return [[Rect2(o, Vector2(A, S.y)), _mine], [Rect2(o + Vector2(14, 58), Vector2(A - 28, S.y - 72)), _pieces], [Rect2(o.x + A, o.y - 6, S.x - A - B, S.y + 6), _ring], [Rect2(q.end.x - B, o.y, B, S.y), _grades]]
	var C := clampf(S.x * 0.47, 350, 400); return [[Rect2(o.x + 130, 50, S.x - C - 130, q.end.y + w.sb - 50), _art], [Rect2(o, Vector2(172, S.y)), _slots], [Rect2(q.end.x - C, o.y, C, S.y), _choose], [Rect2(q.end.x - C + 18, o.y + 122, C - 36, S.y - 196), _all]]
# ---- choosing
func own() -> Array:
	var c = HS.worn(id, s); var M := HS.it.filter(func(x): return x.s == s); M.sort_custom(func(a, b): return (HS.val(a, id) + (9 if a == c else 0)) > (HS.val(b, id) + (9 if b == c else 0))); return M
func chosen():
	var x = HS.item(pk) if pk != null else null; if x != null and x.s == s: return x
	var c = HS.worn(id, s); var M := own(); for y in M: if y != c and HS.who(y.id) == "" and HS.val(y, id) > HS.val(c, id): return y
	return c if c != null else M[0] if M.size() else null
func _art(c: Kit) -> void:
	var z := c.dim("ha_" + id); var S := c.size; var q := minf((S.x - 10) / z.x, (S.y - 22) / z.y); z *= q; c.im("ha_" + id, Rect2((S.x - z.x) / 2 + 8, S.y - 14 - z.y, z.x, z.y))
func _slots(c: Kit) -> void:
	var h := c.size.y / 5; for i in 5:
		var q: Array = HS.D.G.sl[i]; var x = HS.worn(id, q[0]); var z := minf(56, h - 10); var b := Rect2(4, i * h + (h - z) / 2, z, z); var cb: Callable = w.act(func(): s = q[0]; pk = null; w.panes[3].off = 0.0; w.panes[3].place())
		if x: cell(c, x, b, cb, s == q[0], false, false)
		else: hole(c, b, q[0], cb, s == q[0])
		c.hit(Rect2(0, i * h, 150, h), cb); c.tx(Kit.B8, q[1], b.end.x + 10, b.get_center().y - 9, 15, gc(x.r) if x else Kit.CRM); c.tx(Kit.B7, "+%d%%" % roundi(HS.val(x, id) * 100) if x else "Хоосон", b.end.x + 10, b.get_center().y + 10, 14, Color.WHITE if x else Kit.SM)
		if HS.it.any(func(y): return y.s == q[0] and HS.who(y.id) == "" and HS.val(y, id) > HS.val(x, id)): var p := b.position + Vector2(z - 2, 2); c.dot(p, 9.5, Color("4fae3a")); c.tx(Kit.B9, "↑", p.x, p.y, 14, Color.WHITE, 0, false)
func _choose(c: Kit) -> void:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); var x = chosen(); var n = HS.worn(id, s); var W := S.x - 36; c.im("rb_info", Rect2(S.x - 40, 10, 28, 28)); c.hit(Rect2(S.x - 50, 2, 48, 44), w.ask.bind("f:where")); var b := Rect2(16, S.y - 66, W + 4, 50)
	if x == null: c.tx(Kit.TI, HS.slname(s), S.x / 2, 30, 20, Kit.GLD, 0); c.tx(Kit.B8, "Энэ төрлийн хуяг алга", S.x / 2, S.y / 2 - 10, 16, Kit.CRM, 0); c.btn(b, "Хувиргаж гаргах", w.open.bind("forge", w.key), 0, 18); return
	var side := func(y, X: float, t: String) -> void:
		var q := Rect2(X, 40, 66, 66); if y: cell(c, y, q)
		else: hole(c, q, s)
		c.tx(Kit.B7, t, X + 76, 50, c.fpx(Kit.B7, t, 13, W / 2 - 86), Kit.SM); c.tx(Kit.B9, "+%d%%" % roundi(HS.val(y, id) * 100), X + 76, 74, 20, Kit.GRN if y == x and HS.val(y, id) > HS.val(n, id) else Color.WHITE); c.tx(Kit.B7, kind(), X + 76, 96, 13.5, Kit.CRM)
	var o := HS.who(x.id)
	if x == n: side.call(n, 18.0 + W * 0.25, "Өмссөн")
	else: side.call(n, 18.0, "Одоо"); c.tx(Kit.B9, "→", S.x / 2 - 4, 74, 22, Kit.GLD, 0); side.call(x, 26.0 + W / 2, HS.H[o].n if o else "Шинэ")
	var g := (W - 8) / 3; var cost := HS.star_cost(x)
	if x == n: c.btn(Rect2(16, b.position.y, g + 4, 50), "Тайлах", w.act(func(): HS.take_off(id, s); pk = null), 1, 16)
	else: c.btn(Rect2(16, b.position.y, g + 4, 50), "Өмсгөх", w.act(func(): HS.put_on(id, x.id); pk = null), 0, 16)
	if cost: c.btn(Rect2(24 + g, b.position.y, g, 50), "Од +1", w.act(func(): pk = x.id; HS.item_up(x)), 0 if x == n else 1, 16, str(cost), HS.stn() < cost, "", "i_stn")
	else: c.btn(Rect2(24 + g, b.position.y, g, 50), "Дээд од", Callable(), 1, 15, "", true)
	c.btn(Rect2(30 + 2 * g, b.position.y, g + 2, 50), "Хувиргах", w.open.bind("forge", w.key), 1, 15)
func _all(c: Kit) -> float:
	var M := own(); var x = chosen(); var n := int((c.size.x - 4) / 62); var g := (c.size.x - 8 - n * 52.0) / (n - 1)
	for i in M.size(): var y: Dictionary = M[i]; cell(c, y, Rect2(4 + (i % n) * (52 + g), 8 + (i / n) * 64, 52, 52), w.act(func(): pk = y.id), y == x)
	return ceilf(M.size() / float(n)) * 64 + 8
func _where(c: Kit) -> void:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Хаанаас олох", S.x / 2, 32, 21, Kit.GLD, 0); var y := 70.0
	for q in [["Тулаанд ялах", "%d%%" % roundi(HS.D.G.drop * 100)], ["Аяны бүлгийн босс", "заавал"], ["Дайн, баазын хайрцаг", "D"], ["Клан дайн, эзлэлт", "C"], ["Домогт хайрцаг", "A"], ["Хувиргах", "5 F → D"]]:
		c.tx(Kit.B7, q[0], 30, y, 16); c.tx(Kit.B9, q[1], S.x - 30, y, 16, Color("ffd777"), 1); c.flat(Rect2(28, y + 17, S.x - 56, 1), Color("c99a4a44")); y += 37

# ---- joining
func grade(q: int) -> void: r = q; got = null; ty = HS.lacking(r + 1); L = HS.auto(r)
func tap(x: Dictionary) -> void:
	if fa >= 0: return
	got = null; if L.has(x.id): L.erase(x.id); return
	var o := HS.who(x.id); if o: GS.say(HS.H[o].n + " өмссөн байна"); return
	if x.r >= 5: GS.say("A бол дээд зэрэг"); return
	if x.r != r: r = int(x.r); L = []; ty = HS.lacking(r + 1)
	if L.size() >= HS.need(r): L.pop_front()
	L.append(x.id)
func fill() -> void:
	if fa >= 0: return
	got = null; L = HS.auto(r); if L.size() < HS.need(r): GS.say("%s хуяг дутуу: %d/%d" % [gn(r), HS.easy(r).size(), HS.need(r)])
func start(sure := false) -> void:
	if fa >= 0 or L.size() != HS.need(r): return
	if not sure and L.any(func(i): var x = HS.item(i); return x.st > 1 or x.get("h", "")): ask = {t = "Одтой хуяг байна", d = "Хувиргавал алга болно. Одонд зарцуулсан чулууны тал буцаж ирнэ.", f = start.bind(true)}; w.ask("f:ask"); return
	got = null; fa = 0.0; w.unsheet(); w.redraw()
func done() -> void:
	var g := HS.fuse(L, ty); if g.is_empty(): L = []; GS.say("Болсонгүй, дахин сонгоно уу"); w.redraw(); return
	L = HS.auto(r); got = g.x; pop = 0.0
	if g.back: GS.say("+%d чулуу буцаж ирлээ" % g.back)
	w.redraw()
func every() -> void:
	if fa >= 0: return
	var n := HS.easy(r).size() / HS.need(r); if n < 1: return
	ask = {t = "%d %s → %d %s" % [n * HS.need(r), gn(r), n, gn(r + 1)], d = "Гарах төрөл нь танд хамгийн дутуугаас эхэлнэ. Өмссөн, одтой хуяг орохгүй.", f = many}; w.ask("f:ask")
func many() -> void:
	var n := 0; var x = null; var q := r
	while n < 200:
		var A := HS.auto(q); if A.size() < HS.need(q): break
		var g := HS.fuse(A, HS.lacking(q + 1)); if g.is_empty(): break
		x = g.x; n += 1
	grade(q); got = x; pop = 0.0; GS.say("%d ширхэг %s хуяг авлаа" % [n, gn(q + 1)]); w.unsheet(); w.redraw()
func _ask(c: Kit) -> void:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, ask.t, S.x / 2, 38, 22, Kit.GLD, 0); c.para(Kit.B7, ask.d, 28, 62, 15.5, S.x - 56, Kit.WH, 0, 1.35)
	c.btn(Rect2(22, S.y - 68, S.x / 2 - 28, 50), "Болих", w.unsheet, 1, 18); c.btn(Rect2(S.x / 2 + 6, S.y - 68, S.x / 2 - 28, 50), "Хувиргах", ask.f, 0, 18)
func _mine(c: Kit) -> void:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); var g := (S.x - 28 - 46) / 5; var A := Rect2(12, 14, 44, 36)
	for i in 6:
		var q := A if i == 0 else Rect2(60 + (i - 1) * g, 14, g - 4, 36); var col := Color("ffd777") if i == 0 else gc(i); c.hit(q.grow_individual(2, 6, 2, 6), w.act(func(): fl = i; w.panes[1].off = 0.0; w.panes[1].place()))
		c.box(q, col if fl == i else Color("160b04"), 1.5, col, 8); c.tx(Kit.B9, str(HS.it.size()) if i == 0 else gn(i), q.get_center().x, q.get_center().y, 15, Color("2a1402") if fl == i else col, 0, fl != i)
func _pieces(c: Kit) -> float:
	var M := HS.it.filter(func(x): return fl == 0 or x.r == fl); var so := []; for x in HS.D.G.sl: so.append(x[0])
	M.sort_custom(func(a, b): return [a.r, so.find(a.s), a.st, a.id] < [b.r, so.find(b.s), b.st, b.id]); var n := 4; var z := (c.size.x - 4 - 3 * 9) / 4
	for i in M.size():
		var x: Dictionary = M[i]; var q := Rect2(4 + (i % n) * (z + 8), 6 + (i / n) * (z + 12), z, z); var on := L.has(x.id); cell(c, x, q, w.act(tap.bind(x)), on, HS.who(x.id) != "")
		if on: c.dot(q.end - Vector2(9, 9), 9, Color("4fae3a")); c.im("st1", Rect2(q.end - Vector2(15, 15), Vector2(12, 12)))
	if M.is_empty(): c.tx(Kit.B7, "Хуяг алга", c.size.x / 2, 60, 15, Kit.SM, 0)
	return ceilf(M.size() / float(n)) * (z + 12) + 6
func _ring(c: Kit) -> void:
	var S := c.size; var n := HS.need(r); var cx := S.x / 2; var R := minf(84, (S.y - 130) / 2 - 24); var cy := R + 28; var full := L.size() == n; var o: Dictionary = got if got != null else {s = ty, r = r + 1, st = 1}; var g := gc(o.r)
	for i in 5: c.dot(Vector2(cx, cy), R * (1.35 - i * 0.2), Color(g, 0.05))
	c.hoop(Vector2(cx, cy), R, 2.5, Color("d79a3ccc")); var k := clampf(fa, 0, 1); k = k * k
	for i in n:
		var a := -PI / 2 + i * TAU / n; var p := Vector2(cx, cy) + Vector2(cos(a), sin(a)) * R * (1 - k); var z := 46.0 * (1 - 0.7 * k); var q := Rect2(p - Vector2(z, z) / 2, Vector2(z, z))
		var x = HS.item(L[i]) if i < L.size() else null
		if x: cell(c, x, q, w.act(tap.bind(x)))
		else: hole(c, q, "", w.act(fill))
	var e := 1.0 if pop >= 1 or got == null else 1 + 0.35 * sin(pop * PI); if pop < 1 and got != null: c.im("rays", Rect2(Vector2(cx, cy) - Vector2(130, 130) * (0.6 + pop * 0.6), Vector2(260, 260) * (0.6 + pop * 0.6)), Color(1, 1, 1, 1 - pop))
	var z := 62.0 * e; cell(c, o, Rect2(cx - z / 2, cy - z / 2, z, z), Callable(), false, not full and got == null)
	var y := S.y - 118; var t := minf(50, (S.x - 40) / 5 - 8); for i in 5: var q: Array = HS.D.G.sl[i]; cell(c, {s = q[0], r = r + 1, st = 1}, Rect2(cx + (i - 2) * (t + 9) - t / 2, y, t, t), w.act(func(): if fa < 0: ty = q[0]; got = null), q[0] == ty, q[0] != ty)
	c.btn(Rect2(cx - minf(150, S.x / 2 - 8), S.y - 58, minf(300, S.x - 16), 52), "Хувиргах  %d %s → 1 %s" % [n, gn(r), gn(r + 1)], start, 0, 18, "", not full or fa >= 0)
func _grades(c: Kit) -> void:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); var h := (S.y - 140) / 4; var W := S.x - 28
	for i in 4:
		var q := Rect2(14, 14 + i * h, W, h - 6); var g := i + 1; var n := HS.free_of(g).size(); var m := HS.need(g); c.hit(q, w.act(func(): if fa < 0: grade(g)))
		c.ring(q, 1.5, Color("ffd777") if g == r else Color("5c3c18"), 9, Color("5a360f") if g == r else Color("0d0704bb")); var y := q.get_center().y - 5
		c.row([[Kit.B9, str(m), 16, Color.WHITE], [Kit.B9, gn(g), 18, gc(g)], [Kit.B8, "→", 15, Kit.GLD], [Kit.B9, gn(g + 1), 18, gc(g + 1)]], q.position.x + 10, y, 6, -1); c.tx(Kit.B9, "%d/%d" % [n, m], q.end.x - 10, y, 15, Kit.GRN if n >= m else Kit.SM, 1); c.bar(Rect2(q.position.x + 10, q.end.y - 10, W - 20, 5), minf(1, n / float(m)), gc(g + 1))
	c.btn(Rect2(12, S.y - 122, W + 4, 50), "Автоматаар", w.act(fill), 1, 16); c.btn(Rect2(12, S.y - 66, W + 4, 50), "Бүх %s" % gn(r), every, 0, 17, "", HS.easy(r).size() < HS.need(r))
