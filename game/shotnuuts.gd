# Нууц сүүдэр (nuuts.gd): -- хавтас win|naive|lose|look|card [none]. look: зөвхөн сэжүүр, үзэгдэл. SEED, GEAR
extends "res://shotfield.gd"
var bad := 0; var pic := true; var o := ""; var seen := {}; var i := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(k: String) -> void:
	if not pic: return
	RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/n%03d_%s.png" % [o, i, k]); RenderingServer.render_loop_enabled = false; i += 1
func press(b: String) -> void:
	var B: Dictionary = D.f3.buttons(); if not B.has(b): return
	var p: Vector2 = B[b][0]; tap(1, p, true); await wait(1); tap(1, p, false)
func go(w: Vector3) -> void: D.joy = Vector2(w.dot(D.f3.right()), -w.dot(D.f3.ahead())).normalized() if w.length() > .05 else Vector2.ZERO
func scene_(n: String) -> void:
	var N: Node3D = D.nuuts; ok(N.on and N.scene == n, "scene " + n); var c := 0
	while N.on and N.scene == n and c < 2400:
		if pic and c % (9 if N.L_()[0] == "hush" else 40) == 0: await shoot("%s_%d_%02d" % [n, N.line, c / 9])
		await wait(1); c += 1; if N.on and N.talking() and N.full and N.t > 1.0: N.tap(D.size / 2)
	ok(c < 2400, "scene over %.1f s" % (c / 60.0))
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; var how := a[1]; pic = a.size() < 3; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4); D = load("res://demo.tscn").instantiate(); root.add_child(D); root.size = Vector2i(1266, 585) if pic else Vector2i(1688, 780); await wait(8)
	if not pic: root.size = Vector2i(1690, 780); await wait(3)
	RenderingServer.render_loop_enabled = false; var F: Script = D.Field; var N: Node3D = D.nuuts; var T: Node3D = D.f3; var B: Node = D.bag; D.munkh.restore({"met": true}); D.munkh.state = "follow"; D.quest.won["boss"] = true; D.haalga.seen.land = true; D.hongor.restore({"state": "saved", "freed": true, "gone": true, "net": 0}); D.tseej.done = true; D.signs.seen.page = true; D.chad.known = D.CHAIN; gear(); D.peace = 1.0
	for f in D.foes.all: f.on = false; f.wait = 1e9; f.visible = false
	if how == "card": 
		D.coda._build(); D.coda.on = true; D.coda.play = D.coda.LINES; D.coda.line = D.coda.LINES.size() - 1; D.coda.visible = true; D.coda.card = 6.0; await wait(20); await shoot("card"); print("bad ", bad); quit(); return
	# сэжүүр: алсаас, хажуугаар нь өнгөрөх
	put(F.NUUTS.x - 4.2, F.NUUTS.y + 3.4, 60); D.munkh.body.position = D.hero.position; D.munkh.trail = []; await wait(50); await shoot("far"); ok(not N.man.visible and D.hero.is_in_group("suuder"), "nothing yet")
	for q in D.quest.LIST if "LIST" in D.quest else []: ok(not str(q).contains("suuder") and not str(q).contains("nuuts"), "no quest line"); break
	D.joy = Vector2(1, -.55); for j in 9: await wait(9); await shoot("walk")
	D.joy = Vector2.ZERO; var n := 0; var held := 0
	while N.far_(F.NUUTS) > 1.9 and n < 400: var g: Vector2 = F.NUUTS - Vector2(D.hero.position.x, D.hero.position.z); D.joy = g.normalized(); await wait(1); n += 1
	D.joy = Vector2.ZERO; ok(n < 400, "reached the tree"); await wait(20); ok(N.man.visible, "loose shadow"); held = 0
	while not N.on and held < 600: await wait(1); held += 1; if held % 30 == 0: await shoot("stand")
	ok(held < 600, "standing still wakes it, %.1f s" % (held / 60.0)); await scene_("rise"); ok(T.on and T.m == N.foe and not D.hero.is_in_group("suuder"), "fight, hero has no shadow"); if how == "look": quit(); return
	n = 0; var acts := {}; var h: Node3D = D.hero; var slow := 0; var dodge_ := false
	while T.on and n < 12000:
		await wait(1); n += 1; var m: Node3D = N.foe; if not acts.has(m.act): acts[m.act] = 0
		acts[m.act] += 1
		if pic: var key: String = m.act + ("+" + h.act_name if h.act_name in ["hurt", "down", "win", "spin", "smash"] else ""); if not seen.has(key + str(int(m.t / .16))) and m.t < .8 and seen.size() < 60: seen[key + str(int(m.t / .16))] = 1; await shoot(key.replace("+", "_"))
		if T.state != "fight" or D.over > 0.0 or how == "lose": go(Vector3.ZERO); continue
		if how == "win":
			var hint: String = T.HINT.get(m.act, ""); var w: bool = m.act.begins_with("wind")
			if w and (hint == "Бултах!") and m.t > {"wind_leap": .52, "wind_slam": .62, "wind_pop": .60}.get(m.act, .5) and not h.busy(): go(T.to.cross(Vector3.UP)); await press("dodge"); continue
			if m.act == "wind_sweep" and m.t > .58 and h.lift < .02 and not h.busy(): go(Vector3.ZERO); await press("jump"); continue
			if w: go(Vector3.ZERO); continue
			if m.act in ["leap", "sweep", "slam", "pop", "under", "sink"]: go(T.to.cross(Vector3.UP) if m.act != "sweep" else Vector3.ZERO); continue
		if T.gap > 1.15: go(T.to)
		else: go(Vector3.ZERO); if n % 8 == 0: await press("hit")
	print("%s: %.1f s, hp %d of %d, foe %d, acts %s" % [how, n / 60.0, D.hp, B.stat("hp"), D.mhp, acts]); go(Vector3.ZERO)
	if how == "lose" or D.mhp > 0.0:
		await wait(60); ok(not N.on and N.state == "wait" and D.hero.is_in_group("suuder") and not N.foe.visible, "lost: shadow is back at the feet"); await wait(400); n = 0
		put(F.NUUTS.x - 1.6, F.NUUTS.y + .4, 90); while not N.on and n < 900: await wait(1); n += 1
		ok(N.on and N.play.size() == 2, "comes again, short scene"); print("bad ", bad); quit(); return
	await wait(3); await scene_("back"); ok(N.state == "done" and B.have.get("har", 0) == 1 and D.hero.is_in_group("suuder"), "black clothes, shadow back"); await wait(20); await shoot("after")
	ok(not B.lying.any(func(w): return B.I.ITEM[w[0]][1] != ""), "no other clothes dropped"); await wait(300); await shoot("tree"); n = 0
	while n < 500: await wait(1); n += 1; if N.on: break
	ok(not N.on, "never again"); var s: Dictionary = JSON.parse_string(JSON.stringify(D.save.data())); N.restore(s.nuuts); ok(N.state == "done", "saved"); N.restore({}); ok(N.state == "wait", "old save: still there to find")
	print("bad ", bad); quit()
