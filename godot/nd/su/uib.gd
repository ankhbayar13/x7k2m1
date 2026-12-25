# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Control
const Body = preload("res://nd/su/body.gd")
const Hat = preload("res://nd/su/hat.gd")
var m; var fps:= 0.0; var pop:={}
var S:= Vector2(1280, 590); var k:= 1.0; var F:= ThemeDB.fallback_font
var bt:={}
const JC:= Vector2(212, 425); const JR:= 84.0
const HX:= 158.0
const TIER:= [Color(0.8, 0.52, 0.3), Color(0.8, 0.84, 0.9), Color(1.0, 0.8, 0.28)]
func hat(p: Vector2, i: int, r: int, z: float) -> void:
	var n:= Hat.stripes(r); var L:= z * (0.8 + 0.1 * n)
	for q in 2:
		var x0:= (q * 2.0 - 1.0) * z * 0.15; var hw:= z * 0.125; var a:= PackedVector2Array(); var b:= PackedVector2Array(); var N:= 12
		var at:= func(k: float) -> Vector2: return p + Vector2(x0 * (1.0 + 0.25 * k) + sin(m.swx[i] * 0.9) * L * k * k * 0.55 + sin(m.gt * 2.6 + q * 1.1 + k * 4.0) * z * 0.03 * k, z * 0.1 + L * k)
		for j in N + 1: var v: Vector2 = at.call(float(j) / N); a.append((v - Vector2(hw, 0)) * k); b.append((v + Vector2(hw, 0)) * k)
		var pg:= a.duplicate(); var br:= b.duplicate(); br.reverse(); pg.append_array(br); draw_colored_polygon(pg, Color(0.7, 0.06, 0.06)); pg.append(pg[0]); draw_polyline(pg, Color(0.3, 0.02, 0.02), 1.6 * k, true)
		for j in n:
			var f:= 0.92 - j * 0.105; var v: Vector2 = at.call(f); var v2: Vector2 = at.call(f - 0.02); var g:= Vector2(-(v2 - v).y, (v2 - v).x).normalized(); g *= signf(g.x) if g.x != 0.0 else 1.0
			draw_line((v - g * hw * 0.92) * k, (v + g * hw * 0.92) * k, Color(1.0, 0.84, 0.3), z * 0.045 * k, true)
	var w:= z * 1.72; draw_texture_rect_region(Body.tx("hatp"), Rect2((p - Vector2(w * 0.5, w * 0.52)) * k, Vector2(w, w * 0.75) * k), Rect2(i * 320, 0, 320, 240))
	var bw:= z * 0.74; var c:= p + Vector2(0, -z * 0.02);
	draw_texture_rect_region(Body.tx("wrb"), Rect2((c - Vector2(bw * 0.5, bw * 0.6)) * k, Vector2(bw, bw * 1.2) * k), Rect2(r % 4 * 160, r / 4 * 192, 160, 192))
const GOLD:= Color(1, 0.82, 0.3); const CREAM:= Color(1, 0.97, 0.88)
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE
func lay() -> void:
	var s: Vector2 = get_viewport().get_visible_rect().size; var por: bool = s.x < s.y
	S = Vector2(s.y, s.x) if por else s; k = S.y / 590.0
	if por: draw_set_transform_matrix(Transform2D(Vector2(0, 1), Vector2(-1, 0), Vector2(s.x, 0)))
	var W:= S.x / k; bt ={}
	match m.st:
		"make":
			var px:= W - 268.0; bt ={"done": [Vector2(px + 112, 545), 208.0, 58.0]}; bt["buy" if m.shop else "rnd"] = [Vector2(px - 112, 545), 208.0, 58.0]
			var nt: int = 3 if m.shop else 9
			for i in nt: bt["t%d" % i] = [Vector2(px - 160 + i * 160, 48), 150.0, 50.0] if m.shop else [Vector2(px - 192 + i * 96, 42), 90.0, 46.0] if i < 5 else [Vector2(px - 180 + (i - 5) * 120, 96), 112.0, 46.0]
			var op: Array = m.mk_opts(); var c3:= 4 if m.mkt == 1 or m.shop else 3 if m.mkt == 6 else 1; var bw:= 448.0 / c3 - (10.0 if m.shop else 14.0); var bh:= 88.0 if m.shop else 92.0 if m.mkt == 1 else 100.0 if m.mkt == 6 else 60.0
			var y0:= 150.0 if m.shop else 200.0 if c3 > 1 else 168.0
			for i in op.size(): bt["o%d" % i] = [Vector2(px - 224 + (i % c3 + 0.5) * 448.0 / c3, y0 + (i / c3) * (bh + (8.0 if m.shop else 12.0))), bw, bh]
			if m.sld().size() > 0 and m.mkt > 0: bt["zero"] = [Vector2(px, 482), 170.0, 42.0]
		"menu": bt ={"go": [Vector2(W * 0.5 - 276, 505), 176.0, 62.0], "make": [Vector2(W * 0.5 - 92, 505), 176.0, 62.0], "shop": [Vector2(W * 0.5 + 92, 505), 176.0, 62.0], "prac": [Vector2(W * 0.5 + 276, 505), 176.0, 62.0], "a-": [Vector2(HX - 62, 380), 74.0, 60.0], "a+": [Vector2(HX + 62, 380), 74.0, 60.0], "b-": [Vector2(W - HX - 62, 380), 74.0, 60.0], "b+": [Vector2(W - HX + 62, 380), 74.0, 60.0]}
		"end":
			if m.edone(): bt ={"again": [Vector2(W - 138, 546), 216.0, 50.0], "menu": [Vector2(W - 312, 546), 100.0, 50.0]}
			if m.edone() and m.winner == 0 and m.rk[1] < 15: bt["next"] = [Vector2(W - 138, 484), 216.0, 58.0]
		"free": bt ={"grip": [Vector2(W - 126, 452), 76.0], "shoot": [Vector2(W - 288, 492), 60.0]}
		"grip": bt ={"throw": [Vector2(W - 126, 452), 80.0], "break": [Vector2(W - 288, 492), 54.0]}
	if m.st in ["free", "grip", "throw", "fall"] and m.prac >= 0: bt["menu"] = [Vector2(96, 40), 104.0, 42.0]
func slider(q: Vector2) -> int:
	for i in m.sld().size(): if absf(q.y - (212.0 + i * 100.0)) < 40.0 and q.x > S.x / k - 268.0 - 235.0: return i
	return -1
func sval(q: Vector2) -> float: return (q.x - (S.x / k - 268.0 - 200.0)) / 400.0
func money(p: Vector2, a: Array, z: float, al:= 0) -> void:
	var t:= ""; if a[0] > 0: t = "%d Зоос" % a[0]
	if a[1] > 0: t += ("  " if t != "" else "") + "%d Алт" % a[1]
	txt(p, t if t != "" else "Үнэгүй", z, GOLD, al, 4)
func makeui(W: float) -> void:
	var px:= W - 268.0; pan(Rect2(px - 254, 4, 508, 582))
	for i in (3 if m.shop else 9): box("t%d" % i, ["Зодог", "Шуудаг", "Гутал"][i] if m.shop else m.MKT[i], Color(0.76, 0.16, 0.1) if i == m.mkt else Color(0.26, 0.2, 0.16))
	txt(Vector2(150, 562), "Чирж эргүүлнэ", 18, Color(1, 1, 1, 0.8), 1)
	box("done", "Болсон", Color(0.2, 0.5, 0.34))
	if m.shop: shopui(W, px); return
	box("rnd", "Санамсаргүй", Color(0.42, 0.36, 0.34)); var cm: Array = m.cm(m.look, m.LV[m.rk[0]]); var sl: Array = m.sld()
	for i in sl.size():
		var y:= 212.0 + i * 100.0; var v: float = m.sget(i); var x:= px - 200 + 400 * v; txt(Vector2(px - 200, y - 34), sl[i][0], 23, CREAM); var c0: float = px - 200.0 if sl[i][2] < 0 else px
		txt(Vector2(px + 200, y - 34), (["%d см" % cm[0], "%d кг" % cm[1], "%d%%" % roundi(v * 100.0)][i] if m.mkt == 0 else "%d%%" % roundi(v * 100.0) if sl[i][2] < 0 else "%+d" % roundi(v * 200.0 - 100.0)), 23, GOLD, 2)
		draw_line(Vector2(px - 200, y) * k, Vector2(px + 200, y) * k, Color(0.02, 0.01, 0.01), 16 * k, true); draw_line(Vector2(c0, y) * k, Vector2(x, y) * k, Color(0.93, 0.72, 0.24), 10 * k, true)
		if sl[i][2] >= 0: draw_line(Vector2(px, y - 11) * k, Vector2(px, y + 11) * k, Color(1, 1, 1, 0.5), 3 * k)
		disc(Vector2(x, y), 21, Color(0.36, 0.08, 0.04)); img("sk", Vector2(x, y), 58)
	if m.mkt == 0: txt(Vector2(px, 482), "Цол өсөхөд бие томорно", 18, Color(1, 0.95, 0.85, 0.85), 1)
	elif bt.has("zero"): box("zero", "Анхных нь", Color(0.3, 0.26, 0.24))
	if sl.is_empty():
		var op: Array = m.mk_opts(); var cur: int = m.look[m.MKK[m.mkt]]
		for i in op.size():
			if m.mkt == 6:
				var b: Array = bt["o%d" % i]; var tn: Color = Body.TONE[i]; box("o%d" % i, "", Color(0.7 * tn.r, 0.465 * tn.g, 0.335 * tn.b) * 1.18)
				if i == cur: draw_arc(b[0] * k, 30 * k, 0, TAU, 40, CREAM, 6 * k, true)
			else: box("o%d" % i, op[i], Color(0.2, 0.5, 0.34) if i == cur else Color(0.24, 0.3, 0.42))
const TN:= ["Энгийн", "Торгон", "Хатгамал", "Хааны", "Цолны"]
const TC:= [Color(0.75, 0.72, 0.66), Color(0.45, 0.8, 0.95), Color(0.8, 0.55, 1.0), Color(1.0, 0.8, 0.28), Color(1.0, 0.45, 0.32)]
func shopui(W: float, px: float) -> void:
	var pn:= StyleBoxFlat.new(); pn.bg_color = Color(0.09, 0.06, 0.04, 0.8); pn.set_corner_radius_all(int(12 * k)); draw_style_box(pn, Rect2(14 * k, 12 * k, 330 * k, 62 * k)); txt(Vector2(30, 32), "%d Зоос   %d Алт" % m.wal, 24, GOLD); txt(Vector2(30, 60), "Туршилтын мөнгө", 15, Color(1, 1, 1, 0.7))
	var op: Array = m.mk_opts(); var cur: int = m.look[m.SK[m.mkt]]
	for i in op.size():
		var d: Array = m.item(i); var b: Array = bt["o%d" % i]; var c: Vector2 = b[0]; var x:= StyleBoxFlat.new(); var h: Vector2 = Vector2(b[1], b[2]); x.bg_color = Color(0.16, 0.12, 0.09); x.border_color = CREAM if i == m.pick else Color(TC[d[1]], 0.8); x.set_border_width_all(int((5.0 if i == m.pick else 2.5) * k)); x.set_corner_radius_all(int(12 * k)); draw_style_box(x, Rect2((c - h * 0.5) * k, h * k))
		var r:= Rect2((c + Vector2(-h.x * 0.5 + 9, -h.y * 0.5 + 9)) * k, Vector2(h.x - 18, 38) * k); draw_rect(r, Color(d[2])); draw_rect(Rect2(r.position + Vector2(0, r.size.y - 9 * k), Vector2(r.size.x, 4 * k)), Color(d[3]))
		if m.mkt < 2 and d[5] > 0: draw_texture_rect_region(patt(d[5]), Rect2(r.position, r.size - Vector2(0, 11 * k)), Rect2(0, 0, 256, 256.0 * 27.0 / (h.x - 18)), Color(d[4]))
		var nm: String = d[0]; txt(c + Vector2(0, 14), nm, 15 if nm.length() < 13 else 13, CREAM, 1, 3)
		if i == cur: txt(c + Vector2(0, 33), "Өмссөн", 14, Color(0.6, 1, 0.6), 1, 3)
		elif m.has(i): txt(c + Vector2(0, 33), "Байгаа", 14, Color(0.8, 0.9, 1), 1, 3)
		elif d[1] == 4: txt(c + Vector2(0, 33), "Цолоор", 14, TC[4], 1, 3)
		else: money(c + Vector2(0, 33), m.cost(i), 14, 1)
	var p: Array = m.item(m.pick); var pin:= StyleBoxFlat.new(); pin.bg_color = Color(0.09, 0.06, 0.04, 0.8); pin.set_corner_radius_all(int(12 * k)); draw_style_box(pin, Rect2(14 * k, 84 * k, 330 * k, 66 * k)); txt(Vector2(30, 104), p[0], 24, CREAM); txt(Vector2(30, 134), TN[p[1]], 19, TC[p[1]])
	var hv: bool = m.has(m.pick); box("buy", ("Өмссөн" if m.pick == cur else "Өмсөх") if hv else "Түгжээтэй" if p[1] == 4 else "Авах", Color(0.3, 0.26, 0.24) if m.pick == cur or (p[1] == 4 and not hv) else Color(0.2, 0.45, 0.66) if hv else Color(0.76, 0.16, 0.1))
	if m.smt > 0.0: txt(Vector2((W - 516) * 0.5, 220), m.smsg, 28, GOLD, 1, 8)
var pts:={}
func patt(i: int) -> Texture2D:
	if not pts.has(i):
		var im:= Body.tx("pat").get_image(); im.convert(Image.FORMAT_RGBA8); var o:= Image.create_empty(256, 256, false, Image.FORMAT_RGBA8)
		for y in 256: for x in 256: var c:= im.get_pixel(x * 2, y * 2); o.set_pixel(x, y, Color(1, 1, 1, c[i - 1]))
		pts[i] = ImageTexture.create_from_image(o)
	return pts[i]
func hit(p: Vector2) -> String:
	var q:= p / k; var best:= ""; var bd:= 1.3
	for n in bt:
		var b: Array = bt[n]; var x: float
		if b.size() == 3: x = maxf(absf(q.x - b[0].x) / (b[1] * 0.5), absf(q.y - b[0].y) / (b[2] * 0.5))
		else: x = (q - b[0]).length() / b[1]
		if x < bd: bd = x; best = n
	if best == "menu" and m.st in ["free", "grip", "throw", "fall"]: m.st = "end"; m.t = 9.0; m.winner = 0; m.ep = 2; m.et = 9.0
	return best
func txt(p: Vector2, s: String, z: float, c: Color, al:= 0, out:= 5) -> void:
	var fs:= int(z * k); var w:= F.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; var q:= p * k
	if al == 1: q.x -= w * 0.5
	if al == 2: q.x -= w
	q.y += fs * 0.36
	if out > 0: draw_string_outline(F, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(out * k), Color(0.08, 0.05, 0.03, 0.85 * c.a))
	draw_string(F, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c); draw_string(F, q + Vector2(0.6 * k, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
func disc(p: Vector2, r: float, c: Color) -> void: draw_circle(p * k, r * k, c, true, -1, true)
func btn(n: String, s: String, on: bool, col: Color, hot:= false) -> void:
	var p: Vector2 = bt[n][0]; var r: float = bt[n][1]; pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.08); r *= 1.0 - 0.1 * pop[n]
	var a:= 1.0 if on else 0.38
	if hot: disc(p, r + 9.0 + 5.0 * sin(m.gt * 14.0), Color(1, 0.85, 0.3, 0.55))
	disc(p + Vector2(0, 4), r, Color(0, 0, 0, 0.28 * a)); disc(p, r, Color(GOLD, a)); disc(p, r - 4.5, Color(col.darkened(0.35), a)); disc(p - Vector2(0, 2.5), r - 8, Color(col, a))
	var w:= s.split(" "); var z:= 28.0
	for q in w: z = minf(z, r * 2.7 / maxf(q.length(), 4.0))
	for i in w.size(): txt(p + Vector2(0, (i - (w.size() - 1) * 0.5) * z * 1.05), w[i], z, Color(CREAM, a), 1, 4)
func nine(n: String, r: Rect2, sx: float, sy: float, dx: float, dy: float, c:= Color.WHITE) -> void:
	var t:= Body.tx("k_" + n); var z:= t.get_size(); dx = minf(dx, r.size.x * 0.5); dy = minf(dy, r.size.y * 0.5); var X:= [0.0, sx, z.x - sx, z.x]; var Y:= [0.0, sy, z.y - sy, z.y]; var U:= [0.0, dx, r.size.x - dx, r.size.x]; var V:= [0.0, dy, r.size.y - dy, r.size.y]
	for a in 3:
		for b in 3:
			if X[a + 1] - X[a] < 0.5 or Y[b + 1] - Y[b] < 0.5: continue
			draw_texture_rect_region(t, Rect2((r.position + Vector2(U[a], V[b])) * k, Vector2(U[a + 1] - U[a], V[b + 1] - V[b]) * k), Rect2(X[a], Y[b], X[a + 1] - X[a], Y[b + 1] - Y[b]), c)
func pan(r: Rect2, small:= false, c:= Color.WHITE) -> void:
	if small: nine("pan", r, 60, 60, 13, 13, c)
	else: nine("pan", r, 84, 84, 32, 32, c)
func plate(n: String, c: Vector2, w: float, h: float, cap: float, col:= Color.WHITE) -> void:
	var z:= Body.tx("k_" + n).get_size(); nine(n, Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)), cap, 0.0, h * cap / z.y, 0.0, col)
func img(n: String, c: Vector2, z: float, col:= Color.WHITE) -> void: draw_texture_rect(Body.tx("k_" + n), Rect2((c - Vector2(z, z) * 0.5) * k, Vector2(z, z) * k), false, col)
func ink(p: Vector2, s: String, z: float) -> void: txt(p + Vector2(0, 1.4), s, z, Color(1.0, 0.93, 0.68, 0.75), 1, 0); txt(p, s, z, Color(0.18, 0.09, 0.015), 1, 0)
static func warm(c: Color) -> bool: return c.s > 0.55 and c.v > 0.4
func title(c: Vector2, w: float, s: String, z:= 27.0) -> void:
	var h:= w * 184.0 / 900.0; draw_texture_rect(Body.tx("k_ttl"), Rect2((c - Vector2(w, h) * 0.5) * k, Vector2(w, h) * k), false); txt(c + Vector2(-w * 0.15, 0), s, z, Color(1, 0.86, 0.46), 1, 5)
func box(n: String, s: String, col: Color) -> void:
	var b: Array = bt[n]; pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.08); var c: Vector2 = b[0]; var q: float = 1.0 - 0.06 * pop[n]; var w: float = b[1] * q; var h: float = b[2] * q; var on:= warm(col)
	if s == "Гарах": img("back", c, 58.0 * q); return
	if s == "X": disc(c, 21, Color(0.3, 0.1, 0.05)); img("r1", c, 52.0 * q); txt(c, "X", 22, Color(1, 0.88, 0.55), 1, 4); return
	if s == "" or (h > 74.0 and w < h * 1.7):
		pan(Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)), true, Color(1.45, 1.3, 1.1) if on and s != "" else Color.WHITE); if s == "": draw_rect(Rect2((c - Vector2(w - 18, h - 18) * 0.5) * k, Vector2(w - 18, h - 18) * k), col)
		if s != "": txt(c, s, minf(27.0, h * 0.42), GOLD if on else CREAM, 1)
		return
	if s == "+": disc(c, 22, Color(0.62, 0.4, 0.08) if on else Color(0.16, 0.11, 0.09)); img("r1", c, 54.0 * q); txt(c, "+", 34, Color(1, 0.95, 0.75) if on else Color(1, 1, 1, 0.35), 1, 5); return
	var z:= minf(minf(25.0, h * 0.42), (w - h * (0.5 if h < 52.0 else 1.1)) * 1.72 / maxf(s.length(), 1.0))
	if h < 52.0: plate("tabon" if on else "tab", c, w, h, 46.0)
	else: plate("btn" if on else "btx", c, w, h, 110.0)
	if on and h < 52.0: txt(c, s, z, Color(1, 0.96, 0.82), 1, 5)
	elif on: ink(c, s, z)
	else: txt(c, s, z, Color(0.94, 0.89, 0.76), 1, 4)
func bar(x: float, w: float, v: float, rt: bool) -> void:
	var r:= Rect2(x * k, 46 * k, w * k, 13 * k); draw_rect(r.grow(2.5 * k), Color(0.1, 0.06, 0.03, 0.8)); var f:= w * clampf(v, 0.0, 1.0)
	draw_rect(Rect2((x + (w - f if rt else 0.0)) * k, 46 * k, f * k, 13 * k), Color(0.93, 0.72, 0.24) if v > 0.3 else Color(0.95, 0.35, 0.2))
func arrow(p: Vector2, dir: int, r: float, c: Color) -> void:
	var v: Vector2 = [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN][dir]; var n:= Vector2(-v.y, v.x); var q:= PackedVector2Array()
	for z in [v * 1.0, v * 0.1 + n * 0.78, v * 0.1 + n * 0.32, v * -0.85 + n * 0.32, v * -0.85 - n * 0.32, v * 0.1 - n * 0.32, v * 0.1 - n * 0.78]: q.append((p + z * r) * k)
	draw_colored_polygon(q, c)
func joystick() -> void:
	var g: bool = m.st == "grip"; var v: Vector2 = m.jv
	disc(JC, JR + 5.0, Color(GOLD, 0.75)); disc(JC, JR, Color(0.1, 0.13, 0.2, 0.62));
	for i in 4: arrow(JC + [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN][i] * JR * 0.74, i, 9.0, Color(1, 1, 1, 0.4))
	disc(JC + Vector2(v.x, -v.y) * JR * 0.55 + Vector2(0, 3), 37, Color(0, 0, 0, 0.3)); disc(JC + Vector2(v.x, -v.y) * JR * 0.55, 37, GOLD); disc(JC + Vector2(v.x, -v.y) * JR * 0.55, 33, Color(0.24, 0.4, 0.66))
	if g:
		var sel: String = m.sel_kind()
		for q in [["hook", Vector2(JC.x + JR + 12, JC.y), 0], ["hip", Vector2(JC.x - JR - 10, JC.y), 2], ["sweep", Vector2(JC.x, JC.y - JR - 24), 1], ["twist", Vector2(JC.x, JC.y + JR + 26), 1]]:
			var hot: bool = m.hotT[q[0]] > 0.0; txt(q[1], m.NM[q[0]], (24.0 if q[0] == sel else 20.0), GOLD if hot else (CREAM if q[0] == sel else Color(1, 1, 1, 0.72)), q[2], 6 if hot else 4)
	elif m.st == "free": txt(JC + Vector2(JR + 12, 0), "Ойртох", 17, Color(1, 1, 1, 0.75), 0, 4)
func qte() -> void:
	var W:= S.x / k; var p:= Vector2(W - 200, 372); var q: Dictionary = m.qt; var c0: Array = q.seq[q.i]; var f: float = clampf(q.t / m.q_lim(), 0.0, 1.0); var R:= 66.0
	var col:= Color(0.76, 0.16, 0.1) if q.atk else Color(0.15, 0.52, 0.28)
	draw_arc(p * k, (R + 12.0) * k, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - f), 48, Color(1, 0.84, 0.3) if f < 0.65 else Color(1, 0.35, 0.2), 8.0 * k, true)
	disc(p, R, Color(GOLD, 1.0)); disc(p, R - 5.0, col); disc(p - Vector2(0, 3), R - 9.0, col.lightened(0.1))
	var lab:= ""
	match c0[0]:
		"tap":
			var z:= lerpf(2.1, 0.75, f); var good:= f > 0.52 and f < 0.86; draw_arc(p * k, R * z * k, 0, TAU, 56, Color(0.6, 1, 0.6) if good else Color(1, 1, 1, 0.9), (7.0 if good else 4.0) * k, true); txt(p, "ДАР", 32, CREAM, 1); lab = "Цагираг давхцахад дар"
		"swipe":
			var v: Vector2 = [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN][c0[1]]; arrow(p + v * (sin(m.gt * 11.0) * 9.0), c0[1], 44.0, CREAM); lab = "Гулсуул"
		"mash":
			var u: float = float(q.taps) / q.need; disc(p, (R - 9.0) * u, Color(1, 0.84, 0.3, 0.8)); txt(p + Vector2(0, 3.0 * sin(m.gt * 40.0)), "ДАР ДАР", 25, CREAM, 1); lab = "Олон удаа хурдан дар"
	txt(p + Vector2(0, R + 40), lab, 21, CREAM, 1)
	for i in q.seq.size(): disc(p + Vector2((i - (q.seq.size() - 1) * 0.5) * 26.0, -R * 1.05 - 46.0), 8.0, Color(0.1, 0.06, 0.03, 0.8)); disc(p + Vector2((i - (q.seq.size() - 1) * 0.5) * 26.0, -R * 1.05 - 46.0), 6.0, GOLD if i < q.i else Color(1, 1, 1, 0.9 if i == q.i else 0.35))
	txt(Vector2(W * 0.5, 90), (m.NM[m.th.k] if q.atk else "Хамгаал!"), 34, GOLD if q.atk else Color(0.65, 1, 0.65), 1, 8)
func _draw() -> void:
	lay(); var W:= S.x / k; var st: String = m.st; var c:= W * 0.5
	if st == "intro": introui(W); return
	if st == "make": makeui(W); return
	if st != "menu":
		var bw:= minf(330.0, W * 0.28)
		if m.prac < 0: txt(Vector2(c - 62 - bw, 28), "Та", 22, Color.WHITE)
		txt(Vector2(c + 62 + bw, 28), m.ONM, 22, Color.WHITE, 2); bar(c - 62 - bw, bw, m.w[0].stam, true); bar(c + 62, bw, m.w[1].stam, false)
		if m.prac < 0:
			for i in 2:
				var x:= c - 62 - bw if i == 0 else c + 62; var f: float = bw * clampf(m.bal[i], 0.0, 1.0); draw_rect(Rect2(x * k, 63 * k, bw * k, 8 * k).grow(2.0 * k), Color(0.1, 0.06, 0.03, 0.8)); draw_rect(Rect2((x + (bw - f if i == 0 else 0.0)) * k, 63 * k, f * k, 8 * k), Color(0.35, 0.75, 1.0) if m.bal[i] > 0.4 else Color(1, 0.45, 0.25) if fmod(m.gt, 0.5) < 0.25 else Color(1, 0.8, 0.5))
				txt(Vector2(x if i == 0 else x + bw, 84), m.RK[m.rk[i]], 16, m.ui.TIER[0 if m.rk[i] < 2 else 1 if m.rk[i] < 8 else 2].lightened(0.35), 0 if i == 0 else 2, 4); hat(Vector2(c - 62 - bw - 62 if i == 0 else c + 62 + bw + 62, 50), i, m.rk[i], 62.0)
		txt(Vector2(c, 40), "%d : %d" % m.score if m.prac < 0 else "%d / %d" % [m.prac + 1, m.PR.size()], 32, Color(1, 0.88, 0.5), 1)
	if st in ["free", "grip", "throw"]: joystick()
	if st == "free":
		btn("grip", "Барьц", true, Color(0.2, 0.5, 0.34), m.d < 1.35); btn("shoot", "Хөлд орох", true, Color(0.7, 0.34, 0.1), m.prac >= 0 and m.PR[m.prac] == "shoot" and m.d < 1.75)
	elif st == "grip":
		var sel: String = m.sel_kind(); btn("throw", m.NM[sel], true, Color(0.76, 0.16, 0.1), m.hotT[sel] > 0.0); if m.cmb.who == 0 and m.cmb.t > 0.0: txt(bt["throw"][0] - Vector2(0, 112 + 6.0 * sin(m.gt * 16.0)), "ЗАЛГА!", 38, GOLD, 1, 8)
		btn("break", "Салах", true, Color(0.42, 0.36, 0.34))
	if not m.qt.is_empty(): qte()
	if m.qfbt > 0.0: txt(Vector2(W - 200, 235), m.qfb, 34, Color(1, 0.45, 0.3, minf(1.0, m.qfbt * 4.0)) if m.qfb == "Алдлаа" else Color(GOLD, minf(1.0, m.qfbt * 4.0)), 1, 8)
	var h:= ""
	if m.prac >= 0 and st in ["free", "grip"]:
		h = m.PRT[m.PR[m.prac]]; if st == "free" and m.PR[m.prac] != "shoot": h = "Эхлээд ойртоод «Барьц» дар"
		var fs:= int(24 * k); var tw:= F.get_string_size(h, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / k; var bx:= StyleBoxFlat.new(); bx.bg_color = Color(0.1, 0.07, 0.04, 0.82); bx.set_corner_radius_all(int(12 * k)); draw_style_box(bx, Rect2((c - tw * 0.5 - 20) * k, 74 * k, (tw + 40) * k, 44 * k)); txt(Vector2(c, 96), h, 24, CREAM, 1, 0)
	elif st == "free": h = "Ойртоод «Барьц» эсвэл «Хөлд орох»"
	elif st == "grip" and m.score[0] + m.score[1] < 3: h = "Шар болсон зүг рүү барьж «Мэх» дар"
	if m.prac < 0 and h != "": txt(Vector2(c, 562), h, 20, Color(1, 0.95, 0.8), 1)
	if m.msgt > 0.0 and m.qt.is_empty(): txt(Vector2(c, 104 if m.prac < 0 else 150), m.msg, 42 if st in ["fall", "end"] else 32, Color(m.msgc, minf(1.0, m.msgt * 4.0)), 1, 9)
	if st == "menu":
		draw_rect(Rect2(Vector2.ZERO, S), Color(0.06, 0.04, 0.02, 0.35)); txt(Vector2(c, 110), "Монгол бөх", 60, Color(1, 0.84, 0.38), 1, 10)
		if m.msgt <= 0.0: txt(Vector2(c, 168), "Туршилт: бөхөө бүтээ, хувцасла", 21, Color(1, 0.95, 0.85), 1)
		for i in 2:
			var x:= HX if i == 0 else W - HX; hat(Vector2(x, 165), i, m.rk[i], 112.0); var nm: String = m.RK[m.rk[i]]; var ws:= nm.split(" "); var l2:= " ".join(ws.slice(1)); txt(Vector2(x, 432), ws[0], 19, CREAM, 1); txt(Vector2(x, 457), l2, 21 if l2.length() < 14 else 16, TIER[0 if m.rk[i] < 2 else 1 if m.rk[i] < 8 else 2].lightened(0.3), 1); txt(Vector2(x, 48), "Та" if i == 0 else "Өрсөлдөгч", 24, CREAM, 1)
		for q in ["a", "b"]: box(q + "-", "<", Color(0.24, 0.4, 0.66)); box(q + "+", ">", Color(0.24, 0.4, 0.66))
		box("go", "Барилдах", Color(0.76, 0.16, 0.1)); box("make", "Бөх бүтээх", Color(0.24, 0.4, 0.66)); box("shop", "Дэлгүүр", Color(0.62, 0.4, 0.1)); box("prac", "Мэх сурах", Color(0.2, 0.5, 0.34))
	if st == "end" and m.ep < 2: txt(Vector2(W - 24, 568), "Дарж алгасна", 17, Color(1, 1, 1, 0.7), 2, 4)
	if st == "end" and m.rew[0] > 0: txt(Vector2(c, 150), "+%d Зоос   +%d Алт" % m.rew, 26, GOLD, 1, 7)
	if m.edone(): box("again", "Дахин барилдах", Color(0.76, 0.16, 0.1)); box("menu", "Цэс", Color(0.3, 0.26, 0.24))
	if bt.has("next"): box("next", "Дараагийн бөх", Color(0.2, 0.5, 0.34))
	if m.prac >= 0 and bt.has("menu") and st != "end": box("menu", "Цэс", Color(0.3, 0.26, 0.24))
	if m.ui_fps: txt(Vector2(12, 14), "%d" % fps, 14, Color.WHITE)
func introui(W: float) -> void:
	var c:= W * 0.5
	if m.t < m.I2:
		var i:= 1 if m.t < m.I1 else 0; var e: float = fmod(m.t, m.I1); var a:= clampf(e * 3.0, 0.0, 1.0) * clampf((m.I1 - e) * 5.0, 0.0, 1.0); var r: int = m.rk[i]; var tc: Color = TIER[0 if r < 2 else 1 if r < 8 else 2]; var x:= c + (1.0 if i == 0 else -1.0) * (235.0 + 60.0 * (1.0 - a))
		var bx:= StyleBoxFlat.new(); bx.bg_color = Color(0.07, 0.05, 0.03, 0.72 * a); bx.border_color = Color(tc, a); bx.border_width_top = int(4 * k); bx.border_width_bottom = int(4 * k); draw_style_box(bx, Rect2((x - 235) * k, 400 * k, 470 * k, 132 * k))
		var nm: String = m.RK[r]; txt(Vector2(x, 440), nm, 40 if nm.length() < 18 else 24, Color(tc.lightened(0.25), a), 1, 7); txt(Vector2(x, 494), "Та" if i == 0 else m.ONM, 32, Color(CREAM, a), 1, 6)
	txt(Vector2(W - 24, 568), "Дарж алгасна", 17, Color(1, 1, 1, 0.7), 2, 4)
