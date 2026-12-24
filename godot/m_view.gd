extends Node3D
# The world: a flat picture of the land with living water, 3D towns of 75 countries, clans and robber camps, trees round the camera, marches.
# Everything heavy was worked out beforehand (tools/war/w3): light and shadows sit in the colours, unseen sides are cut off. North is always up.
const X0 := -9600.0; const Z0 := -2000.0; const LX := 15000.0; const LZ := 8800.0; const T := 360.0; const FAR := 3400.0; const NEAR := 130.0
const PITCH := 58.0 * PI / 180; const TAN := 0.76772
var host; var J := {}; var cam := Camera3D.new(); var at := Vector2(1600, 2700); var dist := 1000.0; var vel := Vector2.ZERO; var fly := {}; var ready_ := false; var held := false
var ground_mat: ShaderMaterial; var tree_mats := []; var city_sh: Shader; var meshes := []; var nodes := []; var ents := []; var clans := []; var E := {}; var t := 0.0
var tb := PackedByteArray(); var tiles := {}; var jobs := []; var tree_mesh := []; var trees := Node3D.new(); var roads: MeshInstance3D; var zone_mat: ShaderMaterial; var ring := MeshInstance3D.new(); var steps := []; var own_vp: SubViewport; var ids: ImageTexture; var idim: Image
var mar := {}; var rider: ArrayMesh; var reach := Rect2()

static func img(k: String) -> Image: var i := Image.new(); i.load_webp_from_buffer(Assets.raw(k)); return i
static func mat(code: String) -> ShaderMaterial: var s := Shader.new(); s.code = "shader_type spatial;\n" + code; var m := ShaderMaterial.new(); m.shader = s; return m
func start() -> void:
	add_child(cam); cam.fov = 42; cam.far = 14000; cam.near = 20
	steps = [_s_data, _s_ground, _s_ground2, _s_mesh, _s_shadow, _s_towns, _s_flags, _s_trees, _s_last]
func step() -> bool:  # one part of the building work; true when all is there
	if steps.is_empty(): return true
	if steps[0].call() != false: steps.pop_front()
	return steps.is_empty()

func _s_data() -> void:
	J = JSON.parse_string(Assets.raw("map/map.json").get_string_from_utf8()); ents = J.ents; clans = J.clans; tb = Assets.raw("map/trees.bin"); reach = Rect2(ents[0].x, ents[0].y, 0, 0)
	for e in ents: E[e.id] = e; reach = reach.expand(Vector2(e.x, e.y))
	reach = reach.grow(90)
func _s_ground() -> void:
	var I := img("map/land.webp"); I.generate_mipmaps(); var tr := img("map/terr.webp"); tr.generate_mipmaps(); idim = img("map/ids.webp"); idim.convert(Image.FORMAT_R8); ids = ImageTexture.create_from_image(idim)
	ground_mat = mat("""render_mode unshaded, cull_disabled;
uniform sampler2D land : filter_linear_mipmap_anisotropic, repeat_disable; uniform sampler2D mask : filter_linear, repeat_disable; uniform sampler2D terr : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D noise : filter_linear_mipmap, repeat_enable; uniform sampler2D own : filter_linear, repeat_disable; uniform float camd = 1000.0; uniform highp float tm;
varying highp vec2 P;
void vertex() { P = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	highp vec2 uv = (P - vec2(-9600.0, -2000.0)) / vec2(15000.0, 8800.0); float dd = length(VERTEX);
	vec3 m = texture(mask, uv).rgb; vec3 n = texture(noise, P * 0.0105).rgb; vec3 n2 = texture(noise, P * 0.0019).rgb; float near = 1.0 - smoothstep(260.0, 1500.0, dd); float far = smoothstep(500.0, 2600.0, dd);
	float sd = (m.r * 255.0 - 128.0) / 8.0 + (n.g - 0.5) * 0.35 * near + (n2.g - 0.5) * 0.5 * (1.0 - far); float px = max(fwidth(sd), 0.02);
	vec3 c = texture(land, uv).rgb;
	c *= 1.0 + (n.r - 0.5) * mix(0.35, 0.9, m.g) * near + (n.g - 0.5) * 0.3 * near + (n2.g - 0.5) * mix(0.14, 0.3, m.g); if (dd < 520.0) { c *= 1.0 + (texture(noise, P * 0.047).r - 0.5) * 0.55 * (1.0 - smoothstep(180.0, 520.0, dd)); } float gl = dot(c, vec3(0.3, 0.55, 0.15)); c = mix(vec3(gl), c, 0.86) * vec3(1.03, 1.0, 0.97);
	vec4 tr = texture(terr, uv); float ed = smoothstep(0.36, 0.60, tr.a); c = mix(c, tr.rgb, step(0.02, tr.a) * (0.02 + 0.15 * far) * (1.0 - ed)); c = mix(c, mix(tr.rgb, vec3(1.0, 0.93, 0.75), 0.35), ed * (0.4 + 0.4 * far));
	float om = texture(own, uv).r; c = mix(c, vec3(1.0, 0.82, 0.38), smoothstep(0.42, 0.58, om) * (0.2 + 0.2 * far)); c = mix(c, vec3(1.0, 0.88, 0.45), 1.0 - smoothstep(0.0, 0.1 + 0.2 * far, abs(om - 0.5)));
	float wt = -sd; if (wt > -0.3) {
		float a1 = texture(noise, P * 0.0037 + vec2(tm * 0.004, tm * 0.0026)).b; float a2 = texture(noise, P * 0.0061 - vec2(tm * 0.0033, tm * 0.0052)).b; float a3 = texture(noise, P * 0.019 + vec2(-tm * 0.012, tm * 0.009)).b;
		vec3 w = mix(vec3(0.33, 0.74, 0.76), vec3(0.17, 0.52, 0.68), smoothstep(0.0, 2.6, wt)); w = mix(w, vec3(0.085, 0.33, 0.52), smoothstep(2.0, 11.0, wt)); w = mix(w, vec3(0.06, 0.24, 0.42), m.b * 0.8);
		float cr = a1 + a2 - 1.0; w *= 1.0 + cr * 0.42 + (a3 - 0.5) * 0.4 * near; w += vec3(0.75, 0.85, 0.85) * smoothstep(0.27, 0.42, cr + (a3 - 0.5) * 0.35) * 0.28 * smoothstep(3.0, 8.0, wt);
		float b = fract(wt * 0.85 + tm * 0.09 + n2.g * 1.4); float fo = smoothstep(0.80, 0.97, b) * (1.0 - smoothstep(0.98, 1.0, b)) * (1.0 - smoothstep(0.3, 1.7, wt)) * smoothstep(0.3, 0.6, a3) * (1.0 - far); fo = max(fo, (1.0 - smoothstep(0.0, 0.16, wt)) * 0.65 * (1.0 - far * 0.6));
		w = mix(w, vec3(0.93, 0.97, 0.97), fo); c = mix(c, w, smoothstep(-px, px, wt)); }
	ALBEDO = mix(c, vec3(0.72, 0.82, 0.88), smoothstep(1.15, 2.3, dd / camd) * 0.38);
}""")
	ground_mat.set_shader_parameter("land", ImageTexture.create_from_image(I)); ground_mat.set_shader_parameter("terr", ImageTexture.create_from_image(tr))
func _s_ground2() -> void:
	var k := img("map/mask.webp"); ground_mat.set_shader_parameter("mask", ImageTexture.create_from_image(k)); var n := img("map/noise.webp"); n.generate_mipmaps(); ground_mat.set_shader_parameter("noise", ImageTexture.create_from_image(n))
	var p := PlaneMesh.new(); p.size = Vector2(45000, 38000); var g := MeshInstance3D.new(); g.mesh = p; g.material_override = ground_mat; g.position = Vector3(X0 + LX / 2, 0, Z0 + LZ / 2); add_child(g)
	own_vp = SubViewport.new(); own_vp.size = Vector2i(1024, 601); own_vp.disable_3d = true; own_vp.render_target_update_mode = SubViewport.UPDATE_ONCE; var r := ColorRect.new(); r.size = Vector2(1024, 601)
	var s := Shader.new(); s.code = "shader_type canvas_item; uniform sampler2D ids : filter_nearest; uniform sampler2D won : filter_nearest; void fragment() { float i = floor(texture(ids, UV).r * 255.0 + 0.5); float o = i > 0.5 ? texture(won, vec2((i + 0.5) / 256.0, 0.5)).r : 0.0; COLOR = vec4(o, o, o, 1.0); }"
	var m := ShaderMaterial.new(); m.shader = s; r.material = m; m.set_shader_parameter("ids", ids); own_vp.add_child(r); add_child(own_vp); ground_mat.set_shader_parameter("own", own_vp.get_texture()); own_show()
func own_show() -> void:  # conquered countries in gold
	var i := Image.create(256, 1, false, Image.FORMAT_R8); for e in ents: if e.t == "kingdom" and WG.own.has(e.id) and e.k >= 0 and e.k < 255: i.set_pixel(int(e.k) + 1, 0, Color.WHITE)
	own_vp.get_child(0).material.set_shader_parameter("won", ImageTexture.create_from_image(i)); own_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
var raw := []
func _s_mesh() -> bool:  # ready surfaces straight to the graphics chip, some at a time
	if raw.is_empty():
		var b := Assets.raw("map/meshes.gz"); raw = bytes_to_var(b.slice(4).decompress(b.decode_u32(0), FileAccess.COMPRESSION_GZIP)); return false
	for i in 12:
		if meshes.size() == raw.size(): raw = []; return true
		var m := ArrayMesh.new(); m.set("_surfaces", raw[meshes.size()]); meshes.append(m)
	return false
var shade: ImageTexture
func _s_shadow() -> void:
	var i := img("map/shadow.webp"); i.convert(Image.FORMAT_R8); i.generate_mipmaps(); shade = ImageTexture.create_from_image(i)
	city_sh = mat("""render_mode unshaded;
uniform sampler2D shade : filter_linear_mipmap, repeat_disable; uniform vec4 cell; uniform vec3 tint = vec3(1.0); varying vec2 lp; varying float lowf;
void vertex() { float g = clamp(CAMERA_POSITION_WORLD.y / 760.0, 1.0, 1.75); lp = (clamp(VERTEX.xz / cell.z, -0.99, 0.99) * 0.5 + 0.5 + cell.xy) / vec2(%d.0, %d.0); lowf = step(0.9, COLOR.a); COLOR.rgb *= (COLOR.a < 0.05 ? tint : vec3(1.0)) * 1.14; VERTEX *= g; }
void fragment() { float s = lowf > 0.5 ? texture(shade, lp).r : 0.0; ALBEDO = COLOR.rgb * (1.0 - 0.5 * s); }""" % [int(J.cols), int(J.rows)]).shader
	# one flat dark picture under every town
	var P := []; for e in ents: if e.m >= 0: P.append([int(e.m), e.x, e.y])
	for c in clans: P.append([int(J.clan_m), c.x, c.y])
	var q := PlaneMesh.new(); q.size = Vector2(2, 2); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = P.size()
	for k in P.size(): var h: float = J.models[P[k][0]].hs; mm.set_instance_transform(k, Transform3D(Basis.from_scale(Vector3(h, 1, h)), Vector3(P[k][1], 0.05, P[k][2]))); mm.set_instance_custom_data(k, Color(P[k][0] % int(J.cols), P[k][0] / int(J.cols), 0, 0))
	var m := mat("""render_mode unshaded, blend_mix, depth_draw_never; uniform sampler2D shade : filter_linear_mipmap, repeat_disable; varying vec2 lp;
void vertex() { float g = clamp(CAMERA_POSITION_WORLD.y / 760.0, 1.0, 1.75); VERTEX.xz *= g; lp = (clamp(UV, 0.005, 0.995) + INSTANCE_CUSTOM.xy) / vec2(%d.0, %d.0); }
void fragment() { ALBEDO = vec3(0.03, 0.07, 0.03); ALPHA = texture(shade, lp).r * 0.5; }""" % [int(J.cols), int(J.rows)]); m.set_shader_parameter("shade", shade)
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = m; n.custom_aabb = AABB(Vector3(X0, -1, Z0), Vector3(LX, 2, LZ)); add_child(n)
func town(i: int, x: float, y: float, far := 0.0, tint := Color.WHITE) -> MeshInstance3D:
	var m := ShaderMaterial.new(); m.shader = city_sh; m.set_shader_parameter("shade", shade); m.set_shader_parameter("cell", Vector4(i % int(J.cols), i / int(J.cols), J.models[i].hs, 0)); m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	var n := MeshInstance3D.new(); n.mesh = meshes[i]; n.material_override = m; n.position = Vector3(x, 0.08, y); n.extra_cull_margin = J.models[i].r * 1.4; if far > 0: n.visibility_range_end = far
	add_child(n); return n
func _s_towns() -> void:
	for e in ents: if e.m >= 0: town(int(e.m), e.x, e.y, 3300.0 if e.t == "camp" else 0.0)
	for c in clans: town(int(J.clan_m), c.x, c.y, 0.0, Color(c.c))
	roads = MeshInstance3D.new(); roads.mesh = meshes[J.models.size() - 1]; roads.material_override = mat("render_mode unshaded, blend_mix, depth_draw_never;\nvoid fragment() { ALBEDO = vec3(0.70, 0.56, 0.36); ALPHA = 0.7; }"); add_child(roads)
	# clan land: a coloured ring
	var q := PlaneMesh.new(); q.size = Vector2(500, 500); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = q; mm.instance_count = clans.size()
	for k in clans.size(): mm.set_instance_transform(k, Transform3D(Basis(), Vector3(clans[k].x, 0.1, clans[k].y))); mm.set_instance_color(k, Color(clans[k].c))
	zone_mat = mat("render_mode unshaded, blend_mix, depth_draw_never; uniform float k = 0.8;\nvoid fragment() { float r = length(UV - 0.5) * 500.0; float a = r < 230.0 ? 0.10 + 0.22 * smoothstep(205.0, 230.0, r) : 1.0 - smoothstep(239.0, 243.0, r); ALBEDO = COLOR.rgb; ALPHA = a * k; }")
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = zone_mat; n.custom_aabb = AABB(Vector3(X0, -1, Z0), Vector3(LX, 2, LZ)); add_child(n)
func _s_flags() -> void:
	var F: Array = J.flags; var q := PlaneMesh.new(); q.size = Vector2(1, 1); q.orientation = PlaneMesh.FACE_Z; q.center_offset = Vector3(0.5, 0, 0); q.subdivide_width = 5; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = F.size()
	for i in F.size(): var s: float = F[i][3]; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, 0.35 + sin(i * 3.1) * 0.3) * Basis.from_scale(Vector3(s, s * 0.62, s)), Vector3(F[i][0], F[i][1] - 3.3, F[i][2]))); mm.set_instance_custom_data(i, Color(F[i][4], fmod(i * 1.7, 6.28), F[i][5], F[i][6]))
	var fi := img("map/flags.webp"); fi.generate_mipmaps(); var m := mat("""render_mode unshaded, cull_disabled, world_vertex_coords; uniform sampler2D pic : filter_linear_mipmap; varying vec2 uv; varying float sh;
void vertex() { float x = UV.x; float ph = TIME * 5.0 + INSTANCE_CUSTOM.y; float w = sin(x * 5.5 - ph); VERTEX = (inverse(MODEL_MATRIX) * vec4(VERTEX, 1.0)).xyz; VERTEX.z += w * 0.12 * x; VERTEX.y -= x * x * 0.06; float g = clamp(CAMERA_POSITION_WORLD.y / 760.0, 1.0, 1.75); vec3 o = MODEL_MATRIX[3].xyz; vec3 wv = mat3(MODEL_MATRIX) * VERTEX * g + vec3(o.x + INSTANCE_CUSTOM.z * (g - 1.0), o.y * g, o.z + INSTANCE_CUSTOM.w * (g - 1.0)); VERTEX = wv; float cl = floor(INSTANCE_CUSTOM.x + 0.5); sh = 0.92 + 0.16 * cos(x * 5.5 - ph) * x; uv = (clamp(UV, 0.02, 0.98) + vec2(mod(cl, 8.0), floor(cl / 8.0))) / vec2(8.0, %d.0); }
void fragment() { ALBEDO = texture(pic, uv).rgb * sh; }""" % int(J.frows)); m.set_shader_parameter("pic", ImageTexture.create_from_image(fi))
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = m; n.custom_aabb = AABB(Vector3(X0, 0, Z0), Vector3(LX, 60, LZ)); add_child(n)

# ---- trees: a square of land at a time, made while the camera is on its way there
static func _solid(P: Array) -> ArrayMesh:  # [[points around the foot, radius, y0, y1, top radius, colour], ..], only what the camera can see, light from the left front
	var V := PackedVector3Array(); var C := PackedColorArray(); var S := Vector3(-0.439, 0.643, 0.627)
	for p in P:
		var n: int = p[0]
		for i in n:
			var a := TAU * (i + 0.5) / n; var b := TAU * (i + 1.5) / n; var A := Vector3(cos(a) * p[1], p[2], sin(a) * p[1]); var B := Vector3(cos(b) * p[1], p[2], sin(b) * p[1]); var D := Vector3(cos(a) * p[4], p[3], sin(a) * p[4]); var F := Vector3(cos(b) * p[4], p[3], sin(b) * p[4])
			var nn := (D - A).cross(B - A).normalized(); if nn.dot(Vector3(0, 0.6, 0.8)) < -0.35: continue
			var L := 0.62 + 0.62 * maxf(0, nn.dot(S)); var lo: Color = p[5] * (L * 0.82); var hi: Color = p[5] * (L * 1.08)
			for q in ([A, D, B] if p[4] == 0 else [A, D, B, B, D, F]): V.append(q); C.append(lo if q.y == p[2] else hi)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_COLOR] = C; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
func _s_trees() -> void:
	tree_mesh = [_solid([[4, 0.4, 0, 1.8, 0.3, Color("6b5038")], [6, 2.1, 1.4, 5.0, 0.5, Color("3f7a3f")], [6, 1.5, 4.0, 8.4, 0, Color("4c8c48")]]), _solid([[4, 0.4, 0, 2.6, 0.3, Color("7a5c3e")], [6, 1.5, 2.2, 3.6, 2.4, Color("4c7d33")], [6, 2.4, 3.6, 5.2, 1.6, Color("6a9e3e")], [6, 1.6, 5.2, 6.4, 0, Color("7fb34a")]]),
		_solid([[4, 0.35, 0, 7, 0.22, Color("8c6a44")], [5, 3.1, 6.2, 7.5, 0, Color("5c9c3c")], [5, 2.2, 6.9, 8.4, 0, Color("6fb046")]]), _solid([[6, 1.5, 0, 1.3, 0.8, Color("6c943e")], [6, 0.8, 1.3, 1.7, 0, Color("86ad4c")]])]
	for i in 4:
		var m := mat("""render_mode unshaded, cull_disabled; uniform float grow = 1.0;
void vertex() { vec3 o = MODEL_MATRIX[3].xyz; float h = fract(sin(dot(o.xz, vec2(12.9898, 78.233))) * 43758.5453); COLOR.rgb *= mix(vec3(0.80, 0.90, 0.84), vec3(1.16, 1.08, 0.86), h); VERTEX *= grow; VERTEX.x += sin(TIME * 1.3 + o.x * 0.05 + o.z * 0.03) * VERTEX.y * VERTEX.y * 0.0028; }
void fragment() { ALBEDO = COLOR.rgb; }"""); var s := mat("""render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; uniform float grow = 1.0; varying vec2 q;
void vertex() { q = UV - 0.5; VERTEX.xz *= grow; }
void fragment() { ALBEDO = vec3(0.03, 0.08, 0.03); ALPHA = 0.42 * (1.0 - smoothstep(0.30, 0.5, length(q))); }"""); tree_mats.append(m)
		var w: float = [2.6, 3.0, 2.8, 1.9][i]; var p := PlaneMesh.new(); p.size = Vector2(w * 2.7, w * 1.7); p.center_offset = Vector3(w * 0.42, 0.12, -w * 0.45); var am: ArrayMesh = tree_mesh[i]; am.surface_set_material(0, m)
		var R := p.get_mesh_arrays(); var V: PackedVector3Array = R[Mesh.ARRAY_VERTEX]; for k in V.size(): V[k] = Basis(Vector3.UP, 0.6) * V[k]
		R[Mesh.ARRAY_VERTEX] = V; am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, R); am.surface_set_material(1, s); tree_mats.append(s)
	add_child(trees)
func _tile_want() -> void:
	var on := dist < 1500; trees.visible = on; if not on: jobs.clear(); return
	var a := view_rect(); var W := {}
	for i in range(floori(a.position.x / T), floori(a.end.x / T) + 1): for j in range(floori(a.position.y / T), floori(a.end.y / T) + 1): var k := "%d_%d" % [i, j]; if J.trees.has(k): W[k] = 1
	for k in tiles: if not W.has(k): tiles[k].vis = false; tiles[k].n.visible = false
	jobs = jobs.filter(func(q) -> bool: return W.has(q.k)); var have := {}; for q in jobs: have[q.k] = 1
	for k in W:
		if tiles.has(k): tiles[k].n.visible = true; tiles[k].seen = t
		elif not have.has(k): jobs.append({k = k, t = 0, i = 0, b = PackedFloat32Array(), n = null})
	if tiles.size() > 90:
		var o := tiles.keys().filter(func(k) -> bool: return not W.has(k)); o.sort_custom(func(x, y) -> bool: return tiles[x].seen < tiles[y].seen); for k in o.slice(0, tiles.size() - 70): tiles[k].n.queue_free(); tiles.erase(k)
func _tile_work(n: int) -> void:  # n trees now
	while n > 0 and jobs.size():
		var q: Dictionary = jobs[0]; var ix: Array = J.trees[q.k]
		if q.n == null: q.n = Node3D.new(); trees.add_child(q.n); q.o = int(ix[0]); var s: PackedStringArray = q.k.split("_"); q.x = int(s[0]) * T; q.z = int(s[1]) * T
		if q.t == 4: tiles[q.k] = {n = q.n, seen = t}; jobs.pop_front(); lod = -1; continue
		var c := int(ix[1 + q.t]); if c == 0: q.t += 1; continue
		if q.i == 0: q.b = PackedFloat32Array(); q.b.resize(c * 12)
		var m := mini(c - q.i, n); var b: PackedFloat32Array = q.b; q.b = PackedFloat32Array(); var o: int = q.o + q.i * 3; var w: int = q.i * 12
		for k in m:
			var r := tb[o + 2] * 0.0246; var s: float = 1.15 + fmod(r * 7.7, 0.6); var cr := cos(r) * s; var sr := sin(r) * s
			b[w] = cr; b[w + 2] = sr; b[w + 3] = q.x + (tb[o] + fmod(r * 3.1, 1.0)) * 1.40625; b[w + 5] = s * (0.9 + fmod(r * 5.3, 0.35)); b[w + 8] = -sr; b[w + 10] = cr; b[w + 11] = q.z + (tb[o + 1] + fmod(r * 4.7, 1.0)) * 1.40625; o += 3; w += 12
		q.b = b; q.i += m; n -= m
		if q.i == c:
			var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = tree_mesh[q.t]; mm.instance_count = c; mm.buffer = q.b; var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; mi.custom_aabb = AABB(Vector3(q.x, 0, q.z), Vector3(T, 14, T)); q.n.add_child(mi)
			q.o += c * 3; q.i = 0; q.t += 1
var lod := -1; const PART := [1.0, 0.62, 0.42]
func _tree_lod() -> void:
	var l := 0 if dist < 520 else 1 if dist < 850 else 2; var g: float = [1.0, 1.12, 1.3][l] * clampf((1500 - dist) / 260, 0.0, 1.0)
	for m in tree_mats: m.set_shader_parameter("grow", g)
	if l == lod: return
	lod = l
	for k in tiles: for m in tiles[k].n.get_children(): m.multimesh.visible_instance_count = ceili(m.multimesh.instance_count * PART[l])

func _s_last() -> void:
	ring.mesh = PlaneMesh.new(); ring.mesh.size = Vector2(2, 2); ring.material_override = mat("render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled;\nvoid fragment() { float r = length(UV - 0.5) * 2.0; float w = 0.05; ALBEDO = vec3(1.0, 0.85, 0.35); ALPHA = (1.0 - smoothstep(w, w + 0.03, abs(r - 0.93 + 0.03 * sin(TIME * 4.0)))) * 0.95; }"); ring.visible = false; add_child(ring)
	_look(); _tile_want(); while jobs.size(): _tile_work(100000)
	_tree_lod()

# ---- camera
func view_rect() -> Rect2: var hz := dist * 0.62; var hx: float = dist * TAN * 0.5 * host.size.x / host.size.y * 1.42; return Rect2(at.x - hx, at.y - hz - dist * 0.12, hx * 2, hz * 2 - dist * 0.06)
func clamp_at() -> void:
	dist = clampf(dist, NEAR, FAR); var d := dist; at.x = clampf(at.x, minf(X0 + 250 + d * 0.85, reach.position.x), maxf(X0 + LX - 250 - d * 0.85, reach.end.x)); at.y = clampf(at.y, minf(Z0 + 200 + d * 0.65, reach.position.y), maxf(Z0 + LZ - 150 - d * 0.45, reach.end.y))
func _look() -> void:
	clamp_at(); cam.position = Vector3(at.x, sin(PITCH) * dist, at.y + cos(PITCH) * dist); cam.basis = Basis(Vector3.RIGHT, -PITCH); cam.near = maxf(4, dist * 0.2); cam.far = dist * 3.2; if ground_mat: ground_mat.set_shader_parameter("camd", dist)
func ground(s: Vector2, size: Vector2) -> Vector2:  # css point -> place on the land
	var v := Vector3((s.x / size.x * 2 - 1) * TAN * 0.5 * size.x / size.y, (1 - s.y / size.y * 2) * TAN * 0.5, -1); v = Basis(Vector3.RIGHT, -PITCH) * v; var k := cam.position.y / maxf(0.05, -v.y); return Vector2(cam.position.x + v.x * k, cam.position.z + v.z * k)
func screen(p: Vector3, size: Vector2) -> Vector2:
	var q := p - cam.position; var y := q.y * cos(PITCH) - q.z * sin(PITCH); var z := -(q.y * -sin(PITCH) + q.z * cos(PITCH)) ; z = -q.y * sin(PITCH) - q.z * cos(PITCH); y = q.y * cos(PITCH) - q.z * sin(PITCH); if z < 1: return Vector2(-9999, -9999)
	var k := size.y / (TAN * z); return Vector2(size.x / 2 + q.x * k, size.y / 2 - y * k)
func pan(d: Vector2, size: Vector2) -> void: var s := dist * TAN / size.y; at += Vector2(-d.x * s, -d.y * s / sin(PITCH))
func zoom(f: float, s: Vector2, size: Vector2) -> void: var nd := clampf(dist * f, NEAR, FAR); var g := ground(s, size); at = at.lerp(g, 1 - nd / dist); dist = nd; fly = {}
func go(x: float, y: float, d := 0.0) -> void: var b := Vector2(x, y); fly = {a = at, b = b, d0 = dist, d1 = d if d > 0 else dist, t = 0.0, dur = clampf(0.5 + at.distance_to(b) / 3500, 0.6, 1.8), hop = minf(at.distance_to(b) / 2500, 1.2)}; vel = Vector2.ZERO
func moving() -> bool: return held or not fly.is_empty() or vel.length() > 1
var wt := 0.0
func frame(dt: float) -> void:
	t += dt; ground_mat.set_shader_parameter("tm", fmod(t, 3600.0))
	if fly:
		fly.t = minf(1, fly.t + dt / fly.dur); var k: float = 4 * pow(fly.t, 3) if fly.t < 0.5 else 1 - pow(-2 * fly.t + 2, 3) / 2; at = fly.a.lerp(fly.b, k); dist = exp(lerpf(log(fly.d0), log(fly.d1), k) + sin(PI * k) * fly.hop); if fly.t >= 1: fly = {}
	elif vel.length() > 1 and not held: at += vel * dt; vel *= pow(0.04, dt)
	_look(); roads.visible = dist < 2600; zone_mat.set_shader_parameter("k", clampf((dist - 150) / 500, 0.25, 0.85)); _tree_lod(); wt -= dt
	if wt <= 0: wt = 0.12; _tile_want()
	_tile_work(300); _marches()
func pick(p: Vector2) -> int:  # country number of a place, -1 = none
	var i := int((p.x - X0) / LX * 1024); var j := int((p.y - Z0) / LZ * 601); if i < 0 or j < 0 or i >= 1024 or j >= 601: return -1
	return int(roundf(idim.get_pixel(i, j).r * 255)) - 1
func select(e) -> void: ring.visible = e != null; if e != null: var r: float = maxf(26, J.models[int(e.m)].r * 1.08 if e.get("m", -1) >= 0 else 30.0); ring.position = Vector3(e.x, 0.3, e.y); ring.scale = Vector3(r, 1, r)

# ---- marches: riders and a dashed way, moved by the graphics chip
func _rider(coat: Color, flag: Color) -> ArrayMesh:
	var V := PackedVector3Array(); var C := PackedColorArray(); var S := Vector3(-0.439, 0.643, 0.627); var h := Color("6b4a2c")
	for b in [[2.6, 1.1, 0.9, h, 0, 1.75, 0, 0], [0.5, 1.3, 0.45, h, 1.45, 2.4, 0, -0.55], [0.95, 0.45, 0.42, h, 2.0, 2.85, 0, -0.3], [0.28, 1.3, 0.28, h, -1, 0.65, 0.3, 0], [0.28, 1.3, 0.28, h, 1, 0.65, 0.3, 0], [0.28, 1.3, 0.28, h, -1, 0.65, -0.3, 0], [0.28, 1.3, 0.28, h, 1, 0.65, -0.3, 0], [0.22, 1.0, 0.2, Color("2a2420"), -1.45, 1.6, 0, 0.35],
		[0.8, 1.3, 0.85, coat, 0, 3.0, 0, 0], [0.55, 0.55, 0.55, Color("e8c9a0"), 0, 4.0, 0, 0], [0.75, 0.35, 0.75, Color("4a4038"), 0, 4.45, 0, 0], [0.12, 4.2, 0.12, Color("7a5a38"), 0.9, 4.0, 0.5, 0], [1.4, 0.85, 0.1, flag, 1.6, 5.7, 0.5, 0]]:
		var M := Transform3D(Basis(Vector3.BACK, b[7]) * Basis.from_scale(Vector3(b[0], b[1], b[2]) / 2), Vector3(b[4], b[5], b[6]))
		for f in [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)], [Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)], [Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)]]:
			var l := 0.6 + 0.6 * maxf(0, (M.basis * f[0]).normalized().dot(S))
			for q in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]: V.append(M * (f[0] + f[1] * q[0] + f[2] * q[1])); C.append(b[3] * l)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_COLOR] = C; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
func _marches() -> void:
	for id in mar.keys(): if not WG.mar.any(func(m) -> bool: return m.id == id): mar[id].queue_free(); mar.erase(id)
	for m in WG.mar:
		var a := Vector2(E.city.x, E.city.y); var b := Vector2(m.x, m.y); var L := a.distance_to(b); var u := (b - a) / L
		if not mar.has(m.id):
			var n := Node3D.new(); add_child(n); mar[m.id] = n; n.position = Vector3(a.x, 0, a.y); n.rotation.y = -u.angle(); var w := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(L, 1); p.center_offset = Vector3(L / 2, 0.35, 0); w.mesh = p
			w.material_override = mat("render_mode unshaded, blend_mix, depth_draw_never; uniform vec3 col; uniform float len; uniform float w = 4.0; uniform float p; varying float x;\nvoid vertex() { x = UV.x * len; VERTEX.z *= w; }\nvoid fragment() { float f = fract(x / (w * 6.0) - TIME * 0.6); ALBEDO = col; ALPHA = step(f, 0.6) * (x < p * len ? 0.25 : 0.9); }"); w.material_override.set_shader_parameter("col", Vector3(1, 0.36, 0.22) if m.k == "att" else Vector3(1, 0.85, 0.4)); w.material_override.set_shader_parameter("len", L); n.add_child(w)
			var r := MultiMeshInstance3D.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = _rider(Color("c8432f"), Color("ff5a3c")) if m.k == "att" else _rider(Color("c99a2b"), Color("ffd770")); mm.instance_count = 18; for i in 18: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(-(i / 3) * 21.0 - (i % 3) * 6.0 - 5 * sin(i * 4.1), 0, (i % 3 - 1) * 12.0 + 3 * cos(i * 2.7))))
			r.multimesh = mm; r.material_override = mat("render_mode unshaded, cull_disabled; uniform float s = 1.0; uniform float go = 1.0; uniform float turn = 1.0;\nvoid vertex() { vec3 o = MODEL_MATRIX[3].xyz; VERTEX *= 3.4 * s; VERTEX.x *= turn; VERTEX.y += abs(sin(TIME * 7.0 + o.x * 0.7 + o.z)) * 1.2 * s * go; }\nvoid fragment() { ALBEDO = COLOR.rgb; }"); r.custom_aabb = AABB(Vector3(-140, 0, -40), Vector3(180, 40, 80)); n.add_child(r)
		var q: float = WG.along(m); var n: Node3D = mar[m.id]; var k := maxf(1, dist / 900.0); n.get_child(0).material_override.set_shader_parameter("w", 1.8 * maxf(1.6, dist / 330)); n.get_child(0).material_override.set_shader_parameter("p", q); var r: Node3D = n.get_child(1); r.position.x = q * L; r.scale = Vector3(k, k, k)
		r.material_override.set_shader_parameter("turn", -1.0 if WG.back(m) else 1.0); r.material_override.set_shader_parameter("go", 0.0 if WG.stay(m) else 1.0)
