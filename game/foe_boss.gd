# Урт цагаан мангас (босс). Загвар env/boss.glb, 1.0 өндөртэй, SIZE дахин томорно: Жангар өвдгөөр нь орчим. Хөдөлгөөний суурь titan.gd, тулааны ухаан boss3.gd, тоо foes.gd.
extends "res://titan.gd"
const SIZE := 3.2
const UP := {"torso": "pelvis", "head": "torso", "jaw": "head", "beard": "jaw", "mane": "head", "uarmL": "torso", "uarmR": "torso", "farmL": "uarmL", "farmR": "uarmR", "handL": "farmL", "handR": "farmR", "club": "handR", "capeL": "torso", "capeR": "torso", "thighL": "pelvis", "thighR": "pelvis", "shinL": "thighL", "shinR": "thighR", "footL": "shinL", "footR": "shinR", "skF": "pelvis", "skB": "pelvis", "skL": "pelvis", "skR": "pelvis"}
static func v(x: float, y := 0.0, z := 0.0) -> Vector3: return Vector3(x, y, z)
# сул зогсолт: шийдмээ мөрөн дээрээ тавина
static var REST_ := {"hip": v(0, -.040, 0), "pel": v(2, 8), "tor": v(8, -4), "nek": v(-6, 0), "R": v(-.235, .640, .175), "C": v(22, 142), "L": v(.300, .470, .100), "eR": v(-.8, -.6, -.5), "eL": v(.7, 0, -1), "fL": v(.150, 14, .070), "fR": v(-.165, -20, -.060), "m": v(3)}
static var UPB := {"hip": v(0, -.030, -.070), "pel": v(-8, -8), "tor": v(-20, -8), "nek": v(16, 8), "R": v(-.075, 1.075, -.030), "C": v(8, 206), "eR": v(-1, .1, .5), "eL": v(1, .1, .5), "fL": v(.150, 8, .140), "fR": v(-.170, -26, -.110), "m": v(22, 1)}
static var DOWN := {"hip": v(0, -.140, .100), "pel": v(16, 2), "tor": v(46, 4), "nek": v(-34, 0), "R": v(-.045, .345, .420), "C": v(2, -21), "eR": v(-1, .3, -.2), "eL": v(1, .3, -.2), "fL": v(.150, 6, .260), "fR": v(-.180, -30, -.170), "m": v(26, 1)}
static var KNEE := {"hip": v(.02, -.235, .02), "pel": v(10, 0), "tor": v(24, 0), "nek": v(-10, 0), "R": v(-.235, .560, .290), "C": v(-10, -80), "L": v(.165, .345, .330), "eR": v(-1, .2, -.3), "eL": v(1, -.5, -.9), "fL": v(.150, 8, .235), "fR": v(-.140, -4, -.250), "m": v(12)}
static var ARCH := {"hip": v(0, -.060, -.02), "pel": v(-6, 0), "tor": v(-22, 0), "nek": v(-14, 0), "R": v(-.500, .800, .020), "C": v(-70, 48), "L": v(.500, .800, .040), "eR": v(-.4, -1, -.3), "eL": v(.4, -1, -.3), "fL": v(.185, 18, .060), "fR": v(-.195, -24, -.070), "m": v(38)}
static func mix(a: Dictionary, b: Dictionary) -> Dictionary: var g := a.duplicate(); g.merge(b, true); return g
# үйлдэл: [[хугацаа, зорилго, пүршний хурд], ...]
static var ACTS := {
	"walk": [[0.0, {"hip": v(0, -.052, .015), "tor": v(13, -2)}, 7.0]],
	"roar": [[0.0, {"hip": v(0, -.130, .02), "pel": v(12), "tor": v(34, 0), "nek": v(8), "R": v(-.250, .430, .250), "C": v(-20, 10), "L": v(.240, .430, .270)}, 8.0], [0.42, ARCH, 13.0], [1.35, {}, 6.0]],
	"stun": [[0.0, {"tor": v(-16, 0, 6), "nek": v(-24, 0, 12), "R": v(-.360, .640, .120), "C": v(-40, 40), "L": v(.420, .620, .160), "m": v(30)}, 14.0], [0.35, {"hip": v(0, -.110, .02), "tor": v(28, 0, -4), "nek": v(12), "R": v(-.270, .360, .200), "C": v(-18, -28), "L": v(.260, .340, .180), "m": v(24)}, 6.0]],
	# дээрээс буулгах: бөгсөөрөө ухраад, хоёр гараар өргөж, урагш алхаж бүх жингээрээ
	"wind_slam": [[0.0, {"hip": v(0, -.085, -.02), "tor": v(20, -14), "R": v(-.190, .480, .260), "C": v(6, 60), "m": v(8, 1)}, 9.0], [0.26, UPB, 8.5]],
	"slam": [[0.0, mix(UPB, {"hip": v(0, -.02, .05), "tor": v(-12, 0), "fL": v(.150, 6, .260)}), 26.0], [0.06, DOWN, 27.0]],
	"stuck": [[0.0, DOWN, 18.0], [0.45, mix(DOWN, {"hip": v(0, -.110, .020), "tor": v(36, 6), "nek": v(-26, 6), "m": v(18, 1)}), 5.0]],
	"pull": [[0.0, mix(DOWN, {"hip": v(0, -.150, -.080), "tor": v(24, -6), "m": v(26, 1)}), 9.0], [0.32, {"hip": v(0, -.05, -.02), "tor": v(-6, -6), "R": v(-.230, .700, .150), "C": v(10, 95), "m": v(8)}, 11.0]],
	# доогуур хамах: баруун тийш эргэж суугаад, хөлөөрөө түлхэж эргэнэ
	"wind_low": [[0.0, {"hip": v(-.030, -.120, -.02), "pel": v(10, -34), "tor": v(24, -42), "nek": v(-10, 40), "R": v(-.330, .400, -.040), "C": v(-128, -4), "L": v(.060, .560, .260), "fL": v(.140, -20, .150), "fR": v(-.185, -50, -.070), "m": v(12)}, 8.5]],
	"low": [[0.0, {"hip": v(.00, -.150, .06), "pel": v(14, 6), "tor": v(38, -14), "nek": v(-28, 6), "R": v(-.230, .300, .330), "C": v(-48, -15), "L": v(.320, .500, .010), "fL": v(.150, 6, .180), "fR": v(-.185, -50, -.070), "m": v(24)}, 24.0], [0.09, {"hip": v(.030, -.150, .06), "pel": v(12, 30), "tor": v(34, 30), "nek": v(-24, -36), "R": v(.080, .310, .380), "C": v(46, -14), "L": v(.400, .560, -.060), "fL": v(.150, 6, .180), "fR": v(-.185, -50, -.070), "m": v(24)}, 26.0], [0.17, {"hip": v(.030, -.140, .04), "pel": v(10, 38), "tor": v(28, 44), "nek": v(-20, -50), "R": v(.270, .390, .240), "C": v(118, -4), "L": v(.400, .560, -.100), "fL": v(.150, 6, .180), "fR": v(-.185, -50, -.070), "m": v(20)}, 20.0]],
	# дээгүүр савах: Жангарын толгой дээгүүр
	"wind_high": [[0.0, {"hip": v(-.020, -.050, -.05), "pel": v(0, -36), "tor": v(6, -44), "nek": v(0, 44), "R": v(-.360, .740, -.060), "C": v(-140, 18), "L": v(.080, .720, .280), "fL": v(.140, -20, .130), "fR": v(-.185, -50, -.090), "m": v(12)}, 8.5]],
	"high": [[0.0, {"hip": v(.00, -.090, .05), "pel": v(8, 6), "tor": v(22, -14), "nek": v(-14, 6), "R": v(-.200, .470, .360), "C": v(-46, -7), "L": v(.340, .640, .020), "fL": v(.150, 6, .170), "fR": v(-.185, -50, -.070), "m": v(24)}, 24.0], [0.09, {"hip": v(.030, -.090, .05), "pel": v(8, 30), "tor": v(20, 30), "nek": v(-12, -36), "R": v(.100, .480, .390), "C": v(48, -6), "L": v(.420, .680, -.060), "fL": v(.150, 6, .170), "fR": v(-.185, -50, -.070), "m": v(24)}, 26.0], [0.17, {"hip": v(.030, -.080, .03), "pel": v(6, 38), "tor": v(14, 44), "nek": v(-10, -50), "R": v(.280, .600, .220), "C": v(124, 10), "L": v(.400, .660, -.100), "fL": v(.150, 6, .170), "fR": v(-.185, -50, -.070), "m": v(20)}, 20.0]],
	"rest": [[0.0, {"hip": v(.010, -.110, .02), "pel": v(8, 16), "tor": v(26, 14), "nek": v(-12, -8), "R": v(.040, .420, .330), "C": v(66, -20), "L": v(.300, .440, .160), "m": v(18)}, 6.0], [0.55, {}, 5.5]],
	# үсрэлт
	"wind_jump": [[0.0, {"hip": v(0, -.190, -.03), "pel": v(18), "tor": v(40, 0), "nek": v(-34), "R": v(-.330, .420, -.120), "C": v(-168, 6), "L": v(.340, .400, -.120), "eL": v(.6, .5, -1), "eR": v(-.6, .5, -1), "m": v(14)}, 8.5]],
	"jump": [[0.0, mix(UPB, {"hip": v(0, .04, 0), "fL": v(.130, 0, .10), "fR": v(-.130, 0, -.12)}), 16.0], [0.44, mix(UPB, {"hip": v(0, .0, .02), "tor": v(-4, 0), "fL": v(.150, 0, .20), "fR": v(-.150, 0, .02)}), 16.0], [0.56, DOWN, 26.0]],
	# хөлөөрөө дэвсэх: тулж ирэхэд
	"wind_stomp": [[0.0, {"hip": v(-.050, -.030, -.04), "pel": v(-6, 0, -6), "tor": v(-6, 0, -8), "nek": v(14), "R": v(-.360, .640, .100), "C": v(-20, 120), "L": v(.400, .640, .060), "m": v(16)}, 9.0]],
	"stomp": [[0.0, {"hip": v(.040, -.120, .05), "pel": v(12), "tor": v(24, 0), "nek": v(-14), "R": v(-.320, .480, .180), "C": v(-20, 80), "L": v(.340, .440, .200), "fL": v(.120, 6, .170), "m": v(26)}, 26.0], [0.40, {}, 7.0]],
	# хүчтэй цохилтод дайвах, өвдөг сөгдөх
	"flinch": [[0.0, {"hip": v(.0, -.06, -.07), "tor": v(-14, 14, 6), "nek": v(-10, 10, 8), "R": v(-.300, .600, .160), "C": v(4, 100), "L": v(.340, .620, .140), "m": v(26)}, 17.0], [0.22, {}, 7.0]],
	"stagger": [[0.0, {"hip": v(.0, -.08, -.12), "tor": v(-20, 10, 6), "nek": v(-22), "R": v(-.360, .620, .120), "C": v(-30, 60), "L": v(.420, .640, .140), "m": v(34)}, 15.0], [0.34, KNEE, 9.0]],
	"rise_": [[0.0, mix(KNEE, {"hip": v(0, -.16, .02), "tor": v(34, 0)}), 9.0], [0.35, {}, 6.5]],
	# модыг савж хөөргөх
	"wind_tree": [[0.0, {"hip": v(-.030, -.080, -.04), "pel": v(2, -40), "tor": v(6, -52), "nek": v(-4, 50), "R": v(-.330, .560, -.100), "C": v(-150, 6), "L": v(-.02, .600, .180), "fL": v(.140, -30, .160), "fR": v(-.185, -60, -.080), "m": v(14, .8)}, 7.0]],
	"tree": [[0.0, {"hip": v(.02, -.120, .06), "pel": v(10, 10), "tor": v(24, -4), "nek": v(-14, 0), "R": v(-.120, .440, .400), "C": v(-30, -6), "L": v(.1, .5, .3), "fL": v(.150, 6, .200), "fR": v(-.185, -50, -.080), "m": v(30, .8)}, 24.0], [0.10, {"hip": v(.03, -.120, .06), "pel": v(10, 34), "tor": v(20, 40), "nek": v(-14, -40), "R": v(.200, .480, .320), "C": v(84, 6), "L": v(.380, .600, -.02), "fL": v(.150, 6, .200), "fR": v(-.185, -50, -.080), "m": v(30)}, 22.0], [0.8, {}, 6.0]],
	# ялагдсаны дараа, яриа (flee.gd, saga.gd, coda.gd)
	"kneel": [[0.0, {"hip": v(.0, -.08, -.10), "tor": v(-18, 6, 4), "nek": v(-22), "R": v(-.360, .620, .120), "C": v(-30, 50), "L": v(.420, .640, .140), "m": v(34)}, 14.0], [0.30, KNEE, 8.0]],
	"bow": [[0.0, mix(KNEE, {"tor": v(30, 0), "nek": v(14)}), 6.0]],
	"recoil": [[0.0, mix(KNEE, {"tor": v(2, 0), "nek": v(-6), "L": v(.230, .640, .300), "m": v(24)}), 11.0]],
	"guard": [[0.0, mix(KNEE, {"tor": v(12, 0), "nek": v(-4), "R": v(-.150, .560, .330), "C": v(82, 14), "L": v(.140, .600, .330), "eR": v(-1, -.2, 0), "m": v(22)}), 14.0]],
	"rage": [[0.0, ARCH, 9.0]],
	"threat": [[0.0, {"tor": v(16, -8), "nek": v(-8, 8), "L": v(.270, .420, .150), "R": v(-.300, .560, .180), "C": v(0, 30)}, 6.0], [0.6, {"tor": v(18, 10), "nek": v(-14, -8), "L": v(.270, .420, .100), "R": v(-.150, .660, .380), "C": v(6, 14), "m": v(6)}, 8.0]],
	"drag": [[0.0, {"hip": v(0, -.055, .02), "tor": v(15, 4), "nek": v(-10), "R": v(-.290, .400, -.100), "C": v(168, -32), "eR": v(-.6, .1, -1)}, 6.0]],
	"crush": [[0.0, {"tor": v(-8, -10), "nek": v(10), "R": v(-.200, .940, .060), "C": v(4, 100), "m": v(10)}, 6.0], [0.8, {"hip": v(0, -.10, .05), "pel": v(10), "tor": v(34, 6), "nek": v(-22), "R": v(-.170, .420, .390), "C": v(-8, -30), "m": v(24)}, 24.0], [1.5, {}, 6.0]]}
var stage := 0; var jaw := 0.0; var vanish := 0.0; var way := 1.0   # vanish: мананд уусах
func _init() -> void:
	kind = "boss"; big = true; touch_ = 0.9; wide = Vector2(0.72, 0.62); BASE = REST_; KEYS = ACTS; fist = Vector3(.007, -.074, .002)
	CLOTH = [["mane", 5.0, 0.55, [-34.0, 22.0, 20.0]], ["beard", 7.0, 0.85, [-60.0, 30.0, 30.0]], ["skF", 4.0, 0.0, [-20.0, 10.0, 10.0]], ["skB", 4.0, 0.0, [-6.0, 24.0, 10.0]]]
	CLUB = 0.575; setup("boss", UP, SIZE, 0.0024, 1.45); part.club.rotation = Vector3(-PI / 2, 0, 0); part.club.position = fist * Vector3(-1, 1, 1)
func keys_of(a: String) -> Array: return ACTS["walk"] if a in ["run", "alert", "leave"] else ACTS.get(a, [])
func extra(g: Dictionary) -> void:
	legup.L = lerpf(legup.L, 0.17 if act == "wind_stomp" and t > 0.12 else 0.0, 0.10 if act == "wind_stomp" else 0.30)
	match act:
		"stun": g.tor += Vector3(sin(t * 3.0) * 5.0, 0, sin(t * 2.3) * 9.0); g.nek += Vector3(cos(t * 4.0) * 9.0, 0, sin(t * 4.0) * 14.0); g.hip += Vector3(sin(t * 2.3) * 0.02, 0, 0)
		"stuck": if t > 0.45: g.hip.z -= 0.03 * maxf(0.0, sin(t * 9.0)); g.tor.x -= 6.0 * maxf(0.0, sin(t * 9.0))   # шийдмээ сугалах гэж татна
		"kneel", "stagger": g.tor += Vector3(sin(t * 4.2) * 4.0, 0, 0) * smoothstep(0.6, 1.2, t); g.nek.x += sin(t * 4.2 + 0.8) * 3.0
		"threat": g.C.y += sin(t * 2.6) * 4.0
func _cloth() -> void:
	super()
	for s in ["L", "R"]:   # нөмрөг дал дагана, банзал гуянд түлхэгдэнэ
		var o := 1.0 if s == "L" else -1.0; var a: Vector3 = (part["uarm" + s].transform.basis * (piv["farm" + s] as Vector3)).normalized(); _r("cape" + s, clampf(-rad_to_deg(atan2(a.z, 0.75 + maxf(-a.y, 0.0))) * 0.75, -62.0, 26.0), 0, clampf(rad_to_deg(asin(clampf(a.x * o, -1.0, 1.0))) - 14.0, -8.0, 62.0) * 0.72 * o)
	var th := {}
	for s in ["L", "R"]: var d: Vector3 = (part["thigh" + s].transform.basis * (piv["shin" + s] as Vector3)).normalized(); th[s] = Vector2(rad_to_deg(atan2(d.z, maxf(-d.y, 0.05))), rad_to_deg(atan2(d.x, maxf(-d.y, 0.05)))); var o := 1.0 if s == "L" else -1.0; _r("sk" + s, -clampf(th[s].x, -40, 80) * 0.5, 0, maxf(0.0, th[s].y * o - 14.0) * 0.9 * o)
	part.skF.rotation_degrees.x = minf(part.skF.rotation_degrees.x, -clampf(maxf(th.L.x, th.R.x) - 6.0, 0.0, 84.0) * 0.92); part.skB.rotation_degrees.x = maxf(part.skB.rotation_degrees.x, clampf(-minf(th.L.x, th.R.x) - 6.0, 0.0, 60.0) * 0.9)
func pose() -> void: X.m.x += 0.0; super(); if part.has("jaw") and not X.is_empty(): _r("jaw", X.m.x + jaw + (sin(clock * 70.0) * 2.0 if act == "roar" and t > 0.5 and t < 1.3 else 0.0))
func _gone() -> float: return 1.0 if act == "gone" else vanish
func wake() -> void: play("walk")
var scar: Node3D                     # шийдмийн ховил: «Дахин цохих»-ыг сонгосон бол (flee.gd)
func notch(on_: bool) -> void:
	if on_ and scar == null:
		scar = Node3D.new(); part.club.add_child(scar); scar.position = Vector3(0, -0.36, 0.0)
		for w in [[Vector3(.052, .030, .084), Color(0.08, 0.045, 0.03), 0.0], [Vector3(.054, .012, .086), Color(0.86, 0.66, 0.40), 0.020], [Vector3(.054, .010, .086), Color(0.76, 0.55, 0.32), -0.019]]:
			var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = w[0]; n.mesh = b; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = w[1]; n.material_override = m; n.position = Vector3(.018, w[2], .012); n.rotation.z = 0.35; scar.add_child(n)
	if scar: scar.visible = on_
# saga.gd-ийн яриа: аваргынхтай ижил нэртэй
var say := ""; var at := 0.0; var talking := false; var spin := Vector3.ZERO
func face(_m: String) -> void: pass
func speak(s: String) -> void: say = s; at = 0.0; talking = true
func hush() -> void: talking = false; jaw = 0.0
func step(d: float) -> void:
	if talking:
		at += d * 18.0; if at >= say.length(): hush()
		else: jaw = lerpf(jaw, 18.0 if "аэиоуөүяеёюыАЭИОУӨҮЯЕЁЮ".contains(say[int(at)]) else 3.0, 1.0 - exp(-d * 22.0))
	super(d)
func crown() -> Vector3: return pt("head", Vector3(0, .19, .02))
func reached(_h: float) -> bool: return act != "jump" and vanish < 0.5
func soft() -> float: return 0.0 if act == "roar" else ({"stuck": 1.35, "stagger": 1.6, "stun": 1.2}.get(act, 1.0) as float)
func tip() -> Array: return [pt("club", Vector3(0, -0.16, 0)), pt("club", Vector3(0, -0.58, 0))]
func high() -> float: return 0.0
func hint() -> String: return ""
var glow: MeshInstance3D
func eyes(v: float) -> void:   # манан дундаас гялалзах улаан хоёр нүд
	if glow == null:
		if v <= 0.0: return
		glow = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.26, 0.11); glow.mesh = q; glow.position = Vector3(0, 0.075, 0.125); part.head.add_child(glow); var s := ShaderMaterial.new(); s.shader = _shader("eyes", "shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_test_disabled, depth_draw_never; uniform float v = 0.; void fragment(){ vec2 p = (UV - .5) * vec2(2.6, 1.1); p.x = abs(p.x) - .42; p.y += p.x * .35; float r = length(p * vec2(1., 2.1)); ALBEDO = (vec3(1., .10, .03) * smoothstep(.62, .0, r) * .8 + vec3(1., .75, .35) * smoothstep(.20, .08, r)) * v * (.85 + .15 * sin(TIME * 9.)); }"); glow.material_override = s; glow.sorting_offset = 8.0
	glow.visible = v > 0.01; glow.material_override.set_shader_parameter("v", v)
