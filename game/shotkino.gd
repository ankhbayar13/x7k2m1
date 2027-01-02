# Богино кино (kino.gd): godot --fixed-fps 30 --resolution 1280x720 -s shotkino.gd -- хавтас wake|fire|all [кадр,кадр | -] [секунд бүр хэдэн зураг, анхдагч 1]. Кадрын нэрс kino.gd-д. bad 0 бол зөв
extends "res://shotend.gd"
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = not "none" in a; seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(10); D.peace = 1e9
	for f in D.foes.all: if not f.big: f.on = false; f.wait = 1e9; f.visible = false
	RenderingServer.render_loop_enabled = false; var K: Node3D = D.kino; var W: PackedStringArray = a[2].split(",") if a.size() > 2 and a[2] != "-" else PackedStringArray(); var rate := float(a[3]) if a.size() > 3 else 1.0
	for s in ["wake", "fire"]:
		if not a[1] in [s, "all"]: continue
		ready_(true, s == "fire")
		if s == "wake": var c: Vector2 = D.Field.AVARGA_SPOT; D.road.broken = false; await by(c.x + 2.4, c.y + 1.2); D.road.farewell()
		else: await by(-1.2, -277.0); ok(D.road.gathered, "camp"); await by(-1.5, -288.6); if pic: await shoot("before")
		if s == "fire" and not K.on: await run(D.Field.RIM, .4, 500)
		ok(K.on and K.scene == s, s + " starts"); var n := 0; var last := ""; var q := 0.0; var total := 0.0
		if not W.is_empty(): while K.on and K.line >= 0 and not K.key() in W: K.next()
		while K.on and n < 9000:
			var k: String = K.key(); if k != last: last = k; q = .12
			if not W.is_empty() and not k in W:
				var more := false; for l in K.play.slice(K.line): more = more or l[3] in W
				if not more: break
				K.next(); D.field.dusk = K._dusk() if K.on and s == "fire" else 0.0
			elif pic and K.t >= q and (W.is_empty() or k in W): q += 1.0 / rate; await shoot("%s_%s_%.1f" % [s, k, K.t])
			await wait(1); n += 1
		print(s, " %.1f s" % (n * root.get_process_delta_time()))
		if W.is_empty(): ok(D.coda.on if s == "fire" else not K.on, "then goes on")
	print("bad ", bad); quit()
