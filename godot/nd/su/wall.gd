# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends MultiMeshInstance3D
const R:= 0.0475; const H:= 0.125
var p: Array[Vector3] = []; var b: Array[Basis] = []; var v: Array[Vector3] = []; var w: Array[Vector3] = []; var dyn:= PackedByteArray(); var col:= PackedInt32Array(); var row:= PackedInt32Array(); var live:= false; var o:= Vector3.ZERO; var cols:= 20; var rows:= 3; var slp:= PackedFloat32Array()
static var _mat: ShaderMaterial
func _init() -> void:
	var c:= CylinderMesh.new(); c.top_radius = R; c.bottom_radius = R; c.height = H; c.radial_segments = 12; c.rings = 1; var mm:= MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = c; mm.instance_count = 60; multimesh = mm
	if _mat == null:
		_mat = ShaderMaterial.new(); _mat.shader = Shader.new(); _mat.shader.code = "shader_type spatial; varying vec3 q; varying float cap; void vertex(){ q=VERTEX; cap=abs(NORMAL.y); } void fragment(){ vec3 c=COLOR.rgb; if(cap>.5){ float r=length(q.xz)/.0475; c*=mix(.10,.9,smoothstep(.62,.72,r)); } else { vec2 u=vec2(atan(q.z,q.x)*2.55,q.y/.0208+.5); float k=mod(floor(u.x)+floor(u.y),2.); vec2 f=abs(fract(u)-.5)*2.; c*=mix(.62,1.05,k)*(1.-.55*smoothstep(.72,1.,max(f.x,f.y))); } ALBEDO=c; ROUGHNESS=.75; }"
	material_override = _mat; custom_aabb = AABB(Vector3(-4, -1, -5), Vector3(8, 4, 8))
func build(c: int, r: int) -> void:
	cols = c; rows = r; p.clear(); b.clear(); v.clear(); w.clear(); dyn = PackedByteArray(); col = PackedInt32Array(); row = PackedInt32Array(); slp = PackedFloat32Array(); live = false
	for y in r: for x in c:
		p.append(Vector3((x - (c - 1) * 0.5) * (R * 2.0 + 0.001), H * (y + 0.5), 0)); b.append(Basis(Vector3.UP, randf() * TAU)); v.append(Vector3.ZERO); w.append(Vector3.ZERO); dyn.append(0); col.append(x); row.append(y); slp.append(0.0)
		var i:= p.size() - 1; var red:= absf(x - (c - 1) * 0.5) < 2.1; multimesh.set_instance_color(i, (Color(0.85, 0.09, 0.05) if red else Color(0.86, 0.66, 0.4)) * randf_range(0.85, 1.1)); multimesh.set_instance_transform(i, Transform3D(b[i], p[i]))
	multimesh.visible_instance_count = c * r
func width() -> float: return cols * (R * 2.0 + 0.001)
func top() -> float: return rows * H
func _go(i: int, vv: Vector3) -> void:
	if dyn[i]: v[i] += vv * 0.5; return
	dyn[i] = 1; v[i] = vv; w[i] = Vector3(randf_range(-9, 3), randf_range(-3, 3), randf_range(-6, 6)); live = true
func strike(q: Vector3, vel: Vector3) -> int:
	var n:= 0; var pw:= clampf(vel.length() / 50.0, 0.4, 1.4)
	for i in p.size():
		if dyn[i]: continue
		var dx:= p[i].x - q.x; var dy:= p[i].y - q.y
		if absf(dx) < R + 0.024 and absf(dy) < H * 0.5 + 0.022: n += 1; _go(i, Vector3(dx * 22.0 + randf_range(-0.6, 0.6), randf_range(1.2, 2.6), -randf_range(3.2, 5.2)) * pw)
	if n > 0:
		for i in p.size():
			if dyn[i]: continue
			var d:= Vector2(p[i].x - q.x, p[i].y - q.y)
			if absf(d.x) < 0.24 and randf() < 0.75 - absf(d.x) * 2.4: _go(i, Vector3(signf(d.x) * randf_range(0.4, 1.5), randf_range(0.3, 1.5), -randf_range(0.6, 2.2)) * pw)
		for y in range(1, rows): for i in p.size(): if row[i] == y and not dyn[i] and dyn[i - cols]: _go(i, Vector3(randf_range(-0.3, 0.3), 0.0, randf_range(-0.7, 0.1)))
	return n
func step(dt: float) -> void:
	if not live: return
	live = false
	for i in p.size():
		if dyn[i] != 1: continue
		v[i].y -= 9.8 * dt; p[i] += v[i] * dt; var a:= w[i].length()
		if a > 0.01: b[i] = Basis(w[i] / a, a * dt) * b[i]
		var up:= absf(b[i].y.normalized().y); var h:= lerpf(R, H * 0.5, up) if up > 0.9 else R + 0.012 * up
		if p[i].y < h:
			p[i].y = h
			if v[i].y < -0.6: v[i].y *= -0.34; w[i] *= 0.7
			else: v[i].y = 0.0
			v[i].x *= 0.86; v[i].z *= 0.86; w[i] *= 0.82
			var yv:= b[i].y.normalized(); if absf(yv.y) < 0.95: w[i] += yv.cross(Vector3(yv.x, 0, yv.z).normalized()) * 2.2
			if v[i].length() < 0.12: slp[i] += dt
		if slp[i] > 0.35: dyn[i] = 2
		live = true; multimesh.set_instance_transform(i, Transform3D(b[i].orthonormalized(), p[i]))
static func nd_free() -> void: _mat = null
