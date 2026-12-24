extends Node2D
# Decorating: takes the place of place.gd while it is on (the same calls from main.gd). One finger draws, two fingers zoom.
const CATS := [["tile", "Хавтан", "t10"], ["fence", "Хашаа", "f3"], ["prop", "Эдлэл", "p11"], ["plant", "Ургамал", "p14"], ["stupa", "Суварга", "stupa"], ["tower", "Цамхаг", "tower"]]
var main; var w; var d; var was; var layer := Control.new(); var L := Kit.new(); var R := Kit.new(); var T := Kit.new(); var B := Pane.new(); var kits := []
var cat := "tile"; var pick := {tile = 0, fence = 0, prop = 0, plant = 14}; var rub := false; var draws := true; var stamp := false; var ok := false; var active := false
var ti = null; var tk: Kit; var hover = null; var last = null; var from := Vector2.ZERO; var moved := false; var pin = null; var ghost := Node2D.new(); var t0 := 0; var seen := 0.0
func start(m) -> void:
	main = m; w = m.world; d = w.deco; was = m.place; w.add_child(self); m.layer.add_child(layer); layer.mouse_filter = Control.MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; ghost.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(ghost); ghost.draw.connect(_ghost)
	for q in [L, R, T, B]: layer.add_child(q)
	L.paint = _left; R.paint = _right; T.paint = _top; B.k.paint = _items; B.side = true; kits = [L, R, T]
func on() -> bool: return active
func begin() -> void: d.begin(); active = true; main.place = self; layer.visible = true; visible = true; main.hud.visible = false; rub = false; draws = true; stamp = false; hover = null; relay(); GS.say("Хуруугаараа зурна")
func end() -> void:
	if d.cur != null: d.shut()
	d.undo.clear(); active = false; main.place = was; layer.visible = false; visible = false; main.hud.visible = not main.nohud
func done() -> void: pass
func relay() -> void:
	var h = main.hud; var S: Vector2 = h.size; layer.scale = h.scale; for q in [L, R, T, B.k]: q.dens = h.dens
	L.position = Vector2(h.sl, 8); L.size = Vector2(96, S.y - 8 - h.sb); R.size = Vector2(104, S.y - 8 - h.sb); R.position = Vector2(S.x - h.sr - 104, 8); T.size = Vector2(minf(430, S.x - h.sl - h.sr - 220), 40); T.position = Vector2(h.sl + 104 + (S.x - h.sl - h.sr - 216 - T.size.x) / 2, 8)
	B.put(Rect2(h.sl + 104, S.y - h.sb - 66, S.x - h.sl - h.sr - 216, 66), h.dens, _items, true); redraw()
func redraw() -> void: for q in [L, R, T, B.k]: q.queue_redraw()
func _process(dt: float) -> void:
	if not active: return
	B.step(dt); if GS.res.gold != seen: seen = GS.res.gold; T.queue_redraw(); R.queue_redraw()
	var a := 0.0 if hover != null and moved else 1.0; if layer.modulate.a != a: layer.modulate.a = move_toward(layer.modulate.a, a, dt * 8)

# ---- the panels
func thing(c: Kit, k: String, r: Rect2) -> void: var q: Rect2 = d.src(d.M.at[k]); var z := minf(r.size.x / q.size.x, r.size.y / q.size.y); var s := q.size * z; c.tex(d.tex, Rect2(r.get_center() - s / 2, s), Color.WHITE, q)
func _left(c: Kit) -> float:
	var n := CATS.size(); var h := (c.size.y - 5 * (n - 1)) / n
	for i in n:
		var q: Array = CATS[i]; var r := Rect2(0, i * (h + 5), c.size.x, h); var o: bool = cat == q[0]; c.box(r, Color("5a3413ee") if o else Color("1c0f08d8"), 2 if o else 1.2, Color("ffd770") if o else Color("8a6a38"), 10)
		c.hit(r, func(): cat = q[0]; rub = false; stamp = false; B.off = 0; B.place(); redraw()); thing(c, q[2], Rect2(r.position + Vector2(6, 3), Vector2(c.size.x - 12, h - 21))); c.tx(Kit.B8, q[1], r.get_center().x, r.end.y - 11, c.fpx(Kit.B8, q[1], 13.5, c.size.x - 10), Kit.GLD if o else Kit.CRM, 0)
	return 0
func _right(c: Kit) -> float:
	var W := c.size.x; var h := minf(50, (c.size.y - 5 * 6) / 7); var y := 0.0; var n: int = d.undo.size()
	c.btn(Rect2(0, y, W, h), "Дуусгах", end, 0, 17); y += h + 5
	c.btn(Rect2(0, y, W, h), "Буцаах" + (" (%d)" % n if n else ""), func(): d.back(); redraw(), 1, 15, "", n == 0); y += h + 5
	c.btn(Rect2(0, y, W, h), "Арилгах", func(): rub = not rub; stamp = false; draws = true; redraw(), 0 if rub else 1, 16); y += h + 5
	c.btn(Rect2(0, y, W, h), "Зурах", func(): draws = true; redraw(), 0 if draws else 1, 16); y += h + 5
	c.btn(Rect2(0, y, W, h), "Гүйлгэх", func(): draws = false; hover = null; redraw(); ghost.queue_redraw(), 1 if draws else 0, 16); y += h + 5
	c.btn(Rect2(0, y, W / 2 - 3, h), "+", zoom.bind(1.3), 1, 24); c.btn(Rect2(W / 2 + 3, y, W / 2 - 3, h), "−", zoom.bind(0.77), 1, 24)
	return 0
func zoom(k: float) -> void: w.set_zoom(w.Z * k, w.css / 2)
func _top(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("8a2413f0") if rub else Color("1c0f08e0"), 1.5, Color("ffd2c0") if rub else Color("8a6a38"), 12); var p: String = "Дарж арилгана, тал үнэ буцна" if rub else "Талбай 5×5: 205" if stamp else "Үнэ %d" % d.price(cat)
	var X := S.x - 96; c.row([[Kit.B8, p, c.fpx(Kit.B8, p, 15.5, X - 95), Kit.WH]] + ([] if rub else [["i_gold", 19]]) + [[Kit.B7, "· %d ш" % d.count(cat), 13.5, Kit.SM]], X / 2 + 4, S.y / 2, 5); c.row([["i_gold", 20], [Kit.B9, GS.cn(GS.res.gold), 15.5, Color("ffe08a")]], S.x - 10, S.y / 2, 4, 1); return 0
func list() -> Array:
	if cat == "tile": return range(d.M.tiles.size())
	if cat == "fence": return range(d.M.fences.size())
	if cat in d.SW: return []
	return range(d.M.props.size()).filter(func(i): return (d.M.props[i].id in d.PLANT) == (cat == "plant"))
func _items(c: Kit) -> float:
	var x := 0.0; var H := B.size.y; var A := list(); var f := {tile = "t", fence = "f"}.get(cat, "p") as String
	if cat in d.SW: var r := Rect2(0, 0, 170, H); c.box(r, Color("1c0f08e0"), 2, Color("ffd770"), 10); thing(c, cat, Rect2(8, 5, 44, H - 10)); c.tx(Kit.B8, "Цагаан суварга" if cat == "stupa" else "Харуулын цамхаг", 58, H / 2 - 8, 13, Kit.CRM); c.tx(Kit.B7, "Зөвхөн гоёл", 58, H / 2 + 11, 12, Kit.SM); return 170
	if cat == "tile": var r := Rect2(0, 0, 92, H); c.box(r, Color("5a3413ee") if stamp else Color("1c0f08e0"), 2 if stamp else 1.2, Color("ffd770") if stamp else Color("8a6a38"), 10); c.hit(r, func(): stamp = not stamp; rub = false; redraw()); c.tx(Kit.B8, "Талбай", 46, H / 2 - 8, 15, Kit.GLD, 0); c.tx(Kit.B7, "5×5 бэлэн", 46, H / 2 + 11, 12, Kit.SM, 0); x = 97
	var q := cat
	for i in A:
		var r := Rect2(x, 0, 72, H); var o: bool = pick[cat] == i and not rub and not stamp; c.box(r, Color("5a3413ee") if o else Color("1c0f08e0"), 2 if o else 1.2, Color("ffd770") if o else Color("8a6a38"), 10); c.hit(r, func(): pick[q] = i; rub = false; stamp = false; redraw()); thing(c, f + str(i), r.grow(-6)); x += 77
	return x - 5

# ---- touches, in css px of the whole screen
func over(q: Vector2) -> Kit:
	for k in kits: if Rect2(k.position, k.size).has_point(q) and k.at(q - k.position) >= 0: return k
	return null
func press(q: Vector2) -> bool:
	var u: Vector2 = q / layer.scale.x; tk = over(u); ti = null; hover = null; moved = false; pin = null
	if tk: ti = tk.at(u - tk.position); tk.down = ti; tk.queue_redraw(); return true
	if Rect2(T.position, T.size).has_point(u): ti = -1; return true
	if Rect2(B.position, B.size).has_point(u) and u.x - B.position.x < B.k.h: B.held = true; B.v = 0.0; last = u.x; from = u; t0 = Time.get_ticks_usec(); ti = -2; return true
	if not draws: return false
	var p: Vector2 = pt(q); d.open(); hover = p; last = p; from = q; step(p, true); return true
func pt(q: Vector2) -> Vector2: return w.cam + q / (w.SC * w.Z)
func drag(q: Vector2) -> void:
	if B.held:
		var u: float = q.x / layer.scale.x; if absf(u - from.x) > 8: moved = true
		var t := Time.get_ticks_usec(); if moved: B.move(u - last); B.v = lerpf(B.v, (u - last) * 1e6 / maxf(4000, t - t0), 0.4)
		last = u; t0 = t; return
	if ti != null: return
	if main.touches.size() >= 2:  # two fingers: zoom and move, whatever the first finger just put is taken back
		var a: Array = main.touches.values(); var c: Vector2 = (a[0] + a[1]) / 2; var l := maxf(1, a[0].distance_to(a[1]))
		if pin == null:
			if d.cur != null: d.shut(); if not moved and d.undo.size() and hover != null and laid: d.back(true)
			hover = null; moved = false; ghost.queue_redraw(); redraw(); pin = [l, w.Z, c]
		w.set_cam(w.cam - (c - pin[2]) / (w.SC * w.Z)); pin[2] = c; w.set_zoom(pin[1] * l / pin[0], c); return
	if pin != null or d.cur == null: return
	if not moved and q.distance_to(from) < 5: return
	moved = true; var p := pt(q); var n := maxi(1, ceili(p.distance_to(last) / 3)); for i in n: step(last.lerp(p, float(i + 1) / n), false)
	last = p; hover = p; ghost.queue_redraw()
var laid := false
func step(p: Vector2, first: bool) -> void:
	var n: int = d.cur.ops.size()
	if rub: d.wipe(cat, p, first)
	elif cat == "tile" and stamp:
		if first: d.square(p, pick.fence)
	else: d.put(cat, pick.get(cat, 0), p, first)
	if first: laid = d.cur.ops.size() > n
	ghost.queue_redraw()
func tap(_q: Vector2) -> void: pass
func release(q: Vector2) -> void:
	var u: Vector2 = q / layer.scale.x
	if tk:
		var k := tk; var i: int = ti; tk = null; k.down = -1; k.queue_redraw(); if i < k.hits.size() and k.at(u - k.position) == i and k.hits[i][1].is_valid(): k.hits[i][1].call()
	elif B.held:
		B.held = false; if not moved: var i := B.k.at(u - B.position - B.k.position); if i >= 0: B.k.hits[i][1].call()
	elif d.cur != null: d.shut(); GX.upd(); redraw()
	ti = null; hover = null; moved = false; pin = null; ghost.queue_redraw()

# what will be put, under the finger
func _ghost() -> void:
	if hover == null: return
	var G := ghost; var a: bool = rub or (stamp and cat == "tile") or d.ok(cat, hover); var col := Color("ffb347") if rub else Color("8fe39a") if a else Color("ff6b6b"); var tx: Texture2D = d.tex; var c: Vector2i = d.cell(hover); var p: Vector2 = d.at(c)
	var dia := func(o: Vector2, h: Vector2) -> void: var P := PackedVector2Array([o - Vector2(0, h.y), o + Vector2(h.x, 0), o + Vector2(0, h.y), o - Vector2(h.x, 0)]); G.draw_colored_polygon(P, Color(col, 0.22)); P.append(P[0]); G.draw_polyline(P, col, 0.7)
	if cat == "fence":
		var k: Array = d.edge(hover); var m: Vector2 = d.mid(k); var i: int = pick.fence; if not rub: var X: Transform2D = d.fence_x(k, i); X.origin = m; G.draw_set_transform_matrix(X); G.draw_texture_rect_region(tx, d.fence_r(i), d.src(d.M.at["f%d" % i]), Color(1, 1, 1, 0.65)); G.draw_set_transform_matrix(Transform2D.IDENTITY)
		var v := Vector2(4 if k[0] == "A" else -4, 2); G.draw_line(m - v, m + v, col, 1.4)
	elif cat == "tile" and stamp and not rub: dia.call(p, Vector2(40, 20))
	else:
		if not rub and cat in d.SW: var q: Array = d.spot(cat, hover); G.draw_texture_rect_region(tx, Rect2(q[0], q[1], d.SW[cat], d.high(cat)), d.src(d.M.at[cat]), Color(1, 1, 1, 0.6))
		elif not rub and cat != "tile": var i: int = pick[cat]; var r: Rect2 = d.prop_r(i); r.position += p; G.draw_texture_rect_region(tx, r, d.src(d.M.at["p%d" % i]), Color(1, 1, 1, 0.7))
		dia.call(p, Vector2(8, 4))
