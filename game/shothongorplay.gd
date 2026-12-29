# Хонгор: хүмүүсийг сулла, уулзах, гурван үндэс, том мангас, хуудас, мордох, явах: godot --fixed-fps 60 --resolution 1688x780 -s shothongorplay.gd -- хавтас net|horse [none] [skip] [alone]. bad 0 бол зөв
# net: эхлээд хүмүүс, дараа нь морь; horse: эхлээд морь; skip: бүх яриаг алгасна; alone: Мөнхгүй
extends "res://shottalk.gd"
var G: Node3D; var o := ""; var pic := false; var i := 0; var a: PackedStringArray; var seen := {}
func shot(n: String) -> void: if pic: await shoot("%s/g%02d_%s.png" % [o, i, n]); i += 1
func touch(p: Vector2) -> void: tap(1, p, true); await wait(2); tap(1, p, false); await wait(2)
func walk(to: Vector2, rr := 0.3, most := 1200) -> int:
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var n := 0; var P: PackedVector2Array = D.quest.route(D.hero.position, G.at(to)); tap(0, j, true)
	while Vector2(D.hero.position.x, D.hero.position.z).distance_to(to) > rr and n < most and not G.on:
		var h := Vector2(D.hero.position.x, D.hero.position.z); while P.size() > 1 and h.distance_to(P[0]) < 0.5: P = P.slice(1)
		drag(0, j + ((P[0] if P.size() > 1 else to) - h).normalized() * 58 * k); await wait(1); n += 1
	tap(0, j, false); D.joy = Vector2.ZERO; await wait(6); return n
func chop(to: Vector2, left: Callable) -> void:   # харж зогсоод цавчина
	var n := 0; while left.call() and n < 14 and not G.on:
		var w := to - Vector2(D.hero.position.x, D.hero.position.z); D.yaw = rad_to_deg(atan2(w.x, w.y)); await wait(12); D.do("hit"); n += 1; await wait(24)
	ok(not left.call(), "cut in %d swings" % n)
func watch(most := 6000) -> void:   # үзэгдлийг дуустал
	var n := 0; var last := ""
	while G.on and n < most:
		if n % 600 == 599: print(G.scene, " t ", G.t, " ride ", G.ride, " body ", G.body.position)
		var s: String = G.scene; if s != last: print("scene ", s, " at ", n / 60.0); last = s
		if G.talking():
			var key := s + str(G.line); if (G.t > 1.3 or G.full) and not seen.has(key): seen[key] = 1; await shot(key)
			if "skip" in a: await wait(10); await touch(D.munkh.skip_box().get_center())
			elif G.full and G.t > 1.5 and G.L()[0] != "hush": await touch(D.size * .5)
		else:
			for q in {"beast": [.5, 1.05, 1.45, 2.0, 2.45, 2.62, 2.9, 3.9], "page": [1.4], "mount": [.6, 1.1, 1.3, 1.9]}[s]: var key := "%s%.2f" % [s, q]; if G.t >= q and not seen.has(key): seen[key] = 1; await shot(key)
			if s == "page" and G.t > 1.6: await touch(D.size * .5)
			if s == "beast" and "skip" in a: await wait(20); await touch(D.munkh.skip_box().get_center())
		await wait(1); n += 1
	ok(not G.on, "scenes over in %.1f s" % (n / 60.0))
func people() -> void:
	await walk(G.out(1.95, 0.0)); await shot("net"); await chop(D.Field.NET, func(): return not G.freed); ok(G.on and G.scene == "free", "free scene"); await watch(); ok(G.freed, "freed"); await shot("free_after")
func meet() -> void:
	await walk(D.Field.GLEN + Vector2(-2.8, .9), 0.3); await shot("glen"); await walk(D.Field.RED_J, .5); ok(G.on and G.scene == "meet", "meets Hongor"); await watch(); ok(G.state == "root" and D.quest.goal().get("id", "") in ["root", "net", "munkh"], "quest " + D.quest.goal().get("id", "end")); await shot("roots")
	for q in 3:
		var p: Vector3 = G.root_at(); var x: int = [0, 1, 2].filter(func(z): return D.Field.THORN[z].distance_to(Vector2(p.x, p.z)) < .1)[0]; var c: Vector2 = D.Field.THORN[x]; var to: Vector2 = c + (D.Field.GLEN - c).normalized() * .75
		await walk(to, .25, 600); if q == 1: await shot("root1")
		await chop(c, func(): return G.left[x] > 0); if q < 2: await wait(20); ok(D.quest._say(D.quest.LIST.filter(func(w): return w.id == "root")[0]).ends_with("%d/3" % (q + 1)), D.quest._say(D.quest.LIST.filter(func(w): return w.id == "root")[0])); await shot("cut%d" % q)
	ok(G.on and G.scene == "beast", "the big one"); await watch(); ok(G.saved(), "horse saved")
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 1e9; G = D.hongor; if pic: RenderingServer.render_loop_enabled = false
	for f in D.foes.all: f.on = false; f.wait = 1e9; f.visible = false
	put(-0.6, D.Field.BOSS_SPOT.y + 4.0, 180); D.tseej.state = "done"; D.tseej.done = true
	if not "alone" in a: D.munkh.state = "follow"; D.munkh.body.duck = 0.0; D.munkh.body.position = D.field.solve(Vector3(-0.2, 0, D.Field.BOSS_SPOT.y + 4.8)); D.munkh.trail = []
	await wait(30); await walk(G.out(1.95, 0.0)); await wait(10); D.do("hit"); await wait(30); ok(not G.freed and G.net == G.TOUGH and D.bag.toast.size() > 0, "boss first"); await shot("locked"); D.quest.won.boss = true; await wait(260)
	if "folk" in a: await people(); quit(); return
	if a[1] == "net": await people(); ok(D.quest.goal().get("id", "") in ["hongor", "munkh"], "next quest " + D.quest.goal().get("id", "")); await meet()
	else: await meet(); ok(not G.away and G.ride == 1.0, "waits on the horse"); await wait(30); await shot("waits"); await people()
	ok(G.away, "they ride away"); await wait(100); await shot("away"); await wait(200); await shot("away2"); var n := 0
	while not G.gone and n < 3000: await wait(1); n += 1
	ok(G.gone and not G.horse.visible, "gone after %.0f s at %s" % [n / 60.0, G.horse.position]); await wait(20); ok(D.quest.goal().get("id", "") in ["avarga", "munkh"], "then " + D.quest.goal().get("id", "")); print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " bad ", bad); quit()
