# Араас харсан 3D тулааныг хуруугаар тоглож шалгана: godot --fixed-fps 60 -s shottul.gd -- хавтас win|lose|naive|side|run [none] (зураггүй бол --headless). bad 0 бол зөв
# win: анхааруулгыг харж бултана, naive: зөвхөн цохино, lose: юу ч хийхгүй, run: тойрч гүйгээд цагираг, камерыг шалгана, side: хуучин хажуугийн тулаан. KIND=navch|yast|ervee|mogoi эсвэл IDX=үүрний дугаар, MET=1 Мөнхтэй, SEED, HP=.3
extends "res://shotfield.gd"
var bad := 0; var i := 0; var o := ""; var pic := false; var j := Vector2.ZERO; var held := false
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(n: String) -> void: if pic and i < 40: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/t%02d_%s.png" % [o, i, n]); print("  %02d %s" % [i, n]); RenderingServer.render_loop_enabled = false; i += 1
func go(w: Vector3) -> void:   # дэлхийн зүг рүү joystick түлхэнэ (камертай эргэдгийг тооцно)
	if w == Vector3.ZERO:
		if held: tap(0, j, false); held = false
		return
	if not held: tap(0, j, true); held = true
	var T: Node = D.f3; drag(0, j + Vector2(w.dot(T.right()), -w.dot(T.ahead())).normalized() * 62 * D.u())
func hit(b: String) -> void: var p: Vector2 = D.f3.buttons()[b][0]; tap(1, p, true); await wait(1); tap(1, p, false)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a; if not pic and DisplayServer.get_name() == "headless": root.size = Vector2i(1688, 780)
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12)
	if not pic and DisplayServer.get_name() == "headless": root.size = Vector2i(1690, 780); await wait(4)
	gear()
	var T: Node = D.f3; j = Vector2(130 * D.u(), D.size.y - 110 * D.u()); RenderingServer.render_loop_enabled = false
	if OS.has_environment("MET"): D.munkh.state = "follow"; D.munkh.body.position = D.field.solve(Vector3(-0.6, 0, 1.4)); D.munkh.trail = []
	var kind := OS.get_environment("KIND") if OS.has_environment("KIND") else "navch"; var M: Node3D = D.foes.all.filter(func(f): return f.kind == kind)[0]
	if OS.has_environment("IDX"): M = D.foes.all[int(OS.get_environment("IDX"))]; kind = M.kind
	if M.guard in D.ehlel.LATE: D.ehlel.won.erase(M.guard); D.ehlel._sync(); D.haalga.seen.land = true   # сахиулын нутгийн мангас
	var side_: bool = a[1] == "side"; if side_: T.pick = "side"
	for f in D.foes.all: if f != M: f.on = false; f.wait = 1e9; f.visible = false
	if OS.has_environment("AT"): var q := OS.get_environment("AT").split_floats(","); M.home = D.field.solve(Vector3(q[0], 0, q[1])); M.position = M.home
	var h0: Vector3 = M.home; put(h0.x + 2.4, h0.z, -90); D.peace = 0.0; await wait(20); await shoot("roam"); var n := 0
	tap(0, j, true); while not T.on and D.trans < 0.0 and n < 600: n += 1; var g: Vector3 = M.position - D.hero.position; drag(0, j + Vector2(g.x, g.z).normalized() * 40 * D.u()); await wait(1)
	tap(0, j, false); print(kind, " touched after ", n); var was: Vector3 = D.hero.position; await wait(2)
	if side_:
		ok(not T.on and D.trans >= 0.0, "old fight starts"); await wait(70); ok(D.fight and not D.field.visible, "side arena"); await shoot("side"); D._hurt_mob(9999, 1.0); n = 0; while D.fight and n < 600: n += 1; await wait(1)
		await wait(80); ok(not D.fight and D.field.visible and not M.on, "back, comes again in %.1f" % M.wait); print("bad ", bad); quit(); return
	ok(T.state == "in", "new fight starts"); for x in 5: await wait(10); await shoot("in%d" % x)
	var B: Vector2 = T.buttons().pause[0]; tap(3, B, true); await wait(1); tap(3, B, false); await wait(20); ok(D.menu.on, "pause opens the menu"); await shoot("menu"); var mt: float = T.m.t; var hp: Vector3 = T.m.position; await wait(30); ok(T.m.t == mt and T.m.position == hp, "stands still in the pause"); D.menu.close(); await wait(2); ok(T.m.t != mt, "goes on")
	ok(not D.save.free_() and not D.quest.visible, "no save, no quest line in the fight")
	if OS.has_environment("HP"): D.mhp *= float(OS.get_environment("HP"))
	n = 0; var seen := {}; var hits := {}; var hp0: float = D.hp; var acts := {}; var fur := 0.0; var tris := 0; var draws := 0; var worst := 0.0; var out := 0.0; var used := 0; var off := 0
	while T.on and n < 60 * 120:
		n += 1; await wait(1); if not T.on: break
		var m: Node3D = T.m; var to: Vector3 = T.to; var gap: float = T.gap; acts[m.act] = acts.get(m.act, 0) + 1
		if D.hp < hp0: hits[m.act] = hits.get(m.act, 0) + 1
		hp0 = D.hp; fur = maxf(fur, Vector2(D.hero.position.x - T.mid.x, D.hero.position.z - T.mid.z).length()); out = maxf(out, Vector2(m.position.x - T.mid.x, m.position.z - T.mid.z).length())
		if T.state == "fight" and D.over <= 0.0:
			var s: Vector2 = D.at(m.position + Vector3(0, 0.4, 0)); if D.cam.is_position_behind(m.position) or not Rect2(Vector2.ZERO, D.size).has_point(s): off += 1
			if a[1] == "run":
				go(to.cross(Vector3.UP) * (1.0 if n % 600 < 300 else -1.0) - to * (0.5 if n % 200 < 60 else 0.0))
				if n > 1500: break
			elif a[1] != "lose":
				var dodge := false; var w: float = m.t
				if a[1] == "win":
					var lock: float = {"wind_leap": 0.55, "wind_roll": 0.60, "wind_spit": 0.62, "wind_dive": 0.55, "wind_bite": 0.45}.get(m.act, 0.0)
					if lock > 0.0:
						dodge = true; if w > lock + 0.03 and not D.hero.busy() and absf((-to).cross(T.aim).y) * gap < 0.55: go(T.aim.cross(Vector3.UP)); await wait(1); await hit("dodge")
						elif w < lock: go(Vector3.ZERO)
					elif m.act == "wind_sweep":
						dodge = true; go(Vector3.ZERO); if w > T.WIND_SWEEP - 0.12 and D.hero.lift < 0.02: await hit("jump")
					elif m.act == "wind_pop":
						dodge = true; if w > 0.35 and gap < 0.9 and not D.hero.busy(): go(to * -1.0 if gap > 0.05 else Vector3.RIGHT); await wait(1); await hit("dodge")
					elif m.act in ["leap", "sweep", "roll", "dive", "pop", "bite"]: dodge = true; go(Vector3.ZERO)
					elif kind == "yast" and not m.act in ["dizzy", "stun"] or kind == "mogoi" and not m.reached(0.0): dodge = true; go(Vector3.ZERO)
				if D.sling.on == false and T.sling.on and T.sling.ready() and m.act.begins_with("wind") and w > 0.2 and OS.has_environment("MET"): await hit("sling"); used += 1
				if not dodge:
					if gap > 1.15: go(to)
					else:
						go(Vector3.ZERO); if not D.hero.busy() or D.hero.act_t > 0.24: await hit("hit")
		else: go(Vector3.ZERO)
		if pic:
			var key: String = m.act + ("+" + D.hero.act_name if D.hero.act_name in ["hit1", "stab", "spin", "smash", "hurt", "down", "win", "roll", "flip"] else "") + ("_out" if T.state == "out" else "") + str(n / 500 if a[1] == "run" else 0)
			if not seen.has(key) and m.t > {"wind_leap": 0.6, "wind_roll": 0.65, "wind_spit": 0.7, "wind_dive": 0.6, "wind_pop": 0.5, "wind_bite": 0.5, "roll": 0.25, "dive": 0.25, "dizzy": 0.5, "under": 0.4, "wind_sweep": 0.55, "leap": 0.2, "die": 0.7, "sweep": 0.15}.get(m.act, 0.12): seen[key] = 1; await shoot(key.replace("+", "_")); tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	go(Vector3.ZERO); ok(fur < T.R and out < T.R + 0.1, "inside the ring: hero %.2f, monster %.2f of %.1f, centre %s" % [fur, out, T.R, T.mid]); ok(off < n * 0.06, "monster off the screen %d of %d frames" % [off, n]); print("%s: %.1f s, hp %d, foe %d, hits %s, slings %d, acts %s, tris %d, draws %d" % [a[1], n / 60.0, D.hp, D.mhp, hits, used, acts, tris, draws])
	var N := {}; for q in D.duu.log: N[q[1]] = N.get(q[1], 0) + 1
	print("sounds ", N); ok(N.has("~fight") and (a[1] == "lose" or kind == "heree" and a[1] == "naive" or a[1] == "run" or (N.has("hit") or N.has("clank")) and N.has("swing")), "sounds")
	if a[1] == "run": print("bad ", bad); quit(); return
	await wait(70); await shoot("after"); ok(not T.on and not D.fight and D.trans < 0.0 and D.cam.fov == D.FOV and not T.mist.visible, "back to the forest"); var won: bool = a[1] == "win" or D.mhp <= 0.0
	ok(D.mhp <= 0.0 if a[1] == "win" else true, "won" if won else "lost"); ok(M.on != won and (won or D.hero.position.distance_to(was) < 0.4), "monster and place as expected"); ok(D.foes.shots.is_empty() and D.foes.bits.is_empty() and D.nums.size() < 3, "clean")
	if won: put(5.0, -5.5, 0); D.peace = 99.0; M.wait = 1.0; await wait(90); ok(M.on, "monster is back")
	if a[1] == "lose": D.peace = 99.0; var p: Vector3 = D.hero.position; tap(0, j, true); drag(0, j + Vector2(60, 0) * D.u()); await wait(30); tap(0, j, false); ok(D.hero.position.x > p.x + 0.4, "walks again")
	print("bad ", bad); quit()
