# 3D Жангар: jangar.glb дүрийг хар хүрээ, зөөлөн сүүдэртэй болгож, ясаар хөдөлгөнө.
# Нүүр нь +z тал руу. Өндөр нь 1.0. hand: 0 нударга, 1 сэлэм барьсан, 2 нээлттэй.
# Хөдөлгөөн: move(хурд) -> зогсох, алхах, гүйх хооронд гөлгөр шилжинэ. act("hit1|hit2|stab|spin|smash|roll|hop") нэг удаагийн үйлдэл.
# Гэзэг, тууз, бүс, хормой нь пүрштэй: биеийн хурд, эргэлтийг дагаж хоцорч хийсэнэ. Өнцөг бүгд градусаар.
extends Node3D
const Tex := preload("res://tex.gd")
const Face := preload("res://d3/face.gd")
# Будгийг tex.png-ээс авна; жижигрүүлсэн хувилбарыг өөрөө сонгоно. Зураггүй бол PAL-аас (UV2.y = 2 * дугаар + арьс)
const PAINT := Tex.HEAD + preload("res://d3/pal.gd").PAL + "varying vec3 spare;
vec3 at(vec2 uv, float i){ vec3 k = i < .5 ? vec3(0., 0., 1024.) : (i < 1.5 ? vec3(1024., 0., 512.) : (i < 2.5 ? vec3(1024., 512., 256.) : vec3(1280., 512., 128.))); return textureLod(tex, (k.xy + clamp(uv * k.z, .5, k.z - .5)) / vec2(2048., 1024.), 0.).rgb; }
vec3 paint(vec2 uv){ float l = clamp(lod_of(uv * 1024.), 0., 3.); float a = floor(l); if (tex_ok() < .5) return spare; return mix(at(uv, a), at(uv, min(a + 1., 3.)), l - a); }
"
const TOON := "shader_type spatial; render_mode unshaded; " + PAINT + "
uniform vec3 sun = vec3(-.42, .62, .66); uniform vec3 shade: source_color = vec3(.60, .53, .72); uniform vec3 warm: source_color = vec3(.95, .80, .72); uniform float dye = 0.; uniform float glow_ = 0.;
varying vec3 wn; varying vec4 vc; varying float sk;
void vertex(){ wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vc = COLOR; int i = int(UV2.y * .5 + .01); spare = PAL[i]; sk = UV2.y - 2. * float(i); }
void fragment(){
	vec3 c = paint(UV) * vc.rgb; if (dye > 0.){ float bl = smoothstep(.0, .06, c.b - max(c.r, c.g * .92)) * smoothstep(.40, .60, (c.b - c.r) / max(c.b, .01)); float yl = smoothstep(.05, .2, min(c.r, c.g) - c.b * 1.5); float lu = dot(c, vec3(.3, .45, .55)); c = mix(c, vec3(1.9, .20, .16) * lu + vec3(.02, .0, .01), bl * dye); c = mix(c, c * vec3(1.25, 1.12, .8), yl * dye); }   // баатрын дээл: цэнхэр нь хүрэн улаан, шар нь алтан
	vec3 n = normalize(wn); float l = dot(n, normalize(sun));
	float s = smoothstep(-.03, .08, l - mix(-.45, .06, vc.a)); float r = pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 3.) * smoothstep(.1, .6, l) * .35;
	ALBEDO = c * mix(mix(shade, warm, sk) * mix(1.18, 1., vc.a), vec3(1.), s) * (1. + .10 * smoothstep(.72, .80, l) * (1. - sk)) + c * r * (1. - sk) + vec3(1., .66, .20) * glow_ * (.10 + .95 * pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 1.6));
}"
# Хар хүрээ: зузаан нь цэг бүрт өөр (UV2.x), өнгө нь доорх өнгөнөөсөө бага зэрэг авна
const LINE := "shader_type spatial; render_mode unshaded, cull_front; " + PAINT + "uniform float w = .0034; uniform vec3 ink: source_color = vec3(.09, .05, .06);
varying vec4 vc;
void vertex(){ VERTEX += NORMAL * w * UV2.x; vc = COLOR; spare = PAL[int(UV2.y * .5 + .01)]; }
void fragment(){ ALBEDO = mix(ink, (tex_ok() < .5 ? spare : at(UV, 2.)) * vc.rgb * .30, .45); }"
var anim := "move"      # "move", эсвэл зураг авахад: idle walk run rest hit1 hit2 hit3 roll hop
var speed := 1.0
var t := 0.0
var vel := 0.0          # урагш хурд (биеийн өндөр/секунд)
var turn := 0.0         # эргэлтийн хурд, градус/секунд
var ph := 0.0           # алхааны үе, 0..1
var act_name := ""
var act_t := 0.0
var hand := [0, 0]   # зүүн, баруун
var armed := false: set = _arm
var look := "deel": set = _wear   # өмссөн төрх: build3d.py-ийн deel эсвэл har тор
var sk: Skeleton3D
var part := {}
var rest := {}
var mat: ShaderMaterial
const WALK := 0.85
const RUN := 2.3
const LEN := {"hit1": 0.44, "hit2": 0.44, "stab": 0.46, "spin": 0.62, "smash": 0.82, "hit3": 0.62, "power": 1.15, "roll": 0.56, "hop": 0.42, "draw": 0.52, "sheath": 1.15, "hurt": 0.36, "down": 1.1, "win": 1.5, "vault": 0.85, "flip": 0.90, "cross": 0.40, "kneel": 0.55, "take": 1.7}
const SNAP := {"smash": [3], "spin": [1]}   # огцом хэсэг (эхэндээ хурдан): анхдагч нь 2, 3 дахь завсар
const SOFT := ["draw", "hit1", "hit2", "stab", "spin", "smash"]   # дараалсан цохилт: өмнөхийнхөө позоос үсрэлтгүй үргэлжилнэ
const UPPER := ["sheath"]   # зөвхөн дээд бие: хөл нь алхсаар байна
var lift := 0.0         # үсрэхэд газраас дээш өндөр
var rise := 0.0         # босоо хурд (үсрэлтийн позод)
var duck := 0.0         # 0..1 суусан
var climb := ""         # "", "ladder", "holds", "rope": position.y-г гаднаас өгнө
var cy := 0.0           # авирсан зам
var P := {}             # энэ кадрын өнцөг: яс -> Vector3
var from := {}          # өмнөх цохилтын сүүлийн поз
var O := Vector3.ZERO   # аарцгийн шилжилт
var air := 0.0          # газраас хөндийрсөн өндөр
var wind := Vector3.ZERO   # салхи (дэлхийн зүг, хүч 0..1): salhi.gd өгнө, дээл үс түүгээр хийснэ
var spr := {}           # пүрш: нэр -> [өнцөг, хурд]
var last_y := 0.0
var face: Face              # царай: face.mood, face.speak(бичвэр)
var hold := {}              # ярианы дохио: яс -> өнцөг (GEST), hold_w жингээр холино
var hold_w := 0.0
var hold_on := false
var tip := Vector3.ZERO     # толгойн нэмэлт эргэлт: ярианд харах зүг, дохих
var land := Callable()   # land.call(x, z) -> газрын өндөр; өгвөл хөл налууг дагана. Дүрийн position.y нь голын доорх газрын өндөр байна

# суух, хэвтэх (kino.gd): place("нэр") руу гөлгөр шилжинэ, place("") бол босно. suu: намхан суудалд хоёр хөлөө дэлгэж, sul: нэг хөлөө урагшлуулж, lie: дээшээ харж хэвтсэн, up: өндийж суусан, lean: нэг өвдөг дээрээ сэлмээ тулсан
var sit := ""; var sit_w := 0.0; var sit_k := 1.0; var sit_v := 1.6; var sit_from := {}
const SIT_ := {
	"suu": {"pelvis": Vector3(-4, 0, 0), "belly": Vector3(8, 0, 0), "chest": Vector3(8, 0, 0), "thighL": Vector3(-78, 0, 50), "shinL": Vector3(106, 0, 0), "footL": Vector3(-14, 0, 0), "thighR": Vector3(-78, 0, -50), "shinR": Vector3(106, 0, 0), "footR": Vector3(-14, 0, 0), "skF": Vector3(-70, 0, 0), "skB": Vector3(4, 0, 0), "skL": Vector3(-30, 0, 44), "skR": Vector3(-30, 0, -44), "uarmL": Vector3(-34, 0, 12), "farmL": Vector3(-30, 0, 0), "uarmR": Vector3(-34, 0, -12), "farmR": Vector3(-30, 0, 0)},
	"sul": {"pelvis": Vector3(-6, 0, 0), "belly": Vector3(6, 0, 0), "chest": Vector3(6, 0, 0), "thighL": Vector3(-84, 0, 26), "shinL": Vector3(72, 0, 0), "footL": Vector3(8, 0, 0), "thighR": Vector3(-80, 0, -50), "shinR": Vector3(112, 0, 0), "footR": Vector3(-14, 0, 0), "skF": Vector3(-72, 0, -6), "skB": Vector3(4, 0, 0), "skL": Vector3(-36, 0, 24), "skR": Vector3(-30, 0, -46), "uarmL": Vector3(-38, 0, 12), "farmL": Vector3(-24, 0, 0), "uarmR": Vector3(-26, 0, -14), "farmR": Vector3(-38, 0, 0)},
	"lie": {"pelvis": Vector3(-86, 0, 6), "belly": Vector3(-4, 0, 0), "chest": Vector3(-4, 0, 0), "head": Vector3(2, 26, 0), "thighL": Vector3(-34, 0, 12), "shinL": Vector3(58, 0, 0), "footL": Vector3(10, 0, 0), "thighR": Vector3(-2, 0, -10), "shinR": Vector3(6, 0, 0), "footR": Vector3(20, 0, -14), "skF": Vector3(-14, 0, 0), "skB": Vector3(0, 0, 0), "skL": Vector3(0, 0, 12), "skR": Vector3(0, 0, -12), "uarmL": Vector3(4, 0, 74), "farmL": Vector3(-20, 0, 0), "uarmR": Vector3(0, 0, -112), "farmR": Vector3(-30, 0, 0)},
	"up": {"pelvis": Vector3(-26, 0, 0), "belly": Vector3(10, 0, 0), "chest": Vector3(12, 0, 0), "head": Vector3(-4, 0, 0), "thighL": Vector3(-96, 0, 14), "shinL": Vector3(92, 0, 0), "footL": Vector3(10, 0, 0), "thighR": Vector3(-62, 0, -18), "shinR": Vector3(20, 0, 0), "footR": Vector3(16, 0, 0), "skF": Vector3(-62, 0, 0), "skB": Vector3(10, 0, 0), "skL": Vector3(-30, 0, 20), "skR": Vector3(-30, 0, -20), "uarmL": Vector3(46, 0, 22), "farmL": Vector3(-8, 0, 0), "handL": Vector3(-50, 0, 0), "uarmR": Vector3(-50, 30, -8), "farmR": Vector3(-116, 0, 0)}}
func place(n: String, v := 1.6) -> void:   # v: секундэд хэдэн удаа шилжих
	if n == "": sit_v = v; sit_k = -1.0; return
	sit_from = P.duplicate(); sit = n; sit_k = 0.0; sit_v = v
func _sitting(d: float) -> void:
	if sit == "": return
	if sit_k < 0.0:
		sit_w = move_toward(sit_w, 0.0, d * sit_v); if sit_w <= 0.0: sit = ""
		return
	sit_k = minf(1.0, sit_k + d * sit_v); sit_w = 1.0
func _seated() -> void:
	var S: Dictionary = SIT_[sit]; var a := sin(t * 1.9) * .8; var k := smoothstep(0.0, 1.0, sit_k) if sit_k >= 0.0 else 1.0; var w := smoothstep(0.0, 1.0, sit_w)
	for b in rest:
		if not S.has(b) and not sit_from.has(b): continue
		var e: Vector3 = S.get(b, Vector3.ZERO if sit_k < 1.0 else P.get(b, Vector3.ZERO)); if b in ["chest", "uarmL", "uarmR"]: e.x += a
		if k < 1.0: e = (sit_from.get(b, Vector3.ZERO) as Vector3).lerp(e, k)
		P[b] = (P.get(b, Vector3.ZERO) as Vector3).lerp(e, w)
func _file() -> String: return "res://d3/jangar.glb"   # munkh3d.gd эдгээрийг өөрчилнө
func _who() -> String: return "jangar"
func _whole() -> Array: return ["body", "deel", "har"]
func _init() -> void:
	var g: Node3D = load(_file()).instantiate(); add_child(g)
	sk = g.find_children("*", "Skeleton3D", true, false)[0]
	mat = ShaderMaterial.new(); mat.shader = Shader.new(); mat.shader.code = TOON; mat.set_shader_parameter("tex", Tex.get_tex())
	var ol := ShaderMaterial.new(); ol.shader = Shader.new(); ol.shader.code = LINE; ol.set_shader_parameter("tex", Tex.get_tex())
	var lined: ShaderMaterial = mat.duplicate(); lined.next_pass = ol
	for m in g.find_children("*", "MeshInstance3D", true, false): m.material_override = lined; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 1.0; part[String(m.name)] = m
	for k in _whole(): part[k].material_override = mat; part[k + '_l'].material_override = ol   # биеийн хүрээ тусдаа, хөнгөн тор
	face = Face.new(_who(), TOON); part.face.material_override = face.mat
	for i in sk.get_bone_count(): rest[sk.get_bone_name(i)] = i
	look = look; _arm(false); pose(); add_to_group("suuder")
# сүүдэр (suuder.gd): биеийн доор том, хөл тус бүрийн доор жижиг
func shade() -> Array:
	var g := sk.global_transform; var h := g * sk.get_bone_global_pose(rest.head).origin; var a := g * sk.get_bone_global_pose(rest.footL).origin; var b := g * sk.get_bone_global_pose(rest.footR).origin; var m := (a + b) / 2; var v := Vector2(h.x - m.x, h.z - m.z); var r := 0.37 * zoom; var lo := minf(a.y, b.y) - 0.055 * zoom
	var L := [[Vector2(m.x, m.z) + v * 0.5, Vector2(r, r + v.length() * 0.5), atan2(v.x, v.y), minf(lo, h.y - 0.15 * zoom), zoom, 0.80]]
	for p: Vector3 in [a, b]: L.append([Vector2(p.x, p.z), Vector2(0.10, 0.13) * zoom, global_rotation.y, p.y - 0.055 * zoom, 0.15 * zoom, 0.55])
	return L
func _wear(v: String) -> void:   # хувцасны бүтэн төрх солих: "deel" цэнхэр, "har" хар сүүдэр, "baatar" хүрэн улаан, алтан хээтэй (deel-ийг шэйдэрээр будна)
	look = v; if part.is_empty(): return
	var u := "deel" if v == "baatar" else v; for k in ["deel", "har"]: part[k].visible = k == u; part[k + "_l"].visible = k == u
	for k in part: if part[k].material_override is ShaderMaterial: part[k].material_override.set_shader_parameter("dye", 1.0 if v == "baatar" else 0.0)
func _arm(v: bool) -> void:
	armed = v; if part.is_empty(): return
	part.sword.visible = v; part.hilt.visible = not v; hand[1] = 1 if v else 0; hands()
func hands() -> void:
	for f in 3: part["handL%d" % f].visible = hand[0] == f; part["handR%d" % f].visible = hand[1] == f
func gesture(g: Dictionary) -> void:   # {} бол гараа буулгана
	hold_on = not g.is_empty(); if hold_on: hold = g
func act(n: String) -> void:
	if n in SOFT and act_name in SOFT: from = P.duplicate(); from.pelvis = Vector3(wrapf(from.get("pelvis", Vector3.ZERO).x, -180, 180), wrapf(from.get("pelvis", Vector3.ZERO).y, -180, 180), from.get("pelvis", Vector3.ZERO).z)
	else: from = {}
	act_name = n; act_t = 0.0
func busy() -> bool: return act_name != ""
func _process(d: float) -> void: step(minf(d, 0.05) * speed)
func step(d: float) -> void:
	t += d; var hz := lerpf(1.15, 1.62, clampf((vel - WALK) / (RUN - WALK), 0.0, 1.0)) * clampf(vel / WALK, 0.55, 1.0); ph = fposmod(ph + d * hz, 1.0) if vel > 0.02 else ph
	_act(d); _sitting(d); face.step(d); hold_w = move_toward(hold_w, 1.0 if hold_on else 0.0, d * 4.5)
	pose(d)

# ---- хувиргалт
func q(b: String, x := 0.0, y := 0.0, z := 0.0) -> void: P[b] = Vector3(x, y, z)
func _act(d: float) -> void:
	if act_name == "": return
	act_t += d; var L: float = LEN[act_name]
	if act_name == "draw" and act_t > L * 0.15 and not armed: armed = true
	if act_name == "sheath" and act_t > L * 0.80 and armed: armed = false
	if act_t >= L:
		if act_name in ["down", "win", "cross", "kneel"]: act_t = L - 0.001
		else: act_name = ""
func pose(d := 0.0) -> void:
	P.clear(); O = Vector3.ZERO; air = 0.0
	match anim:
		"rest": pass
		"idle": _idle()
		"walk": vel = WALK; ph = fposmod(t, 1.0); _walk()
		"run": vel = RUN; ph = fposmod(t, 1.0); _run()
		"move":
			var w := clampf(vel / (WALK * 0.7), 0.0, 1.0); var u := smoothstep(WALK * 1.15, RUN * 0.8, vel)
			if w < 1.0: _idle()
			if w > 0.0: _mix(_walk, w)
			if u > 0.0: _mix(_run, u)
		_: act_name = anim; act_t = clampf(t, 0.0, 0.999) * LEN[anim]; _idle()
	if duck > 0.01: _mix(_duck, duck)
	if climb != "": _climb()
	elif lift > 0.01: _mix(_jump, clampf(lift * 9.0, 0.0, 1.0))
	if sit_w > 0.0: _seated()
	if act_name != "": _action()
	if hold_w > 0.0:
		var hw := smoothstep(0.0, 1.0, hold_w)
		for b in hold: P[b] = (P.get(b, Vector3.ZERO) as Vector3).lerp(hold[b], hw)
	if tip != Vector3.ZERO: P.head = (P.get("head", Vector3.ZERO) as Vector3) + tip
	var f: Vector3 = P.get("uarmR", Vector3.ZERO); q("fur", clampf(f.x * 0.34, -46.0, 16.0), clampf(f.y * 0.22, -16.0, 14.0), clampf(f.z * 0.4, -14.0, 6.0))   # үслэг мөрөвч гарыг хагас дагана
	_cape()
	if d > 0.0: _springs(d)
	for b in rest:
		var e: Vector3 = P.get(b, Vector3.ZERO)
		if spr.has(b): e += spr[b][0]
		sk.set_bone_pose_rotation(rest[b], Quaternion.from_euler(e * (PI / 180.0)))
	if act_name in ["sheath", "draw"] and _who() == "jangar": _saya()
	if climb != "" or act_name == "vault": sk.set_bone_pose_position(rest.pelvis, sk.get_bone_rest(rest.pelvis).origin + O); return
	if land.is_valid() and lift < 0.05 and not act_name in ["roll", "down"] and sit_w < .05: _slope()
	_ground()
# ---- хуй: зүүн гар нь хуйн амыг барьж, сэлэм хуйн тэнхлэгийн дагуу л гулсана. SAYA: гарт байгаа сэлмийг хуйндаа бүрэн орсон байранд нь тавих хувиргалт (загвараас хэмжсэн, алдаагүй)
static var SAYA := Transform3D(Basis(Vector3(-.98546, .11497, -.12511), Vector3(.16632, .80343, -.5717), Vector3(.03478, -.58419, -.81087)), Vector3(-.11458, .2532, .30604))
const ALONG := Vector3(.1001, -.4606, -.8811)   # хуйн амнаас үзүүр рүү
const MOUTH := Vector3(.116, .455, .052)        # зүүн гар барих цэг (загварын тайван байрлалд)
func _gp(i: int) -> Transform3D:   # ясны байрлал араг ясан дотор: эцгүүдээр нь үржүүлнэ (sk.get_bone_global_pose энэ кадрын эргэлтийг хараахан мэдэхгүй байж болно)
	var x := sk.get_bone_pose(i); i = sk.get_bone_parent(i)
	while i >= 0: x = sk.get_bone_pose(i) * x; i = sk.get_bone_parent(i)
	return x
func _reach(s: String, goal: Transform3D, w: float) -> void:   # гарыг goal байранд хүргэнэ: тохой нугална, w: жин
	if w <= 0.001: return
	var u: int = rest["uarm" + s]; var f: int = rest["farm" + s]; var h: int = rest["hand" + s]; var U := _gp(u); var E := _gp(f); var G := _gp(h); var t_ := G.interpolate_with(goal, w); var l1 := U.origin.distance_to(E.origin); var l2 := E.origin.distance_to(G.origin)
	var g := t_.origin - U.origin; var d := clampf(g.length(), absf(l1 - l2) + 0.005, (l1 + l2) * 0.998); var n := g.normalized(); var c := (l1 * l1 + d * d - l2 * l2) / (2.0 * d); var pole := (E.origin - U.origin) + Vector3(0.0, -0.05, -0.05); pole = (pole - n * pole.dot(n)).normalized(); var e := U.origin + n * c + pole * sqrt(maxf(l1 * l1 - c * c, 0.0)); var hand_ := U.origin + n * d
	var bu := Basis(Quaternion((E.origin - U.origin).normalized(), (e - U.origin).normalized())) * U.basis; var pu := _gp(sk.get_bone_parent(u)).basis; sk.set_bone_pose_rotation(u, (pu.inverse() * bu).get_rotation_quaternion())
	E = _gp(f); G = _gp(h); var bf := Basis(Quaternion((G.origin - E.origin).normalized(), (hand_ - E.origin).normalized())) * E.basis; sk.set_bone_pose_rotation(f, (bu.inverse() * bf).get_rotation_quaternion()); sk.set_bone_pose_rotation(h, (bf.inverse() * t_.basis).get_rotation_quaternion())
var saya_off := 0.0                  # шалгалтад: гар зорилгодоо хэр дутсан
func _saya() -> void:
	var f := act_t / float(LEN[act_name]); var w := 0.0; var x := 0.0; var l := 0.0   # w баруун гар, l зүүн гар, x сэлмийн хуйнаас гарсан урт
	if act_name == "sheath": w = smoothstep(0.26, 0.44, f) * (1.0 - smoothstep(0.84, 0.98, f)); x = 0.27 * (1.0 - smoothstep(0.46, 0.80, f)); l = smoothstep(0.08, 0.30, f) * (1.0 - smoothstep(0.86, 1.0, f))
	else: w = smoothstep(0.0, 0.10, f) * (1.0 - smoothstep(0.27, 0.36, f)); x = 0.27 * smoothstep(0.13, 0.27, f); l = smoothstep(0.0, 0.10, f) * (1.0 - smoothstep(0.30, 0.48, f))
	var S := _gp(rest.scab) * sk.get_bone_global_rest(rest.scab).affine_inverse()
	var L := _gp(rest.handL); var m := S * MOUTH; _reach("L", Transform3D(L.basis, m + L.basis * Vector3(0.0, 0.052, -0.02)), l)
	var R := S * Transform3D(Basis(), -ALONG * x) * SAYA * sk.get_bone_global_rest(rest.handR); _reach("R", R, w); saya_off = _gp(rest.handR).origin.distance_to(R.origin) if w > 0.99 else 0.0
# мөрний нөмрөг: хоёр тал нь гараа, ар нь биеийн бөхийлтийг дагана
func _cape() -> void:
	for k in ["L", "R"]:
		var a: Vector3 = P.get("uarm" + k, Vector3.ZERO); var m := 1.0 if k == "L" else -1.0
		q("cap" + k, clampf(a.x * 0.80, -140.0, 45.0), a.y * 0.6, clampf(a.z * m, -10.0, 90.0) * 0.8 * m)
	var bend: float = P.get("chest", Vector3.ZERO).x + P.get("belly", Vector3.ZERO).x + P.get("pelvis", Vector3.ZERO).x; q("capB", clampf(-bend * 0.35, -30.0, 12.0))
func _mix(f: Callable, w: float) -> void:
	var A := P.duplicate(); var o := O; var a := air; P = {}; O = Vector3.ZERO; air = 0.0; f.call()
	for b in A: P[b] = (A[b] as Vector3).lerp(P.get(b, Vector3.ZERO), w)
	for b in P: if not A.has(b): P[b] = (P[b] as Vector3) * w
	O = o.lerp(O, w); air = lerpf(a, air, w)
# налуу дээр: дээд талын хөлийг нугалж, улыг налуугийн өнцгөөр тавина
func _slope() -> void:
	var f := global_basis.z; f.y = 0.0; f = f.normalized(); var c := global_position; var h0: float = land.call(c.x, c.z); land0 = h0; var gy := []; var W := []
	for s in ["footL", "footR"]:
		var p := sk.global_transform * sk.get_bone_global_pose(rest[s]).origin; W.append(p); gy.append((_land(p.x, p.z) - h0) / zoom)
	var lo := minf(gy[0], gy[1]); var am := 0.0; var hi := 0.0
	for i in 2:
		var k: String = ["L", "R"][i]; var p: Vector3 = W[i]; var up := rad_to_deg(atan((_land(p.x + f.x * 0.08, p.z + f.z * 0.08) - _land(p.x - f.x * 0.08, p.z - f.z * 0.08)) / 0.16))
		var a := rad_to_deg(acos(clampf(1.0 - (gy[i] - lo) / 0.34, 0.3, 1.0))); am = maxf(am, a); hi = minf(hi, (P.get("thigh" + k, Vector3.ZERO) as Vector3).x - a); var on: float = 1.0 - clampf((p.y - minf(W[0].y, W[1].y)) / 0.10, 0.0, 1.0) * 0.6
		for w in [["thigh" + k, -a], ["shin" + k, a * 2.0], ["foot" + k, -a - up * on]]:
			var e: Vector3 = P.get(w[0], Vector3.ZERO) + Vector3(w[1], 0, 0); sk.set_bone_pose_rotation(rest[w[0]], Quaternion.from_euler(e * (PI / 180.0)))
	# нугарсан өвдөг хормойгоор цухуйхгүй: урд хормой хамгийн өндөр гуяыг дагана
	var e: Vector3 = P.get("skF", Vector3.ZERO) + (spr.skF[0] if spr.has("skF") else Vector3.ZERO); if am > 2.0: e.x = clampf(minf(e.x, (hi + 3.0) * 0.85), -62.0, 40.0)
	sk.set_bone_pose_rotation(rest.skF, Quaternion.from_euler(e * (PI / 180.0)))
func _low(p: Vector3) -> float:   # цэгийн газраас дээших өндөр
	if not land.is_valid(): return p.y
	var w := sk.global_transform * p; land0 = land.call(global_position.x, global_position.z); return (w.y - _land(w.x, w.z)) / zoom
var land0 := 0.0
var zoom := 1.0             # дүрийн хэмжээ (Мөнх 0.74): хөлийн өндрийг дэлхийн хэмжээнээс буцаан бодно
func _land(x: float, z: float) -> float: var g: float = land.call(x, z); return g if absf(g - land0) < 0.45 else land0   # хадны ирмэгийг тооцохгүй
# хамгийн доод хөлийн улыг газарт хүргэнэ: хөл газраас хөндийрөхгүй, шигдэхгүй
func _ground() -> void:
	var b: int = rest.pelvis; var base := sk.get_bone_rest(b).origin; sk.set_bone_pose_position(b, base + O); var lo := 9.0
	for s in ["footL", "footR"]:
		var g := sk.get_bone_global_pose(rest[s])
		for p in [Vector3(0, -0.055, -0.05), Vector3(0, -0.055, 0.125)]: lo = minf(lo, _low(g * p))
	if act_name in ["roll", "down"]:   # өнхрөх, унахад толгой, нуруу, суудал ч газарт хүрнэ
		for w in [["head", Vector3(0, 0.25, -0.04)], ["head", Vector3(0, 0.16, -0.13)], ["chest", Vector3(0, 0.10, -0.09)], ["chest", Vector3(0, 0.0, -0.09)], ["pelvis", Vector3(0, 0.0, -0.09)], ["farmL", Vector3(0, -0.05, 0)], ["farmR", Vector3(0, -0.05, 0)]]: lo = minf(lo, _low(sk.get_bone_global_pose(rest[w[0]]) * (w[1] as Vector3)))
	elif sit_w > 0.0:
		for w in [["pelvis", Vector3(0, -.062, -.075)], ["pelvis", Vector3(.06, -.062, -.05)], ["pelvis", Vector3(-.06, -.062, -.05)], ["pelvis", Vector3(0, .0, -.085)], ["chest", Vector3(0, .05, -.09)], ["head", Vector3(0, .16, -.12)]] if sit in ["lie", "up"] else []: lo = minf(lo, _low(sk.get_bone_global_pose(rest[w[0]]) * (w[1] as Vector3)))
	var to := base + O + Vector3(0, air - lo + lift, 0)
	if act_name == "flip":   # агаарт хөлөөр биш, биеийн төвөөр (аарцгаас дээш) эргэнэ
		var f := act_t / LEN.flip; var c := Vector3(0, 0.12, 0.05); var mid := base + O + Vector3(0, lift, 0) + c - Quaternion.from_euler(Vector3(deg_to_rad((P.pelvis as Vector3).x), 0, 0)) * c
		to = to.lerp(mid, smoothstep(0.04, 0.20, f) * (1.0 - smoothstep(0.74, 0.90, f)))
	sk.set_bone_pose_position(b, to)

# ---- зогсох, алхах, гүйх
func _idle() -> void:
	var a := sin(t * 2.4); var b := sin(t * 2.4 - 0.9)
	q("pelvis", 0, 0 if not armed else -14); q("chest", a * 0.9, 0 if not armed else -10); q("head", -a * 0.6, b * 1.5 + (0.0 if not armed else 22.0))
	q("uarmL", 0, 0, 3.0 + a * 1.2); q("uarmR", 0 if not armed else -12, 0, -3.0 - a * 1.2); q("farmL", -8 if not armed else -40); q("farmR", -8 if not armed else -34); q("handR", 0 if not armed else 18)
	if armed: q("thighL", -14, 8, 5); q("shinL", 16); q("footL", -2); q("thighR", 6, -10, -6); q("shinR", 14); q("footR", -20 + 2)
	q("tail1", b * 2.0); q("tail2", b * 3.0, 0, a * 1.5); q("tail3", b * 4.0, 0, a * 2.0); q("rib1", b * 2.0, a * 3.0); q("rib2", b * 4.0, a * 5.0); q("sash2", 0, 0, b * 2.0)
func _walk() -> void:
	var s := sin(ph * TAU); var c := cos(ph * TAU)
	q("pelvis", 2, s * 6.0, c * 1.5); q("belly", 1, -s * 4.0, -c * 1.0); q("chest", 1.5, -s * 7.0); q("head", -4, s * 5.0)
	for k in [["L", s, c, 1.0], ["R", -s, -c, -1.0]]:   # k1 > 0: хөл урагш, k2 > 0: урагш хөдөлж буй
		var lift := maxf(0.0, k[2]); q("thigh" + k[0], -k[1] * 25.0 - 4.0 - lift * 9.0); q("shin" + k[0], 6.0 + lift * 40.0 + maxf(0.0, -k[1]) * 8.0); q("foot" + k[0], -k[1] * 14.0 * (1.0 if k[1] > 0.0 else -0.9) - lift * 6.0)
		q("uarm" + k[0], k[1] * 24.0, 0, 4.0 * k[3]); q("farm" + k[0], -16.0 + k[1] * 8.0)
	if armed: P.uarmR = P.uarmR * 0.4 + Vector3(-10, 0, -4); q("farmR", -34); q("handR", 20)
	var st := absf(s); q("skF", -3.0 - st * 15.0); q("skB", 4.0 + st * 10.0); q("skL", -s * 5.0, 0, 3); q("skR", s * 5.0, 0, -3); q("scab", s * 3.0)
func _duck() -> void:
	var s := sin(ph * TAU) * clampf(vel / 0.4, 0.0, 1.0); var c := cos(ph * TAU) * clampf(vel / 0.4, 0.0, 1.0)
	q("pelvis", 24, s * 5.0); q("belly", 12); q("chest", 10, -s * 6.0); q("head", -36, s * 3.0)
	for k in [["L", s, c, 1.0], ["R", -s, -c, -1.0]]:
		var up := maxf(0.0, k[2]); q("thigh" + k[0], -104.0 - k[1] * 14.0 - up * 6.0, 0, 9.0 * k[3]); q("shin" + k[0], 116.0 - k[1] * 10.0 + up * 10.0); q("foot" + k[0], -38.0 + k[1] * 14.0); q("uarm" + k[0], -26.0 + k[1] * 12.0, 0, 12.0 * k[3]); q("farm" + k[0], -62.0)
	if armed: q("farmR", -40); q("handR", 30)
	q("skF", -72); q("skB", 10); q("skL", -22, 0, 14); q("skR", -22, 0, -14)
func _jump() -> void:
	var f := clampf(rise / 3.4, -1.0, 1.0); var up := maxf(0.0, f); var dn := maxf(0.0, -f)
	q("pelvis", 6 + dn * 6); q("chest", 2 - up * 8); q("head", -6 + up * 4 - dn * 10)
	q("thighL", -52 + dn * 22, 0, 4); q("shinL", 62 - dn * 30); q("footL", 20 - dn * 14); q("thighR", -4 - dn * 18, 0, -4); q("shinR", 46 - dn * 6); q("footR", 28 - dn * 24)
	q("uarmL", -70 * up + 10, 0, 30 + dn * 50); q("farmL", -40); q("uarmR", -60 * up + 10, 0, -30 - dn * 50); q("farmR", -40); if armed: q("handR", 40, -40)
	q("skF", -26 - dn * 22); q("skB", 16 + dn * 26); q("skL", 0, 0, 10 + dn * 14); q("skR", 0, 0, -10 - dn * 14)
# авирах: гар хөлөө ээлжлэн зөөнө. cy замаас үе нь гарна
func _climb() -> void:
	P = {}; O = Vector3.ZERO; air = 0.0; var w := cy * TAU / (0.45 if climb != "rope" else 0.40); var s := sin(w); var c := cos(w); var rope := climb == "rope"; var rock := climb == "holds"
	q("pelvis", -4 if not rope else 4, 0, s * 4.0); q("chest", -4, s * 6.0, -s * 4.0); q("head", -20 + (6 if rope else 0), -s * 4.0)
	for k in [["L", s, c, 1.0], ["R", -s, -c, -1.0]]:
		var m: float = k[3]; var hi: float = k[1] * 0.5 + 0.5
		q("uarm" + k[0], -118.0 - hi * 42.0, 0, (-13.0 if rope else (16.0 if rock else 2.0)) * m); q("farm" + k[0], -52.0 + hi * 42.0); q("hand" + k[0], -10)
		var lo := 1.0 - hi; q("thigh" + k[0], -34.0 - lo * 48.0, 0, (4.0 if rope else (22.0 if rock else 5.0)) * m); q("shin" + k[0], 44.0 + lo * 50.0); q("foot" + k[0], -8.0 - lo * 6.0 + (22.0 if rope else 0.0))
	if rope: q("thighL", -62 - s * 18, 0, 5); q("shinL", 92 + s * 16); q("footL", 20); q("thighR", -52 - s * 18, 0, -5); q("shinR", 84 + s * 16); q("footR", 26)
	q("skF", minf(P.thighL.x, P.thighR.x) * 0.72); q("skB", 6); q("skL", -10, 0, 8); q("skR", -10, 0, -8)
func _run() -> void:
	var s := sin(ph * TAU); var c := cos(ph * TAU)
	q("pelvis", 9, s * 9.0, c * 2.0); q("belly", 5, -s * 6.0); q("chest", 7, -s * 13.0); q("head", -17, s * 9.0)
	for k in [["L", s, c, 1.0], ["R", -s, -c, -1.0]]:
		var lift := maxf(0.0, k[2]); q("thigh" + k[0], -k[1] * 48.0 - 12.0 - lift * 10.0); q("shin" + k[0], 16.0 + 74.0 * maxf(0.0, k[2] * 0.85 - k[1] * 0.35) + 10.0 * maxf(0.0, -k[1])); q("foot" + k[0], (10.0 if k[1] > 0.0 else 26.0) * -k[1] + lift * 14.0)
		q("uarm" + k[0], k[1] * 48.0 + 8.0, 0, 8.0 * k[3]); q("farm" + k[0], -78.0 + k[1] * 14.0)
	if armed: P.uarmR = Vector3(18.0 - s * 20.0, 0, -14); q("farmR", -30); q("handR", 40)
	var st := absf(s); q("skF", -14.0 - st * 26.0); q("skB", 20.0 + st * 16.0); q("skL", 4.0 - s * 8.0, 0, 8); q("skR", 4.0 + s * 8.0, 0, -8); q("scab", s * 5.0); air = maxf(0.0, st - 0.55) * 0.085

# ---- үйлдлүүд: [хугацааны хувь, {яс: өнцөг}]; "o" аарцгийн шилжилт, "a" газраас өндөр
const ACT := {
	"take": [   # нэг өвдөг дээрээ сууж, газраас хоёр гараараа юм авна (nuuts.gd)
		[0.0, {}],
		[0.28, {"pelvis": Vector3(20, 0, 0), "belly": Vector3(16, 0, 0), "chest": Vector3(16, 0, 0), "head": Vector3(-6, 0, 0), "uarmR": Vector3(-66, 8, -4), "farmR": Vector3(-16, 0, 0), "uarmL": Vector3(-66, -8, 4), "farmL": Vector3(-16, 0, 0), "thighL": Vector3(-96, 0, 6), "shinL": Vector3(88, 0, 0), "thighR": Vector3(0, 0, -4), "shinR": Vector3(96, 0, 0)}],
		[0.44, {"pelvis": Vector3(22, 0, 0), "belly": Vector3(18, 0, 0), "chest": Vector3(18, 0, 0), "head": Vector3(-4, 0, 0), "uarmR": Vector3(-68, 12, 2), "farmR": Vector3(-18, 0, 0), "uarmL": Vector3(-68, -12, -2), "farmL": Vector3(-18, 0, 0), "thighL": Vector3(-96, 0, 6), "shinL": Vector3(88, 0, 0), "thighR": Vector3(0, 0, -4), "shinR": Vector3(96, 0, 0)}],
		[0.70, {"pelvis": Vector3(2, 0, 0), "chest": Vector3(4, 0, 0), "head": Vector3(18, 0, 0), "uarmR": Vector3(-34, 14, 0), "farmR": Vector3(-66, 0, 0), "uarmL": Vector3(-34, -14, 0), "farmL": Vector3(-66, 0, 0), "thighL": Vector3(-6, 0, 4), "shinL": Vector3(10, 0, 0), "thighR": Vector3(-4, 0, -4), "shinR": Vector3(8, 0, 0)}],
		[0.86, {"pelvis": Vector3(2, 0, 0), "chest": Vector3(4, 0, 0), "head": Vector3(18, 0, 0), "uarmR": Vector3(-34, 14, 0), "farmR": Vector3(-66, 0, 0), "uarmL": Vector3(-34, -14, 0), "farmL": Vector3(-66, 0, 0), "thighL": Vector3(-6, 0, 4), "shinL": Vector3(10, 0, 0), "thighR": Vector3(-4, 0, -4), "shinR": Vector3(8, 0, 0)}],
		[1.0, {}]],
	"hit1": [   # 1-р цохилт: баруун мөрнөөс зүүн доош ташуу
		[0.0, {}],
		[0.24, {"pelvis": Vector3(-2, -30, 0), "belly": Vector3(-4, -16, 0), "chest": Vector3(-8, -34, 6), "head": Vector3(4, 66, 0), "uarmR": Vector3(-128, -34, -34), "farmR": Vector3(-74, 0, 0), "handR": Vector3(-6, 0, 0), "uarmL": Vector3(-64, 16, 10), "farmL": Vector3(-52, 0, 0), "thighL": Vector3(-34, 0, 5), "shinL": Vector3(40, 0, 0), "footL": Vector3(-8, 0, 0), "thighR": Vector3(10, -14, -10), "shinR": Vector3(30, 0, 0), "footR": Vector3(-38, 0, 0)}],
		[0.46, {"pelvis": Vector3(14, 30, 0), "belly": Vector3(8, 16, 0), "chest": Vector3(12, 30, -6), "head": Vector3(-24, -56, 0), "uarmR": Vector3(-52, 42, 0), "farmR": Vector3(-8, 0, 0), "handR": Vector3(84, 0, 0), "uarmL": Vector3(44, 0, 34), "farmL": Vector3(-40, 0, 0), "thighL": Vector3(-64, 0, 6), "shinL": Vector3(54, 0, 0), "footL": Vector3(-2, 0, 0), "thighR": Vector3(30, -10, -6), "shinR": Vector3(16, 0, 0), "footR": Vector3(-26, 0, 0)}],
		[0.70, {"pelvis": Vector3(14, 36, 0), "belly": Vector3(8, 18, 0), "chest": Vector3(12, 36, -6), "head": Vector3(-24, -64, 0), "uarmR": Vector3(-30, 62, 0), "farmR": Vector3(-20, 0, 0), "handR": Vector3(70, 0, 0), "uarmL": Vector3(40, 0, 32), "farmL": Vector3(-44, 0, 0), "thighL": Vector3(-58, 0, 6), "shinL": Vector3(52, 0, 0), "footL": Vector3(-4, 0, 0), "thighR": Vector3(26, -10, -6), "shinR": Vector3(18, 0, 0), "footR": Vector3(-26, 0, 0)}],
		[1.0, {}]],
	"hit2": [   # 2-р цохилт: зүүн доороос баруун дээш огцом өргөнө
		[0.0, {"pelvis": Vector3(12, 34, 0), "chest": Vector3(10, 34, 0), "head": Vector3(-20, -60, 0), "uarmR": Vector3(-30, 62, 0), "farmR": Vector3(-30, 0, 0), "handR": Vector3(60, 0, 0)}],
		[0.20, {"pelvis": Vector3(18, 36, 0), "belly": Vector3(10, 18, 0), "chest": Vector3(14, 36, -8), "head": Vector3(-32, -64, 0), "uarmR": Vector3(-10, 64, 0), "farmR": Vector3(-34, 0, 0), "handR": Vector3(56, 0, 0), "uarmL": Vector3(26, 0, 26), "farmL": Vector3(-60, 0, 0), "thighL": Vector3(-62, 0, 6), "shinL": Vector3(82, 0, 0), "footL": Vector3(-20, 0, 0), "thighR": Vector3(-24, -10, -6), "shinR": Vector3(74, 0, 0), "footR": Vector3(-48, 0, 0)}],
		[0.45, {"pelvis": Vector3(-6, -30, 0), "belly": Vector3(-8, -16, 0), "chest": Vector3(-14, -34, 8), "head": Vector3(6, 60, 0), "uarmR": Vector3(-150, -34, -16), "farmR": Vector3(-6, 0, 0), "handR": Vector3(84, 0, 0), "uarmL": Vector3(-8, 0, 52), "farmL": Vector3(-46, 0, 0), "thighR": Vector3(-40, -6, -6), "shinR": Vector3(30, 0, 0), "footR": Vector3(2, 0, 0), "thighL": Vector3(18, 8, 8), "shinL": Vector3(8, 0, 0), "footL": Vector3(-12, 0, 0), "a": Vector3(0, 0.03, 0)}],
		[0.68, {"pelvis": Vector3(-5, -36, 0), "belly": Vector3(-8, -18, 0), "chest": Vector3(-14, -38, 8), "head": Vector3(6, 68, 0), "uarmR": Vector3(-164, -60, -22), "farmR": Vector3(-24, 0, 0), "handR": Vector3(62, 0, 0), "uarmL": Vector3(-6, 0, 48), "farmL": Vector3(-48, 0, 0), "thighR": Vector3(-34, -6, -6), "shinR": Vector3(30, 0, 0), "footR": Vector3(0, 0, 0), "thighL": Vector3(16, 8, 8), "shinL": Vector3(12, 0, 0), "footL": Vector3(-26, 0, 0)}],
		[1.0, {}]],
	"stab": [   # 3-р цохилт: сэлмээ татаж аваад урагш шургаж хатгана
		[0.0, {}],
		[0.28, {"pelvis": Vector3(4, -40, 0), "belly": Vector3(4, -14, 0), "chest": Vector3(4, -26, 0), "head": Vector3(-10, 68, 0), "uarmR": Vector3(52, 44, -14), "farmR": Vector3(-104, 0, 0), "handR": Vector3(54, 20, 0), "uarmL": Vector3(-88, 34, 0), "farmL": Vector3(-14, 0, 0), "thighL": Vector3(-52, 24, 8), "shinL": Vector3(62, 0, 0), "footL": Vector3(-12, 0, 0), "thighR": Vector3(-10, -16, -12), "shinR": Vector3(56, 0, 0), "footR": Vector3(-44, 0, 0)}],
		[0.42, {"pelvis": Vector3(20, 34, 0), "belly": Vector3(10, 12, 0), "chest": Vector3(12, 22, 0), "head": Vector3(-34, -58, 0), "uarmR": Vector3(-122, -52, 0), "farmR": Vector3(-4, 0, 0), "handR": Vector3(88, 0, 0), "uarmL": Vector3(62, 0, 40), "farmL": Vector3(-18, 0, 0), "thighR": Vector3(-104, -26, -4), "shinR": Vector3(80, 0, 0), "footR": Vector3(-4, 0, 0), "thighL": Vector3(40, 10, 6), "shinL": Vector3(8, 0, 0), "footL": Vector3(-28, 0, 0)}],
		[0.68, {"pelvis": Vector3(21, 36, 0), "belly": Vector3(10, 13, 0), "chest": Vector3(12, 24, 0), "head": Vector3(-34, -62, 0), "uarmR": Vector3(-124, -56, 0), "farmR": Vector3(-3, 0, 0), "handR": Vector3(86, 0, 0), "uarmL": Vector3(58, 0, 36), "farmL": Vector3(-20, 0, 0), "thighR": Vector3(-106, -26, -4), "shinR": Vector3(84, 0, 0), "footR": Vector3(-6, 0, 0), "thighL": Vector3(38, 10, 6), "shinL": Vector3(10, 0, 0), "footL": Vector3(-28, 0, 0)}],
		[1.0, {}]],
	"spin": [   # 4-р цохилт: бүтэн эргэж тойруулж цавчина (эргэлт нь _action-д)
		[0.0, {}],
		[0.18, {"pelvis": Vector3(8, -46, 0), "belly": Vector3(6, -16, 0), "chest": Vector3(8, -30, 0), "head": Vector3(-16, 64, 0), "uarmR": Vector3(-4, -30, -66), "farmR": Vector3(-30, 0, 0), "handR": Vector3(70, 0, 0), "uarmL": Vector3(-60, -30, 10), "farmL": Vector3(-70, 0, 0), "thighL": Vector3(-54, 0, 10), "shinL": Vector3(74, 0, 0), "footL": Vector3(-20, 0, 0), "thighR": Vector3(-26, -10, -14), "shinR": Vector3(70, 0, 0), "footR": Vector3(-44, 0, 0)}],
		[0.44, {"pelvis": Vector3(6, -14, 0), "chest": Vector3(6, 10, 0), "a": Vector3(0, 0.05, 0), "belly": Vector3(4, 6, 0), "head": Vector3(-10, 10, 0), "uarmR": Vector3(-10, 10, -84), "farmR": Vector3(-6, 0, 0), "handR": Vector3(88, 0, 0), "uarmL": Vector3(-6, 0, 74), "farmL": Vector3(-34, 0, 0), "thighL": Vector3(-44, 0, 16), "shinL": Vector3(58, 0, 0), "footL": Vector3(-14, 0, 0), "thighR": Vector3(-22, 0, -18), "shinR": Vector3(50, 0, 0), "footR": Vector3(-26, 0, 0)}],
		[0.80, {"pelvis": Vector3(10, 20, 0), "chest": Vector3(8, 24, 0), "belly": Vector3(4, 6, 0), "head": Vector3(-10, 10, 0), "uarmR": Vector3(-10, 10, -84), "farmR": Vector3(-6, 0, 0), "handR": Vector3(88, 0, 0), "uarmL": Vector3(-6, 0, 74), "farmL": Vector3(-34, 0, 0), "thighL": Vector3(-44, 0, 16), "shinL": Vector3(58, 0, 0), "footL": Vector3(-14, 0, 0), "thighR": Vector3(-22, 0, -18), "shinR": Vector3(50, 0, 0), "footR": Vector3(-26, 0, 0)}],
		[1.0, {}]],
	"smash": [   # 5-р цохилт: сууж түүшээд өндөр үсэрч, дээрээс буулгана
		[0.0, {}],
		[0.14, {"pelvis": Vector3(20, -10, 0), "belly": Vector3(12, 0, 0), "chest": Vector3(10, -10, 0), "head": Vector3(-34, 16, 0), "uarmR": Vector3(20, 0, -24), "farmR": Vector3(-50, 0, 0), "handR": Vector3(40, 0, 0), "uarmL": Vector3(30, 0, 24), "farmL": Vector3(-50, 0, 0), "thighL": Vector3(-78, 0, 8), "shinL": Vector3(100, 0, 0), "footL": Vector3(-24, 0, 0), "thighR": Vector3(-60, -6, -10), "shinR": Vector3(100, 0, 0), "footR": Vector3(-44, 0, 0)}],
		[0.34, {"a": Vector3(0, 0.26, 0), "pelvis": Vector3(-14, -6, 0), "belly": Vector3(-14, 0, 0), "chest": Vector3(-20, -6, 0), "head": Vector3(26, 10, 0), "uarmR": Vector3(-172, 10, 0), "farmR": Vector3(-58, 0, 0), "handR": Vector3(16, 0, 0), "uarmL": Vector3(-164, -10, 0), "farmL": Vector3(-62, 0, 0), "thighL": Vector3(-66, 0, 8), "shinL": Vector3(104, 0, 0), "footL": Vector3(20, 0, 0), "thighR": Vector3(-14, -6, -10), "shinR": Vector3(98, 0, 0), "footR": Vector3(28, 0, 0)}],
		[0.46, {"a": Vector3(0, 0.3, 0), "pelvis": Vector3(-14, -6, 0), "belly": Vector3(-14, 0, 0), "chest": Vector3(-24, -6, 0), "head": Vector3(26, 10, 0), "uarmR": Vector3(-180, 10, 0), "farmR": Vector3(-58, 0, 0), "handR": Vector3(16, 0, 0), "uarmL": Vector3(-164, -10, 0), "farmL": Vector3(-62, 0, 0), "thighL": Vector3(-66, 0, 8), "shinL": Vector3(104, 0, 0), "footL": Vector3(20, 0, 0), "thighR": Vector3(-14, -6, -10), "shinR": Vector3(98, 0, 0), "footR": Vector3(28, 0, 0)}],
		[0.56, {"pelvis": Vector3(34, 4, 0), "belly": Vector3(20, 0, 0), "chest": Vector3(20, 4, 0), "head": Vector3(-54, -8, 0), "uarmR": Vector3(-114, 12, 0), "farmR": Vector3(-12, 0, 0), "handR": Vector3(62, 0, 0), "uarmL": Vector3(-104, -16, 0), "farmL": Vector3(-30, 0, 0), "thighL": Vector3(-116, 0, 10), "shinL": Vector3(108, 0, 0), "footL": Vector3(-20, 0, 0), "thighR": Vector3(-10, -8, -12), "shinR": Vector3(72, 0, 0), "footR": Vector3(-44, 0, 0)}],
		[0.80, {"pelvis": Vector3(33, 4, 0), "belly": Vector3(20, 0, 0), "chest": Vector3(20, 4, 0), "head": Vector3(-54, -8, 0), "uarmR": Vector3(-114, 12, 0), "farmR": Vector3(-12, 0, 0), "handR": Vector3(62, 0, 0), "uarmL": Vector3(-104, -16, 0), "farmL": Vector3(-30, 0, 0), "thighL": Vector3(-114, 0, 10), "shinL": Vector3(108, 0, 0), "footL": Vector3(-20, 0, 0), "thighR": Vector3(-10, -8, -12), "shinR": Vector3(72, 0, 0), "footR": Vector3(-44, 0, 0)}],
		[1.0, {}]],
	"hit3": [   # үсэрч дээрээс доош (Хонгор ашиглана)
		[0.0, {}],
		[0.30, {"a": Vector3(0, 0.10, 0), "pelvis": Vector3(-10, -10, 0), "belly": Vector3(-8, 0, 0), "chest": Vector3(-14, -8, 0), "head": Vector3(14, 14, 0), "uarmR": Vector3(-176, 8, 0), "farmR": Vector3(-52, 0, 0), "handR": Vector3(10, 0, 0), "uarmL": Vector3(-160, -8, 0), "farmL": Vector3(-56, 0, 0), "thighL": Vector3(-50, 0, 4), "shinL": Vector3(70, 0, 0), "footL": Vector3(16, 0, 0), "thighR": Vector3(10, -6, -6), "shinR": Vector3(56, 0, 0), "footR": Vector3(20, 0, 0)}],
		[0.40, {"a": Vector3(0, 0.12, 0), "pelvis": Vector3(-8, -8, 0), "belly": Vector3(-8, 0, 0), "chest": Vector3(-16, -8, 0), "head": Vector3(16, 12, 0), "uarmR": Vector3(-182, 8, 0), "farmR": Vector3(-56, 0, 0), "handR": Vector3(8, 0, 0), "uarmL": Vector3(-166, -8, 0), "farmL": Vector3(-60, 0, 0), "thighL": Vector3(-54, 0, 4), "shinL": Vector3(66, 0, 0), "footL": Vector3(14, 0, 0), "thighR": Vector3(12, -6, -6), "shinR": Vector3(50, 0, 0), "footR": Vector3(20, 0, 0)}],
		[0.56, {"pelvis": Vector3(24, 6, 0), "belly": Vector3(14, 0, 0), "chest": Vector3(16, 4, 0), "head": Vector3(-38, -8, 0), "uarmR": Vector3(-52, 14, 0), "farmR": Vector3(-14, 0, 0), "handR": Vector3(50, 0, 0), "uarmL": Vector3(-46, -14, 0), "farmL": Vector3(-34, 0, 0), "thighL": Vector3(-88, 0, 6), "shinL": Vector3(74, 0, 0), "footL": Vector3(-10, 0, 0), "thighR": Vector3(14, -8, -8), "shinR": Vector3(40, 0, 0), "footR": Vector3(-34, 0, 0)}],
		[0.76, {"pelvis": Vector3(24, 6, 0), "belly": Vector3(15, 0, 0), "chest": Vector3(17, 4, 0), "head": Vector3(-40, -8, 0), "uarmR": Vector3(-46, 14, 0), "farmR": Vector3(-14, 0, 0), "handR": Vector3(46, 0, 0), "uarmL": Vector3(-40, -14, 0), "farmL": Vector3(-34, 0, 0), "thighL": Vector3(-90, 0, 6), "shinL": Vector3(78, 0, 0), "footL": Vector3(-12, 0, 0), "thighR": Vector3(12, -8, -8), "shinR": Vector3(44, 0, 0), "footR": Vector3(-36, 0, 0)}],
		[1.0, {}]],
	"power": [   # хүчтэй цохилт (power.gd): сэлмээ өргөж гэрэл цуглуулаад, үсэрч дээрээс буулгана
		[0.0, {}],
		[0.18, {"pelvis": Vector3(-8, -8, 0), "belly": Vector3(-8, 0, 0), "chest": Vector3(-16, -8, 0), "head": Vector3(16, 12, 0), "uarmR": Vector3(-182, 8, 0), "farmR": Vector3(-56, 0, 0), "handR": Vector3(8, 0, 0), "uarmL": Vector3(-166, -8, 0), "farmL": Vector3(-60, 0, 0), "thighL": Vector3(-34, 0, 8), "shinL": Vector3(44, 0, 0), "footL": Vector3(-10, 0, 0), "thighR": Vector3(10, -10, -10), "shinR": Vector3(30, 0, 0), "footR": Vector3(-40, 0, 0)}],
		[0.44, {"a": Vector3(0, 0.12, 0), "pelvis": Vector3(-8, -8, 0), "belly": Vector3(-8, 0, 0), "chest": Vector3(-16, -8, 0), "head": Vector3(16, 12, 0), "uarmR": Vector3(-182, 8, 0), "farmR": Vector3(-56, 0, 0), "handR": Vector3(8, 0, 0), "uarmL": Vector3(-166, -8, 0), "farmL": Vector3(-60, 0, 0), "thighL": Vector3(-54, 0, 4), "shinL": Vector3(66, 0, 0), "footL": Vector3(14, 0, 0), "thighR": Vector3(12, -6, -6), "shinR": Vector3(50, 0, 0), "footR": Vector3(20, 0, 0)}],
		[0.56, {"pelvis": Vector3(24, 6, 0), "belly": Vector3(14, 0, 0), "chest": Vector3(16, 4, 0), "head": Vector3(-38, -8, 0), "uarmR": Vector3(-52, 14, 0), "farmR": Vector3(-14, 0, 0), "handR": Vector3(50, 0, 0), "uarmL": Vector3(-46, -14, 0), "farmL": Vector3(-34, 0, 0), "thighL": Vector3(-88, 0, 6), "shinL": Vector3(74, 0, 0), "footL": Vector3(-10, 0, 0), "thighR": Vector3(14, -8, -8), "shinR": Vector3(40, 0, 0), "footR": Vector3(-34, 0, 0)}],
		[0.78, {"pelvis": Vector3(24, 6, 0), "belly": Vector3(15, 0, 0), "chest": Vector3(17, 4, 0), "head": Vector3(-40, -8, 0), "uarmR": Vector3(-46, 14, 0), "farmR": Vector3(-14, 0, 0), "handR": Vector3(46, 0, 0), "uarmL": Vector3(-40, -14, 0), "farmL": Vector3(-34, 0, 0), "thighL": Vector3(-90, 0, 6), "shinL": Vector3(78, 0, 0), "footL": Vector3(-12, 0, 0), "thighR": Vector3(12, -8, -8), "shinR": Vector3(44, 0, 0), "footR": Vector3(-36, 0, 0)}],
		[1.0, {}]],
	"draw": [   # хуйнаас сугалж, шууд зүүнээс баруун тийш цавчина
		[0.0, {}],
		[0.20, {"pelvis": Vector3(8, 24, 0), "belly": Vector3(6, 12, 0), "chest": Vector3(8, 22, 0), "head": Vector3(-12, -44, 0), "uarmR": Vector3(3, 80, -11), "farmR": Vector3(-81, 0, 0), "handR": Vector3(44, 80, -32), "uarmL": Vector3(16, 0, 14), "farmL": Vector3(-70, 0, 0), "thighL": Vector3(-26, 0, 4), "shinL": Vector3(40, 0, 0), "footL": Vector3(-14, 0, 0), "thighR": Vector3(6, -10, -6), "shinR": Vector3(32, 0, 0), "footR": Vector3(-38, 0, 0)}],
		[0.50, {"pelvis": Vector3(6, -28, 0), "belly": Vector3(0, -14, 0), "chest": Vector3(-4, -30, 0), "head": Vector3(-2, 56, 0), "uarmR": Vector3(-92, -56, 0), "farmR": Vector3(-6, 0, 0), "handR": Vector3(88, 0, 0), "uarmL": Vector3(20, 0, 30), "farmL": Vector3(-50, 0, 0), "thighR": Vector3(-50, -6, -6), "shinR": Vector3(46, 0, 0), "footR": Vector3(-2, 0, 0), "thighL": Vector3(24, 8, 6), "shinL": Vector3(18, 0, 0), "footL": Vector3(-22, 0, 0)}],
		[0.72, {"pelvis": Vector3(5, -32, 0), "belly": Vector3(0, -16, 0), "chest": Vector3(-4, -34, 0), "head": Vector3(-2, 62, 0), "uarmR": Vector3(-96, -80, 0), "farmR": Vector3(-18, 0, 0), "handR": Vector3(76, 0, 0), "uarmL": Vector3(18, 0, 28), "farmL": Vector3(-50, 0, 0), "thighR": Vector3(-44, -6, -6), "shinR": Vector3(42, 0, 0), "footR": Vector3(-2, 0, 0), "thighL": Vector3(20, 8, 6), "shinL": Vector3(18, 0, 0), "footL": Vector3(-20, 0, 0)}],
		[1.0, {}]],
	"sheath": [   # сэлмээ урдаа эргүүлж, зүүн гараар хуйгаа барин, үзүүрийг аманд нь тааруулж гулсуулна (_saya)
		[0.0, {}],
		[0.24, {"belly": Vector3(2, 6, 0), "chest": Vector3(2, 12, 0), "head": Vector3(10, 10, 0), "uarmR": Vector3(-66, 10, -16), "farmR": Vector3(-30, 0, 0), "handR": Vector3(62, 34, 0), "uarmL": Vector3(-4, 0, 16), "farmL": Vector3(-52, 0, 0), "scab": Vector3(-14, 0, 0)}],
		[0.46, {"belly": Vector3(4, 16, 0), "chest": Vector3(4, 30, 0), "head": Vector3(22, -6, 0), "uarmR": Vector3(-78, 46, -20), "farmR": Vector3(-24, 0, 0), "handR": Vector3(96, 60, 0), "uarmL": Vector3(0, 0, 14), "farmL": Vector3(-46, 0, 0), "scab": Vector3(-22, 0, 0)}],
		[0.80, {"belly": Vector3(5, 10, 0), "chest": Vector3(8, 20, 0), "head": Vector3(22, 0, 0), "uarmR": Vector3(-24, 40, 8), "farmR": Vector3(-84, 0, 0), "handR": Vector3(-42, 80, 21), "uarmL": Vector3(4, 0, 14), "farmL": Vector3(-50, 0, 0), "scab": Vector3(-8, 0, 0)}],
		[1.0, {}]],
	"hurt": [
		[0.0, {}],
		[0.28, {"pelvis": Vector3(-14, 10, 0), "belly": Vector3(-8, 0, 0), "chest": Vector3(-12, 12, 0), "head": Vector3(-16, 8, 0), "uarmR": Vector3(-50, 0, -40), "farmR": Vector3(-50, 0, 0), "uarmL": Vector3(-60, 0, 40), "farmL": Vector3(-60, 0, 0), "thighL": Vector3(-34, 0, 6), "shinL": Vector3(28, 0, 0), "footL": Vector3(16, 0, 0), "thighR": Vector3(8, 0, -8), "shinR": Vector3(34, 0, 0), "footR": Vector3(-26, 0, 0)}],
		[1.0, {}]],
	"down": [   # ялагдаж ухарч унана
		[0.0, {}],
		[0.25, {"a": Vector3(0, 0.12, 0), "pelvis": Vector3(-38, 0, 0), "belly": Vector3(-10, 0, 0), "chest": Vector3(-12, 0, 0), "head": Vector3(18, 0, 0), "uarmR": Vector3(-80, 0, -40), "farmR": Vector3(-30, 0, 0), "uarmL": Vector3(-90, 0, 40), "farmL": Vector3(-30, 0, 0), "thighL": Vector3(-50, 0, 6), "shinL": Vector3(40, 0, 0), "thighR": Vector3(-30, 0, -8), "shinR": Vector3(30, 0, 0)}],
		[0.50, {"pelvis": Vector3(-86, 0, 0), "belly": Vector3(-4, 0, 0), "chest": Vector3(2, 0, 0), "head": Vector3(8, 24, 0), "uarmR": Vector3(-30, 0, -64), "farmR": Vector3(-20, 0, 0), "uarmL": Vector3(-40, 0, 66), "farmL": Vector3(-30, 0, 0), "thighL": Vector3(-34, 0, 10), "shinL": Vector3(60, 0, 0), "footL": Vector3(10, 0, 0), "thighR": Vector3(2, 0, -8), "shinR": Vector3(8, 0, 0), "footR": Vector3(20, 0, 0)}],
		[1.0, {"pelvis": Vector3(-86, 0, 0), "belly": Vector3(-4, 0, 0), "chest": Vector3(2, 0, 0), "head": Vector3(6, 26, 0), "uarmR": Vector3(-20, 0, -66), "farmR": Vector3(-16, 0, 0), "uarmL": Vector3(-30, 0, 68), "farmL": Vector3(-26, 0, 0), "thighL": Vector3(-30, 0, 10), "shinL": Vector3(56, 0, 0), "footL": Vector3(10, 0, 0), "thighR": Vector3(2, 0, -8), "shinR": Vector3(6, 0, 0), "footR": Vector3(20, 0, 0)}]],
	"win": [   # сэлмээ өргөнө
		[0.0, {}],
		[0.22, {"pelvis": Vector3(4, 10, 0), "chest": Vector3(6, 12, 0), "head": Vector3(0, -14, 0), "uarmR": Vector3(-40, 30, 0), "farmR": Vector3(-80, 0, 0), "handR": Vector3(0, 0, 0), "uarmL": Vector3(10, 0, 20), "farmL": Vector3(-90, 0, 0), "thighL": Vector3(-20, 0, 6), "shinL": Vector3(30, 0, 0), "footL": Vector3(-10, 0, 0), "thighR": Vector3(-6, 0, -8), "shinR": Vector3(24, 0, 0), "footR": Vector3(-18, 0, 0)}],
		[0.42, {"pelvis": Vector3(-3, -10, 0), "chest": Vector3(-8, -12, 0), "head": Vector3(-10, 18, 0), "uarmR": Vector3(-166, 0, -10), "farmR": Vector3(-12, 0, 0), "handR": Vector3(62, 0, 0), "uarmL": Vector3(16, 0, 34), "farmL": Vector3(-96, 0, 0), "thighL": Vector3(-8, 0, 10), "shinL": Vector3(6, 0, 0), "thighR": Vector3(2, 0, -10), "shinR": Vector3(4, 0, 0), "footR": Vector3(-6, 0, 0)}],
		[1.0, {"pelvis": Vector3(-3, -10, 0), "chest": Vector3(-7, -12, 0), "head": Vector3(-10, 18, 0), "uarmR": Vector3(-162, 0, -10), "farmR": Vector3(-14, 0, 0), "handR": Vector3(60, 0, 0), "uarmL": Vector3(16, 0, 34), "farmL": Vector3(-96, 0, 0), "thighL": Vector3(-8, 0, 10), "shinL": Vector3(6, 0, 0), "thighR": Vector3(2, 0, -10), "shinR": Vector3(4, 0, 0), "footR": Vector3(-6, 0, 0)}]],
	"vault": [   # ирмэг дээр тулж гарна
		[0.0, {"head": Vector3(-20, 0, 0), "uarmL": Vector3(-150, 0, 4), "farmL": Vector3(-20, 0, 0), "uarmR": Vector3(-150, 0, -4), "farmR": Vector3(-20, 0, 0), "thighL": Vector3(-60, 0, 5), "shinL": Vector3(80, 0, 0), "thighR": Vector3(-30, 0, -5), "shinR": Vector3(50, 0, 0)}],
		[0.36, {"pelvis": Vector3(26, 0, 0), "belly": Vector3(8, 0, 0), "chest": Vector3(10, 0, 0), "head": Vector3(-30, 0, 0), "uarmL": Vector3(-46, 0, 14), "farmL": Vector3(-64, 0, 0), "handL": Vector3(-30, 0, 0), "uarmR": Vector3(-46, 0, -14), "farmR": Vector3(-64, 0, 0), "handR": Vector3(-30, 0, 0), "thighL": Vector3(-44, 0, 8), "shinL": Vector3(50, 0, 0), "thighR": Vector3(-20, 0, -5), "shinR": Vector3(36, 0, 0)}],
		[0.64, {"pelvis": Vector3(40, 0, 0), "belly": Vector3(14, 0, 0), "chest": Vector3(10, 0, 0), "head": Vector3(-44, 0, 0), "uarmL": Vector3(-50, 0, 14), "farmL": Vector3(-14, 0, 0), "handL": Vector3(-50, 0, 0), "uarmR": Vector3(-50, 0, -14), "farmR": Vector3(-14, 0, 0), "handR": Vector3(-50, 0, 0), "thighL": Vector3(-128, 0, 10), "shinL": Vector3(106, 0, 0), "footL": Vector3(-16, 0, 0), "thighR": Vector3(-30, 0, -5), "shinR": Vector3(66, 0, 0), "footR": Vector3(30, 0, 0)}],
		[1.0, {}]],
	"hop": [   # хойш ухрах
		[0.0, {}],
		[0.30, {"a": Vector3(0, 0.09, 0), "pelvis": Vector3(16, 0, 0), "belly": Vector3(8, 0, 0), "chest": Vector3(12, 0, 0), "head": Vector3(-26, 0, 0), "uarmR": Vector3(-34, 0, -26), "farmR": Vector3(-50, 0, 0), "uarmL": Vector3(-50, 0, 26), "farmL": Vector3(-70, 0, 0), "thighL": Vector3(-58, 0, 6), "shinL": Vector3(56, 0, 0), "footL": Vector3(18, 0, 0), "thighR": Vector3(-24, 0, -6), "shinR": Vector3(50, 0, 0), "footR": Vector3(22, 0, 0)}],
		[0.66, {"pelvis": Vector3(20, 0, 0), "belly": Vector3(10, 0, 0), "chest": Vector3(12, 0, 0), "head": Vector3(-34, 0, 0), "uarmR": Vector3(-20, 0, -30), "farmR": Vector3(-44, 0, 0), "uarmL": Vector3(-44, 0, 26), "farmL": Vector3(-70, 0, 0), "thighL": Vector3(-72, 0, 8), "shinL": Vector3(66, 0, 0), "footL": Vector3(-14, 0, 0), "thighR": Vector3(-34, 0, -10), "shinR": Vector3(78, 0, 0), "footR": Vector3(-64, 0, 0)}],
		[1.0, {}]],
	"flip": [   # агаарт урагш нэг эргэнэ: суниаж хөөрөөд, хумигдаж эргээд, дэлгэж бууна. Эргэлт, төвийг _action, _ground нэмнэ
		[0.0, {}],
		[0.15, {"pelvis": Vector3(4, 0, 0), "belly": Vector3(-4, 0, 0), "chest": Vector3(-8, 0, 0), "head": Vector3(-4, 0, 0), "uarmR": Vector3(-128, 0, -22), "farmR": Vector3(-34, 0, 0), "handR": Vector3(20, 0, 0), "uarmL": Vector3(-150, 0, 16), "farmL": Vector3(-30, 0, 0), "thighL": Vector3(-46, 0, 4), "shinL": Vector3(58, 0, 0), "footL": Vector3(26, 0, 0), "thighR": Vector3(10, 0, -4), "shinR": Vector3(22, 0, 0), "footR": Vector3(34, 0, 0)}],
		[0.34, {"pelvis": Vector3(8, 0, 0), "belly": Vector3(26, 0, 0), "chest": Vector3(28, 0, 0), "head": Vector3(26, 0, 0), "uarmR": Vector3(-34, 0, -58), "farmR": Vector3(-52, 0, 0), "handR": Vector3(30, -45, 0), "uarmL": Vector3(-62, 0, 16), "farmL": Vector3(-64, 0, 0), "thighL": Vector3(-104, 0, 7), "shinL": Vector3(112, 0, 0), "footL": Vector3(24, 0, 0), "thighR": Vector3(-94, 0, -7), "shinR": Vector3(108, 0, 0), "footR": Vector3(26, 0, 0)}],
		[0.60, {"pelvis": Vector3(6, 0, 0), "belly": Vector3(24, 0, 0), "chest": Vector3(24, 0, 0), "head": Vector3(18, 0, 0), "uarmR": Vector3(-34, 0, -60), "farmR": Vector3(-52, 0, 0), "handR": Vector3(30, -45, 0), "uarmL": Vector3(-60, 0, 18), "farmL": Vector3(-62, 0, 0), "thighL": Vector3(-102, 0, 7), "shinL": Vector3(108, 0, 0), "footL": Vector3(20, 0, 0), "thighR": Vector3(-88, 0, -7), "shinR": Vector3(102, 0, 0), "footR": Vector3(24, 0, 0)}],
		[0.82, {"pelvis": Vector3(8, 0, 0), "belly": Vector3(4, 0, 0), "chest": Vector3(6, 0, 0), "head": Vector3(-14, 0, 0), "uarmR": Vector3(-20, 0, -52), "farmR": Vector3(-34, 0, 0), "handR": Vector3(30, -45, 0), "uarmL": Vector3(-26, 0, 56), "farmL": Vector3(-34, 0, 0), "thighL": Vector3(-44, 0, 5), "shinL": Vector3(42, 0, 0), "footL": Vector3(6, 0, 0), "thighR": Vector3(-6, 0, -5), "shinR": Vector3(38, 0, 0), "footR": Vector3(10, 0, 0)}],
		[1.0, {}]],
	"roll": [   # урагш эргэж өнхрөх; бүтэн эргэлтийг _action нэмнэ
		[0.0, {}],
		[0.20, {"pelvis": Vector3(30, 0, 0), "belly": Vector3(26, 0, 0), "chest": Vector3(30, 0, 0), "head": Vector3(30, 0, 0), "uarmR": Vector3(-86, 0, -10), "farmR": Vector3(-60, 0, 0), "uarmL": Vector3(-86, 0, 10), "farmL": Vector3(-60, 0, 0), "thighL": Vector3(-96, 0, 4), "shinL": Vector3(104, 0, 0), "footL": Vector3(16, 0, 0), "thighR": Vector3(-88, 0, -4), "shinR": Vector3(110, 0, 0), "footR": Vector3(16, 0, 0)}],
		[0.72, {"pelvis": Vector3(20, 0, 0), "belly": Vector3(30, 0, 0), "chest": Vector3(32, 0, 0), "head": Vector3(26, 0, 0), "uarmR": Vector3(-70, 0, -10), "farmR": Vector3(-70, 0, 0), "uarmL": Vector3(-70, 0, 10), "farmL": Vector3(-70, 0, 0), "thighL": Vector3(-104, 0, 4), "shinL": Vector3(112, 0, 0), "footL": Vector3(4, 0, 0), "thighR": Vector3(-96, 0, -4), "shinR": Vector3(114, 0, 0), "footR": Vector3(4, 0, 0)}],
		[1.0, {}]]}
func _acts() -> Dictionary: return ACT
func _action() -> void:
	var K: Array = _acts()[act_name]; var f := clampf(act_t / LEN[act_name], 0.0, 1.0); var i := 0
	while i < K.size() - 2 and f > K[i + 1][0]: i += 1
	var u := clampf((f - K[i][0]) / (K[i + 1][0] - K[i][0]), 0.0, 1.0); var A: Dictionary = K[i][1]; var B: Dictionary = K[i + 1][1]
	u = u * u * (3.0 - 2.0 * u) if not i in SNAP.get(act_name, [1, 2]) else 1.0 - (1.0 - u) * (1.0 - u)
	var L := P; P = {}
	for b in rest:
		if A.has(b) or B.has(b) or L.has(b): P[b] = _key(A, b, L).lerp(_key(B, b, L), u)
	if not from.is_empty() and act_t < 0.09: var w := smoothstep(0.0, 0.09, act_t); for b in P: P[b] = (from.get(b, Vector3.ZERO) as Vector3).lerp(P[b], w)
	if act_name in UPPER: return
	air = lerpf((A.get("a", Vector3.ZERO) as Vector3).y, (B.get("a", Vector3.ZERO) as Vector3).y, u)
	if act_name == "roll":
		var e := smoothstep(0.08, 0.86, f); P.pelvis.x += e * 360.0
		var tuck := smoothstep(0.0, 0.2, f) * (1.0 - smoothstep(0.76, 1.0, f)); P.head.x += 14.0 * tuck; P.uarmR += Vector3(30, -30, -22) * tuck
		q("skF", -78.0 * tuck); q("skB", -30.0 * tuck); q("skL", -40.0 * tuck, 0, 4); q("skR", -40.0 * tuck, 0, -4); return
	if act_name == "flip":
		P.pelvis.x += smoothstep(0.08, 0.80, f) * 360.0; var tk := smoothstep(0.12, 0.34, f) * (1.0 - smoothstep(0.58, 0.84, f)); var lo := minf(P.thighL.x, P.thighR.x); var hi := maxf(P.thighL.x, P.thighR.x)
		q("skF", minf(0.0, lo * lerpf(0.62, 0.80, tk))); q("skB", lerpf(maxf(0.0, hi) * 0.9 + 6.0, -34.0, tk)); q("skL", clampf(P.thighL.x * 0.5, -46, 20), 0, 10); q("skR", clampf(P.thighR.x * 0.5, -46, 20), 0, -10); return
	if act_name == "spin":   # бүтэн тойрог; хормой нь дэлгэгдэнэ
		var e := smoothstep(0.14, 0.82, f); e = lerpf(e, 1.0 - pow(1.0 - clampf((f - 0.14) / 0.66, 0.0, 1.0), 1.8), 0.65); P.pelvis.y += e * 360.0; var fl := smoothstep(0.16, 0.36, f) * (1.0 - smoothstep(0.70, 1.0, f))
		q("skF", -30.0 - 26.0 * fl); q("skB", 14.0 + 34.0 * fl); q("skL", -10.0, 0, 14.0 + 34.0 * fl); q("skR", -10.0, 0, -14.0 - 34.0 * fl); return
	# хормой: урагш гарсан хөлөө дагана
	var a: float = minf(P.thighL.x, P.thighR.x); var z: float = maxf(P.thighL.x, P.thighR.x)
	q("skF", minf(0.0, a + 4.0)); q("skB", maxf(0.0, z) * 0.9 + 6.0); q("skL", clampf(P.thighL.x * 0.6, -46, 20), 0, 10); q("skR", clampf(P.thighR.x * 0.6, -46, 20), 0, -10)
func _key(D: Dictionary, b: String, L: Dictionary) -> Vector3: return L.get(b, Vector3.ZERO) if D.is_empty() or (act_name in UPPER and not D.has(b)) else D.get(b, Vector3.ZERO)

# ---- пүрш: гэзэг, тууз, бүс, хормой
# салхинд: [урагш хойш хэр, хажуу тийш хэр, хажуугийн салхинд хэр дэрвэх]
const WIND := {"skF": [26.0, 18.0, 0.0], "skB": [8.0, 20.0, 8.0], "skL": [12.0, 26.0, 0.0], "skR": [12.0, 26.0, 0.0], "sash1": [10.0, 22.0, 0.0], "sash2": [14.0, 24.0, 0.0], "tail1": [12.0, 20.0, 0.0], "tail2": [14.0, 22.0, 0.0], "tail3": [14.0, 22.0, 0.0], "rib1": [14.0, 26.0, 0.0], "rib2": [18.0, 26.0, 0.0], "capB": [6.0, 14.0, 8.0], "capL": [4.0, 8.0, 0.0], "capR": [4.0, 8.0, 0.0]}
func _springs(d: float) -> void:
	var y := sk.get_bone_global_pose(rest.head).origin.y; var vy := clampf((y - last_y) / maxf(d, 0.001), -2.5, 2.5); last_y = y; if act_name in ["roll", "vault", "flip"] or climb != "": vy = 0.0
	var v := clampf(vel, -2.5, 3.2); var k := clampf(turn, -500.0, 500.0); var gust := sin(t * 7.0) * v * 1.6; var wf := 0.0; var ws := 0.0
	if wind != Vector3.ZERO: var b := global_basis.orthonormalized(); wf = wind.dot(b.z); ws = wind.dot(b.x); var w_ := wind.length(); v = clampf(v - wf * 3.4, -4.0, 3.4); gust = gust + (sin(t * 11.0) + .6 * sin(t * 17.3)) * 5.0 * w_   # араас үлээвэл урагш, хажуугаас үлээвэл хажуу тийш хийснэ
	# хоёр сүлжээ: доош унжина, хурдаар хойш хийснэ, мөр, хүзүү рүү орохгүй
	var dn := sk.get_bone_global_pose(rest.head).basis.inverse() * Vector3.DOWN; var hx := clampf(rad_to_deg(atan2(-dn.z, maxf(0.15, -dn.y))), -26.0, 60.0); var hz := clampf(rad_to_deg(atan2(dn.x, maxf(0.15, -dn.y))), -50.0, 50.0)
	for s in [["L", 1.0], ["R", -1.0]]:
		var side: float = s[1]; var out := maxf(-4.0, hz * side) * side
		for w in [["br%s1" % s[0], hx * 0.8 + v * 7.0 - vy * 9.0, out * 0.8 - k * 0.03, 90.0, 8.5], ["br%s2" % s[0], hx * 0.2 + v * 7.0 - vy * 12.0 + gust, out * 0.2 - k * 0.04, 65.0, 6.0]]: _spring(w[0], Vector3(clampf(w[1], -28.0, 70.0), 0, w[2] + ws * 34.0), w[3], w[4], d, Vector3(-32, -5, -8 if side > 0.0 else -60), Vector3(80, 5, 60 if side > 0.0 else 8))
	for w in [["tail1", v * 11.0 - vy * 16.0, -k * 0.05, 120.0, 9.0], ["tail2", v * 9.0 - vy * 22.0 + gust, -k * 0.07, 80.0, 6.5], ["tail3", v * 6.0 - vy * 26.0 + gust * 1.6, -k * 0.08, 55.0, 5.0],
			["rib1", v * 15.0 - vy * 18.0 + gust, -k * 0.07, 95.0, 6.5], ["rib2", v * 7.0 - vy * 26.0 - gust * 2.4, -k * 0.09, 60.0, 4.5], ["sash1", -v * 3.0 + vy * 8.0 + minf(0.0, float(P.get("skF", Vector3.ZERO).x)) * 0.75, -k * 0.05, 90.0, 8.0], ["sash2", v * 9.0 - vy * 16.0 + gust, -k * 0.08, 60.0, 5.0],
			["capB", v * 5.0 - vy * 9.0 + gust * 0.8, -k * 0.03, 90.0, 7.0], ["capL", v * 2.0 - vy * 3.0, -k * 0.02, 110.0, 9.0], ["capR", v * 2.0 - vy * 3.0, -k * 0.02, 110.0, 9.0],
			["skF", vy * 4.0, -k * 0.02, 110.0, 10.0], ["skB", v * 3.0 - vy * 9.0 + gust * 0.5, -k * 0.03, 90.0, 8.0], ["skL", v * 1.5, -k * 0.02, 100.0, 9.0], ["skR", v * 1.5, -k * 0.02, 100.0, 9.0]]:
		if wind != Vector3.ZERO and WIND.has(w[0]): var q_: Array = WIND[w[0]]; w[1] += -wf * q_[0] + absf(ws) * q_[2] + sin(t * 13.0 + q_[1]) * 8.0 * wind.length(); w[2] += ws * q_[1]
		if not spr.has(w[0]): spr[w[0]] = [Vector3.ZERO, Vector3.ZERO]
		var s: Array = spr[w[0]]; var n := 2 if d > 0.02 else 1; var h := d / n
		for i in n: s[1] += ((Vector3(clampf(w[1], -50.0, 60.0), 0, clampf(w[2], -32.0, 32.0)) - s[0]) * w[3] - s[1] * w[4]) * h; s[0] += s[1] * h
		s[0] = (s[0] as Vector3).clamp(Vector3(-55, -40, -40), Vector3(75, 40, 40))
func _spring(b: String, to: Vector3, f: float, c: float, d: float, lo: Vector3, hi: Vector3) -> void:
	if not spr.has(b): spr[b] = [Vector3.ZERO, Vector3.ZERO]
	var s: Array = spr[b]; var n := 2 if d > 0.02 else 1; var h := d / n
	for i in n: s[1] += ((to - s[0]) * f - s[1] * c) * h; s[0] += s[1] * h
	s[0] = (s[0] as Vector3).clamp(lo, hi)
# сэлмийн ир: [бариул талын цэг, үзүүр], дэлхийн байрлалаар
func blade() -> Array:
	var g := sk.global_transform * sk.get_bone_global_pose(rest.handR); return [g * Vector3(-0.012, -0.045, 0.16), g * Vector3(-0.03, -0.03, 0.46)]
