# Турших жижиг талбай: давж гарах дов, зам, мод, чулуу, бут, өвс. height(x, z) газрын өндөр (тавцангийн дээд талтай), move() мод, чулуу, хананд мөргөх, ирмэгээс гарахгүй.
# Хойд талд нь шат, хад, олсоор авирах хадан тавцан бий (SPOT).
extends Node3D
const R := 7.0                       # явж болох талбайн радиус
const HILL := Vector2(3.0, -0.4)     # довын төв
const FOG := Color(0.62, 0.76, 0.74)
const TOP := 1.9                     # хадан тавцангийн өндөр
const BOX := Rect2(-3.7, -7.6, 5.4, 3.4)   # тавцан: x, z
const FACE := -4.2                   # авирах хананы z
const SPOT := [["ladder", -2.7], ["holds", -1.0], ["rope", 0.7]]
# боссын талбайн төв, жижиг мангасуудын үүр (x, z). Тулааны код эндээс уншина
const BOSS_SPOT := Vector2(0.0, -41.0)
const MOB_SPOTS: Array[Vector2] = [Vector2(-3.6, 1.2), Vector2(-5.6, -5.6), Vector2(6.0, -9.6), Vector2(11.5, -17.5), Vector2(-7.6, -19.6), Vector2(-10.5, -30.0), Vector2(9.8, -27.5), Vector2(5.6, -36.0)]
var mats: Array[ShaderMaterial] = []
var solid: Array = []                # [төв, радиус, дээд өндөр]
var shade: Array = []                # модны сүүдэр: [төв, радиус, хүч]
# дүрийг халхалсан модыг цэгчилж нэвт харуулна
const FADE := "uniform vec3 hero = vec3(0.); uniform vec3 eye = vec3(0., 5., 5.); varying float vis;
float cover(vec3 o){ float dz = o.z - hero.z; float ray = hero.y + dz * (eye.y - hero.y) / max(eye.z - hero.z, .3) - o.y; return smoothstep(1.6, .9, abs(o.x - hero.x)) * smoothstep(-1.3, -.6, dz) * (1. - smoothstep(TALL, TALL + .7, ray)); }
float dith(vec2 f){ return fract(52.9829189 * fract(dot(floor(f), vec2(.06711056, .00583715)))); }"
const Tex := preload("res://tex.gd")
const TREE := "shader_type spatial; render_mode unshaded; " + Tex.GRASS + "varying vec3 wp; varying vec3 wn; varying vec4 vc; %s
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX.x += sin(TIME * 1.7 + o.x * 2. + o.z + VERTEX.y) * COLOR.a * SWAY; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vis = 1. - .80 * cover(o); vc = COLOR; }
void fragment(){ float a = min(vis, smoothstep(.8, 1.8, length(wp - eye))); if (a < .99 && a < dith(FRAGCOORD.xy)) discard;
	vec3 n = normalize(wn); float l = dot(n, normalize(vec3(-.42, .62, .66))); vec3 c = pow(vc.rgb, vec3(1.45)); float t = hee((abs(n.y) > .6 ? wp.xz : wp.xy + wp.zz * .7) * .75) - .5; l += t * 1.1; c *= 1. + t * 1.5;
	c *= mix(vec3(.50, .56, .70), vec3(1.), smoothstep(-.12, .16, l)) * (1. + .22 * smoothstep(.50, .75, l)); ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz))); }"
const TLINE := "shader_type spatial; render_mode unshaded, cull_front; varying vec3 wp; %s
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX.x += sin(TIME * 1.7 + o.x * 2. + o.z + VERTEX.y) * COLOR.a * SWAY; VERTEX += NORMAL * .012; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vis = 1. - cover(o); }
void fragment(){ if (vis < .97 || length(wp - eye) < 1.8) discard; ALBEDO = vec3(.030, .038, .026); }"
const GROUND := "shader_type spatial; render_mode unshaded; " + Tex.GRASS + "uniform vec3 hero = vec3(0.); varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = NORMAL; }
void fragment(){
	float a = hee(wp.xz * .42); float b = hee(wp.zx * .11 + .3); vec3 n = normalize(wn); float dirt = COLOR.r + .75 * smoothstep(.885, .82, n.y);   // эгц хажууд шороо ил гарна
	
	float e = smoothstep(.35, .65, dirt + (a - .5) * .9); vec3 g = mix(vec3(.130, .250, .055), vec3(.360, .500, .130), clamp((a - .5) * 1.9 + .5 + (b - .5) * 2.2, 0., 1.)); vec3 d = mix(vec3(.36, .235, .125), vec3(.58, .42, .245), clamp((a - .5) * 1.3 + .5, 0., 1.));
	vec3 c = mix(g, d, e); float l = dot(n, normalize(vec3(-.42, .62, .66))); c *= mix(vec3(.42, .50, .68), vec3(1.15, 1.10, 1.), smoothstep(.20, .82, l));
	vec2 q = wp.xz - hero.xz - vec2(.05, -.07); float s = COLOR.g; s = max(s, .80 * (1. - smoothstep(.14, .36, length(q * vec2(1., 1.15)))) * (1. - clamp((hero.y - wp.y) * 1.5, 0., .7)));
	c *= mix(vec3(1.), vec3(.32, .40, .54), s); ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz)));
}"
# тавцангийн ирмэг хүртэлх зай (дотор талд сөрөг)
static func rim(x: float, z: float) -> float:
	var c := BOX.get_center(); var h := BOX.size * 0.5 - Vector2(0.5, 0.5); var q := Vector2(absf(x - c.x), absf(z - c.y)) - h; return Vector2(maxf(q.x, 0), maxf(q.y, 0)).length() + minf(maxf(q.x, q.y), 0.0) - 0.5
static func height(x: float, z: float) -> float: return TOP if rim(x, z) < 0.0 else base(x, z)
static func base(x: float, z: float) -> float:
	var a := (x - HILL.x) / 1.45; var b := (z - HILL.y) / 2.0; var h := 1.6 * exp(-0.5 * (a * a + b * b))
	h += 0.05 * sin(x * 0.9 + 1.0) * cos(z * 0.8) ; var r := sqrt(x * x + z * z); return h + 0.9 * smoothstep(7.6, 13.0, r)
static func normal(x: float, z: float) -> Vector3: var e := 0.08; return Vector3(base(x - e, z) - base(x + e, z), 2.0 * e, base(x, z - e) - base(x, z + e)).normalized()
static func path(x: float) -> float: return 0.9 + 0.55 * sin(x * 0.55 + 0.4) - 0.9 * smoothstep(0.5, 3.5, x)   # замын z

var fog := FOG
func _ready() -> void: build()
func meshes() -> Dictionary:
	var g: Node3D = load("res://env/env.glb").instantiate(); var mesh := {}
	for m in g.find_children("*", "MeshInstance3D", true, false): mesh[String(m.name)] = m.mesh
	g.free(); return mesh
func build() -> void:
	var mesh := meshes()
	var put := {"pine": [], "birch": [], "rock": [], "bush": [], "grass": [], "flower": [], "pine_far": [], "birch_far": [], "bush_far": [], "rock_far": []}; var rng := RandomNumberGenerator.new(); rng.seed = 11
	# талбай доторх хэдэн мод, чулуу
	for w in [["pine", -4.7, -4.0, 1.0], ["birch", -4.9, -0.9, 1.0], ["pine", 3.0, -5.6, 1.1], ["birch", 2.4, -4.5, .92], ["birch", 5.6, 2.4, 1.0], ["pine", 5.6, -3.4, 1.05], ["birch", -3.4, 3.7, .9], ["pine", -5.4, 2.3, .85],
			["rock", -1.7, 2.9, 1.1], ["rock", 4.3, -2.6, 1.0], ["rock", 1.6, 2.4, .8], ["rock", -5.4, -2.6, 1.35], ["bush", -4.0, -3.0, 1.0], ["bush", 5.0, 3.1, 1.1], ["bush", 0.0, 4.3, 1.0], ["bush", 1.9, -3.7, .8]]: _put(put, w[0], w[1], w[2], w[3], rng, true)
	# тойрсон ой: урд тал (камер талд) нам бут, чулуу, бусад талд мод
	for i in 46:
		var a := i / 46.0 * TAU + rng.randf_range(-0.05, 0.05); var front := sin(a) > 0.45; var r := rng.randf_range(7.7, 8.6) if i % 2 == 0 else rng.randf_range(9.2, 10.8)
		var k: String = (["bush", "bush", "rock"][i % 3] if front else ["pine", "pine", "birch", "pine", "bush"][i % 5]); _put(put, k + ("_far" if r > 9.0 else ""), cos(a) * r, sin(a) * r, rng.randf_range(.9, 1.3), rng, false)
	# тавцан дээрх өвс, чулуу
	for i in 46: _put(put, "flower" if i % 9 == 0 else "grass", rng.randf_range(-3.4, 1.4), rng.randf_range(-7.2, -4.6), rng.randf_range(.8, 1.4), rng, false)
	_put(put, "rock", -3.2, -6.7, .9, rng, true); _put(put, "bush", 1.0, -6.9, .9, rng, true)
	for i in 34:
		var a := PI * 0.9 + i / 34.0 * PI * 1.2 + rng.randf_range(-0.05, 0.05); var r := rng.randf_range(11.5, 14.0); _put(put, "pine_far", cos(a) * r, sin(a) * r, rng.randf_range(1.2, 1.7), rng, false)
	for i in 620:
		var p := Vector2.from_angle(rng.randf() * TAU) * 8.4 * sqrt(rng.randf()); if absf(p.y - path(p.x)) < 0.62: continue
		var c := false
		for s in solid: c = c or p.distance_to(s[0]) < s[1] * 0.8
		if not c: _put(put, "flower" if i % 14 == 0 else "grass", p.x, p.y, rng.randf_range(.8, 1.5), rng, false)
	for k in put: if not put[k].is_empty(): _multi(mesh[k.trim_suffix("_far")], put[k], k)
	_soil(); _cliff(); for s in SPOT: _single(mesh[s[0]], Vector3(s[1], base(s[1], FACE + .2) - 0.02, FACE))
func _put(put: Dictionary, k: String, x: float, z: float, s: float, rng: RandomNumberGenerator, hard: bool) -> void:
	var y := height(x, z); if rim(x, z) < 0.6 and rim(x, z) > -0.02 and k != "grass": return
	put[k].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(.94, 1.08), s)), Vector3(x, y - 0.02, z)))
	if hard: solid.append([Vector2(x, z), {"pine": .34, "birch": .28, "rock": .58, "bush": .42}[k] * s, y + ({"rock": .42, "bush": .5}.get(k, 9.0) as float) * s])
	if k in ["pine", "birch"]: shade.append([Vector2(x + .42 * s, z - .66 * s), .95 * s, .62])
	elif k in ["rock", "bush"]: shade.append([Vector2(x + .08, z - .12), .62 * s, .55])
func _mat(code: String, sway := 0.0, tall := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code.replace("SWAY", "%.4f" % sway).replace("TALL", "%.2f" % tall).replace("FOGC", "vec3(%f, %f, %f)" % [fog.srgb_to_linear().r, fog.srgb_to_linear().g, fog.srgb_to_linear().b]); mats.append(m); return m
func _multi(mesh: Mesh, L: Array, k: String) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = L.size()
	for i in L.size(): mm.set_instance_transform(i, L[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var small := k in ["grass", "flower"]
	var tall: float = {"pine": 3.0, "birch": 2.7, "bush": .7, "rock": .5}.get(k.trim_suffix("_far"), -50.0); n.material_override = _mat(TREE % FADE, 0.03 if small else 0.035, tall); n.material_override.set_shader_parameter("tex", Tex.get_tex())
	if small: n.material_override.shader.code = n.material_override.shader.code.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;")
	elif not k.ends_with("_far"): n.material_override.next_pass = _mat(TLINE % FADE, 0.035, tall)   # холын модонд хүрээгүй: хөнгөн
	n.custom_aabb = AABB(Vector3(-18, -2, -18), Vector3(36, 12, 36)); add_child(n)
func _soil() -> void:
	# голдоо нягт, захдаа сийрэг тор. COLOR.r зам, COLOR.g модны сүүдэр
	var n := 84; var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var f := func(i: int) -> float: var u := i * 2.0 / n - 1.0; return 9.0 * u * (1.0 + 1.2 * pow(absf(u), 5.0))
	for j in n + 1:
		for i in n + 1:
			var x: float = f.call(i); var z: float = f.call(j); V.append(Vector3(x, base(x, z), z)); N.append(normal(x, z)); var s := 0.0
			for w in shade: s = maxf(s, w[2] * (1.0 - smoothstep(0.35, 1.0, Vector2(x, z).distance_to(w[0]) / w[1])))
			C.append(Color(1.0 - smoothstep(0.18, 0.62, absf(z - path(x))), s, 0))
			if i < n and j < n: var a := j * (n + 1) + i; I.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var g := MeshInstance3D.new(); g.mesh = m; g.material_override = _mat(GROUND); g.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(g)
func follow(hero: Vector3, eye: Vector3) -> void:
	for m in mats: m.set_shader_parameter("hero", hero); m.set_shader_parameter("eye", eye)
func _single(mesh: Mesh, p: Vector3) -> void:
	var n := MeshInstance3D.new(); n.mesh = mesh; n.position = p; n.material_override = _mat(TREE % FADE, 0.0, -50.0); n.material_override.set_shader_parameter("tex", Tex.get_tex()); n.material_override.next_pass = _mat(TLINE % FADE, 0.0, -50.0); add_child(n)
# хадан тавцан: хажуу нь чулуу, дээд тал нь өвс
func _cliff() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5; var L: Array[Vector2] = []; var c := BOX.get_center(); var hs := BOX.size * 0.5; var n := 84
	for i in n:   # захын цэгүүд: төвөөс туяагаар rim() = 0 хүртэл
		var a := Vector2.from_angle(i / float(n) * TAU) * Vector2(hs.x, hs.y); a = a.normalized(); var lo := 0.0; var hi := 6.0
		for k in 18:
			var m := (lo + hi) / 2
			if rim(c.x + a.x * m, c.y + a.y * m) < 0.0: lo = m
			else: hi = m
		L.append(c + a * lo)
	var rows := 6; var G: Array = []
	for r in rows + 1:
		var row: Array[Vector3] = []; var f := r / float(rows)
		for i in n:
			var o := (L[i] - c).normalized(); var climb := 1.0
			for s in SPOT: if absf(L[i].y - FACE) < 0.05 and absf(L[i].x - s[1]) < 0.5: climb = 0.25
			var out: float = (0.10 * (1.0 - f) + rng.randf_range(-0.05, 0.09)) * climb if r < rows else 0.0; var p := L[i] + o * out; var b := base(p.x, p.y) - 0.15; row.append(Vector3(p.x, lerpf(b, TOP, f) + (rng.randf_range(-0.07, 0.07) if r > 0 and r < rows else 0.0), p.y))
		G.append(row)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray()
	for r in rows:
		for i in n:
			var j := (i + 1) % n; var tint := rng.randf_range(0.86, 1.12)
			for t in [[G[r][i], G[r + 1][i], G[r][j]], [G[r][j], G[r + 1][i], G[r + 1][j]]]:
				var nn: Vector3 = (t[2] - t[0]).cross(t[1] - t[0]).normalized(); if nn.dot(Vector3(t[0].x - c.x, 0, t[0].z - c.y)) < 0.0: nn = -nn; t = [t[0], t[2], t[1]]
				for v: Vector3 in t: V.append(v); N.append(nn); var g := clampf((v.y - TOP + 0.36) / 0.3, 0.0, 1.0); var k := Color(0.60, 0.57, 0.52).lerp(Color(0.36, 0.52, 0.22), g * 0.8) * tint * (0.78 + 0.22 * clampf(v.y / 1.2, 0.0, 1.0)); k.a = 0.0; C.append(k)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var q := MeshInstance3D.new(); q.mesh = m; q.material_override = _mat(TREE.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;") % FADE, 0.0, -50.0); q.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(q)
	V = PackedVector3Array(); N = PackedVector3Array(); C = PackedColorArray(); var ring := [0.0, 0.45, 0.8, 1.0]
	for r in 3:
		for i in n:
			var j := (i + 1) % n; var P := [L[i], L[j]]; var w := []
			for f in [ring[r], ring[r + 1]]: for p: Vector2 in P: var x := c + (p - c) * float(f); w.append(Vector3(x.x, TOP, x.y))
			for k in [0, 1, 2, 1, 3, 2]: V.append(w[k]); N.append(Vector3.UP); C.append(Color(0.22 if r == 2 and k > 1 else 0.0, 0, 0))
	A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var t := MeshInstance3D.new(); t.mesh = m; t.material_override = _mat(GROUND.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;")); t.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(t)
# мод, чулуу, хананаас түлхэж гаргана, талбайн ирмэгээр хязгаарлана. feet: хөлийн өндөр (дээгүүр нь үсэрч болно)
func move(to: Vector3, feet := 0.0) -> Vector3:
	var q := Vector2(to.x, to.z)
	for k in 3:
		for s in solid:
			if feet > s[2] or s[2] - feet > 9.5 + 2.0 or (feet < 1.0 and height(s[0].x, s[0].y) > 1.5): continue
			var d: Vector2 = q - s[0]; var r: float = s[1] + 0.17
			if d.length() < r: q = s[0] + (d.normalized() if d.length() > 0.001 else Vector2.RIGHT) * r
		if feet < TOP - 0.25:
			var e := rim(q.x, q.y); if e < 0.2: q += Vector2(rim(q.x + .02, q.y) - rim(q.x - .02, q.y), rim(q.x, q.y + .02) - rim(q.x, q.y - .02)).normalized() * (0.2 - e)
		if q.length() > R: q = q.normalized() * R
	return Vector3(q.x, height(q.x, q.y), q.y)
func solve(p: Vector3) -> Vector3: return move(p, height(p.x, p.z))
# ойрхон авирах газар: [төрөл, x] эсвэл []
static func spot(p: Vector3) -> Array:
	if p.y > 1.0 or p.z < FACE or p.z > FACE + 0.62: return []
	for s in SPOT: if absf(p.x - s[1]) < 0.42: return s
	return []
