# Дайсны суурь: env/<нэр>.glb-ийн хатуу хэсгүүдийг эцэг-хүүхдээр (UP) холбож, хар хүрээ, сүүдэр, анивчилт, замхралыг нь хийнэ. Нүүр нь +z.
# Төрөл бүр foe_*.gd: pose() хөдөлгөөн, ai(d) тулааны ухаан. act = үйлдэл, t = үйлдлийн хугацаа, vel = хурд, lift = газраас дээш. Тоо, нэр foes.gd-д.
extends Node3D
const CODE := "shader_type spatial; render_mode unshaded; uniform float flash = 0.; uniform float gone = 0.; uniform vec3 tint = vec3(1.); varying vec3 wn; varying vec4 vc; void vertex(){ wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vc = COLOR; }
void fragment(){ if (gone > 0. && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(.0671, .00583)))) < gone) discard; vec3 c = pow(vc.rgb, vec3(GAMMA)); float l = dot(normalize(wn), normalize(vec3(-.42, .62, .66))); c *= mix(mix(vec3(.50, .48, .74), vec3(1.), smoothstep(-.06, .10, l)) * (1. + .2 * smoothstep(.6, .72, l)), vec3(1.7), vc.a); ALBEDO = mix(c * tint, vec3(1.), flash); }"
const LINE := "shader_type spatial; render_mode unshaded, cull_front; uniform float gone = 0.; uniform float w = .0065; void vertex(){ VERTEX += NORMAL * w; } void fragment(){ if (gone > .02) discard; ALBEDO = vec3(.018, .008, .024); }"
static var shaders := {}
var kind := ""; var part := {}; var piv := {}; var act := "idle"; var t := 0.0; var clock := 0.0; var vel := 0.0; var ph := 0.0; var lift := 0.0; var flash := 0.0; var dt := 0.0
var home := Vector3.ZERO; var goal := Vector3.ZERO; var on := true; var wait := 0.0; var run := Vector3.ZERO   # газрын зураг дээр: үүр, явах газар, амьд эсэх, дахин гарах хугацаа, хурд
var mat := ShaderMaterial.new(); var bare := ShaderMaterial.new(); var line := ShaderMaterial.new(); var root := Node3D.new()
static func _shader(n: String, code: String) -> Shader:   # нэг шэйдэрийг бүх дайсан хуваана: дахин хөрвүүлэхгүй
	if not shaders.has(n): shaders[n] = Shader.new(); shaders[n].code = code
	return shaders[n]
func rig(file: String, up := {}, ink := 0.0065, gamma := 1.35) -> void:
	add_child(root); var code := CODE.replace("GAMMA", "%.3f" % gamma); mat.shader = _shader("c%.3f" % gamma, code); bare.shader = mat.shader; line.shader = _shader("line", LINE); line.set_shader_parameter("w", ink); mat.next_pass = line; var g: Node3D = load("res://env/%s.glb" % file).instantiate(); var at := {}; var L := g.find_children("*", "MeshInstance3D", true, false)
	for m in L: at[String(m.name).trim_suffix("_n")] = m.position
	for n in at: part[n] = Node3D.new()
	for n in at: var p: String = up.get(n, "") if at.has(up.get(n, "")) else ""; piv[n] = at[n] - at.get(p, Vector3.ZERO); part[n].position = piv[n]; (part[p] if p != "" else root).add_child(part[n])
	for m in L: var s := String(m.name); var q := MeshInstance3D.new(); q.mesh = m.mesh; q.material_override = bare if s.ends_with("_n") else mat; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; part[s.trim_suffix("_n")].add_child(q)
	g.free(); pose()
func play(a: String) -> void: act = a; t = 0.0
func step(d: float) -> void: dt = d; t += d; clock += d; flash = maxf(0.0, flash - d * 6.0); _uni("flash", flash * 0.8); pose()
func _uni(n: String, v: Variant) -> void: mat.set_shader_parameter(n, v); bare.set_shader_parameter(n, v)
func fade(g: float) -> void: _uni("gone", g); line.set_shader_parameter("gone", g)
func _r(n: String, x := 0.0, y := 0.0, z := 0.0, o := Vector3.ZERO) -> void: part[n].rotation_degrees = Vector3(x, y, z); part[n].position = piv[n] + o
func pose() -> void: pass
# ---- тулаанд foes.gd дуудна
func hint() -> String: return ""                 # толгой дээр гарах сануулга
func ai(_d: float, _F: Node) -> void: pass
var big := false                                  # босс: том самбар, хол камер
var calm := false                                 # тайвширсан: дахиж тулалдахгүй (Ойн аварга)
var keen := true                                # боссыг тойрч гараад дахин ойртоход л тулаан эхэлнэ
var daze := 0.0                                  # манарсан: act = "stun", үлдсэн хугацаа. Хугацааг foes.gd тоолно
func wake() -> void: play("run")                 # манарал гарахад
func crown() -> Vector3: return position + Vector3(0, 0.80, 0)   # толгойн орой: од эргэх, чулуу онох газар
func hurt(_n: int) -> void: pass
func soft() -> float: return 1.0                 # цохилтыг хэдээр үржих: хуягтай бол бага, унасан бол их
func reached(h: float) -> bool: return absf(h - lift) < 0.75   # Жангарын үсэрсэн өндрөөс цохилт хүрэх үү
func solid() -> bool: return true                # нэвт гарахгүй биет
