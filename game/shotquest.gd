# Даалгаврын мөр, зам заагч: godot --headless --fixed-fps 60 -s shotquest.gd -- хавтас order|skip|arrow|view [none]. bad 0 бол зөв
# order: эхнээс дуустал зөвхөн сумыг дагаж гүйнэ; skip: боссоо түрүүлж ялна; arrow: бүх зүгт заах, товч дээр гарахгүй; view: янз бүрийн дэлгэц
extends "res://shotfield.gd"
var bad := 0; var pic := false; var o := ""; var i := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func shoot(n: String) -> void: if pic: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/q%02d_%s.png" % [o, i, n]); RenderingServer.render_loop_enabled = false; i += 1
func now() -> String: return D.quest.goal().get("id", "end")
func talk(n := 6000) -> void:   # яриа, үзэгдлийг дуустал дарна
	while quick_ and n > 0 and (D.munkh.talking() or D.saga.on or D.flee.on or D.hongor.on or busy()):
		var S: Node = D.munkh if D.munkh.talking() else D.saga if D.saga.on else D.hongor if D.hongor.on else D.flee if D.flee.on else busy(); n -= 100
		if S == D.coda: await rush(S, func(): return S.L()[2] == "card"); await wait(330); await tap(1, S.button().get_center(), true); await wait(2); tap(1, S.button().get_center(), false); await wait(4); continue
		await rush_to(S, func(): return S.get("scene") == "page"); if not S.on: continue
		if _asks(S): D.gap = 9.0; S.tap(S.choice_box(0).get_center()); await wait(2)
		elif S.get("scene") == "page": S.tap(D.size / 2); await wait(2)
	while n > 0 and (D.munkh.talking() or D.saga.on or D.flee.on or D.hongor.on or busy()):
		n -= 1; await wait(1); if n % 20: continue
		D.gap = 9.0
		if D.munkh.talking(): D.munkh.tap(Vector2.ZERO)
		elif D.saga.on: D.saga.tap(Vector2.ZERO)
		elif D.hongor.on: D.hongor.tap(Vector2.ZERO)
		elif busy() and not D.coda.on and busy().talking() and busy().play[busy().line].size() > 4 and busy().full: busy().tap(busy().choice_box(0).get_center())
		elif busy(): busy().tap(D.coda.button().get_center() if D.coda.on else D.size / 2)
		else: D.flee.tap(D.flee.choice_box(0).get_center() if D.flee.asks() else Vector2.ZERO)
func busy() -> Node:
	for s in D.plays: if s.on: return s
	return null
func win() -> void:   # тулааныг хурдан ялна
	var n := 0; while D.trans >= 0.0 and n < 200: await wait(1); n += 1
	ok((D.fight or D.f3.on) and not D.quest.visible, "hidden in the fight with " + D.mob.kind); n = 0
	while (D.fight or D.f3.on) and n < 4000:
		n += 1; await wait(1); await talk()
		if D.mob.kind == "avarga" and D.mhp > 0.0 and n > 30: D.f3.B4._stage(2); D.foes.avarga().knots = 0; D.foes.avarga().broken = true; D.mhp = 0.0; D.over = 0.01; D.f3.B4.fall()
		elif D.mhp > 0.0 and D.f3.on:
			if D.f3.state == "fight": D.f3._hurt(9999, 0.0, "smash")
		elif D.mhp > 0.0: D._hurt_mob(9999, 1.0)
	await talk(); n = 0; while D.trans >= 0.0 and n < 200: await wait(1); n += 1
	await talk()
func chase(id: String, most: int) -> float:   # зөвхөн сум, тэмдгийг дагана
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var n := 0; var Q: Control = D.quest; tap(0, j, true); var stood := 0; var shown := false
	var near: float = STOP.get(id, 0.0)
	while now() == id and n < most and not D.road.on and not D.kino.on and not D.coda.on and not D.hongor.on and not D.ard.on and D.hero.position.distance_to(Q.goal().at.call()) > near and not D.munkh.talking() and not D.saga.on and not D.tseej.on and D.trans < 0.0:
		if busy(): tap(0, j, false); await talk(); tap(0, j, true)   # замд тааралдах жижиг үзэгдэл
		if D.using() == D.davaa and D.quest.crosses(): D.do("use"); continue
		var c: Vector2 = D.at(D.hero.position + Vector3(0, 0.5, 0)); var w := Vector2.ZERO
		if Q.mark != Vector2.INF: var g: Vector3 = Q.goal().at.call() - D.hero.position; w = Vector2(g.x, g.z)
		elif Q.pin != Vector2.INF: w = Vector2(Q.dir.x, Q.dir.y / sin(deg_to_rad(D.tilt)))   # налуу камераас газрын зүг рүү
		drag(0, j + w.normalized() * 58 * k); var p: Vector3 = D.hero.position; await wait(1); n += 1; if D.hero.position.distance_to(p) < 0.004: stood += 1
		if Q.mark != Vector2.INF and not shown: shown = true; await shoot("mark_" + id)
		if n == 90: await shoot("way_" + id)
	tap(0, j, false); D.joy = Vector2.ZERO; ok(n < most, "followed the arrow to %s in %.1f s, stood %d frames, at %s" % [id, n / 60.0, stood, D.hero.position.snapped(Vector3.ONE * 0.1)]); return n / 60.0
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a; if not pic: root.size = Vector2i(1688, 780)
	seed(4); var t0 := Time.get_ticks_msec(); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12)
	if not pic: root.size = Vector2i(1690, 780); await wait(4)
	D.peace = 1e9; RenderingServer.render_loop_enabled = false; var Q: Control = D.quest; await wait(30)
	var us := Time.get_ticks_usec(); for x in 20: Q.route(D.hero.position, D.foes.avarga().home)
	print("route us ", (Time.get_ticks_usec() - us) / 20); us = Time.get_ticks_usec(); Q._grid(); print("grid us ", Time.get_ticks_usec() - us); us = Time.get_ticks_usec(); for x in 200: Q._process(0.0)
	print("frame us ", (Time.get_ticks_usec() - us) / 200)
	ok(D.size.x > 1000 and now() == "munkh" and Q.line() == "Нуугдсан хүүтэй ярь" and Q.visible, "starts with Munkh"); await shoot("start")
	call(a[1]) if a[1] != "order" else null
	if a[1] == "order": await order()
	else: await done
	print("bad ", bad + poor); quit()
func riddle() -> void:   # Алтанцээжийн яриа, оньсогыг хурдан дуусгана (жинхэнэ шалгалт нь shottseejplay.gd)
	var S: Node3D = D.tseej; var n := 0
	while S.on and n < 6000:
		n += 1; await wait(1); if n % 20: continue
		if S.state == "puzzle": S.rotate_by(S.goal(S.step_) - S.ang[S.step_])
		elif S.talking() and S.L()[0] == "ask" and S.full: D.gap = 9.0; S.tap(S.answer_box(S.RIGHT).get_center())
		else: S.tap(Vector2.ZERO)
signal done
func order() -> void:
	var Q: Control = D.quest; await chase("munkh", 1500); ok(D.munkh.talking(), "met Munkh"); await wait(2); ok(not Q.visible, "hidden in the talk"); await talk(); await wait(10); ok(Q.said == "Нуугдсан хүүтэй ярь" and Q.line() == "Нуугдсан хүүтэй ярь", "tick on the old one"); await wait(40); await shoot("tick"); await wait(50); await shoot("new"); await wait(60)
	ok(now() == "boss" and Q.line() == "Урт цагаан мангасыг ял", "next: " + Q.line()); D.bag.show_panel(true); await wait(2); ok(not Q.visible, "hidden with the bag open"); D.bag.show_panel(false); await wait(2); ok(Q.visible, "back after the bag")
	D.munkh.trail = []; D.foes.all.filter(func(f): f.keen = true; return false); D.peace = 0.0; for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	await chase("boss", 12000); await talk(); await win(); await wait(120); ok(now() == "net", "after the boss: " + now()); await rescue(); put(0.6, D.Field.BOSS_SPOT.y + 8.4, 0); await wait(60 * 42); ok(not D.foes.all[-2].on and now() == "tseej", "boss stays away: " + now())
	D.foes.all[-2].on = false; D.foes.all[-2].wait = 1e9
	ok(now() == "tseej" and Q.line() == "Алтанцээжтэй уулз", "next: " + Q.line()); await chase("tseej", 6000); ok(D.tseej.on and not Q.visible, "met Altantseej, hidden in the talk"); await riddle(); ok(D.tseej.done, "riddle solved"); await wait(10); ok(Q.said == "Алтанцээжтэй уулз", "ticked"); await wait(200)
	await chase("avarga", 9000); await talk(); await win(); await wait(30); ok(now() == "stone" and Q.said == "Ойн аваргыг ол", "last one ticked"); await wait(100); ok(Q.line() == "Нээгдсэн замаар яв", Q.line()); await smash(); await wait(200)
	ok(now() == "rim" and Q.line() == "Ойн зах руу гар", Q.line()); await chase("rim", 6000); ok(D.kino.on and D.kino.scene == "fire", "they wait by the fire"); await talk(12000); await wait(20); ok(D.road.ended and now() == "end" and D.field.visible, "chapter over"); await wait(100); ok(Q.line() == "Нэгдүгээр бүлэг төгслөө", "all done line"); await shoot("end"); await wait(420); ok(Q.line() == "", "then nothing")
func smash() -> void:   # том чулуу: сумыг дагаж очоход үндэс өргөнө
	var n := 0; while D.hero.position.distance_to(D.quest.goal().at.call()) > 2.4 and n < 12 and not D.road.on: await chase_to("stone", 2.3); n += 1
	await wait(460); ok(D.road.broken and not D.road.on, "stone is aside")
func chase_to(id: String, d: float) -> void: STOP[id] = d; await chase(id, 1200)
var STOP := {"net": 2.0, "root": 0.9}
func rescue() -> void:   # тор, Хонгор, хүмүүс: эхний хэсгийг сумаар, цаашхыг хурдан
	var G: Node3D = D.hongor; await chase("net", 1200); await swing(func(): return not G.freed); await talk(); await wait(200); ok(now() == "hongor", "then " + now()); await chase("hongor", 1500); ok(D.ard.on and D.ard.scene == "meet", "met Hongor"); await wait(2); ok(not D.quest.visible, "hidden in the talk"); await talk(); await wait(10); ok(now() == "ard", "then " + now()); await quick_hongor(); ok(G.saved(), "Hongor saved"); await wait(400); ok(G.gone and now() == "tseej", "then " + now())
func swing(go: Callable) -> void:
	var n := 0; while go.call() and n < 12 and not D.hongor.on: var w: Vector3 = D.quest.goal().at.call() - D.hero.position; D.yaw = rad_to_deg(atan2(w.x, w.z)); await wait(12); D.do("hit"); await wait(24); n += 1
	ok(not go.call(), "cut in %d" % n)
func skip() -> void:
	var Q: Control = D.quest; D.signs.seen = {"mark": true, "seat": true, "page": true}
	var home: Vector3 = D.munkh.body.position; D.munkh.state = "follow"; await wait(3); ok(now() == "boss" and Q.said == "Нуугдсан хүүтэй ярь", "the boss after Munkh: " + now()); await wait(100); ok(Q.pin != Vector2.INF or Q.mark != Vector2.INF, "arrow"); D.munkh.state = "hide"; D.munkh.body.position = home; await wait(3); ok(now() == "munkh", "back to " + now())
	Q.won["boss"] = true; await wait(10); ok(now() == "munkh", "boss first: still Munkh"); D.munkh.state = "follow"; await wait(3); ok(now() == "net", "then the boss is skipped: " + now()); D.hongor.freed = true; await wait(3); ok(now() == "hongor", "then Hongor: " + now()); D.hongor.state = "escort"; await wait(3); ok(now() == "ard", "then the people: " + now()); D.hongor.state = "back"; await wait(3); ok(now() == "am", "then back: " + now()); D.hongor.state = "saved"; D.hongor.gone = true; await wait(3); ok(now() == "tseej", "then " + now()); D.tseej.state = "puzzle"; await wait(3); ok(now() == "door" and Q.said == "Алтанцээжтэй уулз", "left the riddle: " + Q.goal().say); D.tseej.state = "done"; D.tseej.done = true; await wait(3); ok(now() == "avarga" and Q.said == "Сүүдрийн хаалгыг нээ", "then " + now()); await wait(200); ok(Q.line() == "Ойн аваргыг ол", Q.line())
	put(-5.0, -103.0, 0); D.hero.position.y = D.Field.WALL[1].top; await wait(40); ok(Q.path.size() > 20 and Q.pin != Vector2.INF, "works on the cliff top, %d steps" % (Q.left / Q.STEP)); await shoot("cliff"); done.emit()
func arrow() -> void:
	var Q: Control = D.quest; var F: Dictionary = {"p": Vector3.ZERO}; Q.LIST[1].has = func(): return false; Q.LIST[0].at = func(): return F.p; D.munkh.state = "off"
	for z in [[1688, 780], [2532, 1170], [1500, 800], [1200, 900], [780, 1688]]:
		root.size = Vector2i(z[0], z[1]); await wait(4); put(0.5, -22.5, 0); await wait(30); var k: float = D.u(); var worst := 0.0; var close := INF; var hits := 0
		for n in 24:
			var w := Vector2.from_angle(n * TAU / 24); F.p = D.hero.position + Vector3(w.x, 0, w.y) * 9.0; Q.path = PackedVector2Array([Vector2(D.hero.position.x, D.hero.position.z), Vector2(F.p.x, F.p.z)]); Q.from = D.hero.position; Q.wait = 1e9; await wait(70)
			if Q.pin == Vector2.INF: hits += 1; print("none ", n); continue
			var c: Vector2 = D.at(D.hero.position + Vector3(0, 0.5, 0)); var e: Vector2 = (D.at(D.hero.position + Vector3(w.x, 1.0, w.y) * 0.5) - c); worst = maxf(worst, absf(rad_to_deg(e.angle_to(Q.dir)))); close = minf(close, Q.pin.distance_to(c) / k)
			for b in D.buttons(): if Q.pin.distance_to(D.buttons()[b][0]) < D.buttons()[b][1] + 20 * k: hits += 1; print("on ", b, " dir ", n)
			if Q.line_box().grow(20 * k).has_point(Q.pin) or not Rect2(Vector2.ZERO, D.size).grow(-38 * k).has_point(Q.pin): hits += 1; print("box/edge ", n, Q.pin / k)
			if z[0] == 1688 and n % 6 == 3: await shoot("arrow%d" % n)
		var r: Rect2 = Q.line_box(); var bars: Rect2 = D.bar("tilt"); ok(worst < 6.0 and hits == 0, "%dx%d: worst angle %.1f, nearest %.0f, clashes %d" % [z[0], z[1], worst, close, hits]); ok(Q.LIST.all(func(q): Q.LIST[0].say = q.say; var x: Rect2 = Q.line_box(); return not x.intersects(bars.grow_individual(22 * k, 34 * k, 0, 16 * k)) and x.end.x < D.size.x), "every line clear of the sliders %s" % (r.size / k)); Q.LIST[0].say = "Нуугдсан хүүтэй ярь"
	done.emit()
