# Ойн талбайн зураг: godot --fixed-fps 60 --resolution 1688x780 -s shotforest.gd -- хавтас [нэр,нэр...]   (нэр: доорх AT)
extends "res://shotfield.gd"
const AT := {"start": [.9, -.7, 30, 48, 5.6], "start_low": [.9, -.7, 150, 18, 6], "cliff": [-8.6, -7.6, 180, 30, 8], "ovoo": [-9.6, -11.2, 120, 45, 6], "deer": [10.9, -9.4, 60, 25, 6], "bridge": [-2.6, -15.2, 180, 40, 7], "ford": [10.4, -16.2, 120, 45, 6], "ancient": [-8.0, -23.2, 240, 25, 9], "log": [10.6, -29.9, 180, 40, 6.5], "gate": [-.5, -33.6, 180, 25, 8], "boss": [0, -39.5, 180, 40, 10], "high": [3.6, -29, 0, 78, 10], "low": [2.2, -5.4, 180, 15, 10], "behind": [-9.0, -14.6, 60, 30, 6], "wood": [-6, -36, 90, 48, 5.6]}
func _initialize() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; var only: PackedStringArray = OS.get_cmdline_user_args()[1].split(",") if OS.get_cmdline_user_args().size() > 1 else PackedStringArray(AT.keys())
	D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 9999.0; D.munkh.state = "off"
	if only[0] == "map": await overview(o); return
	for n in only:
		var w: Array = AT[n]; put(w[0], w[1], w[2]); D.knob = {"tilt": w[3], "dist": w[4]}; await wait(45); D.hero.rotation_degrees.y = w[2]; await snap(o + "/" + n + ".png")
		print(n, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
func overview(o: String) -> void:   # бүх талбай дээрээс: манан, сонголтыг унтраана
	var F: Node3D = D.field; D.set_process(false); D.bag.warm(); D.ui.visible = false; D.mob.visible = false; D.hero.visible = false; for w in D.bag.lying: w[1].visible = false
	for m in F.mats: m.shader.code = m.shader.code.replace("smoothstep(9., 17.,", "smoothstep(900., 1700.,"); m.set_shader_parameter("hero", Vector3(0, 60, 80)); m.set_shader_parameter("eye", Vector3(0, 90, 80))
	for v in F.veg: F._fill(v, v[3], range(F.CX * F.CZ)); if v[4]: v[4].visible_instance_count = 0
	var c := Camera3D.new(); root.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 58; c.far = 200; c.position = Vector3(0, 70, 20); c.rotation_degrees.x = -58; c.position = Vector3(0, 1, -19.5) + c.basis.z * 90; c.current = true; await wait(4); await snap(o + "/map.png"); quit()
