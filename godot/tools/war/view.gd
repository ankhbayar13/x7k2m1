# ---------------------------------------------------------------------------------------------------- the scene
const SUN := "vec3(1.0, 0.8714, 0.6750) * 1.15"   # colour of the sun and of the sky light, as the first version had them
const SKY := "vec3(0.4005, 0.4851, 0.6120) * 0.55"
# colours go to the screen as they are written here (this renderer changes nothing for unshaded things), so light is turned into screen strength
const LIT := "\nuniform vec3 to_sun = vec3(0.0, 1.0, 0.0);\nvec3 sunny(vec3 n, float s) { return SKYC + SUNC * max(dot(n, to_sun), 0.0) * s; }\nvec3 lit(vec3 c, vec3 n, float s) { return c * pow(sunny(n, s), vec3(0.4545)); }\n"
static func lit() -> String: return LIT.replace("SKYC", SKY).replace("SUNC", SUN)
const INNER := Rect2(-220, -160, 440, 320)
var sun_dir := (Basis.from_euler(Vector3(deg_to_rad(-38), deg_to_rad(-38), 0)) * Vector3(0, 0, -1)).normalized()
var grain: Texture2D
var hmap: ImageTexture
var stone_mesh: Mesh
var fire_mesh: Mesh
var casters: Array = []        # still things whose shadow is painted on the ground
var grass_mm: Array = []
var grass_now := 1.0
var grass_k := 1.0             # quality: share of the grass
var far_k := 1.0
var ground_mi: MeshInstance3D
var ground_full: Shader
var castle_parts: Array = []
var torch_at := PackedVector3Array()

func _mat(code: String, more := {}) -> ShaderMaterial:
	var sh := Shader.new(); sh.code = code
	var m := ShaderMaterial.new(); m.shader = sh
	m.set_shader_parameter("to_sun", -sun_dir)
	for k in more: m.set_shader_parameter(k, more[k])
	return m

func _materials() -> void:
	grain = Assets.pic_raw("war/grain", true)
	# heights for the graphics chip: soldiers and their shadows stand on the ground by themselves
	var f := terr.hts.duplicate()
	for i in f.size(): f[i] = maxf(f[i], Terrain.WATER_Y - 0.75)
	var im := Image.create_from_data(terr.nx, terr.nz, false, Image.FORMAT_RF, f.to_byte_array()); im.convert(Image.FORMAT_RH)
	hmap = ImageTexture.create_from_image(im)
	prop_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded;\n" + lit() + "varying vec3 v_col; varying vec3 wp;\nvoid vertex() { v_col = pow(COLOR.rgb, vec3(2.2)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() { vec3 n = normalize(cross(dFdx(wp), dFdy(wp))); if (dot(n, wp - CAMERA_POSITION_WORLD) > 0.0) { n = -n; } ALBEDO = lit(v_col, n, 1.0); }\n")
	grass_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, world_vertex_coords;\n" + lit() + "varying vec3 v_col;\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nvoid vertex() {\n float h = UV.y; vec2 base = VERTEX.xz;\n float gust = sin(TIME * 0.55 - base.x * 0.035 - base.y * 0.012) * 0.5 + 0.5; gust *= gust;\n float flutter = sin(TIME * 2.3 + base.x * 0.9 + base.y * 0.6 + UV.x * 5.0);\n float bend = (0.12 + 0.55 * gust) + flutter * (0.05 + 0.10 * gust);\n float k = h * h * (0.75 + 0.5 * UV.x);\n VERTEX.xz += vec2(0.9524, 0.3048) * bend * k; VERTEX.y -= bend * bend * k * 0.35;\n vec3 c = COLOR.rgb * mix(0.72, 1.22, h) * (0.9 + 0.2 * hash(floor(base * 0.35)));\n c = mix(c, c * vec3(1.08, 1.04, 0.85), gust * h * 0.6);\n v_col = lit(pow(c, vec3(2.2)), vec3(0.0, 1.0, 0.0), 1.0);\n}\nvoid fragment() { ALBEDO = v_col; }\n")
	stone_mesh = Meshes.rock()
	var sm := SphereMesh.new(); sm.radius = 0.45; sm.height = 0.9; sm.radial_segments = 6; sm.rings = 3
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(1.0, 0.55, 0.1); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.material = fm
	fire_mesh = sm

func _env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.72, 0.74, 0.74)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.79, 0.86)
	env.fog_density = 0.0008
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	cam = Camera3D.new(); cam.fov = 40.0; cam.near = 1.0; cam.far = 900.0; add_child(cam)

func _solid(mesh: Mesh, mat: Material, at := Transform3D.IDENTITY, casts := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = mat; mi.transform = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if casts: casters.append(mi)
	return mi

func _ground_node() -> void:
	ground_full = Shader.new()
	ground_full.code = Assets.raw("war/ground.txt").get_string_from_utf8().replace("float dist = length(VERTEX);", "").replace("1.0 - smoothstep(70.0, 230.0, dist)", "1.0")
	var m := _mat("shader_type spatial;\nrender_mode unshaded;\nuniform sampler2D near_t : filter_linear_mipmap_anisotropic, repeat_disable;\nuniform sampler2D wide_t : filter_linear_mipmap, repeat_disable;\nuniform sampler2D grain : filter_linear_mipmap, repeat_enable;\nuniform vec4 inner; uniform vec4 all;\nvarying vec2 p; varying float cd;\nvoid vertex() { p = VERTEX.xz; cd = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }\nvoid fragment() {\n vec2 u = (p - inner.xy) / inner.zw;\n vec2 e = min(u, 1.0 - u); float k = smoothstep(0.0, 0.06, min(e.x, e.y));\n vec3 c = mix(texture(wide_t, (p - all.xy) / all.zw).rgb, texture(near_t, clamp(u, 0.0, 1.0)).rgb, k);\n float g = texture(grain, p * 0.125).r;\n c *= mix(1.0, 0.42 + 1.16 * g, 0.75 * (1.0 - smoothstep(45.0, 170.0, cd)));\n ALBEDO = c * 1.14;\n}\n", { inner = Vector4(INNER.position.x, INNER.position.y, INNER.size.x, INNER.size.y), all = Vector4(-Terrain.HX, -Terrain.HZ, Terrain.HX * 2, Terrain.HZ * 2), grain = grain })
	ground_mi = _solid(terr.ground_mesh(), m)

func _water() -> void:
	water_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded;\n" + "uniform vec3 deep = vec3(0.04, 0.20, 0.36);\nuniform vec3 shallow = vec3(0.10, 0.38, 0.52);\nuniform vec3 skyc = vec3(0.50, 0.68, 0.86);\nuniform float bright = 1.35; uniform vec3 to_sun; uniform sampler2D grain : filter_linear, repeat_enable;\nvarying float flow; varying vec3 wp;\nfloat noise(vec2 p) { return textureLod(grain, p / 64.0, 0.0).g; }\nfloat wave(vec2 p, float t) {\n vec2 q = flow > 0.5 ? vec2(p.x * 1.7, p.y * 0.7 - t * 1.6) : p * 0.8 + vec2(t * 0.12, t * 0.07);\n vec2 q2 = flow > 0.5 ? vec2(p.x * 3.1 + 4.0, p.y * 1.4 - t * 2.3) : p * 1.9 - vec2(t * 0.09, -t * 0.11);\n return noise(q) * 0.65 + noise(q2) * 0.35;\n}\nvoid vertex() { flow = COLOR.r; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n vec2 p = UV; float e = 0.05;\n float h0 = wave(p, TIME), hx = wave(p + vec2(e, 0.0), TIME), hz = wave(p + vec2(0.0, e), TIME);\n float k = flow > 0.5 ? 0.06 : 0.04;\n vec3 n = normalize(vec3(-(hx - h0) / e * k, 1.0, -(hz - h0) / e * k)); vec3 v = normalize(CAMERA_POSITION_WORLD - wp);\n float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);\n vec3 c = mix(deep, shallow, h0 * 0.8); c = mix(c, skyc, clamp(fres * 0.6 + 0.05, 0.0, 0.6));\n if (flow > 0.5) { c += vec3(0.10) * smoothstep(0.7, 0.92, noise(vec2(p.x * 4.0, p.y * 1.1 - TIME * 2.4))); }\n float s = pow(max(dot(n, normalize(v + to_sun)), 0.0), 60.0);\n ALBEDO = c * bright * pow(vec3(0.22, 0.27, 0.34) + vec3(1.15, 1.0, 0.78) * max(dot(n, to_sun), 0.0), vec3(0.4545)) + s * 0.25;\n}\n", { grain = grain })
	_solid(terr.water_mesh(), water_mat)

# many copies of one thing: one job for the graphics chip. Cells far from the camera are skipped as a whole.
func _scatter(mesh: Mesh, xf: Array, casts := true, mat: Material = null) -> MultiMeshInstance3D:
	if xf.is_empty(): return null
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size(): mm.set_instance_transform(i, xf[i])
	var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.material_override = mat if mat else prop_mat
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(q)
	if casts: casters.append(q)
	return q
func _cells(mesh: Mesh, xf: Array, casts: bool, size := 150.0) -> void:
	var C := {}
	for x: Transform3D in xf:
		var c := Vector2i(floori(x.origin.x / size), floori(x.origin.z / size))
		if not C.has(c): C[c] = []
		C[c].append(x)
	for c in C: _scatter(mesh, C[c], casts)
# different still things joined into one body
func _join(L: Array) -> ArrayMesh:  # [mesh, place, team colour]
	var V := PackedVector3Array(); var K := PackedColorArray(); var I := PackedInt32Array()
	for q in L:
		var a: Array = q[0].surface_get_arrays(0)
		var v: PackedVector3Array = q[1] * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var t: Color = q[2]
		var o := V.size()
		V.append_array(v)
		for x in c: K.append(Color(lerpf(t.r, x.r, x.a), lerpf(t.g, x.g, x.a), lerpf(t.b, x.b, x.a)))
		if a[Mesh.ARRAY_INDEX] != null:
			for i in a[Mesh.ARRAY_INDEX]: I.append(o + i)
		else:
			for i in v.size(): I.append(o + i)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_COLOR] = K; arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
func _one(mesh: Mesh, team := Color.WHITE) -> ArrayMesh: return _join([[mesh, Transform3D.IDENTITY, team]])

func _props() -> void:
	var trees := {}
	var pine := [Meshes.pine_v(0), Meshes.pine_v(1), Meshes.pine_v(2)]
	var larch := [Meshes.larch_v(0), Meshes.larch_v(1), Meshes.larch_v(2)]
	var birch := [Meshes.birch_v(0), Meshes.birch_v(1), Meshes.birch_v(2)]
	var fn := FastNoiseLite.new(); fn.frequency = 0.018; fn.seed = 77 + map_idx
	var tries := 0
	var placed := 0
	while tries < 9000 and placed < 950:
		tries += 1
		var p := Vector2(rng.randf_range(-400, 400), rng.randf_range(-300, 300))
		if not _free_spot(p, 18.0): continue
		var h := terr.hv(p)
		var sl := terr.slope(p.x, p.y)
		var dens := (fn.get_noise_2d(p.x, p.y) + 1.0) * 0.5
		var want := smoothstep(0.45, 0.7, dens) * terr.forest
		if terr.bounds.grow(6.0).has_point(p): want *= 0.04
		if h > 3.0 and h < 45.0: want += 0.35 * terr.forest * smoothstep(0.5, 0.75, dens)
		if h > 52.0 or sl > 0.9: want = 0.0
		if rng.randf() > want: continue
		placed += 1
		var xf := _rand_xf(p, 0.8, 1.6)
		var roll := rng.randf()
		var mesh: Mesh = birch[rng.randi() % 3] if h < 12.0 and roll < 0.28 else larch[rng.randi() % 3] if roll < 0.62 else pine[rng.randi() % 3]
		if p.x < -300.0: continue  # behind the camera for the whole battle
		if not trees.has(mesh): trees[mesh] = []
		trees[mesh].append(xf)
	for m in trees: _cells(m, trees[m], true)
	var big := [[], [], [], []]
	tries = 0
	var nbig := 0
	while tries < 4000 and nbig < 260:
		tries += 1
		var p := Vector2(rng.randf_range(-380, 380), rng.randf_range(-280, 280))
		if not _free_spot(p, 20.0): continue
		var inside := terr.bounds.has_point(p)
		if inside and rng.randf() > 0.12: continue
		if terr.slope(p.x, p.y) < 0.12 and not inside and rng.randf() > 0.3: continue
		var s := rng.randf_range(1.2, 3.6) if not inside else rng.randf_range(1.0, 2.0)
		big[rng.randi() % 4].append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * TAU, rng.randf_range(-0.2, 0.2))).scaled(Vector3(s * rng.randf_range(0.9, 1.4), s * rng.randf_range(0.8, 1.1), s * rng.randf_range(0.9, 1.3))), Vector3(p.x, terr.hv(p) - 0.12 * s, p.y)))
		nbig += 1
	for i in 4: _cells(Meshes.boulder_v(i), big[i], true, 300.0)
	var piles := [[], [], []]
	for i in 70:
		var p := Vector2(rng.randf_range(-150, 150), rng.randf_range(-80, 80))
		if _free_spot(p, 20.0) and absf(p.y - _track_z(p.x)) > 5.0: piles[rng.randi() % 3].append(_rand_xf(p, 0.8, 1.6))
	for i in 3: _scatter(Meshes.stones_v(i), piles[i])
	var bushes := []
	for i in 260:
		var p := Vector2(rng.randf_range(-200, 200), rng.randf_range(-130, 130))
		if _free_spot(p, 12.0) and terr.hv(p) < 40.0: bushes.append(_rand_xf(p, 0.7, 1.6))
	_cells(Meshes.bush(), bushes, true, 200.0)
	var fl := []
	for i in 22:
		var c := Vector2(rng.randf_range(-150, 150), rng.randf_range(-85, 85))
		for k in 7:
			var p := c + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4))
			if _free_spot(p, 14.0): fl.append(_rand_xf(p, 1.0, 1.8))
	_scatter(Meshes.flowers(), fl, false)
	var peb := []
	tries = 0
	while tries < 3000 and peb.size() < 200:
		tries += 1
		var p := Vector2(rng.randf_range(-260, 260), rng.randf_range(-200, 200))
		var h := terr.hv(p)
		if h > Terrain.WATER_Y + 0.05 and h < Terrain.WATER_Y + 1.1: peb.append(_rand_xf(p, 0.8, 1.6))
	_scatter(Meshes.pebbles(), peb, false)

func _grass() -> void:
	var gm := [Meshes.tall_grass(0), Meshes.tall_grass(1), Meshes.tall_grass(2)]
	var fn := FastNoiseLite.new(); fn.frequency = 0.03; fn.seed = 501 + map_idx
	var cells := {}
	var n := 0
	var tries := 0
	while tries < 30000 and n < 6000:
		tries += 1
		var p := Vector2(rng.randf_range(-175, 175), rng.randf_range(-115, 115))
		if rng.randf() > smoothstep(0.5, 0.66, (fn.get_noise_2d(p.x, p.y) + 1.0) * 0.5) * 0.97 + 0.01: continue
		if not _free_spot(p, 11.0) or terr.hv(p) > 30.0 or terr.slope(p.x, p.y) > 0.45: continue
		if absf(p.y - _track_z(p.x)) < 4.5 and absf(p.x) < 150.0: continue
		var s := rng.randf_range(1.1, 1.8)
		# neighbours use one of the three shapes: a third of the jobs
		var c := Vector2i(floori(p.x / 60.0), floori(p.y / 60.0))
		if not cells.has(c): cells[c] = []
		cells[c].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.3, s * rng.randf_range(0.8, 1.2), s * 1.3)), Vector3(p.x, terr.hv(p) - 0.05, p.y)))
		n += 1
	for c in cells:
		var q := _scatter(gm[absi(c.x * 7 + c.y) % 3], cells[c], false, grass_mat)
		grass_mm.append(q.multimesh)

func _at(p: Vector2, ry := 0.0, s := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, ry).scaled(Vector3(s, s, s)), Vector3(p.x, terr.hv(p), p.y))
func _camps() -> void:
	var L := []
	var h := PLAYER_HOME
	var ger := Meshes.ger(BLUE)
	L.append([ger, _at(h, PI / 2, 1.45), BLUE])
	chimneys.append(_at(h).origin + Vector3(0, 4.2, 0))
	var spots := [Vector2(-6, -9), Vector2(-7, 8), Vector2(3, -12), Vector2(3, 12), Vector2(-12, 0), Vector2(8, -7), Vector2(8, 7), Vector2(-3, 15), Vector2(-3, -16)]
	for i in spots.size():
		L.append([ger, _at(h + spots[i], PI / 2 + rng.randf_range(-0.3, 0.3), rng.randf_range(0.85, 1.0)), BLUE])
		if i % 3 == 0: chimneys.append(_at(h + spots[i]).origin + Vector3(0, 3, 0))
	L.append([Meshes.tower(BLUE), _at(h + Vector2(14, -17)), BLUE])
	for q in [Vector2(15, -5), Vector2(15, 5), Vector2(-15, -14), Vector2(-15, 12), Vector2(0, 5.5)]: L.append([Meshes.flag(BLUE), _at(h + q, PI / 2), BLUE])
	var post := Meshes.fence_post()
	for i in 34:
		var a := TAU * i / 34.0
		if cos(a) > 0.8: continue
		var p := h + Vector2(cos(a) * 19.0, sin(a) * 21.0)
		var d := h + Vector2(cos(a + TAU / 34) * 19.0, sin(a + TAU / 34) * 21.0) - p
		L.append([post, Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)) * Basis.from_scale(Vector3(1, 1, d.length() / 1.5)), Vector3(p.x, terr.hv(p), p.y)), BLUE])
	if not siege:
		h = ENEMY_HOME
		L.append([Meshes.ger(RED), _at(h, -PI / 2, 1.15), RED])
		chimneys.append(_at(h).origin + Vector3(0, 3.4, 0))
		L.append([Meshes.tower(RED), _at(h + Vector2(-7, -3)), RED])
		L.append([Meshes.flag(RED), _at(h + Vector2(-4.2, 6)), RED])
		for i in 22:
			var a := TAU * i / 22.0
			if cos(a) < -0.85: continue
			var p := h + Vector2(cos(a) * 11.0, sin(a) * 9.0)
			var d := h + Vector2(cos(a + TAU / 22) * 11.0, sin(a + TAU / 22) * 9.0) - p
			L.append([post, Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)) * Basis.from_scale(Vector3(1, 1, d.length() / 1.5)), Vector3(p.x, terr.hv(p), p.y)), RED])
	_solid(_join(L), prop_mat, Transform3D.IDENTITY, true)

func _units() -> void:
	_make_game_units()
	for r: Reg in regs:
		var key := _key(r.side, r.kind)
		init_counts[key] = init_counts.get(key, 0.0) + r.count
	for k in ["inf", "cav", "arch"]:
		if not init_counts.has(_key(PLAYER, k)): init_counts[_key(PLAYER, k)] = 0.0
	init_weight = [_weight(PLAYER), _weight(ENEMY)]
	var box := AABB(Vector3(-300, -5, -300), Vector3(600, 40, 600))
	for q in [["inf", "infantry"], ["arch", "archer"], ["cav", "cavalry"]]:
		var tot := 0
		for r: Reg in regs: if _kd(r.kind) == q[0]: tot += r.figs.size() + 8
		if tot == 0 and q[0] != "cav": continue
		var u := Units.load_kind(q[1], self)
		kinds[q[0]] = u
		mms[q[0]] = []
		for i in 3: mms[q[0]].append(_soldiers(u.bodies[i], NEAR_CAP if i == 0 else maxi(tot, 1), box))
		dead[q[0]] = [_soldiers(u.bodies[2], mini(DEAD_CAP, maxi(tot, 1)), box), 0]
	units_of = { "inf": kinds.get("inf"), "arch": kinds.get("arch"), "cav": kinds.cav, "heavy": kinds.cav }
	var a := MultiMesh.new(); a.transform_format = MultiMesh.TRANSFORM_3D; a.mesh = _one(Meshes.arrow()); a.instance_count = 420; a.visible_instance_count = 0; a.custom_aabb = box
	arrow_mm = a
	arrow_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, skip_vertex_transform;\nuniform highp float u_time;\nvarying vec3 v_col;\nvoid vertex() {\n mat4 M = MODEL_MATRIX;\n vec3 a = vec3(M[0][0], M[1][0], M[2][0]); vec3 b = vec3(M[0][1], M[1][1], M[2][1]); float h = M[0][2];\n float t = (u_time - M[3][0]) / M[3][1];\n vec3 v = VERTEX; if (t < 0.0 || t > 1.0) { v = vec3(0.0); t = 0.0; a.y = -90.0; b.y = -90.0; }\n vec3 p = mix(a, b, t); p.y += h * 4.0 * t * (1.0 - t);\n vec3 f = normalize(b - a + vec3(0.0, h * 4.0 * (1.0 - 2.0 * t), 0.0)); vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), f)); vec3 u = cross(f, r);\n VERTEX = (VIEW_MATRIX * vec4(p + r * v.x + u * v.y + f * v.z, 1.0)).xyz;\n v_col = pow(COLOR.rgb, vec3(2.2)) * 0.95;\n}\nvoid fragment() { ALBEDO = v_col; }\n")
	_mminst(a, arrow_mat)
	fx_mm = MultiMesh.new(); fx_mm.transform_format = MultiMesh.TRANSFORM_3D; var qm := QuadMesh.new(); fx_mm.mesh = qm; fx_mm.instance_count = FX_CAP; fx_mm.visible_instance_count = 0; fx_mm.custom_aabb = box
	fx_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, skip_vertex_transform, depth_draw_never;\nuniform highp float u_time;\nvarying vec4 v_col;\nvoid vertex() {\n mat4 M = MODEL_MATRIX;\n vec3 o = vec3(M[0][0], M[0][1], M[0][2]); vec3 s = vec3(M[1][0], M[1][1], M[1][2]);\n float t = u_time - M[3][0]; float l = M[3][1]; float k = t / l; int c = int(M[2][2] + 0.5);\n float z = 0.0;\n if (k >= 0.0 && k <= 1.0) { z = mix(M[2][0], M[2][1], sqrt(k)); }\n vec3 p = o + s * (1.0 - exp(-2.2 * t)) / 2.2; p.y += M[3][2] * 0.12 * t * t;\n vec3 q = (VIEW_MATRIX * vec4(p, 1.0)).xyz; q.xy += VERTEX.xy * z; VERTEX = q;\n vec4 C = vec4(0.80, 0.69, 0.50, 0.40);\n if (c == 1) { C = vec4(0.72, 0.66, 0.56, 0.60); } if (c == 2) { C = vec4(0.40, 0.38, 0.35, 0.40); } if (c == 3) { C = vec4(0.48, 0.36, 0.23, 0.6); } if (c == 4) { C = vec4(1.0, 0.52, 0.12, 0.8); } if (c == 5) { C = vec4(0.86, 0.86, 0.83, 0.34); }\n C.a *= smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.35, 1.0, k)); v_col = C;\n}\nvoid fragment() { float d = length(UV - 0.5) * 2.0; float a = (1.0 - smoothstep(0.15, 1.0, d)) * v_col.a; ALBEDO = v_col.rgb; ALPHA = a; }\n")
	_mminst(fx_mm, fx_mat)
	cmd_node = _solid(_one(Meshes.flag(BLUE), BLUE), prop_mat); cmd_node.scale = Vector3.ONE * 1.1
	var cn := clampi(int(_num(cfg.get("cat", {}), "n")), 0, 5)
	var base := _one(Meshes.catapult_base(BLUE), BLUE)
	var armm := _one(Meshes.catapult_arm(), BLUE)
	for i in cn:
		var p := Vector2(-98, -50 + i * 10)
		var b := _solid(base, prop_mat, _at(p, PI / 2, 1.4))
		var arm := MeshInstance3D.new(); arm.mesh = armm; arm.material_override = prop_mat; arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm.position = Vector3(0, 1.95, -0.12); arm.rotation.x = 2.4; b.add_child(arm)
		catapults.append({ "pos": p, "node": b, "arm": arm, "cd": 1.2 + i * CAT_CD / float(cn), "swing": 0.0, "hp": cat_hp, "max": cat_hp })
	var tm := TorusMesh.new(); tm.inner_radius = 0.965; tm.outer_radius = 1.0; tm.rings = 32; tm.ring_segments = 4
	var rmat := StandardMaterial3D.new(); rmat.albedo_color = Color(1.0, 0.85, 0.3); rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 12:
		var ring := _solid(tm, rmat); ring.visible = false; rings.append(ring)
	var t2 := TorusMesh.new(); t2.inner_radius = 0.87; t2.outer_radius = 1.0; t2.rings = 24; t2.ring_segments = 4
	var m2 := rmat.duplicate(); m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_m = _solid(t2, m2); ring_m.visible = false

func _mminst(mm: MultiMesh, mat: Material) -> void:
	var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.material_override = mat; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.custom_aabb = mm.custom_aabb; q.ignore_occlusion_culling = true; add_child(q)
func _soldiers(mesh: ArrayMesh, cap: int, box: AABB) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = cap; mm.visible_instance_count = 0; mm.custom_aabb = box
	_mminst(mm, null); return mm

func _hero() -> void:
	var u: Units = kinds.cav
	hero_mats = u.mats.map(func(m): return m.duplicate())
	var mesh: ArrayMesh = u.bodies[0].duplicate()
	for i in 2: mesh.surface_set_material(i, hero_mats[i])
	hero_mm = _soldiers(mesh, 1, AABB(Vector3(-300, -5, -300), Vector3(600, 40, 600))); hero_mm.visible_instance_count = 1
	hero_reg = Reg.new(); hero_reg.side = PLAYER; hero_reg.kind = "cav"; hero_reg.count = 10.0
	var lead := _hero_lead()
	if lead != null: hero_pos = lead.pos + Vector2(-4.0, -lead.radius() - 2.0).rotated(lead.facing)
	hero_pos = terr.clamp_pos(hero_pos); hero_reg.pos = hero_pos; hero_now = Vector3(hero_pos.x, 0, hero_pos.y)
	hero_max = maxf(_hp_sum(PLAYER) * 0.06, 1.0); hero_hp = hero_max
	for r: Reg in regs: _fill(r)
	_upload()

# ---------------------------------------------------------------------------------------------------- the castle
func _castle() -> void:
	var c := ENEMY_HOME
	var hh := castle_h
	var ln := hh * 2.0 / 3.0
	var gy := terr.hv(c)
	# the same stone look, but its spots and stains are read from a picture instead of being worked out again and again,
	# and the sun's shadow comes from a picture made once
	var code: String = Castle.STONE_SHADER
	code = code.replace("render_mode cull_disabled;", "render_mode cull_disabled, unshaded;\nuniform sampler2D grain : filter_linear, repeat_enable;\nuniform highp sampler2D sun_t : filter_nearest, repeat_disable;\nuniform mat4 sun_m;\nuniform vec3 torch[8]; uniform int ntorch = 0; uniform float glow = 1.0;" + lit())
	var i0 := code.find("float noise(vec2 p) {"); var i1 := code.find("void vertex()")
	code = code.substr(0, i0) + "float noise(vec2 p) { return textureLod(grain, p / 64.0, 0.0).g; }\nfloat sun_at(vec3 w) {\n vec3 q = (sun_m * vec4(w, 1.0)).xyz; if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) { return 1.0; }\n float s = 0.0; vec2 g = q.xy * 1024.0 - 0.5; vec2 f = fract(g); ivec2 b = ivec2(floor(g)); vec4 r;\n for (int i = 0; i < 4; i++) { vec2 e = texelFetch(sun_t, clamp(b + ivec2(i & 1, i >> 1), ivec2(0), ivec2(1023)), 0).rg; e = clamp((e - 0.3) / 0.6, 0.0, 1.0); float d = (floor(e.x * 127.0 + 0.5) * 128.0 + floor(e.y * 127.0 + 0.5)) / 16383.0; r[i] = q.z - 0.0035 > d ? 0.0 : 1.0; }\n return mix(mix(r.x, r.y, f.x), mix(r.z, r.w, f.x), f.y);\n}\n" + code.substr(i1)
	code = code.replace("	ALBEDO = col;\n	ROUGHNESS = rough;", "	vec3 L = sunny(wn, sun_at(wp + wn * 0.12) * 0.86 + 0.14);\n	if (dist < 120.0) { for (int i = 0; i < 8; i++) { if (i >= ntorch) { break; } vec3 d = torch[i] - wp; float q = dot(d, d) / 56.0; if (q < 1.0) { L += vec3(1.0, 0.34, 0.066) * 1.8 * glow * (1.0 - q) * (1.0 - q) * max(dot(normalize(d), wn) * 0.6 + 0.4, 0.0); } } }\n	ALBEDO = col * pow(L, vec3(0.4545));")
	castle_mat = _mat(code, { team = RED, grain = grain })
	door_mat = castle_mat.duplicate()
	var flames := []
	var flags := []
	var sides := [Vector2(-1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(1, 0)]
	for si in 4:
		var n: Vector2 = sides[si]
		var t := Vector2(0, 1) if n.x != 0.0 else Vector2(1, 0)
		for i in 3:
			var mid := c + n * hh + t * (-hh + (i + 0.5) * ln)
			var gate := si == 0 and i == 1
			var at := Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, terr.hv(mid) - 0.1, mid.y))
			var root: Node3D
			var leaves := []
			if gate:
				root = Node3D.new(); add_child(root); root.transform = at
				_stone(Castle.gatehouse(6.0, wall_h, 3.0), at)
				var piece := (ln - 13.6) * 0.5
				for sgn in [-1.0, 1.0]:
					var o := Vector3(sgn * (6.8 + piece * 0.5), 0, 0)
					_stone(Castle.wall_seg(piece + 0.1, wall_h, 3.0), at * Transform3D(Basis.IDENTITY, o))
					for q: Vector3 in Castle.wall_torches(piece + 0.1, wall_h, 3.0): flames.append(at * (o + q))
				for q: Vector3 in Castle.gate_torches(6.0, wall_h, 3.0): flames.append(at * q); torch_at.append(at * q)
				for sgn in [-1.0, 1.0]: flags.append(at * Vector3(sgn * 4.9, wall_h + 9.0, 0.4))
				for k in 2:
					var leaf := Node3D.new(); root.add_child(leaf); leaf.position = Vector3(-3.0 if k == 0 else 3.0, 0, 0.6)
					var lm := MeshInstance3D.new(); lm.mesh = Castle.gate_leaf(3.0, wall_h - 0.3, k == 1); lm.material_override = door_mat; lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; leaf.add_child(lm)
					leaves.append(leaf)
			else:
				_stone(Castle.wall_seg(ln + 0.05, wall_h, 3.0), at)
				if (si + i) % 2 == 0:
					for q: Vector3 in Castle.wall_torches(ln + 0.05, wall_h, 3.0): flames.append(at * q)
			walls.append({ "mid": mid, "n": n, "t": t, "a": mid - t * ln * 0.5, "b": mid + t * ln * 0.5, "hp": 1.0, "max": 1.0, "gate": gate, "node": root, "leaves": leaves, "broken": false })
	var pts := [c + Vector2(-hh, -hh), c + Vector2(-hh, hh), c + Vector2(hh, -hh), c + Vector2(hh, hh)]
	if siege_lv >= 3: pts.append_array([c + Vector2(0, -hh), c + Vector2(0, hh), c + Vector2(hh, 0)])
	if siege_lv >= 5: pts.append_array([c + Vector2(-hh, -hh / 3.0), c + Vector2(-hh, hh / 3.0)])
	var th := wall_h + 3.5
	var tmesh := Castle.round_tower(th, 3.2)
	for p in pts:
		var at := Transform3D(Basis(Vector3.UP, atan2((p - c).x, (p - c).y)), Vector3(p.x, terr.hv(p) - 0.1, p.y))
		_stone(tmesh, at)
		flags.append(at * Vector3(0.05, th + 7.4, 0))
		for q: Vector3 in Castle.tower_torches(th, 3.2): flames.append(at * q)
	var pal := Transform3D(Basis.IDENTITY, Vector3(c.x + 4.0, gy, c.y))
	_stone(Castle.palace(siege_lv), pal)
	for q: Vector3 in Castle.palace_flags(siege_lv): flags.append(pal * q)
	for q: Vector3 in Castle.palace_lanterns(siege_lv): flames.append(pal * q); if torch_at.size() < 8: torch_at.append(pal * q)
	var home := Transform3D(Basis.IDENTITY, Vector3(c.x, gy, c.y))
	var tn: Array = Castle.town(hh, siege_lv)
	_stone(tn[0], home)
	_stone(Castle.clutter(hh, siege_lv), home).visibility_range_end = 120.0
	for k in mini(tn[1].size(), 3): chimneys.append(home * tn[1][k])
	var mo: Array = Castle.moat(hh + MOAT_IN, hh + MOAT_OUT, BRIDGE_HW)
	_solid(mo[0], castle_mat, home)
	var wm: ShaderMaterial = water_mat.duplicate()
	wm.set_shader_parameter("deep", Vector3(0.05, 0.1, 0.09)); wm.set_shader_parameter("shallow", Vector3(0.12, 0.2, 0.15)); wm.set_shader_parameter("skyc", Vector3(0.36, 0.46, 0.5))
	_solid(mo[1], wm, home)
	_stone(Castle.bridge(hh + MOAT_IN, hh + MOAT_OUT, BRIDGE_HW, 0.75), home)
	terr.deck_rect = Rect2(c.x - hh - MOAT_OUT - 1.4, c.y - BRIDGE_HW, MOAT_OUT - MOAT_IN + 2.8, BRIDGE_HW * 2.0)
	terr.deck_y = gy + 0.73
	_scatter(Castle.flag_cloth(), flags.map(func(p): return Transform3D(Basis(Vector3.UP, -0.5).scaled(Vector3.ONE * 1.3), p)), false, _mat(Castle.FLAG_SHADER.replace("render_mode cull_disabled;", "render_mode cull_disabled, unshaded;").replace("* shade;", "* shade * 0.95;"), { team = RED }))
	_scatter(Castle.flame(), flames.map(func(p): return Transform3D(Basis.IDENTITY, p)), false, _mat(Castle.FLAME_SHADER))
	for m in [castle_mat, door_mat]: m.set_shader_parameter("torch", torch_at); m.set_shader_parameter("ntorch", torch_at.size())
	for q in [[Castle.chunk(), Color(0.55, 0.51, 0.44)], [Castle.plank(1.6), Color(0.40, 0.26, 0.14)]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q[0]; mm.instance_count = 48; mm.visible_instance_count = 0; mm.custom_aabb = AABB(Vector3(-300, -5, -300), Vector3(600, 60, 600))
		var bm := _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, skip_vertex_transform;\n" + lit() + "uniform vec3 tone; uniform highp float u_time; varying vec3 wp;\nvoid vertex() {\n mat4 M = MODEL_MATRIX; vec3 o = vec3(M[0][0], M[0][1], M[0][2]); vec3 s = vec3(M[1][0], M[1][1], M[1][2]);\n float t = u_time - M[3][0]; float q = clamp(t, 0.0, M[3][1]); vec2 r = vec2(M[2][0], M[2][1]) * q + M[2][2];\n vec3 v = VERTEX; if (t > 12.0) { v = vec3(0.0); }\n v.yz = mat2(vec2(cos(r.x), sin(r.x)), vec2(-sin(r.x), cos(r.x))) * v.yz; v.xz = mat2(vec2(cos(r.y), sin(r.y)), vec2(-sin(r.y), cos(r.y))) * v.xz;\n wp = o + s * q - vec3(0.0, 7.0 * q * q + max(t - 10.0, 0.0) * 0.25, 0.0) + v; VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;\n}\nvoid fragment() { vec3 n = normalize(cross(dFdx(wp), dFdy(wp))); if (dot(n, wp - CAMERA_POSITION_WORLD) > 0.0) { n = -n; } ALBEDO = lit(pow(tone, vec3(2.2)), n, 1.0); }\n", { tone = Vector3(q[1].r, q[1].g, q[1].b) })
		_mminst(mm, bm); bits.append([mm, 0]); bit_mats.append(bm)
	# the ram
	var rn := _solid(_one(Meshes.ram(BLUE), BLUE), prop_mat); rn.scale = Vector3.ONE * 1.2
	var lg := MeshInstance3D.new(); lg.mesh = _one(Meshes.ram_log(), BLUE); lg.material_override = prop_mat; lg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; rn.add_child(lg); lg.position = Vector3(0, 1.9, -0.6)
	var rp := Vector2(-94, c.y + 22)
	ram = { "pos": rp, "node": rn, "log": lg, "hp": 1.0, "cd": 1.0, "alive": true, "mode": "auto", "tgt": rp }
	rn.position = Vector3(rp.x, terr.hv(rp), rp.y); rn.rotation.y = PI / 2.0

func _stone(mesh: Mesh, at: Transform3D) -> MeshInstance3D:
	var mi := _solid(mesh, castle_mat, at, true); castle_parts.append(mi); return mi

# ---------------------------------------------------------------------------------------------------- painted once
# Two pictures of the ground from straight above, with the sun and the shadows of everything that stands still.
# For a siege also the distance from the sun, so that the castle throws shadows on itself.
var ovens: Array = []
func bake_start() -> void:
	RenderingServer.directional_shadow_atlas_set_size(4096, true)
	_oven(Vector2i(2048, 1490), INNER)
	_oven(Vector2i(1024, 757), Rect2(-Terrain.HX, -Terrain.HZ, Terrain.HX * 2, Terrain.HZ * 2))
	if siege:
		var v := _viewport(Vector2i(1024, 1024))
		var c := Vector3(ENEMY_HOME.x, terr.hv(ENEMY_HOME) + 6.0, ENEMY_HOME.y)
		var cm := Camera3D.new(); cm.projection = Camera3D.PROJECTION_ORTHOGONAL; cm.size = 92.0; cm.near = 1.0; cm.far = 161.0; v.add_child(cm)
		cm.look_at_from_position(c - sun_dir * 80.0, c, Vector3.UP); cm.current = true
		var dm := _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, fog_disabled;\nvarying float d;\nvoid vertex() { d = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z; }\nvoid fragment() { float q = floor(clamp((d - 1.0) / 160.0, 0.0, 1.0) * 16383.0); vec2 e = vec2(floor(q / 128.0), mod(q, 128.0)) / 127.0 * 0.6 + 0.3; ALBEDO = vec3(e, 0.0); }\n")
		for q: MeshInstance3D in castle_parts:
			var m := MeshInstance3D.new(); m.mesh = q.mesh; m.transform = q.transform; m.material_override = dm; v.add_child(m)
		var bg := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.9, 0.9, 0); bg.environment = e; v.add_child(bg)
		# world -> picture (x, y down, depth)
		var P := Projection(Vector4(1 / 92.0, 0, 0, 0), Vector4(0, -1 / 92.0, 0, 0), Vector4(0, 0, -1 / 160.0, 0), Vector4(0.5, 0.5, -1 / 160.0, 1)) * Projection(cm.transform.affine_inverse())
		for m in [castle_mat, door_mat]: m.set_shader_parameter("sun_m", P)

func _viewport(s: Vector2i) -> SubViewport:
	var v := SubViewport.new(); v.own_world_3d = true; v.size = s; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.positional_shadow_atlas_size = 0
	add_child(v); ovens.append(v); return v
func _oven(s: Vector2i, r: Rect2) -> void:
	var v := _viewport(s)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = r.size.y; c.near = 1.0; c.far = 330.0; v.add_child(c)
	c.position = Vector3(r.get_center().x, 200, r.get_center().y); c.rotation.x = -PI / 2; c.current = true
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(deg_to_rad(-38), deg_to_rad(-38), 0); sun.light_color = Color(1.0, 0.94, 0.84); sun.light_energy = 1.15; sun.shadow_enabled = true; sun.shadow_opacity = 0.82
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 330.0; v.add_child(sun)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.66, 0.72, 0.8); e.ambient_light_energy = 0.55; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new(); we.environment = e; v.add_child(we)
	var g := MeshInstance3D.new(); g.mesh = ground_mi.mesh; var m := ShaderMaterial.new(); m.shader = ground_full
	m.set_shader_parameter("water_y", Terrain.WATER_Y); m.set_shader_parameter("home_a", PLAYER_HOME); m.set_shader_parameter("home_b", ENEMY_HOME); g.material_override = m; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; v.add_child(g)
	for q: GeometryInstance3D in casters:
		var d: GeometryInstance3D = q.duplicate(); d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; d.material_override = null; v.add_child(d)

func bake_end() -> void:
	var names := ["near_t", "wide_t"]
	for i in ovens.size():
		var im: Image = ovens[i].get_texture().get_image()
		if i < 2:
			im.convert(Image.FORMAT_RGB8); im.generate_mipmaps()
			(ground_mi.material_override as ShaderMaterial).set_shader_parameter(names[i], ImageTexture.create_from_image(im))
		else:
			if OS.has_environment("SUNPNG"): im.save_png("/tmp/god/out/sun.png")
			im.convert(Image.FORMAT_RG8)
			for m in [castle_mat, door_mat]: m.set_shader_parameter("sun_t", ImageTexture.create_from_image(im))
		ovens[i].queue_free()
	ovens.clear(); casters.clear(); castle_parts.clear(); ground_full = null
	RenderingServer.directional_shadow_atlas_set_size(256, true)
