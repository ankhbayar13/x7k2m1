# Скриптийн цагийг хэсэг бүрээр: godot --headless --fixed-fps 60 -s shotprof.gd   (тулаан дунд)
extends "res://shotfield.gd"
var a := 0; var ui_ := 0; var n_ := 0
func pre() -> void: a = Time.get_ticks_usec()
func post() -> void: ui_ += Time.get_ticks_usec() - a; n_ += 1
func many(n: String, c: Callable, k := 200) -> void: 
	var t := Time.get_ticks_usec()
	for i in k: c.call()
	print("  %-22s %.3f ms" % [n, (Time.get_ticks_usec() - t) / 1000.0 / k])
func _initialize() -> void:
	seed(7); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.peace = 9999.0; D.munkh.state = "follow"
	D.ui.draw.disconnect(D._draw_ui); D.ui.draw.connect(pre); D.ui.draw.connect(D._draw_ui); D.ui.draw.connect(post)
	for big in [false, true]:
		var f: Node3D
		for x in D.foes.all: if x.kind == ("boss" if big else "navch") and (x.big or x.guard != ""): f = x
		var p: Vector3 = D.field.solve(f.home + Vector3(0, 0, 1.6 if not big else 3.0)); put(p.x, p.z, 180); D.munkh.body.position = D.field.solve(p + Vector3(.7, 0, .5)); await wait(60); f.visible = true
		if big: D.mob = f; D.shift(D._enter.bind(false))
		else: D.f3.touch(f, false)
		await wait(160); ui_ = 0; n_ = 0; var t0 := 0
		for i in 60: await process_frame; if i == 0: t0 = Time.get_ticks_usec()
		print("fight ", D.fight, D.f3.on, " frame %.3f ms, ui draws %d/60 %.3f ms each" % [(Time.get_ticks_usec() - t0) / 59000.0, n_, ui_ / 1000.0 / maxi(1, n_)])
		var d := 0.0001; var m: Node3D = D.mob if big else D.f3.m
		many("whole _process", func(): D._process(d)); many("hero.step", func(): D.hero.step(d)); many("munkh body", func(): D.munkh.body.step(d)); many("foe.step", func(): m.step(d)); many("fx", func(): D.fx._process(d))

		if not big: many("camera", func(): D.f3._camera(d)); many("follow", func(): D.field.follow(D.hero.position, D.cam.global_position)); many("sling", func(): D.f3.sling.step(d)); many("_shots", func(): D.f3._shots(d)); many("_monster", func(): D.f3._monster(d))
		many("trail", func(): D._trail(d))
		D.mhp = 0.0; D.over = 0.01; for q in 300: if D.fight or D.f3.on or D.trans >= 0.0: await wait(1)
	quit()
