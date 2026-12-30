# Мангасаас унах уут (uut.gd): -- хавтас [none]. Унах, газарт хэвтэх, нээгдэх, хадгалалт
extends "res://shotfield.gd"
var bad := 0; var pic := true; var o := ""
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(k: String) -> void:
	if not pic: return
	RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/%s.png" % [o, k]); RenderingServer.render_loop_enabled = false
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = a.size() < 2; D = load("res://demo.tscn").instantiate(); root.add_child(D); root.size = Vector2i(1266, 585) if pic else Vector2i(1690, 780); await wait(3); RenderingServer.render_loop_enabled = false
	D.munkh.restore({"met": true}); D.munkh.state = "follow"; D.quest.sync(); D.peace = 1e9; for f in D.foes.all: f.on = false; f.wait = 1e9; f.visible = false
	var B: Node = D.bag; var U: Script = B.Uut; put(-1.0, -28.0, 60); D.munkh.body.position = D.hero.position + Vector3(-.5, 0, .4); await wait(60); B.toast = []; B.restore({"worn": {"body": "deel", "foot": "gutal"}, "lvl": {}, "ground": 99}); ok(B.lying.is_empty(), "clean")
	for big in [false, true]:
		var n0: String = B.next_(); B.drop(D.hero.position + Vector3(1.6, 0, .2), big); var w: Array = B.lying[-1]; ok(w[1].get_script() == U and w[1].big == big and w[0] == n0, "bag with " + n0); ok(B.toast[0] == "" and not (B.I.ITEM[n0][0] as String).to_lower() in String(B.toast[1]), "does not say what: %s" % B.toast[1]); var b := "b" if big else "a"
		for i in 4: await wait(10); await shoot(b + "0_%d" % i)
		await wait(40); await shoot(b + "1"); ok(not B.owns(n0) and D.munkh.word == "" and B.card.is_empty(), "closed: nothing known"); var s: Dictionary = JSON.parse_string(JSON.stringify(B.keep())); ok(s.lying.size() == 1 and (s.lying[0].size() == 5) == big, "saved %s" % [s.lying])
		var g: Vector2 = Vector2(w[3].x - D.hero.position.x, w[3].z - D.hero.position.z).normalized(); var n := 0
		while not w in [] and B.lying.has(w) and n < 200: g = Vector2(w[3].x - D.hero.position.x, w[3].z - D.hero.position.z).normalized(); D.joy = g * .8; await wait(1); n += 1
		D.joy = Vector2.ZERO; ok(n < 200 and B.owns(n0) and B.card[0] == n0 and B.opening.size() == 1, "picked up, opens"); ok(D.munkh.word == "", "Munkh waits")
		for i in 10: await shoot(b + "2_%02d" % i); await wait(7)
		if not big: await wait(30); ok(D.munkh.word != "", "Munkh knows it only after the bag opens"); await shoot(b + "3")
		await wait(180); ok(B.card.is_empty() and B.opening.is_empty() and B.quiet(), "gone"); B.toast = []; D.munkh.word = ""
	# дахин олдсон хувцас: түвшин ахина
	B.have = {}; for n in ["malgai", "bugui", "huyag", "bus"]: B.have[n] = 1
	B._lay("malgai", D.field.solve(D.hero.position)); await wait(45); await wait(60); ok(B.level("malgai") == 2 and "2-р" in String(B.card[2]), "level up card: %s" % [B.card]); await shoot("c_level"); await wait(200)
	# хуучин хадгалалт: газарт хувцас, зоос хэвтэж байсан
	B.restore({"worn": {"body": "deel"}, "lvl": {}, "ground": 99, "lying": [["huyag", 3.0, 0.0, -28.0], ["zoos", 4.0, 0.0, -28.0], ["bus", 5.0, 0.0, -28.0, 1]]}); await wait(5)
	ok(B.lying.size() == 3 and B.lying[0][1].get_script() == U and not B.lying[0][1].big and B.lying[1][1] is MeshInstance3D and B.lying[2][1].big, "old save: clothes as bags, coin as it was"); D.hero.position = D.field.solve(Vector3(3, 0, -28)); await wait(50); ok(B.owns("huyag"), "old one opens too")
	B.hush(); ok(B.opening.is_empty() and B.card.is_empty(), "hushed"); print("bad ", bad); quit()
