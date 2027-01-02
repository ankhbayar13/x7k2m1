# Орчин: нэг нар, HDRI гэрэл, тэнгэр, алсын уул, дулаан өнгө (LUT), газар бүрийн уур амьсгал. P = pc.gd, D = demo.gd
extends Node3D
const TURN := -107.0                             # тэнгэр, уулын зургийг эргүүлэх (turshilt/talbai.gd-тэй ижил)
const SUN := Vector3(-0.214, 0.50, 0.799)
var P: Node; var D: Node
var env: Environment
var sun := DirectionalLight3D.new()
var sky_mat := ShaderMaterial.new()
var hills := Node3D.new(); var dome := MeshInstance3D.new(); var dm := ShaderMaterial.new()
var drift := Vector2.ZERO; var low_sun := false
func _ready() -> void:
	env = D.env; sky_mat.shader = load("res://pc/sh/tenger.gdshader"); sky_mat.set_shader_parameter("hdri", P.t("tenger.hdr")); sky_mat.set_shader_parameter("turn", TURN / 360.0)
	var s := Sky.new(); s.sky_material = sky_mat; s.radiance_size = Sky.RADIANCE_SIZE_128; s.process_mode = Sky.PROCESS_MODE_INCREMENTAL; env.sky = s
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; env.ambient_light_energy = 1.15; env.ambient_light_sky_contribution = 1.0; env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	sun.light_color = Color(1.0, 0.87, 0.70); sun.light_energy = 1.95; sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = 0.03; sun.shadow_normal_bias = 1.2; sun.shadow_blur = 1.6; sun.shadow_opacity = 0.92; sun.directional_shadow_fade_start = 0.85; sun.directional_shadow_max_distance = 18.0
	add_child(sun); sun.look_at_from_position(SUN * 10.0, Vector3.ZERO); _hills(); grade(env)
func glow(on: bool) -> void: env.glow_enabled = on; env.glow_intensity = .35; env.glow_strength = .9; env.glow_bloom = .02; env.glow_hdr_threshold = 1.0; env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SOFTLIGHT
func _hills() -> void:   # 360 градусын зураг, -1.5..20.5 градусын өндөрт
	for part in 2:
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var R := 88.0; var K := 32
		for i in K + 1:
			var f := float(i) / K; var a := (f - 1.0 + part) * PI + deg_to_rad(TURN)
			for e in [[-1.5, 0.999], [20.5, 0.002]]: st.set_uv(Vector2(f, e[1])); st.add_vertex(Vector3(sin(a) * R, tan(deg_to_rad(e[0])) * R, -cos(a) * R))
		for i in K: for q in [0, 1, 2, 1, 3, 2]: st.add_index(i * 2 + q)
		var n := MeshInstance3D.new(); n.set_meta("pc", true); n.mesh = st.commit(); var m := ShaderMaterial.new(); m.shader = load("res://pc/sh/uul.gdshader"); m.set_shader_parameter("pic", P.t("uul%d.png" % part)); n.material_override = m; hill.append(m)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000)); n.sorting_offset = -200.0; hills.add_child(n)
	add_child(hills); hills.visible = false
	var b := SphereMesh.new(); b.radius = 110.0; b.height = 220.0; b.radial_segments = 24; b.rings = 12; dome.mesh = b; dome.set_meta("pc", true); dm.shader = load("res://pc/sh/bumbugur.gdshader"); dm.set_shader_parameter("pic", P.t("tenger.webp")); dm.set_shader_parameter("turn", TURN / 360.0)
	dome.material_override = dm; dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; dome.custom_aabb = AABB(Vector3(-500, -500, -500), Vector3(1000, 1000, 1000)); dome.sorting_offset = -400.0; add_child(dome); dome.visible = false
# ---- газар бүрийн уур амьсгал. day: 1 ил гэрэлтэй газар, 0 хар манантай хавцал, ойн гүн. open: тэнгэр, уул хэр харагдах
#          z     day   open  гэрэл
const MOOD := [[-20.0, 1.0, 1.0, 1.0], [-34.0, .90, .85, .96], [-86.0, .74, .70, .90], [-96.0, .92, 1.0, 1.0], [-110.0, .85, .95, .95], [-128.0, .50, .55, .80], [-148.0, .16, .16, .62], [-198.0, .12, .14, .60], [-206.0, .34, .30, .66], [-246.0, .34, .28, .66], [-260.0, .10, .12, .60], [-282.0, .22, .30, .70], [-296.0, 1.0, 1.0, 1.0]]
const HAZE := Color(.78, .70, .54)
var cast := Vector4.ZERO; var day := 1.0; var open := 1.0; var lit := 1.0; var air := Color(); var was := []; var hill: Array[ShaderMaterial] = []
func mood(z: float) -> Array:
	for i in MOOD.size():
		if z >= MOOD[i][0]:
			if i == 0: return MOOD[0].slice(1)
			var k: float = (z - MOOD[i][0]) / (MOOD[i - 1][0] - MOOD[i][0]); return [1, 2, 3].map(func(n: int) -> float: return lerpf(MOOD[i][n], MOOD[i - 1][n], k))
	return MOOD[-1].slice(1)
func step(d: float) -> void:
	drift += Vector2(0.0085, 0.0045) * d; RenderingServer.global_shader_parameter_set("cloud", Vector4(drift.x, drift.y, 0.062, 0.52))
	var F: Node3D = D.field; var z: float = F.gaze if F.gaze != INF else F.here.y; var M := mood(z); var b := clampf((F.wave - F.here.distance_to(F.AVARGA_SPOT) + 4.0) / 12.0, 0.0, 1.0)   # сэргэсэн ой: өдрийн гэрэл
	for l in F.lamps: b = maxf(b, .45 * smoothstep(-1.0, 3.0, l.z - F.here.distance_to(Vector2(l.x, l.y))))
	day = lerpf(M[0], 1.0, b); open = lerpf(M[1], 1.0, b); lit = lerpf(M[2], 1.0, b); var a: Color = F.sky(); air = a.lerp(HAZE, clampf(day * day * .92 * (1.0 - F.dawn), 0.0, 1.0)); air = air.lerp(Color(.66, .47, .60), F.dawn * .75); var dawn: float = F.dawn
	RenderingServer.global_shader_parameter_set("day", day); sun.light_energy = 1.95 * lit * (1.0 - .35 * dawn); sun.light_color = Color(1.0, .87, .70).lerp(Color(.80, .78, 1.0), (1.0 - day) * .75).lerp(Color(1.0, .70, .62), dawn * .8)
	var dusk: float = F.dusk; var gold := smoothstep(0.0, .40, dusk); var blue := smoothstep(.42, 1.0, dusk)   # төгсгөлийн кино: алтан үдэш -> хүйтэн хөх бүрий
	if dusk > 0.0: sun.light_energy *= lerpf(lerpf(1.0, 1.05, gold), .30, blue); sun.light_color = sun.light_color.lerp(Color(1.0, .62, .34), gold * .85).lerp(Color(.40, .52, 1.0), blue); air = air.lerp(Color(.90, .64, .44), gold * .6).lerp(Color(.20, .28, .47), blue * .95); low_sun = true; sun.look_at_from_position(Vector3(SUN.x - .25 * gold, SUN.y - .24 * gold + .20 * blue, SUN.z) * 10.0, Vector3.ZERO)
	elif low_sun: low_sun = false; sun.look_at_from_position(SUN * 10.0, Vector3.ZERO)
	var low: float = D.cam.global_basis.z.y; env.ambient_light_energy = (lerpf(1.1, 1.42, day) + .45 * smoothstep(.55, .75, low)) * lerpf(lerpf(1.0, .80, gold), .46, blue); var up: bool = low < .62; hills.visible = up and open > .1 and F.visible
	dome.visible = up and F.visible; var c := air.srgb_to_linear(); var m := Vector4(c.r, c.g, c.b, 1.0 - open)
	if m.w < .02 and dawn > 0.0: m.w = dawn * .45
	if dusk > 0.0: m.w = maxf(m.w, lerpf(.42 * gold, .80, blue))
	var now := [m, snappedf(day, .02), snappedf(dawn, .05), snappedf(dusk, .02)]
	if now != was:
		was = now; dm.set_shader_parameter("mist", m); for h in hill: h.set_shader_parameter("mist", Vector4(m.x, m.y, m.z, minf(1.0, m.w * 1.05))); h.set_shader_parameter("show", clampf(open * 1.6 - .2, 0.0, 1.0))
		var t := Color(.62, .56, 1.0).lerp(Color.WHITE, day); var q_ := Vector4(t.r, t.g, t.b, (1.0 - day) * .75) if dusk <= 0.0 else Vector4(lerpf(1.0, .42, blue), lerpf(.80, .55, blue), lerpf(.58, 1.0, blue), maxf(gold * .55, blue * .85))
		if q_.distance_to(cast) > .08: cast = q_; sky_mat.set_shader_parameter("cast", q_)
	var v := Vector3(air.r, air.g, air.b); for q in F.mats: q.set_shader_parameter("air", v)
	if F.visible: D.env.background_color = air
	if up: D.cam.far = maxf(D.cam.far, 130.0)

# ---- өнгө: сүүдэр хөхөвтөр ягаан, гэрэл алтан (turshilt/grafik.gd)
static func grade(e: Environment) -> void:
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC; e.tonemap_exposure = 1.0; e.tonemap_white = 5.0; e.adjustment_enabled = true; e.adjustment_color_correction = lut()
static func lut() -> ImageTexture3D:
	var n := 17; var L: Array[Image] = []
	for b in n:
		var im := Image.create(n, n, false, Image.FORMAT_RGB8)
		for g in n:
			for r in n:
				var c := Vector3(r, g, b) / (n - 1.0); var l := c.dot(Vector3(0.30, 0.59, 0.11)); c = Vector3(l, l, l).lerp(c, 0.98); c = c.lerp(Vector3(_s(c.x), _s(c.y), _s(c.z)), 0.30)
				c += Vector3(0.018, 0.004, 0.030) * pow(1.0 - clampf(l, 0, 1), 3.0); c *= Vector3.ONE.lerp(Vector3(1.04, 1.0, 0.92), smoothstep(0.25, 0.95, l)); im.set_pixel(r, g, Color(clampf(c.x, 0, 1), clampf(c.y, 0, 1), clampf(c.z, 0, 1)))
		L.append(im)
	var t := ImageTexture3D.new(); t.create(Image.FORMAT_RGB8, n, n, n, false, L); return t
static func _s(x: float) -> float: x = clampf(x, 0.0, 1.0); return x * x * (3.0 - 2.0 * x)
