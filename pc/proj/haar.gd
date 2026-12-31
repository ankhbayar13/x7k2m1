# Хар манан (компьютерын хувилбар): ../game/haar.gd-ийн оронд, нэр, дуудлага нь ижил. Нэг хана биш: найман давхар сэмжин манан + газраар мөлхөх манан, мод, газартай зөөлөн нийлнэ.
# set_ring(төв, радиус, өндөр), up 0..1 босох, eye камер. Камер гадна гарвал цагираг түүнийг багтаатал сунана. Ил газар намхан (тэнгэр, уул харагдана), ойн гүнд битүү.
extends MeshInstance3D
const F := preload("res://field.gd")
const RING: Array[float] = [1.9, 1.3, .8, .4, .05, -.35, -.8, -1.3]     # гаднаас дотогш: энэ дарааллаар зурна
const SEG := 96; const ROW := 7
var D: Node; var up := 0.0; var mid := Vector3.ZERO; var r := 4.7; var mad := 0.0
var skirt := MeshInstance3D.new(); var mats: Array[ShaderMaterial] = []
const HEAD := "//pc
shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never, shadows_disabled, fog_disabled;
global uniform float day; uniform sampler2D pic : filter_linear_mipmap, repeat_enable; uniform sampler2D deep : hint_depth_texture, filter_nearest, repeat_disable;
uniform float up = 0.; uniform float mad = 0.; uniform vec3 eye; uniform vec3 mid; uniform float rad = 5.; uniform float tall = 3.; uniform float soft = 1.; varying vec3 wp; varying vec2 st;
vec3 out_(vec3 v, float h){ vec2 e = eye.xz - mid.xz; float l = length(e); vec2 w = v.xz - mid.xz; float k = max(0., l + 2.4 - rad) * smoothstep(-.35, 1., dot(normalize(w), e / max(l, .01))); v.xz = mid.xz + w + normalize(w) * k; v.y -= k * .45 * (1. - h); return v; }
float gap(vec2 uv, float z, mat4 inv){ float d = textureLod(deep, uv, 0.).r; vec4 p = inv * vec4(uv * 2. - 1., d, 1.); return -p.z / p.w + z; }   // ард нь байгаа зүйл хүртэл хэдэн метр
vec3 tone(float lit, float h){ vec3 c = mix(vec3(.0065, .0045, .011), mix(vec3(.050, .034, .085), vec3(.125, .098, .120), day), lit * lit * (.30 + .70 * h)); return mix(c, vec3(.20, .018, .010), mad * lit * lit * .6); }
"
const WALL := HEAD + "varying float lay;
void vertex(){ VERTEX = out_(VERTEX, UV.y); lay = COLOR.r; wp = VERTEX; st = vec2(UV.x * TAU * rad, UV.y * tall); }
void fragment(){ float t = TIME; float s = lay * 8.; vec2 p = st + vec2(s * 3.7, s * 1.3); float way = mod(s, 2.) < 1. ? 1. : -1.;
	float big = texture(pic, p * .055 + vec2(t * .006 * way, -t * .004)).b; vec2 wr = (texture(pic, p * .10 + vec2(-t * .010 * way, -t * .012)).rg - .5) * .60;
	vec2 qa = p * vec2(.085, .105) + wr * .45 + vec2(t * .016 * way, -t * .022); float a = texture(pic, qa).r; float a2 = texture(pic, qa + vec2(.022, -.040)).r; float b = texture(pic, p * .21 + wr + vec2(-t * .022, -t * .050)).g; float n = a * .66 + b * .14 + big * .20;
	float top = tall * up * mix(1.05, 1.0, day) * (.62 + .75 * big); float h = st.y / max(top, .01); float need = mix(-.06, .94, smoothstep(.10, 1.0, h)); float k = smoothstep(need - .16, need + .30, n) * smoothstep(1.15, .55, h);
	k *= mix(.40, .94, smoothstep(.75, 0., lay)); float d = distance(wp, eye); k *= smoothstep(.9, 3.4, d);
	if (soft > .5) k *= smoothstep(.0, .7, gap(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX));
	float lit = clamp(.42 + (a - a2) * 1.5 + (b - .5) * .22, 0., 1.); ALBEDO = tone(lit, smoothstep(.02, .85, h)) + vec3(.090, .058, .034) * day * smoothstep(.35, 1., h) * lit; ALPHA = clamp(k, 0., 1.) * step(.001, up); }"
const LOW := HEAD + "varying float e;
void vertex(){ VERTEX = out_(VERTEX, 0.); e = UV.y; wp = VERTEX; st = VERTEX.xz; }
void fragment(){ float t = TIME; vec2 p = st + COLOR.r * vec2(5.3, 2.1); vec2 wr = (texture(pic, p * .09 + vec2(t * .012, -t * .009)).rg - .5) * .5; float a = texture(pic, p * .095 + wr * .5 + vec2(-t * .018, t * .012)).r; float b = texture(pic, p * .22 + wr + vec2(t * .03, t * .02)).g; float n = a * .7 + b * .3;
	float need = mix(.95, -.05, smoothstep(.10, .85, e)); float k = smoothstep(need - .25, need + .40, n) * smoothstep(.0, .45, e) * .72 * up * smoothstep(1.2, 3., distance(wp, eye)); if (soft > .5) k *= smoothstep(.0, .22, gap(SCREEN_UV, VERTEX.z, INV_PROJECTION_MATRIX)); ALBEDO = tone(clamp(.25 + (a - .5) * .9 + (b - .5) * .6, 0., 1.), .75); ALPHA = clamp(k, 0., 1.); }"
func _ready() -> void:
	visible = false; mesh = ArrayMesh.new(); skirt.mesh = ArrayMesh.new(); material_override = D._mat(WALL); skirt.material_override = D._mat(LOW); mats = [material_override, skirt.material_override]; material_override.render_priority = 2; skirt.material_override.render_priority = 1; add_child(skirt)
	for g: GeometryInstance3D in [self, skirt]: g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.set_meta("pc", true)
	_u("pic", load("res://pc/tex/manan.png"))
func _mesh(m: ArrayMesh, V: PackedVector3Array, U: PackedVector2Array, C: PackedColorArray, I: PackedInt32Array) -> void:
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; m.clear_surfaces(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
func set_ring(c: Vector3, rr: float, tall_: float) -> void:
	mid = c; r = rr; var V := PackedVector3Array(); var U := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array()
	for q in RING.size():
		var o := V.size(); var col := Color(q / float(RING.size()), 0, 0)
		for i in SEG + 1:
			var a := i * TAU / SEG; var w := rr + RING[q]; var x := c.x + cos(a) * w; var z := c.z + sin(a) * w; var y := F.base(x, z) - .30
			for j in ROW: V.append(Vector3(x + cos(a) * j * .05, y + j * tall_ / (ROW - 1), z + sin(a) * j * .05)); U.append(Vector2(i / float(SEG), j / float(ROW - 1))); C.append(col)
			if i < SEG: for j in ROW - 1: var k := o + i * ROW + j; I.append_array([k, k + 1, k + ROW, k + 1, k + ROW + 1, k + ROW])
	_mesh(mesh, V, U, C, I); V = PackedVector3Array(); U = PackedVector2Array(); C = PackedColorArray(); I = PackedInt32Array(); var W: Array[float] = [-3.0, -2.1, -1.3, -.5, .5, 1.6]
	for q in 3:
		var o := V.size()
		for i in SEG + 1:
			var a := i * TAU / SEG
			for j in W.size(): var w := rr + W[j]; var x := c.x + cos(a) * w; var z := c.z + sin(a) * w; V.append(Vector3(x, F.base(x, z) + .07 + q * .13, z)); U.append(Vector2(0, j / float(W.size() - 1))); C.append(Color(q / 3.0, 0, 0))
			if i < SEG: for j in W.size() - 1: var k := o + i * W.size() + j; I.append_array([k, k + 1, k + W.size(), k + 1, k + W.size() + 1, k + W.size()])
	_mesh(skirt.mesh, V, U, C, I); custom_aabb = AABB(c - Vector3(rr + 12.0, 4.0, rr + 12.0), Vector3(rr * 2.0 + 24.0, tall_ + 8.0, rr * 2.0 + 24.0)); skirt.custom_aabb = custom_aabb; _u("mid", c); _u("rad", rr); _u("tall", tall_); _u("soft", 0.0 if int(D.menu.o.gfx) == 0 else 1.0)
func _u(n: String, v: Variant) -> void: for m in mats: m.set_shader_parameter(n, v)
func show_(k: float, eye: Vector3) -> void:
	up = k; visible = k > 0.001; RenderingServer.global_shader_parameter_set("ring", Vector4(mid.x, mid.z, r, k))
	if visible: _u("up", k); _u("eye", eye); _u("mad", mad)
