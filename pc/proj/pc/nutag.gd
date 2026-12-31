# Газар нутаг: ../game/field.gd-ийн мод, газар дээр шинэ төрх тавина. Байрлал, мөргөлдөх зүйл, оньсогын тэмдэг field.gd-ийнх хэвээр.
# Мод: mod.glb (tools/mod.py) ижил нэртэй загвараар солино. Өвс: 4 м-ийн нүд, өндөр, нягтыг зургаас нь шэйдэр өөрөө уншина (CPU зардалгүй).
extends Node3D
const Tur := preload("res://pc/tur.gd")
const TINT := {"pine": Color(1.0, 1.0, .92), "scots": Color(1.0, 1.0, .95), "larchy": Color(1.16, .84, .42), "larchg": Color(.70, .74, .44), "birch": Color(.88, .74, .43), "bush": Color(.95, .86, .62), "fern": Color(.95, .86, .60), "leaf": Color(.84, .84, .56), "husk": Color(1.0, .74, .40), "dead": Color(1, 1, 1)}
const STONE := ["rock", "step", "crag"]      # зөвхөн хэлбэр нь солигдоно, шэйдэр нь тоглоомынх
const CELL := 4.0
var P: Node; var D: Node; var F: Node3D
var grass: Array[MultiMeshInstance3D] = []; var gmat := ShaderMaterial.new(); var per := 0; var reach := 16.0; var share := 1.0; var spot := Vector2.INF
var feet: Array[Vector4] = [Vector4(0, -9, 0, .2), Vector4(0, -9, 0, .2)]
func _ready() -> void: F = D.field; _trees(); _maps(); _grass()

# ---- мод
func _trees() -> void:
	var g: Node3D = load("res://pc/tex/mod.glb").instantiate(); var by := {}
	for m in g.find_children("*", "MeshInstance3D", true, false): mesh[String(m.name)] = m.mesh
	g.free()
	for n in F.get_children(): if n is MultiMeshInstance3D: by.get_or_add(n.multimesh, []).append(n)
	for v in F.veg:
		var k: String = v[0]
		if k == "grass": for n in by.get(v[3], []): n.layers = 0; n.set_meta("pc", true)   # оронд нь доорх өтгөн өвс
		if not mesh.has(k): continue
		var mat: ShaderMaterial
		for z in [[v[3], k], [v[4], k + "_lo"]]:
			if z[0] == null: continue
			z[0].mesh = mesh.get(z[1], mesh[k])
			if k in STONE: continue
			for n in by.get(z[0], []):
				var o: ShaderMaterial = n.material_override
				if o.shader.code.contains("cull_front") or o.shader.code == Tur.MARK + Tur.GONE: n.layers = 0; n.set_meta("pc", true); continue
				if mat == null: mat = _leaf(o, k)
				n.material_override = mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; n.set_meta("pc", true)
	F.sent = []; F.sent_at = [Vector3.INF, Vector3.INF]; F.seen = [Vector3.INF, Basis()]
var leafs := {}; var mesh := {}
func swap(n: MeshInstance3D) -> bool:   # ганцаараа байгаа мод (тэмдэгтэй мод, боссын мод)
	var k := n.mesh.resource_name.trim_prefix("forest_"); if not mesh.has(k) or k in STONE or not n.material_override is ShaderMaterial or not n.material_override.shader: return false
	if n.material_override.shader.code.contains("cull_front") or n.material_override.shader.code == Tur.MARK + Tur.GONE: n.layers = 0; n.set_meta("pc", true); return true
	var o: ShaderMaterial = n.material_override; if not o.shader.code.contains("uniform float grain"): return false
	n.mesh = mesh[k]; n.material_override = _leaf(o, k); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; n.set_meta("pc", true); return true
func _leaf(o: ShaderMaterial, k: String) -> ShaderMaterial:
	var c := Tur.leaf(o.shader.code); if not leafs.has(c): leafs[c] = Shader.new(); leafs[c].code = c
	var m := ShaderMaterial.new(); m.shader = leafs[c]; for u in ["grow", "sway", "tall", "wide", "glow", "lamp", "wave", "reach", "air", "dawn", "bow"]: m.set_shader_parameter(u, o.get_shader_parameter(u))
	m.set_shader_parameter("alb", P.t("mod.png")); m.set_shader_parameter("hue", TINT[k]); m.set_shader_parameter("lift", 0.0 if k in ["bush", "fern", "dead"] else 1.0);   # тулаанд цагираг доторх модны доод мөчир арилж, тойрог, мангас халхлагдахгүй
	F.mats.append(m); return m

# ---- өндөр, нягтын зураг
var hmap: ImageTexture; var mmap: ImageTexture; var box: Vector4
func _maps() -> void:
	var M: Dictionary = F.map; var nx: int = M.nx; var nz: int = M.nz; var s: float = M.s; var C: PackedByteArray = M.c; var h: PackedFloat32Array = (M.h as PackedFloat32Array).duplicate(); var a := PackedByteArray(); a.resize(nx * nz * 4)
	for j in nz:
		var z: float = M.z + j * s
		for i in nx:
			var k := j * nx + i; var dirt := C[k * 4] / 255.0; var x: float = M.x + i * s; var free := 1.0 - smoothstep(.30, .55, dirt); free *= 1.0 - smoothstep(.15, .5, C[k * 4 + 2] / 255.0); if h[k] < -.10: free = 0.0
			if z < -93.5 and z > -110.0: var e0 := absf(F.terr(0, x, z)); var e1 := absf(F.terr(1, x, z)); free *= smoothstep(.45, .8, minf(e0, e1)); h[k] = F.height(x, z)
			a[k * 4] = int(free * 255.0); a[k * 4 + 1] = C[k * 4 + 1]; a[k * 4 + 2] = C[k * 4 + 3]; a[k * 4 + 3] = 255
	var bare := func(c: Vector2, r: float) -> void:
		for j in range(maxi(0, int((c.y - r - M.z) / s)), mini(nz - 1, int((c.y + r - M.z) / s) + 2)): for i in range(maxi(0, int((c.x - r - M.x) / s)), mini(nx - 1, int((c.x + r - M.x) / s) + 2)):
			var l := c.distance_to(Vector2(M.x + i * s, M.z + j * s)); if l < r: a[(j * nx + i) * 4] = int(a[(j * nx + i) * 4] * smoothstep(r - .35, r, l))
	for q in F.solid: if q[1] > .34 and q[1] < 4.0: bare.call(q[0], q[1] + .2)
	for r in D.mur.lane: for j in 3: var c: Curve2D = r[j][1]; for i in 22: var e := .5 + i * .25; var p := c.sample_baked(e); var t := (c.sample_baked(e + .08) - c.sample_baked(e - .08)).normalized(); bare.call(p + Vector2(-t.y, t.x) * (.52 if j != 0 else -.52), .62)   # мөрний тааврын чирсэн зураас өвсөнд дарагдахгүй
	hmap = ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RF, h.to_byte_array())); mmap = ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RGBA8, a)); box = Vector4(M.x - s / 2, M.z - s / 2, nx * s, nz * s)

# ---- өвс
func _tuft(seed_: int) -> ArrayMesh:   # нэг бут: 6 сабаа
	var r := RandomNumberGenerator.new(); r.seed = seed_; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var c := 0
	for i in 6:
		var a := i / 6.0 * TAU + r.randf_range(-0.5, 0.5); var o := Vector3(cos(a), 0, sin(a)); var side := Vector3(-o.z, 0, o.x); var root := o * r.randf_range(0.01, 0.055); var h := r.randf_range(0.075, 0.165); var lean := r.randf_range(0.25, 0.75) * h; var w := r.randf_range(0.0055, 0.0085)
		for s in [[0.0, 1.0], [0.52, 0.80], [1.0, 0.0]]:
			var p: Vector3 = root + o * lean * s[0] * s[0] + Vector3(0, h * s[0] * (1.0 - 0.12 * s[0]), 0)
			for k in ([-1.0, 1.0] if s[1] > 0.0 else [0.0]): st.set_uv(Vector2(0.5 + k * 0.5, s[0])); st.set_normal((o + Vector3(0, 1.2, 0)).normalized()); st.add_vertex(p + side * w * k * s[1])
		for q in [0, 1, 2, 1, 3, 2, 2, 3, 4]: st.add_index(c + q)
		c += 5
	return st.commit()
func _grass() -> void:
	var sh := Shader.new(); var life: String = F.LIFE; sh.code = FileAccess.get_file_as_string("res://pc/sh/uvs.txt").replace("@LIFE@", Tur.dawn(life)); gmat.shader = sh
	for k in [["hmap", hmap], ["mmap", mmap], ["box", box]]: gmat.set_shader_parameter(k[0], k[1])
	F.mats.append(gmat); var r := RandomNumberGenerator.new(); r.seed = 4; var pat: Array[MultiMesh] = []; per = int(CELL * CELL * 40.0)
	for t in 3:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = _tuft(t + 1); mm.instance_count = per
		for i in per:
			var s := lerpf(.62, 1.18, r.randf()); mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3(s, s * r.randf_range(.8, 1.25), s)), Vector3(r.randf() * CELL, 0, r.randf() * CELL))); mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
		pat.append(mm)
	for i in 100:   # 10 x 10 нүд Жангарын эргэн тойронд
		var n := MultiMeshInstance3D.new(); n.multimesh = pat[i % 3].duplicate() if i < 3 else grass[i % 3].multimesh; n.material_override = gmat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.set_meta("pc", true); n.custom_aabb = AABB(Vector3(0, -1, 0), Vector3(CELL, 6, CELL)); add_child(n); grass.append(n)
func thick(k: float, far: float) -> void:
	share = k; reach = far; gmat.set_shader_parameter("far", far); for i in 3: grass[i].multimesh.visible_instance_count = int(per * k)
	spot = Vector2.INF
func step(eye: Vector3, mid: Vector3) -> void:   # mid: камерын харж буй газар
	var c := Vector2(mid.x, mid.z); if F.visible: feet = [Vector4(D.hero.position.x, D.hero.position.y, D.hero.position.z, .26), feet[1]]; gmat.set_shader_parameter("feet", feet)
	var q := (c / CELL).round(); if q == spot: return
	spot = q; var i := 0
	for x in range(-5, 5): for y in range(-5, 5):
		var o := (q + Vector2(x, y)) * CELL; var n := grass[i]; i += 1; n.position = Vector3(o.x, 0, o.y); var l := (o + Vector2(CELL, CELL) / 2).distance_to(Vector2(eye.x, eye.z)); n.visible = l < reach + CELL * .75
