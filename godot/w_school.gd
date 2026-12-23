extends Page
# «Баатар сургах»: heroes sit in the hero school and gain a level every 24 hours. Rules from main (index.html, id="hschool").
var bk := "bkS"; var at := 0; var said := 0.0
func has(k: String) -> bool: return k in ["school", "book", "hs:pick", "hs:info"]
func title(k: String) -> String: return "Баатрын ном" if k == "book" else "Баатар сургах"
func bg(_k: String) -> String: return "army"
func live(_k: String) -> bool: return HS.sc.any(func(q): return q != null)
func enter(_k: String) -> void: load("res://hwatch.gd").on(w); HS.school(true)
func hero_tick(t: float, _dt: float) -> void:
	if t - said >= 1.0 or t < said: said = t; HS.school()
func header(c: Kit, k: String, r: Rect2) -> void:
	if k == "book": return
	c.im("rb_info", Rect2(r.end.x - 40, r.position.y + 7, 32, 32)); c.hit(Rect2(r.end.x - 54, r.position.y, 54, 48), w.ask.bind("hs:info")); c.row([[Kit.B8, "Сургууль", 15, Kit.CRM], [Kit.B9, "Lv %d" % GS.lv("school"), 18, Kit.GLD]], r.end.x - 52, r.position.y + 23, 6, 1)
func layout(k: String, r: Rect2) -> Array:
	if k == "hs:info": var z := Vector2(500, 252); return [[Rect2((r.size - z) / 2, z), _rules]]
	if k == "hs:pick": var z := Vector2(minf(620, r.size.x - 24), minf(338, r.size.y - 24)); var q := Rect2((r.size - z) / 2, z); return [[q, _frame], [Rect2(q.position + Vector2(18, 58), z - Vector2(36, 72)), _pick]]
	if k == "book":
		var a := clampf(r.size.x * 0.27, 190, 230); var R := Rect2(r.position.x + a + 8, r.position.y, r.size.x - a - 8, r.size.y)
		return [[Rect2(r.position, Vector2(a, r.size.y)), _books], [R, func(c: Kit): c.panel(Rect2(Vector2.ZERO, c.size))], [R.grow(-14), _give]]
	var W := (r.size.x - 16) / 3; return range(3).map(func(i): return [Rect2(r.position + Vector2(i * (W + 8), 0), Vector2(W, r.size.y)), _seat.bind(i)])
func _seat(c: Kit, i: int) -> void:
	var S := c.size; var cx := S.x / 2; c.panel(Rect2(Vector2.ZERO, S)); var b := Rect2(20, S.y - 68, S.x - 40, 52); var q = HS.sc[i]; var m := (S.y - 60) / 2
	if i >= HS.seats():
		c.tex(Assets.lock(), Rect2(cx - 27, m - 44, 54, 54), Color(0.8, 0.8, 0.8)); c.tx(Kit.B8, "Сургууль Lv %d" % [1, 11, 17][i], cx, m + 38, 17, Kit.ORG, 0); return
	if q == null:
		var r := Rect2(cx - 48, m - 56, 96, 96); var dn := c.hit(r.grow(10), choose.bind(i)); c.ring(r.grow(-3 if dn else 0), 2, Color("c99a4aaa"), 16, Color("0d070499")); c.tx(Kit.B9, "+", cx, r.get_center().y - 3, 58, Kit.GLD, 0)
		c.tx(Kit.B7, "Хоосон суудал", cx, m + 66, 15, Kit.SM, 0); c.btn(b, "Баатар суулгах", choose.bind(i), 0, 17); return
	var k := clampf((S.y - 200) / 88, 1.0, 1.6); w.find("hero").card(c, q.id, Rect2(cx - 36 * k, 20, 72 * k, 88 * k), Callable()); var y := S.y - 68 - 80.0; var n: String = HS.H[q.id].n; var l := HS.lv(q.id); var t := HS.sleft(q)
	c.tx(Kit.TI, n, cx, y, c.fpx(Kit.TI, n, 20, S.x - 36), Color("ffb964"), 0); c.row([[Kit.B9, "Lv %d" % l, 17, Color.WHITE], [Kit.B9, "➜", 15, Color("ffd770")], [Kit.B9, str(l + 1), 17, Kit.GRN], [Kit.B8, GS.T(t), 14.5, Kit.CRM]], cx, y + 26, 7)
	c.bar(Rect2(24, y + 44, S.x - 48, 10), 1.0 - t / HS.DAY); c.btn(b, "Гаргах", w.act(HS.sout.bind(i)), 1, 17)
func choose(i: int) -> void: at = i; w.ask("hs:pick")
func _frame(c: Kit) -> void: w.find("hero").frame(c, "Суулгах баатар")
func _pick(c: Kit) -> float:
	var L := HS.sfree(); var n := int(c.size.x / 88); var g := c.size.x / n; var h = w.find("hero")
	for j in L.size():
		var r := Rect2((j % n) * g + (g - 72) / 2, (j / n) * 116 + 4, 72, 88); h.card(c, L[j], r, seat.bind(L[j])); var q := Rect2(r.get_center().x - 25, r.end.y - 14, 50, 20); c.box(q, Color("1b6a33"), 1.5, Color("a6e6a6"), 10); c.tx(Kit.B9, "Lv %d" % HS.lv(L[j]), q.get_center().x, q.get_center().y, 13, Color.WHITE, 0)
	if L.is_empty(): c.tx(Kit.B7, "Суулгах баатар алга", c.size.x / 2, 60, 15, Kit.SM, 0)
	return ceilf(L.size() / float(n)) * 116
func seat(id: String) -> void:
	if HS.sput(at, id): w.say("%s сургуульд суулаа" % str(HS.H[id].n).split(" ")[0])
	w.unsheet(); w.redraw()
func _rules(c: Kit) -> void:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Баатрын сургууль", S.x / 2, 32, 21, Kit.GLD, 0); var y := 56.0
	for s in ["24 цаг тутамд 1 түвшин ахина. Тоглоогүй байхад ч хугацаа явна.", "Суудал: Lv 1–10 → 1, Lv 11–16 → 2, Lv 17+ → 3.", "Lv 30 хүрмэгц сургуулиас өөрөө гарна.", "Сургуульд байхдаа тулалдаанд оролцоно.", "Гаргавал хуримтлагдсан цаг тоологдохгүй."]:
		c.dot(Vector2(30, y + 10), 3.5, Kit.GLD); y = c.para(Kit.B7, s, 42, y, 14.5, S.x - 66, Kit.WH, -1, 1.3) + 5
	c.btn(Rect2(S.x / 2 - 80, S.y - 58, 160, 44), "Ойлголоо", w.unsheet, 0, 16)
# ---- training books
func _books(c: Kit) -> void:
	var S := c.size; var H := (S.y - 8) / 2
	for i in 2:
		var k: String = ["bkS", "bkL"][i]; var r := Rect2(0, i * (H + 8), S.x, H); var on := bk == k; c.hit(r, w.act(func(): bk = k)); c.panel(r); if on: c.ring(r.grow(-7), 2.5, Color("ffd35a"), 10)
		c.fit(k, Rect2(18, r.position.y + 20, S.x * 0.42, H - 40)); var x := S.x * 0.42 + 26; var y := r.get_center().y; c.tx(Kit.TI, HS.BOOK[k][0], x, y - 28, c.fpx(Kit.TI, HS.BOOK[k][0], 18, S.x - x - 14), Kit.GLD); c.tx(Kit.B9, "+%d" % HS.BOOK[k][1], x, y, 20, Kit.GRN); c.tx(Kit.B9, "×%d" % int(GS.it.get(k, 0)), x, y + 28, 19, Color.WHITE)
func _give(c: Kit) -> float:
	var L: Array = HS.own.keys().filter(func(q): return HS.has(q) and HS.H.has(q)); L.sort_custom(func(a, b): return HS.lv(a) > HS.lv(b)); var K := 2 if c.size.x >= 500 else 1; var W := (c.size.x - 8 * (K - 1)) / K; var n := int(GS.it.get(bk, 0))
	for i in L.size():
		var id: String = L[i]; var r := Rect2((i % K) * (W + 8), (i / K) * 70, W, 64); var l := HS.lv(id); var x := r.position.x + 68; var nm: String = HS.H[id].n; c.tile(r); c.fit("hd_" + id, Rect2(r.position + Vector2(7, 6), Vector2(52, 52)))
		c.tx(Kit.B8, nm, x, r.position.y + 17, c.fpx(Kit.B8, nm, 15, W - 160), Kit.WH); c.tx(Kit.B9, "Lv %d" % l, x, r.position.y + 37, 14, Color("ffe08a"))
		if l < 30: c.tx(Kit.B7, "%d/%d" % [HS.xp.get(id, 0), HS.xneed(l)], r.end.x - 92, r.position.y + 37, 12.5, Kit.SM, 1); c.bar(Rect2(x, r.end.y - 14, W - 160, 7), HS.xp.get(id, 0) / float(HS.xneed(l)))
		c.btn(Rect2(r.end.x - 84, r.position.y + 11, 78, 42), "Өгөх" if l < 30 else "Дээд", w.act(HS.read.bind(bk, id)), 0, 15.5, "", l >= 30 or n < 1)
	return ceilf(L.size() / float(K)) * 70
