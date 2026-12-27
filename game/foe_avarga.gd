# Ойн аварга (сүүлийн босс). Загвар env/avarga.glb (tools/build_avarga.py), 1.0 өндөртэй, SIZE дахин томорно. heal 0 = хараалтай, 1 = эдгэрсэн.
extends "res://foe.gd"
const SIZE := 2.9
const UP := {"torso": "pelvis", "head": "torso", "jaw": "head", "beard": "jaw", "knot": "torso", "crysT": "torso", "bud": "head", "uarmL": "torso", "uarmR": "torso", "farmL": "uarmL", "farmR": "uarmR", "fistL": "farmL", "fistR": "farmR", "palmL": "farmL", "palmR": "farmR", "crysL": "farmL", "crysR": "farmR", "capeL": "torso", "capeR": "torso",
	"thighL": "pelvis", "thighR": "pelvis", "shinL": "thighL", "shinR": "thighR", "footL": "shinL", "footR": "shinR", "crysZ": "shinL", "crysY": "shinR", "skF": "pelvis", "skB": "pelvis", "skL": "pelvis", "skR": "pelvis", "browL": "head", "browR": "head", "eyeL": "head", "eyeR": "head", "lidL": "head", "lidR": "head", "lowL": "head", "lowR": "head", "lipS": "head", "lipF": "head"}
# хоёр будаг: COLOR хараалтай, UV + UV2 эдгэрсэн; зангилаанаас гадагш тэлж хувирна. Модны судлыг шэйдэр зурна
const SKIN := "shader_type spatial; render_mode unshaded; uniform float flash = 0.; uniform float gone = 0.; uniform vec3 tint = vec3(1.); uniform float heal = 0.; uniform float pulse = 0.; uniform vec3 core = vec3(0.); varying vec3 wn; varying vec4 vc; varying vec3 lp;
void vertex(){ vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vec4 a = COLOR; float h = smoothstep(0., .22, heal * 2.6 - distance(w, core) - .05); h = max(h, step(.999, heal)) * step(.001, heal); vc = mix(a, vec4(UV, UV2), h); if (a.a > .3) vc.a *= 1. + .35 * pulse; vc.rgb += vec3(.5, 1., .3) * h * (1. - h) * 2.2; lp = VERTEX; }
float h3(vec3 p){ p = fract(p * .3183099 + .1); p *= 17.; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float n3(vec3 p){ vec3 i = floor(p); vec3 f = p - i; f = f * f * (3. - 2. * f); return mix(mix(mix(h3(i), h3(i + vec3(1., 0., 0.)), f.x), mix(h3(i + vec3(0., 1., 0.)), h3(i + vec3(1., 1., 0.)), f.x), f.y), mix(mix(h3(i + vec3(0., 0., 1.)), h3(i + vec3(1., 0., 1.)), f.x), mix(h3(i + vec3(0., 1., 1.)), h3(i + vec3(1.)), f.x), f.y), f.z); }
void fragment(){ if (gone > 0. && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(.0671, .00583)))) < gone) discard; vec3 c = pow(vc.rgb, vec3(GAMMA)); float l = dot(normalize(wn), normalize(vec3(-.42, .62, .66)));
	if (vc.a > .02 && vc.a < .10){ float g = n3(vec3(lp.x * 58., lp.y * 7., lp.z * 58.) + 40.); c *= (1. - .42 * smoothstep(.055, .02, abs(g - .42))) * (1. + .16 * smoothstep(.55, .68, g) - .14 * smoothstep(.40, .30, g)); l += (g - .5) * .30; }
	c *= mix(mix(vec3(.46, .44, .66), vec3(1.), smoothstep(-.06, .12, l)) * (1. + .22 * smoothstep(.58, .72, l)), vec3(1.7), smoothstep(.08, 1., vc.a)); ALBEDO = mix(c * tint, vec3(1.), flash); }"
const IDLE := {"pelvis": Vector3(0, 0, 0), "torso": Vector3(8, 0, 0), "head": Vector3(-7, 0, 0), "uarmL": Vector3(-8, 0, 7), "farmL": Vector3(-24, 0, -4), "uarmR": Vector3(-10, 0, -7), "farmR": Vector3(-26, 0, 4), "handL": Vector3.ZERO, "handR": Vector3.ZERO, "thighL": Vector3(-10, 6, 3), "shinL": Vector3(14, 0, 0), "footL": Vector3(-4, 0, -3), "thighR": Vector3(2, -6, -3), "shinR": Vector3(10, 0, 0), "footR": Vector3(-12, 0, 3)}
const CROUCH := {"thighL": Vector3(-72, 0, 14), "shinL": Vector3(88, 0, 0), "footL": Vector3(-16, 0, -10), "thighR": Vector3(-46, 0, -16), "shinR": Vector3(84, 0, 0), "footR": Vector3(-38, 0, 10)}
const KNEEL := {"pelvis": Vector3(0, 0, 0), "thighL": Vector3(-88, 0, 12), "shinL": Vector3(92, 0, 0), "footL": Vector3(-4, 0, -8), "thighR": Vector3(-8, 0, -10), "shinR": Vector3(96, 0, 0), "footR": Vector3(30, 0, 0)}
const RAISE := {"torso": Vector3(-16, 0, 0), "head": Vector3(8, 0, 0), "uarmL": Vector3(-160, 0, 12), "farmL": Vector3(-40, 0, -14), "uarmR": Vector3(-164, 0, -12), "farmR": Vector3(-40, 0, 14)}
const DOWN := {"torso": Vector3(66, 0, 0), "head": Vector3(-48, 0, 0), "uarmL": Vector3(-92, 0, -4), "farmL": Vector3(-6, 0, -6), "uarmR": Vector3(-92, 0, 4), "farmR": Vector3(-6, 0, 6)}
const LEAN := {"torso": Vector3(66, 0, 0), "head": Vector3(-46, 0, 0), "uarmL": Vector3(-80, 0, 12), "farmL": Vector3(-8, 0, 0), "handL": Vector3(-34, 0, 0), "uarmR": Vector3(-80, 0, -12), "farmR": Vector3(-8, 0, 0), "handR": Vector3(-34, 0, 0)}
const CAST := {"torso": Vector3(4, 24, 0), "head": Vector3(-6, -18, 0), "uarmR": Vector3(-104, 0, -22), "farmR": Vector3(-20, 0, 0), "handR": Vector3(-62, 0, 0), "uarmL": Vector3(-14, 0, 14), "farmL": Vector3(-78, 0, -10)}
const BACK := {"torso": Vector3(4, 62, 0), "head": Vector3(-4, -46, 0), "uarmL": Vector3(-70, 0, 62), "farmL": Vector3(-20, 0, 0), "uarmR": Vector3(-20, 0, -14), "farmR": Vector3(-50, 0, 0)}
# үйлдэл -> [[хугацаа, поз...], ...]
const POSE := {
	"roar": [[0.0, {}], [0.30, {"torso": Vector3(26, 0, 0), "head": Vector3(12, 0, 0), "uarmL": Vector3(-20, 0, 8), "farmL": Vector3(-60, 0, 0), "uarmR": Vector3(-20, 0, -8), "farmR": Vector3(-60, 0, 0)}, CROUCH], [0.55, {"torso": Vector3(-14, 0, 0), "head": Vector3(-20, 0, 0), "uarmL": Vector3(-30, 0, 74), "farmL": Vector3(-112, 0, 0), "uarmR": Vector3(-30, 0, -74), "farmR": Vector3(-112, 0, 0), "thighL": Vector3(-16, 0, 20), "shinL": Vector3(18, 0, 0), "footL": Vector3(-2, 0, -20), "thighR": Vector3(-8, 0, -20), "shinR": Vector3(18, 0, 0), "footR": Vector3(-10, 0, 20)}], [1.35, {"torso": Vector3(-11, 0, 0), "head": Vector3(-17, 0, 0), "uarmL": Vector3(-28, 0, 80), "farmL": Vector3(-112, 0, 0), "uarmR": Vector3(-28, 0, -80), "farmR": Vector3(-112, 0, 0), "thighL": Vector3(-16, 0, 20), "shinL": Vector3(18, 0, 0), "footL": Vector3(-2, 0, -20), "thighR": Vector3(-8, 0, -20), "shinR": Vector3(18, 0, 0), "footR": Vector3(-10, 0, 20)}], [1.75, {}]],
	"wind_slam": [[0.0, {}], [0.45, RAISE]], "slam": [[0.0, RAISE], [0.13, DOWN, CROUCH]], "stuck": [[0.0, DOWN, CROUCH]],
	"wind_pound": [[0.0, {}], [0.30, {"torso": Vector3(-14, 0, 0), "head": Vector3(4, 0, 0), "uarmL": Vector3(-120, 0, 40), "farmL": Vector3(-60, 0, 0), "uarmR": Vector3(-120, 0, -40), "farmR": Vector3(-60, 0, 0)}]], "pound": [[0.0, {"torso": Vector3(-14, 0, 0), "uarmL": Vector3(-120, 0, 40), "farmL": Vector3(-60, 0, 0), "uarmR": Vector3(-120, 0, -40), "farmR": Vector3(-60, 0, 0)}], [0.12, LEAN, CROUCH]],
	"wind_root": [[0.0, {}], [0.35, CAST]], "root": [[0.0, CAST], [0.14, {"torso": Vector3(18, -14, 0), "head": Vector3(-14, 12, 0), "uarmR": Vector3(-126, 0, -10), "farmR": Vector3(-34, 0, 0), "handR": Vector3(20, 0, 0), "uarmL": Vector3(-14, 0, 14), "farmL": Vector3(-78, 0, -10)}]],
	"wind_sweep": [[0.0, {}], [0.42, BACK]], "sweep": [[0.0, BACK], [0.13, {"torso": Vector3(20, -6, 0), "head": Vector3(-14, 4, 0), "uarmL": Vector3(-58, 0, 12), "farmL": Vector3(-8, 0, 0), "uarmR": Vector3(20, 0, -24), "farmR": Vector3(-40, 0, 0)}], [0.27, {"torso": Vector3(18, -66, 0), "head": Vector3(-12, 46, 0), "uarmL": Vector3(-60, 0, -14), "farmL": Vector3(-16, 0, 0), "uarmR": Vector3(24, 0, -30), "farmR": Vector3(-40, 0, 0)}]],
	"still": [[0.0, {}], [0.5, {"torso": Vector3(20, 0, 0), "head": Vector3(2, 0, 0), "uarmL": Vector3(-4, 0, 24), "farmL": Vector3(-14, 0, 0), "uarmR": Vector3(-4, 0, -24), "farmR": Vector3(-14, 0, 0)}, KNEEL]],
	"flinch": [[0.0, {"torso": Vector3(20, 0, 0)}, KNEEL], [0.10, {"torso": Vector3(-16, 0, 0), "head": Vector3(-22, 0, 0), "uarmL": Vector3(-20, 0, 60), "farmL": Vector3(-60, 0, 0), "uarmR": Vector3(-20, 0, -60), "farmR": Vector3(-60, 0, 0)}, KNEEL], [0.7, {}]],
	"die": [[0.0, {"torso": Vector3(20, 0, 0)}, KNEEL], [0.12, {"torso": Vector3(-18, 0, 0), "head": Vector3(-26, 0, 0), "uarmL": Vector3(-30, 0, 70), "farmL": Vector3(-40, 0, 0), "uarmR": Vector3(-30, 0, -70), "farmR": Vector3(-40, 0, 0)}, KNEEL], [1.0, {"torso": Vector3(-14, 0, 0), "head": Vector3(-22, 0, 0), "uarmL": Vector3(-20, 0, 60), "farmL": Vector3(-30, 0, 0), "uarmR": Vector3(-20, 0, -60), "farmR": Vector3(-30, 0, 0)}, KNEEL], [1.9, {"torso": Vector3(30, 0, 0), "head": Vector3(26, 0, 0), "uarmL": Vector3(-34, 0, 6), "farmL": Vector3(-10, 0, 0), "uarmR": Vector3(-30, 0, -6), "farmR": Vector3(-10, 0, 0)}, KNEEL]],
	"sit": [[0.0, {"torso": Vector3(22, 0, 0), "head": Vector3(12, 0, 0), "uarmL": Vector3(-26, 0, 10), "farmL": Vector3(-34, 0, -6), "uarmR": Vector3(-26, 0, -10), "farmR": Vector3(-34, 0, 6)}, KNEEL]],
	"offer": [[0.0, {}], [0.8, {"torso": Vector3(30, 0, 0), "head": Vector3(4, 0, 0), "uarmL": Vector3(-26, 0, 10), "farmL": Vector3(-34, 0, -6), "uarmR": Vector3(-64, 0, 4), "farmR": Vector3(-26, 0, 0), "handR": Vector3(-84, 0, 0)}, KNEEL]],
	"touch": [[0.0, {}], [0.8, {"torso": Vector3(26, 0, 0), "head": Vector3(6, 0, 0), "uarmL": Vector3(-70, 0, -6), "farmL": Vector3(-30, 0, 0), "handL": Vector3(-20, 0, 0), "uarmR": Vector3(-26, 0, -10), "farmR": Vector3(-34, 0, 6)}, KNEEL]]}
const OPEN := {"wind_pound": 3, "pound": 3, "wind_root": 2, "root": 2, "wind_sweep": 1, "sweep": 1, "offer": 2, "touch": 1, "still": 3, "flinch": 3, "die": 3, "sit": 3}   # алга дэлгэх: 1 зүүн, 2 баруун
# царай (эзний зурсан 6 + 6): [дээд зовхи, доод зовхи, хөмсөгний налуу, хөмсөгний өндөр, эрүү 0..1, уруулын зураас, нүдний хэмжээ]
const FACE := {"grim": [-14, 20, 18, -0.004, 0.0, "F", 1.0], "roar": [-22, 20, 16, 0.002, 1.0, "", 1.1], "snarl": [-14, 20, 20, -0.004, 0.30, "", 1.0], "rage": [-14, 18, 22, -0.002, 0.62, "", 1.05], "pain": [-12, 18, 12, 0.0, 0.14, "", 1.0], "sleep": [20, 20, -14, 0.002, 0.0, "F", 1.0],
	"kind": [-24, -24, -8, 0.006, 0.0, "S", 1.0], "laugh": [-26, -26, -10, 0.010, 0.75, "", 1.0], "wow": [-48, 44, -10, 0.014, 0.34, "", 1.12], "stern": [-10, 12, 18, -0.002, 0.0, "F", 1.0], "calm": [20, 20, -4, 0.004, 0.0, "S", 1.0], "shout": [-24, 22, 18, 0.004, 0.95, "", 1.05], "soft": [-22, 24, -8, 0.006, 0.0, "S", 1.0], "sad": [-12, 18, -16, 0.004, 0.0, "F", 1.0]}
const VOWEL := {"а": 0.62, "я": 0.62, "о": 0.5, "ё": 0.5, "ө": 0.42, "у": 0.28, "ү": 0.28, "ю": 0.28, "э": 0.42, "е": 0.42, "и": 0.24, "ы": 0.24, "й": 0.2}
var cur := {}; var from := {}; var lag := Vector3.ZERO; var spin := Vector3.ZERO
var heal := 0.0; var calm := false                       # calm: эдгэрсэн, талст алга
var mood := "grim"; var F0 := [-6.0, 14.0, 20.0, -0.004, 0.0, 1.0]; var blink := 0.0; var blink_t := 2.0
var say := ""; var at := 0.0; var speed := 24.0; var talking := false; var gape := 0.0
var knot := 0.0; var knot_to := 0.0; var broken := false # зангилаа ил гарах 0..1
func _init() -> void:
	kind = "avarga"; root.scale = Vector3.ONE * SIZE; rig("avarga", UP, 0.0028, 1.6)
	mat.shader = _shader("avarga", SKIN.replace("GAMMA", "1.32")); bare.shader = mat.shader; look_()
func look_() -> void: _uni("heal", heal)
func play(a: String) -> void: from = cur.duplicate(); super(a)
func face(m: String) -> void: mood = m
func snap() -> void: var m: Array = FACE[mood]; F0 = [m[0], m[1], m[2], m[3], m[4], m[6]]
func speak(s: String) -> void: say = s; at = 0.0; talking = true
func hush() -> void: talking = false
func _key(k: Array) -> Dictionary:
	var p := IDLE.duplicate(); for i in range(1, k.size()): p.merge(k[i], true)
	return p
func _xf(n: String) -> Transform3D:   # root дотор
	var x: Transform3D = part[n].transform
	while UP.has(n): n = UP[n]; x = part[n].transform * x
	return x
func spot(n: String, o := Vector3.ZERO) -> Vector3: return global_transform * root.transform * _xf(n) * o   # хэсгийн цэг, дэлхийн байрлалаар
func pose() -> void:
	var P: Dictionary; var b := sin(clock * 1.7)
	if POSE.has(act):
		var K: Array = POSE[act]; var i := 0
		while i < K.size() - 1 and t > K[i + 1][0]: i += 1
		if i >= K.size() - 1: P = _key(K[-1])
		else:
			var p0 := _key(K[i]); var p1 := _key(K[i + 1]); var f: float = (t - K[i][0]) / (K[i + 1][0] - K[i][0]); f = f * f * (3.0 - 2.0 * f) if not act in ["slam", "pound", "sweep"] else f; P = {}
			for n in p0: P[n] = (p0[n] as Vector3).lerp(p1[n], f)
	else: P = IDLE.duplicate()
	match act:
		"walk", "run", "alert":
			ph = fposmod(ph + dt * vel * 0.44, 1.0); var k := clampf(absf(vel) * 1.6, 0.0, 1.0); var s := sin(ph * TAU); var c := cos(ph * TAU)
			for w in [["L", s, c, 1.0], ["R", -s, -c, -1.0]]: var u := maxf(0.0, w[2]); P["thigh" + w[0]] += Vector3(-w[1] * 22.0 - u * 12.0, 0, 0) * k; P["shin" + w[0]] += Vector3(u * 32.0, 0, 0) * k; P["foot" + w[0]] += Vector3(w[1] * 10.0 - u * 8.0, 0, 0) * k; P["uarm" + w[0]] += Vector3(w[1] * 16.0, 0, 0) * k
			P.torso += Vector3(b * 1.2, -s * 8.0 * k, s * 3.0 * k); P.pelvis += Vector3(0, s * 5.0 * k, 0); P.head.y += s * 6.0 * k
		"roar": if t > 0.5 and t < 1.4: P.head += Vector3(sin(t * 60.0) * 1.5, sin(t * 47.0) * 2.0, 0)
		"wind_slam", "wind_pound", "wind_sweep", "wind_root": P.torso += Vector3(sin(t * 46.0), 0, 0) * 0.7
		"stuck", "still": P.torso.x += b * 1.6; P.head.x += sin(clock * 1.3) * 2.0
		_: P.torso.x += b * 1.3; P.head.x -= b * 0.7; P.uarmL.z += b * 1.4; P.uarmR.z -= b * 1.4
	var w := smoothstep(0.0, 0.16, t) if not act in ["slam", "pound", "sweep", "stuck", "flinch"] else 1.0
	for n in P: cur[n] = P[n] if w >= 1.0 or not from.has(n) else (from[n] as Vector3).lerp(P[n], w)
	cur.head += spin
	for n in cur:
		if not n.begins_with("hand"): _r(n, cur[n].x, cur[n].y, cur[n].z)
	cur.head -= spin; var op: int = OPEN.get(act, 0)
	for s in ["L", "R"]:
		var a: Vector3 = cur["hand" + s]; var o := op & (1 if s == "L" else 2) > 0; _r("fist" + s, a.x, a.y, a.z); _r("palm" + s, a.x, a.y, a.z); part["fist" + s].visible = not o; part["palm" + s].visible = o
	# сахал, нөмрөг, банзал биеийг хоцорч дагана
	var q: Vector3 = cur.torso + cur.head; lag = lag.lerp(q, 1.0 - exp(-dt * 6.0)) if dt > 0.0 else q; var o2 := (lag - q).limit_length(36.0); _face()
	_r("beard", clampf(-q.x * 0.7 + o2.x * 0.4 - part.jaw.rotation_degrees.x, -58.0, 26.0) + sin(clock * 1.9 + 1.0) * 1.5, o2.y * 0.4, 0)
	for s in ["L", "R"]:
		var a: Vector3 = cur["uarm" + s]; var m := 1.0 if s == "L" else -1.0; _r("cape" + s, clampf(a.x * 0.42, -70.0, 14.0), 0, clampf(a.z * m, 0.0, 80.0) * 0.50 * m); _r("sk" + s, clampf(cur["thigh" + s].x * 0.45, -40.0, 10.0), 0, clampf(cur["thigh" + s].z * m + 1.0, 0.0, 30.0) * m)
	var hi := minf(cur.thighL.x, cur.thighR.x); _r("skF", clampf(hi * 0.85 + 6.0, -78.0, 5.0) + sin(clock * 1.6) * 1.5); _r("skB", clampf(maxf(cur.thighL.x, cur.thighR.x) + 5.0, 2.0, 26.0))
	# аль доод ул, өвдгийг газарт хүргэнэ
	var lo := 9.0
	for s in ["L", "R"]:
		var g := _xf("foot" + s); for z in [-0.09, 0.17]: lo = minf(lo, (g * Vector3(0, -0.095, z)).y)
		lo = minf(lo, (_xf("shin" + s) * Vector3(0, 0, 0.0)).y - 0.082)
	root.position = Vector3(0, lift - lo * SIZE, 0)
	# зангилаа, талст
	knot = move_toward(knot, knot_to, dt * 3.0); part.knot.visible = not broken; if not broken: part.knot.scale = Vector3.ONE * (1.0 + 0.55 * knot + (0.06 + 0.10 * knot) * sin(clock * (4.0 + 5.0 * knot)))
	_uni("pulse", (0.5 + 0.5 * sin(clock * 3.0)) * (0.5 + knot)); if (broken or heal > 0.0) and is_inside_tree(): _uni("core", spot("knot"))
	var z := 0.001 if calm or heal > 0.75 else 1.0 - smoothstep(0.05, 0.5, heal); for n in ["crysL", "crysR", "crysT", "crysZ", "crysY"]: part[n].visible = z > 0.01; part[n].scale = Vector3.ONE * maxf(z, 0.01) if n == "crysT" else Vector3.ONE
	part.bud.visible = heal > 0.6; part.jims.visible = act == "offer"; if act == "offer": part.jims.position = root.transform.affine_inverse() * (transform.affine_inverse() * spot("palmR", Vector3(0.045, -0.095, 0.01))); part.jims.scale = Vector3.ONE * smoothstep(0.5, 1.1, t) * 1.5
func _face() -> void:
	blink_t -= dt; if blink_t < 0.0: blink_t = randf_range(2.2, 5.0); blink = 1.0
	blink = maxf(0.0, blink - dt * 6.0); var m: Array = FACE[mood]; var k := 1.0 - exp(-dt * 14.0); var tgt := [m[0], m[1], m[2], m[3], m[4], m[6]]
	if talking:
		at += dt * speed; var i := int(at)
		if i >= say.length(): talking = false
		else: gape = VOWEL.get(say[i].to_lower(), gape * 0.86 if say[i] != " " else 0.05)
		tgt[4] = maxf(0.04, gape)
	for i in 6: F0[i] = lerpf(F0[i], tgt[i], k if i != 4 else 1.0 - exp(-dt * 24.0))
	var shut := sin(blink * PI) if tgt[0] < 0.0 and tgt[1] > 0.0 and heal > 0.5 else 0.0; var j: float = F0[4]
	for s in ["L", "R"]:
		var u := 1.0 if s == "L" else -1.0; _r("lid" + s, lerpf(F0[0], 20.0, shut), 0, 0); _r("low" + s, lerpf(F0[1], 20.0, shut), 0, 0); _r("brow" + s, 0, 0, F0[2] * u, Vector3(0, F0[3], 0)); part["eye" + s].scale = Vector3.ONE * F0[5]
	_r("jaw", 26.0 * j, 0, 0, Vector3(0, 0.0145 - 0.020 * j, 0.003)); var line := "S" if talking and F0[2] < 0.0 else String(m[5]); part.lipS.visible = j < 0.12 and line == "S"; part.lipF.visible = j < 0.12 and line == "F"
