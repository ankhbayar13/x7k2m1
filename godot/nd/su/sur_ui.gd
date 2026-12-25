# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends "res://nd/su/uib.gd"
const Gear = preload("res://nd/su/gear.gd")
const SurWall = preload("res://nd/su/wall.gd")
const RED:= Color(0.76, 0.16, 0.1); const BLU:= Color(0.24, 0.4, 0.66); const GRN:= Color(0.2, 0.5, 0.34)
var sl:= 0.0; var ins:= PackedFloat64Array([0.0, 0.0]); var got:= false
func lay() -> void:
	var s: Vector2 = get_viewport().get_visible_rect().size; var por: bool = s.x < s.y; S = Vector2(s.y, s.x) if por else s; k = S.y / 590.0
	if not got:
		got = true; for a in NDG.args(): if a.begins_with("--safe="): var v:= a.substr(7).split_floats(","); if v.size() == 2: ins = v
	sl = minf(ins[0], S.x * 0.1); S.x -= sl + minf(ins[1], S.x * 0.1)
	if por: draw_set_transform_matrix(Transform2D(Vector2(0, 1), Vector2(-1, 0), Vector2(s.x, sl)))
	elif sl > 0.0: draw_set_transform(Vector2(sl, 0))
	var W:= S.x / k; bt ={}; var px:= W - 268.0
	match m.st:
		"menu":
			bt ={"home": [Vector2(82, 34), 120.0, 42.0], "find": [Vector2(W - 170, 440), 312.0, 82.0], "prac": [Vector2(W - 170, 534), 312.0, 82.0]}
			for i in 4: bt[["shop", "make", "nadw", "rank"][i]] = [Vector2(66, 122 + i * 112), 88.0, 100.0]
			if m.can(): bt["go"] = [Vector2(W * 0.5, 122), 250.0, 62.0]
		"nadw": bt ={"menu": [Vector2(W * 0.5 + 236, 92), 60.0, 50.0], "go" if m.can() else "now": [Vector2(W * 0.5, 474), 330.0, 70.0]}; if Gear.live: bt.erase("now")
		"find": if m.t < 1.7: bt ={"menu": [Vector2(W * 0.5 + 296, 186), 60.0, 50.0]}
		"rank": bt ={"menu": [Vector2(W * 0.5 + 296, 52), 60.0, 50.0]}
		"idle": bt ={"shoot": [Vector2(W - 128, 470), 84.0], "menu": [Vector2(W - 74, 40), 104.0, 42.0]}
		"aim": if m.fpk >= 1.0 and not m.held: bt ={"menu": [Vector2(W - 74, 40), 104.0, 42.0]}
		"end":
			if m.t > 1.2: bt ={"again": [Vector2(px + 40, 420), 300.0, 66.0], "make": [Vector2(px + 40, 496), 300.0, 56.0], "menu": [Vector2(W - 74, 40), 104.0, 42.0]}
		"make":
			bt ={"done": [Vector2(px + 112, 545), 208.0, 58.0], "rnd": [Vector2(px - 112, 545), 208.0, 58.0]}; for i in 9: bt["t%d" % i] = [Vector2(px - 192 + i * 96, 42), 90.0, 46.0] if i < 5 else [Vector2(px - 180 + (i - 5) * 120, 96), 112.0, 46.0]
			if m.mkt == 0: for i in 4: bt["+%d" % i] = [Vector2(px + 196, 214 + i * 78), 56.0, 50.0]
			var op: Array = m.mk_opts(); var c3:= 4 if m.mkt == 1 else 3 if m.mkt == 6 else 1; var bw:= 448.0 / c3 - 14.0; var bh:= 92.0 if m.mkt == 1 else 100.0 if m.mkt == 6 else 60.0; var y0:= 200.0 if c3 > 1 else 168.0
			for i in op.size(): bt["o%d" % i] = [Vector2(px - 224 + (i % c3 + 0.5) * 448.0 / c3, y0 + (i / c3) * (bh + 12.0)), bw, bh]
			if m.sld().size() > 0: bt["zero"] = [Vector2(px, 482), 170.0, 42.0]
		"shop":
			bt ={"done": [Vector2(px + 112, 545), 208.0, 58.0], "buy": [Vector2(px - 112, 545), 208.0, 58.0]}; for i in 3: bt["k%d" % i] = [Vector2(px - 190 + i * 112, 44), 104.0, 50.0]
			bt["wear"] = [Vector2(px + 172, 44), 134.0, 50.0]
			var ls: Array = m.shop_n(); for i in ls.size(): bt["c%d" % ls[i]] = [Vector2(px - 188 + (i % 5) * 94, 136 + (i / 5) * 116), 88.0, 108.0] if ls.size() > 12 else [Vector2(px - 168 + (i % 4) * 112, 136 + (i / 4) * 116), 104.0, 108.0]
		"wear":
			bt ={"done": [Vector2(px, 545), 208.0, 58.0]}; for i in 8: bt["d%d" % i] = [Vector2(px - 168 + (i % 4) * 112, 118 + (i / 4) * 78), 100.0, 66.0]; bt["h%d" % i] = [Vector2(px - 168 + (i % 4) * 112, 354 + (i / 4) * 78), 100.0, 66.0]
func panel(r: Rect2, a:= 0.86) -> void:
	if r.size.y > 200.0: pan(r.grow(6))
	else: pan(r.grow(3), true, Color(1, 1, 1, 0.94 if a > 0.7 else 0.8))
func wind_(p: Vector2) -> void:
	var v: Vector2 = Vector2(m.wind.x, m.wind.y); var s:= v.length(); panel(Rect2(p - Vector2(82, 34), Vector2(164, 68)), 0.72); var d:= 1.0 if v.x >= 0.0 else -1.0; var c:= Color(0.6, 0.9, 1.0) if s < 1.5 else Color(1, 0.85, 0.3) if s < 2.7 else Color(1, 0.45, 0.25)
	for j in 3:
		var a:= PackedVector2Array(); var ln:= 34.0 + 12.0 * minf(s, 4.0) * 0.5 - absf(j - 1) * 12.0; for i in 13: var u:= i / 12.0; a.append((p + Vector2(-34 - d * ln * 0.5 + d * ln * u, (j - 1) * 13.0 + sin(u * 6.0 - m.gt * (3.0 + s * 2.0) + j) * 3.2)) * k)
		draw_polyline(a, c, 4.0 * k, true)
	arrow(p + Vector2(-34 + d * 34, 0), 0 if d > 0 else 2, 11.0, c); txt(p + Vector2(46, -9), "%.1f" % absf(v.x), 28, CREAM, 1, 4); txt(p + Vector2(46, 17), "салхи", 14, Color(CREAM, 0.8), 1, 3)
func board(p: Vector2) -> void:
	panel(Rect2(p, Vector2(214, 74)), 0.72); var w:= SurWall.R * 2.0 + 0.001; var z:= 94.0; var c:= p + Vector2(107, 58); var q: SurWall = m.wall
	for y in q.rows: for x in q.cols: var red:= absf(x - (q.cols - 1) * 0.5) < 2.1; draw_rect(Rect2((c + Vector2((x - q.cols * 0.5) * w, -(y + 1) * SurWall.H * 0.9) * z) * k, Vector2(w * 0.86, SurWall.H * 0.8) * z * k), Color(0.72, 0.16, 0.1) if red else Color(0.72, 0.56, 0.36))
	for a in m.marks: var g:= c + Vector2(clampf(a[0].x, -1.05, 1.05), -clampf(a[0].y * 0.9, 0.0, 0.5)) * z; disc(g, 6.0, Color(0.05, 0.03, 0.02)); disc(g, 4.2, Color(1, 0.9, 0.3) if a[1] else Color(1, 1, 1, 0.9))
func pips(p: Vector2) -> void:
	for i in 8:
		var c:= p + Vector2(i * 25.0 + (14.0 if i > 3 else 0.0), 0); disc(c, 9.5, Color(0.08, 0.05, 0.03, 0.85)); var v: int = m.res[i] if i < m.res.size() else -1
		disc(c, 7.0, Color(1, 0.8, 0.25) if v == 1 else Color(0.62, 0.2, 0.15) if v == 0 else Color(1, 1, 1, 0.35 if i != m.shot else 0.9))
func reticle(W: float) -> void:
	if m.fpk < 0.98: return
	var cm_: Camera3D = m.cam; var z:= 590.0 * 0.5 / (tan(deg_to_rad(m.cf) * 0.5) * 75.0); var vs: Vector2 = get_viewport().get_visible_rect().size; var p:= Vector2((maxf(vs.x, vs.y) * 0.5 - sl) / k, 295) + Vector2(m.trem.x, -m.trem.y) * z; var td: float = m.tired(); var c:= Color(1, 1, 1, 0.95).lerp(Color(1, 0.35, 0.2), td); var r:= 17.0
	draw_arc(p * k, r * k, 0, TAU, 48, Color(0, 0, 0, 0.45), 5.0 * k, true); draw_arc(p * k, r * k, 0, TAU, 48, c, 2.4 * k, true); for i in 4: var d:= Vector2.RIGHT.rotated(i * PI * 0.5); draw_line((p + d * (r - 5)) * k, (p + d * (r + 8)) * k, c, 2.6 * k, true)
	disc(p, 2.8, Color(1, 0.3, 0.15))
	if m.me.dr > 0.0: draw_arc(p * k, 32 * k, -PI * 0.5, -PI * 0.5 + TAU * m.me.dr, 48, GOLD if m.me.dr < 1.0 else Color(0.45, 1, 0.45).lerp(Color(1, 0.35, 0.2), td), 6.0 * k, true)
	if not m.held: txt(Vector2(W * 0.5, 520), "Дараад бариарай, чирж онил, тавибал харвана", 22, CREAM, 1)
	elif m.tip_ and m.shot < 2 and m.me.dr >= 1.0: txt(Vector2(W * 0.5, 520), "Салхины эсрэг тал руу бага зэрэг ав", 22, GOLD, 1)
func swatch(n: String, c: Color, on: bool) -> void: box(n, "", c); if on: draw_arc(bt[n][0] * k, 17 * k, 0, TAU, 32, CREAM, 5 * k, true)
func alt_(p: Vector2) -> void:
	var s:= "%d" % Gear.alt(); var w:= 20.0 + s.length() * 13.0; plate("lvb", Vector2(p.x + 23.0 - w * 0.5, p.y), w + 60.0, 42.0, 66.0); disc(p + Vector2(22, 0), 12, Color(0.45, 0.25, 0.03)); disc(p + Vector2(22, 0), 10, Color(1, 0.8, 0.25)); disc(p + Vector2(20, -2), 5.5, Color(1, 0.93, 0.6)); txt(p + Vector2(2, 0), s, 22, GOLD, 2, 4)
var mk_:={}
func mask(n: String, ch: int) -> Texture2D:
	var id:= n + str(ch)
	if not mk_.has(id):
		var im:= Body.tx(n).get_image(); im.clear_mipmaps(); im.convert(Image.FORMAT_RGBA8); im.resize(128, 128, Image.INTERPOLATE_BILINEAR); var o:= Image.create_empty(128, 128, false, Image.FORMAT_RGBA8)
		for y in 128: for x in 128: o.set_pixel(x, y, Color(1, 1, 1, im.get_pixel(x, y)[ch]))
		mk_[id] = ImageTexture.create_from_image(o)
	return mk_[id]
func shopui2(W: float, px: float) -> void:
	panel(Rect2(px - 248, 10, 496, 570)); for i in 3: box("k%d" % i, ["Дээл", "Гутал", "Нум"][i], RED if i == m.tab else Color(0.26, 0.2, 0.16))
	box("wear", "Өнгө", Color(0.36, 0.28, 0.2))
	alt_(Vector2(px - 330, 30)); var worn:= int(m.look[m.LK[m.tab]])
	for i in m.shop_n():
		var d: Array = Gear.list(m.tab)[i]; var b: Array = bt["c%d" % i]; var c: Vector2 = b[0]; var on: bool = i == m.pick; pan(Rect2(c - Vector2(b[1], b[2]) * 0.5, Vector2(b[1], b[2])).grow(3), true, Color(1.5, 1.35, 1.1) if on else Color.WHITE); if on: draw_rect(Rect2((c - Vector2(b[1], b[2]) * 0.5) * k, Vector2(b[1], b[2]) * k), Color(1, 0.8, 0.28), false, 2.5 * k)
		var r:= Rect2((c + Vector2(8 - b[1] * 0.5, -46)) * k, Vector2(b[1] - 16, 46) * k)
		if m.tab == 0:
			var g:= StyleBoxFlat.new(); g.bg_color = Color(d[2]); g.set_corner_radius_all(int(7 * k)); draw_style_box(g, r); if d[5] > 0 and d[6] == 0: draw_texture_rect_region(mask("emb", 1) if d[5] == 4 else mask("pat", d[5] - 1), r, Rect2(0, 0, 128, 128 * 46.0 / (b[1] - 16)), Color(d[4]))
			if d[6] > 0: draw_texture_rect(mask("emb", 0 if d[6] == 1 else 2), Rect2((c + Vector2(-22, -45)) * k, Vector2(44, 44) * k), false, Color(d[4]))
			draw_rect(Rect2(r.position + Vector2(0, r.size.y - 5 * k), Vector2(r.size.x, 4 * k)), Color(d[3]))
		elif m.tab == 1:
			var o:= c + Vector2(-6, -24); var sh:= PackedVector2Array(); for q in [Vector2(-14, -20), Vector2(12, -20), Vector2(12, 4), Vector2(34, 10), Vector2(44, 6), Vector2(40, 19), Vector2(-16, 19)]: sh.append((o + q) * k)
			draw_colored_polygon(sh, Color(d[2])); draw_line((o + Vector2(-15, -20)) * k, (o + Vector2(13, -20)) * k, Color(d[4]).lightened(0.15), 6 * k); draw_line((o + Vector2(-17, 20)) * k, (o + Vector2(40, 20)) * k, Color(0.85, 0.79, 0.66), 4 * k); draw_arc((o + Vector2(-1, -4)) * k, 7 * k, 0.3, 5.6, 16, Color(d[3]), 2.6 * k, true); draw_arc((o + Vector2(20, 12)) * k, 4.5 * k, 2.6, 7.0, 12, Color(d[3]), 2.4 * k, true)
		else:
			var a:= PackedVector2Array(); for j in 21: var u:= -1.0 + j / 10.0; a.append((c + Vector2(u * 42.0, -38.0 + 26.0 * u * u - 12.0 * smoothstep(0.72, 1.0, absf(u)))) * k)
			draw_polyline(a, Color(0.05, 0.03, 0.02), 10 * k, true); draw_polyline(a, Color(d[2]), 7 * k, true); if d[7] > 0: draw_polyline(a, Color(d[6]), 2.4 * k, true)
			draw_polyline(a.slice(9, 12), Color(d[4]), 8 * k, true); draw_line(a[0], a[20], CREAM, 1.5 * k, true); draw_line((c + Vector2(-34, -6)) * k, (c + Vector2(34, -6)) * k, Color(d[11]), 3 * k, true); draw_line((c + Vector2(-34, -6)) * k, (c + Vector2(-20, -6)) * k, Color(d[10]), 7 * k, true)
		txt(c + Vector2(0, 12), d[0], minf(16.0, b[1] * 1.62 / (d[0] as String).length()), CREAM, 1, 3); var hs: bool = m.has(m.tab, i)
		txt(c + Vector2(0, 36), "Өмссөн" if i == worn and m.tab < 2 else "Барьсан" if i == worn else "Байгаа" if hs and d[1] > 0 else "Үнэгүй" if d[1] == 0 else "Цолтонд" if d[1] == 4 else "%d Алт" % Gear.price(m.tab, i), 16, Color(0.6, 1, 0.6) if hs else GOLD, 1, 3)
	var p: Array = Gear.list(m.tab)[m.pick]; txt(Vector2(px, 440), p[0], 26, Color(1, 0.86, 0.46), 1); txt(Vector2(px, 474), m.smsg if m.smt > 0.0 else TN[p[1]] if p[1] < 4 else m.RK[Gear.need(m.tab, m.pick)] + " цолтонд", 19, GOLD if m.smt > 0.0 else TC[p[1]], 1, 4)
	var h: bool = m.has(m.tab, m.pick); box("buy", ("Өмссөн" if m.tab < 2 else "Барьсан") if m.pick == worn else ("Өмсөх" if m.tab < 2 else "Барих") if h else "Цоожтой" if p[1] == 4 else "%d Алт" % Gear.price(m.tab, m.pick), Color(0.3, 0.26, 0.24) if m.pick == worn or (p[1] == 4 and not h) else BLU if h else RED); box("done", "Болсон", GRN); txt(Vector2(150, 562), "Чирж эргүүлнэ", 18, Color(1, 1, 1, 0.8), 1)
func pic(p: Vector2, i: int, z: float) -> void: draw_texture_rect_region(Body.tx("icons"), Rect2((p - Vector2(z, z) * 0.5) * k, Vector2(z, z) * k), Rect2(i * 160, 0, 160, 160))
func tile(n: String, i: int, s: String) -> void:
	var b: Array = bt[n]; pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.08); var c: Vector2 = b[0]; var q: float = 1.0 - 0.08 * pop[n]; img("b_0", c + Vector2(0, -12), 84.0 * q); pic(c + Vector2(0, -13), i, 54.0 * q); txt(c + Vector2(0, 41), s, 18, Color(1, 0.9, 0.62), 1, 6)
func shoot_() -> void:
	var c: Vector2 = bt.shoot[0]; pop["shoot"] = maxf(0.0, pop.get("shoot", 0.0) - 0.08); var q: float = 1.0 - 0.07 * pop["shoot"]; disc(c, 92.0 + 4.0 * sin(m.gt * 5.0), Color(1, 0.78, 0.25, 0.3)); pic(c, 6, 168.0 * q); img("ring", c, 186.0 * q); txt(c + Vector2(0, 40), "Харвах", 30, Color(1, 0.93, 0.7), 1, 9)
func dot(p: Vector2, s: String) -> void: disc(p, 13, Color(1, 1, 1)); disc(p, 11, Color(0.86, 0.12, 0.08)); txt(p, s, 15, Color.WHITE, 1, 0)
func big(n: String, i: int, s: String, col: Color) -> void:
	var b: Array = bt[n]; pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.08); var c: Vector2 = b[0]; var q: float = 1.0 - 0.05 * pop[n]; var on:= col == RED; plate("btn" if on else "btx", c, b[1] * q, b[2] * q, 110.0); pic(c + Vector2(-b[1] * 0.5 + 50, 0), i, b[2] * 1.06 * q)
	var w:= s.split("\n")
	for y in w.size():
		var p:= c + Vector2(24, (y - (w.size() - 1) * 0.5) * 27.0)
		if on: ink(p, w[y], 23)
		else: txt(p, w[y], 22, Color(0.94, 0.89, 0.76), 1, 4)
func clock_(p: Vector2) -> void:
	var o:= Gear.nad_left() > 0.0; pan(Rect2(p - Vector2(164, 38), Vector2(328, 76)), true); pic(p + Vector2(-122, -1), 2, 54); txt(p + Vector2(22, -15), "Наадам болж байна" if o else "Наадам эхлэхэд", 17, Color(0.6, 1, 0.6) if o else CREAM, 1, 3); txt(p + Vector2(22, 12), Gear.hms(Gear.nad_left() if o else Gear.nad_wait()), 29, GOLD, 1, 5)
func duo(W: float) -> void:
	panel(Rect2(14, 12, 344, 96), 0.78)
	for r in 2:
		var y:= 40.0 + r * 40.0; var a: Array = m.res if r == 0 else m.opp.res; txt(Vector2(28, y), "Та" if r == 0 else m.opp.name, 18, GOLD if r == 0 else Color(1, 0.7, 0.4), 0, 4); txt(Vector2(344, y), "%d" % a.count(1), 24, CREAM, 2, 4)
		for i in 8: var c:= Vector2(140 + i * 21.0 + (8.0 if i > 3 else 0.0), y); disc(c, 8.5, Color(0.08, 0.05, 0.03, 0.85)); var v: int = a[i] if i < a.size() else -1; disc(c, 6.3, Color(1, 0.8, 0.25) if v == 1 else Color(0.62, 0.2, 0.15) if v == 0 else Color(1, 1, 1, 0.35))
func row(i: int, x: float, y: float, w: float, z: float) -> void:
	var a: Array = m.res if i < 0 else m.bots[i].res; var c:= GOLD if i < 0 else CREAM; var e: Array = m.tbs(i); var on: bool = m.tie == 0 or m.st == "end" or i in m.alive; if not on: c.a = 0.45
	txt(Vector2(x, y), "Та" if i < 0 else m.bots[i].n.text, z, c, 0, 4); txt(Vector2(x + w, y), "%d" % a.count(1) + ("+%d" % e.count(1) if e.size() > 0 else ""), z + 3, c, 2, 4)
	for j in 8: var p:= Vector2(x + w * 0.42 + j * z * 0.94 + (5.0 if j > 3 else 0.0), y); var v: int = a[j] if j < a.size() else -1; disc(p, z * 0.36, Color(1, 0.8, 0.25, c.a) if v == 1 else Color(0.66, 0.2, 0.15, c.a) if v == 0 else Color(1, 1, 1, 0.25))
func five(s: String) -> void:
	panel(Rect2(14, 12, 318, 176), 0.72); txt(Vector2(30, 32), s if m.tie == 0 else "Шийдвэрлэх сум", 18, GOLD, 0, 4); txt(Vector2(316, 32), "%d / 8" % mini(m.shot + 1, 8) if m.tie == 0 else "%d" % m.tie, 17, CREAM, 2, 4); var o: Array = m.table()
	for i in 5: if o[i] < 0: draw_rect(Rect2(Vector2(20, 49 + i * 27) * k, Vector2(306, 26) * k), Color(1, 0.75, 0.2, 0.16))
	for i in 5: row(o[i], 30, 62 + i * 27, 286, 17)
func _draw() -> void:
	lay(); var W:= S.x / k; var st: String = m.st; var px:= W - 268.0; var ev: Array = m.EV[mini(m.rk[0], 8)]
	match st:
		"menu":
			var ic:= ["Хувцас", "Хүч", "Наадам", "Чансаа"]
			for i in 4: var n: String = ["shop", "make", "nadw", "rank"][i]; tile(n, i, ic[i]); if i == 1 and m.pts > 0: dot(bt[n][0] + Vector2(36, -42), "%d" % m.pts)
			big("find", 4, "Тоглогчтой\nөрсөлдөх", RED); big("prac", 5, "Бэлтгэл хийх", BLU); box("home", "Гарах", Color(0.26, 0.2, 0.16)); alt_(Vector2(W - 60, 34)); clock_(Vector2(W * 0.5, 44)); if bt.has("go"): box("go", "Наадамд орох", RED)
			txt(Vector2(W * 0.5, 566), m.RK[m.rk[0]], 24, GOLD, 1, 6)
		"nadw":
			panel(Rect2(W * 0.5 - 280, 60, 560, 470), 0.9); title(Vector2(W * 0.5 + 26, 74), 380, ev[0]); pic(Vector2(W * 0.5 - 214, 142), 2, 84); txt(Vector2(W * 0.5, 146), "Чиний цол: " + m.RK[m.rk[0]], 19, CREAM, 1, 4); box("menu", "X", Color(0.26, 0.2, 0.16))
			var op:= Gear.nad_left() > 0.0; txt(Vector2(W * 0.5, 202), "Наадам үргэлжилж байна" if op else "Наадам эхлэхэд", 21, Color(0.6, 1, 0.6) if op else CREAM, 1, 4); txt(Vector2(W * 0.5, 246), Gear.hms(Gear.nad_left() if op else Gear.nad_wait()), 48, GOLD, 1, 7)
			txt(Vector2(W * 0.5, 312), "Энэ наадамд харвасан. Дараагийнхад орно" if op and not m.can() else "5 харваачаас түрүүлбэл " + ("«" + m.RK[m.rk[0] + 1] + "» цол" if m.rk[0] < 8 else "цолоо батална"), 21, CREAM, 1, 4)
			var h0:= int(Gear.local() / 3600.0) % 24; for i in 8: var on: bool = (h0 / 3 + (0 if op else 1)) % 8 == i; txt(Vector2(W * 0.5 - 224 + i * 64, 366), "%02d:00" % (i * 3), 19, GOLD if on else Color(1, 1, 1, 0.6), 1, 4)
			txt(Vector2(W * 0.5, 402), "3 цаг тутам, 20 минут", 16, Color(1, 1, 1, 0.7), 1, 3)
			if m.can(): box("go", "Наадамд орох", RED)
			elif bt.has("now"): box("now", "Одоо эхлүүлэх (демо)", GRN)
		"rank":
			panel(Rect2(W * 0.5 - 340, 20, 680, 552), 0.92); title(Vector2(W * 0.5 + 20, 46), 320, "Чансаа"); pic(Vector2(W * 0.5 - 204, 48), 3, 66); box("menu", "X", Color(0.26, 0.2, 0.16))
			var ld: Array = m.ladder(); var mine:= 0; for i in ld.size(): if ld[i][3]: mine = i
			for i in 10:
				var j:= i if i < 7 or mine < 10 else mine - 1 + (i - 7); if j >= ld.size(): continue
				var y:= 112.0 + i * 46.0 + (10.0 if i > 6 and mine > 9 else 0.0); var e: Array = ld[j]; plate("tabon" if e[3] else "lvb", Vector2(W * 0.5, y), 640.0, 44.0, 46.0 if e[3] else 66.0)
				if j < 3: disc(Vector2(W * 0.5 - 290, y), 16, [Color(1, 0.8, 0.25), Color(0.8, 0.84, 0.9), Color(0.85, 0.52, 0.28)][j])
				txt(Vector2(W * 0.5 - 290, y), "%d" % (j + 1), 19, CREAM, 1, 4); txt(Vector2(W * 0.5 - 250, y), e[0], 21, CREAM, 0, 4); txt(Vector2(W * 0.5 + 40, y), m.RK[e[2]], 17, CREAM if e[3] else Color(0.8, 0.9, 1), 1, 4); txt(Vector2(W * 0.5 + 300, y), "%d" % e[1], 21, CREAM if e[3] else GOLD, 2, 5)
		"find":
			var f: float = m.t; var dn:= f > 1.7; panel(Rect2(W * 0.5 - 330, 150, 660, 270), 0.9); title(Vector2(W * 0.5 + 30, 158), 430, "Өрсөлдөгч олдлоо" if dn else "Өрсөлдөгч хайж байна", 20); if bt.has("menu"): box("menu", "X", Color(0.26, 0.2, 0.16))
			txt(Vector2(W * 0.5 - 180, 274), "Та", 34, CREAM, 1); txt(Vector2(W * 0.5 - 180, 322), m.RK[m.rk[0]], 18, Color(0.8, 0.9, 1), 1, 4); txt(Vector2(W * 0.5 - 180, 356), "%d" % m.pt, 20, GOLD, 1, 4); pic(Vector2(W * 0.5, 300), 4, 96.0 + 6.0 * sin(m.gt * 6.0))
			txt(Vector2(W * 0.5 + 180, 274), m.opp.name if dn else m.NMS[int(f * 14.0) % m.NMS.size()], 34, CREAM if dn else Color(1, 1, 1, 0.55), 1); if dn: txt(Vector2(W * 0.5 + 180, 322), m.RK[m.opp.rk], 18, Color(0.8, 0.9, 1), 1, 4); txt(Vector2(W * 0.5 + 180, 356), "%d" % m.opp.pt, 20, GOLD, 1, 4)
		"make":
			if m.mkt > 0: makeui(W)
			else:
				panel(Rect2(px - 248, 8, 496, 574)); for i in 9: box("t%d" % i, m.MKT[i], RED if i == 0 else Color(0.26, 0.2, 0.16))
				txt(Vector2(px, 152), "Оноо: %d" % m.pts, 26, GOLD, 1); txt(Vector2(150, 562), "Чирж эргүүлнэ", 18, Color(1, 1, 1, 0.8), 1); box("done", "Болсон", GRN); box("rnd", "Санамсаргүй", Color(0.42, 0.36, 0.34))
				for i in 4:
					var y:= 206.0 + i * 78.0; txt(Vector2(px - 224, y - 14), m.ST[i][0], 23, CREAM); txt(Vector2(px - 224, y + 34), m.ST[i][1], 15, Color(1, 0.95, 0.85, 0.75), 0, 3)
					for j in 10: draw_rect(Rect2((px - 224 + j * 38) * k, (y + 4) * k, 33 * k, 13 * k), Color(0.93, 0.72, 0.24) if j < m.sk[i] else Color(0.02, 0.01, 0.01, 0.9))
					box("+%d" % i, "+", GRN if m.pts > 0 and m.sk[i] < 10 else Color(0.25, 0.24, 0.23))
		"shop": shopui2(W, px)
		"wear":
			panel(Rect2(px - 236, 20, 472, 562)); txt(Vector2(px, 58), "Дээл", 26, Color(1, 0.86, 0.46), 1); txt(Vector2(px, 294), "Малгай", 26, Color(1, 0.86, 0.46), 1); for i in 8: swatch("d%d" % i, Color(m.COLS[i][1]), m.look.deel == i); swatch("h%d" % i, Color(m.COLS[i][1]), m.look.hat == i)
			box("done", "Болсон", GRN); txt(Vector2(150, 562), "Чирж эргүүлнэ", 18, Color(1, 1, 1, 0.8), 1)
		"idle", "aim", "fly", "hit", "opp", "ohit":
			var pr: bool = m.mode == "prac"; if m.mode == "duel": duo(W)
			elif m.mode == "nad": five(ev[0])
			else: panel(Rect2(14, 12, 262, 84), 0.72); txt(Vector2(30, 36), "Бэлтгэл" if pr else ev[0], 20, GOLD, 0, 4); txt(Vector2(262, 36), "%d / %d" % ([m.made[0] + m.res.count(1), m.made[1] + m.res.size()] if pr else [m.res.count(1), ev[1]]), 22, CREAM, 2, 4); pips(Vector2(40, 72))
			if st in ["idle", "aim", "hit"]: board(Vector2(14, 116 if m.mode == "duel" else 196 if m.mode == "nad" else 104)); wind_(Vector2(W * 0.5, 50))
			if st == "idle": shoot_(); box("menu", "Гарах", Color(0.26, 0.2, 0.16)); txt(Vector2(W - 128, 572), "Дараад бариарай", 17, CREAM, 1, 4); if m.shot < 2 or m.lkon: txt(Vector2(28, 566), "Чирж хоёр тийшээ хар", 18, Color(1, 1, 1, 0.85), 0, 4)
			if st == "aim": reticle(W); if bt.has("menu"): box("menu", "Гарах", Color(0.26, 0.2, 0.16))
		"end":
			var du: bool = m.mode == "duel"; var o: Array = [] if du else m.table(); var ti: String = ("Яллаа!" if m.passed else "Тэнцлээ" if m.gain == 0 else "Ялагдлаа") if du else "Түрүүллээ!" if m.passed else "%d-р байр" % (o.find(-1) + 1)
			panel(Rect2(px - 148, 74, 376, 460), 0.84); title(Vector2(px + 58, 100), 372, ti, 30)
			if du: txt(Vector2(px + 40, 184), "%d : %d" % [m.hitn, m.opp.res.count(1)], 48, CREAM, 1); txt(Vector2(px + 40, 238), "Та  -  " + m.opp.name, 21, CREAM, 1, 4); txt(Vector2(px + 40, 362), "Чансаа %+d" % m.gain, 20, Color(0.6, 1, 0.6) if m.gain >= 0 else Color(1, 0.6, 0.5), 1, 4)
			else:
				for i in 5: if o[i] < 0: draw_rect(Rect2(Vector2(px - 134, 145 + i * 31) * k, Vector2(348, 30) * k), Color(1, 0.75, 0.2, 0.18))
				for i in 5: txt(Vector2(px - 124, 160 + i * 31), "%d" % (i + 1), 18, GOLD if i == 0 else CREAM, 0, 4); row(o[i], px - 100, 160 + i * 31, 302, 18)
				txt(Vector2(px + 40, 326), m.RK[m.rk[0]] if m.passed else "Энэ шатандаа үлдлээ", 23 if m.passed else 19, GOLD if m.passed else CREAM, 1, 4); txt(Vector2(px + 40, 362), ("Чадварын оноо +3   " if m.passed else "") + "Чансаа %+d" % m.gain, 18, Color(0.6, 1, 0.6), 1, 4)
			if m.t > 1.2: box("again", "Дахин өрсөлдөх" if du else "Дараагийн шат" if m.can() else "Наадмын цаг", RED); box("make", "Чадвар нэмэх" + ("  +%d" % m.pts if m.pts > 0 else ""), BLU); box("menu", "Гарах", Color(0.26, 0.2, 0.16))
	if m.msgt > 0.0 and st in ["idle", "aim", "fly", "hit", "ohit"]: var a:= clampf(m.msgt * 2.5, 0.0, 1.0); txt(Vector2(W * 0.5, 150), m.msg, 50 if m.msg == "Уухай!" else 34, Color(m.msgc, a), 1, 9)
	if m.ui_fps: txt(Vector2(W - 20, 575), "%d" % roundi(fps), 18, Color.WHITE, 2)
