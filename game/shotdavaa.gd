# Хадан даваа, зоос, алсын зураг, сал: godot --headless --fixed-fps 60 -s shotdavaa.gd -- хавтас [pic]   ("bad 0" бол зөв)
extends "res://shotfield.gd"
var bad := 0; var pic := false; var o := ""
func ok(c: bool, s: String) -> void: print("  ok  " if c else "  BAD ", s); if not c: bad += 1
func shoot(n: String) -> void: if pic: await snap(o + "/%s.png" % n)
func mates(x: float, z: float, y: float) -> void: put(x, z, y); D.munkh.state = "follow"; D.munkh.body.position = D.field.solve(Vector3(x + .7, 0, z + .5)); D.munkh.trail = [D.hero.position]; D.munkh.body.visible = true; D.munkh.body.duck = 0.0; D.munkh.body.position.y = D.hero.position.y
func push(x: float, y: float) -> void: var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); tap(0, j, true); drag(0, j + Vector2(x, y) * 60 * k)
func off() -> void: tap(0, Vector2(130 * D.u(), D.size.y - 110 * D.u()), false)
func talk(P: Node) -> void:   # яриаг дуустал нь товшино
	var n := 0
	while P.on and n < 1500:
		n += 6; if P.talking() and P.L_()[0] != "hush": P.tap(Vector2(400, 200))
		await wait(6)
func climb(x: float, z: float, top: float) -> void:
	push(0, -1); var n := 0; while n < 600 and not (absf(D.hero.position.y - top) < .02 and D.hero.act_name == ""): await wait(1); n += 1
	off(); await wait(20); ok(absf(D.hero.position.y - top) < .02, "climbed to %.1f in %.1f s, at %s" % [top, n / 60.0, D.hero.position])
func _initialize() -> void:
	o = OS.get_cmdline_user_args()[0]; pic = OS.get_cmdline_user_args().size() > 1; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.peace = 9999.0; D.hongor.state = "off"; D.tseej.state = "off"
	var P: Node3D = D.davaa; var F: Script = D.Field
	mates(3.6, -88.6, 180); push(0, -1); await wait(40); off(); await wait(30); ok(P.scene == "fork", "choice talk starts"); await wait(60); await shoot("d_fork"); await talk(P); ok(not P.on and P.seen.has("fork"), "talk over"); await wait(10)
	for w in [["ladder", -8.0, "rope", -6.9], ["holds", -4.4, "holds2", -2.6]]:
		mates(w[1], -94.6, 180); D.hero.position.y = F.height(w[1], -94.6); await wait(5); push(0, -1); await wait(50); ok(not D.spot.is_empty() and D.spot[2] == 0, w[0] + " grabbed %s" % [D.spot]); if w[1] == -8.0: await shoot("d_ladder")
		await climb(w[1], -96, F.WALL[0].top); await wait(60); ok(absf(D.munkh.body.position.y - D.hero.position.y) < .1, "munkh up too %s" % D.munkh.body.position)
		D.hero.position = Vector3(w[3], F.WALL[0].top, -99.4); D.yaw = 180; await wait(4); push(0, -1); await wait(60); ok(not D.spot.is_empty() and D.spot[2] == 1, w[2] + " grabbed"); if w[1] == -4.4: await shoot("d_holds")
		await climb(w[3], -100.6, F.WALL[1].top)
	mates(-.5, -98.2, 180); D.hero.position.y = F.WALL[0].top; push(0, -1); await wait(24); off(); await wait(30); ok(D.bag.have.get("zoos", 0) == 1, "coin by the camp fire"); await shoot("d_camp"); mates(13.6, -101.4, 90); await wait(30); push(1, 0); await wait(20); off(); await wait(10); ok(D.bag.have.get("zoos", 0) == 2, "coin on the bank %s" % D.hero.position); await shoot("d_bank")
	mates(-4.2, -103.8, 180); D.hero.position.y = F.WALL[1].top; D.munkh.body.position.y = D.hero.position.y; await wait(60); push(0, -1); await wait(45); off(); await wait(10); ok(P.scene == "hill", "vista starts %s" % D.hero.position)
	if pic: await wait(25); await shoot("d_hill0"); await wait(220); await shoot("d_hill1"); print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	var n := 0; while P.line < 1 and n < 700: await wait(1); n += 1
	await wait(110 if pic else 20); await shoot("d_hill2"); P.tap(Vector2(400, 200)); await wait(2); P.tap(Vector2(400, 200)); await wait(50); await shoot("d_hill3"); await talk(P); ok(not P.on and D.field.reach == 1.0 and D.cam.far < 61, "vista over")
	mates(1.6, -123.4, 180); await wait(30); ok(P.use() == "Сал" and D.buttons().has("use"), "raft button %s" % D.hero.position); await shoot("d_sal0"); D.do("use"); await wait(130); await shoot("d_sal1"); ok(P.scene == "sal", "riding"); n = 0; while P.on and n < 600: await wait(1); n += 1
	await wait(20); ok(D.hero.position.z < -128.5 and not P.on and F.edge(Vector2(D.hero.position.x, D.hero.position.z)) < 0.0, "north bank %s" % D.hero.position); await shoot("d_sal2"); D.do("use"); await wait(10); n = 0; while P.on and n < 600: await wait(1); n += 1
	ok(D.hero.position.z > -126.0, "and back"); var K: Dictionary = P.keep(); P.restore({}); P.restore(K); ok(P.dock == 0 and P.seen.size() == 2, "saved")
	var R: PackedVector2Array = D.quest.route(Vector3(0, 0, 2), D.foes.all[-2].home); ok(R.size() > 330, "way to the boss, %d cells" % R.size()); R = D.quest.route(D.foes.all[-2].home, D.road.rim_at()); ok(R.size() > 200, "way to the edge, %d cells" % R.size())
	print("bad ", bad); quit()
