# «Тохиргоо» цонх, товчны байрлал, гар ба хулгана, график. godot --fixed-fps 60 -s shotset.gd -- хавтас rows|place|keys|gfx|shine|look|effect [none]   bad 0 бол зөв
extends "res://shottalk.gd"
var out := ""; var pic := true
func shoot(n: String) -> void:
	if not pic: return
	RenderingServer.render_loop_enabled = true; await process_frame; await snap(out + "/" + n + ".png"); RenderingServer.render_loop_enabled = false
func key(c: int, down := true) -> void: var e := InputEventKey.new(); e.physical_keycode = c; e.keycode = c; e.pressed = down; Input.parse_input_event(e)
func click(p: Vector2, down := true, b := MOUSE_BUTTON_LEFT) -> void: var e := InputEventMouseButton.new(); e.button_index = b; e.position = p; e.pressed = down; e.device = 0; Input.parse_input_event(e)
func touch(p: Vector2) -> void: tap(3, p, true); await wait(2); tap(3, p, false); await wait(2)
func press(n: String) -> void: await touch(D.menu.area(D.menu.boxes()[n]).get_center())
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); out = a[0]; pic = not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 9999.0; D.munkh.state = "follow"; if pic: RenderingServer.render_loop_enabled = false
	put(-1.0, 1.2, 90); await wait(20); await call(a[1]); print("bad ", bad); quit()
func rows() -> void:   # мөр бүр ажиллана, хадгалагдана, гүйцэд багтана
	var M: Node = D.menu
	for z in [[1688, 780], [1334, 750], [2048, 1536], [780, 1688], [1920, 1080]]:
		if not pic: root.size = Vector2i(z[0], z[1]); await wait(4)
		D.do("pause"); await wait(18); await press("set")
		for i in M.TABS.size():
			await press("tab%d" % i); ok(M.tab == i, "%d tab %s" % [z[0], M.TABS[i][0]]); var B: Dictionary = M.boxes(); var S := Rect2(Vector2.ZERO, M.dim()); var bad_ := 0
			for x in B: if not S.encloses(B[x].grow(-0.5)): bad_ += 1; print("outside ", x)
			for x in B: for y in B: if x < y and B[x].grow(-1).intersects(B[y].grow(-1)): bad_ += 1; print("over ", x, " ", y)
			ok(bad_ == 0 and Rect2(Vector2.ZERO, D.size).grow(1.0).encloses(M.area(S)), "fits"); var small := 999.0; for x in B: small = minf(small, B[x].size.y * M.un() / D.u()); ok(small > 35.0, "easy to press, lowest %.0f" % small); if pic: await shoot("t%d" % i)
		M.close(); await wait(3); if pic: break
	D.do("pause"); await wait(18); await press("set")
	for i in M.TABS.size():
		await press("tab%d" % i)
		for j in M.rows().size():
			var q: Array = M.rows()[j]
			if q[0] == "s": var r: Rect2 = M.area(M.track(j)); tap(3, r.get_center(), true); drag(3, Vector2(r.end.x + 60, r.get_center().y)); await wait(1); ok(is_equal_approx(M.o[q[1]], q[4]), q[1] + " to the end"); drag(3, Vector2(r.position.x - 60, r.get_center().y)); await wait(1); ok(is_equal_approx(M.o[q[1]], q[3]), q[1] + " to the start"); tap(3, r.position, false); await wait(1)
			elif q[0] == "f": var v: bool = M.o[q[1]]; await press("f%d" % j); ok(M.o[q[1]] != v, q[1] + " switches")
			elif q[0] == "p": for n in q[3].size(): await press("p%d_%d" % [j, n]); ok(is_equal_approx(M.o[q[1]], q[4][n]), "%s %s" % [q[1], q[3][n]])
	ok(D.knob.tilt == 15.0 and D.knob.dist == 3.0 and D.ts() == 1.3 and D.quiver() == 0.0, "applied")
	var s := JSON.stringify(M.o); var back: Dictionary = JSON.parse_string(s); ok(back.size() == D.save.FIRST.size(), "all kept in the save")
	for k in back:
		if typeof(back[k]) != typeof(D.save.FIRST[k]): ok(false, "type of " + k)
	M.tab = 5; await wait(2); await press("b2"); ok(M.o.txt == 1.3, "asks once more"); await press("b2"); ok(M.o == D.save.FIRST and D.knob.tilt == 48.0, "all back to the first"); M.close()
func full() -> Dictionary: return D.pad.sample()
func clash(B: Dictionary, n: String) -> int:
	var c := 0; var S := Rect2(Vector2.ZERO, D.size); var L := B.duplicate(); L["joy"] = [D.pad.home(), D.pad.base_r()]
	for x in L: if not S.encloses(Rect2(L[x][0] - Vector2.ONE * L[x][1], Vector2.ONE * L[x][1] * 2.0)): c += 1; print(n, ": outside ", x)
	for x in L: for y in L: if x < y and L[x][0].distance_to(L[y][0]) < L[x][1] + L[y][1] - 1.0: c += 1; print(n, ": touching ", x, " ", y)
	return c
func place() -> void:   # хэмжээ, гар, дэлгэц бүрд товч дэлгэцэд багтана, давхцахгүй
	var M: Node = D.menu; var T: Node3D = D.f3
	for z in [[1688, 780], [1334, 750], [2048, 1536], [780, 1688]]:
		if not pic: root.size = Vector2i(z[0], z[1]); await wait(3)
		for left in [false, true]:
			for s in [0.75, 1.0, 1.35]:
				M.o.left = left; M.o.bt_size = s; await wait(1); var n := "%d %s %.2f" % [z[0], "left" if left else "right", s]; var B: Dictionary = D.buttons(); B.merge(full()); ok(clash(B, n) == 0, n)
				var K: float = D.u(); var c := func(x: float, y: float) -> Vector2: return Vector2(D.size.x - x * K, D.size.y - y * K)
				ok(clash(D.pad.place({"hit": [c.call(100, 90), 48.0 * K], "dodge": [c.call(208, 62), 38.0 * K], "jump": [c.call(112, 196), 36.0 * K], "sling": [c.call(206, 158), 34.0 * K], "power": [c.call(300, 98), 36.0 * K], "pause": [Vector2(D.size.x - 80 * K, 40 * K), 21.0 * K]}), n + " fight") == 0, n + " fight")
				if pic and s != 1.0: M.o.bt_alpha = 0.6; await shoot("p_%s%d" % ["l" if left else "r", int(s * 100)]); M.o.bt_alpha = 1.0
		if pic: break
	M.o.left = false; M.o.bt_size = 1.0; M.open(); await wait(18); await press("set"); await press("tab2"); await press("b3"); ok(D.pad.edit, "moving starts"); var B := full(); var k: float = D.u()
	tap(3, B.hit[0], true); await wait(1); drag(3, D.size / 2 + Vector2(80, 0) * k); await wait(1); tap(3, D.size / 2 + Vector2(80, 0) * k, false); await wait(1); ok(full().hit[0].distance_to(D.size / 2 + Vector2(80, 0) * k) < 3 * k, "goes with the finger")
	tap(3, full().jump[0], true); await wait(1); drag(3, full().dodge[0]); await wait(1); tap(3, full().dodge[0], false); await wait(1); ok(clash(full(), "dropped on another") == 0, "never on another button")
	tap(3, full().sling[0], true); await wait(1); drag(3, Vector2(-300, -300)); await wait(1); tap(3, Vector2.ZERO, false); await wait(1); ok(clash(full(), "thrown away") == 0, "stays on the screen")
	tap(3, D.pad.home(), true); await wait(1); drag(3, Vector2(300 * k, D.size.y - 90 * k)); await wait(1); tap(3, Vector2.ZERO, false); await wait(1); ok(D.pad.home().distance_to(Vector2(300 * k, D.size.y - 90 * k)) < 40 * k, "joystick moves"); if pic: await shoot("p_edit")
	await touch(D.pad.done_box().get_center()); ok(not D.pad.edit and M.on, "back in the menu"); M.close(); await wait(3); var hp: Vector2 = D.buttons().hit[0]; tap(4, hp, true); await wait(2); ok(D.hero.busy(), "moved button strikes"); tap(4, hp, false); await wait(60); if pic: await shoot("p_moved")
	M.open(); await wait(18); await press("set"); await press("tab2"); await press("b4"); ok(M.o.bt_at.is_empty(), "places back"); M.close()
func keys() -> void:
	var H: Node3D = D.hero; var P: Control = D.pad; ok(not P.keys, "phone at first"); await wait(4); key(KEY_D); await wait(20); ok(P.keys and H.position.x > -0.8, "D walks right, buttons gone"); key(KEY_D, false); await wait(30); await shoot("k_roam")
	key(KEY_SPACE); await wait(4); ok(H.lift > 0.05, "space jumps"); key(KEY_SPACE, false); await wait(60); key(KEY_SHIFT); await wait(3); ok(H.act_name in ["hop", "roll"], "shift dodges"); key(KEY_SHIFT, false); await wait(70)
	click(D.size / 2); await wait(3); ok(H.busy() and H.act_name in ["draw", "hit1"], "click strikes, " + H.act_name); click(D.size / 2, false); await wait(60)
	click(P.live(D.buttons()).bag[0]); await wait(4); ok(D.bag.open, "click opens the bag"); click(Vector2.ZERO, false); await shoot("k_bag"); key(KEY_B); await wait(4); ok(not D.bag.open, "B closes"); key(KEY_B, false); key(KEY_B); await wait(4); ok(D.bag.open, "B opens"); key(KEY_ESCAPE); await wait(4); ok(not D.bag.open, "Esc closes the bag")
	key(KEY_ESCAPE, false); key(KEY_ESCAPE); await wait(20); ok(D.menu.on, "Esc menu"); D.menu.go("set"); D.menu.tab = 4; await wait(4); click(D.menu.area(D.menu.boxes()["kjump"]).get_center()); await wait(2); click(D.menu.area(D.menu.boxes()["kjump"]).get_center(), false); await wait(2); ok(D.menu.wait == "jump", "waits for a key"); await shoot("k_bind"); key(KEY_F); await wait(2); ok(P.code("jump") == KEY_F, "new key"); key(KEY_F, false)
	D.menu.wait = "duck"; key(KEY_F); await wait(2); ok(P.code("duck") == KEY_F and P.code("jump") == KEY_C, "swapped, no two on one key"); key(KEY_F, false); D.menu.o.keys = {}; key(KEY_ESCAPE); await wait(2); key(KEY_ESCAPE, false); ok(D.menu.page == "main", "Esc back"); key(KEY_ESCAPE); await wait(2); key(KEY_ESCAPE, false); ok(not D.menu.on, "Esc continues"); await wait(5)
	var b: Vector2 = D.buttons().jump[0]; tap(3, b, true); await wait(3); ok(not P.keys and H.lift > 0.02, "touch brings the buttons back and works"); tap(3, b, false); await wait(60); await shoot("k_touch")
	var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = true; e.position = D.size / 2; e.device = InputEvent.DEVICE_ID_EMULATION; Input.parse_input_event(e); await wait(3); ok(not P.keys, "copied touch is not a mouse")
	# сал: E
	var F: Script = D.Field; put(F.DOCK[0].x if F.DOCK is Array else F.DOCK.x, F.DOCK[0].y if F.DOCK is Array else F.DOCK.y, 180); await wait(90); key(KEY_J); await wait(2); key(KEY_J, false); await wait(80); await shoot("k_use"); if D.using(): key(KEY_E); await wait(4); key(KEY_E, false); ok(D.davaa.on, "E rides the raft"); key(KEY_W); await wait(3); ok(D.davaa.on, "W does not skip"); key(KEY_W, false)
	else: ok(false, "raft in reach")
	for i in 900: if D.davaa.on: await wait(1)
	# тулаан
	var f: Node3D; for x in D.foes.all: if x.kind == "navch" and x.guard != "" and x.guard != "first": f = x
	var p: Vector3 = D.field.solve(f.home + Vector3(0, 0, 1.6)); put(p.x, p.z, 180); await wait(20); f.visible = true; D.f3.touch(f, false); await wait(90); ok(D.f3.state == "fight", "fight"); await shoot("k_fight"); var m0: float = D.mhp; key(KEY_W); for i in 14: click(D.size / 2); await wait(2); click(D.size / 2, false); await wait(12); D.hp = 100.0
	key(KEY_W, false); print(D.f3.state, " ", D.f3.gap, " ", D.hero.act_name, " ", D.over, " ", P.keys, D.zaa.held); ok(D.mhp < m0, "clicks hit the monster %d -> %d" % [m0, D.mhp]); key(KEY_ESCAPE); await wait(3); ok(D.menu.on, "Esc in the fight"); D.menu.close()
func gfx() -> void:
	var M: Node = D.menu; await wait(3)
	for i in 3: M.o.gfx = float(i); M._apply("gfx"); await wait(3); ok(root.msaa_3d == D.gfx.LEVEL[i].msaa and D.field.near_ == D.gfx.LEVEL[i].near, "level %d, scale %.2f" % [i, root.scaling_3d_scale])
	D.fps = 20.0; M.o.gfx = 1.0; M._apply("gfx"); var z: float = root.scaling_3d_scale; for i in 320: D.fps = 20.0; await wait(1)
	ok(root.scaling_3d_scale < z - 0.1, "slow phone lowers itself %.2f -> %.2f" % [z, root.scaling_3d_scale]); M.o.gfx = 2.0; M._apply("gfx"); z = root.scaling_3d_scale; for i in 320: D.fps = 20.0; await wait(1)
	ok(root.scaling_3d_scale == z, "high stays high")
class Page extends RefCounted:   # хуудасны оронд: хуучин тохиргоо өгч, ирсэн чангыг тэмдэглэнэ
	var set_ := ""; var loud := []; var said := []
	func settings() -> String: return set_
	func saveSettings(t: String) -> void: set_ = t
	func levels(h: float, d: float, y: float) -> void: loud = [h, d, y]
	func talk(n: String, _next: String) -> void: said.append(n)
	func play(_n, _v, _p, _w) -> void: pass
	func loop(_n, _v, _f) -> void: pass
	func soon(_n) -> void: pass
	func save(_t) -> void: pass
	func where() -> String: return "cloud"
func shine() -> void:   # 2027-01-02: шинэ тохиргоо бүр үнэхээр нөлөөлнө, хуучин хадгалалт хэвээр, цаад 3D зогсоод буцаж асна
	var M: Node = D.menu; var J := Page.new()
	for g in 3:   # өмнөх хувилбарын хадгалсан тохиргоо
		J.set_ = JSON.stringify({"music": .4, "sfx": .5, "tools": false, "tilt": 60.0, "dist": 7.0, "gfx": g, "fps": true, "bt_size": 1.2, "bt_alpha": .7, "left": true, "bt_at": {"hit": [3, 4]}, "move": 1.2, "turn": 1.5, "keys": {"jump": 70}, "shake": false, "txt": 1.15}); D.save.js = J; D.options(D.save.settings()); var o: Dictionary = M.o
		ok(o.voice == .5 and J.loud == [.4, .5, .5] and o.res == g and o.shadow == g and o.hz == 0.0 and o.tilt == 60.0 and o.dist == 7.0 and o.left and o.bt_at.has("hit") and int(o.keys.jump) == 70 and not o.shake and o.txt == 1.15 and o.turn == 1.5 and o.fps, "old save, quality %d" % g); ok(not M.own_mix() or OS.has_feature("web") or g == 0, "same as its quality")
	D.options(D.save.FIRST.duplicate(true)); M.open(); await wait(18); ok(not M.look.on, "3D behind the small window"); await press("set"); await wait(40); ok(M.look.on and M.look.back.visible and (quick or root.disable_3d), "full page, 3D rests")
	await press("tab2"); await press("b3"); await wait(2); ok(not M.look.on and not root.disable_3d, "moving the buttons shows the game"); await touch(D.pad.done_box().get_center()); await wait(2); ok(M.look.on, "and back")
	await press("tab0"); var r: Rect2 = M.area(M.track(1)); tap(3, r.get_center(), true); await wait(1); tap(3, r.get_center(), false); await wait(2); ok(absf(M.o.voice - .5) < .06 and J.loud[2] == M.o.voice and J.loud[1] == .9 and J.said == [M.SAMPLE], "voice alone, and heard")
	await press("i1"); ok(M.tell == "voice", "i tells"); await press("i1"); ok(M.tell == "", "and hides"); ok(M.TABS.all(func(t): return t[1].all(func(q): return q[0] in ["t", "k"] or M.INFO.has(q[1]))), "every row has its sentence")
	await press("tab1"); var V := root; var S: MultiMeshInstance3D; for c in D.get_children(): if c is MultiMeshInstance3D and c.get_script() == load("res://suuder.gd"): S = c
	for i in 3: await press("p2_%d" % i); var a := V.scaling_3d_scale; await press("p3_%d" % i); await press("p4_%d" % i); await wait(2); ok(is_equal_approx(a, clampf(D.gfx.of(i).lines / D.size.y, .4, 1.0)) and S.FAR == D.gfx.of(i).shade and V.msaa_3d == i and M.o.gfx == 1.0, "level %d: scale %.2f, shadow %.0f m, msaa %d" % [i, a, S.FAR, V.msaa_3d])
	ok(M.own_mix(), "own mix"); await press("p0_0"); ok(M.o.res == 0 and M.o.shadow == 0 and not M.own_mix(), "quality sets them together")
	await press("p1_0"); await wait(4); ok(Engine.max_fps == 30 and M.value("hz") == 30.0, "30"); D.fps = 29.0; var z := V.scaling_3d_scale; M.o.res = 1.0; D.gfx.set_level(); z = V.scaling_3d_scale; for i in 320: D.fps = 29.0; await wait(1)
	ok(V.scaling_3d_scale == z, "30 is not taken for a slow phone"); await press("p1_1"); await wait(4); ok(Engine.max_fps == 0 and M.value("hz") == 60.0, "60 on a 60 screen"); D.gfx.fast = true; await wait(1); ok(M.opts(M.rows()[1])[0].size() == 3, "faster screen: third choice"); D.gfx._cap(); ok(Engine.max_fps == 60, "60 held"); await press("p1_2"); ok(Engine.max_fps == 0 and M.value("hz") == 0.0, "screen speed"); D.gfx.fast = false
	await press("back"); await wait(2); ok(M.page == "main" and not M.look.on and not root.disable_3d, "back to the small window"); await press("set"); await wait(40); M.close(); await wait(2); ok(not root.disable_3d and not M.look.back.visible, "closed: 3D again")
func look() -> void:   # хуудас бүрийн зураг
	var M: Node = D.menu; D.do("pause"); await wait(18); await shoot("l_main"); await press("set"); await wait(200)
	for i in M.TABS.size():
		await press("tab%d" % i)
		if i < 2: await press("i1")
		if i == 4: await press("kjump")
		await wait(24); D.ui.queue_redraw(); await shoot("l%d" % i); M.wait = ""
func effect() -> void:   # График мөр бүр зургийг үнэхээр өөрчилж байгаа эсэх: бусдыг нь хэвээр үлдээж нэгийг нь солиод харьцуулна
	var M: Node = D.menu; var f: Node3D = D.foes.all[0]; f.position = D.field.solve(D.hero.position + Vector3(2.0, 0, -4.5)); f.visible = true; f.on = true; await wait(30); Engine.time_scale = 0.0   # өвс, мод, дүр хөдлөхгүй
	for k in [["res", 0.0, 2.0], ["aa", 0.0, 2.0], ["shadow", 0.0, 2.0]]:
		var P: Array[Image] = []
		for v in [k[1], k[2], k[2]]:
			D.options(D.save.FIRST.duplicate(true)); M.o.res = 2.0; M.o.aa = 0.0; M.o[k[0]] = v; D.gfx.set_level(); await wait(4)
			RenderingServer.render_loop_enabled = true; await wait(3); await RenderingServer.frame_post_draw; var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); P.append(im); im.save_png(out + "/e_%s_%d_%d.png" % [k[0], int(v), P.size()]); RenderingServer.render_loop_enabled = false
		var a := _diff(P[0], P[1]); var b := _diff(P[1], P[2]); ok(a > b * 1.5 + .0004, "%s changes the picture: %.5f, by itself %.5f" % [k[0], a, b])
func _diff(a: Image, b: Image) -> float:
	var x := a.get_data(); var y := b.get_data(); var s := 0.0; var n := 0
	for i in range(0, x.size(), 7): s += absi(x[i] - y[i]); n += 1
	return s / n / 255.0
