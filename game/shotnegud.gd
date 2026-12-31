# Нэг л удаа заах (zaavar.gd name_a, tell), доод зүүн үг, цүнхний байр, тулааны дээд зүүн самбар: godot --headless --fixed-fps 60 -s shotnegud.gd   ("bad 0" бол зөв)
extends "res://shotonis.gd"
func run_(n: int) -> void: for i in n: D.zaa._tick(1.0 / 60.0)   # цаг л явна: тулаан, зураг зогссон үед
func _initialize() -> void:
	D = load("res://demo.tscn").instantiate(); root.add_child(D); root.size = Vector2i(1688, 780); await wait(15); D.zaa.all_(); D.munkh.restore({"met": true}); D.solve_puzzles(true); var Z: Node3D = D.zaa; var k: float = D.u()
	mates(1.5, -62.0, 180.0); D.peace = 1e9; await wait(20)
	for b in ["hit", "jump", "dodge"]:
		ok(Z.name_a(b) == 1.0, "name of " + b + " before the first press"); D.do(b); await wait(70); ok(Z.name_a(b) == 0.0, "no name of " + b + " after it")
	var B: Dictionary = D.buttons(); ok(B.has("bag") and B.bag[0].y > B.dodge[0].y + B.dodge[1] and absf(B.bag[0].x - B.dodge[0].x) < 8 * k and B.bag[1] < B.dodge[1], "bag under the dodge button, smaller")
	for left in [false, true]:
		for z in [.8, 1.0, 1.3]:
			D.menu.o.left = left; D.menu.o.bt_size = z; var C: Dictionary = D.buttons(); var s := D.pad.sample() as Dictionary
			for L in [C, s]: for a in L: for b in L: if a < b: ok(L[a][0].distance_to(L[b][0]) >= L[a][1] + L[b][1] - k, "%s and %s apart, left %s, %.1f" % [a, b, left, z])
	D.menu.o.left = false; D.menu.o.bt_size = 1.0; D.menu.o.bt_at = {"dodge": [-30.0, -10.0]}; ok(D.buttons().bag[0].distance_to(D.buttons().dodge[0]) < 70 * k, "bag follows a moved dodge button"); D.menu.o.bt_at = {}
	var f: Node3D = D.foes.all[0]; f.position = D.hero.position + Vector3(0, 0, -1.2); f.on = true; f.visible = true; D.garalt.seen.append(f.kind); D.f3.touch(f, false); await until(func(): return D.f3.on and D.f3.state == "fight" and D.trans < 0.0, 600)
	ok(not D.f3.buttons().has("bag"), "no bag in a fight"); D.set_process(false); D.ui.visible = false; await wait(3); Z.cue = {}; Z.step_ = ""; D.hero.act("")
	ok(Z.tell("Бултах!", "navch") == "Бултах!", "dodge word the first time"); D.hp -= 5.0; run_(60); ok(Z.tell("Бултах!", "navch") == "Бултах!", "word again after being hit")
	D.hero.act_name = "roll"; run_(60); D.hero.act_name = ""; ok(Z.tell("Бултах!", "yast") == "", "no dodge word once dodged, any monster"); ok(Z.tell("Үсэр!", "yast") == "Үсэр!", "a new move is told"); D.hero.lift = .3; run_(60); D.hero.lift = 0.0; ok(Z.tell("Үсэр!", "yast") == "" and Z.tell("Үсэр!", "navch") == "Үсэр!", "jump word once for each monster kind")
	var hud: Rect2 = D.hud.box(); ok(hud.position.x < 60 * k and hud.position.y < 20 * k and hud.end.y < 110 * k, "hero's plate at the top left")
	for S in [Vector2i(1688, 780), Vector2i(1366, 768), Vector2i(1024, 768)]: root.size = S; await wait(3); var A: Vector2 = D.hud.mid(300 * D.u()); ok(A.x - A.y / 2 > D.hud.box().end.x and A.x + A.y / 2 < D.f3.buttons().pause[0].x - D.f3.buttons().pause[1], "boss bar between the plate and pause %s" % S)
	var t: Dictionary = Z.keep(); Z.restore({}); ok(Z.name_a("hit") == 1.0, "a new game teaches again"); Z.restore(t); ok(Z.name_a("hit") == 0.0 and Z.name_a("dodge") == 0.0 and Z.tell("Бултах!", "navch") == "", "learnt things stay in the save")
	print("bad ", bad); quit()
