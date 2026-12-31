# Эхний 4 оньсого, наймаачин: godot --headless --fixed-fps 60 -s shotonis.gd -- хавтас mur|ger|naim|gol|gurav|save [pic] [keys]   ("bad 0" бол зөв)
extends "res://shotdavaa.gd"
var keys := false
func tch(p: Vector2) -> void: tap(1, p, true); await wait(2); tap(1, p, false); await wait(2)
func key(c: int) -> void:
	for v in [true, false]: var e := InputEventKey.new(); e.keycode = c; e.physical_keycode = c; e.pressed = v; Input.parse_input_event(e); await wait(2)
func until(f: Callable, n := 900) -> bool:
	while n > 0 and not f.call(): await wait(1); n -= 1
	return n > 0
func lines(P: Node, name: String, shots := {}) -> void:   # name үзэгдлийн яриаг дуустал; shots: мөр -> зургийн нэр
	if quick_ and P.on and P.scene == name: await rush(P, func(): return P.scene != name); ok(P.scene != name or not P.on, "quick taps run through " + name); await wait(30); return
	var n := 0; var shot_ := -1
	while P.on and P.scene == name and n < 3000:
		if P.talking() and shots.has(P.line) and P.line != shot_ and P.t > (1.1 if P.L_()[0] != "hush" else 1.5): shot_ = P.line; await shoot(shots[P.line])
		if P.talking() and P.L_()[0] != "hush" and P.t > (1.3 if shots.has(P.line) else 0.25): P.tap(Vector2(400, 200))
		await wait(3); n += 3
func use_() -> void:
	if keys: await key(KEY_E)
	else: await tch(D.buttons().use[0])
func reload() -> void: var s: String = D.save.text(D.save.data()); ok(D.save.load_text(s), "saved and loaded"); D.peace = 9999.0; await wait(5)
func start(x: float, z: float, y := 180.0) -> void: mates(x, z, y); D.zaa.skip_all() if D.zaa.has_method("skip_all") else null; await wait(6)
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); o = A[0]; pic = "pic" in A; keys = "keys" in A; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.peace = 9999.0; D.hongor.state = "off"; D.tseej.state = "off"; D.solve_puzzles(false)
	await call(A[1]); print("bad ", bad + poor); quit()
func mur() -> void:
	var P: Node3D = D.mur; var F: Script = D.Field; await start(1.0, -28.2); push(0, -1); await until(func(): return P.on, 200); off(); ok(P.scene == "talk", "talk at the first fork"); await lines(P, "talk", {0: "m_fork", 2: "m_talk"}); await wait(30); await shoot("m_lanes")
	for i in 3:
		if i == 2: D.hero.position = at_(F.FORK[2] + Vector2(0, 2.6)); D.munkh.body.position = at_(F.FORK[2] + Vector2(.6, 3.0)); D.yaw = 180; push(0, -1); await until(func(): return P.on, 200); off(); ok(P.scene == "false", "warning at the last fork"); await lines(P, "false"); await wait(10)
		for j in 3:
			var c: Curve2D = P.lane[i][j][1]; mates(c.sample_baked(1.7).x, c.sample_baked(1.7).y, 180); await wait(8); ok(P.use() == "Мөр хар", "look button %d %d" % [i, j]); await use_(); ok(P.scene == "look", "looks"); await wait(100); await shoot("m_look%d%d" % [i, j]); await lines(P, "look")
		var w := 1 if i != 1 else 0; for k in (4 if i == 2 else 1):   # буруу жим
			var e: Vector2 = F.TRAIL[i][w][-1]; mates(e.x, e.y + 1.4, 180); push(0, -1); await until(func(): return P.on, 200); off(); if not P.on: D.hero.position = at_(e); await wait(3)
			ok(P.scene == "back", "false trail comes back %d" % i); await until(func(): return P.scene == "again"); await wait(30); if k == 0: await shoot("m_again%d" % i)
			await lines(P, "again"); ok(not P.on and D.hero.position.distance_to(P.at(F.FORK[i])) < 2.3, "at the fork again"); await wait(6)
		if i == 2: await wait(80); ok(P.spark.visible, "the right trail shines"); await shoot("m_shine")
		var g: Vector2 = F.TRAIL[i][F.TRUE_[i]][-1]; D.hero.position = at_(g + Vector2(0, .6)); await wait(8); ok(P.solved == i + 1, "fork %d solved" % i); await reload(); ok(P.solved == i + 1, "kept")
	await wait(200); var b: Vector2 = P.BUSH; mates(b.x + 1.6, b.y + 1.9, 200); push(-.6, -.8); await until(func(): return P.on, 200); off(); ok(P.scene == "utas", "thread"); await lines(P, "utas", {0: "m_utas", 1: "m_utas1", 2: "m_utas2"}); ok(P.seen.has("utas") and not P.on, "thread taken")
func at_(q: Vector2) -> Vector3: return Vector3(q.x, D.Field.height(q.x, q.y), q.y)
func ger() -> void:
	var P: Node3D = D.ger; var F: Script = D.Field; await start(5.0, -80.6); push(0, -1); await wait(90); off(); await wait(20); ok(D.hero.position.z > F.VINE.y - .5, "vine closes the way %s" % D.hero.position)
	mates(.2, -73.0, 180); await wait(50); await shoot("g_out"); push(0, -1); await until(func(): return P.on, 200); off(); ok(P.scene == "in", "talk at the door"); await lines(P, "in", {0: "g_in", 1: "g_in1"}); ok(P.scene == "puzzle", "puzzle opens"); await wait(110); await shoot("g_mess")
	if keys:
		await key(KEY_RIGHT); await key(KEY_ENTER); await wait(20); await shoot("g_keys"); await key(KEY_ENTER); await wait(10); ok(P.fails == 1, "a wrong place by keys")
		var n := 0
		while P.scene == "puzzle" and n < 300:
			if P.held == "": await key(KEY_ENTER)
			elif P.spot == P.ITEMS.find(P.held): await key(KEY_ENTER)
			else: await key(KEY_RIGHT)
			n += 1
	else:
		for k in 2:
			await tch(D.at(P.item.num.global_position + Vector3(0, .12, 0))); ok(P.held == "num", "bow picked"); await wait(60); if k == 0: await shoot("g_held")
			await tch(D.at(P.g(P.SLOT[6 if k == 0 else 3], .12))); await wait(20); ok(P.held == "" and P.fails == k + 1, "wrong place %d" % k)
		await tch(D.at(P.item.num.global_position + Vector3(0, .12, 0))); await wait(40); await shoot("g_hint"); await tch(D.at(P.g(P.SLOT[2], .12))); ok(P.rest.has("num"), "bow in its place"); await wait(20)
		for n in ["avdar", "emeel", "ayaga"]:   # чирж тавина
			var a: Vector2 = D.at(P.item[n].global_position + Vector3(0, .12, 0)); var b: Vector2 = D.at(P.g(P.SLOT[P.ITEMS.find(n)], .12)); tap(1, a, true); await wait(2)
			for q in 10: drag(1, a.lerp(b, (q + 1) / 10.0)); await wait(1)
			if n == "emeel": await wait(12); await shoot("g_drag")
			tap(1, b, false); await wait(4); ok(P.rest.has(n), "dragged " + n); await wait(20)
		P.leave_(); await wait(10); ok(not P.on, "left the puzzle"); await reload(); ok(P.rest.size() == 4, "kept 4 things"); mates(.2, -75.4, 180); await wait(8); ok(P.use() == "Гэрт ор", "go in again"); await use_(); await wait(80); await shoot("g_four")
		for n in ["hazaar", "suuu"]: await tch(D.at(P.item[n].global_position + Vector3(0, .12, 0))); await tch(D.at(P.g(P.SLOT[P.ITEMS.find(n)], .12))); await wait(10)
	ok(P.scene == "fire", "fire"); await wait(75); await shoot("g_fire"); await wait(90); await shoot("g_lid"); await until(func(): return P.scene == "map"); await lines(P, "map", {0: "g_map", 1: "g_map1"}); ok(P.scene == "bye", "leaves"); await lines(P, "bye", {0: "g_bye", 1: "g_bye1", 3: "g_goat", 4: "g_goat1"}); ok(P.done and not P.on, "ger done"); await wait(30); ok(D.quest.goal().id != "ger", "quest moved on"); await shoot("g_after")
	mates(5.0, -80.0, 180); push(0, -1); await wait(170); off(); ok(D.hero.position.z < F.VINE.y - 1.2, "vine opens %s" % D.hero.position); await reload(); ok(P.done and P.parted == 1.0, "kept")
func naim() -> void:
	var P: Node3D = D.naimaa; var F: Script = D.Field; D.ger.restore({"done": true}); D.bag._give("zoos", 1); await start(4.6, -112.2); await wait(20); mates(F.SHOP.x - 2.4, F.SHOP.y + 4.6, 160); await wait(40); await shoot("n_far"); push(.4, -1); await until(func(): return P.on, 200); off(); ok(P.scene == "meet", "merchant jumps out")
	await wait(34); await shoot("n_hop"); await lines(P, "meet", {1: "n_1", 2: "n_2", 3: "n_3", 4: "n_4", 5: "n_5", 9: "n_9", 10: "n_10", 11: "n_11", 12: "n_12", 16: "n_16", 18: "n_18", 19: "n_19", 25: "n_25", 26: "n_26"}); ok(P.scene == "shop", "shop opens"); await wait(60); await shoot("n_shop")
	if keys: await key(KEY_ENTER)
	else: await tch(P.row(0).get_center())
	await wait(20); ok(D.bag.worn.body == "baatar" and P.coins() == 0 and D.hero.look == "baatar", "hero's deel on"); await shoot("n_bought")
	if keys: await key(KEY_DOWN); await key(KEY_ENTER)
	else: await tch(P.row(1).get_center())
	await wait(5); ok(not D.bag.have.has("chuluu"), "no coin, no stone: " + P.note[0]); ok("Давааны" in P.note[0], "tells about the coin"); await shoot("n_poor")
	if keys: await key(KEY_ESCAPE)
	else: await tch(P.shut_box().get_center())
	await wait(10); ok(not P.on, "shop closed"); mates(D.hero.position.x, D.hero.position.z, 0); await wait(5); await shoot("n_deel"); D.bag.show_panel(true); await wait(20); await shoot("n_bag"); D.bag.show_panel(false); await wait(5)
	D.bag._give("zoos", 1); mates(F.SHOP.x - .75, F.SHOP.y + .9, 180); await wait(8); ok(P.use() == "Наймаа", "trade button"); await use_(); await wait(40); await tch(P.row(1).get_center()); await wait(5); ok(D.bag.have.has("chuluu"), "heavy stone bought"); P.finish(); await wait(5)
	D.hero.position = at_(Vector2(1.9, -118.6)); D.munkh.body.position = at_(Vector2(2.5, -118.2)); await until(func(): return P.on, 200); ok(P.scene == "bye", "calls after them"); await wait(60); await shoot("n_bye0"); while P.line < 1: P.tap(Vector2(400, 200)); await wait(3)
	await wait(24); await shoot("n_bye1"); await until(func(): return P.line == 2); await wait(120); await shoot("n_bye2"); await until(func(): return not P.on); ok(P.gone and D.bag.have.get("borts", 0) == 1, "got the borts"); await reload(); ok(P.gone and D.bag.have.get("borts", 0) == 1 and D.bag.worn.body == "baatar" and D.hero.look == "baatar", "kept")
func gol() -> void:
	var P: Node3D = D.gol; var F: Script = D.Field; D.ger.restore({"done": true}); D.naimaa.restore({"met": true, "gone": true}); D.bag._give("borts", 1); await start(1.9, -119.6); push(0, -1); await until(func(): return P.on, 300); off(); ok(P.scene == "meet", "cub in the bush"); await lines(P, "meet", {0: "r_0", 2: "r_2", 4: "r_4"}); ok(P.scene == "puzzle", "ferry puzzle"); await wait(90); await shoot("r_start")
	for go_ in (["ovs"] if not keys else ["ovs"]): await pick(P, go_); await wait(30); await shoot("r_load"); await cross(P); await until(func(): return P.phase == "bad"); ok(P.bad == "beltreg", "goat runs from the cub"); await wait(60); await shoot("r_bad"); await until(func(): return P.phase == "wait"); await wait(30); ok(P.where.ovs == 0, "starts over")
	await pick(P, "beltreg"); await cross(P); await until(func(): return P.phase == "bad"); ok(P.bad == "ovs", "goat eats the hay"); await wait(90); await shoot("r_bad2"); await until(func(): return P.phase == "wait"); await wait(30)
	if not keys: await tch(D.munkh.skip_box().get_center()); await wait(10); ok(not P.on and D.hero.position.z > -125.5, "left the puzzle"); await wait(5); ok(P.use() == "Гатлах", "again"); await use_(); await wait(60)
	for k in ["yamaa", "", "beltreg", "yamaa", "ovs", "", "yamaa"]:
		if k != "": await pick(P, k)
		await cross(P); if k == "beltreg": await wait(70); await shoot("r_mid")
		await until(func(): return P.phase != "go"); await wait(36)
	await until(func(): return P.scene == "after"); ok(P.across, "all across"); var n := 0; while P.on and not (P.talking() and P.L_().size() > 4 and P.full) and n < 2000: await wait(1); n += 1; if P.line == 0 and P.t > 3.0 and P.t < 3.02: await shoot("r_nest")
	await wait(50); await shoot("r_ask"); var give := not keys
	if keys: await key(KEY_RIGHT); await wait(30); await key(KEY_ENTER)
	else: await tch(P.choice_box(0).get_center())
	await wait(70); ok(P.scene == ("give" if give else "keep"), "chosen"); await shoot("r_give" if give else "r_keep"); if give: await until(func(): return P.line == 1); await wait(150); await shoot("r_mum")
	await until(func(): return P.scene == "home"); await lines(P, "home", {0: "r_home", 1: "r_home1", 2: "r_home2"})
	await until(func(): return not P.on); ok(P.done and P.gave == (1 if give else 0) and D.bag.have.get("borts", 0) == (0 if give else 1), "choice kept in the game %d" % P.gave); await wait(20); await shoot("r_end"); await reload(); ok(P.done and P.gave == (1 if give else 0), "kept")
	mates(1.6, -131.4, 0); await wait(8); ok(D.davaa.use() == "Сал", "raft works afterwards")
func pick(P: Node, k: String) -> void:
	await until(func(): return P.phase == "wait" and P.hop.is_empty() and P.on_)
	if not keys: await tch(D.at(P.who[k].global_position + Vector3(0, .2, 0))); ok(P.where[k] == 2, "on the raft: " + k); return
	for i in 5:
		if P.cur < P.marks().size() and P.marks()[P.cur][0] == k: break
		await key(KEY_RIGHT)
	await key(KEY_ENTER); ok(P.where[k] == 2, "on the raft by keys: " + k)
func cross(P: Node) -> void:
	await until(func(): return P.phase == "wait" and P.hop.is_empty() and P.on_)
	if not keys: await tch(P.go_box().get_center())
	else: P.cur = P.marks().size(); await key(KEY_ENTER)
	ok(P.phase == "go", "raft goes")
func gurav() -> void:
	var P: Node3D = D.gurav; var F: Script = D.Field; await start(0.0, -145.4); await wait(20); push(0, -1); await until(func(): return P.on, 300); off(); ok(P.scene == "talk", "statues talk"); await lines(P, "talk", {0: "s_0", 1: "s_1", 2: "s_2"}); ok(P.scene == "puzzle", "puzzle"); await wait(100); await shoot("s_start")
	for k in 3:
		for n in ["shud", "suu", "tsas"]: await tile(P, n)
		await until(func(): return P.check > 0.0); await until(func(): return P.check < 0.0); await wait(40); ok(P.fails == k + 1 and P.put[0] == "shud", "wrong ones fall, right one stays"); await shoot("s_wrong%d" % k); P.back(0); await wait(30)
	for s in 3:
		for a in P.ANSWER[s]: await tile(P, a if a != "uul" else "uul2")
		await wait(20); if s == 1: await shoot("s_full")
		await until(func(): return P.solved[s]); ok(P.solved[s], "statue %d" % s); await wait(50)
		if s == 0: await shoot("s_one"); P._quit(); await wait(8); await reload(); ok(P.solved[0] and not P.solved[1], "kept one"); mates(0, -148.2, 180); await wait(8); ok(P.use() == "Оньсого", "again"); await use_(); await wait(60)
	ok(P.scene == "open", "opens"); await wait(110); await shoot("s_open"); await wait(110); await shoot("s_open2"); await until(func(): return not P.on); ok(P.done, "done"); mates(.8, -148.8, 180); push(0, -1); await wait(120); off(); ok(D.hero.position.z < -152.0, "the way is open %s" % D.hero.position); await reload(); ok(P.done, "kept"); mates(0, -147.4, 180); await wait(20); await shoot("s_after")
func tile(P: Node, n: String) -> void:
	await until(func(): return P.fly.is_empty() and P.check < 0.0)
	if not keys: await tch(D.at(P.tile[n].position)); ok(n in P.put, "placed " + n); return
	var i: int = P.TRAY.find(n); while P.cur % 7 != i % 7: await key(KEY_RIGHT)
	if P.cur / 7 != i / 7: await key(KEY_UP)
	await key(KEY_ENTER); ok(n in P.put, "placed by keys " + n)
func borts() -> void:   # тулаанд борц идэх, хүнд чулуу
	D.solve_puzzles(true); D.bag._give("borts", 2); D.bag._give("chuluu", 1); D.bag._give("baatar", 1); D.bag.put_on("baatar"); for q in D.foes.all: q.wait = 0.0
	for k in ["navch", "boss"]:
		var m: Node3D = D.foes.all.filter(func(f): return f.kind == k)[0]; m.on = true; m.visible = true; mates(m.home.x, m.home.z + (1.6 if k == "navch" else 8.0), 180); D.peace = 0.0; push(0, -1); await until(func(): return D.fight or D.f3.on or D.trans >= 0.0 or D.saga.on, 500); off(); var c := 0
		while D.saga.on and c < 400: D.saga.tap(Vector2(400, 200)); await wait(6); c += 1
		await until(func(): return D.f3.on and D.f3.state == "fight" or D.fight and D.trans < 0.0, 400); ok(D.fight or D.f3.on, "fight with " + k); await wait(30); ok(not D.can_eat(), "full health: no button"); D.hp = D.bag.stat("hp") * .4; await wait(3); var B: Dictionary = D.f3.buttons() if D.f3.on else D.buttons(); ok(B.has("borts"), "button"); await shoot("b_" + k); var was: float = D.hp; var n: int = D.bag.have.borts
		for a in B: for b in B: if a < b: ok(B[a][0].distance_to(B[b][0]) > B[a][1] + B[b][1] - 1.0, "apart %s %s" % [a, b])
		if keys: await key(KEY_F)
		else: await tch(B.borts[0])
		ok(D.hp > was + 20 and D.bag.have.get("borts", 0) == n - 1, "ate: %d -> %d" % [was, D.hp]); D.hp = 30; await wait(3); ok(not D.can_eat(), "once a fight"); D._hurt_mob(9999, 1.0) if not D.f3.on else null; if D.f3.on: D.mhp = 0.0; D.over = .01
		await until(func(): return not D.fight and not D.f3.on, 900); await wait(60); while D.flee.on: D.flee.tap(Vector2(400, 200)); await wait(6)
func all() -> void:   # салаанаас боссын хавцал хүртэл сумыг дагаж явна: тулааныг шууд ялж, оньсогыг тайлна
	var F: Script = D.Field; D.ehlel.won = ["yast"]; D.ehlel._sync(); await start(1.0, -26.0); D.peace = 0.0; D.quest.sync(); var n := 0; var seen := []; var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var still := 0; var was := Vector3.ZERO; var at0 := 0
	while n < 60 * 420 and not D.saga.on and not D.quest.goal().get("id", "") == "boss":
		var id: String = D.quest.goal().get("id", ""); if not id in seen: seen.append(id); print("  %5.1f  %s  %s" % [n / 60.0, id, D.hero.position.snapped(Vector3.ONE * .1)]); at0 = n
		var P: Node = null; for s in D.plays: if s.on: P = s
		if P:
			tap(0, j, false); var sc: String = P.scene; await wait(20); n += 20; if not P.on: continue
			if P.talking():
				if P.L_().size() > 4 and P.full: D.gap = 9.0; P.tap(P.choice_box(0).get_center())
				else: P.tap(Vector2(400, 200))
			elif sc == "shop": P.buy(0); P.finish()
			elif sc == "puzzle" and P == D.ger: for q in P.left(): P._hold(q); P._try(P.ITEMS.find(q)); await wait(4)
			elif sc == "puzzle" and P == D.gol:
				for q in ["yamaa", "", "beltreg", "yamaa", "ovs", "", "yamaa"]:
					await until(func(): return P.phase == "wait" and P.hop.is_empty() and P.on_); if q != "": P.move_(q); await until(func(): return P.hop.is_empty())
					P.cross(); await until(func(): return P.phase != "go")
			elif sc == "puzzle" and P == D.gurav: for a in P.ANSWER[P.now]: P.place(a if a != "uul" else "uul2"); await until(func(): return P.fly.is_empty())
			continue
		if D.f3.on or D.fight:
			tap(0, j, false); if D.f3.state == "fight" and D.over == 0.0: D.mhp = 0.0; D.over = .01
			await wait(30); n += 30; continue
		if D.munkh.talking(): D.munkh.tap(Vector2(400, 200)); await wait(6); continue
		if D.using() == D.davaa and D.quest.crosses(): D.do("use"); await wait(10); continue
		var q: Vector3
		if id == "mur": var c: Curve2D = D.mur.lane[D.mur.solved][F.TRUE_[D.mur.solved]][1]; var hh := Vector2(D.hero.position.x, D.hero.position.z); q = at_(c.sample_baked(minf(c.get_closest_offset(hh) + 1.0, c.get_baked_length())))
		else:
			if D.quest.path.is_empty(): await wait(3); n += 3; continue
			var a: Vector2 = D.quest._along(Vector2(D.hero.position.x, D.hero.position.z)); q = at_(a)
		var w: Vector3 = q - D.hero.position; tap(0, j, true); drag(0, j + Vector2(w.x, w.z).normalized() * 58 * k); await wait(6); n += 6
		still = still + 6 if D.hero.position.distance_to(was) < .02 else 0; was = D.hero.position; if still > 600: print("stuck ", D.fight, D.trans, D.over, D.menu.on, D.saga.on, D.f3.on, D.zaa.step_, " path ", D.quest.path.size(), " q ", q, D.quest.free_(), D.peace, D.v, D.joy, D.spot, D.hero.act_name); break
	tap(0, j, false); ok(D.quest.goal().get("id", "") == "boss" and D.gurav.done and D.gol.gave == 1 and D.bag.have.get("borts", 0) == 0, "reached the boss in %.0f s, at %s, %s" % [n / 60.0, D.hero.position, D.quest.goal().get("id", "")]); print("  ", seen)
