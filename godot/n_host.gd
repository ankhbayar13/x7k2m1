extends Control
# The sea battle on the screen: living water, up to ten ships, shots, numbers, my ships and the six orders below. nv.gd keeps the rules.
var main; var dens := 2.0; var sl := 8.0; var sr := 8.0; var sb := 6.0
var E := {}; var F: NV; var ready_ := false; var phase := "fight"; var clock := 0.0; var load_ := 0; var paid := false
var back := TextureRect.new(); var fld := Control.new(); var glow := Control.new(); var marks := Kit.new(); var top := Kit.new(); var cmd := Kit.new(); var over := Kit.new()
var pics: Texture2D; var boom: Texture2D; var fire: Texture2D; var seq := []; var shots := []; var fx := []; var dm := []; var sel: NV.Sh; var cur: NV.Sh; var order := ""; var busy := true; var line := ""; var got := {}; var text := ""; var text_t := 0.0; var shake := 0.0; var k_ := 1.0
static var fast := 1.0
const WATER := "shader_type canvas_item; void fragment() { vec4 c = texture(TEXTURE, UV); float w = smoothstep(0.05, 0.22, c.b - c.r) * smoothstep(0.12, 0.2, UV.y); vec2 o = vec2(sin(UV.y * 95.0 + TIME * 1.5) + sin(UV.y * 41.0 - TIME), cos(UV.x * 60.0 + TIME * 1.2)) * 0.0006 * w; vec3 q = texture(TEXTURE, UV + o).rgb; float g = sin(UV.x * 130.0 + TIME * 1.1 + sin(UV.y * 60.0) * 2.0) * sin(UV.y * 210.0 - TIME * 1.7); COLOR = vec4(q + w * smoothstep(0.72, 1.0, g) * vec3(0.10, 0.14, 0.15), 1.0); }"
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; clip_contents = true
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; back.stretch_mode = TextureRect.STRETCH_SCALE; var sh := Shader.new(); sh.code = WATER; var m := ShaderMaterial.new(); m.shader = sh; back.material = m
	for c in [back, fld, glow]: c.mouse_filter = MOUSE_FILTER_IGNORE; c.texture_filter = TEXTURE_FILTER_LINEAR; add_child(c)
	var a := CanvasItemMaterial.new(); a.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; glow.material = a
	for k in [marks, top, cmd, over]: add_child(k)
	fld.draw.connect(_field); glow.draw.connect(_glow); marks.paint = _marks; top.paint = _top; cmd.paint = _cmd; over.paint = _over
func open(e: Dictionary) -> void: E = e; F = E.make.call()
func relay() -> void:
	for k in [fld, glow, marks, top, cmd, over]: k.size = size
	for k in [marks, top, cmd, over]: k.dens = dens; k.queue_redraw()
	var s := maxf(size.x / 1280, size.y / 720); back.size = Vector2(1280, 720) * s; back.position = Vector2((size.x - back.size.x) / 2, -(back.size.y - size.y) * 0.42); k_ = minf(size.x / 1280, size.y / 560) * 0.62
	if F: _seats(); for u in F.all(): u.x = u.hx; u.y = u.hy
func _seats() -> void:
	if F == null: return
	var y0 := size.y * 0.36; var y1 := size.y - sb - 100
	for u: NV.Sh in F.all():
		var f: float = [0.0, 0.5, 1.0, 0.22, 0.78][u.t]; var x: float = (0.36 if u.front else 0.17) + [0.0, 0.065, 0.0, 0.01, -0.02][u.t]; u.hx = size.x * (1 - x if u.side else x); u.hy = lerpf(y0, y1, f)

# ---- every frame
var tf := -1; var tu := 0; var tx := 0; var tk := 0  # test: cost of a frame
func tick(dt: float) -> void:
	var u0 := Time.get_ticks_usec(); var k0 := Kit.spent; _tick(dt); if tf < 0: return
	var d := Time.get_ticks_usec() - u0; tu += d; tx = maxi(tx, d); tf += 1; if tf == 1: tk = k0
	if tf == 200: print("TIME tick %d us (max %d), buttons and numbers %d us, draws %d, video %d MB" % [tu / tf, tx, (Kit.spent - tk) / tf, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576]); tf = -1
func _tick(dt: float) -> void:
	clock += dt
	if not ready_:
		over.queue_redraw(); if not Assets.need(["sea/map.webp", "sea/s.webp"]) or not Assets.pack("fx"): return
		load_ += 1  # one picture in a frame
		match load_:
			2: back.texture = Assets.pic_raw("sea/map")
			3: pics = Assets.pic_raw("sea/s", true)
			4: boom = Assets.pic_raw("camp/x_shock")
			5: fire = Assets.pic_raw("camp/x_slash")
			6: ready_ = true; _turn(); for k in [top, cmd, over]: k.queue_redraw()
		return
	var a := minf(dt, 0.1) * fast
	if seq.size():
		seq[0][0] -= a; while seq.size() and seq[0][0] <= 0: var f: Callable = seq.pop_front()[1]; f.call()
	for u: NV.Sh in F.all():
		u.x = move_toward(u.x, u.hx, a * size.x * 0.45); u.hurt = maxf(0, u.hurt - a); u.go = maxf(0, u.go - a); if u.hp <= 0: u.dead += a
	for q in shots: q.t += a / 0.42
	for q in fx: q.t += a / 0.6
	for q in dm: q.t += a
	shots = shots.filter(func(q) -> bool: return q.t < 1); fx = fx.filter(func(q) -> bool: return q.t < 1); dm = dm.filter(func(q) -> bool: return q.t < 1.3); shake = maxf(0, shake - a * 3)
	if text_t > 0: text_t -= dt; if text_t <= 0: over.queue_redraw()
	fld.queue_redraw(); glow.queue_redraw(); marks.queue_redraw()
func _wait(t: float, f: Callable) -> void: seq.append([t, f])
func _show() -> void: for k in [top, cmd]: k.queue_redraw()

# ---- turns: I order every ship once, then every enemy ship acts, then the fires burn
func _turn() -> void: sel = F.next_(); cur = null; order = ""; busy = false; line = "Таны ээлж"; _show(); if sel == null: busy = true; _wait(0.5, _theirs)
func _play(a: NV.Sh, id: String, b: NV.Sh, then: Callable) -> void:
	busy = true; order = ""; a.go = 0.5; _show()
	if b: _wait(0.16, func() -> void: shots.append({a = Vector2(a.x, a.y - 60 * k_ * 1.6), b = Vector2(b.x, b.y - 70 * k_), k = id, t = 0.0})); _wait(0.42, _do.bind(a, id, b))
	else: _wait(0.25, _do.bind(a, id, b))
	_wait(0.62, _then.bind(then))
func _do(a: NV.Sh, id: String, b: NV.Sh) -> void:
	line = ("" if a.side == 0 else "Дайсны ") + F.act(a, id, b).trim_prefix(""); if b and id != "scope": fx.append({x = b.x, y = b.y - 40 * k_, t = 0.0, c = Color("ff9a3a") if id != "hook" else Color("cfe6ff"), z = 1.5 if id == "pot" else 1.1}); shake = 1.0 if id == "pot" else 0.4
	_seats(); _numbers(); _show()
func _numbers() -> void:
	for q in F.out: dm.append({x = q[0].x + randf_range(-10, 10), y = q[0].y - 190 * k_, v = q[1], k = q[2], s = q[0].side, t = 0.0}); if q[2] == 0 and q[0].hp <= 0: for i in 3: fx.append({x = q[0].x + (i - 1) * 24, y = q[0].y - 30 * k_ - i * 9, t = -0.2 * i, c = Color("ffb04a"), z = 1.7})
	F.out.clear()
func _mine(id: String, b: NV.Sh) -> void: _play(sel, id, b, _after)
func _theirs() -> void: F.theirs(); busy = true; sel = null; order = ""; line = "Дайсны ээлж"; _show(); _wait(0.35, _enemy.bind(0))
func _enemy(i: int) -> void:
	if i >= F.es.size(): _wait(0.1, _close); return
	var u := F.es[i]; if u.hp <= 0: _enemy(i + 1); return
	if u.stun: u.stun = false; line = "Дайсны %s ээлж алгаслаа" % NV.TY[u.t].n; _show(); _wait(0.5, _enemy.bind(i + 1)); return
	cur = u; var q := F.ai(u); _play(u, q[0], q[1], _enemy.bind(i + 1))
func _close() -> void:
	cur = null; var f := F.close_round(); _numbers(); if f: line = "Гал шатааж байна"; _show()
	_wait(0.7 if f else 0.05, _new)
func _then(f: Callable) -> void:
	if F.ended(): _end()
	else: f.call()
func _after() -> void:
	if F.next_(): _turn()
	else: _theirs()
func _new() -> void:
	if F.ended(): _end()
	else: F.begin(); _turn()
func _end() -> void: phase = "end"; seq.clear(); busy = true; got = E.end.call(F); for k in [top, cmd, over]: k.queue_redraw()

# ---- the sea
func _ship(u: NV.Sh) -> Array: return NV.AT[("nr%d" if u.side else "nb%d") % u.t]
func _field() -> void:
	if not ready_: return
	fld.position = Vector2(sin(clock * 47), cos(clock * 39)) * shake * 3; glow.position = fld.position; var L := F.all(); L.sort_custom(func(a, b) -> bool: return a.y < b.y)
	for u: NV.Sh in L:
		if u.dead > 1.1: continue
		var q := _ship(u); var al := clampf(1.1 - u.dead, 0, 1); var bob := sin(clock * 1.7 + u.t * 1.9 + u.side) * 2.2; var tilt := sin(clock * 1.2 + u.t * 2.3) * 0.018 + u.dead * 0.22 * (1 - 2 * u.side); var x := u.x + sin(minf(u.go, 0.5) / 0.5 * PI) * 16 * (1 - 2 * u.side)
		var p := Vector2(x, u.y + bob + u.dead * 26); var c := Color(1, 1, 1, al); if u.side: c = Color(E.col, al)
		if u.hurt > 0.12: c = Color(1.7, 0.9, 0.8, al)
		elif u.side == 0 and u.acted and F.mine and phase == "fight": c = Color(0.72, 0.75, 0.82, al)
		if u.hp > 0:
			fld.draw_set_transform(Vector2(u.x, u.y - 6), 0, Vector2(1, 0.24)); fld.draw_circle(Vector2.ZERO, q[3] * k_ * 0.5, Color(0.01, 0.06, 0.13, 0.32))
			if u == sel or u == cur: fld.draw_arc(Vector2.ZERO, q[3] * k_ * 0.56, 0, TAU, 40, Color("ffd24a") if u == sel else Color("ff6a4a"), 5)
		fld.draw_set_transform(p, tilt, Vector2(-k_ if u.side else k_, k_) * 1.0); fld.draw_texture_rect_region(pics, Rect2(-q[3] / 2.0, -q[4] + 8, q[3], q[4]), Rect2(q[1], q[2], q[3], q[4]), c)
	fld.draw_set_transform(Vector2.ZERO)
	for q in shots:
		if q.k == "hook": var p: Vector2 = q.a.lerp(q.b, q.t); fld.draw_line(q.a, p, Color("3a2a1a"), 3); fld.draw_circle(p, 6, Color("c8d0d8"))
		elif q.k == "scope": fld.draw_line(q.a, q.a.lerp(q.b, q.t), Color(1, 0.9, 0.5, 0.5), 2)
	_strip(fld, boom, fx, 104)
func _strip(c: Control, t: Texture2D, L: Array, w0: float) -> void:
	if t == null: return
	var sz := Vector2(t.get_width() / 6.0, t.get_height())
	for q in L:
		if q.t < 0: continue
		var w: float = w0 * q.z; var h := w * sz.y / sz.x; c.draw_texture_rect_region(t, Rect2(q.x - w / 2, q.y - h * 0.62, w, h), Rect2(mini(5, int(q.t * 6)) * sz.x, 0, sz.x, sz.y), q.c)
func _glow() -> void:
	if not ready_: return
	for q in shots:
		if q.k == "scope": glow.draw_arc(q.b, 34 - 14 * q.t, 0, TAU, 28, Color(1, 0.85, 0.4, 0.8), 3); continue
		if q.k == "hook": continue
		var n := 3 if q.k == "arrow" else 1
		for j in n:
			var t := clampf(q.t * 1.2 - j * 0.09, 0, 1); if t <= 0 or t >= 1: continue
			for i in 7:
				var f := maxf(0, t - i * 0.022); var p: Vector2 = q.a.lerp(q.b, f) + Vector2(j * 5 - 5, j * 7 - 7) - Vector2(0, sin(f * PI) * (46 if n == 1 else 26)); glow.draw_circle(p, (9.0 if n == 1 else 4.6) * (1 - i * 0.12), Color(1.0, 0.62 - i * 0.07, 0.18, 0.75 - i * 0.1))
	for u: NV.Sh in F.all():
		if u.hp > 0 and u.burn > 0: for i in 5: var f := fmod(clock * 1.3 + i * 0.2, 1.0); glow.draw_circle(Vector2(u.x + sin(i * 2.4 + clock * 3) * 16, u.y - 40 * k_ - f * 34), 9 * (1 - f) + 2, Color(1, 0.5 - f * 0.3, 0.12, 0.6 * (1 - f)))
func _marks(c: Kit) -> void:
	if not ready_ or phase == "end": return
	for u: NV.Sh in F.all():
		if u.hp <= 0: continue
		var w := 58.0; var x := u.x - w / 2; var y := u.y + 7; c.flat(Rect2(x - 1.5, y - 1.5, w + 3, 9), Color(0.03, 0.03, 0.05, 0.85)); c.flat(Rect2(x, y, w * u.hp / u.mx, 6), Color("d8452f") if u.side else Color("3f94ea"))
		var n := 0; for q in [[u.sh, "ni3"], [u.burn > 0, "ni1"], [u.stun, "ni2"], [u.mark > 0, "ni5"]]: if q[0]: c.im(q[1], Rect2(x + n * 19, y + 9, 17, 16)); n += 1
		if order and u.side == 1 and F.valid(sel, order, u): c.tx(Kit.B9, "▼", u.x, u.y - 175 * k_ - 5 * absf(sin(clock * 5)), 22, Color("ff5a3a"), 0)
	for q in dm: var col := Color("8dff8a") if q.k else Color("ff8a78") if q.s == 0 else Color.WHITE; col.a = clampf((1.3 - q.t) * 2.5, 0, 1); c.tx(Kit.B9, ("+%d" if q.k else "%d") % q.v, q.x, q.y - q.t * 30, 21 * (1 + maxf(0, 0.12 - q.t) * 5), col, 0)

# ---- buttons and numbers
func _pwr(s: int) -> float:
	var a := 0.0; var b := 0.0
	for u in F.side(s): a += u.hp; b += u.mx
	return a / maxf(1, b)
func _top(c: Kit) -> void:
	if not ready_: return
	var x := size.x / 2; c.btn(Rect2(sl, 6, 40, 34), "‹", _quit, 1, 24); c.btn(Rect2(size.x - sr - 44, 6, 44, 34), "×%d" % int(fast), _speed, 1, 17)
	for i in 2:
		var w := 200.0; var r := Rect2(x - 44 - w if i == 0 else x + 44, 5, w, 40); c.panel(r, 11); var nm: String = "Миний флот" if i == 0 else E.name
		c.tx(Kit.B7, nm, r.position.x + 13, r.position.y + 13, c.fpx(Kit.B7, nm, 11.5, w - 70), Kit.SM); c.tx(Kit.B9, "%d%%" % ceili(_pwr(i) * 100), r.end.x - 13, r.position.y + 13, 13, Kit.CRM, 1); c.bar(Rect2(r.position.x + 13, r.position.y + 25, w - 26, 6), _pwr(i), Color("4f9be8") if i == 0 else Color("d8452f"))
	c.panel(Rect2(x - 42, 3, 84, 44), 11); c.tx(Kit.B7, "Тойрог", x, 16, 11, Kit.SM, 0); c.tx(Kit.B9, str(F.round_), x, 32, 17, Kit.GLD, 0)
	if line: var w := c.tw(Kit.B7, line, 14) + 34; var r := Rect2(x - w / 2, 53, w, 26); c.box(r, Color(0.03, 0.05, 0.09, 0.72), 0, Color.WHITE, 13); c.tx(Kit.B7, line, x, 66, 14, Kit.CRM, 0, false)
func _cmd(c: Kit) -> void:
	if not ready_ or phase == "end": return
	var y := size.y - sb - 70; c.flat(Rect2(0, y - 6, size.x, size.y - y + 6), Color(0.03, 0.05, 0.1, 0.55))
	for i in F.ps.size():
		var u := F.ps[i]; var r := Rect2(sl + i * 60, y, 56, 66); var on_ := u == sel; var dn := c.hit(r, _pick.bind(u)); c.tile(r, 2.2 if on_ else 1.0, Color("ffd24a") if on_ or dn else Color("c99a4a88")); c.fit("nb%d" % u.t, Rect2(r.position + Vector2(4, 4), Vector2(48, 38)), Color(0.35, 0.35, 0.35) if u.hp <= 0 else Color(0.6, 0.62, 0.68) if u.acted else Color.WHITE)
		c.tx(Kit.B7, "%d" % ceili(u.hp), r.get_center().x, r.end.y - 17, 11, Kit.CRM, 0); c.flat(Rect2(r.position.x + 5, r.end.y - 9, 46, 5), Color("0a1420")); c.flat(Rect2(r.position.x + 5, r.end.y - 9, 46 * u.hp / u.mx, 5), Color("4f9be8"))
	for i in 6:
		var A: Dictionary = NV.ACT[i]; var r := Rect2(size.x - sr - (6 - i) * 62, y, 58, 66); var ok := not busy and F.usable(sel, A.id); var on_: bool = order == A.id; var dn := c.hit(r, _act.bind(A)); c.tile(r, 2.2 if on_ else 1.0, Color("ffd24a") if on_ or dn else Color("c99a4a88")); c.fit("ni%d" % i, Rect2(r.position + Vector2(5, 3), Vector2(48, 44)), Color.WHITE if ok else Color(0.38, 0.38, 0.42))
		c.tx(Kit.B7, A.n, r.get_center().x, r.end.y - 10, c.fpx(Kit.B7, A.n, 11, 54), Kit.CRM if ok else Kit.SM, 0); var w: int = sel.cd.get(A.id, 0) if sel else 0; if w: c.tx(Kit.B9, str(w), r.get_center().x, r.position.y + 25, 24, Color.WHITE, 0)
	var x0 := sl + F.ps.size() * 60 + 4; var x1 := size.x - sr - 6 * 62 - 6; if x1 - x0 > 58: c.btn(Rect2(x0, y + 12, x1 - x0, 42), "Дуусгах", _skip, 1, 15, "", busy)
	if not busy and sel: var s := "%s: %s" % [NV.TY[sel.t].n, "үйлдэл сонго"] if order == "" else "%s: дайсан дээр дар" % NV.tell(order); c.tx(Kit.B7, s, size.x - sr - 186, y - 17, 13, Kit.GLD, 0)
func _speed() -> void: fast = 1.0 if fast >= 3 else fast + 1; top.queue_redraw()
func _pay() -> bool:
	if not paid: paid = E.pay.call()
	return paid
func _pick(u: NV.Sh) -> void:
	if busy or u.hp <= 0: return
	if u.acted: news("Энэ хөлөг ээлжээ дуусгасан"); return
	sel = u; order = ""; cmd.queue_redraw()
func _act(A: Dictionary) -> void:
	if busy or sel == null: return
	if not F.usable(sel, A.id): news("%d тойргийн дараа" % sel.cd[A.id] if sel.cd.get(A.id, 0) > 0 else "Зөвхөн урд мөрөөс"); return
	if A.tg:
		order = "" if order == A.id else A.id; cmd.queue_redraw(); var L := F.live(1).filter(func(u) -> bool: return F.valid(sel, order, u)); if order and L.size() == 1 and _pay(): _mine(order, L[0])
	elif _pay(): _mine(A.id, null)
func _skip() -> void: if not busy and _pay(): _theirs()
func _tap(p: Vector2) -> void:
	if busy or phase != "fight": return
	var b: NV.Sh = null; var d := 66.0
	for u in F.live(0) + F.live(1): var q := p.distance_to(Vector2(u.x, u.y - 75 * k_)); if q < d: d = q; b = u
	if b == null: return
	if b.side == 0: _pick(b); return
	var id := order if order else "arrow"  # a tap on an enemy without an order is a shot
	if not F.valid(sel, id, b): news("Урд мөрийн хөлөг хаасан" if sel.front else "Энэ хөлөг ар мөрөнд байна"); return
	if _pay(): _mine(id, b)
func news(s: String) -> void: text = s; text_t = 1.8; over.queue_redraw()
func _quit() -> void:
	if phase == "fight" and paid and text != "Дахин дарж гар": news("Дахин дарж гар"); return
	var m = main; m.end_war()
	if E.from == "camp": m._camp("st", E.c, {ci = E.c, s = E.s, h = false, win = F != null and F.won and got.has("n"), first = got.get("first", false), n = got.get("n", 0), o = got.get("o", 0)})
	else: m.win.open(E.from)
func _again() -> void:
	if E.c < 0: NV.drill(main); return
	if not F.won: NV.start(main, E.c, E.s, E.from)
	elif E.s + 1 < CP.ns(E.c): NV.start(main, E.c, E.s + 1, E.from)
	else: _quit()
func _over(c: Kit) -> void:
	if not ready_: c.flat(Rect2(Vector2.ZERO, size), Color("071422")); c.tx(Kit.TI, E.name, size.x / 2, size.y / 2 - 26, 28, Kit.GLD, 0); c.tx(Kit.B7, E.sub, size.x / 2, size.y / 2 + 4, 15, Kit.SM, 0); c.bar(Rect2(size.x / 2 - 130, size.y / 2 + 30, 260, 9), load_ / 6.0); return
	if text_t > 0: var w := c.tw(Kit.B7, text, 14) + 34; c.box(Rect2((size.x - w) / 2, 88, w, 28), Color(0.03, 0.03, 0.05, 0.85), 0, Color.WHITE, 14); c.tx(Kit.B7, text, size.x / 2, 102, 14, Kit.CRM, 0, false)
	if phase == "end": _result(c)
func _result(c: Kit) -> void:
	c.hit(Rect2(Vector2.ZERO, size), Callable()); c.flat(Rect2(Vector2.ZERO, size), Color(0.01, 0.03, 0.06, 0.6)); var r := Rect2(size.x / 2 - 235, size.y / 2 - 158, 470, 316); c.panel(r, 24); var x := size.x / 2; var y := r.position.y; var L := F.ps; var P: Array = got.get("prize", []); var mx := 1.0; for u in L: mx = maxf(mx, u.dd)
	c.tx(Kit.TI, "Ялалт" if F.won else "Ялагдал", x, y + 36, 32, Kit.GLD if F.won else Kit.RED, 0)
	if got.has("n"): for i in 3: var z := 36.0 if i == 1 else 30.0; c.im("st1" if i < got.n else "st0", Rect2(x - 58 + i * 40 - (3 if i == 1 else 0), y + 60 - (4 if i == 1 else 0), z, z))
	else: c.tx(Kit.B7, E.name + " · " + E.sub, x, y + 72, 14, Kit.SM, 0)
	for i in L.size():
		var u := L[i]; var q := Rect2(x - L.size() * 41 + i * 82 + 3, y + 104, 76, 86); c.tile(q, 1.6 if u.dd == mx else 1.0, Color("ffd24a") if u.dd == mx else Color("c99a4a66")); c.fit("nb%d" % u.t, Rect2(q.position + Vector2(8, 6), Vector2(60, 48)), Color.WHITE if u.hp > 0 else Color(0.35, 0.35, 0.38)); c.tx(Kit.B9, str(int(u.dd)), q.get_center().x, q.position.y + 64, 13, Kit.GLD, 0); c.bar(Rect2(q.position.x + 8, q.end.y - 11, 60, 4), u.dd / mx, Color("e8a02a"))
	var w := 0.0; for p in P: w += c.tw(Kit.B9, "+" + GS.f(p[1]), 17) + 48
	var X := x - w / 2 + 8
	for p in P: var s := "+" + GS.f(p[1]); X += c.ich("i_" + p[0], X, y + 210, 26) + 5; c.tx(Kit.B9, s, X, y + 211, 17, Kit.GRN); X += c.tw(Kit.B9, s, 17) + 16
	var nt: String = got.get("note", ""); if nt == "" and not F.won: nt = "Зогсоол, хөлгөө сайжруул"
	if nt: c.tx(Kit.B7, nt, x, y + 236, 14, Kit.CRM, 0)
	if E.from == "camp": c.btn(Rect2(x - 100, r.end.y - 62, 200, 46), "Үргэлжлүүлэх", _quit, 0, 18); return
	c.btn(Rect2(x - 196, r.end.y - 62, 188, 46), "Буцах", _quit, 1, 17); c.btn(Rect2(x + 8, r.end.y - 62, 188, 46), "Дахин" if not F.won or E.c < 0 else "Дараагийн үе" if E.s + 1 < CP.ns(E.c) else "Үргэлжлүүлэх", _again, 0, 17)

# ---- fingers
var fin := -1; var kit = null; var hitn := -1; var t0 := Vector2.ZERO; var mv := false
func touch(i: int, p: Vector2, down: bool) -> void:
	if not ready_: return
	if down:
		if fin >= 0: return
		fin = i; t0 = p; mv = false; kit = null
		for k: Kit in [over, top, cmd]: var a := k.at(p); if a >= 0: kit = k; hitn = a; k.down = a; k.queue_redraw(); break
		return
	if i != fin: return
	fin = -1
	if kit:
		var k: Kit = kit; kit = null; k.down = -1; k.queue_redraw(); if not mv and hitn < k.hits.size() and k.hits[hitn][0].grow(12).has_point(p) and k.hits[hitn][1].is_valid(): k.hits[hitn][1].call()
	elif not mv: _tap(p)
func drag(i: int, p: Vector2) -> void: if i == fin and t0.distance_to(p) > 12: mv = true
func wheel(_f: float) -> void: pass
func test(s: String) -> void:
	var a := s.split(",")
	match a[0]:
		"act": _act(NV.ACT[int(a[1])])
		"hit": _mine(a[1], F.live(1)[int(a[2])])
		"run":
			for i in int(float(a[1]) * 20):
				if phase == "end": break
				_tick(0.05); if not busy and sel: var q := F.ai(sel); paid = true; _mine(q[0], q[1])
		"time": tf = 0; tu = 0; tx = 0
