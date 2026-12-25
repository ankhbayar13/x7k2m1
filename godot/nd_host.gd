extends Control
# One Naadam game over the whole screen: loading picture, then the game itself in the main picture (no second page, no second engine), then everything back as it was.
# main.gd start_war(h) gives it the screen. The games turn themselves when the phone is upright and take the fingers themselves.
const NAME := {bu = "Үндэсний бөх", su = "Сур харваа", mr = "Хурдан морины уралдаан"}; const TOP := {bu = "main", su = "sur", mr = "main"}
const PIC := {bu = "u_ndb_w", su = "u_ndb_a", mr = "u_ndb_r"}; const SKY := {bu = Color(0.5, 0.7, 0.9), su = Color(0.2, 0.2, 0.3), mr = Color(0.3, 0.3, 0.3)}
var main; var dens := 2.0; var sl := 8.0; var sr := 8.0; var sb := 6.0; var ready_ := false
var g := ""; var args := PackedStringArray(); var G: Node = null; var cover := Kit.new(); var step := 0; var was := {}; var base := 1.0; var sharp_ := 1.0; var t := 0.0; var p := 0.0; var gone := false; var more := []; var T := {}
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE; cover.paint = _cover; add_child(cover)
func open(k: String, extra := PackedStringArray()) -> void:
	g = k; NDG.host = self; NDG.drop(["c", "d", k] if k != "mr" else ["c", "mr"] + range(6).map(func(i): return "mr%d" % i)); Assets.trim(0.0); T.t0 = Time.get_ticks_usec()
	args = ["--live"] + Array(extra)
	var s: Vector3 = main.safe
	if s.x + s.y > 0: args.append("--safe=%f,%f" % ([s.x, s.y] if k == "mr" else [s.x * main.dpr, s.y * main.dpr]))
	if k == "bu" and OS.has_feature("web_ios"): args.append("--lite")
func relay() -> void: cover.size = size; cover.dens = dens; cover.queue_redraw(); if G: sharp(sharp_)

# the games were made for a picture of at most 2 dots for each css px; the app's canvas may have 3
func sharp(q: float) -> void: sharp_ = q; base = minf(1.0, 2.0 / main.dpr); get_window().scaling_3d_scale = q * base
func _screen() -> void:
	var w := get_window(); was = {msaa = w.msaa_3d, q = w.scaling_3d_scale, tf = w.canvas_item_default_texture_filter, layer = main.layer.layer}
	w.msaa_3d = Viewport.MSAA_2X; w.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR; sharp(1.0)
	RenderingServer.directional_shadow_atlas_set_size(2048, true); RenderingServer.set_default_clear_color(SKY[g]); main.layer.layer = 10
func _back() -> void:
	if was.is_empty(): return
	var w := get_window(); w.msaa_3d = was.msaa; w.scaling_3d_scale = was.q; w.canvas_item_default_texture_filter = was.tf; main.layer.layer = was.layer; was = {}
	RenderingServer.directional_shadow_atlas_set_size(ProjectSettings.get_setting_with_override("rendering/lights_and_shadows/directional_shadow/size"), true); RenderingServer.set_default_clear_color(ProjectSettings.get_setting("rendering/environment/defaults/default_clear_color"))

func tick(dt: float) -> void:
	t += dt
	if ready_:
		if more.size() and NDG.have(more[0]): more.pop_front()  # horses of the other ages come quietly, one after another
		return
	if step == 0:
		var q := NDG.part(NDG.needs(g)); if absf(q - p) > 0.004 or t < 0.3: p = q; cover.queue_redraw()
		if not NDG.all(NDG.needs(g)): return
		T.t1 = Time.get_ticks_usec(); p = 1.0; cover.queue_redraw(); step = 1; return
	step += 1
	if step == 4:
		if "--shot" in " ".join(args): cover.visible = false
		var u := Time.get_ticks_usec(); _screen(); G = load("res://nd/%s/%s.gd" % [g, TOP[g]]).new(); T.script = Time.get_ticks_usec() - u; main.add_child(G); T.build = Time.get_ticks_usec() - u
	elif step == 9:
		ready_ = true; cover.visible = false; T.open = Time.get_ticks_usec() - T.t0; T.files = T.t1 - T.t0
		if g == "mr": for i in 6: if not NDG.got.has("mr%d" % i): more.append("mr%d" % i)
		if main.shot or "--ndt" in OS.get_cmdline_user_args(): print("ND %s open ms %.0f: files %.0f, scripts %.0f, build %.0f, video MB %d" % [g, T.open / 1000.0, T.files / 1000.0, T.script / 1000.0, T.build / 1000.0, Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576])

func leave() -> void:
	if gone: return
	gone = true; _clean(); main.end_war()
func _clean() -> void:
	if G: NDG.title[{bu = "w", su = "a", mr = "r"}[g]] = G.nd_title(); main.remove_child(G); G.free(); G = null
	if step >= 4: for f in NDG.map().free[g]: load("res://nd/%s/%s.gd" % [g, f]).nd_free()
	_back(); if NDG.host == self: NDG.host = null
func _exit_tree() -> void: if NDG.host == self: NDG.host = null

func touch(_i: int, q: Vector2, on: bool) -> void: if not ready_ and step == 0 and not on and Rect2(0, 0, sl + 60, 60).has_point(q): leave()  # back while it is still loading
func drag(_i: int, _q: Vector2) -> void: pass
func wheel(_k: float) -> void: pass
func test(q: String) -> void:
	if q == "out": NDG.out()
func _cover(c: Kit) -> void:
	c.flat(Rect2(Vector2.ZERO, size), Color("120a05")); var a := Assets.at(PIC[g]); var X := c.pick(a[0]); var r := Rect2(Vector2.ZERO, size)
	if X: var q := maxf(r.size.x / a[3], r.size.y / a[4]); var s := r.size / q; c.tex(X, r, Color(0.62, 0.6, 0.58), Rect2(Vector2(a[1] + (a[3] - s.x) * 0.5, a[2] + (a[4] - s.y) * 0.5), s))
	c.flat(Rect2(0, size.y - 92, size.x, 92), Color(0.05, 0.02, 0.01, 0.6)); c.tx(Kit.TI, NAME[g], size.x / 2, size.y - 64, 24, Kit.GLD, 0); c.bar(Rect2(size.x / 2 - 150, size.y - 38, 300, 9), clampf(p, 0.03, 1.0))
	c.tx(Kit.B7, "Ачаалж байна %d%%" % int(p * 100) if p < 1.0 else "Нээж байна", size.x / 2, size.y - 18, 13, Kit.CRM, 0); if step == 0: c.im("h_back", Rect2(sl, 3, 48, 48))
