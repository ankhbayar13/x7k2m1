# Яриа бүрд дүрүүд зогсож байгаа эсэх: мөр бүрийг бүтэн хэлүүлж, байрандаа хүрсний дараа хөдөлгөөн үлдсэн эсэхийг хэмжинэ. godot --headless --fixed-fps 60 -s shotzogs.gd -- хавтас [pic]   ("bad 0" бол зөв)
extends "res://shotfield.gd"
var bad := 0; var pic := false; var o := ""
func ok(c: bool, s: String) -> void: print("  ok  " if c else "  BAD ", s); if not c: bad += 1
func mates(p: Vector2, y: float) -> void: put(p.x, p.y, y); D.munkh.state = "follow"; D.munkh.body.position = D.field.solve(Vector3(p.x + .9, 0, p.y + 1.2)); D.munkh.trail = [D.hero.position]; D.munkh.body.visible = true; D.munkh.body.duck = 0.0; await wait(20)
func people() -> Dictionary: return {"Жангар": D.hero, "Мөнх": D.munkh.body, "Хонгор": D.hongor.body, "Алтанцээж": D.tseej.body, "хүн0": D.hongor.folk[0], "хүн1": D.hongor.folk[1]}
func watch(P: Node, name_: String, talks: Callable, tap_: Callable) -> void:   # мөр бүрийг 3.4 сек (эхнийхийг 5) үзээд хурд, байрлалыг шалгана
	var i := 0
	while P.on and i < 30:
		if not talks.call(): await wait(6); if not talks.call(): return
		await wait(300 if i == 0 else 200); if not P.on: break
		if not talks.call(): continue
		var was := {}; var B := people()
		for n in B: was[n] = B[n].position
		await wait(12); if not P.on or not talks.call(): break
		for n in B: if B[n].visible and (absf(B[n].vel) > .05 or B[n].position.distance_to(was[n]) > .02): ok(false, "%s %d: %s хөдөлж байна (хурд %.2f, шилжсэн %.2f)" % [name_, i, n, B[n].vel, B[n].position.distance_to(was[n])])
		if pic: await snap("%s/z_%s%d.png" % [o, name_, i])
		tap_.call(); tap_.call(); i += 1; await wait(4)
	ok(true, "%s: %d мөр" % [name_, i])
func _initialize() -> void:
	o = OS.get_cmdline_user_args()[0]; pic = "pic" in OS.get_cmdline_user_args(); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.peace = 9999.0; var F: Script = D.Field; for f in D.foes.all: f.on = false; f.wait = 1e9; f.visible = false
	D.ehlel.fought = true; put(F.MUNKH_SPOT.x - 1.0, F.MUNKH_SPOT.y, 90); await wait(60); var i := 0
	while D.munkh.talking() and i < 40:
		await wait(170 if i else 260); if D.munkh.talking(): for n in [D.hero, D.munkh.body]: if absf(n.vel) > .05: ok(false, "Мөнхтэй танилцах %d: хөдөлж байна %.2f" % [i, n.vel])
		D.munkh.tap(Vector2.ZERO); D.munkh.tap(Vector2.ZERO); i += 1
	ok(i > 5, "Мөнхтэй танилцах: %d" % i)
	for S in [["mark", F.MARK + Vector2(.2, 1.7), D.signs], ["seat", F.SEAT + Vector2(1.4, .6), D.signs], ["fork", D.davaa.WHERE + Vector2(-.6, 1.2), D.davaa]]:
		await mates(S[1], 180); await wait(20); if not S[2].on: S[2].begin(S[0], S[2].PLAY[S[0]] if "PLAY" in S[2] else S[2].TALK)
		await watch(S[2], S[0], S[2].talking, func(): S[2].tap(Vector2.ZERO))
	await mates(F.SEER_J + Vector2(0, .3), 180); var T: Node3D = D.tseej; await wait(60); ok(T.on, "Алтанцээж"); await watch(T, "tseej", T.talking, func(): if T.on and T.talking(): T.next())
	i = 0; while T.on and T.state == "puzzle" and i < 99: T.rotate_by(T.goal(T.step_) - T.ang[T.step_]); await wait(3); i += 1
	await wait(260); ok(T.state == "last", "хаалганы дэргэд: " + T.state); await watch(T, "last", T.talking, func(): if T.on and T.talking(): T.next()); if T.on: T.tap(Vector2.ZERO)
	await wait(120); if T.on: T.tap(Vector2.ZERO)
	await wait(30); var G: Node3D = D.ard; D.hongor.freed = true; D.hongor.state = "wait"
	for q in ["meet", "after"]: await mates(F.HOLD + Vector2(-.6, 2.4), 180); G.begin(q, G.lines(q)); await watch(G, q, G.talking, func(): G.tap(Vector2.ZERO)); G.on = false; await wait(10)
	if pic: await snap(o + "/z_end.png")
	print("bad ", bad); quit()
