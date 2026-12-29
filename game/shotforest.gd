# Ойн талбайн зураг: godot --fixed-fps 60 --resolution 1688x780 -s shotforest.gd -- хавтас [нэр,нэр...]   (нэр: доорх AT)
extends "res://shotfield.gd"
const AT := {"start": [.9, -.7, 30, 48, 5.6], "start_low": [.9, -.7, 150, 18, 6], "bridge": [-2.6, -15.2, 180, 40, 7], "edge": [0.2, -26.5, 180, 30, 7], "fork1": [1.0, -30.0, 180, 45, 7], "fork2": [-2.5, -41.0, 180, 35, 7], "fork3": [2.5, -52.0, 180, 30, 7], "ger": [0.4, -73.6, 180, 30, 7], "vine": [4.6, -80.4, 180, 35, 6], "foot": [-6.6, -93.4, 180, 25, 7], "mid": [-5.0, -98.6, 180, 30, 7], "top": [-4.6, -103.4, 180, 25, 7], "topsouth": [-4.6, -102.4, 0, 20, 7], "detour": [12.0, -99.0, 180, 35, 7], "shop": [5.0, -115.4, 180, 30, 7], "chest": [-6.0, -117.4, 210, 28, 8], "dock": [1.6, -122.6, 180, 35, 7], "ruin": [-2.6, -123.6, 180, 35, 7], "cub": [3.0, -132.2, 180, 40, 6], "north": [0, -140, 180, 28, 7], "statue": [0, -147.6, 180, 25, 7], "gorge": [0, -158, 180, 25, 7], "boss": [0, -167.5, 180, 35, 9], "glen": [9.4, -152.8, 150, 40, 6], "aman": [0, -180, 180, 28, 7], "seer": [-2.0, -191.4, 180, 40, 8], "land1": [0, -204, 180, 30, 8], "land2": [0, -222, 180, 45, 9], "land3": [0, -238, 180, 30, 8], "gate": [0, -249.6, 180, 25, 8], "gorge2": [0, -258, 180, 25, 7], "deep": [1.2, -263.6, 180, 35, 9], "road": [-0.6, -275, 180, 30, 7], "rim": [-1.2, -291.4, 180, 20, 7]}
func _initialize() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; var only: PackedStringArray = OS.get_cmdline_user_args()[1].split(",") if OS.get_cmdline_user_args().size() > 1 else PackedStringArray(AT.keys())
	D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 9999.0; D.munkh.state = "off"; D.hongor.state = "off"; D.tseej.state = "off"
	if only[0] == "map": await overview(o); return
	for n in only:
		var w: Array = AT[n]; put(w[0], w[1], w[2]); D.knob = {"tilt": w[3], "dist": w[4]}; await wait(45); D.hero.rotation_degrees.y = w[2]; await snap(o + "/" + n + ".png")
		print(n, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	quit()
func overview(o: String) -> void:   # бүх талбай дээрээс: манан, сонголтыг унтраана
	var F: Node3D = D.field; D.set_process(false); D.bag.warm(); D.ui.visible = false; D.mob.visible = false; D.hero.visible = false; for w in D.bag.lying: w[1].visible = false
	for m in F.mats: m.shader.code = m.shader.code.replace("smoothstep(9. * reach, 17. * reach,", "smoothstep(900., 1700.,"); m.set_shader_parameter("hero", Vector3(0, 60, 80)); m.set_shader_parameter("eye", Vector3(0, 90, 80))
	for v in F.veg: F._fill(v, v[3], range(F.CX * int(F.map.cz))); if v[4]: v[4].visible_instance_count = 0
	var c := Camera3D.new(); root.add_child(c); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = 58; c.far = 200; c.position = Vector3(0, 70, 20); c.rotation_degrees.x = -58; c.position = Vector3(0, 1, -19.5) + c.basis.z * 90; c.current = true; await wait(4); await snap(o + "/map.png"); quit()
