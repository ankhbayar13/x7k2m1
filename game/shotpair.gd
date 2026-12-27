# Мөнхтэй хамт: тулаанд орох, буцах, цүнх, босоо утас, зураг ачаалагдахгүй үе. godot --fixed-fps 60 -s shotpair.gd -- хавтас fight|lines|nofaces [none]   (lines: босоо дэлгэц --resolution 780x1688)
extends "res://shottalk.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; var pic := not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	if a[1] == "nofaces": var im := Image.create(2048, 1024, false, Image.FORMAT_RGBA8); im.fill(Color.BLACK); load("res://tex.gd").ftex = ImageTexture.create_from_image(im)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 999.0; var N: Node3D = D.munkh; if pic: RenderingServer.render_loop_enabled = false
	if a[1] != "fight":
		put(2.2, -7.0, 180); await wait(4); ok(N.talking(), "talk starts"); ok(D.hero.position.distance_to(N.body.position) < 2.2, "near")
		for l in [3, 11]:
			while N.line < l: N.t = 1.0; N.full = true; N.next(); await wait(20)
			await wait(55); if pic: await shoot(o + "/%s%d.png" % [a[1], l])
		var c: Vector2 = N.skip_box().get_center(); tap(1, c, true); await wait(2); ok(N.state == "follow", "skip by touch, side " + str(D.side)); print("bad ", bad); quit(); return
	put(-1.0, 1.2, -90); N.state = "follow"; N.body.position = D.field.solve(Vector3(0.2, 0, 1.2)); N.body.duck = 0.0; await wait(20); D.hero.armed = true; D.shift(D._enter.bind(false)); await wait(75)
	ok(D.fight and N.visible and D.sling.on, "stands beside Jangar in the fight"); if pic: await shoot(o + "/fight.png")
	D._hurt_mob(999, 1.0); var n := 0
	while D.fight and n < 500: await wait(1); n += 1
	await wait(80); ok(N.visible and N.body.position.distance_to(D.hero.position) < 1.6, "back together %.2f" % N.body.position.distance_to(D.hero.position)); if pic: await shoot(o + "/after.png")
	D.bag.show_panel(true); await wait(5); ok(not N.visible, "hidden in the bag panel"); D.bag.show_panel(false); await wait(5); ok(N.visible, "shown after the panel")
	D.do("duck"); await wait(40); ok(N.body.duck > 0.9, "ducks too"); D.do("duck"); await wait(20); print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " bad ", bad); quit()
