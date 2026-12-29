# Хонгор: баригдсан гурван хүнийг торноос гаргах, ороонгонд орооцолдсон морь, гурван үндэс, том мангас, «Туулийн хуудас», хүмүүсийг морьтойгоо авч явах, Ойн аваргын 2-р үед орж ирэх (docs/ZOHIOL.txt 4.2, 4.3, 5). D = demo.gd
# Хоёр ажил бие даасан: freed (тор тайрагдсан; Урт цагаан мангасыг ялсны дараа л тайрагдана) ба state: wait -> root (үндэс тайрна) -> saved (морь суларсан). Хоёулаа болмогц хүмүүсийг авч явна: away -> gone.
# Үзэгдэл scene: free, meet, beast, after, page, mount, go. Байрлал field.gd GLEN, HORSE, THORN, RED, NET; загвар env/tor.glb (tools/build_tor.py), env/mori.glb (horse.gd), дүр d3/hongor3d.gd, d3/hun3d.gd (хүмүүс түр загвар)
extends Node3D
const H3 := preload("res://d3/hongor3d.gd")
const N3 := preload("res://d3/hun3d.gd")
const Horse := preload("res://horse.gd")
const F := preload("res://field.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
# мөр: [хэн: h Хонгор, j Жангар, m Мөнх, w эмэгтэй, hush чимээгүй; бичвэр; Жангарын, Мөнхийн, Хонгорын (free-д эмэгтэйн) сэтгэл; дохио; хэрэгтэй хүн: m Мөнх дагаж яваа, t Алтанцээжтэй уулзсан, p хүмүүс суларсан, n хүмүүс суллагдаагүй]
const PLAY := {
	"free": [
		["w", "Жангар! Бусдыг маань ойн гүн рүү авч явсан…", "wow", "wow", "sad", "", ""],
		["m", "Дунд нь хөх алчууртай эмэгтэй байсан уу? Исгэрдэг?", "calm", "wow", "wow", "self", "m"],
		["w", "Байсан. Тэр замдаа биднийг тайвшруулж исгэрч явсан.", "calm", "sad", "smile", "", "m"],
		["hush", "", "sad", "sad", "calm", "", "m"]],
	"meet": [
		["h", "Та… Жангар мөн үү? Алтанцээж таныг хүлээ гэсэн юм.", "wow", "wow", "shy", "shy", ""],
		["h", "Уучлаарай, танаас нэг юм гуйж болох уу?", "calm", "wow", "shy", "ask", ""],
		["h", "Морь маань ороонгонд орооцолдчихоод…", "wow", "wow", "sad", "point", ""],
		["m", "Энэ үнэхээр баатар мөн үү?", "calm", "doubt", "shy", "self", "m"]],
	"after": [
		["m", "…Мөн юм байна.", "smile", "wow", "smile", "", "m"],
		["h", "Аврагдсан хүмүүсийг би морьтойгоо аюулгүй газар хүргэе. Чи цаашаа яв.", "calm", "happy", "bold", "self", "p"],
		["h", "Тэнд хүмүүс хашигдсан байна. Чи тэднийг суллавал би морьтойгоо аюулгүй газар хүргэе.", "calm", "happy", "bold", "point", "n"],
		["j", "Алтанцээж чамд тэгж хэлсэн үү?", "calm", "calm", "calm", "open", "t"],
		["h", "Үгүй. Тэр зөвхөн хүлээ гэсэн.", "calm", "calm", "calm", "", "t"],
		["h", "Хүмүүсийн төлөө ганцаараа ой руу орсон хүн байна. Надад тэр хангалттай.", "smile", "happy", "smile", "self", ""]],
	"go": [["h", "Аврагдсан хүмүүсийг би морьтойгоо аюулгүй газар хүргэе. Чи цаашаа яв.", "smile", "happy", "bold", "", ""]]}
const PAGE := ["Хонгор", ["Туульд гардаг", "Жангарын хамгийн дотны анд. Багадаа ичимхий хүү байсан ч тулаанд «Арслан» нэрийг олжээ."], ["Бидний зохиосон", "Ойд морио аврахыг гуйсан нь."]]
const HELP := ["Хүмүүс чинь аюулгүй! Чи үргэлжлүүл!", "Би ирлээ! Чи үргэлжлүүл!"]
const TOUGH := 2                     # тор, үндэс бүрийг хэдэн цохилтоор тайрах
const LEAP := F.GLEN + Vector2(1.2, -4.0)   # том мангас үсрэн гарах газар, буух газар
const LAND := F.GLEN + Vector2(-1.35, -1.25)
const HOME := Vector2(1.6, -132.0)   # хүмүүсийг ийш нь (өмнө зүг рүү) авч явна
const PACE := 1.3
const LANE := -2.15                  # тулааны талбарын ард талын зурвас
var D: Node
var lent := false                    # ойн захад road.gd хөдөлгөж байна
var state := "wait"; var freed := false; var gone := false; var scene := ""; var on := false
var body: Node3D; var horse: Node3D; var folk: Array = []; var beast: Node3D
var stage := Node3D.new(); var glen := Node3D.new(); var cage := Node3D.new()
var part := {}; var knots: Array = []; var vines: Array = []; var left: Array = [TOUGH, TOUGH, TOUGH]; var net := TOUGH; var shut: Array = []; var bars: Array = []; var pegs: Array = []; var bulk: Array = []
var play: Array = []; var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var told := 0.0
var aim := Vector3.ZERO; var far := 5.0; var turn := 0.0; var lift := 30.0; var jolt := 0.0; var hold := 0.0
var chips: Array = []; var shiver := {}; var ride := 0.0; var from := Vector3.ZERO; var struck := false
var away := false; var path: PackedVector2Array = []; var run := Vector3.ZERO
# сүүлийн тулаан: "" байхгүй, ready хүлээж байна, in давхиж орж ирнэ, stand үндсийг тасалж хэлнэ, lane ард нь тулалдана
var aid := ""; var at_ := 0.0; var side := 1.0; var pack: Array = []; var goal := 0.0

func at(q: Vector2) -> Vector3: return Vector3(q.x, F.height(q.x, q.y), q.y)
func dir_net() -> Vector2: return (F.BOSS_SPOT - F.NET).normalized()
func out(a: float, b: float) -> Vector2: var n := dir_net(); return F.NET + n * a + Vector2(-n.y, n.x) * b   # торны урд a м, хажуу тийш b м
func _ready() -> void:
	D.field.add_child(stage); stage.add_child(glen); stage.add_child(cage); var g: Node3D = load("res://env/tor.glb").instantiate()
	for m in g.find_children("*", "MeshInstance3D", true, false): part[String(m.name)] = m.mesh
	g.free()
	for i in 3: knots.append(D.field._prop(part.root, at(F.THORN[i]), "menhir", glen)); vines.append(D.field._prop(part["vine%d" % i], at(F.HORSE), "menhir", glen)); D.field._block(F.THORN[i], .24, 1.0, false); pegs.append(D.field.solid[-1])
	cage.position = at(F.NET); cage.rotation.y = atan2(dir_net().x, dir_net().y)
	for n in ["netF", "netB", "netS"]: part[n + "_"] = D.field._prop(part[n], Vector3.ZERO, "menhir", cage)
	part.netS_.visible = false
	for i in 16: var a := i * TAU / 16; var q: Vector3 = cage.transform * Vector3(sin(a) * F.NET_R, 0, cos(a) * F.NET_R); D.field._block(Vector2(q.x, q.z), .22, 1.6, false); if cos(a) > .1: bars.append(D.field.solid[-1])
	for q in [[F.HORSE + Vector2(-.25, .15), .34], [F.HORSE + Vector2(.25, -.15), .34], [F.RED, .24]]: D.field._block(q[0], q[1], 1.2, false); bulk.append(D.field.solid[-1])
	horse = Horse.new(); add_child(horse); horse.land = F.height; horse.position = at(F.HORSE); horse.rotation_degrees.y = F.HORSE_YAW; horse.gait = "stuck"
	body = H3.new(); add_child(body); _dress(body); body.position = at(F.RED); body.rotation_degrees.y = -20.0; body.gesture(H3.POSE.pet)
	for i in 3: var n: Node3D = N3.make(i); stage.add_child(n); _dress(n); folk.append(n); n.duck = .8; n.position = at(F.NET + [Vector2(-.18, .38), Vector2(-.42, -.32), Vector2(.42, .02)][i]); n.rotation_degrees.y = 46.0 + [0, -14, 10][i]; n.face.mood = "sad"
	for n in folk + [body]: n.step(0.01)
	horse.step(0.01); _seen()
func _dress(n: Node3D) -> void: n.set_process(false); n.land = F.height; for m in n.part: D.munkh._share(n.part[m], D.hero.part.get(m, D.hero.part.body))
func keep() -> Dictionary: return {"state": state, "freed": freed, "gone": gone or away, "left": left, "net": net}
func restore(d: Dictionary) -> void:
	var L: Array = d.get("left", left); if L.size() == 3: for i in 3: left[i] = int(L[i])
	net = int(d.get("net", TOUGH)); state = d.get("state", "wait"); if saved(): left = [0, 0, 0]
	for i in 3: if left[i] <= 0: knots[i].mesh = part.stub; knots[i].get_child(0).mesh = part.stub; pegs[i][1] = -1.0; vines[i].visible = false
	if d.get("freed", false):
		freed = true; part.netF_.visible = false; part.netS_.visible = true; for s in bars: s[1] = -1.0
		for i in 3: var n: Node3D = folk[i]; n.duck = 0.0; n.face.mood = "smile"; n.position = at(out([1.55, 1.35, 1.5][i], [.05, -.75, .72][i])); n.rotation.y = atan2(dir_net().x, dir_net().y); n.step(0.01)
	if saved():   # мориндоо мордсон: хүмүүсээ авч явсан, эсвэл тэднийг хүлээж байна
		ride = 1.0; body.gesture({}); body.ride = true; horse.gait = "idle"; horse.step(0.01); horse.seat(body); bulk[2][1] = -1.0
		if freed: for s in bulk: s[1] = -1.0
		if freed: _vanish()
	_seen()
func pair() -> bool: return D.munkh.state == "follow"
func talking() -> bool: return PLAY.has(scene)
func saved() -> bool: return state == "saved"
func _far(p: Vector2) -> float: return Vector2(D.hero.position.x, D.hero.position.z).distance_to(p)
func _seen() -> void:   # зөвхөн ойрын нь зурагдана
	var a: bool = _far(Vector2(horse.position.x, horse.position.z)) < 17.0 and not gone and (aid == "" or not D.fight); horse.visible = a; body.visible = a; glen.visible = _far(F.GLEN) < 18.0; cage.visible = _far(F.NET) < 18.0
	for n in folk: n.visible = not gone and _far(Vector2(n.position.x, n.position.z)) < 17.0

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	told = maxf(0.0, told - d); _seen(); _alive(d); _chips(d); var h: Node3D = D.hero
	if D.trans >= 0.0 or h.lift > 0.02 or not D.spot.is_empty(): return
	_blade(h)
	if on or h.act_name in ["roll", "flip", "hop", "vault"]: return
	if state == "wait" and (_far(F.RED_J) < 0.75 or _far(F.RED) < 1.25) and not h.busy(): begin("meet")
func _blade(h: Node3D) -> void:   # сэлмээр тор, үндсийг цавчих
	if not h.busy() or not D.DMG.has(h.act_name) or D.struck: return
	var g: float = h.act_t / h.LEN[h.act_name]; if g < 0.32 or g > 0.62: return
	var hit := func(p: Vector2, r: float) -> bool: var w := Vector3(p.x - h.position.x, 0, p.y - h.position.z); return w.length() < r and (w.length() < 0.45 or h.global_basis.z.dot(w.normalized()) > 0.25)
	if not freed and hit.call(F.NET, F.NET_R + 0.85):
		D.struck = true
		if not D.quest.won.has("boss"):
			if told <= 0.0: told = 4.0; D.bag.say("", "Урт цагаан мангас харж байна. Эхлээд түүнийг ял")
			return
		net -= 1; _thud(at(out(F.NET_R, 0.0)) + Vector3(0, .6, 0), "net"); if net <= 0: _open(); begin("free")
		return
	if state != "root": return
	for i in 3:
		if left[i] <= 0 or not hit.call(F.THORN[i], 1.05): continue
		D.struck = true; left[i] -= 1; _thud(at(F.THORN[i]) + Vector3(0, .35, 0), i)
		if left[i] <= 0:
			knots[i].mesh = part.stub; knots[i].get_child(0).mesh = part.stub; pegs[i][1] = -1.0; vines[i].set_meta("off", 0.001); for q in 6: _chip(at(F.THORN[i]) + Vector3(0, .3, 0))
			if cut() == 3: begin("beast")
		return
func cut() -> int: return left.count(0)
func root_at() -> Vector3:   # хамгийн ойрын тайраагүй үндэс
	var best := F.THORN[0]; var far_ := INF
	for i in 3: var l := _far(F.THORN[i]); if left[i] > 0 and l < far_: far_ = l; best = F.THORN[i]
	return at(best)
func _thud(p: Vector3, k: Variant) -> void: D.sparks.append([p, 0.0]); D.stop = 0.06; D.punch = 0.5; shiver[k] = 1.0; for i in 4: _chip(p)
func _chip(p: Vector3) -> void: var n := MeshInstance3D.new(); n.mesh = D.foes.stuff.stone; n.material_override = D.foes.all[0].mat; n.scale = Vector3.ONE * randf_range(.3, .7); D.add_child(n); n.position = p; chips.append([n, Vector3(randf_range(-1.4, 1.4), randf_range(1.2, 2.8), randf_range(-1.2, 1.2)), 0.0])
func _chips(d: float) -> void:
	for c in chips.duplicate():
		c[2] += d; c[1].y -= 9.6 * d; c[0].position += c[1] * d; c[0].rotation += Vector3(7, 4, 5) * d
		if c[2] > 0.9: chips.erase(c); c[0].queue_free()
	for k in shiver.keys():
		shiver[k] = maxf(0.0, shiver[k] - d * 3.0); var n: Node3D = cage if k is String else knots[k]; n.position = at(F.NET if k is String else F.THORN[k]) + Vector3(.035 * sin(shiver[k] * 40.0) * shiver[k], 0, 0); if shiver[k] <= 0.0: shiver.erase(k)
	for v in vines:   # тайрагдсан ороонго хатаж газарт шингэнэ
		if v.has_meta("off") and v.visible: var o: float = v.get_meta("off") + d * 1.6; v.set_meta("off", o); v.scale = Vector3(1.0, maxf(0.02, 1.0 - o), 1.0); v.position.y = at(F.HORSE).y - 0.12 * o; v.visible = o < 1.0
func _open() -> void:
	freed = true; part.netF_.visible = false; part.netS_.visible = true; for s in bars: s[1] = -1.0
	for i in 12: _chip(at(out(F.NET_R, 0.0)) + Vector3(randf_range(-.6, .6), randf_range(.2, 1.2), randf_range(-.4, .4)))
func _alive(d: float) -> void:   # амьсгалах, ойртсон хүн рүү харах, морь, явах
	var h: Vector3 = D.hero.position; if lent: return
	if away: _march(d); return
	if cage.visible: for n in folk: n.vel = 0.0; _head(n, h, d, 3.5); n.step(d)
	if not horse.visible: return
	if saved(): horse.gait = "idle"
	elif cut() > 0 and state == "root": horse.gait = "stuck"
	horse.vel = 0.0; horse.step(d); body.vel = 0.0; _head(body, h, d, 4.5); body.face.mood = "smile" if saved() else ("shy" if h.distance_to(body.position) < 2.6 else "sad")
	if ride >= 1.0: body.step(d); horse.seat(body)
	else: body.step(d)
func _head(n: Node3D, h: Vector3, d: float, r: float) -> void: var to := h - n.position; var y := clampf(wrapf(rad_to_deg(atan2(to.x, to.z)) - n.rotation_degrees.y, -180, 180), -55.0, 55.0) if to.length() < r else 0.0; n.tip = n.tip.lerp(Vector3(-8.0 if n in folk and n.duck > .5 and y != 0.0 else 0.0, y, 0), 1.0 - exp(-d * 3.0))

# ---- хүмүүсийг авч явах: Хонгор, охин морин дээр, хоёр нь хажууд алхана
func _set_off() -> void: away = true; path = D.quest.route(horse.position, at(HOME)); run = horse.global_basis.z; for s in bulk: s[1] = -1.0
func _march(d: float) -> void:
	var p := horse.position; var q := Vector2(p.x, p.z); while path.size() > 1 and q.distance_to(path[0]) < 1.1: path = path.slice(1)
	var end := path.size() <= 1 and q.distance_to(path[0]) < 1.2; var w := Vector3(path[0].x - p.x, 0, path[0].y - p.z).normalized(); run = run.slerp(w, 1.0 - exp(-d * 2.4)).normalized() if run.dot(w) > -0.95 else run.rotated(Vector3.UP, d * 2.0); horse.gait = "idle" if end else "walk"; horse.vel = 0.0 if end else PACE; horse.rotation.y = atan2(run.x, run.z); if not end: horse.position += run * PACE * d
	horse.step(d); body.vel = 0.0; body.face.mood = "smile"; body.step(d); horse.seat(body); folk[2].vel = 0.0; folk[2].step(d); _behind(folk[2])
	for i in 2:
		var n: Node3D = folk[i]; var s := horse.position + horse.global_basis * Vector3([.62, -.66][i], 0, [-.15, -.45][i]); var gap := Vector2(s.x - n.position.x, s.z - n.position.z).length(); D.munkh._go(n, s, rad_to_deg(horse.rotation.y), d, clampf(PACE * 0.75 + gap * 1.2, 0.6, 2.3)); n.tip = n.tip.lerp(Vector3.ZERO, 1.0 - exp(-d * 4.0)); n.step(d)
	if _far(Vector2(horse.position.x, horse.position.z)) > (9.0 if end else 14.0): _vanish()
func _behind(n: Node3D) -> void: n.global_transform = body.global_transform; n.scale = Vector3.ONE * n.zoom; n.position += horse.global_basis * Vector3(0, .02, -.25)
func _vanish() -> void: away = false; gone = true; _seen()

# ---- үзэгдэл
func _calm() -> void:
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; D.jv = 0.0; D.hero.duck = 0.0; D.hero.lift = 0.0; D.bag.toast = []; D.hist.clear(); (D.trail.mesh as ImmediateMesh).clear_surfaces(); D.stop = 0.0
	if D.hero.armed: D.hero.act("sheath")
	elif D.hero.act_name != "": D.hero.act_name = ""
	aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = D.tilt
func _met() -> bool: return D.tseej.state != "wait"
func begin(n: String) -> void:
	if not on: _calm()
	scene = n; on = true; t = 0.0; line = -1; hold = 0.0; struck = false; var B: Node3D = D.munkh.body; if pair(): B.armed = false; B.duck = 0.0
	if PLAY.has(n): play = PLAY[n].filter(func(l): return {"": true, "m": pair(), "t": _met(), "p": freed, "n": not freed}[l[6]])
	match n:
		"free": for f in folk: f.duck = 0.0
		"beast": body.gesture({}); _beast()
		"after":
			body.position = at(F.RED); body.armed = false; body.spr.clear(); horse.gait = "idle"
			if freed: for i in 3: folk[i].position = at(F.GLEN + [Vector2(-4.1, 1.6), Vector2(-4.6, 1.0), Vector2(-4.9, 1.8)][i]); folk[i].face.mood = "smile"
		"page": body.gesture(H3.POSE.pet); body.face.mood = "laugh"
		"mount": from = body.position; ride = 0.0; body.gesture({}); horse.gait = "idle"
		"go": horse.position = at(F.GLEN + Vector2(-2.9, 1.1)); run = Vector3(-1, 0, 0)
	if PLAY.has(n): next()
	D.ui.queue_redraw()
func L() -> Array: return play[line]
func who() -> RefCounted: return {"h": body.face, "j": D.hero.face, "m": D.munkh.body.face, "w": folk[0].face}.get(L()[0])
func next() -> void:
	line += 1; t = 0.0; full = false; if line >= play.size(): _over(); return
	var l := L(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var o: Node3D = folk[0] if scene == "free" else body; for n in [H, B, body] + folk: n.face.hush()
	H.face.mood = l[2]; o.face.mood = l[4]; if pair(): B.face.mood = l[3]; B.gesture(D.munkh.GEST[l[5]] if l[0] == "m" and l[5] != "" else {}); B.armed = l[0] == "hush"
	rows = D.munkh._wrap(l[1]); H.gesture(D.munkh.GEST[l[5]] if l[0] == "j" and l[5] != "" else {}); H.hand = [2, 2] if l[0] == "j" and l[5] != "" else [0, 0]; H.hands()
	if scene != "free": body.gesture(H3.POSE[l[5]] if l[0] == "h" and l[5] != "" and ride < 1.0 else {})
	H.face.look = Vector2(0, -3) if l[0] == "hush" else Vector2(0.8, -0.6); B.face.look = Vector2(0, -3.0) if l[0] == "hush" else Vector2(0.8, 0.8); body.face.look = Vector2(2.6, -2.0) if l[5] == "shy" else Vector2(-0.6, 0.0)
	if l[0] != "hush": who().speak(l[1])
	D.ui.queue_redraw()
func _over() -> void:   # үзэгдэл дууссан (эсвэл алгассан)
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; for n in [H, B, body] + folk: n.face.hush(); n.tip = Vector3.ZERO; n.face.look = Vector2.ZERO
	for n in [H, body]: n.gesture({})
	if pair(): B.gesture({}); B.armed = false; B.face.mood = "happy"
	H.hand = [0, 0]; H.hands(); H.face.mood = "calm"
	match scene:
		"free":
			for i in 3: folk[i].duck = 0.0; folk[i].face.mood = "smile"
			if saved(): begin("go"); return
			_leave(); D.bag.say("", "Хүмүүс суларлаа")
		"meet": state = "root"; body.gesture(H3.POSE.pet); body.position = at(F.RED); body.rotation_degrees.y = -20.0; _leave(); D.bag.say("", "Ороонгын гурван үндсийг ол")
		"beast":
			if beast: beast.queue_free(); beast = null
			state = "saved"; for v in vines: v.visible = false
			begin("after")
		"after": begin("page")
		"page": begin("mount")
		"mount":
			ride = 1.0; body.ride = true; horse.seat(body)
			if freed: _lift(1.0); _set_off(); _leave(); D.bag.say("", "Хонгор хүмүүсийг аюулгүй газар авч явлаа")
			else: for s in [bulk[2]]: s[1] = -1.0
			if not freed: _leave(); D.bag.say("", "Хонгор мориндоо мордлоо. Хүмүүсийг сулла")
		"go": body.ride = true; horse.position = at(out(2.3, 1.7)); horse.rotation.y = atan2(-dir_net().x, -dir_net().y) + .5; horse.gait = "idle"; horse.step(0.01); horse.seat(body); _lift(1.0); _set_off(); _leave(); D.bag.say("", "Хонгор хүмүүсийг аюулгүй газар авч явлаа")
func _leave() -> void:   # тоглогчид удирдлагыг буцаана
	var H: Node3D = D.hero; var M: Node3D = D.munkh; on = false; scene = ""; H.vel = 0.0; H.position = D.field.solve(H.position); D.yaw = H.rotation_degrees.y; H.spr.clear()
	if pair(): M.body.position = D.field.solve(M.body.position); M.yaw = M.body.rotation_degrees.y; M.trail = [H.position]; M.run = Vector3.ZERO; M.body.spr.clear()
	D.look = H.position; D.peace = maxf(D.peace, 2.5); D.ui.queue_redraw()
func tap(p: Vector2) -> void:
	if scene == "page":
		if t > 0.8: _over()
	elif D.munkh.skip_box().grow(8 * D.u()).has_point(p): _over()
	elif talking() and t > 0.2 and L()[0] != "hush":
		if not full: full = true; who().hush()
		else: next()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo: tap(D.munkh.skip_box().get_center() if ev.keycode == KEY_ESCAPE else Vector2.ZERO)
func _yaw(a: Vector3, b: Vector3) -> float: return rad_to_deg(atan2(b.x - a.x, b.z - a.z))
func _lift(k: float) -> void:   # охиныг эмээлийн ард
	var n: Node3D = folk[2]; if k >= 1.0: n.ride = true; n.gesture({}); _behind(n)
func act(d: float) -> void:   # demo.gd _process-оос зөвхөн энэ ажиллана
	hold -= d; if hold > 0.0: d *= 0.05
	t += d; jolt = maxf(0.0, jolt - d * 2.4); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var k := 1.0 - exp(-d * 5.0); D.v = Vector3.ZERO; D.punch = 0.0
	for s in D.sparks: s[1] += d
	D.sparks = D.sparks.filter(func(s): return s[1] < 0.22); _chips(d)
	if talking():
		var l := L()
		if l[0] == "hush" and t > 2.0: next(); return
		if l[0] != "hush" and not full and not who().talking: full = true
	var jq := at(F.RED_J); var mq := at(F.RED_M); var jy := _yaw(jq, body.position); var my := _yaw(mq, body.position)
	match scene:
		"free", "go":
			jq = at(out(2.75, -.50)); mq = at(out(2.45, -1.05)); jy = _yaw(jq, at(out(1.4, 0))); my = _yaw(mq, at(out(1.4, 0)))
			for i in 3: var p := at(out([1.55, 1.35, 1.5][i], [.05, -.75, .72][i])); if t > i * .25 or line > 0 or scene == "go": D.munkh._go(folk[i], p, _yaw(p, jq), d, 0.9)
			if scene == "go":
				var p := at(out(2.3, 1.7)); var w := p - horse.position; w.y = 0.0; jy = _yaw(jq, horse.position); my = _yaw(mq, horse.position)
				if w.length() > 0.12: var v := clampf(w.length() * 2.6, .7, 5.0); run = run.slerp(w.normalized(), 1.0 - exp(-d * 7.0)); horse.position += run * minf(v * d, w.length()); horse.rotation.y = atan2(run.x, run.z); horse.vel = v; horse.gait = "gallop" if v > 2.6 else "trot"
				else: horse.vel = 0.0; horse.gait = "idle"; horse.rotation.y = lerp_angle(horse.rotation.y, atan2(jq.x - p.x, jq.z - p.z) - .5, k)
		"beast": jq = at(F.RED_J + Vector2(-.55, .35)); mq = at(F.RED_M + Vector2(-.8, .35)); jy = _yaw(jq, at(LAND)); my = jy; _beast_act(d)
		"after", "page", "mount", "meet":
			if freed and scene != "meet": for i in 3: var p := at(F.GLEN + [Vector2(-2.75, 1.25), Vector2(-3.35, .65), Vector2(-3.1, 1.75)][i]); if not (scene == "mount" and i == 2): D.munkh._go(folk[i], p, _yaw(p, body.position), d, 1.3)
			if scene != "mount": D.munkh._go(body, at(F.RED), _yaw(at(F.RED), jq) if scene != "page" else 40.0, d, 1.4)
	_walk(H, jq, jy, d, 2.2); if pair(): _walk(B, mq, my, d, 2.0)
	if scene == "mount": _mount(d)
	var tall := 14.0 if scene == "go" else 0.0; H.tip = H.tip.lerp(Vector3((14 if talking() and L()[0] == "hush" else 3) - tall, 0, 0), k); B.tip = B.tip.lerp(Vector3((16 if talking() and L()[0] == "hush" else -5) - tall, 0, 0), k)
	if ride < 1.0: var shy: bool = scene == "meet" and L()[5] == "shy"; body.tip = body.tip.lerp(Vector3(10 if shy else 0, 16 if shy else 0, 0), k)
	H.step(d); if pair(): B.step(d)
	for n in folk: if n.visible and not n.ride: n.step(d)
	if not (scene == "go" and horse.vel > 0.0): horse.vel = 0.0
	horse.step(d); body.rush = lerpf(body.rush, 1.0 if horse.gait == "gallop" else 0.0, k); body.step(d); if ride >= 1.0: horse.seat(body)
	if folk[2].ride: folk[2].step(d); _behind(folk[2])
	for n in folk + [body, horse]: n.visible = not gone
	_seen_(); _camera(d); D.ui.queue_redraw()
func _seen_() -> void: glen.visible = _far(F.GLEN) < 18.0; cage.visible = _far(F.NET) < 18.0
func _walk(n: Node3D, p: Vector3, y: float, d: float, v: float) -> void: D.munkh._go(n, p, y, d, v)

# ---- том мангас: бутнаас үсрэн гарна, Хонгор нэг цохилтоор унагана
func _beast() -> void:
	beast = D.foes.MAKE.navch.new(); add_child(beast); beast.scale = Vector3.ONE * 2.0; beast.position = at(LEAP); beast.visible = false; body.gesture({})
func _beast_act(d: float) -> void:
	var a := at(LEAP); var b := at(LAND); var L0 := 0.75; var L1 := 1.35; beast.visible = t > L0
	if t < L0: jolt = maxf(jolt, 0.35 * t); horse.gait = "stuck"; for i in (1 if fmod(t, 0.12) < d else 0): _chip(a + Vector3(randf_range(-.5, .5), .3, .6))
	elif t < L1: var f := (t - L0) / (L1 - L0); beast.position = a.lerp(b, f) + Vector3(0, 0, 0); beast.lift = sin(f * PI) * 0.75; beast.play("leap") if beast.act != "leap" else null
	elif beast.lift > 0.0: beast.lift = 0.0; beast.play("wind_sweep"); jolt = 1.0; for i in 8: _chip(b)
	var s := at(LAND + (F.RED - LAND).normalized() * 0.95)
	if t < 2.15: D.hero.face.mood = "wow"; D.munkh.body.face.mood = "scared"; body.face.mood = "wow" if t < 1.6 else "angry"; beast.rotation.y = lerp_angle(beast.rotation.y, deg_to_rad(_yaw(b, at(F.RED))), 1.0 - exp(-d * 9.0)) if t > L1 else deg_to_rad(_yaw(a, b)); body.rotation.y = lerp_angle(body.rotation.y, deg_to_rad(_yaw(body.position, b)), 1.0 - exp(-d * 9.0)); body.vel = 0.0
	if t > 1.55 and not body.armed and t < 2.15 and body.act_name != "draw": body.act("draw")
	if t >= 2.15 and not struck:
		body.armed = true; var w := s - body.position; w.y = 0.0
		if w.length() > 0.06: body.position += w.normalized() * minf(3.4 * d, w.length()); body.vel = 3.0; body.rotation.y = lerp_angle(body.rotation.y, atan2(b.x - body.position.x, b.z - body.position.z), 1.0 - exp(-d * 12.0))
		if w.length() < 0.42 and body.act_name != "hit3": body.act("hit3")
		if body.act_name == "hit3" and body.act_t > body.LEN.hit3 * 0.46:
			struck = true; hold = 0.16; jolt = 1.2; beast.flash = 1.0; beast.play("die"); at_ = 0.0; D.sparks.append([b + Vector3(0, .8, 0), 0.0]); D.sparks.append([b + Vector3(.2, .5, .2), 0.03]); for i in 10: _chip(b + Vector3(0, .7, 0))
	if struck:
		at_ += d; body.vel = 0.0; var f := (b - body.position).normalized(); beast.position = b + Vector3(f.x, 0, f.z) * minf(at_ * 5.0, 2.4); beast.lift = maxf(0.0, 2.6 * at_ - 4.6 * at_ * at_); beast.rotation.x = -minf(at_ * 3.0, 1.2);
		D.munkh.body.face.mood = "wow"; if at_ > 0.7: horse.gait = "rear" if at_ < 2.0 else "idle"; body.face.mood = "bold"
		if at_ > 1.1 and body.armed and body.act_name == "": body.act("sheath")
		if at_ > 2.5: _over(); return
	beast.step(d); if at_ > 0.5 and struck: beast.fade(clampf((at_ - 0.5) / 0.6, 0.0, 1.0))

# ---- мордох: моринд ойртож, эмээл дээр үсэрнэ
func _mount(d: float) -> void:
	var g := at(F.HORSE) + horse.global_basis * Vector3(.52, 0, -.02)
	if t < 0.9 and ride <= 0.0: D.munkh._go(body, g, rad_to_deg(horse.rotation.y), d, 2.2); from = body.position; t = 0.9 if from.distance_to(g) < .05 and t > .45 else t
	elif t < 1.4:   # үсрэлт
		ride = 0.5; var f := clampf((t - 0.9) / 0.5, 0.0, 1.0); body.ride = f > 0.45; body.vel = 0.0; var seat: Vector3 = horse.global_transform * horse.root.transform * horse.part.body.transform * horse.SADDLE; body.rotation.y = horse.rotation.y; body.position = from.lerp(seat - (Vector3.ZERO if body.ride else Vector3(0, .42, 0)), smoothstep(0.0, 1.0, f)) + Vector3(0, .38 * sin(f * PI), 0)
	else:
		ride = 1.0; body.ride = true; if freed and t > 1.55 and not folk[2].ride: _lift(1.0)
		if t > 2.0: _over()

# ---- камер
func _camera(d: float) -> void:
	var A := aim; var f := far; var r := 0.0; var up := 7.0; var k := 1.0 - exp(-d * 3.4); var cut_ := false
	if talking():
		var c: String = L()[0]; var h: Vector3 = D.hero.position; var b: Vector3 = D.munkh.body.position
		match scene:
			"free":
				if c == "w": A = at(out(1.45, 0)) + Vector3(0, .62, 0); f = 3.7; r = 22.0; up = 7.0
				elif c == "j": A = h + Vector3(0, .70, 0); f = 2.8; r = -92.0; up = 5.0
				else: A = b + Vector3(0, .58, 0); f = 2.5; r = 176.0; up = 5.0
			"go": A = horse.position + Vector3(0, 1.05, 0); f = 5.6; r = 6.0; up = 7.0
			_:
				if c == "h": A = body.position + Vector3(.12, .72, 0); f = 2.9 if L()[5] != "point" else 4.0; r = -34.0; up = 5.0
				elif c == "j": A = h + Vector3(.05, .74, 0); f = 2.8; r = 58.0; up = 5.0
				else: A = b + Vector3(.05, .60, 0); f = 2.4; r = 46.0; up = 4.0
	elif scene == "beast": A = at(F.GLEN + Vector2(-1.15, -.4)) + Vector3(0, .75, 0); f = 6.6; r = -8.0; up = 11.0; k = 1.0 - exp(-d * 5.0)
	elif scene == "page": A = body.position + Vector3(.78, .72, 0); f = 3.6; r = -14.0; up = 3.0
	elif scene == "mount": A = at(F.GLEN + Vector2(-1.1, .1)) + Vector3(0, .85, 0); f = 6.4; r = -10.0; up = 10.0
	if absf(r - turn) > 50.0: turn = r; aim = A; far = f; lift = up
	aim = aim.lerp(A, k); far = lerpf(far, f, k); turn = lerpf(turn, r, k); lift = lerpf(lift, up, k); var j := Vector3(sin(t * 71.0), sin(t * 93.0 + 1.0), 0) * jolt * 0.05 * float(D.quiver())
	var z := Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); var c3: Camera3D = D.cam; c3.position = aim + j - z.y * far * (0.05 if talking() else 0.0) + z.z * far; c3.position.y = maxf(c3.position.y, F.base(c3.position.x, c3.position.z) + 0.25); c3.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = lift; D.dist = far; D.field.follow(D.hero.position + Vector3(0, 0.5, 0), c3.position)

# ---- зурах
const TAG := {"h": ["Хонгор", Color(0.62, 0.13, 0.11), 112.0], "j": ["Жангар", Color(0.16, 0.30, 0.62), 108.0], "m": ["Мөнх", Color(0.68, 0.36, 0.10), 108.0], "w": ["Аврагдсан эмэгтэй", Color(0.20, 0.38, 0.30), 196.0]}
func draw(ui: Control) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; if scene == "page": D.tseej.page(ui, PAGE, t); return
	for s in D.sparks: var p: Vector2 = D.at(s[0]); var f: float = s[1] / 0.22; for i in 8: var a := Vector2.from_angle(i * TAU / 8 + 0.3) * 80.0 * k * (0.5 + f) * (1.0 if i % 2 == 0 else 0.62); ui.draw_line(p + a * (0.25 + 0.6 * f), p + a, Color(1, 0.97, 0.8, clampf(1.0 - f, 0, 1)), 7 * k * (1.0 - f) + 1.0, true)
	var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Алгасах", s.get_center(), 14)
	if not talking() or L()[1] == "": return
	var l := L(); var c: int = l[1].length() if full else int(who().at); _speech(ui, l[0], rows, c, full, t)
func _speech(ui: Control, w: String, R: PackedStringArray, c: int, tip: bool, tm: float) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; var r: Rect2 = N.text_box(); N._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var g: Array = TAG[w]; var tag := Rect2(r.position.x + 22 * k if w == "j" else r.end.x - (22 + g[2]) * k, r.position.y - 19 * k, g[2] * k, 32 * k); N._box(ui, tag, g[1], YELLOW, 2.0, 16); D._text(g[0], tag.get_center(), 17); var y := r.position.y + (r.size.y - (R.size() - 1) * 26 * float(D.ts()) * k) / 2 + 9 * k
	for q in R:
		if c > 0: ui.draw_string(D.font, Vector2(r.position.x + 26 * k, y), q.left(c), HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * float(D.ts()) * k), Color(1, 0.97, 0.90))
		c -= q.length() + 1; y += 26 * float(D.ts()) * k
	if tip: var e := Vector2(r.end.x - 20 * k, r.end.y - 17 * k + 2.5 * k * sin(tm * 6.0)); ui.draw_colored_polygon(PackedVector2Array([e + Vector2(-7, -5) * k, e + Vector2(7, -5) * k, e + Vector2(0, 5) * k]), YELLOW)
func mark() -> void:   # газрын зураг дээр: уулзаагүй Хонгор, тайраагүй үндэс, тор
	if D.trans >= 0.0 or away: return
	var P := []; if state == "wait": P.append(body.position + Vector3(0, 1.22, 0))
	elif state == "root": for i in 3: if left[i] > 0: P.append(at(F.THORN[i]) + Vector3(0, .85, 0))
	if not freed and D.quest.won.has("boss"): P.append(at(F.NET) + Vector3(0, 1.65, 0))
	for p in P: if p.distance_to(D.hero.position) < 8.0 and not D.cam.is_position_behind(p): D._text("!", D.at(p + Vector3(0, 0.04 * sin(Time.get_ticks_msec() * 0.005), 0)), 26, YELLOW)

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
	if not freed: horse.position = at(F.HORSE); horse.rotation_degrees.y = F.HORSE_YAW; horse.gait = "idle"; horse.step(0.01); horse.seat(body)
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
	var k: float = D.u(); var s: String = HELP[0 if gone else 1]; var f := int(19 * float(D.ts()) * k); var w: float = D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 44 * k; var r := Rect2((D.size.x - w) / 2, 84 * k, w, 44 * k); D.munkh._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var g: Array = TAG.h; var tag := Rect2(r.position.x + 16 * k, r.position.y - 17 * k, g[2] * k, 28 * k); D.munkh._box(ui, tag, g[1], YELLOW, 2.0, 14); D._text(g[0], tag.get_center(), 15); D._text(s, r.get_center() + Vector2(0, 4 * k), 19)
