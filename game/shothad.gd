# Хадан дээрх алтан бичиг (hadan.gd), 4 оньсого: godot --fixed-fps 60 -s shothad.gd -- хавтас ovoo|shagai|jil|aya [pic] [big] [clip]   ("bad 0" бол зөв; зураггүй бол --headless, QUICK=1 хурдан)
# big: том үсэг 1.3. clip: бичигдэхийг 30 кадр/сек-ээр дараалсан зургаар хадгална (k0000.jpg ...)
extends "res://shotnutag.gd"
var clip := false; var k_ := 0
func _initialize() -> void: clip = "clip" in OS.get_cmdline_user_args(); super()
func frames(n: int) -> void:
	for i in n:
		RenderingServer.render_loop_enabled = i % 2 == 0; await process_frame
		if i % 2 == 0: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/k%04d.jpg" % [o, k_], .93); k_ += 1
func one(P: Node, q: Vector2, k: String, L: Array) -> void:
	if "big" in OS.get_cmdline_user_args(): D.menu.o.txt = 1.3
	D.haalga.seen.land = true; P.seen.talk = true; mates(q.x, q.y, 180); await wait(20); ok(not P.art.visible, "nothing on the rock before"); await shoot(k + "_0")
	P.remember(L)
	if clip: await frames(560); return
	await wait(50); ok(P.glow == 0.0, "blank rock first"); var was := 0.0; var n := 50
	for w in [60, 80, 130, 150]: await wait(w); n += w; ok(P.glow > was or P.glow == 1.0, "written %.2f" % P.glow); was = P.glow; await shoot("%s_%d" % [k, n])
	ok(P.glow == 1.0 and P.scene == "mem" and P.line == 0, "all written, time left to read"); await lines(P, "mem", {1: k + "_m1", 2: k + "_m2"}); await until(func(): return not D.haalga.on and not P.on, 900); await wait(5)
	await reload(); ok(P.done and P.glow == 1.0 and P.art.visible and P.art.k == 1.0, "gold stays after loading"); mates(P.MEM.x - .5, P.MEM.y + (2.6 if k != "s" else 3.0), 180); await wait(50); await shoot(k + "_daraa")
	P.restore({}); ok(not P.art.visible, "a new game has a blank rock")
func ovoo() -> void: await one(D.ovoo, F.OVOO5 + Vector2(1.8, 2.2), "o", [])
func shagai() -> void: var P: Node = D.shagai; P.a = P.WANT.duplicate(); P.open_ = 1.0; P._open(); P._turn(); await one(P, F.SHAGAI + Vector2(0, 2.2), "s", [])
func jil() -> void: await one(D.jil, F.JIL + Vector2(2.0, 3.0), "j", [["hush", "", {"m": "sad", "j": "calm"}, ""], ["m", "Тэр хүү… малгай нь миний малгай шиг байна.", {"m": "wow", "j": "calm"}, "self"]])
func aya() -> void: await one(D.aya, F.SWAMP + Vector2(-2.6, 2.6), "a", [])
