# 3D Жангар: jangar.glb дүрийг хар хүрээ, зөөлөн сүүдэртэй болгож, ясаар хөдөлгөнө.
# Нүүр нь +z тал руу. Өндөр нь 1.0. hand: 0 нударга, 1 сэлэм барьсан, 2 нээлттэй.
extends Node3D
const TOON := "shader_type spatial; render_mode unshaded;
uniform sampler2D atlas: source_color, filter_linear_mipmap; uniform vec3 sun = vec3(-.42, .62, .66); uniform vec3 shade: source_color = vec3(.60, .53, .72);
varying vec3 wn; varying vec4 vc;
void vertex(){ wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vc = COLOR; }
void fragment(){
	vec3 c = texture(atlas, UV).rgb * vc.rgb; vec3 n = normalize(wn); float l = dot(n, normalize(sun));
	float s = smoothstep(-.02, .07, l - mix(-.45, .06, vc.a)); float r = pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 3.) * smoothstep(.1, .6, l) * .35;
	ALBEDO = c * mix(shade * mix(1.18, 1., vc.a), vec3(1.), s) * (1. + .10 * smoothstep(.72, .80, l)) + c * r;
}"
const LINE := "shader_type spatial; render_mode unshaded, cull_front; uniform float w = .0036; uniform vec3 ink: source_color = vec3(.09, .05, .06);
void vertex(){ VERTEX += NORMAL * w; }
void fragment(){ ALBEDO = ink; }"
var anim := "idle"
var speed := 1.0
var t := 0.0
var hand := [0, 0]   # зүүн, баруун
var armed := false: set = _arm
var sk: Skeleton3D
var part := {}
var rest := {}
var mat: ShaderMaterial

func _init() -> void:
	var g: Node3D = load("res://d3/jangar.glb").instantiate(); add_child(g)
	sk = g.find_children("*", "Skeleton3D", true, false)[0]
	mat = ShaderMaterial.new(); mat.shader = Shader.new(); mat.shader.code = TOON; mat.set_shader_parameter("atlas", load("res://d3/atlas.png"))
	var ol := ShaderMaterial.new(); ol.shader = Shader.new(); ol.shader.code = LINE; mat.next_pass = ol
	for m in g.find_children("*", "MeshInstance3D", true, false): m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.lod_bias = 16.0; part[String(m.name)] = m
	for i in sk.get_bone_count(): rest[sk.get_bone_name(i)] = i
	_arm(false); pose()
func _arm(v: bool) -> void:
	armed = v; if part.is_empty(): return
	part.sword.visible = v; part.hilt.visible = not v; hand[1] = 1 if v else 0; hands()
func hands() -> void:
	for f in 3: part["handL%d" % f].visible = hand[0] == f; part["handR%d" % f].visible = hand[1] == f
func _process(d: float) -> void: t += d * speed; pose()
# өнцөг нь градус: x урагш/хойш, y эргэх, z хажуу тийш
func r(b: String, x := 0.0, y := 0.0, z := 0.0) -> void: sk.set_bone_pose_rotation(rest[b], Quaternion.from_euler(Vector3(deg_to_rad(x), deg_to_rad(y), deg_to_rad(z))))
func up(b: String, o: Vector3) -> void: sk.set_bone_pose_position(rest[b], sk.get_bone_rest(rest[b]).origin + o)
func pose() -> void:
	if anim == "run": _run()
	elif anim == "rest": pass
	else: _idle()
func _idle() -> void:
	var a := sin(t * 2.4); var b := sin(t * 2.4 - 0.9)
	up("pelvis", Vector3(0, a * 0.0025 - 0.002, 0)); r("chest", a * 0.8); r("head", -a * 0.6, b * 1.5)
	r("uarmL", 0, 0, 2.0 + a * 1.2); r("uarmR", 0, 0, -2.0 - a * 1.2); r("farmL", -6); r("farmR", -6 if not armed else -22)
	r("tail1", b * 2.5); r("tail2", b * 4.0, 0, a * 2.0); r("tail3", b * 5.0, 0, a * 3.0); r("rib1", b * 3.0, a * 4.0); r("rib2", b * 6.0, a * 7.0); r("sash1", -absf(b) * 2.0); r("sash2", 0, 0, b * 3.0)
	for q in ["thighL", "thighR", "shinL", "shinR", "footL", "footR", "pelvis", "belly", "skF", "skB", "skL", "skR", "handL", "handR"]: r(q)
func _run() -> void:
	var w := t * TAU * 1.55; var s := sin(w); var c := cos(w)
	up("pelvis", Vector3(0, absf(c) * 0.030 - 0.018, 0)); r("pelvis", 8, s * 9.0); r("belly", 4, -s * 6.0); r("chest", 5, -s * 12.0); r("head", -13, s * 8.0)
	for q in [["L", s, c, 1.0], ["R", -s, -c, -1.0]]:
		r("thigh" + q[0], -q[1] * 52.0 - 12.0); r("shin" + q[0], 22.0 + 62.0 * maxf(0.0, -q[2] * 0.9 + 0.1) - 14.0 * maxf(0.0, q[1])); r("foot" + q[0], 14.0 * -q[1] + 4.0)
		r("uarm" + q[0], q[1] * 50.0 + 6.0, 0, 7.0 * q[3]); r("farm" + q[0], -78.0 + q[1] * 12.0); r("hand" + q[0])
	r("skF", -16.0 - absf(s) * 24.0); r("skB", 22.0 + absf(s) * 16.0 + c * 3.0); r("skL", 6.0 - s * 8.0, 0, 9); r("skR", 6.0 + s * 8.0, 0, -9)
	r("tail1", 26.0 + c * 6.0); r("tail2", 20.0 - s * 9.0, s * 5.0); r("tail3", 12.0 - c * 12.0, s * 8.0); r("rib1", 34.0 + c * 7.0); r("rib2", 14.0 - s * 14.0, c * 9.0); r("sash1", -22.0 + c * 8.0); r("sash2", 24.0 + s * 12.0); r("scab", s * 5.0)
