# Дүрүүдийн гарыг ойроос: godot --resolution 1600x900 -s shothuruu.gd -- гаралт.png өндөр дүр:гар:өнцөг[:төлөв[:налуу]],...   дүр: jangar munkh tseej hongor hun0..3; гар: L R, B бүтэн бие; төлөв: bare armed fist sit ride aim, дохионы нэр (POSE, GEST), эсвэл хөдөлгөөн: walk@0.3 hit1@0.5 ...
# Нүд бүр өөрийн ертөнцтэй (SubViewport). COLS=4 нэг мөрөнд хэд
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; await process_frame; await process_frame
	var L := a[2].split(","); var n := L.size(); var cols := mini(n, int(OS.get_environment("COLS")) if OS.has_environment("COLS") else 4); var rows := ceili(n / float(cols)); var c0 := Vector2i(root.size.x / cols, root.size.y / rows)
	for i in n:
		var e := L[i].split(":"); var who := e[0]; var c: Node3D; var V := SubViewport.new(); V.size = c0; V.own_world_3d = true; V.msaa_3d = Viewport.MSAA_4X; V.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(V)
		var we := WorldEnvironment.new(); we.environment = Environment.new(); we.environment.background_mode = Environment.BG_COLOR; we.environment.background_color = Color(0.36, 0.43, 0.39); V.add_child(we)
		if OS.has_environment("PC_TEST"): we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; we.environment.ambient_light_color = Color(.75, .8, .9); we.environment.ambient_light_energy = .9; we.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC; var sun := DirectionalLight3D.new(); V.add_child(sun); sun.rotation_degrees = Vector3(-42, -28, 0); sun.light_energy = 1.9; sun.light_color = Color(1., .93, .82)   # компьютерын хувилбар
		if who.begins_with("hun"): c = load("res://d3/hun3d.gd").make(int(who.substr(3)))
		else: c = load("res://d3/%s3d.gd" % who).new()
		V.add_child(c); c.set_process(false); c.scale = Vector3.ONE; var s := e[3] if e.size() > 3 else "bare"; c.armed = s != "bare" and s != "fist" and s != "sit" and s != "ride"
		if s == "sit": c.seat = true
		if s == "ride": c.ride = true
		var g: Dictionary = {}   # ярианы дохио
		if "POSE" in c and c.POSE.has(s): g = c.POSE[s]
		elif load("res://munkh.gd").GEST.has(s): g = load("res://munkh.gd").GEST[s]; c.armed = s == "show"
		elif s == "aim": g = load("res://sling.gd").AIM
		if not g.is_empty(): c.gesture(g); c.hold_w = 1.0
		if "@" in s: c.anim = s.split("@")[0]; c.t = float(s.split("@")[1])
		if s == "fist": c.hand = [0, 0]; c.hands()
		if who == "jangar" and s == "bare": c.hand = [2, 2]; c.hands()
		c.pose(); c.pose(); if s == "fist": c.hand = [0, 0]; c.hands()
		if who == "jangar" and s == "bare": c.hand = [2, 2]; c.hands()
		var p := Vector3(0, .5, 0); var h := 1.12
		if e[1] in ["L", "R"]: p = c.sk.get_bone_global_pose(c.rest["hand" + e[1]]) * Vector3(0, -.035, .01); h = float(a[1])
		var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = h; V.add_child(cam); var q := Basis.from_euler(Vector3(deg_to_rad(-float(e[4]) if e.size() > 4 else 0.0), deg_to_rad(-float(e[2])), 0)); cam.transform = Transform3D(q, p + q * Vector3(0, 0, 3)); cam.near = 3.0 - (.16 if e[1] != "B" else 2.0); cam.current = true
		var T := TextureRect.new(); T.texture = V.get_texture(); T.position = Vector2(i % cols * c0.x, i / cols * c0.y); root.add_child(T)
	for z in 5: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
