# Газрын зураг дээрх дайсан бүр, босс: godot --fixed-fps 60 -s shotroam.gd -- хавтас [none]. Хүрэхэд тулаан эхлэх, тойрч гарах, босст хүрэх зэргийг шалгана
extends "res://shotfield.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var pic := a.size() < 2; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.f3.pick = "side"; var i := 0; RenderingServer.render_loop_enabled = false
	for f in D.foes.all:
		if f.kind == "avarga" or f.guard != "": continue   # shotavarga.gd, shotehlel.gd
		D.peace = 99.0; D.bag.toast = []; var to: Vector2 = Vector2(-f.home.x, -f.home.z).normalized(); if to == Vector2.ZERO: to = Vector2.DOWN
		D.munkh.state = "hide" if f.kind == "boss" else "follow"   # Мөнхийн яриа, боссын өмнөх яриа саад болохгүй
		if f.kind == "boss": to = Vector2(0, 1)
		var p := Vector2(f.position.x, f.position.z) + to * (4.4 if f.kind == "boss" else 2.0); put(p.x, p.y, rad_to_deg(atan2(-to.x, -to.y))); await wait(30)
		print(i, " ", f.kind, " home ", f.home.snapped(Vector3.ONE * 0.01), " off ", snappedf(Vector2(f.home.x, f.home.z).distance_to(D.Field.BOSS_SPOT if f.kind == "boss" else D.Field.MOB_SPOTS[i]), 0.01), " hero ", D.hero.position.snapped(Vector3.ONE * 0.01), " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if pic and (i < 4 or f.kind == "boss"): await snap("%s/r%d.png" % [a[0], i])
		D.peace = 0.0; var n := 0
		while D.trans < 0.0 and n < 400:
			n += 1; await wait(1); var g: Vector3 = f.position - D.hero.position; D.joy = Vector2(g.x, g.z).normalized() * (0.0 if n < 60 else 1.0)
		D.joy = Vector2.ZERO; print("   touched after ", n, " with ", D.mob.kind, " same ", D.mob == f); await wait(80); print("   fight ", D.fight or D.f3.on, " hp ", D.mhp); n = 0
		while D.mhp > 0.0 and n < 300: 
			await wait(1); n += 1
			if D.f3.on: D.f3._hurt(9999, 0.0, "smash")
			else: D._hurt_mob(9999, 1.0)
		n = 0
		while (D.fight or D.f3.on) and n < 1600:
			if D.flee.on and n % 40 == 0: D.flee.tap(D.flee.choice_box(0).get_center() if D.flee.asks() else Vector2.ZERO)
			await wait(1); n += 1
		await wait(70); print("   left ", n, " on ", f.on, " visible ", f.visible, " fight ", D.fight, " trans ", D.trans); i += 1
	quit()
func snap(f: String) -> void:   # зөвхөн зураг авахдаа зурна: хурдан
	RenderingServer.render_loop_enabled = true; await process_frame; await super(f); RenderingServer.render_loop_enabled = false
