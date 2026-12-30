# Эхний агшин (ehlel.gd _dawn): godot --fixed-fps 60 --resolution 1266x585 -s shotdawn.gd -- хавтас
extends "res://shotfield.gd"
func _initialize() -> void:
	var o := OS.get_cmdline_user_args()[0]; preload("res://zaavar.gd").off = false; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(3); var i := 0
	for n in 420:
		if n % 30 == 0: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/d%02d_%.1f.png" % [o, i, D.ehlel.rise]); i += 1; print(n, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " z ", snappedf(D.hero.position.z, .01)); RenderingServer.render_loop_enabled = false
		await wait(1)
	D.joy = Vector2(0, -1)
	for n in 300:
		if n % 50 == 0: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/e%02d.png" % [o, i]); i += 1; RenderingServer.render_loop_enabled = false
		await wait(1); D.joy = Vector2(0, -1)
	quit()
