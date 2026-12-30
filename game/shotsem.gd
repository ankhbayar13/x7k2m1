# Мангасын мэдрэхүй, сэм мөлхөх, чулуугаар сатааруулах, навчны отолт, хосолсон тулаан: godot --fixed-fps 60 --resolution 1266x585 -s shotsem.gd -- хавтас [none] (зураггүй бол --headless)
extends "res://shotfield.gd"
var bad := 0; var pic := false; var o := ""; var i := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(n: String) -> void: if pic: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/s%02d_%s.png" % [o, i, n]); RenderingServer.render_loop_enabled = false; i += 1
func press(b: String) -> void: var p: Vector2 = (D.f3 if D.f3.on else D).buttons()[b][0]; tap(1, p, true); await wait(1); tap(1, p, false)
func setup(f: Node3D, from: Vector2, face: float) -> void:   # from: мангасаас Жангар хаана (м), face: мангас хаашаа харна (градус)
	D.peace = 0.0; f.on = true; f.visible = true; f.position = f.home; f.goal = f.home; f.act = "idle"; f.t = -30.0; f.mind = ""; f.sus = 0.0; f.lost = 0.0; f.run = Vector3.ZERO; f.rotation_degrees.y = face; var to := -from; put(f.home.x + from.x, f.home.z + from.y, rad_to_deg(atan2(to.x, to.y))); D.low = false; D.munkh.body.position = D.field.solve(D.hero.position + Vector3(from.x, 0, from.y).normalized() * .7); D.munkh.trail = []; D.nums.clear(); await wait(3)
func done_() -> void:
	D.joy = Vector2.ZERO; var n := 0
	while (D.f3.on or D.trans >= 0.0) and n < 1500: await wait(1); n += 1; if D.f3.on and D.mhp > 0.0 and D.f3.state == "fight" and D.over <= 0.0: D.f3._hurt(9999, 0.0, "smash")
	D.low = false; await wait(5)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = a.size() < 2; seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); if not pic: root.size = Vector2i(1688, 780)
	await wait(6); if not pic: root.size = Vector2i(1690, 780); await wait(4)
	D.munkh.state = "follow"; D.ehlel.fought = true; D.zaa.all_(); RenderingServer.render_loop_enabled = false
	for f in D.foes.all: f.on = false; f.wait = 1e9; f.visible = false
	var f: Node3D = D.foes.all.filter(func(q): return q.kind == "yast" and q.guard == "" and q.home.z < -70.0 and q.home.z > -75.0)[0]; f.home.x = 1.0; var z: Vector3 = f.home
	# 1. ардаас нь гүйвэл сонсоно, мөлхвөл анзаарахгүй
	await setup(f, Vector2(0, 3.6), 180.0); D.joy = Vector2(0, -1); var n := 0; while f.mind == "" and n < 90: await wait(1); n += 1
	ok(f.mind == "?" and not D.f3.on, "running behind it is heard after %.2f s" % (n / 60.0)); D.joy = Vector2.ZERO; await wait(30); await shoot("huh"); await wait(20); ok(f.global_basis.z.z > 0.2 or f.mind == "!", "turns to the noise")
	await setup(f, Vector2(0, 2.8), 180.0); await press("duck"); await wait(20); D.joy = Vector2(0, -1); n = 0; var most := 0.0
	while f.position.distance_to(D.hero.position) > .92 and n < 600 and not D.f3.on: await wait(1); n += 1; f.t = minf(f.t, .5); most = maxf(most, f.sus); if n == 60: await shoot("creep")
	D.joy = Vector2.ZERO; ok(f.mind == "" and most < .3 and not D.f3.on, "crept up unseen, suspicion %.2f, %.1f s" % [most, n / 60.0]); await press("hit"); n = 0
	while not D.f3.on and n < 60: await wait(1); n += 1
	var hp: float = D.mhp; ok(D.f3.on and D.f3.first and hp <= D.f3.full * .80, "sneak hit takes %d of %d" % [D.f3.full - hp, D.f3.full]); await wait(12); await shoot("sneak"); ok(D.f3.m.act == "knock", "thrown down"); await done_()
	# 2. урдаас нь: алхвал харна, суусан бол холоос харахгүй
	await setup(f, Vector2(0, 3.0), 0.0); n = 0; while f.mind != "!" and n < 200: await wait(1); n += 1; f.t = minf(f.t, .5)
	ok(f.mind == "!", "sees him in front after %.2f s" % (n / 60.0)); D.peace = 9.0; await wait(60)
	await setup(f, Vector2(0, 2.6), 0.0); D.low = true; f.sus = 0.0; await wait(60); ok(f.mind != "!", "crouching in front at 2.6 m not seen: %.2f" % f.sus)
	# 3. нуруугаараа зугтвал гэнэт дайрна
	await setup(f, Vector2(0, 2.0), 0.0); f.play("alert"); f.sus = 1.0; D.joy = Vector2(0, .5); n = 0; while not D.f3.on and n < 500: await wait(1); n += 1; f.sus = 1.0; f.lost = 0.0
	D.joy = Vector2.ZERO; ok(D.f3.on, "caught after %.1f s" % (n / 60.0)); await wait(70); ok(D.f3.m.act.begins_with("wind") or D.f3.m.act == "roll", "it strikes first: " + D.f3.m.act); await done_()
	# 4. чулуу
	await setup(f, Vector2(0, 4.6), 0.0); ok(not D.buttons().has("use"), "no stone button when standing"); await press("duck"); await wait(12); ok(D.buttons().has("use") and D.using().use() == "Чулуу", "stone button"); await shoot("stone"); await press("use"); await wait(45); ok(f.mind == "?", "goes to look"); var g: Vector3 = f.goal; await wait(150); await shoot("lured"); ok(f.position.distance_to(g) < 1.2 and f.position.distance_to(z) > 1.0, "walked to the noise %.1f" % f.position.distance_to(z)); ok(not D.buttons().has("use"), "stone rests"); f.on = false; f.visible = false; D.low = false
	# 5. навчны отолт
	D.ehlel.won.clear(); D.ehlel._sync(); for q in D.foes.all: if q.guard != "navch": q.on = false; q.visible = false
	var m: Node3D = D.ehlel.gang.navch[0]; put(m.home.x, m.home.z + 5.0, 180); D.peace = 0.0; await wait(20); ok(m.hid and not m.visible and D.ehlel.heaps.has("navch"), "hidden in the leaves"); await shoot("heap"); D.joy = Vector2(0, -1); n = 0; while not D.f3.on and n < 400: await wait(1); n += 1
	D.joy = Vector2.ZERO; ok(D.f3.on and D.f3.m == m, "jumps out"); await wait(15); await shoot("out"); await done_(); ok("navch" in D.ehlel.won and D.ehlel.heaps.is_empty(), "won, leaves gone")
	# 6. хосолсон тулаан, тоглогч шиг
	D.ehlel._sync(); for q in D.foes.all: if q.guard != "yast2": q.on = false; q.visible = false
	m = D.ehlel.gang.yast2[0]; put(m.home.x, m.home.z + 2.5, 180); D.peace = 0.0; D.garalt.seen = ["yast", "navch"]; D.mob = m; D.f3.touch(m, false); await wait(60); var T: Node3D = D.f3; ok(T.pal != null and T.pal.visible, "two at once"); n = 0; var swaps := 0; var was: Node3D = T.m; var hurt := 0; var hp0: float = D.hp; var pals := 0; var worst := 9.0; var off := 0; var two := 0
	while T.on and n < 60 * 100:
		await wait(1); n += 1; if not T.on: break
		if T.m != was and T.pal: swaps += 1
		was = T.m; if D.hp < hp0: hurt += 1
		hp0 = D.hp; D.joy = Vector2.ZERO; if T.pal: two += 1; if T.pal_gap() < 1.2: pals += 1
		if T.pal: if D.cam.is_position_behind(T.pal.position) or not Rect2(Vector2.ZERO, D.size).has_point(D.at(T.pal.position + Vector3(0, .4, 0))): off += 1
		if n in [90, 200, 330, 500, 700]: await shoot("pair")
		if T.state != "fight" or D.over > 0.0: continue
		var k: String = T.m.act; var busy: bool = D.hero.busy() and D.hero.act_t < .24; var w: Vector3 = T.to
		if k in ["wind_leap", "wind_roll"] and T.m.t > .62 and absf((-T.to).cross(T.aim).y) * T.gap < .55: w = T.aim.cross(Vector3.UP); D.joy = Vector2(w.dot(T.right()), -w.dot(T.ahead())); await wait(1); await press("dodge")
		elif k == "wind_sweep" and T.m.t > .6: await press("jump")
		elif k in ["leap", "roll", "sweep", "wind_leap", "wind_roll", "wind_sweep"]: pass
		elif T.gap > 1.1 and T.pal_gap() > 1.1: D.joy = Vector2(w.dot(T.right()), -w.dot(T.ahead()))
		elif not busy: await press("hit")
	print("pair: %.1f s, hp %d, foe %d, swaps %d, hurt %d, second near %d, second off the screen %d of %d" % [n / 60.0, D.hp, D.mhp, swaps, hurt, pals, off, two]); ok(swaps >= 2 and "yast2" in D.ehlel.won, "both beaten"); ok(off < two * .25, "both seen")
	print("bad ", bad); quit()
