extends "res://shotfield.gd"
func _initialize() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(6); D.set_process(false); D.fog.visible = true; var i := 0
	for p in [0.15, 0.27, 0.38, 0.48, 0.58, 0.68, 0.8, 0.9]: D.fog.material.set_shader_parameter("p", p); D.fog.material.set_shader_parameter("when", p); await wait(2); await snap(o + "/p%d.png" % i); i += 1
	quit()
