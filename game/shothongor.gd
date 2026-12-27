# Хонгор, хүмүүс, морины загвар: godot --resolution 1600x900 -s shothongor.gd -- гаралт.png дүр,... эргэлт,... төвY өндөр [төлөв,...] [сэтгэл,...]
# дүр: hongor hun0 hun1 hun2 horse ride jangar; төлөв: stand armed hit1 walk run, POSE-ийн нэр, морьд idle walk gallop rear bow
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X; RenderingServer.set_default_clear_color(Color(0.60, 0.60, 0.62)); await process_frame; await process_frame
	var W := a[1].split(","); var Y := a[2].split(","); var S := (a[5] if a.size() > 5 else "stand").split(","); var M := (a[6] if a.size() > 6 else "calm").split(","); var n := maxi(maxi(W.size(), Y.size()), maxi(S.size(), M.size())); var h := float(a[4]); var w := h * root.size.x / float(root.size.y); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = h; root.add_child(cam); cam.position = Vector3(0, float(a[3]), 9); cam.current = true
	for i in n:
		var k := W[i % W.size()]; var s := S[i % S.size()]; var p := Vector3((i + .5 - n / 2.0) * w / n, 0, 0); var y := float(Y[i % Y.size()]); var H: Node3D = null
		if k in ["horse", "ride"]:
			H = load("res://horse.gd").new(); root.add_child(H); H.position = p; H.rotation_degrees.y = y; H.gait = "idle" if s in ["stand", "armed", "hit1"] else s; H.vel = {"walk": 1.0, "gallop": 4.0}.get(s, 0.0); for z in 37: H.step(0.03)
			if k == "horse": continue
		var c: Node3D = load("res://d3/hun3d.gd").make(int(k[3])) if k.begins_with("hun") else load("res://d3/%s3d.gd" % ("hongor" if k == "ride" else k)).new(); root.add_child(c); c.set_process(false); c.rotation_degrees.y = y; c.position = p; c.armed = s in ["armed", "hit1"]
		if k == "ride": c.ride = true; c.rush = 1.0 if s == "gallop" else 0.0; H.seat(c)
		if "POSE" in c and c.POSE.has(s): c.gesture(c.POSE[s]); c.hold_w = 1.0
		if s in ["walk", "run"] and k != "ride": c.vel = 0.85 if s == "walk" else 2.3; for z in 40: c.step(0.02)
		if s == "hit1": c.act("hit1"); c.act_t = 0.20
		c.face.mood = M[i % M.size()]; c.face.snap(); c.pose(0.01)
	for z in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
