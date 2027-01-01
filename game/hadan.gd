# Хадан дээрх алтан монгол бичиг (nutag.gd): оньсого тайлмагц дээрээс доош, зүүнээс баруун тийш өөрөө бичигдэж, дараа нь тэндээ зөөлөн гэрэлтэж үлдэнэ.
# Зураг env/hadan.bin, байр env/hadan.json.bin, үг нь tools/build_hadan.py-д. Үсгийн зах нь зайны зураг (SDF) тул ойроос ч хурц, mipmap хэрэггүй (iPhone: tex.gd)
extends MeshInstance3D
const CODE := "shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; uniform sampler2D tex: filter_linear, repeat_disable; uniform vec4 at = vec4(0., 0., 1., 1.); uniform float k = 0.; uniform float hot = 0.;
float far(vec2 p){ return (textureLod(tex, p, 0.).r * 255. - 128.) * .2362; }
void fragment(){ vec2 p = at.xy + UV * at.zw; vec4 q = textureLod(tex, p, 0.); float d = far(p) + .9; vec2 a = dFdx(p) * 1024.; vec2 b = dFdy(p) * 1024.; float w = max(.55, .55 * max(length(a), length(b))); float e = 1.5 / 1024.;
	vec2 g = vec2(far(p + vec2(e, 0.)) - far(p - vec2(e, 0.)), far(p + vec2(0., e)) - far(p - vec2(0., e))) * .34; float rim = 1. - smoothstep(.3, 3.4, d); float lean = dot(g, vec2(-.6, -.8));
	float on = smoothstep(0., .012, k - q.g); float h = hot * exp(-max(k - q.g, 0.) * 15.); float ink = smoothstep(-w, w, d) * on;
	vec3 c = mix(vec3(.86, .56, .16), vec3(1., .84, .42), .25 + .75 * q.b) * (1. + rim * lean * .55); c = mix(c, vec3(1., .97, .84), h * .9);
	float soft = exp(min(d, 0.) * .19) * on * (.36 + .45 * h) * (.92 + .08 * sin(TIME * 1.5 + UV.y * 3.)); float lip = smoothstep(-4., -.6, d) * on * (.34 - .26 * lean) * (1. - h);
	vec3 m = vec3(1., .66, .20) * soft; float o = soft; m = vec3(.035, .022, .03) * lip + m * (1. - lip); o = lip + o * (1. - lip); m = c * ink + m * (1. - ink); o = ink + o * (1. - ink); ALBEDO = m / max(o, .001); ALPHA = o; }"
static var img: Image; static var tex: ImageTexture; static var J: Array = []; static var shader: Shader
var D: Node; var me: Dictionary; var k := 0.0
static func _load() -> void:
	if tex: return
	img = Image.new(); if img.load_webp_from_buffer(FileAccess.get_file_as_bytes("res://env/hadan.bin")) != OK: push_error("env/hadan.bin"); return
	img.convert(Image.FORMAT_RGBA8); tex = ImageTexture.create_from_image(img); J = JSON.parse_string(FileAccess.get_file_as_string("res://env/hadan.json.bin")); shader = Shader.new(); shader.code = CODE
func setup(n: int) -> void:
	_load(); me = J[n]; var q := QuadMesh.new(); q.size = Vector2(me.size[0], me.size[1]); mesh = q; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var m := ShaderMaterial.new(); m.shader = shader; m.set_shader_parameter("tex", tex); var r: Array = me.rect; m.set_shader_parameter("at", Vector4(r[0], r[1], r[2], r[3]) / 1024.0); material_override = m; write(0.0)
func write(v: float, hot := 0.0) -> void: k = v; visible = v > 0.0; material_override.set_shader_parameter("k", v * 1.02); material_override.set_shader_parameter("hot", hot)   # v: хэдий хувь нь бичигдсэн
func tip() -> Vector3:   # бийрийн үзүүр яг одоо хаана байна
	for c in me.pen: if k <= c[1]: return global_transform * Vector3(c[2], c[3] - c[4] * clampf((k - c[0]) / (c[1] - c[0]), 0.0, 1.0), .03)
	return Vector3.INF
func _notification(w: int) -> void: if w == NOTIFICATION_APPLICATION_FOCUS_IN and tex and img: tex.update(img)   # iPhone: програм руу эргэж ороход дахин илгээнэ (tex.gd again)
