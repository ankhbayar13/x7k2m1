# Ойн талбайг зураггүй шалгах: godot --headless --fixed-fps 60 -s shotwalk.gd -- way|flood|quest|zai
# 1-2 цэгийн завсар (0.2 м) хүрэхгүй байж болно: дотор нь зогсох зайгүй
# way: замуудаар joystick-ээр гүйлгэнэ. flood: бүх чөлөөт цэгт хүрч болох, гацах нүх байгаа эсэх, санамсаргүй гүйлт. quest: авирах, түлхүүр, авдар
extends "res://shotfield.gd"
const WAY := {"main": [[.9, -.7], [2.6, -5], [1, -9.5], [-2.2, -13], [-2.6, -15.1], [-2.6, -18.9], [.2, -21.5], [0, -25], [1.2, -27.5], [1, -31], [-1.6, -33.6], [-4, -36.5], [-4, -39.5], [-2.5, -42], [.4, -44], [3.4, -46.2], [3.8, -49.8], [2.5, -53], [-.6, -54.8], [-3.4, -57.6], [-3, -61], [-1.5, -64], [-1.2, -67.6], [-.3, -72], [3.8, -74.4], [4.4, -77], [5, -80], [5, -82.4], [4.4, -85.4], [3.2, -87.4]],
	"deer, ford": [[2.6, -5], [6.8, -6.4], [10.4, -9.4], [10.4, -13], [10.4, -16.6], [9.2, -20.4], [6.6, -23.2], [1.2, -26.4]], "detour": [[3.2, -87.4], [4.2, -90.4], [9, -93.6], [12, -99], [12.4, -107], [9, -113.6], [3, -118], [1.6, -124]], "pass down": [[-4.2, -107], [-4.2, -110], [-3.2, -114], [-.4, -118.6], [-6.0, -118.2]],
	"gorge": [[1.6, -130.4], [0, -134], [-1.4, -140.2], [-.6, -144.4], [.6, -148], [.7, -152], [0, -157], [0, -160], [-.3, -165], [0, -171], [.2, -178], [0, -183], [.3, -187.6], [-1.6, -191]], "horse": [[0, -171], [4.6, -170.4], [9, -167.6], [12.2, -161.6], [9.4, -154]],
	"land": [[-1.4, -203], [0, -206], [-6, -210.6], [0, -214], [7.6, -219.6], [1, -226], [-4, -231.6], [0, -238], [5, -241.6], [.4, -248], [0, -253.6], [.6, -257.6], [1.2, -262]]}
var bad := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func inside(q: Vector2) -> bool:
	if D.Field.edge(q) > 0.02: return false
	for s in D.field.grid.get(Vector2i((q / 2.0).floor()), []): if s[2] - D.Field.base(q.x, q.y) > 0.3 and s[3] == D.Field.level(q.x, q.y) and q.distance_to(s[0]) < s[1] + 0.12: return false
	return q.y < -106.4 or range(2).all(func(i): var e: float = D.Field.terr(i, q.x, q.y); return e < 0.0 or e > 0.15)
func _initialize() -> void:
	var a: String = OS.get_cmdline_user_args()[0]; root.size = Vector2i(1688, 780); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); D.peace = 1e9; D.munkh.state = "off"; D.hongor.state = "off"; D.tseej.state = "off"; var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var F: Node = D.field
	if a == "way":
		for n in WAY:
			var w: Array = WAY[n]; if n == "land": w = Array(D.quest.route(Vector3(-1.4, 0, -203), Vector3(1.2, 0, -262))).map(func(q): return [q.x, q.y])
			put(w[0][0], w[0][1], 180); await wait(3); tap(0, j, true); var t := 0; var i := 1; var still := 0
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
	elif a == "zai":   # чухал газруудын хоорондох зай: жимээр, шулуун (м). Дараагийн газар нь харагдахааргүй хол байх ёстой (манан 17 м)
		var G: Script = D.Field; var L := [["эхлэл", Vector2(.35, 5)], ["Мөнх", G.MUNKH_SPOT], ["гүүр", G.BRIDGE], ["салаа 1", G.FORK[0]], ["салаа 3", G.FORK[2]], ["гэр", G.GER + Vector2(0, 3)], ["даваа", Vector2(-6, -94)], ["наймаачин", G.SHOP], ["сал", G.DOCK[0]], ["бэлтрэг", G.CUB], ["гурван хөшөө", G.STATUE[1] + Vector2(0, 1.4)], ["Урт цагаан мангас", G.BOSS_SPOT], ["Хонгор, морь", G.RED_J], ["нарийн ам", G.AMAN], ["Алтанцээж", G.SEER_J], ["овоо", G.OVOO5 + Vector2(2.6, 0)], ["шагай", G.SHAGAI + Vector2(-2.6, 0)], ["арван хоёр жил", G.JIL + Vector2(3.4, 0)], ["намаг", G.SWAMP + Vector2(-3.4, 0)], ["чулуун хаалга", G.GATE], ["Ойн аварга", G.AVARGA_SPOT + Vector2(0, 3)], ["ойн зах", G.RIM]]; var sum := 0.0
		for i in range(1, L.size()):
			var p: PackedVector2Array = D.quest.route(Vector3(L[i - 1][1].x, 0, L[i - 1][1].y), Vector3(L[i][1].x, 0, L[i][1].y)); var l := 0.0; for q in range(1, p.size()): l += p[q].distance_to(p[q - 1])
			sum += l; print("  %s -> %s: %.0f м, шулуун %.0f" % [L[i - 1][0], L[i][0], l, L[i][1].distance_to(L[i - 1][1])])
		print("  нийт %.0f м" % sum); ok(D.quest.route(Vector3(G.BOSS_SPOT.x, 0, G.BOSS_SPOT.y), D.hongor.body.position).size() > 40 and G.BOSS_SPOT.distance_to(G.RED) > 17.0, "Hongor is out of sight of the boss")
	elif a == "flood":
		D.signs._open(); D.road._open(); for s in D.tseej.lock: s[1] = -1.0
		F.grid.clear(); for s in F.solid.duplicate(): F.solid.erase(s); if s[1] > 0.0: F._block(s[0], s[1], s[2], s[3])
		for s in D.ehlel.lock: s[1] = -1.0   # ороонго, том чулууны цаадах газар ч бас
		var st := 0.2; var open := {}; var q: Array = [Vector2i(roundi(.9 / st), roundi(-.7 / st))]; q.append(Vector2i(0, roundi(-134.0 / st))); for c in q: open[c] = true
		var n := 0
		while n < q.size():
			var c: Vector2i = q[n]; n += 1; var p := Vector2(c) * st; var y: float = D.Field.height(p.x, p.y)
			for e in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if open.has(c + e): continue
				var t := p + Vector2(e) * st; var r: Vector3 = F.move(Vector3(t.x, 0, t.y), y); if Vector2(r.x, r.z).distance_to(t) < 0.05: open[c + e] = true; q.append(c + e)
		var lost := []; var all := 0
		for x in range(-78, 102):
			for z in range(-1500, 38):
				var p := Vector2(x, z) * st; if D.Field.level(p.x, p.y) > 0 or not inside(p): continue
				var r: Vector3 = F.move(Vector3(p.x, 0, p.y), D.Field.height(p.x, p.y)); if Vector2(r.x, r.z).distance_to(p) > 0.01: continue
				all += 1; if not open.has(Vector2i(x, z)): lost.append(p)
		ok(lost.size() < 50, "free cells %d, unreachable %d %s" % [all, lost.size(), lost.slice(0, 12)])
		var rng := RandomNumberGenerator.new(); rng.seed = 5; var hit := 0; var stuck := 0; var jump := 0.0; var deep := 0.0
		for run in 60:   # жинхэнэ joystick биш, move()-ийг шууд
			var p: Vector3 = F.solve(Vector3(rng.randf_range(-14, 14), 0, rng.randf_range(-296, 6))); var far := 0.0
			for leg in 8:
				var v := Vector2.from_angle(rng.randf() * TAU) * 2.3 / 60.0; var from := p
				for i in 90:
					var o := p; p = F.move(p + Vector3(v.x, 0, v.y), p.y); if Vector2(p.x - o.x, p.z - o.z).length() > .3: print("jump ", o, p)
					jump = maxf(jump, Vector2(p.x - o.x, p.z - o.z).length()); if absf(p.y - o.y) > 0.3 and D.Field.level(o.x, o.z) == 0: deep = maxf(deep, absf(p.y - o.y))
					if not inside(Vector2(p.x, p.z)): hit += 1; if hit < 12: print("in ", o, " -> ", p, " edge ", D.Field.edge(Vector2(p.x, p.z)), " terr ", D.Field.terr(0, p.x, p.z), " ", D.Field.terr(1, p.x, p.z))
				far = maxf(far, p.distance_to(from))
			if far < 1.0: stuck += 1; print("stuck near ", p)
		ok(hit < 6 and stuck == 0, "random runs: inside solid %d, stuck %d, longest step %.3f, tallest step %.2f" % [hit, stuck, jump, deep])
	else:
		var B: Node = D.bag; put(D.Field.CHEST.x, D.Field.CHEST.y + .95, 180); await wait(30); ok(F.opened < 0.0 and not B.toast.is_empty(), "locked: " + str(B.toast)); await wait(200)
		put(-5.4, -101.8, 180); D.hero.position.y = D.Field.WALL[1].top; await wait(4)
		tap(0, j, true); n_to(Vector2(-6.2, -103.2), j, k); var t := 0
		while not B.have.has("tulhuur") and t < 300: n_to(Vector2(-6.2, -103.2), j, k); await wait(1); t += 1
		ok(B.have.has("tulhuur"), "walked to the key"); t = 0
		for w in [[-4.4, -105.6], [-4.2, -110], [-3.4, -114], [-6.2, -117.4], [-7.0, -118.1]]:
			while Vector2(D.hero.position.x, D.hero.position.z).distance_to(Vector2(w[0], w[1])) > 0.3 and t < 3000: n_to(Vector2(w[0], w[1]), j, k); await wait(1); t += 1
		tap(0, j, false); print("key to chest %.1f s" % (t / 60.0)); await wait(20); ok(F.opened >= 0.0 and not B.have.has("tulhuur"), "chest opens"); await wait(90)
		ok(B.lying.any(func(q): return q[0] == "gutal2") or B.have.has("gutal2"), "content out"); for w in B.lying.duplicate(): if w[0] in B.I.CHEST: put(w[3].x, w[3].z, 0); await wait(5)
		ok(B.have.has("muruvch") and B.have.has("gutal2"), "content picked")
	print("bad ", bad); quit()
func n_to(p: Vector2, j: Vector2, k: float) -> void: drag(0, j + (p - Vector2(D.hero.position.x, D.hero.position.z)).normalized() * 58 * k)
