extends RefCounted
# --monkey-like check, run by --walk : moves a building and prints where its people stand before and after
static func go(m) -> void:
	var w = m.world; var D = w.day; await m.get_tree().process_frame
	var P := {}; for e in w.ents: if e.d.kind == "person": P[e.i] = range(0, D.n, 1).map(func(i): return D.xy(e.i, i))
	var t := Time.get_ticks_usec(); w.put_b("modcex", Vector2(560, 700)); w.put_b("esgii", Vector2(200, 1150)); print("put us ", Time.get_ticks_usec() - t); var mx := 0
	for i in 60: await m.get_tree().process_frame; t = Time.get_ticks_usec()
	for e in w.ents:
		if e.d.kind != "person": continue
		var a := D.alt.has(e.i) as bool; var far := 0.0; var jump := 0.0; var near := 0
		for i in D.n:
			var p: Vector2 = D.xy(e.i, i); far = maxf(far, p.distance_to(P[e.i][i])); if i: jump = maxf(jump, p.distance_to(D.xy(e.i, i - 1)))
			var f := p + Vector2(e.cx, e.eh); if f.distance_to(Vector2(578, 712)) < 70 or f.distance_to(Vector2(220, 1165)) < 70: near += 1
		print(e.d.role, " new way ", a, " farthest from old ", roundi(far), " biggest step ", snappedf(jump, 0.01), " samples near a new place ", near, "/", D.n, " walking ", (range(D.n).filter(func(i): return D.src(e.i, i) != i).size() if a else 0))
	m.get_tree().quit()
