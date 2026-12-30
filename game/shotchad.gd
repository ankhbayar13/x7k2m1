# Хувцасны түвшин, унах дараалал, «Чадвар» хуудас, сурах цохилт, оньсогын шагнал, хуучин хадгалалт: -- хавтас [none]
extends "res://shotfield.gd"
var bad := 0; var pic := true
func snap(f: String) -> void: if pic: await super(f)
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func touch(p: Vector2) -> void: tap(3, p, true); await wait(2); tap(3, p, false); await wait(3)
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); var o: String = A[0]; pic = A.size() < 2; root.size = Vector2i(1266, 585)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); D.peace = 999.0; D.munkh.restore({"met": true}); var B: Node = D.bag; var C: Node = D.chad; C.known = C.strikes()
	ok(D.chain() == ["hit1", "hit2", "stab"], "starts with three strikes"); ok(not B.lying.any(func(w): return B.I.ITEM[w[0]][1] != ""), "no clothes on the ground"); ok(B.lying.size() == 3, "key and two coins")
	# унах дараалал
	var got := []; for i in 14:
		B.drop(D.hero.position + Vector3(9, 0, 9)); if B.lying.size() < 4: break
		var w: Array = B.lying[-1]; got.append(w[0]); if i == 0: B.toast = []
		if i == 5: put(w[3].x, w[3].z + 1.2, 180); await wait(30); await snap(o + "/c_drop.png")
		w[1].queue_free(); B.lying.erase(w); B.take(w[0]); if i < 4: B.put_on(w[0])
		if i == 5: await wait(4); await snap(o + "/c_up.png"); ok(B.toast.size() > 0 and "2-р түвшинд" in String(B.toast[1]), "level toast %s" % [B.toast])
	print(got); ok(got == ["malgai", "bugui", "huyag", "bus", "malgai", "bugui", "huyag", "bus", "gutal"] , "new clothes first, then levels, then nothing"); ok(B.I.LEVELS.all(func(n): return B.level(n) == 2), "all at level 2"); ok(B.level("deel") == 0, "deel has no level")
	ok([B.stat("hp"), B.stat("atk"), B.stat("def"), B.stat("spd")] == [145.0, 14.0, 9.0, 12.0], "stats %s" % [[B.stat("hp"), B.stat("atk"), B.stat("def"), B.stat("spd")]])
	# самбар: хоёр хуудас
	put(0, 6, 180); await wait(10); B._give("tulhuur", 1); B._give("bugui2", 1); B._give("zoos", 2); B._give("borts", 1); B.lvl.malgai = 1; B.toast = []; await touch(D.buttons().bag[0]); await wait(10); await snap(o + "/c_huv.png"); B.lvl.malgai = 2
	await touch(B.area(B.TABS[1]).get_center()); ok(B.page == 1 and B.open, "second page by touch"); await wait(6); await snap(o + "/c_chad0.png"); await touch(B.area(C.cell(3)).get_center()); ok("сураагүй" in B.note and B.doll.act_name == "", "not learned yet"); await touch(B.area(C.cell(0)).get_center()); ok(B.doll.act_name == "hit1", "doll shows the strike"); await wait(12); await snap(o + "/c_chad1.png")
	D.hongor.state = "saved"; D.tseej.done = true; ok(D.chain() == D.CHAIN, "five strikes"); C.picks = {"hp": 1, "atk": 2, "def": 0}; await touch(B.area(C.cell(4)).get_center()); await wait(20); await snap(o + "/c_chad2.png"); ok(B.stat("hp") == 160 and B.stat("atk") == 16, "picks count in stats")
	for i in 5: await touch(B.area(C.cell(i)).get_center()); ok(B.doll.act_name == D.CHAIN[i], "cell %d shows %s" % [i, D.CHAIN[i]])
	await touch(B.area(B.TABS[0]).get_center()); ok(B.page == 0 and not B.doll.armed, "back to clothes"); await touch(B.area(B.CLOSE).get_center()); ok(not B.open, "closed")
	# шинэ цохилтын мэдэгдэл
	C.picks = {"hp": 0, "atk": 0, "def": 0}; D.peace = 5.0; await wait(20); ok(B.toast.size() > 0 and "Шинэ цохилт" in String(B.toast[1]), "says the new strike %s" % [B.toast]); await snap(o + "/c_new.png")
	# шагнал: 2 оньсого тутамд
	await wait(420); C.force = true; D.mur.solved = 0; for q in [D.gol, D.gurav, D.ovoo, D.shagai, D.jil, D.aya]: q.done = false
	D.ger.done = true; D.peace = 999.0; await wait(90); ok(not C.on, "one puzzle: nothing %d %s" % [C.solved(), [D.mur.solved, D.gol.done, D.gurav.done, D.ovoo.done, D.shagai.done, D.jil.done, D.aya.done]]); D.mur.solved = 3; var n := 0
	while not C.on and n < 300: await wait(1); n += 1
	ok(C.on, "two puzzles: choose"); await wait(60); await snap(o + "/c_pick0.png"); var hp: float = B.stat("hp"); await touch(C.card(0).get_center()); await wait(20); await snap(o + "/c_pick1.png"); await wait(140); ok(not C.on and C.picks.hp == 1 and B.stat("hp") == hp + 15, "life chosen"); await wait(120); ok(not C.on, "asked once"); ok(D.hp >= B.stat("hp") - 1.0 or D.hp > 0, "hp %s of %s" % [D.hp, B.stat("hp")])
	# хадгалалт
	var s := JSON.stringify(D.save.data()); B.lvl = {}; C.picks = {"hp": 0, "atk": 0, "def": 0}; var j: Dictionary = JSON.parse_string(s); B.restore(j.bag); C.restore(j.chadvar); ok(B.level("bus") == 2 and C.picks.hp == 1, "saved levels and picks")
	B.restore({"worn": {"body": "deel", "foot": "gutal2", "chest": "muruvch"}, "have": {"gutal": 1, "har": 1, "malgai": 2}, "ground": 7, "kills": 3, "lying": [["bugui", 3, 0, 0], ["muruvch", 1, 0, 2], ["zoos", -0.5, 0, -98.9], ["har", 1.7, 0, -0.7]]})
	ok(B.worn == {"body": "deel", "foot": "gutal", "chest": "huyag"} and B.level("gutal") == 2 and B.have == {"har": 1, "malgai": 1}, "old save: %s %s %s" % [B.worn, B.have, B.lvl]); ok(B.lying.map(func(w): return w[0]) == ["huyag", "zoos"], "old ground %s" % [B.lying.map(func(w): return w[0])])
	print("bad ", bad); quit()
