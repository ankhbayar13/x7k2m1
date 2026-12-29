# Урт цагаан мангас (босс). Загвар env/boss.glb, 1.0 өндөртэй, SIZE дахин томорно. Позууд POSE хүснэгтэд (градус), тоонууд foes.gd-д.
# Цохилт бүр анхааруулгатай: дээрээс буулгах (бултана), доогуур хамах (үсэрнэ), дээгүүр савах (сууна), үсэрч буух (бултаад давалгааг давж үсэрнэ).
extends "res://foe.gd"
const SIZE := 2.35
const UP := {"torso": "pelvis", "head": "torso", "jaw": "head", "beard": "jaw", "mane": "head", "uarmL": "torso", "uarmR": "torso", "farmL": "uarmL", "farmR": "uarmR", "capeL": "torso", "capeR": "torso", "club": "farmR", "thighL": "pelvis", "thighR": "pelvis", "shinL": "thighL", "shinR": "thighR", "footL": "shinL", "footR": "shinR", "skF": "pelvis", "skB": "pelvis", "skL": "pelvis", "skR": "pelvis"}
const IDLE := {"pelvis": Vector3(0, 0, 0), "torso": Vector3(8, 0, 0), "head": Vector3(-8, 0, 0), "jaw": Vector3(2, 0, 0), "uarmL": Vector3(-10, 0, 16), "farmL": Vector3(-30, 0, 0), "uarmR": Vector3(-14, 0, -18), "farmR": Vector3(-26, 0, 4), "club": Vector3(-6, 0, 10), "thighL": Vector3(-14, 6, 3), "shinL": Vector3(20, 0, 0), "footL": Vector3(-6, 0, -3), "thighR": Vector3(2, -6, -3), "shinR": Vector3(18, 0, 0), "footR": Vector3(-20, 0, 3)}
const CROUCH := {"thighL": Vector3(-58, 0, 6), "shinL": Vector3(74, 0, 0), "footL": Vector3(-16, 0, 0), "thighR": Vector3(-34, 0, -8), "shinR": Vector3(66, 0, 0), "footR": Vector3(-32, 0, 0)}
const RAISE := {"torso": Vector3(-20, -8, 0), "head": Vector3(12, 0, 0), "jaw": Vector3(16, 0, 0), "uarmL": Vector3(-158, 0, -4), "farmL": Vector3(-46, 0, 0), "uarmR": Vector3(-168, 0, -8), "farmR": Vector3(-34, 0, 0), "club": Vector3(-34, 0, 0)}
const DOWN := {"torso": Vector3(60, 0, 0), "head": Vector3(-40, 0, 0), "jaw": Vector3(20, 0, 0), "uarmL": Vector3(-78, 0, -6), "farmL": Vector3(-14, 0, 0), "uarmR": Vector3(-72, 0, 8), "farmR": Vector3(-12, 0, 0), "club": Vector3(-42, 0, 0)}
const KNEEL := {"torso": Vector3(36, 0, 0), "head": Vector3(-24, 0, 0), "uarmL": Vector3(-56, 0, 6), "farmL": Vector3(-34, 0, 0), "uarmR": Vector3(-52, 0, -14), "farmR": Vector3(-34, 0, 0), "club": Vector3(8, 0, 10), "thighL": Vector3(-92, 6, 6), "shinL": Vector3(92, 0, 0), "footL": Vector3(0, 0, 0), "thighR": Vector3(4, 0, -4), "shinR": Vector3(84, 0, 0), "footR": Vector3(34, 0, 0)}
# үйлдэл -> [[хугацаа, поз...], ...]
const POSE := {
	"roar": [[0.0, {}], [0.30, {"torso": Vector3(26, 0, 0), "head": Vector3(10, 0, 0), "uarmL": Vector3(10, 0, 30), "uarmR": Vector3(10, 0, -30)}, CROUCH], [0.55, {"torso": Vector3(-16, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(36, 0, 0), "uarmL": Vector3(-24, 0, 74), "farmL": Vector3(-56, 0, 0), "uarmR": Vector3(-24, 0, -74), "farmR": Vector3(-50, 0, 0), "club": Vector3(-30, 0, 0)}], [1.25, {"torso": Vector3(-12, 0, 0), "head": Vector3(-16, 0, 0), "jaw": Vector3(36, 0, 0), "uarmL": Vector3(-20, 0, 80), "farmL": Vector3(-56, 0, 0), "uarmR": Vector3(-20, 0, -80), "farmR": Vector3(-50, 0, 0), "club": Vector3(-30, 0, 0)}], [1.6, {}]],
	"stun": [[0.0, {}], [0.22, {"torso": Vector3(-14, 0, 0), "head": Vector3(-26, 0, 10), "jaw": Vector3(30, 0, 0), "uarmL": Vector3(-34, 0, 50), "uarmR": Vector3(-30, 0, -46), "club": Vector3(-10, 0, 0)}], [0.55, {"torso": Vector3(24, 0, 0), "head": Vector3(6, 0, 0), "jaw": Vector3(24, 0, 0), "uarmL": Vector3(-24, 0, 10), "farmL": Vector3(-12, 0, 0), "uarmR": Vector3(-26, 0, -10), "farmR": Vector3(-8, 0, 0), "club": Vector3(-30, 0, 0)}, CROUCH], [9.0, {"torso": Vector3(24, 0, 0), "head": Vector3(6, 0, 0), "jaw": Vector3(24, 0, 0), "uarmL": Vector3(-24, 0, 10), "farmL": Vector3(-12, 0, 0), "uarmR": Vector3(-26, 0, -10), "farmR": Vector3(-8, 0, 0), "club": Vector3(-30, 0, 0)}, CROUCH]],
	"wind_slam": [[0.0, {}], [0.45, RAISE], [2.0, RAISE]], "slam": [[0.0, RAISE], [0.12, DOWN, CROUCH], [0.4, DOWN, CROUCH]], "stuck": [[0.0, DOWN, CROUCH], [9.0, DOWN, CROUCH]],
	"wind_low": [[0.0, {}], [0.42, {"torso": Vector3(24, -66, 0), "head": Vector3(-14, 46, 0), "jaw": Vector3(12, 0, 0), "uarmL": Vector3(-46, 0, 10), "farmL": Vector3(-60, 0, 0), "uarmR": Vector3(-6, 0, -58), "farmR": Vector3(-10, 0, 0), "club": Vector3(-30, 0, 0)}, CROUCH]], "low": [[0.0, {"torso": Vector3(24, -66, 0), "head": Vector3(-14, 46, 0), "uarmR": Vector3(-6, 0, -58), "farmR": Vector3(-10, 0, 0), "club": Vector3(-30, 0, 0)}, CROUCH], [0.12, {"torso": Vector3(42, -10, 0), "head": Vector3(-30, 10, 0), "jaw": Vector3(20, 0, 0), "uarmL": Vector3(10, 0, 40), "uarmR": Vector3(-52, 0, -6), "farmR": Vector3(-8, 0, 0), "club": Vector3(-39, 0, 0)}, CROUCH], [0.24, {"torso": Vector3(38, 66, 0), "head": Vector3(-26, -46, 0), "jaw": Vector3(20, 0, 0), "uarmL": Vector3(20, 0, 46), "uarmR": Vector3(-56, 0, 10), "farmR": Vector3(-10, 0, 0), "club": Vector3(-36, 0, 0)}, CROUCH]],
	"wind_high": [[0.0, {}], [0.42, {"torso": Vector3(4, -72, 0), "head": Vector3(0, 52, 0), "jaw": Vector3(12, 0, 0), "uarmL": Vector3(-60, 0, 0), "farmL": Vector3(-60, 0, 0), "uarmR": Vector3(-70, 0, -50), "farmR": Vector3(-24, 0, 0), "club": Vector3(-40, 0, 0)}]], "high": [[0.0, {"torso": Vector3(4, -72, 0), "head": Vector3(0, 52, 0), "uarmR": Vector3(-70, 0, -50), "farmR": Vector3(-24, 0, 0), "club": Vector3(-40, 0, 0)}], [0.12, {"torso": Vector3(30, -6, 0), "head": Vector3(-20, 6, 0), "jaw": Vector3(20, 0, 0), "uarmL": Vector3(10, 0, 40), "uarmR": Vector3(-38, 0, -4), "farmR": Vector3(-7, 0, 0), "club": Vector3(-72, 0, 0)}], [0.24, {"torso": Vector3(24, 70, 0), "head": Vector3(-14, -48, 0), "jaw": Vector3(20, 0, 0), "uarmL": Vector3(20, 0, 46), "uarmR": Vector3(-46, 0, 10), "farmR": Vector3(-10, 0, 0), "club": Vector3(-60, 0, 0)}]],
	"wind_jump": [[0.0, {}], [0.4, {"torso": Vector3(42, 0, 0), "head": Vector3(-34, 0, 0), "jaw": Vector3(14, 0, 0), "uarmL": Vector3(34, 0, 26), "uarmR": Vector3(30, 0, -26), "club": Vector3(-20, 0, 0), "thighL": Vector3(-86, 0, 8), "shinL": Vector3(108, 0, 0), "footL": Vector3(-22, 0, 0), "thighR": Vector3(-76, 0, -8), "shinR": Vector3(108, 0, 0), "footR": Vector3(-32, 0, 0)}]],
	"jump": [[0.0, {}], [0.16, RAISE, {"thighL": Vector3(-60, 0, 6), "shinL": Vector3(80, 0, 0), "footL": Vector3(20, 0, 0), "thighR": Vector3(-20, 0, -6), "shinR": Vector3(70, 0, 0), "footR": Vector3(30, 0, 0)}], [0.62, RAISE, CROUCH], [0.75, DOWN, CROUCH]],
	# ялагдсаны дараа (flee.gd): өвдөг сөгдөх, шийдмээрээ заан заналхийлэх
	"kneel": [[0.0, {}], [0.28, {"torso": Vector3(-14, 0, 0), "head": Vector3(-22, 0, 0), "jaw": Vector3(32, 0, 0), "uarmL": Vector3(-40, 0, 50), "uarmR": Vector3(-24, 0, -44), "club": Vector3(-14, 0, 0)}], [0.60, KNEEL]],
	"recoil": [[0.0, KNEEL], [0.35, {"torso": Vector3(-10, 0, 0), "head": Vector3(-4, 0, 0), "jaw": Vector3(20, 0, 0), "uarmL": Vector3(-74, 0, 26), "farmL": Vector3(-64, 0, 0), "uarmR": Vector3(-20, 0, -30), "farmR": Vector3(-40, 0, 0), "club": Vector3(-10, 0, 0)}]],
	"bow": [[0.0, KNEEL], [0.6, KNEEL]],
	"guard": [[0.0, KNEEL], [0.30, {"torso": Vector3(18, 0, 0), "head": Vector3(-6, 0, 0), "jaw": Vector3(20, 0, 0), "uarmL": Vector3(-64, 0, 4), "farmL": Vector3(-74, 0, 0), "uarmR": Vector3(-50, 0, -4), "farmR": Vector3(-22, 0, 0), "club": Vector3(6, 0, -40), "thighL": Vector3(-92, 6, 6), "shinL": Vector3(92, 0, 0), "footL": Vector3(0, 0, 0), "thighR": Vector3(4, 0, -4), "shinR": Vector3(84, 0, 0), "footR": Vector3(34, 0, 0)}]],
	"rage": [[0.0, {}], [0.35, {"torso": Vector3(-16, 0, 0), "head": Vector3(-20, 0, 0), "jaw": Vector3(14, 0, 0), "uarmL": Vector3(-24, 0, 74), "farmL": Vector3(-56, 0, 0), "uarmR": Vector3(-24, 0, -74), "farmR": Vector3(-50, 0, 0), "club": Vector3(-30, 0, 0)}]],
	"threat": [[0.0, {}], [0.55, {"torso": Vector3(24, 0, 0), "head": Vector3(-16, 0, 0), "uarmL": Vector3(16, 0, 30), "farmL": Vector3(-46, 0, 0), "uarmR": Vector3(-50, 0, -10), "farmR": Vector3(-40, 0, 0)}], [0.95, {"torso": Vector3(24, -6, 0), "head": Vector3(-20, 6, 0), "uarmL": Vector3(18, 0, 34), "farmL": Vector3(-50, 0, 0), "uarmR": Vector3(-84, 0, 4), "farmR": Vector3(-12, 0, 0), "club": Vector3(-14, 0, 0)}]]}
var cur := {}; var from := {}; var lag := Vector3.ZERO; var stage := 0; var last := ""; var way := 1.0; var goal_x := 0.0; var hitted := false; var next := ""; var jaw := 0.0; var vanish := 0.0   # flee.gd: ярих эрүү, мананд уусах
func _init() -> void: kind = "boss"; big = true; wide = Vector2(0.62, 0.62); root.scale = Vector3.ONE * SIZE; rig("boss", UP, 0.0030, 1.45)
func play(a: String) -> void: from = cur.duplicate(); super(a)
var scar: Node3D                     # шийдмийн ховил: «Дахин цохих»-ыг сонгосон бол (flee.gd)
func notch(v: bool) -> void:
	if v and scar == null:
		scar = Node3D.new(); part.club.add_child(scar); scar.position = Vector3(0, -0.36, 0.0)
		for w in [[Vector3(.052, .030, .084), Color(0.08, 0.045, 0.03), 0.0], [Vector3(.054, .012, .086), Color(0.86, 0.66, 0.40), 0.020], [Vector3(.054, .010, .086), Color(0.76, 0.55, 0.32), -0.019]]:
			var n := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = w[0]; n.mesh = b; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.albedo_color = w[1]; n.material_override = m; n.position = Vector3(.018, w[2], .012); n.rotation.z = 0.35; scar.add_child(n)
	if scar: scar.visible = v
func wake() -> void: play("walk"); next = ""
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
func crown() -> Vector3: var p: Vector3 = part.head.global_position; return p + Vector3(0, 0.46, 0)
func reached(_h: float) -> bool: return act != "jump"
func soft() -> float: return 0.0 if act == "roar" else (1.25 if act == "stuck" else 1.0)
func hint() -> String: return {"wind_slam": "Бултах!", "wind_low": "Үсэр!", "wind_high": "Суу!", "wind_jump": "Бултах!", "stuck": "Одоо цохь!" if t < 0.8 else ""}.get(act, "")

# ---- тулаан: stage 0..2, амь нь буурах тусам хурдан, шинэ цохилттой болно
func ai(d: float, F: Node) -> void:
	var W: Dictionary = F.data(kind); var k: float = W.haste[stage]; F.tv = 0.0; F.glide = act == "jump"; var front: bool = F.dx * way > -0.15
	if act != "roar" and act != "jump" and stage < 2 and F.left() <= W.stage[stage]: stage += 1; play("roar"); next = ""; F.shake(0.6); F.call_out("Урт цагаан мангас уурлалаа!"); return
	match act:
		"roar":
			if t > 0.5 and t < 1.2: F.shake(0.25); if F.ad < 2.3 and not F.hero().busy(): F.D.hero.position.x += F.s * d * 3.0   # архирах салхи түлхэнэ
			if t > 1.6: play("walk"); F.cool = 0.2
		"wind_slam":
			F.mark(position.x + way * 0.35, position.x + way * W.reach, t / (W.wind[0] * k))
			if t > W.wind[0] * k: play("slam"); hitted = false
		"slam":
			if t > 0.10 and t < 0.22 and front and F.ad < W.reach and not hitted and F.open_to("roll"): hitted = true; F.strike(W.dmg[0])
			if t > 0.12 and t - d <= 0.12: F.shake(1.0); F.dust(position.x + way * 1.9); if stage >= 1: F.shot("wave", position.x + way * 2.0, 0.0, way * W.fast, W.dmg[4])
			if t > 0.4: play("stuck")
		"stuck": if t > W.rest * (1.0 if stage < 2 else 0.8): play("walk"); F.cool = W.cool[stage]
		"wind_low", "wind_high":
			var i := 1 if act == "wind_low" else 2
			if t > W.wind[i] * k: play("low" if i == 1 else "high"); hitted = false
		"low", "high":
			if t > 0.07 and t < 0.20 and front and F.ad < W.reach + 0.05 and not hitted and F.open_to("jump" if act == "low" else "duck", 0.26): hitted = true; F.strike(W.dmg[1 if act == "low" else 2])
			if t > 0.42:
				if next != "": play(next); t = 0.12; next = ""
				else: play("rest")
		"rest": if t > 0.75 * k: play("walk"); F.cool = W.cool[stage]
		"wind_jump":
			goal_x = clampf(F.hero().position.x, -F.half + 0.3, F.half - 0.3); F.ring(goal_x, 0.95, t / (W.wind[3] * k))
			if t > W.wind[3] * k: play("jump"); hitted = false; F.vx = (goal_x - way * 0.7 - position.x) / 0.75
		"jump":
			lift = 1.5 * sin(clampf(t / 0.75, 0.0, 1.0) * PI); F.ring(goal_x, 0.95, 1.0)
			if t >= 0.75:
				lift = 0.0; F.vx = 0.0; F.shake(1.3); F.dust(goal_x); if absf(F.hero().position.x - goal_x) < 0.95 and F.open_to("roll"): F.strike(W.dmg[3])
				for w in [-1.0, 1.0]: F.shot("wave", goal_x + w * 0.5, 0.0, w * W.fast, W.dmg[4])
				play("stuck")
		_:
			if act != "walk": play("walk")
			var back: float = -1.0 if F.ad < 0.95 else 0.0; F.tv = F.s * W.walk[stage] if F.ad > 1.65 else F.s * back * 0.5
			if absf(angle_difference(rotation.y, F.facing())) < 0.35 and F.cool <= 0.0:
				var L: Array = ["wind_slam", "wind_low", "wind_high"]; if stage >= 1: L.append("wind_jump")
				if F.ad > 2.5: L = ["wind_jump"] if stage >= 1 else []
				L = L.filter(func(a): return a != last)
				if not L.is_empty(): last = L[randi() % L.size()]; way = F.s; next = "" if stage < 1 or randf() > [0.0, 0.4, 0.75][stage] else {"wind_low": "wind_high", "wind_high": "wind_low"}.get(last, ""); play(last)

# ---- поз
func _key(k: Array) -> Dictionary:
	var p := IDLE.duplicate(); for i in range(1, k.size()): p.merge(k[i], true)
	return p
func _xf(n: String) -> Transform3D:   # root дотор
	var x: Transform3D = part[n].transform
	while UP.has(n): n = UP[n]; x = part[n].transform * x
	return x
func tip() -> Array: var g: Transform3D = global_transform * root.transform * _xf("club"); return [g * Vector3(0, -0.16, 0), g * Vector3(0, -0.58, 0)]
func pose() -> void:
	var P: Dictionary; var b := sin(clock * 1.9); var gone := 0.0
	if POSE.has(act):
		var K: Array = POSE[act]; var i := 0
		while i < K.size() - 1 and t > K[i + 1][0]: i += 1
		if i >= K.size() - 1: P = _key(K[-1])
		else:
			var p0 := _key(K[i]); var p1 := _key(K[i + 1]); var f: float = (t - K[i][0]) / (K[i + 1][0] - K[i][0]); f = f * f * (3.0 - 2.0 * f) if not act in ["slam", "low", "high"] else f; P = {}
			for n in p0: P[n] = (p0[n] as Vector3).lerp(p1[n], f)
	else: P = IDLE.duplicate()
	match act:
		"walk", "run", "alert", "leave", "gone":
			ph = fposmod(ph + dt * vel * 0.55, 1.0); var k := clampf(absf(vel) * 1.6, 0.0, 1.0); var s := sin(ph * TAU); var c := cos(ph * TAU)
			for w in [["L", s, c, 1.0], ["R", -s, -c, -1.0]]: var u := maxf(0.0, w[2]); P["thigh" + w[0]] += Vector3(-w[1] * 24.0 - u * 12.0, 0, 0) * k; P["shin" + w[0]] += Vector3(u * 34.0, 0, 0) * k; P["foot" + w[0]] += Vector3(w[1] * 10.0 - u * 8.0, 0, 0) * k; P["uarm" + w[0]] += Vector3(w[1] * 14.0, 0, 0) * k
			P.torso += Vector3(b * 1.2, -s * 7.0 * k, s * 2.5 * k); P.pelvis += Vector3(0, s * 5.0 * k, 0); P.head.y += s * 5.0 * k
		"stun": P.torso += Vector3(sin(t * 3.0) * 4.0, 0, sin(t * 2.3) * 8.0); P.head += Vector3(cos(t * 4.0) * 9.0, 0, sin(t * 4.0) * 13.0)
		"stuck": P.torso.x += b * 1.5; P.head.x += sin(clock * 5.0) * 2.0
		"roar": if t > 0.5 and t < 1.3: P.head += Vector3(sin(t * 60.0) * 1.5, sin(t * 47.0) * 2.0, 0); P.jaw.x += sin(t * 70.0) * 2.0
		"wind_slam", "wind_low", "wind_high", "wind_jump": P.torso += Vector3(sin(t * 48.0), 0, 0) * 0.8
		"kneel": P.torso += Vector3(sin(clock * 4.2) * 3.5, 0, 0) * smoothstep(0.6, 1.2, t); P.head.x += sin(clock * 4.2 + 0.8) * 3.0
		"threat": P.torso.x += b * 1.2; P.farmR.x += sin(clock * 2.6) * 2.5
		_: P.torso.x += b * 1.4; P.head.x -= b * 0.8; P.uarmL.z += b * 1.6; P.uarmR.x += b * 1.0
	P.jaw.x += jaw; gone = 1.0 if act == "gone" else vanish
	var w := smoothstep(0.0, 0.3 if act == "leave" else 0.14, t) if not act in ["slam", "low", "high", "stuck"] else 1.0
	for n in P: cur[n] = P[n] if w >= 1.0 or not from.has(n) else (from[n] as Vector3).lerp(P[n], w)
	for n in cur: _r(n, cur[n].x, cur[n].y, cur[n].z)
	# үс, сахал, нөмрөг, банзал биеийг хоцорч дагана
	var q: Vector3 = cur.torso + cur.head; lag = lag.lerp(q, 1.0 - exp(-dt * 7.0)) if dt > 0.0 else q; var o := (lag - q).limit_length(40.0)
	_r("mane", clampf(-q.x * 0.45 + o.x * 0.5, -40.0, 24.0) + sin(clock * 1.7) * 1.5, o.y * 0.4, 0); _r("beard", clampf(-q.x * 0.8 + o.x * 0.4 - cur.jaw.x, -62.0, 34.0) + sin(clock * 1.9 + 1.0) * 1.5, o.y * 0.4, 0)
	for s in ["L", "R"]: var a: Vector3 = cur["uarm" + s]; var m := 1.0 if s == "L" else -1.0; _r("cape" + s, clampf(a.x * 0.45, -76.0, 14.0), 0, clampf(a.z * m, 0.0, 80.0) * 0.45 * m); _r("sk" + s, cur["thigh" + s].x * 0.4, 0, clampf(cur["thigh" + s].z * m, 0.0, 30.0) * m)
	var hi := minf(cur.thighL.x, cur.thighR.x); _r("skF", clampf(hi * 0.9 + 8.0, -84.0, 6.0) + sin(clock * 1.8) * 1.5); _r("skB", clampf(maxf(cur.thighL.x, cur.thighR.x) + 6.0, 2.0, 26.0))
	# аль доод улыг газарт хүргэнэ
	var lo := 9.0
	for n in ["footL", "footR"]:
		var g := _xf(n); for z in [-0.06, 0.12]: lo = minf(lo, (g * Vector3(0, -0.078, z)).y)
	root.position = Vector3(0, lift - lo * SIZE, 0); fade(gone)
