# Ойн захын уулын ам, Савар: godot --fixed-fps 60 --resolution 1688x780 -s shotsavar.gd -- хавтас
extends "res://shotend.gd"
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = true; seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(10); D.peace = 1e9; RenderingServer.render_loop_enabled = false
	for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	ready_(true, true); await by(-1.2, -277.0); await by(-1.5, -287.5); await run(D.Field.RIM, .4, 500); ok(D.road.on, "edge"); var n := 0
	while D.road.on and D.road.scene == "edge" and n < 2000:
		await wait(1); n += 1; if D.road.talking() and D.road.t > .6: await once("edge%d" % D.road.line)
		if D.road.st > .5: await touch(D.size * .5)
	while D.road.on and n < 4000:
		await wait(1); n += 1; for q in [.6, 2.4, 4.3, 5.2, 7.0, 8.3]: if D.road.on and D.road.st > q and D.road.scene == "go": await once("go%.1f" % q)
	print("bad ", bad); quit()
