# Мөнхтэй танилцах яриа, дагаж явах: godot --fixed-fps 60 --resolution 1688x780 -s shottalk.gd -- хавтас [none] [skip]. none: зураггүй (--headless)
extends "res://shotfield.gd"
var bad := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; var pic := not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 999.0; var N: Node3D = D.munkh; var i := 0; var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k)
	if pic: RenderingServer.render_loop_enabled = false
	put(2.6, -5.4, 180); await wait(40); if pic: await shoot(o + "/t_near.png")
	tap(0, j, true); var n := 0
	while not N.talking() and n < 400: var w := Vector2(2.3 - D.hero.position.x, -7.4 - D.hero.position.z); drag(0, j + w.normalized() * 58 * k); await wait(1); n += 1
	ok(N.talking(), "met after %d frames at %s" % [n, D.hero.position]); tap(0, j, false)
	if "skip" in a: await wait(40); tap(1, N.skip_box().get_center(), true); await wait(2); tap(1, N.skip_box().get_center(), false); ok(not N.talking() and N.state == "follow", "skip")
	var mid: Vector2 = D.size / 2; var seen := {}; var moved := 0; var t0 := 0
	while N.talking() and t0 < 6000:
		var l: int = N.line; var L: Array = N.LINES[l]; await wait(1); t0 += 1; if N.line != l or not N.talking(): continue
		if not seen.has(l) and (N.t > (0.95 if l else 1.3) or N.full): seen[l] = {}; if pic: await shoot(o + "/t%02d.png" % l)
		if pic and l == 9 and N.full and not seen.has("x"): seen["x"] = 1; await shoot(o + "/t09b.png")
		if L[0] in ["j", "m"]:
			var fc: RefCounted = N.who().face; if fc.talking and seen.has(l): seen[l][fc.l1] = 1
			if N.full and N.t > 0.4: ok(not fc.talking and fc.l1 == fc.rest_lip, "line %d closed, shapes %s" % [l, seen[l].keys()]); tap(1, mid, true); await wait(2); tap(1, mid, false)
	ok(N.state == "follow" and D.hero.face.mood == "calm", "talk over, %.1f s" % (t0 / 60.0)); await wait(50); if pic: await shoot(o + "/t_after.png")
	# хамт гүйх
	tap(0, j, true); var far := 0.0; var W := [[2.6, -5.0], [1.0, -9.5], [-2.2, -13.0], [-2.6, -15.1], [-2.6, -18.9], [0.2, -21.5]]; n = 0
	for w in W:
		while Vector2(D.hero.position.x - w[0], D.hero.position.z - w[1]).length() > 0.4 and n < 2400: drag(0, j + (Vector2(w[0], w[1]) - Vector2(D.hero.position.x, D.hero.position.z)).normalized() * 58 * k); await wait(1); n += 1; far = maxf(far, N.body.position.distance_to(D.hero.position)); if pic and n in [70, 220]: await shoot(o + "/t_run%d.png" % n)
	tap(0, j, false); await wait(70); ok(far < 3.0 and N.body.position.distance_to(D.hero.position) < 1.3, "follows: farthest %.2f, at rest %.2f" % [far, N.body.position.distance_to(D.hero.position)]); if pic: await shoot(o + "/t_rest.png")
	D.signs.seen = {"mark": true, "seat": true, "page": true}; if D.signs.on: D.signs.finish()
	put(-5.0, -103.0, 0); D.hero.position.y = D.Field.WALL[1].top; await wait(150); ok(N.body.position.distance_to(D.hero.position) < 1.6, "up on the cliff too %.2f" % N.body.position.distance_to(D.hero.position)); if pic: await shoot(o + "/t_cliff.png")
	print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " bad ", bad); quit()
func shoot(f: String) -> void: RenderingServer.render_loop_enabled = true; await process_frame; await snap(f); RenderingServer.render_loop_enabled = false
