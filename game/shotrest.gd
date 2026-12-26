# Булан, зах, сэлэм хуйлах, мангас дахин гарах: -- хавтас edge|sheath|again|view
extends "res://shotfield.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(6); D.peace = 999.0; var i := 0
	match a[1]:
		"edge":
			D.peace = 0.0; put(-2.7, 1.6, -90); D.shift(D._enter.bind(false)); await wait(66)
			for x in [-1.0, 1.0]:
				D.foes.cool = 99.0; D.hero.position.x = 3.1 * x; D.mob.position.x = 2.4 * x; D.mob.play("idle"); await wait(50); await snap(o + "/e%d.png" % i); i += 1
			D.hero.position.x = -1.0; D.mob.position.x = 0.0; D.hp = 5; D.foes.cool = 99.0; await wait(20); D._hurt_hero(3)
			for n in 2: await wait(7); await snap(o + "/e%d.png" % i); i += 1
			await wait(30); D._hurt_hero(9)
			for n in 3: await wait(12); await snap(o + "/e%d.png" % i); i += 1
		"sheath":
			D.knob = {"tilt": 20.0, "dist": 2.6}; put(0.2, 0.2, 35); D.do("hit"); await wait(2)
			for n in 4: await wait(4); await snap(o + "/s%d.png" % i); i += 1
			await wait(40); D.calm = 9.99
			for n in 8: await wait(6); await snap(o + "/s%d.png" % i); i += 1
			print("armed ", D.hero.armed, " calm ", D.calm)
		"again":
			D.peace = 0.0; put(-1.2, 1.4, 0); D.shift(D._enter.bind(false)); await wait(70); D._hurt_mob(99, 1.0); var n := 0
			while D.fight: await wait(1); n += 1
			print("left after ", n, " mob ", D.mob.on, " pos ", D.hero.position); n = 0; put(3.0, -1.0, 0)
			while not D.mob.on and n < 900: await wait(1); n += 1
			print("respawn after ", n / 60.0, " s, visible ", D.mob.visible); await wait(120); print("trans ", D.trans, " fight ", D.fight)
			put(-2.0, 1.6, -90); D.peace = 0.0; n = 0
			while not D.fight and n < 400: await wait(1); n += 1
			print("second fight ", D.fight, " mhp ", D.mhp, " hp ", D.hp)
		"view":
			put(-1.0, -3.2, 180); await wait(40); await snap(o + "/v0.png"); put(-0.4, -5.2, 0); await wait(40); await snap(o + "/v1.png"); put(0.7, -3.7, 180); D.joy_id = 0; D.joy = Vector2(0, -1); await wait(60); await snap(o + "/v2.png"); D.joy_id = -1; D.joy = Vector2.ZERO
			D.shift(D._enter.bind(false)); await wait(36); await snap(o + "/v3.png"); await wait(60); await snap(o + "/v4.png")
	quit()
