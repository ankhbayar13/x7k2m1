# Тулааныг эхнээс нь дуустал ажиллуулж шалгах: -- хавтас win|lose [зураггүй бол none]
extends "res://shotfield.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; var pic := a.size() < 3; seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(6); D.f3.pick = "side"; D.hero.look = OS.get_environment("LOOK") if OS.has_environment("LOOK") else "deel"; D.peace = 0.0; var i := 0
	put(-1.2, 1.4, -90); var n := 0
	if pic: await wait(16); await snap(o + "/w%02d.png" % i); i += 1
	while D.trans < 0.0 and n < 600:
		n += 1; await wait(1)
		if pic and n == 28: await snap(o + "/w%02d.png" % i); i += 1
	print("touch after ", n, " at ", D.hero.position); var was: Vector3 = D.hero.position
	for f in [8, 14, 18, 14, 14]: await wait(f); if pic: await snap(o + "/w%02d.png" % i); i += 1
	n = 0; var seen := {}
	while D.fight and n < 3600:
		n += 1; await wait(1); var m: Node3D = D.mob; var ad: float = absf(m.position.x - D.hero.position.x)
		if a[1] == "win" and D.over <= 0.0 and D.trans < 0.0:
			if m.act == "wind_leap" and m.t > 0.4 and not D.low: D.do("duck")
			elif D.low and m.act == "rest": D.do("duck")
			elif m.act == "wind_sweep" and m.t > 0.5 and D.hero.lift < 0.01: D.do("jump")
			elif not m.act.begins_with("wind") and not m.act in ["leap", "sweep"]:
				if ad > 0.95: joy_to(signf(m.position.x - D.hero.position.x))
				else: joy_to(0.0); if not D.hero.busy(): D.do("hit")
			if m.act.begins_with("wind") or m.act in ["leap", "sweep"]: joy_to(0.0)
		var key: String = m.act + ("_" + D.hero.act_name if D.hero.act_name in ["hit3", "hurt", "down", "win"] else "") + ("_t" if D.trans >= 0.0 else "")
		if pic and not seen.has(key) and (m.t > 0.16 or m.act == "hurt") and i < 24: seen[key] = 1; await snap(o + "/w%02d.png" % i); i += 1; print(i - 1, " ", key)
	joy_to(0.0); await wait(60); print("end n=", n, " mob on ", D.mob.on, " back ", D.hero.position.distance_to(was), " hp ", D.hp, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); quit()
func joy_to(x: float) -> void: D.joy = Vector2(x, 0)
