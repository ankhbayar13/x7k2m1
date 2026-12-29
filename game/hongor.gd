# Хонгор, морь нь, баригдсан гурван хүн: дүрүүд, төлөв, торыг тайрах («free» үзэгдэл), Ойн аваргын 2-р үед морьтой орж ирэх (docs/ZOHIOL.txt 4, 5, 8). D = demo.gd
# Хавцлын ам, хүмүүсийг хүргэх даалгавар, хамтдаа тулалдах, яриа нь ard.gd-д.
# state: wait (хавцлын амыг барьж байна) -> escort (хүмүүсийг морь руу хүргэж байна) -> back (Хонгор руу буцаж байна) -> saved (хамтдаа ялсан, хүмүүсээ авч явсан). freed: тор тайрагдсан.
# Байрлал field.gd NET, HOLD, HORSE; загвар env/tor.glb (tools/build_tor.py), env/mori.glb (horse.gd), дүр d3/hongor3d.gd, d3/hun3d.gd (хүмүүс түр загвар)
extends Node3D
const H3 := preload("res://d3/hongor3d.gd")
const N3 := preload("res://d3/hun3d.gd")
const Horse := preload("res://horse.gd")
const F := preload("res://field.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
# мөр: [хэн: j Жангар, m Мөнх, w эмэгтэй, hush чимээгүй; бичвэр; Жангарын, Мөнхийн, эмэгтэйн сэтгэл; дохио; хэрэгтэй хүн: m Мөнх дагаж яваа]
const PLAY := {
	"free": [
		["w", "Жангар! Бусдыг маань ойн гүн рүү авч явсан…", "wow", "wow", "sad", "", ""],
		["m", "Дунд нь хөх алчууртай эмэгтэй байсан уу? Исгэрдэг?", "calm", "wow", "wow", "self", "m"],
		["w", "Байсан. Замдаа биднийг тайвшруулж исгэрч явсан.", "calm", "sad", "smile", "", "m"],
		["hush", "", "sad", "sad", "calm", "", "m"]]}
const HELP := ["Хүмүүс чинь аюулгүй! Чи үргэлжлүүл!", "Би ирлээ! Чи үргэлжлүүл!"]
const TOUGH := 2                     # торыг хэдэн цохилтоор тайрах
const LANE := -2.15                  # тулааны талбарын ард талын зурвас
var D: Node
var lent := false                    # ойн захад road.gd хөдөлгөж байна
var state := "wait"; var freed := false; var gone := false; var scene := ""; var on := false
var body: Node3D; var horse: Node3D; var folk: Array = []
var stage := Node3D.new(); var cage := Node3D.new()
var part := {}; var net := TOUGH; var bars: Array = []; var bulk: Array = []
var play: Array = []; var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var told := 0.0
var aim := Vector3.ZERO; var far := 5.0; var turn := 0.0; var lift := 30.0
var chips: Array = []; var shiver := 0.0; var ride := 0.0
var away := false; var run := Vector3.ZERO
# сүүлийн тулаан: "" байхгүй, ready хүлээж байна, in давхиж орж ирнэ, stand үндсийг тасалж хэлнэ, lane ард нь тулалдана
var aid := ""; var at_ := 0.0; var side := 1.0; var pack: Array = []; var goal := 0.0

func at(q: Vector2) -> Vector3: return Vector3(q.x, F.height(q.x, q.y), q.y)
func dir_net() -> Vector2: return (F.BOSS_SPOT - F.NET).normalized()
func out(a: float, b: float) -> Vector2: var n := dir_net(); return F.NET + n * a + Vector2(-n.y, n.x) * b   # торны урд a м, хажуу тийш b м
func by_net(i: int) -> Vector3: return at(out([1.55, 1.35, 1.5][i], [.05, -.75, .72][i]))   # суларсны дараа зогсох газар
func _ready() -> void:
	D.field.add_child(stage); stage.add_child(cage); var g: Node3D = load("res://env/tor.glb").instantiate()
	for m in g.find_children("*", "MeshInstance3D", true, false): part[String(m.name)] = m.mesh
	g.free(); cage.position = at(F.NET); cage.rotation.y = atan2(dir_net().x, dir_net().y)
	for n in ["netF", "netB", "netS"]: part[n + "_"] = D.field._prop(part[n], Vector3.ZERO, "menhir", cage)
	part.netS_.visible = false
	for i in 16: var a := i * TAU / 16; var q: Vector3 = cage.transform * Vector3(sin(a) * F.NET_R, 0, cos(a) * F.NET_R); D.field._block(Vector2(q.x, q.z), .22, 1.6, false); if cos(a) > .1: bars.append(D.field.solid[-1])
	for q in [[F.HORSE + Vector2(-.25, .15), .34], [F.HORSE + Vector2(.25, -.15), .34], [F.HOLD, .26]]: D.field._block(q[0], q[1], 1.2, false); bulk.append(D.field.solid[-1])
	horse = Horse.new(); add_child(horse); horse.land = F.height; horse.position = at(F.HORSE); horse.rotation_degrees.y = F.HORSE_YAW; horse.gait = "graze"
	body = H3.new(); add_child(body); _dress(body); body.position = at(F.HOLD); body.rotation_degrees.y = 180.0
	for i in 3: var n: Node3D = N3.make(i); stage.add_child(n); _dress(n); folk.append(n); n.duck = .8; n.position = at(F.NET + [Vector2(-.18, .38), Vector2(-.42, -.32), Vector2(.42, .02)][i]); n.rotation_degrees.y = 46.0 + [0, -14, 10][i]; n.face.mood = "sad"
	for n in folk + [body]: n.step(0.01)
	horse.step(0.01); _seen()
func _dress(n: Node3D) -> void: n.set_process(false); n.land = F.height; for m in n.part: D.munkh._share(n.part[m], D.hero.part.get(m, D.hero.part.body))
func keep() -> Dictionary: return {"state": state, "freed": freed, "gone": gone or away, "net": net}
func restore(d: Dictionary) -> void:
	net = int(d.get("net", TOUGH)); freed = d.get("freed", false); state = d.get("state", "wait"); gone = false
	if state == "root" or state == "saved" and not freed: state = "wait"   # морийг нь ороонгоноос гаргадаг байсан хуучин даалгавар (2026-12-29-ний өмнөх)
	if freed:
		part.netF_.visible = false; part.netS_.visible = true; for s in bars: s[1] = -1.0
		for i in 3: var n: Node3D = folk[i]; n.duck = 0.0; n.face.mood = "smile"; n.position = by_net(i); n.rotation.y = atan2(dir_net().x, dir_net().y); n.step(0.01)
	if saved(): _vanish(); for s in bulk: s[1] = -1.0
	_seen()
func pair() -> bool: return D.munkh.state == "follow"
func talking() -> bool: return PLAY.has(scene)
func saved() -> bool: return state == "saved"
func _far(p: Vector2) -> float: return Vector2(D.hero.position.x, D.hero.position.z).distance_to(p)
func _seen() -> void:   # зөвхөн ойрын нь зурагдана
	var ok: bool = not gone and (aid == "" or not D.fight); horse.visible = ok and _far(Vector2(horse.position.x, horse.position.z)) < 17.0; body.visible = ok and _far(Vector2(body.position.x, body.position.z)) < 17.0; cage.visible = _far(F.NET) < 18.0
	for n in folk: n.visible = not gone and _far(Vector2(n.position.x, n.position.z)) < 17.0

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	told = maxf(0.0, told - d); _seen(); _alive(d); _chips(d); var h: Node3D = D.hero
	if D.trans >= 0.0 or h.lift > 0.02 or not D.spot.is_empty(): return
	_blade(h)
func _blade(h: Node3D) -> void:   # сэлмээр торыг цавчих
	if freed or not h.busy() or not D.DMG.has(h.act_name) or D.struck: return
	var g: float = h.act_t / h.LEN[h.act_name]; if g < 0.32 or g > 0.62: return
	var w := Vector3(F.NET.x - h.position.x, 0, F.NET.y - h.position.z); if w.length() > F.NET_R + 0.85 or h.global_basis.z.dot(w.normalized()) < 0.25: return
	D.struck = true
	if not D.quest.won.has("boss"):
		if told <= 0.0: told = 4.0; D.bag.say("", "Урт цагаан мангас харж байна. Эхлээд түүнийг ял")
		return
	net -= 1; _thud(at(out(F.NET_R, 0.0)) + Vector3(0, .6, 0)); if net <= 0: _open(); begin("free")
func _thud(p: Vector3) -> void: D.sparks.append([p, 0.0]); D.stop = 0.06; D.punch = 0.5; shiver = 1.0; for i in 4: _chip(p)
func _chip(p: Vector3) -> void: var n := MeshInstance3D.new(); n.mesh = D.foes.stuff.stone; n.material_override = D.foes.all[0].mat; n.scale = Vector3.ONE * randf_range(.3, .7); D.add_child(n); n.position = p; chips.append([n, Vector3(randf_range(-1.4, 1.4), randf_range(1.2, 2.8), randf_range(-1.2, 1.2)), 0.0])
func _chips(d: float) -> void:
	for c in chips.duplicate():
		c[2] += d; c[1].y -= 9.6 * d; c[0].position += c[1] * d; c[0].rotation += Vector3(7, 4, 5) * d
		if c[2] > 0.9: chips.erase(c); c[0].queue_free()
	if shiver > 0.0: shiver = maxf(0.0, shiver - d * 3.0); cage.position = at(F.NET) + Vector3(.035 * sin(shiver * 40.0) * shiver, 0, 0)
func _open() -> void:
	freed = true; part.netF_.visible = false; part.netS_.visible = true; for s in bars: s[1] = -1.0
	for i in 12: _chip(at(out(F.NET_R, 0.0)) + Vector3(randf_range(-.6, .6), randf_range(.2, 1.2), randf_range(-.4, .4)))
func _alive(d: float) -> void:   # амьсгалах, ойртсон хүн рүү харах. Хонгор, суларсан хүмүүсийг ard.gd хөдөлгөнө
	if lent or gone: return
	if not freed and cage.visible: for n in folk: n.vel = 0.0; _head(n, D.hero.position, d, 3.5); n.step(d)
	if horse.visible: horse.vel = 0.0; horse.gait = "graze" if _far(F.HORSE) > 5.0 else "idle"; horse.step(d)
func _head(n: Node3D, h: Vector3, d: float, r: float) -> void: var to := h - n.position; var y := clampf(wrapf(rad_to_deg(atan2(to.x, to.z)) - n.rotation_degrees.y, -180, 180), -55.0, 55.0) if to.length() < r else 0.0; n.tip = n.tip.lerp(Vector3(-8.0 if n in folk and n.duck > .5 and y != 0.0 else 0.0, y, 0), 1.0 - exp(-d * 3.0))
func _behind(n: Node3D) -> void: n.global_transform = body.global_transform; n.scale = Vector3.ONE * n.zoom; n.position += horse.global_basis * Vector3(0, .02, -.25)
func _vanish() -> void: away = false; gone = true; _seen()

# ---- тор нээгдсэний дараах яриа
func _calm() -> void:
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; D.jv = 0.0; D.hero.duck = 0.0; D.hero.lift = 0.0; D.bag.toast = []; D.hist.clear(); (D.trail.mesh as ImmediateMesh).clear_surfaces(); D.stop = 0.0
	if D.hero.armed: D.hero.act("sheath")
	elif D.hero.act_name != "": D.hero.act_name = ""
	aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = D.tilt
func begin(n: String) -> void:
	if not on: _calm()
	scene = n; on = true; t = 0.0; line = -1; var B: Node3D = D.munkh.body; if pair(): B.armed = false; B.duck = 0.0
	play = PLAY[n].filter(func(l): return l[6] == "" or pair()); for f in folk: f.duck = 0.0
	next(); D.ui.queue_redraw()
func L() -> Array: return play[line]
func who() -> RefCounted: return {"j": D.hero.face, "m": D.munkh.body.face, "w": folk[0].face}.get(L()[0])
func next() -> void:
	line += 1; t = 0.0; full = false; if line >= play.size(): _over(); return
	var l := L(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; for n in [H, B] + folk: n.face.hush()
	H.face.mood = l[2]; folk[0].face.mood = l[4]; if pair(): B.face.mood = l[3]; B.gesture(D.munkh.GEST[l[5]] if l[0] == "m" and l[5] != "" else {}); B.armed = l[0] == "hush"
	rows = D.munkh._wrap(l[1]); H.gesture({}); H.face.look = Vector2(0, -3) if l[0] == "hush" else Vector2(0.8, -0.6); B.face.look = Vector2(0, -3.0) if l[0] == "hush" else Vector2(0.8, 0.8)
	if l[0] != "hush": who().speak(l[1])
	D.ui.queue_redraw()
func _over() -> void:   # дууссан (эсвэл алгассан): шууд хавцлын ам руу
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; for n in [H, B] + folk: n.face.hush(); n.tip = Vector3.ZERO; n.face.look = Vector2.ZERO
	H.gesture({}); if pair(): B.gesture({}); B.armed = false; B.face.mood = "happy"
	H.face.mood = "calm"; for i in 3: folk[i].duck = 0.0; folk[i].face.mood = "smile"
	_leave(); if state == "wait": D.ard.begin("rumble", D.ard.lines("rumble"))
func _leave() -> void:   # тоглогчид удирдлагыг буцаана
	var H: Node3D = D.hero; var M: Node3D = D.munkh; on = false; scene = ""; H.vel = 0.0; H.position = D.field.solve(H.position); D.yaw = H.rotation_degrees.y; H.spr.clear()
	if pair(): M.body.position = D.field.solve(M.body.position); M.yaw = M.body.rotation_degrees.y; M.trail = [H.position]; M.run = Vector3.ZERO; M.body.spr.clear()
	D.look = H.position; D.peace = maxf(D.peace, 2.5); D.ui.queue_redraw()
func tap(p: Vector2) -> void:
	if D.munkh.skip_box().grow(8 * D.u()).has_point(p): _over()
	elif t > 0.2 and L()[0] != "hush":
		if not full: full = true; who().hush()
		else: next()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo: tap(D.munkh.skip_box().get_center() if ev.keycode == KEY_ESCAPE else Vector2.ZERO)
func _yaw(a: Vector3, b: Vector3) -> float: return rad_to_deg(atan2(b.x - a.x, b.z - a.z))
func act(d: float) -> void:   # demo.gd _process-оос зөвхөн энэ ажиллана
	t += d; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var k := 1.0 - exp(-d * 5.0); D.v = Vector3.ZERO; D.punch = 0.0
	for s in D.sparks: s[1] += d
	D.sparks = D.sparks.filter(func(s): return s[1] < 0.22); _chips(d); var l := L(); var hush: bool = l[0] == "hush"
	if hush and t > 2.0: next(); return
	if not hush and not full and not who().talking: full = true
	var jq := at(out(2.75, -.50)); var mq := at(out(2.45, -1.05)); var f := at(out(1.4, 0))
	for i in 3: if t > i * .25 or line > 0: D.munkh._go(folk[i], by_net(i), _yaw(by_net(i), jq), d, 0.9)
	D.munkh._go(H, jq, _yaw(jq, f), d, 2.2); if pair(): D.munkh._go(B, mq, _yaw(mq, f), d, 2.0)
	H.tip = H.tip.lerp(Vector3(14 if hush else 3, 0, 0), k); B.tip = B.tip.lerp(Vector3(16 if hush else -5, 0, 0), k); H.step(d); if pair(): B.step(d)
	for n in folk: if n.visible: n.step(d)
	_seen(); _camera(d); D.ui.queue_redraw()
func _camera(d: float) -> void:
	var c: String = L()[0]; var k := 1.0 - exp(-d * 3.4); var A: Vector3 = at(out(1.45, 0)) + Vector3(0, .62, 0); var f := 3.7; var r := 22.0; var up := 7.0
	if c == "j": A = D.hero.position + Vector3(0, .70, 0); f = 2.8; r = -92.0; up = 5.0
	elif c != "w": A = D.munkh.body.position + Vector3(0, .58, 0); f = 2.5; r = 176.0; up = 5.0
	if absf(r - turn) > 50.0: turn = r; aim = A; far = f; lift = up
	aim = aim.lerp(A, k); far = lerpf(far, f, k); turn = lerpf(turn, r, k); lift = lerpf(lift, up, k); D.ard.eye(aim, far, turn, lift)

# ---- зурах
func draw(ui: Control) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; for s in D.sparks: D.fx.spark(ui, s, k, 1.2)
	var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Алгасах", s.get_center(), 14)
	var l := L(); if l[1] != "": D.ard.box(ui, D.ard.TAG[l[0]], l[0] == "j", rows, l[1].length() if full else int(who().at), full, t)
func mark() -> void:   # газрын зураг дээр: тайраагүй тор
	if D.trans >= 0.0 or freed or not D.quest.won.has("boss"): return
	var p := at(F.NET) + Vector3(0, 1.65, 0); if p.distance_to(D.hero.position) < 8.0 and not D.cam.is_position_behind(p): D._text("!", D.at(p + Vector3(0, 0.04 * sin(Time.get_ticks_msec() * 0.005), 0)), 26, YELLOW)

# ---- сүүлийн тулаан: Ойн аваргын 2-р үе (foe_avarga.gd wind_grab, hold)
func fight_begin() -> void:
	horse.visible = false; body.visible = false
	aid = "ready" if saved() and D.mob.kind == "avarga" else ""; at_ = 0.0; if aid == "": return
	if away or freed: _vanish()   # замдаа хүмүүсээ хүргэчихсэн
	horse.land = Callable(); horse.root.rotation.x = 0.0; body.ride = true; ride = 1.0
func ready() -> bool: return aid == "ready"
func fight_end() -> void:
	if aid == "": return
	aid = ""; for p in pack: p.n.queue_free()
	pack.clear(); horse.land = F.height; body.armed = false; body.rush = 0.0; body.face.hush()
	_seen()
func _ride(x: float, z: float, v: float, d: float) -> float:   # морийг (x, z) рүү; үлдсэн зай
	var w := Vector3(x - horse.position.x, 0, z - horse.position.z); var r := w.length(); if r < 0.02: return 0.0
	run = run.slerp(w / r, 1.0 - exp(-d * 9.0)).normalized() if run.dot(w / r) > -0.9 else run.rotated(Vector3.UP, d * 9.0); horse.position += (run if r > 0.8 else w / r) * minf(v * d, r); horse.rotation.y = atan2(run.x, run.z); horse.vel = v; return r
func fight_step(d: float) -> void:
	if aid == "": return
	at_ += d; var m: Node3D = D.mob; var h: Node3D = D.hero
	if D.over > 0.0 and aid in ["stand", "lane"]:   # тулаан дууслаа: зогсоно
		horse.gait = "idle"; horse.vel = 0.0; horse.rotation.y = lerp_angle(horse.rotation.y, signf(m.position.x - horse.position.x) * .9, 1.0 - exp(-d * 4.0)); horse.step(d); body.rush = move_toward(body.rush, 0.0, d * 4.0); body.step(d); horse.seat(body); for p in pack: if p.w <= 0.0 and p.hp: p.hp = false; p.t = 0.0; p.v = 0.0; p.n.play("die")
		for p in pack: if not p.hp: p.t += d; p.n.fade(clampf(p.t / .6, 0.0, 1.0)); p.n.step(d); p.n.visible = p.t < .6
		return
	if aid == "ready":
		if D.foes.bound > 0 and m.act == "hold" and m.t > 0.45:
			aid = "in"; at_ = 0.0; side = signf(h.position.x - m.position.x); if side == 0.0: side = -1.0
			horse.position = Vector3(h.position.x + side * 7.5, 0, -0.95); run = Vector3(-side, 0, 0); horse.gait = "gallop"; horse.visible = true; body.visible = true; body.armed = true; body.face.mood = "angry"; body.rush = 1.0; body.spr.clear()
		return
	match aid:
		"in":
			var x := h.position.x + side * 0.30; if absf(horse.position.x - x) < 1.5 and body.act_name == "": body.act("hit3")
			if _ride(x, -0.80, 7.6, d) < 0.35 or at_ > 2.2:
				aid = "stand"; at_ = 0.0; horse.gait = "rear"; horse.vel = 0.0; if D.foes.bound > 0: D.unbind(); D.sparks.append([h.position + Vector3(0, .5, .2), 0.0]); D.sparks.append([h.position + Vector3(.15, .8, .2), 0.05]); D.stop = 0.10; D.punch = 1.0; D.foes.shake(0.9)
				D.foes.dust(h.position.x); body.face.speak(HELP[0 if gone else 1]); body.face.mood = "bold"; rows = D.munkh._wrap(HELP[0 if gone else 1])
		"stand":
			horse.vel = 0.0; horse.rotation.y = lerp_angle(horse.rotation.y, -side * PI / 2 * .75, 1.0 - exp(-d * 6.0)); if at_ > 1.05: horse.gait = "idle"
			if at_ > 1.9: aid = "lane"; run = horse.global_basis.z; goal = side * 4.4; _foe("navch", side * 3.4, 0.0); _foe("yast", -side * 3.6, 1.2)
		"lane":
			horse.gait = "gallop"; if _ride(goal, LANE, 4.6, d) < 0.7: goal = -goal
			for p in pack: _pack(p, d)
	if aid == "in" or aid == "lane": horse.gait = "gallop"
	horse.step(d); body.rush = move_toward(body.rush, 1.0 if horse.gait == "gallop" else 0.0, d * 4.0); body.vel = 0.0; body.step(d); horse.seat(body)
func _foe(k: String, x: float, w: float) -> void: var n: Node3D = D.foes.MAKE[k].new(); D.arena.add_child(n); n.visible = false; n.position = Vector3(x, 0, LANE - .35); pack.append({"n": n, "x": x, "w": w, "hp": true})
func _pack(p: Dictionary, d: float) -> void:   # ард талд орж ирэх мангасууд: Хонгор өнгөрөхдөө унагана
	var n: Node3D = p.n; p.w -= d; n.visible = p.w <= 0.0; if p.w > 0.0: return
	var dx: float = horse.position.x - n.position.x; n.rotation.y = signf(dx) * PI / 2 * .9
	if p.hp:
		if p.w < -0.35 and n.act != "run": n.play("run")
		if p.w > -0.35: n.lift = 0.5 * sin(-p.w / 0.35 * PI); n.fade(1.0 + p.w / 0.35)
		else: n.lift = 0.0; n.fade(0.0)
		if absf(dx) < 1.25 and p.w < -0.5 and body.act_name == "": body.act("hit1")
		if absf(dx) < 0.75 and p.w < -0.5: p.hp = false; p.t = 0.0; n.flash = 1.0; n.play("die"); p.v = -signf(dx) * 2.4; D.sparks.append([n.position + Vector3(0, .4, .2), 0.0])
	else:
		p.t += d; n.position.x += p.v * d * maxf(0.0, 1.0 - p.t * 1.6); n.fade(clampf((p.t - .4) / .5, 0.0, 1.0)); if p.t > 1.0: p.hp = true; p.w = randf_range(1.2, 2.4); n.position = Vector3(p.x + randf_range(-.4, .4), 0, LANE - .35); n.play("idle"); n.fade(1.0)
	n.step(d)
func fight_draw(ui: Control) -> void:   # Хонгорын үг: дэлгэцийн дээд хэсэгт, товчийг халхлахгүй
	if not aid in ["stand", "lane"] or at_ > 3.4 and aid == "lane" or rows.is_empty() or D.over > 0.0: return
	var k: float = D.u(); var s: String = HELP[0 if gone else 1]; var f := int(19 * float(D.ts()) * k); var w: float = D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 44 * k; var r := Rect2((D.size.x - w) / 2, 84 * k, w, 44 * k); D.munkh._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var g: Array = D.ard.TAG.h; var tag := Rect2(r.position.x + 16 * k, r.position.y - 17 * k, g[2] * k, 28 * k); D.munkh._box(ui, tag, g[1], YELLOW, 2.0, 14); D._text(g[0], tag.get_center(), 15); D._text(s, r.get_center() + Vector2(0, 4 * k), 19)
