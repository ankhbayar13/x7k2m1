# Жижиг мангас (түр загвар). env/mob.glb-ийн хатуу хэсгүүдийг эргүүлж хөдөлгөнө. Нүүр нь +z.
# act: idle walk run alert wind_leap leap wind_sweep sweep rest hurt die. t = үйлдлийн хугацаа, vel = хурд.
extends Node3D
const CODE := "shader_type spatial; render_mode unshaded; uniform float flash = 0.; uniform float gone = 0.; varying vec3 wn; varying vec4 vc; varying vec3 lp; void vertex(){ wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vc = COLOR; lp = VERTEX; }
void fragment(){ if (gone > 0. && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(.0671, .00583)))) < gone) discard; vec3 c = pow(vc.rgb, vec3(1.35)); float l = dot(normalize(wn), normalize(vec3(-.42, .62, .66))); c *= mix(mix(vec3(.50, .48, .74), vec3(1.), smoothstep(-.06, .10, l)) * (1. + .2 * smoothstep(.6, .72, l)), vec3(1.7), vc.a); ALBEDO = mix(c, vec3(1.), flash); }"
const LINE := "shader_type spatial; render_mode unshaded, cull_front; uniform float gone = 0.; void vertex(){ VERTEX += NORMAL * .0065; } void fragment(){ if (gone > .02) discard; ALBEDO = vec3(.018, .008, .024); }"
var part := {}; var piv := {}; var act := "idle"; var t := 0.0; var clock := 0.0; var vel := 0.0; var ph := 0.0; var lift := 0.0; var flash := 0.0
var mat := ShaderMaterial.new(); var line := ShaderMaterial.new(); var root := Node3D.new()
func _init() -> void:
	add_child(root); mat.shader = Shader.new(); mat.shader.code = CODE; line.shader = Shader.new(); line.shader.code = LINE; mat.next_pass = line; var g: Node3D = load("res://env/mob.glb").instantiate()
	for m in g.find_children("*", "MeshInstance3D", true, false): var n := MeshInstance3D.new(); n.mesh = m.mesh; n.material_override = mat; n.position = m.position; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(n); part[String(m.name)] = n; piv[String(m.name)] = m.position
	g.free(); pose()
func play(a: String) -> void: act = a; t = 0.0
func step(d: float) -> void: t += d; clock += d; ph = fposmod(ph + d * (1.2 + absf(vel) * 1.7), 1.0); flash = maxf(0.0, flash - d * 6.0); mat.set_shader_parameter("flash", flash * 0.8); pose()
func _r(n: String, x := 0.0, y := 0.0, z := 0.0, o := Vector3.ZERO) -> void: part[n].rotation_degrees = Vector3(x, y, z); part[n].position = piv[n] + o
func pose() -> void:
	var s := sin(ph * TAU); var c := cos(ph * TAU); var b := sin(clock * 3.0); var sq := 1.0 + b * 0.015; var lean := 0.0; var y := 0.0; var spin := 0.0; var roll := 0.0; root.position = Vector3.ZERO; var gone := 0.0
	var aL := Vector3(b * 5.0, 0, 8); var aR := Vector3(-b * 5.0, 0, -8); var lL := 0.0; var lR := 0.0; var hd := Vector3(0, b * 3.0, 0)
	match act:
		"walk", "run":
			var k := 1.0 if act == "walk" else 1.7; roll = s * 6.0; lean = 5.0 * k; lL = s * 32.0 * k; lR = -s * 32.0 * k; y = absf(c) * 0.03 * k; aL = Vector3(-s * 30.0 * k - (40.0 if act == "run" else 0.0), 0, 10); aR = Vector3(s * 30.0 * k - (40.0 if act == "run" else 0.0), 0, -10)
		"alert": var f := clampf(t / 0.45, 0.0, 1.0); y = sin(f * PI) * 0.22; sq = 1.0 + 0.18 * sin(f * TAU); aL = Vector3(-150 * sin(f * PI), 0, 30); aR = Vector3(-150 * sin(f * PI), 0, -30)
		"wind_leap": var f := smoothstep(0.0, 0.35, t); sq = 1.0 - 0.26 * f + 0.02 * sin(t * 50.0); lean = 16.0 * f; aL = Vector3(60, 0, 30) * f; aR = Vector3(60, 0, -30) * f; lL = -20 * f; lR = -20 * f
		"leap": sq = 1.12; lean = 34.0 - t * 50.0; aL = Vector3(-150, 0, 26); aR = Vector3(-150, 0, -26); lL = 46; lR = 46
		"wind_sweep": var f := smoothstep(0.0, 0.3, t); sq = 1.0 - 0.12 * f; spin = -78.0 * f; lean = 8.0 * f; aL = Vector3(-20, 0, 74) * f; aR = Vector3(-20, 0, -74) * f
		"sweep": spin = -78.0 + 900.0 * smoothstep(0.0, 0.42, t); sq = 0.80; aL = Vector3(-10, 0, 82); aR = Vector3(-10, 0, -82)
		"rest": sq = 0.93 + 0.03 * sin(t * 16.0); lean = 12; aL = Vector3(-24, 0, 6); aR = Vector3(-24, 0, -6)
		"hurt": var f := 1.0 - smoothstep(0.05, 0.3, t); lean = -34.0 * f; sq = 1.0 + 0.10 * f; aL = Vector3(-70, 0, 46) * f; aR = Vector3(-70, 0, -46) * f; lL = -24 * f; lR = -24 * f
		"die": var f := smoothstep(0.0, 0.5, t); lean = -96.0 * f; y = sin(clampf(t / 0.45, 0.0, 1.0) * PI) * 0.26 + 0.10 * f; aL = Vector3(-120, 0, 50) * f; aR = Vector3(-120, 0, -50) * f; lL = -46 * f; lR = -30 * f; gone = smoothstep(0.85, 1.5, t); sq = 1.0
	root.rotation_degrees = Vector3(lean, spin, roll); root.position.y = y + lift; root.scale = Vector3(1.0 / sqrt(sq), sq, 1.0 / sqrt(sq)); mat.set_shader_parameter("gone", gone); line.set_shader_parameter("gone", gone)
	_r("body", hd.x, hd.y, hd.z); _r("armL", aL.x, aL.y, aL.z); _r("armR", aR.x, aR.y, aR.z); _r("legL", -lL, 0, 0); _r("legR", -lR, 0, 0)
