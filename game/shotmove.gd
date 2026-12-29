# Шинэ хөдөлгөөнүүдийг зургаар шалгах: godot --fixed-fps 60 --resolution 1000x520 -s shotmove.gd -- хавтас move|climb
extends "res://shotfield.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(6); D.hero.look = OS.get_environment("LOOK") if OS.has_environment("LOOK") else "deel"; D.peace = 999.0; D.knob = {"tilt": 22.0, "dist": 4.0}; var k: float = D.u(); var j := Vector2(120 * k, D.size.y - 100 * k); var i := 0
	if a[1] == "move":
		put(0.2, 0.2, 70); D.do("jump"); await wait(4)
		for n in 4: await wait(9); await snap(o + "/m%d.png" % i); i += 1
		await wait(20); D.do("duck"); await wait(14); await snap(o + "/m%d.png" % i); i += 1; tap(0, j, true); drag(0, j + Vector2(50, 0) * k); await wait(30); await snap(o + "/m%d.png" % i); i += 1; tap(0, j, false); D.do("duck"); await wait(12)
		put(0.2, 0.2, 40); D.do("hit"); await wait(5)
		for n in 3: await snap(o + "/m%d.png" % i); i += 1; await wait(8)
		await wait(20); D.calm = 9.99; await wait(14); print("sheath ", D.hero.act_name)
		for n in 3: await snap(o + "/m%d.png" % i); i += 1; await wait(15)
		print("armed ", D.hero.armed)
	else:
		for w in [["ladder", -8.0], ["holds", -4.4]]:
			put(w[1], -94.8, 180); await wait(3); tap(0, j, true); drag(0, j + Vector2(0, -56) * k); await wait(34); await snap(o + "/c%d.png" % i); i += 1; await wait(24); await snap(o + "/c%d.png" % i); i += 1
			var n := 0
			while D.hero.act_name != "vault" and n < 200: await wait(1); n += 1
			await wait(17); await snap(o + "/c%d.png" % i); i += 1; tap(0, j, false); await wait(12); await snap(o + "/c%d.png" % i); i += 1; await wait(30); print(w[0], " top ", D.hero.position)
		put(-6.0, -98.4, 0); D.hero.position.y = D.Field.WALL[0].top; tap(0, j, true); drag(0, j + Vector2(0, 56) * k); await wait(30); print("fall lift ", D.hero.lift); await wait(50); print("ground ", D.hero.position, " ", D.hero.lift)
	quit()
