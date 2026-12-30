# Ойн аварга, анхны уулзалтаас эхлээд: godot --fixed-fps 60 --resolution 1266x585 -s shotavarga.gd -- хавтас win|lose|naive|body|talk|skip|scene [none] (зураггүй бол --headless)
# win: сануулгыг дагана, 3-р үед исгэрүүлж, үсэрч зангилааг цохино; naive: сануулга харгалзахгүй; body: зогссон үед нь биеийг нь цохино (хаагдах ёстой); talk: ойгоор ойртохоос эхлээд; skip: «Алгасах»; scene: зөвхөн анхны уулзалт.
# SEED, HP=.7 (үлдэх амь), SLING=1, HONGOR=1 (сүүлийн тулаанд орж ирнэ), BR=0|1 (яаран буцсан, хүргэж дуусгасан), WOLF=1 (бэлтрэгт борц өгсөн), REST=1, EVERY=n, FROM=сек, ONLY=үсэг (зөвхөн ийм нэртэй зураг)
extends "res://shotfield.gd"
var i := 0; var seen := {}; var bad := 0; var pic := false; var a: PackedStringArray
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(key: String) -> void:
	if not pic or OS.has_environment("ONLY") and not key.contains(OS.get_environment("ONLY")): return
	RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/a%03d_%s.png" % [a[0], i, key]); RenderingServer.render_loop_enabled = false; i += 1
func press(b: String) -> void:
	var B: Dictionary = D.f3.buttons(); if not B.has(b): return
	var p: Vector2 = B[b][0]; tap(1, p, true); await wait(1); tap(1, p, false)
func go(w: Vector3) -> void: D.joy = Vector2(w.dot(D.f3.right()), -w.dot(D.f3.ahead())).normalized() if w.length() > 0.05 else Vector2.ZERO
func watch(name_: String, skip := false) -> void:   # үзэгдлийг мөр мөрөөр нь
	var S: Node3D = D.saga; ok(S.on and S.name_ == name_, "scene " + name_); var n := 0; if skip: await wait(40); S.tap(D.munkh.skip_box().get_center()); await wait(1)
	while S.on and S.name_ == name_ and n < 9000:
		await wait(1); n += 1; if not S.on or S.name_ != name_: break
		if pic: var ky := "%s%d_%s_%d" % [name_, S.line, S.L()[6], int(S.t / 0.4)]; if not seen.has(ky) and (S.L()[0] == "hush" or int(S.t / 0.4) in [1, 4]): seen[ky] = 1; await shoot(ky)
		if S.on and S.full and S.t > 1.3: S.tap(D.size / 2)
	ok(not S.on or S.name_ != name_, "scene over %.1f s" % (n / 60.0))
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); var how := a[1]; pic = a.size() < 3; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4); D = load("res://demo.tscn").instantiate(); root.add_child(D); if not pic: root.size = Vector2i(1688, 780)
	await wait(6)
	if not pic: root.size = Vector2i(1690, 780); await wait(4)
	gear(); D.ehlel.fought = true; D.ehlel.won = D.ehlel.GUARDS.map(func(g): return g.id); D.ehlel._sync(); D.zaa.all_()
	D.peace = 0.0; RenderingServer.render_loop_enabled = false; var A: Node3D = D.foes.avarga(); var o := Vector2(A.home.x, A.home.z); var T: Node3D = D.f3; for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	if how == "talk":
		put(o.x, o.y + 5.0, 180); D.munkh.body.position = D.hero.position; await wait(40); D.joy = Vector2(0, -1); await wait(120); ok(not D.saga.on and not T.on and D.hero.position.z > o.y + 0.8, "without Munkh no fight, z %.2f" % (D.hero.position.z - o.y)); D.joy = Vector2.ZERO
	if OS.has_environment("HONGOR"): D.hongor.state = "saved"; D.hongor.freed = true; D.hongor.gone = true; D.ard.brought = int(OS.get_environment("BR")) if OS.has_environment("BR") else 1
	if OS.has_environment("WOLF"): D.gol.gave = 1
	D.munkh.state = "follow"; put(o.x + 0.3, o.y + 6.4, 180); D.munkh.body.position = D.field.solve(Vector3(o.x - 0.4, 0, o.y + 7.2)); D.munkh.trail = []; await wait(60); await shoot("map"); ok(A.act == "tree", "stands like a tree: " + A.act)
	var n := 0; D.joy = Vector2(0, -1)
	while not D.saga.on and n < 400: await wait(1); n += 1
	D.joy = Vector2.ZERO; await watch("meet", how == "skip"); ok(T.on and T.B == T.B4 and D.mob == A and not D.fight, "straight into the fight from behind"); if how == "scene": print("bad ", bad); quit(); return
	if OS.has_environment("HP"): D.mhp *= float(OS.get_environment("HP"))
	if OS.has_environment("REST"): D.hongor.side = -1.0; D.hongor._rest()   # шууд 3-р үе: Хонгор ард өвдөглөсөн
	var B: Node3D = T.B; var hits := {}; var hp0: float = D.hp; var acts := {}; n = 0; var closed := 0; var taps := 0; var perf := 0; var fur := 0.0; var out := 0.0; var big := 0; var off := 0; var tris := 0; var draws := 0; var every := int(OS.get_environment("EVERY")) if OS.has_environment("EVERY") else 0; var from := float(OS.get_environment("FROM")) if OS.has_environment("FROM") else 0.0; var smart := how in ["win", "skip", "talk", "body"]
	var W: Array = D.foes.DATA.avarga.wind; var stoned := 0; var least := 9.0
	while T.on and n < 60 * 220:
		n += 1; await wait(1); if D.saga.on: if D.saga.name_ == "heal": break
		if D.saga.on: await watch(D.saga.name_); hp0 = D.hp; ok(T.on, "fight goes on"); continue
		if not T.on: break
		var m: Node3D = A; var h: Node3D = D.hero; var gap: float = T.gap; var to: Vector3 = T.to; if m.t < 0.02: acts[m.act] = acts.get(m.act, 0) + 1
		if D.hp < hp0: hits[m.act] = hits.get(m.act, 0) + 1
		if T.dodged < 0.02: perf += 1
		if m.act == "stun" and m.t < .03: stoned += 1
		hp0 = D.hp; fur = maxf(fur, Vector2(h.position.x - T.mid.x, h.position.z - T.mid.z).length()); out = maxf(out, Vector2(m.position.x - T.mid.x, m.position.z - T.mid.z).length()); least = minf(least, gap)
		if T.state == "fight" and D.over <= 0.0: big += 1; var s: Vector2 = D.at(m.position + Vector3(0, 1.6, 0)); if D.cam.is_position_behind(m.position) or not Rect2(Vector2.ZERO, D.size).has_point(s): off += 1
		go(Vector3.ZERO); var k: float = D.foes.DATA.avarga.haste[m.stage]
		if T.state == "fight" and D.over <= 0.0 and how != "lose":
			var P: Vector2 = B._rel(); var free: bool = not h.busy() or h.act_t > 0.24; var wave: bool = B.waves.any(func(w): return absf(w.r - Vector2(h.position.x - w.c.x, h.position.z - w.c.z).length()) < 0.75 and not w.hit)
			if D.foes.bound > 0:
				if n % 9 == 0: await press("hit"); taps += 1
			elif T.sling.tune() and T.sling.rest <= 0.0 and T.sling.song < 0.0 and not m.act in ["still", "flinch", "roar"]: await press("whistle")
			elif m.act == "still":
				if gap > 1.5: go(to)
				elif how == "body":
					if m.t > .55 and free: await press("hit"); closed += 1; if closed > 1: how = "win"
				elif h.lift < 0.01 and free and m.t > 0.3: await press("jump")
				elif D.jv < 2.6 and h.lift > 0.2 and not h.busy(): await press("hit")
			elif OS.has_environment("SLING") and m.act.begins_with("wind") and m.t > 0.2 and T.sling.ready() and T.sling.can(): await press("sling")
			elif smart and m.act == "wind_slam":
				if m.t > W[0] * k - 0.10: go(m.global_basis.x * signf(P.x if P.x != 0.0 else 1.0) * -1.0); await wait(1); await press("dodge")
			elif smart and m.act == "wind_pound" and T.gap < 3.2:
				if m.t > W[1] * k - 0.14 and h.lift < 0.02: await press("jump")
			elif smart and m.act in ["wind_root", "wind_grab"]:
				if m.t > W[2] * k - 0.14: go(to.cross(Vector3.UP)); await wait(1); await press("dodge")
			elif smart and m.act == "wind_sweep":
				if m.t > W[3] * k - 0.25: await press("duck")
			elif smart and m.act == "wind_stomp":
				if m.t > 0.68: await press("jump")
			elif smart and m.act in ["slam", "sweep", "stomp", "roar"]: pass
			elif smart and wave and h.lift < 0.02: await press("jump")
			elif m.stage == 2 and smart and m.act in ["walk", "flinch"]: pass
			elif gap > 1.6: go(to)
			elif free: await press("hit")
		if pic:
			tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
			if every > 0:
				if n % every == 0 and n / 60.0 >= from: await shoot("f%04d_%s_%s" % [n, m.act, h.act_name])
			elif every == 0:
				var ph := "over%d" % int(D.over / 0.5) if D.over > 0.0 else "%s%d_%d%s%s" % [m.act, int(minf(m.t, 1.4) / 0.35), B.stage, "_wolf" + D.ach.mode if D.ach.mode in ["run", "bite", "go"] else "", "_" + D.hongor.aid if D.hongor.aid in ["brace", "grip"] else ""]; if not seen.has(ph): seen[ph] = 1; await shoot(ph)
	print("%s: %.1f s, hp %d, foe %d, stage %d, knots %d, taps %d, perfect %d, stuns %d, nearest %.2f, hits %s, acts %s, aid %s, tris %d, draws %d" % [a[1], n / 60.0, D.hp, D.mhp, A.stage, A.knots, taps, perf, stoned, least, hits, acts, D.hongor.aid, tris, draws])
	ok(fur < B.R and out < B.R, "inside the ring: hero %.2f, he %.2f of %.1f" % [fur, out, B.R]); ok(off < big * 0.05, "off the screen %d of %d" % [off, big])
	if a[1] == "body": ok(closed > 1, "the knot closed when hit from the ground")
	if smart and D.saga.on:
		await watch("heal"); await wait(60); await shoot("after"); ok(not T.on and not A.visible and not A.on and D.munkh.state == "follow", "guardian went into the forest"); ok(not D.power.have and not D.buttons().has("power"), "no power button"); put(o.x, o.y + 1.6, 180); await wait(120); ok(not T.on and D.trans < 0.0, "touching him starts nothing")
	else:
		ok(how in ["lose", "naive"] or OS.has_environment("HARD"), "won"); await wait(100); ok(not T.on and A.on and A.stage == 0 and A.heal == 0.0 and B.roots.is_empty() and not D.coil.visible, "lost: he waits as before"); D.joy = Vector2(0, 1); await wait(170); D.joy = Vector2(0, -1); n = 0
		while not T.on and n < 500: await wait(1); n += 1
		D.joy = Vector2.ZERO; ok(T.on and D.mob == A and D.hp > 90 and T.B == B, "can fight again")
	print("bad ", bad); quit()
