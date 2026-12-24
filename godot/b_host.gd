extends Control
# The battle inside the app: the 3D picture, the buttons over it, the fingers. main.gd gives it the whole screen while it is open.
var main; var dens := 2.0; var sl := 8.0; var sr := 8.0; var sb := 6.0
var B: Node3D; var done: Callable; var prize: Callable; var got := {}; var cfg := {}
var vp := SubViewport.new(); var pic := TextureRect.new(); var marks := Kit.new(); var top := Kit.new(); var cmd := Kit.new(); var msg := Kit.new(); var load_pic := Kit.new()
var ready_ := false; var step := 0; var text := ""; var text_t := 0.0; var tac := false; var leave_t := 0.0; var ended := false; var shown := 0.0
var key_top := ""; var key_cmd := ""; var slow_t := 0.0

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_2X; vp.positional_shadow_atlas_size = 0; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp)
	pic.texture = vp.get_texture(); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.mouse_filter = MOUSE_FILTER_IGNORE; pic.texture_filter = TEXTURE_FILTER_LINEAR; add_child(pic)
	for k in [marks, top, cmd, msg, load_pic]: add_child(k)
	marks.paint = _marks; top.paint = _top; cmd.paint = _cmd; msg.paint = _msg; load_pic.paint = _load

func open(c: Dictionary, cb: Callable) -> void:
	cfg = c; done = cb; WG.open()
	B = load("res://b_main.gd").new(); B.host = self; vp.add_child(B); B.start(c)
func relay() -> void:
	pic.size = size
	for k in [marks, top, cmd, msg, load_pic]: k.size = size; k.dens = dens; k.queue_redraw()
	_scale()

# ---- picture sharpness: starts at 2 dots for each css px and gives way when the phone cannot keep up
const SHARP := [2.0, 1.6, 1.3, 1.0]; const GRASS := [1.0, 0.75, 0.5, 0.3]; const FAR := [1.0, 0.85, 0.7, 0.55]
var q := 0; var qn := 0; var qt := 0.0; var qlast := 0.0; var qstop := false
func _scale() -> void:
	var s := minf(dens, SHARP[q]) if not main or main.shot == "" else dens
	vp.size = Vector2i((size * s).round())
	if B: B.grass_k = GRASS[q]; B.grass_now = -1.0; B.far_k = FAR[q]
func _watch(dt: float) -> void:
	if qstop or shown < 2.0: return
	qn += 1; qt += dt
	if qt < 1.5: return
	var a := qt / qn; qn = 0; qt = 0.0
	if a < 0.0186: qlast = 0.0; return
	if qlast > 0.0 and a > qlast * 0.94: qstop = true; q = maxi(0, q - 1); _scale(); return  # it did not help: something else is slow
	if q < 3: qlast = a; q += 1; _scale()
	else: qstop = true

func tick(dt: float) -> void:
	if not ready_: _building(); return
	shown += dt; B.frame(dt); _watch(dt)
	if tf > 0: tf -= 1; if tf == 8: tf0 = Time.get_ticks_usec()
	if tf == 0: tf = -1; print("TIME new picture ms %.0f draws %d tris %dK video %d MB" % [(Time.get_ticks_usec() - tf0) / 8000.0, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576])
	marks.queue_redraw()
	if text_t > 0: text_t -= dt; if text_t <= 0: msg.queue_redraw()
	if leave_t > 0: leave_t -= dt; if leave_t <= 0: top.queue_redraw()
	slow_t -= dt
	if slow_t <= 0.0:
		slow_t = 0.25; var a := _key_top(); if a != key_top: key_top = a; top.queue_redraw()
		a = _key_cmd(); if a != key_cmd: key_cmd = a; cmd.queue_redraw()

func _building() -> void:
	if not Assets.pack("fight") or not Assets.ask("war/grain.webp"): load_pic.queue_redraw(); return
	step += 1
	if step < 4: return
	if step < 100:
		if B.build(step - 4): B.bake_start(); step = 100
		load_pic.queue_redraw()
	elif step == 103:
		B.bake_end(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		# everything is drawn once behind the loading picture, so that nothing has to be prepared during the fight
		var p: Vector3 = B.pivot
		for c in 6: B._puffs(p, 1, 0.1, 0.1, 0.3, 0.1, 0.2, c)
		var foes: Array = B._alive(1); var mine: Array = B._alive(0)
		if foes.size() and mine.size(): B._spawn_arrow(mine[0], foes[0])
		if B.bits.size(): B._fling(0, p, Vector3.UP); B._fling(1, p, Vector3.UP)
		B._flash(Vector2(p.x, p.z), Color.WHITE); var n = B._stone_node(); n.position = p; B.stones.append(n)
	elif step > 103: B.frame(0.016)
	if step >= 108:
		for n in B.stones: n.visible = false
		ready_ = true; load_pic.visible = false; Assets.fit_now(["win/war_b"]); top.queue_redraw(); cmd.queue_redraw()
		say("Цэргээ сонгоод газар эсвэл дайсан дээр дар")

func say(s: String) -> void: text = s; text_t = 2.4; msg.queue_redraw()
func finished() -> void: ended = true; if_prize(); top.queue_redraw(); cmd.queue_redraw(); msg.queue_redraw()

# ---- drawing
func _load(c: Kit) -> void:
	c.flat(Rect2(Vector2.ZERO, size), Color("120a05")); var S := c.dim("bg_bload"); var k := maxf(size.x / S.x, size.y / S.y)
	c.im("bg_bload", Rect2((size - S * k) / 2, S * k)); c.flat(Rect2(0, size.y - 86, size.x, 86), Color(0.05, 0.02, 0.01, 0.55))
	c.tx(Kit.TI, "Тулаанд бэлдэж байна", size.x / 2, size.y - 60, 22, Kit.GLD, 0); c.bar(Rect2(size.x / 2 - 150, size.y - 36, 300, 9), clampf((step - 3) / 10.0, 0.03, 1.0))
const KN := {inf = "Явган", cav = "Морьт", arch = "Харваач", heavy = "Хүнд"}
func _n(side: int, k: String) -> int: return int(ceil(B._sum(side, k) / B.sim_scale))
func _key_top() -> String:
	var tl := int(ceil(B.time_left)); var s := "%d %d %d %.2f" % [tl, _pow(0), _pow(1), B.hq_hp / B.hq_max]
	for k in KN: s += " %d" % _n(1, k)
	return s + B.goal_name
func _pow(i: int) -> int: return int(B.init_power[i] * B._weight(i) / maxf(B.init_weight[i], 1.0))
func _top(c: Kit) -> void:
	if not ready_: return
	var x := size.x / 2
	# the two armies and the clock
	for i in 2:
		var w := 190.0; var r := Rect2(x - 38 - w if i == 0 else x + 38, 5, w, 40); c.panel(r, 11); var f := clampf(B._weight(i) / maxf(B.init_weight[i], 1.0), 0, 1)
		c.tx(Kit.B7, "Миний цэрэг" if i == 0 else B.enemy_name, r.position.x + 12, r.position.y + 13, c.fpx(Kit.B7, B.enemy_name, 11, w - 76), Kit.SM); c.tx(Kit.B9, GS.f(_pow(i)), r.end.x - 12, r.position.y + 13, 13, Kit.CRM, 1)
		c.bar(Rect2(r.position.x + 12, r.position.y + 25, w - 24, 6), f, Color("4f9be8") if i == 0 else Color("d8452f"))
	var tl := int(ceil(B.time_left)); c.panel(Rect2(x - 37, 3, 74, 44), 11); c.tx(Kit.B9, "%d:%02d" % [tl / 60, tl % 60], x, 25, 19, Kit.GLD if tl > 30 else Kit.RED, 0)
	# what is left of the enemy
	var E := []
	for k in ["inf", "heavy", "cav", "arch"]:
		if B.init_counts.get(B._key(1, k), 0.0) > 0: E.append([k, _n(1, k)])
	var r := Rect2(size.x - sr - 104, 5, 104, 12 + E.size() * 19); c.panel(r, 11)
	for i in E.size():
		var y := r.position.y + 15.5 + i * 19; c.im("o_th_%s" % {inf = "f1", heavy = "c6", cav = "c2", arch = "a1"}[E[i][0]], Rect2(r.position.x + 11, y - 8.5, 17, 17)); c.tx(Kit.B8, GS.f(E[i][1]), r.end.x - 12, y, 13, Kit.CRM if E[i][1] else Kit.SM, 1)
	if B.siege and not ended: c.tx(Kit.B7, B.goal_name, x, 57, 12, Kit.GLD, 0)
	# leave
	c.im("h_back", Rect2(sl, 3, 44, 44)); c.hit(Rect2(0, 0, sl + 54, 54), _leave)
	if leave_t > 0: c.btn(Rect2(sl + 48, 8, 118, 34), "Гарах уу?", _leave, 1, 14)
	if ended: _result(c)
func _leave() -> void:
	if ended: _go(); return
	if leave_t > 0: B.over = true; B.why_end = "Гарсан"; _go(true); return
	leave_t = 2.5; top.queue_redraw()
func if_prize() -> void: if prize.is_valid() and got.is_empty(): got = prize.call(B.result())
func _go(left := false) -> void: var r: Dictionary = B.result(); r.left = left; if_prize(); r.merge(got); main.end_war(); if done.is_valid(): done.call(r)

func _key_cmd() -> String:
	var s := "%s %d %s %s" % [B.sel_kind, B.sel_size, B.ram_sel, tac]
	for k in ["inf", "cav", "arch"]: s += " %d" % _n(0, k)
	for i in B.skills: s += " %d" % int(ceil(i.c))
	if B.ram.size(): s += " %.1f %s" % [B.ram.hp / maxf(B.ram_hp, 1), B.ram.alive]
	return s
func _cmd(c: Kit) -> void:
	if not ready_ or ended: return
	var yb := size.y - sb
	# orders, left
	var x := sl
	for o in [["b_att", "Дайр", "attack"], ["b_hold", "Зогс", "hold"], ["b_back", "Ухар", "retreat"], ["b_flag", "Дага", "follow"], ["b_horn", "Цугла", ""]]:
		var r := Rect2(x, yb - 58, 52, 58); var f: Callable = B.recall if o[2] == "" else B.order.bind(o[2]); var d := c.hit(r, _then(f))
		c.box(r, Color("1a0d06cc") if not d else Color("5a3414dd"), 1.5, Color("c99a4a"), 9); c.fit(o[0], Rect2(x + 7, yb - 56, 38, 37)); c.tx(Kit.B8, o[1], x + 26, yb - 10, 12, Kit.CRM, 0); x += 56
	# tactics open upwards
	var tr := Rect2(sl, yb - 98, 108, 34); var dn := c.hit(tr, _tac); c.box(tr, Color("5a3414dd") if dn or tac else Color("1a0d06cc"), 1.5, Color("c99a4a"), 9); c.tx(Kit.B8, "Тактик", tr.get_center().x, tr.get_center().y, 14, Kit.GLD, 0)
	if tac:
		var y := yb - 102.0
		for t in [["shield", "Хамгаалалт"], ["wedge", "Шаантаг"], ["feign", "Хуурамч ухралт"], ["flank", "Жигүүр"], ["encircle", "Бүслэх"]]:
			y -= 33; var r := Rect2(sl, y, 136, 30); var d := c.hit(r, _pick_tac.bind(t[0])); c.box(r, Color("5a3414ee") if d else Color("1a0d06dd"), 1.0, Color("c99a4aaa"), 8); c.tx(Kit.B8, t[1], sl + 14, y + 15, 13, Kit.CRM)
	# who gets the orders, right: tap a kind to choose it, tap again for everybody
	x = size.x - sr; var K := [["inf", "o_th_f3"], ["cav", "o_th_c3"], ["arch", "o_th_a3"]]
	for i in 3:
		var k: String = K[i][0]; var on: bool = B.sel_kind == k and not B.ram_sel; var n := _n(0, k); var st: float = B.init_counts.get(B._key(0, k), 0.0) / B.sim_scale
		var r := Rect2(x - 66, yb - 74, 66, 74); var d := c.hit(r, _then(B.pick_kind.bind(k))); c.box(r, Color("4a5a18e0") if on else Color("5a3414dd") if d else Color("1a0d06cc"), 2.5 if on else 1.5, Color("ffe08a") if on else Color("c99a4a"), 10)
		c.im(K[i][1], Rect2(x - 55, yb - 71, 44, 44), Color.WHITE if n > 0 else Color(0.4, 0.4, 0.4)); c.tx(Kit.B9, GS.N(n), x - 33, yb - 19, 13, Kit.CRM, 0); c.bar(Rect2(x - 58, yb - 9, 50, 3.5), n / maxf(st, 1), Color("7fc04a")); x -= 70
	if B.siege:
		var r := Rect2(x - 58, yb - 74, 58, 74); var al: bool = B.ram.alive; var d := c.hit(r, _then(B.pick_ram)); c.box(r, Color("4a5a18e0") if B.ram_sel else Color("5a3414dd") if d else Color("1a0d06cc"), 2.5 if B.ram_sel else 1.5, Color("ffe08a") if B.ram_sel else Color("c99a4a"), 10)
		c.fit("b_ram", Rect2(x - 52, yb - 70, 46, 42), Color.WHITE if al else Color(0.4, 0.4, 0.4)); c.tx(Kit.B8, "Хуц", x - 29, yb - 19, 12, Kit.CRM, 0); c.bar(Rect2(x - 50, yb - 9, 42, 3.5), B.ram.hp / maxf(B.ram_hp, 1), Color("4f9be8")); x -= 62
	# how many of them
	x = size.x - sr
	for s in [[1000, "1000"], [100, "100"], [10, "10"], [0, "Бүгд"]]:
		var w := 50.0; var r := Rect2(x - w, yb - 106, w, 28); var on: bool = B.sel_size == s[0]; var d := c.hit(r, _then(B.pick_size.bind(s[0]))); c.box(r, Color("8a5f16ee") if on else Color("5a3414dd") if d else Color("1a0d06cc"), 1.5, Color("ffe08a") if on else Color("c99a4a88"), 8); c.tx(Kit.B8, s[1], r.get_center().x, r.get_center().y, 13, Color.WHITE if on else Kit.CRM, 0); x -= w + 4
	# the hero's skills
	for i in B.skills.size():
		var s: Dictionary = B.skills[i]; var p := Vector2(size.x - sr - 30 - i * 64, yb - 140); var d := c.hit(Rect2(p - Vector2(30, 30), Vector2(60, 60)), _then(B.cast.bind(i))); c.dot(p, 27, Color("c99a4a")); c.im("k_" + s.k, Rect2(p - Vector2(25, 25), Vector2(50, 50)), Color(0.35, 0.35, 0.35) if s.c > 0 else Color(1.2, 1.2, 1.2) if d else Color.WHITE)
		if s.c > 0: c.tx(Kit.B9, str(int(ceil(s.c))), p.x, p.y, 20, Color.WHITE, 0)
	# closer, farther
	var z := Rect2(size.x - sr - 40, yb - 212, 40, 34); var zd := c.hit(z.grow(6), _then(B.next_view)); c.box(z, Color("5a3414dd") if zd else Color("1a0d06cc"), 1.5, Color("c99a4a"), 9); c.tx(Kit.B9, "±", z.get_center().x, z.get_center().y, 20, Kit.GLD, 0)
func _then(f: Callable) -> Callable: return func() -> void: f.call(); key_cmd = ""; slow_t = 0.0
func _tac() -> void: tac = not tac; cmd.queue_redraw()
func _pick_tac(t: String) -> void: tac = false; B.tactic(t); cmd.queue_redraw()

func _msg(c: Kit) -> void:
	if not ready_ or ended: return
	if text_t > 0: var w := minf(size.x - 40, c.tw(Kit.B7, text, 14) + 34); var r := Rect2((size.x - w) / 2, 66, w, 28); c.box(r, Color(0.05, 0.025, 0.01, 0.72), 0, Color.WHITE, 14); c.tx(Kit.B7, text, size.x / 2, 80, 14, Kit.CRM, 0, false)

# small bars that follow things on the field
func _marks(c: Kit) -> void:
	if not ready_ or ended: return
	var s := pic.size / Vector2(vp.size); var st: float = B.stage_t
	if not B.hero_dead: _bar(c, s, B.hero_now, 5.8, B.hero_hp / B.hero_max, Color("ffc02e"), B.hero_name)
	for q in B.catapults: if q.hp > 0 and q.hp < q.max * 0.995: _bar(c, s, q.node.position, 5.5, q.hp / q.max, Color("5cc25a"))
	if B.ram.size() and B.ram.alive: _bar(c, s, B.ram.node.position, 5.0, B.ram.hp / maxf(B.ram_hp, 1), Color("4f9be8"))
	if B.siege and not B.walls[1].broken: var g: Dictionary = B.walls[1]; if g.hp < g.max * 0.999: _bar(c, s, Vector3(g.mid.x, 0, g.mid.y), B.wall_h + 4, g.hp / g.max, Color("d9823a"), "Хаалга")
	if B.hq_hp > 0 and (B.hq_hp < B.hq_max * 0.999 or not B.siege): _bar(c, s, Vector3(B.ENEMY_HOME.x, 0, B.ENEMY_HOME.y), 17.0 if B.siege else 9.0, B.hq_hp / B.hq_max, Color("d8452f"), "Ордон" if B.siege else "Штаб")
	if st > 0 and B.stage_name: var a := clampf(st / 0.8, 0, 1); c.tx(Kit.TI, B.stage_name, size.x / 2, size.y * 0.36, 30, Color(1, 0.84, 0.45, a), 0, a > 0.95)
func _bar(c: Kit, s: Vector2, p: Vector3, up: float, f: float, col: Color, nm := "") -> void:
	p.y = B.terr.h(p.x, p.z) + up
	if B.cam.is_position_behind(p): return
	var q: Vector2 = B.cam.unproject_position(p) * s
	if q.x < -40 or q.y < 50 or q.x > size.x + 40 or q.y > size.y: return
	var r := Rect2((q - Vector2(24, 3)).round(), Vector2(48, 5)); c.flat(r.grow(1.2), Color(0.08, 0.04, 0.02, 0.85)); c.flat(Rect2(r.position, Vector2(48 * clampf(f, 0, 1), 5)), col)
	if nm: c.tx(Kit.B7, nm, r.get_center().x, r.position.y - 9, 11, Color("fff1cf"), 0)

func _result(c: Kit) -> void:
	var P: Array = got.get("prize", []); var hh := 276 + (54 if P.size() else 0)
	c.hit(Rect2(Vector2.ZERO, size), Callable()); c.flat(Rect2(Vector2.ZERO, size), Color(0.03, 0.015, 0.0, 0.6)); var r := Rect2(size.x / 2 - 215, size.y / 2 - hh / 2.0, 430, hh); c.panel(r, 24); var x := size.x / 2; var y := r.position.y
	c.tx(Kit.TI, "Ялалт" if B.won else "Ялагдал", x, y + 40, 34, Kit.GLD if B.won else Kit.RED, 0); c.tx(Kit.B7, B.why_end.replace("ШТАБ", "штаб"), x, y + 72, 14, Kit.SM, 0)
	var L := []
	for k in ["inf", "cav", "arch"]: if B.init_counts.get(B._key(0, k), 0.0) / B.sim_scale >= 1: L.append(k)
	for i in L.size():
		var k: String = L[i]; var st := int(B.init_counts[B._key(0, k)] / B.sim_scale); var lost: int = got.lost.get(k, 0) if got.has("lost") else st - _n(0, k)
		var t := Rect2(x - L.size() * 64 + 3 + i * 128, y + 92, 122, 104); c.tile(t); c.im("o_th_%s3" % {inf = "f", cav = "c", arch = "a"}[k], Rect2(t.get_center().x - 24, t.position.y + 8, 48, 48))
		c.tx(Kit.B9, GS.f(st - lost), t.get_center().x, t.position.y + 69, 17, Kit.CRM, 0); c.tx(Kit.B7, "−" + GS.f(lost) if lost > 0 else "Бүгд амьд", t.get_center().x, t.position.y + 88, 12, Kit.RED if lost > 0 else Kit.GRN, 0)
	var w := 0.0
	for p in P: w += c.tw(Kit.B9, "+" + GS.f(p[1]), 18) + 52
	var q := x - w / 2 + 8
	for p in P: var s := "+" + GS.f(p[1]); var iw_ := c.ich("i_" + p[0], q, y + 222, 28); c.tx(Kit.B9, s, q + iw_ + 4, y + 223, 18, Kit.GRN); q += c.tw(Kit.B9, s, 18) + 24 + iw_
	c.btn(Rect2(x - 95, r.end.y - 66, 190, 46), "Үргэлжлүүлэх", _go, 0, 18)

# ---- fingers: one moves the view, two make it closer; a short tap gives an order
var F := {}; var kit: Kit = null; var hitn := -1; var t0 := Vector2.ZERO; var tt := 0; var moved := false; var pd := 0.0; var pm := Vector2.ZERO
func touch(i: int, p: Vector2, down: bool) -> void:
	if not ready_: return
	if down:
		if F.is_empty():
			kit = null
			for k: Kit in [top, cmd]:
				var a := k.at(p); if a >= 0: kit = k; hitn = a; k.down = a; k.queue_redraw(); break
			t0 = p; tt = Time.get_ticks_msec(); moved = false
		F[i] = p
		if F.size() == 2: var v := F.values(); pd = v[0].distance_to(v[1]); pm = (v[0] + v[1]) / 2; moved = true
		return
	if not F.has(i): return
	F.erase(i)
	if F.size() == 1: pd = 0.0
	if not F.is_empty(): return
	if kit:
		var k := kit; kit = null; k.down = -1; k.queue_redraw()
		if hitn < k.hits.size() and k.hits[hitn][0].grow(12).has_point(p) and k.hits[hitn][1].is_valid(): k.hits[hitn][1].call()
	elif not moved and not ended and Time.get_ticks_msec() - tt < 500:
		var s := Vector2(vp.size) / pic.size; tac = false; B.tap(B.cam.project_ray_origin(p * s), B.cam.project_ray_normal(p * s)); slow_t = 0.0
func drag(i: int, p: Vector2) -> void:
	if not F.has(i): return
	var o: Vector2 = F[i]; F[i] = p
	if kit or ended: return
	var u := 1280.0 / size.x  # the camera was tuned for a picture 1280 wide
	if F.size() == 1:
		if not moved and t0.distance_to(p) > 9: moved = true
		if moved and pd == 0.0: B.pan((p - o) * u)
	elif F.size() == 2:
		var v := F.values(); var d: float = maxf(1.0, v[0].distance_to(v[1])); var m: Vector2 = (v[0] + v[1]) / 2
		if pd > 0: B.zoom(pd / d); B.pan((m - pm) * u)
		pd = d; pm = m
func wheel(f: float) -> void: if ready_: B.zoom(f)
# --do=war:... (tests): run seconds quickly, look somewhere
func test(s: String) -> void:
	var a := s.split(",")
	match a[0]:
		"run": for i in int(float(a[1]) * 30): B.frame(1.0 / 30)
		"go": B.charge_all()
		"look": B.cam_follow = ""; B.t_pivot = Vector3(float(a[1]), 0, float(a[2])); B.t_dist = float(a[3]); for i in 40: B._update_camera(0.05)
		"fight":
			for r in B.regs: if r.side == 0 and r.n_eng > 0: B.t_pivot = Vector3(r.pos.x, 0, r.pos.y); B.t_dist = float(a[1]); break
			for i in 40: B._update_camera(0.05)
		"time": tf = 10
		"end": B._finish(true, "Дайсны ШТАБ унав!")
var tf := -1; var tf0 := 0
