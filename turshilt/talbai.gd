# Талбай: газар, өвс, чулуу, шинэс, гэр, овоо, тэнгэр, алсын уул, нар. Байрлал env/taiz.json, өндөр env/undur.bin (tools/gazar.py)
extends Node3D
const HALF := 22.0
const N := 221
const TURN := -107.0                             # тэнгэр, уулын зургийг хэдэн градус эргүүлэх (нар мөн дагана)
const SUN := Vector3(-0.214, 0.50, 0.799)        # tools/tenger.py-ийн SUN-г TURN-ээр эргүүлсэн
const CELL := 4.0
var data: Dictionary
var high: PackedFloat32Array
var env := Environment.new()
var sun := DirectionalLight3D.new()
var sky_mat := ShaderMaterial.new()
var hills := Node3D.new()
var grass: Array[MultiMeshInstance3D] = []
var grass_all: Array[int] = []
var grass_mat := ShaderMaterial.new()
var solids: Array = []                          # [x, z, радиус]: мөргөлдөх зүйлс
var drift := Vector2.ZERO

func _init() -> void:
	data = JSON.parse_string(FileAccess.get_file_as_string("res://env/taiz.json"))
	high = FileAccess.get_file_as_bytes("res://env/undur.bin").to_float32_array()
	_sky()
	_ground()
	_rocks()
	_trees()
	_props()
	_grass()

func height(x: float, z: float) -> float:
	var u := clampf((x + HALF) / (2.0 * HALF), 0.0, 1.0) * (N - 1)
	var v := clampf((z + HALF) / (2.0 * HALF), 0.0, 1.0) * (N - 1)
	var i := mini(int(u), N - 2)
	var j := mini(int(v), N - 2)
	var a := lerpf(high[j * N + i], high[j * N + i + 1], u - i)
	var b := lerpf(high[(j + 1) * N + i], high[(j + 1) * N + i + 1], u - i)
	return lerpf(a, b, v - j)

func at(x: float, z: float) -> Vector3:
	return Vector3(x, height(x, z), z)

func push_out(p: Vector3, r: float) -> Vector3:   # чулуу, мод, гэр рүү орохгүй
	for s in solids:
		var d := Vector2(p.x - s[0], p.z - s[1])
		var need: float = s[2] + r
		if d.length() < need and d.length() > 0.001:
			d = d.normalized() * need
			p.x = s[0] + d.x
			p.z = s[1] + d.y
	var o := Vector2(p.x, p.z)
	if o.length() > 16.0:
		o = o.normalized() * 16.0
		p.x = o.x
		p.z = o.y
	return p

func _mat(shader: String, tex := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://sh/%s.gdshader" % shader)
	for k in tex: m.set_shader_parameter(k, load("res://env/%s.png" % tex[k]))
	return m

func _sky() -> void:
	sky_mat.shader = load("res://sh/tenger.gdshader")
	sky_mat.set_shader_parameter("hdri", load("res://env/tenger.hdr"))
	sky_mat.set_shader_parameter("pic", load("res://env/tenger.webp"))
	sky_mat.set_shader_parameter("turn", TURN / 360.0)
	var s := Sky.new()
	s.sky_material = sky_mat
	s.radiance_size = Sky.RADIANCE_SIZE_128
	s.process_mode = Sky.PROCESS_MODE_QUALITY
	env.sky = s
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.70, 0.62, 0.46)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.15
	env.ambient_light_sky_contribution = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	var w := WorldEnvironment.new()
	w.environment = env
	add_child(w)
	sun.look_at_from_position(SUN * 10.0, Vector3.ZERO)
	sun.light_color = Color(1.0, 0.87, 0.70)
	sun.light_energy = 1.95
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = 0.03
	sun.shadow_normal_bias = 1.2
	sun.shadow_blur = 1.6
	sun.shadow_opacity = 0.92
	sun.directional_shadow_fade_start = 0.85
	add_child(sun)
	# алсын уул: 360 градусын зураг, -1.5..20.5 градусын өндөрт
	for part in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var R := 88.0
		var K := 32
		for i in K + 1:
			var f := float(i) / K
			var a := (f - 1.0 + part) * PI + deg_to_rad(TURN)
			for e in [[-1.5, 0.999], [20.5, 0.002]]:
				st.set_uv(Vector2(f, e[1]))
				st.add_vertex(Vector3(sin(a) * R, tan(deg_to_rad(e[0])) * R, -cos(a) * R))
		for i in K:
			for q in [0, 1, 2, 1, 3, 2]: st.add_index(i * 2 + q)
		var n := MeshInstance3D.new()
		n.mesh = st.commit()
		n.material_override = _mat("uul", {"pic": "uul%d" % part})
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000))
		n.sorting_offset = -200.0
		hills.add_child(n)
	add_child(hills)
	horizon(false)

func horizon(on: bool) -> void:   # тэнгэр, уул зөвхөн ярих, тулаанд. Гэрэл нь HDRI-аас хэвээрээ
	hills.visible = on
	env.background_mode = Environment.BG_SKY if on else Environment.BG_COLOR

func _meshes(file: String) -> Dictionary:
	var g: Node3D = load("res://env/%s.glb" % file).instantiate()
	var out := {}
	for m in g.find_children("*", "MeshInstance3D", true, false): out[String(m.name)] = m.mesh
	g.free()
	return out

func _ground() -> void:
	var m := _mat("gazar", {"mask": "holilt", "a0": "uvs_a", "a1": "shoroo_a", "a2": "had_a", "n0": "uvs_n", "n1": "shoroo_n", "n2": "had_n"})
	var g := _meshes("gazar")
	for k in g:
		var n := MeshInstance3D.new()
		n.mesh = g[k]
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)

func _many(mesh: Mesh, mat: Material, L: Array[Transform3D]) -> void:
	if L.is_empty(): return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = L.size()
	for i in L.size(): mm.set_instance_transform(i, L[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = mat
	add_child(n)

func _rocks() -> void:
	var g := _meshes("had")
	var m := _mat("yum", {"alb": "had_a", "nrm": "had_n"})
	for v in 4:
		var L: Array[Transform3D] = []
		for r in data.rocks:
			if int(r[4]) != v: continue
			L.append(Transform3D(Basis(Vector3.UP, r[3]).scaled(Vector3.ONE * r[2]), at(r[0], r[1]) - Vector3(0, 0.03 * r[2], 0)))
			if r[2] > 0.3: solids.append([r[0], r[1], r[2] * 0.92])
		_many(g["had%d" % v], m, L)

func _trees() -> void:
	var g := _meshes("shines")
	var m := _mat("navch", {"alb": "shines"})
	for v in 2:
		var L: Array[Transform3D] = []
		for r in data.trees:
			if int(r[4]) != v: continue
			L.append(Transform3D(Basis(Vector3.UP, r[3]).scaled(Vector3.ONE * r[2]), at(r[0], r[1])))
			solids.append([r[0], r[1], 0.25 * r[2]])
		_many(g["shines%d" % v], m, L)

func _props() -> void:   # бэлэн загварууд: гэр, овоо, буган чулуу
	var m := _mat("tsegtei", {"grain": "had_a"})
	for w in [["nuudel", "ger", 6.6, -11.4, 1.0, -0.5, 1.9], ["forest", "ovoo", -11.6, -14.6, 1.15, 0.4, 1.1], ["forest", "deerstone", -5.6, 1.4, 0.85, 0.9, 0.5]]:
		var n := MeshInstance3D.new()
		n.mesh = _meshes(w[0])[w[1]]
		n.material_override = m
		n.position = at(w[2], w[3])
		n.rotation.y = w[5]
		n.scale = Vector3.ONE * w[4]
		add_child(n)
		solids.append([w[2], w[3], w[6]])

func _tuft(seed_: int) -> ArrayMesh:   # нэг бут өвс: 6 сабаа
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := 0
	for i in 6:
		var a := i / 6.0 * TAU + r.randf_range(-0.5, 0.5)
		var o := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-o.z, 0, o.x)
		var root := o * r.randf_range(0.01, 0.055)
		var h := r.randf_range(0.075, 0.165)
		var lean := r.randf_range(0.25, 0.75) * h
		var w := r.randf_range(0.0055, 0.0085)
		for s in [[0.0, 1.0], [0.52, 0.80], [1.0, 0.0]]:
			var p: Vector3 = root + o * lean * s[0] * s[0] + Vector3(0, h * s[0] * (1.0 - 0.12 * s[0]), 0)
			for k in ([-1.0, 1.0] if s[1] > 0.0 else [0.0]):
				st.set_uv(Vector2(0.5 + k * 0.5, s[0]))
				st.set_normal((o + Vector3(0, 1.2, 0)).normalized())
				st.add_vertex(p + side * w * k * s[1])
		for q in [0, 1, 2, 1, 3, 2, 2, 3, 4]: st.add_index(c + q)
		c += 5
	return st.commit()

func _grass() -> void:
	var img: Image = load("res://env/holilt.png").get_image()
	var r := RandomNumberGenerator.new()
	r.seed = 4
	grass_mat.shader = load("res://sh/uvs.gdshader")
	var green := Color(0.47, 0.50, 0.27).srgb_to_linear()
	var gold := Color(0.76, 0.62, 0.36).srgb_to_linear()
	var pale := Color(0.90, 0.82, 0.62).srgb_to_linear()
	var meshes := [_tuft(1), _tuft(2), _tuft(3)]
	var k := int(36.0 / CELL)
	for cx in k:
		for cz in k:
			var o := Vector2(-18.0 + cx * CELL, -18.0 + cz * CELL)
			if (o + Vector2(CELL, CELL) / 2).length() > 19.5: continue
			var T: Array = []
			for i in int(CELL * CELL * 40.0):
				var x := o.x + r.randf() * CELL
				var z := o.y + r.randf() * CELL
				var c := img.get_pixel(clampi(int((x / HALF + 1.0) * 512.0), 0, 1023), clampi(int((z / HALF + 1.0) * 512.0), 0, 1023))
				var free := (1.0 - maxf(c.r, c.g)) * (0.55 + 0.45 * c.a)
				if r.randf() > smoothstep(0.30, 0.85, free): continue
				var s := lerpf(0.62, 1.18, r.randf()) * lerpf(0.65, 1.15, smoothstep(0.4, 1.0, free))
				var b := Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s * r.randf_range(0.8, 1.25), s))
				var col := green.lerp(gold, smoothstep(0.42, 0.72, c.b + r.randf_range(-0.10, 0.10)))
				if r.randf() < 0.10: col = col.lerp(pale, 0.7)
				T.append([Transform3D(b, at(x, z)), col * r.randf_range(0.82, 1.15), r.randf()])
			if T.is_empty(): continue
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = true
			mm.use_custom_data = true
			mm.mesh = meshes[(cx + cz) % 3]
			mm.instance_count = T.size()
			for i in T.size():
				mm.set_instance_transform(i, T[i][0])
				mm.set_instance_color(i, T[i][1])
				mm.set_instance_custom_data(i, Color(T[i][2], 0, 0, 0))
			var n := MultiMeshInstance3D.new()
			n.multimesh = mm
			n.material_override = grass_mat
			n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.set_meta("mid", Vector3(o.x + CELL / 2, 0, o.y + CELL / 2))
			add_child(n)
			grass.append(n)
			grass_all.append(T.size())

func thick(k: float, reach: float) -> void:   # өвсний нягт, хэр хол хүртэл
	for i in grass.size():
		grass[i].multimesh.visible_instance_count = int(grass_all[i] * k)
		grass[i].set_meta("reach", reach)
	grass_mat.set_shader_parameter("reach", reach)

func step(d: float, eye: Vector3, feet: Array) -> void:
	drift += Vector2(0.0085, 0.0045) * d
	RenderingServer.global_shader_parameter_set("cloud", Vector4(drift.x, drift.y, 0.062, 0.52))
	grass_mat.set_shader_parameter("feet", feet)
	for g in grass:
		var m: Vector3 = g.get_meta("mid")
		g.visible = Vector2(m.x - eye.x, m.z - eye.z).length() < float(g.get_meta("reach", 16.0)) + CELL * 0.75
