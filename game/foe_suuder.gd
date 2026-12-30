# Жангарын сүүдэр: хар хувцастай, Жангарын өөрийнх нь цохилтоор тулалдана. Бие нь d3/jangar3d.gd (glb хэрэггүй), ухаан нь tul3.gd _suuder, үзэгдэл нь nuuts.gd
extends "res://foe.gd"
const J := preload("res://d3/jangar3d.gd")
# shown 0: хав хар бие, нүд нь гэрэлтэнэ, ирмэг нь нил ягаан; 1: хар хувцастай Жангар ил (ялагдсаны дараа nuuts.gd "bow"). blade: сэлэм
const RIM := Vector3(.50, .27, 1.0)
# хуурах зааг: хөлөөс нь дээш явна (foot газрын өндөр), ирмэг нь гэрэлтэнэ
const PEEL := " vec3 wp_ = (INV_VIEW_MATRIX * vec4(VERTEX, 1.)).xyz; float pq_ = shown * 1.05 - (wp_.y - foot) - .05 * sin(wp_.x * 41. + wp_.y * 23.) * sin(wp_.z * 37. - wp_.y * 31.); float sh_ = shown >= 1. ? 1. : shown <= 0. ? 0. : smoothstep(.10, .15, pq_); float pe_ = shown > 0. && shown < 1. ? smoothstep(.02, .10, pq_) * (1. - smoothstep(.12, .22, pq_)) : 0.;"
const DARK := PEEL + "
	float ey_ = smoothstep(2., 3.2, max(ALBEDO.r, ALBEDO.b)); float ri_ = pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 3.4); vec3 bk_ = vec3(.006, .004, .013) + vec3(.40, .20, .95) * ri_ * .55 + vec3(.24, .13, .60) * blade;
	ALBEDO = mix(mix(bk_, vec3(.95, .88, 1.), ey_), min(ALBEDO, vec3(1.)), sh_) + vec3(.62, .38, 1.) * pe_; ALBEDO = mix(ALBEDO, vec3(.86, .78, 1.), flash);
	if (gone > 0. && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(.0671, .00583)))) < gone) discard;
}"
const EDGE := PEEL + " ALBEDO = mix(vec3(.50, .27, 1.) * 1.15, ALBEDO, sh_); if (gone > .02) discard; }"
const GLOW := "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 0.; void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); MODELVIEW_MATRIX[3].z += .05; } void fragment(){ float d = length(UV - .5) * 2.; ALBEDO = vec3(.62, .40, 1.) * (exp(-d * d * 9.) * .9 + exp(-d * d * 60.) * .8) * smoothstep(1., .7, d) * k; }"
const AURA := "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 0.; void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); MODELVIEW_MATRIX[3].z -= .30; } void fragment(){ float d = length((UV - .5) * vec2(2.3, 2.)); float a = smoothstep(1., .1, d); ALBEDO = vec3(.30, .15, .72) * a * a * .62 * k; }"   # ард нь сул туяа: хар манан дээр хар биеийг ялгаруулна
class Body extends "res://d3/jangar3d.gd":   # Жангарын бие, нэмээд нэг өвдөг дээрээ сөхрөх
	const KNEEL := {"pelvis": Vector3(8, 0, 0), "belly": Vector3(8, 0, 0), "chest": Vector3(10, 0, 0), "head": Vector3(16, 0, 0), "uarmR": Vector3(-26, 0, -14), "farmR": Vector3(-34, 0, 0), "handR": Vector3(20, 0, 0), "uarmL": Vector3(-58, 0, 14), "farmL": Vector3(-46, 0, 0), "thighL": Vector3(-88, 0, 6), "shinL": Vector3(84, 0, 0), "thighR": Vector3(6, 0, -4), "shinR": Vector3(92, 0, 0)}
	func _acts() -> Dictionary: var A := ACT.duplicate(); A["kneel"] = [[0.0, {}], [0.6, KNEEL], [1.0, KNEEL]]; return A
const HOLD := {"wind_leap": ["stab", .13], "wind_sweep": ["spin", .10], "wind_slam": ["smash", .20]}   # бэлтгэл: цохилтынхоо эхний агшинд хөшинө
var body: Node3D; var mats: Array = []; var lines: Array = []; var eyes: Array = []; var glow := ShaderMaterial.new(); var aura := ShaderMaterial.new(); var shown := 0.0
var flat := 0.0; var last := ""
func _init() -> void:
	kind = "suuder"; wide = Vector2(.34, .30); add_child(hub); hub.add_child(root); add_to_group("suuder"); body = Body.new(); root.add_child(body); body.set_process(false); body.remove_from_group("suuder"); body.look = "har"; body.armed = true; body.face.mood = "angry"
	var S := {}
	for n in body.find_children("*", "MeshInstance3D", true, false):
		var m: ShaderMaterial = n.material_override; if m == null: continue
		if not S.has(m):
			var c := m.duplicate() as ShaderMaterial if m != body.face.mat else m; c.shader = _dark(m.shader); S[m] = c; mats.append(c)
			if c.next_pass: c.next_pass = c.next_pass.duplicate(); c.next_pass.shader = _dark(c.next_pass.shader); mats.append(c.next_pass); lines.append(c.next_pass)
			if m.shader.code.contains("cull_front"): lines.append(c)
		n.material_override = S[m]
	var w := body.part.sword.material_override.duplicate() as ShaderMaterial; body.part.sword.material_override = w; w.set_shader_parameter("blade", 1.0); mats.append(w); _eyes()
	var q := MeshInstance3D.new(); var z := QuadMesh.new(); z.size = Vector2(1.7, 1.9); q.mesh = z; aura.shader = _shader("suu_aura", AURA); q.material_override = aura; aura.render_priority = 2; glow.render_priority = 3; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; root.add_child(q); q.position.y = .58
	_veil(0.0); pose()
func _veil(v: float) -> void:
	shown = v; _uni("shown", v)
	if v > 0.0 and v < 1.0: _uni("foot", global_position.y)
	aura.set_shader_parameter("k", (1.0 - v) * (1.0 - flat) * (1.0 - faded)); glow.set_shader_parameter("k", 1.0 - smoothstep(.55, .72, v)); for l in lines: l.set_shader_parameter("w", .0034 * lerpf(3.0, 1.0, v))
func _eyes() -> void:   # нүдний гэрэл: нүүрний торны нүдэнд хамгийн ойр цэгүүдэд, толгойн яс дагана
	glow.shader = _shader("suu_eye", GLOW); var F_: MeshInstance3D = body.part.face; var A := F_.mesh.surface_get_arrays(0); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]; var at_ := BoneAttachment3D.new(); body.sk.add_child(at_); at_.bone_name = "head"; var inv: Transform3D = body.sk.get_bone_global_rest(body.rest.head).affine_inverse(); var I: Array = body.face.iris[0]
	for s in [-1.0, 1.0]:
		var q := Vector2((s * float(I[0]) + 80.0) / 160.0, (133.0 - float(I[1])) / 120.0); var b := 0; for i in V.size(): if U[i].distance_squared_to(q) < U[b].distance_squared_to(q): b = i
		var n := MeshInstance3D.new(); var z := QuadMesh.new(); z.size = Vector2(.30, .24); n.mesh = z; n.material_override = glow; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; at_.add_child(n); n.position = inv * V[b]; eyes.append(n)
static func _dark(s: Shader) -> Shader:
	var k := "suu%d" % s.code.hash(); if shaders.has(k): return shaders[k]
	var c := s.code; var i := c.find("uniform "); c = c.substr(0, i) + "uniform float flash = 0.; uniform float gone = 0.; uniform float shown = 0.; uniform float blade = 0.; uniform float foot = 0.; " + c.substr(i); c = c.replace("return mix(c, h, in_);", "return mix(mix(c, h, in_), vec3(9.), clamp(.5 + e.x / w, 0., 1.) * (1. - smoothstep(.55, .72, shown)));"); var line_ := c.contains("cull_front"); var e := c.rfind("}")
	c = c.substr(0, e) + (DARK if not line_ else EDGE); shaders[k] = Shader.new(); shaders[k].code = c; return shaders[k]
func _uni(n: String, v: Variant) -> void: for m in mats: m.set_shader_parameter(n, v)
func fade(g: float) -> void: faded = g; _uni("gone", g)
func hurt(_n: int) -> void: if not act in ["leap", "sweep", "slam", "sink", "under", "wind_pop", "pop", "hop"] and not act.begins_with("wind"): play("hurt")
func toss(v: float) -> void: if act != "die": super(v)
func crown() -> Vector3: return position + Vector3(0, 1.10 + lift, 0)
func reached(h: float) -> bool: return not act in ["under", "sink", "wind_pop"] and absf(h - lift) < .75
func solid() -> bool: return not act in ["under", "sink", "wind_pop", "hop"]
func shade() -> Array:   # сүүдэрт сүүдэр байхгүй: газарт шингэсэн үедээ л том толбо
	var p := root.global_position; return [[Vector2(p.x, p.z), Vector2(.30, .30) + Vector2(.30, .24) * flat, global_rotation.y, position.y, .02, (.30 + 1.1 * flat) * (1.0 - faded)]]
func pose() -> void:
	var L: Dictionary = J.LEN; var a := ""; var f := 0.0; var down_ := 0.0; var tw := 0.0; body.vel = 0.0; body.duck = 0.0; body.lift = lift
	match act:
		"run", "walk": body.vel = vel
		"wind_leap", "wind_sweep", "wind_slam": a = HOLD[act][0]; f = HOLD[act][1] * smoothstep(0.0, .22, t); tw = sin(t * 46.0) * 1.2 * smoothstep(.2, .5, t)
		"leap": a = "stab"; f = lerpf(.13, .92, clampf(t / .40, 0.0, 1.0))
		"sweep": a = "spin"; f = lerpf(.10, .96, clampf(t / .48, 0.0, 1.0))
		"slam": a = "smash"; f = lerpf(.20, .72, clampf(t / .42, 0.0, 1.0)) if t < .42 else lerpf(.72, .98, clampf((t - .42) / .35, 0.0, 1.0))
		"hop": a = "hop"; f = clampf(t / .42, 0.0, 1.0)
		"hurt": a = "hurt"; f = clampf(t / (.30 + .10 * force), 0.0, 1.0)
		"stun": a = "hurt"; f = .34 + .08 * sin(t * 5.0); tw = sin(t * 3.4) * 7.0; body.duck = .35
		"rest": body.duck = .42 + .06 * sin(t * 7.0)
		"sink": down_ = smoothstep(0.0, .32, t)
		"under", "wind_pop": down_ = 1.0
		"pop": down_ = 1.0 - smoothstep(0.0, .14, t); a = "hit2"; f = clampf(t / .40, 0.0, 1.0)
		"knock": a = "down"; f = lerpf(0.0, .50, fly()) if down < 0.0 else lerpf(.50, .10, smoothstep(.45, .92, down))
		"die": a = "kneel"; f = clampf(t / .5, 0.0, 1.0)
	if a != "" and (body.act_name != a or t <= dt * 1.5 and last != act): body.act(a)
	elif a == "": body.act_name = ""
	last = act; if a != "": body.act_t = maxf(0.0, f * L[a] - dt)
	flat = down_; _veil(shown); root.position.y = lift; root.scale = Vector3(1.0 + .5 * down_, maxf(.02, 1.0 - .98 * down_), 1.0 + .5 * down_); root.rotation_degrees.y = tw; root.visible = down_ < .995; body.lift = 0.0; body.step(maxf(dt, .0001))
