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
const Yaria := preload("res://yaria.gd")
const PLAY := {
	"free": [
		["w", "Жангар! Бусдыг маань ойн гүн рүү авч явсан…", "wow", "wow", "sad", "", ""],
		["m", "Ээж, аав хоёр маань?", "calm", "wow", "wow", "self", "m"],
		["w", "Хамт яваа. Ээж чинь замдаа биднийг тайвшруулж исгэрч явсан.", "calm", "sad", "smile", "", "m"],
		["w", "Аав чинь чиний чавхны тухай ярьж, хүмүүсийг инээлгэсэн.", "smile", "smile", "smile", "", "m"],
		["hush", "", "sad", "sad", "calm", "", "m"]]}
const TOUGH := 2                     # торыг хэдэн цохилтоор тайрах
const F_LANE := -2.15                # тулааны талбарын ард талын зурвас: морь үүгээр давхина
const CATCH := {"uarmR": Vector3(-166, 0, -10), "farmR": Vector3(-14, 0, 0), "chest": Vector3(-7, 0, 0), "head": Vector3(-14, 0, 0)}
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
var aid := ""; var at_ := 0.0; var side := 1.0; var post := 0.0; var gripped := false; var beat := 0; var from_ := Vector3.ZERO; var hang := 0.0   # сүүлийн тулаан, доор
var thin: Array = []; var thick: Node3D; var sword: Node3D; var stone: Node3D; var parcel: Node3D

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
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; D.jv = 0.0; D.hero.duck = 0.0; D.hero.lift = 0.0; D.bag.hush(); D.hist.clear(); (D.trail.mesh as ImmediateMesh).clear_surfaces(); D.stop = 0.0
	if D.hero.armed: D.hero.act("sheath")
	elif D.hero.act_name != "": D.hero.act_name = ""
	aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = D.tilt
func begin(n: String) -> void:
	if not on: _calm()
	scene = n; on = true; t = 0.0; line = -1; var B: Node3D = D.munkh.body; if pair(): B.armed = false; B.duck = 0.0
	play = Yaria.fix(PLAY[n].filter(func(l): return l[6] == "" or pair())); for f in folk: f.duck = 0.0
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
func _over() -> void:   # дууссан: шууд хавцлын ам руу
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; for n in [H, B] + folk: n.face.hush(); n.tip = Vector3.ZERO; n.face.look = Vector2.ZERO
	H.gesture({}); if pair(): B.gesture({}); B.armed = false; B.face.mood = "happy"
	H.face.mood = "calm"; for i in 3: folk[i].duck = 0.0; folk[i].face.mood = "smile"
	_leave(); if state == "wait": D.ard.begin("rumble", D.ard.lines("rumble"))
func _leave() -> void:   # тоглогчид удирдлагыг буцаана
	var H: Node3D = D.hero; var M: Node3D = D.munkh; on = false; scene = ""; H.vel = 0.0; H.position = D.field.solve(H.position); D.yaw = H.rotation_degrees.y; H.spr.clear()
	if pair(): M.body.position = D.field.solve(M.body.position); M.yaw = M.body.rotation_degrees.y; M.trail = [H.position]; M.run = Vector3.ZERO; M.body.spr.clear()
	D.look = H.position; D.peace = maxf(D.peace, 2.5); D.ui.queue_redraw()
var hurry := false
func tap(_p: Vector2) -> void:
	if L()[0] == "hush": hurry = true
	elif t > .1:
		if not full: full = true; who().hush()
		else: next()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo: tap(Vector2.ZERO)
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
	var k: float = D.u(); for s in D.sparks: D.fx.spark(ui, s, k, 1.2)
	var l := L(); if l[1] != "": D.ard.box(ui, D.ard.TAG[l[0]], l[0] == "j", rows, l[1].length() if full else int(who().at), full, t)
func mark() -> void:   # газрын зураг дээр: тайраагүй тор
	if D.trans >= 0.0 or freed or not D.quest.won.has("boss"): return
	var p := at(F.NET) + Vector3(0, 1.65, 0); if p.distance_to(D.hero.position) < 8.0 and not D.cam.is_position_behind(p): D._text("!", D.at(p + Vector3(0, 0.04 * sin(Time.get_ticks_msec() * 0.005), 0)), 26, YELLOW)

# ---- сүүлийн тулаан, 2-р үе (docs/ZOHIOL.txt 8): saga.gd "aid1" (мориноосоо үсэрч, хоёр сэлмээрээ үндсийг тулна) -> тоглогч үндсээ тасална -> "aid2" (өвдөглөнө, бэлэг)
# aid: ready аварга Жангарыг ороохыг хүлээнэ, scene үзэгдэлд, brace бүдүүн үндсийг тулж байна, rest ард нь өвдөглөсөн, grip 3-р үед мөчрийг барьсан (яаран буцсан бол), fling шидэгдэж байна, out өвсөн дээр ухаангүй (тулаан дуустал; kino.gd "wake" сэрээнэ)
const TAPS := 8                      # **Түр**: үндсээ хэдэн даралтаар таслах
const GRIP := 4.6                    # **Түр**: мөчрийг хэдэн сек барих
const WARD := {"uarmL": Vector3(-80, 30, 0), "farmL": Vector3(-70, 0, 0), "uarmR": Vector3(-80, -30, 0), "farmR": Vector3(-70, 0, 0), "chest": Vector3(-8, 0, 0)}   # гараараа хаах
const HOLD_OUT := {"uarmL": Vector3(-74, 14, 0), "farmL": Vector3(-34, 0, 0), "handL": Vector3(-20, 0, 0)}   # бэлэг сунгах
var mz := 0.0                       # тулааны доторх үзэгдлийн шугам: x дагуу, z = mz (boss4.gd MID)
func fight_begin() -> void:
	mz = D.f3.mid.z
	horse.visible = false; body.visible = false; gripped = false; body.place("", 99.0); body.face.shut = false
	aid = "ready" if saved() and D.mob.kind == "avarga" else ""; at_ = 0.0; if aid == "": return
	if away or freed: _vanish()   # замдаа хүмүүсээ хүргэчихсэн
	horse.land = Callable(); horse.root.rotation.x = 0.0; body.land = Callable(); body.ride = true; ride = 1.0
func ready() -> bool: return aid == "ready"
func gift() -> bool: return D.ard.brought != 0          # Сонголт 3: хүмүүсийг хүргэж дуусгасан бол бэлэг
func can_grip() -> bool: return aid == "rest" and not gift() and not gripped
func fight_end() -> void:
	if aid == "": return
	aid = ""; _clear_roots(); if sword: sword.queue_free(); sword = null
	body.place("", 99.0); body.face.shut = false
	horse.land = F.height; body.land = F.height; body.ride = false; ride = 0.0; body.armed = false; body.act_name = ""; body.rush = 0.0; body.lift = 0.0; body.gesture({}); body.tip = Vector3.ZERO; body.face.hush(); _seen()
func _clear_roots() -> void:
	for r in thin: r.n.queue_free()
	thin.clear(); if thick: thick.queue_free(); thick = null
func fight_step(d: float) -> void:
	if aid == "" or aid == "scene": return
	at_ += d; var m: Node3D = D.mob
	match aid:
		"brace": _brace(d)
		"rest":
			if D.over > 0.0 and D.mhp <= 0.0: body.face.mood = "smile"
			body.step(d); horse.vel = 0.0; horse.step(d)
		"fling", "out": _flung(d); body.step(d); if horse.visible: horse.vel = 0.0; horse.step(d)
		"grip":
			var a: Vector3 = m.global_basis.z * Vector3(1, 0, 1); var p: Vector3 = m.position + a.normalized() * 1.45; var f := smoothstep(0.0, .42, at_); body.position = from_.lerp(p, f); body.lift = .9 * sin(f * PI); body.rotation.y = lerp_angle(body.rotation.y, atan2(-a.x, -a.z), 1.0 - exp(-d * 12.0))
			if f >= 1.0 and body.act_name != "cross": body.act("cross"); D.foes.shake(.9); D.foes.dust(p.x, p.z); D.sparks.append([p + Vector3(0, 1.0, 0), 0.0]); D.duu.play("clank", 1.0, .8)
			if f >= 1.0: body.position.x += .010 * sin(at_ * 52.0)
			body.step(d); horse.step(d); if m.act != "pinned" and at_ > .6: _fling()
func grip() -> void: aid = "grip"; gripped = true; at_ = 0.0; from_ = body.position; body.act_name = ""; body.face.mood = "angry"
func _lair() -> Vector3: var o := Vector3(side * .80, 0, -.60); var p: Vector3 = D.f3.mid + o * (D.f3.R - 1.15); return Vector3(p.x, F.height(p.x, p.z), p.z)   # шидэгдэж унах өвс
func _fling() -> void:   # хөөрнө: тоос, навч, сүүдэр доргино
	var keep := aid == "scene"; aid = "scene" if keep else "fling"; at_ = 0.0; fly = 0; from_ = body.position; body.gesture({}); body.act_name = ""; body.shine = 0.0; body.place("lie", 4.2); body.face.hush(); body.face.mood = "wow"
	D.foes.shake(1.6); D.punch = 1.0; D.foes.dust(from_.x, from_.z); D.sparks.append([from_ + Vector3(0, .8, .15), 0.0]); D.duu.play("slam", 1.0, .9); D.duu.play("swing_big", .9); for q in 5: D.fx.burst(from_ + Vector3(0, .3 + q * .15, 0), Vector3(side * .8, .8, -.5), "navch", 4, 2.0)
func _flung(d: float) -> void:   # нум татаж нисээд, нэг ойж, гулсаж зогсоно
	var b := _lair(); var w := b - from_; var f := at_ / .78
	if f < 1.0: body.position = from_ + w * (.86 * f); body.lift = 1.22 * sin(f * PI) + .25 * (1.0 - f); body.rotation.y += side * d * 6.5 * (1.0 - f * .5); body.vel = 0.0; return
	if fly == 0: fly = 1; body.armed = false; body.face.mood = "calm"; body.face.shut = true; D.foes.shake(1.0); D.foes.dust(body.position.x, body.position.z); D.duu.play("land", 1.0, .6); D.duu.play("leaf", .8, .9); for q in 4: D.fx.burst(body.position + Vector3(0, .1, 0), Vector3(cos(q * 1.6), .9, sin(q * 1.6)), "navch", 5, 1.5)
	var g := clampf((at_ - .78) / .42, 0.0, 1.0); body.position = from_ + w * lerpf(.86, 1.0, 1.0 - pow(1.0 - g, 2.0)); body.lift = .20 * sin(g * PI); body.rotation.y += side * d * 2.6 * (1.0 - g); body.vel = 0.0; if g >= 1.0: body.lift = 0.0; if aid == "fling": aid = "out"
var fly := 0
func _rest() -> void:   # ард, хажууд нь морь нь
	aid = "rest"; at_ = 0.0; var c: Vector3 = D.f3.mid; var o := Vector3(side * .80, 0, -.60); var g := func(r: float, z: float) -> Vector3: var p: Vector3 = c + o * r + Vector3(z, 0, 0); return Vector3(p.x, F.height(p.x, p.z), p.z)
	body.ride = false; body.position = g.call(D.f3.R - .7, 0.0); body.rotation.y = atan2(-o.x, -o.z); body.lift = 0.0; body.vel = 0.0; body.gesture({}); body.tip = Vector3.ZERO; body.armed = true; body.act("kneel"); body.act_t = 9.0; body.face.hush(); body.face.mood = "calm"; body.visible = true
	horse.position = g.call(D.f3.R + .1, side * .9); horse.rotation.y = -side * .9; horse.gait = "idle"; horse.vel = 0.0; horse.visible = true

# ---- тулааны доторх үзэгдэл. post: Хонгорын зогсох x, side: аваргаас Жангар руу
func aid_begin(n: String) -> void:
	var m: Node3D = D.mob; var h: Node3D = D.hero
	if n == "aid1":
		aid = "scene"; side = signf(h.position.x - m.position.x); if side == 0.0: side = -1.0
		m.position = Vector3(D.f3.mid.x - side * 1.4, 0, mz); h.position = Vector3(m.position.x + side * 2.75, 0, mz); h.rotation.y = -side * PI / 2; D.yaw = -90.0 * side; D.coil.position = h.position; post = h.position.x - side * .92; m.rotation.y = side * 1.4; m.plant()
		h.armed = false; h.act_name = ""; h.face.mood = "angry"; if sword == null: _drop_sword()
		sword.visible = true; sword.position = _lies(); sword.rotation = Vector3(0, side * .5, 0); _clear_roots(); body.visible = false; horse.visible = false; body.act_name = ""; body.armed = false; body.ride = true; D.munkh.body.position = Vector3(h.position.x + side * .95, 0, mz + D.sling.LANE)
	else: aid = "scene"; h.face.mood = "bold"
func _lies() -> Vector3: return Vector3(D.hero.position.x + side * .62, .05, mz + .42)
func _drop_sword() -> void:   # гараас нь унасан сэлэм: дүрийнхтэй ижил загвар, төвөө тойрч эргэнэ
	sword = Node3D.new(); add_child(sword); var q: MeshInstance3D = D.hero.part.sword; var b: AABB = q.mesh.get_aabb(); var hub := Node3D.new(); sword.add_child(hub)
	var n := MeshInstance3D.new(); n.mesh = q.mesh; n.material_override = q.material_override if q.material_override else q.get_active_material(0); hub.add_child(n); n.position = -b.get_center()
	if b.size.y > maxf(b.size.x, b.size.z): hub.rotation = Vector3(0, 0, PI / 2)
	elif b.size.z > b.size.x: hub.rotation = Vector3(0, PI / 2, 0)
func aid_enter(k: String) -> void:   # мөр солигдоход
	at_ = 0.0; beat = 0
	if k in ["bold", "cut", "cross", "beg", "kneel"]:   # өмнөх хэсгийг дарж алгассан бол: газар дээрээ зогссон, үндэс тасарсан байна
		if body.ride or body.lift > 0.0 or body.act_name == "draw" and absf(body.position.x - post) > .05: _stand(); horse.visible = false
		if D.saga.name_ == "aid2":
			D.unbind(); if thick: _shatter()
			for r in thin: if r.dead < 0.0: r.dead = 0.0
			if k == "bold" and body.act_name == "cross": body.act_name = ""; body.shine = 0.0
	match k:
		"vain": D.munkh.body.armed = true; D.munkh.body.gesture(D.sling.AIM); D.munkh.body.face.mood = "angry"; stone = null
		"ride": horse.position = Vector3(D.hero.position.x + side * 7.2, 0, mz - .95); run = Vector3(-side, 0, 0); horse.rotation.y = -side * PI / 2; horse.gait = "gallop"; horse.visible = true; body.visible = true; body.ride = true; body.armed = false; body.act_name = ""; body.face.mood = "angry"; body.rush = 1.0; body.spr.clear(); body.lift = 0.0
		"kneel": body.act("kneel")
		"down": at_ = 9.0
		"offer":   # зүүн сэлмээ үүрээд, өврөөсөө жижиг боодол гаргана
			body.gesture(HOLD_OUT); body.part.swordL.visible = false; body.part.hiltL.visible = true; parcel = Node3D.new(); body.sk.add_child(parcel)
			for w in [[.052, Color(.80, .52, .24), Vector3.ZERO], [.020, Color(.86, .22, .16), Vector3(0, .05, 0)]]: var n := MeshInstance3D.new(); var b := SphereMesh.new(); b.radius = w[0]; b.height = w[0] * 1.7; b.radial_segments = 12; b.rings = 6; n.mesh = b; var q := StandardMaterial3D.new(); q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; q.albedo_color = w[1]; n.material_override = q; n.position = w[2]; parcel.add_child(n)
func _stand() -> void:   # буусан байр
	body.ride = false; ride = 0.0; body.rush = 0.0; body.lift = 0.0; body.armed = true; body.position = Vector3(post, 0, mz + .10); body.rotation.y = -side * PI / 2 * .86; body.visible = true
func aid_step(k: String, t: float, d: float) -> void:
	at_ += d; var h: Node3D = D.hero; var M: Node3D = D.munkh.body; var m: Node3D = D.mob; body.tip = Vector3.ZERO
	match k:
		"vain":
			if beat == 0: M.armed = true; M.gesture(D.sling.AIM); M.rotation.y = lerp_angle(M.rotation.y, -side * 1.26, 1.0 - exp(-d * 12.0))   # энэ кадрт sling.gd дохиог нь буулгадаг
			if beat == 0 and t > .80: beat = 1; M.gesture({}); from_ = M.position + Vector3(-side * .3, .72, .1); stone = D.foes._thing("stone", from_, 1.3); D.duu.play("sling", .8)
			if stone: var f := (t - .80) / .34; var p: Vector3 = m.position + Vector3(side * .5, 1.75, .3); stone.position = from_.lerp(p, minf(f, 1.0)) if f < 1.0 else p + Vector3(side * 1.5 * (f - 1.0), .5 * (f - 1.0) - 1.6 * pow(f - 1.0, 2.0), .3); if beat == 1 and f >= 1.0: beat = 2; D.nums.append([p + Vector3(0, .2, 0), "хатуу", 0.0, Color(.75, .75, .78)]); D.duu.play("clank", .8); M.face.mood = "scared"
		"ride":
			var x0: float = h.position.x + side * .15; var gone_: bool = horse.position.x * side < x0 * side
			if beat == 0 and gone_: beat = 1; at_ = 0.0; body.ride = false; ride = 0.0; body.rush = 0.0; from_ = body.position; body.act("draw"); D.duu.play("jump", .8); D.duu.play("neigh", .7)
			_ride(m.position.x - side * 7.5 if beat > 0 else x0 - side * 2.0, mz + (F_LANE if beat > 0 else -.95), 7.4, d); horse.gait = "gallop"; horse.step(d); if horse.position.x * side < (m.position.x - side * 5.5) * side: horse.visible = false
			if beat == 0: body.vel = 0.0; horse.seat(body)
			elif beat < 3:
				var f := minf(1.0, at_ / .62); body.position = from_.lerp(Vector3(post, 0, mz + .10), f); body.position.y = lerpf(from_.y, 0.0, f); body.lift = 0.0 if f >= 1.0 else .26 * sin(f * PI) + .03; body.rotation.y = lerp_angle(body.rotation.y, -side * PI / 2 * .86, 1.0 - exp(-d * 14.0)); if f >= 1.0 and beat == 1: beat = 3; _stand(); D.foes.dust(post, mz); D.foes.shake(.6); D.duu.play("land", 1.0, .8)
		"cut":   # нэгийг нь цавчихад хоёр нь ургана
			if beat == 0 and t > .05: beat = 1; _grow(.62, 0.0)
			if beat == 1 and t > .30: beat = 2; body.act("hit1")
			if beat == 2 and t > .48: beat = 3; _chop(0); _grow(.62, .30); _grow(.74, -.34)
			if beat == 3 and t > .98: beat = 4; body.act("hit2")
			if beat == 4 and t > 1.15: beat = 5; _chop(1); _grow(.52, .42); _grow(.88, .10)
			if beat == 5 and t > 1.60: beat = 6; body.act("spin")
			if beat == 6 and t > 1.92: beat = 7; _chop(2); _chop(3); _chop(4); _grow(.66, -.30); _grow(.92, -.44)
		"cross":
			if beat == 0: beat = 1; _heavy(); D.duu.play("avarga_s", .9)
			if beat == 1 and t > .42: beat = 2; body.act("cross")
			if beat == 2 and t > .74: beat = 3; D.stop = 0.0; D.foes.shake(1.4); D.foes.dust(post, mz); D.duu.play("clank", 1.0, .7); D.duu.play("slam", .9); D.sparks.append([Vector3(post - side * .25, 1.0, mz + .35), 0.0]); D.sparks.append([Vector3(post - side * .2, 1.15, mz + .3), .05])
			if beat == 3 and t > 1.15: beat = 4; D.duu.play("avarga", .6, .8); D.foes.shake(.9)   # дотор нь нэг юм архирах шиг болоод чимээгүй болно
			if beat == 4: body.shine = sin(clampf((t - 1.15) / .75, 0.0, 1.0) * PI)
		"throw":
			var g := _lies(); var c := Vector3(g.x + side * .12, 0, mz + .22)
			if t < .55: D.munkh._go(M, c, rad_to_deg(-side * PI / 2 * .8), d, 3.4); M.duck = smoothstep(.25, .5, t) * .9
			elif beat == 0: beat = 1; M.duck = .5; M.gesture(CATCH); sword.position = c + Vector3(0, .5, .1)
			if t >= .55 and t < .86: M.vel = 0.0; M.duck = move_toward(M.duck, 0.0, d * 3.0); sword.position = M.position + Vector3(-side * .10, .45 + .5 * smoothstep(.55, .86, t), .12); sword.rotation = Vector3(0, 0, 1.2 * side)
			if beat == 1 and t >= .86: beat = 2; from_ = sword.position; D.duu.play("swing", .9); M.face.mood = "bold"
			if beat == 2: var f := minf(1.0, (t - .86) / .42); sword.position = from_.lerp(h.position + Vector3(-side * .05, 1.22, .12), f) + Vector3(0, .22 * sin(f * PI), 0); sword.rotation.z = 1.2 * side + side * f * TAU * 1.5; if f >= 1.0: beat = 3; _caught()
			if t > .95 and t < 1.7: h.gesture(CATCH)
			if beat == 3 and t > 1.75: M.gesture({})
		"loose":
			if beat == 0: beat = 1; h.act("spin"); D.duu.play("swing_big", 1.0)
			if beat == 1 and t > .24: beat = 2; D.unbind(); D.foes.shake(1.2); D.punch = 1.0; for q in 5: D.fx.burst(h.position + Vector3(0, .25 + q * .16, .1), Vector3(cos(q * 1.3), .5, sin(q * 1.3)), "navch", 5, 1.6)
			if beat == 2 and t > .55: beat = 3; for r in thin: r.dead = 0.0
			if beat == 3 and t > .62: beat = 4; _shatter()
			if beat >= 4 and t > .75 and body.act_name == "cross": body.act_name = ""; body.shine = 0.0
		"fling":
			if beat == 0: beat = 1; body.act_name = ""; D.duu.play("avarga_s", .8)
			if beat == 1: body.face.mood = "wow"; body.rotation.y = lerp_angle(body.rotation.y, -side * PI / 2, 1.0 - exp(-d * 9.0)); if t > .30: body.gesture(WARD)
			if beat == 1 and t > .62: beat = 2; m.play("sweep"); D.duu.play("swing_big", 1.0, .7)
			if beat == 2 and t > .74: beat = 3; _fling(); M.face.mood = "scared"; h.face.mood = "angry"
			if beat == 3: _flung(d); var v := body.position - h.position; h.rotation.y = lerp_angle(h.rotation.y, atan2(v.x, v.z), 1.0 - exp(-d * 5.0)); v = body.position - M.position; M.rotation.y = lerp_angle(M.rotation.y, atan2(v.x, v.z), 1.0 - exp(-d * 8.0))
		"down":
			if beat == 0: beat = 1; if fly == 0: _fling(); body.place("lie", 99.0)
			at_ = maxf(at_, 9.0); _flung(d); var v: Vector3 = body.position - m.position; body.rotation.y = atan2(v.x, v.z) - side * 1.25
			if t > .9: h.rotation.y = lerp_angle(h.rotation.y, -side * PI / 2, 1.0 - exp(-d * 9.0)); h.face.mood = "angry"
		"charm": if t > .25 and beat == 0: beat = 1; D.hp = D.bag.stat("hp"); D.duu.play("done", .9); D.nums.append([h.position + Vector3(0, .95, 0), "Амь дүүрэн", 0.0, Color(.6, 1.0, .5)])
	if k in ["cross", "brace"] and body.act_name == "cross" or k == "throw" or k == "" and body.act_name == "cross": _tremble()
	_roots(d); if k != "ride": body.vel = 0.0
	if parcel and k == "charm": parcel.queue_free(); parcel = null; body.gesture({}); body._left()
	if parcel: parcel.position = body.sk.get_bone_global_pose(body.rest.handL) * Vector3(0, -.06, .05); parcel.scale = Vector3.ONE * smoothstep(.1, .5, t)
	body.step(d); if stone and k != "vain": stone.queue_free(); stone = null
func _tremble() -> void: body.position.x = post + .011 * sin(at_ * 47.0) + .006 * sin(at_ * 71.0); body.tip = Vector3(3.0 * sin(at_ * 39.0), 0, 0)
func _brace(d: float) -> void: _tremble(); _roots(d); body.face.mood = "angry"; body.step(d)
func _caught() -> void: sword.visible = false; D.hero.armed = true; D.hero.gesture({}); D.hero.face.mood = "bold"; D.punch = .5; D.sparks.append([D.hero.position + Vector3(0, 1.2, .2), 0.0]); D.duu.play("clank", .7, 1.5)
func aid_done(n: String) -> void:   # дууссан: үлдэх төлөв
	var h: Node3D = D.hero; var M: Node3D = D.munkh.body; if stone: stone.queue_free(); stone = null
	if parcel: parcel.queue_free(); parcel = null
	h.gesture({}); h.armed = true; body.gesture({}); body._left(); body.face.hush(); body.shine = 0.0; sword.visible = false; M.gesture({}); M.duck = 0.0; M.armed = true
	if n == "aid1":
		aid = "brace"; at_ = 0.0; horse.visible = false; if body.act_name != "cross": _stand(); body.act("cross"); body.act_t = 9.0
		if thick == null: _heavy(); hang = 9.0
		if thin.size() < 2: _grow(.66, -.30); _grow(.92, -.44)
		D.bind(TAPS); D.mob.play("hold"); D.foes.call_out("Цохих дарж үндсээ тасал!" if not D.pad.keys else "Цохиж үндсээ тасал!")
	else:
		if gift(): D.hp = D.bag.stat("hp")
		D.unbind(); _clear_roots(); if not gift(): _rest()
		else: aid = "out"; if fly == 0: _fling(); aid = "fling"
		if gift(): at_ = 9.0; body.place("lie", 99.0); body.rotation.y = atan2(_lair().x - D.mob.position.x, _lair().z - D.mob.position.z) - side * 1.25; h.rotation.y = -side * PI / 2
		D.foes.call = ["", 9.0]; D.mob.play("stun"); D.mob.daze = 1.6; D.f3.cool = 1.0
# үндэс: нимгэн нь ургаж, цавчуулна; бүдүүн нь дээрээс буун дарна
func _grow(x: float, z: float) -> void: var n: Node3D = D.foes._thing("root", Vector3(post - side * x, -1.2, mz + z)); n.scale = Vector3.ONE * randf_range(.62, .80); n.rotation = Vector3(0, randf() * TAU, side * .25); thin.append({"n": n, "t": 0.0, "dead": -1.0}); D.duu.play("creak", .5, 1.3)
func _chop(i: int) -> void:
	if i >= thin.size() or thin[i].dead >= 0.0: return
	thin[i].dead = 0.0; var p: Vector3 = thin[i].n.position; D.sparks.append([Vector3(p.x, .6, p.z + .2), 0.0, 1, Vector2(-side, .6)]); D.duu.play("chop", .9); D.foes.dust(p.x, p.z); D.punch = .4; D.foes.shake(.35)
func _heavy() -> void: thick = D.foes._thing("root", Vector3.ZERO); thick.scale = Vector3(1.75, 1.9, 1.75); hang = 0.0
func _roots(d: float) -> void:
	for r in thin:
		r.t += d; var up := smoothstep(0.0, .16, r.t); if r.dead >= 0.0: r.dead += d; r.n.rotation.z += side * d * 5.0; up = 1.0 - smoothstep(.0, .35, r.dead)
		r.n.position.y = -1.0 * (1.0 - up); r.n.visible = r.dead < .4
	if thick:   # газраас ургаж, Жангар руу унана: Хонгор толгой дээрээ тулж авна
		hang += d; var up := smoothstep(0.0, .40, hang); var f := smoothstep(.50, .74, hang); f = f * f; thick.position = Vector3(post - side * 1.18, -2.3 * (1.0 - up), mz + .02); thick.rotation = Vector3(0, 0, side * (-.25 + .95 * f + .012 * sin(hang * 43.0) * float(f >= 1.0)) * -1.0)
func _shatter() -> void:   # хурааж авсан хүч тасарч, бүх үндэс унана
	if thick: for i in 7: D.foes.bits.append({"n": D.foes._thing("stone", Vector3(lerpf(post - side * 1.1, post, i / 6.0), .3 + .16 * i, mz + .1), randf_range(.8, 1.6)), "v": Vector3(randf_range(-1.4, 1.4), randf_range(.6, 2.2), randf_range(-.4, 1.0)), "t": 0.0})
	if thick: thick.queue_free(); thick = null; D.foes.shake(1.0); D.duu.play("crack", .9)
func aid_view(k: String, who: String) -> Array:   # [хараа, зай, эргэлт, налуу]
	var h: Vector3 = D.hero.position; var M: Vector3 = D.munkh.body.position; var s := side; var q := Vector3(post, 0, mz)
	match k:
		"vain": return [M + Vector3(-s * .55, .70, 0), 4.0, -32.0 * s, 5.0] if beat == 0 else [Vector3(h.x - s * .9, 1.05, mz), 6.4, -14.0 * s, 4.0]
		"ride": return [Vector3(lerpf(h.x, post, .5) + s * .35, .95, mz), 6.0, -16.0 * s, 5.0]
		"bold", "beg": return [q + Vector3(s * .16, .82, 0), 2.9 if k == "bold" else 3.5, -34.0 * s, 1.0]
		"cut": return [q + Vector3(-s * .28, .72, 0), 4.6, 14.0 * s, 5.0]
		"cross": return [q + Vector3(-s * .30, .98, 0), 4.5, -22.0 * s, -3.0]
		"throw": return [Vector3(h.x + s * .12, .84, mz), 4.7, -20.0 * s, 6.0]
		"loose": return [Vector3(h.x - s * .45, .85, mz), 5.0, -8.0 * s, 6.0]
		"kneel", "offer": return [q + Vector3(s * .10, .62, 0), 2.9, -40.0 * s, 2.0]
		"fling": return [Vector3(lerpf(h.x, post, .5) + s * (.2 + (1.1 * smoothstep(0.0, .66, at_) if beat >= 3 else 0.0)), 1.0 + .25 * float(beat >= 3), mz - .3), 6.3, 24.0 * s, 4.0]
		"down": var p := _lair(); var v: Vector3 = p - D.mob.position; return [(p + D.kino.head(body)) * .5 + Vector3(0, .36, 0), 2.25 + .22 * minf(D.saga.t, 2.0), rad_to_deg(atan2(v.x, v.z)) + 7.0 * s, 9.0]
		"charm": return [h + Vector3(-s * .3, .72, 0), 3.3, -30.0 * s, 4.0]
	return [Vector3(h.x, .8, mz), 5.0, 0.0, 5.0]
func fight_draw(ui: Control) -> void:   # сахиус: амь нөхөгдөх мөчид алтан цагираг
	if aid != "scene" or not D.saga.on or D.saga.L()[6] != "charm": return
	var k: float = D.u(); var f: float = clampf((D.saga.t - .25) / 1.1, 0.0, 1.0); var p: Vector2 = D.at(D.hero.position + Vector3(0, .72, 0)); if f <= 0.0 or f >= 1.0: return
	for i in 3: var g := fposmod(f * 1.6 - i * .22, 1.0); ui.draw_arc(p, (24.0 + 92.0 * g) * k, 0, TAU, 56, Color(1.0, .84, .40, (1.0 - g) * .8), (7.0 - 4.0 * g) * k, true)
func _ride(x: float, z: float, v: float, d: float) -> float:   # морийг (x, z) рүү; үлдсэн зай
	var w := Vector3(x - horse.position.x, 0, z - horse.position.z); var r := w.length(); if r < 0.02: return 0.0
	run = run.slerp(w / r, 1.0 - exp(-d * 9.0)).normalized() if run.dot(w / r) > -0.9 else run.rotated(Vector3.UP, d * 9.0); horse.position += (run if r > 0.8 else w / r) * minf(v * d, r); horse.rotation.y = atan2(run.x, run.z); horse.vel = v; return r
