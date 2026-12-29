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
