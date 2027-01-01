# Цохилтын мэдрэмж: тоос, навч, хэлтэрхий (нэг MultiMesh), оносон агшны гялбаа, Жангарын хөлөөс босох тоос. D = demo.gd, хандах нь D.fx
# Хаанаас ч: D.fx.burst(байрлал, зүг, төрөл KIND, тоо, хүч), D.fx.dust(байрлал, тоо, хүч)
extends MultiMeshInstance3D
const MAX := 90
# хэлбэр: 4 газраар сунаж гүйх нимгэн тоос, 0 зөөлөн тоос, 1 навч, 2 чулууны хэлтэрхий, 3 гэрэлтэх цэг. [хэлбэр, хэмжээ, амь (сек), хүндийн хүч, өнгөнүүд]
const KIND := {
	"haze": [4, 0.40, 1.2, -0.05, [Color(0.96, 0.88, 0.76, 0.17), Color(0.90, 0.80, 0.68, 0.14)], 0.7],   # салхинд шороон замаар гүйх нимгэн тоос; сүүлийнх нь агаарт саатах хэмжээ
	"dust": [0, 0.15, 0.55, -0.35, [Color(0.80, 0.72, 0.52, 0.50), Color(0.70, 0.66, 0.46, 0.45)]],
	"leaf": [1, 0.060, 0.85, 3.2, [Color(0.34, 0.56, 0.16), Color(0.52, 0.68, 0.20), Color(0.86, 0.55, 0.16)]],
	"alt": [3, 0.034, 0.90, 1.5, [Color(1.0, 0.80, 0.34), Color(1.0, 0.92, 0.62), Color(0.95, 0.62, 0.20)]],
	"navch": [1, 0.070, 0.80, 3.6, [Color(0.10, 0.36, 0.36), Color(0.20, 0.50, 0.42), Color(0.34, 0.26, 0.50)]],
	"yast": [2, 0.055, 0.60, 8.0, [Color(0.62, 0.60, 0.58), Color(0.44, 0.43, 0.46), Color(0.80, 0.76, 0.66)]],
	"ervee": [3, 0.055, 0.75, 1.0, [Color(0.72, 0.60, 1.0), Color(0.50, 0.85, 1.0), Color(1.0, 0.82, 0.95)]],
	"mogoi": [3, 0.050, 0.75, 1.6, [Color(0.35, 0.95, 0.80), Color(0.95, 0.62, 0.36), Color(0.80, 0.95, 0.55)]],
	"hojuul": [2, 0.060, 0.65, 7.0, [Color(0.56, 0.38, 0.24), Color(0.36, 0.24, 0.16), Color(0.86, 0.66, 0.40)]],
	"aalz": [1, 0.055, 0.80, 2.4, [Color(0.92, 0.93, 1.0), Color(0.52, 0.36, 0.62), Color(0.84, 0.82, 0.92)]],
	"heree": [1, 0.085, 1.00, 1.8, [Color(0.12, 0.13, 0.20), Color(0.30, 0.22, 0.48), Color(0.20, 0.22, 0.34)]],
	"suuder": [0, 0.110, 0.70, -0.50, [Color(0.05, 0.02, 0.10, 0.85), Color(0.26, 0.12, 0.52, 0.70), Color(0.10, 0.06, 0.20, 0.80)]],
	"melhii": [3, 0.050, 0.70, 4.0, [Color(0.45, 0.80, 0.72), Color(0.62, 0.86, 0.45), Color(0.80, 0.95, 0.90)]],
	"boss": [2, 0.085, 0.70, 7.0, [Color(0.75, 0.72, 0.70), Color(0.36, 0.30, 0.34)]], "avarga": [2, 0.085, 0.70, 7.0, [Color(0.42, 0.30, 0.20), Color(0.26, 0.40, 0.16)]]}
# Жангарын үйлдлийн яг энэ хувьд [хувь, юу]: түлхэх, эргэх, газар буулгах
const STEP := {"hit1": [[0.30, "push"]], "hit2": [[0.26, "push"]], "stab": [[0.32, "dash"]], "spin": [[0.24, "swirl"], [0.40, "swirl"], [0.56, "swirl"]], "smash": [[0.18, "push"], [0.56, "slam"]], "hit3": [[0.55, "slam"]], "power": [[0.56, "slam"]], "roll": [[0.10, "push"], [0.70, "push"]], "hop": [[0.10, "push"], [0.62, "push"]], "flip": [[0.86, "slam"]], "hurt": [[0.15, "push"]], "down": [[0.48, "slam"]]}
var D: Node
var L: Array = []                    # {p, v, t, life, g, z, form, c, r, w}
var buf := PackedFloat32Array(); var was := ["", 0.0]; var rng := RandomNumberGenerator.new()   # тоглоомын санамсаргүйд нөлөөлөхгүй

func _ready() -> void:
	process_priority = 21; var q := QuadMesh.new(); q.size = Vector2(1, 1); multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.mesh = q; multimesh.instance_count = MAX; multimesh.visible_instance_count = 0; buf.resize(MAX * 12); rng.seed = 7
	custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# багана: [хэмжээ, эргэлт, хэлбэр], [өнгө], [тод, эргүүлэг, 0]
	material_override = D._mat("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; varying flat vec4 col; varying flat float form;
void vertex(){ vec3 a = MODEL_MATRIX[0].xyz; vec3 b = MODEL_MATRIX[2].xyz; form = a.z; col = vec4(MODEL_MATRIX[1].xyz, b.x); vec2 v = VERTEX.xy; if (form > .5 && form < 1.5) v *= vec2(1., .35 + .65 * abs(cos(b.y))); if (form > 3.5) v.y *= .42; float s = sin(a.y); float c = cos(a.y); v = vec2(v.x * c - v.y * s, v.x * s + v.y * c) * a.x; POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.) + vec4(v, 0., 0.)); }
void fragment(){ vec2 q = (UV - .5) * 2.; float a; vec3 c = col.rgb; if (form < .5 || form > 3.5){ a = 1. - smoothstep(.15, 1., length(q)); } else if (form < 1.5){ float e = abs(q.y) - .55 * (1. - q.x * q.x); a = 1. - smoothstep(-.06, .04, e); c *= 1. - .35 * smoothstep(.12, .03, abs(q.y)); } else if (form < 2.5){ float e = max(abs(q.x) + abs(q.y) * .5, abs(q.y)) - .8; a = 1. - smoothstep(-.05, .05, e); c *= .72 + .4 * step(q.x * .6, q.y); } else { float r = length(q); a = max(0., 1. - r) * .8 + smoothstep(.42, .25, r); c = mix(c, vec3(1.), smoothstep(.40, .1, r) * .8); } if (a * col.a < .01) discard; ALBEDO = pow(c, vec3(2.2)); ALPHA = clamp(a, 0., 1.) * col.a; }")
	add("dust", D.hero.position + Vector3(0, 0.5, 0), Vector3.ZERO); L[0].c.a = 0.02; L[0].life = 0.3   # шэйдэрийг эхний кадруудад бэлдэнэ: анхны цохилтод гацахгүй
func _g(p: Vector3) -> float: return 0.0 if D.fight else D.Field.height(p.x, p.z)
func add(k: String, p: Vector3, v: Vector3, z := 1.0) -> void:
	if L.size() >= MAX: L.pop_front()
	var K: Array = KIND[k]; var c: Color = K[4][rng.randi() % K[4].size()]; L.append({"p": p, "v": v, "t": 0.0, "life": K[2] * rng.randf_range(0.75, 1.2), "g": K[3], "z": K[1] * z * rng.randf_range(0.75, 1.3), "form": K[0], "c": c, "r": rng.randf() * TAU if K[0] < 4 else 0.0, "w": rng.randf_range(-9.0, 9.0) if K[0] < 4 else 0.0, "drag": K[5] if K.size() > 5 else (3.4 if K[0] == 0 else 1.6)})
func _r(a: float) -> Vector3: return Vector3(rng.randf_range(-a, a), rng.randf_range(-a, a), rng.randf_range(-a, a))
func burst(p: Vector3, dir: Vector3, k: String, count: int, power: float) -> void: for i in maxi(1, roundi(count * D.gfx.now().fx)): add(k, p + _r(0.10), dir * power * rng.randf_range(0.5, 1.3) + _r(power * 0.55) + Vector3(0, power * 0.45, 0))
func dust(p: Vector3, count: int, power: float, leaf := 0) -> void:   # газраар тойрч тэлнэ
	p.y = _g(p); for i in count: var a := (i + rng.randf()) * TAU / count; var o := Vector3(cos(a), 0, sin(a)); add("dust", p + o * 0.10 + Vector3(0, 0.05, 0), o * power * rng.randf_range(0.7, 1.2) + Vector3(0, 0.25, 0), 0.7 + power * 0.35)
	for i in leaf: var o := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU); add("leaf", p + o * 0.15 + Vector3(0, 0.05, 0), o * power * 0.8 + Vector3(0, rng.randf_range(1.0, 2.0) * minf(power, 1.4), 0))
func _hero() -> void:
	var h: Node3D = D.hero; var f: float = h.act_t / h.LEN[h.act_name] if h.busy() else 0.0; var from: float = was[1] if was[0] == h.act_name and was[1] <= f else 0.0
	for s in STEP.get(h.act_name, []): if from < s[0] and f >= s[0] and h.lift < 0.25: _do(s[1], h)
	was = [h.act_name, f]
func _do(k: String, h: Node3D) -> void:
	var p: Vector3 = h.global_position; var a: Vector3 = h.global_basis.z.normalized()
	match k:
		"push": dust(p - a * 0.12, 3, 0.55, 1)
		"dash": for i in 6: add("dust", Vector3(p.x, _g(p) + 0.06, p.z) - a * (0.08 * i) + _r(0.04), -a * rng.randf_range(0.6, 1.6) + Vector3(0, 0.3, 0), 0.9); if i < 3: add("leaf", p - a * 0.2 + Vector3(0, 0.05, 0), -a * 1.2 + _r(0.6) + Vector3(0, 1.2, 0))
		"swirl": for i in 5: var o := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU); add("leaf" if i % 2 else "dust", Vector3(p.x, _g(p) + 0.06, p.z) + o * 0.35, o.cross(Vector3.DOWN) * 1.9 + Vector3(0, 0.9, 0), 0.9)
		"slam": dust(p + a * 0.45, 9, 1.5, 6)
func _process(d: float) -> void:
	if D.menu.on or D.bag.open: return
	d = minf(d, 0.05) * D.pace; _hero(); var n := 0
	for w in L: w.t += d; w.v.y -= w.g * d; w.v *= exp(-d * w.drag); w.p += w.v * d; w.r += w.w * d * (0.15 if w.form == 0 else 1.0)
	L = L.filter(func(w): return w.t < w.life)
	for w in L:
		var f: float = w.t / w.life; var g := _g(w.p) + 0.02; if w.p.y < g and w.form > 0: w.p.y = g; w.v *= 0.5
		var z: float = w.z * (0.6 + 1.5 * sqrt(f) if w.form in [0, 4] else (1.0 if w.form < 3 else 1.0 - 0.6 * f)); var c: Color = w.c; var o := n * 12; var q := [z, c.r, c.a * (1.0 - f * f), w.p.x, w.r, c.g, w.r * 1.7, w.p.y, float(w.form), c.b, 0.0, w.p.z]
		for i in 12: buf[o + i] = q[i]
		n += 1
	if n > 0: multimesh.buffer = buf
	multimesh.visible_instance_count = n
# оносон агшин: гялбаа, цохилтын зүгээр зурсан ир. s: [байрлал, хугацаа, хүч 0..2, дэлгэцийн зүг]
func spark(ui: Control, s: Array, k: float, z := 1.0) -> void:
	if D.cam.is_position_behind(s[0]): return
	var p: Vector2 = D.at(s[0]); var f: float = s[1] / 0.22; var m: int = s[2] if s.size() > 2 else -1; var r: float = 48.0 * k * z * (0.5 + f) * [0.8, 1.0, 1.25, 1.75][m + 1]; var a := 1.0 - f
	if m == 2: ui.draw_circle(p, r * 1.1 * (1.0 - f * 0.4), Color(1, 0.75, 0.35, 0.24 * a * a)); ui.draw_arc(p, r * (0.7 + 0.9 * f), 0, TAU, 40, Color(1, 0.86, 0.55, a), 7 * k * a + 1.0, true)
	var c := 8 if m < 2 else 12
	for i in c: var q := Vector2.from_angle(i * TAU / c + 0.3) * r * (1.0 if i % 2 == 0 else 0.62); ui.draw_line(p + q * (0.25 + 0.6 * f), p + q, Color(1, 0.97, 0.8, a), 5 * k * a + 1.0, true)
	if m < 0: return
	if s[3] == Vector2.ZERO: ui.draw_circle(p, 15 * k * z * a, Color(1, 1, 0.92, a)); return   # хатгалт: цэг
	var u: Vector2 = (s[3] as Vector2).normalized(); var l: float = [74.0, 92.0, 128.0][m] * k * z * (0.75 + 0.5 * f); var w: float = [8.0, 11.0, 17.0][m] * k * z * a; var v := Vector2(-u.y, u.x)
	for q in [[1.0, Color(1, 0.80, 0.42, 0.75 * a) if m == 2 else Color(0.62, 0.86, 1, 0.7 * a)], [0.5, Color(1, 1, 1, a)]]: ui.draw_colored_polygon(PackedVector2Array([p - u * l, p + v * w * q[0], p + u * l, p - v * w * q[0]]), q[1])
