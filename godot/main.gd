extends Node
# Step 1 of the move to Godot: the village. World is drawn like the game's canvas (max 2x), the HUD in css pixels.
var dpr := 2.0
var wsc := 2.0
var css := Vector2(390, 844)
var vp: SubViewport
var tr: TextureRect
var world: Node2D
var hud: Control
var layer: CanvasLayer
var win; var place; var war_s := 0.0; var war = null  # war: the battle or the world map, over everything while it is open
var open_at := ""; var war_at := ""
var touches := {}
var pd = null
var pinch = null
var shot := ""
var frozen := false
var frames := 0
var on_hud := false
var on_win := false
var view := PackedFloat64Array(); var todo: PackedStringArray; var done_at := 0; var monkey
var nohud := false
var bench := false; var lock := false; var car := false; var fps := false

func _ready() -> void:
	Assets.open(); GS.load_all(); Assets.tex("win/core")
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="): shot = a.substr(7)
		elif a == "--frozen": frozen = true
		elif a.begins_with("--view="): view = a.substr(7).split_floats(",")
		elif a.begins_with("--name="): load("res://hud.gd").me = a.substr(7)
		elif a == "--lock": lock = true
		elif a.begins_with("--safe="): var q := a.substr(7).split_floats(","); safe = Vector3(q[0], q[1], q[2])
		elif a == "--fps": fps = true
		elif a.begins_with("--nd="): nd_at = a.substr(5)
		elif a.begins_with("--ndcheck="): monkey = load("res://test/ndc.gd").new(); monkey.m = self; monkey.ph = int(a.substr(10))
		elif a.begins_with("--ndloop="): monkey = load("res://test/ndt.gd").new(); monkey.m = self; monkey.L = a.substr(9).split(",")
		elif a.begins_with("--nda="): nd_args = a.substr(6).split("|")
		elif a.begins_with("--open="): open_at = a.substr(7)
		elif a == "--bench": bench = true
		elif a.begins_with("--monkey="): monkey = load("res://test/monkey.gd").new(); monkey.start(self, int(a.substr(9)))
		elif a == "--ecnew": monkey = load("res://test/ecnew.gd").new(); monkey.start(self)
		elif a == "--ecsim": monkey = load("res://test/ecsim.gd").new(); monkey.m = self
		elif a == "--walk": load("res://test/walk.gd").go.call_deferred(self)
		elif a == "--wtime": monkey = load("res://test/wtime.gd").new(); monkey.m = self
		elif a.begins_with("--do="): todo = a.substr(5).split(";")
		elif a == "--car": car = true
		elif a.begins_with("--shift="): GX.shift = float(a.substr(8))
		elif a == "--nohud": nohud = true
		elif a.begins_with("--war="): war_at = a.substr(6)
		elif a.begins_with("--season="): Clk.force_season = int(a.substr(9))
		elif a.begins_with("--phase="): set_meta("phase", float(a.substr(8)))
	Clk.now = Assets.V.now / 1000.0 if frozen else Time.get_unix_time_from_system()
	Clk.t = Assets.V.t if frozen else 100.0
	if has_meta("phase"): Clk.now = floor(Clk.now / Clk.DAY) * Clk.DAY + float(get_meta("phase")) * Clk.DAY
	vp = SubViewport.new()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.transparent_bg = false
	vp.disable_3d = true
	add_child(vp)
	world = load("res://world.gd").new()
	vp.add_child(world)
	layer = CanvasLayer.new()
	add_child(layer)
	tr = TextureRect.new()
	tr.texture = vp.get_texture()
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(tr)
	hud = load("res://hud.gd").new()
	layer.add_child(hud)
	win = load("res://win.gd").new(); win.main = self; layer.add_child(win)
	get_window().size_changed.connect(resize)
	resize()
	world.frozen = frozen; world.lock = lock
	world.start(); GS.changed = went_up; EC.fx = world.rise
	place = load("res://place.gd").new(); place.main = self; place.w = world; world.add_child(place)
	if view.size() == 3: world.Z = view[0]; world.set_cam(Vector2(view[1], view[2]))
	hud.visible = not nohud
	if open_at: win.open(open_at)
	if war_at.begins_with("cm:"): CP.here(); var v := war_at.substr(3).split(","); var y := int(v[0]); for i in y: for j in CP.ns(i): CP.done[0]["%d:%d" % [i, j]] = 3
	if war_at.begins_with("cm:"): var v := war_at.substr(3).split(","); for j in int(v[1]): CP.done[0]["%d:%d" % [int(v[0]), j]] = 3
	if war_at.begins_with("cm:"): var v := war_at.substr(3).split(","); CP.camp(self, int(v[0]), int(v[1]), false)
	if war_at.begins_with("se:"): NV.here(); var v := int(war_at.substr(3)); _sea(v)
	if war_at.begins_with("ch:"): CP.here(); CP.at = int(war_at.substr(3)); _camp("ch", CP.at)
	if war_at.begins_with("st:"): CP.here(); _camp("st", int(war_at.substr(3)))
	if war_at.begins_with("ar:"): CP.here(); CP.arena(self, CP.rivals()[int(war_at.substr(3))])
	if war_at.ends_with(".json"): var h = load("res://b_host.gd").new(); start_war(h); h.open(JSON.parse_string(FileAccess.get_file_as_string(war_at)), Callable()); h.relay()
	if fps:
		fl = Label.new(); fl.position = Vector2(150, 92); fl.add_theme_font_size_override("font_size", 13); layer.add_child(fl)
	if nd_at: go_nd(nd_at, nd_args)
	if car: world.caravan.state = "stay"; world.caravan.t = 40.0; world.caravan.p.x = 349; world.caravan.g = GX.caravan_in(0); world.caravan.nm = world.caravan.g.n; world.tick(0.0)

# Always landscape. If the window is upright (phone held upright in a browser) the whole picture is turned a quarter
# and touches are turned back in pt().
var turned := false; var safe := Vector3.ZERO  # notch left, right, home bar (css px)
func resize() -> void:
	var s := Vector2(get_window().size)
	turned = s.y > s.x
	dpr = 2.0 if shot != "" else maxf(1.0, DisplayServer.screen_get_scale())
	css = (Vector2(s.y, s.x) if turned else s) / dpr
	wsc = minf(2.0, dpr)
	vp.size = Vector2i((css * wsc).round())
	var X := Transform2D(PI / 2 if turned else 0.0, Vector2(dpr, dpr), 0.0, Vector2(s.x if turned else 0.0, 0))
	layer.transform = X
	tr.size = css
	# the panels are laid out for a height of at least 390; lower screens get them a little smaller
	var k := minf(1.0, css.y / 390.0)
	hud.scale = Vector2(k, k); hud.dens = dpr * k; hud.sl = 8 + safe.x / k; hud.sr = 8 + safe.y / k; hud.sb = 6 + safe.z / k
	hud.size = css / k; hud.relay()
	win.scale = hud.scale; win.dens = hud.dens; win.sl = hud.sl; win.sr = hud.sr; win.sb = hud.sb; win.size = hud.size; win.relay()
	if war: _seat(war)
	world.resize(css, wsc)
	if place: place.relay()

func _seat(w) -> void: w.scale = hud.scale; w.dens = hud.dens; w.sl = hud.sl; w.sr = hud.sr; w.sb = hud.sb; w.size = hud.size; w.relay()
func start_war(w) -> void:  # b_host.gd or the world map takes the whole screen
	if war: war.queue_free()
	GS.note = w.news if w.has_method("news") else win.say; war = w; w.main = self; layer.add_child(w); MU.quiet(); touches.clear(); on_win = false; on_hud = false; _seat(w); slept(); win.visible = false
func end_war() -> void:
	if war: war.queue_free()
	GS.note = win.say; war = null; touches.clear(); win.visible = true; woke(); MU.village()

# a full-screen window hides the village, so the village is not drawn or moved meanwhile
func slept() -> void: vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; tr.visible = false; hud.visible = false
func went_up(_k: String) -> void: world.relevel()
func _exit_tree() -> void: GS.changed = Callable(); GS.note = Callable(); EC.fx = Callable()
func woke() -> void:
	if win.full() or war: return
	hud.count()
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; tr.visible = true; hud.visible = not nohud and not place.on()

func pt(p: Vector2) -> Vector2: return Vector2(p.y, get_window().size.x - p.x) / dpr if turned else p / dpr

func _process(dt: float) -> void:
	if bench: _bench()
	dt = minf(dt, 0.05)
	if not frozen:
		Clk.now += dt if shot != "" else 0.0
		if shot == "": Clk.now = Time.get_unix_time_from_system()
		Clk.t += dt
	var u0 := Time.get_ticks_usec()
	if war: war.tick(dt); win.pictures(dt); win.beat()
	else:
		if not win.full():
			world.tick(dt)
			hud.tick(dt); world.flow(dt)
		win.tick(dt)
	war_s += dt
	if war_s > 0.5 and WG.mar.size():
		war_s = 0; var hit := WG.tick(); if hit: war.reached(hit) if war and war.has_method("reached") else win.say("Цэрэг хүрлээ. Дэлхийн дайн руу ор")
	us += Time.get_ticks_usec() - u0
	frames += 1
	if fps: _fps(dt)
	if monkey: monkey.tick()
	if todo.size() and frames >= 8 and (frames % 6 == 0 or war) and (war == null or war.ready_): _step(todo[0]); todo.remove_at(0); done_at = frames + (4 if war else 60)
	if shot != "" and todo.is_empty() and (war == null or war.ready_) and frames >= maxi(done_at, 8 if frozen else 300):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot)
		get_tree().quit()

func _input(e: InputEvent) -> void:
	if war:
		var k: float = win.scale.x
		if e is InputEventScreenTouch: war.touch(e.index, pt(e.position) / k, e.pressed)
		elif e is InputEventScreenDrag: war.drag(e.index, pt(e.position) / k)
		elif e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]: war.wheel(0.9 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1)
		return
	if e is InputEventScreenTouch:
		var q: Vector2 = pt(e.position)
		if win.on() and touches.is_empty() and e.pressed: on_win = true
		if on_win:
			if e.pressed:
				touches[e.index] = q
				if touches.size() == 1: win.press(q / win.scale.x)
			else:
				touches.erase(e.index)
				if touches.is_empty(): win.release(q / win.scale.x); on_win = false
			return
		if e.pressed:
			if touches.is_empty(): on_hud = place.press(q) if place.on() else hud.press(q / hud.scale.x)
			touches[e.index] = q
			if on_hud: return
			if touches.size() == 1: pd = [q, world.cam, false]
			elif touches.size() == 2:
				pd = null
				var a: Array = touches.values()
				pinch = [maxf(1.0, a[0].distance_to(a[1])), world.Z]
		else:
			touches.erase(e.index)
			if on_hud:
				if touches.is_empty():
					if place.on(): place.release(q)
					else: hud.release(q / hud.scale.x)
					on_hud = false
				return
			if pinch != null and touches.size() < 2: pinch = null
			if pd != null and not pd[2] and touches.is_empty(): tapped(q)
			pd = null
	elif e is InputEventScreenDrag:
		var q: Vector2 = pt(e.position)
		if not touches.has(e.index): return
		touches[e.index] = q
		if on_win:
			if touches.size() == 1: win.motion(q / win.scale.x)
			return
		if on_hud:
			if place.on(): place.drag(q)
			return
		if pinch != null and touches.size() == 2:
			var a: Array = touches.values()
			world.set_zoom(pinch[1] * maxf(1.0, a[0].distance_to(a[1])) / pinch[0], (a[0] + a[1]) * 0.5)
		elif pd != null:
			var d: Vector2 = q - pd[0]
			if absf(d.x) > 6 or absf(d.y) > 6: pd[2] = true
			if pd[2]: world.set_cam(pd[1] - d / (world.SC * world.Z))
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: world.set_zoom(world.Z * 1.12, pt(e.position))
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: world.set_zoom(world.Z * 0.89, pt(e.position))

# a tap in the village: the building under the finger opens its own window at once
func tapped(q: Vector2) -> void:
	if place.on(): place.tap(q); return
	var p: Vector2 = world.cam + q / (world.SC * world.Z); var cv = world.caravan
	if cv.state == "stay" and Rect2(cv.p.x - 3, cv.p.y - 6, cv.CW + 6, 24).has_point(p): win.open("trade"); return
	var bb: String = world.bub_at(p); if bb: world.pick(bb); return
	if world.wall.at(p): win.open("herem"); return
	for k in GS.D.order:
		if not world.B.has(k): continue
		var r: Dictionary = world.B[k].r
		if Rect2(r.x - 2, r.y - 6, r.w + 4, r.h + 8).has_point(p):
			if GX.sites.has(k): win.find("site").site(k); return
			win.open({orders = "orders", healer = "hosp", horgo = "agh", hashaa = "mal", market = "market", smith = "gear", hureo = "trn:hureo", yard = "trn:yard", range = "trn:range", stable = "trn:stable"}.get(k, "cex:" + k if k in GS.WS else "bld:" + k)); return

# frame-rate readout, only with --fps (the page passes it for #fps)
var fl: Label; var fn := 0; var ft := 0; var fw := 0; var fp := 0
func _fps(_dt: float) -> void:
	var u := Time.get_ticks_usec(); if fp: fw = maxi(fw, u - fp)
	fp = u; fn += 1
	if u - ft > 1000000: fl.text = "%d fps, %d ms" % [roundi(fn * 1e6 / (u - ft)), fw / 1000]; fn = 0; ft = u; fw = 0

# --bench: pans the camera for a while and prints measured cost
var bl := 0; var us := 0; var bn := 0; var bt := 0.0; var bm := 0.0; var bd := 0; var bc := 0.0; var bp := []
func _bench() -> void:
	bn += 1
	if bn == 1:
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--off="):
				for k in a.substr(6).split(","):
					var o = world.get(k) if world.get(k) != null else hud if k == "hud" else hud.part.get(k)
					if o: o.visible = false
		Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true); RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	if OS.has_environment("ZM"): world.set_zoom(exp(lerpf(log(world.Zmin), log(2.6), 0.5 - 0.5 * cos(bn * 0.03))), css / 2)
	elif touches.is_empty() and not "--stay" in OS.get_cmdline_user_args(): world.set_cam(Vector2(300 + 150 * sin(bn * 0.05), 850 + 250 * cos(bn * 0.05)))
	if bn == 60: bl = Time.get_ticks_usec()
	if bn > 60:
		var nw := Time.get_ticks_usec(); var a := (nw - bl) / 1000.0; bl = nw; bt += a; bp.append(a)
		bc += RenderingServer.viewport_get_measured_render_time_cpu(vp.get_viewport_rid()) + RenderingServer.viewport_get_measured_render_time_cpu(get_viewport().get_viewport_rid())
		bd = maxi(bd, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))); bm += Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
	if bn == int(OS.get_environment("BN") if OS.has_environment("BN") else "360"):
		bp.sort(); print("BENCH tick us %d | " % (us / bn), "frame ms avg %.2f p95 %.2f | render cpu ms %.2f | draw calls avg %d max %d | video MB %d" % [bt / bp.size(), bp[int(bp.size() * 0.95)], bc / bp.size(), bm / bp.size(), bd, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576])
		get_tree().quit()

# --do=x,y;x,y>x2,y2;w : test touches in css px (tap, drag, wait), one after another; --shot is taken at the end
func _step(q: String) -> void:
	if q == "w": return
	if q.begins_with("k:"): win.ask(q.substr(2)); return
	if q.begins_with("xp:"): EC.gain(float(q.substr(3))); GS.step(); return
	if q.begins_with("away:"): EC.away(float(q.substr(5))); GS.step(); return
	if q == "new": EC.fresh(); hud.count(); return
	if q == "age": EC.age_seen = 0; GS.step(); return
	if q == "idle":
		for k in GS.WS: GS.ws[k].ready = 12.0
		world.signs_now(); hud.count(); return
	if q.begins_with("lv:"): GS.bld[q.get_slice(":", 1)] = int(q.get_slice(":", 2)); win.redraw(); return
	if q.begins_with("war:"): war.test(q.substr(4)); return
	if q.begins_with("open:"): win.open(q.substr(5)); return
	var A := q.split(">"); var P := []; for a in A: var v := a.split_floats(","); P.append(Vector2(v[0], v[1]) * dpr)
	var d := InputEventScreenTouch.new(); d.pressed = true; d.position = P[0]; _input(d)
	if P.size() > 1:
		for i in 8: var m := InputEventScreenDrag.new(); m.position = P[0].lerp(P[1], (i + 1) / 8.0); await get_tree().process_frame; _input(m)
		await get_tree().create_timer(0.1).timeout
	var u := InputEventScreenTouch.new(); u.pressed = false; u.position = P[-1]; _input(u)
func _sea(v: int) -> void:
	if v < 0: NV.drill(self)
	else: NV.start(self, 22 + v / 100, v % 100)
var nd_at := ""; var nd_args := PackedStringArray()
func go_nd(k: String, extra := PackedStringArray()) -> void: var h = load("res://nd_host.gd").new(); start_war(h); h.open(k, extra)  # a Naadam game: bu, su, mr
var camp_at := []  # the campaign screen to come back to from the heroes
func go_camp(a: Array) -> void:
	if CP.here(): CP.at = a[1] if a else CP.first()
	if a: _camp(a[0], a[1])
	else: _camp("ch", 0)
func _camp(k: String, ci: int, res := {}) -> void:
	var h = load("res://a_host.gd").new(); start_war(h); h.open(k, ci, res)
