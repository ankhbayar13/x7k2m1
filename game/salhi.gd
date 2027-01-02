# Салхи зам заана (2027-01-01, эзэн «Хий»; «жинхэнэ мэт» болгосон нь мөн өдөр): сумны оронд салхи ард талаас ирж, явах зүг рүү давалгаална. D = demo.gd, хандах нь D.salhi
# Салхитай хамт алтан тоос урсана (altan.gd, `gold`). Үүнээс өөр агаарт зурсан зураас БАЙХГҮЙ. Салхийг зөвхөн түүнд хөдөлж буй зүйл харуулна: өвс, газрын хээ давалгаална, мод бут найгана (field.gd LIFE wind_), навч газраас, модноос босож ирээд буцаж бууна (энд), дээл үс хийснэ (jangar3d.gd wind), шороон замд тоос босно (toos.gd "haze"), дуу нь холоос ирээд өнгөрнө ("gust").
# Замыг quest.gd-ийн жимээр (шулуун биш) авна, зөвхөн одоогийн даалгавар руу. **Нууц зүйл рүү хэзээ ч заахгүй.**
# Хэзээ: шинэ даалгавар гарахад; Мөнх хамт биш үед зогсоод байвал өөрөө; Мөнх хамт бол «Исгэр» товч (гар R). Буруу явбал салхи, алтан тоос өөрөө буцаж ирнэ (lost), сум байхгүй
extends Node3D
const Sling := preload("res://sling.gd")
const TIME_ := 7.0                   # нэг үлээлт хэдэн сек
const C := 3.7                       # давалгаа хэдэн м/сек
const FROM := -4.6                   # баатрын ард хэдэн м-ээс ирнэ
const FAR := 26.0                    # замын хэдэн м-ийг авах
const BACK := 6.0                    # замыг арагш нь ийм м үргэлжлүүлнэ
const STILL := [2.6, 9.5]            # зогссоноос хойш, давтах (сек)
const AWAY := 8.0                    # хамгийн ойртсоноосоо ийм м холдвол төөрсөн
const STUCK := 45.0                  # ийм сек явж байгаад ойртохгүй бол төөрсөн
const SHOW := 6.0; const REST := 25.0   # алтан тоос бүдгэрэхгүй байх, дахин гарах хүртэл амрах
# навчны өнгө: ногоон ойд, хатсан ойд
const HUE := [[Color(.92, .66, .16), Color(.98, .80, .26), Color(.80, .42, .12), Color(.62, .68, .20), Color(.86, .74, .26)], [Color(.52, .38, .22), Color(.42, .30, .20), Color(.60, .48, .28), Color(.36, .30, .27)]]
const TREES := {"pine": [1.3, .45], "scots": [1.8, .5], "larchy": [1.3, .5], "larchg": [1.3, .5], "birch": [1.7, .6], "husk": [1.4, .5], "bush": [.35, .3]}   # навч салж унах мод: титмийн өндөр, хагас өргөн
var D: Node
var g := -1.0; var power := 0.0      # үлээлтийн хугацаа, хүч 0..1
var pts := PackedVector3Array(); var len_ := PackedFloat32Array()
var seen := -1; var still := 0.0; var next := 0.0; var best := INF; var stuck := 0.0; var rest := 0.0; var was := Vector3.INF; var blows := 0
var here := 0.0                      # баатар замын хэдэн м дээр байгаа
var off := 0.0                       # зам дундаас дахин бодогдвол давалгаа үсрэхгүй: метрийн тоо үргэлжилнэ
var song := -1.0                     # Мөнхийн исгэрээ
var dir := Vector2.ZERO
var zam := PackedVector4Array(); var gust := Vector4.ZERO   # шэйдэрт өгдөг нь (field.gd wind_)
var rng := RandomNumberGenerator.new(); var haze := 0.0

# ---- навч: үргэлж газарт цөөн навч хэвтэнэ, салхинд босоод буцаж бууна
class Leaf:
	var p := Vector3.ZERO; var v := Vector3.ZERO; var e := Vector3.ZERO; var w := Vector3.ZERO
	var z := .05; var k := 1.0; var t := 0.0; var y := 0.0; var ph := 0.0; var up := false; var late := 0.0; var behind := false; var c := Color.WHITE; var grow := 1.0
var L: Array[Leaf] = []; var leaf: MultiMeshInstance3D; var flying := 0; var turn := 0; var tone := Vector3.ONE

var gold: MeshInstance3D              # алтан тоос (altan.gd)

func _ready() -> void:
	gold = preload("res://altan.gd").new(); gold.D = D; gold.W = self; add_child(gold)
	process_priority = 20; rng.seed = 11; zam.resize(8); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = _mesh(); mm.instance_count = 72; leaf = MultiMeshInstance3D.new(); leaf.multimesh = mm; leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaf.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled; uniform vec3 hero = vec3(0.); uniform float wide = 7.5; uniform vec3 tone = vec3(1.); varying vec3 vc; void vertex(){ VERTEX *= 1. - smoothstep(wide - 1.2, wide, length(MODEL_MATRIX[3].xz - hero.xz)); vec3 n = normalize(mat3(MODEL_MATRIX) * NORMAL); vc = COLOR.rgb * tone * (.52 + .58 * abs(dot(n, vec3(-.36, .80, .48)))); } void fragment(){ ALBEDO = vc; }")
	leaf.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 40, 370)); D.field.add_child(leaf); D.field.mats.append(leaf.material_override); D.field.sent_at = [Vector3.INF, Vector3.INF]
	for i in 72: var l := Leaf.new(); l.ph = rng.randf() * TAU; l.k = rng.randf_range(.75, 1.3); l.z = rng.randf_range(.050, .080); L.append(l); _lay(l, 0.0)
	_draw_leaves(true)
static func _mesh() -> ArrayMesh:   # нэг навч: голын судалтай, хагас нугарсан, үзүүр нь шовх. Урт нь 2
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1); var W := [[-1.0, .05], [-.72, .30], [-.25, .50], [.25, .42], [.68, .20], [1.0, 0.0]]
	for s in [-1.0, 1.0]: for i in 5:
		var a: Array = W[i]; var b: Array = W[i + 1]; var y := func(z: float) -> float: return .20 * z * z
		var m0 := Vector3(0, y.call(a[0]), a[0]); var m1 := Vector3(0, y.call(b[0]), b[0]); var o0 := Vector3(s * a[1], y.call(a[0]) + a[1] * .38, a[0]); var o1 := Vector3(s * b[1], y.call(b[0]) + b[1] * .38, b[0])
		for q in [[m0, .70], [o0, 1.0], [o1, 1.04], [m0, .70], [o1, 1.04], [m1, .74]]: st.set_color(Color(q[1], q[1], q[1])); st.add_vertex(q[0])
	st.generate_normals(); return st.commit()
func low() -> bool: return D.menu.o.gfx < .5 if D.menu else false
func count() -> int: return 34 if low() else 72
func wide() -> float: return 7.5 if D.cam.fov < 30.0 else 11.0   # компьютерын камер илүү өргөн харна
func helper() -> bool: return D.munkh.state == "follow"
func open_() -> bool: return D.quest.free_() and D.quest.now >= 0 and D.quest.now < D.quest.LIST.size() and D.quest.t >= D.quest.TICK
func can() -> bool: return not D.fight and helper() and open_() and D.hero.act_name != "vault"   # «Исгэр» товч харагдах уу

# ---- эхлүүлэх
func call_() -> void:   # товч: Мөнх исгэрнэ, салхи дахин босно
	if not can() or song >= 0.0 or g >= 0.0 and g < 1.8: return
	song = 0.0; D.munkh.body.gesture(Sling.BLOW); D.munkh.body.face.mood = "wow"; D.duu.play("whistle", .8)
func blow() -> void:
	off = 0.0; if not _path(): return
	gold.start(); gold.build(true)
	g = 0.0; blows += 1; still = 0.0; next = STILL[1]; haze = 0.0; D.duu.play("gust", .95); _shed()
func _path() -> bool:   # жимийг зөөлрүүлж, газрын өндөртэй нь
	var Q: Node = D.quest; var h: Vector3 = D.hero.position; var to: Dictionary = Q.goal(); if to.is_empty(): return false
	var e: Vector3 = to.at.call(); var P: PackedVector2Array = Q.route(h, e); if P.size() < 2: return false
	var a := PackedVector2Array([Vector2(h.x, h.z)]); var run := 0.0
	for i in range(1, P.size()): run += P[i].distance_to(P[i - 1]); a.append(P[i]); if run > FAR + 3.0: break
	if a[0].distance_to(a[-1]) < .6: return false
	for k in 4:
		var b := a.duplicate(); for i in range(1, a.size() - 1): b[i] = (a[i - 1] + a[i] * 2.0 + a[i + 1]) * .25
		a = b
	for k in 2:   # булангийг дугуйлна
		var b := PackedVector2Array([a[0]]); for i in a.size() - 1: b.append(a[i].lerp(a[i + 1], .25)); b.append(a[i].lerp(a[i + 1], .75))
		b.append(a[-1]); a = b
	var back := (a[0] - a[mini(9, a.size() - 1)]).normalized() * BACK; a.insert(0, a[0] + back); pts = PackedVector3Array(); len_ = PackedFloat32Array(); var y := 0.0; var s := -BACK
	for i in a.size():
		var yy: float = D.Field.height(a[i].x, a[i].y) if i > 0 else h.y; y = yy if i < 2 else lerpf(y, yy, .35); pts.append(Vector3(a[i].x, y, a[i].y)); if i > 0: s += a[i].distance_to(a[i - 1])
		len_.append(s)
	dir = (a[mini(20, a.size() - 1)] - a[1]).normalized(); here = 0.0; var end := len_[-1]
	for i in 8: var q := minf(-5.0 + i * 3.0, end); var o: Vector3 = spot(q)[0]; zam[i] = Vector4(o.x, o.z, q + off, 0)
	for m in D.field.mats: m.set_shader_parameter("zam", zam)
	return true
func spot(s: float) -> Array:   # замын s м дээрх цэг, зүг
	var i := clampi(len_.bsearch(s), 1, len_.size() - 1); var f := (s - len_[i - 1]) / maxf(.001, len_[i] - len_[i - 1]); var a := pts[i - 1]; var b := pts[i]; return [a + (b - a) * clampf(f, 0.0, 1.0), Vector2(b.x - a.x, b.z - a.z).normalized()]
func feel(q: Vector2) -> Vector3:   # q цэг дээрх салхи: зүг (x, z), хүч 0..1. field.gd wind_()-тэй ИЖИЛ
	if gust.y <= 0.0: return Vector3.ZERO
	var d := Vector2.ZERO; var s := 0.0; var w := 0.0; var m := 99.0
	for i in 7:
		var o := Vector2(zam[i].x, zam[i].y); var e := Vector2(zam[i + 1].x, zam[i + 1].y) - o; var l := maxf(e.length(), .01); e /= l; var u := (q - o).dot(e); var r := q - o - e * clampf(u, 0.0, l); var k := r.length_squared(); m = minf(m, k); k = 1.0 / (k + .4); k *= k
		if i > 0: u = maxf(u, 0.0)
		if i < 6: u = minf(u, l)
		d += e * k; s += (zam[i].z + u) * k; w += k
	s /= w; var x := gust.x - s + .55 * sin(q.x * 1.1 + q.y * .7) + .30 * sin(q.y * 1.9 - q.x * 1.3); if x <= 0.0 or x >= 13.0: return Vector3(d.x, d.y, 0).normalized()
	var f := smoothstep(0.0, .8, x) * (.20 + .80 * pow(.5 + .5 * cos((x - .9) * 2.2), 1.4)) * (1.0 - .30 * smoothstep(3.0, 5.0, x)) * (1.0 - smoothstep(8.0, 13.0, x)) * (1.0 - smoothstep(gust.z, gust.z + 1.6, s)); d = d.normalized(); return Vector3(d.x, d.y, f * gust.y * (1.0 - .75 * smoothstep(2.8, 6.5, sqrt(m) * gust.w)))
func way() -> Vector2: return spot(here + 1.0)[1] if not len_.is_empty() else Vector2.ZERO   # баатрын байгаа газарт зам хаашаа

# ---- кадр бүр
func _process(d: float) -> void:
	d = minf(d, .05); clock += d; _munkh(d); var ok := open_()
	if ok: _watch(d)
	else: still = 0.0; was = Vector3.INF; D.quest.lost = 0.0
	if g >= 0.0:
		g += d if ok else d * 4.0; power = smoothstep(0.0, .25, g) * (1.0 - smoothstep(TIME_ - 1.2, TIME_, g)); if not ok: power = minf(power, .5)
		if g >= TIME_: g = -1.0; power = 0.0
		else: _track(); _dust(d)
		gust = Vector4(FROM + C * maxf(g, 0.0), power, len_[-1] + off if not len_.is_empty() else 0.0, 1.0 if wide() < 10.0 else .6); for m in D.field.mats: m.set_shader_parameter("gust", gust)
	gold.step(d, ok)
	var q := Vector2(D.hero.position.x, D.hero.position.z); _wear(D.hero, feel(q)); if helper(): _wear(D.munkh.body, feel(Vector2(D.munkh.body.position.x, D.munkh.body.position.z)))
	if D.field.visible and not D.menu.on and not D.bag.open: _leaves(d)
var clock := 0.0
func _wear(n: Node3D, f: Vector3) -> void: n.wind = Vector3(f.x * f.z, 0, f.y * f.z)   # дээл, үс, гэзэг (jangar3d.gd _springs)
func _munkh(d: float) -> void:
	if song < 0.0: return
	song += d; D.ui.queue_redraw(); if song > .45 and song - d <= .45: blow()
	if song > 1.15 or not helper(): song = -1.0; D.munkh.body.gesture({})
func _watch(d: float) -> void:
	var Q: Node = D.quest; var h: Vector3 = D.hero.position; Q.lost = maxf(0.0, Q.lost - d); rest = maxf(0.0, rest - d); var v := 0.0 if was == Vector3.INF else Vector2(h.x - was.x, h.z - was.z).length() / maxf(d, .001); was = h
	if Q.now != seen: seen = Q.now; best = INF; stuck = 0.0; blow(); return
	still = still + d if v < .3 else 0.0; next = maxf(0.0, next - d) if v < .3 else STILL[0]
	if not helper() and still > STILL[0] and next <= 0.0 and g < 0.0 and song < 0.0: blow()
	if Q.path.is_empty() or Q.left <= 0.0: return
	if Q.left < best - 1.0: best = Q.left; stuck = 0.0
	elif v > .8: stuck += d
	if rest <= 0.0 and Q.lost <= 0.0 and (Q.left > best + AWAY or stuck > STUCK): Q.lost = SHOW; rest = REST + SHOW; best = Q.left; stuck = 0.0; if g < 0.0: blow()   # төөрсөн
func _track() -> void:   # баатар явсаар байвал хаана яваа нь; замаас гарвал зам дахин бодогдоно
	var h: Vector3 = D.hero.position; var i := clampi(len_.bsearch(here), 1, len_.size() - 1); var d0 := Vector2(pts[i].x - h.x, pts[i].z - h.z).length()
	while i < len_.size() - 1:
		var d1 := Vector2(pts[i + 1].x - h.x, pts[i + 1].z - h.z).length(); if d1 > d0 + .02: break
		d0 = d1; i += 1
	here = maxf(0.0, len_[i]); if d0 > 1.6 and g < TIME_ - 1.5: _again()
func _again() -> void:
	var o := off; off += here
	if _path(): gold.build(false)
	else: off = o
func dirt(x: float, z: float) -> float:   # газар хэр шороотой 0..1
	var M: Dictionary = D.field.map; var i := clampi(roundi((x - M.x) / M.s), 0, int(M.nx) - 1); var j := clampi(roundi((z - M.z) / M.s), 0, int(M.nz) - 1); return M.c[(j * int(M.nx) + i) * 4] / 255.0
func _dust(d: float) -> void:   # шороон жим дээр нимгэн тоос газраар гүйнэ
	haze += d * (22.0 if low() else 48.0); var h: Vector3 = D.hero.position; var r := wide() * .55
	while haze > 1.0:
		haze -= 1.0; var q := Vector2(h.x, h.z) + Vector2.from_angle(rng.randf() * TAU) * sqrt(rng.randf()) * r; if dirt(q.x, q.y) < .55: continue
		var f := feel(q); if f.z > .45: D.fx.add("haze", Vector3(q.x, D.Field.height(q.x, q.y) + rng.randf_range(.04, .12), q.y), Vector3(f.x, .07, f.y) * C * .62 * rng.randf_range(.7, 1.1), rng.randf_range(.8, 1.4))

# ---- навчнууд
func _ok(x: float, z: float) -> bool: return D.field.edge(Vector2(x, z)) < 0.0 and D.Field.height(x, z) > -.08
func _lay(l: Leaf, ring: float) -> void:   # газарт тавина: ring 0 бол хаана ч, 1 бол харагдахын аргагүй захад
	var h: Vector3 = D.hero.position; var R := wide()
	for i in 4:
		var a := rng.randf() * TAU; var r := R * sqrt(rng.randf()) if ring <= 0.0 else R * rng.randf_range(.97, 1.03); l.p = Vector3(h.x + cos(a) * r, 0, h.z + sin(a) * r); if _ok(l.p.x, l.p.z): break
	l.y = D.Field.height(l.p.x, l.p.z); l.up = false; l.v = Vector3.ZERO; l.grow = 1.0; _flat(l); var P: Array = HUE[1 if rng.randf() < smoothstep(.15, .6, D.Field.wilt(l.p.z)) else 0]; l.c = P[rng.randi() % P.size()] * rng.randf_range(.82, 1.08)
func _flat(l: Leaf) -> void: l.p.y = l.y + .022; l.e = Vector3(rng.randf_range(-.22, .22), l.e.y if l.up else rng.randf() * TAU, rng.randf_range(-.28, .28)); l.up = false
func _rise(l: Leaf, v: Vector3) -> void: l.up = true; l.v = v; l.t = 0.0; l.w = Vector3(rng.randf_range(5, 12) * (1 if rng.randf() < .7 else -1), rng.randf_range(-4, 4), rng.randf_range(-7, 7))
func _shed() -> void:   # салхитай хамт хол байсан навчны зарим нь ар талаас нисэж орж ирнэ, зарим нь ойрын модноос салж унана
	var h: Vector3 = D.hero.position; var H := Vector2(h.x, h.z); var R := wide(); var T: Array = []
	for v in D.field.veg:
		if not TREES.has(v[0]): continue
		var M: Dictionary = D.field.map; var i := int((H.x + 28.0) / 4.0); var j := int((H.y - float(M.back)) / 4.0)
		for a in range(maxi(0, i - 2), mini(14, i + 3)): for b in range(maxi(0, j - 2), mini(int(M.cz), j + 3)):
			var B: PackedFloat32Array = D.field._cell(v, a + b * 14); for q in range(0, B.size(), 12): var o := Vector2(B[q + 3], B[q + 11]); if o.distance_to(H) < R * .8: T.append([o, TREES[v[0]], B[q + 5], B[q + 7]])
	var n := count(); var W := L.slice(0, n); W.sort_custom(func(a, b): return Vector2(a.p.x - H.x, a.p.z - H.y).length_squared() > Vector2(b.p.x - H.x, b.p.z - H.y).length_squared()); var i := 0
	for l: Leaf in W:
		if l.up: continue
		i += 1; if i > n * 3 / 4: break
		if i % 2 == 0 and not T.is_empty():
			var t: Array = T[rng.randi() % T.size()]; var a := rng.randf() * TAU; var r: float = t[1][1] * t[2] * rng.randf_range(.5, 1.0); l.p = Vector3(t[0].x + cos(a) * r, t[3] + t[1][0] * t[2] * rng.randf_range(.8, 1.35), t[0].y + sin(a) * r); var s := Vector2(l.p.x - H.x, l.p.z - H.y).dot(dir); l.late = maxf(0.0, (s - FROM) / C + rng.randf_range(0.0, 1.6)); _rise(l, Vector3.ZERO)
		else:
			l.late = rng.randf_range(.15, 2.9); l.behind = true; _rise(l, Vector3.ZERO); l.p = h
		l.grow = 0.0; l.y = D.Field.height(l.p.x, l.p.z)
func _enter_(l: Leaf) -> void:   # дэлгэцийн гаднаас, баатрын ард талаас салхины дунд орж ирнэ
	if g < 0.0: _lay(l, 1.0); return
	var q := spot(maxf(here - rng.randf_range(3.0, 4.6) * (1.0 if wide() < 10.0 else 1.5), -BACK)); var x := rng.randfn(0.0, 1.5); l.p = Vector3(q[0].x - q[1].y * x, 0, q[0].z + q[1].x * x); l.y = D.Field.height(l.p.x, l.p.z); l.p.y = l.y + rng.randf_range(.05, .9); l.v = Vector3(q[1].x * C * .8, rng.randf_range(.2, .9), q[1].y * C * .8)
func _leaves(d: float) -> void:
	var h: Vector3 = D.hero.position; var n := count(); var blown := gust.y > 0.0 and g >= 0.0; flying = 0; turn = (turn + 1) % 4; var moved := false; var R := wide()
	for i in n:
		var l := L[i]
		if not l.up:
			if i % 4 != turn: continue   # хэвтэж байгаа навч бараг зардалгүй
			if Vector2(l.p.x - h.x, l.p.z - h.z).length() > R * 1.06: _lay(l, 1.0); moved = true; continue
			if blown: var f := feel(Vector2(l.p.x, l.p.z)); if f.z > .38 * l.k and rng.randf() < .30: _rise(l, Vector3(f.x * .8, rng.randf_range(.7, 1.7), f.y * .8))
			continue
		moved = true; flying += 1
		if l.late > 0.0:
			l.late -= d; if l.late <= 0.0 and l.behind: l.behind = false; _enter_(l)
			continue
		l.t += d; l.grow = minf(1.0, l.grow + d * 5.0); var f := feel(Vector2(l.p.x, l.p.z)) if blown else Vector3.ZERO; var hi := l.p.y - l.y
		var s := sin(l.t * 4.6 * l.k + l.ph); var to := Vector3(f.x, 0, f.y) * sqrt(f.z) * C * (.74 + .22 * l.k) + Vector3(-f.y, 0, f.x) * s * 1.3 * f.z
		if f.z < .25: to += Vector3(cos(l.ph), 0, sin(l.ph)) * s * .75   # салхигүйд зүүгдсэн мэт савлаж унана
		l.v.x = lerpf(l.v.x, to.x, 1.0 - exp(-d * 3.4)); l.v.z = lerpf(l.v.z, to.z, 1.0 - exp(-d * 3.4)); var lift := f.z * 5.4 * clampf(1.15 - hi / 1.15, 0.0, 1.0) * (.55 + .45 * sin(l.t * 3.1 + l.ph * 2.0)); l.v.y += (lift - 2.6) * d; l.v.y = maxf(l.v.y, -.62 - .25 * absf(s))
		l.p += l.v * d; var sp := clampf(l.v.length() * .55, .25, 1.0); l.e += l.w * d * sp; if i % 4 == turn: l.y = D.Field.height(l.p.x, l.p.z)
		if l.p.y < l.y + .022:
			if f.z > .30: l.p.y = l.y + .022; l.v.y = rng.randf_range(.5, 1.5) * f.z   # үсэрч цааш хийснэ
			else: _flat(l)
		elif l.t > 9.0: _flat(l)
	if moved: _draw_leaves(false)
func _draw_leaves(_all: bool) -> void:
	var mm := leaf.multimesh; var n := count(); mm.visible_instance_count = n; var z: float = D.hero.position.z; var w: float = D.Field.wilt(z); var k := clampf(.36 * smoothstep(8.0, 40.0, -z) + .30 * w, 0.0, 1.0); var q := Vector3.ONE.lerp(Vector3(.60, .70, .88), k)
	if not q.is_equal_approx(tone): tone = q; leaf.material_override.set_shader_parameter("tone", tone)
	leaf.material_override.set_shader_parameter("wide", wide())
	for i in n: var l := L[i]; mm.set_instance_transform(i, Transform3D(Basis.from_euler(l.e).scaled_local(Vector3.ONE * maxf(.0001, l.z * l.grow * (0.0 if l.late > 0.0 else 1.0))), l.p)); mm.set_instance_color(i, l.c)
