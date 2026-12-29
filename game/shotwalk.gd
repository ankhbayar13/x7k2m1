# Ойн талбайг зураггүй шалгах: godot --headless --fixed-fps 60 -s shotwalk.gd -- way|flood|quest
# 1-2 цэгийн завсар (0.2 м) хүрэхгүй байж болно: дотор нь зогсох зайгүй
# way: замуудаар joystick-ээр гүйлгэнэ. flood: бүх чөлөөт цэгт хүрч болох, гацах нүх байгаа эсэх, санамсаргүй гүйлт. quest: авирах, түлхүүр, авдар
extends "res://shotfield.gd"
const WAY := {"main": [[.9, -.7], [2.6, -5], [1, -9.5], [-2.2, -13], [-2.6, -15.1], [-2.6, -18.9], [.2, -21.5], [4.2, -24.8], [4, -29.3], [.6, -32.6], [-.8, -36.2], [0, -41]],
	"deer, ford": [[2.6, -5], [6.8, -6.4], [10.4, -9.4], [10.4, -13], [10.4, -16.6], [9.2, -20.4], [6.6, -23.2], [4.2, -24.8]], "chest": [[-.6, -20.6], [-4.6, -22.6], [-8.4, -23.1], [-11.4, -23.4], [-13.4, -26.4], [-11.4, -28.9], [-7.6, -32.2], [-3.2, -32], [.6, -32.6]], "log": [[4, -29.3], [7.6, -28.8], [10.6, -30.2]], "cliff": [[.9, -.9], [-2.6, -3.6], [-7, -5.8], [-9.1, -8.4]]}
var bad := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func inside(q: Vector2) -> bool:
	if D.Field.edge(q) > 0.02: return false
	for s in D.field.solid: if s[2] - D.Field.base(q.x, q.y) > 0.3 and not (s[3] and D.Field.rim(q.x, q.y) > 0.0) and q.distance_to(s[0]) < s[1] + 0.12: return false
	return D.Field.rim(q.x, q.y) < 0.0 or D.Field.rim(q.x, q.y) > 0.15
func _initialize() -> void:
	var a: String = OS.get_cmdline_user_args()[0]; root.size = Vector2i(1688, 780); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); D.peace = 1e9; D.munkh.state = "off"; var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var F: Node = D.field
	if a == "way":
		for n in WAY:
			var w: Array = WAY[n]; put(w[0][0], w[0][1], 180); await wait(3); tap(0, j, true); var t := 0; var i := 1; var still := 0
			while i < w.size() and t < 3600:
				var to := Vector2(w[i][0], w[i][1]) - Vector2(D.hero.position.x, D.hero.position.z); if to.length() < 0.35: i += 1; continue
				drag(0, j + to.normalized() * 58 * k); var was: Vector3 = D.hero.position; await wait(1); t += 1; if D.hero.position.distance_to(was) < 0.004: still += 1
			tap(0, j, false); await wait(12); ok(i == w.size() and still < 30, "%s: %.1f s, stood %d, at %s" % [n, t / 60.0, still, D.hero.position])
		for p in D.Field.MOB_SPOTS: ok(range(12).all(func(q): return inside(p + Vector2.from_angle(q * TAU / 12) * 1.2)), "mob spot clear " + str(p))
		ok(range(24).all(func(q): return inside(D.Field.BOSS_SPOT + Vector2.from_angle(q * TAU / 24) * 4.0)), "boss clearing 4 m")
		var t0 := Time.get_ticks_usec()
		for i in 200: F.seen[0] = Vector3.INF; F.follow(D.hero.position, D.cam.position)
		print("cull us ", (Time.get_ticks_usec() - t0) / 200); t0 = Time.get_ticks_usec()
		for i in 2000: F.move(D.hero.position, 0.0)
		print("move us ", (Time.get_ticks_usec() - t0) / 2000)
	elif a == "flood":
		D.signs._open(); D.road._open()   # ороонго, том чулууны цаадах газар ч бас
		var st := 0.2; var open := {}; var q: Array = [Vector2i(roundi(.9 / st), roundi(-.7 / st))]; open[q[0]] = true; var n := 0
		while n < q.size():
			var c: Vector2i = q[n]; n += 1; var p := Vector2(c) * st; var y: float = D.Field.height(p.x, p.y)
			for e in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if open.has(c + e): continue
				var t := p + Vector2(e) * st; var r: Vector3 = F.move(Vector3(t.x, 0, t.y), y); if Vector2(r.x, r.z).distance_to(t) < 0.05: open[c + e] = true; q.append(c + e)
		var lost := []; var all := 0
		for x in range(-78, 102):
			for z in range(-444, 38):
				var p := Vector2(x, z) * st; if D.Field.rim(p.x, p.y) < 0.2 or not inside(p): continue
				var r: Vector3 = F.move(Vector3(p.x, 0, p.y), D.Field.height(p.x, p.y)); if Vector2(r.x, r.z).distance_to(p) > 0.01: continue
				all += 1; if not open.has(Vector2i(x, z)): lost.append(p)
		ok(lost.size() < 4, "free cells %d, unreachable %d %s" % [all, lost.size(), lost.slice(0, 12)])
		var rng := RandomNumberGenerator.new(); rng.seed = 5; var hit := 0; var stuck := 0; var jump := 0.0; var deep := 0.0
		for run in 60:   # жинхэнэ joystick биш, move()-ийг шууд
			var p: Vector3 = F.solve(Vector3(rng.randf_range(-14, 14), 0, rng.randf_range(-45, 6))); var far := 0.0
			for leg in 8:
				var v := Vector2.from_angle(rng.randf() * TAU) * 2.3 / 60.0; var from := p
				for i in 90:
					var o := p; p = F.move(p + Vector3(v.x, 0, v.y), p.y); jump = maxf(jump, Vector2(p.x - o.x, p.z - o.z).length()); if absf(p.y - o.y) > 0.3 and D.Field.rim(o.x, o.z) > 0: deep = maxf(deep, absf(p.y - o.y))
					if not inside(Vector2(p.x, p.z)): hit += 1
				far = maxf(far, p.distance_to(from))
			if far < 1.0: stuck += 1; print("stuck near ", p)
		ok(hit == 0 and stuck == 0, "random runs: inside solid %d, stuck %d, longest step %.3f, tallest step %.2f" % [hit, stuck, jump, deep])
	else:
		var B: Node = D.bag; put(-9.0, -23.0, 180); await wait(30); ok(F.opened < 0.0 and not B.toast.is_empty(), "locked: " + str(B.toast)); await wait(200)
		for s in D.Field.SPOT:
			put(s[1], -8.8, 180); await wait(3); tap(0, j, true); drag(0, j + Vector2(0, -56) * k); var n := 0
			while D.hero.act_name != "vault" and n < 400: await wait(1); n += 1
			tap(0, j, false); await wait(70); ok(absf(D.hero.position.y - D.Field.TOP) < 0.01 and D.Field.rim(D.hero.position.x, D.hero.position.z) < 0.0, "%s: on top in %.1f s %s" % [s[0], n / 60.0, D.hero.position])
		tap(0, j, true); n_to(Vector2(-8.4, -12.2), j, k); var t := 0
		while not B.have.has("tulhuur") and t < 300: n_to(Vector2(-8.4, -12.2), j, k); await wait(1); t += 1
		ok(B.have.has("tulhuur"), "walked to the key"); t = 0
		for w in [[-6.6, -11.8], [-4.4, -11.6], [-3.0, -13.2], [-2.6, -15.1], [-2.6, -18.9], [-1.4, -21.4], [-4.6, -22.6], [-9.0, -23.0]]:
			while Vector2(D.hero.position.x, D.hero.position.z).distance_to(Vector2(w[0], w[1])) > 0.3 and t < 3000: n_to(Vector2(w[0], w[1]), j, k); await wait(1); t += 1
		tap(0, j, false); print("key to chest %.1f s" % (t / 60.0)); await wait(20); ok(F.opened >= 0.0 and not B.have.has("tulhuur"), "chest opens"); await wait(90)
		ok(B.lying.any(func(q): return q[0] == "gutal2") or B.have.has("gutal2"), "content out"); for w in B.lying.duplicate(): if w[0] in B.I.CHEST: put(w[3].x, w[3].z, 0); await wait(5)
		ok(B.have.has("muruvch") and B.have.has("gutal2"), "content picked")
	print("bad ", bad); quit()
func n_to(p: Vector2, j: Vector2, k: float) -> void: drag(0, j + (p - Vector2(D.hero.position.x, D.hero.position.z)).normalized() * 58 * k)
