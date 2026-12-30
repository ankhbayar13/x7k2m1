# «Хүчтэй сэлмийн цохилт» (docs/ZOHIOL.txt, 6): Ойн аварга эдгэрээд Жангарын сэлэмд өгсөн хүч. «Хүч» товч (гар дээр I): сэлмээ өргөж алтан гэрэл цуглуулаад буулгахад газраар алтан долгион урагш гүйнэ. D = demo.gd
# Хаалт том чулууг (road.gd) зөвхөн үүгээр хагална. Тулаанд ч ажиллана. Хадгалалтад: have = true бол авчихсан
extends Node3D
# **Тоонууд түр.** dmg энгийн сайн цохилт 15; cool дахин хэрэглэх хүртэл (сек); far долгионы явах зай (м), тулаанд, ойд
const DATA := {"dmg": 42, "cool": 7.0, "far": [4.2, 3.4], "fast": 7.5}
const AT := 0.56                     # үйлдлийн хэдэн хувь дээр сэлэм газар хүрэх
const GOLD := Color(1.0, 0.80, 0.34)
var D: Node
var have := false: set = _get_it
var cool := 0.0; var shine := 0.0    # сэлмийн гэрэл: одоо, авсны дараа үргэлж бага зэрэг
var burst := 0.0                     # үзэгдлээс нэмэх гэрэл (saga.gd-ийн төгсгөл)
var wave := MeshInstance3D.new(); var run := -1.0; var from := Vector3.ZERO; var dir := Vector3.ZERO; var fired := false; var hit := false
var over := ShaderMaterial.new()
var motes: Array = []                # дэлгэцийн оч: [байрлал, хурд, хугацаа, амь]
var clock := 0.0; var guard := 0.0   # guard: хүч цуглуулж байхад цохиулсны дараа дахин цохиулахгүй хугацаа

func _ready() -> void:
	over.shader = Shader.new(); over.shader.code = "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never; uniform float k = 0.; varying float y; void vertex(){ y = VERTEX.y + VERTEX.z; VERTEX += NORMAL * .004 * k; } void fragment(){ float f = pow(1. - abs(dot(normalize(NORMAL), VIEW)), 1.5); ALBEDO = vec3(1., .66, .20) * k * (.62 + .30 * sin(y * 26. - TIME * 7.) + .6 * f); }"
	D.hero.part.sword.material_overlay = over
	var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var n := 18; var rows := [[1.0, 0.0], [0.93, 0.26], [0.80, 0.50], [0.60, 0.68]]
	for j in 4: for i in n + 1: var a := deg_to_rad(lerpf(-62.0, 62.0, i / float(n))); V.append(Vector3(sin(a) * rows[j][0] * 0.95, rows[j][1] * (0.35 + 0.65 * cos(a * 1.2)), cos(a) * rows[j][0] - 0.7)); U.append(Vector2(i / float(n), j / 3.0))
	for j in 3: for i in n: var o := j * (n + 1) + i; I.append_array([o, o + 1, o + n + 1, o + 1, o + n + 2, o + n + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); wave.mesh = m
	wave.material_override = D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 0.; void fragment(){ float e = sin(UV.x * 3.1416); float s = .55 + .45 * sin(UV.x * 38. + UV.y * 6. - TIME * 20.); float b = smoothstep(1., 0., UV.y); ALBEDO = mix(vec3(1., .42, .06), vec3(1., .92, .60), b * b) * k * e * (b * b * 1.5 + b * s * .7); }"); add_child(wave); wave.extra_cull_margin = 9999.0; _warm()
func _warm() -> void:   # шэйдэрийг эхний кадруудад бэлдэнэ
	for i in 4: await get_tree().process_frame
	wave.extra_cull_margin = 2.0; if run < 0.0: wave.visible = false
func _get_it(v: bool) -> void: have = v; if D: D.ui.queue_redraw()
var wet: Array = []
func ready_() -> bool: return have and cool <= 0.0 and run < 0.0 and D.hero.act_name != "power"
func shown() -> bool: return have and not D.tseej.near() and D.spot.is_empty()
func use() -> void:   # demo.gd do("power")
	if not ready_() or D.hero.lift > 0.02: return
	var H: Node3D = D.hero; D.low = false; D.combo = 0; D.calm = 0.0; D.struck = true; fired = false; cool = DATA.cool
	if D.f3.on: D.yaw = rad_to_deg(atan2(D.f3.to.x, D.f3.to.z))
	elif D.fight and D.mhp > 0.0: D.yaw = 90.0 if D.mob.position.x > H.position.x else -90.0
	elif D.stick().length() > 0.2: var s: Vector2 = D.stick(); D.yaw = rad_to_deg(atan2(s.x, s.y))
	elif D.road.aimed(): var w: Vector3 = D.road.stone_at() - H.position; D.yaw = rad_to_deg(atan2(w.x, w.z))   # чулууны дэргэд өөрөө эргэнэ
	H.armed = true; H.act("power"); D.dash = D.ahead() * 0.7
func step(d: float) -> void:   # demo.gd: хэсэх, тулаан, үзэгдэлд ч
	clock += d; guard = maxf(0.0, guard - d); var H: Node3D = D.hero; cool = maxf(0.0, cool - d); var on: bool = H.act_name == "power"; var f: float = H.act_t / H.LEN.power if on else 0.0
	var want: float = burst; if on: want = maxf(want, smoothstep(0.05, 0.45, f) * (1.0 - smoothstep(0.72, 1.0, f)) * 1.5)
	elif have: want = maxf(want, 0.22 + 0.06 * sin(clock * 2.0))
	shine = lerpf(shine, want, 1.0 - exp(-d * 9.0)); over.set_shader_parameter("k", shine)
	if on and f < 0.5 and H.armed: var b: Array = H.blade(); for i in (1 if fmod(clock, 0.034) < d else 0): var p: Vector3 = (b[0] as Vector3).lerp(b[1], randf()) + Vector3(randf_range(-.35, .35), randf_range(-.35, .35), randf_range(-.35, .35)); motes.append([p, ((b[0] as Vector3).lerp(b[1], .6) - p) * 2.6, 0.0, 0.36])
	if on and not fired and f >= AT: _fire()
	if run >= 0.0:
		var far: float = DATA.far[0 if D.fight or D.f3.on else 1]; run += DATA.fast * d; var p := from + dir * run; wave.position = Vector3(p.x, (0.0 if D.fight else D.Field.height(p.x, p.z)) + 0.02, p.z); wave.scale = Vector3.ONE * (0.75 + 0.45 * run / far); wave.material_override.set_shader_parameter("k", 1.0 - smoothstep(0.55, 1.0, run / far))
		if fmod(clock, 0.05) < d: motes.append([p + Vector3(randf_range(-.4, .4), .1, randf_range(-.4, .4)), Vector3(randf_range(-.5, .5), randf_range(.8, 2.0), randf_range(-.5, .5)), 0.0, 0.5])
		if not hit: _touch(p)
		if run >= far: run = -1.0; wave.visible = false
	for m in motes: m[2] += d; m[0] += m[1] * d
	motes = motes.filter(func(m): return m[2] < m[3])
func _fire() -> void:
	fired = true; hit = false; wet.clear(); var H: Node3D = D.hero; dir = D.ahead(); from = H.position + dir * 0.45; run = 0.0; wave.visible = true; wave.rotation.y = atan2(dir.x, dir.z); D.stop = 0.06; D.punch = 1.0; D.foes.shake(1.2); D.road.jolt = 1.0
	for i in 12: motes.append([from + dir * .2, Vector3(randf_range(-1.6, 1.6), randf_range(.8, 2.8), randf_range(-1.6, 1.6)), 0.0, 0.6])
	if D.fight: D.foes.dust(from.x)
	_touch(H.position + dir * 0.55)
func _touch(p: Vector3) -> void:
	if D.fight:
		var m: Node3D = D.mob; if D.mhp > 0.0 and absf(p.x - m.position.x) < (0.7 if m.big else 0.5) and m.lift < 0.9: hit = true; D.stop = 0.10; D.punch = 1.2; D.foes.hurt_mob(D.hit(DATA.dmg), 4.2, "power")
		return
	if D.f3.on:
		var m: Node3D = D.f3.m; if D.mhp > 0.0 and m.act != "rise" and m.lift < 0.9 and Vector2(p.x - m.position.x, p.z - m.position.z).length() < 0.6: hit = true; D.stop = 0.10; D.punch = 1.2; D.f3.hurt_mob(D.hit(DATA.dmg), 5.4, "power")
		var q: Node3D = D.f3.pal; if q and q.lift < 0.9 and not q in wet and Vector2(p.x - q.position.x, p.z - q.position.z).length() < 0.6: wet.append(q); D.f3.hit_pal(D.hit(DATA.dmg), 2, 0.0)
		return
	if D.road.hit(p): hit = true; return
	if D.peace <= 0.0: for f in D.foes.all:   # ойд: мангаст хүрвэл давуутай тулаан эхэлнэ
		if f.on and f.visible and not f.big and D.trans < 0.0 and Vector2(f.position.x - p.x, f.position.z - p.z).length() < 0.6: hit = true; f.flash = 1.0; D.sparks.append([f.position + Vector3(0, .4, 0), 0.0]); D.mob = f; D.f3.touch(f, true); return
func stop() -> void: run = -1.0; wave.visible = false; motes.clear(); burst = 0.0   # талбар солигдоход

# ---- зурах
func draw(ui: Control) -> void:   # оч: тулаан, ойд, үзэгдэлд
	var k: float = D.u()
	for m in motes: if not D.cam.is_position_behind(m[0]): var f: float = m[2] / m[3]; var p: Vector2 = D.at(m[0]); var r: float = 5.0 * k * (1.0 - f) + 1.0; ui.draw_circle(p, r * 2.0, Color(GOLD, 0.25 * (1.0 - f))); ui.draw_circle(p, r * 0.8, Color(1, 0.95, 0.72, 1.0 - f))
func draw_button(ui: Control, p: Vector2, r: float) -> void:
	var k: float = D.u()
	if cool > 0.0: ui.draw_circle(p, r, Color(0.05, 0.05, 0.07, 0.55)); ui.draw_arc(p, r - 5 * k, -PI / 2, -PI / 2 + TAU * (1.0 - cool / DATA.cool), 40, Color(1, 0.97, 0.9, 0.85), 4 * k, true)
	elif D.road.aimed(): ui.draw_arc(p, r + (6.0 + 3.0 * sin(clock * 9.0)) * k, 0, TAU, 48, Color(1, 0.92, 0.6, 0.95), 4 * k, true)   # чулууны дэргэд: дар
