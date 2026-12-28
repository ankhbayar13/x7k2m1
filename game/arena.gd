# Тулааны талбар: ойн зах, хажуугаас харна. Тулаан x тэнхлэгээр явна, газар нь тэгш.
extends "res://field.gd"
const HALF := 3.3
static func flat(_x: float, _z: float) -> float: return 0.0
func build() -> void:
	fog = Color(0.30, 0.42, 0.47); var mesh := meshes(); var rng := RandomNumberGenerator.new(); rng.seed = 21; var put := {"pine": [], "birch": [], "rock": [], "bush": [], "grass": [], "flower": [], "pine_far": [], "birch_far": []}
	for i in 11: _at(put, ["pine", "pine", "birch"][i % 3], -6.2 + i * 1.25 + rng.randf_range(-.3, .3), rng.randf_range(-3.6, -2.7), rng.randf_range(.95, 1.25), rng)
	for i in 14: _at(put, "pine_far", -9.5 + i * 1.45 + rng.randf_range(-.4, .4), rng.randf_range(-7.4, -5.2), rng.randf_range(1.3, 1.8), rng)
	for i in 9: _at(put, ["bush", "rock", "bush"][i % 3], -6.0 + i * 1.5 + rng.randf_range(-.4, .4), rng.randf_range(-2.0, -1.5), rng.randf_range(.7, 1.05), rng)
	for i in 230:
		var x := rng.randf_range(-6.5, 6.5); var z := rng.randf_range(-3.2, 1.9); if absf(z) < 0.42: continue
		_at(put, "flower" if i % 16 == 0 else "grass", x, z, rng.randf_range(.8, 1.4) * (0.7 if z > 0 else 1.0), rng)
	for k in put: if not put[k].is_empty(): _multi(mesh[k.trim_suffix("_far")], put[k], k)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var nx := 40; var nz := 26
	for j in nz + 1:
		for i in nx + 1:
			var x := lerpf(-14, 14, i / float(nx)); var z := lerpf(-14, 5, j / float(nz)); V.append(Vector3(x, 0, z)); N.append(Vector3.UP); var s := 0.55 * smoothstep(-1.6, -3.2, z); C.append(Color(1.0 - smoothstep(0.35, 0.95, absf(z + 0.12 * sin(x * 1.3))), s, 0))
			if i < nx and j < nz: var a := j * (nx + 1) + i; I.append_array([a, a + 1, a + nx + 1, a + 1, a + nx + 2, a + nx + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var g := MeshInstance3D.new(); g.mesh = m; g.material_override = _mat(GROUND.replace("DEEPG", "1.").replace("smoothstep(9.5, 16., length(wp.xz))", "smoothstep(4., 9.5, length(wp.xz * vec2(.5, 1.)))")); g.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(g)
	for q in mats: q.shader.code = q.shader.code.replace("smoothstep(9.5, 16., length(wp.xz))", "smoothstep(3.2, 9.0, -wp.z)")
func _at(put: Dictionary, k: String, x: float, z: float, s: float, rng: RandomNumberGenerator) -> void: put[k].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(x, -0.02, z)))
