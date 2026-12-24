extends Control
# The world map inside the app: the 3D picture, name plates, small map, marches, the card of the chosen place, the fingers.
var main; var dens := 2.0; var sl := 8.0; var sr := 8.0; var sb := 6.0; var ready_ := false; var V: Node3D
var vp := SubViewport.new(); var pic := TextureRect.new(); var plates := Control.new(); var top := Kit.new(); var mini := Kit.new(); var mbox := Kit.new(); var card := Kit.new(); var load_pic := Kit.new(); var msg := Kit.new()
var sel = null; var text := ""; var text_t := 0.0; var sec := 0.0; var shown := 0.0; var mz := 0.0; var key_top := ""; const MS := Vector2(190, 111.5)
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_2X; vp.positional_shadow_atlas_size = 0; vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(vp)
	pic.texture = vp.get_texture(); pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; pic.mouse_filter = MOUSE_FILTER_IGNORE; pic.texture_filter = TEXTURE_FILTER_LINEAR; add_child(pic); plates.mouse_filter = MOUSE_FILTER_IGNORE; add_child(plates)
	for k in [mini, mbox, top, card, msg, load_pic]: add_child(k)
	top.paint = _top; mini.paint = _mini; mbox.paint = _mbox; card.paint = _card; msg.paint = _msg; load_pic.paint = _load; card.visible = false
func open() -> void:
	WG.open(); V = load("res://m_view.gd").new(); V.host = self; vp.add_child(V); if WG.last.size(): V.at = WG.last[0]; V.dist = WG.last[1]
	V.start()
func relay() -> void:
	pic.size = size; plates.size = size
	for k in [top, card, msg, load_pic]: k.size = size; k.dens = dens; k.queue_redraw()
	mini.dens = dens; mini.size = MS; mini.position = Vector2(size.x - sr - MS.x, 6); mini.queue_redraw(); mbox.dens = dens; mbox.size = MS; mbox.position = mini.position; _scale()
	for k in P: P[k].dens = dens; P[k].queue_redraw()
const SHARP := [2.0, 1.6, 1.3, 1.0]; var q := 0; var slow := 0; var fr := 0; var fine := 0.0
func _scale() -> void: vp.size = Vector2i((size * (minf(dens, SHARP[q]) if not main or main.shot == "" else dens)).round())
func _watch(dt: float) -> void:  # a phone that cannot keep up gets a slightly softer picture
	if main.shot != "" or shown < 1.5: return
	fr += 1; if dt > 0.0205: slow += 1
	if fr >= 90:
		if slow > 40 and q < 3: q += 1; _scale()
		fr = 0; slow = 0
func say(s: String) -> void: text = s; text_t = 2.4; msg.queue_redraw()
func tick(dt: float) -> void:
	if text_t > 0: text_t -= dt; if text_t <= 0: msg.queue_redraw()
	if not ready_:
		if load_pic.visible and shown < 0.05: shown += dt; return
		if not Assets.pack("land") or not Assets.need(Assets.group("map/")): return
		if V.step(): ready_ = true; shown = 0; load_pic.visible = false; vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; _pick_plates(); mini.queue_redraw(); mbox.queue_redraw(); top.queue_redraw(); _arrived()
		return
	var u := Time.get_ticks_usec(); shown += dt; _watch(dt); V.frame(dt); _plates(dt); sec += dt; u = Time.get_ticks_usec() - u
	if tf >= 0:  # test: the cost of moving over the land
		tf += 1; V.at.x -= V.dist * 0.012; tu += u; tx = maxi(tx, u); if tf == 200: print("TIME map us avg %d max %d | draws %d tris %dK | video %d MB | plates %d tiles %d" % [tu / 200, tx, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576, on.size(), V.tiles.size()]); tf = -1; get_tree().quit()
	if absf(V.dist / maxf(1, mz) - 1) > 0.01: mz = V.dist; mbox.queue_redraw()
	elif mb_at.distance_squared_to(V.at) > 900: mbox.queue_redraw()
	if sec > 0.5:
		sec = 0; var k := _key(); if k != key_top: key_top = k; top.queue_redraw(); if sel: card.queue_redraw()
func _key() -> String:
	var s := "%d" % WG.army()
	for m in WG.mar: s += " %d %d" % [m.id, int(WG.rest(m))]
	return s
func _load(c: Kit) -> void:
	var D := c.dim("w_wm"); var h := size.x * D.y / D.x; c.im("w_wm", Rect2(0, (size.y - h) / 2, size.x, h)); c.flat(Rect2(0, 0, size.x, size.y), Color(0.05, 0.02, 0.01, 0.35)); c.tx(Kit.TI, "Дэлхийн дайн", size.x / 2, size.y - 70, 34, Kit.GLD, 0); c.tx(Kit.B7, "Газрын зураг нээгдэж байна", size.x / 2, size.y - 36, 15, Kit.CRM, 0)

# ---- name plates: a small ready picture for each place, only moved
var P := {}; var on := []; var pick_t := 0.0; var pick_at := Vector3.ZERO
func _list() -> Array:
	var L := []; for e in V.ents: L.append(e)
	for c in V.clans: L.append({id = "clan%d" % c.i, t = "clan", x = c.x, y = c.y, n = c.n, c = c.c, m = V.J.clan_m, p = 0, lv = 0, i = c.i})
	return L
var all := []; var tf := -1; var tu := 0; var tx := 0
func _far(e: Dictionary) -> float: return {city = 1e9, kingdom = 1e9, clan = 5200.0, camp = 2300.0, node = 1500.0, yam = 1800.0}[e.t]
func _pri(e: Dictionary) -> float: return {city = 1e9, clan = 4000.0, camp = 1.0 + e.lv, node = 0.01, yam = 0.3}.get(e.t, 5000.0 + e.p)
func _pick_plates() -> void:  # which places show their name now: the stronger ones first, never one over another
	if all.is_empty(): all = _list(); all.sort_custom(func(a, b) -> bool: return _pri(a) > _pri(b))
	pick_at = Vector3(V.at.x, V.at.y, V.dist); var a: Rect2 = V.view_rect().grow(V.dist * 0.05); var got := []; var N := {}; var made := 0
	for e in all:
		if e.x < a.position.x or e.x > a.end.x or e.y < a.position.y or e.y > a.end.y or V.dist * 1.05 > _far(e): continue
		var p: Vector2 = V.screen(_top_of(e), size); if p.x < 10 or p.x > size.x - 10 or p.y < 16 or p.y > size.y - 4: continue
		var r := Rect2(p - Vector2(52, 34), Vector2(104, 36)); var hid := false; if Rect2(mini.position, MS).grow(-6).intersects(r) or (r.position.x < 150 and r.position.y < 42): continue
		for g in got: if g.intersects(r): hid = true; break
		if hid and not (sel and sel.id == e.id): continue
		if not P.has(e.id) and ready_ and shown > 0: made += 1; if made > 5: pick_t = 0.03; pick_at = Vector3.ZERO; continue
		got.append(r); N[e.id] = e; if N.size() > 46: break
	for e in on: if not N.has(e.id): P[e.id].visible = false
	on = N.values()
	for e in on: var k = P.get(e.id); if k == null: k = Kit.new(); k.size = Vector2(150, 40); k.dens = dens; k.paint = _plate.bind(e); plates.add_child(k); P[e.id] = k
	for e in on: P[e.id].visible = true
func _top_of(e: Dictionary) -> Vector3: return Vector3(e.x, (V.J.models[int(e.m)].top + 5 if e.m >= 0 else 9.0), e.y)
func _plates(dt: float) -> void:
	pick_t -= dt; if pick_t <= 0 and pick_at.distance_to(Vector3(V.at.x, V.at.y, V.dist)) > V.dist * 0.03: pick_t = 0.18; _pick_plates()
	for e in on: var s: Vector2 = V.screen(_top_of(e), size); P[e.id].position = ((s - Vector2(75, 38)) * dens).round() / dens
func _plate(c: Kit, e: Dictionary) -> void:
	var a: String = e.n; var b := ""; var ic := ""; var col := Kit.WH; var bc := Color("c99a4a99")
	match e.t:
		"city": a = "Миний нутаг"; col = Kit.GLD; ic = "b_flag"; bc = Color("ffd770")
		"kingdom": b = GS.f(WG.str_of(e)); if WG.own.has(e.id): col = Kit.GLD; bc = Color("ffd770")
		"clan": b = "Миний клан" if e.i == 0 else "Клан"; bc = Color(e.c)
		"camp": a = "Дээрэмчид"; b = "Lv %d" % e.lv; col = Color("ffb9a0"); bc = Color("c0503a99")
		"node": a = ""; b = "Lv %d" % e.lv; ic = "i_" + WG.NR[int(e.r)]
		"yam": ic = "m_horse"
	if WG.left(e.id) > 0: b = "Дараа"
	var px := 13.0 if e.t in ["city", "kingdom", "clan"] else 11.5; var w1 := c.tw(Kit.B8, a, px) if a else 0.0; var w2 := c.tw(Kit.B7, b, 11) if b else 0.0; var att: bool = e.t == "kingdom"; if att: w2 += 15
	if e.t == "node": var w := w2 + 34; var r := Rect2(75 - w / 2, 14, w, 22); c.box(r, Color(0.06, 0.03, 0.015, 0.7), 1, bc, 11); c.fit(ic, Rect2(r.position.x + 5, 16, 19, 18)); c.tx(Kit.B7, b, r.position.x + 27, 25, 11, Kit.CRM); return
	var w := maxf(w1 + (18 if ic else 0), w2) + 16; var h := 34.0 if b else 21.0; var r := Rect2(75 - w / 2, 36 - h, w, h); c.box(r, Color(0.06, 0.03, 0.015, 0.68), 1.2, bc, 8); var y := r.position.y + (11.0 if b else h / 2)
	if ic: c.ich(ic, r.position.x + 6, y, 16)
	c.tx(Kit.B8, a, 75 + (9 if ic else 0), y, px, col, 0)
	if b: if att: c.ich("b_att", 75 - w2 / 2, y + 14, 13)
	if b: c.tx(Kit.B7, b, 75 + (7.5 if att else 0), y + 14.5, 11, Kit.CRM, 0)

# ---- fixed things
func _top(c: Kit) -> void:
	if not ready_: return
	c.im("h_back", Rect2(sl, 3, 44, 44)); c.hit(Rect2(0, 0, sl + 54, 54), _leave); var t := GS.f(WG.power()); var w := c.tw(Kit.B9, t, 16) + 44; var r := Rect2(sl + 50, 9, w, 32); c.box(r, Color(0.06, 0.03, 0.015, 0.7), 1.2, Color("c99a4a99"), 9); c.ich("b_att", r.position.x + 7, 25, 22); c.tx(Kit.B9, t, r.position.x + 34, 25, 16, Kit.GLD)
	var y := 60.0; c.tx(Kit.B7, "Цуваа %d / %d" % [WG.mar.size(), WG.mmax()], sl + 6, y, 12, Kit.CRM); y += 11
	for m in WG.mar:
		var q := Rect2(sl, y, 158, 30); c.box(q, Color(0.06, 0.03, 0.015, 0.72), 1.2, Color("e0603c") if m.k == "att" else Color("c99a4a"), 8); c.ich("b_att" if m.k == "att" else "m_horse", q.position.x + 6, y + 15, 20); var n := _name(m.e); c.tx(Kit.B7, n, q.position.x + 31, y + 15, c.fpx(Kit.B7, n, 12, 78), Kit.WH)
		c.tx(Kit.B8, "Ирлээ" if m.here else GS.T(WG.rest(m)), q.end.x - 8, y + 15, 12, Kit.GRN if m.here else Kit.GLD, 1); c.hit(q, _see.bind(m)); y += 34
	var z := Vector2(size.x - sr - 50, size.y - sb - 50); c.box(Rect2(z, Vector2(48, 48)), Color(0.06, 0.03, 0.015, 0.75), 1.5, Color("c99a4a"), 10); c.ich("b_flag", z.x + 24 - c.iw("b_flag", 32) / 2, z.y + 24, 32); c.hit(Rect2(z - Vector2(6, 6), Vector2(62, 62)), func() -> void: V.go(V.E.city.x, V.E.city.y, 700.0))
func _name(e: Dictionary) -> String: return "Миний нутаг" if e.t == "city" else "Дээрэмчид" if e.t == "camp" else WG.NODE[WG.NR[int(e.r)]][0] if e.t == "node" else e.n
func _see(m: Dictionary) -> void:
	if m.here: _choose(m.e); return
	var a: Dictionary = V.E.city; var k := WG.along(m); V.go(lerpf(a.x, m.x, k), lerpf(a.y, m.y, k))
func _at_mini(p: Vector2) -> Vector2: return Vector2((p.x + 9600) / 15000 * MS.x, (p.y + 2000) / 8800 * MS.y)
func _mini(c: Kit) -> void:
	if not ready_: return
	c.im("m_mini", Rect2(Vector2.ZERO, MS))
	for e in V.ents: if WG.own.has(e.id): c.dot(_at_mini(Vector2(e.x, e.y)), 2.6, Color("ffd24a"))
	var h := _at_mini(Vector2(V.E.city.x, V.E.city.y)); c.dot(h, 4, Color("3a1504")); c.dot(h, 2.8, Color("ffdf6a")); c.ring(Rect2(Vector2(-1, -1), MS + Vector2(2, 2)), 2, Color("d9a94e"), 8)
var mb_at := Vector2.ZERO
func _mbox(c: Kit) -> void:
	if not ready_: return
	mb_at = V.at; mbox.position = mini.position; var r: Rect2 = V.view_rect(); var a := _at_mini(r.position); c.ring(Rect2(a, _at_mini(r.end) - a).intersection(Rect2(Vector2.ZERO, MS)), 1.4, Color.WHITE, 2)
func _msg(c: Kit) -> void: if text_t > 0: var w := minf(size.x - 40, c.tw(Kit.B7, text, 14) + 34); var r := Rect2((size.x - w) / 2, 56, w, 28); c.box(r, Color(0.05, 0.025, 0.01, 0.78), 0, Color.WHITE, 14); c.tx(Kit.B7, text, size.x / 2, 70, 14, Kit.CRM, 0, false)

# ---- the card of a place
func _choose(e, move := true) -> void: sel = e; V.select(e); card.visible = e != null; card.queue_redraw(); if e != null and move: V.go(e.x, e.y + V.dist * 0.10)
func _card(c: Kit) -> void:
	if sel == null: return
	var e: Dictionary = sel; var W := 480.0; var r := Rect2(size.x / 2 - W / 2, size.y - sb - 122, W, 122); c.panel(r, 18); c.hit(r, Callable()); var x := r.position.x + 18; var y := r.position.y; var foe: bool = e.t in ["kingdom", "camp"]
	var ic := "kg_" + str(e.get("kg", "")) if e.t == "kingdom" else "kg_mn" if e.t == "city" else ""; var pr := Rect2(x, y + 17, 88, 88)
	if ic and GS.D.at.has(ic): c.im(ic, pr); c.ring(pr, 2, Color("d9a94e"), 6)
	else: c.tile(pr); c.fit({camp = "w_tr", clan = "b_flag", yam = "m_horse"}.get(e.t, "i_" + WG.NR[maxi(0, int(e.get("r", 0)))]), pr.grow(-16 if e.t != "camp" else -3))
	x += 102; c.tx(Kit.TI, _name(e), x, y + 30, c.fpx(Kit.TI, _name(e), 21, W - 270), Kit.GLD); var bx := r.end.x - 148; var m = null
	for q in WG.mar: if q.e.id == e.id: m = q
	if foe:
		var p := WG.str_of(e); var my := WG.power(); var a := c.ich("b_att", x, y + 57, 20); c.tx(Kit.B9, GS.f(p), x + a + 6, y + 57, 17, Kit.GRN if my >= p else Kit.ORG if my >= p * 0.8 else Kit.RED)
		c.tx(Kit.B7, "Миний хүч " + GS.f(my), x, y + 80, 12.5, Kit.CRM); c.tx(Kit.B7, "%s · Зам %s" % [WG.TYN[e.ty], GS.T(WG.trip(e, V.E.city))], x, y + 99, 12.5, Kit.SM)
		if WG.own.has(e.id): c.tx(Kit.B7, "Таны нутаг", bx + 65, y + 22, 12.5, Kit.GLD, 0)
	elif e.t == "node": var k: String = WG.NR[int(e.r)]; c.tx(Kit.B7, "Lv %d" % e.lv, x, y + 57, 14, Kit.CRM); var g: float = WG.NODE[k][1] * e.lv * (1 + minf(2, WG.power() / 1500)); c.ich("i_" + k, x, y + 82, 22); c.tx(Kit.B8, "+" + GS.f(roundf(g)), x + 28, y + 82, 16, Kit.GRN); c.tx(Kit.B7, "Зам " + GS.T(WG.trip(e, V.E.city)), x + 110, y + 82, 12.5, Kit.SM)
	elif e.t == "yam": c.para(Kit.B7, "Нээвэл ойр орчмын зам 12% богиносно", x, y + 48, 13, W - 280, Kit.CRM); c.tx(Kit.B7, "" if WG.yam.has(e.id) else "Зам " + GS.T(WG.trip(e, V.E.city)), x, y + 99, 12.5, Kit.SM)
	elif e.t == "clan": c.tx(Kit.B7, "Миний клан" if e.i == 0 else "Кланы нутаг", x, y + 60, 14, Kit.CRM)
	else: c.tx(Kit.B7, "Миний хүч " + GS.f(WG.power()), x, y + 60, 14, Kit.CRM)
	var b := Rect2(bx, y + 36, 132, 50)
	if m and m.here: c.btn(b, "Тулаан", _battle.bind(m), 0, 18)
	elif m: c.tx(Kit.B8, "Цуваа явж байна", b.get_center().x, y + 52, 13, Kit.GLD, 0); c.tx(Kit.B9, GS.T(WG.rest(m)), b.get_center().x, y + 74, 17, Kit.WH, 0)
	elif WG.left(e.id) > 0: c.tx(Kit.B7, "Дараа нь дахин", b.get_center().x, y + 52, 13, Kit.SM, 0); c.tx(Kit.B9, GS.T(WG.left(e.id)), b.get_center().x, y + 74, 16, Kit.CRM, 0)
	elif foe: c.btn(b, "Дайрах", _send, 0, 19)
	elif e.t == "node": c.btn(b, "Цуглуулах", _send, 0, 17)
	elif e.t == "yam" and not WG.yam.has(e.id): c.btn(b, "Нээх", _send, 0, 18)
	elif e.t == "yam": c.tx(Kit.B8, "Нээлттэй", b.get_center().x, y + 61, 15, Kit.GRN, 0)
	elif e.t == "city": c.btn(b, "Тосгон руу", func() -> void: _leave(); main.win.shut(), 1, 16)
func _send() -> void:
	var s := WG.send(sel, V.E.city); if s: say(s); return
	say("Цуваа гарлаа"); key_top = ""; _choose(null); var a: Dictionary = V.E.city; V.go(a.x, a.y)
func _arrived() -> void: for m in WG.mar: if m.here: _choose(m.e); return
func reached(m: Dictionary) -> void: if ready_: say("Цэрэг %s дээр хүрлээ" % _name(m.e)); _choose(m.e)
func news(s: String) -> void: say(s); key_top = ""
func _battle(m: Dictionary) -> void:
	WG.last = [V.at, V.dist]; var g = main; WG.battle(g, m, func(_r: Dictionary) -> void: WG.map(g))
func _leave() -> void: WG.last = [V.at, V.dist] if ready_ else []; var w = main.win; main.end_war(); w.redraw()

# ---- fingers
var F := {}; var kit: Kit = null; var hitn := -1; var t0 := Vector2.ZERO; var tt := 0; var moved := false; var pd := 0.0; var pm := Vector2.ZERO; var onmini := false; var lt := 0
func touch(i: int, p: Vector2, down: bool) -> void:
	if not ready_: return
	if down:
		if F.is_empty():
			kit = null; onmini = Rect2(mini.position, MS).grow(4).has_point(p)
			if not onmini: for k: Kit in [card, top]: if k.visible: var a := k.at(p); if a >= 0: kit = k; hitn = a; k.down = a; k.queue_redraw(); break
			t0 = p; tt = Time.get_ticks_msec(); moved = false; V.held = kit == null; V.vel = Vector2.ZERO; if kit == null: V.fly = {}
			if onmini: _jump(p)
		F[i] = p; if F.size() == 2: var v := F.values(); pd = v[0].distance_to(v[1]); pm = (v[0] + v[1]) / 2; moved = true; V.vel = Vector2.ZERO
		return
	if not F.has(i): return
	F.erase(i); if F.size() == 1: pd = 0.0; V.vel = Vector2.ZERO
	if not F.is_empty(): return
	V.held = false
	if kit:
		var k := kit; kit = null; k.down = -1; k.queue_redraw(); if hitn < k.hits.size() and k.hits[hitn][0].grow(12).has_point(p) and k.hits[hitn][1].is_valid(): k.hits[hitn][1].call()
	elif onmini: onmini = false
	elif not moved and Time.get_ticks_msec() - tt < 600: V.vel = Vector2.ZERO; _tap(p)
	elif Time.get_ticks_msec() - lt > 80: V.vel = Vector2.ZERO
func _jump(p: Vector2) -> void: var q := (p - mini.position) / MS; V.fly = {}; V.at = Vector2(-9600 + q.x * 15000, -2000 + q.y * 8800)
func drag(i: int, p: Vector2) -> void:
	if not F.has(i): return
	var o: Vector2 = F[i]; F[i] = p; if kit: return
	if onmini: _jump(p); return
	if F.size() == 1:
		if not moved and t0.distance_to(p) > 9: moved = true
		if moved and pd == 0.0: V.pan(p - o, size); var n := Time.get_ticks_msec(); var s: float = V.dist * V.TAN / size.y; var d := (o - p) * s * 1000 / maxf(8, n - lt); lt = n; V.vel = V.vel.lerp(Vector2(d.x, d.y / 0.848), 0.5)
	elif F.size() == 2:
		var v := F.values(); var d: float = maxf(1.0, v[0].distance_to(v[1])); var m: Vector2 = (v[0] + v[1]) / 2; if pd > 0: V.zoom(pd / d, m, size); V.pan(m - pm, size)
		pd = d; pm = m
func wheel(f: float) -> void: if ready_: V.zoom(f, size / 2, size)
func _tap(p: Vector2) -> void:
	var best = null; var bd := 46.0
	for e in on: var s: Vector2 = P[e.id].position + Vector2(75, 22); var d := (p - s).length() if absf(p.y - s.y) > 18 else maxf(0, absf(p.x - s.x) - 40); if d < bd: bd = d; best = e
	if best == null:
		var g: Vector2 = V.ground(p, size); var r: float = V.dist * 0.05
		for e in all: var d: float = g.distance_to(Vector2(e.x, e.y)) - (V.J.models[int(e.m)].r * 0.8 if e.m >= 0 else 8.0); if d < r and V.dist < _far(e): r = d; best = e
		if best == null and V.dist > 700: var c: int = V.pick(g); for e in V.ents: if e.t == "kingdom" and e.k == c: best = e
	_choose(best)
func test(s: String) -> void:
	var a := s.split(",")
	match a[0]:
		"see": V.at = Vector2(float(a[1]), float(a[2])); V.dist = float(a[3]); V.fly = {}; V._look(); V._tile_want(); while V.jobs.size(): V._tile_work(100000)
	if a[0] == "see": V._tree_lod(); _pick_plates(); mbox.queue_redraw()
	if a[0] == "own": WG.own[a[1]] = 1; V.own_show(); key_top = ""; mini.queue_redraw()
	if a[0] == "pick": _choose(V.E[a[1]], false)
	if a[0] == "time": tf = 0; tu = 0; tx = 0
	if a[0] == "send": sel = V.E[a[1]]; _send(); for m in WG.mar: m.t0 -= m.d * float(a[2])
