# Налуу дээрх хөлийг ойроос шалгах: godot --fixed-fps 60 --resolution 700x640 -s shotslope.gd -- хавтас
extends "res://shotfield.gd"
func _initialize() -> void:
	var o: String = OS.get_cmdline_user_args()[0]; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(3); D.knob = {"tilt": 15.0, "dist": 3.0}; D.tilt = 15.0; D.dist = 3.0; D.ui.visible = false; var j := Vector2(100, 400); var i := 0
	for w in [[1.7, .9, 90, 0], [1.7, .9, 90, 26], [1.0, .9, 90, 60], [4.3, .9, 90, 0], [3.9, .9, 90, 26], [5.0, .9, -90, 60], [2.0, 1.2, 0, 0], [1.9, 1.0, 200, 0]]:
		put(w[0], w[1], w[2]); D.hero.rotation_degrees.y = w[2]; await wait(6)
		if w[3] > 0: tap(0, j, true); drag(0, j + Vector2(w[3] * signf(w[2]), 0) * D.u()); await wait(24)
		await snap(o + "/s%d.png" % i); i += 1
		if w[3] > 0: tap(0, j, false); await wait(4)
	quit()
