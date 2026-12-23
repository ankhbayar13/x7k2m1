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
var touches := {}
var pd = null
var pinch = null
var shot := ""
var frozen := false
var frames := 0
var on_hud := false
var view := PackedFloat64Array()
var nohud := false

func _ready() -> void:
	Assets.open()
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shot="): shot = a.substr(7)
		elif a == "--frozen": frozen = true
		elif a.begins_with("--view="): view = a.substr(7).split_floats(",")
		elif a == "--nohud": nohud = true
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
	get_window().size_changed.connect(resize)
	resize()
	world.frozen = frozen
	world.start()
	if view.size() == 3: world.Z = view[0]; world.set_cam(Vector2(view[1], view[2]))
	hud.visible = not nohud

func resize() -> void:
	var s := Vector2(get_window().size)
	dpr = 2.0 if shot != "" else maxf(1.0, DisplayServer.screen_get_scale())
	css = s / dpr
	wsc = minf(2.0, dpr)
	vp.size = Vector2i((css * wsc).round())
	layer.transform = Transform2D(0.0, Vector2(dpr, dpr), 0.0, Vector2.ZERO)
	tr.size = css
	hud.dens = dpr
	hud.size = css
	hud.queue_redraw()
	world.resize(css, wsc)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	if not frozen:
		Clk.now += dt if shot != "" else 0.0
		if shot == "": Clk.now = Time.get_unix_time_from_system()
		Clk.t += dt
	world.tick(dt)
	hud.tick(dt)
	frames += 1
	if shot != "" and frames == (8 if frozen else 300):
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(shot)
		get_tree().quit()

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var q: Vector2 = e.position / dpr
		if e.pressed:
			if touches.is_empty(): on_hud = hud.press(q)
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
					hud.release(q)
					on_hud = false
				return
			if pinch != null and touches.size() < 2: pinch = null
			pd = null
	elif e is InputEventScreenDrag:
		var q: Vector2 = e.position / dpr
		if not touches.has(e.index): return
		touches[e.index] = q
		if on_hud: return
		if pinch != null and touches.size() == 2:
			var a: Array = touches.values()
			world.set_zoom(pinch[1] * maxf(1.0, a[0].distance_to(a[1])) / pinch[0], (a[0] + a[1]) * 0.5)
		elif pd != null:
			var d: Vector2 = q - pd[0]
			if absf(d.x) > 6 or absf(d.y) > 6: pd[2] = true
			if pd[2]: world.set_cam(pd[1] - d / (world.SC * world.Z))
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP: world.set_zoom(world.Z * 1.12, e.position / dpr)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN: world.set_zoom(world.Z * 0.89, e.position / dpr)
