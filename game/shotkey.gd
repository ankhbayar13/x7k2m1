# Бүлгийн төгсгөлийг зөвхөн гараар (жинхэнэ товчлуур) явуулна: shotkey.gd -- /tmp chain|coda|edge|save none, CUT=0..2 сонголт. PC release файлд: export_presets-ийн exclude-ээс shot*-ийг түр аваад --export-pack, дараа нь linux_release --main-pack .. -s res://shotkey.gd. bad 0 бол зөв
extends "res://shotend.gd"
func key(c: int, down := true) -> void: var e := InputEventKey.new(); e.keycode = c; e.physical_keycode = c; e.pressed = down; Input.parse_input_event(e)
func touch(_p: Vector2) -> void: key(KEY_ENTER); await wait(2); key(KEY_ENTER, false); await wait(2)
func run(to: Vector2, rr := 0.35, most := 900) -> int:
	var n := 0; var P: PackedVector2Array = D.quest.route(D.hero.position, Vector3(to.x, 0, to.y)); var held := {}
	while Vector2(D.hero.position.x, D.hero.position.z).distance_to(to) > rr and n < most and not D.signs.on and not D.road.on:
		var h := Vector2(D.hero.position.x, D.hero.position.z)
		while P.size() > 1 and h.distance_to(P[0]) < 0.5: P = P.slice(1)
		var v: Vector2 = (P[0] if P.size() > 1 else to) - h; v = v.normalized(); var want := {KEY_D: v.x > .38, KEY_A: v.x < -.38, KEY_S: v.y > .38, KEY_W: v.y < -.38}
		for c in want: if want[c] != held.get(c, false): key(c, want[c]); held[c] = want[c]
		await wait(1); n += 1
	for c in held: if held[c]: key(c, false)
	await wait(3); return n
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(8); await wait(1); D.peace = 1e9
	for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	key(KEY_D); await wait(2); key(KEY_D, false); await wait(2); ok(D.pad.keys, "keyboard mode")
	for t in a.slice(1): if has_method("t_" + t): print("-- ", t); await call("t_" + t); ok(D.pad.keys, "still keyboard mode")
	print("release ", not OS.is_debug_build(), " bad ", bad); quit()
func t_chain() -> void:   # уулзалт -> хаалга -> эзэн -> бичиг -> чөлөөтэй, нэг дор
	ready_(true, true); D.flee.spared = [-1, 0, 1][int(OS.get_environment("CUT"))]; await by(-1.5, -287.5); await run(D.Field.RIM, .4, 500); ok(D.road.on and D.road.scene == "edge", "edge"); await watch(D.road, "edge"); ok(D.road.scene == "go", "go"); var n := 0
	while D.road.on and n < 900: await wait(1); n += 1
	ok(D.coda.on, "coda"); var C: Node3D = D.coda; n = 0
	while C.on and n < 5000:
		await wait(1); n += 1; if not C.on: break
		if C.full and C.t > 1.5 and C.L()[1] != "" or C.L()[2] == "card" and C.card > 6.6: await touch(D.size * .5)
	ok(not C.on and D.road.ended and D.field.visible, "back"); await run(Vector2(-3.2, -284.6), .5, 600); ok(D.hero.position.z > -287.0 and not D.road.on, "free %s" % D.hero.position)
