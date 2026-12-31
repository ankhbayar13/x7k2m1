# Дайсан бүртэй бүтэн тулаан: godot --fixed-fps 60 -s shotfoes.gd -- хавтас төрөл win|lose|naive [none]. none: зураггүй (--headless).
# SLING=1: Мөнх хамт, мангас бэлтгэж эхлэхэд (босс: 2-р шатнаас) чавх харвуулна
# win: сануулгыг дагаж бултана; naive: сануулга харгалзахгүй цохино; lose: юу ч хийхгүй
extends "res://shotfield.gd"
var i := 0; var seen := {}
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var pic := a.size() < 4; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(6); D.peace = 0.0; RenderingServer.render_loop_enabled = false; var use := OS.has_environment("SLING"); if use: D.munkh.state = "follow"
	for f in D.foes.all: if f.kind == a[1]: D.mob = f; break
	if OS.has_environment("MET"): D.munkh.state = "follow"
	D.shift(D._enter.bind(false)); await wait(34); if OS.has_environment("HP"): D.mhp *= float(OS.get_environment("HP"))
	if pic: await shoot(a, "start")
	var n := 0; var hits := {}; var hp0 := 999.0; var acts := {}; var kept := ""
	while D.fight and n < 60 * 150:
		n += 1; await wait(1)
		if D.flee.on:
			var g: String = "say_" + D.flee.at_() + str(int(D.flee.t / .55)) if D.flee.L_()[0] in ["hush", "fog"] else "say_" + D.flee.at_()
			if pic and i < 60 and not seen.has(g) and D.flee.t > (1.0 if D.flee.L_()[0] in ["b", "m", "j", "t"] else 0.0): seen[g] = 1; await shoot(a, g)
			elif D.flee.asks(): await shoot(a, "ask") if pic else null; D.gap = 9.0; D.flee.tap(D.flee.choice_box(1 if OS.has_environment("CUT") else 0).get_center())
			elif D.flee.full and D.flee.t > 2.2: D.flee.tap(D.flee.choice_box(0).get_center() if D.flee.asks() else Vector2.ZERO)
			continue
		var m: Node3D = D.mob; var ad: float = D.foes.ad; var w: float = 1.0; D.joy = Vector2.ZERO
		if D.hp < hp0 and hp0 < 900.0: hits[m.act] = hits.get(m.act, 0) + 1
		hp0 = D.hp; if not acts.has(m.act): acts[m.act] = 1
		if D.over <= 0.0 and D.trans < 0.0 and a[2] != "lose":
			var to := signf(m.position.x - D.hero.position.x); var near: float = 1.25 if a[1] == "boss" else 0.92; var h: String = m.hint() if a[2] == "win" else ""; var dodge := false
			if h == "Суу!":
				dodge = true; if not D.low and m.t > 0.25: D.do("duck")
			elif h == "Үсэр!" or a[2] == "win" and m.act in ["roll", "sweep", "low"]:
				dodge = true; if D.low: D.do("duck")
				var W: Array = D.foes.DATA[m.kind].wind; var k: float = W[1] * D.foes.DATA.boss.haste[m.stage] if a[1] == "boss" else W[0]
				if a[1] == "boss" and m.act == "wind_low" and m.t > k - 0.14 or a[1] == "navch" and m.t > 0.45 and m.act == "wind_sweep" or m.act == "roll" and ad < 1.2: D.do("jump")
			elif h == "Бултах!":
				dodge = true; if D.low: D.do("duck")
				var late: float = {"wind_slam": 0.92 * D.foes.DATA.boss.haste[mini(m.get("stage") if a[1] == "boss" else 0, 2)], "wind_jump": 9.0, "wind_pop": 0.5, "wind_bite": 0.45}.get(m.act, 0.5)
				if m.t > late: D.joy = Vector2(-to if a[1] != "boss" else to, 0); D.do("dodge")
			elif a[2] == "win" and m.act in ["leap", "high", "dive"]: dodge = true
			if a[2] == "win" and m.act == "jump" and m.t > 0.6: D.joy = Vector2(-to, 0); D.do("dodge"); dodge = true
			for q in D.foes.shots:
				var gap: float = absf(q.x - D.hero.position.x); if a[2] == "win" and gap < 0.85 and signf(q.v) == signf(D.hero.position.x - q.x):
					dodge = true
					if q.y < 0.5:
						if D.low: D.do("duck")
						D.do("jump")
					elif not D.low: D.do("duck")
			if use and m.act.begins_with("wind") and m.t > 0.3 and D.sling.ready(): D.do("sling")
			if m.act == "stun" or D.sling.busy(): dodge = m.act != "stun"
			if not dodge:
				if D.low: D.do("duck")
				if a[2] == "win" and a[1] == "yast" and not m.act in ["dizzy", "stun"]: D.joy.x = 0.0
				elif ad > near: D.joy.x = to
				elif not D.hero.busy(): D.do("hit")
		if pic and i < 26:
			var key: String = m.act + ("+" + D.hero.act_name if D.hero.act_name in ["hurt", "down", "win", "roll"] else "") + (str(m.stage) if a[1] == "boss" and m.act == "roar" else "") + ("s" if not D.foes.shots.is_empty() else "")
			var at: float = {"slam": 0.13, "low": 0.12, "high": 0.12, "jump": 0.4, "die": 0.9, "kneel": 1.4, "roar": 0.8, "pop": 0.12, "bite": 0.10, "wind_slam": 0.6, "wind_low": 0.5, "wind_high": 0.5}.get(m.act, 0.22)
			if not seen.has(key) and m.t > at: seen[key] = 1; await shoot(a, key)
	print(a[1], " ", a[2], ": ", "%.1f" % (n / 60.0), " s, hp ", D.hp, ", foe ", D.mhp, ", hits ", hits, ", acts ", acts.keys(), " on ", D.mob.on, " tris ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); quit()
func shoot(a: Array, key: String) -> void: await snap("%s/%s_%02d.png" % [a[0], a[1], i]); print("%02d %s hp%d foe%d" % [i, key, D.hp, D.mhp]); i += 1
func snap(f: String) -> void:   # зөвхөн зураг авахдаа зурна: хурдан
	RenderingServer.render_loop_enabled = true; await process_frame; await super(f); RenderingServer.render_loop_enabled = false
