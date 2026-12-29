# Тулааны талбар: ойн зах, хажуугаас харна. Тулаан x тэнхлэгээр явна, газар нь тэгш.
extends "res://field.gd"
const HALF := 3.3
# **Газрын байдал тулаан бүрд**: [хатсан хувь 0..1, тэнгэр ба манан]. Хавцал, гүн нь үхмэл (field.gd wilt, SKY-тай ойролцоо)
const LOOK := {"boss": [1.0, Color(0.235, 0.205, 0.31)], "avarga": [0.85, Color(0.24, 0.225, 0.33)]}
const LIVE := Color(0.30, 0.42, 0.47)
var groups := {}                     # амьд, хатсан моднууд
func theme(k: String) -> void:
	var L: Array = LOOK.get(k, [0.0, LIVE]); fog = L[1]; var f := fog.srgb_to_linear()
	for q in mats: q.set_shader_parameter("dead", L[0]); q.set_shader_parameter("fogc", Vector3(f.r, f.g, f.b))
	for g in groups: groups[g].visible = (g == "dead") == (L[0] > 0.5)
static func flat(_x: float, _z: float) -> float: return 0.0
func build() -> void:
	fog = LIVE; var mesh := meshes(); var rng := RandomNumberGenerator.new(); rng.seed = 21; var put := {"pine": [], "birch": [], "rock": [], "bush": [], "grass": [], "flower": [], "pine_far": [], "birch_far": []}
	for i in 11: _at(put, ["pine", "pine", "birch"][i % 3], -6.2 + i * 1.25 + rng.randf_range(-.3, .3), rng.randf_range(-3.6, -2.7), rng.randf_range(.95, 1.25), rng)
	for i in 14: _at(put, "pine_far", -9.5 + i * 1.45 + rng.randf_range(-.4, .4), rng.randf_range(-7.4, -5.2), rng.randf_range(1.3, 1.8), rng)
	for i in 9: _at(put, ["bush", "rock", "bush"][i % 3], -6.0 + i * 1.5 + rng.randf_range(-.4, .4), rng.randf_range(-2.0, -1.5), rng.randf_range(.7, 1.05), rng)
	for i in 230:
		var x := rng.randf_range(-6.5, 6.5); var z := rng.randf_range(-3.2, 1.9); if absf(z) < 0.42: continue
		_at(put, "flower" if i % 16 == 0 else "grass", x, z, rng.randf_range(.8, 1.4) * (0.7 if z > 0 else 1.0), rng)
	for k in put: if not put[k].is_empty(): _multi(mesh[k.trim_suffix("_far")], put[k], k); if k.trim_suffix("_far") in ["pine", "birch", "bush"]: _group("live")
	put = {"dead": [], "dead_far": [], "husk": [], "husk_far": []}; rng.seed = 5
	for i in 9: _at(put, ["dead", "husk", "dead"][i % 3], -6.0 + i * 1.5 + rng.randf_range(-.4, .4), rng.randf_range(-3.6, -2.6), rng.randf_range(.9, 1.25), rng)
	for i in 13: _at(put, ["husk_far", "dead_far"][i % 2], -9.5 + i * 1.55 + rng.randf_range(-.4, .4), rng.randf_range(-7.2, -5.0), rng.randf_range(1.2, 1.7), rng)
	for k in put: _multi(mesh[k.trim_suffix("_far")], put[k], k); _group("dead")
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var nx := 40; var nz := 26
	for j in nz + 1:
		for i in nx + 1:
			var x := lerpf(-14, 14, i / float(nx)); var z := lerpf(-14, 5, j / float(nz)); V.append(Vector3(x, 0, z)); N.append(Vector3.UP); var s := 0.55 * smoothstep(-1.6, -3.2, z); C.append(Color(1.0 - smoothstep(0.35, 0.95, absf(z + 0.12 * sin(x * 1.3))), s, 0))
			if i < nx and j < nz: var a := j * (nx + 1) + i; I.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var g := MeshInstance3D.new(); g.mesh = m; g.material_override = _mat(GROUND.replace("DEEPG", "1.").replace("smoothstep(9.5, 16., length(wp.xz))", "smoothstep(4., 9.5, length(wp.xz * vec2(.5, 1.)))")); g.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(g)
	var lit := "vec3(%f, %f, %f)" % [fog.srgb_to_linear().r, fog.srgb_to_linear().g, fog.srgb_to_linear().b]
	for q in mats:
		var c: String = q.shader.code.replace("smoothstep(9.5, 16., length(wp.xz))", "smoothstep(3.2, 9.0, -wp.z)").replace(lit, "fogc").replace("shader_type spatial;", "shader_type spatial; uniform float dead = 0.; uniform vec3 fogc = %s; vec3 dry(vec3 c, float a){ float l = dot(c, vec3(.30, .55, .15)); float g = smoothstep(.95, 1.15, c.g / max(c.r, .01)); vec3 y = mix(l * vec3(1.15, .95, .80), l * vec3(1.02, .86, .98), a); return mix(c, mix(c * vec3(.80, .74, .90), y, g) * .92, dead); }" % lit)
		q.shader.code = c.replace("ALBEDO = mix(c, fogc", "ALBEDO = mix(dry(c, .5), fogc")
	theme("")
func _group(g: String) -> void:   # сүүлд нэмсэн MultiMesh
	if not groups.has(g): groups[g] = Node3D.new(); add_child(groups[g])
	get_child(-1 if get_child(-1) != groups[g] else -2).reparent(groups[g])
func _at(put: Dictionary, k: String, x: float, z: float, s: float, rng: RandomNumberGenerator) -> void: put[k].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, -0.02, z)))
