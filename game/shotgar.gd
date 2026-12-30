# Жижиг мангас анх гарч ирэх үзэгдэл (garalt.gd): godot --fixed-fps 60 --resolution 1266x585 -s shotgar.gd -- хавтас navch,yast,… [none] (зураггүй бол --headless)
extends "res://shotfield.gd"
var bad := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var pic := a.size() < 3; D = load("res://demo.tscn").instantiate(); root.add_child(D); if not pic: root.size = Vector2i(1688, 780)
	await wait(6); D.ehlel.fought = true; D.zaa.all_(); D.munkh.state = "follow"; RenderingServer.render_loop_enabled = false; D.garalt.force = true; var G: Node3D = D.garalt; D.saga.greeted = true
	for k in a[1].split(","):
		D.ehlel.won.clear(); D.ehlel._sync(); var L: Array = D.foes.all.filter(func(q): return q.kind == k and not q.guard in ["", "first", "ard1", "ard2", "am"]); var f: Node3D = L[0]; f.on = true; f.position = f.home; D.peace = 0.0; put(f.home.x + .3, f.home.z + 2.6, 180); D.munkh.body.position = D.field.solve(Vector3(f.home.x - .4, 0, f.home.z + 3.2)); D.munkh.trail = []; await wait(3)
		if not G.on: D.mob = f; D.f3.touch(f, false)
		ok(G.on and not D.f3.on, "scene " + k); var i := 0; var n := 0
		while G.on and n < 600:
			if pic and n % 18 == 0: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/g_%s_%02d.png" % [a[0], k, i]); RenderingServer.render_loop_enabled = false; i += 1
			await wait(1); n += 1
		ok(D.f3.on and D.f3.m == f and n < 320 and D.hero.armed, "%s fight after %.1f s" % [k, n / 60.0]); await wait(60); if pic: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/g_%s_%02d.png" % [a[0], k, i]); RenderingServer.render_loop_enabled = false
		ok(k in G.seen, "seen"); D.f3._hurt(9999, 0.0, "smash"); n = 0
		while (D.f3.on or D.trans >= 0.0) and n < 900: await wait(1); n += 1; if D.f3.on and D.mhp > 0.0 and D.f3.state == "fight": D.f3._hurt(9999, 0.0, "smash")
		await wait(10); f.on = true; f.visible = true; f.position = f.home; put(f.home.x + .3, f.home.z + 2.6, 180); D.peace = 0.0; D.mob = f; D.f3.touch(f, false); await wait(2); ok(D.f3.on and not G.on, "second time straight into the fight"); D.f3._hurt(9999, 0.0, "smash"); n = 0
		while (D.f3.on or D.trans >= 0.0) and n < 900: await wait(1); n += 1; if D.f3.on and D.mhp > 0.0 and D.f3.state == "fight": D.f3._hurt(9999, 0.0, "smash")
	print("bad ", bad); quit()
