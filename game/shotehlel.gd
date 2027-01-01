# Шинэ тоглогчийн эхлэл: godot --headless --fixed-fps 60 -s shotehlel.gd -- хавтас play|lazy|mash|skip|save|old|lose [none]. bad 0 бол зөв
# mash: заавраас бусад үед зөвхөн цохино, хэдэн удаа ялагдахыг харна
# keys гэж нэмбэл гар, хулганаар (WASD, зүүн товшилт, E, зай, Shift) тоглоно. Унасан уут бүрд очиж дарж нээнэ
# play: эхнээс боссын манан арилтал хуруугаар тоглоно (заасан товчийг л дарна); lazy: заавар бүрд 6 секунд хүлээгээд дарна; skip: «Заавар алгасах»; save: дундуур нь хааж нээнэ; old: зааваргүй үеийн хадгалалт; lose: замын тулаанд ялагдах
extends "res://shotsave.gd"
var T: Node; var Z: Node; var E: Node; var j: Vector2; var held := false; var clock := 0; var seen := {}; var slow := 0; var low := 100.0; var press_ := -1; var mash := false; var beat := 0; var stuck := 0; var turn_ := 0; var at_ := Vector3.ZERO
func _init() -> void: load("res://zaavar.gd").off = false
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a; kb = "keys" in a; if not pic: root.size = Vector2i(1688, 780)
	OS.set_environment("JANGAR_SAVE", FILE); if FileAccess.file_exists(FILE): DirAccess.remove_absolute(FILE)
	await start_(); await call(a[1] + "_"); print("bad ", bad); if FileAccess.file_exists(FILE): DirAccess.remove_absolute(FILE)
	quit()
func start_() -> void: await fresh(); refs(); D.peace = 2.0; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4)
func refs() -> void: T = D.f3; Z = D.zaa; E = D.ehlel; j = Vector2(122 * D.u(), D.size.y - 96 * D.u()); held = false
func once(n: String) -> void: if not seen.has(n): seen[n] = 1; print("  %5.1f  %s" % [clock / 60.0, n]); await shoot(n)
func frame() -> void:
	await wait(1); clock += 1; if D.quest.goal().get("id") == "mur": D.solve_puzzles()   # оньсогуудыг shotonis.gd шалгана
var kb := false; var dirs := {}; var bags := 0
func tap(i: int, l: Vector2, down: bool) -> void:
	if not kb: super(i, l, down); return
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = _s(l); e.pressed = down; Input.parse_input_event(e)
func key_(b: String, down: bool) -> void: var e := InputEventKey.new(); e.physical_keycode = D.pad.code(b); e.pressed = down; Input.parse_input_event(e)
func untie() -> bool:   # ойр хэвтэж байгаа уутанд очоод нээнэ. true бол энэ кадрт хийсэн
	if D.bag.use() != "":
		pad(Vector2.ZERO); await once("bag_near"); var n: int = D.bag.lying.size(); await push("use"); await wait(3); ok(D.bag.lying.size() == n - 1 and D.bag.opening.size() >= 1, "opened a bag, keys %s" % D.pad.keys); bags += 1; await once("bag_open"); return true
	for w in D.bag.lying: if w[0] in D.bag.I.DROP: var g: Vector3 = w[3] - D.hero.position; if Vector2(g.x, g.z).length() < 4.0: pad(Vector2(g.x, g.z) if Vector2(g.x, g.z).length() > .8 else Vector2.ZERO); return true
	return false
func pad(w: Vector2) -> void:
	if kb:
		w = w.normalized(); var on := {"left": w.x < -.38, "right": w.x > .38, "up": w.y < -.38, "down": w.y > .38}
		for b in on: if on[b] != dirs.get(b, false): dirs[b] = on[b]; key_(b, on[b])
		return
	if w == Vector2.ZERO:
		if held: tap(0, j, false); held = false
		return
	if not held: tap(0, j, true); held = true
	drag(0, j + w.normalized() * 62 * D.u())
func push(b: String) -> void:   # бодит товч дээр дарна: харагдахгүй бол алдаа
	var B: Dictionary = T.buttons() if T.on else D.buttons(); if not B.has(b): ok(false, "no button " + b); return
	if kb and b != "hit": var k := "use" if b in ["mirror", "whistle"] else b; key_(k, true); await frame(); key_(k, false); return
	tap(1, B[b][0], true); await frame(); tap(1, B[b][0], false)
func names() -> Array: var B: Array = (T.buttons() if T.on else D.buttons()).keys(); B.erase("use"); B.sort(); return B
func walk() -> void:   # сум, тэмдгийг дагана
	var Q: Control = D.quest; var w := Vector2.ZERO
	if Q.mark != Vector2.INF: var g: Vector3 = Q.goal().at.call() - D.hero.position; w = Vector2(g.x, g.z)
	elif Q.pin != Vector2.INF: w = Vector2(Q.dir.x, Q.dir.y / sin(deg_to_rad(D.tilt)))
	stuck = stuck + 1 if D.hero.position.distance_to(at_) < 0.004 else maxi(0, stuck - 1); at_ = D.hero.position; if stuck > 24: turn_ = 40; stuck = 0   # модонд тулбал хүн шиг тойрно
	if turn_ > 0: turn_ -= 1; w = w.rotated(1.4 if clock / 400 % 2 == 0 else -1.4)
	pad(w)
func fight() -> void:   # нэг кадр: анхааруулгыг харж тулална
	var m: Node3D = T.m; low = minf(low, D.hp); var h: Node3D = D.hero
	if Z.held:
		pad(Vector2.ZERO); slow += 1; if slow == 30: await once("hold_" + Z.step_)
		if slow > maxi(press_, 30): slow = 0; await push(Z.key(Z.step_)); await wait(1)
		return
	if Z.step_ == "sling" and T.state == "fight": await once("sling"); slow += 1; if slow > maxi(press_, 40): slow = 0; await push("sling")
	if T.state != "fight" or D.over > 0.0: pad(Vector2.ZERO); return
	if mash:
		pad(Vector2(0, -1) if T.gap > 1.3 else Vector2.ZERO); if clock % 9 == 0: await push("hit")
		if clock % 9 == 4 and beat > 1 and T.buttons().has("sling"): await push("sling")   # хоёр ялагдвал сэжүүрийг дагана
	if mash: return
	var hint: String = T.HINT.get(m.act, "") if m.act != "stun" else "Одоо цохь!"; var back := Vector2(0, 1)
	if hint == "Бултах!" and m.t > 0.55:
		if not h.busy() and T.buttons().has("dodge"): pad(Vector2(1, 0.1)); await frame(); await push("dodge")
	elif hint == "Үсэр!" and m.t > 0.58:
		if h.lift < 0.02 and T.buttons().has("jump"): pad(Vector2.ZERO); await push("jump")
	elif m.act in ["roll", "leap", "dive", "sweep", "pop", "bite", "under", "wind_roll", "wind_spit", "wind_dive", "wind_pop"]: pad(Vector2(1, 0) if m.act in ["under", "roll", "wind_spit"] else Vector2.ZERO)
	elif m.kind == "yast" and m.soft() < 1.0 and m.act != "stun" and not (m.act == "run" and m.t > 6.0): pad(back if T.gap < 1.8 else Vector2.ZERO)
	elif T.gap > 1.5 and m.lift < 0.4: pad(Vector2(0, -1))
	elif m.lift < 0.5: pad(Vector2.ZERO); if T.gap < 2.0 and clock % 9 == 0: await push("hit")
func run(until: Callable, most := 15000) -> void:
	var n := 0
	while not until.call() and n < most:
		n += 1; await frame()
		if T.on:
			if D.over > 0.6 and D.mhp <= 0.0 and not T.more(): await once("won_" + T.plan.get("id", "x"))
			elif T.state == "fight" and T.t > 1.2 and D.over <= 0.0: await once("fight_%s_%d" % [T.plan.get("id", "free"), T.plan.get("i", 0)])
			await fight(); continue
		if D.trans >= 0.0: pad(Vector2.ZERO); continue
		if D.chad.on: pad(Vector2.ZERO); D.chad.choose(0); continue   # оньсогын шагнал: shotchad.gd шалгана
		if D.munkh.talking() or D.saga.on or D.hongor.on or D.plays.any(func(q): return q.on): pad(Vector2.ZERO); await once("talk"); await talk(); continue
		if D.tseej.on: pad(Vector2.ZERO); await riddle(); continue
		if D.using() == D.davaa and D.quest.crosses(): pad(Vector2.ZERO); await push("use"); await wait(10); continue
		if await untie(): continue
		if Z.step_ == "move" and slow < maxi(press_, 0): slow += 1; await once("move"); continue
		if Z.step_ == "move": pad(Vector2(0, -1)); continue
		if Z.step_ == "jump":
			pad(Vector2(0, -1)); await once("jump"); slow += 1; if slow > press_ and D.hero.lift < 0.02: slow = 0; await push("jump")
		elif Z.step_ == "bag": await once("bag"); slow = 0
		else:
			slow = 0; if Z.has("jump") and absf(D.hero.position.z - D.Ehlel.TRUNK.y - 0.3) < 0.5 and D.v.length() > 0.5 and D.hero.lift < 0.02: await push("jump")
		walk()
	pad(Vector2.ZERO); ok(n < most, "reached in %.1f s, at %s, quest %s" % [clock / 60.0, D.hero.position.snapped(Vector3.ONE * 0.1), now()])
	if n >= most: print("stopped: fight ", T.on, " ", T.state, " foe ", T.m.act if T.m else "", " gap ", T.gap, " held ", Z.held, " step ", Z.step_, " joy ", D.joy, D.joy_id, " hp ", D.hp, "/", D.mhp, " over ", D.over, " toast ", D.bag.toast); print("bad ", bad); quit(); await wait(5)
func play_() -> void: await story()
func mash_() -> void: mash = true; await story()   # бултдаггүй, зөвхөн цохидог тоглогч: хэр хэцүү вэ
func lazy_() -> void: press_ = 360; await story()
func story() -> void:
	ok(names() == ["pause"] and not D.quest.visible and Z.step_ == "move", "starts with the stick only %s" % [names()]); ok(D.hero.position.z > 4.0, "at the south end"); await wait(40); await once("start"); ok(D.foes.all.all(func(f): return f.big or f.guard != "" or not f.visible), "no wandering monsters yet")
	await run(func(): return Z.past.has("move")); ok(D.quest.line() == "Чирсэн мөрийг дага", D.quest.line()); await run(func(): return Z.past.has("jump")); ok(D.hero.position.z < D.Ehlel.TRUNK.y and names().has("jump"), "over the trunk %s" % [names()]); await once("over")
	await run(func(): return T.on); ok(T.plan.get("id") == "first" and T.plan.i == 0, "first fight"); await wait(14); await once("in1"); await wait(22); await once("in2"); ok(not T.buttons().has("dodge"), "no dodge yet %s" % [names()]); low = 100.0; var t0 := clock
	await run(func(): return not T.on); ok(E.fought and Z.past.has("dodge") and Z.past.has("leap") and Z.past.has("hit"), "won, learned %s" % [Z.past.keys()]); print("  first fight %.1f s, lowest health %d" % [(clock - t0) / 60.0, low]); ok(now() == "munkh", "then " + now()); ok(names().has("hit") and names().has("dodge") and not names().has("duck"), "buttons %s" % [names()]); await wait(110); clock += 110; await once("after")
	await run(func(): return D.munkh.state == "follow")
	for g in E.GUARDS.filter(func(q): return not q.id in E.LATE):
		await run(func(): return T.on and T.plan.get("id", "") == g.id); low = 100.0; t0 = clock; var tries := 1
		while not g.id in E.won and tries < 5: await run(func(): return not T.on); if not g.id in E.won: tries += 1; beat = tries; print("  lost once to ", g.id); await run(func(): return T.on)
		ok(g.id in E.won, "%s beaten in %.1f s, lowest health %d, tries %d" % [g.id, (clock - t0) / 60.0, low, tries]); ok(Z.past.has("sling"), "sling learned")
		if g.id == "hoyor": ok(not E.clear() and E.up == 1.0, "mist still there")
	ok(E.clear(), "all beaten"); ok(E.lock.all(func(s): return s[1] < 0.0), "mist open"); await wait(60); await run(func(): return D.saga.on or T.on and T.m.big); print("  %.1f s from the start to the boss" % (clock / 60.0)); await talk(); await wait(120)
	ok(T.on and D.mob.kind == "boss" and not T.buttons().has("duck"), "boss fight %s" % [names()]); T.B.turn_ = -1; T.B.shown = 2; D.mob.play("wind_high"); var n := 0; while not Z.held and n < 200: await frame(); n += 1
	ok(Z.held and T.buttons().has("duck"), "he waits for the first duck"); await wait(90); ok(D.mob.act == "wind_high" and D.hp > 0.0, "still waiting"); await once("duck"); var hp: float = D.hp; await push("duck"); await wait(50); ok(D.hp == hp and not Z.held and Z.past.has("duck"), "ducked under it"); D.hp = 100.0; n = 0; while D.mob.act != "walk" and n < 400: D.hp = 100.0; await frame(); n += 1
	D.mob.play("wind_high"); await wait(40); ok(not Z.held, "does not wait again")
func skip_() -> void:
	await wait(30); var p: Vector2 = Z.skip_box().get_center(); tap(1, p, true); tap(1, p, false); await wait(3); ok(Z.skip and names().size() == 6 and Z.step_ == "", "all buttons at once %s" % [names()]); ok(not Z.early(), "skip button gone"); await run(func(): return T.on); await run(func(): return not T.on); ok(E.fought and not Z.past.has("dodge"), "the first fight without waiting"); D.save.now(); await fresh(); refs(); await wait(3); ok(Z.skip and names().size() == 6, "still skipped after a reload")
func trip_(n: String) -> void:
	await wait(70); ok(D.save.now(), n + ": saved"); var a := text(); var p: Vector3 = D.hero.position; var q := now(); var b := names(); await fresh(); refs(); await wait(3); ok(text() == a, n + ": same state"); if text() != a: print("  was ", a, "\n  now ", text())
	ok(D.hero.position.distance_to(p) < 0.35 and now() == q and names() == b, "%s: same place, quest %s, buttons %s" % [n, q, b]); D.peace = 2.0
func save_() -> void:
	await trip_("start"); await run(func(): return Z.past.has("jump")); await trip_("trunk"); await run(func(): return T.on); ok(not D.save.now(), "not in the fight"); await wait(100); var s := FileAccess.get_file_as_string(FILE); await fresh(); refs(); await wait(3); ok(not E.fought and D.quest.goal().id == "trail" and D.hero.position.distance_to(E.at("first")) > 2.0, "closed in the fight: back before it, %.1f m away" % D.hero.position.distance_to(E.at("first")))
	D.peace = 2.0; await run(func(): return E.fought); await trip_("fought"); await run(func(): return D.munkh.state == "follow"); await trip_("met"); await run(func(): return "yast" in E.won); await trip_("yast"); await run(func(): return E.clear()); await trip_("clear"); ok(E.up == 0.0 and not E.wall.visible, "mist stays gone"); ok(s != "", "file")
func old_() -> void:   # энэ хэсгийг мэдэхгүй хуучин хадгалалт
	D.munkh.state = "follow"; D.munkh.body.position = D.hero.position; put(0.5, -22.5, 0); await wait(70); D.save.now(); var e: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FILE)); for k in ["zaavar", "ehlel"]: ok(e.parts.erase(k), "had " + k)
	put_file(JSON.stringify(e)); await fresh(); refs(); await wait(5); ok(names().size() == 6 and Z.skip and Z.step_ == "", "keeps every button %s" % [names()]); ok(E.fought and E.clear() and not E.wall.visible and now() == "mur", "no new fights, quest " + now()); ok(D.hero.position.distance_to(Vector3(0.5, D.hero.position.y, -22.5)) < 0.5, "same place"); ok(E.early().all(func(i): return E.gang[i].all(func(f): return not f.on)), "no guards"); ok(D.foes.all[0].on, "wanderers there")
	e.parts.munkh.met = false; e.at = [0.9, 0.0, -0.7, 50]; put_file(JSON.stringify(e)); await fresh(); refs(); await wait(5); ok(names().size() == 6 and not E.fought and now() == "trail", "old save before Munkh: buttons, first fight still ahead"); D.do("hit"); await wait(2); ok(D.hero.busy(), "can strike")
func lose_() -> void:
	Z.all_(); E.fought = true; D.munkh.state = "follow"; for id in ["hoyor", "yast"]:
		E.won = E.GUARDS.map(func(g): return g.id).filter(func(q): return q != id); E._sync()
		put(E.at(id).x + 1.5, E.at(id).z + 1.5, 200); D.munkh.body.position = D.hero.position; D.peace = 0.0; await run(func(): return T.on, 900); var n := 0
		if id == "hoyor": await run(func(): return T.plan.get("i", 0) == 1, 2400); await once("second"); ok(T.dead.size() == 1, "second came in")
		pad(Vector2.ZERO); while T.on and n < 6000: await wait(1); n += 1; if n > 300: D.hp = minf(D.hp, 5.0)
		ok(not E.beaten(id) and D.trans < 1.0, "lost to " + id); await wait(80); var L: Array = E.gang[id]; ok(L[0].on and L[0].visible and L.slice(1).all(func(f): return not f.on) and D.peace > 0.0, "they are back, first one waits"); ok(L.all(func(f): return f.faded == 0.0), "whole again"); D.peace = 1e9; await wait(30)
