# Ойн аваргатай араас харсан тулаан (tul3.gd-ийн B4, f = tul3.gd, D = demo.gd): ухаан, үндсэн хашаа. Давалгаа, хагарал, сүүлийн цохилт нь boss3.gd-ийнх. Биеийн хөдөлгөөн foe_avarga.gd, тоо foes.gd DATA.avarga
# 1-р үе: буулгах (хажуу тийш, нударга нь гацна), алгаараа дэлдэх (давалгааг үсэрнэ), газраас үндэс (бултана). 2-р үе (62%): шүүрэх (сууна), үндсээр ороох (олон дарж тасална, эсвэл Хонгор орж ирнэ), давхар давалгаа.
# 3-р үе (30%): бие нь хатуу. Мөнх исгэрэхэд зогсоно, үсэрч гурван удаа зангилааг цохино.
extends "res://boss3.gd"
const RING := 17                     # тойргийн үндэс
var roots: Array = []; var echo := 9.0; var bite := 0.0; var chain := 0; var spine: Array = []; var grow := 0.0; var wait_ := 9.0; var eat := 0.0
func _init() -> void:
	MID = Vector3(1.0, 0, -266.9); HOME = Vector3(1.2, 0, -268.5); HERO = Vector3(0.75, 0, -264.9); R = 5.6; TALL = 5.6; BODY = 1.15; STEP = 1.42; REACH = 1.85; HEAD = 3.75; POISE = Vector2(165, 120); NAME = "Ойн аварга"
func _dress() -> void:   # үндсэн хашаа: архирахад газраас цухуйж талбайг хаана
	var K: Mesh = D.field.meshes().broot; var g := RandomNumberGenerator.new(); g.seed = 7
	for i in RING:
		var a := i * TAU / RING + g.randf_range(-.10, .10); var r: float = R + g.randf_range(.05, .45); var p := MID + Vector3(sin(a), 0, cos(a)) * r; p.y = F.base(p.x, p.z); var n: MeshInstance3D = D.field._prop(K, p, "step", self); var z := g.randf_range(1.5, 2.3); n.scale = Vector3(z, z * g.randf_range(1.5, 2.2), z); n.rotation = Vector3(g.randf_range(-.2, .2), a + g.randf_range(-.6, .6), 0); n.visible = false; spine.append({"n": n, "p": p, "h": n.scale.y * K.get_aabb().size.y * 1.1, "t": g.randf() * .5, "odd": i % 2 == 1})
func _process(d: float) -> void:
	var near: bool = on or D.saga.on and D.saga.name_ in ["meet", "stop", "aid1", "aid2"]; if not near: grow = 0.0
	if grow <= 0.0:
		if spine[0].n.visible: for w in spine: w.n.visible = false
		return
	grow += d; var e: Vector3 = D.cam.global_position; var h: Vector3 = D.hero.position
	var low: bool = int(D.menu.o.gfx) == 0
	for w in spine:   # камер, Жангар хоёрын хооронд орсон нь газарт орно
		var q := Geometry3D.get_closest_point_to_segment(w.p + Vector3(0, .8, 0), e, h + Vector3(0, .7, 0)); var c: float = smoothstep(.7, 1.6, Vector2(q.x - w.p.x, q.z - w.p.z).length()); var k: float = clampf((grow - w.t) / .28, 0.0, 1.0); k = 1.0 - pow(1.0 - k, 3.0); w.n.visible = k * c > .02 and not (low and w.odd); w.n.position = w.p - Vector3(0, w.h * (1.0 - k * c), 0)
		if grow > w.t and grow - d <= w.t: D.fx.dust(w.p, 3, 1.3, 2)
func W() -> Dictionary: return D.foes.DATA.avarga
func floor_() -> float: return f.full * float(W().stage[1]) if m.stage < 2 else 1.0
func fov() -> float: return view_
func fresh() -> void: pass
# ---- эхлэл, төгсгөл
func begin(_first: bool) -> void:
	m = f.m; on = true; last = ""; next = ""; hug = 0.0; poise = 0.0; hidden = false; tempo = 1.0; duck = 0.0; waves.clear(); marks.clear(); _cracks(); fell = {}; turn_ = -1; done = false; count = 0; sore = -9.0; orbit = 0.0; echo = 9.0; chain = 0; _clear(); grow = maxf(grow, .01); m.fresh(); stage = 0; m.vel = 0.0
	m.ground = func(x: float, z: float) -> float: return F.height(x, z)
	if m.act != "roar": m.play("roar"); D.foes.shake(.6)
	else: m.t = maxf(m.t, 1.3)
	f.cool = 0.9; D.hongor.fight_begin(); D.ach.begin(); D.foes.bound = 0; D.foes.call = ["", 9.0]
func end() -> void: super(); _clear(); D.hongor.fight_end(); D.ach.end(); grow = 0.0
func _clear() -> void:
	for r in roots: r.n.queue_free()
	roots.clear()
func say(t: String) -> void: D.foes.call_out(t)
# ---- үндэс газраас
func _erupt(p: Vector3) -> void: var n: Node3D = D.foes._thing("root", Vector3(p.x, F.height(p.x, p.z) - 1.6, p.z), 1.25); n.rotation.y = randf() * TAU; roots.append({"n": n, "t": 0.0, "y": F.height(p.x, p.z)}); D.fx.dust(p, 12, 1.7, 7); D.foes.dust(p.x, p.z); D.foes.shake(.6); crack(p, .7)
func _roots(d: float) -> void:
	for r in roots.duplicate():
		r.t += d; r.n.position.y = r.y - 1.55 * (1.0 - smoothstep(0.0, .10, r.t) + smoothstep(.55, .95, r.t)); if r.t > .95: roots.erase(r); r.n.queue_free()
func _near(p: Vector3) -> float: return Vector2(D.hero.position.x - p.x, D.hero.position.z - p.z).length()
func fly_step(d: float, _real: float) -> void: _roots(d); if D.over <= 0.0 or D.mhp > 0.0: D.hongor.fight_step(d); D.ach.step(d)   # кадр бүр: үндэс, Хонгор, эх чоно
func held() -> void: if D.foes.bound > 0: D.unbind()
# ---- ухаан
func ai(d: float) -> void:
	var w := W(); var k: float = w.haste[stage]; var h: Node3D = D.hero; var gap: float = f.gap; m.gaze = h.position + Vector3(0, .75 + h.lift, 0) if m.act != "still" else Vector3.INF; f.turn = 0.0; f.walk = Vector3.ZERO; var top := 1.4;
	if D.over > 0.0:
		_quiet(); m.knot_to = 0.0; if D.mhp > 0.0 and not m.act in ["walk", "roar"] and m.t > .5: m.play("roar" if D.hp <= 0.0 else "walk")
		_move(d, top); return
	if f.state == "fight" and m.act != "roar" and stage == 0 and left() <= w.stage[0]: _stage(1); m.play("roar"); D.foes.shake(.6); say("Хар хүч аваргыг эзэмдлээ!"); return
	if f.state == "fight" and m.act != "roar" and stage == 1 and left() <= float(w.stage[1]) + .001:
		_stage(2); D.mhp = f.full * float(w.stage[1]); D.unbind(); waves.clear(); _clear(); m.play("pain"); D.saga.begin("stop"); return
	if echo < 9.0: echo -= d; if echo <= 0.0: echo = 9.0; _wave(goal, w.dmg[1])
	var P := _rel(); hug = hug + d if gap < 1.75 else maxf(0.0, hug - d * 2.0); var a := _dir().normalized()
	match m.act:
		"roar":
			if m.t > .5 and m.t < 1.25: D.foes.shake(.5); if gap < 3.4 and not h.busy(): f.drift = -f.to * 2.4
			if m.t > .55 and m.t - d <= .55: for i in 18: var q := i * TAU / 18; D.fx.add("dust" if i % 3 else "leaf", m.position + Vector3(cos(q), .3, sin(q)) * .8, Vector3(cos(q), .25, sin(q)) * 4.2, 1.5)
			if m.t > 1.75: m.play("walk"); f.cool = .4
		"flinch":
			if stage == 2 and gap < 2.6: f.drift = -f.to * 2.4
			if m.t > (.42 if stage < 2 else .85): m.play("walk"); f.cool = minf(f.cool, .5) if stage < 2 else .7
		"stagger":
			if m.t > .42 and m.t - d <= .42: D.foes.shake(.8); D.fx.dust(m.position, 10, 1.6, 4); D.duu.play("tread", 1.0, .7)
			if m.t > 2.5: m.play("rise_"); poise = 0.0
		"rise_": if m.t > .6: m.play("walk"); f.cool = .4
		"wind_slam":
			var t0: float = w.wind[0] * k; f.turn = 3.2 if m.t < t0 * .72 else 0.0; f.aim = a; f.strip.visible = true; f.half = .74; f._strip(m.position + a * .6, a, 3.1); _fill(f.strip, m.t / t0)
			if m.t > t0: _quiet(); f.done = false; m.play("slam")
			elif stage == 2 and m.t > t0 * .45 and D.hongor.can_grip(): _quiet(); m.play("pinned"); D.hongor.grip(); f.sling.rest = 0.0; say("Хонгор мөчрийг нь барилаа!")
		"slam":
			if m.t < .10: f.walk = f.aim * 2.0
			if m.t > .12 and m.t - d <= .12: _hit_ground(m.position + a * 1.95, 1.3); if P.y > .2 and P.y < 3.7 and absf(P.x) < .74: _blow(w.dmg[0])
			if m.t > .35: m.play("stuck")
		"stuck": if m.t > float(w.rest) * (1.0 if stage < 1 else .85): _after()
		"wind_pound":
			var t0: float = w.wind[1] * k; f.turn = 3.0 if m.t < t0 * .7 else 0.0; goal = m.position + a * 1.75; f.ring.visible = true; f._disc(goal, 1.35); _fill(f.ring, m.t / t0); if m.t > t0: _quiet(); f.done = false; m.play("pound")
		"pound":
			if m.t > .11 and m.t - d <= .11: _hit_ground(goal, 1.4); _wave(goal, w.dmg[1]); echo = .62 if stage == 1 else 9.0; if _near(goal) < 1.35: _blow(w.dmg[1], "jump")
			if m.t > .95: m.play("rest"); m.t = .3
		"wind_root", "wind_grab":
			var t0: float = w.wind[2] * k; if m.t < t0 * .68 or m.act == "wind_grab" and D.hongor.ready(): goal = f.inside(h.position, R - .5)
			f.turn = 2.0; f.ring.visible = true; f._disc(goal, .72); _fill(f.ring, m.t / t0); if int(m.t * 12.0) != int((m.t - d) * 12.0): D.fx.dust(goal, 1, .7, 2)
			if m.t > t0: _quiet(); f.done = false; _erupt(goal); _catch()
		"root", "grab":
			if m.t > .36:
				if m.act == "root" and chain > 0: chain -= 1; m.play("wind_root"); m.t = float(w.wind[2]) * k * .25
				else: m.play("rest")
		"hold":   # үндэс Жангарыг ороосон. Хонгортой хамтдаа тулалдсан бол тэр морьтой давхин ирж бүдүүн үндсийг тулна (saga.gd aid1, hongor.gd), үгүй бол тоглогч өөрөө тасална
			if D.hongor.ready():
				if m.t > .75: D.saga.begin("aid1")
			elif D.hongor.aid == "brace":
				if D.foes.bound <= 0: D.saga.begin("aid2")
				return
			else:
				bite -= d; if bite <= 0.0: bite = .8; D.squeeze(w.dmg[4])
				if D.foes.bound <= 0 or m.t > 3.4: D.unbind(); m.play("rest")
		"pinned": if m.t > D.hongor.GRIP: m.play("walk"); f.cool = .6
		"wind_sweep":
			var t0: float = w.wind[3] * k; if D.zaa.hold(m): m.t = minf(m.t, .5)
			f.turn = 3.2 if m.t < t0 * .7 else 0.0; fan.visible = true; _fan(m.position, atan2(a.x, a.z), 2.75, 1.25); _fill(fan, m.t / t0); if m.t > t0: _quiet(); f.done = false; m.play("sweep")
		"sweep":
			if m.t < .14: f.walk = a * 3.4
			if m.t > .02 and m.t - d <= .02: D.duu.play("swing_big", .8, .8)
			if m.t < .24 and Engine.get_process_frames() % 2 == 0: D.fx.add("leaf", m.spot("palmL"), -a.cross(Vector3.UP) * 1.4 + Vector3(0, .5, 0), 1.0)
			var s := lerpf(-1.3, 1.3, clampf((m.t - .03) / .17, 0.0, 1.0)); if m.t > .04 and m.t < .25 and P.y > -.2 and P.length() < 2.75 and atan2(P.x, P.y) < s + .5: _blow(w.dmg[3], "duck")
			if m.t > .45: m.play("rest")
		"rest": if m.t > .95 * k: _after()
		"wind_stomp": f.ring.visible = true; f._disc(m.position, 2.0); _fill(f.ring, m.t / .85); if m.t > .85: _quiet(); f.done = false; m.play("stomp")
		"stomp":
			if m.t > .09 and m.t - d <= .09: _hit_ground(m.pt("footL"), .9); if gap < 2.0: if _blow(14, "jump"): D.dash = -f.to * 4.6
			if m.t > .55: hug = 0.0; _after()
		"still": if m.t > w.still: m.knot_to = 0.0; m.play("walk"); f.cool = .5
		"pain": if m.t > .5: m.play("walk"); f.cool = 1.6
		_:
			if m.act != "walk": m.play("walk")
			f.turn = 3.0; var v := 0.0; if gap > 2.45: v = w.walk[stage] * 1.35
			elif gap < 1.4: v = -.6
			f.walk = -f.to * v - f.to.cross(Vector3.UP) * f.way * .32
			if f.state == "fight" and f.cool <= 0.0 and absf(angle_difference(m.rotation.y, atan2(-f.to.x, -f.to.z))) < .32: _pick(gap)
	_move(d, top)
func _stage(n: int) -> void: stage = n; m.stage = n; _quiet(); poise = 0.0; hug = 0.0; echo = 9.0; chain = 0; f.mist.mad = .35 * n
func _pick(gap: float) -> void:
	if hug > 1.2 and last != "wind_stomp" and randf() < .4: hug = 0.0; last = "wind_stomp"; m.play(last); return
	var L: Array = ["wind_slam", "wind_pound", "wind_root"]; if stage >= 1: L.append("wind_sweep")
	if stage == 1: L.append("wind_grab")
	if gap > 3.1: L = ["wind_root", "wind_pound"] + (["wind_grab"] if stage == 1 else [])
	L = L.filter(func(q): return q != last); last = L[randi() % L.size()]
	if stage == 1 and D.hongor.ready(): last = "wind_grab"   # эхний баглалт: Хонгор орж ирнэ
	if stage == 2 and D.hongor.can_grip(): last = "wind_slam"
	chain = [0, 2, 1][stage]; f.done = false; m.play(last)
func _catch() -> void:
	var h: Node3D = D.hero; var grab: bool = m.act == "wind_grab"
	if grab and D.hongor.ready(): D.bind(99); h.armed = false; h.face.mood = "angry"; m.play("hold"); return
	m.play("root" if not grab else "grab"); if _near(goal) > .66 or h.lift > .42 or not f.open(): return
	if grab: bite = .5; D.bind(6); m.play("hold")
	else: f.strike(W().dmg[2])
# ---- цохиулах
func take() -> bool:   # 3-р үед бие нь хатуу: зогссон үед нь үсэрч зангилааг л цохино
	if m.stage < 2: return false
	var h: Node3D = D.hero; var p: Vector3 = m.spot("knot"); D.stop = 0.0; D.punch = .2
	if m.act != "still" or h.lift < .05 and m.t < .5:
		if not m.act in ["flinch", "roar", "die"]: D.nums.append([m.position + Vector3(0, 1.7, 0) - f.to * .8, "хатуу", 0.0, Color(.75, .75, .78)]); D.duu.play("clank", .5)
		return true
	if h.lift < .05:
		m.knot_to = 0.0; m.play("roar"); if D.zaa.first("w:zangilaa"): say("Бие биш, зангилааг нь! Дахин хаагдлаа")
		return true
	m.knots -= 1; D.mhp = f.full * float(W().stage[1]) * m.knots / m.KNOTS; m.flash = .6; m.knot_to = 0.0; D.sparks.append([p, 0.0, 2, Vector2(.4, 1.0)]); D.stop = .12; D.punch = 1.4; D.foes.shake(1.1); D.fx.burst(p, f.to, "boss", 16, 2.6)
	for i in 9: D.foes.bits.append({"n": D.foes._thing("stone", p, randf_range(.5, 1.1)), "v": Vector3(randf_range(-2.0, 2.0), randf_range(.6, 3.0), randf_range(-1.6, 1.6)), "t": 0.0})
	if m.knots > 0: D.duu.play("knot", 1.0); D.nums.append([p, "%d / %d" % [m.KNOTS - m.knots, m.KNOTS], 0.0, D.YELLOW, 36]); m.play("flinch"); f.sling.rest = minf(f.sling.rest, 4.0); return true
	D.mhp = 0.0; m.broken = true; D.over = .01; D.want = ""; fall(); return true
func fall() -> void: _quiet(); waves.clear(); _clear(); D.unbind(); m.lift = 0.0; m.play("die"); D.stop = .24; D.crawl = 0.0; orbit = .01; D.punch = 2.0; D.foes.shake(1.2); D.duu.play("last", 1.0)
func over(d: float, real: float) -> void:
	orbit += real; tempo = .24 if orbit < 1.4 else move_toward(tempo, 1.0, real * 2.0); D.hongor.fight_step(d); f.mist.mad = move_toward(f.mist.mad, 0.0, real); var h: Node3D = D.hero
	if m.t > 1.25 and m.t - d <= 1.25: D.foes.shake(1.2); D.fx.dust(m.position, 16, 2.0, 6); D.duu.play("tread", 1.0, .6)
	if m.t > .7 and m.t < 3.3 and Engine.get_process_frames() % 3 == 0: var q := randf() * TAU; D.fx.add("leaf", m.position + Vector3(cos(q), randf_range(.4, 2.6), sin(q)), Vector3(cos(q) * .5, .9, sin(q) * .5), 1.0)
	if D.over > .9 and h.armed and h.act_name == "" and h.lift < .02: h.act("sheath")
	if m.t > 4.3 and D.trans < 0.0: D.shift(f._end)
func cam() -> Array:   # сүүлийн цохилт: нүүрэн талаас нь аажим тойрно, хараал нь тайлагдахыг харуулна
	if orbit <= 0.0: return []
	var q := smoothstep(0.0, 1.0, orbit / 6.0); var c: Vector3 = D.hero.position.lerp(m.position, lerpf(.5, .82, q)) + Vector3(0, lerpf(1.25, 1.45, q), 0); var b: float = atan2(-f.to.x, -f.to.z) + .30 + .40 * q; var e := c + Vector3(sin(b), 0, cos(b)) * lerpf(4.0, 6.0, q); e.y = maxf(c.y - .55 + .35 * q, F.height(e.x, e.z) + .35); return [Transform3D(Basis.looking_at(c - e, Vector3.UP), e), 50.0]
func want() -> Transform3D:
	if m.act in ["still", "flinch"] and stage == 2: HEAD = move_toward(HEAD, 2.9, .06)
	else: HEAD = move_toward(HEAD, 3.75, .04)
	return super()
func draw(ui: Control, k: float) -> void:
	if D.mhp <= 0.0: return
	if D.foes.call[1] < 1.9: D._text(D.foes.call[0], Vector2(D.size.x / 2, 108 * k), 21, Color(1, .42, .30, 1.0 - smoothstep(1.4, 1.9, D.foes.call[1])))
	if m.knot > .1 and D.over <= 0.0:   # зангилаа ил гарлаа: үүнийг л цохино
		var p: Vector2 = D.at(m.spot("knot")); var r: float = (30.0 + 5.0 * sin(f.clock * 9.0)) * k; for i in 4: ui.draw_arc(p, r, f.clock * 1.6 + i * PI / 2, f.clock * 1.6 + i * PI / 2 + 1.0, 12, Color(1, .86, 1, m.knot), 4 * k, true)
		ui.draw_circle(p, 9 * k, Color(1, .75, 1, .45 * m.knot))
