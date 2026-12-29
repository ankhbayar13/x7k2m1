# Жангарын цохилтын дарааллыг тулааны камераар, кадр кадраар: godot --fixed-fps 60 -s shottsoh.gd -- гаралт.png [KIND=navch] [LIST=hit1,hit2,...] [FR=2 (кадр тутам)] [FREE=1 мангасгүй мэт хол] [ACT=мангасын үйлдэл]
# Зураггүй шалгалт: godot --headless --fixed-fps 60 -s shottsoh.gd -- none (дараалал, мангас бүрийн хариу, сүүдэр). bad 0 бол зөв
extends "res://shotfield.gd"
var bad := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func check() -> void:
	D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); var T: Node = D.f3; var sh: Node = D.get_children().filter(func(c): return c.get_script() == D.Suuder)[0]; ok(sh.n >= 3, "shadows in the forest %d" % sh.n)
	for kind in ["navch", "yast", "ervee", "mogoi"]:
		var M: Node3D = D.foes.all.filter(func(f): return f.kind == kind)[0]; for f in D.foes.all: f.on = f == M; f.visible = f == M; f.wait = 1e9
		put(-2.6, 1.2, -90); M.position = D.field.solve(Vector3(-3.6, 0, 1.2)); D.peace = 0.0; D.mob = M; D.hero.armed = true; T.touch(M, false); await wait(70); D.mhp = 500.0; T.full = 500.0; T.cool = 99.0; M.play("rest" if kind != "yast" else "dizzy"); M.lift = 0.0; M.position = D.field.move(D.hero.position + T.to * 0.8, D.hero.position.y); T._measure(); T.row = 0; D.calm = 9.0
		var acts := []; var n := 0; var foe := {}; var high := 0.0; var hit0: float = D.mhp
		while n < 400 and M.act != "knock" and acts.size() < 9: n += 1; T.cool = 99.0; M.t = minf(M.t, 0.4) if M.act in ["rest", "dizzy"] else M.t; T.do("hit"); await wait(1); foe[M.act] = 1; if D.hero.busy() and (acts.is_empty() or acts[-1] != D.hero.act_name): acts.append(D.hero.act_name)
		ok(acts.slice(0, 5) == D.CHAIN, "%s: %s" % [kind, acts]); var dmg: float = hit0 - D.mhp; ok(dmg >= 57.0, "damage %d" % dmg); ok(M.act == "knock", "last hit throws it down")
		n = 0; while M.act == "knock" and n < 200: n += 1; high = maxf(high, M.lift); await wait(1)
		ok(n < 130 and n > 40 and (high > 0.25 or kind == "mogoi"), "gets up after %.2f s, thrown %.2f high" % [n / 60.0, high]); ok(sh.n >= 4, "shadows in the fight %d" % sh.n)
		D.mhp = 1.0; T.hurt_mob(5, 2.0, "stab"); ok(D.crawl > 0.0 and M.act == "die" and M.tossed, "last blow is slow"); n = 0; while T.on and n < 600: n += 1; await wait(1)
		ok(not T.on and D.crawl <= 0.0, "ends"); await wait(5)
	var t0 := Time.get_ticks_usec(); for i in 200: sh._process(0.016)
	var t1 := Time.get_ticks_usec(); D.fx.dust(D.hero.position, 40, 1.0, 40); for i in 200: D.fx._process(0.0)
	print("shadow %.3f ms (%d), dust %.3f ms (%d)" % [(t1 - t0) / 200000.0, sh.n, (Time.get_ticks_usec() - t1) / 200000.0, D.fx.L.size()]); print("bad ", bad); quit()
func _initialize() -> void:
	if OS.get_cmdline_user_args()[0] == "none": await check(); return
	var o := OS.get_cmdline_user_args()[0]; var env := func(k: String, v: String) -> String: return OS.get_environment(k) if OS.has_environment(k) else v
	D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); seed(4)
	var kind: String = env.call("KIND", "navch"); var M: Node3D = D.foes.all.filter(func(f): return f.kind == kind)[0]; var T: Node = D.f3
	for f in D.foes.all: if f != M: f.on = false; f.wait = 1e9; f.visible = false
	M.home = D.field.solve(Vector3(-3.6, 0, 1.2)); M.position = M.home; put(M.home.x + 1.0, M.home.z, -90); D.peace = 0.0; await wait(5); D.mob = M; T.touch(M, false); await wait(75)
	RenderingServer.render_loop_enabled = false; var step := int(env.call("FR", "3")); var cols := int(env.call("COLS", "10")); var crop := Rect2i(env.call("CROP", "440,60,560,600").split_floats(",")[0], env.call("CROP", "440,60,560,600").split_floats(",")[1], env.call("CROP", "440,60,560,600").split_floats(",")[2], env.call("CROP", "440,60,560,600").split_floats(",")[3]); var z := float(env.call("Z", "0.42")); var cell := Vector2i(Vector2(crop.size) * z); var rows := []
	D.hero.armed = true; T.cool = 99.0; var L: PackedStringArray = env.call("LIST", "hit1,hit2,stab,spin,smash").split(","); var free: bool = env.call("FREE", "0") == "1"
	for n in L:
		var row := []; if env.call("CHAIN", "0") == "0" or n == L[0]: M.play("rest" if kind != "yast" else "dizzy"); M.lift = 0.0; M.t = -9.0; D.mhp = 9999.0; T.full = 9999.0; D.hero.act_name = ""; D.v = Vector3.ZERO; await wait(8); M.position = D.field.move(D.hero.position + T.to * (0.78 if not free else 3.0), D.hero.position.y); M.play("rest" if kind != "yast" else "dizzy"); T.row = 0; T._measure(); T.cy = T._aim(); await wait(3)
		if M.act == "dizzy" or M.act == "rest": M.t = 0.6 - 9.0 * float(kind != "yast")
		T.cool = 99.0; D.combo = D.CHAIN.find(n) if "CHAIN" in D else int(n.right(1)) - 1; D.calm = 0.0; T.do("hit"); var act: String = D.hero.act_name; var c := 0
		while c < cols:
			await wait(step - 1); RenderingServer.render_loop_enabled = true; await process_frame; await RenderingServer.frame_post_draw; RenderingServer.render_loop_enabled = false; var im := root.get_texture().get_image().get_region(crop); im.resize(cell.x, cell.y, Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGB8); row.append(im); c += 1
			if env.call("CHAIN", "0") == "1" and (D.hero.act_name != act or D.hero.act_t > D.hero.LEN[act] * D.free_at()): break
		rows.append(row); print(n, " -> ", act, " foe ", M.act)
	var out := Image.create(cell.x * cols, cell.y * rows.size(), false, Image.FORMAT_RGB8)
	for r in rows.size(): for c in rows[r].size(): out.blit_rect(rows[r][c], Rect2i(Vector2i.ZERO, cell), Vector2i(c * cell.x, r * cell.y))
	out.save_png(o); quit()
