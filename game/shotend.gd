# Бүлгийн төгсгөл: godot --fixed-fps 60 --resolution 1688x780 -s shotend.gd -- хавтас heal|stone|edge|coda|signs|fight|behind|gate|save [none] [skip]. bad 0 бол зөв
# heal: ой сэргэх, сэлэмний хүч, самбар; stone: чулуу хагалж ойн зах хүрэх; edge: уулзалт, уул өөд; coda: эзэн, туульч, бичиг; signs: тэмдэг, суудал, исгэрээ, нууц хуудас; fight: тулаанд хүч; gate: дутуу ажилтай бол зах дээр эхлэхгүй; save: restore()
extends "res://shotfield.gd"
var bad := 0; var pic := false; var o := ""; var i := 0; var a: PackedStringArray; var seen := {}
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(n: String) -> void:
	if pic: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/e%02d_%s.png" % [o, i, n]); print("  %02d %s tris %d draws %d" % [i, n, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)]); RenderingServer.render_loop_enabled = false
	i += 1
func once(key: String) -> void: if not seen.has(key): seen[key] = 1; await shoot(key)
func hit(b: String) -> void: var p: Vector2 = D.buttons()[b][0]; tap(1, p, true); await wait(2); tap(1, p, false); await wait(2)
func touch(p: Vector2) -> void: tap(1, p, true); await wait(2); tap(1, p, false); await wait(2)
func run(to: Vector2, rr := 0.35, most := 900) -> int:
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var n := 0; tap(0, j, true); var P: PackedVector2Array = D.quest.route(D.hero.position, Vector3(to.x, 0, to.y))
	while Vector2(D.hero.position.x, D.hero.position.z).distance_to(to) > rr and n < most and not D.signs.on and not D.road.on:
		var h := Vector2(D.hero.position.x, D.hero.position.z); while P.size() > 1 and h.distance_to(P[0]) < 0.5: P = P.slice(1)
		drag(0, j + ((P[0] if P.size() > 1 else to) - h).normalized() * 58 * k); await wait(1); n += 1
	tap(0, j, false); D.joy = Vector2.ZERO; await wait(3); return n
func watch(S: Node3D, name_: String, most := 3000) -> void:   # scene.gd үзэгдлийг мөр мөрөөр
	var n := 0
	while S.on and S.scene == name_ and n < most:
		await wait(1); n += 1; if not S.on or S.scene != name_: break
		if "skip" in a and S.st > .3: await touch(D.munkh.skip_box().get_center()); continue
		if S.talking():
			if S.t > 1.1: await once(name_ + str(S.line))
			if S.full and S.t > 1.3 and S.L_()[0] != "hush": await touch(D.size * .5)
	print(name_, " %.1f s" % (n / 60.0))
func ready_(aw := true, br := false) -> void:   # бүх ажил дууссан байдал
	D.tseej.state = "done"; D.tseej.done = true; D.hongor.state = "saved"; D.hongor.freed = true; D.hongor.gone = true; D.hongor.net = 0; D.hongor.left = [0, 0, 0]; D.quest.won = {"boss": true, "avarga": true}; D.signs.seen.page = true; D.munkh.state = "follow"; D.munkh.body.duck = 0.0
	var A: Node3D = D.foes.avarga(); A.fresh(); A.settle(true); D.road.restore({"awake": aw, "broken": br}); D.power.have = aw
func by(x: float, z: float, y := 180.0) -> void: put(x, z, y); D.hero.rotation_degrees.y = y; D.munkh.body.position = D.field.solve(Vector3(x - .5, 0, z + .8)); D.munkh.trail = []; D._camera(1.0); await wait(20)
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(2); if not pic: root.size = Vector2i(1688, 780); await wait(8)
	await wait(1); D.peace = 1e9; RenderingServer.render_loop_enabled = false
	for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	await call("t_" + a[1]); print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " bad ", bad); quit()
func t_heal() -> void:
	D.munkh.state = "follow"; D.quest.won = {"boss": true, "avarga": true}; var c: Vector2 = D.Field.AVARGA_SPOT; await by(c.x + 2.4, c.y + 1.2); D.munkh.body.position = D.field.solve(Vector3(c.x + 1.4, 0, c.y + 1.9)); var A: Node3D = D.foes.avarga(); A.fresh(); A.settle(true); ok(not D.power.have and not D.buttons().has("power"), "no power yet"); await shoot("before")
	var S: Node3D = D.saga; S.begin("heal"); ok(D.road.awake, "forest wakes"); var n := 0
	while S.on and n < 4000:
		await wait(1); n += 1; if not S.on: break
		if "skip" in a and S.t > .3: S.tap(D.munkh.skip_box().get_center()); continue
		if S.line == 0: for q in [.5, 1.4, 2.6]: if S.t > q: await once("wave%.1f" % q)
		if S.line == S.PLAY.heal.size() - 1:
			for q in [.5, 1.2, 2.2, 3.1]: if S.t > q: await once("gold%.1f" % q)
		elif S.line in [1, 9, 12]: if S.t > 1.2: await once("heal%d" % S.line)
		if S.full and S.t > .35: S.tap(D.size / 2)
	ok(D.road.on and D.road.scene == "gain" and D.power.have, "new power panel"); await wait(100); await shoot("gain"); await touch(D.size / 2); ok(not D.road.on, "closed"); await wait(90); await shoot("after"); ok(D.buttons().has("power") and D.power.cool <= 0.0, "button is there"); ok(D.quest.goal().get("id") != "end", "quest goes on: " + D.quest.line())
func t_stone() -> void:
	ready_(); var c: Vector2 = D.Field.BOULDER; await by(c.x + .6, c.y + 6.5); await shoot("road"); await run(c + Vector2(0, 1.6), .3, 400); await shoot("stone"); ok(D.quest.goal().id == "stone", D.quest.line()); var z: float = D.hero.position.z; ok(z > c.y + .7, "blocked at %.2f" % z)
	D.do("hit"); await wait(40); ok(not D.road.broken and not D.bag.toast.is_empty(), "a plain blow does nothing"); await wait(60); D.joy = Vector2(0, -1); await wait(60); D.joy = Vector2.ZERO; ok(D.hero.position.z > c.y + .6, "still blocked"); await hit("power"); ok(D.hero.act_name == "power", "power act")
	for q in [.18, .36, .50, .58, .66, .74, .9, 1.1]:
		while D.hero.act_name == "power" and D.hero.act_t < q * 1.0 and not (q > .7 and D.road.broken and D.hero.act_t >= q): await wait(1)
		await shoot("pow%.2f" % q)
	ok(D.road.broken, "stone is broken"); await wait(30); await shoot("open"); await wait(60); ok(D.quest.goal().id == "rim", D.quest.line()); ok(D.power.cool > 0.0 and not D.power.ready_(), "cools down")
	await run(Vector2(-.6, -280.2), .4, 400); await shoot("lane1"); await run(Vector2(-3.2, -284.6), .4, 400); await shoot("lane2"); await run(Vector2(-1.5, -289.2), .4, 500); await shoot("lane3"); var n: int = await run(D.Field.RIM, .4, 500); ok(D.road.on and D.road.scene == "edge", "meets them at the edge %s" % D.hero.position)
func t_edge() -> void:
	ready_(true, true); if not "late" in a: await by(-1.2, -277.0); ok(D.road.gathered, "gathered")
	await by(-1.5, -287.5); await run(D.Field.RIM, .4, 500); ok(D.road.on and D.road.scene == "edge", "edge"); await wait(20); await watch(D.road, "edge"); ok(D.road.scene == "go", "then go"); var n := 0
	while D.road.on and n < 900:
		await wait(1); n += 1; for q in [.6, 2.2, 4.2, 4.8, 6.4, 8.2, 9.2]: if D.road.on and D.road.st > q: await once("go%.1f" % q)
		if "skip" in a and D.road.on: await touch(D.munkh.skip_box().get_center())
	ok(D.coda.on, "coda starts")
func t_coda() -> void:
	ready_(true, true); await by(-.6, -280.0); D.coda.start(); var C: Node3D = D.coda; var n := 0; ok(C.have or not pic, "pictures of the teller"); if "skip" in a: await wait(20); await touch(D.munkh.skip_box().get_center()); ok(C.L()[2] == "card", "skip goes to the card")
	while C.on and n < 5000:
		await wait(1); n += 1; if not C.on: break
		var l: Array = C.L(); var q: Array = {"ember": [.6, 1.4, 2.2, 3.1], "toono": [.5, 2.2, 3.4, 5.0, 6.2, 7.2], "wake": [.9, 2.0], "void": [.1, .5, .9, 1.5], "dark": [.7, 2.2]}.get(l[2], [1.0])
		if l[2] == "card":
			for q3 in [2.4, 6.4]: if C.card > q3: await once("card%.1f" % q3)
		elif l[1] == "":
			for q2 in q: if C.on and C.t > q2 and C.L() == l: await once("%d_%s%.1f" % [C.line, l[2], q2])
		elif C.t > 1.3: await once("%d_say" % C.line)
		if C.on and C.full and C.t > 1.5 and C.L()[1] != "": await touch(D.size * .5)
		if C.L()[2] == "card" and C.card > 6.6: await touch(C.button().get_center())
	print("coda %.1f s" % (n / 60.0)); ok(not C.on and D.road.ended and D.field.visible and D.hero.visible, "back in the forest"); await wait(40); await shoot("back"); ok(D.quest.goal().is_empty(), "chapter done: " + D.quest.line()); await run(Vector2(-3.2, -284.6), .5, 600); ok(D.hero.position.z > -287.0 and not D.road.on, "free to walk on %s" % D.hero.position); await run(D.Field.RIM, .6, 600); ok(not D.road.on, "the meeting does not repeat")
func t_signs() -> void:
	var S: Node3D = D.signs; D.munkh.state = "follow"; D.munkh.body.duck = 0.0; await by(1.4, -9.4); await shoot("tree"); await run(D.Field.MARK + Vector2(-.6, 1.5), .3, 400); ok(S.on and S.scene == "mark", "the mark"); await watch(S, "mark"); ok(not S.on and S.seen.has("mark"), "over")
	await by(-1.6, -19.8); await shoot("seat"); await run(D.Field.SEAT + Vector2(.8, .9), .3, 400); ok(S.on and S.scene == "seat", "the seat"); await watch(S, "seat"); ok(S.seen.has("seat") and not S.fruit.visible, "no fruit yet")
	await by(11.4, -12.9, 90); await run(D.Field.SEAL + Vector2(-1.2, 0), .3, 400); await wait(20); await shoot("vines"); ok(D.buttons().has("whistle"), "whistle button"); var x: float = D.hero.position.x; D.joy = Vector2(1, 0); await wait(60); D.joy = Vector2.ZERO; ok(D.hero.position.x < D.Field.SEAL.x - .3, "vines block at %.2f" % D.hero.position.x); await hit("whistle"); ok(S.on and S.scene == "seal", "whistles")
	while S.on and S.scene == "seal" and S.L_()[0] == "hush": await wait(1); for q in [1.2, 2.2, 2.8]: if S.on and S.t > q and S.line == 0: await once("song%.1f" % q)
	await watch(S, "seal"); ok(not D.buttons().has("whistle"), "once"); await run(D.Field.SECRET + Vector2(.2, .2), .4, 500); await wait(20); await shoot("secret"); ok(S.chest, "chest"); await wait(60); await shoot("chest"); var w: Array = D.bag.lying.filter(func(q): return q[0] == "bugui2"); ok(w.size() == 1 or D.bag.have.has("bugui2"), "reward")
	if w.size() == 1: await run(Vector2(w[0][3].x, w[0][3].z), .3, 200); await wait(10)
	ok(D.bag.have.has("bugui2"), "picked"); D.bag.toast = []; D.tseej.state = "done"; D.tseej.done = true; D.hongor.state = "saved"; D.hongor.gone = true; await wait(260); ok(S.on and S.scene == "page", "secret page"); await wait(80); await shoot("page"); await touch(D.size / 2); ok(not S.on and S.seen.has("page"), "closed"); await by(-1.6, -19.8); D.road.restore({"awake": true}); await wait(20); ok(S.fruit.visible, "fruit again"); await shoot("fruit")
func t_fight() -> void:
	ready_(true, false); await by(1.4, -4.0); var f: Node3D = D.foes.all[0]; f.on = true; f.position = D.hero.position + Vector3(0, 0, -2.2); D.mob = f; D.shift(D._enter.bind(false)); await wait(90); ok(D.fight and D.buttons().has("power") and D.buttons().has("sling"), "power in a fight"); await shoot("fight"); var m: float = D.mhp; await wait(30); await hit("power"); var n := 0
	while D.mhp == m and n < 90: await wait(1); n += 1; if n == 30: await shoot("fpow")
	await wait(2); await shoot("fhit"); ok(D.mhp < m - 20, "hits for %d" % (m - D.mhp))
func t_behind() -> void:   # араас харсан тулаанд (tul3.gd) «Хүч»; ойд мангаст «Хүч» хүргэж тулаан эхлүүлэх
	ready_(true, false); var f: Node3D = D.foes.all[0]; await by(f.home.x + 2.6, f.home.z, -90); f.on = true; f.visible = true; f.position = f.home; f.lift = 0.0; D.peace = 0.0; D.yaw = -90.0; await wait(2); var g: Vector3 = f.position - D.hero.position; D.yaw = rad_to_deg(atan2(g.x, g.z)); D.power.use(); var n := 0
	while not D.f3.on and n < 90: await wait(1); n += 1
	ok(D.f3.on and not D.fight, "the wave starts the new fight"); n = 0
	while D.f3.state != "fight" and n < 200: await wait(1); n += 1
	ok(D.f3.buttons().has("power"), "button in the new fight"); D.power.cool = 0.0; await wait(20); await shoot("b3"); var m: float = D.mhp; var B: Vector2 = D.f3.buttons().power[0]; tap(3, B, true); await wait(1); tap(3, B, false); n = 0
	while D.mhp > m - 20 and n < 120: await wait(1); n += 1; if n in [28, 40]: await shoot("b3_%d" % n)
	await wait(3); await shoot("b3_hit"); ok(m - D.mhp > 20, "hits for %d after %d" % [m - D.mhp, n]); ok(D.power.cool > 0.0, "cools down")
func t_gate() -> void:
	ready_(true, true); D.hongor.freed = false; await by(-1.2, -288.5); await run(D.Field.RIM, .5, 400); ok(not D.road.on and not D.road.gathered and not D.bag.toast.is_empty(), "not yet: " + str(D.bag.toast)); ok(D.quest.goal().id == "net", D.quest.line())
func t_save() -> void:
	ready_(true, true); await by(-1.2, -281.0); await wait(10); ok(D.power.have and D.road.broken and D.field.wave > 90 and D.quest.goal().id == "rim", "restored: " + D.quest.line()); await shoot("restored"); D.road.restore({"awake": true, "broken": true, "ended": true}); await wait(150); ok(D.quest.goal().is_empty(), "restored after the end")
func t_perch() -> void:   # аваргын мөрөн дээрх суудал
	D.munkh.state = "follow"; var c: Vector2 = D.Field.AVARGA_SPOT; await by(c.x + 2.4, c.y + 1.2); var A: Node3D = D.foes.avarga(); A.fresh(); A.settle(true); A.play("sit"); await wait(90); D.set_process(false); var p: Vector3 = D.signs.perch.global_position; print("perch ", p, " from ", A.position, " scale ", D.signs.perch.global_basis.get_scale()); D.ui.visible = false
	for w in [Vector3(0, .5, 3), Vector3(-3, .8, 0), Vector3(3, .8, 0), Vector3(-1.5, 1.8, 1.5)]: D.cam.look_at_from_position(p + w, p); D.field.follow(p + Vector3(0, 0, 9), D.cam.position); await shoot("p%d" % i)
