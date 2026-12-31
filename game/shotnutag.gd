# Сахиулын нутаг: godot --headless --fixed-fps 60 -s shotnutag.gd -- хавтас land|ovoo|shagai|jil|aya|gate|old [pic] [keys]   ("bad 0" бол зөв)
extends "res://shotonis.gd"
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); o = A[0]; pic = "pic" in A; keys = "keys" in A; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.peace = 9999.0; D.hongor.restore({"state": "saved", "freed": true, "gone": true, "net": 0}); D.solve_puzzles(true); D.solve_land(false); D.tseej.restore({"state": "done", "step": 3, "ang": D.tseej.ang}); D.signs.seen.page = true; if "low" in A: D.menu.o.gfx = 0.0; D.gfx.set_level()
	D.quest.won = {"boss": true}; D.quest.sync()
	await call(A[1]); print("bad ", bad + poor); quit()
func near(P: Node, q: Vector2, p := Vector2(0, -1)) -> void:   # ойртоход яриа эхэлнэ
	D.haalga.seen.land = true; mates(q.x, q.y, 180); await wait(4); push(p.x, p.y); await until(func(): return P.on, 300); off(); ok(P.scene == "talk", "talk starts at %s" % D.hero.position)
func memory(P: Node, k: String) -> void:   # дурсамж, дэн
	await until(func(): return P.scene == "mem"); var c := {0: k + "_mem", 1: k + "_mem1", 2: k + "_mem2"}; await wait(150); await shoot(k + "_mema"); await lines(P, "mem", c); await wait(3); ok(D.haalga.on and D.haalga.scene == "lamp", "lamp scene"); await wait(100); await shoot(k + "_lamp"); await until(func(): return not D.haalga.on); await wait(5)
	ok(P.done and not P.on and D.field.lamps[P.N].z > 9.0, "%s solved, the land greens" % k); await reload(); ok(P.done and D.field.lamps[P.N].z > 9.0, "kept"); ok(D.quest._is_done(D.quest.LIST[D.quest.LIST.find_custom(func(q): return q.id == {"o": "ovoo", "s": "shagai", "j": "jil", "a": "aya"}[k])]), "quest done"); await wait(30); await shoot(k + "_after")
func quit_again(P: Node, word: String) -> void:
	if keys: await key(KEY_ESCAPE)
	else: await tch(D.munkh.skip_box().get_center())
	await wait(8); ok(not P.on, "left the puzzle"); await reload(); await wait(5); ok(P.use() == word, "again: " + P.use()); await use_(); await wait(60); ok(P.scene == "puzzle", "open again")
func land() -> void:
	var P: Node3D = D.haalga; await start(0.0, -200.6); await wait(30); await shoot("l_0"); push(0, -1); await until(func(): return P.on, 400); off(); ok(P.scene == "land", "sees the gate at %s" % D.hero.position); await wait(110); await shoot("l_gate"); await wait(90); await shoot("l_gate2"); await lines(P, "land", {1: "l_1"}); ok(not P.on, "goes on"); await wait(40); await shoot("l_end"); await reload(); ok(P.seen.has("land"), "kept")
	mates(0, F.GATE.y + 1.6 if false else -251.6, 180); await wait(40); await shoot("l_near"); push(0, -1); await wait(120); off(); ok(D.hero.position.z > -253.6, "the gate is shut %s" % D.hero.position)
const F := preload("res://field.gd")
func ovoo() -> void:
	var P: Node3D = D.ovoo; var c: Vector2 = F.OVOO5; await near(P, c + Vector2(1.2, 4.6), Vector2(-.3, -1)); await lines(P, "talk", {0: "o_0", 1: "o_1", 2: "o_2"}); ok(P.scene == "puzzle", "puzzle"); await wait(110); await shoot("o_start")
	for k in 3:
		for i in ([2, 1, 0] if k < 2 else [0, 1, 2]):
			if keys: await key([KEY_3, KEY_1, KEY_2][i])
			else: await tch(D.at(P.stone[i].position))
			ok(i in P.pile, "stone up %d" % i); await until(func(): return P.fly.is_empty()); await wait(3); if k == 0 and i == 1: await shoot("o_two")
		if k < 2: await until(func(): return P.fails == k + 1); ok(P.pile.is_empty(), "falls %d" % k); await wait(24); await shoot("o_fall"); await until(func(): return P.fly.is_empty()); await wait(30)
		if k == 0: await quit_again(P, "Овоо засах")
		if k == 1: await shoot("o_hint")
	await until(func(): return P.scene == "top"); await wait(110); await shoot("o_top"); await until(func(): return P.scene == "ask"); await lines(P, "ask", {0: "o_ask"}); ok(P.stacked and not P.on, "stacked, free to walk"); await reload(); ok(P.stacked, "kept")
	await circle(P, -1, .6); ok(P.wrong == 1 and P.rounds() == 0, "wrong way starts over"); await wait(40); await shoot("o_fog"); await until(func(): return P.murk < .3); await circle(P, -1, .6); await wait(5); ok(P.wrong == 2, "arrows"); await wait(80); await shoot("o_arrows"); await circle(P, 1, 1.4); ok(P.rounds() == 1, "one round, %.2f" % P.acc); await circle(P, 1, 1.9); await memory(P, "o"); ok(absf(D.field.reach - 1.0) < .01, "fog back")
func circle(P: Node, s: int, n: float) -> void:   # овоог joystick-оор тойрно: s 1 нар зөв
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); tap(0, j, true); var a0: float = INF; var sum := 0.0; var c := 0
	while absf(sum) < n * TAU and not P.on and c < 3000:
		var h := Vector2(D.hero.position.x, D.hero.position.z) - F.OVOO5; var a := atan2(h.x, -h.y); if a0 != INF: sum += wrapf(a - a0, -PI, PI)
		a0 = a; var b := a + s * .5; var q := Vector2(sin(b), -cos(b)) * 1.75 - h; drag(0, j + q.normalized() * 58 * k); await wait(2); c += 2
		if s < 0 and P.murk > .9: break
	tap(0, j, false); await wait(2)
func shagai() -> void:
	var P: Node3D = D.shagai; var c: Vector2 = F.SHAGAI; await near(P, c + Vector2(-1.0, 4.6), Vector2(.2, -1)); await lines(P, "talk", {0: "s_0", 1: "s_1", 2: "s_2"}); ok(P.scene == "puzzle", "puzzle"); await wait(110); await shoot("s_start")
	var psh := func(i: int) -> void:
		var n: int = P.pushes
		if keys: await key(KEY_1 + i)
		else: await tch(D.at(P.bone[i].position))
		await wait(20); ok(P.pushes == n + 1, "push %d" % i)
	await psh.call(1); await psh.call(1); await wait(20); await shoot("s_push"); await quit_again(P, "Шагай"); ok(P.a == [3, 1, 0, 0], "bones stay as left %s" % [P.a])
	for k in 14: await psh.call(3)
	await shoot("s_hint"); P.pushes = 25; await psh.call(3); await shoot("s_glow")
	var n := 0; while P.scene == "puzzle" and n < 20: await psh.call(P.next_()); n += 1; await wait(10)
	ok(P.scene == "open", "web falls after %d pushes" % n); await wait(50); await shoot("s_web"); await wait(70); await shoot("s_open"); await memory(P, "s")
func jil() -> void:
	var P: Node3D = D.jil; var c: Vector2 = F.JIL; await near(P, c + Vector2(2.6, 5.2), Vector2(-.4, -1)); await lines(P, "talk", {0: "j_0", 1: "j_1", 2: "j_2", 3: "j_3"}); ok(P.scene == "puzzle", "puzzle"); await wait(120); await shoot("j_start")
	var pick_ := func(i: int) -> void:
		await until(func(): return P.fly.is_empty() and P.check < 0.0)
		if keys:
			var n := 0; while P.cur != i and n < 30: await key(KEY_RIGHT if i < 12 or n > 14 else KEY_DOWN); n += 1
			await key(KEY_ENTER)
		else: await tch(D.at(P.top_(i) + Vector3(0, .2, 0)))
	await pick_.call(9); ok(P.held == 9, "camel taken %d" % P.held); await wait(10); await shoot("j_held"); await pick_.call(12); ok(P.on_at[12] == 12, "camel to the middle"); await wait(50); await shoot("j_mid")
	if keys: P.cur = 13; await key(KEY_ENTER)
	else: await tch(D.at(P.perch() + Vector3(0, .2, 0)))
	ok(P.shot >= 0.0, "shoots at the crow"); await wait(28); await shoot("j_aim"); await wait(30); await shoot("j_crow"); await until(func(): return P.loose); ok(P.on_at[13] == 9, "rooster fell"); await wait(20); await quit_again(P, "Жилүүд"); await shoot("j_free"); ok(P.loose and P.on_at[12] == 12, "kept half way")
	await pick_.call(13); await pick_.call(9); await until(func(): return P.fails == 1); ok(P.fails == 1, "judged"); await wait(20); await shoot("j_wrong"); await wait(60)
	for f in 2:   # буруу солилт: сэжүүр
		await pick_.call(1 if f == 0 else 3); await pick_.call(3 if f == 0 else 5); await until(func(): return P.fails == 2 + f); await wait(20)
	await shoot("j_hint"); ok(P.fails == 3, "hints")
	for i in [1, 3, 5, 7, 11]: if P.on_at[i] != i: var w: int = P.on_at.find(i); await pick_.call(w); await pick_.call(i); await until(func(): return P.fly.is_empty()); await wait(60)
	await until(func(): return P.scene == "camel"); await wait(100); await shoot("j_camel"); await memory(P, "j")
func aya() -> void:
	var P: Node3D = D.aya; var c: Vector2 = F.SWAMP; await near(P, c + Vector2(-2.2, 5.0), Vector2(.3, -1)); await lines(P, "talk", {0: "a_0", 1: "a_1", 2: "a_2"}); ok(P.scene == "puzzle", "puzzle"); await wait(96); await shoot("a_show")
	var hit := func(i: int) -> void:
		if keys: await key([KEY_UP, KEY_LEFT, KEY_RIGHT, KEY_DOWN][i])
		else: await tch(D.at(P.head(i) - Vector3(0, .15, 0)))
		await wait(6)
	for f in 4: await until(func(): return P.phase == "in"); if f == 0: await wait(20); await shoot("a_in")
	for f in 4:
		await until(func(): return P.phase == "in"); await hit.call(3); ok(P.fails == f + 1, "wrong %d" % f); if f == 2: await until(func(): return P.phase == "show"); await wait(60); await shoot("a_num")
	await until(func(): return P.phase == "in"); await wait(20); await shoot("a_glow"); await quit_again(P, "Цэцгүүд"); P.fails = 0
	for r in 3:
		await until(func(): return P.phase == "show"); if r == 2: await wait(150); await shoot("a_toad")
		await until(func(): return P.phase == "in"); if r == 1:
			if keys: await key(KEY_R)
			else: await tch(P.hear_box().get_center())
			ok(P.phase == "show", "plays again"); await until(func(): return P.phase == "in")
		for i in 3 + r: await hit.call(P.TUNE[i]); if i == 1: await shoot("a_hit%d" % r)
		ok(P.phase == "good", "round %d" % r); await wait(20)
	await until(func(): return P.scene == "all"); await wait(60); await shoot("a_all"); await memory(P, "a")
func gate() -> void:
	var P: Node3D = D.haalga; P.seen.land = true; for s in P.parts(): s.restore({"done": true})
	D.ehlel.won.erase("melhii"); mates(0, -250.4, 180); await wait(30); await shoot("g_lit"); push(0, -1); await wait(60); off(); ok(not P.on, "toad first"); D.ehlel.won.append("melhii"); await until(func(): return P.on, 60); ok(P.scene == "open", "opens"); await wait(120); await shoot("g_open"); await wait(120); await shoot("g_open2"); await lines(P, "open", {1: "g_1", 2: "g_2"}); ok(P.done and not P.on, "open"); await reload(); ok(P.done, "kept")
	D.quest.sync(); ok(D.quest.goal().id == "avarga", "next: " + D.quest.goal().id); mates(0, -251.5, 180); push(0, -1); await wait(200); off(); await shoot("g_in"); ok(D.hero.position.z < -256.0, "walks through %s" % D.hero.position)
func old() -> void:   # өмнөх хувилбарын хадгалалт: нутаг дунд, хаалганы цаана, аваргыг ялсан
	for c in [[Vector2(0, -230), {}, false], [Vector2(.5, -262), {}, true], [Vector2(0, -160), {"avarga": true}, true], [Vector2(0, -60), {}, false]]:
		mates(c[0].x, c[0].y, 180); var j: Dictionary = JSON.parse_string(D.save.text(D.save.data())); for n in ["ovoo5", "shagai", "jil", "ayalguu", "haalga"]: ok(j.parts.erase(n), "had " + n)
		j.parts.ehlel.won = ["yast", "navch", "yast2", "hoyor", "ervee"]; j.parts.quest.won = c[1]; if c[1].is_empty() and c[0].y < -200: j.parts.quest.won = {"boss": true}
		D.solve_land(false); ok(D.save.load_text(JSON.stringify(j)), "old save loads"); await wait(5); ok(D.haalga.done == c[2] and D.jil.done == c[2] and D.ehlel.beaten("melhii") == c[2] and D.ehlel.clear(), "old save at %s: %s, quest %s" % [c[0], D.haalga.done, D.quest.goal().get("id", "-")])
func walk() -> void:   # хаалганаас чулуун хаалга хүртэл сумыг дагана: тулааныг шууд ялж, оньсогыг тайлна
	D.haalga.seen = {}; D.ehlel.won = D.ehlel.early(); D.ehlel._sync(); await start(0.0, -199.8); D.peace = 0.0; D.quest.sync(); var n := 0; var seen := []; var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var still := 0; var was := Vector3.ZERO; var long := 0
	while n < 60 * 300 and D.quest.goal().get("id", "") != "avarga":
		var id: String = D.quest.goal().get("id", ""); if not id in seen: seen.append(id); print("  %5.1f  %s  %s" % [n / 60.0, id, D.hero.position.snapped(Vector3.ONE * .1)])
		var P: Node = null; for s in D.plays: if s.on: P = s
		if P:
			tap(0, j, false); await wait(10); n += 10; long += 1; if long > 200: print("long ", P.scene, " ", P.get("check"), " ", P.get("doc"), " ", D.hero.position); break
			if not P.on: continue
			if P.talking(): P.tap(Vector2(400, 200))
			elif P.scene == "puzzle":
				if P == D.ovoo: for i in 3: P.put(i); await until(func(): return P.fly.is_empty())
				elif P == D.shagai: while P.scene == "puzzle" and P.next_() >= 0: P.push(P.next_()); await wait(20)
				elif P == D.jil: P.on_at = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, -1]; P.loose = true; P.check = maxf(P.check, 0.0)
				elif P == D.aya:
					while P.scene == "puzzle": await wait(3); P.hit(P.TUNE[mini(P.got, 4)])
			continue
		long = 0
		if D.f3.on or D.fight:
			tap(0, j, false); if D.f3.state == "fight" and D.over == 0.0: D.mhp = 0.0; D.over = .01
			await wait(30); n += 30; continue
		if D.quest.path.is_empty() and not (id == "ovoo" and D.ovoo.stacked): await wait(3); n += 3; continue
		var q: Vector3
		if id == "ovoo" and D.ovoo.stacked: var h := Vector2(D.hero.position.x, D.hero.position.z) - F.OVOO5; var b := atan2(h.x, -h.y) + .5; q = at_(F.OVOO5 + Vector2(sin(b), -cos(b)) * 1.75)
		else: q = at_(D.quest._along(Vector2(D.hero.position.x, D.hero.position.z)))
		var w: Vector3 = q - D.hero.position; tap(0, j, true); drag(0, j + Vector2(w.x, w.z).normalized() * 58 * k); await wait(6); n += 6
		still = still + 6 if D.hero.position.distance_to(was) < .02 else 0; was = D.hero.position; if still > 120: print("stuck ", id, " ", D.hero.position, " q ", q, " fight ", D.fight, D.f3.on, " free ", D.quest.free_()); break
	tap(0, j, false); ok(D.quest.goal().get("id", "") == "avarga" and D.haalga.done, "through the guardian's land in %.0f s, at %s" % [n / 60.0, D.hero.position]); ok(seen == ["ovoo", "g_hojuul", "shagai", "g_aalz", "jil", "g_heree", "aya", "g_melhii", "gate"], "order %s" % [seen])
