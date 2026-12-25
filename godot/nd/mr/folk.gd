# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
const Body = preload("res://nd/mr/body.gd")
const Land = preload("res://nd/mr/land.gd")
const Lite = preload("res://nd/mr/lite.gd")
static func ik(a: Vector3, c: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:
	var d:= c - a; var n:= d.normalized(); var L:= minf(d.length(), (l1 + l2) * 0.998); var x:= (l1 * l1 - l2 * l2 + L * L) / (2.0 * L); var p:= (pole - n * n.dot(pole)).normalized(); return a + n * x + p * sqrt(maxf(0.0, l1 * l1 - x * x))
static func stand(b: Body, hl: Vector3, hr: Vector3, t:= 0.0, look:= Vector3.ZERO) -> void:
	var j:= b.j; var R:= Body.REST; var sw:= sin(t * 0.9) * 0.008; var br:= sin(t * 1.7) * 0.003; var U:= Vector3.UP
	for s in 2:
		var g:= 1.0 if s == 0 else -1.0; j[Body.HL + s] = R[Body.HL + s] + Vector3(sw, -0.012, 0); j[Body.AL + s] = Vector3(g * 0.135, 0.1, 0.03 if s == 0 else -0.03); j[Body.TL + s] = j[Body.AL + s] + Vector3(g * 0.055, -0.05, 0.15)
		j[Body.KL + s] = ik(j[Body.HL + s], j[Body.AL + s], (R[Body.HL] - R[Body.KL]).length(), (R[Body.KL] - R[Body.AL]).length(), Vector3(g * 0.25, 0, 1)); j[Body.SL + s] = R[Body.SL + s] + Vector3(sw * 1.6, -0.012 + br, -0.004)
		var w:= (hl if s == 0 else hr) + Vector3(sw * 1.5, br, 0); var a:= j[Body.SL + s]; var l1:= (R[Body.EL] - R[Body.SL]).length(); var l2:= (R[Body.WL] - R[Body.EL]).length()
		if (w - a).length() > (l1 + l2) * 0.99: w = a + (w - a).normalized() * (l1 + l2) * 0.99
		var pole:= Vector3(g * 0.75, -0.55, -0.75) if w.y < 1.5 else Vector3(g, -0.2, 0.1); var e:= ik(a, w, l1, l2, pole); j[Body.EL + s] = e; j[Body.WL + s] = w
	j[Body.NK] = R[Body.NK] + Vector3(sw * 1.7, -0.012 + br, 0); j[Body.HD] = R[Body.HD] + Vector3(sw * 1.8, -0.012 + br, 0.012); b.look = look
	for s in 2: j[Body.PL + s] = j[Body.WL + s] + (j[Body.WL + s] - j[Body.EL + s]).normalized() * 0.086
static func ride(b: Body, t: float, up: float, look:= Vector3(0, 0, 1), tool:= false) -> void:
	var j:= b.j; var R:= Body.REST; var o:= sin(t * 9.4) * 0.012; var ln:= 0.1 + 0.05 * up
	for s in 2:
		var g:= 1.0 if s == 0 else -1.0; j[Body.HL + s] = Vector3(g * 0.111, 0.958, 0); j[Body.KL + s] = Vector3(g * 0.315, 0.795, 0.335); j[Body.AL + s] = Vector3(g * 0.3, 0.385, 0.235); j[Body.TL + s] = Vector3(g * 0.335, 0.345, 0.39)
		j[Body.SL + s] = Vector3(g * 0.205, 1.425 + o, ln)
	j[Body.NK] = Vector3(0, 1.538 + o, ln + 0.035); j[Body.HD] = Vector3(0, 1.722 + o, ln + 0.055); b.look = look; var l1:= (R[Body.EL] - R[Body.SL]).length(); var l2:= (R[Body.WL] - R[Body.EL]).length()
	var hl:= Vector3(0.1, 1.13 + o * 0.5, 0.44); var hr:= Vector3(-0.13, 1.12 + o * 0.5, 0.43).lerp(Vector3(-0.36 + 0.07 * sin(t * 4.2), 1.955 + o, 0.13), up)
	for s in 2:
		var g:= 1.0 if s == 0 else -1.0; var w:= hl if s == 0 else hr; var a:= j[Body.SL + s]
		if (w - a).length() > (l1 + l2) * 0.985: w = a + (w - a).normalized() * (l1 + l2) * 0.985
		j[Body.EL + s] = ik(a, w, l1, l2, Vector3(g * 0.8, -0.6, -0.5) if s == 0 or up < 0.5 else Vector3(g, 0, 0.35)); j[Body.WL + s] = w; j[Body.PL + s] = w + (w - j[Body.EL + s]).normalized() * 0.086
	b.palm = [Vector3(-0.8, -0.4, 0), Vector3(0.75, -0.4, 0.2).lerp(Vector3(0.2, 0.1, 1), up).normalized()]; b.open = 0.0
	if tool: b.palm[1] = Vector3(1, 0.05, 0.1).normalized(); j[Body.PR] = j[Body.WR] + Vector3(0.02, 0.22, 0.95).normalized() * 0.086
static func hold(b: Body, k: Node3D, h: MeshInstance3D, t: float, wind: float) -> void:
	var ax:= Vector3(-0.1 + 0.1 * sin(t * 4.2), 0.96, 0.16).normalized(); var x:= ax.cross(Vector3(1, 0, -0.25)).normalized() * -1.0; var p:= b.j[Body.PR] + Vector3(0.022, 0, 0.0); k.transform = Transform3D(Basis(x * 1.95, ax * 1.28, x.cross(ax) * 1.3), p - ax * 0.11)
	var m: ShaderMaterial = h.material_override; m.set_shader_parameter("root", p - ax * 0.075 + Vector3(0, 0, 0.0)); m.set_shader_parameter("ph", t); m.set_shader_parameter("wind", wind)
static func hadag() -> MeshInstance3D:
	var st:= SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 2:
		for i in 22:
			for w in 4:
				for q in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: st.set_normal(Vector3.UP); st.set_uv(Vector2((i + q[0]) / 22.0, (w + q[1]) / 4.0)); st.set_uv2(Vector2(k, 0)); st.add_vertex(Vector3(q[0], q[1], k) * 0.1)
	var o:= MeshInstance3D.new(); o.mesh = st.commit(); var m:= ShaderMaterial.new(); m.shader = load("res://nd/mr/hadag.gdshader"); o.material_override = m; o.custom_aabb = AABB(Vector3(-2, 0, -2), Vector3(4, 4, 4)); return o
static func khusuur() -> Node3D:
	var st:= SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n:= 14; var W:= Color(0.74, 0.52, 0.28).srgb_to_linear(); var D:= Color(0.52, 0.31, 0.14).srgb_to_linear(); var G:= Color(0.93, 0.74, 0.32).srgb_to_linear(); var ring:= []
	for i in n + 1:
		var t:= i / float(n); var y:= t * 0.44; var hw:= 0.0195 + 0.006 * sin(t * PI); hw *= 1.0 if t < 0.93 else sqrt(maxf(0.02, 1.0 - pow((t - 0.93) / 0.07, 2.0))); var bz:= 0.03 * sin(t * PI); ring.append([Vector3(-hw, y, bz), Vector3(0, y, bz + 0.0055), Vector3(hw, y, bz), Vector3(0, y, bz - 0.0055), G if (t > 0.1 and t < 0.16) or (t > 0.84 and t < 0.9) else D if t < 0.1 or (i % 3 == 0 and t < 0.5) else W])
	for i in n:
		for q in 4: Land.tri(st, ring[i][q], ring[i][(q + 1) % 4], ring[i + 1][q], ring[i][4]); Land.tri(st, ring[i][(q + 1) % 4], ring[i + 1][(q + 1) % 4], ring[i + 1][q], ring[i][4])
	for k in 3: var a:= Vector3((k - 1) * 0.008, 0.012, 0.004); var e:= a + Vector3((k - 1) * 0.022, -0.15 - 0.02 * (k % 2), 0.006); var c:= (Color(0.75, 0.08, 0.07) if k != 1 else Color(0.12, 0.32, 0.75)).srgb_to_linear(); Land.tri(st, a - Vector3(0.007, 0, 0), a + Vector3(0.007, 0, 0), e, c); Land.tri(st, a + Vector3(0.007, 0, 0), e + Vector3(0.012, 0, 0), e, c)
	var m:= StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.roughness = 0.45; m.cull_mode = BaseMaterial3D.CULL_DISABLED; var i:= MeshInstance3D.new(); i.mesh = st.commit(); i.material_override = m; return i
const POSE:= [[Vector3(0.29, 0.93, 0.06), Vector3(-0.29, 0.93, 0.06)], [Vector3(0.235, 1.05, 0.06), Vector3(-0.235, 1.05, 0.06)], [Vector3(0.38, 1.9, 0.1), Vector3(-0.34, 1.88, 0.14)], [Vector3(0.29, 0.93, 0.06), Vector3(-0.36, 1.86, 0.18)]]
static func bake() -> Array:
	var o:= []; var l:= Lite.new(); l.setup({"deel": Color.WHITE, "hat": Color.WHITE, "tone": 1}); var A: Array = Lite.LM.surface_get_arrays(0); var P: PackedVector3Array = A[0]; var N: PackedVector3Array = A[1]; var B: PackedInt32Array = A[Mesh.ARRAY_BONES]; var W: PackedFloat32Array = A[Mesh.ARRAY_WEIGHTS]; var k:= B.size() / P.size()
	for q in 4:
		stand(l, POSE[q][0], POSE[q][1])
		for s in 2: var g:= 1.0 if s == 0 else -1.0; l.palm[s] = Vector3(-g, 0, 0) if q != 1 else Vector3(-g * 0.6, -0.7, 0); if l.j[Body.WL + s].y > 1.6: l.palm[s] = Vector3(0, 0, 1)
		if q == 1: for s in 2: var g:= 1.0 if s == 0 else -1.0; l.j[Body.PL + s] = l.j[Body.WL + s] + Vector3(-g * 0.055, -0.03, 0.058)
		var F:= l._frames(); var T: Array[Transform3D] = []
		for i in F.size(): T.append(F[i] * l.inv[i])
		var p:= PackedVector3Array(); var n:= PackedVector3Array(); p.resize(P.size()); n.resize(P.size())
		for v in P.size():
			var a:= Vector3.ZERO; var c:= Vector3.ZERO
			for i in k:
				var w:= W[v * k + i]
				if w > 0.0: var t:= T[B[v * k + i]]; a += (t * P[v]) * w; c += (t.basis * N[v]) * w
			p[v] = a; n[v] = c.normalized()
		var D:= []; D.resize(Mesh.ARRAY_MAX); D[0] = p; D[1] = n
		for i in [Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_INDEX]: D[i] = A[i]
		var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, D); o.append(m)
	l.free(); return o
