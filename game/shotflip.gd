# Урагш эргэж давах үсрэлт: -- хавтас near|armed|front|far|hill|fight|check|dodge
extends "res://shotfield.gd"
func go(x: float, z: float) -> void: D.joy_id = 0; D.joy = Vector2(x, z)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(6); D.peace = 999.0; D.hero.look = OS.get_environment("LOOK") if OS.has_environment("LOOK") else "deel"; var i := 0; var m := a[1]
	if m == "fight": put(-1.2, 1.4, 90); D.shift(D._enter.bind(false)); await wait(70); D.foes.cool = 99.0; D.hero.armed = true; go(1, 0); await wait(8); D.do("jump")
	elif m == "check": await check(); quit(); return
	elif m == "dodge": await dodge(); quit(); return
	else:
		if m in ["near", "armed", "front"]: D.knob = {"tilt": 8.0, "dist": 4.6}; D.ui.visible = false
		if m == "hill": D.knob = {"tilt": 24.0, "dist": 5.0}; D.ui.visible = false
		D.hero.armed = m != "near"; D.calm = 0.0
		if m == "hill": put(2.0, -0.7, 90)
		else: put(-2.6, 0.9, 90)
		D._camera(1.0); go(1, 0); await wait(26 if m != "hill" else 6); D.do("jump")
	if m == "front": put(-1.6, 0.9, 25); D.hero.position.y = D.field.base(D.hero.position.x, D.hero.position.z); go(0.42, 0.9); D.hero.lift = 0.0; D.hero.act_name = ""; await wait(4); D.do("jump"); D.knob = {"tilt": 8.0, "dist": 3.6}
	for n in 16: await wait(4); await snap(o + "/%s%02d.png" % [m, i]); i += 1
	quit()
func check() -> void:
	# зогсоод: энгийн; явж байхад: эргэнэ, хурд тасрахгүй; уруу, өгсүүр, тавцангаас
	put(-1.0, 0.8, 90); D.do("jump"); await wait(3); print("still: '", D.hero.act_name, "' lift ", D.hero.lift > 0.0); await wait(70)
	for w in [["flat", -2.6, 0.9, 1.0], ["up", 1.6, -0.7, 1.0], ["down", 3.9, -0.7, 1.0], ["ledge", -0.5, -5.0, 0.0]]:
		put(w[1], w[2], 90 if w[3] > 0 else 0); go(w[3], 0.0 if w[3] > 0 else 1.0); await wait(20 if w[0] == "flat" else 4); var p: Vector3 = D.hero.position; D.do("jump"); var hi := 0.0; var lo := 9.0; var n := 0; var land := -1; var jerk := 0.0; var v0: float = D.v.length(); var y0 := 0.0; var low := 9.0
		while n < 110:
			var q: Vector3 = D.hero.position; await wait(1); n += 1; hi = maxf(hi, D.hero.lift); var sp: float = Vector2(D.hero.position.x - q.x, D.hero.position.z - q.z).length() * 60.0
			if n > 2 and n < 65: lo = minf(lo, sp)
			if land < 0 and n > 3 and D.hero.lift <= 0.0: land = n; print(w[0], " landed frame ", n, " f ", D.hero.act_t / D.hero.LEN.flip if D.hero.act_name == "flip" else -1.0, " dist ", snappedf(Vector2(D.hero.position.x - p.x, D.hero.position.z - p.z).length(), .01), " top ", snappedf(hi, .01))
			# биеийн аль ч хэсэг газарт орохгүй
			for b in ["head", "chest", "handL", "handR", "footL", "footR", "tail2"]: var g: Vector3 = D.hero.sk.global_transform * D.hero.sk.get_bone_global_pose(D.hero.rest[b]).origin; low = minf(low, g.y - D.field.base(g.x, g.z))
		print(w[0], " speed before ", snappedf(v0, .01), " min ", snappedf(lo, .01), " lowest bone over ground ", snappedf(low, .001)); D.joy = Vector2.ZERO; await wait(20)
func dodge() -> void:   # мангас шүүрэх («Үсэр!») үед урагш давахад цохиулахгүй, мангасын цаана бууна
	put(-1.2, 1.4, 90); D.shift(D._enter.bind(false)); await wait(70)
	for w in [["flip", 1.0], ["flip back", -1.0], ["still", 0.0], ["nothing", 9.0]]:
		D.hp = 100.0; D.hero.position.x = 0.0; D.mob.position.x = 1.2; D.foes.cool = 99.0; D.mob.play("wind_sweep"); await wait(27); go(w[1] if w[1] < 9.0 else 0.0, 0); await wait(4)
		if w[1] < 9.0: D.do("jump")
		var a: String = D.hero.act_name; await wait(70); print(w[0], ": act '", a, "' hp ", D.hp, " hero x ", snappedf(D.hero.position.x, .01), " mob x ", snappedf(D.mob.position.x, .01), " yaw ", roundi(D.yaw)); D.joy = Vector2.ZERO; await wait(50)
