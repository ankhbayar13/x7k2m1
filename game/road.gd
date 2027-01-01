# Ой сэргэхээс бүлгийн төгсгөл хүртэл (docs/ZOHIOL.txt 9, 10): сэргэх долгион, гэрэлт зам, сахиулын үндэс том чулууг өргөх, буцаж ирсэн амьтад, ойн захын уулзалт, уул өөд явах; уулын ам, Савар uulam.gd. Дараа нь coda.gd. D = demo.gd
# Төлөв (хадгалалтад): awake ой сэргэсэн, broken чулууг зайлуулсан, ended бүлэг төгссөн. **1-р бүлэгт хүч сэрэхгүй** (эзэн 2026-12-29): power.gd-г асаахгүй (D.power.have худал), хуучин хадгалалтад авсан байсан ч.
# Байрлал field.gd ROAD, BOULDER, RIM; загвар env/zam.glb, env/buga.glb, env/tuulai.glb (tools/build_road.py), env/temee2.glb, амьтан amitan.gd
extends "res://scene.gd"
const Amitan := preload("res://amitan.gd")
const Hun := preload("res://d3/hun3d.gd")
const EDGE := [
	["hush", "", {"j": "smile", "m": "happy", "h": "smile", "s": "happy"}, "camel"],   # наймаачин тэмээгээ хөтлөөд өнгөрнө
	["h", "Өвгөн чинь эдгэж байгаа. Чамайг асуусан.", {"j": "wow", "m": "happy", "h": "kind", "s": "happy"}, ""],
	["j", "…Баярлалаа.", {"j": "smile", "m": "happy", "h": "smile", "s": "happy"}, "chest"],
	["h", "Бид хүмүүсийг хамгаална. Би ч бас хүчирхэг болно оо. Дахин уулзана аа.", {"j": "smile", "m": "happy", "h": "bold", "s": "calm"}, "self"],
	["s", "Уулын аманд нэг хүн чамайг хүлээж байгаа. Гар нь жаахан завгүй.", {"j": "wow", "m": "wow", "h": "smile", "s": "happy"}, "point"],
	["j", "Би түүнийг яаж таних вэ?", {"j": "calm", "m": "doubt", "s": "happy"}, "open"],
	["s", "Анзаарахгүй өнгөрөхөд хэцүү дээ.", {"j": "smile", "m": "laugh", "h": "laugh", "s": "happy"}, ""]]
const HAG := [Vector3(-.85, 1.30, .1), Vector3(.80, 1.32, .0), Vector3(0, 1.75, 0), Vector3(-1.05, .50, .2), Vector3(1.05, .52, .2), Vector3(-.05, .95, .35), Vector3(.05, .32, .3)]   # tools/build_road.py-тэй ижил
const PACE := 5.5                    # долгион секундэд хэдэн м
# ойн захын байр: Жангар, Мөнх, Алтанцээж, Хонгор, морь, эмэгтэй, өвгөн, охин (морин дээр)
const SPOT := {"j": Vector2(-1.25, -292.0), "m": Vector2(-0.45, -291.7), "s": Vector2(-2.75, -294.15), "h": Vector2(0.55, -294.45), "horse": Vector2(1.75, -295.0), "f0": Vector2(-3.95, -294.9), "f1": Vector2(-4.7, -294.1)}
const UUL := Vector3(1.6, -2.2, -344.0)
const Uulam := preload("res://uulam.gd")
const HOL := 1.24                     # зурсан алсын уулыг (uul) камераас холдуулж, яг тэр хэмжээгээр нь томруулна: урд нь 3D хавцал багтана
const HARE := [[Vector2(-2.0, -276.0), Vector2(0.9, -276.2)], [Vector2(-3.7, -281.6), Vector2(-1.0, -281.4)], [Vector2(-1.7, -287.2), Vector2(-4.4, -288.4)], [Vector2(2.3, -293.0), Vector2(1.6, -291.4)], [Vector2(-5.2, -292.2), Vector2(-3.4, -290.9)]]
var awake := false; var broken := false; var ended := false
var part := {}; var bul: Node3D; var lock: Array = []; var chunks: Array = []; var jolt := 0.0; var told := 0.0
var uul: Node3D; var gate: Node3D; var wild: Array = []; var birds: MultiMeshInstance3D; var fly := 9.0
var gathered := false; var loaded := false; var lag := 0.0; var clock := 0.0; var black := 0.0
var near := false                    # ярианы үед зөвхөн аваргын эргэн тойронд сэргэнэ, тэр явахад цааш тэлнэ
var path: MeshInstance3D; var glow := 0.0   # гэрэлт зам
var roots: Array = []; var bloom: MultiMesh; var buds: Array = []; var open_ := 0.0   # чулуу өргөх үндэс, замын хоёр талын цэцэг
var trader: Node3D; var camel: Node3D; var pots: Array = []; var beat := 0
const ASIDE := Vector3(3.75, .05, -.55)   # чулууг хажуу тийш тавих шилжилт

func _ready() -> void:
	var g: Node3D = load("res://env/zam.glb").instantiate()
	for m in g.find_children("*", "MeshInstance3D", true, false): part[String(m.name)] = m.mesh
	g.free(); bul = D.field._prop(part.bul, stone_at(), "rock", D.field)
	for i in 8: D.field._block(F.BOULDER + Vector2(-1.75 + i * .5, 0), 1.0, 99.0, false); D.field.solid[-1].append("lock"); lock.append(D.field.solid[-1])   # quest.gd замаа тооцохдоо "lock"-ийг тоохгүй
	var sky: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; varying vec4 vc; void vertex(){ vc = COLOR; } void fragment(){ ALBEDO = vc.rgb; }")
	uul = Node3D.new(); add_child(uul); uul.position = UUL; var far_uul := MeshInstance3D.new(); far_uul.mesh = part.uul; far_uul.material_override = sky; far_uul.scale = Vector3.ONE * HOL; far_uul.position = (Vector3(.2, 2.2, -291.0) - UUL) * (1.0 - HOL); uul.add_child(far_uul)
	gate = Uulam.new(); gate.position = Vector3(0, 1.35, 0); uul.add_child(gate); uul.visible = false
	for i in HARE.size(): var a := Amitan.make("tuulai", randf_range(1.05, 1.35)); add_child(a); a.at(HARE[i][0].x, HARE[i][0].y); a.goal = at(HARE[i][1]); a.visible = false; wild.append(a)
	for w in [[Vector2(3.0, -283.4), Vector2(-0.6, -284.4), 1.0], [Vector2(3.2, -289.2), Vector2(1.5, -289.6), .82]]: var b := Amitan.make("buga", w[2]); add_child(b); b.at(w[0].x, w[0].y); b.goal = at(w[1]); b.visible = false; wild.append(b)
	_birds(); _path()
	for n in [bul.get_child(0), far_uul]: if n is GeometryInstance3D: n.extra_cull_margin = 9999.0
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
func revive() -> void: if not awake: awake = true; near = true; D.field.wave = 0.0; D.field.seen[0] = Vector3.INF; fly = 0.0
func keep() -> Dictionary: return {"awake": awake, "broken": broken, "ended": ended}
func restore(k: Dictionary) -> void:   # хадгалсан тоглоом ачаалахад (save.gd). Сэлмийн хүч awake-ээс мэдэгдэнэ
	var a: bool = k.get("awake", false); var b: bool = k.get("broken", false); var e: bool = k.get("ended", false); loaded = true
	awake = a; D.field.wave = F.ALL if a else -1.0; D.field.seen[0] = Vector3.INF; D.field.set_bow(1.0 if a else 0.0); near = false; lane(1.0 if a else 0.0)
	if a: _bye()
	if b: _open()
	ended = e; if not D.fight: D.env.background_color = D.field.sky()
func tick(d: float) -> void:   # demo.gd: үргэлж (үзэгдэл, тулаанд ч)
	clock += d; jolt = maxf(0.0, jolt - d * 3.0)
	if awake and D.field.wave < (12.5 if near else F.ALL): D.field.wave += PACE * d * (.8 if near else .42 if D.saga.on else 1.0)
	if path.visible: path.material_override.set_shader_parameter("k", glow * (1.0 if not ended else .35))
	if fly < 9.0:
		fly += d; var o: Vector3 = D.hero.position; birds.visible = D.field.visible and fly > 1.2; birds.position = o + Vector3(-9.0 + fly * 2.6, 3.7 + .1 * fly, 3.0 - fly * 2.7); birds.rotation.y = deg_to_rad(136.0)
	else: birds.visible = false
	path.visible = glow > 0.0 and D.field.visible and D.hero.position.z < -255.0 and D.hero.position.z > -297.0
	for c in chunks.duplicate():
		c[2] += d; c[1].y -= 9.6 * d; c[0].position += c[1] * d; c[0].rotation += c[3] * d; var g: float = F.base(c[0].position.x, c[0].position.z) + .12
		if c[0].position.y < g: c[0].position.y = g; c[1] = Vector3(c[1].x * .4, -c[1].y * .3, c[1].z * .4); c[3] *= .4
		if c[2] > 1.7: c[0].scale = Vector3.ONE * maxf(.01, 1.0 - (c[2] - 1.7) / .7)
		if c[2] > 2.4: chunks.erase(c); c[0].queue_free()

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	told = maxf(0.0, told - d); var h: Vector3 = D.hero.position; bul.visible = h.z < -257.0; uul.visible = h.z < -281.0; D.field.vast = 125.0 if uul.visible else 0.0; _wild(d, h)
	if awake and not gathered and all_done(): _gather(loaded)
	loaded = false; lag = lag + d if D.quest.won.has("avarga") and not awake and idle_() else 0.0
	if lag > 1.5: revive(); near = false; D.field.wave = F.ALL; D.field.set_bow(1.0); lane(1.0); farewell(); return   # аваргыг ялсны дараа хадгалсан хуучин тоглоом
	if gathered: _wait(d, h)
	if not idle_(): return
	if not broken and far_(F.BOULDER) < 2.9 and told <= 0.0 and h.z > F.BOULDER.y and not awake: told = 8.0; D.bag.say("", "Асар том чулуу замыг хаажээ")
	if awake and not broken and far_(F.BOULDER) < 5.6 and h.z > F.BOULDER.y and not D.hero.busy(): begin("lift", [])
	if broken and not ended and pair() and far_(F.RIM) < 4.6 and not D.hero.busy():
		if all_done():
			if not gathered: _gather(true)   # энд хадгалаад дахин орсон үед
			begin("edge", EDGE); _camels(.001); snap()
		elif told <= 0.0: told = 8.0; D.bag.say("", "Ойд дуусаагүй ажил үлдсэн байна. Буцаж дуусгая")
func all_done() -> bool: return D.quest.won.has("avarga") and D.tseej.done and D.hongor.freed and D.hongor.saved()
func aimed() -> bool: return false   # power.gd: 1-р бүлэгт хэрэглэхгүй
func hit(_p: Vector3) -> bool: return false
func _open() -> void: broken = true; bul.position = stone_at() + ASIDE; bul.rotation = Vector3(.10, .35, -.16); open_ = 1.0; _flowers(1.0); for q in lock: q[1] = -1.0
func farewell() -> void: _bye(); near = false; D.field.set_bow(1.0); lane(1.0); leave(); D.bag.say("", "Ойн зах руу гарах зам нээгдлээ")
func _bye() -> void: var a: Node3D = D.foes.avarga(); a.on = false; a.wait = 1e9; a.visible = false; a.position = a.home; a.fade(0.0)   # сахиул ойн гүнд явсан

# ---- гэрэлт зам: ROAD дагуух алтан ногоон гэрэл
func _path() -> void:
	var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var P: Array = []; for i in F.ROAD.size() - 1: for j in 14: P.append(F.ROAD[i].lerp(F.ROAD[i + 1], j / 14.0))
	P = P.slice(3) + [F.ROAD[-1], F.RIM, F.RIM + Vector2(0, -2.5)]; for q in 3: P = range(P.size()).map(func(i): return P[i] if i == 0 or i == P.size() - 1 else (P[i - 1] + P[i] * 2.0 + P[i + 1]) / 4.0)
	for i in P.size():
		var n: Vector2 = (P[mini(i + 1, P.size() - 1)] - P[maxi(i - 1, 0)]).normalized(); n = Vector2(-n.y, n.x)
		for j in 5: var w := (j - 2) * .28; var p: Vector2 = P[i] + n * w; V.append(Vector3(p.x, F.height(p.x, p.y) + .045, p.y)); U.append(Vector2(j / 4.0, i / float(P.size() - 1)))
		if i > 0: for j in 4: var a := (i - 1) * 5 + j; I.append_array([a, a + 1, a + 5, a + 1, a + 6, a + 5])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); path = MeshInstance3D.new(); path.mesh = m; path.extra_cull_margin = 60.0; add_child(path)
	path.material_override = D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled; uniform float k = 0.; void fragment(){ float e = pow(sin(UV.x * 3.1416), 1.6); float v = UV.y * 46.; float s = .62 + .22 * sin(v * 1.7 - TIME * 2.2) + .16 * sin(v * 3.1 + UV.x * 9. - TIME * 3.4); float on = smoothstep(0., .08, k * 1.08 - UV.y); float tip = exp(-abs(k * 1.08 - .04 - UV.y) * 34.) * step(k, .995) * step(.01, k); ALBEDO = (vec3(.62, .56, .20) * s * .62 + vec3(1., .9, .5) * tip) * e * on * smoothstep(0., .05, UV.y) * smoothstep(1., .9, UV.y); }")
func lane(v: float) -> void: glow = v
func _flowers(v: float) -> void:   # замын хоёр талд цэцэг дэлгэрнэ
	if bloom == null:
		bloom = MultiMesh.new(); bloom.transform_format = MultiMesh.TRANSFORM_3D; bloom.mesh = D.field.veg[D.field.veg.find_custom(func(v): return v[0] == "flower")][3].mesh; bloom.instance_count = 96; var g := MultiMeshInstance3D.new(); g.multimesh = bloom; g.material_override = D.field._plant("flower", "small"); g.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); D.field.add_child(g); var r := RandomNumberGenerator.new(); r.seed = 12
		for i in 96:
			var f := i / 95.0; var z := lerpf(-275.6, -291.0, f); var x: float = F.ROAD[1].x
			for q in 3: if z <= F.ROAD[q].y and z >= F.ROAD[q + 1].y: x = lerpf(F.ROAD[q].x, F.ROAD[q + 1].x, (z - F.ROAD[q].y) / (F.ROAD[q + 1].y - F.ROAD[q].y))
			buds.append([at(Vector2(x + (1 if i % 2 else -1) * r.randf_range(.72, 1.6), z)), r.randf() * TAU, r.randf_range(1.3, 2.1), f])
	for i in 96: var b: Array = buds[i]; var u := clampf(v * 1.6 - b[3] * .6, .001, 1.0); u = u * (1.0 + .35 * sin(u * PI)); bloom.set_instance_transform(i, Transform3D(Basis(Vector3.UP, b[1]).scaled(Vector3.ONE * b[2] * u), b[0]))
func _sprout() -> void:   # чулууг өргөх ногоон үндэс
	for w in [[-1.35, .55, .5], [-.45, .95, .15], [.55, .95, -.2], [1.40, .5, -.55], [-.9, -.8, .4], [.95, -.8, -.45]]:
		var o := thing("root", D.field, "avzuil", .006); paint(o, 0.0, Vector3(1.0, 5.2, .40)); o.position = stone_at() + Vector3(w[0], -1.6, w[1]); o.rotation = Vector3(-.12 * signf(w[1]), randf() * TAU, 0); o.scale = Vector3(.95, 1.0, .95); roots.append([o, w])
func _wild(d: float, h: Vector3) -> void:   # амьтад: ой сэргэсний дараа модноос гарч ирнэ, ойртвол зай тавина
	for i in wild.size():
		var a: Node3D = wild[i]; var r: float = a.position.distance_to(h); var see: bool = awake and D.field.wave > a.position.distance_to(at(F.AVARGA_SPOT)) and h.z < -267.0 and r < 16.0; a.visible = see; if not see: continue
		var hare: bool = a.kind == "tuulai"; if not a.has_meta("home"): a.set_meta("home", a.goal)
		if r > (6.5 if i < 5 else 9.0) and not a.has_meta("came"): a.step(d); continue   # Жангар ойртоход л гарч ирнэ
		a.set_meta("came", true); var away := a.position - h; away.y = 0.0
		if r < (1.3 if hare else 1.9): a.goal = D.field.move(a.position + away.normalized() * 1.4, 0.0)
		elif r > 3.2 and a.off() < .1: a.goal = a.get_meta("home")
		a.graze = lerpf(a.graze, 1.0 if r > 3.6 and sin(a.clock * .35) > -.2 else 0.0, 1.0 - exp(-d * 2.5)); a.live(d, 1.7 if hare else (1.0 if r > 2.4 else 2.1))

# ---- наймаачин тэмээгээ хөтлөн өнгөрнө: ойн захын арын зам, z -298
func _camels(d: float) -> void:
	if trader == null:
		trader = Hun.make(3); add_child(trader); trader.set_process(false); trader.land = F.height; for m in trader.part: D.munkh._share(trader.part[m], D.hero.part.get(m, D.hero.part.body))
		camel = Amitan.make("temee2"); add_child(camel); trader.position = at(Vector2(-4.7, -298.0)); trader.rotation_degrees.y = 90.0; camel.at(-6.75, -298.1); camel.rotation_degrees.y = 90.0; trader.face.mood = "happy"
	var x := trader.position.x; var stop_: bool = scene == "edge" and L_()[0] == "hush" and x > -1.15 and (t < 3.9 or x < -1.1)   # дээлийг хараад толгой дохино
	if x > 9.0: _no_camel(); return
	var v := 0.0 if stop_ else 1.55; trader.vel = lerpf(trader.vel, v, 1.0 - exp(-d * 6.0)); trader.position = at(Vector2(x + trader.vel * d, -298.0)); nod(trader, Vector3(24.0 * sin(clampf((t - 2.75) / 1.0, 0.0, 1.0) * PI), -62.0, 0) if stop_ or t < 4.5 and scene == "edge" and L_()[0] == "hush" else Vector3.ZERO, d); trader.step(d)
	camel.goal = at(Vector2(trader.position.x - 2.05, -298.1)); camel.live(d, minf(1.55, 3.0 * camel.off()))
func _no_camel() -> void: if trader and trader.visible: trader.visible = false; camel.visible = false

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
func started(l: Array) -> void: quiet = 5.4 if l[3] == "camel" else 2.0
func cast() -> Array: return [D.hero, D.munkh.body] + (crew() if scene in ["edge", "go"] else [])
func closed(n: String) -> void:
	match n:
		"lift":
			_open(); for w in roots: w[0].queue_free()
			roots.clear(); leave(); D.bag.say("", "Зам нээгдлээ!")
		"edge": begin("go", []); black = 0.0
		"go": on = false; scene = ""; D.cam.fov = D.FOV; _no_camel(); D.coda.start()
func home() -> void:   # coda.gd дууссаны дараа: тоглогч ойн захад үлдэж, цааш хэсэж болно
	ended = true; var H: Node3D = D.hero; black = 0.0; D.cam.fov = D.FOV; H.position = at(SPOT.j); D.munkh.body.position = at(SPOT.m); H.rotation_degrees.y = 180.0; D.munkh.body.rotation_degrees.y = 180.0; H.tip = Vector3.ZERO; H.face.mood = "calm"; D.munkh.body.face.mood = "happy"; on = true; leave(); D._camera(1.0)
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.vel = 0.0; uul.visible = scene != "lift"; D.field.vast = 125.0 if uul.visible else 0.0
	match scene:
		"lift":   # үндэс ургаж чулууг өргөөд хажуу тийш тавина, цэцэг дэлгэрнэ
			if st <= d * 1.5: beat = 0; _sprout(); _flowers(0.0)
			H.face.mood = "wow"; B.face.mood = "wow"; go(H, at(F.BOULDER + Vector2(-.5, 4.3)), 180.0, d, 1.7); go(B, at(F.BOULDER + Vector2(.35, 4.6)), 180.0, d, 1.9); nod(H, Vector3(-10, 0, 0), d); nod(B, Vector3(-16, 0, 0), d)
			var g := smoothstep(.35, 1.3, st); var up := smoothstep(1.35, 2.5, st); var off := smoothstep(2.4, 3.9, st); var dn := smoothstep(3.7, 4.4, st); var gone_ := smoothstep(4.5, 5.2, st); var y := 1.15 * up * (1.0 - dn)
			bul.position = stone_at() + ASIDE * off + Vector3(0, y + .02 * sin(st * 31.0) * up * (1.0 - dn), 0); bul.rotation = Vector3(.10, .35, -.16) * off
			for w in roots: w[0].position = stone_at() + ASIDE * off * .92 + Vector3(w[1][0], lerpf(-1.6, -.62, g) + y * .92 - 1.3 * gone_, w[1][1]); w[0].rotation.z = w[1][2] * (.5 + .3 * up) + .03 * sin(st * 5.0 + w[1][0] * 4.0)
			if beat == 0 and st > .35: beat = 1; D.duu.play("creak", 1.0, .7); D.foes.shake(.5); for i in 10: D.fx.dust(stone_at() + Vector3(randf_range(-1.8, 1.8), 0, .9), 2, .8)
			if beat == 1 and st > 1.4: beat = 2; D.duu.play("boulder", .9, .9); D.duu.play("creak", .9, .5, .5)
			if beat == 2 and st > 4.25: beat = 3; jolt = 1.4; D.duu.play("slam", 1.0, .75); D.fx.dust(bul.position + Vector3(0, 0, .8), 14, 1.4, 4)
			if beat == 3 and st > 4.6: beat = 4; D.duu.play("done", .8, 1.1); H.face.mood = "smile"; B.face.mood = "happy"
			if beat == 4: H.face.mood = "smile"; B.face.mood = "happy"
			_flowers(smoothstep(4.3, 6.0, st)); if st > 6.6: finish()
		"edge":
			_camels(d); var l: String = L_()[0]; var who: Node3D = {"hush": trader, "h": D.hongor.body, "s": D.tseej.body, "j": D.hero}.get(l, D.hero); var sp: Vector3 = D.tseej.body.position if l in ["s", "j"] else trader.position if l == "hush" else D.hongor.body.position
			go(H, at(SPOT.j), yaw_to(at(SPOT.j), sp), d, 1.6); go(B, at(SPOT.m), yaw_to(at(SPOT.m), sp), d, 1.6)
			for n in crew(): n.vel = 0.0; var to: Vector3 = (who.position if who != n else H.position) - n.position; nod(n, Vector3(0, clampf(wrapf(rad_to_deg(atan2(to.x, to.z)) - n.rotation_degrees.y, -180, 180), -48, 48), 0), d)
			nod(H, Vector3(-3, 0, 0), d); nod(B, Vector3(-12, 0, 0), d); _horse(d)
		"go":   # уул өөд: хоёулаа явна, үлдсэн нь даллана
			if D.hero.gesture and st < .1: H.gesture({}); B.gesture({}); for n in crew(): n.gesture(WAVE if n != D.tseej.body else {}); n.face.mood = "smile"
			var a := at(Vector2(-1.0, -307.0)); var b := at(Vector2(-0.2, -307.0)); go(H, a, 180.0, d, 1.05); go(B, b, 180.0, d, 1.05); nod(H, Vector3.ZERO, d); nod(B, Vector3.ZERO, d)
			_camels(d); for n in crew(): n.vel = 0.0; go(n, n.position, yaw_to(n.position, H.position), d, 1.0); nod(n, Vector3.ZERO, d)
			_horse(d); if st > 4.75: for n in crew() + [H, D.munkh, D.hongor.horse, D.hongor.folk[2]]: n.visible = false   # уул руу ойртоход кадрт байхгүй: зурахгүй
			black = smoothstep(8.6, 9.8, st); if st > 10.0: finish()
func view() -> Array:
	var H: Vector3 = D.hero.position
	match scene:
		"lift": return [stone_at() + Vector3(.35 + 1.0 * smoothstep(2.4, 4.0, st), 1.5, 1.2), 8.6, 9.0, 8.0, 2.8] if st < 4.5 else [Vector3(-1.4, .9, F.BOULDER.y - 2.6), 7.6, 4.0, 13.0, 1.8]
		"edge":
			match L_()[0]:
				"hush": return [Vector3(-1.25 + .22 * (trader.position.x + 1.0), 1.12, -297.6), 6.3, -3.0, 4.0, 2.6]
				"h": return [D.hongor.body.position + Vector3(.05, .74, 0), 3.7, -10.0, 3.0]
				"s": return [D.tseej.body.position + Vector3(.18, .78, 0), 3.7 if L_()[3] == "point" else 3.3, 9.0, 3.0]
				_: return [H + Vector3(.18, .74, 0), 3.0, 164.0, 4.0]
	return [Vector3(-.6, 1.25, -295.0), 6.5, 0.0, 3.0]
func _camera(d: float) -> void:
	if scene != "go": super(d); return
	# эхлээд араас нь, дараа нь холын хаалга руу дурандана
	if st < 4.6: var f := st / 4.6; eye(Vector3(-.75, 1.05 + .75 * f, D.hero.position.z - 1.5), 6.2 + 1.5 * f, 0.0, 3.5 - 3.0 * f); D.cam.fov = D.FOV; return
	var c: Camera3D = D.cam; var g := smoothstep(4.6, 9.6, st); var p := Vector3(0.2, 2.2, -291.0); var to := UUL + Vector3(0.1, 5.2 - 0.9 * g, 0); c.fov = lerpf(13.0, 8.6, g); c.position = p; var z := Basis.looking_at(to - p, Vector3.UP); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.field.follow(D.hero.position + Vector3(0, .5, 0), p)
const RAISE := {"uarmR": Vector3(-158, 0, -12), "farmR": Vector3(-14, 0, 0), "handR": Vector3(52, 0, 0), "uarmL": Vector3(-14, 0, 14), "farmL": Vector3(-40, 0, 0), "chest": Vector3(-7, 0, 0), "head": Vector3(-16, 0, 0)}
const WAVE := {"uarmL": Vector3(-158, 0, 26), "farmL": Vector3(-24, 0, 0), "handL": Vector3(0, 0, 14)}

# ---- зурах
func draw(ui: Control) -> void:
	if scene == "go":
		if black > 0.0: ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0, 0, 0, black))
		return
	super(ui)
func mark() -> void: pass
