extends RefCounted
# --ndcheck : real touches on «Гарах», the archery's purchase from the app's Алт, saves kept between two visits, the quest count
var m; var start0 := 0; var w := 0; var ph := 0; var a0 := 0.0
func ok(n: String, b: bool) -> void: print("NDC ", "ok   " if b else "BAD  ", n)
func tap(p: Vector2) -> void:
	for on in [true, false]: var e := InputEventScreenTouch.new(); e.position = p; e.pressed = on; Input.parse_input_event(e)
func tick() -> void:
	if w == 0 and start0 == 0: start0 = ph
	w += 1; var S := Vector2(m.get_window().size); var h = m.war; var r: bool = h != null and h.ready_
	match ph:
		0: if w > 40: m.win.open("naadam"); m.win.pages.w_naad.start("a"); ph = 1; w = 0; a0 = GS.res.alt
		1: if r and w > 20: h.G.act("shop"); h.G.act("k0"); h.G.act("c8"); h.G.buy(); h.G.sk = [3, 1, 0, 0]; h.G.save_(); ph = 2; w = 0; ok("bought for 160 from the app's gold: %d -> %d" % [a0, GS.res.alt], a0 - GS.res.alt == 160.0)
		2: if w == 5: h.G.act("back"); h.G.goto_("menu")
	if ph == 2 and w == 25: tap(Vector2((82.0 * 0.0 + 88.0) * S.y / 590.0, 34.0 * S.y / 590.0))
	if ph == 2 and w > 25 and m.war == null: ok("archery: touch on the arrow leaves, window %s" % m.win.key, m.win.key == "naadam" and m.win.visible); m.win.pages.w_naad.start("a"); ph = 3; w = 0
	elif ph == 2 and w == 60: ok("archery exit by touch", false); NDG.out()
	elif ph == 3 and r: ok("archery save kept: deel %s, own %s, sk %s, gold %d" % [h.G.look.deel, h.G.own, h.G.sk, h.G.Gear.alt()], int(h.G.look.deel) == 8 and h.G.sk[0] == 3 and h.G.Gear.alt() == int(GS.res.alt)); NDG.out(); ph = 4; w = 0
	elif ph == 4 and m.war == null and w > 5: m.win.open("naadam"); m.win.pages.w_naad.start("w"); ph = 5; w = 0
	elif ph == 5 and r and w > 15: h.G.look.face = 3; h.G.wal[0] = 777; h.G.rk = [2, 2]; tap(Vector2(S.x - 92.0 * S.y / 590.0, 96.0 * S.y / 590.0)); ph = 6; w = 0
	elif ph == 6 and m.war == null: ok("wrestling: touch on «Гарах» leaves; title %s" % NDG.title.w, m.win.key == "naadam"); m.win.pages.w_naad.start("w"); ph = 7; w = 0
	elif ph == 6 and w == 50: ok("wrestling exit by touch", false); NDG.out()
	elif ph == 7 and r: ok("wrestling save kept: face %s, wallet %s, rank %s" % [h.G.look.face, h.G.wal, h.G.rk], h.G.look.face == 3 and h.G.wal[0] == 777 and h.G.rk[0] == 2); NDG.out(); ph = 8; w = 0
	elif ph == 8 and m.war == null and w > 5:
		if start0 == 4: m.get_tree().quit(); return
		m.win.open("naadam"); m.win.pages.w_naad.start("r"); ph = 9; w = 0
	elif ph == 9 and r and w > 15: h.G.mt.g = 555; h.G.mt.open = 2; var q := S.y / 390.0; tap(Vector2(118.0, 30.0) * q); ph = 10; w = 0
	elif ph == 10 and m.war == null: ok("horse race: touch on «Гарах» leaves; %s" % NDG.title.r, m.win.key == "naadam"); m.win.pages.w_naad.start("r"); ph = 11; w = 0
	elif ph == 10 and w == 50: ok("horse race exit by touch", false); NDG.out()
	elif ph == 11 and r: ok("horse race save kept: gold %d, opened %d, age %d" % [h.G.mt.g, h.G.mt.open, h.G.age], h.G.mt.g == 555 and h.G.mt.open == 2 and h.G.age == 2); h.G._act("age:0"); ok("other age: %d" % h.G.age, h.G.age == 0); NDG.played(); ph = 12; w = 0; NDG.out()
	elif ph == 12 and w > 10:
		var g = m.get_window(); ok("screen as before: msaa %d, scale %.1f, filter %d, layer %d, village asleep behind the window %s" % [g.msaa_3d, g.scaling_3d_scale, g.canvas_item_default_texture_filter, m.layer.layer, not m.tr.visible], g.msaa_3d == 0 and g.scaling_3d_scale == 1.0 and m.layer.layer == 1); m.win.shut(); ok("back in the village", m.tr.visible and m.hud.visible); m.get_tree().quit()
