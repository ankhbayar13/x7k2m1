# Төгсгөлийн загваруудыг ойроос: godot --resolution 1600x900 -s shotzam.gd -- гаралт.png файл тор,тор... эргэлт төвY өндөр [алхам]
extends SceneTree
const Foe := preload("res://foe.gd")
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X; RenderingServer.set_default_clear_color(Color(0.60, 0.60, 0.62)); await process_frame; await process_frame
	var g: Node3D = load("res://env/%s.glb" % a[1]).instantiate(); var h := float(a[5]); var W := a[2].split(","); var Y := a[3].split(","); var n := maxi(W.size(), Y.size()); var w := h * root.size.x / float(root.size.y); var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = h; root.add_child(cam); cam.position = Vector3(0, float(a[4]), 60); cam.far = 200; cam.current = true
	var F := Foe.new(); var m := ShaderMaterial.new(); m.shader = F._shader("x", F.CODE.replace("GAMMA", "1.3")); var l := ShaderMaterial.new(); l.shader = F._shader("l", F.LINE); m.next_pass = l if h < 6 else null
	for i in n:
		var p := Node3D.new(); root.add_child(p); p.position.x = (i + .5 - n / 2.0) * w / n; p.rotation_degrees.y = float(Y[i % Y.size()])
		for q in g.get_children(): if W[i % W.size()] == "all" or String(q.name) in W[i % W.size()].split("+"): var x := MeshInstance3D.new(); x.mesh = q.mesh; x.material_override = m; p.add_child(x); x.position = q.position
	for z in 4: await process_frame
	root.get_texture().get_image().save_png(a[0]); quit()
