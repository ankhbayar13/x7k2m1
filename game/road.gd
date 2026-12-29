# Ой сэргэхээс бүлгийн төгсгөл хүртэл (docs/ZOHIOL.txt, 6, 7): сэргэх долгион, шинэ чадварын самбар, хаалт том чулуу, буцаж ирсэн амьтад, ойн захын уулзалт, уул өөд явах, Саварын сүүдэр. Дараа нь coda.gd. D = demo.gd
# Төлөв (хадгалалтад): awake ой сэргэсэн, broken чулуу хагарсан, ended бүлэг төгссөн; сэлмийн хүч D.power.have. Ачаалахад restore(awake, broken, ended)
# Байрлал field.gd ROAD, BOULDER, RIM; загвар env/zam.glb, env/buga.glb, env/tuulai.glb (tools/build_road.py), амьтан amitan.gd
extends "res://scene.gd"
const Amitan := preload("res://amitan.gd")
const EDGE := [
	["h", "Бид аврагдсан хүмүүсийг хамгаална. Дахин уулзана аа.", {"j": "smile", "m": "happy", "h": "bold", "s": "calm"}, "self"],
	["s", "Уулын аманд нэг хүн чамайг хүлээж байгаа. Гар нь жаахан завгүй.", {"j": "wow", "m": "wow", "h": "smile", "s": "happy"}, "point"],
	["j", "Би түүнийг яаж таних вэ?", {"j": "calm", "m": "doubt", "s": "happy"}, "open"],
	["s", "Анзаарахгүй өнгөрөхөд хэцүү дээ.", {"j": "smile", "m": "laugh", "h": "laugh", "s": "happy"}, ""]]
const HAG := [Vector3(-.85, 1.30, .1), Vector3(.80, 1.32, .0), Vector3(0, 1.75, 0), Vector3(-1.05, .50, .2), Vector3(1.05, .52, .2), Vector3(-.05, .95, .35), Vector3(.05, .32, .3)]   # tools/build_road.py-тэй ижил
const PACE := 5.5                    # долгион секундэд хэдэн м
# ойн захын байр: Жангар, Мөнх, Алтанцээж, Хонгор, морь, эмэгтэй, өвгөн, охин (морин дээр)
const SPOT := {"j": Vector2(-1.25, -81.0), "m": Vector2(-0.45, -80.7), "s": Vector2(-2.75, -83.15), "h": Vector2(0.55, -83.45), "horse": Vector2(1.75, -84.0), "f0": Vector2(-3.95, -83.9), "f1": Vector2(-4.7, -83.1)}
const UUL := Vector3(1.6, -2.2, -133.0)
const HARE := [[Vector2(-2.0, -65.0), Vector2(0.9, -65.2)], [Vector2(-3.7, -70.6), Vector2(-1.0, -70.4)], [Vector2(-1.7, -76.2), Vector2(-4.4, -77.4)], [Vector2(2.3, -82.0), Vector2(1.6, -80.4)], [Vector2(-5.2, -81.2), Vector2(-3.4, -79.9)]]
var awake := false; var broken := false; var ended := false
var part := {}; var bul: Node3D; var lock: Array = []; var chunks: Array = []; var jolt := 0.0; var told := 0.0
var uul: Node3D; var savar: Node3D; var wild: Array = []; var birds: MultiMeshInstance3D; var fly := 9.0
var gathered := false; var loaded := false; var lag := 0.0; var clock := 0.0; var black := 0.0; var hush_ := 0.0

func _ready() -> void:
	var g: Node3D = load("res://env/zam.glb").instantiate()
	for m in g.find_children("*", "MeshInstance3D", true, false): part[String(m.name)] = m.mesh
	g.free(); bul = D.field._prop(part.bul, stone_at(), "rock", D.field)
	for i in 8: D.field._block(F.BOULDER + Vector2(-1.75 + i * .5, 0), 1.0, 99.0, false); D.field.solid[-1].append("lock"); lock.append(D.field.solid[-1])   # quest.gd замаа тооцохдоо "lock"-ийг тоохгүй
	var sky: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; varying vec4 vc; void vertex(){ vc = COLOR; } void fragment(){ ALBEDO = vc.rgb; }")
	uul = Node3D.new(); add_child(uul); uul.position = UUL; for n in ["uul", "savar"]: var q := MeshInstance3D.new(); q.mesh = part[n]; q.material_override = sky; uul.add_child(q); savar = q
	savar.position = Vector3(0, 1.35, 0); uul.visible = false
	for i in HARE.size(): var a := Amitan.make("tuulai", randf_range(1.05, 1.35)); add_child(a); a.at(HARE[i][0].x, HARE[i][0].y); a.goal = at(HARE[i][1]); a.visible = false; wild.append(a)
	for w in [[Vector2(3.0, -72.4), Vector2(-0.6, -73.4), 1.0], [Vector2(3.2, -78.2), Vector2(1.5, -78.6), .82]]: var b := Amitan.make("buga", w[2]); add_child(b); b.at(w[0].x, w[0].y); b.goal = at(w[1]); b.visible = false; wild.append(b)
	_birds()
	for n in [bul.get_child(0), uul] + uul.get_children(): if n is GeometryInstance3D: n.extra_cull_margin = 9999.0
	uul.visible = true; for i in 4: await get_tree().process_frame
	uul.visible = false; birds.visible = false
func stone_at() -> Vector3: return Vector3(F.BOULDER.x, F.base(F.BOULDER.x, F.BOULDER.y) - .06, F.BOULDER.y)
func rim_at() -> Vector3: return at(F.RIM + Vector2(0, 2.4))
func _birds() -> void:   # бөөн шувуу: далавчаа шэйдэрээр савна
	var m := ArrayMesh.new(); var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(0, 0, .16), Vector3(0, .02, -.12), Vector3(-.30, .03, -.03), Vector3(0, 0, .16), Vector3(.30, .03, -.03), Vector3(0, .02, -.12), Vector3(0, .02, -.08), Vector3(-.05, .02, -.24), Vector3(.05, .02, -.24)]); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = m; mm.instance_count = 9; var r := RandomNumberGenerator.new(); r.seed = 8
	for i in 9: mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * r.randf_range(.8, 1.2)), Vector3((i - 4) * .75 + r.randf_range(-.3, .3), r.randf_range(-.4, .4), -absf(i - 4) * .6 + r.randf_range(-.3, .3))))
	birds = MultiMeshInstance3D.new(); birds.multimesh = mm; birds.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled; void vertex(){ float id = MODEL_MATRIX[3].x * 3. + MODEL_MATRIX[3].z; VERTEX.y += abs(VERTEX.x) * 1.1 * sin(TIME * 11. + float(INSTANCE_ID) * 1.7); } void fragment(){ ALBEDO = mix(vec3(.95, .96, 1.), vec3(.60, .66, .78), FRONT_FACING ? 0. : 1.); }"); birds.extra_cull_margin = 60.0; add_child(birds)

# ---- ой сэргэх: saga.gd-ийн "heal" эхлэхэд
func revive() -> void: if not awake: awake = true; D.field.wave = 0.0; D.field.seen[0] = Vector3.INF; fly = 0.0
func keep() -> Dictionary: return {"awake": awake, "broken": broken, "ended": ended}
func restore(k: Dictionary) -> void:   # хадгалсан тоглоом ачаалахад (save.gd). Сэлмийн хүч awake-ээс мэдэгдэнэ
	var a: bool = k.get("awake", false); var b: bool = k.get("broken", false); var e: bool = k.get("ended", false); loaded = true
	awake = a; D.field.wave = 99.0 if a else -1.0; D.field.seen[0] = Vector3.INF; if a: D.power.have = true
	if b: _open(); for c in chunks: c[0].queue_free()
	if b: chunks.clear()
	ended = e; if not D.fight: D.env.background_color = D.field.sky()
func tick(d: float) -> void:   # demo.gd: үргэлж (үзэгдэл, тулаанд ч)
	clock += d; jolt = maxf(0.0, jolt - d * 3.0)
	if awake and D.field.wave < 99.0: D.field.wave += PACE * d; if not D.fight and not D.bag.open and not D.coda.on: D.env.background_color = D.field.sky()
	if fly < 9.0:
		fly += d; var o: Vector3 = D.hero.position; birds.visible = D.field.visible and fly > 1.2; birds.position = o + Vector3(-9.0 + fly * 2.6, 3.7 + .1 * fly, 3.0 - fly * 2.7); birds.rotation.y = deg_to_rad(136.0)
	else: birds.visible = false
	for c in chunks.duplicate():
		c[2] += d; c[1].y -= 9.6 * d; c[0].position += c[1] * d; c[0].rotation += c[3] * d; var g: float = F.base(c[0].position.x, c[0].position.z) + .12
		if c[0].position.y < g: c[0].position.y = g; c[1] = Vector3(c[1].x * .4, -c[1].y * .3, c[1].z * .4); c[3] *= .4
		if c[2] > 1.7: c[0].scale = Vector3.ONE * maxf(.01, 1.0 - (c[2] - 1.7) / .7)
		if c[2] > 2.4: chunks.erase(c); c[0].queue_free()

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	told = maxf(0.0, told - d); var h: Vector3 = D.hero.position; bul.visible = not broken and h.z < -46.0; uul.visible = h.z < -70.0; D.cam.far = 90.0 if uul.visible else 60.0; _wild(d, h)
	if awake and not gathered and all_done(): _gather(loaded)
	loaded = false; lag = lag + d if D.quest.won.has("avarga") and not awake and idle_() else 0.0
	if lag > 1.5: revive(); D.field.wave = 99.0; gain(); return   # аваргыг ялсны дараа хадгалсан хуучин тоглоом: хүчээ одоо авна
	if gathered: _wait(d, h)
	if not idle_(): return
	if not broken and far_(F.BOULDER) < 2.9 and told <= 0.0 and h.z > F.BOULDER.y and not D.power.have: told = 8.0; D.bag.say("", "Асар том чулуу замыг хаажээ")
	if not broken and far_(F.BOULDER) < 2.6 and told <= 0.0 and D.power.have and D.DMG.has(D.hero.act_name): told = 5.0; D.bag.say("", "Энгийн цохилтоор хагарахгүй. «Хүч» дар")
	if broken and not ended and pair() and far_(F.RIM) < 4.6 and not D.hero.busy():
		if all_done():
			if not gathered: _gather(true)   # энд хадгалаад дахин орсон үед
			begin("edge", EDGE); aim = D.look + Vector3(0, .6, 0)
		elif told <= 0.0: told = 8.0; D.bag.say("", "Ойд дуусаагүй ажил үлдсэн байна. Буцаж дуусгая")
func all_done() -> bool: return D.quest.won.has("avarga") and D.tseej.done and D.hongor.freed and D.hongor.saved()
func aimed() -> bool: return D.power.have and not broken and not D.fight and far_(F.BOULDER) < 3.3 and D.hero.position.z > F.BOULDER.y
func hit(p: Vector3) -> bool:   # power.gd-ийн долгион
	if broken or absf(p.x - F.BOULDER.x) > 2.0 or absf(p.z - F.BOULDER.y) > 1.25: return false
	_open(); D.stop = 0.12; D.punch = 1.4; jolt = 1.6; D.sparks.append([stone_at() + Vector3(0, .9, .9), 0.0]); D.sparks.append([stone_at() + Vector3(.5, 1.3, .8), 0.04]); D.bag.say("", "Зам нээгдлээ!"); D.duu.play("slam", 1.0, .9); D.duu.play("burst", 1.0, .8); D.duu.play("crack", .9, .8, .06); return true
func _open() -> void:
	broken = true; bul.visible = false; for s in lock: s[1] = -1.0
	for i in 7 * 2: var j := i % 7; var n: MeshInstance3D = D.field._prop(part["hag%d" % j], stone_at() + HAG[j] + Vector3(randf_range(-.2, .2), 0, -.4 if i > 6 else 0.0), "step", D.field); n.scale = Vector3.ONE * (1.0 if i < 7 else .55); n.rotation = Vector3(randf(), randf(), randf()) * 6.0; chunks.append([n, Vector3((HAG[j].x if absf(HAG[j].x) > .1 else (.8 if i % 2 else -.8)) * randf_range(2.6, 4.2), randf_range(1.6, 4.2), randf_range(-3.0, -.4)), 0.0, Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-5, 5))])
func _wild(d: float, h: Vector3) -> void:   # амьтад: ой сэргэсний дараа модноос гарч ирнэ, ойртвол зай тавина
	for i in wild.size():
		var a: Node3D = wild[i]; var r: float = a.position.distance_to(h); var see: bool = awake and D.field.wave > a.position.distance_to(at(F.AVARGA_SPOT)) and h.z < -56.0 and r < 16.0; a.visible = see; if not see: continue
		var hare: bool = a.kind == "tuulai"; if not a.has_meta("home"): a.set_meta("home", a.goal)
		if r > (6.5 if i < 5 else 9.0) and not a.has_meta("came"): a.step(d); continue   # Жангар ойртоход л гарч ирнэ
		a.set_meta("came", true); var away := a.position - h; away.y = 0.0
		if r < (1.3 if hare else 1.9): a.goal = D.field.move(a.position + away.normalized() * 1.4, 0.0)
		elif r > 3.2 and a.off() < .1: a.goal = a.get_meta("home")
		a.graze = lerpf(a.graze, 1.0 if r > 3.6 and sin(a.clock * .35) > -.2 else 0.0, 1.0 - exp(-d * 2.5)); a.live(d, 1.7 if hare else (1.0 if r > 2.4 else 2.1))

# ---- ойн захад цугларах: бүх ажил дуусмагц (Жангар ойн гүнд байхад)
func _gather(now := false) -> void:
	if far_(F.RIM) < 12.0 and not now: return
	gathered = true; var G: Node3D = D.hongor; D.tseej.gone = true; var S: Node3D = D.tseej.body; S.reparent(self, false); S.seat = false; S.armed = true; S.gesture({}); D.tseej.glow.visible = false
	G.away = false; G.gone = true; G.lent = true; G.horse.land = F.height; G.horse.gait = "idle"; G.horse.vel = 0.0
	G.body.ride = false; G.ride = 0.0; G.body.rush = 0.0; G.body.armed = false; G.body.gesture({}); G.folk[2].gesture({})
	for w in [[S, "s", 14.0], [G.body, "h", -14.0], [G.folk[0], "f0", 34.0], [G.folk[1], "f1", 46.0]]: w[0].position = at(SPOT[w[1]]); w[0].rotation_degrees = Vector3(0, w[2], 0); w[0].duck = 0.0; w[0].tip = Vector3.ZERO; w[0].spr.clear(); w[0].face.mood = "smile"; w[0].vel = 0.0; w[0].turn = 0.0
	G.horse.position = at(SPOT.horse); G.horse.rotation_degrees = Vector3(0, -38.0, 0); G.horse.step(0.01); G.folk[2].ride = true; _wait(0.01, D.hero.position)
func crew() -> Array: return [D.tseej.body, D.hongor.body, D.hongor.folk[0], D.hongor.folk[1]]
func _wait(d: float, h: Vector3) -> void:   # тэнд зогсож хүлээнэ
	var near: bool = Vector2(h.x - F.RIM.x, h.z - F.RIM.y).length() < 14.0; var G: Node3D = D.hongor
	for n in crew() + [G.horse, G.folk[2]]: n.visible = near
	if not near or on: return
	for n in crew(): var to: Vector3 = h - n.position; n.tip = n.tip.lerp(Vector3(0, clampf(wrapf(rad_to_deg(atan2(to.x, to.z)) - n.rotation_degrees.y, -180, 180), -50, 50) if to.length() < 9.0 else 0.0, 0), 1.0 - exp(-d * 3.0)); n.vel = 0.0; n.step(d)
	_horse(d)
func _horse(d: float) -> void: var G: Node3D = D.hongor; G.horse.vel = 0.0; G.horse.step(d); var n: Node3D = G.folk[2]; n.step(d); G.horse.seat(n)

# ---- үзэгдэл
func gain() -> void: begin("gain", []); D.duu.play("done", .9); D.power.have = true; D.power.burst = 1.3   # аварга сэлмэнд хүрсний дараа: шинэ чадвар
func cast() -> Array: return [D.hero, D.munkh.body] + (crew() if scene in ["edge", "go"] else [])
func skip() -> void:
	if scene == "gain" and st < .5: return
	finish()
func tap(p: Vector2) -> void:
	if scene == "gain":
		if st > 1.0: finish()
	else: super(p)
func closed(n: String) -> void:
	match n:
		"gain": D.power.burst = 0.0; D.hero.act("sheath"); leave(); D.bag.say("", "Хойд зүгт зам хаалттай байна. Том чулууг хагал")
		"edge": begin("go", []); black = 0.0
		"go": on = false; scene = ""; D.cam.fov = D.FOV; D.coda.start()
func home() -> void:   # coda.gd дууссаны дараа: тоглогч ойн захад үлдэж, цааш хэсэж болно
	ended = true; var H: Node3D = D.hero; black = 0.0; D.cam.fov = D.FOV; H.position = at(SPOT.j); D.munkh.body.position = at(SPOT.m); H.rotation_degrees.y = 180.0; D.munkh.body.rotation_degrees.y = 180.0; H.tip = Vector3.ZERO; H.face.mood = "calm"; D.munkh.body.face.mood = "happy"; on = true; leave(); D._camera(1.0)
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.vel = 0.0; uul.visible = scene != "gain"; if uul.visible: D.cam.far = 90.0
	match scene:
		"gain":
			if not H.armed and H.act_name == "": H.armed = true
			H.gesture(RAISE); H.face.mood = "bold"; B.face.mood = "wow"; H.vel = 0.0; B.vel = 0.0; B.rotation.y = lerp_angle(B.rotation.y, deg_to_rad(yaw_to(B.position, H.position)), 1.0 - exp(-d * 6.0)); H.rotation.y = lerp_angle(H.rotation.y, deg_to_rad(24.0), 1.0 - exp(-d * 4.0)); nod(B, Vector3(-16, 0, 0), d); D.foes.avarga().step(d)
		"edge":
			var l: String = L_()[0]; var who: Node3D = {"h": D.hongor.body, "s": D.tseej.body, "j": D.hero}.get(l, D.hero); var sp: Vector3 = D.tseej.body.position if l in ["s", "j"] else D.hongor.body.position
			go(H, at(SPOT.j), yaw_to(at(SPOT.j), sp), d, 1.6); go(B, at(SPOT.m), yaw_to(at(SPOT.m), sp), d, 1.6)
			for n in crew(): n.vel = 0.0; var to: Vector3 = (who.position if who != n else H.position) - n.position; nod(n, Vector3(0, clampf(wrapf(rad_to_deg(atan2(to.x, to.z)) - n.rotation_degrees.y, -180, 180), -48, 48), 0), d)
			nod(H, Vector3(-3, 0, 0), d); nod(B, Vector3(-12, 0, 0), d); _horse(d)
		"go":   # уул өөд: хоёулаа явна, үлдсэн нь даллана
			if D.hero.gesture and st < .1: H.gesture({}); B.gesture({}); for n in crew(): n.gesture(WAVE if n != D.tseej.body else {}); n.face.mood = "smile"
			var a := at(Vector2(-1.0, -96.0)); var b := at(Vector2(-0.2, -96.0)); go(H, a, 180.0, d, 1.05); go(B, b, 180.0, d, 1.05); nod(H, Vector3.ZERO, d); nod(B, Vector3.ZERO, d)
			for n in crew(): n.vel = 0.0; go(n, n.position, yaw_to(n.position, H.position), d, 1.0); nod(n, Vector3.ZERO, d)
			_horse(d); if st > 4.75: for n in crew() + [H, D.munkh, D.hongor.horse, D.hongor.folk[2]]: n.visible = false   # уул руу ойртоход кадрт байхгүй: зурахгүй
			black = smoothstep(8.6, 9.8, st); if st > 10.0: finish()
func view() -> Array:
	var H: Vector3 = D.hero.position
	match scene:
		"gain": return [H + Vector3(-.62, .78, 0), 3.5, 8.0, 2.0, 3.0]
		"edge":
			match L_()[0]:
				"h": return [D.hongor.body.position + Vector3(.05, .74, 0), 3.7, -10.0, 3.0]
				"s": return [D.tseej.body.position + Vector3(.18, .78, 0), 3.7 if line == 1 else 3.3, 9.0, 3.0]
				_: return [H + Vector3(.18, .74, 0), 3.0, 164.0, 4.0]
	return [Vector3(-.6, 1.25, -84.0), 6.5, 0.0, 3.0]
func _camera(d: float) -> void:
	if scene != "go": super(d); return
	# эхлээд араас нь, дараа нь холын хаалга руу дурандана
	if st < 4.6: var f := st / 4.6; eye(Vector3(-.75, 1.05 + .75 * f, D.hero.position.z - 1.5), 6.2 + 1.5 * f, 0.0, 3.5 - 3.0 * f); D.cam.fov = D.FOV; return
	var c: Camera3D = D.cam; var g := smoothstep(4.6, 9.6, st); var p := Vector3(0.2, 2.2, -80.0); var to := UUL + Vector3(0.1, 5.2 - 0.9 * g, 0); c.fov = lerpf(13.0, 8.6, g); c.position = p; var z := Basis.looking_at(to - p, Vector3.UP); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.field.follow(D.hero.position + Vector3(0, .5, 0), p)
const RAISE := {"uarmR": Vector3(-158, 0, -12), "farmR": Vector3(-14, 0, 0), "handR": Vector3(52, 0, 0), "uarmL": Vector3(-14, 0, 14), "farmL": Vector3(-40, 0, 0), "chest": Vector3(-7, 0, 0), "head": Vector3(-16, 0, 0)}
const WAVE := {"uarmL": Vector3(-158, 0, 26), "farmL": Vector3(-24, 0, 0), "handL": Vector3(0, 0, 14)}

# ---- зурах
const GAIN := ["Шинэ чадвар", "Хүчтэй сэлмийн цохилт", "«Хүч» товчийг дар. Жангар сэлмээ өргөж алтан гэрэл цуглуулаад, урдах бүхнийг цохино. Том чулууг ч хагална."]
func draw(ui: Control) -> void:
	if scene == "gain": D.power.draw(ui); _gain(ui); return
	if scene == "go":
		if black > 0.0: ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0, 0, 0, black))
		if st < 8.0: _skip(ui)
		return
	super(ui)
func _gain(ui: Control) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; var a := smoothstep(0.4, 1.0, st); if a <= 0.0: return
	var w := minf(384 * k, D.size.x * 0.54); var R: PackedStringArray = D.tseej._wrap(GAIN[2], w - 56 * k, 18); var hh := (150 + 25 * R.size()) * k; var r := Rect2(D.size.x - w - 44 * k, (D.size.y - hh) / 2 + (1.0 - a) * 24 * k, w, hh); N._box(ui, r, Color(0.10, 0.075, 0.05, 0.93 * a), Color(1.0, 0.80, 0.34, a), 3.0, 14); var x := r.position.x + 28 * k; var y := r.position.y + 34 * k
	ui.draw_string(D.font, Vector2(x, y), GAIN[0], HORIZONTAL_ALIGNMENT_LEFT, -1, int(15 * k), Color(1.0, 0.74, 0.30, a)); y += 33 * k; ui.draw_string(D.font, Vector2(x, y), GAIN[1], HORIZONTAL_ALIGNMENT_LEFT, -1, int(24 * k), Color(1, 0.95, 0.80, a)); y += 14 * k; ui.draw_line(Vector2(x, y), Vector2(r.end.x - 28 * k, y), Color(1.0, 0.80, 0.34, 0.8 * a), 2 * k); y += 29 * k
	for q in R: ui.draw_string(D.font, Vector2(x, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, int(18 * k), Color(1, 0.97, 0.90, a)); y += 25 * k
	if st > 1.0: var b := Rect2(r.get_center().x - 74 * k, r.end.y - 21 * k, 148 * k, 40 * k); N._box(ui, b, Color(0.62, 0.36, 0.06), YELLOW, 2.0, 20); D._text("За", b.get_center(), 18)
func mark() -> void:   # газрын зураг дээр: чулуу
	if D.trans >= 0.0 or broken or not D.power.have or far_(F.BOULDER) > 7.0: return
	var p := stone_at() + Vector3(0, 2.4, .4); if not D.cam.is_position_behind(p): D._text("!", D.at(p + Vector3(0, 0.05 * sin(clock * 5.0), 0)), 30, D.power.GOLD)
