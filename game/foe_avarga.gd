# Ойн аварга (сүүлийн босс). Загвар env/avarga.glb (tools/build_avarga.py), 1.0 өндөртэй, SIZE дахин томорно. heal 0 = хараалтай, 1 = эдгэрсэн.
# Хөдөлгөөний суурь titan.gd (хөл газраа гишгэнэ, хүч биеэр дамжина), тулааны ухаан boss4.gd, тоо foes.gd DATA.avarga
extends "res://titan.gd"
const SIZE := 3.3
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
static func v(x: float, y := 0.0, z := 0.0) -> Vector3: return Vector3(x, y, z)
static func mix(a: Dictionary, b: Dictionary) -> Dictionary: var g := a.duplicate(); g.merge(b, true); return g
static func both(x: float, y: float, z: float) -> Dictionary: return {"R": v(-x, y, z), "L": v(x, y, z)}   # хоёр гар ижил
# C, D: баруун, зүүн гарын нурууны зүг [хажуу, дээш өнцөг]: (0, 0) урагш, (0, 90) алга газар руу
static var REST_ := {"hip": v(0, -.034, 0), "pel": v(3, 0), "tor": v(13, 0), "nek": v(-8, 0), "R": v(-.335, .415, .100), "L": v(.335, .415, .100), "C": v(-20, 4), "D": v(20, 4), "eR": v(-.7, -.2, -1), "eL": v(.7, -.2, -1), "fL": v(.165, 14, .050), "fR": v(-.165, -14, -.040), "m": v(0)}
static var UPB := mix({"hip": v(0, -.020, -.070), "pel": v(-8), "tor": v(-20), "nek": v(12), "C": v(0, -30), "D": v(0, -30), "eR": v(-1, .1, .4), "eL": v(1, .1, .4), "fL": v(.165, 8, .130), "fR": v(-.175, -18, -.110)}, both(.120, 1.100, .020))
static var DOWN := mix({"hip": v(0, -.165, .080), "pel": v(26), "tor": v(56), "nek": v(-44), "C": v(-10, 25), "D": v(10, 25), "eR": v(-1, .5, -.2), "eL": v(1, .5, -.2), "fL": v(.180, 10, .260), "fR": v(-.190, -30, -.180)}, both(.125, .100, .560))
static var FLAT := mix({"hip": v(0, -.170, .060), "pel": v(26), "tor": v(54), "nek": v(-46), "C": v(-12, 78), "D": v(12, 78), "eR": v(-1, .4, -.2), "eL": v(1, .4, -.2), "fL": v(.190, 16, .200), "fR": v(-.190, -20, -.120)}, both(.235, .085, .500))
static var KNEE := mix({"hip": v(0, -.225, .02), "pel": v(10), "tor": v(20), "nek": v(6), "C": v(-20, 30), "D": v(20, 30), "eR": v(-.8, .2, -.8), "eL": v(.8, .2, -.8), "fL": v(.160, 8, .225), "fR": v(-.150, -4, -.250)}, {"R": v(-.215, .300, .200), "L": v(.190, .365, .300)})
static var ARCH := mix({"hip": v(0, -.060, -.02), "pel": v(-6), "tor": v(-22), "nek": v(-16), "C": v(-40, -20), "D": v(40, -20), "eR": v(-.4, -1, -.3), "eL": v(.4, -1, -.3), "fL": v(.200, 20, .060), "fR": v(-.205, -24, -.070)}, both(.480, .860, .060))
static var CAST := {"hip": v(-.01, -.060, -.03), "pel": v(2, 14), "tor": v(4, 22), "nek": v(-4, -30), "R": v(-.300, .930, .250), "C": v(0, 80), "eR": v(-1, -.4, -.4), "L": v(.300, .560, .200), "D": v(30, 10), "fL": v(.165, 6, .120), "fR": v(-.180, -30, -.080)}
static var HAUL := {"hip": v(.0, -.120, .03), "pel": v(12, -10), "tor": v(28, -10), "nek": v(-22, 12), "R": v(-.150, .520, .400), "C": v(0, 30), "eR": v(-1, .2, -.3), "L": v(.300, .500, .260), "D": v(20, 10), "fL": v(.170, 6, .200), "fR": v(-.185, -26, -.120)}
static var BEND := mix({"hip": v(0, -.250, .03), "pel": v(2), "tor": v(-4), "nek": v(30, 0, 6), "C": v(-30, -20), "D": v(30, -20), "eR": v(-1, -.2, -.4), "eL": v(1, -.2, -.4), "fL": v(.185, 14, .225), "fR": v(-.180, -10, -.250)}, both(.370, .200, .120))
# үйлдэл: [[хугацаа, зорилго, пүршний хурд], ...]
static var ACTS := {
	"walk": [[0.0, mix({"hip": v(0, -.050, .015), "tor": v(17), "nek": v(-12)}, both(.330, .420, .120)), 6.5]],
	"roar": [[0.0, mix({"hip": v(0, -.140, .02), "pel": v(12), "tor": v(38), "nek": v(12), "C": v(-60, 0), "D": v(60, 0)}, both(.170, .420, .270)), 8.0], [0.45, ARCH, 13.0], [1.45, {}, 5.5]],
	"stun": [[0.0, mix({"tor": v(-16, 0, 6), "nek": v(-26, 0, 12)}, both(.430, .620, .140)), 14.0], [0.35, mix({"hip": v(0, -.110, .02), "tor": v(32, 0, -4), "nek": v(12)}, both(.270, .310, .190)), 6.0]],
	# хоёр нударгаараа буулгах
	"wind_slam": [[0.0, mix({"hip": v(0, -.110, .02), "pel": v(10), "tor": v(32), "nek": v(-16)}, both(.150, .380, .300)), 8.5], [0.28, UPB, 8.0]],
	"slam": [[0.0, mix(UPB, {"hip": v(0, .0, .05), "tor": v(-10), "fL": v(.180, 10, .260)}), 26.0], [0.07, DOWN, 26.0]],
	"stuck": [[0.0, DOWN, 18.0], [0.5, mix(DOWN, {"hip": v(0, -.150, .02), "tor": v(48), "nek": v(-30)}), 5.0]],
	# хоёр алгаараа газар цохих: давалгаа
	"wind_pound": [[0.0, mix({"hip": v(0, -.030, -.03), "pel": v(-6), "tor": v(-12), "nek": v(4), "C": v(-20, 10), "D": v(20, 10), "eR": v(-1, .2, .1), "eL": v(1, .2, .1)}, both(.400, .960, .080)), 8.0]],
	"pound": [[0.0, FLAT, 27.0], [0.5, mix(FLAT, {"hip": v(0, -.150, .04), "tor": v(46), "nek": v(-34)}), 5.0]],
	# газраас үндэс ургуулах, татах
	"wind_root": [[0.0, CAST, 8.0]], "wind_grab": [[0.0, CAST, 8.0]],
	"root": [[0.0, HAUL, 20.0], [0.35, {}, 6.0]], "grab": [[0.0, HAUL, 20.0]], "hold": [[0.0, HAUL, 9.0]],
	# гараараа шүүрдэх
	"wind_sweep": [[0.0, {"hip": v(.020, -.080, -.04), "pel": v(4, 34), "tor": v(12, 42), "nek": v(-6, -40), "L": v(.420, .620, -.140), "D": v(120, 0), "eL": v(.5, .3, -1), "R": v(-.200, .560, .280), "C": v(-10, 10), "fL": v(.180, 40, -.040), "fR": v(-.150, 10, .150)}, 8.0]],
	"sweep": [[0.0, {"hip": v(.0, -.110, .05), "pel": v(10, 0), "tor": v(28, 8), "nek": v(-20, -4), "L": v(.300, .460, .380), "D": v(60, 6), "eL": v(1, .2, -.2), "R": v(-.360, .560, .0), "fL": v(.180, 30, .060), "fR": v(-.170, 0, .160)}, 24.0], [0.10, {"hip": v(-.030, -.110, .05), "pel": v(10, -30), "tor": v(24, -36), "nek": v(-16, 40), "L": v(-.080, .480, .420), "D": v(-40, 6), "eL": v(1, .2, .2), "R": v(-.400, .600, -.100), "fL": v(.180, 30, .060), "fR": v(-.170, 0, .160)}, 25.0], [0.19, {"hip": v(-.030, -.100, .04), "pel": v(8, -38), "tor": v(20, -46), "nek": v(-14, 50), "L": v(-.240, .560, .300), "D": v(-90, 6), "eL": v(1, .2, .3), "R": v(-.420, .620, -.140), "fL": v(.180, 30, .060), "fR": v(-.170, 0, .160)}, 18.0]],
	"rest": [[0.0, mix({"hip": v(0, -.110, .02), "pel": v(10), "tor": v(32), "nek": v(-12)}, both(.250, .350, .250)), 6.0], [0.6, {}, 5.5]],
	"wind_stomp": [[0.0, mix({"hip": v(-.055, -.024, -.04), "pel": v(-6, 0, -6), "tor": v(-6, 0, -10), "nek": v(16)}, both(.430, .640, .080)), 9.0]],
	"stomp": [[0.0, mix({"hip": v(.040, -.130, .05), "pel": v(12), "tor": v(28), "nek": v(-16), "fL": v(.140, 8, .170)}, both(.350, .420, .200)), 26.0], [0.40, {}, 7.0]],
	"stagger": [[0.0, mix({"hip": v(0, -.08, -.12), "tor": v(-20, 10, 6), "nek": v(-22)}, both(.420, .640, .140)), 15.0], [0.34, KNEE, 8.0]],
	"rise_": [[0.0, mix(KNEE, {"hip": v(0, -.16, .02), "tor": v(34)}), 9.0], [0.35, {}, 6.0]],
	"pinned": [[0.0, UPB, 10.0], [0.30, mix({"hip": v(0, -.130, .06), "pel": v(12), "tor": v(28), "nek": v(-24), "C": v(-10, 10), "D": v(10, 10), "fL": v(.180, 10, .230), "fR": v(-.190, -30, -.160)}, {"R": v(-.150, .560, .400), "L": v(.140, .600, .400)}), 10.0]],
	# хар хүчтэйгээ тэмцэх: толгойгоо барина
	"pain": [[0.0, mix({"hip": v(0, -.140, .0), "pel": v(10), "tor": v(32), "nek": v(14), "C": v(-80, 20), "D": v(80, 20), "eR": v(-.9, -1, .2), "eL": v(.9, -1, .2)}, both(.150, .745, .330)), 7.0]],
	# исгэрээнд зогсоно: бөхийж, хар зангилаа нь ойртоно
	"still": [[0.0, mix(BEND, {}), 5.0]],
	"flinch": [[0.0, mix({"hip": v(0, -.13, -.09), "tor": v(-14, 12, 5), "nek": v(-22, 8, 8)}, both(.440, .700, .160)), 17.0], [0.45, {}, 6.5]],
	"die": [[0.0, mix({"hip": v(0, -.09, -.08), "tor": v(-22, 8, 4), "nek": v(-28)}, both(.460, .760, .120)), 13.0], [1.0, mix(KNEE, {"tor": v(-8), "nek": v(-24), "R": v(-.400, .560, .100), "L": v(.400, .560, .100)}), 6.0], [2.0, mix(KNEE, {"tor": v(30), "nek": v(22)}), 4.0]],
	# яриа (saga.gd "heal"), амарч суух
	"sit": [[0.0, KNEE, 5.0]],
	"offer": [[0.0, mix(KNEE, {"tor": v(28), "nek": v(2), "R": v(-.120, .470, .420), "C": v(0, -82), "eR": v(-1, -.6, -.2)}), 5.0]],
	"touch": [[0.0, mix(KNEE, {"tor": v(28, -8), "nek": v(4), "L": v(.130, .400, .430), "D": v(10, 60), "eL": v(1, -.2, -.2)}), 5.0]],
	"bless": [[0.0, mix({"tor": v(-12), "nek": v(-14), "C": v(0, 40), "D": v(0, 40), "eR": v(-1, 0, .3), "eL": v(1, 0, .3)}, both(.240, 1.080, .160)), 4.5], [2.4, mix({"tor": v(2), "nek": v(-8), "C": v(-60, 40), "D": v(60, 40), "eR": v(-.6, -1, -.2), "eL": v(.6, -1, -.2)}, both(.560, .720, .120)), 4.0]],
	# анх уулзах: мод шиг хөшчихсөн байна, дараа нь үндсээ сугалан босно (saga.gd "meet")
	"tree": [[0.0, mix({"hip": v(0, -.012, 0), "pel": v(0), "tor": v(4), "nek": v(34), "C": v(-70, -30), "D": v(70, -30), "eR": v(-1, .4, .1), "eL": v(1, .4, .1), "fL": v(.120, 6, .02), "fR": v(-.120, -6, -.02)}, {"R": v(-.400, 1.080, .040), "L": v(.300, 1.130, -.040)}), 3.0]],
	"uproot": [[0.0, mix({"hip": v(0, -.060, .0), "tor": v(16, 0, 5), "nek": v(10)}, both(.400, .780, .160)), 4.5], [0.55, mix({"hip": v(-.050, -.050, .0), "pel": v(4, 0, -5), "tor": v(20, 0, -8), "nek": v(-6)}, both(.380, .520, .200)), 7.0], [1.15, mix({"hip": v(.050, -.050, .02), "pel": v(4, 0, 5), "tor": v(18, 0, 8), "nek": v(-10)}, both(.380, .480, .200)), 7.0], [1.75, {}, 5.0]]}
const OPEN := {"stun": 3, "pain": 3, "wind_grab": 2, "grab": 2, "wind_pound": 3, "pound": 3, "wind_root": 2, "root": 2, "wind_sweep": 1, "sweep": 1, "offer": 2, "touch": 1, "bless": 3, "still": 3, "flinch": 3, "die": 3, "sit": 3, "tree": 3, "uproot": 3, "stagger": 3, "stomp": 3, "wind_stomp": 3}   # алга дэлгэх: 1 зүүн, 2 баруун
# царай (эзний зурсан 6 + 6): [дээд зовхи, доод зовхи, хөмсөгний налуу, хөмсөгний өндөр, эрүү 0..1, уруулын зураас, нүдний хэмжээ]
const FACE := {"grim": [-14, 20, 18, -0.004, 0.0, "F", 1.0], "roar": [-22, 20, 16, 0.002, 1.0, "", 1.1], "snarl": [-14, 20, 20, -0.004, 0.30, "", 1.0], "rage": [-14, 18, 22, -0.002, 0.62, "", 1.05], "pain": [-12, 18, 12, 0.0, 0.14, "", 1.0], "sleep": [20, 20, -14, 0.002, 0.0, "F", 1.0],
	"kind": [-24, -24, -8, 0.006, 0.0, "S", 1.0], "laugh": [-26, -26, -10, 0.010, 0.75, "", 1.0], "wow": [-48, 44, -10, 0.014, 0.34, "", 1.12], "stern": [-10, 12, 18, -0.002, 0.0, "F", 1.0], "calm": [20, 20, -4, 0.004, 0.0, "S", 1.0], "shout": [-24, 22, 18, 0.004, 0.95, "", 1.05], "soft": [-22, 24, -8, 0.006, 0.0, "S", 1.0], "sad": [-12, 18, -16, 0.004, 0.0, "F", 1.0]}
const VOWEL := {"а": 0.62, "я": 0.62, "о": 0.5, "ё": 0.5, "ө": 0.42, "у": 0.28, "ү": 0.28, "ю": 0.28, "э": 0.42, "е": 0.42, "и": 0.24, "ы": 0.24, "й": 0.2}
var spin := Vector3.ZERO; var way := 1.0
var heal := 0.0                                          # calm: эдгэрсэн, талст алга
var mood := "grim"; var F0 := [-6.0, 14.0, 20.0, -0.004, 0.0, 1.0]; var blink := 0.0; var blink_t := 2.0
var say := ""; var at := 0.0; var speed := 24.0; var talking := false; var gape := 0.0
var knot := 0.0; var knot_to := 0.0; var broken := false # зангилаа ил гарах 0..1
const KNOTS := 3
var stage := 0; var knots := KNOTS; var vanish := 0.0
func _init() -> void:
	wide = Vector2(0.80, 0.80); touch_ = 1.0; HAND = "fist"; BASE = REST_; KEYS = ACTS; ankle = 0.095; back_ = 0.03; fist = Vector3(0, -.070, .010)
	CLOTH = [["beard", 7.0, 0.85, [-60.0, 30.0, 30.0]], ["skF", 4.0, 0.0, [-20.0, 10.0, 10.0]], ["skB", 4.0, 0.0, [-6.0, 24.0, 10.0]]]
	kind = "avarga"; big = true; setup("avarga", UP, SIZE, 0.0028, 1.6)
	mat.shader = _shader("avarga", SKIN.replace("GAMMA", "1.32")); bare.shader = mat.shader; heal_()
func keys_of(a: String) -> Array: return ACTS["walk"] if a in ["run", "alert", "leave"] else ACTS.get(a, [])
func heal_() -> void: _uni("heal", heal)
func face(m: String) -> void: mood = m
func snap() -> void:   # шууд энэ позонд: үсрэлтгүй эхлэх
	var m: Array = FACE[mood]; F0 = [m[0], m[1], m[2], m[3], m[4], m[6]]; var g := _goal(act, maxf(t, 9.0)); for c in g: X[c] = g[c]; V[c] = Vector3.ZERO
	plant(); trail.clear()
func speak(s: String) -> void: say = s; at = 0.0; talking = true
func hush() -> void: talking = false
func spot(n: String, o := Vector3.ZERO) -> Vector3: return pt(n, o)
func extra(g: Dictionary) -> void:
	legup.L = lerpf(legup.L, 0.17 if act == "wind_stomp" and t > 0.12 else 0.0, 0.10 if act == "wind_stomp" else 0.30); g.nek += spin; var b := sin(clock * 1.3)
	match act:
		"stun": g.tor += Vector3(sin(t * 3.0) * 5.0, 0, sin(t * 2.3) * 9.0); g.nek += Vector3(cos(t * 4.0) * 9.0, 0, sin(t * 4.0) * 14.0); g.hip += Vector3(sin(t * 2.3) * 0.02, 0, 0)
		"pain": g.tor += Vector3(sin(t * 5.0) * 4.0, sin(t * 3.1) * 12.0, 0); g.nek.y += sin(t * 4.3) * 16.0; g.hip.x += sin(t * 3.1) * 0.02
		"hold": g.R.z += sin(t * 9.0) * 0.03; g.tor.x -= maxf(0.0, sin(t * 9.0)) * 5.0
		"pinned": g.tor += Vector3(sin(t * 31.0) * 2.0, sin(t * 4.0) * 5.0, 0); g.L.y += sin(t * 27.0) * 0.02
		"stagger", "stuck": if t > 0.5: g.tor.x += sin(t * 4.2) * 3.0
		"still": g.tor.x += b * 2.0; g.nek.x += b * 2.0
		"sit", "offer", "touch": g.tor.x += b * 1.2
		"tree": g.tor.z += sin(clock * 0.6) * 0.8
func struck(f: int, s: float) -> void: if act != "still": super(f, s)
func pose() -> void:
	super(); if X.is_empty(): return
	var op: int = OPEN.get(act, 0)
	for s in ["L", "R"]: var o := op & (1 if s == "L" else 2) > 0; part["palm" + s].transform = part["fist" + s].transform; part["fist" + s].visible = not o; part["palm" + s].visible = o
	_face()
	# зангилаа, талст
	knot = move_toward(knot, knot_to, dt * 3.0); part.knot.visible = not broken; if not broken: part.knot.scale = Vector3.ONE * (1.0 + 0.55 * knot + (0.06 + 0.10 * knot) * sin(clock * (4.0 + 5.0 * knot)))
	_uni("pulse", (0.5 + 0.5 * sin(clock * 3.0)) * (0.5 + knot)); if (broken or heal > 0.0) and is_inside_tree(): _uni("core", spot("knot"))
	var z := 0.001 if calm or heal > 0.75 else 1.0 - smoothstep(0.05, 0.5, heal); for n in ["crysL", "crysR", "crysT", "crysZ", "crysY"]: part[n].visible = z > 0.01; part[n].scale = Vector3.ONE * maxf(z, 0.01) if n == "crysT" else Vector3.ONE
	part.bud.visible = heal > 0.6; part.jims.visible = act == "offer"; if act == "offer": part.jims.position = root.transform.affine_inverse() * (_me().affine_inverse() * spot("palmR", Vector3(0.0, -0.10, -0.045))); part.jims.scale = Vector3.ONE * smoothstep(0.5, 1.1, t) * 1.5
func _cloth() -> void:
	super()
	for s in ["L", "R"]:   # нөмрөг дал дагана, банзал гуянд түлхэгдэнэ
		var o := 1.0 if s == "L" else -1.0; var a: Vector3 = (part["uarm" + s].transform.basis * (piv["farm" + s] as Vector3)).normalized(); _r("cape" + s, clampf(-rad_to_deg(atan2(a.z, 0.75 + maxf(-a.y, 0.0))) * 0.75, -62.0, 26.0), 0, clampf(rad_to_deg(asin(clampf(a.x * o, -1.0, 1.0))) - 18.0, -4.0, 62.0) * 0.62 * o)
	var th := {}
	for s in ["L", "R"]: var d: Vector3 = (part["thigh" + s].transform.basis * (piv["shin" + s] as Vector3)).normalized(); th[s] = Vector2(rad_to_deg(atan2(d.z, maxf(-d.y, 0.05))), rad_to_deg(atan2(d.x, maxf(-d.y, 0.05)))); var o := 1.0 if s == "L" else -1.0; _r("sk" + s, -clampf(th[s].x, -40, 80) * 0.5, 0, maxf(0.0, th[s].y * o - 14.0) * 0.9 * o)
	part.skF.rotation_degrees.x = minf(part.skF.rotation_degrees.x, -clampf(maxf(th.L.x, th.R.x) - 6.0, 0.0, 84.0) * 0.92); part.skB.rotation_degrees.x = maxf(part.skB.rotation_degrees.x, clampf(-minf(th.L.x, th.R.x) - 6.0, 0.0, 60.0) * 0.9)
func _gone() -> float: return vanish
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


# ---- тулаан (boss4.gd). stage 0: хүч, 1: хар хүч, 2: исгэрээ, зангилаа
const TELL := {"wind_slam": "Бултах!", "wind_pound": "Үсэр!", "wind_root": "Бултах!", "wind_grab": "Бултах!", "wind_sweep": "Суу!", "wind_stomp": "Холдо!", "still": "Үсэрч цохь!", "hold": "Олон дар!", "pinned": "Исгэр!"}
func fresh() -> void: stage = 0; knots = KNOTS; broken = false; heal = 0.0; knot = 0.0; knot_to = 0.0; calm = false; mood = "grim"; vanish = 0.0; heal_()
func settle(won: bool) -> void:   # тулаан дууссан: ялсан бол эдгэрч, байрандаа сууна
	if not won: fresh(); return
	on = true; calm = true; heal = 1.0; broken = true; heal_(); mood = "sleep"; play("sit"); snap()
func hint() -> String: return ("Одоо цохь!" if t < 0.9 else "") if act in ["stuck", "stagger"] else TELL.get(act, "")
func reached(_h: float) -> bool: return vanish < 0.5
func soft() -> float: return 0.0 if act == "roar" else ({"stuck": 1.35, "stagger": 1.6, "stun": 1.2}.get(act, 1.0) as float)
func wake() -> void: play("walk")
func crown() -> Vector3: return spot("head", Vector3(0, 0.20, 0.02))
func lull() -> void:   # Мөнхийн исгэрээ хүрлээ
	if stage == 2 and not act in ["roar", "flinch", "die", "still"]: play("still"); knot_to = 1.0
func step(d: float) -> void:
	super(d)
	if act == "die": heal = clampf((t - 0.7) / 2.6, 0.0, 1.0); heal_()
	if not calm and act != "tree": mood = {"roar": "roar", "slam": "rage", "pound": "rage", "sweep": "rage", "stomp": "rage", "root": "snarl", "grab": "snarl", "hold": "snarl", "stun": "pain", "stagger": "pain", "stuck": "pain", "pinned": "rage", "flinch": "roar", "pain": "pain", "still": "sleep"}.get(act, "snarl" if act.begins_with("wind") or stage == 1 else "grim") if act != "die" else ("roar" if t < 0.9 else "sleep")
