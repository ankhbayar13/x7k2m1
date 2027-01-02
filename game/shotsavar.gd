# Саварын илрэл (kino.gd "gate", "knee"; uulam.gd): godot --fixed-fps 60 --resolution 1688x780 -s shotsavar.gd -- хавтас
extends "res://shotend.gd"
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = true; seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(10); D.peace = 1e9; RenderingServer.render_loop_enabled = false
	for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	ready_(true, true); await by(-1.2, -277.0); await by(-1.5, -287.5); await run(D.Field.RIM, .4, 500); var K: Node3D = D.kino; ok(K.on, "film"); var n := 0
	while K.on and not K.key() in ["turn", "gate", "knee"]: K.next()
	while K.on and n < 4000:
		await wait(1); n += 1; for q in 16: if K.on and K.t > q * .8 + .1: await once("%s%.1f" % [K.key(), q * .8 + .1])
	ok(D.coda.on, "coda"); print("bad ", bad); quit()
