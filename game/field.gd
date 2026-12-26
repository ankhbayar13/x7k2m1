# Турших жижиг талбай: давж гарах дов, зам, мод, чулуу, бут, өвс. height(x, z) газрын өндөр, solve() мод чулуунд мөргөх, ирмэгээс гарахгүй.
extends Node3D
const R := 7.0                       # явж болох талбайн радиус
const HILL := Vector2(3.0, -0.4)     # довын төв
const FOG := Color(0.62, 0.76, 0.74)
var mats: Array[ShaderMaterial] = []
var solid: Array = []                # [төв, радиус]
var shade: Array = []                # модны сүүдэр: [төв, радиус, хүч]
# дүрийг халхалсан модыг цэгчилж нэвт харуулна
const FADE := "uniform vec3 hero = vec3(0.); uniform vec3 eye = vec3(0., 5., 5.); varying float vis;
float cover(vec3 o){ float dz = o.z - hero.z; float ray = hero.y + dz * (eye.y - hero.y) / max(eye.z - hero.z, .3) - o.y; return smoothstep(1.6, .9, abs(o.x - hero.x)) * smoothstep(-1.3, -.6, dz) * (1. - smoothstep(TALL, TALL + .7, ray)); }
float dith(vec2 f){ return fract(52.9829189 * fract(dot(floor(f), vec2(.06711056, .00583715)))); }"
const TREE := "shader_type spatial; render_mode unshaded; uniform sampler2D tex: filter_linear_mipmap, repeat_enable; varying vec3 wp; varying vec3 wn; varying vec4 vc; %s
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX.x += sin(TIME * 1.7 + o.x * 2. + o.z + VERTEX.y) * COLOR.a * SWAY; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vis = 1. - .80 * cover(o); vc = COLOR; }
void fragment(){ float a = min(vis, smoothstep(.8, 1.8, length(wp - eye))); if (a < .99 && a < dith(FRAGCOORD.xy)) discard;
	vec3 n = normalize(wn); float l = dot(n, normalize(vec3(-.42, .62, .66))); vec3 c = pow(vc.rgb, vec3(1.45)); float t = texture(tex, (abs(n.y) > .6 ? wp.xz : wp.xy + wp.zz * .7) * .75).r - .5; l += t * 1.1; c *= 1. + t * 1.5;
	c *= mix(vec3(.50, .56, .70), vec3(1.), smoothstep(-.12, .16, l)) * (1. + .22 * smoothstep(.50, .75, l)); ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz))); }"
const TLINE := "shader_type spatial; render_mode unshaded, cull_front; varying vec3 wp; %s
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX.x += sin(TIME * 1.7 + o.x * 2. + o.z + VERTEX.y) * COLOR.a * SWAY; VERTEX += NORMAL * .012; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vis = 1. - cover(o); }
void fragment(){ if (vis < .97 || length(wp - eye) < 1.8) discard; ALBEDO = vec3(.030, .038, .026); }"
const GROUND := "shader_type spatial; render_mode unshaded; uniform sampler2D tex: filter_linear_mipmap, repeat_enable; uniform vec3 hero = vec3(0.); varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = NORMAL; }
void fragment(){
	float a = texture(tex, wp.xz * .42).r; float b = texture(tex, wp.zx * .11 + .3).r; vec3 n = normalize(wn); float dirt = COLOR.r + .75 * smoothstep(.885, .82, n.y);   // эгц хажууд шороо ил гарна
	
	float e = smoothstep(.35, .65, dirt + (a - .5) * .9); vec3 g = mix(vec3(.130, .250, .055), vec3(.360, .500, .130), clamp((a - .5) * 1.9 + .5 + (b - .5) * 2.2, 0., 1.)); vec3 d = mix(vec3(.36, .235, .125), vec3(.58, .42, .245), clamp((a - .5) * 1.3 + .5, 0., 1.));
	vec3 c = mix(g, d, e); float l = dot(n, normalize(vec3(-.42, .62, .66))); c *= mix(vec3(.42, .50, .68), vec3(1.15, 1.10, 1.), smoothstep(.20, .82, l));
	vec2 q = wp.xz - hero.xz - vec2(.05, -.07); float s = COLOR.g; s = max(s, .80 * (1. - smoothstep(.14, .36, length(q * vec2(1., 1.15)))) * (1. - clamp((hero.y - wp.y) * 1.5, 0., .7)));
	c *= mix(vec3(1.), vec3(.32, .40, .54), s); ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz)));
}"
static func height(x: float, z: float) -> float:
	var a := (x - HILL.x) / 1.45; var b := (z - HILL.y) / 2.0; var h := 1.6 * exp(-0.5 * (a * a + b * b))
	a = (x + 3.9) / 1.5; b = (z + 3.3) / 1.2; h += 0.55 * exp(-0.5 * (a * a + b * b))
	h += 0.05 * sin(x * 0.9 + 1.0) * cos(z * 0.8) ; var r := sqrt(x * x + z * z); return h + 0.9 * smoothstep(7.6, 13.0, r)
static func normal(x: float, z: float) -> Vector3: var e := 0.08; return Vector3(height(x - e, z) - height(x + e, z), 2.0 * e, height(x, z - e) - height(x, z + e)).normalized()
static func path(x: float) -> float: return 0.9 + 0.55 * sin(x * 0.55 + 0.4) - 0.9 * smoothstep(0.5, 3.5, x)   # замын z

func _ready() -> void:
	var g: Node3D = load("res://env/env.glb").instantiate(); var mesh := {}
	for m in g.find_children("*", "MeshInstance3D", true, false): mesh[String(m.name)] = m.mesh
	var put := {"pine": [], "birch": [], "rock": [], "bush": [], "grass": [], "flower": [], "pine_far": [], "birch_far": [], "bush_far": [], "rock_far": []}; var rng := RandomNumberGenerator.new(); rng.seed = 11
	# талбай доторх хэдэн мод, чулуу
	for w in [["pine", -2.6, -2.9, 1.0], ["birch", -4.6, -0.6, 1.0], ["pine", 0.4, -4.6, 1.1], ["birch", 1.2, -2.9, .92], ["birch", 5.6, 2.4, 1.0], ["pine", 5.6, -3.4, 1.05], ["birch", -3.4, 3.7, .9], ["pine", -5.4, 2.3, .85],
			["rock", -1.7, 2.9, 1.1], ["rock", 4.3, -2.6, 1.0], ["rock", 1.6, 2.4, .8], ["rock", -4.9, -2.5, 1.35], ["bush", -2.0, -3.6, 1.0], ["bush", 5.0, 3.1, 1.1], ["bush", 0.0, 4.3, 1.0], ["bush", 2.0, -3.6, .9]]: _put(put, w[0], w[1], w[2], w[3], rng, true)
	# тойрсон ой: урд тал (камер талд) нам бут, чулуу, бусад талд мод
	for i in 46:
		var a := i / 46.0 * TAU + rng.randf_range(-0.05, 0.05); var front := sin(a) > 0.45; var r := rng.randf_range(7.7, 8.6) if i % 2 == 0 else rng.randf_range(9.2, 10.8)
		var k: String = (["bush", "bush", "rock"][i % 3] if front else ["pine", "pine", "birch", "pine", "bush"][i % 5]); _put(put, k + ("_far" if r > 9.0 else ""), cos(a) * r, sin(a) * r, rng.randf_range(.9, 1.3), rng, false)
	for i in 34:
		var a := PI * 0.9 + i / 34.0 * PI * 1.2 + rng.randf_range(-0.05, 0.05); var r := rng.randf_range(11.5, 14.0); _put(put, "pine_far", cos(a) * r, sin(a) * r, rng.randf_range(1.2, 1.7), rng, false)
	for i in 620:
		var p := Vector2.from_angle(rng.randf() * TAU) * 8.4 * sqrt(rng.randf()); if absf(p.y - path(p.x)) < 0.62: continue
		var c := false
		for s in solid: c = c or p.distance_to(s[0]) < s[1] * 0.8
		if not c: _put(put, "flower" if i % 14 == 0 else "grass", p.x, p.y, rng.randf_range(.8, 1.5), rng, false)
	for k in put: if not put[k].is_empty(): _multi(mesh[k.trim_suffix("_far")], put[k], k)
	_soil(); g.free()
func _put(put: Dictionary, k: String, x: float, z: float, s: float, rng: RandomNumberGenerator, hard: bool) -> void:
	var y := height(x, z); put[k].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(.94, 1.08), s)), Vector3(x, y - 0.02, z)))
	if hard: solid.append([Vector2(x, z), {"pine": .34, "birch": .28, "rock": .58, "bush": .42}[k] * s])
	if k in ["pine", "birch"]: shade.append([Vector2(x + .42 * s, z - .66 * s), .95 * s, .62])
	elif k in ["rock", "bush"]: shade.append([Vector2(x + .08, z - .12), .62 * s, .55])
func _mat(code: String, sway := 0.0, tall := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code.replace("SWAY", "%.4f" % sway).replace("TALL", "%.2f" % tall).replace("FOGC", "vec3(%f, %f, %f)" % [FOG.srgb_to_linear().r, FOG.srgb_to_linear().g, FOG.srgb_to_linear().b]); mats.append(m); return m
func _multi(mesh: Mesh, L: Array, k: String) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = L.size()
	for i in L.size(): mm.set_instance_transform(i, L[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var small := k in ["grass", "flower"]
	var tall: float = {"pine": 3.0, "birch": 2.7, "bush": .7, "rock": .5}.get(k.trim_suffix("_far"), -50.0); n.material_override = _mat(TREE % FADE, 0.03 if small else 0.035, tall); n.material_override.set_shader_parameter("tex", load("res://env/grass.png"))
	if small: n.material_override.shader.code = n.material_override.shader.code.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;")
	elif not k.ends_with("_far"): n.material_override.next_pass = _mat(TLINE % FADE, 0.035, tall)   # холын модонд хүрээгүй: хөнгөн
	n.custom_aabb = AABB(Vector3(-18, -2, -18), Vector3(36, 12, 36)); add_child(n)
func _soil() -> void:
	# голдоо нягт, захдаа сийрэг тор. COLOR.r зам, COLOR.g модны сүүдэр
	var n := 84; var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var f := func(i: int) -> float: var u := i * 2.0 / n - 1.0; return 9.0 * u * (1.0 + 1.2 * pow(absf(u), 5.0))
	for j in n + 1:
		for i in n + 1:
			var x: float = f.call(i); var z: float = f.call(j); V.append(Vector3(x, height(x, z), z)); N.append(normal(x, z)); var s := 0.0
			for w in shade: s = maxf(s, w[2] * (1.0 - smoothstep(0.35, 1.0, Vector2(x, z).distance_to(w[0]) / w[1])))
			C.append(Color(1.0 - smoothstep(0.18, 0.62, absf(z - path(x))), s, 0))
			if i < n and j < n: var a := j * (n + 1) + i; I.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var g := MeshInstance3D.new(); g.mesh = m; g.material_override = _mat(GROUND); g.material_override.set_shader_parameter("tex", load("res://env/grass.png")); add_child(g)
func follow(hero: Vector3, eye: Vector3) -> void:
	for m in mats: m.set_shader_parameter("hero", hero); m.set_shader_parameter("eye", eye)
# мод, чулуунаас түлхэж гаргана, талбайн ирмэгээр хязгаарлана
func solve(p: Vector3) -> Vector3:
	var q := Vector2(p.x, p.z)
	for k in 2:
		for s in solid:
			var d: Vector2 = q - s[0]; var r: float = s[1] + 0.17
			if d.length() < r: q = s[0] + (d.normalized() if d.length() > 0.001 else Vector2.RIGHT) * r
		if q.length() > R: q = q.normalized() * R
	return Vector3(q.x, height(q.x, q.y), q.y)
