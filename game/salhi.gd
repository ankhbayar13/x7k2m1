# Салхи зам заана (2027-01-01, эзэн «Хий»): дээд талын сумны оронд салхи босож, навч, өвс, нимгэн урсгал явах зүг рүү урсана. D = demo.gd, хандах нь D.salhi
# Замыг quest.gd-ийн жимээр (шулуун биш) авна, зөвхөн одоогийн даалгавар руу. **Нууц зүйл рүү хэзээ ч заахгүй.**
# Хэзээ: шинэ даалгавар гарахад; Мөнх хамт биш үед зогсоод байвал өөрөө; Мөнх хамт бол «Исгэр» товч (гар R). Удаан буруу явбал сум түр гарна (quest.gd lost)
extends Node3D
const Sling := preload("res://sling.gd")
const TIME_ := 5.2                   # нэг үлээлт хэдэн сек
const FAR := 26.0                    # замын хэдэн м-ийг харуулах
const STILL := [2.6, 8.5]            # зогссоноос хойш, давтах (сек)
const AWAY := 12.0                   # хамгийн ойртсоноосоо ийм м холдвол төөрсөн
const STUCK := 45.0                  # ийм сек явж байгаад ойртохгүй бол төөрсөн
const SHOW := 6.0; const REST := 25.0   # сум харагдах, дахин гарах хүртэл амрах
const HUE := [Color(1.0, .95, .70), Color(1.0, .82, .36), Color(1.0, .62, .22), Color(.93, .97, .62)]
var D: Node
var g := -1.0; var power := 0.0      # үлээлтийн хугацаа, хүч 0..1
var pts := PackedVector3Array(); var len_ := PackedFloat32Array()
var seen := -1; var still := 0.0; var next := 0.0; var best := INF; var stuck := 0.0; var rest := 0.0; var was := Vector3.INF; var blows := 0
var here := 0.0                      # баатар замын хэдэн м дээр байгаа
var song := -1.0                     # Мөнхийн исгэрээ
var dir := Vector2.ZERO; var sent := 0.0; var clock := 0.0
var leaf: MultiMeshInstance3D; var air: MeshInstance3D; var L: Array = []; var S: Array = []; var rng := RandomNumberGenerator.new()

func _ready() -> void:
	process_priority = 20; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var v := [Vector3(0, 0, -1), Vector3(.42, .10, -.1), Vector3(0, .02, 1), Vector3(-.42, .10, -.1)]
	for t in [[0, 1, 2], [0, 2, 3]]: for i in t: st.set_color(Color.WHITE if i != 1 else Color(.72, .66, .60)); st.add_vertex(v[i])
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = st.commit(); mm.instance_count = 44; leaf = MultiMeshInstance3D.new(); leaf.multimesh = mm; leaf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leaf.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled; varying vec3 vc; void vertex(){ vc = COLOR.rgb; } void fragment(){ ALBEDO = vc * (FRONT_FACING ? 1. : .72); }")
	air = MeshInstance3D.new(); air.mesh = ImmediateMesh.new(); air.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	air.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; varying vec4 vc; void vertex(){ vc = COLOR; } void fragment(){ float e = abs(UV.y * 2. - 1.); float core = 1. - smoothstep(.12, .46, e); float dark = (1. - smoothstep(.30, 1., e)) * .42; float a = max(core, dark); ALBEDO = mix(vec3(.13, .07, .05), vc.rgb, core); ALPHA = vc.a * a; }"); air.material_override.render_priority = 6
	for n in [leaf, air]: n.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 40, 370)); add_child(n); n.visible = false
func low() -> bool: return D.menu.o.gfx < .5
func helper() -> bool: return D.munkh.state == "follow"
func open_() -> bool: return D.quest.free_() and D.quest.now >= 0 and D.quest.now < D.quest.LIST.size() and D.quest.t >= D.quest.TICK
func can() -> bool: return not D.fight and helper() and open_() and D.hero.act_name != "vault"   # «Исгэр» товч харагдах уу

# ---- эхлүүлэх
func call_() -> void:   # товч: Мөнх исгэрнэ, салхи дахин босно
	if not can() or song >= 0.0 or g >= 0.0 and g < 1.2: return
	song = 0.0; D.munkh.body.gesture(Sling.BLOW); D.munkh.body.face.mood = "wow"; D.duu.play("whistle", .8)
func blow() -> void:
	if not _path(): return
	g = 0.0; blows += 1; still = 0.0; next = STILL[1]; leaf.visible = true; air.visible = true; D.duu.play("leaf", .55, .85); D.duu.play("leaf", .4, 1.05, .7); L = []; S = []; var n: int = 22 if low() else 44
	for i in n: L.append({"t": -i * .045, "k": rng.randf_range(1.5, 2.1), "p": rng.randf() * TAU, "z": rng.randf_range(.060, .100), "c": HUE[i % 4]}); _born(L[-1])
	for i in (5 if low() else 9): S.append({"t": -i * .2, "k": rng.randf_range(1.5, 1.9), "p": rng.randf() * TAU, "i": i, "z": rng.randf_range(.020, .034)}); _born(S[-1])
func _born(l: Dictionary) -> void:   # баатрын хажуугаар өнгөрч, өмнө нь замхарна
	l.s = here + (rng.randf_range(-3.0, 2.2) if not l.has("i") else rng.randf_range(-2.8, .6)); l.v = rng.randf_range(3.6, 5.0) if not l.has("i") else rng.randf_range(4.6, 5.8); l.x = rng.randf_range(.12, 1.15) * (1.0 if rng.randf() < .5 else -1.0) if not l.has("i") else (.32 + .18 * int(l.i / 2.0) + rng.randf_range(-.06, .06)) * (1.0 if int(l.i) % 2 else -1.0); l.h = rng.randf_range(.20, 1.0) if not l.has("i") else rng.randf_range(.22, .80); l.r = rng.randf_range(4.0, 9.0)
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
	var back := (a[0] - a[mini(9, a.size() - 1)]).normalized() * 3.0; a.insert(0, a[0] + back); pts = PackedVector3Array(); len_ = PackedFloat32Array(); var y := 0.0; var s := -3.0
	for i in a.size():
		var yy: float = D.Field.height(a[i].x, a[i].y) if i > 0 else h.y; y = yy if i < 2 else lerpf(y, yy, .35); pts.append(Vector3(a[i].x, y, a[i].y)); if i > 0: s += a[i].distance_to(a[i - 1])
		len_.append(s)
	dir = (a[mini(20, a.size() - 1)] - a[1]).normalized(); here = 0.0; return true
func spot(s: float) -> Array:   # замын s м дээрх цэг, зүг
	var i := clampi(len_.bsearch(s), 1, len_.size() - 1); var f := (s - len_[i - 1]) / maxf(.001, len_[i] - len_[i - 1]); var a := pts[i - 1]; var b := pts[i]; return [a + (b - a) * clampf(f, 0.0, 1.0), Vector2(b.x - a.x, b.z - a.z).normalized()]

# ---- кадр бүр
func _process(d: float) -> void:
	clock += d; _munkh(d); var ok := open_()
	if ok: _watch(d)
	else: still = 0.0; was = Vector3.INF; D.quest.lost = 0.0
	if g < 0.0: return
	g += d if ok else d * 5.0; power = smoothstep(0.0, .7, g) * (1.0 - smoothstep(TIME_ - 1.3, TIME_, g)); if not ok: power = minf(power, .5)
	if g >= TIME_: g = -1.0; power = 0.0; leaf.visible = false; air.visible = false; _grass(); return
	_leaves(); _air(); sent -= d; if sent <= 0.0: sent = .07; _grass()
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
func _grass() -> void: var q := Vector3(dir.x, dir.y, power * (.62 + .38 * sin(clock * 3.1))) if g >= 0.0 else Vector3.ZERO; for m in D.field.mats: m.set_shader_parameter("gust", q)
func _track() -> void:   # баатар явсаар байвал урсгал түүнтэй хамт явна
	var h: Vector3 = D.hero.position; var i := clampi(len_.bsearch(here), 1, len_.size() - 1); var d0 := Vector2(pts[i].x - h.x, pts[i].z - h.z).length()
	while i < len_.size() - 1:
		var d1 := Vector2(pts[i + 1].x - h.x, pts[i + 1].z - h.z).length(); if d1 > d0 + .02: break
		d0 = d1; i += 1
	here = maxf(0.0, len_[i]); if d0 > 1.6 and g < TIME_ - 1.5: _path()
func _leaves() -> void:
	var mm := leaf.multimesh; mm.visible_instance_count = L.size(); var end := len_[-1]; var dt := get_process_delta_time(); _track()
	for i in L.size():
		var l: Dictionary = L[i]; l.t += dt; if l.t > l.k: l.t = 0.0; _born(l)
		var t: float = maxf(0.0, l.t); var s: float = l.s + l.v * t; var q := spot(s); var n := Vector2(-q[1].y, q[1].x); var x: float = l.x + .22 * sin(t * 3.1 + l.p); var y: float = l.h + .16 * sin(t * 4.3 + l.p * 2.0)
		var z: float = l.z * power * smoothstep(0.0, .22, t) * (1.0 - smoothstep(l.k - .3, l.k, t)) * (1.0 - smoothstep(end - .9, end, s)); var b := Basis.from_euler(Vector3(t * l.r + l.p, atan2(q[1].x, q[1].y) + sin(t * 2.9 + l.p) * .8, t * l.r * .6)); l.at = q[0] + Vector3(n.x * x, maxf(.06, y), n.y * x); l.big = z; mm.set_instance_transform(i, Transform3D(b.scaled(Vector3.ONE * maxf(z, .0001)), l.at)); mm.set_instance_color(i, l.c)
func _air() -> void:   # нимгэн агаарын урсгал: хоёр зах нь бараавтар тул цайвар газарт ч уншигдана
	var m: ImmediateMesh = air.mesh; m.clear_surfaces(); var end := len_[-1]; var eye: Vector3 = D.cam.global_position; var dt := get_process_delta_time()
	for l in S:
		l.t += dt; if l.t > l.k: l.t = 0.0; _born(l)
		if l.t <= 0.0: continue
		var u: float = l.t / l.k; var head: float = l.s + l.v * l.t; var tail: float = head - 2.6 * smoothstep(0.0, .35, u); if tail >= end - .3 or head - tail < .1: continue
		m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var N := 18; var P: Array[Vector3] = []; var al: float = power * smoothstep(0.0, .2, u) * (1.0 - smoothstep(.62, 1.0, u)) * .9
		for i in N + 1: var s := clampf(lerpf(tail, head, i / float(N)), -3.0, end); var q := spot(s); var n := Vector2(-q[1].y, q[1].x); var x: float = l.x + .10 * sin(s * 1.3 + l.p); P.append(q[0] + Vector3(n.x * x, l.h + .07 * sin(s * 1.9 + l.p * 2.0), n.y * x))
		for i in N + 1:
			var f := i / float(N); var ax: Vector3 = P[mini(i + 1, N)] - P[maxi(i - 1, 0)]; var w: Vector3 = ax.cross(P[i] - eye).normalized() * l.z * 2.4 * (.25 + .75 * sin(clampf(f, .0, 1.0) * PI)); var a: float = al * smoothstep(0.0, .5, f) * (1.0 - smoothstep(.90, 1.0, f)) * (1.0 - smoothstep(end - 1.2, end, lerpf(tail, head, f))) * smoothstep(1.2, 2.6, P[i].distance_to(eye))
			for k in 2: m.surface_set_color(Color(1.0, .97, .86, a)); m.surface_set_uv(Vector2(f, k)); m.surface_add_vertex(P[i] + w * (1.0 if k == 0 else -1.0))
		m.surface_end()
func draw(ui: Control) -> void:   # исгэрээний долгион: явах зүг рүү
	if song < 0.05 or dir == Vector2.ZERO and pts.is_empty() or D.cam.is_position_behind(D.munkh.body.position): return
	var k: float = D.u(); var o: Vector3 = D.munkh.body.position + Vector3(0, .66, 0); var p: Vector2 = D.at(o); var a: float = (D.at(o + Vector3(dir.x, 0, dir.y) * .5) - p).angle(); for i in 3: var f := fposmod(song * 1.5 + i * .33, 1.0); ui.draw_arc(p, (12.0 + 60.0 * f) * k, a - .5, a + .5, 16, Color(.90, .96, 1.0, (1.0 - f) * .8 * (1.0 - smoothstep(.9, 1.15, song))), 3.0 * k * (1.0 - .5 * f), true)
