# Царайг ойроос: godot --resolution 1600x900 -s shotface.gd -- гаралт.png jangar|munkh эргэлт төвY өндөр [сэтгэл,сэтгэл,...|ам:a,o,...] [armed]
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X; RenderingServer.set_default_clear_color(Color(0.36, 0.43, 0.39)); await process_frame; await process_frame
	var L := (a[5] if a.size() > 5 else "calm").split(","); var n := L.size(); var cols := mini(n, 8); var rows := ceili(n / float(cols)); var s := root.size; var h := float(a[4]); var W := h * s.x / float(s.y) * rows; var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = h * rows; root.add_child(cam); cam.position = Vector3(0, float(a[3]), 5); cam.current = true
	for i in n:
		var c: Node3D = load("res://d3/%s3d.gd" % a[1]).new(); root.add_child(c); c.set_process(false); c.rotation_degrees.y = float(a[2].split(",")[i % a[2].split(",").size()]); c.position = Vector3((i % cols + .5 - cols / 2.0) * W / cols, ((rows - 1) / 2.0 - i / cols) * h, 0); if a.size() > 6: c.armed = a[6] == "1"
		var m := L[i].split("+")
		if m[0].length() == 1: c.face.l1 = m[0]
		else: c.face.mood = m[0]
		if OS.has_environment("FULL") and m[0] in c.Face.T.FACES: c.face.l1 = m[0]   # зурагтай нь тулгах: сэтгэлийн өөрийн том ам
		if m.size() > 1: c.face.blink = float(m[1])
		var b: float = c.face.blink; c.face.snap(); c.face.blink = b; if m[0] == "cry": c.face.tear = 1.0
		c.face._send(); c.pose()
	for z in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
