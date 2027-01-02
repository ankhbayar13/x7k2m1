# Зөвхөн салхийг дагаж бүх даалгаварт хүрэх: godot --headless --fixed-fps 60 -s shotsalhi.gd -- хавтас goals|order|rules none [эхлэх дугаар] [тоо]. bad 0 бол зөв
# goals: LIST-ийн цэг бүрийн өмнөхөөс нь дараагийнх руу; order: бүлгийг эхнээс нь дуустал; rules: салхи хэзээ босох, алтан тоос хэзээ бүдгэрч, буцаж ирэх, нууц руу заахгүй. Тэмдэг, сумыг харахгүй: нисэж буй навчны хөдөлгөөнийг л дагана
extends "res://shotquest.gd"
var pre := {}; var flow := Vector2.ZERO; var calls := 0
func _wind() -> Vector2:   # баатрын ойролцоох навчнууд хаашаа нисэж байна
	if OS.has_environment("GOLD"): return D.salhi.gold.way(D.hero.position)   # GOLD=1: навчийг биш, зөвхөн алтан тоосыг (altan.gd) дагана
	var W: Node3D = D.salhi; var h: Vector3 = D.hero.position; var s := Vector2.ZERO; var m := Vector2.ZERO; var n := 0; var now_ := {}
	if W.g >= 0.0: for i in W.L.size():
		var l: RefCounted = W.L[i]; if not l.up or l.late > 0.0 or l.grow < .3: continue   # зөвхөн нисэж буй навч
		now_[i] = l.p; if pre.has(i) and l.p.distance_to(pre[i]) < .4 and l.p.distance_to(h) < 3.2: var d: Vector3 = l.p - pre[i]; s += Vector2(d.x, d.z); m += Vector2(l.p.x - h.x, l.p.z - h.z); n += 1
	pre = now_; if n < 2 or s.length() < .001: return Vector2.ZERO
	var w := s.normalized(); m /= n; return (w + (m - w * m.dot(w)) * .7).normalized()   # урсгалын голоор
func chase(id: String, most: int) -> float:
	var j := Vector2(130 * D.u(), D.size.y - 110 * D.u()); var n := 0; var Q: Control = D.quest; tap(0, j, true); var near: float = maxf(.5, STOP.get(id, 0.0)); var quiet := 0; most = most * 3 + 600; flow = Vector2.ZERO; var arrows := 0; calls = 0
	while now() == id and n < most and not D.road.on and not D.coda.on and not D.hongor.on and not D.ard.on and D.hero.position.distance_to(Q.goal().at.call()) > near and not D.munkh.talking() and not D.saga.on and not D.tseej.on and D.trans < 0.0:
		if busy(): tap(0, j, false); await talk(); tap(0, j, true)
		if D.using() == D.davaa and Q.crosses(): D.do("use"); continue
		var w := _wind(); if w != Vector2.ZERO: flow = flow.lerp(w, .2) if flow != Vector2.ZERO else w; quiet = 0
		else: quiet += 1
		if quiet > 20: flow = Vector2.ZERO; if quiet % 30 == 1 and D.salhi.can(): D.do("wind"); calls += 1
		if Q.lost > 0.0: arrows += 1
		drag(0, j + flow * 58 * D.u()); await wait(1); n += 1
	tap(0, j, false); D.joy = Vector2.ZERO; ok(n < most, "followed the wind to %s in %.1f s, %d calls, arrow %.1f s, at %s" % [id, n / 60.0, calls, arrows / 60.0, D.hero.position.snapped(Vector3.ONE * .1)]); return n / 60.0
func goals() -> void:   # цэг бүр рүү: тухайн даалгаврыг албадаж, өмнөх цэгээс нь эхэлнэ
	var A := OS.get_cmdline_user_args(); var Q: Control = D.quest; var all: Array = Q.LIST.duplicate(); var a0 := int(A[3]) if A.size() > 3 else 1; var c := int(A[4]) if A.size() > 4 else 99; D.munkh.state = "follow"; D.munkh.word = ""; D.signs.seen = {"mark": true, "seat": true, "page": true, "seal": true}; D.foes.all.filter(func(f): f.on = false; f.wait = 1e9; f.visible = false; return false)
	D.field.solid = D.field.solid.filter(func(s): return s.size() <= 4)   # нээгдэх хаалтуудыг нээв
	for i in range(a0, mini(all.size(), a0 + c)):
		var q: Dictionary = all[i]; var p: Vector3 = all[i - 1].at.call(); var g: Vector3 = q.at.call(); if p.distance_to(g) < 1.0: print("same place ", q.id); continue
		if p.distance_to(g) > 45.0: p = g + (p - g).normalized() * 45.0
		Q.LIST.clear(); Q.LIST.append({"id": q.id, "say": q.say, "tall": q.tall, "at": func(): return g, "done": func(): return false}); D.hero.position = D.field.solve(Vector3(p.x, D.Field.height(p.x, p.z), p.z)); var c0: Vector2i = Q._cell(D.hero.position); D.hero.position = D.field.solve(Vector3(c0.x * .5, 0, c0.y * .5)); D.munkh.body.position = D.hero.position + Vector3(.4, 0, .4); D.look = D.hero.position; Q.sync(); D.salhi.seen = -1; D.salhi.g = -1.0; await wait(3)
		STOP[q.id] = 1.1 if not q.id in ["net", "hongor", "ard", "am", "tseej"] else 2.3; D.tseej.state = "off"; D.peace = 1e9; await chase(q.id, 700)
	done.emit()
func rules() -> void:
	var Q: Control = D.quest; var W: Node3D = D.salhi; Q.LIST[0].at = func(): return Vector3(-3, 0, -40)
	Q.sync(); W.seen = -1; var b: int = W.blows; put(1.0, -20.0, 0); await wait(3); ok(W.blows == b + 1 and W.g >= 0.0, "a new goal raises the wind"); await wait(440); ok(W.g < 0.0, "calm again"); ok(not W.can() and not D.buttons().has("wind"), "no whistle before Munkh")
	b = W.blows; await wait(560); ok(W.blows - b >= 1 and W.blows - b <= 2, "blows by itself while standing: %d" % (W.blows - b)); ok(Q.lost == 0.0 and Q.pin != Vector2.INF, "not lost though the way is known")
	put(1.0, -20.0, 0); W.g = -1.0; await wait(20); W.blow(); await wait(140); ok(W.gold.visible and W.gold.shine > .8 and W.gold.way(D.hero.position) != Vector2.ZERO, "golden dust flows beside the hero %s %.2f %.1f..%.1f" % [W.gold.visible, W.gold.shine, W.gold.tail, W.gold.head]); ok(Array(W.gold.mid).all(func(p): return p.y > D.Field.height(p.x, p.z) + .03), "never under the ground")
	var n0 := 0; while W.g >= 0.0 and n0 < 200: var e: Vector2 = W.way() * .045; D.hero.position = D.field.solve(D.hero.position + Vector3(e.x, 0, e.y)); await wait(1); n0 += 1
	ok(W.gold.shine < .05, "the right way: the dust fades %.2f" % W.gold.shine)
	D.munkh.state = "follow"; D.munkh.body.position = D.hero.position + Vector3(.6, 0, .4); await wait(400); b = W.blows; await wait(600); ok(W.blows == b, "with Munkh it waits for the whistle"); ok(D.buttons().has("wind"), "whistle button"); D.do("wind"); await wait(60); ok(W.blows == b + 1 and W.g >= 0.0, "whistle raises it")
	var B: Dictionary = D.buttons(); for x in B: if x != "wind": ok(B[x][0].distance_to(B.wind[0]) > B[x][1] + B.wind[1] - 2.0, "clear of " + x)
	put(1.0, -20.0, 0); await wait(30); var l0: float = Q.left; for n in 40: put(1.0 + n * .1, -20.0 + n * .45, 0); await wait(6)   # буруу тийш
	ok(Q.left > l0 + 10.0 and Q.lost > 0.0, "lost: the wind comes back by itself, %.0f -> %.0f m" % [l0, Q.left]); await wait(60); ok(W.g >= 0.0 and W.gold.shine > .6, "with the golden dust %.2f" % W.gold.shine); await wait(420); ok(Q.lost == 0.0, "and it goes away"); D.menu.open(); await wait(5); ok(W.g < 0.0 or not W.open_(), "quiet under the menu"); D.menu.close(); await wait(5)
	for s in ["shadow", "nuuts"]: ok(not (FileAccess.get_file_as_string("res://salhi.gd") + FileAccess.get_file_as_string("res://altan.gd")).contains("D." + s), "knows nothing of " + s)
	done.emit()
