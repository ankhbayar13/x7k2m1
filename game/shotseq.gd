# Нэг хөдөлгөөний үеүүд зэрэгцээ: godot -s shotseq.gd -- гаралт.png анимац сэлэм(0/1) өнцөг хугацаа,хугацаа...
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X
	RenderingServer.set_default_clear_color(Color(0.36, 0.43, 0.39)); await process_frame; await process_frame
	var ts := a[4].split(","); var s := root.size; var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 1.45; root.add_child(cam); cam.position = Vector3(0, 0.6, 5); cam.current = true
	var J: GDScript = load("res://d3/jangar3d.gd"); var W := 1.45 * s.x / s.y
	for i in ts.size():
		var n: Node3D = J.new(); root.add_child(n); n.set_process(false); n.look = OS.get_environment("LOOK") if OS.has_environment("LOOK") else "deel"; n.position.x = ((i + .5) / ts.size() - .5) * W; n.rotation_degrees.y = float(a[3]); n.anim = a[1]; n.armed = a[2] == "1"
		var L: float = n.LEN.get(a[1], 1.0); var t0 := float(ts[i]) - 1.0   # пүршийг урьдчилж хөдөлгөнө
		if a[1] in ["walk", "run", "idle"]:
			for k in 40: n.t = t0 + (k + 1) / 40.0; n.pose(1.0 / 60.0)
		else:
			for k in 20: n.t = float(ts[i]) * (k + 1) / 20.0; n.pose(float(ts[i]) * L / 20.0 + 0.0001)
	for z in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
