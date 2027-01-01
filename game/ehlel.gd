# Бүлгийн эхлэл ба боссын өмнөх зам: чирсэн мөр, унасан мод, Мөнхийн хонгилыг ухаж буй хоёр мангас (анхны тулаан), замын заавал ялах мангасууд, боссын манан хаалт. D = demo.gd
# Заавар, товч нэг нэгээр гарах нь zaavar.gd (D.zaa). Тулааныг нь tul3.gd явуулна: plan() тулаан бүрийн онцлогийг хэлнэ.
# **Замын тулаан нэмэх, зөөх, хасах бол GUARDS-ын мөрийг л засна.** Даалгаврын мөр нь quest.gd LIST-д "g_<id>"-аар өөрөө нэмэгдэнэ (byalah: аль даалгаврын өмнө). Дундуур нь оньсого нэмэхэд quest.gd LIST-д л бичнэ.
extends Node3D
const F := preload("res://field.gd")
const Zaavar := preload("res://zaavar.gd")
const Garalt := preload("res://garalt.gd")
const START := Vector2(0.35, 5.0)    # шинэ тоглоом эндээс эхэлнэ
const TRUNK := Vector2(0.30, 2.55)   # замыг хөндөлсөн унасан мод
const TRUNK_H := 0.34
const MARKS: Array[Vector2] = [Vector2(.45, 6.4), Vector2(.30, 4.2), Vector2(.35, 2.4), Vector2(.75, .2), Vector2(1.25, -1.9), Vector2(2.35, -4.4), Vector2(2.45, -6.1), Vector2(1.55, -8.1), Vector2(.55, -10.1), Vector2(-.9, -11.7), Vector2(-2.1, -12.9), Vector2(-2.6, -15.0)]   # чирсэн мөр
const STUMPS := [[Vector2(-1.75, 3.35), 1.0, 0.4], [Vector2(2.05, 1.35), 0.85, 2.0], [Vector2(-.75, -2.6), 0.9, 3.4], [Vector2(3.95, -5.1), 1.0, 5.0], [Vector2(.35, -6.7), 0.8, 1.2]]   # хугарсан модны ёзоор: [байр, хэмжээ, эргэлт]
# hide: овоолсон навчинд нуугдаж отно; pair: хоёулаа зэрэг тулалдана (бусад нь дараалж орж ирнэ).
# **Тоонууд түр.** hp амь, dmg хор хэд дахин; kinds дараалж орж ирэх мангасууд; teach энэ тулаанд заах товч
const FIRST := {"id": "first", "at": [Vector2(2.22, -7.30), Vector2(2.62, -8.72)], "kinds": ["navch", "navch"], "hp": [0.66, 0.85], "dmg": 0.6, "floor": 20.0}
const GUARDS := [
	{"id": "yast", "say": "Чулуун ястыг ял", "before": "mur", "at": Vector2(-2.3, -13.7), "kinds": ["yast"], "hp": [1.0], "dmg": 0.55, "teach": "sling"},
	{"id": "navch", "say": "Навчин шулмасыг ял", "before": "ger", "at": Vector2(-1.5, -64.4), "kinds": ["navch"], "hp": [1.2], "dmg": 0.8, "hide": true},
	{"id": "yast2", "say": "Хоёр мангасыг ял", "before": "naim", "at": Vector2(3.0, -87.4), "kinds": ["yast", "navch"], "hp": [0.9, 0.8], "dmg": 0.6, "pair": true},
	{"id": "hoyor", "say": "Мөөгөн могойг ял", "before": "gurav", "at": Vector2(-1.4, -140.2), "kinds": ["mogoi", "navch"], "hp": [1.15, 1.0], "dmg": 1.0},
	{"id": "ervee", "say": "Шөнийн эрвээхэйг ял", "before": "boss", "at": Vector2(0.0, -160.0), "kinds": ["ervee"], "hp": [1.6], "dmg": 1.1},
	{"id": "hojuul", "say": "Дараагийн дэн рүү яв", "before": "shagai", "at": Vector2(2.0, -212.0), "mark": Vector2(9.0, -218.6), "kinds": ["hojuul"], "hp": [1.5], "dmg": 1.0},
	{"id": "aalz", "say": "Аалзан шулмасыг ял", "before": "jil", "at": Vector2(1.2, -223.8), "kinds": ["aalz"], "hp": [1.7], "dmg": 1.0},
	{"id": "heree", "say": "Хар хэрээг ял", "before": "aya", "at": Vector2(1.6, -235.4), "kinds": ["heree"], "hp": [1.6], "dmg": 1.0},
	{"id": "melhii", "say": "Намгийн мэлхийг ял", "before": "gate", "at": Vector2(1.0, -245.0), "kinds": ["melhii"], "hp": [1.9], "dmg": 1.0}]
# заавал биш: замын хажуугаар тэнүүчилнэ. Суугаад тойроод явж болно, ялбал хувцас унана
const ROAM := [["navch", Vector2(0.0, -53.5)], ["yast", Vector2(.8, -72.0)], ["mogoi", Vector2(2.4, -121.0)], ["navch", Vector2(-2.4, -134.8)], ["hojuul", Vector2(-4.0, -233.4)], ["aalz", Vector2(6.0, -240.0)]]
# үзэгдлээс дуудагдах тулаанууд (ard.gd): spring() хүртэл харагдахгүй, даалгаврын мөргүй. folk: хүмүүсийг хамгаална, ally: Хонгор хамт, эхний хоёр нь тоглогч руу, сүүлийн хоёр нь Хонгор руу (hos.gd)
const EXTRA := [
	{"id": "ard1", "at": Vector2(6.6, -169.0), "kinds": ["navch"], "hp": [1.8], "dmg": 0.9, "folk": true},
	{"id": "ard2", "at": Vector2(12.0, -160.0), "kinds": ["yast", "navch"], "hp": [1.1, 1.2], "dmg": 0.9, "folk": true},
	{"id": "am", "at": Vector2(-1.2, -184.6), "kinds": ["navch", "ervee", "navch", "yast"], "hp": [1.15, 1.1, 1.2, 1.1], "dmg": 0.8, "ally": true, "pair": true}]
const LATE := ["hojuul", "aalz", "heree", "melhii"]   # эхний боссын цаадах замын мангасууд
const WALL_R := 5.0                  # боссын талбайг тойрсон манан
const SEE := 3.5                     # анхны тулаан эхлэх зай
var D: Node
var fought := false                  # Мөнхийн модны дэргэдэх тулааныг ялсан
var lost := {}                       # хэдэн удаа ялагдсан: хоёр дахиас нь мангас бага багаар суларна, хэн ч гацахгүй
var opened_ := false
var won: Array = []                  # ялсан GUARDS-ын id
var gang := {}                       # id -> [мангас, ...]
var lock: Array = []; var wall := MeshInstance3D.new(); var up := 1.0; var told := 0.0; var chip := 0.0
var now := {}                        # явж буй тулааны төлөвлөгөө

static func rows(b: String) -> Array: return GUARDS.filter(func(g): return g.before == b)
func _ready() -> void:
	for f in D.foes.all:
		if f.guard != "": gang.get_or_add(f.guard, []).append(f)
	_marks(); _trees(); _wall()
	if Zaavar.off: fought = true; won = early() + LATE
	else: _dawn(); D.yaw = 180.0; D.hero.rotation_degrees.y = 180.0
	_sync()
# ---- эхний агшин: киноны сүүлийн зураг шиг. Камер Жангарын араас, газраас өргөгдөнө; ой нил ягаан, манантай, анхны тулаан хүртэл аажмаар ердийн болно
const FROM := 7.4                    # эндээс ой руу алхаж орно
const RISE := [1.5, 5.2]             # камер өргөгдөж эхлэх, дуусах (сек)
var rise := -1.0                     # -1 бол үзэгдэл байхгүй
var beam := Node3D.new(); var quick := false
func _dawn() -> void:
	rise = 0.0; D.hero.position = D.field.solve(Vector3(START.x, 0, FROM)); D.look = D.hero.position; add_child(beam); D.field.dawn = 1.0
	var m: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never; uniform float k = 1.; uniform vec3 eye; varying vec3 wp; varying float s; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; s = MODEL_MATRIX[3].x * 3.7 + MODEL_MATRIX[3].z; } void fragment(){ float x = abs(UV.x - .5) * 2.; float a = 0.; vec3 c = vec3(.62, .30, .95); if (COLOR.r > .5){ float r = length((UV - .5) * vec2(2., 2.)); a = pow(max(0., 1. - r), 1.6) * .80; c = mix(vec3(.55, .28, .85), vec3(1., .80, 1.), pow(max(0., 1. - r), 2.5)); } else { float y = UV.y; a = (exp(-x * x * 26.) + .28 * exp(-x * x * 4.)) * smoothstep(0., .12, y) * smoothstep(1., .82, y) * (.55 + .45 * sin(y * 9. + s * 5. - TIME * 1.1)) * .62; } ALBEDO = c; ALPHA = a * k * smoothstep(1.5, 3.5, distance(wp, eye)); }")
	for w in [[Vector3(.4, 2.0, -5.6), Vector2(9.0, 6.4), 1.0], [Vector3(-2.6, 2.3, -.6), Vector2(.5, 4.4), 0.0], [Vector3(-1.7, 2.5, -2.4), Vector2(.36, 4.6), 0.0], [Vector3(3.0, 2.4, -1.4), Vector2(.5, 4.6), 0.0], [Vector3(2.0, 2.6, -3.4), Vector2(.36, 4.8), 0.0], [Vector3(-3.8, 2.4, 1.4), Vector2(.4, 4.6), 0.0], [Vector3(4.3, 2.4, 1.0), Vector2(.4, 4.6), 0.0]]:
		var n := MeshInstance3D.new(); var q := ArrayMesh.new(); var z: Vector2 = w[1] / 2.0; var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-z.x, -z.y, 0), Vector3(z.x, -z.y, 0), Vector3(z.x, z.y, 0), Vector3(-z.x, z.y, 0)]); A[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]); var c := Color(w[2], 0, 0); A[Mesh.ARRAY_COLOR] = PackedColorArray([c, c, c, c]); A[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]); q.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); n.mesh = q; n.material_override = m; n.position = w[0] + Vector3(0, F.base(w[0].x, w[0].z), 0); beam.add_child(n)
func undawn() -> void: rise = -1.0; D.field.dawn = 0.0; D.ui.modulate.a = 1.0; D.pad.modulate.a = 1.0; if beam.get_parent(): beam.queue_free(); beam = Node3D.new()
func rising() -> bool: return rise >= 0.0 and rise < RISE[1]
func rise_step(d: float) -> void:   # demo.gd _camera-ийн дараа
	if rise < 0.0: return
	var run: bool = D.save.js == null or D.save.on; var h: Node3D = D.hero; var z: float = h.position.z
	if fought: undawn(); return
	var k := smoothstep(-6.5, 1.0, z) * lerpf(1.0, 0.62, smoothstep(RISE[0], RISE[1] + 1.5, rise)); D.field.dawn = k; if beam.get_child_count() > 0: var m: ShaderMaterial = beam.get_child(0).material_override; m.set_shader_parameter("k", k); m.set_shader_parameter("eye", D.cam.global_position); beam.visible = k > 0.01
	if not run: rise = 0.0
	elif rise < RISE[1] + 1.5:
		if D.stick().length() > 0.2: quick = true
		rise += d * (2.2 if quick and rise > 0.8 else 1.0)
	D.ui.modulate.a = smoothstep(RISE[1] - 1.6, RISE[1] - 0.8, rise); D.pad.modulate.a = D.ui.modulate.a
	var q := smoothstep(RISE[0], RISE[1], rise); if q >= 1.0: D.cam.fov = D.FOV; return
	var c: Transform3D = D.cam.global_transform; var p: Vector3 = h.position; var e := p + Vector3(0.16, 0.30, 1.75 - 0.25 * smoothstep(0.0, RISE[0], rise)); e.y = maxf(e.y, F.height(e.x, e.z) + 0.22); var a := Transform3D(Basis.looking_at(p + Vector3(-0.02, 0.74, -1.2) - e, Vector3.UP), e)
	var mid := e.lerp(c.origin, q) + Vector3(0, 0.0, 0.5 * sin(q * PI)); D.cam.global_transform = Transform3D(Basis(a.basis.get_rotation_quaternion().slerp(c.basis.orthonormalized().get_rotation_quaternion(), smoothstep(0.0, 1.0, q))), mid); D.cam.fov = lerpf(52.0, D.FOV, q)
	D.field.follow(p + Vector3(0, 0.5, 0), D.cam.global_position)
func strolls() -> bool: return rise >= 0.0 and rise < 2.9 and not quick and D.hero.position.z > START.y + 0.1 and (D.save.js == null or D.save.on)   # тоглогч хөдөлгөөгүй бол өөрөө алхана
func keep() -> Dictionary: return {"fought": fought, "won": won}
func restore(d: Dictionary) -> void:
	undawn()
	fought = d.get("fought", false); won = Array(d.get("won", [])).filter(func(i): return i is String); if D.save.moved and "hoyor" in won: won = early()   # богино ойд бүх замын тулааныг ялсан байсан
	_sync()
func old(j: Dictionary) -> void:   # энэ хэсэг нэмэгдэхээс өмнөх хадгалалт: Мөнхтэй уулзсан бол замын тулаан, манан байхгүй, буцаж явуулахгүй
	var P: Dictionary = j.get("parts", {}); var met: bool = P.get("munkh", {}).get("met", false) or P.get("quest", {}).get("won", {}).has("boss")
	fought = met; won = early() if met else []; _sync()
func past() -> void:   # сахиулын нутгийг туулсан хуучин хадгалалт (haalga.gd)
	for i in LATE: if not i in won: won.append(i)
	_sync(); D.quest.sync()
func beaten(id: String) -> bool: return fought if id == "first" else id in won
func early() -> Array: return GUARDS.map(func(g): return g.id).filter(func(i): return not i in LATE)
func clear() -> bool: return early().all(func(i): return i in won)   # эхний боссын манан: түүний цаадахыг тоолохгүй
func spec(id: String) -> Dictionary: return FIRST if id == "first" else (GUARDS + EXTRA).filter(func(g): return g.id == id)[0]
func at(id: String) -> Vector3: var L: Array = gang[id].filter(func(f): return f.on); return (L[0] if not L.is_empty() else gang[id][0]).position
func _sync() -> void:   # төлөвт тааруулна
	for id in gang:
		for i in gang[id].size():
			var f: Node3D = gang[id][i]; f.on = not beaten(id) and not extra(id); f.wait = 1e9; f.visible = f.on; f.position = f.home; f.goal = f.home; f.lift = 0.0; f.dig = id == "first"; f.mind = ""; f.sus = 0.0; f.hid = f.on and i == 0 and spec(id).get("hide", false); f.play("dig" if f.dig else "idle")
			if f.dig: var to: Vector2 = F.MUNKH_SPOT + Vector2(.25, .15) - Vector2(f.home.x, f.home.z); f.rotation.y = atan2(to.x, to.y)
			if i > 0 and not f.dig: f.on = false; f.visible = false   # хоёр дахь нь тулааны дундуур л гарч ирнэ
	_heaps(); if clear(): _open(); up = 0.0
var heaps := {}                      # id -> овоолсон навч
func _heaps() -> void:
	for id in gang:
		var f: Node3D = gang[id][0]
		if f.hid and not heaps.has(id): heaps[id] = Garalt.pile(D, f.home, self)
		elif not f.hid and heaps.has(id): heaps[id].queue_free(); heaps.erase(id)
func _lurk(d: float) -> void:   # хажуугаар нь өнгөрөхөд сэрхийнэ, ойртоход үсрэн гарна; түрүүлж цохивол чимээгүй цохилт
	for id in heaps:
		var f: Node3D = gang[id][0]; var n: Node3D = heaps[id]; var h: Node3D = D.hero; var r: float = f.home.distance_to(h.position); n.visible = r < 30.0; if r > 5.0 or not f.hid: continue
		var k := maxf(0.0, sin(chip_ * 2.3)); chip_ += d; n.scale = Vector3(1, 1.0 + .10 * k * absf(sin(chip_ * 31.0)), 1); if k > .7 and randf() < d * 5.0: D.fx.add("leaf", f.home + Vector3(randf_range(-.3, .3), .35, randf_range(-.3, .3)), Vector3(randf_range(-.3, .3), randf_range(.3, .7), randf_range(-.3, .3)), .8)
		if D.trans >= 0.0 or not D.spot.is_empty() or h.lift > 0.3: continue
		var g: float = h.act_t / h.LEN[h.act_name] if h.busy() else 0.0; var cut: bool = D.DMG.has(h.act_name) and g > .3 and g < .6 and r < 1.3
		if r < 1.55 or cut: f.hid = false; f.visible = true; f.position = f.home; D.garalt.burst(f.home); D.foes.shake(.6); n.visible = false; D.mob = f; D.f3.sneak = cut; D.f3.caught = not cut; D.f3.touch(f, cut); return
var chip_ := 0.0
func extra(id: String) -> bool: return EXTRA.any(func(g): return g.id == id)
func spring(id: String, p: Vector3) -> void: var f: Node3D = gang[id][0]; f.on = true; f.visible = true; f.position = p; f.wait = 1e9; D.mob = f; D.peace = 0.0; D.f3.touch(f, false)   # отолт: шууд тулаан
func _open() -> void: for s in lock: s[1] = -1.0

# ---- тулаан (tul3.gd): {hp, dmg, floor, rest: дараалж орох мангасууд, teach}
func plan(f: Node3D) -> Dictionary:
	if f.guard == "" or beaten(f.guard): now = {}; return now
	var L: Array = gang[f.guard].duplicate(); L.erase(f); L.push_front(f); var S := spec(f.guard); var e := maxi(0, int(lost.get(f.guard, 0)) - 1); now = {"id": f.guard, "hp": S.hp.map(func(h): return h * pow(0.9, e)), "dmg": S.dmg * pow(0.8, e), "floor": S.get("floor", 0.0), "rest": L.slice(1), "all": L, "teach": S.get("teach", ""), "folk": S.get("folk", false), "ally": S.get("ally", false), "pair": S.get("pair", false), "i": 0}
	return now
func finish(ok: bool) -> void:   # тулаан дуусав
	if now.is_empty(): return
	if not ok: lost[now.id] = lost.get(now.id, 0) + 1
	if ok:
		if now.id == "first": fought = true
		elif not now.id in won: won.append(now.id)
		D.save.now.call_deferred()
	elif now.all.any(func(f): return f.kind == "yast"): D.bag.say.call_deferred("", "Хуяг нь хатуу. Чавхаар мануулаад цохь")   # ялагдсаны дараах сэжүүр
	elif now.id == "heree": D.bag.say.call_deferred("", "Шунгахад нь бултвал зоогдоно. Чавх ч унагана")
	for f in now.all: f.fade(0.0)
	now = {}; _sync()

# ---- хэсэх үед кадр бүр
func step(d: float) -> void:
	told = maxf(0.0, told - d); var h: Vector3 = D.hero.position
	if not fought and h.z < 0.5:
		chip -= d; var G: Array = gang.first
		if chip <= 0.0: chip = 0.24; var f: Node3D = G[randi() % 2]; var a: Vector3 = f.global_basis.z; D.fx.dust(f.position + a * 0.42, 2, 0.5, 2); D.duu.play("dig" if randf() < 0.5 else "chop", 0.55 * D.duu.near(f.position, 9.0), randf_range(0.9, 1.2))
		var mid: Vector3 = (G[0].position + G[1].position) / 2; var on: bool = D.hero.act_name == "" or D.hero.act_name == "sheath"
		if Vector2(h.x - mid.x, h.z - mid.z).length() < SEE and D.trans < 0.0 and D.spot.is_empty() and D.hero.lift < 0.02 and on: var f: Node3D = G[0] if G[0].position.distance_to(h) < G[1].position.distance_to(h) else G[1]; D.mob = f; D.f3.touch(f, false); return
	_lurk(d); if D.f3.on: return
	var c: bool = clear(); if c and not opened_: opened_ = true; _open(); D.duu.play("fog", 0.6)
	var r := Vector2(h.x - F.BOSS_SPOT.x, h.z - F.BOSS_SPOT.y).length(); wall.visible = up > 0.0 and r < 19.0; if wall.visible: wall.material_override.set_shader_parameter("up", up); wall.material_override.set_shader_parameter("hero", h)
	if c and up > 0.0 and (up < 1.0 or r < WALL_R - 0.2 or D.saga.greeted or not D.foes.all[-2].on): up = maxf(0.0, up - d / 1.1)   # зам нээгдсэн ч дотор нь ортол манан цаадхыг нуана
	if c and up == 1.0 and r < WALL_R + 3.0 and told <= 0.0: told = 60.0; D.bag.say("", "Манан дундуур орох зам гарлаа")
	if not c and r < WALL_R + 1.1 and told <= 0.0: told = 6.0; D.bag.say("", "Хар манан замыг хаажээ. Эхлээд замын мангасуудыг ял")

# ---- чирсэн мөр: газрын хэлбэрийг дагасан тууз, хоёр ховил, хумсны зураас
func _marks() -> void:
	var c := Curve2D.new(); for i in MARKS.size(): var a := MARKS[maxi(i - 1, 0)]; var b := MARKS[mini(i + 1, MARKS.size() - 1)]; c.add_point(MARKS[i], (a - b) / 6.0, (b - a) / 6.0)
	var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var l := c.get_baked_length(); var n := int(l / 0.22); var W := 6
	for i in n + 1:
		var s := l * i / n; var p := c.sample_baked(s); var q := c.sample_baked(minf(s + 0.1, l)) - c.sample_baked(maxf(s - 0.1, 0.0)); var side := Vector2(-q.y, q.x).normalized() * 0.52; p += side * 0.35 * sin(s * 1.1)
		for j in W + 1: var x := j * 2.0 / W - 1.0; var w := p + side * x; V.append(Vector3(w.x, F.base(w.x, w.y) + 0.022, w.y)); U.append(Vector2(x, s))
		if i < n: for j in W: var o := i * (W + 1) + j; I.append_array([o, o + 1, o + W + 1, o + 1, o + W + 2, o + W + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var g := MeshInstance3D.new(); g.mesh = m; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.material_override = D.field._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform vec3 hero = vec3(0.); varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
float h(vec2 p){ return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
float n(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f); return mix(mix(h(i), h(i + vec2(1., 0.)), f.x), mix(h(i + vec2(0., 1.)), h(i + vec2(1., 1.)), f.x), f.y); }
void fragment(){ float x = UV.x + (n(UV * vec2(2., 1.6)) - .5) * .22; float s = UV.y; float r = n(vec2(x * 9., s * 2.2)); float w = .15 + .07 * n(vec2(3., s * 1.3)); float g = 0.; float rim = 0.;
	for (int i = 0; i < 2; i++){ float c = i == 0 ? -.36 : .30; float e = abs(x - c) / w; g = max(g, 1. - smoothstep(.55, 1.05, e + (r - .5) * .7)); rim = max(rim, smoothstep(.9, 1.15, e + (r - .5) * .5) * (1. - smoothstep(1.25, 1.7, e))); }
	float t = fract(s * .31); float claw = 0.; for (int i = 0; i < 3; i++){ float c = -.10 + .10 * float(i) + .16 * (t - .25); claw = max(claw, (1. - smoothstep(.012, .034, abs(x - c))) * step(t, .26) * smoothstep(0., .04, t)); }
	float a = max(g * .74, claw * .80); vec3 c = mix(vec3(.095, .050, .026), vec3(.17, .095, .05), r); c = mix(c, vec3(.60, .43, .25), rim * (1. - a)); a = max(a, rim * .42); a *= smoothstep(0., .9, s) * (1. - smoothstep(9., 13., length(wp.xz - hero.xz))); ALBEDO = c; ALPHA = a; }"); g.material_override.render_priority = -2; D.field.add_child(g)

# ---- унасан мод, ёзоор
func _trees() -> void:
	var M: Dictionary = D.field.meshes(); var y := F.base(TRUNK.x, TRUNK.y)
	var g: MeshInstance3D = D.field._prop(M.dead, Vector3(TRUNK.x - 1.75, y + 0.13, TRUNK.y + 0.10), "step", D.field); g.basis = Basis.from_euler(Vector3(0, -0.06, deg_to_rad(-91.0))) * Basis(Vector3.UP, 2.5) * Basis.from_scale(Vector3(1.5, 1.35, 1.5))
	for i in 13: var x := TRUNK.x - 1.75 + i * 0.27; D.field._block(Vector2(x, TRUNK.y + 0.06 + 0.06 * (x - TRUNK.x)), 0.15, F.base(x, TRUNK.y) + TRUNK_H, false); D.field.solid[-1].append("jump")   # сум дээгүүр нь заана
	for s in STUMPS: var p: Vector2 = s[0]; D.field._prop(_stump(s[1], int(s[2] * 10.0)), Vector3(p.x, F.base(p.x, p.y) - 0.04, p.y), "step", D.field).rotation.y = s[2]; D.field._block(p, 0.17 * s[1], F.base(p.x, p.y) + 0.45, false)
func _stump(z: float, sd: int) -> ArrayMesh:   # хугарсан ёзоор: иртэй дээд ирмэг
	var r := RandomNumberGenerator.new(); r.seed = sd; var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var n := 9; var top: Array = []; var bark := Color(0.40, 0.27, 0.18, 0.0); var wood := Color(0.86, 0.66, 0.40, 0.0)
	for i in n: top.append(r.randf_range(0.20, 0.34) + (0.24 if i % 4 == 1 else 0.0))
	var P := func(i: int, k: float, h: float) -> Vector3: var a := (i % n) * TAU / n; return Vector3(cos(a) * k, h, sin(a) * k) * z
	for i in n:
		var a: Vector3 = P.call(i, 0.24, 0.0); var b: Vector3 = P.call(i + 1, 0.24, 0.0); var c: Vector3 = P.call(i, 0.16, top[i]); var e: Vector3 = P.call(i + 1, 0.16, top[(i + 1) % n]); var m := Vector3(0, 0.13 * z, 0); var t := bark * r.randf_range(0.85, 1.15); t.a = 0.0
		for q in [[a, b, c, t], [b, e, c, t], [c, e, m, wood * r.randf_range(0.8, 1.05)]]: var u: Vector3 = (q[2] - q[0]).cross(q[1] - q[0]).normalized() if q[1] != m else Vector3.UP; for w in 3: V.append(q[w]); N.append(u); q[3].a = 0.0; C.append(q[3])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; var o := ArrayMesh.new(); o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return o

# ---- боссын талбайг тойрсон хар манан: замын мангасуудыг ялахад арилна
func _wall() -> void:
	for i in 40: var a := i * TAU / 40; D.field._block(F.BOSS_SPOT + Vector2(cos(a), sin(a)) * WALL_R, 0.42, 99.0, false); D.field.solid[-1].append("lock"); lock.append(D.field.solid[-1])
	var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var n := 60
	for i in n + 1: for j in 4: var a := i * TAU / n; var r := WALL_R - 0.10 + 0.14 * j; var p := F.BOSS_SPOT + Vector2(cos(a), sin(a)) * r; V.append(Vector3(p.x, F.base(p.x, p.y) - 0.15 + j * 1.45, p.y)); U.append(Vector2(i / float(n), j / 3.0)); if i < n and j < 3: var k := i * 4 + j; I.append_array([k, k + 1, k + 4, k + 1, k + 5, k + 4])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); wall.mesh = m; wall.visible = false; add_child(wall)
	wall.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform float up = 1.; uniform vec3 hero;  varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
float n(vec2 p){ return sin(p.x + sin(p.y * 1.7)) * sin(p.y + sin(p.x * 1.3)) * .5 + .5; }
void fragment(){ vec2 q = vec2(UV.x * 46., UV.y * 5.4); float a = n(q + vec2(TIME * .4, -TIME * .6)) * .6 + n(q * 2.3 + vec2(-TIME * .6, -TIME)) * .4; float h = UV.y + (a - .5) * .75; float k = smoothstep(up * 1.05, up * .15 - .1, h) * step(.001, up);
	ALBEDO = mix(vec3(.030, .014, .055), vec3(.20, .10, .30), smoothstep(.45, .95, a) * smoothstep(.1, .8, UV.y)); ALPHA = k * .93 * (1. - smoothstep(12., 17., length(wp.xz - hero.xz))); }")
