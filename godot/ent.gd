extends Node2D
# One person, animal, dog, guard or wild animal. Walking rules follow the current game in a simpler form.
var w; var d := {}
var kind := ""; var type := ""
var base := ""; var pre := ""
var pos := Vector2.ZERO; var tgt := Vector2.ZERO; var home := Vector2.ZERO
var R := 22.0; var dir := 1; var fd := "f"; var ph := 0.0; var moving := false; var wait := 0.0; var speed := 5.0
var ew := 10.0; var eh := 10.0; var cx := 5.0
var fixed_k := ""; var fixed_fl := false
var amb = null; var amb_t := 0.0
var say := ""; var say_d := 0.0; var say_t := 0.0
var gate := false; var boost := 0.0; var herd := ""; var hx := 0.0; var inside := false

func setup(world, e: Dictionary) -> void:
	w = world; d = e; kind = e.kind; type = e.type; base = e.base; pre = base.trim_suffix("r0")
	pos = Vector2(e.x, e.y); tgt = Vector2(e.tx, e.ty)
	home = Vector2(e.hx, e.hy) if e.get("hx") != null else pos
	R = e.r if e.get("r") != null else 22.0
	dir = int(e.dir) if e.get("dir") else 1; fd = e.fd if e.fd != "" else ("l" if dir < 0 else "r")
	ph = e.ph; moving = e.mov; wait = e.wait; speed = e.sp; ew = e.w; eh = e.h; cx = e.cx
	if w.frozen: fixed_k = e.k; fixed_fl = e.fl
	hx = randf() * 100.0
	if kind == "wild" and not e.fr: hx = 0.0 if w.frozen else hx
	if type == "dog":
		var ks: Array = w.V.gz.keys(); var i := ["Банхар", "Хар", "Цагаан", "Бор", "Алаг"].find(e.nm)
		if i >= 0 and i < ks.size(): herd = ks[i]
	if kind == "person":
		var gers := ["ger", "ger", "ger", "ger2", "ger3", "ger4"]
		var r: Dictionary = w.B[gers[int(e.idx) % gers.size()]].r
		home = Vector2(r.x + r.w / 2, r.y + r.sh + 4)
	place()

func place() -> void: position = Vector2(pos.x, pos.y + eh + (40.0 if type == "eagle" else 0.0))

func show_in(v: Rect2) -> void:
	visible = v.has_point(pos) and not d._in
	if visible: queue_redraw()

func pick() -> void:
	if kind == "animal":
		if w.out():
			var a: Vector2 = w.anchor(type)
			tgt = a + Vector2(randf_range(-26, 26), randf_range(-17, 17)); wait = randf_range(1, 4)
		else:
			var c: Rect2 = w.pen_cell(type)
			tgt = c.position + Vector2(randf() * maxf(1, c.size.x - 14), randf() * maxf(1, c.size.y - 12)); wait = randf_range(1, 4)
	elif kind == "person":
		var a := randf() * TAU; var rr := randf_range(14, 40)
		tgt = Vector2(home.x - cx + cos(a) * rr, home.y - eh + absf(sin(a)) * rr * 0.6)
		var A: Array = w.V.act.get(pre.substr(2).trim_suffix("_"), [])
		if A.size() > 0:
			amb = A.pick_random(); amb_t = 0.0; wait = randf_range(amb.d[0], amb.d[1])
		else: wait = randf_range(2, 5)
	elif herd != "" and w.out():
		var c: Vector2 = w.anchor(herd); var a := randf() * TAU; var rr := randf_range(14, 28)
		tgt = c + Vector2(cos(a) * rr, sin(a) * rr * 0.6); wait = randf_range(0.5, 2.5)
	else:
		var a := randf() * TAU; var rr := randf() * R
		tgt = home + Vector2(cos(a) * rr, sin(a) * rr * 0.6); wait = randf_range(2, 7)

func day_change(o: bool) -> void:
	if kind == "animal":
		gate = true; boost = 24.0; wait = randf() * 6.0 if o else 0.0
		var g: Array = w.V.pen
		tgt = Vector2(g[0] + g[2] / 2 - cx, g[1] + g[3] + 3 - eh)
	elif herd != "": wait = 0.0; boost = 24.0; pick()

func step(dt: float) -> void:
	if say != "":
		if say_d > 0: say_d -= dt
		else:
			say_t -= dt
			if say_t <= 0: say = ""
	boost = maxf(0.0, boost - dt)
	if wait > 0:
		wait -= dt; amb_t += dt; moving = false
		return
	var k := 0.65 * dt * (8.0 if kind == "person" else (13.0 if boost > 0 or pos.distance_to(tgt) > 60 else 6.0) if herd != "" else speed * (3.2 if boost > 0 else 1.0))
	var dl := tgt - pos; var L := dl.length()
	if L < 0.6:
		moving = false
		if gate: gate = false; pick(); wait = 0.0
		else: pick()
		return
	var s := minf(L, k)
	pos += dl / L * s; moving = true; ph += s; amb = amb if L < 1 else amb
	var ax := absf(dl.x); var ay := absf(dl.y)
	if ay > ax * 1.2 and ay > 0.3: fd = "f" if dl.y > 0 else "b"
	elif ax > 0.3: fd = "r" if dl.x > 0 else "l"
	if ax > 0.3: dir = 1 if dl.x > 0 else -1
	place()

func shadow(c: Vector2, sw: float) -> void:
	var s := Clk.sun(); var r := Vector2(sw / 2, sw / 6); var off := 0.0; var rot := 0.0; var a := 0.22
	if s.z > 0:
		off = s.x * sw * 0.38 * s.y; r = Vector2(sw / 2 * (0.9 + 0.55 * s.y), sw / 6 * (1 + 0.1 * s.y)); rot = s.x * 0.12 * s.y; a = 0.30 * s.z
	var D: Array = w.V.disc
	draw_set_transform(c + Vector2(off, 0), rot)
	draw_texture_rect_region(Assets.t("trees"), Rect2(-r, r * 2), Rect2(D[0], D[1], D[2], D[3]), Color(0, 0, 0, a))
	draw_set_transform(Vector2.ZERO)

func spr(k: String, x: float, y: float, sw: float, sh: float, flip: bool) -> void:
	var s: Array = w.V.spr[k]
	draw_texture_rect_region(Assets.t(s[0]), Rect2(x, y, -sw if flip else sw, sh), Rect2(s[1], s[2], s[3], s[4]))

func _draw() -> void:
	var o := pos - position; var t: float = Clk.t; var px: float = 1.0 / (w.SC * w.Z)
	var fx: float = o.x + ew / 2; var fy: float = o.y + eh; var tp: float = o.y
	if base != "":
		var F: Array = w.V.NWF.get(pre + fd, [8, 0, 0, 0, 0, 0]); var k := fixed_k; var step := -1.0; var br := false
		if k == "":
			if kind == "person" and not moving and amb != null and amb.f.size() > 0:
				k = "jb%s_%d" % [pre.substr(2).trim_suffix("_"), int(amb.f[int(floor(amb_t / amb.get("dt", 1.0))) % amb.f.size()])]; br = amb.f.size() == 1
			else:
				var st := 0.1 * eh if pre.begins_with("nw") else 0.12 * ew
				var i := int(F[5])
				if type == "eagle": i = int(floor(t * 1000 / 105 + hx)) % int(F[0])
				elif moving: i = int(floor(ph / st)) % int(F[0]); step = ph / st if pre.begins_with("nw") else -1.0
				k = pre + fd + str(i)
		elif moving and pre.begins_with("nw"): step = ph / (0.1 * eh)
		var s: Array = w.V.spr[k]
		var ds: float = s[5]; var dh0: float = s[6]; var ax: float = s[7]
		fx = o.x + cx
		var dh := dh0 * (1 + 0.022 * sin(t * 4.5)) if br else dh0
		var off := 0.21 * (1 - cos(PI * step / 2)) if step >= 0 else 0.0
		var lift := 11 + 2 * sin(t * 2.2 + hx) if type == "eagle" else 0.0
		shadow(Vector2(fx, fy - 0.3), eh * 0.62 if kind == "person" or d.fr else ds * (0.45 if type == "eagle" else 0.75))
		var fl := fixed_fl if fixed_k != "" else (br or k.begins_with("jb")) and dir < 0
		spr(k, fx - (ds - ax) if fl else fx - ax, fy - dh - off - lift, ds, dh, fl)
		tp = minf(o.y, fy - dh0 - lift)
	else:
		var k := fixed_k if fixed_k != "" else type
		if type == "dog" and fixed_k == "": k = "dog_r" + str(int(floor(t * 1000 / 115 + hx)) % 4 if moving else 0)
		var bob := absf(sin(t * 9)) * 0.8 if moving else 0.0
		shadow(Vector2(o.x + ew / 2, fy - 0.4), ew * 0.9)
		spr(k, o.x, o.y - bob, ew, ew * float(w.V.spr[k][4]) / float(w.V.spr[k][3]), (dir < 0) != k.contains("_r"))
	if d.nm != "" and w.Z >= 0.7:
		var lk: float = maxf(0.12, 9.5 * px / 7.0); var y: float = tp - 1.5 - (maxi(0, int(d.idx)) % 3) * 17 * px
		var ci := get_canvas_item()
		w.label(ci, "LiberationSans-Bold", d.role, fx, y, lk * 6, Color("e6c98a"), 2.0 / 6.0)
		w.label(ci, "LiberationSans-Bold", d.nm, fx, y - 7.6 * lk, lk * 7, Color("fff6dc"))
		draw_texture_rect(Assets.eye(), Rect2(fx - 8 * lk, y - 27.5 * lk, 16 * lk, 12 * lk), false)

func say_it(s: String, delay: float) -> void: say = s; say_d = delay; say_t = 2.6

func draw_say(c: Node2D) -> void:
	if say == "" or say_d > 0 or not visible: return
	var px: float = 1.0 / (w.SC * w.Z); var k := maxf(0.12, 10.5 * px / 7.0)
	var p := Vector2(pos.x + cx, pos.y - 14 * px - 6 - (maxi(0, int(d.idx)) % 3) * 10 * px)
	var F := "LiberationSans-Bold"; var L := [say]
	if Assets.width(F, say, 7) > 96:
		L = ["", ""]; var i := 0
		for q in say.split(" "):
			if i == 0 and Assets.width(F, (L[0] + " " + q).strip_edges(), 7) > 90: i = 1
			L[i] = (L[i] + " " + q).strip_edges()
	var bw := 0.0
	for q in L: bw = maxf(bw, Assets.width(F, q, 7))
	bw += 8; var bh := L.size() * 9 + 5.0
	c.draw_set_transform(p, 0, Vector2(k, k))
	var r := Rect2(-bw / 2, -bh - 4, bw, bh)
	c.draw_rect(r, Color(1, 0.988, 0.941, 0.97)); c.draw_rect(r, Color("5b3d1e"), false, 1.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-3, -4), Vector2(3, -4), Vector2(0, 1)]), Color(1, 0.988, 0.941, 0.97))
	c.draw_set_transform(Vector2.ZERO)
	for i in L.size(): Assets.text(c.get_canvas_item(), F, L[i], p.x, p.y + (-bh + 4 + i * 9) * k, 7 * k, Color("2b1d12"), 0, 0, Color.BLACK, 1.0, w.SC * w.Z * w.wsc)
