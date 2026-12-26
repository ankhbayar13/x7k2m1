# godot -s shot3d.gd -- анимац гаралт%d.png сэлэм(0/1) хугацаа...
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.transparent_bg = true; root.msaa_3d = Viewport.MSAA_4X
	await process_frame; await process_frame
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 640.0 / 520.0; root.add_child(cam); cam.position = Vector3(0, 0.556, 5); cam.current = true
	var J: GDScript = load("res://d3/jangar3d.gd"); var L := []
	for i in 4:
		var n: Node3D = J.new(); root.add_child(n); n.set_process(false); n.anim = a[0]; n.armed = a[2] == "1"; n.position.x = (i - 1.5) * 470.0 / 520.0; n.rotation_degrees.y = [0, 40, 90, 180][i]; L.append(n)
	for k in a.size() - 3:
		for n in L: n.t = float(a[k + 3]); n.pose()
		for z in 3: await process_frame
		root.get_texture().get_image().save_png(a[1] % k)
	quit()
