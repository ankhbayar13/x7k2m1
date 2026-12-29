# Мөнхийн чавхыг бүх дайсан, бүх үйлдэл дээр шалгах: godot --headless --fixed-fps 60 -s shotsling.gd -- хавтас none [төрөл]. none-гүй бол зураг авна (xvfb, --resolution 1688x780). bad 0 бол зөв
extends "res://shottalk.gd"
const ACTS := {"navch": ["run", "wind_leap", "leap", "wind_sweep", "sweep", "rest"], "yast": ["run", "wind_roll", "roll", "dizzy", "tuck"], "ervee": ["run", "wind_spit", "wind_dive", "dive", "rest", "rise"], "mogoi": ["run", "sink", "under", "wind_pop", "pop", "wind_bite", "rest"], "boss": ["walk", "wind_slam", "slam", "stuck", "wind_low", "wind_high", "wind_jump", "rest"]}
var pic := false
func fight(k: String, met := true) -> void:
	D.munkh.state = "follow" if met else "hide"
	for f in D.foes.all: if f.kind == k: D.mob = f; break
	D.mob.on = true; D.shift(D._enter.bind(false)); await wait(66)
func end() -> void:
	D._hurt_mob(9999, 1.0); D.mhp = 0.0; D.over = maxf(D.over, 0.01); var n := 0
	while D.fight and n < 2400:
		if D.flee.on and n % 40 == 0: D.flee.tap(D.flee.choice_box(0).get_center() if D.flee.asks() else Vector2.ZERO)
		await wait(1); n += 1
	await wait(40)
func hold() -> void: D.hp = 999.0; D.hero.act_name = ""; D.over = 0.0
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; pic = not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); D.peace = 999.0; if pic: RenderingServer.render_loop_enabled = false
	var S: Node3D = D.sling; var N: Node3D = D.munkh; put(-1.0, 1.2, -90)
	if a[-1] == "none" or not ACTS.has(a[-1]):
		await fight("navch", false); ok(D.fight and not N.visible and not D.buttons().has("sling"), "not met yet: no Munkh, no button"); D.do("sling"); await wait(40); ok(D.mob.act != "stun", "nothing happens"); await end(); ok(not N.visible or N.state == "hide", "still hidden in the forest")
	N.body.position = D.field.solve(Vector3(0.0, 0, 1.6))
	for k in ACTS:
		if a[-1] == "met" or a[-1] in ACTS and a[-1] != k: continue
		var big: bool = k == "boss"; await fight(k); N.body.face.look = Vector2.ZERO; ok(N.visible and S.on and D.buttons().has("sling"), k + ": Munkh in the fight")
		var P: Dictionary = D.buttons(); for b in P: if b != "sling": ok(P.sling[0].distance_to(P[b][0]) > P.sling[1] + P[b][1] + 5 * D.u(), "button clear of " + b)
		var x: float = absf(N.body.position.x - D.hero.position.x); var scr: Vector2 = D.at(N.body.position + Vector3(0, 0.4, 0)); ok(x > 0.5 and (not pic or scr.x > 40 and scr.x < D.size.x), "beside Jangar %.2f, on screen %s" % [x, scr])
		if pic: await shoot(o + "/%s_start.png" % k)
		for act in ACTS[k]:
			S.left = S.rule().n; S.cool = 0.0; hold(); D.mhp = float(D.foes.DATA[k].hp); D.hero.position.x = -1.2; D.mob.position.x = 0.6; D.foes.vx = 0.0; D.foes.cool = 0.4; D.mob.lift = D.mob.HIGH if k == "ervee" and act != "rest" else 0.0
			if k == "mogoi": D.mob.deep = 1.0 if act in ["under", "wind_pop"] else 0.0
			D.mob.play(act); await wait(9); var c: Vector2 = D.buttons().sling[0]; tap(2, c, true); await wait(1); tap(2, c, false); var n := 0; var seen_wind := D.mob.act.begins_with("wind") as bool; var hp0: float = D.hp; var hurt := false
			while D.mob.act != "stun" and n < 70:
				await wait(1); n += 1
				if pic and n in [9, 21] and act == ACTS[k][1]: await shoot(o + "/%s_%s.png" % [k, "pull" if n == 9 else "fly"])
			hurt = D.hp < hp0; ok(D.mob.act == "stun" and S.left == S.rule().n - 1, "%s hit in %s after %d frames%s" % [k, act, n, ", cut" if S.note[0] == "Тасаллаа!" else ""]); if seen_wind: ok(not hurt and S.note[0] == "Тасаллаа!", "strike interrupted")
			D.hero.position.x = D.mob.position.x - (1.0 if big else 0.7); n = 0; hp0 = D.hp; var m0: float = D.mhp; var solid := true
			while D.mob.act == "stun" and n < 300:
				await wait(1); n += 1; if D.mhp > 60: D.mhp = maxf(D.mhp, 61.0)
				if n == 45: solid = D.mob.lift < 0.01 and D.mob.get("deep") in [null, 0.0]; m0 = D.mhp; D.hero.position.x = D.mob.position.x - (1.0 if big else 0.7); D.do("hit"); if pic: await shoot(o + "/%s_%s.png" % [k, act])
				if n == 80: ok(solid and m0 - D.mhp >= 8, "on the ground, full hit lands %d" % (m0 - D.mhp))
			ok(n / 60.0 > 1.9 and n / 60.0 < 3.1 and hp0 == D.hp, "%s dazed %.2f s" % [k, n / 60.0]); await wait(50); ok(D.mob.act != "stun" and D.over <= 0.0, "recovers: " + D.mob.act)
		hold(); D.mhp = 200.0; D.mob.play("run"); var l := 1; S.left = l; S.cool = 0.0
		if big:
			for act in ["roar", "jump"]:
				D.mhp = 380.0; D.mob.play(act); await wait(4); D.do("sling"); ok(S.left == l and not S.busy(), "no stone wasted in " + act)
			D.hero.position.x = -1.5; D.mob.play("walk"); D.foes.cool = 5.0; await wait(5); D.do("sling"); await wait(14); D.mob.play("roar"); await wait(45); ok(D.mob.act == "roar" and S.left == l, "stone given back when he roars in time")
		S.left = 0; hold(); D.mob.play("run"); D.do("sling"); ok(not S.busy(), "no stones, no shot"); await end(); ok(not D.fight and N.visible and N.body.position.distance_to(D.hero.position) < 3.5 and not N.body.armed, k + ": back in the forest")
	print("tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), " bad ", bad); quit()
