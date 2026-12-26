# Дайсны загварыг 4 талаас харах: godot --resolution 1600x900 -s shotfoe.gd -- гаралт.png нэр [үйлдэл хугацаа] [ойртуулах y өндөр]
extends SceneTree
const UPB := {"torso": "pelvis", "head": "torso", "jaw": "head", "beard": "jaw", "mane": "head", "uarmL": "torso", "uarmR": "torso", "farmL": "uarmL", "farmR": "uarmR", "capeL": "torso", "capeR": "torso", "club": "farmR", "thighL": "pelvis", "thighR": "pelvis", "shinL": "thighL", "shinR": "thighR", "footL": "shinL", "footR": "shinR", "skF": "pelvis", "skB": "pelvis", "skL": "pelvis", "skR": "pelvis"}
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var w := Node3D.new(); root.add_child(w); var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color(0.45, 0.55, 0.57); w.add_child(e)
	var y := float(a[4]) if a.size() > 4 else 0.5; var h := float(a[5]) if a.size() > 5 else 1.12; var z := DisplayServer.window_get_size(); var asp := z.x / float(z.y); var i := 0
	for r in [0, -45, -90, 180]:
		var f: Node3D
		if ResourceLoader.exists("res://foe_%s.gd" % a[1]): f = load("res://foe_%s.gd" % a[1]).new()
		else: f = load("res://foe.gd").new(); f.rig(a[1], UPB, 0.0028)
		if a.size() > 3 and f.kind != "": f.play(a[2]); f.step(float(a[3]))
		w.add_child(f); f.position.x = (i - 1.5) * h * asp / 4.0; f.rotation_degrees.y = r; i += 1
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = h; c.position = Vector3(0, y, 9); w.add_child(c); c.current = true
	for k in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
