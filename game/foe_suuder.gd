# Жангарын сүүдэр: хар хувцастай, Жангарын өөрийнх нь цохилтоор тулалдана. Бие нь d3/jangar3d.gd (glb хэрэггүй), ухаан нь tul3.gd _suuder, үзэгдэл нь nuuts.gd
extends "res://foe.gd"
const J := preload("res://d3/jangar3d.gd")
const DARK := "
	float ri_ = pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 3.0); vec3 lo_ = ALBEDO * vec3(.40, .34, .62) + vec3(.012, .006, .030); ALBEDO = mix(vec3(.016, .010, .034), lo_, shown) + vec3(.34, .18, .86) * ri_ * .40; ALBEDO = mix(ALBEDO, vec3(1.), flash);
	if (gone > 0. && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(.0671, .00583)))) < gone) discard;
}"
class Body extends "res://d3/jangar3d.gd":   # Жангарын бие, нэмээд нэг өвдөг дээрээ сөхрөх
	const KNEEL := {"pelvis": Vector3(8, 0, 0), "belly": Vector3(8, 0, 0), "chest": Vector3(10, 0, 0), "head": Vector3(16, 0, 0), "uarmR": Vector3(-26, 0, -14), "farmR": Vector3(-34, 0, 0), "handR": Vector3(20, 0, 0), "uarmL": Vector3(-58, 0, 14), "farmL": Vector3(-46, 0, 0), "thighL": Vector3(-88, 0, 6), "shinL": Vector3(84, 0, 0), "thighR": Vector3(6, 0, -4), "shinR": Vector3(92, 0, 0)}
	func _acts() -> Dictionary: var A := ACT.duplicate(); A["kneel"] = [[0.0, {}], [0.6, KNEEL], [1.0, KNEEL]]; return A
const HOLD := {"wind_leap": ["stab", .13], "wind_sweep": ["spin", .10], "wind_slam": ["smash", .20]}   # бэлтгэл: цохилтынхоо эхний агшинд хөшинө
var body: Node3D; var mats: Array = []; var shown := 1.0; var flat := 0.0; var last := ""
func _init() -> void:
	kind = "suuder"; wide = Vector2(.34, .30); add_child(hub); hub.add_child(root); add_to_group("suuder"); body = Body.new(); root.add_child(body); body.set_process(false); body.remove_from_group("suuder"); body.look = "har"; body.armed = true; body.face.mood = "angry"
	var S := {}
	for n in body.find_children("*", "MeshInstance3D", true, false):
		var m: ShaderMaterial = n.material_override; if m == null: continue
		if not S.has(m):
			var c := m.duplicate() as ShaderMaterial if m != body.face.mat else m; c.shader = _dark(m.shader); S[m] = c; mats.append(c)
			if c.next_pass: c.next_pass = c.next_pass.duplicate(); c.next_pass.shader = _dark(c.next_pass.shader); mats.append(c.next_pass)
		n.material_override = S[m]
	_uni("shown", 1.0); pose()
static func _dark(s: Shader) -> Shader:
	var k := "suu%d" % s.code.hash(); if shaders.has(k): return shaders[k]
	var c := s.code; var i := c.find("uniform "); c = c.substr(0, i) + "uniform float flash = 0.; uniform float gone = 0.; uniform float shown = 1.; " + c.substr(i); var line_ := c.contains("cull_front"); var e := c.rfind("}")
	c = c.substr(0, e) + (DARK if not line_ else " ALBEDO *= .5; if (gone > .02) discard; }"); shaders[k] = Shader.new(); shaders[k].code = c; return shaders[k]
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
	var L: Dictionary = J.LEN; var a := ""; var f := 0.0; var down_ := 0.0; var tw := 0.0; body.vel = 0.0; body.duck = 0.0; body.lift = lift; var want := 1.0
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
		"sink": down_ = smoothstep(0.0, .32, t); want = 0.0
		"under", "wind_pop": down_ = 1.0; want = 0.0
		"pop": down_ = 1.0 - smoothstep(0.0, .14, t); a = "hit2"; f = clampf(t / .40, 0.0, 1.0)
		"knock": a = "down"; f = lerpf(0.0, .50, fly()) if down < 0.0 else lerpf(.50, .10, smoothstep(.45, .92, down))
		"die": a = "kneel"; f = clampf(t / .5, 0.0, 1.0)
	if a != "" and (body.act_name != a or t <= dt * 1.5 and last != act): body.act(a)
	elif a == "": body.act_name = ""
	last = act; if a != "": body.act_t = maxf(0.0, f * L[a] - dt)
	flat = down_; shown = move_toward(shown, want, dt * 6.0); _uni("shown", shown); root.position.y = lift; root.scale = Vector3(1.0 + .5 * down_, maxf(.02, 1.0 - .98 * down_), 1.0 + .5 * down_); root.rotation_degrees.y = tw; root.visible = down_ < .995; body.lift = 0.0; body.step(maxf(dt, .0001))
