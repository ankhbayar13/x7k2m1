# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
const Body = preload("res://nd/mr/body.gd")
const Folk = preload("res://nd/mr/folk.gd")
const Sim = preload("res://nd/mr/sim.gd")
var nz:= FastNoiseLite.new(); var L:= 900.0; var crowd: ShaderMaterial; var grass: Array = []; var lm: ShaderMaterial
func raw(x: float, z: float) -> float:
	var d:= absf(x - Sim.cx(z)); var y:= Sim.ry(z); var k:= smoothstep(14.0, 75.0, d)
	if k <= 0.0: return y
	return lerpf(y, nz.get_noise_2d(x * 0.9, z * 0.9) * 15.0 + 3.0 + d * 0.012, k) + nz.get_noise_2d(x * 9.0, z * 9.0) * 0.5 * smoothstep(12.0, 25.0, d)
var hc:= Vector3(1000000000.0, 0, 0)
func h(x: float, z: float) -> float:
	if hc.x > 100000000.0: hc.x = Sim.cx(HOME.y) + HOME.x; hc.z = HOME.y; hc.y = raw(hc.x, hc.z)
	var r:= Vector2(x - hc.x, z - hc.z).length(); var y:= raw(x, z)
	return y if r > 24.0 else lerpf(hc.y, y, smoothstep(12.0, 24.0, r))
func vm(s: String) -> ShaderMaterial: var m:= ShaderMaterial.new(); m.shader = load("res://nd/mr/" + s + ".gdshader"); return m
func build(len: float) -> void:
	L = len; nz.seed = 7; nz.frequency = 0.012; nz.fractal_octaves = 3
	for c in get_children(): c.queue_free()
	grass.clear(); ob.clear(); _ground(); _grass(); _people(); _gers(); _gate(); _ail()
func _add(m: Mesh, mat: Material, sh:= false) -> MeshInstance3D:
	var i:= MeshInstance3D.new(); i.mesh = m; i.material_override = mat; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(i); return i
func _multi(m: Mesh, mat: Material, tf: Array, cs: Array, custom:= false) -> MultiMeshInstance3D:
	var mm:= MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = not cs.is_empty(); mm.use_custom_data = custom; mm.mesh = m; mm.instance_count = tf.size()
	for i in tf.size():
		mm.set_instance_transform(i, tf[i])
		if custom: mm.set_instance_custom_data(i, cs[i]); mm.set_instance_color(i, Color.WHITE)
		elif not cs.is_empty(): mm.set_instance_color(i, cs[i])
	var n:= MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); return n
func _ground() -> void:
	var D: Array[float] = [-420.0, -300.0, -210.0, -150.0, -110.0, -80.0, -60.0, -46.0, -36.0, -28.0, -21.0, -16.0, -12.0, -9.0, -7.0, -5.0, -2.5, 0.0, 2.5, 5.0, 7.0, 9.0, 12.0, 16.0, 21.0, 28.0, 36.0, 46.0, 60.0, 80.0, 110.0, 150.0, 210.0, 300.0, 420.0]
	lm = vm("land"); lm.set_shader_parameter("nz", load("res://nd/mr/a/nz.ctex")); lm.set_shader_parameter("len", L)
	var z0:= -160.0; var n:= int((L + 620.0) / 5.0); var w:= D.size(); var blk:= 40; var j0:= 0
	while j0 < n:
		var j1:= mini(n, j0 + blk); var P:= PackedVector3Array(); var N:= PackedVector3Array(); var U:= PackedVector2Array(); var I:= PackedInt32Array()
		for j in range(j0, j1 + 1):
			var z:= z0 + j * 5.0; var c:= Sim.cx(z)
			for d in D:
				var x: float = c + d; var y:= h(x, z); var e:= 1.2
				P.append(Vector3(x, y, z)); U.append(Vector2(d, z)); N.append(Vector3(h(x - e, z) - h(x + e, z), 2.0 * e, h(x, z - e) - h(x, z + e)).normalized())
		for j in j1 - j0:
			for i in w - 1: var a:= j * w + i; I.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
		var A:= []; A.resize(Mesh.ARRAY_MAX); A[0] = P; A[1] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I
		var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); _add(m, lm); j0 = j1
func _grass() -> void:
	var st:= SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var r:= RandomNumberGenerator.new(); r.seed = 3
	for i in 9:
		var a:= i * 0.698; var o:= Vector3(cos(a * 3.0), 0, sin(a * 3.0)) * r.randf_range(0.02, 0.2); var s:= Vector3(cos(a), 0, sin(a)) * 0.017; var t:= o + Vector3(r.randf_range(-0.13, 0.13), r.randf_range(0.16, 0.36), r.randf_range(-0.13, 0.13))
		for q in [[o - s, 0.0], [o + s, 0.0], [t, 1.0]]: st.set_uv(Vector2(0, q[1])); st.set_normal(Vector3.UP); st.set_color(Color.WHITE); st.add_vertex(q[0])
	var m:= st.commit(); var mat:= vm("grass"); var z:= -110.0
	while z < L + 90.0:
		var tf:= []; var cs:= []
		for i in 620:
			var d:= r.randf_range(5.6, 10.0) if i % 3 == 0 else (6.5 + 30.0 * pow(r.randf(), 1.5)); d *= 1.0 if r.randf() < 0.5 else -1.0; var zz:= z + r.randf() * 30.0; var x:= Sim.cx(zz) + d; var s:= r.randf_range(0.6, 1.35) * (0.7 if absf(d) < 7.2 else 1.0)
			tf.append(Transform3D(Basis(Vector3.UP, r.randf() * 6.28).scaled(Vector3(s, s * r.randf_range(0.7, 1.3), s)), Vector3(x, h(x, zz) - 0.02, zz))); var k:= clampf(nz.get_noise_2d(x * 4.0, zz * 4.0) + 0.5 + r.randf_range(-0.25, 0.25), 0.0, 1.0); cs.append(Color(0.16, 0.2, 0.045).lerp(Color(0.42, 0.37, 0.13), k))
		var g:= _multi(m, mat, tf, cs); g.set_meta("z", z + 15.0); grass.append(g); z += 30.0
func cull(z: float) -> void:
	for g in grass: g.visible = absf(g.get_meta("z") - z) < 88.0
static func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, uv:= Vector2.ZERO) -> void:
	st.set_normal((c - a).cross(b - a).normalized())
	for p in [a, b, c]: st.set_color(col); st.set_uv(uv); st.set_normal((c - a).cross(b - a).normalized()); st.add_vertex(p)
static func cone(st: SurfaceTool, c: Vector3, r0: float, r1: float, ht: float, n: int, col: Color, uv:= Vector2.ZERO) -> void:
	for i in n:
		var a:= i * TAU / n; var b:= (i + 1) * TAU / n; var A:= c + Vector3(cos(a) * r0, 0, sin(a) * r0); var B:= c + Vector3(cos(b) * r0, 0, sin(b) * r0); var C:= c + Vector3(cos(a) * r1, ht, sin(a) * r1); var E:= c + Vector3(cos(b) * r1, ht, sin(b) * r1)
		if r0 > 0.0: tri(st, A, B, C, col, uv)
		if r1 > 0.0: tri(st, B, E, C, col, uv)
func _flags() -> void:
	var p:= SurfaceTool.new(); p.begin(Mesh.PRIMITIVE_TRIANGLES); cone(p, Vector3(0, -0.3, 0), 0.045, 0.03, 3.5, 5, Color(0.75, 0.7, 0.6)); var pm:= StandardMaterial3D.new(); pm.vertex_color_use_as_albedo = true; pm.vertex_color_is_srgb = true
	var f:= SurfaceTool.new(); f.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var u0:= i / 7.0; var u1:= (i + 1) / 7.0; var h0:= 0.62 * (1.0 - u0 * 0.9); var h1:= 0.62 * (1.0 - u1 * 0.9)
		for q in [[u0, 0.0], [u1, 0.0], [u0, h0], [u1, 0.0], [u1, h1], [u0, h0]]: f.set_color(Color.WHITE); f.set_normal(Vector3(0, 0, 1)); f.set_uv(Vector2(q[0], 0)); f.add_vertex(Vector3(q[0] * 1.25, 3.15 - q[1], 0))
	var tf:= []; var cs:= []; var pal:= [Color(0.03, 0.16, 0.62), Color(0.66, 0.03, 0.03), Color(0.88, 0.6, 0.03), Color(0.03, 0.36, 0.1), Color(0.85, 0.85, 0.82)]; var z:= 0.0; var i:= 0
	while z <= L + 60.0:
		for s in [-1.0, 1.0]: var x: float = Sim.cx(z) + s * 8.4; tf.append(Transform3D(Basis(Vector3.UP, 0.5 + s * 0.1), Vector3(x, h(x, z), z))); cs.append(pal[(i + (2 if s > 0.0 else 0)) % 5])
		z += 25.0; i += 1
	_multi(p.commit(), pm, tf, []); _multi(f.commit(), vm("flag"), tf, cs)
static var FM: Array = []
func _people() -> void:
	if FM.is_empty(): FM = Folk.bake()
	crowd = vm("crowd"); crowd.set_shader_parameter("orn", Body.tx("orn")); var r:= RandomNumberGenerator.new(); r.seed = 9; var pal:= ["2c5bb8", "8f3a1e", "2f7d4a", "b52a22", "a8763a", "a9b2c4", "3d3f52", "8a2560", "2a8a92", "c08a2a", "6a7f3a", "7a4fa0"]
	for z0 in [[L - 46.0, L + 24.0, 58], [-16.0, 9.0, 15]]:
		for ps in 4:
			var tf:= []; var cs:= []
			for sd in [-1.0, 1.0]:
				for i in int(z0[2] * [0.34, 0.24, 0.22, 0.2][ps]):
					var z:= r.randf_range(z0[0], z0[1]); var d:= 9.2 + 4.2 * pow(r.randf(), 1.5); var x: float = Sim.cx(z) + sd * d; var k:= r.randf_range(0.92, 1.06); var c:= Color(pal[r.randi() % 12]).srgb_to_linear()
					if sd > 0.0 and z > L + 5.0 and z < L + 17.0: continue
					tf.append(Transform3D(Basis(Vector3.UP, (-PI / 2.0 if sd > 0.0 else PI / 2.0) + r.randf_range(-0.6, 0.6)).scaled(Vector3(k, k * r.randf_range(0.96, 1.04), k)), Vector3(x, h(x, z), z))); cs.append(Color(c.r, c.g, c.b, r.randf()))
			_multi(FM[ps], crowd, tf, cs, true)
static var GM: ArrayMesh = null
static func ger_mesh() -> ArrayMesh:
	if GM: return GM
	var P:= PackedVector3Array(); var U:= PackedVector2Array(); var N:= PackedVector3Array(); var n:= 40
	var rows:= [[2.98, -0.4, 0.285], [2.98, 0.0, 0.285], [3.02, 0.5, 0.2], [3.03, 1.0, 0.1], [2.98, 1.56, 0.004], [3.1, 1.52, 0.634], [2.45, 1.93, 0.53], [1.7, 2.34, 0.42], [1.05, 2.62, 0.345], [0.66, 2.76, 0.306]]
	for j in rows.size() - 1:
		if j == 4: continue
		for i in n:
			for q in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]:
				var a: float = (i + q[0]) * TAU / n; var r: Array = rows[j + q[1]]; P.append(Vector3(sin(a) * r[0], r[1], cos(a) * r[0])); U.append(Vector2((i + q[0]) / float(n) * (2.0 if j < 4 else 1.0), r[2])); var s0: Array = rows[j]; var s1: Array = rows[j + 1]; var nn:= Vector2(s1[1] - s0[1], s0[0] - s1[0]).normalized(); N.append(Vector3(sin(a) * nn.x, nn.y, cos(a) * nn.x))
	var bs:= []
	var wd:= Vector2(0.468, 0.7); var ir:= Vector2(0.605, 0.7); var fl:= Vector2(0.742, 0.7)
	bs.append([Vector3(0, 0.7, 2.99), Vector3(0.62, 0.8, 0.1), wd, true]); bs.append([Vector3(0, 1.56, 3.02), Vector3(0.76, 0.07, 0.17), wd, false]); bs.append([Vector3(0, -0.12, 3.1), Vector3(0.72, 0.06, 0.22), wd, false])
	bs.append([Vector3(0, 2.94, 0), Vector3(0.58, 0.025, 0.03), wd, false]); bs.append([Vector3(0, 2.94, 0), Vector3(0.03, 0.025, 0.58), wd, false]); bs.append([Vector3(0.22, 3.25, -0.12), Vector3(0.065, 0.55, 0.065), ir, false]); bs.append([Vector3(0.22, 3.82, -0.12), Vector3(0.11, 0.03, 0.11), ir, false])
	for b in bs:
		for f in [[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)]]:
			for q in [[-1, -1], [-1, 1], [1, -1], [1, -1], [-1, 1], [1, 1]]: P.append(b[0] + (f[0] + f[1] * q[0] + f[2] * q[1]) * b[1]); N.append(f[0]); U.append(Vector2(0.002 + 0.386 * (q[0] * 0.5 + 0.5), 0.647 + 0.35 * (0.5 - q[1] * 0.5)) if b[3] and f[0].z > 0.5 else b[2])
	for i in 24:
		var a:= i * TAU / 24.0; var b:= (i + 1) * TAU / 24.0
		for q in [[a, 0.7, 2.74], [b, 0.7, 2.74], [a, 0.6, 2.9], [b, 0.7, 2.74], [b, 0.6, 2.9], [a, 0.6, 2.9]]: P.append(Vector3(sin(q[0]) * q[1], q[2], cos(q[0]) * q[1])); N.append(Vector3(sin(q[0]) * 0.7, 0.7, cos(q[0]) * 0.7)); U.append(wd)
		for q in [[a, 0.6], [b, 0.6], [a, 0.0]]: P.append(Vector3(sin(q[0]) * q[1], 2.89, cos(q[0]) * q[1])); N.append(Vector3.UP); U.append(ir if i > 5 and i < 19 else fl)
	var I:= PackedInt32Array()
	for i in range(0, P.size(), 3): var a:= (P[i + 1] - P[i]).cross(P[i + 2] - P[i]); I.append_array([i, i + 1, i + 2] if a.dot(N[i]) < 0.0 else [i, i + 2, i + 1])
	var A:= []; A.resize(Mesh.ARRAY_MAX); A[0] = P; A[1] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; GM = ArrayMesh.new(); GM.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return GM
func _gers() -> void:
	var m:= StandardMaterial3D.new(); m.albedo_texture = load("res://nd/mr/a/ger.ctex"); m.roughness = 1.0; m.metallic_specular = 0.15; m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC; var tf:= []; var r:= RandomNumberGenerator.new(); r.seed = 12
	for g in [[L + 30.0, 24.0], [L + 44.0, 33.0], [L + 52.0, 21.0], [L + 2.0, 34.0], [L - 30.0, 34.0], [L + 36.0, -25.0], [L + 55.0, -31.0], [L + 14.0, -34.0], [L + 85.0, 14.0], [L + 95.0, -12.0], [-61.0, 35.0], [-85.0, 41.0], [-40.0, 47.0], [12.0, 33.0], [14.0, -30.0], [L * 0.5, 58.0], [L * 0.5 + 14.0, 66.0], [L * 0.3, -70.0]]:
		var x: float = Sim.cx(g[0]) + g[1]; var y:= 9000000000.0
		for q in 6: y = minf(y, h(x + cos(q) * 2.8, g[0] + sin(q) * 2.8))
		tf.append(Transform3D(Basis(Vector3.UP, r.randf_range(-2.4, -1.5) if g[1] > 0.0 else r.randf_range(1.2, 1.9)), Vector3(x, y + 0.12, g[0])))
	var n:= _multi(ger_mesh(), m, tf, []); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
func _gate_() -> void: pass
const HOME:= Vector2(23.0, -72.0)
func home() -> Vector3: var x:= Sim.cx(HOME.y) + HOME.x; return Vector3(x, h(x, HOME.y), HOME.y)
func _ail() -> void:
	var s:= SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var wd:= Color(0.3, 0.17, 0.08)
	for q in [-2.6, 2.6]: cone(s, Vector3(q, -0.4, 0), 0.085, 0.065, 2.9, 8, wd); cone(s, Vector3(q, 2.5, 0), 0.1, 0.0, 0.14, 8, Color(0.8, 0.52, 0.08)); cone(s, Vector3(q, 2.1, 0), 0.082, 0.082, 0.2, 8, Color(0.03, 0.16, 0.55))
	for i in 10:
		var a:= Vector3(lerpf(-2.6, 2.6, i / 10.0), 2.32 - 0.16 * sin(i / 10.0 * PI), 0); var b:= Vector3(lerpf(-2.6, 2.6, (i + 1) / 10.0), 2.32 - 0.16 * sin((i + 1) / 10.0 * PI), 0); var u:= Vector3(0, 0.016, 0); var v:= Vector3(0, 0, 0.016)
		for w in [u, v]: tri(s, a - w, a + w, b - w, Color(0.62, 0.46, 0.26)); tri(s, b - w, a + w, b + w, Color(0.62, 0.46, 0.26))
	var m:= StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 1.0; var g:= _add(s.commit(), m, true); var p:= home() + Vector3(2.4, 0, 1.6); p.y = h(p.x, p.z); g.position = p; g.rotation.y = 1.1
var ob: Array = []
func hazards(l: Array) -> void:
	for o in ob: o.queue_free()
	ob.clear(); var r:= RandomNumberGenerator.new(); r.seed = 5
	var s:= SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var ps:= []; var n:= 9
	for j in 5:
		for i in n: var a:= i * TAU / n + j * 0.3; var e:= j / 4.0 * 1.45; var k:= cos(e) * r.randf_range(0.86, 1.14); ps.append(Vector3(cos(a) * k * 0.56, sin(e) * 0.42 * r.randf_range(0.9, 1.1) - 0.05, sin(a) * k * 0.48))
	for j in 4:
		for i in n:
			var a: Vector3 = ps[j * n + i]; var b: Vector3 = ps[j * n + (i + 1) % n]; var c: Vector3 = ps[j * n + n + i]; var d: Vector3 = ps[j * n + n + (i + 1) % n]; var g:= Color(0.36, 0.34, 0.31).lerp(Color(0.24, 0.22, 0.2), r.randf()); if j > 2 or r.randf() < 0.15: g = Color(0.44, 0.4, 0.3)
			tri(s, a, b, c, g); tri(s, b, d, c, g)
	var t:= SurfaceTool.new(); t.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20:
		var a:= i * TAU / 20.0; var b:= (i + 1) * TAU / 20.0; var ra:= 1.42 * (1.0 + 0.13 * sin(a * 3.0) + 0.07 * sin(a * 5.0 + 1.0)); var rb:= 1.42 * (1.0 + 0.13 * sin(b * 3.0) + 0.07 * sin(b * 5.0 + 1.0)); var A:= Vector3(cos(a) * ra, 0, sin(a) * ra); var B:= Vector3(cos(b) * rb, 0, sin(b) * rb)
		for q in [[Vector3.ZERO, 2.0], [A * 0.62, 2.0], [B * 0.62, 2.0], [A * 0.62, 1.0], [A * 0.8, 1.0], [B * 0.62, 1.0], [B * 0.62, 1.0], [A * 0.8, 1.0], [B * 0.8, 1.0], [A * 0.8, 1.0], [A, 0.0], [B * 0.8, 1.0], [B * 0.8, 1.0], [A, 0.0], [B, 0.0]]: t.set_normal(Vector3.UP); t.set_color(Color(0.36, 0.43, 0.48, 0.92) if q[1] > 1.5 else Color(0.1, 0.06, 0.035, q[1])); t.add_vertex(q[0])
	var rt:= []; var mt:= []
	for o in l:
		var x: float = Sim.cx(o.z) + o.d; var y:= Sim.ry(o.z); var b:= Basis(Vector3.RIGHT, -atan((Sim.ry(o.z + 1.0) - Sim.ry(o.z - 1.0)) * 0.5))
		if o.k == 2:
			for q in 7: var kk:= 0.2 + 0.16 * fmod(o.s * 37.0 * (q + 1), 1.0); var dd:= (q - 3) * 0.62; rt.append(Transform3D(Basis(Vector3.UP, o.s * 40.0 + q * 2.0).scaled(Vector3(kk * 1.3, kk * 1.5, kk * 1.2)), Vector3(x + dd, y, o.z + 0.16 * sin(q * 2.4 + o.s * 9.0))))
		elif o.k == 0:
			for q in 3: var k: float = [1.15, 0.55, 0.42][q]; var ds: float = [0.0, 0.55, -0.5][q]; rt.append(Transform3D(Basis(Vector3.UP, o.s * 40.0 + q).scaled(Vector3(k, k * 1.45, k)), Vector3(x + ds, y, o.z + ds * (o.s - 0.5))))
		else: mt.append(Transform3D(b * Basis(Vector3.UP, o.s * 6.0), Vector3(x, y + 0.035, o.z)))
	var m:= StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 1.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED; var w:= StandardMaterial3D.new(); w.vertex_color_use_as_albedo = true; w.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; w.roughness = 0.12; w.metallic_specular = 0.9; w.cull_mode = BaseMaterial3D.CULL_DISABLED
	if not rt.is_empty(): var g:= _multi(s.commit(), m, rt, []); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; ob.append(g)
	if not mt.is_empty(): ob.append(_multi(t.commit(), w, mt, []))
func _gate() -> void:
	var c:= Vector3(Sim.cx(L), Sim.ry(L), L); var s:= SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for q in [-1.0, 1.0]:
		for i in 5: cone(s, Vector3(q * 8.0, i * 1.1 - 0.3, 0), 0.17, 0.17, 1.1, 8, Color(0.62, 0.04, 0.03) if i % 2 == 0 else Color(0.88, 0.6, 0.06))
		cone(s, Vector3(q * 8.0, 5.2, 0), 0.26, 0.0, 0.5, 8, Color(0.9, 0.62, 0.08))
	var bl:= Color(0.02, 0.1, 0.42); var gd:= Color(0.86, 0.58, 0.06)
	for q in [[3.75, 5.0, 0.0, bl], [3.62, 3.76, 0.01, gd], [4.99, 5.13, 0.01, gd]]:
		for f in [-1.0, 1.0]: var A:= Vector3(-8, q[0], f * (0.03 + q[2])); var B:= Vector3(8, q[0], A.z); var C:= Vector3(-8, q[1], A.z); var E:= Vector3(8, q[1], A.z); tri(s, A, C, B, q[3]); tri(s, B, C, E, q[3])
	var m:= StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 0.9; var g:= _add(s.commit(), m, true); g.position = c; g.rotation.y = atan(Sim.dx(L))
	for f in [0.0, PI]:
		var l:= Label3D.new(); l.text = "БАРИА"; l.font = load("res://nd/mr/a/k.fontdata"); l.font_size = 200; l.pixel_size = 0.0058; l.outline_size = 0; l.modulate = Color(1.0, 0.86, 0.35); l.position = Vector3(0, 4.37, 0.06 if f == 0.0 else -0.06); l.rotation.y = f; l.double_sided = false; g.add_child(l)
static func nd_free() -> void: FM = []; GM = null
