# Цүнх, самбар, түүх, унах зүйлийг хуруугаар шалгах: -- хавтас [none]
extends "res://shotfield.gd"
var bad := 0
var pic := true
func snap(f: String) -> void: if pic: await super(f)
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func touch(p: Vector2) -> void: tap(3, p, true); await wait(2); tap(3, p, false); await wait(3)
func cell(n: String) -> Vector2: return D.bag.area(D.bag.cell_at(D.bag.list().find(n))).get_center()
func slot(s: String) -> Vector2: return D.bag.area(D.bag.slot_at(D.bag.I.SLOT.keys().find(s))).get_center()
func untie(s: String) -> void:   # хажууд нь очсон уутыг дэлгэцийн «Нээх»-ээр нээнэ
	var n := 0; while D.bag.use() == "" and n < 120: await wait(1); n += 1
	ok(D.bag.use() != "" and D.buttons().has("use"), "button for " + s); if D.buttons().has("use"): await touch(D.buttons().use[0])
var left_ := 2   # авч амжаагүй зоос
func _initialize() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; pic = OS.get_cmdline_user_args().size() != 2; if not pic: root.size = Vector2i(1688, 780)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); D.peace = 999.0; var B: Node = D.bag
	if OS.get_cmdline_user_args().size() > 2:   # 3 дахь аргумент: зөвхөн хоёр зураг
		pic = true; for n in ["malgai", "bugui", "bus", "tulhuur"]: B._give(n, 1)
		B.fresh = 4; await wait(4); await snap(o + "/q0.png"); await touch(D.buttons().bag[0]); ok(B.open, "open"); await touch(cell("bus")); ok(B.worn.has("belt"), "wear by touch"); await snap(o + "/q1.png"); await touch(B.area(B.CLOSE).get_center()); ok(not B.open, "close"); quit(); return
	await snap(o + "/b0.png"); ok(B.stat("hp") == 100 and B.stat("atk") == 10 and B.stat("def") == 0 and B.stat("spd") == 10, "start stats as before")
	# бусад товчтой давхцахгүй
	var P: Dictionary = D.buttons(); for b in P: if b != "bag": ok(P.bag[0].distance_to(P[b][0]) > P.bag[1] + P[b][1] + 8 * D.u() * minf(1.0, D.pad.big()), "bag clear of " + b)
	for n in D.KNOB: ok(D.bar(n).end.x + 22 * D.u() < P.bag[0].x - P.bag[1] or D.bar(n).end.y + 16 * D.u() < P.bag[0].y - P.bag[1], "bag clear of slider " + n)
	for g in [["har", 1.75, -0.7], ["malgai", 0.1, 1.0], ["bugui", 3.0, -0.3], ["bus", -2.2, -2.6]]: B._lay(g[0], D.field.solve(Vector3(g[1], D.Field.height(g[1], g[2]), g[2])))   # мангасаас унасан мэт
	# joystick-ээр алхаж түүх
	put(0.9, 1.0, -90); var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); await wait(5); tap(0, j, true); drag(0, j + Vector2(-50, 0) * k); var n := 0
	while n < 40: await wait(1); n += 1
	tap(0, j, false); ok(B.have.is_empty(), "walking over the bag does not open it"); put(.1, 1.0, 0); await untie("hat"); ok(B.have.has("malgai"), "hat"); await wait(8); await snap(o + "/b1.png")
	put(3.0, -0.3, 0); await untie("bracer"); put(-2.2, -2.6, 0); await untie("belt"); ok(B.have.has("bugui") and B.have.has("bus"), "bracer, belt")
	put(-6.2, -103.2, 0); D.hero.position.y = D.Field.WALL[1].top; await wait(30); ok(B.have.has("tulhuur"), "key on cliff"); ok(B.fresh == 4, "badge 4"); put(1.75, -0.7, 0); await wait(30); ok(B.have.has("har"), "black outfit found"); await snap(o + "/b2.png"); put(-1.2, 1.4, 0); await wait(20)
	# хар хувцас: өмсөхөд дүр, самбарын дүр хоёулаа солигдоно, тайлахад цэнхэр дээл буцна
	await touch(D.buttons().bag[0]); await touch(cell("har")); ok(B.worn.body == "har" and B.have.has("deel") and not B.have.has("har") and D.hero.look == "har" and B.doll.look == "har" and D.hero.part.har.visible and not D.hero.part.deel.visible, "wear black outfit"); ok(B.stat("hp") == 100 and B.stat("spd") == 12, "black outfit stats"); await snap(o + "/h0.png")
	await touch(B.area(B.CLOSE).get_center()); ok(D.hero.look == "har" and D.hero.visible, "black outfit in the forest"); await wait(20); await snap(o + "/h1.png")
	await touch(D.buttons().bag[0]); await touch(slot("body")); ok(B.worn.body == "deel" and B.have.has("har") and not B.have.has("deel") and D.hero.look == "deel" and D.hero.part.deel.visible and not D.hero.part.har.visible, "take off: blue deel back"); await touch(cell("har")); await touch(cell("deel")); ok(D.hero.look == "deel" and B.have.has("har"), "swap by touching deel"); B.fresh = 4; await touch(B.area(B.CLOSE).get_center()); put(-1.2, 1.4, 0); await wait(20)
	# самбар, зогсолт
	await touch(D.buttons().bag[0]); ok(B.open, "panel open"); var was: Vector3 = D.mob.position; var t0: float = D.mob.t; var q0: Vector3 = D.hero.position; print("size ", D.size); await wait(60); ok(D.mob.position == was and D.mob.t == t0 and D.hero.position == q0, "world paused"); await snap(o + "/p0.png")
	await touch(cell("malgai")); await touch(cell("bugui")); ok(B.stat("def") == 2 and B.stat("atk") == 12 and B.worn.head == "malgai" and not B.have.has("malgai"), "wear hat, bracer"); await snap(o + "/p1.png")
	await touch(cell("tulhuur")); ok(B.have.has("tulhuur") and B.note.begins_with("Түлхүүр"), "key not worn"); await touch(cell("bus")); ok(B.stat("hp") == 130, "belt hp 130")
	await touch(slot("body")); ok(B.stat("hp") == 110 and B.have.has("deel"), "take off deel"); await touch(slot("chest")); await snap(o + "/p2.png"); await touch(cell("deel")); ok(B.stat("hp") == 130, "deel back on")
	var full := Rect2(Vector2.ZERO, D.size); var fit := full.encloses(B.area(B.CLOSE)); for i in 12: fit = fit and full.encloses(B.area(B.cell_at(i))) and full.encloses(B.area(B.slot_at(i % 6)))
	ok(fit, "panel inside screen")
	var x: Vector2 = B.area(B.CLOSE).get_center(); await touch(x); ok(not B.open and D.field.visible and D.hero.visible and D.mob.visible, "closed"); await wait(10); await snap(o + "/b3.png")
	# хурд
	var v := []; for w in [false, true]:
		put(-1.5, 0.8, 90); tap(0, j, true); drag(0, j + Vector2(56, 0) * k); await wait(40); v.append(D.v.length()); tap(0, j, false); await wait(20); if not w: B.take("gutal"); ok(B.level("gutal") == 2 and not B.have.has("gutal"), "second pair raises the level")
	ok(B.stat("spd") == 12 and absf(v[1] / v[0] - 1.2) < 0.02 and B.worn.foot == "gutal", "boots level 2, speed %.2f -> %.2f" % v)
	# тулаан: хувцастай, хувцасгүй
	var got := []; for w in [true, false]:
		if not w: for s in B.worn.keys(): B.take_off(s)
		put(-1.2, 1.4, -90); D.shift(D._enter.bind(false)); await wait(66); D.foes.cool = 99.0; var h: float = D.hp; D._hurt_hero(15); await wait(40); var a: float = h - D.hp; D.hero.position.x = 0.0; D.mob.position.x = 0.85; D.mob.play("idle"); D.foes.vx = 0.0; var m: float = D.mhp; D.hero.armed = true; D.calm = 5.0; D.do("hit"); await wait(30); got.append([h, a, m - D.mhp])
		if w: await snap(o + "/g0.png"); ok(not D.buttons().has("bag"), "no bag in fight")
		D._hurt_mob(99, 1.0); n = 0
		while D.fight and n < 400: await wait(1); n += 1
		await wait(75); ok(B.lying.size() == left_ + 1 and B.lying[-1][3].distance_to(D.hero.position) < 1.2, "dropped " + str(B.lying.map(func(q): return q[0]))); await snap(o + "/g%d.png" % (1 if w else 2))
		var q: Vector3 = B.lying[-1][3]; put(q.x, q.z, 0); await untie("drop"); ok(B.lying.size() == left_, "drop opened")
	print("dressed/naked [hp, taken, dealt]: ", got); ok(got[0] == [130.0, 13.0, 10.0] and got[1] == [80.0, 15.0, 8.0], "fight numbers")
	# бүгдийг цүнхэнд: 8 нүдэнд багтана; авирч байхад нээх
	B._give("huyag", 1); await touch(D.buttons().bag[0]); await wait(4); ok(B.list().size() == 8, "9 kinds %s" % [B.list()]); await snap(o + "/p3.png"); await touch(B.area(B.CLOSE).get_center())
	put(-8.0, -94.8, 180); await wait(3); tap(0, j, true); drag(0, j + Vector2(0, -56) * k); await wait(40); var y: float = D.hero.position.y; await touch(D.buttons().bag[0]); await wait(20); ok(B.open and absf(D.hero.position.y - y) < 0.1, "open while climbing"); await touch(B.area(B.CLOSE).get_center()); ok(not D.spot.is_empty(), "still on ladder"); await wait(5); await snap(o + "/b4.png")
	print("bad ", bad); quit()
