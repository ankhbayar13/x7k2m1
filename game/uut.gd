# Мангасаас унах уут (эзэн 2026-12-30): уясан арьсан уут, дотор нь юу байгааг авахад л мэднэ. Аваргынх арай том, алтан уяатай.
# Кодоор үүсгэсэн тор (өнгө нь цэгт), foe.gd-ийн шэйдэр. Хэрэглэгч нь bag.gd: _lay, step
extends Node3D
const Foe := preload("res://foe.gd")
const GLOW := "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 1.; uniform vec3 c = vec3(1., .72, .28); void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); MODELVIEW_MATRIX[3].z -= .02; } void fragment(){ float d = length(UV - .5) * 2.; float a = smoothstep(1., .0, d); ALBEDO = c * a * a * k; }"
const FLOOR := "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 1.; void vertex(){ VERTEX.y += .03; } void fragment(){ float d = length(UV - .5) * 2.; float a = smoothstep(1., .1, d); ALBEDO = vec3(1., .62, .18) * a * a * .55 * k; }"   # газар дээрх зөөлөн гэрэл
const HOP := .62                      # үсрэн унах хугацаа
const OPEN := 1.5                     # нээгдээд алга болох хугацаа
static var kit := {}
var near := false; var lit := 0.0   # near: Жангар хажууд нь, дарж нээж болно -> гэрэл нь тодорно
var big := false; var t := 0.0; var gone := -1.0; var from := Vector3.INF; var base := Vector3.ZERO
var shut := MeshInstance3D.new(); var wide := MeshInstance3D.new(); var tie := MeshInstance3D.new(); var glow := MeshInstance3D.new(); var gm := ShaderMaterial.new(); var hub := Node3D.new(); var floor_ := MeshInstance3D.new(); var fm := ShaderMaterial.new()
func _init(b := false) -> void:
	big = b; var m := ShaderMaterial.new(); m.shader = Foe._shader("c1.350", Foe.CODE.replace("GAMMA", "1.350")); var l := ShaderMaterial.new(); l.shader = Foe._shader("line", Foe.LINE); l.set_shader_parameter("w", .0055); m.next_pass = l; add_child(hub)
	for w in [[shut, "shut"], [wide, "wide"], [tie, "tie"]]:
		var k: String = w[1] + str(big); if not kit.has(k): kit[k] = _make(w[1], big)
		w[0].mesh = kit[k]; w[0].material_override = m; w[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; hub.add_child(w[0])
	wide.visible = false; var q := QuadMesh.new(); q.size = Vector2(1.0, 1.0); glow.mesh = q; gm.shader = Foe._shader("uut_glow", GLOW); glow.material_override = gm; glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; glow.position.y = .26; add_child(glow); var fl := PlaneMesh.new(); fl.size = Vector2(1.5, 1.5); floor_.mesh = fl; floor_.material_override = fm; fm.shader = Foe._shader("uut_floor", FLOOR); floor_.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(floor_); hub.scale = Vector3.ONE * size()
func size() -> float: return 1.38 if big else 1.06
func start() -> void: gone = 0.0
# d секунд. Буцаах нь дууссан эсэх
func tick(d: float, clock: float) -> bool:
	t += d; var s := size(); var q := Vector3.ONE; var y := 0.0; var p := base
	if from != Vector3.INF and t < HOP: var u := t / HOP; p = from.lerp(base, u); y = sin(u * PI) * .75; hub.rotation = Vector3(0, u * 5.0, sin(u * TAU) * .35); q = Vector3(1.0 - .10 * sin(u * PI), 1.0 + .16 * sin(u * PI), 1.0 - .10 * sin(u * PI))
	elif gone < 0.0: var u := t - (HOP if from != Vector3.INF else 0.0); var b := exp(-u * 6.5) * cos(u * 21.0) if from != Vector3.INF else 0.0; hub.rotation = Vector3(0, .35, .05 * sin(clock * 1.7)); q = Vector3(1.0 + .24 * b, 1.0 - .30 * b, 1.0 + .24 * b)
	lit = move_toward(lit, 1.0 if near and gone < 0.0 else 0.0, d * 4.0); var g := (.62 if big else .46) + .12 * sin(clock * 3.1) + lit * (.34 + .16 * sin(clock * 5.0))
	if gone >= 0.0:
		gone += d; var u := gone; hub.rotation = Vector3(0, .35, 0); from = Vector3.INF
		if u < .20: q = Vector3(1.0 + .16 * u / .2, 1.0 - .26 * u / .2, 1.0 + .16 * u / .2); hub.rotation.z = .10 * sin(u * 60.0)
		else:   # уяа нь тайлагдаж, ам нь дэлгэгдэнэ
			shut.visible = false; wide.visible = true; var v := u - .20; var b := exp(-v * 7.0) * cos(v * 19.0); q = Vector3(1.0 + .22 * b, 1.0 - .24 * b, 1.0 + .22 * b); tie.position = Vector3(.16 * minf(v * 6.0, 1.0), -.18 * smoothstep(0.0, .3, v), .12 * minf(v * 6.0, 1.0)); tie.rotation.z = -1.2 * smoothstep(0.0, .3, v); g = 1.5 * exp(-v * 3.0)
		q *= 1.0 - smoothstep(OPEN - .35, OPEN, u); g *= 1.0 - smoothstep(OPEN - .4, OPEN, u)
	position = p + Vector3(0, y, 0); hub.scale = (q * s).max(Vector3.ONE * .001); gm.set_shader_parameter("k", g * .6); fm.set_shader_parameter("k", g * (1.0 - minf(1.0, y * 1.2))); floor_.position.y = -y; glow.scale = Vector3.ONE * (1.25 if big else .95); return gone >= OPEN
static func _make(what: String, big_: bool) -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); s.set_smooth_group(0); var A := Color(.62, .40, .22); var B := Color(.47, .29, .16); var K := Color(.13, .08, .06); var C := Color(1.0, .78, .28) if big_ else Color(.86, .74, .52); var R := Color(.74, .20, .14)
	if what == "shut": _lathe(s, [[0, .0, B], [.11, .0, B], [.165, .03, B], [.192, .09, A], [.180, .155, A], [.132, .208, A], [.066, .244, B], [.044, .262, B], [.044, .276, B], [.066, .305, A], [.094, .352, A], [.086, .358, B], [.040, .336, K], [0, .326, K]], .13)
	elif what == "wide": _lathe(s, [[0, .0, B], [.12, .0, B], [.178, .025, B], [.205, .075, A], [.200, .120, A], [.185, .150, A], [.200, .172, A], [.240, .186, A], [.236, .194, B], [.180, .176, B], [.150, .138, K], [0, .118, K]], .07)
	else:
		_ring(s, Vector3(0, .268, 0), .056, .021, C); _ring(s, Vector3(.004, .242, .002), .076, .017, C)
		for w in [[Vector3(.02, .250, .070), Vector3(.05, .160, .186), C], [Vector3(-.015, .250, .070), Vector3(-.05, .130, .200), C]]: _cord(s, w[0], w[1], .0135, w[2]); _ball(s, w[1] - Vector3(0, .012, 0), .032 if big_ else .027, C if big_ else R)
		if big_: _ball(s, Vector3(0, .250, .078), .034, C)
	s.generate_normals(); return s.commit()
static func _quad(s: SurfaceTool, a: Array, b: Array, c: Array, d: Array) -> void: for v in [a, b, c, b, d, c]: s.set_color(Color(v[1], 0.0)); s.add_vertex(v[0])
static func _lathe(s: SurfaceTool, P: Array, ruf: float) -> void:   # үрчлээ нь уясан хүзүү орчимд
	var M := 28
	for i in P.size() - 1: for j in M:
		var z := []
		for w in [[i, j], [i, j + 1], [i + 1, j], [i + 1, j + 1]]:
			var p: Array = P[w[0]]; var a: float = TAU * (w[1] % M) / M; var y: float = p[1]; var r: float = p[0] * (1.0 + ruf * smoothstep(.12, .27, y) * sin(a * 7.0) + .035 * sin(a * 3.0 + 1.0)); z.append([Vector3(cos(a) * r, y + (.012 * sin(a * 7.0) if y > .28 else 0.0), sin(a) * r), p[2]])
		_quad(s, z[0], z[1], z[2], z[3])
static func _ring(s: SurfaceTool, c: Vector3, R: float, r: float, col: Color) -> void:
	for i in 18: for j in 6:
		var z := []
		for w in [[i, j], [i, j + 1], [i + 1, j], [i + 1, j + 1]]: var a: float = TAU * (w[0] % 18) / 18; var b: float = TAU * (w[1] % 6) / 6; z.append([c + Vector3(cos(a) * (R + r * cos(b)), r * sin(b), sin(a) * (R + r * cos(b))), col])
		_quad(s, z[0], z[2], z[1], z[3])
static func _cord(s: SurfaceTool, a: Vector3, b: Vector3, r: float, col: Color) -> void:
	var v := (b - a).normalized(); var x := v.cross(Vector3.UP).normalized(); var y := v.cross(x)
	for j in 6:
		var z := []
		for w in [[a, j], [a, j + 1], [b, j], [b, j + 1]]: var q: float = TAU * (w[1] % 6) / 6; z.append([w[0] + (x * cos(q) + y * sin(q)) * r, col])
		_quad(s, z[0], z[2], z[1], z[3])
static func _ball(s: SurfaceTool, c: Vector3, r: float, col: Color) -> void:
	for i in 6: for j in 10:
		var z := []
		for w in [[i, j], [i, j + 1], [i + 1, j], [i + 1, j + 1]]: var a: float = -PI / 2 + PI * w[0] / 6; var b: float = TAU * (w[1] % 10) / 10; z.append([c + Vector3(cos(a) * cos(b), sin(a), cos(a) * sin(b)) * r, col])
		_quad(s, z[0], z[1], z[2], z[3])
