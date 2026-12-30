# Тулаан, хэсэлтийн ачааллын хэмжилт: godot --fixed-fps 60 --resolution 420x194 -s shotspeed.gd -- [navch,yast,ervee,mogoi,boss,avarga,walk] [cold]
# Кадр бүрийн хугацаа (us): дундаж, удаан 5 хувь, гацалт; гурвалжин, зурах дуудлага. **Компьютерын хэмжээ, iPhone-ынх биш**: өмнө, хойноо л харьцуулна
extends "res://shotfield.gd"
var N := int(OS.get_environment("FRAMES")) if OS.has_environment("FRAMES") else 500   # тулаан бүрийн кадр
var T := []; var last := 0; var tag := ""; var tri := []; var dc := []; var note := {}; var culls := 0; var eye_ := Vector3.INF
func tick() -> void:
	await process_frame; var n := Time.get_ticks_usec(); if last > 0: T.append(n - last)
	last = n; tri.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)); dc.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	if D and D.field and D.field.seen[0] != eye_: eye_ = D.field.seen[0]; culls += 1   # ургамлын жагсаалт дахин бүрдсэн тоо
	if OS.has_environment("MARK"): printerr("@%s %d" % [tag, T.size()])
func start(n: String) -> void: tag = n; T.clear(); tri.clear(); dc.clear(); last = 0; note.clear(); culls = 0
func report() -> void:
	var a := T.duplicate(); a.sort(); var n := a.size(); if n < 5: return
	var med: int = a[n / 2]; var sum := 0; for x in a: sum += x
	var sp := []; for i in n: if T[i] > maxi(med * 2, med + 8000): sp.append("%d:%dms%s" % [i, T[i] / 1000, note.get(i, "")])
	var q := tri.duplicate(); q.sort(); var w := dc.duplicate(); w.sort()
	print("%-8s n %d  mean %.2f  med %.2f  p95 %.2f  p99 %.2f  max %.2f ms | tris %dk max %dk  draws %d max %d | spikes %d %s" % [tag, n, sum / 1000.0 / n, med / 1000.0, a[int(n * .95)] / 1000.0, a[int(n * .99)] / 1000.0, a[-1] / 1000.0, q[n / 2] / 1000, q[-1] / 1000, w[n / 2], w[-1], sp.size(), " ".join(sp.slice(0, 14))])
	if D and D.field.visible and tag != "load":
		var F: Node3D = D.field; F.seen[0] = Vector3.INF; var t := Time.get_ticks_usec(); F._cull(D.hero.position, D.cam.global_position, D.cam); t = Time.get_ticks_usec() - t; var c := 0; var up := 0
		for v in F.veg: for mm in [v[3], v[4]]: if mm: c += mm.visible_instance_count; up += mm.instance_count
		print("%-8s cull %d/%d frames, %.2f ms each, plants %d (buffer %d)" % [tag, culls, n, t / 1000.0, c, up])
func _initialize() -> void:
	seed(7); var A := OS.get_cmdline_user_args(); var only: PackedStringArray = A[0].split(",") if A.size() > 0 else PackedStringArray(["navch", "yast", "ervee", "mogoi", "boss", "avarga", "walk"])
	start("load"); D = load("res://demo.tscn").instantiate(); root.add_child(D); for i in 45: await tick()
	report(); D.peace = 9999.0; D.munkh.state = "follow"; await wait(30)
	for k in only:
		if k == "walk": await walk(); continue
		var f: Node3D
		for x in D.foes.all: if x.kind == k and (x.guard != "" or x.big) and x.guard != "first": f = x
		f.on = true; f.position = f.home; var p: Vector3 = D.field.solve(f.home + Vector3(0, 0, 1.6 if not f.big else 3.0)); put(p.x, p.z, 180); D.munkh.body.position = D.field.solve(p + Vector3(.7, 0, .5)); D.peace = 9999.0; await wait(70)
		D.hero.armed = true; start(k); f.visible = true
		if f.big: D.mob = f; D.saga.met = true; D.f3.touch(f, false)
		else: D.f3.touch(f, false)
		var i := 0; var hits := 0; var was := ""; var big: bool = f.big
		while i < N:
			i += 1; await tick(); D.hp = 100.0
			var m: Node3D = D.mob if big else D.f3.m
			if m and m.act != was: was = m.act; note[T.size()] = note.get(T.size(), "") + "/" + was
			if D.hero.act_name != "" and not note.has(T.size()): note[T.size()] = "+" + D.hero.act_name
			if i < 80: continue
			if i < N - 140: D.mhp = maxf(D.mhp, 60.0)
			var g: float = D.f3.gap if not big else absf(m.position.x - D.hero.position.x)
			if i % 11 == 0: D.do("hit")
			if i % 173 == 0: D.do("dodge")
			if i % 211 == 0: D.do("jump")
			if i % 290 == 0: D.do("sling")
			D.joy_id = 5; D.joy = (Vector2(0, -1) if not big else Vector2(signf(m.position.x - D.hero.position.x), 0)) if g > 1.3 else (Vector2(0.9, 0) if (i / 90) % 3 == 0 else Vector2.ZERO)
			if not (D.fight or D.f3.on) and i > 200: break
		D.joy_id = -1; D.joy = Vector2.ZERO; report()
		if OS.has_environment("HEAVY"): heavy()
		if D.fight or D.f3.on: D.mhp = 0.0; D.over = 0.01
		for q in 400: if D.fight or D.f3.on or D.trans >= 0.0: await wait(1)
	quit()
func walk() -> void:   # жимээр хойшоо гүйнэ: шинэ газар, ургамал нээгдэнэ
	for s in [["edge", 0.9, -0.7], ["forest", 0.4, -56.0], ["gorge", 0.0, -128.0], ["land", 0.0, -204.0]]:
		put(s[1], s[2], 180); await wait(60); start(s[0]); D.joy_id = 5
		for i in N / 2: await tick(); D.joy = Vector2(sin(i * .02) * .5, -1.0).normalized()
		D.joy_id = -1; D.joy = Vector2.ZERO; report(); if OS.has_environment("HEAVY"): heavy()
func tris_of(m: Mesh) -> int:
	if m == null: return 0
	var n := 0
	for i in m.get_surface_count(): var A := m.surface_get_arrays(i); var I: Variant = A[Mesh.ARRAY_INDEX]; n += (I.size() if I != null and I.size() > 0 else A[Mesh.ARRAY_VERTEX].size()) / 3
	return n
func heavy() -> void:   # харагдаж буй зүйлсээс хамгийн олон гурвалжинтай нь
	var g := {}; var c := {}
	for n in root.find_children("*", "GeometryInstance3D", true, false):
		if not n.is_visible_in_tree() or n.layers == 0: continue
		var t := 0; var name := str(D.get_path_to(n)).split("/")[0]; if n.get_script(): pass
		var top: Node = n
		while top.get_parent() != D and top.get_parent() != D.field and top.get_parent() != D.foes and top.get_parent() != null: top = top.get_parent()
		var sc: Script = top.get_script(); name = (sc.resource_path.get_file() if sc else str(top.get_class()))
		if n is MeshInstance3D: t = tris_of(n.mesh); name += "" if top != n or top.get_parent() != D.field else ":soil"
		elif n is MultiMeshInstance3D and n.multimesh: t = tris_of(n.multimesh.mesh) * maxi(0, n.multimesh.visible_instance_count if n.multimesh.visible_instance_count >= 0 else n.multimesh.instance_count)
		for v in D.field.veg: if n is MultiMeshInstance3D and (n.multimesh == v[3] or n.multimesh == v[4]): name = v[0] + ("_lo" if n.multimesh == v[4] else "")
		g[name] = g.get(name, 0) + t; c[name] = c.get(name, 0) + 1
	var k := g.keys(); k.sort_custom(func(a, b): return g[a] > g[b]); var o := []
	for x in k.slice(0, 22): o.append("%s %.1fk/%d" % [x, g[x] / 1000.0, c[x]])
	print(tag, " heavy: ", ", ".join(o))
