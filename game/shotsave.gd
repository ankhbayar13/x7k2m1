# Хадгалалт, цэс, дуу: godot --headless --fixed-fps 60 -s shotsave.gd -- хавтас save|menu|duu [none]. bad 0 бол зөв
# save: бүлгийн 8 цэг дээр хадгалж, шинэ тоглоомд сэргээж, төлөв, байрлал, саад, даалгавар нь адил эсэхийг шалгана; menu: товч, гулсуур, зогсолт; duu: бүх дууны нэр бий эсэх, юу хэзээ дуугарах
extends "res://shotquest.gd"
var FILE := "/tmp/jangar_save_%d.json" % OS.get_process_id()
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	OS.set_environment("JANGAR_SAVE", FILE); if FileAccess.file_exists(FILE): DirAccess.remove_absolute(FILE)
	await fresh(); await call(a[1]); print("bad ", bad + poor); quit()
func fresh() -> void:   # хуудсыг дахин ачаалсантай ижил
	if D: D.queue_free(); await wait(2)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); if not pic: root.size = Vector2i(1690, 780); await wait(2); root.size = Vector2i(1688, 780); await wait(4)
	D.peace = 1e9; RenderingServer.render_loop_enabled = false; await wait(4)
func text() -> String: return JSON.stringify(D.save.data())
func trip(n: String, want: String) -> void:   # хадгал -> хаа -> нээ -> тулга
	await wait(70); ok(D.save.free_(), n + ": free to save"); D.save.now(); var a := text(); var p: Vector3 = D.hero.position; var q := now(); await shoot("a_" + n)
	await fresh(); D.peace = 1e9; await wait(3); var b := text(); ok(a == b, n + ": same state"); if a != b: print("  was ", a, "\n  now ", b)
	ok(D.hero.position.distance_to(p) < 0.35, "%s: same place %s %s" % [n, p.snapped(Vector3.ONE * .1), D.hero.position.snapped(Vector3.ONE * .1)]); ok(now() == q and q == want, "%s: quest %s, wanted %s" % [n, now(), want]); ok(D.quest.said == "" and D.bag.toast.is_empty(), n + ": no old message"); await wait(30); await shoot("b_" + n)
	ok(D.munkh.state != "follow" or D.munkh.body.position.distance_to(D.hero.position) < 2.0, n + ": Munkh beside")
func save() -> void:
	await trip("start", "munkh"); D.bag.have["har"] = 1; D.bag.put_on("har"); D.bag.have["tulhuur"] = 1; put(D.Field.CHEST.x, D.Field.CHEST.y + 0.95, 180); await wait(90); ok(D.field.opened >= 1.0, "chest open"); await trip("chest", "munkh"); ok(D.bag.worn.body == "har" and D.hero.look == "har" and D.field.lid.rotation.x < -1.5, "black clothes on, chest still open")
	put(D.Field.MUNKH_SPOT.x - 1.0, D.Field.MUNKH_SPOT.y, 90); await wait(60); await talk(); ok(D.munkh.state == "follow", "met Munkh"); await trip("munkh", "boss")
	put(D.Field.SEER_J.x, D.Field.SEER_J.y + 0.3, 180); await wait(30); await riddle_half(); await trip("half", "boss"); ok(D.tseej.step_ == 1, "one mirror kept"); put(D.Field.MIRROR[1].x, D.Field.MIRROR[1].y + 1.0, 180); await wait(20); ok(D.buttons().has("mirror"), "back to the puzzle"); D.do("mirror"); await riddle(); ok(D.tseej.done, "riddle solved"); await wait(420); await trip("tseej", "boss")
	put(D.Field.DOOR.x, D.Field.DOOR.y + 1.0, 180); var j := Vector2(130 * D.u(), D.size.y - 110 * D.u()); tap(0, j, true); drag(0, j + Vector2(0, -58) * D.u()); await wait(130); tap(0, j, false); ok(D.hero.position.z < D.Field.DOOR.y - 1.0, "through the open door")
	put(0.6, D.Field.BOSS_SPOT.y + 5.0, 180); D.peace = 0.0; for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	D.foes.all[-2].keen = true; D.hero.position = D.field.solve(D.foes.all[-2].home + Vector3(0, 0, 1.6)); await wait(10); await talk(); ok(not D.save.now(), "no save in the fight"); await win(); await wait(100); D.peace = 1e9; await trip("boss", "net"); ok(not D.foes.all[-2].on and D.saga.greeted, "boss stays away for now")
	put(D.Field.NET.x + 1.4, D.Field.NET.y + 1.2, 200); await wait(20); await swing(func(): return not D.hongor.freed); await talk(); await wait(20); await trip("freed", "hongor"); ok(D.hongor.folk[0].visible or D.hongor._far(D.Field.NET) > 17.0, "people stand by the net")
	D.peace = 0.0; put(D.Field.HOLD.x - .6, D.Field.HOLD.y + 2.0, 180); await wait(30); await talk(); await wait(20); ok(D.hongor.state == "escort", "Hongor asked"); await trip("escort", "ard"); await quick_hongor(); await wait(400); D.peace = 1e9; await trip("hongor", "avarga"); ok(D.ard.brought == 1 and D.flee.spared == 1, "choices kept: %d %d" % [D.ard.brought, D.flee.spared]); ok(D.hongor.gone and not D.hongor.body.visible, "Hongor left with the people")
	D.peace = 0.0; put(1.2, D.Field.AVARGA_SPOT.y + 4.0, 180); D.foes.avarga().keen = true; D.hero.position = D.field.solve(D.foes.avarga().home + Vector3(0, 0, 2.5)); await wait(10); await talk(); await wait(80); ok(D.hongor.aid == "ready" and D.f3.on, "Hongor will come after a reload"); await win(); await wait(60); D.peace = 1e9; await trip("avarga", "stone"); await wait(30); ok(not D.foes.avarga().visible and not D.foes.avarga().on, "giant went away, stays away"); ok(not D.power.have and D.road.awake and D.field.bow == 1.0, "green forest and the open way kept")
	var t: String = FileAccess.get_file_as_string(FILE); var e: Dictionary = JSON.parse_string(t); e.parts.erase("road"); e.parts.erase("signs"); put_file(JSON.stringify(e)); await fresh(); D.peace = 1e9; await wait(200); ok(not D.road.on and D.road.awake and not D.power.have and not D.foes.avarga().visible, "save from before the ending: forest is green, no power"); await wait(30); ok(now() == "stone", "then the stone")
	D.signs.seen["seal"] = true; D.signs.closed("seal"); D.signs.chest = true; await wait(90); put(D.Field.BOULDER.x, D.Field.BOULDER.y + 2.2, 180); await wait(10); ok(D.road.on and D.road.scene == "lift", "roots lift the stone"); await wait(460); ok(D.road.broken and not D.road.on, "stone is aside"); await trip("stone", "rim"); ok(D.signs.chest and D.signs.seen.has("seal") and D.signs.vine.all(func(v): return not v.visible), "hidden path stays open")
	put(-1.6, -289.2, 180); await wait(6); ok(D.road.gathered, "friends wait"); await trip("near_edge", "rim"); ok(D.road.gathered and D.kino.camp and D.tseej.body.visible, "still there after a reload")
	put(D.Field.RIM.x, D.Field.RIM.y + 3.0, 180); await wait(40); ok(D.kino.on, "the meeting"); ok(not D.save.now(), "no save in a scene"); await talk(12000); await trip("end", "end"); ok(D.road.ended and not D.road.on, "chapter stays finished")
	# хуучин, дутуу, эвдэрсэн хадгалалт
	var s := FileAccess.get_file_as_string(FILE); var d: Dictionary = JSON.parse_string(s); d.parts.erase("saga"); d.parts["unknown"] = {"x": 1}; d.parts.bag.have["gone_item"] = 2; put_file(JSON.stringify(d)); await fresh(); ok(now() == "end" and not D.bag.have.has("gone_item"), "old save with missing and unknown parts"); put_file("{broken"); await fresh(); ok(now() == "munkh", "broken save starts anew")
	# ороонгоноос морь гаргадаг байсан хуучин даалгаврын хадгалалтууд
	for q in [["root", false, "wait", {}, "net"], ["root", true, "wait", {}, "hongor"], ["saved", true, "saved", {}, "tseej"], ["wait", true, "saved", {"state": "done"}, "avarga"]]:
		var z: Dictionary = JSON.parse_string(s); z.parts.erase("ard"); z.parts.erase("road"); z.parts.erase("signs"); z.parts.erase("coda"); z.parts.quest.won = {"boss": true}; z.parts.foes = {"boss": false, "wait": 30.0, "calm": false}; z.parts.tseej = q[3]; z.parts.hongor = {"state": q[0], "freed": q[1], "gone": q[0] == "saved", "left": [1, 0, 0], "net": 0 if q[1] else 2}; z.at = [0.0, 0.0, -170.0, 180.0]; put_file(JSON.stringify(z)); await fresh(); await wait(30); ok(D.hongor.state == q[2] and now() == q[4], "old %s, %s: %s, %s" % [q[0], q[1], D.hongor.state, now()])
func put_file(s: String) -> void: D.save.on = false; var f := FileAccess.open(FILE, FileAccess.WRITE); f.store_string(s); f.close()
func riddle_half() -> void:
	var S: Node3D = D.tseej; var n := 0
	while S.on and n < 6000 and S.step_ < 1:
		n += 1; await wait(1); if n % 20: continue
		if S.state == "puzzle": S.rotate_by(S.goal(S.step_) - S.ang[S.step_])
		elif S.talking() and S.L()[0] == "ask" and S.full: D.gap = 9.0; S.tap(S.answer_box(S.RIGHT).get_center())
		else: S.tap(Vector2.ZERO)
	S.tap(D.munkh.skip_box().get_center()); await wait(5); ok(not S.on and S.step_ == 1, "left the puzzle half way")
func touch(p: Vector2) -> void: tap(3, p, true); await wait(2); tap(3, p, false); await wait(2)
func menu() -> void:
	var M: Node = D.menu; var c := func(n: String) -> Vector2: return M.area(M.boxes()[n]).get_center()
	for z in [[1688, 780], [1334, 750], [2048, 1536], [780, 1688]]:
		root.size = Vector2i(z[0], z[1]); await wait(4); var B: Dictionary = D.buttons(); var k: float = D.u(); var clash := 0; for x in B: for y in B: if x < y and B[x][0].distance_to(B[y][0]) < B[x][1] + B[y][1]: clash += 1; print("touching ", x, " ", y)
		for t in [false, true]: M.o.tools = t; if t: for n in D.KNOB: if D.bar(n).grow_individual(22 * k, 34 * k, 22 * k, 16 * k).has_point(B.pause[0] - Vector2(B.pause[1], 0)): clash += 1; print("on slider ", n)
		if D.quest.line_box().grow(B.pause[1]).has_point(B.pause[0]): clash += 1; print("on quest line")
		M.o.tools = false; ok(clash == 0, "%dx%d: buttons clear" % z); await touch_l(B.pause[0]); ok(M.on and not D.quest.visible or M.on, "opens"); await wait(3); ok(M.area(Rect2(Vector2.ZERO, M.dim())).position.x >= 0 and Rect2(Vector2.ZERO, D.size).encloses(M.area(Rect2(Vector2.ZERO, M.dim()))), "panel fits"); await shoot("menu%d" % z[0]); var p: Vector3 = D.hero.position; D.joy = Vector2(1, 0); await wait(30); ok(D.hero.position == p, "game stands still"); D.joy = Vector2.ZERO
		await touch_l(c.call("go")); await wait(2); ok(M.on == false, "continues")
	root.size = Vector2i(1688, 780); await wait(4); D.do("pause"); await wait(20); await touch_l(c.call("set")); ok(M.page == "set", "settings open"); await touch_l(c.call("tab0")); var r: Rect2 = M.area(M.track(0)); tap(3, r.get_center(), true); drag(3, Vector2(r.position.x - 40, r.get_center().y)); await wait(1); ok(M.o.music == 0.0, "music off"); drag(3, Vector2(r.end.x + 90, r.get_center().y)); tap(3, r.end, false); await wait(1); ok(M.o.music == 1.0 and M.on, "music full"); r = M.area(M.track(2)); tap(3, r.get_center(), true); tap(3, r.get_center(), false); await wait(1); ok(M.o.sfx == 0.5, "effects half")
	await touch_l(c.call("tab3")); await touch_l(c.call("f4")); ok(M.o.tools, "tools on"); await touch_l(Vector2(20, 20)); ok(M.page == "set", "full page: an empty tap does nothing"); await touch_l(c.call("back")); ok(M.page == "main" and M.on, "arrow goes back"); await touch_l(Vector2(20, 20)); ok(not M.on, "tap outside closes"); await wait(3); await shoot("tools"); await slide("tilt", 30.0); ok(M.o.tilt == D.knob.tilt and absf(D.knob.tilt - 30.0) < 2.0, "slider kept"); M.o.tools = false; await slide("tilt", 60.0); ok(D.knob.tilt < 35.0, "hidden slider does nothing"); await wait(3); await shoot("plain")
	D.mob = D.foes.all[0]; D.peace = 0.0; D.shift(D._enter.bind(false)); await wait(90); ok(D.fight and D.buttons().has("pause"), "button in the fight"); D.do("pause"); await wait(2); var hp: float = D.hp; var x: float = D.mob.position.x; await wait(200); ok(M.on and D.hp == hp and D.mob.position.x == x, "fight waits"); await shoot("fight"); M.close(); await wait(30); ok(D.mob.position.x != x or D.mob.t > 0.0, "fight goes on"); D.do("pause"); ok(M.on, "again"); D.trans = 0.2; M.close(); D.do("pause"); ok(not M.on, "not during the fog")
func touch_l(p: Vector2) -> void: await wait(18); await touch(p)   # to_l()-ийн урвуу нь shotdemo tap дотор
func duu() -> void:   # хүснэгтийн бүх нэр байгаа юу, дараа нь бодит тоглолтод юу дуугарсан
	var U: Node = D.duu; var miss := {}; var names := {}
	for T in [U.ACT] + U.FOE.values(): for k in T: for s in T[k]: names[s[0]] = 1
	var src := FileAccess.get_file_as_string("res://duu.gd") + FileAccess.get_file_as_string("res://menu.gd"); var re := RegEx.create_from_string("play\\((?:\"(\\w+)\")"); for m in re.search_all(src): names[m.get_string(1)] = 1
	for n in names: if not U.MAP.SFX.has(n): miss[n] = 1
	ok(miss.is_empty(), "every name exists %s" % [miss.keys()]); for q in DirAccess.get_files_at("res://"): if q.ends_with(".gd") and not q.begins_with("shot") and not q in ["duu.gd", "menu.gd", "duu_map.gd"]: src += FileAccess.get_file_as_string("res://" + q)
	for m in RegEx.create_from_string("duu\\.play\\(\"(\\w+)\"").search_all(src): if not U.MAP.SFX.has(m.get_string(1)): miss[m.get_string(1)] = 1
	ok(miss.is_empty(), "names in every file %s" % [miss.keys()]); var idle: Array = U.MAP.SFX.keys().filter(func(n): return not src.contains("\"%s\"" % n)); ok(idle.is_empty(), "every sound used %s" % [idle])
	for k in D.Foes.MAKE: var code := FileAccess.get_file_as_string("res://foe_%s.gd" % k) if k != "" else ""; for a in U.FOE.get(k, {}): if not code.contains("\"%s\"" % a) and not a in ["die", "stun", "alert"]: ok(false, "%s has no act %s" % [k, a])
	await wait(20); U.log.clear(); var j := Vector2(130 * D.u(), D.size.y - 110 * D.u()); tap(0, j, true); drag(0, j + Vector2(20, 58) * D.u()); await wait(120); tap(0, j, false); D.joy = Vector2.ZERO; await wait(30); var st := count("step"); ok(st >= 5 and st <= 9, "%d steps in two seconds of running" % st)
	U.log.clear(); await wait(120); ok(U.log.filter(func(l): return not l[1].begins_with("~")).is_empty(), "silent when standing %s" % [U.log]); D.do("jump"); await wait(80); ok(count("jump") == 1 and count("land") == 1, "one jump, one landing"); D.do("hit"); await wait(40); D.do("hit"); await wait(60); ok(count("draw") == 1 and count("swing") == 1, "draw, swing"); D.do("dodge"); await wait(50); ok(count("hop") == 1, "hop")
	for k in D.Foes.ORDER + ["boss"]:
		var f: Node3D = D.foes.all.filter(func(q): return q.kind == k)[0]; D.munkh.state = "follow"; D.saga.greeted = true; U.log.clear(); D.mob = f; D.shift(D._enter.bind(false)); await wait(600); D.hp = 100.0; D.do("sling"); await wait(120); ok(count("fog") == 1 and count("shatter") == 1, "fog and shatter once"); var most := 0; var per := {}; for l in U.log: per[l[0]] = per.get(l[0], 0) + 1; most = maxi(most, per[l[0]])
		ok(most <= 6, "at most %d at once with %s; %s" % [most, k, tally()]); if D.fight and D.mhp > 0.0: D.hp = 100.0; D.over = 0.0; D._hurt_mob(9999, 1.0); await wait(120)
		await talk(); ok(count("win") <= 1, "one fanfare"); var n := 0; while (D.fight or D.trans >= 0.0) and n < 900: await wait(1); await talk(); n += 1
		D.peace = 1e9; await wait(20); ok(songs() == [U.music()] or U.music() == "none" and songs().is_empty(), "music of the place again %s %s" % [songs(), U.music()]); var lf := FileAccess.open("%s/duu_%s.json" % [o, k], FileAccess.WRITE); lf.store_string(JSON.stringify(U.log)); lf.close()
	put(D.Field.BRIDGE.x, D.Field.BRIDGE.y, 0); await wait(40); ok(U.ground() == "wood" and U.amb.gorhi > 0.5, "bridge is wood, stream near %.2f" % U.amb.gorhi); D.do("pause"); await wait(20); ok(U.amb[U.music()] < 0.5, "music lower in the menu"); D.menu.close()
func songs() -> Array: return D.duu.MAP.MUSIC.filter(func(n): return D.duu.amb.get(n, 0.0) > 0.0)
func count(n: String) -> int: return D.duu.log.filter(func(l): return l[1] == n).size()
func tally() -> String:
	var c := {}; for l in D.duu.log: c[l[1]] = c.get(l[1], 0) + 1
	return str(c)
