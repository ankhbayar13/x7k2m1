class_name HPage
extends Page
# What the HUD windows share: tabs, reward tiles, buttons for real money, small rows.
var tab := {}  # key -> open tab
const Y8 := Color("ffe08a")
func t(k: String) -> int: return tab.get(k, 0)
func pick(k: String, i: int) -> Callable: return func() -> void: tab[k] = i; w.unsheet(); w.build(true)
func at(k: String, i: int) -> Callable: return func() -> void: tab[k] = i; w.open(k, w.key)
func tabs(c: Kit, k: String, r: Rect2, N: Array, dots := [], room := 0.0, px := 15.0) -> void:  # room: kept free on the right
	var g := 6.0; var n := N.size(); var W: float = minf(124, (r.size.x - room - 10 - g * (n - 1)) / n)
	for i in n:
		var q := Rect2(r.position.x + 10 + i * (W + g), r.position.y + 3, W, 41); c.btn(q, N[i], pick(k, i), 0 if t(k) == i else 1, px)
		if i < dots.size() and dots[i]: dot(c, Vector2(q.end.x - 8, q.position.y + 5))
func rail(c: Kit, k: String, N: Array, dots := [], hh := 0.0, I := []) -> float:  # tabs one under another
	var S := c.size; var n := N.size(); var H := minf(52, (S.y - 6.0 * (n - 1)) / n) if hh == 0 else hh
	for i in n:
		var q := Rect2(0, i * (H + 6) + (2 if i == 0 else 0), S.x - 8, H - (2 if i == 0 else 0)); _rl(c, q, N[i], pick(k, i), t(k) == i, I[i] if I.size() else "")
		if i < dots.size() and dots[i]: badge(c, Vector2(q.end.x - 2, q.position.y + 8), dots[i])
	return n * (H + 6) - 6
func _rl(c: Kit, q: Rect2, s: String, f: Callable, on: bool, ic: String) -> void:  # tab with a picture on its left
	if ic == "": c.btn(q, s, f, 0 if on else 1, 15); return
	c.btn(q, "", f, 0 if on else 1); var h := minf(30, q.size.y - 12); c.fit(ic, Rect2(q.position.x + 12, q.get_center().y - h / 2, h * 1.15, h)); var x := q.position.x + 16 + h * 1.15; c.tx(Kit.B9, s, x, q.get_center().y, c.fpx(Kit.B9, s, 14.5, q.end.x - x - 12), Kit.DK if on else Kit.WH, -1, not on)
func dot(c: Kit, p: Vector2) -> void: c.dot(p, 7, Color.WHITE); c.dot(p, 5.4, Color("e8261a"))
func badge(c: Kit, p: Vector2, n) -> void:
	if n is bool: dot(c, p); return
	var s := str(n); var W := maxf(18, c.tw(Kit.B8, s, 11) + 10); c.box(Rect2(p.x - W / 2, p.y - 9, W, 18), Color("e03a2c"), 1.6, Color.WHITE, 9); c.tx(Kit.B8, s, p.x, p.y, 11, Color.WHITE, 0, false)
func alt(c: Kit, x: float, y: float) -> float: return c.row([["i_alt", 24], [Kit.B9, GS.f(GS.res.alt), 17, Y8]], x, y, 5, 1)
func money(c: Kit, r: Rect2, id: String, px := 18.0, s := "Авах") -> void:  # real money: text from the store, off until then
	var p := HU.price(id); if not HU.can_buy(id): c.im("h_btx", r, Color(0.7, 0.7, 0.7))
	c.btn(r, s, HU.buy.bind(id), 0, px, p, not HU.can_buy(id))
func cut(c: Kit, k: String, r: Rect2, fx := 0.5, fy := 0.5, col := Color.WHITE) -> void:  # picture fills r, the rest is cut off
	var a := Assets.at(k); var T := c.pick(a[0]); if T == null: return
	var q := maxf(r.size.x / a[3], r.size.y / a[4]); var s := r.size / q; c.tex(T, r, col, Rect2(Vector2(a[1] + (a[3] - s.x) * fx, a[2] + (a[4] - s.y) * fy), s))
func shade(c: Kit, r: Rect2, a := 0.6, up := false) -> void:  # dark towards the bottom (or top)
	var n := 8
	for i in n: var h := r.size.y / n; c.flat(Rect2(r.position.x, r.position.y + i * h, r.size.x, h + 0.3), Color(0.04, 0.02, 0.01, a * ((n - i) if up else (i + 1)) / n))
func frame(c: Kit, r: Rect2, bw := 20.0) -> void: c.nine("h_pan", r, 50.4, bw, false)
func item(c: Kit, r: Rect2, q: Array, px := 15.0, name := true, off := false) -> void:  # one reward: picture, number, name
	c.tile(r, 1.5, Color("c99a4a99"), 9); var m := Color(1, 1, 1, 0.45) if off else Color.WHITE; var y := r.size.y - (px * 1.25 + (14 if name else 0)) - 8
	var p := Rect2(r.position + Vector2(5, 5), Vector2(r.size.x - 10, y)); spic(c, q, p, m)
	var s: String = "Сонгох" if q[0] == "hero" else HU.K(q[1]) if q[0] in GS.res or q[0] == "fsum" else "×%s" % HU.K(q[1]); var cy := r.end.y - (17 if name else 4) - px * 0.6
	c.tx(Kit.B9, s, r.get_center().x, cy, c.fpx(Kit.B9, s, px, r.size.x - 8), Color(1, 1, 1, m.a), 0)
	if name: var n := HU.nm(q); c.tx(Kit.B7, n, r.get_center().x, r.end.y - 11, c.fpx(Kit.B7, n, 11.5, r.size.x - 8), Color(Kit.CRM, m.a), 0)
func spic(c: Kit, q: Array, p: Rect2, m := Color.WHITE) -> void:  # reward picture; hours stand on the speed-ups
	c.fit(HU.pic(q), p, m)
	if q[0] == "it": var s: String = HU.ST[q[2].substr(2 if q[2].begins_with("sd") else 1)]; var z := minf(12, p.size.y * 0.32); var W := c.tw(Kit.B8, s, z) + 8; var o := Vector2(minf(p.end.x, p.get_center().x + p.size.y * 0.42) - W, p.position.y); c.box(Rect2(o, Vector2(W, z + 5)), Color("120b06"), 1, Color.WHITE, 4); c.tx(Kit.B8, s, o.x + W / 2, o.y + (z + 5) / 2, z, Color.WHITE, 0, false)
func items(c: Kit, L: Array, r: Rect2, g := 6.0, mx := 92.0, px := 15.0, name := true, off := false) -> void:  # tiles in one row, in the middle
	var n := L.size(); var W := minf(mx, (r.size.x - g * (n - 1)) / n); var x0 := r.get_center().x - (W * n + g * (n - 1)) / 2
	for i in n: item(c, Rect2(x0 + i * (W + g), r.position.y, W, r.size.y), L[i], px, name, off)
func chips(L: Array, h := 20.0, px := 14.0, col := Color.WHITE) -> Array:  # rewards in words for c.row
	var o := []; for q in L: o += [[HU.pic(q), h], [Kit.B9, HU.K(q[1]), px, col]]
	return o
func lift(c: Kit, L: Array, x: float, y: float, W: float, px := 14.0, dy := 26.0) -> float:  # name ..... value
	for q in L:
		c.tx(Kit.B7, q[0], x, y, px, Kit.CRM); c.tx(Kit.B9, q[1], x + W, y, c.fpx(Kit.B9, q[1], px + 1, W - c.tw(Kit.B7, q[0], px) - 8), Kit.GRN, 1); y += dy
		c.flat(Rect2(x, y - dy / 2 - 0.5, W, 1), Color("c99a4a33"))
	return y
func x_btn(c: Kit, r: Rect2) -> void:  # close button of a sheet
	var q := Rect2(r.end.x - 42, r.position.y + 6, 36, 36); c.hit(q.grow(6), func(): w.unsheet()); c.dot(q.get_center(), 17, Color("d9a441")); c.dot(q.get_center(), 15, Color("3a1408")); c.tx(Kit.B9, "×", q.get_center().x, q.get_center().y - 1, 24, Color.WHITE, 0, false)
func soft(c: Kit) -> void: c.box(Rect2(Vector2.ZERO, c.size), Color("1c0f08"), 2, Color("c99a4a"), 14)
func dark(c: Kit, h := 0.0) -> void: c.box(Rect2(0, 0, c.size.x, maxf(h, c.size.y)), Color("120804a8"), 1.2, Color("c99a4a66"), 14)  # calmer ground where there is no panel
