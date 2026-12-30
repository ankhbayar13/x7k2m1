# Урт цагаан мангас, эхнээс нь дуустал: godot --fixed-fps 60 --resolution 1266x585 -s shotboss.gd -- хавтас win|lose|naive|skip|scene [none] (зураггүй бол --headless)
# scene: зөвхөн эхний үзэгдэл, мод; skip: «Алгасах» дарна; win: сануулгыг дагана; naive: зөвхөн цохино; lose: зогсоно. SEED, HP=.7 (эхлэх амь), TREE=0 (модноос бултахгүй), CUT=1 (сонголтод дахин цохих), EVERY=n (n кадр тутам зураг), ALONE=1 (Мөнхгүй), FROM=тулааны сек
extends "res://shotfield.gd"
var a: PackedStringArray; var pic := false; var bad := 0; var i := 0; var seen := {}
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(key: String) -> void:
	if not pic: return
	RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/b%03d_%s.png" % [a[0], i, key]); RenderingServer.render_loop_enabled = false; i += 1
func press(b: String) -> void:
	var p: Vector2 = D.f3.buttons()[b][0]; if OS.has_environment("DBG"): print(b, " ", p, " ", D.size, " st ", D.f3.state, " over ", D.over, " allow ", D.zaa.allow(b), " busy ", D.hero.busy(), " ", D.hero.act_name)
	tap(1, p, true); await wait(1); tap(1, p, false)
func go(w: Vector3) -> void: D.joy = Vector2(w.dot(D.f3.right()), -w.dot(D.f3.ahead())).normalized() if w.length() > 0.05 else Vector2.ZERO
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); var how := a[1]; pic = a.size() < 3; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 4); D = load("res://demo.tscn").instantiate(); root.add_child(D); if not pic: root.size = Vector2i(1688, 780)
	await wait(6)
	if not pic: root.size = Vector2i(1690, 780); await wait(4)
	gear()
	var P: Script = D.Field; D.ehlel.fought = true; D.ehlel.won = D.ehlel.GUARDS.map(func(g): return g.id); D.ehlel._sync(); D.zaa.all_()
	RenderingServer.render_loop_enabled = false; D.peace = 0.0; for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	var M: Node3D = D.foes.all[-2]; var T: Node3D = D.f3; var B: Node3D = T.B; var S: Node3D = D.saga; if not OS.has_environment("ALONE"): D.munkh.state = "follow"
	put(0.3, P.BOSS_SPOT.y + 7.0, 180); D.munkh.body.position = D.field.solve(Vector3(-0.4, 0, P.BOSS_SPOT.y + 7.8)); D.munkh.trail = []; await wait(60); await shoot("roam"); var n := 0
	while not S.on and not T.on and n < 500: D.joy = Vector2(0, -1); await wait(1); n += 1
	D.joy = Vector2.ZERO; print("met after ", n)
	if not OS.has_environment("ALONE"):
		ok(S.on and S.name_ == "giant", "scene starts"); n = 0
		if how == "skip": await wait(30); S.tap(D.munkh.skip_box().get_center()); await wait(1)
		var tt := 0
		while S.on and n < 4000:
			await wait(1); n += 1; if not S.on: break
			if S.full and S.t > 1.2: S.tap(D.size / 2)
			if pic: var ky := "%d_%s_%d" % [S.line, S.L()[6], int(S.t / 0.4)]; if not seen.has(ky): seen[ky] = 1; await shoot("s" + ky)
			tt += 1
		ok(T.on and not D.fight, "fight on the map after %.1f s" % (tt / 60.0))
	ok(T.m == M and T.R > 5.0 and not D.save.free_(), "boss fight from behind")
	var hits := {}; var acts := {}; var hp0: float = D.hp; n = 0; var fur := 0.0; var out := 0.0; var trees := 0; var had := false; var tris := 0; var draws := 0; var perf := 0; var big := 0; var off := 0; var low_ := 0.0; var stoned := []; var every := int(OS.get_environment("EVERY")) if OS.has_environment("EVERY") else 0; var from := float(OS.get_environment("FROM")) if OS.has_environment("FROM") else 0.0
	if OS.has_environment("HP"): D.mhp *= float(OS.get_environment("HP"))
	while T.on and not D.flee.on and n < 60 * 200:
		n += 1; await wait(1); if not T.on or D.flee.on: break
		var m: Node3D = T.m; var to: Vector3 = T.to; var gap: float = T.gap; var h: Node3D = D.hero; if m.t < 0.02: acts[m.act] = acts.get(m.act, 0) + 1
		if D.hp < hp0: hits[m.act] = hits.get(m.act, 0) + 1
		if T.dodged < 0.02: perf += 1
		hp0 = D.hp; fur = maxf(fur, Vector2(h.position.x - T.mid.x, h.position.z - T.mid.z).length()); out = maxf(out, Vector2(m.position.x - T.mid.x, m.position.z - T.mid.z).length())
		if B.flying() and not had: trees += 1
		had = B.flying()
		if T.state == "fight" and B.fell.is_empty() and not B.hidden and D.over <= 0.0: big += 1; var s: Vector2 = D.at(m.position + Vector3(0, 1.2, 0)); if D.cam.is_position_behind(m.position) or not Rect2(Vector2.ZERO, D.size).has_point(s): off += 1
		var tip: Vector3 = m.pt("club", Vector3(0, -.58, 0)); low_ = minf(low_, tip.y - P.height(tip.x, tip.z))
		go(Vector3.ZERO)
		if T.state == "fight" and D.over <= 0.0:
			if B.flying():
				if B.fell.real > 0.5 and not B.fell.won and OS.get_environment("TREE") != "0" and how != "lose": await press("dodge")
			elif stoned.size() > 0 and stoned[-1][2] == 0:   # чулуу нисэж байна: онож ухаан балартах ёстой
				stoned[-1][1] += 1; if m.act == "stun" or T.sling.left == stoned[-1][3] or stoned[-1][1] > 70: stoned[-1][2] = 1 if m.act == "stun" else 2
			elif OS.has_environment("SLING") and m.act.begins_with("wind") and m.t > 0.1 and T.sling.left > 0 and T.sling.cool <= 0.0 and not T.sling.busy(): stoned.append([m.act, 0, 0, T.sling.left]); await press("sling")
			elif how in ["win", "skip"]:
				var k: float = D.foes.DATA.boss.haste[B.stage]; var W: Array = D.foes.DATA.boss.wind; var P2: Vector2 = B._rel(); var free: bool = not h.busy() or h.act_t > 0.24
				match m.act:
					"wind_slam": if m.t > W[0] * k - 0.10: go(m.global_basis.x * signf(P2.x if P2.x != 0.0 else 1.0) * -1.0); await wait(1); await press("dodge")
					"wind_low": if m.t > W[1] * k - 0.16 and h.lift < 0.02: await press("jump")
					"wind_high": if m.t > W[2] * k - 0.25: await press("duck")
					"wind_jump": if m.t > 0.25: go(to * -1.0 if gap < 4.0 else to.cross(Vector3.UP))
					"jump": if m.t > 0.5 and h.lift < 0.02 and Vector2(h.position.x - B.goal.x, h.position.z - B.goal.z).length() > 1.4: await press("jump")
					"wind_stomp": if m.t > 0.62: await press("jump")
					"slam", "low", "high", "stomp", "roar", "wind_tree", "tree": pass
					_:
						if B.waves.any(func(w): return absf(w.r - Vector2(h.position.x - w.c.x, h.position.z - w.c.z).length()) < 0.75 and not w.hit) and h.lift < 0.02: await press("jump")
						elif B.hidden: pass
						elif gap > 1.5: go(to)
						elif free: await press("hit")
			elif how == "naive":
				if gap > 1.5: go(to)
				elif not h.busy() or h.act_t > 0.24: await press("hit")
		if pic:
			if every > 0:
				if n % every == 0 and n / 60.0 >= from: await shoot("f%04d_%s_%s" % [n, m.act, D.hero.act_name])
			else:
				var ph := "fly%d" % int(B.fell.real / 0.3) if B.flying() else ("lie%d" % int(B.fell.t / 0.4) if not B.fell.is_empty() else ("over%d" % int(D.over / 0.35) if D.over > 0.0 else "%s%d%s" % [m.act, int(minf(m.t, 1.4) / 0.35), "_hid" if B.hidden else ""])); ph += "_%d" % B.stage
				if not seen.has(ph): seen[ph] = 1; await shoot(ph)
			tris = maxi(tris, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); draws = maxi(draws, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		if how == "scene" and trees > 0 and B.fell.is_empty() and n > 300: print("bad ", bad); quit(); return
	print("%s: %.1f s, hp %d, foe %d, hits %s, trees %d, perfect %d, acts %s, tris %d, draws %d, club below ground %.2f" % [how, n / 60.0, D.hp, D.mhp, hits, trees, perf, acts, tris, draws, low_])
	ok(fur < T.R and out < T.R, "inside the ring: hero %.2f, boss %.2f of %.1f" % [fur, out, B.R]); ok(off < big * 0.05, "boss off the screen %d of %d" % [off, big]); ok(low_ > -0.30, "club stays above the ground"); ok(trees >= 1, "tree flew")
	if how in ["win", "skip"]:
		ok(D.flee.on and D.mhp <= 0.0 and trees == 2, "won, he kneels"); n = 0; var last := ""
		while D.flee.on and n < 5000:
			await wait(1); n += 1; if not D.flee.on: break
			if n == 300 and OS.has_environment("DBG"): print("flee ", D.flee.line, " ", D.flee.t, " ", D.flee.full, " ", D.flee.said(), " ", D.menu.on, D.bag.open, " ", D.hero.position, D.mob.position)
			var ky := "z%s_%d" % [D.flee.at_(), int(D.flee.t / 0.6)]; if pic and not seen.has(ky) and D.flee.t < 3.0: seen[ky] = 1; await shoot(ky)
			if D.flee.asks():
				if D.flee.t > 0.4: D.flee.tap(D.flee.choice_box(1 if OS.has_environment("CUT") else 0).get_center())
			elif D.flee.full and D.flee.t > 1.0: D.flee.tap(D.size / 2)
			last = D.flee.at_() if D.flee.on else last
		ok(last == "doubt", "talk ends with " + last); await wait(90); ok(not T.on and not M.on and D.quest.won.get("boss", false) and D.hero.visible and D.field.visible, "back in the gorge, boss gone"); await shoot("after"); var p0: Vector3 = D.hero.position; D.joy = Vector2(0, 1); await wait(80); ok(D.hero.position.distance_to(p0) > 0.5, "walks on"); await shoot("after2")
	elif how in ["lose", "naive"] and D.hp <= 0.0:
		await wait(100); ok(not T.on and M.on and D.field.visible, "back, boss still there"); await shoot("lost"); D.peace = 0.0; ok(B.wood.all(func(w): return w.n.visible or not w.on), "trees kept")
	if OS.has_environment("SLING"): print("stones ", stoned); ok(stoned.size() > 0 and stoned.all(func(q): return q[2] == 1 or q[0] == "wind_tree" and q[2] == 2), "stones stun him")
	print("bad ", bad); quit()
