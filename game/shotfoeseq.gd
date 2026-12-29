# Мангасын хөдөлгөөний үеүүд: godot --resolution 1700x900 --fixed-fps 60 -s shotfoeseq.gd -- гаралт.png төрөл "үйлдэл:хугацаа,хугацаа..;үйлдэл:.." [өнцөг]. "hurt1" гэвэл хүч 1; knock, die шидэгдэнэ
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var w := Node3D.new(); root.add_child(w); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.45, 0.58, 0.45); w.add_child(e); await process_frame
	var R := a[2].split(";"); var z := DisplayServer.window_get_size(); var h := 1.35; var W := h * R.size() * z.x / float(z.y); var ang := float(a[3]) if a.size() > 3 else -35.0
	for r in R.size():
		var q := R[r].split(":"); var T := q[1].split(","); var act := q[0]; var f := 0; if act.right(1) in ["0", "1", "2"]: f = int(act.right(1)); act = act.left(-1)
		for i in T.size():
			var m: Node3D = load("res://foe_%s.gd" % a[1]).new(); w.add_child(m); if a[1] == "ervee" and act not in ["rest", "hurt"]: m.lift = m.HIGH * (1.0 if act != "die" else 0.0)
			for k in 30: m.step(1.0 / 60.0)
			m.play(act); m.vel = {"walk": 0.5, "run": 1.3}.get(act, 0.0)
			if act in ["hurt", "knock", "die"]: m.struck(f, [-1.0, 1.0][i % 2] if f < 2 and OS.has_environment("ALT") else -1.0 if f < 2 else 0.0)
			if act in ["knock", "die"]: m.toss(3.0)
			var n := int(float(T[i]) * 60.0); for k in n: m.step(1.0 / 60.0)
			m.position = Vector3(((i + .5) / T.size() - .5) * W, (R.size() - 1 - r) * h, 0); m.rotation_degrees.y = ang
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = h * R.size(); c.position = Vector3(0, h * R.size() / 2 - 0.2, 9); w.add_child(c); c.current = true
	for k in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
