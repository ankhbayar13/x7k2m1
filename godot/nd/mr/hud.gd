# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node2D
const Actor = preload("res://nd/mr/actor.gd")
const Gear = preload("res://nd/mr/gear.gd")
const Meta = preload("res://nd/mr/meta.gd")
const Sim = preload("res://nd/mr/sim.gd")
signal act(n: String)
var W:= 844.0; const H:= 390.0; var by:= 0.0; var K: Font = load("res://nd/mr/a/k.fontdata"); var B: Font = load("res://nd/mr/a/b.fontdata"); var m; var tc:={}; var sl:= 14.0; var sr:= 14.0; var hits: Array = []; var win:= ""; var pg:= 0; var TH: Texture2D = load("res://nd/mr/a/th.ctex"); var DT: Texture2D = load("res://nd/mr/a/dl.ctex"); var ST: Texture2D = load("res://nd/mr/a/sk.ctex")
const RED:= Color(0.76, 0.16, 0.1); const BLU:= Color(0.24, 0.4, 0.66); const GRN:= Color(0.2, 0.5, 0.34); const PN:= Color(0.09, 0.06, 0.04, 0.88)
var IC: Texture2D = load("res://nd/mr/a/icons.ctex"); var stk:= Vector2.ZERO; var sti:= 0; var son:= false; var pop:={}; var vg: GradientTexture2D
const GD:= Color(1.0, 0.84, 0.42); const DK:= Color(0.13, 0.08, 0.05, 0.62); const WH:= Color(1, 0.97, 0.9)
static var KT:={}
static func kt(n: String) -> Texture2D:
	if not KT.has(n): KT[n] = load("res://nd/mr/a/k/" + n + ".ctex")
	return KT[n]
func nine(n: String, r: Rect2, sx: float, sy: float, dx: float, dy: float, c:= Color.WHITE) -> void:
	var t:= kt(n); var z:= t.get_size(); dx = minf(dx, r.size.x * 0.5); dy = minf(dy, r.size.y * 0.5); var X:= [0.0, sx, z.x - sx, z.x]; var Y:= [0.0, sy, z.y - sy, z.y]; var U:= [0.0, dx, r.size.x - dx, r.size.x]; var V:= [0.0, dy, r.size.y - dy, r.size.y]
	for a in 3:
		for b in 3:
			if X[a + 1] - X[a] >= 0.5 and Y[b + 1] - Y[b] >= 0.5: draw_texture_rect_region(t, Rect2(r.position + Vector2(U[a], V[b]), Vector2(U[a + 1] - U[a], V[b + 1] - V[b])), Rect2(X[a], Y[b], X[a + 1] - X[a], Y[b + 1] - Y[b]), c)
func pan(r: Rect2, small:= true, c:= Color.WHITE) -> void:
	if small: nine("pan", r, 60, 60, 9, 9, c)
	else: nine("pan", r, 84, 84, 22, 22, c)
func card(r: Rect2, on:= false) -> void:
	pan(r, true, Color(1.5, 1.35, 1.1) if on else Color.WHITE)
	if on: draw_rect(r.grow(-1.5), Color(1, 0.8, 0.28), false, 2.0)
func plate(n: String, c: Vector2, w: float, h: float, col:= Color.WHITE) -> void:
	var cap: float ={"btn": 110.0, "btx": 110.0, "tab": 46.0, "tabon": 46.0, "lvb": 66.0}[n]; nine(n, Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)), cap, 0.0, h * cap / kt(n).get_size().y, 0.0, col)
func img(n: String, c: Vector2, z: float, col:= Color.WHITE) -> void: draw_texture_rect(kt(n), Rect2(c - Vector2(z, z) * 0.5, Vector2(z, z)), false, col)
func ink(s: String, x: float, y: float, z: int) -> void: tx(s, x, y + 1.0, z, Color(1.0, 0.93, 0.68, 0.75), 0, K, false); tx(s, x, y, z, Color(0.18, 0.09, 0.015), 0, K, false)
func title(c: Vector2, w: float, s: String, z:= 20) -> void: var h:= w * 184.0 / 900.0; draw_texture_rect(kt("ttl"), Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)), false); tx(s, c.x - w * 0.1, c.y, mini(z, int(w * 0.6 * 1.9 / maxf(s.length(), 1.0))), Color(1, 0.86, 0.46), 0, K)
func chest(c: Vector2, a: int, z: float) -> void: draw_texture_rect_region(kt("chest"), Rect2(c - Vector2(z, z) * 0.5, Vector2(z, z)), Rect2(a * 224, 0, 224, 224))
static func warm(c: Color) -> bool: return c.s > 0.55 and c.v > 0.4 and c.r > c.g and c.r > c.b
func tx(s: String, x: float, y: float, z: int, c:= WH, al:= 0, f: Font = null, o:= true) -> void:
	if f == null: f = B
	var w:= f.get_string_size(s, 0, -1, z).x; var p:= Vector2(x - (w * 0.5 if al == 0 else w if al > 0 else 0.0), y + z * 0.355)
	if o: draw_string_outline(f, p, s, 0, -1, z, 4 if z < 20 else 7, Color(0.1, 0.05, 0.02, 0.85))
	draw_string(f, p, s, 0, -1, z, c)
func box(r: Rect2, c: Color, rd:= 10.0, bc:= Color.TRANSPARENT, bw:= 0.0) -> void:
	var s:= StyleBoxFlat.new(); s.bg_color = c; s.set_corner_radius_all(int(rd)); s.border_color = bc; s.set_border_width_all(int(bw)); s.anti_aliasing_size = 0.6; s.corner_detail = 8; draw_style_box(s, r)
func jc() -> Vector2: return Vector2(sl + 88, 290 + by)
const JR:= 60.0
func btns() -> Array: return [["whip", Vector2(W - sr - 60, 304 + by), 52.0], ["kick", Vector2(W - sr - 164, 330 + by), 38.0], ["jump", Vector2(W - sr - 174, 246 + by), 34.0], ["cam", Vector2(W - sr - 28, 40), 21.0], ["quit", Vector2(W - sr - 82, 40), 21.0]]
func stick_on() -> bool: return son
func ex() -> float: return maxf(sl + 200.0, W * 0.29)
func pic(p: Vector2, i: int, z: float) -> void: draw_texture_rect_region(IC, Rect2(p - Vector2(z, z) * 0.5, Vector2(z, z)), Rect2(i * 160, 0, 160, 160))
func press(n: String) -> float: pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.09); return pop[n]
func rbtn(b: Array, i: int, t: String, c: Color, hot:= false, on:= true) -> void:
	var p: Vector2 = b[1]; var r: float = b[2] * (1.0 - 0.1 * press(b[0])); var a:= 1.0 if on else 0.45
	if hot: draw_circle(p, r * 1.02 + 5.0 + 3.0 * sin(m.clock * 14.0), Color(1, 0.85, 0.3, 0.5), true, -1.0, true)
	var im: String ={10: "bW", 11: "bD", 9: "bJ", 12: "bC"}[i]; var cc:= Color(1.25, 0.92, 0.72) if t == "Цохих" else Color.WHITE; if not on: cc = Color(0.55, 0.52, 0.5)
	img(im, p, r * 2.36, cc); if t != "": tx(t, p.x, p.y + r * 0.92, int(clampf(r * 0.34, 13, 18)), Color(1, 0.93, 0.7, a), 0, K)
func arw(p: Vector2, v: Vector2, r: float, c: Color) -> void:
	var n:= Vector2(-v.y, v.x); draw_colored_polygon(PackedVector2Array([p + v * r, p + (v * 0.1 + n * 0.78) * r, p + (v * 0.1 + n * 0.32) * r, p + (v * -0.85 + n * 0.32) * r, p + (v * -0.85 - n * 0.32) * r, p + (v * 0.1 - n * 0.32) * r, p + (v * 0.1 - n * 0.78) * r]), c)
func joystick() -> void:
	var J:= jc(); draw_circle(J, JR, Color(0.12, 0.07, 0.04, 0.62), true, -1.0, true); img("sk", J, JR * 2.22); var go: bool = m.sim.rs[0].drive > 0.9 and stick_on()
	for v in [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN]: arw(J + v * JR * 0.72, v, 9.0 if v == Vector2.UP else 6.5, Color(1, 0.84, 0.3, 0.95) if v == Vector2.UP and go else Color(1, 1, 1, 0.45))
	var q:= J + Vector2(stk.x, -stk.y) * JR * 0.55; draw_circle(q + Vector2(0, 2), 27, Color(0, 0, 0, 0.35), true, -1.0, true); img("b_0", q, 58.0)
func at(p: Vector2) -> String:
	if m.state == "race" and m.me_done(): return ""
	if not m.state in ["race", "count"]:
		for i in range(hits.size() - 1, -1, -1):
			if (hits[i][1] as Rect2).grow(3.0).has_point(p): return hits[i][0]
		return ""
	var best:= ""; var bd:= 1.28
	for b in btns(): var x: float = p.distance_to(b[1]) / b[2]; if x < bd: bd = x; best = b[0]
	return best if best != "" else "stick" if p.x < W * 0.46 and p.y > 110.0 else ""
const RD:= RED; const BR:= Color(0.26, 0.2, 0.16); const GC:= [Color(0.62, 0.58, 0.52), Color(0.36, 0.66, 0.26), Color(0.22, 0.52, 0.88), Color(0.66, 0.32, 0.82), Color(0.95, 0.62, 0.08)]
func panel(r: Rect2, a:= 0.88) -> void: pan(r.grow(4), false)
func btn(id: String, x: float, y: float, w: float, h: float, t: String, c:= BR, z:= 17, on:= true) -> void:
	var r:= Rect2(x - w * 0.5, y - h * 0.5, w, h); var q:= 1.0 - 0.06 * press(id.get_slice(":", 0)); var hot:= warm(c) and on; var zz:= mini(z, int((w - h * 0.9) * 1.85 / maxf(t.length(), 1.0)))
	if h < 34.0: plate("tabon" if hot else "tab", r.get_center(), w * q, h * q)
	else: plate("btn" if hot else "btx", r.get_center(), w * q, h * q, Color.WHITE if on else Color(0.6, 0.58, 0.55))
	if hot and h >= 34.0: ink(t, x, y, zz)
	else: tx(t, x, y, zz, WH if on else Color(0.68, 0.64, 0.58), 0, K)
	if on: hits.append([id, r])
func gold(x: float, y: float, v: int) -> void: draw_circle(Vector2(x, y), 8.0, Color(0.55, 0.32, 0.04), true, -1.0, true); draw_circle(Vector2(x, y), 6.6, Color(1.0, 0.78, 0.2), true, -1.0, true); draw_circle(Vector2(x, y), 3.4, Color(0.86, 0.56, 0.08), true, -1.0, true); tx(str(v), x + 13, y, 17, WH, -1, K)
func badge(x: float, y: float, gr: int, r:= 13.0) -> void: draw_circle(Vector2(x, y), r * 0.94, GC[gr].darkened(0.15), true, -1.0, true); img("r1", Vector2(x, y), r * 2.35); tx(Meta.GR[gr], x, y, int(r * 1.35), WH, 0, K)
func hpic(a: int, c: String, r: Rect2) -> void:
	draw_circle(r.get_center(), r.size.y * 0.46, Color(1, 0.86, 0.6, 0.16), true, -1.0, true); draw_texture_rect_region(TH, r, Rect2(Meta.COATS.find(c) * 192, a * 160, 192, 160))
func touch(i: int, p: Vector2, on: bool) -> void:
	if on:
		var n:= at(p); tc[i] = n
		if n == "stick":
			if not son: son = true; sti = i; drag(i, p)
		elif n != "": pop[n.get_slice(":", 0) if m.state != "race" else n] = 1.0; act.emit(n)
	else:
		tc.erase(i)
		if son and i == sti: son = false; stk = Vector2.ZERO
func drag(i: int, p: Vector2) -> void:
	if son and i == sti: var v:= (p - jc()) / (JR * 0.8); stk = Vector2(v.x, -v.y).limit_length(1.0)
func held(n: String) -> bool: return n in tc.values()
func _draw() -> void:
	if m == null or m.sim.rs.is_empty(): return
	var s: Sim = m.sim; var r = s.rs[0]
	hits.clear()
	if m.state == "menu": _menu(); _toast(); return
	if m.state == "end": _end(s); _toast(); return
	if r.done > 0.0:
		if m.focus() != 0: tx("Түрүүлсэн: " + m.nm[m.focus()], W * 0.5, 46, 34, GD, 0, K); return
		tx(["ТҮРҮҮЛЛЭЭ!", "Аман хүзүү", "Айргийн гурав", "Айргийн дөрөв", "Айргийн тав", "Барианд орлоо"][r.place - 1], W * 0.5, 46, 44 if r.place == 1 else 34, GD, 0, K); return
	if r.place > 0: tx("%d" % r.place, sl + 34, 46, 54, GD, 0, K)
	if r.place > 0: tx("/ 6", sl + 56, 56, 21, WH, -1, K)
	var ms: float = s.t if s.t > 0.0 else 0.0; tx("%d:%04.1f" % [int(ms / 60.0), fmod(ms, 60.0)], sl + 14, 88, 17, WH, -1)
	if r.place > 0:
		tx(["Түрүү", "Аман хүзүү", "Айргийн гурав", "Айргийн дөрөв", "Айргийн тав", "Айраггүй"][r.place - 1], sl + 14, 110, 16, GD if r.place < 6 else Color(1, 0.6, 0.45), -1)
		var l:= s.rs.duplicate(); l.sort_custom(func(a, b): return a.place < b.place); var x3:= W - sr - 134.0; pan(Rect2(x3 - 3, 63, 140, 116), true, Color(1, 1, 1, 0.86))
		for i in 6:
			var q = l[i]; var yy:= 76.0 + i * 17.9; var me: bool = q.i == 0
			if me: plate("tabon", Vector2(x3 + 67, yy), 134, 21)
			tx(str(i + 1), x3 + 13, yy, 15, GD if i < 5 and not me else WH, 0, K); draw_circle(Vector2(x3 + 30, yy), 5.5, Color(0.1, 0.05, 0.02), true, -1.0, true); draw_circle(Vector2(x3 + 30, yy), 4.6, Actor.col(Actor.SILK[m.sil[q.i]][0]), true, -1.0, true); tx("Чи" if me else m.nm[q.i], x3 + 41, yy, 14, WH, -1)
	var x0:= W * 0.5 - 150.0; var x1:= W * 0.5 + 150.0; box(Rect2(x0, 21, 300, 6), Color(0, 0, 0, 0.45), 3.0); box(Rect2(x0, 21, maxf(6.0, 300.0 * clampf(r.z / s.len, 0.0, 1.0)), 6), Color(GD, 0.85), 3.0)
	draw_line(Vector2(x1 + 5, 10), Vector2(x1 + 5, 36), WH, 2.0, true); draw_colored_polygon(PackedVector2Array([Vector2(x1 + 5, 10), Vector2(x1 + 18, 15), Vector2(x1 + 5, 20)]), Color(0.85, 0.14, 0.1))
	for i in [5, 4, 3, 2, 1, 0]: var c:= Vector2(lerpf(x0, x1, clampf(s.rs[i].z / s.len, 0.0, 1.0)), 24); draw_circle(c, 9.0 if i == 0 else 6.0, Color(0.1, 0.05, 0.02), true, -1.0, true); draw_circle(c, 7.2 if i == 0 else 4.7, GD if i == 0 else Actor.col(Actor.SILK[m.sil[i]][0]), true, -1.0, true)
	if s.len - r.z > 0.0: tx("%d м" % int(ceil(s.len - r.z)), W * 0.5, 45, 16)
	var y:= 212.0 + by; var wd:= 132.0; var mx:= W - sr - 70.0; var x:= mx - wd * 0.5; var low: bool = r.st < 0.16; box(Rect2(x - 2.5, y - 8, wd + 5, 16), Color(0.1, 0.06, 0.03, 0.85), 6.0)
	if r.st > 0.02: box(Rect2(x, y - 5.5, maxf(8.0, wd * r.st), 11), Color(0.95, 0.35, 0.2) if low else Color(0.93, 0.72, 0.24), 4.0)
	if low and fmod(m.clock, 0.5) < 0.32: tx("Эцлээ!", mx, y - 19, 17, Color(1, 0.45, 0.3), 0, K)
	else: tx("Тэнхээ", mx, y - 18, 13)
	joystick(); var B4:= btns(); var nb = s.near(r) if m.state == "race" else null
	rbtn(B4[0], 10, "Цохих" if nb else "Ташуур", Color(0.8, 0.36, 0.05) if nb else RED, nb != null)
	if r.cd > 0.0: draw_arc(B4[0][1], B4[0][2] + 9.0, -PI / 2.0, -PI / 2.0 + TAU * (1.0 - r.cd / 0.93), 40, Color(WH, 0.9), 4.0, true)
	rbtn(B4[1], 11, "Дөрөө", GRN if r.balk <= 0.0 else Color(0.4, 0.36, 0.34), false, r.balk <= 0.0)
	if r.heat > 0.02: draw_arc(B4[1][1], B4[1][2] + 8.0, -PI / 2.0, -PI / 2.0 + TAU * minf(1.0, r.heat), 40, Color(0.45, 0.95, 0.35) if r.heat < 0.55 else Color(1, 0.8, 0.25) if r.heat < 0.8 else Color(1, 0.3, 0.2), 5.0, true)
	var js:= false
	for o in s.obs: js = js or (o.k != 0 and o.z - r.z > 0.0 and o.z - r.z < r.v * 0.75 and absf(o.d - r.d) < o.r + 0.2)
	rbtn(B4[2], 9, "Үсрэх", BLU, js and r.air <= 0.0, r.jcd <= 0.0); rbtn(B4[3], 12, "", BR); img("back", B4[4][1], 44.0 * (1.0 - 0.1 * press("quit")))
	if m.clock - m.quit_ < 3.0: plate("lvb", Vector2(W - sr - 170, 40), 126, 34); tx("Гарах уу?", W - sr - 170, 40, 16, GD, 0, K)
	if m.dark > 0.0:
		if vg == null: vg = GradientTexture2D.new(); vg.fill = GradientTexture2D.FILL_RADIAL; vg.fill_from = Vector2(0.5, 0.5); vg.fill_to = Vector2(1.02, 0.5); vg.width = 128; vg.height = 128; var gr:= Gradient.new(); gr.set_color(0, Color(0, 0, 0, 0.1)); gr.set_color(1, Color(0, 0, 0, 1)); gr.add_point(0.42, Color(0, 0, 0, 0.55)); vg.gradient = gr
		draw_texture_rect(vg, Rect2(-30, -20, W + 60, 430 + by), false, Color(1, 1, 1, smoothstep(0.0, 0.55, m.dark)))
	if m.state == "count" or s.t < 1.0: var q: float = m.count; var n:= int(ceil(q)); tx(str(n) if q > 0.0 else "ХӨДӨЛЛӨӨ!", W * 0.5, 150, 84 if q > 0.0 else 64, GD, 0, K)
	elif m.tip > 0.0: tx(m.tips, W * 0.5, 92, 18, WH)
	if m.state == "race" and s.len - r.z < 160.0 and s.len - r.z > 125.0: tx("Бариа ойртлоо!", W * 0.5, 92, 26, GD, 0, K)
func _toast() -> void:
	if m.msgt > 0.0: var w:= B.get_string_size(m.msg, 0, -1, 18).x + 44.0; plate("lvb", Vector2(W * 0.5, 62), w + 30.0, 42); tx(m.msg, W * 0.5, 62, 18)
func _tabs(mt: Meta) -> void:
	var w:= (W - sl - sr) / 6.0
	for i in 6:
		var x:= sl + w * (i + 0.5); var y:= 368.0 + by; var on: bool = i == m.age; var lk: bool = i > mt.open; var r:= Rect2(x - w * 0.5 + 3, y - 16, w - 6, 32); plate("tabon" if on else "tab", r.get_center(), r.size.x + 4.0, 38.0, Color(0.72, 0.7, 0.68) if lk else Color.WHITE); hits.append(["age:%d" % i, r])
		tx(Sim.NAMES[i], x + (8.0 if lk else 0.0), y, 16, WH if on else Color(0.7, 0.66, 0.6) if lk else WH, 0, K)
		if lk: var c:= Vector2(x - 38, y + 2); draw_arc(c + Vector2(0, -4), 4.0, PI, TAU, 12, Color(0.75, 0.7, 0.62), 2.0, true); draw_rect(Rect2(c + Vector2(-6, -4), Vector2(12, 9)), Color(0.75, 0.7, 0.62))
		elif mt.box[i] > 0: draw_circle(Vector2(r.end.x - 7, r.position.y + 5), 8.5, RD, true, -1.0, true); tx(str(mt.box[i]), r.end.x - 7, r.position.y + 5, 12, WH, 0, K, false)
func _menu() -> void:
	var mt: Meta = m.mt; var h:= mt.cur(m.age)
	if win == "box" and m.rv >= 0.0: _reveal(mt); return
	if win == "": _tabs(mt)
	var gx:= W - sr - 104; plate("lvb", Vector2(gx + 50, 27), 122, 33); gold(gx + 10, 27, mt.g)
	if win == "box": _box(mt); return
	if win == "prep": _prep(mt, h); return
	if win != "": _panel(mt, h); return
	if m.live: var bc:= Vector2(sl + 104, 30); img("back", bc, 48.0 * (1.0 - 0.08 * press("exit"))); tx("Гарах", bc.x + 30, bc.y, 16, WH, -1, K); hits.append(["exit", Rect2(bc - Vector2(28, 26), Vector2(110, 52))])
	for i in 4:
		var w: int = [3, 0, 1, 2][i]; var c:= Vector2(sl + 34, 82 + i * 70); var id:= "win:%d" % w; hits.append([id, Rect2(c - Vector2(34, 32), Vector2(68, 68))]); img("b_0", c - Vector2(0, 9), 60.0 * (1.0 - 0.08 * press("win%d" % w)))
		if w == 0: chest(c - Vector2(0, 9), m.age, 38.0)
		else: pic(c - Vector2(0, 9), [0, 6, 7, 3][i], 38.0)
		tx(["Хувцас", "Хайрцаг", "Адуу", "Чансаа"][i], c.x, c.y + 26, 14, WH, 0, K)
		var n: int = mt.box[m.age] if w == 0 else mt.groups(m.age).filter(func(q): return q.size() > 2 and q[0].g < 4).size() if w == 1 else 0
		if n > 0: draw_circle(c + Vector2(28, -29), 9.5, WH, true, -1.0, true); draw_circle(c + Vector2(28, -29), 8.2, Color(0.86, 0.12, 0.08), true, -1.0, true); tx(str(n), c.x + 28, c.y - 29, 12, WH, 0, K, false)
	if not h: return
	var x:= minf(W * 0.5, W - sr - 378.0); var y:= 322.0 + by; plate("lvb", Vector2(x, y), 252, 46); badge(x - 94, y, h.g); tx("%s %s" % [Meta.CN[h.c], Sim.NAMES[h.a].to_lower()], x - 72, y - 7, 17, WH, -1); tx("Айраг %d   Түрүү %d" % [h.k, h.w], x - 72, y + 11, 13, Color(1, 0.88, 0.6), -1)
	if mt.of(m.age).size() > 1:
		for q in [-1.0, 1.0]: var c:= Vector2(x + q * 150, y); draw_set_transform(c, 0.0, Vector2(-q, 1.0)); img("back", Vector2.ZERO, 46.0); draw_set_transform(Vector2.ZERO); hits.append(["next" if q > 0.0 else "prev", Rect2(c - Vector2(21, 21), Vector2(42, 42))])
	var ok: bool = h.n > 0; _big("win:4", 236.0, 8, "Наадамд\nуралдах", RED, 56.0); _big("win:5", 306.0, 5, "Бэлтгэл", BLU, 50.0); tx("%s, %d уралдаан" % [Meta.qn(h.q), h.n] if ok else "Хийгээгүй", W - sr - 80, 319 + by, 12, Color(0.66, 1, 0.5) if ok else Color(1, 0.8, 0.55))
func _big(id: String, y: float, i: int, t: String, c: Color, h: float) -> void:
	var r:= Rect2(W - sr - 200, y + by - h * 0.5, 204, h); var q:= 1.0 - 0.05 * press(id); var on:= warm(c); plate("btn" if on else "btx", r.get_center(), r.size.x * q, h * q); pic(Vector2(r.position.x + 36, y + by), i, h * (1.12 if i == 8 else 0.96) * q); hits.append([id, r]); var w:= t.split("\n")
	for k in w.size():
		var yy:= y + by + (k - (w.size() - 1) * 0.5) * 19.0 - (7.0 if w.size() == 1 else 0.0)
		if on: ink(w[k], r.position.x + 118, yy, 18)
		else: tx(w[k], r.position.x + 118, yy, 18, WH, 0, K)
func _head(t: String, r: Rect2) -> void:
	panel(r); title(Vector2(r.position.x + r.size.x * 0.5 + 10, r.position.y + 17), minf(300.0, r.size.x * 0.66), t); var c:= Vector2(r.end.x - 22, r.position.y + 20); draw_circle(c, 15, Color(0.3, 0.1, 0.05), true, -1.0, true); img("r1", c, 38.0); draw_line(c - Vector2(5, 5), c + Vector2(5, 5), Color(1, 0.88, 0.55), 3.0, true); draw_line(c - Vector2(5, -5), c + Vector2(5, -5), Color(1, 0.88, 0.55), 3.0, true); hits.append(["close", Rect2(c - Vector2(20, 20), Vector2(40, 40))])
func _panel(mt: Meta, h: Dictionary) -> void:
	var w:= minf(W - sl - sr, 760.0) if win == "naadam" else 404.0; var r:= Rect2(W * 0.5 - w * 0.5 if win == "naadam" else sl, 48, w, 330 + by); var x:= r.position.x
	match win:
		"naadam":
			_head("Наадам: " + Sim.NAMES[m.age], r); var cw:= (w - 48.0) / 3.0
			for i in 3:
				var q:= Rect2(x + 12 + i * (cw + 12), 98, cw, 268 + by); var on: bool = i <= mt.lv[m.age]; var c:= q.position.x + cw * 0.5; pan(q, true, Color(1.25, 1.15, 1.0) if on else Color(0.7, 0.7, 0.7)); var tc_:= WH if on else Color(0.6, 0.56, 0.5)
				tx(Meta.LV[i], c, 120, 20, GD if on else tc_, 0, K); var t:= ["Өрсөлдөгч: " + ["дунд", "хурдан", "маш хурдан"][i], "Зай: %d м" % int(Sim.LEN[m.age] * Sim.LMUL[i]), "Чулуу, шавар: " + ["цөөн", "олон", "маш олон"][i], "Түрүү: %d алт, 1 хайрцаг" % int(Meta.PAY[0] * Meta.MUL[i])]
				for k in 4: tx(t[k], c, 152 + k * 25, 15, tc_)
				tx("Зөвлөмж: %s зэрэг" % ["D, C", "C, B", "A, S"][i], c, 262, 15, Color(1, 0.85, 0.5) if on else tc_)
				if on: btn("race:%d" % i, c, 330 + by, cw - 30, 46, "УРАЛДАХ", RD, 21)
				else: tx(Meta.LV[i - 1] + "д", c, 318 + by, 14, tc_); tx("түрүүлбэл нээгдэнэ", c, 336 + by, 14, tc_)
		"herd":
			_head("Адуу: " + Sim.NAMES[m.age], r); var gs:= mt.groups(m.age); var np:= maxi(1, ceili(gs.size() / 6.0)); pg = clampi(pg, 0, np - 1)
			for i in mini(6, gs.size() - pg * 6):
				var l: Array = gs[pg * 6 + i]; var q:= Rect2(x + 12 + (i % 3) * 128, 94 + int(i / 3) * 122, 122, 116); var on:= l.any(func(z): return z.i == int(mt.sel[m.age])); card(q, on); hpic(m.age, l[0].c, Rect2(q.position + Vector2(18, 4), Vector2(88, 73))); badge(q.position.x + 17, q.position.y + 17, l[0].g, 11.0); hits.append(["pick:%d" % l[0].i, q])
				tx("%d/3" % l.size() if l[0].g < 4 else "x%d" % l.size(), q.end.x - 10, q.position.y + 17, 14, WH, 1)
				if l.size() > 2 and l[0].g < 4: btn("merge:%d" % l[0].i, q.position.x + 61, q.end.y - 17, 104, 26, "Нэгтгэх", RED, 15)
				else: tx(Meta.CN[l[0].c], q.position.x + 61, q.end.y - 17, 15)
			tx("Ижил 3 морь нэгтгэвэл зэрэг нь ахина", x + w * 0.5 - (40.0 if np > 1 else 0.0), 357 + by, 14, Color(1, 0.88, 0.6))
			if np > 1: btn("pg:%d" % (1 if pg < np - 1 else -pg), r.end.x - 46, 357 + by, 64, 28, "%d/%d" % [pg + 1, np], BR, 14)
		"rank":
			_head("Чансаа: " + Sim.NAMES[m.age], r); var tb: int = clampi(pg, 0, 1)
			for k in 2: var on:= tb == k; var q:= Rect2(x + 14 + k * 190, 86, 184, 32); plate("tabon" if on else "tab", q.get_center(), 188, 37); tx(["Бүх тоглогч", "Миний адуу"][k], q.get_center().x, 102, 16, WH, 0, K); hits.append(["pg:%d" % (k - tb), q])
			var l:= mt.of(m.age); l.sort_custom(func(a, b): return a.k > b.k if a.k != b.k else a.w > b.w)
			var R:= []; var me:={}
			if tb == 0:
				if l and l[0].k > 0: me ={"n": "Чи", "c": l[0].c, "g": l[0].g, "k": l[0].k, "w": l[0].w, "me": true}; R.append(me)
				var T = m.pool.get("top", []); var tl = T[m.age] if typeof(T) == TYPE_ARRAY and T.size() > m.age else null
				if typeof(tl) == TYPE_ARRAY:
					for q in tl: R.append({"n": str(q.n), "c": Meta.COATS[clampi(int(q.k[0]), 0, 5)], "g": clampi(int(q.k[1]), 0, 4), "k": int(q.k[2]), "w": int(q.k[3])})
				R.sort_custom(func(a, b): return a.k > b.k if a.k != b.k else a.w > b.w)
			else: for z in l: R.append({"n": Meta.CN[z.c], "c": z.c, "g": z.g, "k": z.k, "w": z.w, "r": z.r})
			tx("Айраг", r.end.x - 104, 130, 13, Color(1, 0.88, 0.6)); tx("Түрүү", r.end.x - 48, 130, 13, Color(1, 0.88, 0.6)); var mi:= R.find(me) if me else -1
			for i in 4:
				var k: int = mi if i == 3 and mi > 3 else i; var y:= 162.0 + i * 50.0; var on: bool = k < R.size(); plate("tabon" if on and R[k].has("me") else "lvb", Vector2(x + w * 0.5, y), w - 12, 49, Color.WHITE if on else Color(0.6, 0.6, 0.6, 0.6)); tx(str(k + 1), x + 32, y, 23, [GD, Color(0.86, 0.86, 0.9), Color(0.86, 0.54, 0.28), WH][mini(k, 3)], 0, K)
				if on: var z: Dictionary = R[k]; hpic(m.age, z.c, Rect2(x + 50, y - 22, 54, 45)); badge(x + 116, y + 10, z.g, 8.0); tx(z.n, x + 130, y - 8, 17, WH, -1, K); tx("%s %s" % [Meta.CN[z.c], Sim.NAMES[m.age].to_lower()] if tb == 0 else "%d уралдсан" % z.r, x + 130, y + 10, 13, Color(1, 0.88, 0.6), -1); tx(str(z.k), r.end.x - 104, y, 21, GD, 0, K); tx(str(z.w), r.end.x - 48, y, 18)
			tx(("Айрагдаж байж жагсаалтад орно" if me.is_empty() else "Өдөрт 1 удаа шинэчлэгдэнэ") if tb == 0 else "Айраг олонтой нь дээрээ", x + w * 0.5, 362 + by, 13, Color(1, 0.88, 0.6))
		"cloth":
			_head("Хувцас", r); var tb: int = clampi(pg, 0, 4); var ty:= int(tb > 1); var sub: int = tb - 2 if ty else tb
			for k in 2: var on:= ty == k; var q:= Rect2(x + 14 + k * 190, 86, 184, 32); plate("tabon" if on else "tab", q.get_center(), 188, 37); tx(["Унаач хүүхэд", "Уяачийн дээл"][k], q.get_center().x, 102, 16, WH, 0, K); hits.append(["pg:%d" % ((2 if k else 0) - tb if not on else 0), q])
			var own: Array = mt.od if ty else mt.os; var cur: int = mt.deel if ty else mt.silk; var pr: Array = Meta.deelp() if ty else Meta.SILKP
			for n in 6:
				var i:= n + sub * 6; var q:= Rect2(x + 14 + (n % 3) * 127, 126 + int(n / 3) * 110, 121, 104); var on:= i == cur; card(q, on); hits.append([("deel:%d" if ty else "silk:%d") % i, q]); var c:= q.position + Vector2(60, 40)
				if not own.has(i) and pr[i] >= 700: draw_circle(c, 38.0, Color(1, 0.8, 0.3, 0.13 + 0.05 * sin(m.clock * 3.0 + i)), true, -1.0, true)
				draw_texture_rect_region(DT if ty else ST, Rect2(q.position + Vector2(26, 3), Vector2(68, 68)), Rect2((i % 6) * 128, int(i / 6) * 128, 128, 128) if ty else Rect2((i % 6) * 256, int(i / 6) * 256, 256, 256)); tx(Gear.DL[i][0] if ty else Actor.SILK[i][7], c.x, q.position.y + 76, 13)
				if i in own: tx("Өмссөн" if on else "Өмсөх", c.x, q.end.y - 11, 13, Color(0.66, 0.9, 0.4) if on else Color(1, 0.88, 0.6))
				else: gold(c.x - 16, q.end.y - 11, pr[i])
			var np:= 3 if ty else 2
			for k in np: var c:= Vector2(x + w * 0.5 + (k - (np - 1) * 0.5) * 50, 359 + by); plate("tabon" if k == sub else "tab", c, 48, 28); tx(str(k + 1), c.x, c.y, 15); hits.append(["pg:%d" % (k - sub), Rect2(c - Vector2(24, 15), Vector2(48, 30))])
func fcard(c: Vector2, h: float, a: int, coat: String, gr: int, al:= 1.0) -> void:
	var w:= h * 258.0 / 309.0; var q:= Rect2(c - Vector2(w, h) * 0.5, Vector2(w, h)); var g: Color = GC[maxi(gr, 0)]
	draw_rect(q.grow(-h * 0.06), Color(g.darkened(0.62), al)); draw_circle(c, w * 0.36, Color(g, 0.35 * al), true, -1.0, true)
	if gr >= 0: draw_texture_rect_region(TH, Rect2(c - Vector2(w * 0.46, h * 0.34), Vector2(w * 0.92, w * 0.767)), Rect2(Meta.COATS.find(coat) * 192, a * 160, 192, 160), Color(1, 1, 1, al)); draw_circle(Vector2(c.x, c.y + h * 0.3), h * 0.085, Color(g.darkened(0.3), al), true, -1.0, true); draw_arc(Vector2(c.x, c.y + h * 0.3), h * 0.085, 0, TAU, 28, Color(1, 0.85, 0.45, al), 1.6, true); tx(Meta.GR[gr], c.x, c.y + h * 0.3, int(h * 0.125), Color(1, 1, 1, al), 0, K)
	else: draw_circle(c, w * 0.17, Color(0.75, 0.5, 0.1, al), true, -1.0, true); draw_circle(c, w * 0.14, Color(1, 0.8, 0.25, al), true, -1.0, true); tx("Алт", c.x, c.y + h * 0.3, int(h * 0.12), Color(1, 0.88, 0.5, al), 0, K)
	draw_texture_rect_region(kt("fr"), q, Rect2([0, 1, 2, 3, 4][maxi(gr, 0)] * 258, 0, 258, 309), Color(1, 1, 1, al))
func _reveal(mt: Meta) -> void:
	var H2:= 390.0 + by; var t: float = m.rv; var RT: float = m.RT; var full:= Rect2(-30, -20, W + 60, H2 + 40); var cx:= W * 0.5
	if t < RT + 0.42:
		draw_rect(full, Color(0.05, 0.03, 0.02, 0.94)); var cy:= H2 * 0.47; draw_texture_rect(kt("rays"), Rect2(cx - 300, cy - 300, 600, 600), false, Color(1, 1, 1, 0.3)); title(Vector2(cx + 12, 42), 330, "Морь гарч ирж байна", 19); var x0: float = m.reel_x()
		draw_rect(Rect2(-30, cy - 82, W + 60, 164), Color(0.1, 0.05, 0.03, 0.9)); draw_rect(Rect2(-30, cy - 84, W + 60, 3), Color(0.93, 0.7, 0.28)); draw_rect(Rect2(-30, cy + 81, W + 60, 3), Color(0.93, 0.7, 0.28))
		for i in m.reel.size():
			var dx: float = (i - x0) * 122.0
			if absf(dx) < W * 0.5 + 80.0: var near_:= clampf(1.0 - absf(dx) / 122.0, 0.0, 1.0); fcard(Vector2(cx + dx, cy), 132.0 + 14.0 * near_, m.age, m.reel[i][0], m.reel[i][1], 0.55 + 0.45 * clampf(1.4 - absf(dx) / 330.0, 0.0, 1.0))
		for s in [-1.0, 1.0]: draw_colored_polygon(PackedVector2Array([Vector2(cx - 13, cy + s * 92), Vector2(cx + 13, cy + s * 92), Vector2(cx, cy + s * 74)]), Color(1, 0.82, 0.3))
		draw_line(Vector2(cx, cy - 76), Vector2(cx, cy + 76), Color(1, 0.85, 0.4, 0.75), 2.0)
	else: _revealed(mt, t - RT - 0.75, full, H2)
	var cl:= smoothstep(RT, RT + 0.4, t) if t < RT + 0.72 else 1.0 - smoothstep(RT + 0.75, RT + 1.12, t)
	if cl > 0.0:
		var dw:= W * 0.5 + 32.0; var ox:= (1.0 - cl) * dw
		var dh:= H2 + 40.0; var pw:= dh * 220.0 / 817.0; var np:= int(ceil(dw / pw)) + 1
		for i in np: draw_texture_rect(kt("sr_dl" if i % 2 == 0 else "sr_dr"), Rect2(cx - ox - (i + 1) * pw, -20, pw + 1.0, dh), false); draw_texture_rect(kt("sr_dr" if i % 2 == 0 else "sr_dl"), Rect2(cx + ox + i * pw, -20, pw + 1.0, dh), false)
	var fl:= maxf(0.0, 1.0 - absf(t - RT - 0.44) / 0.16) * 0.8 + maxf(0.0, 1.0 - absf(t - RT - 0.84) / 0.3) * 0.55
	if fl > 0.0: draw_rect(full, Color(1, 0.97, 0.88, minf(fl, 1.0)))
func _revealed(mt: Meta, t: float, full: Rect2, H2: float) -> void:
	var g: Dictionary = m.got; var c: Color = GC[g.get("g", 0)]; draw_rect(full, Color(0.04, 0.025, 0.03)); draw_texture_rect_region(kt("sr_bg"), full, Rect2(0, 250, 792, 792.0 * full.size.y / full.size.x), Color(c.lightened(0.12), 1.0)); var hx:= W * 0.36
	draw_set_transform(Vector2(hx, H2 * 0.47), t * 0.12, Vector2.ONE); draw_texture_rect(kt("rays"), Rect2(-250, -250, 500, 500), false, Color(c.lightened(0.35), 0.55 if g.has("i") else 0.2)); draw_set_transform(Vector2.ZERO)
	if not g.has("i"):
		chest(Vector2(W * 0.5, H2 * 0.4), m.age, 190); title(Vector2(W * 0.5 + 12, 46), 330, "Морь гарсангүй", 21); gold(W * 0.5 - 62, H2 * 0.72, Meta.MISS); tx("алт авлаа", W * 0.5 - 14, H2 * 0.72, 18, WH, -1)
	else:
		var u:= clampf(t / 0.8, 0.0, 1.0); var k:= 1.0 - pow(1.0 - u, 3.0) + sin(u * PI) * 0.06; var z:= 400.0 * k; var up:= (1.0 - k) * 40.0; draw_circle(Vector2(hx, H2 * 0.47 + 128), 150.0 * k, Color(0, 0, 0, 0)); draw_texture_rect(m.vp.get_texture(), Rect2(hx - z * 0.6, H2 * 0.47 - z * 0.49 + up, z * 1.2, z * 0.975), false, Color(1, 1, 1, smoothstep(0.0, 0.35, t)).lightened((1.0 - u) * 0.6))
		for i in 14: var a:= i * 2.4; var rr:= fmod(t * (26.0 + i * 3.0) + i * 31.0, 170.0); draw_circle(Vector2(hx + cos(a) * rr * 1.25, H2 * 0.5 + sin(a) * rr - t * 4.0), 2.2 * (1.0 - rr / 170.0) + 0.5, Color(c.lightened(0.6), 0.9 * (1.0 - rr / 170.0)), true, -1.0, true)
		var e:= clampf((t - 0.45) / 0.6, 0.0, 1.0); e = 1.0 - pow(1.0 - e, 3.0); var x:= W - sr - 128.0 + (1.0 - e) * 220.0; fcard(Vector2(x, 122), 184.0 + 3.0 * sin(t * 2.5), m.age, g.c, g.g); tx("%s %s" % [Meta.CN[g.c], Sim.NAMES[g.a].to_lower()], x, 230, 22, Color(1, 0.9, 0.62), 0, K); tx(["Энгийн", "Сайн", "Хурдан", "Маш хурдан", "Домогт"][g.g], x, 252, 15, c.lightened(0.35), 0, K)
		for q in 2:
			tx(["Хурд", "Тэнхээ"][q], x - 84, 276 + q * 20, 14, WH, -1)
			for i in 5: draw_circle(Vector2(x - 14 + i * 20, 276 + q * 20), 6.5, Color(0.08, 0.05, 0.03, 0.8), true, -1.0, true); draw_circle(Vector2(x - 14 + i * 20, 276 + q * 20), 5.0, c.lightened(0.2) if i <= g.g else Color(1, 1, 1, 0.16), true, -1.0, true)
	if t > 1.1:
		var y:= 354.0 + by; var more: bool = mt.box[m.age] > 0; var L:= []
		if g.has("i"): L.append(["use", "Унах", RED])
		if more: L.append(["open", "Дахин нээх (%d)" % mt.box[m.age], BLU if g.has("i") else RED])
		L.append(["done", "Болсон", BLU])
		for i in L.size(): btn(L[i][0], W * 0.5 + (i - (L.size() - 1) * 0.5) * 184.0, y, 176, 46, L[i][1], L[i][2], 18)
func _box(mt: Meta) -> void:
	if m.rv >= 0.0: _reveal(mt); return
	var x:= W * 0.5; draw_rect(Rect2(-30, -20, W + 60, 430 + by), Color(0.05, 0.03, 0.02, 0.6)); var w:= minf(W - sl - sr, 720.0); var r:= Rect2(x - w * 0.5, 44, w, 338 + by); panel(r); var iw:= w * 0.6; var ir:= Rect2(r.position.x + 9, r.position.y + 10, iw, r.size.y - 20)
	var sr_:= Vector2(640, 526); var hh:= sr_.x * ir.size.y / ir.size.x; draw_texture_rect_region(kt("sum"), ir, Rect2(0, maxf(0.0, 526.0 - hh) if hh < 526.0 else 0.0, 640, minf(hh, 526.0)))
	var c:= Vector2(ir.position.x + iw * 0.5, ir.position.y + ir.size.y * 0.45); draw_set_transform(c + Vector2(0, -20), m.clock * 0.1, Vector2.ONE); draw_texture_rect(kt("rays"), Rect2(-170, -170, 340, 340), false, Color(1, 1, 1, 0.62)); draw_set_transform(Vector2.ZERO)
	draw_circle(c + Vector2(0, 62), 88.0, Color(0, 0, 0, 0)); chest(c + Vector2(0, 2.0 * sin(m.clock * 2.0)), m.age, 200.0); pan(ir.grow(3), true, Color(1, 1, 1, 0)); draw_rect(ir, Color(0.8, 0.55, 0.22), false, 2.0)
	plate("lvb", Vector2(ir.position.x + iw * 0.5, r.end.y - 84), 128, 32); tx("Хайрцаг: %d" % mt.box[m.age], ir.position.x + iw * 0.5, r.end.y - 84, 15, WH, 0, K); var by2:= r.end.y - 42; var bx:= ir.position.x + iw * 0.5
	btn("open", bx - 88, by2, 166, 52, "Нээх", RED, 23, mt.box[m.age] > 0); btn("buy", bx + 88, by2, 166, 52, "", BLU); tx("Авах", bx + 50, by2, 18, WH, 0, K); gold(bx + 88, by2, Meta.PRICE)
	_head2(Sim.NAMES[m.age] + " насны хайрцаг", r); var tx0:= ir.end.x + 22; var rw:= r.end.x - 16 - tx0
	tx("Гарах магадлал", tx0 + rw * 0.5, 88, 17, Color(1, 0.88, 0.6), 0, K)
	for i in 5: var y:= 118.0 + (4 - i) * 39.0; plate("lvb", Vector2(tx0 + rw * 0.5, y), rw + 10, 38); badge(tx0 + 16, y, i, 13.0); tx(["Энгийн", "Сайн", "Хурдан", "Маш хурдан", "Домогт"][i], tx0 + 38, y, 16, WH, -1); tx("%d%%" % Meta.ODDS[i], tx0 + rw - 10, y, 18, GC[i].lightened(0.4), 1, K)
	tx("Морь гарахгүй: %d%%, %d алт буцна" % [Meta.NONE, Meta.MISS], tx0 + rw * 0.5, 312, 13, WH); tx("Ижил 3 морь нийлж ахина", tx0 + rw * 0.5, 332, 13, Color(1, 0.88, 0.6))
func _head2(t: String, r: Rect2) -> void:
	title(Vector2(r.position.x + r.size.x * 0.5 + 10, r.position.y + 7), 320.0, t); var c:= Vector2(r.end.x - 18, r.position.y + 14); draw_circle(c, 15, Color(0.3, 0.1, 0.05), true, -1.0, true); img("r1", c, 38.0); draw_line(c - Vector2(5, 5), c + Vector2(5, 5), Color(1, 0.88, 0.55), 3.0, true); draw_line(c - Vector2(5, -5), c + Vector2(5, -5), Color(1, 0.88, 0.55), 3.0, true); hits.append(["close", Rect2(c - Vector2(20, 20), Vector2(40, 40))])
func _bar(x: float, y: float, w: float, v: float, c: Color) -> void: box(Rect2(x, y, w, 18), Color(0.06, 0.03, 0.02), 6.0); if v > 1.0: box(Rect2(x, y, maxf(10.0, w * v / 100.0), 18), c, 6.0)
func _prep(mt: Meta, h: Dictionary) -> void:
	var t: Dictionary = m.tr; var w:= 404.0; var r:= Rect2(sl, 48, w, 330 + by); var x:= sl + 20.0; _head("Наадмын бэлтгэл", r); var bw:= w - 40.0
	for i in 5: var c:= Vector2(x + 10 + i * 24, 99); draw_circle(c, 8, GD if i < t.d else Color(0.32, 0.22, 0.14), true, -1.0, true)
	tx("%d өдөр үлдлээ" % (5 - t.d) if t.d < 5 else "Бэлтгэл дууслаа", r.end.x - 20, 99, 16, WH, 1)
	tx("Сойлго", x, 120, 16, WH, -1); tx("Ногоон хэсэгт оруул", r.end.x - 20, 120, 14, Color(0.66, 0.9, 0.4), 1); _bar(x, 134, bw, 0.0, WH); var o: float = h.o; box(Rect2(x + bw * (o - 9.0) / 100.0, 134, bw * 0.18, 18), Color(0.24, 0.52, 0.14), 4.0); var px: float = x + bw * t.t / 100.0; draw_rect(Rect2(px - 2.5, 129, 5, 28), WH)
	tx("Ядаргаа", x, 178, 16, WH, -1); tx("Бага байвал сайн", r.end.x - 20, 178, 14, Color(1, 0.8, 0.5), 1); _bar(x, 192, bw, t.f, Color(0.82, 0.3, 0.1) if t.f > 50.0 else Color(0.9, 0.6, 0.14))
	if t.d < 5:
		for i in 3: var q:= Rect2(x + i * (bw + 8.0) / 3.0, 230, (bw - 16.0) / 3.0, 86); pan(q, true, [Color(1.9, 1.1, 1.0), Color(1.7, 1.45, 1.0), Color(1.1, 1.6, 1.15)][i]); hits.append(["train:%d" % i, q]); var c:= q.position.x + q.size.x * 0.5; tx(["Сунгаа", "Хөлс авах", "Амраах"][i], c, 252, 18, WH, 0, K); tx(["Сойлго ++", "Сойлго +", "Сойлго -"][i], c, 276, 14, WH); tx(["Ядаргаа ++", "Ядаргаа +", "Ядаргаа --"][i], c, 296, 14, Color(1, 0.92, 0.7))
		tx("Дууссаны дараа 3 уралдаанд үйлчилнэ", r.position.x + w * 0.5, 350 + by, 14, Color(1, 0.88, 0.6))
	else:
		var q: float = h.q; tx(Meta.qn(q), r.position.x + w * 0.5, 252, 32, Color(0.66, 0.9, 0.4) if q > 0.6 else GD if q > 0.3 else Color(1, 0.5, 0.35), 0, K); tx("Хэт сойсон байна, хурд буурна" if q < 0.0 else "Хурд, тэнхээ нэмэгдлээ. 3 уралдаанд үйлчилнэ", r.position.x + w * 0.5, 284, 15); btn("win:5", x + 88, 340 + by, 170, 42, "Дахин бэлтгэх", BLU, 17); btn("win:4", r.end.x - 108, 340 + by, 170, 42, "НААДАМ", RD, 20)
func _end(s: Sim) -> void:
	var r = s.rs[0]; var bw:= 372.0; var x:= ex() - bw * 0.5; panel(Rect2(x, 14, bw, 312), 0.88)
	var tt: String = ["ТҮРҮҮЛЛЭЭ!", "Аман хүзүү", "Айргийн гурав", "Айргийн дөрөв", "Айргийн тав", "Баян ходоод" if s.age == 0 else "Зургаад ирлээ"][r.place - 1]; title(Vector2(ex() + 14, 36), 310, tt, 25)
	var o:= s.rs.duplicate(); o.sort_custom(func(a, b): return a.place < b.place)
	for i in 6:
		var q = o[i]; var y:= 82.0 + i * 37.0; var me: bool = q.i == 0
		plate("tabon" if me else "lvb", Vector2(x + bw * 0.5, y), bw - 14, 37)
		tx("%d" % (i + 1), x + 34, y, 22, GD if i < 5 else WH, 0, K); draw_circle(Vector2(x + 64, y), 9, Actor.col(Actor.SILK[m.sil[q.i]][0]), true, -1.0, true); draw_circle(Vector2(x + 64, y), 4.5, Actor.col(Actor.SILK[m.sil[q.i]][3]), true, -1.0, true)
		tx("Чи" if me else m.nm[q.i], x + 86, y, 18, WH, -1); tx("%d:%05.2f" % [int(q.done / 60.0), fmod(q.done, 60.0)] if q.done > 0.0 else "...", x + bw - 26, y, 18, WH, 1)
	var w: Dictionary = m.rew
	if w:
		var t:= "+%d алт" % w.gold + (", +1 хайрцаг" if w.box else "")
		if w.age > 0: t = "%s нээгдлээ!  " % Sim.NAMES[w.age] + t
		elif w.lv > 0: t = "%s нээгдлээ!  " % Meta.LV[w.lv] + t
		tx(t, ex(), 312, 16, GD, 0, K)
	var q3:= 124.0 if m.live else 184.0; var w3:= 120.0 if m.live else 164.0; btn("again", ex() - (q3 if m.live else 92.0), 354 + by, w3, 42, "Дахин", RD, 19); btn("menu", ex() + (0.0 if m.live else 92.0), 354 + by, w3, 42, "Буцах", BLU, 19)
	if m.live: btn("exit", ex() + q3, 354 + by, w3, 42, "Гарах", BLU, 19)
static func nd_free() -> void: KT = {}
