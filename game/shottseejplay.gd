# Алтанцээжтэй уулзах, оньсого, далд зам: godot --fixed-fps 60 --resolution 1688x780 -s shottseejplay.gd -- хавтас [none] [alone] [skip]. alone: Мөнхгүй очих, skip: алгасах, гарах, буцаж орох
extends "res://shottalk.gd"
func touch(p: Vector2) -> void: tap(1, p, true); await wait(2); tap(1, p, false); await wait(2)
func walk(to: Vector2, most := 900, rr := 0.3) -> int:
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); tap(0, j, true); var n := 0
	while Vector2(D.hero.position.x, D.hero.position.z).distance_to(to) > rr and n < most and not D.tseej.on: drag(0, j + (to - Vector2(D.hero.position.x, D.hero.position.z)).normalized() * 58 * k); await wait(1); n += 1
	tap(0, j, false); return n
func turn_to(i: int) -> void:   # хуруугаар чирж эргүүлнэ
	var S: Node3D = D.tseej; var c: Vector2 = D.size / 2; tap(2, c, true); var n := 0; var p := c
	while S.state == "puzzle" and S.step_ == i and n < 900:
		var F: GDScript = S.F; var m: Vector3 = S.at(F.MIRROR[i]) + Vector3(0, .58, 0); var v: Vector2 = (D.at(m + S.dir(S.ang[i] + 1.0) * 2.6) - D.at(m + S.dir(S.ang[i]) * 2.6)).normalized(); p += v * signf(S.goal(i) - S.ang[i]) * 5.0; drag(2, p); await wait(1); n += 1
	tap(2, p, false); ok(S.step_ > i or S.state == "open", "mirror %d turned in %d frames" % [i, n])
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; var pic := not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 999.0; var S: Node3D = D.tseej; var F: GDScript = S.F; if pic: RenderingServer.render_loop_enabled = false
	put(-0.7, -188.5, 180); await wait(20)
	if not "alone" in a: D.munkh.state = "follow"; D.munkh.body.duck = 0.0; D.munkh.body.position = D.field.solve(Vector3(-0.2, 0, -188.0))
	await wait(30); if pic: await shoot(o + "/s_0.png")
	await walk(Vector2(-1.7, -191.6)); if pic: await wait(20); await shoot(o + "/s_1.png")
	var n: int = await walk(Vector2(-0.8, -194.0), 500)
	if "alone" in a: ok(not S.on and D.bag.toast.size() > 0, "without Munkh: no talk, a hint"); if pic: await shoot(o + "/s_alone.png")
	if "alone" in a: n = await walk(F.DOOR, 500); ok(D.hero.position.z > -197.2, "door shut %s" % D.hero.position); print("bad ", bad); quit(); return
	ok(S.on and S.state == "meet", "meets after %d" % n); var mid: Vector2 = D.size * Vector2(.5, .3); var t0 := 0; var seen := {}
	if "skip" in a: await wait(30); await rush(S, func(): return S.line == S.ASK and S.full); await rush(S, Callable(), 160); ok(S.line == S.ASK and S.wrong.is_empty(), "quick taps stop at the riddle, answer nothing")
	while S.state == "meet" and t0 < 5000:
		var l: int = S.line; await wait(1); t0 += 1; if S.line != l or S.state != "meet": continue
		if not seen.has(l) and (S.t > 1.2 or S.full): seen[l] = 1; if pic: await shoot(o + "/s_t%d.png" % l)
		if S.full and S.t > 1.4 and S.L()[0] != "hush":
			if S.L()[0] == "ask":
				await touch(mid); ok(S.line == l, "tap elsewhere does not answer"); await wait(40); await touch(S.answer_box(0).get_center()); ok(S.line == l and S.wrong.has(0), "wrong answer stays"); await wait(8); if pic: await shoot(o + "/s_ask.png")
				await wait(40); await touch(S.answer_box(1).get_center()); ok(S.line == l + 1, "right answer")
			else: await touch(mid)
	ok(S.state == "puzzle" and S.on, "puzzle after %.1f s" % (t0 / 60.0)); await wait(110); if pic: await shoot(o + "/s_p0.png")
	if "skip" in a:
		await touch(D.munkh.skip_box().get_center()); ok(not S.on and S.state == "puzzle", "left"); await wait(20); await walk(Vector2(-3.2, -189.6)); await wait(10); ok(S.near() and D.buttons().has("mirror"), "button near the mirror"); if pic: await shoot(o + "/s_back.png")
		await touch(D.buttons().mirror[0]); ok(S.on, "back in"); await wait(60)
	for i in 3:
		await turn_to(i); if i < 2: await wait(120); if pic: await shoot(o + "/s_p%d.png" % (i + 1))
	await wait(40); if pic: await shoot(o + "/s_o1.png")
	await wait(85); if pic: await shoot(o + "/s_o2.png")
	n = 0
	while S.state == "open" and n < 400: await wait(1); n += 1
	await wait(100); ok(S.state == "last", "last words"); if pic: await shoot(o + "/s_last.png")
	while S.state == "last" and n < 1500: await wait(1); n += 1; if S.full and S.t > 1.0: await touch(mid)
	await wait(110); ok(S.state == "page", "page"); if pic: await shoot(o + "/s_page.png")
	await touch(mid); ok(S.state == "done" and not S.on, "closed"); await wait(30); if pic: await shoot(o + "/s_after.png")
	n = await walk(F.DOOR + Vector2(0, 0.7)); n += await walk(F.DOOR + Vector2(0, -2.2)); ok(D.hero.position.z < -198.9, "through the hidden path in %d: %s" % [n, D.hero.position]); if pic: await wait(30); await shoot(o + "/s_path.png")
	await wait(120); ok(D.munkh.body.position.distance_to(D.hero.position) < 1.6, "Munkh came too %.2f" % D.munkh.body.position.distance_to(D.hero.position))
	await walk(F.DOOR + Vector2(0, -.4)); if pic: await wait(20); await shoot(o + "/s_in.png")
	print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), " bad ", bad); quit()
