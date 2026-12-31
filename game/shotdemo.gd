# Турших талбайг хуруугаар удирдаж байгаа мэт ажиллуулж зураг авна: godot --resolution 1688x780 -s shotdemo.gd -- хавтас
extends SceneTree
var D: Node
func _init() -> void: load("res://zaavar.gd").off = OS.get_environment("EHLEL") == ""   # EHLEL=1: заавар, анхны тулаантай жинхэнэ эхлэл
func tap(i: int, l: Vector2, down: bool) -> void:
	var e := InputEventScreenTouch.new(); e.index = i; e.position = _s(l); e.pressed = down; Input.parse_input_event(e)
func drag(i: int, l: Vector2) -> void:
	var e := InputEventScreenDrag.new(); e.index = i; e.position = _s(l); Input.parse_input_event(e)
func _s(l: Vector2) -> Vector2: return Vector2(D.size.y - l.y, l.x) if D.side else l
var quick := OS.has_environment("QUICK")   # зургийн хооронд 3D-г зурахгүй: хэд дахин хурдан
func wait(n: int) -> void:
	if quick: root.disable_3d = true
	for i in n: await process_frame
func snap(f: String) -> void:   # зураггүй горимд (--headless) зураг авахгүй, хурдан шалгана
	if DisplayServer.get_name() == "headless": return
	if quick: root.disable_3d = false; await process_frame
	await RenderingServer.frame_post_draw; root.get_texture().get_image().save_png(f)
func _initialize() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; Engine.max_fps = 60; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20)
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var hit: Vector2 = D.buttons().hit[0]; var dg: Vector2 = D.buttons().dodge[0]
	await snap(o + "/0_idle.png")
	tap(0, j, true); drag(0, j + Vector2(24, 6) * k); await wait(50); print("walk v=", D.v.length()); await snap(o + "/1_walk.png")
	drag(0, j + Vector2(60, 10) * k); await wait(50); print("run v=", D.v.length()); await snap(o + "/2_run.png")
	tap(1, dg, true); tap(1, dg, false); await wait(4); print(D.hero.act_name); await wait(9); await snap(o + "/3_roll.png"); await wait(30)
	tap(0, j, false); await wait(30)
	for n in 3:
		tap(1, hit, true); await wait(2); print(D.hero.act_name); await wait([10, 9, 17][n]); await snap(o + "/%d_hit.png" % (4 + n)); tap(1, hit, false); await wait([10, 10, 30][n])
	tap(1, dg, true); await wait(9); print(D.hero.act_name); await snap(o + "/7_hop.png"); tap(1, dg, false)
	await wait(30); print("fps ", D.fps, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " draws ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)); quit()

func rush(S: Node, stop := Callable(), most := 5000) -> int:   # хурдан хурдан дарж ярианы дундуур гарна (секундэд 8 удаа, сонголтын товч гардаг газарт). stop: үнэн бол зогсоно
	var n := 0; var p: Vector2 = Vector2(D.size.x * .40, D.size.y - 40.0 * D.u())
	while S.on and n < most and not (stop.is_valid() and stop.call()): tap(1, p, true); await wait(4); tap(1, p, false); await wait(4); n += 8
	return n
var quick_ := OS.has_environment("RUSH")   # RUSH=1: бүх яриаг хурдан дарж гүйлгэнэ (shotquest talk, shotonis lines, shotard says)
var poor := 0                              # хурдан даралт өөрөө сонгочихсон удаа: 0 байх ёстой
func _asks(S: Node) -> bool:
	if S == D.flee: return S.asks()
	if S == D.tseej: return S.talking() and S.L()[0] == "ask" and S.full
	return S.has_method("talking") and "play" in S and S.talking() and S.play[S.line].size() > 4 and S.full and not S in [D.munkh, D.saga, D.coda, D.hongor]
func rush_to(S: Node, stop := Callable()) -> void:   # сонголт хүртэл; тэнд хурдан дарсаар байхад юу ч сонгогдох ёсгүй
	await rush(S, func(): return _asks(S) or stop.is_valid() and stop.call())
	if S.on and _asks(S): var l: int = S.line; await rush(S, func(): return S.line != l, 100); if S.line != l or not _asks(S): poor += 1; print("FAIL quick taps picked in ", S.name)
	await wait(50)
func quick_hongor(most := 40000) -> void:   # тор тайрагдсанаас Хонгор явтал хурдан өнгөрүүлнэ (ard.gd): тулааныг шууд ялж, газар газарт нь шилжинэ
	var F: Script = D.Field; var P: Node3D = D.ard; var G: Node3D = D.hongor; var go := func(p: Vector2) -> void: D.hero.position = D.field.solve(Vector3(p.x, 0, p.y)); D.v = Vector3.ZERO; D.look = D.hero.position; if P.pair(): D.munkh.body.position = D.hero.position + Vector3(.4, 0, .5); D.munkh.trail = [D.hero.position]
	while not (G.saved() and not P.on) and most > 0:
		await wait(6); most -= 6; D.peace = 0.0
		D.gap = 9.0; if G.on: G.tap(Vector2.ZERO)
		elif P.on:
			if P.scene == "page": P.tap(Vector2.ZERO)
			elif P.talking() and P.L_().size() > 4 and P.full: P.tap(P.choice_box(0).get_center())
			else: P.tap(Vector2.ZERO)
		elif D.f3.on:
			if D.f3.state == "fight" and D.over == 0.0: D.mhp = 0.0; D.over = 0.01
		elif G.state in ["wait", "back"]: go.call(F.HOLD + Vector2(-.6, 2.0))
		elif G.state == "escort":
			if not P.near_: go.call(F.NET + Vector2(2.4, 1.6))
			elif not D.ehlel.beaten("ard1"): go.call(P.WHERE.ard1)
			elif P.brought < 0: go.call(P.HALF)
			elif not D.ehlel.beaten("ard2"): go.call(P.WHERE.ard2)
			else: go.call(F.HORSE + Vector2(-1.4, .9))
			for n in G.folk: if P.near_: n.position = D.hero.position + Vector3(.3, 0, .8)
