# Талбай, камерын тохируулгыг шалгах зураг: godot --fixed-fps 60 --resolution 1688x780 -s shotfield.gd -- хавтас
extends "res://shotdemo.gd"
func put(x: float, z: float, y: float) -> void: D.hero.position = D.field.solve(Vector3(x, 0, z)); D.yaw = y; D.v = Vector3.ZERO; D.look = D.hero.position
func slide(n: String, val: float) -> void:   # тохируулагчийг хуруугаар чирнэ
	var b: Rect2 = D.bar(n); var w: Array = D.KNOB[n]; tap(5, b.get_center(), true); drag(5, Vector2(b.position.x + b.size.x * (val - w[1]) / (w[2] - w[1]), b.get_center().y)); tap(5, b.get_center(), false); await wait(40); print(n, " ", D.knob[n])
func _initialize() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); await snap(o + "/f0.png")
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k)
	if OS.get_cmdline_user_args().size() > 1: await roam(j, k); return   # 2 дахь аргумент: зураггүй, мөргөлдөх шалгалт
	put(1.2, 0.0, 90); tap(0, j, true); drag(0, j + Vector2(26, 0) * k); await wait(40); await snap(o + "/f1.png")
	tap(0, j, false); await wait(30); await snap(o + "/f2.png")
	await slide("tilt", 20.0); await slide("dist", 4.0); await snap(o + "/f3.png"); put(3.4, -3.0, 0); await wait(60); await snap(o + "/f4.png")
	await slide("tilt", 75.0); await slide("dist", 9.0); await snap(o + "/f5.png")
	await slide("tilt", 45.0); await slide("dist", 5.0); put(-10.9, -8.9, 60); await wait(40); await snap(o + "/f6.png")
	quit()
func roam(j: Vector2, k: float) -> void:
	# зах руу, мод руу гүйлгэж шалгах
	D.peace = 999.0; var bad := 0; var mx := 0.0; var rng := RandomNumberGenerator.new(); rng.seed = 3
	for t in 40:
		tap(0, j, true); drag(0, j + Vector2.from_angle(rng.randf() * TAU) * 60 * k); await wait(12)
		if t % 3 == 0: D.do("dodge")
		await wait(12); tap(0, j, false); var q := Vector2(D.hero.position.x, D.hero.position.z); mx = maxf(mx, q.length())
		for s in D.field.solid: if q.distance_to(s[0]) < s[1] + 0.1: bad += 1
	print("max r ", mx, " in tree ", bad); print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); quit()
func gear() -> void:   # GEAR='{"worn": {"head": "malgai"}, "lvl": {"malgai": 2}, "picks": {"hp": 1}, "all": true}': тэнцвэр шалгахад хувцас, түвшин, цохилт, шагналыг тохируулна
	if not OS.has_environment("GEAR"): return
	var g: Dictionary = JSON.parse_string(OS.get_environment("GEAR")); for s in g.get("worn", {}): D.bag.worn[s] = g.worn[s]
	for n in g.get("lvl", {}): D.bag.lvl[n] = int(g.lvl[n])
	for k in g.get("picks", {}): D.chad.picks[k] = int(g.picks[k])
	if g.has("all"): D.hongor.state = "saved"; D.tseej.done = g.all
	D.chad.known = D.chad.strikes(); D.hp = D.bag.stat("hp")
