# Ойн аварга: godot --fixed-fps 60 --resolution 1688x780 -s shotavarga.gd -- хавтас win|lose|naive|body|talk|giant [none]. none: зураггүй (--headless). SEED, HP=.7 (үлдэх амь), SLING=1, HONGOR=1 (сүүлийн тулаанд орж ирнэ), BR=0|1 (яаран буцсан, хүргэж дуусгасан), WOLF=1 (бэлтрэгт борц өгсөн)
# win: сануулгыг дагана, 3-р үед исгэрүүлж, үсэрч зангилааг цохино; naive: сануулга харгалзахгүй, зогсоход нь цохино; body: зогссон үед нь биеийг нь цохино (хаагдах ёстой); talk: ойгоор ойртохоос эхлээд яриа дуустал
extends "res://shotfield.gd"
var i := 0; var seen := {}; var bad := 0; var pic := false; var a: PackedStringArray
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(key: String) -> void: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/a%02d_%s.png" % [a[0], i, key]); RenderingServer.render_loop_enabled = false; print("%02d %s hp%d foe%d" % [i, key, D.hp, D.mhp]); i += 1
func watch(name_: String) -> void:   # үзэгдлийг мөр мөрөөр нь
	var S: Node3D = D.saga; ok(S.on and S.name_ == name_, "scene " + name_); var n := 0
	while S.on and S.name_ == name_ and n < 9000:
		var l: int = S.line; await wait(1); n += 1; if not S.on or S.line != l: continue
		if pic and S.t > 1.15 and not seen.has(name_ + str(l)): seen[name_ + str(l)] = 1; await shoot(name_ + str(l))
		if pic and (S.aid() or S.WAIT.has(S.L()[6])): for q in [.12, .35, .6, .85, 1.1, 1.4, 1.8, 2.3, 3.0, 3.8, 4.6]: var ky := "%s_%s_%.2f" % [name_, S.L()[6], q]; if S.on and S.line == l and S.t >= q and S.t < q + .2 and not seen.has(ky) and (S.L()[0] == "hush" or q == .6): seen[ky] = 1; await shoot(ky)
		if S.on and S.full and S.t > 1.3 and S.on: S.tap(D.size / 2)
	ok(not S.on, "scene over %.1f s" % (n / 60.0))
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); var how := a[1]; pic = a.size() < 3; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4); D = load("res://demo.tscn").instantiate(); root.add_child(D); if not pic: root.size = Vector2i(1688, 780)
	await wait(6); D.peace = 0.0; RenderingServer.render_loop_enabled = false; var A: Node3D = D.foes.avarga(); var o := Vector2(A.home.x, A.home.z)
	if how == "giant":   # Урт цагаан мангастай тулалдахын өмнөх яриа
		D.munkh.state = "follow"; put(0.3, D.Field.BOSS_SPOT.y + 4.6, 180); D.munkh.body.position = D.field.solve(Vector3(-0.4, 0, D.Field.BOSS_SPOT.y + 5.4)); D.munkh.trail = []; D.joy = Vector2(0, -1); var q := 0
		while not D.saga.on and q < 400: await wait(1); q += 1
		D.joy = Vector2.ZERO; await watch("giant"); await wait(80); ok(D.fight and D.mob.kind == "boss", "fight with him"); print("bad ", bad); quit(); return
	if how == "talk":
		put(o.x, o.y + 5.0, 180); D.munkh.body.position = D.hero.position; await wait(40); D.joy = Vector2(0, -1); await wait(120); ok(not D.saga.on and not D.fight and D.hero.position.z > o.y + 0.8, "without Munkh no fight, z %.2f" % (D.hero.position.z - o.y)); D.joy = Vector2.ZERO
	if OS.has_environment("HONGOR"): D.hongor.state = "saved"; D.hongor.freed = true; D.hongor.gone = true; D.ard.brought = int(OS.get_environment("BR")) if OS.has_environment("BR") else 1
	if OS.has_environment("WOLF"): D.gol.gave = 1
	D.munkh.state = "follow"; put(o.x + 0.3, o.y + 5.4, 180); D.munkh.body.position = D.field.solve(Vector3(o.x - 0.4, 0, o.y + 6.2)); D.munkh.trail = []; await wait(50); if pic: await shoot("map")
	var n := 0; D.joy = Vector2(0, -1)
	while not D.saga.on and n < 400: await wait(1); n += 1
	D.joy = Vector2.ZERO; await watch("meet"); await wait(80); ok(D.fight and D.mob == A, "fight"); if OS.has_environment("HP"): D.mhp *= float(OS.get_environment("HP"))
	if OS.has_environment("REST"): D.hongor.side = -1.0; D.hongor._rest()   # шууд 3-р үе: Хонгор ард өвдөглөсөн
	var hits := {}; var hp0: float = D.hp; var acts := {}; n = 0; var closed := 0; var taps := 0; var most := 0
	while D.fight and n < 60 * 170:
		n += 1; await wait(1); if D.saga.on: await watch(D.saga.name_); hp0 = D.hp; continue
		var m: Node3D = A; var F: Node3D = D.foes; var ad: float = F.ad; D.joy = Vector2.ZERO
		if D.hp < hp0: hits[m.act] = hits.get(m.act, 0) + 1
		hp0 = D.hp; acts[m.act] = acts.get(m.act, 0) + (1 if m.t < 0.02 else 0)
		if D.over <= 0.0 and D.trans < 0.0 and how != "lose":
			var to := signf(m.position.x - D.hero.position.x); var h: String = m.hint() if how != "naive" else ("Үсэрч цохь!" if m.act == "still" else ""); var dodge := false; var k: float = F.DATA.avarga.haste[m.stage]; var W: Array = F.DATA.avarga.wind
			if F.bound > 0:
				if n % 9 == 0: D.do("hit"); taps += 1
			elif D.sling.tune() and D.sling.rest <= 0.0 and D.sling.song < 0.0 and not m.act in ["still", "flinch"]: D.do("whistle")
			if OS.has_environment("SLING") and m.act.begins_with("wind") and m.t > 0.3 and D.sling.ready() and not D.sling.tune(): D.do("sling")
			if F.bound > 0: dodge = true
			elif m.act == "still":
				dodge = true; if D.low: D.do("duck")
				if ad > 1.45: D.joy.x = to
				elif how == "body": D.do("hit") if not D.hero.busy() else null
				elif D.hero.lift < 0.01 and not D.hero.busy() and m.t > 0.3: D.do("jump")
				elif D.jv < 2.6 and D.hero.lift > 0.2 and not D.hero.busy(): D.do("hit")
			elif h == "Суу!":
				dodge = true; if not D.low and m.t > 0.25: D.do("duck")
			elif h == "Үсэр!":
				dodge = true; if D.low: D.do("duck")
				if m.t > W[1] * k - 0.10 and ad < 1.7: D.do("jump")
			elif h == "Бултах!":
				dodge = true; if D.low: D.do("duck")
				if m.act == "wind_slam" and m.t > W[0] * k - 0.13 or m.act in ["wind_root", "wind_grab"] and m.t > W[2] * k - 0.16: D.joy = Vector2(to if m.act == "wind_slam" else -to, 0); D.do("dodge")
			for q in F.shots:
				if how != "naive" and absf(q.x - D.hero.position.x) < 0.85 and signf(q.v) == signf(D.hero.position.x - q.x): dodge = true; if D.low: D.do("duck")
				if how != "naive" and absf(q.x - D.hero.position.x) < 0.75 and signf(q.v) == signf(D.hero.position.x - q.x): D.do("jump")
			if m.act == "sweep": dodge = true
			if m.act == "stun": dodge = false
			if not dodge:
				if D.low: D.do("duck")
				if ad > 1.55: D.joy.x = to
				elif not D.hero.busy(): D.do("hit")
		if m.stage == 2 and m.act == "roar" and m.t < 0.02: closed += 1; if how == "body" and closed >= 2: how = "win"
		if pic and D.hongor.aid in ["brace", "rest", "grip"]:
			for q in {"brace": [.1, .6], "rest": [.3, 2.0, 6.0], "grip": [.2, .5, 1.5]}[D.hongor.aid]: var key2 := "%s%.2f" % [D.hongor.aid, q]; if D.hongor.at_ >= q and not seen.has(key2): seen[key2] = 1; await shoot(key2)
		if pic and D.ach.mode in ["run", "bite", "go"]: for q in [.3, .7, 1.4]: var k3 := "wolf_%s%.1f" % [D.ach.mode, q]; if D.ach.t >= q and not seen.has(k3): seen[k3] = 1; await shoot(k3)
		if pic and i < 60:
			var key: String = m.act + str(m.stage) + ("_" + D.hero.act_name if D.hero.act_name in ["hurt", "down", "roll"] else "") + ("_jump" if m.act == "still" and D.hero.lift > 0.3 and D.hero.busy() else "") + ("_song" if D.sling.song >= 0.4 else "")
			var at: float = {"slam": 0.14, "sweep": 0.13, "pound": 0.25, "roar": 0.8, "root": 0.12, "grab": 0.12, "hold": 0.3, "wind_slam": 0.6, "wind_pound": 0.5, "wind_root": 0.7, "wind_grab": 0.7, "wind_sweep": 0.6, "still": 0.9, "flinch": 0.15, "die": 0.4}.get(m.act, 0.25)
			if key.contains("jump"): at = 0.0
			if not seen.has(key) and m.t > at: seen[key] = 1; await shoot(key)
			if m.act == "die": for q in [1.3, 2.2, 3.4]: if m.t > q and not seen.has("die%.1f" % q): seen["die%.1f" % q] = 1; await shoot("die%.1f" % q)
	print(a[1], ": %.1f s, hp %d, foe %d, stage %d, knots %d, closed %d, taps %d, hits " % [n / 60.0, D.hp, D.mhp, A.stage, A.knots, closed, taps], hits, " acts ", acts, " aid ", D.hongor.aid, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	if A.calm:
		if D.saga.on: await watch("heal")
		await wait(60); if pic: await shoot("after"); ok(not D.fight and not A.visible and not A.on and D.munkh.state == "follow", "guardian went into the forest"); ok(not D.power.have and not D.buttons().has("power"), "no power button"); put(o.x, o.y + 1.6, 180); await wait(120); ok(not D.fight and D.trans < 0.0, "touching him starts nothing")
	else:
		await wait(80); ok(not D.fight and A.on and A.stage == 0 and A.heal == 0.0, "lost: he waits as before"); D.joy = Vector2(0, 1); await wait(170); D.joy = Vector2(0, -1); n = 0
		while not D.fight and n < 500: await wait(1); n += 1
		ok(D.fight and D.mob == A and D.hp > 90, "can fight again"); 
	print("bad ", bad); quit()
