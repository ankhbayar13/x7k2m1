# «Тохиргоо» цонх, товчны байрлал, гар ба хулгана, график. godot --fixed-fps 60 -s shotset.gd -- хавтас rows|place|keys|gfx [none]   bad 0 бол зөв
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
			ok(bad_ == 0 and Rect2(Vector2.ZERO, D.size).encloses(M.area(S)), "fits"); if pic: await shoot("t%d" % i)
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
	for i in 3: M.o.gfx = float(i); D.gfx.set_level(); await wait(3); ok(root.msaa_3d == D.gfx.LEVEL[i].msaa and D.field.near_ == D.gfx.LEVEL[i].near, "level %d, scale %.2f" % [i, root.scaling_3d_scale])
	D.fps = 20.0; M.o.gfx = 1.0; D.gfx.set_level(); var z: float = root.scaling_3d_scale; for i in 320: D.fps = 20.0; await wait(1)
	ok(root.scaling_3d_scale < z - 0.1, "slow phone lowers itself %.2f -> %.2f" % [z, root.scaling_3d_scale]); M.o.gfx = 2.0; D.gfx.set_level(); z = root.scaling_3d_scale; for i in 320: D.fps = 20.0; await wait(1)
	ok(root.scaling_3d_scale == z, "high stays high")
