# Суух, хэвтэх байрлал (jangar3d.gd SIT_): godot --resolution 1600x900 -s shotsit.gd -- гаралт.png хүн(jangar,munkh,hongor,tseej) байрлал,... эргэлт,... [налуу] [гар,... kino.gd HANDS]
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X; RenderingServer.set_default_clear_color(Color(0.36, 0.43, 0.39)); await process_frame; await process_frame
	var W := a[1].split(","); var S := a[2].split(","); var Y := a[3].split(","); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; root.add_child(cam); var n := W.size() * S.size() * Y.size(); var col := int(ceil(sqrt(n * 1.7))); var rows := int(ceil(n / float(col))); cam.size = maxf(1.05 * rows, 1.05 * col * root.size.y / root.size.x); var up := float(a[4]) if a.size() > 4 else 12.0; cam.rotation_degrees.x = -up; var c0 := Vector3((col - 1) * .525, 0, 0); cam.position = c0 + cam.basis.z * 9.0 + cam.basis.y * (-(rows - 1) * .525 + .36); cam.current = true; var i := 0
	for w in W: for s in S: for y in Y:
		var c: Node3D = load("res://d3/%s3d.gd" % w).new(); root.add_child(c); c.set_process(false); c.rotation_degrees.y = float(y); c.position = Vector3((i % col) * 1.05, 0, 0) - cam.basis.y * (i / col) * 1.05; c.armed = false
		if w == "tseej": c.seat = true
		else: c.place(s, 99.0)
		if a.size() > 5: var K: Dictionary = load("res://kino.gd").HANDS; c.gesture(K[a[5].split(",")[i % a[5].split(",").size()]])
		for q in 60: c.step(.016)
		if a.size() > 5:
			var o := MeshInstance3D.new(); var b := CylinderMesh.new(); b.top_radius = .07; b.bottom_radius = .035; b.height = .05; o.mesh = b; root.add_child(o)
			var g := []; for h in ["handL", "handR"]: g.append(c.sk.global_transform * (c._gp(c.rest[h]) * Vector3(0, -.05, .02)))
			o.position = (g[0] + g[1]) / 2 if a[5].split(",")[i % a[5].split(",").size()] != "gulp" else g[1]; prints(w, s, "pelvis", (c.sk.global_transform * (c._gp(c.rest.pelvis) * Vector3(0, -.062, -.05))).y - c.position.y, "hands", g[0] - g[1])
		i += 1
	for z in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
