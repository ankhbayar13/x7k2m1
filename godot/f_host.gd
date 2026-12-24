extends "res://h_host.gd"
# The campaign's fight dressed exactly like the current game (hf/lb/lb.js, #bu in index.html, bs.js, cutin): the strip of five frames to
# choose heroes, the blue and red board on top, the order of turns, the hero's plate, skills in golden frames, the chief's great skill,
# and the short result. Sizes are the page's own css sizes; k is its --k.
const T8 := "Al800"; const T9 := "Al900"; const FP := [Vector2(0.395, 0.61), Vector2(0.255, 0.52), Vector2(0.295, 0.705), Vector2(0.115, 0.52), Vector2(0.155, 0.705)]
const SKM := {snipe = 1, volley = 2, cleave = 3, charge = 3, rally = 4, guard = 5, heal = 5, anda = 4, stun = 5, burn = 2, drain = 5, execute = 1, focus = 4, weaken = 5}
const TN := {heavy = "Хамгаалагч", cav = "Довтлогч", archer = "Нумтан", support = "Дэмжигч"}
const KC := {light = "ffe9a0", chain = "b8c4d8", claw = "ff6a4a", spear = "e8d8b0", dust = "d8b98a", poison = "8bdc4a", fire = "ff8a2a", sand = "e8c07a", stone = "a89a88", water = "5ab8ff", bomb = "ffa23a", bolt = "9ad8ff", night = "8a6aff", snow = "eef8ff", rise = "c8b89a", spike = "c0ccd8", wind = "c8f0e8", pillar = "e0c890", quake = "ff7a3a"}
var k := 0.9; var nw := Kit.new(); var ct := Control.new(); var bsel := ""; var bman := 0.0; var hm := ""; var hmt := 0.0; var ban := 0.0; var th := {}; var G := {}; var tab := 1; var sw := 80.0; var trx := 0.0; var auton := 0.0; var spl := 0.0; var bmax := {}
static var goon := false
func _init() -> void:
	super(); add_child(nw); move_child(nw, top.get_index()); nw.paint = _news; ct.mouse_filter = MOUSE_FILTER_IGNORE; ct.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(ct); move_child(ct, over.get_index()); ct.draw.connect(_cut)
	flen = 2.62
func ai(c: Kit, n: String, r: Rect2, col := Color.WHITE) -> void: c.tex(AY.t(AY.AT[n][0]), r, col, AY.rg(n))
func fill(c: Kit, n: String, r: Rect2, sl_: float, sr_: float, wl: float, wr: float, col := Color.WHITE) -> void:  # border-image with a left and a right part (share of the picture, width on the screen)
	var g := AY.rg(n); var t := AY.t(AY.AT[n][0]); var a := g.size.x * sl_; var b := g.size.x * sr_
	c.tex(t, Rect2(r.position, Vector2(wl, r.size.y)), col, Rect2(g.position, Vector2(a, g.size.y))); c.tex(t, Rect2(r.position.x + wl, r.position.y, r.size.x - wl - wr, r.size.y), col, Rect2(g.position.x + a, g.position.y, g.size.x - a - b, g.size.y)); c.tex(t, Rect2(r.end.x - wr, r.position.y, wr, r.size.y), col, Rect2(g.end.x - b, g.position.y, b, g.size.y))
func gr(a: String, b: String, side := false, m := "") -> Texture2D:  # a small picture that goes from colour a over m to b
	var id := a + b + m + str(side)
	if not G.has(id):
		var q := Gradient.new(); q.colors = PackedColorArray([Color(a), Color(m), Color(b)] if m else [Color(a), Color(b)]); q.offsets = PackedFloat32Array([0.0, 0.45, 1.0] if m else [0.0, 1.0]); var t := GradientTexture2D.new(); t.gradient = q; t.width = 32 if side else 4; t.height = 4 if side else 32; t.fill_to = Vector2(1, 0) if side else Vector2(0, 1); G[id] = t
	return G[id]
func crown(c: Kit, p: Vector2, w: float) -> void:
	if not G.has("crown"): G.crown = _crown()
	c.tex(G.crown, Rect2(p - Vector2(w / 2, w * 0.4167), Vector2(w, w * 0.8333)))
func _crown() -> Texture2D:  # the svg crown of lb.js, 24 x 20
	var P := PackedVector2Array([Vector2(1, 4), Vector2(7, 9), Vector2(12, 1), Vector2(17, 9), Vector2(23, 4), Vector2(20, 19), Vector2(4, 19)]); var I := Image.create(96, 80, false, Image.FORMAT_RGBA8)
	for y in 80: for x in 96:
		var q := Vector2(x + 0.5, y + 0.5) / 4; var d := 9.0
		for i in 7: d = minf(d, Geometry2D.get_closest_point_to_segment(q, P[i], P[(i + 1) % 7]).distance_to(q))
		if Geometry2D.is_point_in_polygon(q, P): I.set_pixel(x, y, Color("ffd24a").lerp(Color("7a3a0a"), clampf(0.9 - d * 1.2, 0, 1)))
		else: I.set_pixel(x, y, Color(Color("7a3a0a"), clampf((0.75 - d) * 3, 0, 1)))
	I.generate_mipmaps(); return ImageTexture.create_from_image(I)
func relay() -> void:
	super(); k = clampf(size.y / 580, 0.9, 2); for q in [nw, ct]: q.size = size; q.queue_redraw()
	nw.dens = dens; AY.dens = dens; top.queue_redraw()
func _want() -> void:
	super(); for n in ["bu", "lb", "hd"]: if not S.has("p" + n): S["p" + n] = null; Q.append(["p" + n, "ay/" + n])
	for u in F.side(0): if u.id: AY.file("c_" + u.id)
	if E.boss: AY.file("e%d" % (E.c + 1))
func _next() -> void:
	if Q.size() and Q[0][1].begins_with("ay/") and Assets.ask(Q[0][1] + ".webp") and Q[0][0] != "bg": var q: Array = Q.pop_front(); S[q[0]] = AY.t(q[1].substr(3)); return
	super()
func _seats() -> void:  # fixed places: one in front, two in the middle, two behind; the chief stands behind; archers take the back places first
	if F == null: return
	kx = back.size.x / 1672.0
	for sd in 2:
		var free := [0, 1, 2, 3, 4]; var L: Array = F.side(sd); L.sort_custom(func(a, b) -> bool: return int(a.type == "archer") + 2 * int(b.boss) < int(b.type == "archer") + 2 * int(a.boss) if a.boss != b.boss or a.type != b.type else false)
		var A := L.filter(func(u) -> bool: return u.boss); A.append_array(L.filter(func(u) -> bool: return not u.boss and u.type == "archer")); A.append_array(L.filter(func(u) -> bool: return not u.boss and u.type != "archer"))
		for u in A:
			var o: Array = [4] if u.boss else [3, 4, 2, 1, 0] if u.type == "archer" else [0, 1, 2, 3, 4]; o = o.filter(func(x) -> bool: return free.has(x)); if o.is_empty(): o = free
			var i: int = o[0]; free.erase(i); u.hx = size.x * (1 - FP[i].x if sd else FP[i].x); u.hy = size.y * FP[i].y; if phase == "team": u.x = u.hx; u.y = u.hy; u.fd = 1 - 2 * sd
# ---- every frame
func _arts() -> bool:  # the faces on the strip and the skills of my five are there before the curtain opens
	if S.has("arts"): return true
	var L := T.duplicate(); for i in CP.mine(): if L.size() < 10 and not L.has(i): L.append(i)
	var o := []; var ok := true
	for i in L: o.append(Assets.at("ha_" + i)[0])
	for i in T: for j in 4: o.append(Assets.at("hs_%s%d" % [i, j])[0])
	for p in o: if not G.has(p): var t := Assets.pic(p); ok = ok and t != null; if t: G[p] = t
	if ok: S.arts = null
	return ok
func _tick(dt: float) -> void:
	if not AY.here(): over.queue_redraw(); return
	if not ready_ and not _arts(): clock += dt; _next(); over.queue_redraw(); return
	if spl > 0: spl = maxf(0, spl - dt); if spl == 0: phase = "fight"; ban = 2.6 if E.boss else 0.0; key = ""
	clen = Vector2(1.5 if sp < 2 else 1.0 if sp < 3 else 0.8, 1.35); super(dt)
	if ban > 0: ban = maxf(0, ban - dt); ct.queue_redraw()
	if cut or cutw: cutw = cut.size() > 0; ct.queue_redraw()
	if th: th.t += dt * (0.0 if cut else sp); if th.t > 2.1: th = {}
	if hmt > 0: hmt -= dt; if hmt <= 0: top.queue_redraw()
	if bman > 0: bman -= dt
	if feed.size() or fdn: fdn = feed.size() > 0; nw.queue_redraw()
	if phase == "fight" and F.pick: top.queue_redraw(); cmd.queue_redraw()
	if phase == "end": _bgr()
	if phase == "end" and goon:
		var o := ceili(auton); auton -= dt; if ceili(auton) != o: over.queue_redraw()
		if auton <= 0: _quit()
var cutw := false; var fdn := false
func _theme(n: String) -> void:  # what bs.js paints over the field during a chief's great skill
	tint = Color(0, 0, 0, 0); var P := []; var L: Array = F.live(0); var s: bool = n in ["dust", "sand", "snow", "water", "wind", "poison", "night"]; var m := 70 if s else 6 if n in ["bolt", "claw"] else 10 if n in ["light", "chain", "pillar", "rise", "spike"] else 16
	for i in m:
		var p := Vector2(size.x * (0.1 + randf() * 0.35), size.y * 0.6); if L.size(): var u: HB.Un = L[i % L.size()]; p = Vector2(u.x + (randf() - 0.5) * 50, u.y + (randf() - 0.5) * 16)
		P.append([p, randf(), randf() * 0.9 if s else float(i) / m * 0.55, 0.6 + randf() * 0.8, randf() * 1000])
	th = {k = n, P = P, t = 0.0, c = Color(KC[n]), s = s}
func _soft(c: Control, p: Vector2, r: float, col: Color, a: float) -> void: AY.im(c, "soft", Rect2(p - Vector2(r, r), Vector2(r, r) * 2), Color(col, clampf(a, 0, 1)))
func _field() -> void:
	super(); if th.is_empty(): return
	fld.draw_set_transform(Vector2.ZERO); var n: String = th.k; var C: Color = th.c; if n == "night": fld.draw_rect(Rect2(Vector2.ZERO, size), Color(Color("0a0428"), 0.55 * sin(minf(1, th.t / 2.1) * PI)))
	for p in th.P:
		var q: float = (th.t - p[2]) / 0.55; if q < 0: continue
		var P: Vector2 = p[0]
		if th.s:
			var z: float = (th.t - p[2]) / 1.1; if z > 1: continue
			var x := size.x * (1.08 - z * 1.25); var y: float = size.y * (0.42 + p[1] * 0.42) + sin(z * 7 + p[4]) * 10; var r: float = (64 if n == "water" else 46) * p[3]; _soft(fld, Vector2(x, y), r, C, 0.62 * sin(z * PI))
			if n in ["water", "wind"]: fld.draw_polyline(PackedVector2Array([Vector2(x - r * 0.6, y), Vector2(x - r * 0.25, y - 4), Vector2(x + r * 0.2, y - 5), Vector2(x + r * 0.8, y)]), Color(1, 1, 1, 0.6 * sin(z * PI)), 2, true)
			if n == "snow": fld.draw_circle(Vector2(x, y), 2.4 * p[3], Color(1, 1, 1, 0.9))
		elif n == "bolt":
			if q > 0.6: continue
			var L := PackedVector2Array([Vector2(P.x + 30, 0)]); for i in range(1, 7): L.append(Vector2(P.x + (sin(p[4] * i) * 22 if i < 6 else 0.0), P.y * i / 6))
			fld.draw_polyline(L, Color(C, (1 - q / 0.6) * 0.45), 13, true); fld.draw_polyline(L, Color(1, 1, 1, 1 - q / 0.6), 4, true)
		elif n in ["spike", "rise", "pillar"]:
			if q > 2.4: continue
			var up: float = minf(1, q * 3) * (maxf(0, 1 - (q - 1.9) * 2) if q > 1.9 else 1.0); var h: float = (74 if n == "spike" else 92) * p[3] * up; var W := 9.0 if n == "spike" else 20.0; var a := Color("3a3028"); var b := Color("4a4038")
			if n == "spike": fld.draw_primitive(PackedVector2Array([P + Vector2(-W, 4), P + Vector2(0, -h), P + Vector2(0, 4)]), PackedColorArray([a, C, C]), PackedVector2Array()); fld.draw_primitive(PackedVector2Array([P + Vector2(W, 4), P + Vector2(0, -h), P + Vector2(0, 4)]), PackedColorArray([b, C, C]), PackedVector2Array())
			else: for r in [Rect2(P.x - W, P.y + 4 - h, W * 2, h), Rect2(P.x - W * 1.3, P.y + 2 - h, W * 2.6, 8 * up)]: fld.draw_texture_rect(gr("3a3028", "4a4038", true, th.c.to_html()), r, false)
		elif n == "chain":
			if q > 1.6: continue
			var a := sin(minf(1, q / 1.6) * PI)
			for i in 14: var o: Vector2 = P + Vector2(-62 + i * 9.5, -34 + sin(i * 0.6 + p[4]) * 12 + (p[1] - 0.5) * 46); fld.draw_set_transform(o, 0, Vector2(1, 0.5 if i % 2 else 0.83)); fld.draw_arc(Vector2.ZERO, 6, 0, TAU, 14, Color(Color("241c16"), a), 5); fld.draw_arc(Vector2.ZERO, 6, 0, TAU, 14, Color(C, a), 2.4)
			fld.draw_set_transform(Vector2.ZERO)
		elif n == "claw":
			if q > 1.6: continue
			var a := sin(minf(1, q / 1.6) * PI)
			for i in [-1, 0, 1]:
				var L := PackedVector2Array(); for j in 7: L.append(P + Vector2(i * 13, 0) + Vector2(34, -84).bezier_interpolate(Vector2(17, -57), Vector2(-5, -31), Vector2(-30, -6), j / 6.0))
				fld.draw_polyline(L, Color(C, a * 0.5), 13, true); fld.draw_polyline(L, Color(1, 1, 1, a), 5 - absi(i), true)
		elif n == "light": pass
		elif q < 1:  # falls from the sky
			var o: Vector2 = P + Vector2((1 - q) * 130, -(1 - q) * (P.y + 60))
			if n == "spear": fld.draw_set_transform(o, -0.42); fld.draw_rect(Rect2(-2, -74, 4, 66), Color("5a3a1c")); fld.draw_colored_polygon(PackedVector2Array([Vector2(-6, -10), Vector2(0, 12), Vector2(6, -10)]), Color("eef2f8"))
			else:
				var r: float = (11 if n == "bomb" else 15) * p[3]; var st: bool = n == "stone"; fld.draw_set_transform(o, p[4] + q * 4); var L := PackedVector2Array(); for i in 8: L.append(Vector2.from_angle(i * 0.785) * r * (0.8 + 0.25 * sin(p[4] + i * 2.3)))
				fld.draw_colored_polygon(L, Color("4a4036") if st else Color("5a1a08")); fld.draw_circle(Vector2(-r * 0.15, -r * 0.15), r * 0.62, Color("8a7d6c") if st else Color("b06a3a")); fld.draw_circle(Vector2(-r * 0.25, -r * 0.25), r * 0.34, Color("cfc2ae") if st else Color("ffe0a0"))
			fld.draw_set_transform(Vector2.ZERO)
func _glow() -> void:
	super(); if th.is_empty(): return
	var n: String = th.k; if th.s or n in ["bolt", "spike", "rise", "pillar", "chain", "claw"]: return
	for p in th.P:
		var q: float = (th.t - p[2]) / 0.55; if q < 0: continue
		var P: Vector2 = p[0]
		if n == "light":
			if q > 1.6: continue
			var a := sin(minf(1, q / 1.6) * PI); glow.draw_texture_rect(gr("00000000", "00000000", true, th.c.to_html()), Rect2(P.x - 26, 0, 52, P.y + 6), false, Color(1, 1, 1, 0.6 * a)); _soft(glow, P, 54, th.c, 0.7 * a)
		elif q < 1:
			if not n in ["stone", "spear"]: _soft(glow, P + Vector2((1 - q) * 130 + 6, -(1 - q) * (P.y + 60) - 10), (11 if n == "bomb" else 15) * p[3] * 3.4, th.c, 0.9)
		elif q < 1.9: _soft(glow, P + Vector2(0, -6), 30 + 70 * (q - 1), Color("d8b98a") if n in ["stone", "spear"] else th.c, 1 - (q - 1) / 0.9)
# ---- over the heads
func _marks(c: Kit) -> void:
	if not ready_ or cut or phase == "end": return
	for u: HB.Un in F.U:
		if u.hp <= 0: continue
		var el: bool = u.el != ""; var e := 21.0 if el else 0.0; var x := u.x - (66 + e - 4) / 2; var y := u.y - H0 * u.z - 1; var hf := 66 * 122.0 / 480; var r := Rect2(x + e - 4, y - hf, 66, hf); ai(c, "u_hb_f", r)
		var p := clampf(u.hp / u.mx, 0, 1); var n := "u_hb_r" if u.side else "u_hb_g"; var g := AY.rg(n); c.tex(AY.t("bu"), Rect2(r.position.x + 6.93, r.position.y + hf * 0.345, 53.7 * p, hf * 0.305), Color.WHITE, Rect2(g.position, Vector2(g.size.x * p, g.size.y)))
		c.tx(Kit.B7, _n(u.hp), r.position.x + 33.8, r.position.y + hf * 0.5, 6.2, Color.WHITE, 0); if el: ai(c, "u_el_" + u.el, Rect2(x, y - 17, 22, 22)); c.tx(Kit.B7, u.nm, u.x + e / 2, y - 19, 11, Color("ffb0a0") if u.side else Color("ffe9b0"), 0)
		var i := 0; for q in [["arm", "8fc4ff"], ["atk", "ffb43a"], ["vu", "ff6a4a"], ["wk", "a08cff"], ["dot", "8bdc4a"], ["tn", "f0e0a0"], ["ct", "e0e0e0"], ["sl", "505a70"]]: if F.on(u, q[0]): c.dot(Vector2(x + 26 + i * 9, y + 5), 3.4, Color(q[1])); i += 1
		if u.stun or u.b.get("cs", 0.0) > F.t: c.tx(Kit.B9, "✦", u.x, y - 34, 14, Color("fff07a"), 0)
	if phase == "fight":
		if F.pick: for u in F.live(1): _arrow(c, "u_ar", u, -23 + sin(clock * 6) * 3)
		var L := F.live(0); L.append_array(F.live(1)); L = L.filter(func(u) -> bool: return u.go != "" or u == F.pick); for u in L: _arrow(c, "u_ag", u, -24 + sin(clock * 6) * 2)
	for q in F.dm:
		var px: float = [16.0, 22.0, 24.0, 13.0, 18.0, 20.0][q.k] * (1 + maxf(0, 0.12 - q.t) * 5); var col: Color = NC[q.k]; if q.s == 0 and q.k in [0, 1, 5]: col = Color("ff8a78") if q.k == 0 else Color("ff4a34")
		col.a = clampf((1.3 - q.t) * 2.5, 0, 1); c.tx(Kit.B9, "Алдлаа" if q.k == 3 else ("+" if q.k == 4 else "") + GS.f(q.v), q.x, q.y - H0 * 0.62 - q.t * 34, px, col, 0)
func _arrow(c: Kit, n: String, u: HB.Un, d: float) -> void: ai(c, n, Rect2(u.x - 10.7, u.y - H0 * u.z + d - 34, 21.4, 34))
static func _n(v: float) -> String:
	var s := str(maxi(0, roundi(v))); var o := ""; for i in s.length(): o += ("," if i and (s.length() - i) % 3 == 0 else "") + s[i]
	return o
# ---- the board on top and the order of turns
func _hp(s: int) -> float: return F.side(s).reduce(func(a, u) -> float: return a + maxf(0, u.hp), 0.0)
func _order() -> Array:
	var act: Array = F.U.filter(func(u) -> bool: return u.hp > 0 and (u.go != "" or u == F.pick)); act.sort_custom(func(a, b) -> bool: return a.last > b.last); var q := [[], []]
	for s in 2: q[s] = F.live(s).filter(func(u) -> bool: return not act.has(u)); q[s].sort_custom(func(a, b) -> bool: return a.last < b.last)
	var o := act; var s: int = F.ts & 1
	while q[0].size() + q[1].size() > 0:
		if q[s].is_empty(): s = 1 - s
		o.append(q[s].pop_front()); s = 1 - s
	return o.slice(0, 10)
func _key() -> String:
	var s := super._key()
	if phase == "fight": for u in F.U: s += u.go
	return s + str(int(F.bt)) + bsel
func _top(c: Kit) -> void:
	if not ready_ or phase == "end": return
	var x := size.x / 2; var w := 466 * k; var h := 58 * k; var x0 := x - w / 2; var y0 := 2 * k; ai(c, "u_top", Rect2(x0, y0, w, h))
	for i in 2:
		var a := x0 + w * (0.138 if i == 0 else 0.664); var W := w * 0.195; var e := a if i == 0 else a + W; var al := -1 if i == 0 else 1; var P: float = _hp(i) / maxf(1, F.e0 if i else F.p0); var nm := "Манай баг"
		if i: nm = E.sub.split(" (")[0]
		var px: float = (9.0 if nm.length() > 13 else 10 * k) if i else 10 * k; var cx := e; if i and E.boss: cx = e; crown(c, Vector2(e - c.tw(Kit.B7, nm, px) - 9.5, y0 + h * 0.235), 13)
		c.tx(Kit.B7, nm, cx, y0 + h * 0.235, px, Color("ffe9b0"), al); c.tx(Kit.B9, GS.f(ceilf(_hp(i) / 14)), e, y0 + h * 0.46, 16 * k, Color.WHITE, al)
		var b := Rect2(a, y0 + h * 0.61 + 3 * k - 3.5 * k, W, 3.5 * k); c.flat(b, Color(0, 0, 0, 0.6)); var v := Vector2(W * clampf(P, 0, 1), b.size.y); c.tex(gr("9af078", "4aa82a") if i == 0 else gr("ff8a72", "c42e20"), Rect2(Vector2(a if i == 0 else a + W - v.x, b.position.y), v))
	c.tx(Kit.TI, "%d vs %d" % [F.side(0).size(), F.side(1).size()], x0 + w * 0.502, y0 + h * 0.3, 19 * k, Color("ffe08a"), 0); c.tx(Kit.B6, "Тулаан", x0 + w * 0.502, y0 + h * 0.52, 8.5 * k, Color("e9d3a0"), 0)
	var tl := maxi(0, int(F.tmax - F.t)); var ts_ := "%d:%02d" % [tl / 60, tl % 60]; var tp := Vector2(x0 + w * 0.502, y0 + h * 0.82); var tw := c.tw(Kit.B7, ts_, 10.5 * k); c.hoop(tp + Vector2(-tw / 2 - 2 * k, 0), 3.4 * k, 1.1 * k, Color("ffe9b0")); c.flat(Rect2(tp + Vector2(-tw / 2 - 2.4 * k, -2.4 * k), Vector2(0.9, 2.9) * k), Color("ffe9b0")); c.tx(Kit.B7, ts_, tp.x + 5 * k, tp.y, 10.5 * k, Color("ffe9b0"), 0)
	if phase == "team":
		var n := "%d / %d" % [T.size(), E.n]; var a := c.tw(T8, "Баатраа сонго", 15); var b := c.tw(Kit.B7, n, 13) + 23; var X := x - (a + 10 + b) / 2; c.tx(T8, "Баатраа сонго", X, 75, 15, Color("ffe9b0")); var r := Rect2(X + a + 10, 64, b, 21); c.box(r, Color("1c0d04e6"), 1.5, Color("d99b35"), 10); c.tx(Kit.B7, n, r.get_center().x, r.get_center().y, 13, Color("b6f59a") if T.size() >= E.n else Color("ffd77a"), 0); return
	if phase != "fight": return
	var O := _order(); var L := 0.0; for u in O: L += 36 * k + (8 * k if _act(u) else 0.0)
	L += 6 * k * (O.size() - 1); var bw := L + 116 * k; var y := 63 * k + 20 * k; fill(c, "l_ob", Rect2(x - bw / 2, 63 * k, bw, 40 * k), 166.0 / 1088, 166.0 / 1088, 70 * k, 70 * k); var X := x - L / 2
	for u in O:
		var ac := _act(u); if ac: X += 4 * k
		var z := 36 * k * (1.12 if ac else 1.0); var m := Vector2(X + 18 * k, y); var r := Rect2(m - Vector2(z, z) / 2, Vector2(z, z)); var s := z * 0.92; var f := Rect2(m - Vector2(s, s) / 2, Vector2(s, s))
		if u.side: c.dot(m, s / 2, Color("4a150d")); ai(c, _foe(u), f.grow(-s * (0.0 if u.boss else 0.12)))
		else: ai(c, "o_" + u.id, f)
		if ac: ai(c, "l_orc", Rect2(r.position + Vector2(-0.13, -0.41) * z, Vector2(1.26, 1.6) * z))
		else: ai(c, "l_ore" if u.side else "l_ora", r.grow(0.12 * z))
		c.hit(r, _pick.bind(u)); X += 36 * k + 6 * k + (4 * k if ac else 0.0)
	if F.pick or hmt > 0:
		var s := hm if hmt > 0 else "%s · %s" % [F.pick.nm, "чадварын зорилт сонго" if pick >= 0 else "дайсан сонго"]; var z := 1 + 0.06 * (0.5 - 0.5 * cos(clock * PI)); var px := 13 * k * z; var w_ := minf(size.x * 0.92, c.tw(Kit.TI, s, px) + 32 * k * z); var hh := (13 * 1.2 + 14) * k * z; var r := Rect2(x - w_ / 2, 112 * k + 14.8 * k - hh / 2, w_, hh); c.box(r, Color("5b140ddd"), 2 * k, Color("ffd770"), 18 * k); c.tx(Kit.TI, s, x, r.get_center().y, px, Color("fff1c8"), 0)
	if E.boss:  # plate of the chief at the right edge: seconds to his next skill
		var B := F.side(1).filter(func(u) -> bool: return u.boss); if B.size(): var r := Rect2(size.x - maxf(8, sr) - 158, 6, 158, 38); c.dot(Vector2(r.end.x - 27.5, r.position.y + 19), 15.5, Color("52100b")); crown(c, Vector2(r.end.x - 27.5, r.position.y + 19), 19); fill(c, "l_me", r, 80.0 / 520, 158.0 / 520, 27, 52); c.tx(Kit.B7, "Ур чадвар %dс" % maxi(1, ceili(10 - F.bt)) if B[0].hp > 0 else "Ялагдлаа!", r.position.x + 64, r.position.y + 19, 11, Color("ffe3b8"), 0)
func _foe(u: HB.Un) -> String: return "o_e%d" % (E.c + 1) if u.boss else "o_c_" + {foot = "cav"}.get(u.type, u.type)
func _act(u: HB.Un) -> bool: return u.go != "" or u == F.pick
func _pick(u: HB.Un) -> void:  # a face in the order: mine shows his plate, a foe is the target
	if u.side == 0: bsel = u.id; bman = 7.0; key = ""; return
	if F.pick and u.hp > 0: _hitfoe(u)
func _hitfoe(b: HB.Un) -> void:
	var u := F.pick; if pick >= 0: _cast(u, pick, b)
	else: F.pick = null; F.attack(u, b); key = ""
func _news(c: Kit) -> void:  # names of the skills come in at the two upper corners
	if phase == "end": return
	for sd in 2:
		var n := 0
		for q in feed:
			if q.sd != sd: continue
			var w := maxf(150, maxf(c.tw(T8, q.s, 13), c.tw(Kit.B7, q.n, 9.5)) + 74); var a := clampf(q.t / 0.28, 0, 1); a = 1 - (1 - a) * (1 - a); var o := clampf((q.t - 2.3) / 0.3, 0, 1); var y := (6.0 if sd == 0 else 46.0) + n * 41 - 14 * o; var al := minf(a, 1 - o); var col := Color(1, 1, 1, al)
			var x := maxf(8, sl) - (1 - a) * w * 1.1 if sd == 0 else size.x - maxf(8, sr) - w + (1 - a) * w * 1.1; var r := Rect2(x, y, w, 38); var f := Rect2(x + 12 if sd == 0 else r.end.x - 43, y + 3.5, 31, 31); c.dot(f.get_center(), 15.5, Color(Color("1a0f06"), al)); if q.get("pc", ""): ai(c, q.pc, f, col)
			if sd == 0: fill(c, "l_ma", r, 158.0 / 520, 80.0 / 520, 52, 27, col); c.tx(Kit.B7, q.n, x + 50, y + 13, 9.5, Color(Color("cfe0ff"), al)); c.tx(T8, q.s, x + 50, y + 25.5, 13, Color(Color("ffe9b0"), al))
			else: fill(c, "l_me", r, 80.0 / 520, 158.0 / 520, 27, 52, col); c.tx(Kit.B7, q.n, r.end.x - 50, y + 13, 9.5, Color(Color("ffc9bd"), al), 1); c.tx(T8, q.s, r.end.x - 50, y + 25.5, 13, Color(Color("ffe9b0"), al), 1)
			n += 1
func _many() -> bool:
	for q in feed: if not q.has("pc"): var u := F.U.filter(func(x) -> bool: return x.nm == q.n and x.side == q.sd); q.pc = "" if u.is_empty() else "o_" + u[0].id if u[0].id else _foe(u[0])
	return super()
# ---- choosing the heroes
func _team(c: Kit) -> void:
	var L := maxf(8, sl); var R := size.x - maxf(8, sr); var y := size.y - maxf(5, sb) - 92; var gw := (R - L); var m := L + sw * 6 + 8 + (gw - sw * 6 - 16 - 186) / 2; var a := AY.rg("l_cl")
	for i in 2:
		var on_ := tray.off > 4 if i == 0 else tray.off < tray.room() - 4; var r := Rect2(trx - sw * 0.49 if i == 0 else trx + sw * 4.995, y + 92 - sw * 0.075 - sw * 1.185, sw * 0.495, sw * 1.185); var dn := c.hit(r, _roll.bind(-1 if i == 0 else 1)); ai(c, "l_cl" if i == 0 else "l_cr", r, Color.WHITE if on_ else Color(0.66, 0.64, 0.62)); if dn: ai(c, "l_cl" if i == 0 else "l_cr", r, Color(1, 1, 1, 0.35))
	for i in 2: var r := Rect2(m - 44, y + (-1 if i == 0 else 46), 88, 46); var dn := c.hit(r, _best if i == 0 else _quit); ai(c, "l_t0", r, Color(1.25, 1.25, 1.25) if dn else Color.WHITE); c.tx(T8, "Шилдэг" if i == 0 else "Гарах", m, r.get_center().y, 13, Color("ffe9bd"), 0)
	var r := Rect2(R - 186, y + 20, 186, 52); var dn := c.hit(r, _go); var g := 1 + 0.18 * (0.5 - 0.5 * cos(clock * TAU / 1.5)) if T.size() else 0.62; ai(c, "l_go", r, Color(g, g, g) * (1.15 if dn else 1.0)); c.tx(T8, "ЭХЛЭХ" if T.size() else "Баатар сонго", r.get_center().x, r.get_center().y, 24 if T.size() else 16, Color("ffd77a") if T.size() else Color("cfc8b8"), 0)
func _roll(d: int) -> void: rollto = clampf(tray.off + d * sw * 3, 0, tray.room())
var rollto := -1.0
func _tray() -> void:
	tray.visible = phase == "team" and ready_; if not tray.visible: return
	var L := maxf(8, sl); sw = floorf(clampf((size.x - L - maxf(8, sr) - 298) / 6, 54, 80) * 10) / 10; trx = L + sw * 0.495; tray.put(Rect2(trx, size.y - maxf(5, sb) - sw * 1.288 - 8, sw * 5, sw * 1.288 + 8), dens, _cards, true); cmd.queue_redraw()
func _cards(c: Kit) -> float:
	var L: Array = CP.mine().filter(func(i) -> bool: return i != E.req); L.sort_custom(func(a, b) -> bool: return HS.power(a) > HS.power(b)); if E.req: L.push_front(E.req)
	for i in maxi(5, L.size()): _slot(c, Rect2(i * sw, 8, sw, sw * 1.288), L[i] if i < L.size() else "", i < L.size() and T.has(L[i]), "" if i >= L.size() else "Зайлшгүй" if L[i] == E.req else GS.f(HS.power(L[i])), i < L.size())
	return maxi(5, L.size()) * sw
func _slot(c: Kit, r: Rect2, id: String, on_: bool, v: String, press := false, bright := false) -> void:
	var w := r.size.x; var q := Rect2(r.position + Vector2(0.05 * w, 0.04 * r.size.y), Vector2(0.9 * w, 0.87 * r.size.y)); c.flat(q, Color("140a05cc") if id == "" else Color("4a2c14") if on_ else Color("1c120a"))
	if id:
		var a := Assets.at("ha_" + id); var t := c.pick(a[0])
		if t: var s: float = q.size.y * 1.78 / a[4]; var z := q.size / s; var ox: float = maxf(0, (a[3] - z.x) / 2); var oy: float = 0.03 * (a[4] - z.y); var d := Rect2(q.position, Vector2(minf(z.x, a[3]) * s, q.size.y)); d.position.x = q.get_center().x - d.size.x / 2; c.tex(t, d, Color.WHITE if on_ else Color(0.52, 0.49, 0.47), Rect2(a[1] + ox, a[2] + oy, minf(z.x, a[3]), z.y))
		if press and c.hit(r, _tog.bind(id)): c.flat(q, Color(1, 1, 1, 0.14))
		c.tex(gr("12080300", "120803e6", false, "120803a8"), Rect2(q.position.x, r.end.y - 0.17 * r.size.y - w * 0.155 - 13, q.size.x, w * 0.155 + 13)); var nm: String = HS.H[id].n.split(" ")[0]; c.tx(T8, nm, r.get_center().x, r.end.y - 0.17 * r.size.y - 3 - w * 0.0775, w * 0.155, Color("fff1c8") if on_ else Color("d9c7a0"), 0)
	ai(c, "l_s1" if on_ else "l_s0", r)
	if v: var px := w * (0.108 if v == "Зайлшгүй" else 0.128); c.tx(Kit.B7, v, r.get_center().x, r.end.y - 0.09 * r.size.y, px, Color("ffd95e") if on_ else Color("e0c48a"), 0)
func _tog(id: String) -> void:
	if T.has(id):
		if id == E.req: news("Түүхэн баатар зайлшгүй оролцоно"); return
		T.erase(id)
	else:
		if T.size() >= E.n: news("Хамгийн ихдээ %d баатар" % E.n); return
		var w := CP.why(T, id); if w: news(w); return
		T.append(id)
	_again()
func _again() -> void: super(); top.queue_redraw(); marks.queue_redraw()
func _go() -> void:
	if T.is_empty(): news("Эхлээд баатраа сонго"); return
	super(); if phase == "fight": phase = "go"; spl = 0.38; bsel = ""
# ---- the hero's plate, skills, buttons
func _su() -> HB.Un:
	var M: Array = F.side(0); var f := M.filter(func(u) -> bool: return u.id == bsel)
	if bman <= 0 or F.pick or f.is_empty() or f[0].hp <= 0:
		var a: Array = M.filter(func(u) -> bool: return u.hp > 0 and _act(u)); a.sort_custom(func(x, y) -> bool: return x.last > y.last); if F.pick: a = [F.pick]
		if a.size(): bsel = a[0].id
		elif f.is_empty() or f[0].hp <= 0: var l := M.filter(func(u) -> bool: return u.hp > 0); bsel = (l if l.size() else M)[0].id
	return M.filter(func(u) -> bool: return u.id == bsel)[0]
func _cmd(c: Kit) -> void:
	if not ready_ or phase == "end": return
	if phase == "team": _team(c); return
	if phase != "fight": return
	var u := _su(); var x0 := maxf(2 * k, sl - 6); var x1 := size.x - maxf(3 * k, sr - 5); var bt := size.y - maxf(0, sb - 6); var w := 300 * k; var h := w * 228 / 604; var o := Vector2(x0, bt - 4 * k - h); ai(c, "u_pan", Rect2(o, Vector2(w, h)))
	var P := Rect2(o + Vector2(0.047 * w, 0.143 * h), Vector2(0.242 * w, 0.64 * h)); var z := minf(P.size.x, P.size.y); ai(c, "o_" + u.id, Rect2(P.get_center() - Vector2(z, z) / 2, Vector2(z, z)))
	var lp_ := o + Vector2(0.015 * w + 12 * k, 0.62 * h + 12 * k); c.dot(lp_, 12 * k, Color("ffd770")); c.dot(lp_, 10 * k, Color("2c6320")); c.tx(Kit.B7, str(u.lv), lp_.x, lp_.y, 11.5 * k, Color.WHITE, 0)
	var x := o.x + 0.325 * w; c.tx(Kit.TI, u.nm, x, o.y + 0.09 * h + 8.4 * k, c.fpx(Kit.TI, u.nm, 14.5 * k, 0.62 * w), Color("fff1c8")); var cl: String = F.D.cls[u.id]; ai(c, "o_c_" + cl, Rect2(x, o.y + 0.27 * h - 0.5 * k, 12 * k, 12 * k)); var s := "%s · %s" % [TN[cl], F.D.hk.get(u.id, "")]; c.tx(Kit.B6, s, x + 14 * k, o.y + 0.27 * h + 5.6 * k, c.fpx(Kit.B6, s, 10 * k, 0.625 * w - 14 * k), Color("d9bd80"))
	var b := Rect2(o + Vector2(0.322 * w, 0.455 * h), Vector2(0.556 * w, 0.175 * h)); c.box(b, Color("0a0603"), 1.5 * k, Color("d9a43a"), 4 * k); var n := b.grow(-1.5 * k); var p := clampf(u.hp / u.mx, 0, 1); c.tex(gr("7aef52", "2a8a14", false, "3fb722"), Rect2(n.position, Vector2(n.size.x * p, n.size.y))); c.tx(Kit.B7, "%s / %s" % [GS.f(roundf(maxf(0, u.hp))), GS.f(roundf(u.mx))], b.get_center().x, b.get_center().y, 10 * k, Color.WHITE, 0)
	var y := o.y + 0.755 * h; s = "Энерги %d/5" % u.en; c.tx(Kit.B6, s, x, y, 9 * k, Color("d9bd80")); var q := x + c.tw(Kit.B6, s, 9 * k) + 6 * k
	for i in 5:
		var m := Vector2(q + (5.5 + i * 15) * k, y); var on_: bool = i < u.en; c.dot(m, 5.5 * k, Color("d9a43a") if on_ else Color("9a7220")); c.dot(m, 4 * k, Color("2f73d8") if on_ else Color("100a05")); if on_: c.dot(m + Vector2(-0.9, -1.1) * k, 1.8 * k, Color("b9dcff"))
	var K: Array = F.skills(u); var pk := F.pick == u; var pul := 0.5 - 0.5 * cos(clock * PI / 0.7)
	for i in 4:
		var op: bool = F.open_(u, i); var ok: bool = op and pk and u.en >= F.cost(i); var ar_: bool = pk and pick == i; var r := Rect2(x0 - 2 * k + (308 + i * 61) * k, bt - 13 - 20 - 49 * k, 56 * k, 49 * k); var dn := c.hit(Rect2(r.position, Vector2(r.size.x, r.size.y + 20)), _skill.bind(i)); var d := Color.WHITE if ok or not op else Color(0.62, 0.6, 0.58); if not op: d = Color(0.8, 0.8, 0.8)
		if ar_: r.position.y -= 4
		if ok: AYglow(c, r, Color("ff5a3a") if ar_ else Color("ffc83a"), 0.55 + 0.3 * pul)
		ai(c, "u_s%d" % SKM.get(K[i].get("k", ""), 1), r, Color(1.15, 1.15, 1.15) if ok or dn else d); var f := Rect2(r.position + r.size * 0.12, r.size * 0.76); c.box(f.grow(0.5), Color("1a0f06"), 1.5 * k, Color("d9a43a"), 5 * k); c.im("hs_%s%d" % [u.id, i], f.grow(-1.3 * k), Color.WHITE if ok else Color(0.7, 0.68, 0.66) if op else Color(0.42, 0.42, 0.42))
		if not op: c.flat(Rect2(r.position + r.size * Vector2(0.08, 0.1), r.size * Vector2(0.84, 0.8)), Color(0, 0, 0, 0.62)); _lock(c, r.get_center() + Vector2(0, -7) * k, 11 * k); c.tx(Kit.B7, "Lv %d" % HB.UNL[i], r.get_center().x, r.get_center().y + 8 * k, 9.5 * k, Color("ffd770"), 0)
		var m := Vector2(r.end.x - 6 * k, r.position.y + 5 * k); c.dot(m, 10 * k, Color("d9a43a")); c.dot(m, 8.5 * k, Color("2a66cc")); c.dot(m + Vector2(-1.5, -2) * k, 4 * k, Color(0.72, 0.88, 1, 0.45)); c.tx(Kit.B7, str(F.cost(i)), m.x, m.y, 11.5 * k, Color.WHITE, 0)
		var N := c.lines(Kit.B7, K[i].n, 8.5, 58 * k); for j in mini(2, N.size()): c.tx(Kit.B7, N[j], r.get_center().x, bt - 13 - 14.5 + j * 9.5, 8.5, Color("fff1c8"), 0)
	var gx := x1 - 21 * k; y = bt - 82 * k - (38 + 34 * 4 + 16) * k
	var r := Rect2(gx - 21 * k, y, 42 * k, 38 * k); ai(c, "u_gear", r, Color(1.25, 1.25, 1.25) if c.hit(r, _gear) else Color.WHITE); y += 42 * k
	for i in 4:
		r = Rect2(gx - 21 * k, y, 42 * k, 34 * k); var on_: bool = int(sp) == i + 1 if i < 3 else not F.manual; var dn := c.hit(r, _speed_.bind(i + 1) if i < 3 else _auto); if on_: AYglow(c, r, Color("ffb53a"), 0.75)
		ai(c, "u_btn", r, Color(1.25, 1.25, 1.25) if on_ or dn else Color.WHITE if i < 3 else Color(0.8, 0.8, 0.8)); c.tx(Kit.TI, "×%d" % (i + 1) if i < 3 else "Авто" if on_ else "Гар", r.get_center().x, r.get_center().y, (15 if i < 3 else 12.5) * k, Color.WHITE if on_ else Color("e9cf93"), 0); y += 38 * k
	var gz := 1 + 0.07 * pul if F.pick else 1.0; r = Rect2(x1 + 3 * k - 4 * k - 82 * k, bt - 10 * k - 66 * k - 3 * pul * (1.0 if F.pick else 0.0), 82 * k, 66 * k); r = r.grow_individual(r.size.x * (gz - 1) / 2, r.size.y * (gz - 1) / 2, r.size.x * (gz - 1) / 2, r.size.y * (gz - 1) / 2)
	if F.pick: AYglow(c, r, Color("ffb53a"), 0.8)
	var dn := c.hit(r, _atk); ai(c, "u_big", r, Color(1.1, 1.1, 1.1) * (1.15 if dn else 1.0) if F.pick else Color(0.62, 0.58, 0.56)); c.tx(Kit.TI, "Довтлох", r.get_center().x, r.end.y - 10.5 * k, 11 * k, Color("fff1c8"), 0)
func AYglow(c: Kit, r: Rect2, col: Color, a: float) -> void: var q := r.grow(r.size.y * 0.28); c.tex(AY.t(AY.AT.soft[0]), q, Color(col, a), AY.rg("soft"))
func _lock(c: Kit, p: Vector2, s: float) -> void: c.hoop(p + Vector2(0, -s * 0.18), s * 0.24, s * 0.12, Color("e9b94a")); c.box(Rect2(p + Vector2(-s * 0.38, -s * 0.08), Vector2(s * 0.76, s * 0.56)), Color("e9b94a"), 0, Color.WHITE, s * 0.1)
func _speed_(n: int) -> void: sp = n; fast = n; cmd.queue_redraw()
func _auto() -> void: super(); news("Авто: тулаан өөрөө явна" if not F.manual else "Гараар: баатар болгоныг өөрөө удирдана"); cmd.queue_redraw()
func _bh(s: String) -> void: hm = s; hmt = 1.8; top.queue_redraw()
func _skill(i: int) -> void:
	var u := _su(); var nm: String = F.skills(u)[i].n
	if not F.open_(u, i): _bh("Түгжээтэй · %s · Lv %d дээр нээгдэнэ" % [nm, HB.UNL[i]]); return
	if F.pick != u: _bh("Одоо %s-ийн ээлж биш" % u.nm); return
	if u.en < F.cost(i): _bh("Энерги хүрэхгүй · %d / %d" % [u.en, F.cost(i)]); return
	super(i); top.queue_redraw()
func _atk() -> void:
	if F.pick == null: return
	if pick >= 0: pick = -1; key = ""; return
	var L := F.live(1); if L.size() == 1: _hitfoe(L[0])
	else: news("Дайсан дээр дарж сонго")
var asked := false
func _gear() -> void: asked = true; over.queue_redraw()
func _wait_() -> void: asked = false; over.queue_redraw()
# ---- the great pictures: a hero's fourth skill (cutin) and the chief's own (lbu)
func _cut() -> void:
	var c := ct; var H := size.y; var W := size.x
	if ban > 0 and phase == "fight" and not cut:
		var t := (2.6 - ban) / 2.6; var z := lerpf(2, 1, minf(1, t / 0.15)); var al := minf(1, t / 0.15) if t < 0.8 else 1 - (t - 0.8) / 0.2; var y := H * 0.36; var h := 88.0; var m := Vector2(W / 2, y + h / 2)
		c.draw_texture_rect(gr("00000000", "000000c0", true), Rect2(0, m.y - h / 2 * z, W / 2, h * z), false, Color(1, 1, 1, al)); c.draw_texture_rect(gr("000000c0", "00000000", true), Rect2(W / 2, m.y - h / 2 * z, W / 2, h * z), false, Color(1, 1, 1, al))
		Assets.text(c.get_canvas_item(), Kit.TI, "БОСС", m.x + 24 * z, m.y + 2 * z, 44 * z, Color(Color("ffd24a"), al), 0, 5.0, Color(Color("3a0a04"), al), 1.0, dens); Assets.text(c.get_canvas_item(), Kit.B7, E.sub.split(" (")[0], m.x, m.y + 32 * z, 18 * z, Color(1, 1, 1, al), 0, 2.0, Color(0, 0, 0, 0.6 * al), 1.0, dens)
		if not G.has("crown"): G.crown = _crown()
		c.draw_texture_rect(G.crown, Rect2(m.x - 24 * z - 70 * z, m.y - 32 * z, 44 * z, 36.7 * z), false, Color(1, 1, 1, al))
	if cut.is_empty(): return
	var t: float = cut.t; var ci := c.get_canvas_item()
	if cut.u.boss:
		var a := clampf(t / 1.35 / 0.08, 0, 1) if t < 1.16 else clampf((1.35 - t) / 0.19, 0, 1); var C := Color(KC[F.D.boss[E.c][8]]); c.draw_texture_rect(gr("00000000", "000000dd", true, "000000b4"), Rect2(0, 0, W, H), false, Color(1, 1, 1, a))
		var b := APage.bez(clampf(t / 0.3, 0, 1), 0, 0, 0.58, 1); var X := (1 - b) * W * 1.2; var y0 := H * 0.24; var y1 := H * 0.7; var s := tan(deg_to_rad(5)) * W * 0.6; var P := [Vector2(X - W * 0.1, y0 + s), Vector2(X + W * 0.45, y0 + s * 0.08), Vector2(X + W * 1.1, y0 - s), Vector2(X + W * 1.1, y1 - s), Vector2(X + W * 0.45, y1 + s * 0.08), Vector2(X - W * 0.1, y1 + s)]
		var c0 := Color(C, 0); var c1 := Color(C, 0.62 * a); var c2 := Color(Color("200a04"), 0.62 * a); c.draw_primitive(PackedVector2Array([P[0], P[1], P[4], P[5]]), PackedColorArray([c0, c1, c1, c0]), PackedVector2Array()); c.draw_primitive(PackedVector2Array([P[1], P[2], P[3], P[4]]), PackedColorArray([c1, c2, c2, c1]), PackedVector2Array())
		for q in [[P[0], P[2]], [P[5], P[3]]]: c.draw_line(q[0], q[1], Color(Color("ffd770"), 0.62 * a), 3, true)
		var e := AY.file("e%d" % (E.c + 1)); if e: var h := H * 1.32; var w := h * e.get_width() / e.get_height(); var i := APage.bez(clampf(t / 0.34, 0, 1), 0.2, 0.9, 0.3, 1.1); var r := Rect2(W * 0.97 - w + (1 - i) * w * 0.7, H * 1.34 - h, w, h); _soft(c, r.get_center() - Vector2(0, h * 0.12), w * 0.75, C, 0.4 * a); c.draw_texture_rect(e, r, false, Color(1, 1, 1, a))
		var u := clampf((t - 0.08) / 0.34, 0, 1); u = APage.bez(u, 0, 0, 0.58, 1); var x := W * 0.05 - 60 * (1 - u); var A := a * u; var y := H * 0.35; Assets.text(ci, T8, cut.u.nm.split(" (")[0], x, y + 14, 15, Color(Color("ffd770"), A), -1, 3.0, Color(0, 0, 0, 0.7 * A), 1.0, dens)
		var L := AY.lines(cut.s, 38, W * 0.6, T9); for j in L.size(): Assets.text(ci, T9, L[j], x, y + 18 + 34 + j * 40, 38, Color(Color("fff1c8"), A), -1, 5.0, Color(Color("3a0a04"), 0.8 * A), 1.0, dens)
		return
	var D := clen.x; var p := t / D; var en: bool = cut.u.side == 1; var f := -1.0 if en else 1.0; var zy := lerpf(0.05, 1, APage.bez(clampf(p / 0.14, 0, 1), 0, 0, 0.58, 1)) if p < 0.86 else lerpf(1, 0.05, clampf((p - 0.86) / 0.14, 0, 1)); var a := clampf(p / 0.14, 0, 1) if p < 0.86 else clampf((1 - p) / 0.14, 0, 1)
	var h := H * 0.5 * zy; var y := H / 2 - h / 2; var bc := "460a0ae6" if en else "301c06e0"; var b0 := bc.left(6) + "00"
	c.draw_texture_rect(gr(b0, bc, true), Rect2(0, y, W * 0.18, h), false, Color(1, 1, 1, a)); c.draw_rect(Rect2(W * 0.18, y, W * 0.64, h), Color(Color(bc), Color(bc).a * a)); c.draw_texture_rect(gr(bc, b0, true), Rect2(W * 0.82, y, W * 0.18, h), false, Color(1, 1, 1, a))
	var l := "e86a5a" if en else "f3cf7a"; var l1 := "ffd2c8" if en else "fff3c4"; for q in [y, y + h - 2]: c.draw_texture_rect(gr(l + "00", l1, true, l), Rect2(0, q, W / 2, 2), false, Color(1, 1, 1, a)); c.draw_texture_rect(gr(l1, l + "00", true, l), Rect2(W / 2, q, W / 2, 2), false, Color(1, 1, 1, a))
	var im := AY.file("c_" + cut.u.id); var s := H * 0.92; var from := -0.38 * f; var dx := 0.0; var ia := 1.0
	if p < 0.18: dx = from * (1 - p / 0.18); ia = p / 0.18
	elif p < 0.86: dx = -from * 0.05 * APage.bez((p - 0.18) / 0.68, 0.2, 0.8, 0.25, 1)
	else: dx = -from * lerpf(0.05, 0.4, (p - 0.86) / 0.14); ia = 1 - (p - 0.86) / 0.14
	var x := -0.04 * W + dx * s if not en else W * 1.04 - s + dx * s; if im: _soft(c, Vector2(x + s / 2, H * 0.62), s * 0.5, Color("ffc85a"), 0.35 * ia); c.draw_texture_rect(im, Rect2(x, H * 1.13 - s, s, s), false, Color(1, 1, 1, ia)) if not en else c.draw_texture_rect(im, Rect2(x + s, H * 1.13 - s, -s, s), false, Color(1, 1, 1, ia))
	var ta := 0.0 if p < 0.15 else (p - 0.15) / 0.15 if p < 0.3 else 1.0 if p < 0.86 else (1 - p) / 0.14; var tx_ := -from * 0.5 * W * (1 - clampf((p - 0.15) / 0.15, 0, 1)) * -1; var px := minf(H * 0.072, 40); var X := H * 0.88 - 0.04 * W + tx_ if not en else W - (H * 0.88 - 0.04 * W) + tx_; var al := -1 if not en else 1; var sc := Color("3a0808") if en else Color("3a1f06"); var room := W * 0.95 - (H * 0.88 - 0.04 * W); var Y := H / 2 - 0.06 * W
	Assets.text(ci, Kit.TI, cut.s, X, Y + px * 0.9, minf(px, px * room / maxf(1, Assets.width(Kit.TI, cut.s, px))), Color(Color("fff3d0"), ta), al, 4.0, Color(sc, 0.85 * ta), 1.0, dens); Assets.text(ci, Kit.TI, cut.u.nm, X, Y + px * 1.1 + minf(H * 0.04, 22) * 1.3, minf(H * 0.04, 22), Color(Color("fff3d0"), 0.85 * ta), al, 3.0, Color(sc, 0.8 * ta), 1.0, dens)
# ---- on top of everything: loading, words, the question, the result
func _over(c: Kit) -> void:
	if not Assets.fonts.has(T8): c.flat(Rect2(Vector2.ZERO, size), Color("120a05")); return
	if not ready_:
		c.flat(Rect2(Vector2.ZERO, size), Color("120a05")); var p := clampf(1 - float(Q.size()) / qn, 0.04, 1); c.tx(T9, E.name, size.x / 2, size.y / 2 - 26, 28, Color("ffd77a"), 0); c.tx(T8, E.sub, size.x / 2, size.y / 2 + 4, 15, Color("e9d3a0"), 0); c.bar(Rect2(size.x / 2 - 130, size.y / 2 + 30, 260, 9), p); return
	if text_t > 0: var w := minf(size.x - 40, c.tw(Kit.B7, text, 14) + 34); var r := Rect2((size.x - w) / 2, size.y * 0.42, w, 32); c.box(r, Color("2a1406f2"), 1.6, Color("d99b35"), 12); c.tx(Kit.B7, text, size.x / 2, r.get_center().y, 14, Kit.CRM, 0)
	if phase == "end": _result(c)
	elif asked:
		c.hit(Rect2(Vector2.ZERO, size), _wait_); c.flat(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.6)); var r := Rect2(size.x / 2 - 160, size.y / 2 - 74, 320, 148); c.hit(r, Callable()); c.panel(r, 20); c.tx(Kit.TI, "Тулаанаас гарах уу?", size.x / 2, r.position.y + 44, 21, Color("ffe08a"), 0); c.btn(Rect2(r.position.x + 18, r.end.y - 66, 136, 46), "Үргэлжлүүл", _wait_, 0, 15); c.btn(Rect2(r.end.x - 154, r.end.y - 66, 136, 46), "Гарах", _leave_, 1, 16)
func _finish() -> void: super(); tab = 1; auton = 4.0; asked = false; for q in F.side(0): bmax[q.id] = 1; nw.queue_redraw(); ct.queue_redraw(); AY.t("wn"); _bgr()
func _bgr() -> void: if not S.has("res") and Assets.ask("ay/win.webp" if F.won else "ay/lose.webp"): S.res = Assets.pic_raw("ay/win" if F.won else "ay/lose"); over.queue_redraw()
func _result(c: Kit) -> void:
	var W := size.x; var H := size.y; c.hit(Rect2(Vector2.ZERO, size), Callable()); var b: Texture2D = S.get("res"); if b: c.tex(b, Rect2(Vector2.ZERO, size), Color.WHITE, AY.cover(b, size))
	c.tex(gr("00000000", "000000aa", false, "00000040"), Rect2(Vector2.ZERO, size)); var x := W / 2; ai(c, "w_rbw" if F.won else "w_rbl", Rect2(x - 135, 2, 270, 86.5)); c.tx(Kit.TI, "Ялалт" if F.won else "Ялагдал", x, 47, 26, Color("fff6d6") if F.won else Color("d9dee8"), 0)
	for i in 2:
		var r := Rect2(x - 163 + i * 168, 92, 158, 56); var on_ := tab == i + 1; c.hit(r, _tab.bind(i + 1)); if on_: AYglow(c, r, Color("ffb93a"), 0.45)
		_tabdraw(c, r, on_, i)
	var L: Array = F.side(0); var mx := 0.0; for u in L: mx = maxf(mx, _v(u))
	var bt := H - maxf(0, sb - 6); var y := 148 + maxf(6, (bt - 98 - 148 - 125) / 2); var X := x - (L.size() * 97 - 9) / 2.0
	for i in L.size():
		var u: HB.Un = L[i]; var v := _v(u); var tp := mx > 0 and v == mx; var r := Rect2(X + i * 97, y, 88, 88 * 1.288); if tp: AYglow(c, r.grow(-14), Color("ffc93c"), 0.8)
		_slot2(c, r, u, tp, v); var q := Rect2(r.position.x + 3, r.end.y + 4, 82, 7); c.box(q, Color("120803"), 1, Color("a8782e"), 4); var p := v / mx if mx > 0 else 0.0; if p > 0.02: c.tex(gr("ffe07a", "e08a1c") if tab == 1 else gr("ff8a72", "c42e20"), Rect2(q.position + Vector2(1, 1), Vector2(80 * p, 5)))
	var g := Rect2(x - 107, bt - 94, 214, 54); var dn := c.hit(g, _quit); ai(c, "l_go", g, Color(1.2, 1.2, 1.2) if dn else Color.WHITE); c.tx(T8, "Үргэлжлүүлэх", x, g.get_center().y - 1.5, 20, Color("ffe08a"), 0)
	var s := "Автоматаар үргэлжлүүл" + (" (%d)" % ceili(auton) if goon else ""); var w := c.tw(Kit.B7, s, 14); var k0 := Rect2(x - (w + 32) / 2, bt - 34, 24, 24); c.hit(Rect2(k0.position - Vector2(6, 6), Vector2(w + 44, 36)), _goon); c.box(k0, Color("2a5a1a") if goon else Color("2a1a0c"), 2, Color("d9a83a"), 6); if goon: c.tx(Kit.B9, "✓", k0.get_center().x, k0.get_center().y, 17, Color("9ae85a"), 0)
	c.tx(Kit.B7, s, k0.end.x + 8, k0.get_center().y, 14, Color("e8d6a8"))
func _tabdraw(c: Kit, r: Rect2, on_: bool, i: int) -> void: ai(c, "l_t1" if on_ else "l_t0", r); c.tx(T8, ["Өгсөн хохирол", "Авсан хохирол"][i], r.get_center().x, r.get_center().y, 14, Color("3a1c02") if on_ else Color("e9d3a0"), 0, not on_)
func _slot2(c: Kit, r: Rect2, u: HB.Un, tp: bool, v: float) -> void:
	_slot(c, r, u.id, true, ""); if not tp: ai(c, "l_s0", r)
	var s := "%.1fМ" % (v / 1e6) if v >= 1e6 else "%dК" % roundi(v / 1000) if v >= 1e5 else _n(v); c.tx(Kit.B7, s, r.get_center().x, r.end.y - 0.09 * r.size.y, 13, Color("ffd95e"), 0)
func _v(u: HB.Un) -> float: return roundf(u.dd if tab == 1 else u.tk)
func _tab(i: int) -> void: tab = i; over.queue_redraw()
func _goon() -> void: goon = not goon; auton = 4.0; over.queue_redraw()
func _leave_() -> void: _out_({ci = E.c, s = E.s, h = E.h, win = false, first = false, n = 0, o = 0})
func _quit() -> void:
	if phase == "end" and F.won: _out_({ci = E.c, s = E.s, h = E.h, win = true, first = got.first, n = got.n, o = got.o})
	else: _leave_()
func _out_(r: Dictionary) -> void: var m = main; m.end_war(); m._camp("st", E.c, r)
func test(s: String) -> void:
	if s == "skip": spl = 0.001
	elif s == "end": tab = 1; phase = "end"; F.won = true; _finish(); 
	elif s.begins_with("th,"): _theme(s.substr(3))
	elif s == "fight": _go()
	else: super(s)
