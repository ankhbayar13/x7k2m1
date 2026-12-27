# Алтанцээжийн загвар: godot --resolution 1600x900 -s shottseej.gd -- гаралт.png эргэлт,... төвY өндөр төлөв,... [сэтгэл,...]   төлөв: stand sit point raise; сэтгэл+анивчих
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X; RenderingServer.set_default_clear_color(Color(0.36, 0.43, 0.39)); await process_frame; await process_frame
	var Y := a[1].split(","); var S := a[4].split(","); var M := (a[5] if a.size() > 5 else "calm").split(","); var n := maxi(Y.size(), maxi(S.size(), M.size())); var h := float(a[3]); var W := h * root.size.x / float(root.size.y); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = h; root.add_child(cam); cam.position = Vector3(0, float(a[2]), 5); cam.current = true
	for i in n:
		var c: Node3D = load("res://d3/tseej3d.gd").new(); root.add_child(c); c.set_process(false); c.rotation_degrees.y = float(Y[i % Y.size()]); c.position = Vector3((i + .5 - n / 2.0) * W / n, 0, 0); var s := S[i % S.size()]; c.seat = s == "sit"; c.armed = s != "sit" and s != "bare"
		if c.POSE.has(s): c.gesture(c.POSE[s]); c.hold_w = 1.0
		c.face.mood = M[i % M.size()]; c.face.snap(); c.pose()
	for z in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
