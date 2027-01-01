# Мангасаас унах уут (uut.gd): -- хавтас [none]. Унах, газарт хэвтэх, нээгдэх, хадгалалт
extends "res://shotfield.gd"
var bad := 0; var pic := true; var o := ""
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(k: String) -> void:
	if not pic: return
	RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/%s.png" % [o, k]); RenderingServer.render_loop_enabled = false
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = a.size() < 2; root.size = Vector2i(1266, 585) if pic else Vector2i(1690, 780); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(3); RenderingServer.render_loop_enabled = false
	D.munkh.restore({"met": true}); D.munkh.state = "follow"; D.quest.sync(); D.peace = 1e9; for f in D.foes.all: f.on = false; f.wait = 1e9; f.visible = false
	var B: Node = D.bag; var U: Script = B.Uut; put(-1.0, -28.0, 60); D.munkh.body.position = D.hero.position + Vector3(-.5, 0, .4); await wait(60); B.toast = []; B.restore({"worn": {"body": "deel", "foot": "gutal"}, "lvl": {}, "ground": 99}); ok(B.lying.is_empty(), "clean")
	for big in [false, true]:
		var n0: String = B.next_(); B.drop(D.hero.position + Vector3(1.6, 0, .2), big); var w: Array = B.lying[-1]; ok(w[1].get_script() == U and w[1].big == big and w[0] == n0, "bag with " + n0); ok(B.toast[0] == "" and not (B.I.ITEM[n0][0] as String).to_lower() in String(B.toast[1]), "does not say what: %s" % B.toast[1]); var b := "b" if big else "a"
		D.duu.log.clear(); for i in 4: await wait(10); ok(D.duu.log.any(func(q): return q[1] == "uut_buuh") == (i == 3), "silent in the air, heard at the landing %d" % i); await shoot(b + "0_%d" % i)
		await wait(40); await shoot(b + "1"); ok(not B.owns(n0) and D.munkh.word == "" and B.card.is_empty(), "closed: nothing known"); var s: Dictionary = JSON.parse_string(JSON.stringify(B.keep())); ok(s.lying.size() == 1 and (s.lying[0].size() == 5) == big, "saved %s" % [s.lying])
		D.duu.log.clear(); var n := 0
		if not big:   # дээгүүр нь гүйж өнгөрөхөд нээгдэхгүй, саяхан цохисон бол товч түр хүлээнэ
			var far: Vector3 = w[3] + Vector3(2.4, 0, 0); D.hero.position = D.field.solve(far); await wait(10); ok(D.using() == null and not D.buttons().has("use"), "no button from afar"); D.joy = Vector2(-1, 0); await wait(80); D.joy = Vector2.ZERO; ok(B.lying.has(w) and not B.owns(n0), "running over it does not open it"); D.hero.position = D.field.solve(w[3] + Vector3(.7, 0, 0)); await wait(40); D.hero.position = D.field.solve(far); await wait(5)
			D.do("hit"); await wait(2); D.idle = 0.0; D.hero.position = D.field.solve(w[3] + Vector3(.7, 0, 0)); await wait(6); ok(B.use() == "", "not while striking"); await wait(80); ok(D.buttons().has("use") and D.using() == B, "button when near"); ok(D.zaa.name_a("use", "Нээх") == 1.0, "named the first time"); await shoot("a1_near")
			D.do("hit"); await wait(30); ok(B.lying.has(w), "a strike does not open it"); D.hero.act_name = ""; await wait(60); D.hero.position = D.field.solve(w[3] + Vector3(.7, 0, 0)); await wait(40)
			var spot: Vector2 = D.at(w[3] + Vector3(0, .2, 0)); tap(4, spot - Vector2(0, 70) * D.u(), true); tap(4, spot - Vector2(0, 70) * D.u(), false); await wait(40); ok(B.lying.has(w), "a tap beside it does nothing"); var bt: Vector2 = D.buttons().use[0]; tap(4, bt, true); await wait(1); tap(4, bt, false)
		else:   # хоёр дахийг нь: уутыг өөрийг нь дарна, нэр нь дахиж гарахгүй
			D.hero.position = D.field.solve(w[3] + Vector3(.7, 0, .3)); await wait(90); ok(D.buttons().has("use") and D.zaa.name_a("use", "Нээх") < .01, "button without its name"); await shoot("b1_near"); var spot: Vector2 = D.at(w[3] + Vector3(0, .2, 0)); tap(4, spot, true); await wait(1); tap(4, spot, false)
		D.joy = Vector2.ZERO; ok(n < 200 and B.owns(n0) and B.card[0] == n0 and B.opening.size() == 1, "pressed, opens"); ok(D.duu.log.any(func(q): return q[1] == "uut_neeh") and not D.duu.log.any(func(q): return q[1] == "pickup"), "opening sound"); ok(D.munkh.word == "", "Munkh waits")
		for i in 10: await shoot(b + "2_%02d" % i); await wait(7)
		if not big: await wait(30); ok(D.munkh.word != "", "Munkh knows it only after the bag opens"); await shoot(b + "3")
		await wait(180); ok(B.card.is_empty() and B.opening.is_empty() and B.quiet(), "gone"); B.toast = []; D.munkh.word = ""
	# дахин олдсон хувцас: түвшин ахина
	B.have = {}; for n in ["malgai", "bugui", "huyag", "bus"]: B.have[n] = 1
	B._lay("malgai", D.field.solve(D.hero.position)); await wait(100); D.do("use"); await wait(5); ok(B.level("malgai") == 2 and "2-р" in String(B.card[2]), "level up card: %s" % [B.card]); await shoot("c_level"); await wait(200)
	# хуучин хадгалалт: газарт хувцас, зоос хэвтэж байсан
	B.restore({"worn": {"body": "deel"}, "lvl": {}, "ground": 99, "lying": [["huyag", 3.0, 0.0, -28.0], ["zoos", 4.0, 0.0, -28.0], ["bus", 5.0, 0.0, -28.0, 1]]}); await wait(5)
	ok(B.lying.size() == 3 and B.lying[0][1].get_script() == U and not B.lying[0][1].big and B.lying[1][1] is MeshInstance3D and B.lying[2][1].big, "old save: clothes as bags, coin as it was"); D.hero.position = D.field.solve(Vector3(3, 0, -28)); await wait(90); ok(not B.owns("huyag") and B.use() != "", "waits for the press"); D.pad.keys = true; var e := InputEventKey.new(); e.physical_keycode = KEY_E; e.pressed = true; D._input(e); await wait(3); ok(B.owns("huyag"), "old one opens too")
	B.hush(); ok(B.opening.is_empty() and B.card.is_empty(), "hushed"); print("bad ", bad); quit()
