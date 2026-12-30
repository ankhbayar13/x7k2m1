# Замын жижиг үзэгдлүүд (docs/ZOHIOL.txt, 2, 3, Туулийн хуудас): хар тэмдэгтэй мод, анчны суудал, Мөнхийн исгэрээгээр нээгдэх ороонго, цаадах нууц чөлөөний авдар, зугтах туулай, нууц хуудас «Бумбын орон». D = demo.gd
# Аль нь ч заавал биш, даалгаврын мөрөнд ороогүй. Төлөв (хадгалалтад): seen {mark, seat, seal, page: true}, box авдар онгойсон
# Байрлал field.gd MARK, SEAT, SEAL, SECRET; загвар env/zam.glb (tools/build_road.py). Исгэрэх: «Исгэр» товч SEAL-ийн дэргэд
extends "res://scene.gd"
const Amitan := preload("res://amitan.gd")
const Sling := preload("res://sling.gd")
const PLAY := {
	"mark": [["m", "Ийм тэмдэг урьд нь байгаагүй.", {"j": "wow", "m": "scared"}, ""], ["j", "Мангасууд санаандгүй дайраагүй юм байна. Тэднийг хэн нэгэн удирдаж байна.", {"j": "bold", "m": "wow"}, "point"]],
	"seat": [
		["m", "Аав олзныхоо хувийг энд үлдээдэг байсан. Маргааш нь ойн сахиул оронд нь жимс тавьчихсан байдаг.", {"j": "calm", "m": "smile"}, "self"],
		["j", "Сахиул?", {"j": "wow", "m": "smile"}, ""],
		["m", "Би өөрөө харж байгаагүй, аав ярьдаг. Мөр нь тэрэгнээс том.", {"j": "wow", "m": "happy"}, "open"],
		["m", "Манан орсноос хойш ирэхээ больсон.", {"j": "sad", "m": "sad"}, ""]],
	"seal": [["hush", "", {"j": "wow", "m": "wow"}, ""], ["m", "Ээж заасан юм. Ой энэ дууг таньдаг.", {"j": "smile", "m": "happy"}, "self"]]}
const PAGE := ["Бумбын орон", ["Туульд гардаг", "Дайн, өвчин, өлсгөлөнгүй, үргэлж ногоон нутагтай орон. Хүмүүс нь хорин таван наснаас цааш хөгширдөггүй."]]
const REWARD := ["bugui2"]           # авдрын зүйл (items.gd, түр)
const HARES := [[Vector2(1.9, -10.9), Vector2(5.4, -13.2)], [Vector2(3.2, -22.6), Vector2(6.8, -20.0)], [Vector2(5.6, -92.0), Vector2(9.6, -90.2)]]   # манантай ойд: ойртоход зугтана
var seen := {}; var chest := false; var part := {}
var plate: Node3D; var seat_: Node3D; var fruit: Node3D; var vine: Array = []; var lock: Array = []; var box_: Node3D; var lid := Node3D.new(); var opened := 0.0; var part_ := 0.0; var told := 0.0; var wait := 0.0; var hares: Array = []; var rings := -1.0

func _ready() -> void:
	part = D.road.part; var f: Node3D = D.field; var trees: Dictionary = f.meshes()
	for q in [F.MARK, F.SEAT]: var m: Node3D = f._prop(trees.scots, at(q) - Vector3(0, .02, 0), "scots", f); m.scale = Vector3(1.55, 1.25, 1.55); m.rotation.y = 2.1
	plate = f._prop(part.temdeg, at(F.MARK) + Vector3(0, .02, 0), "menhir", f); seat_ = f._prop(part.suudal, at(F.SEAT), "step", f); fruit = f._prop(part.jims, at(F.SEAT), "step", f); fruit.visible = false
	for i in 2: vine.append(f._prop(part["hana%d" % i], at(F.SEAL), "fern2", f))
	for z in [-.75, -.25, .25, .75]: f._block(F.SEAL + Vector2(0, z), .34, 99.0, false); f.solid[-1].append("lock"); lock.append(f.solid[-1])
	box_ = Node3D.new(); f.add_child(box_); box_.position = at(F.SECRET + Vector2(.9, -.5)); box_.rotation.y = -.75; f._prop(trees.chest, Vector3.ZERO, "step", box_); lid = f._prop(trees.lid, Vector3(0, .345, -.22), "step", box_); f._block(F.SECRET + Vector2(.9, -.5), .36, 9.0, false)
	for w in HARES: var a := Amitan.make("tuulai", 1.15); add_child(a); a.at(w[0].x, w[0].y); a.visible = false; hares.append(a)
	# аваргын мөрөн дээр адил суудал: Мөнх түүгээр нь танина
	var A: Node3D = D.foes.avarga(); var s := MeshInstance3D.new(); s.mesh = part.suudal2; s.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled; varying vec3 n; void vertex(){ n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.)).xyz); } void fragment(){ ALBEDO = COLOR.rgb * mix(.46, .86, smoothstep(-.1, .1, dot(n, normalize(vec3(.4, .8, .5))))); }"); s.material_override.next_pass = D._mat("shader_type spatial; render_mode unshaded, cull_front; void vertex(){ VERTEX += normalize(VERTEX - vec3(0., .5, 0.)) * .012 + NORMAL * .014; } void fragment(){ ALBEDO = vec3(.03, .035, .025); }"); A.part.torso.add_child(s); s.position = PERCH; s.rotation_degrees = Vector3(-8, 24, 10); s.scale = Vector3.ONE * .30; perch = s
const PERCH := Vector3(-.150, .330, .035)
var perch: Node3D
func cast() -> Array: return [D.hero, D.munkh.body]
func whistle_near() -> bool: return pair() and not seen.has("seal") and not on and far_(F.SEAL) < 2.3 and D.hero.lift < 0.02
func whistle() -> void: if whistle_near(): begin("seal", PLAY.seal)
func step(d: float) -> void:   # хэсэх үед кадр бүрд
	told = maxf(0.0, told - d); var h: Vector3 = D.hero.position; fruit.visible = D.road.awake
	plate.visible = far_(F.MARK) < 17.0; for n in vine + [box_]: n.visible = far_(F.SEAL) < 18.0 and (part_ < 1.0 or n == box_)
	_hares(d, h)
	if chest and opened < 1.0: _lid(d)
	if not idle_() or D.hero.busy(): return
	if pair():
		if not seen.has("mark") and far_(F.MARK) < 1.95: begin("mark", PLAY.mark); return
		if not seen.has("seat") and far_(F.SEAT) < 1.75: begin("seat", PLAY.seat); return
	elif far_(F.SEAL) < 1.4 and told <= 0.0: told = 7.0; D.bag.say("", "Ороонго замыг хаажээ")
	if seen.has("seal") and not chest and Vector2(h.x - box_.position.x, h.z - box_.position.z).length() < 1.4: chest = true; D.bag.say("", "Авдар онгойлоо!"); D.duu.play("chest", .9)
	# нууц хуудас: хоёр баатрын хуудсыг цуглуулсны дараа, чөлөөтэй болоход
	if not seen.has("page") and D.tseej.done and D.hongor.saved() and D.hongor.gone:
		wait += d; if wait > 3.0 and D.quest.free_() and D.bag.toast.is_empty(): begin("page", []); D.duu.play("page", .9)
	else: wait = 0.0
func _lid(d: float) -> void:
	var was := opened; opened = minf(1.0, opened + d / 0.7); lid.rotation.x = -1.95 * (1.0 - pow(1.0 - opened, 3.0)) - 0.12 * sin(opened * PI)
	if was < 0.6 and opened >= 0.6: var o: Vector3 = box_.position + (D.hero.position - box_.position).normalized() * .85; for n in REWARD: D.bag._lay(n, D.field.solve(o))
func _hares(d: float, h: Vector3) -> void:
	for i in hares.size():
		var a: Node3D = hares[i]; if a.has_meta("gone"): continue
		var r: float = a.position.distance_to(h); a.visible = r < 14.0 and not D.road.awake; if not a.visible: continue
		if r < 3.4 and not a.has_meta("run"): a.set_meta("run", 0.0); a.goal = at(HARES[i][1])
		a.live(d, 3.4 if a.has_meta("run") else 0.0)
		if a.has_meta("run"): var q: float = a.get_meta("run") + d; a.set_meta("run", q); a.fade(smoothstep(.9, 1.4, q)); if q > 1.4: a.set_meta("gone", true); a.visible = false
func keep() -> Dictionary: return {"seen": seen, "chest": chest and opened >= 0.6}
func restore(k: Dictionary) -> void:   # хадгалсан тоглоом ачаалахад (save.gd)
	var c: bool = k.get("chest", false); seen = k.get("seen", {}).duplicate(); chest = c; opened = 1.0 if c else 0.0; if c: lid.rotation.x = -1.95
	if seen.has("seal"): part_ = 1.0; _open()
func _open() -> void: for s in lock: s[1] = -1.0
	
# ---- үзэгдэл
func closed(n: String) -> void:
	seen[n] = true; rings = -1.0; D.munkh.body.gesture({})
	if n == "seal": part_ = 1.0; _open(); for v in vine: v.visible = false
	leave(); if n == "seal": D.bag.say("", "Далд зам нээгдлээ")
	elif n == "page": D.hero.face.mood = "calm"
func tap(p: Vector2) -> void:
	if scene == "page":
		if st > 0.9: finish()
	else: super(p)
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.vel = 0.0; B.vel = 0.0; veil = 0.95 if scene in ["mark", "seat"] else 0.0
	match scene:
		"mark": var c := at(F.MARK); go(H, at(F.MARK + Vector2(-.62, .95)), yaw_to(at(F.MARK + Vector2(-.62, .95)), c) + (0.0 if L_()[0] == "m" else -40.0), d, 1.4); go(B, at(F.MARK + Vector2(.42, .92)), yaw_to(at(F.MARK + Vector2(.42, .92)), c) - (0.0 if L_()[0] == "m" else 40.0), d, 1.4); nod(H, Vector3(4, 0, 0), d); nod(B, Vector3(-10, 0, 0), d)
		"seat":
			var c := at(F.SEAT); var mj := at(F.SEAT + Vector2(1.05, .85)); var mb := at(F.SEAT + Vector2(-.62, .98)); go(H, mj, yaw_to(mj, B.position), d, 1.4); go(B, mb, yaw_to(mb, c) if line in [0, 3] else yaw_to(mb, H.position), d, 1.4); nod(H, Vector3(8, 0, 0), d); nod(B, Vector3(14.0 if line == 3 else -8.0, 0, 0), d)
		"seal":
			quiet = 3.4; var mb := at(F.SEAL + Vector2(-1.15, .22)); var mj := at(F.SEAL + Vector2(-1.55, -.75)); var talk: bool = L_()[0] == "m"; go(B, mb, 90.0 if not talk else yaw_to(mb, mj) + 20.0, d, 1.6); go(H, mj, 80.0 if not talk else yaw_to(mj, mb), d, 1.6)
			if not talk:
				if t > .7:
					if rings < 0.0: D.duu.play("whistle"); D.duu.play("creak", .8, 1.0, 1.0); D.duu.play("leaf", .9, .7, 1.2); D.duu.play("leaf", .8, .9, 1.7)
					B.gesture(Sling.BLOW); rings = t - .7
				if t > 1.5: part_ = clampf((t - 1.5) / 1.6, 0.0, 1.0); _part()
			else: rings = -1.0; part_ = 1.0; _part()
		"page": go(H, H.position, 28.0, d, 1.0); go(B, B.position, -10.0, d, 1.0); H.face.mood = "kind"; B.face.mood = "smile"; nod(H, Vector3(-10, 0, 0), d); nod(B, Vector3(-14, 0, 0), d)
func _part() -> void:   # ороонго хоёр тийш татагдаж, газарт шингэнэ
	var e := smoothstep(0.0, 1.0, part_)
	for i in 2: var s := 1.0 if i == 0 else -1.0; vine[i].position = at(F.SEAL) + Vector3(.03 * sin(t * 30.0) * (1.0 - e), -1.1 * smoothstep(.55, 1.0, part_), s * .75 * e); vine[i].scale = Vector3(1, 1.0 - .35 * e, 1); vine[i].rotation.x = s * .5 * e; vine[i].visible = part_ < 1.0
func view() -> Array:
	var H: Vector3 = D.hero.position; var B: Vector3 = D.munkh.body.position
	match scene:
		"mark": return [at(F.MARK) + Vector3(-.05, .74, .3), 3.6, -6.0, 6.0] if L_()[0] == "m" else [H + Vector3(.25, .72, 0), 2.9, 62.0, 5.0]
		"seat": return [at(F.SEAT) + Vector3(-.1, .64, .3), 3.7, 16.0, 7.0] if line == 0 else ([H + Vector3(-.1, .72, 0), 2.8, -34.0, 5.0] if L_()[0] == "j" else [B + Vector3(.12, .56, 0), 2.7, 34.0, 4.0])
		"seal": return [at(F.SEAL) + Vector3(-.6, .62, 0), 5.0, -28.0, 13.0] if L_()[0] == "hush" else [B + Vector3(-.15, .58, -.2), 2.8, -8.0, 5.0]
	return [H.lerp(B, .3) + Vector3(.95, .72, 0), 4.4, 4.0, 3.0]
func draw(ui: Control) -> void:
	if scene == "page": D.tseej.page(ui, PAGE, st, "Нууц хуудас"); return
	if rings > 0.0:
		var k: float = D.u(); var p: Vector2 = D.at(D.munkh.body.position + Vector3(0, .66, 0)); var a: float = (D.at(at(F.SEAL) + Vector3(0, .7, 0)) - p).angle(); for i in 4: var f := fposmod(rings * 1.5 + i * .25, 1.0); ui.draw_arc(p, (16.0 + 150.0 * f) * k, a - .55, a + .55, 20, Color(.78, .96, 1.0, (1.0 - f) * .9), 4.0 * k * (1.0 - .5 * f), true)
	super(ui)
func mark() -> void:   # исгэрэх газрын тэмдэг
	if D.trans >= 0.0 or not pair() or seen.has("seal") or far_(F.SEAL) > 7.5: return
	var p := at(F.SEAL) + Vector3(0, 1.75, 0); if not D.cam.is_position_behind(p): D._text("!", D.at(p + Vector3(0, .04 * sin(D.road.clock * 5.0), 0)), 26, YELLOW)
func draw_whistle(ui: Control, p: Vector2, r: float) -> void: ui.draw_arc(p, r + (6.0 + 3.0 * sin(D.road.clock * 9.0)) * D.u(), 0, TAU, 48, Color(.75, .95, 1.0, .9), 4 * D.u(), true)
