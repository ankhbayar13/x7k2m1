# Ойроос харах: godot -s shotz.gd -- гаралт.png төвY өндөр өнцөг,өнцөг... [анимац хугацаа сэлэм]
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X
	RenderingServer.set_default_clear_color(Color(0.36, 0.43, 0.39)); await process_frame; await process_frame
	var ys := a[3].split(","); var h := float(a[2]); var s := root.size; var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = h; root.add_child(cam); cam.position = Vector3(0, float(a[1]), 5); cam.current = true
	var J: GDScript = load("res://d3/jangar3d.gd"); var W := h * s.x / s.y
	for i in ys.size():
		var n: Node3D = J.new(); root.add_child(n); n.set_process(false); n.look = OS.get_environment("LOOK") if OS.has_environment("LOOK") else "deel"; n.position.x = ((i + .5) / ys.size() - .5) * W; n.rotation_degrees.y = float(ys[i])
		if a.size() > 4: n.anim = a[4]; n.t = float(a[5]); n.armed = a.size() > 6 and a[6] == "1"
		n.pose()
	for z in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
