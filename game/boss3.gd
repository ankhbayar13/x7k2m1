# Урт цагаан мангастай араас харсан тулаан (tul3.gd-ийн туслах, f = tul3.gd, D = demo.gd): ухаан, мод шидэлт, давалгаа, газрын хагарал, мананд нуугдах, камер.
# Цохилтууд: дээрээс буулгах (хажуу тийш бултана, шийдэм нь гацна), доогуур хамах (үсэрнэ), дээгүүр савах (сууна), үсэрч буух (холдоод давалгааг давж үсэрнэ), дэвсэх (үсэрнэ). 65%, 32%-д уурлана.
extends Node3D
const F := preload("res://field.gd")
var R := 5.4                       # манан цагиргийн радиус
var TALL := 5.0
var MID := Vector3(0.5, 0, -171.6)
var HOME := Vector3(1.2, 0, -174.9)       # мод цохихоос өмнө зогсох газар
var HERO := Vector3(0.45, 0, -167.6)      # архирахад Жангар энд хүртэл түлхэгдэнэ
const TREES := [Vector2(-1.25, -172.6), Vector2(3.55, -170.6)]   # хатсан хоёр мод: тулааны эхэнд, дундуур нь
const HIT_AT := Vector3(-1.30, 1.2, 2.75)   # шийдэм модонд хүрэх цэг, мангасаас (tree поз)
var BODY := 0.95; var STEP := 1.28; var POISE := Vector2(115, 85); var REACH := 1.62; var HEAD := 3.25; var NAME := "Урт цагаан мангас"                   # Жангар үүнээс ойртохгүй
const TREE_CUT := 0.20               # модонд оновол бүтэн амийн 20%
var D: Node; var f: Node; var m: Node3D
var on := false; var stage := 0; var last := ""; var next := ""; var hug := 0.0; var poise := 0.0; var goal := Vector3.ZERO; var from := Vector3.ZERO; var hide_ := -1.0; var side := 1.0; var hidden := false; var count := 0
var tempo := 1.0; var duck := 0.0; var fan := MeshInstance3D.new()
var waves: Array = []; var wave := MeshInstance3D.new(); var cracks := MeshInstance3D.new(); var marks: Array = []
# мод: {n, stump, on: зогсож байгаа эсэх, lock: саад}
var wood: Array = []; var fell := {}; var turn_ := -1       # fell: нисэж буй мод; turn_: аль модыг цохих гэж байна
var shown := 0                       # энэ тулаанд хэдэн мод цохисон
var done := false; var orbit := 0.0; var sore := -9.0; var title := 9.0

func _ready() -> void:
	for w in [[fan, "float e = UV.x; float a = .13 + .30 * step(e, f) + .5 * smoothstep(.90, .94, e); a *= 1. - smoothstep(.985, 1., e); a = max(a, .45 * smoothstep(.05, .01, min(UV.y, 1. - UV.y)));", "vec3(.95, .10, .05)"], [wave, "float a = (1. - UV.y) * smoothstep(0., .25, UV.y + .1) * f;", "vec3(.90, .78, .56)"], [cracks, "float a = COLOR.a;", "vec3(.055, .03, .045)"]]:
		w[0].mesh = ImmediateMesh.new(); w[0].visible = false; w[0].custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); w[0].material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform float f = 0.; void fragment(){ %s ALBEDO = %s; ALPHA = a; }" % [w[1], w[2]]); add_child(w[0])
	cracks.material_override.render_priority = -1
	_dress()
func _dress() -> void:
	for i in TREES.size(): _plant_tree(i)
	_decor()
# ---- хавцлын чимэг: env/havtsal.glb (tools/build_havtsal.py), манан дундуур туссан туяа
const DECOR := [["tereg", 4.35, -173.0, -62.0, 1.0], ["tug", -3.35, -169.3, 24.0, 1.0], ["yas", 3.75, -168.5, -140.0, 0.95], ["gutal", -1.75, -168.0, 60.0, 1.0], ["husk_", -4.1, -171.7, 50.0, 1.0], ["yas", -1.2, -176.2, 35.0, 0.8]]
const RAYS := [[-2.6, -171.0, 1.5, 0.5], [1.9, -174.6, 1.9, -0.3], [3.4, -169.4, 1.2, 0.9]]
var decor := Node3D.new(); var rays := Node3D.new()
func _decor() -> void:
	add_child(decor); decor.add_child(rays); var K: Dictionary = preload("res://scene.gd").mesh_of("havtsal")
	for w in DECOR: var n: MeshInstance3D = D.field._prop(K[w[0]], Vector3(w[1], F.base(w[1], w[2]) - 0.02, w[2]), "step", decor); n.rotation.y = deg_to_rad(w[3]); n.scale = Vector3.ONE * w[4]
	var m: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never; uniform vec3 eye; varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; } void fragment(){ float x = abs(UV.x - .5) * 2.; float s = .55 + .45 * sin(UV.x * 23. + TIME * .35) * sin(UV.x * 11. - TIME * .22); ALBEDO = vec3(.42, .50, .78) * (1. - smoothstep(.1, 1., x)) * s * smoothstep(1., .55, UV.y) * smoothstep(0., .25, UV.y) * .30 * smoothstep(1.2, 3., distance(wp, eye)); }"); var q := QuadMesh.new(); q.size = Vector2(1, 1)
	for w in RAYS: var n := MeshInstance3D.new(); n.mesh = q; n.material_override = m; n.position = Vector3(w[0], F.base(w[0], w[1]) + 2.6, w[1]); n.scale = Vector3(w[2], 5.6, 1); n.rotation = Vector3(0, w[3], 0.22); rays.add_child(n)
func _process(_d: float) -> void:
	var z: float = D.hero.position.z; decor.visible = z < -146.0 and z > -198.0 and D.field.visible; rays.visible = int(D.menu.o.gfx) > 0
	if decor.visible and rays.visible: rays.get_child(0).material_override.set_shader_parameter("eye", D.cam.global_position)
# ---- мод
func _plant_tree(i: int) -> void:
	var p: Vector2 = TREES[i]; var y := F.base(p.x, p.y); var g := Node3D.new(); g.position = Vector3(p.x, y - 0.05, p.y); g.rotation.y = 1.3 * i; add_child(g); var t: MeshInstance3D = D.field._prop(D.field.meshes().dead, Vector3.ZERO, "step", g); t.scale = Vector3(1.10, 1.12, 1.10)
	var s: MeshInstance3D = D.field._prop(D.ehlel._stump(0.75, 5 + i), Vector3(p.x, y - 0.03, p.y), "step", self); s.visible = false
	D.field._block(p, 0.18, y + 9.0); wood.append({"n": g, "s": s, "on": true, "lock": D.field.solid[-1], "home": g.transform})
func _fell_tree(i: int, v: bool) -> void: var w: Dictionary = wood[i]; w.on = not v; w.s.visible = v; w.lock[2] = (F.base(TREES[i].x, TREES[i].y) + 9.0) if not v else -9.0
func fresh() -> void:   # мод бүгд эргэж босно: ялагдаад дахин ороход
	for i in wood.size(): _fell_tree(i, false); wood[i].n.transform = wood[i].home; wood[i].n.visible = true; _tree_gone(wood[i].n, 0.0)
func _tree_gone(_n: Node3D, _g: float) -> void: pass
# ---- эхлэл, төгсгөл
func begin(first: bool) -> void:
	m = f.m; on = true; stage = 0; last = ""; next = ""; hug = 0.0; poise = 0.0; hide_ = -1.0; hidden = false; tempo = 1.0; duck = 0.0; waves.clear(); marks.clear(); _cracks(); fell = {}; turn_ = -1; done = false; shown = 0; count = 0; sore = -9.0; orbit = 0.0; fresh(); m.vanish = 0.0; m.ground = func(x: float, z: float) -> float: return F.height(x, z)
	if not first: f.cool = 0.0; m.play("walk"); turn_ = 0   # тулаан мод цохихоос эхэлнэ
	else: f.cool = 1.0; m.play("flinch")
func end() -> void:
	on = false; tempo = 1.0; _quiet(); waves.clear(); wave.visible = false; marks.clear(); _cracks(); fell = {}; f.mist.mad = 0.0; m.gaze = Vector3.INF; for w in wood: w.n.visible = w.on
func _quiet() -> void: f._quiet(); fan.visible = false
func left() -> float: return D.mhp / f.full
func W() -> Dictionary: return D.foes.DATA.boss
func floor_() -> float: return 0.0      # амь үүнээс доош буухгүй (boss4.gd: үе солигдтол)
func take() -> bool: return false       # цохилтыг өөрөө шийдвэрлэсэн үү (boss4.gd: зангилаа)
func held() -> void: pass               # чавхаар тэнэгтсэн үед
# ---- ухаан
func _dir() -> Vector3: return m.global_basis.z * Vector3(1, 0, 1)
func _rel() -> Vector2: var g: Vector3 = D.hero.position - m.position; var a := _dir().normalized(); return Vector2(g.dot(a.cross(Vector3.UP)), g.dot(a))   # x хажуу (мангасын баруун гар +), y урагш
func _blow(n: int, need := "", lift := 0.26) -> bool:   # Жангарт оносон уу
	var h: Node3D = D.hero; if f.done or need == "jump" and h.lift >= lift or need == "duck" and h.duck > 0.55: return false
	if not f.open(): return false
	f.strike(n); return true
func _hit_ground(p: Vector3, z: float) -> void: D.foes.shake(z); D.fx.dust(p, 14, 1.9 * z, 6); crack(p, 0.9 * z)
func ai(d: float) -> void:
	var w := W(); var k: float = w.haste[stage]; var h: Node3D = D.hero; var gap: float = f.gap; m.gaze = h.position + Vector3(0, 0.75 + h.lift, 0) if not hidden else Vector3.INF; f.turn = 0.0; f.walk = Vector3.ZERO; var top := 1.5
	if D.over > 0.0:
		_quiet(); if D.mhp > 0.0 and not m.act in ["walk", "idle", "rage"] and m.t > 0.5: m.play("rage" if D.hp <= 0.0 else "walk")
		_move(d, top); return
	if D.f3.state == "fight" and not m.act in ["roar", "jump", "tree", "wind_tree", "slam", "low", "high", "stomp"] and not hidden and fell.is_empty() and turn_ < 0 and stage < 2 and left() <= w.stage[stage]:
		stage += 1; m.stage = stage; m.play("roar"); next = ""; _quiet(); poise = 0.0; hug = 0.0; title = 0.0; f.mist.mad = 0.5 * stage; D.nums.append([m.crown() + Vector3(0, .1, 0), "Уурлалаа!", 0.0, Color(1, .35, .2), 26])
	if turn_ >= 0: _tree_ai(d); _move(d, 3.4); return
	if hidden: _lurk(d); return
	var P := _rel(); hug = hug + d if gap < 1.55 else maxf(0.0, hug - d * 2.0)
	match m.act:
		"roar":
			if m.t > 0.5 and m.t < 1.25: D.foes.shake(0.55); if gap < 3.6 and not h.busy(): f.drift = -f.to * 2.6
			if m.t > 0.55 and m.t - d <= 0.55: for i in 18: var a := i * TAU / 18; D.fx.add("dust" if i % 3 else "leaf", m.position + Vector3(cos(a), .3, sin(a)) * .8, Vector3(cos(a), .25, sin(a)) * 4.2, 1.5)
			if m.t > 1.75: m.play("walk"); f.cool = 0.4; if stage == 1 and wood[1].on: turn_ = 1
		"flinch": if m.t > 0.42: m.play("walk"); f.cool = minf(f.cool, 0.5)
		"stagger":
			if m.t > 0.42 and m.t - d <= 0.42: D.foes.shake(0.8); D.fx.dust(m.position, 10, 1.6, 4); D.duu.play("tread", 1.0, .7)
			if m.t > 2.5: m.play("rise_"); poise = 0.0
		"rise_": if m.t > 0.6: m.play("walk"); f.cool = 0.4
		"wind_slam":
			f.turn = 3.4 if m.t < w.wind[0] * k * 0.72 else 0.0; f.aim = _dir().normalized(); f.strip.visible = true; f.half = 0.66; f._strip(m.position + f.aim * 0.5, f.aim, 3.0); _fill(f.strip, m.t / (w.wind[0] * k)); if m.t > w.wind[0] * k: _quiet(); f.done = false; m.play("slam")
		"slam":
			if m.t < 0.10: f.walk = f.aim * 2.2
			if m.t > 0.12 and m.t - d <= 0.12: var p: Vector3 = m.pt("club", Vector3(0, -0.52, 0)); _hit_ground(p, 1.1); if P.y > 0.2 and P.y < 3.55 and absf(P.x) < 0.66: _blow(w.dmg[0]); if stage >= 1: _wave(p, w.dmg[4])
			if m.t > 0.35: m.play("stuck")
		"stuck": if m.t > w.rest * (1.0 if stage < 2 else 0.8) * (1.25 if stage == 0 else 1.0): m.play("pull")
		"pull": if m.t > 0.6: _after()
		"wind_low", "wind_high":
			if m.act == "wind_high" and D.zaa.hold(m): m.t = minf(m.t, 0.5)   # анх удаа «Суух»: тоглогчийг хүлээнэ
			var i := 1 if m.act == "wind_low" else 2; f.turn = 3.4 if m.t < w.wind[i] * k * 0.7 else 0.0; fan.visible = true; _fan(m.position, atan2(_dir().x, _dir().z), 3.25, 1.25); _fill(fan, m.t / (w.wind[i] * k)); if m.t > w.wind[i] * k: _quiet(); f.done = false; m.play("low" if i == 1 else "high")
		"low", "high":
			if m.t < 0.12: f.walk = _dir() * 1.6
			if m.t > 0.02 and m.t - d <= 0.02: D.duu.play("swing_big", .8, .8)
			var sweep := lerpf(-1.3, 1.3, clampf((m.t - 0.03) / 0.17, 0.0, 1.0)); if m.t > 0.04 and m.t < 0.24 and P.y > -0.2 and P.length() < 3.35 and atan2(-P.x, P.y) < sweep + 0.5: _blow(w.dmg[1 if m.act == "low" else 2], "jump" if m.act == "low" else "duck")
			if m.t > 0.34:
				if next != "": m.play(next); m.t = 0.12; next = ""
				else: m.play("rest")
		"rest": if m.t > 1.05 * k: _after()
		"wind_jump":
			if m.t < w.wind[3] * k * 0.7: f.turn = 6.0; goal = f.inside(h.position, R - 1.3)
			f.ring.visible = true; f._disc(goal, 1.45); _fill(f.ring, m.t / (w.wind[3] * k)); if m.t > w.wind[3] * k: f.done = false; from = m.position; m.air = true; m.play("jump"); D.fx.dust(m.position, 12, 1.6, 6); D.foes.shake(0.4); D.duu.play("growl", .6, .8)
		"jump":
			var q := clampf(m.t / 0.68, 0.0, 1.0); var to: Vector3 = goal - _dir().normalized() * 1.3 * smoothstep(0.0, 1.0, q); m.position = from.lerp(Vector3(to.x, F.height(to.x, to.z), to.z), q); m.lift = 2.3 * sin(q * PI) + 0.0
			if q >= 1.0:
				m.lift = 0.0; m.air = false; _quiet(); _hit_ground(goal, 1.5); if Vector2(h.position.x - goal.x, h.position.z - goal.z).length() < 1.45: _blow(w.dmg[3], "jump", 0.5)
				_wave(goal, w.dmg[4]); m.play("stuck")
			m.step(d); f._measure(); return
		"wind_stomp":
			f.ring.visible = true; f._disc(m.position, 1.95); _fill(f.ring, m.t / 0.8); if m.t > 0.8: _quiet(); f.done = false; m.play("stomp")
		"stomp":
			if m.t > 0.09 and m.t - d <= 0.09: _hit_ground(m.pt("footL"), 0.9); if gap < 1.95: if _blow(14, "jump"): D.dash = -f.to * 4.6
			if m.t > 0.55: hug = 0.0; _after()
		"stun": pass
		_:
			if m.act != "walk": m.play("walk")
			f.turn = 3.2; var v := 0.0; if gap > 2.35: v = w.walk[stage] * 1.35
			elif gap < 1.25: v = -0.7
			f.walk = -f.to * v - f.to.cross(Vector3.UP) * f.way * 0.35
			if f.state == "fight" and f.cool <= 0.0 and absf(angle_difference(m.rotation.y, atan2(-f.to.x, -f.to.z))) < 0.30:
				if hug > 1.0 and last != "wind_stomp" and randf() < 0.45: hug = 0.0; last = "wind_stomp"; m.play("wind_stomp"); return
				var L: Array = ["wind_slam", "wind_low", "wind_high"]; if stage >= 1: L.append("wind_jump")
				if gap > 3.0: L = ["wind_jump"] if stage >= 1 else (["wind_jump"] if gap > 4.2 else [])
				L = L.filter(func(a): return a != last); if L.is_empty(): _move(d, top); return
				count += 1
				if stage >= 1 and count % 4 == 0: _hide(); return
				last = L[randi() % L.size()]; next = "" if stage < 1 or randf() > [0.0, 0.4, 0.75][stage] else {"wind_low": "wind_high", "wind_high": "wind_low"}.get(last, ""); f.done = false; m.play(last)
	_move(d, top)
func _after() -> void: m.play("walk"); f.cool = W().cool[stage]; if randf() < 0.5: f.way = -f.way
func _fill(n: MeshInstance3D, k: float) -> void: n.material_override.set_shader_parameter("f", clampf(k, 0.0, 1.0))
func _move(d: float, top: float) -> void:
	f.mv = f.mv.move_toward(f.walk, d * (4.5 if m.act != "slam" else 40.0)); var p: Vector3 = f.inside(m.position + f.mv * d, R - 1.1); p.y = F.height(p.x, p.z); m.position = p; f._measure()
	if f.turn > 0.0 and f.gap > 0.3: var g := angle_difference(m.rotation.y, atan2(-f.to.x, -f.to.z)); m.rotation.y += clampf(g * (1.0 - exp(-d * f.turn)), -top * d, top * d)
	_push(d); m.vel = f.mv.length(); m.step(d); _steps()
func _push(_d: float) -> void:   # биет: Жангар хөлийг нь нэвтлэхгүй
	var h: Node3D = D.hero; if f.gap < BODY and not hidden and m.lift < 0.6 and D.over <= 0.0: h.position = D.field.move(f.inside(h.position - f.to * (BODY - f.gap), R - 0.35), h.position.y + h.lift); f._measure()
func _steps() -> void:
	for q in m.thuds: var z: float = clampf(0.55 + float(q[1]) * 0.6, 0.4, 1.0); if not hidden or true: D.foes.shake(0.30 * z); D.fx.dust(q[0], 5, 1.0, 1); D.duu.play("tread", 0.6 * z, randf_range(.85, 1.05))
	m.thuds.clear()
# ---- мананд нуугдах: алга болж, өөр газраас улаан нүд гялалзаад дайрна
func _hide() -> void: hide_ = 0.0; hidden = true; _quiet(); m.play("walk"); D.duu.play("fog", .9, .8); f.blind = 1.0
func _lurk(d: float) -> void:
	var was := hide_; hide_ += d; var h: Vector3 = D.hero.position
	if hide_ < 0.75: m.vanish = smoothstep(0.1, 0.7, hide_); if fmod(hide_, 0.05) < d: D.flee._puff(m.position)
	if was < 0.80 and hide_ >= 0.80:
		var a := atan2(h.x - MID.x, h.z - MID.z) + PI + randf_range(0.7, 1.9) * (1.0 if randf() < 0.5 else -1.0); var p := MID + Vector3(sin(a), 0, cos(a)) * (R - 1.0); m.position = Vector3(p.x, F.height(p.x, p.z), p.z); f.mv = Vector3.ZERO; f._measure(); m.rotation.y = atan2(-f.to.x, -f.to.z); m.plant()
	if hide_ > 0.9: m.gaze = h + Vector3(0, .8, 0); m.eyes(smoothstep(0.9, 1.2, hide_)); f.blind = 0.0
	if was < 1.0 and hide_ >= 1.0: D.duu.play("growl", 1.0, .8)
	if hide_ > 1.75: m.vanish = 1.0 - smoothstep(1.75, 2.1, hide_)
	if hide_ > 1.8 and fmod(hide_, 0.05) < d: D.flee._puff(m.position)
	if hide_ > 2.1: hidden = false; hide_ = -1.0; m.vanish = 0.0; m.eyes(0.0); f.done = false; last = "wind_jump"; m.play("wind_jump" if f.gap > 2.4 else "wind_slam")
	m.step(d); D.flee.fume(d); f._measure(); m.thuds.clear()
# ---- мод савж хөөргөх. 1: мод руу очно, 2: далайна, 3: цохино, 4: мод нисэж, цаг удааширна
func _tree_ai(d: float) -> void:
	var p := Vector3(TREES[turn_].x, 0, TREES[turn_].y); var h: Vector3 = D.hero.position
	match m.act:
		"wind_tree":
			if m.t > 0.95: m.play("tree")
		"tree":
			if fell.is_empty() and m.t > 0.09 and wood[turn_].on: _launch(turn_)
			if fell.is_empty() and not wood[turn_].on and m.t > 1.2: turn_ = -1; f.cool = 0.7; m.play("walk")
		_:
			if m.act != "walk": m.play("walk")
			var a := (h - p) * Vector3(1, 0, 1); a = a.normalized() if a.length() > 0.5 else Vector3.BACK; var b := Basis(Vector3.UP, atan2(a.x, a.z)); var s := p - b * (HIT_AT * Vector3(1, 0, 1)); var g := (s - m.position) * Vector3(1, 0, 1); if turn_ == 0 and hug < 0.0: g = Vector3.ZERO
			goal = s; f.walk = g.limit_length(1.0) * 2.9 if g.length() > 0.10 else Vector3.ZERO; var q := angle_difference(m.rotation.y, atan2(a.x, a.z)); m.rotation.y += clampf(q, -2.6 * d, 2.6 * d); m.gaze = p + Vector3(0, 1.2, 0)
			if g.length() < 0.22 and absf(q) < 0.12 or m.t > 3.0: m.play("wind_tree")
func _launch(i: int) -> void:
	var w: Dictionary = wood[i]; _fell_tree(i, true); shown += 1; var n: Node3D = w.n; var h: Vector3 = D.hero.position; var p0 := n.position + Vector3(0, 0.25, 0); var a := (h - p0) * Vector3(1, 0, 1)
	fell = {"i": i, "n": n, "t": 0.0, "real": 0.0, "p0": p0, "p1": h, "dir": a.normalized(), "len": maxf(a.length(), 1.0), "state": "fly", "won": false, "b": n.basis.orthonormalized()}
	D.stop = 0.10; D.foes.shake(1.2); D.duu.play("treefly", 1.0); D.duu.play("crack", 1.0); D.fx.burst(p0 + Vector3(0, 0.7, 0), a.normalized(), "hojuul", 22, 2.6); D.fx.dust(p0, 12, 1.7, 8); f.ring.visible = true; f._disc(h, 0.75); D.joy = Vector2.ZERO; D.joy_id = -1; D.want = ""
const FLY := 0.62                    # модны нислэг (сек, удаашралгүйгээр)
func flying() -> bool: return not fell.is_empty() and fell.state == "fly"
func fly_step(d: float, real: float) -> void:   # d удаашруулсан, real жинхэнэ хугацаа
	if fell.is_empty(): return
	var T: Dictionary = fell; T.t += d; T.real += real; var n: Node3D = T.n
	if T.state == "fly":
		var q: float = T.t / FLY; tempo = lerpf(1.0, 0.27, smoothstep(0.02, 0.12, T.real)) if not T.won else move_toward(tempo, 0.55, real * 2.0)
		var p: Vector3 = (T.p0 as Vector3).lerp(T.p1 + Vector3(0, 0.55, 0), q) + Vector3(0, 0.9 * sin(q * PI), 0); var a: Vector3 = T.dir; var x := a.cross(Vector3.UP); var tip := lerpf(0.0, 1.0, smoothstep(0.0, 0.35, q)); var y := (Vector3.UP.slerp((a + Vector3(0, -0.12 + 0.2 * (1.0 - q), 0)).normalized(), tip)).normalized(); var z := x.cross(y).normalized(); n.basis = Basis(x, y, z) * Basis(Vector3.UP, q * 5.0); n.position = p - y * 0.9 * tip
		f.ring.visible = true; _fill(f.ring, q); if Engine.get_process_frames() % 2 == 0: D.fx.add("leaf" if randf() < .4 else "hojuul", p + Vector3(randf_range(-.4, .4), randf_range(-.3, .3), randf_range(-.4, .4)), -a * 0.8, 0.9)
		if q >= 1.0:
			f.ring.visible = false; T.state = "lie"; T.t = 0.0; T.p = n.position; tempo = 0.6; _hit_ground(T.p1, 1.4); D.duu.play("slam", 1.0, .9); D.duu.play("crack", .9, .75); D.fx.burst(T.p1 + Vector3(0, 0.4, 0), a, "hojuul", 20, 2.4)
			if not T.won and f.open(): _tree_hits(a)
	elif T.state == "lie":
		tempo = move_toward(tempo, 1.0, real * 1.6); var k := smoothstep(0.0, 0.5, T.t); n.position = T.p + (T.dir as Vector3) * 0.9 * k + Vector3(0, -0.30 * k, 0); if T.t > 1.5: n.position.y -= smoothstep(1.5, 2.6, T.t) * 1.2
		if T.t > 2.6: n.visible = false; n.transform = wood[T.i].home; fell = {}; tempo = 1.0
func _tree_hits(a: Vector3) -> void:
	var h: Node3D = D.hero; var n := maxi(1, roundi(D.bag.stat("hp") * TREE_CUT)); D.hp = maxf(1.0, D.hp - n); h.lift = 0.0; D.jv = 0.0; h.act("hurt"); D.yaw = rad_to_deg(atan2(-a.x, -a.z)); D.dash = a * 4.4; D.want = ""; D.struck = true; D.combo = 0; D.stop = 0.12; D.punch = 1.2
	D.nums.append([h.position + Vector3(0, 1.15, 0), str(n), 0.0, Color(1, 0.36, 0.26), 36]); D.sparks.append([h.position + Vector3(0, .6, 0), 0.0, 2, Vector2(0.2, 1.0)])
func fly_dodge() -> bool:   # «Бултах» дарлаа: мод хажуугаар нь өнгөрнө
	if not flying() or fell.won or fell.real < 0.12: return false
	fell.won = true; var h: Node3D = D.hero; var s: Vector3 = f.stick(); var x: Vector3 = (fell.dir as Vector3).cross(Vector3.UP); if s.dot(x) < -0.2: x = -x
	elif s.dot(x) < 0.2 and D.field.move(h.position + x * 1.2, h.position.y).distance_to(h.position) < 0.8: x = -x
	D.yaw = rad_to_deg(atan2(x.x, x.z)); h.act("roll"); D.dash = x * 4.2; f.perfect(false); return true
# ---- давалгаа, хагарал
func _wave(p: Vector3, n: int) -> void: waves.append({"c": p, "r": 0.4, "n": n, "hit": false})
func waves_step(d: float) -> void:
	var h: Node3D = D.hero; var q: ImmediateMesh = wave.mesh; q.clear_surfaces(); wave.visible = not waves.is_empty(); if waves.is_empty(): return
	q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for w in waves:
		w.r += W().fast * d; var g := Vector2(h.position.x - w.c.x, h.position.z - w.c.z).length()
		if not w.hit and absf(g - w.r) < 0.20 and h.lift < 0.22 and D.over <= 0.0:
			w.hit = true; var was: bool = f.done; f.done = false; if f.open(): f.strike(w.n)
			f.done = was
		for i in 40:
			for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var a: float = (i + c[0]) * TAU / 40; var z := 0.24 + 0.12 * sin(a * 11.0 + w.r * 7.0); var r: float = w.r + 0.10 * c[1]; var x: float = w.c.x + cos(a) * r; var y: float = w.c.z + sin(a) * r; q.surface_set_uv(Vector2(a, c[1])); q.surface_add_vertex(Vector3(x, F.height(x, y) + z * c[1], y))
		if Engine.get_process_frames() % 3 == 0: var a := randf() * TAU; D.fx.add("dust", Vector3(w.c.x + cos(a) * w.r, F.height(w.c.x, w.c.z) + .1, w.c.z + sin(a) * w.r), Vector3(cos(a), .5, sin(a)), 1.1)
	q.surface_end(); _fill(wave, 0.75); waves = waves.filter(func(w): return w.r < 4.6)
func crack(p: Vector3, r: float) -> void: marks.append({"p": p, "r": r, "t": 0.0, "s": randi()}); if marks.size() > 5: marks.pop_front()
func _cracks() -> void:
	var q: ImmediateMesh = cracks.mesh; q.clear_surfaces(); cracks.visible = not marks.is_empty(); if marks.is_empty(): return
	q.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var g := RandomNumberGenerator.new()
	for c in marks:
		g.seed = c.s; var al := 0.85 * (1.0 - smoothstep(4.0, 6.0, c.t)); var n := 9; var k := smoothstep(0.0, 0.08, c.t)
		for i in n:
			var a := (i + g.randf() * 0.7) * TAU / n; var p := Vector2(c.p.x, c.p.z); var w: float = 0.075 * c.r; var l: float = c.r * g.randf_range(0.35, 0.62) * k
			for j in 3:
				var o := Vector2(cos(a), sin(a)); var e: Vector2 = p + o * l * [0.5, 0.45, 0.4][j]; var s := Vector2(-o.y, o.x); var w2: float = w * [0.62, 0.36, 0.0][j]
				for v in [p + s * w, p - s * w, e + s * w2, p - s * w, e - s * w2, e + s * w2]: q.surface_set_color(Color(1, 1, 1, al)); q.surface_add_vertex(Vector3(v.x, F.height(v.x, v.y) + 0.03, v.y))
				p = e; w = w2; a += g.randf_range(-0.7, 0.7)
	q.surface_end()
func marks_step(d: float) -> void:
	if marks.is_empty(): return
	for c in marks: c.t += d
	marks = marks.filter(func(c): return c.t < 6.0); _cracks()
func _fan(o: Vector3, a: float, r: float, half: float) -> void:
	var q: ImmediateMesh = fan.mesh; q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20: for j in 5: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var u: float = (i + c[0]) / 20.0; var y: float = (j + c[1]) / 5.0; var b := a - half + 2.0 * half * u; var e := lerpf(0.5, r, y); q.surface_set_uv(Vector2(y, u)); q.surface_add_vertex(f._p(o.x + sin(b) * e, o.z + cos(b) * e))
	q.surface_end()
# ---- цохиулах
func hurt(n: int, hard: int) -> void:   # tul3.gd _hurt дараа
	if D.mhp <= 0.0: fall(); return
	poise += n * (1.6 if m.act == "stuck" else 1.0)
	if m.act in ["stuck", "rest", "walk", "pull", "flinch"]:
		if poise > POISE.x or hard == 2 and m.act == "stuck" and poise > POISE.y: poise = 0.0; _quiet(); m.play("stagger"); D.duu.play("rage", .8, 1.1)
		elif hard >= 1 and m.act in ["rest", "walk"] and m.t > 0.2 and D.f3.clock - sore > 5.0: sore = D.f3.clock; m.play("flinch")
func fall() -> void:   # сүүлийн цохилт: цаг удааширч, камер тойрно
	_quiet(); waves.clear(); turn_ = -1; m.vanish = 0.0; m.eyes(0.0); hidden = false; m.lift = 0.0; m.air = false; m.play("kneel"); D.stop = 0.22; D.crawl = 0.0; orbit = 0.01; D.punch = 2.0; D.foes.shake(1.2); D.duu.play("last", 1.0); D.fx.burst(m.position + Vector3(0, 1.2, 0) - f.to * 0.5, f.to, "boss", 26, 3.0)
func over(d: float, real: float) -> void:
	if orbit > 0.0: orbit += real; tempo = 0.22 if orbit < 1.5 else move_toward(tempo, 1.0, real * 2.2)
	if m.act == "kneel" and m.t > 0.42 and m.t - d <= 0.42: D.foes.shake(1.3); D.fx.dust(m.position, 16, 2.0, 6); D.duu.play("tread", 1.0, .6); crack(m.position + _dir() * .5, 1.2)
# ---- камер
func fov() -> float: return view_
func cam_yaw() -> float: return atan2(f.to.x, f.to.z) + 0.20
var view_ := 48.0
func want() -> Transform3D:   # Жангарын мөрөн дээгүүр, доороос дээш: хөл нь доод захад, мангасын толгой дээд захад багтахаар өнцөг, томруулалт нь өөрөө тохирно
	var h: Vector3 = f.look; var a: Vector3 = f.ahead(); var r: Vector3 = f.right(); var e: Vector3 = h - a * (f.far + 0.35) + r * 0.62 + Vector3(0, 1.10, 0); e.y = maxf(e.y, F.height(e.x, e.z) + 0.45)
	var foot := atan2(e.y - h.y, (h - e).dot(a)); var c: Vector3 = m.position + Vector3(0, (HEAD if not hidden else 1.6) + m.lift * 0.8, 0); var head := atan2(c.y - e.y, maxf((c - e).dot(a), 2.2)); var T := clampf(tan((foot + head) * 0.5) / 0.75, 0.30, 0.74); view_ = rad_to_deg(2.0 * atan(T)); var pitch := atan(0.70 * T) - foot
	var d := a * cos(pitch) + Vector3.UP * sin(pitch); f.spot = e + d * (f.far + 0.8 * f.gap); return Transform3D(Basis.looking_at(d - r * 0.06, Vector3.UP), e)
func cam() -> Array:   # [байрлал, fov] эсвэл хоосон: tul3.gd-ийн камер
	if flying() and fell.real < 0.62 and not fell.won:   # модыг дагана: Жангар руу нисэж байгааг харуулна
		var n: Node3D = fell.n; var a: Vector3 = fell.dir; var x := a.cross(Vector3.UP); var e := n.position - a * 1.3 + x * 1.7 + Vector3(0, 1.0, 0); e.y = maxf(e.y, F.height(e.x, e.z) + .4); return [Transform3D(Basis.looking_at(fell.p1 + Vector3(0, 0.45, 0) - e - x * .4, Vector3.UP), e), 50.0]
	if not fell.is_empty() and fell.state == "fly" or not fell.is_empty() and fell.t < 0.45:   # Жангарын араас: мод өөдөөс нь
		var h: Vector3 = fell.p1; var a: Vector3 = -fell.dir; var x := a.cross(Vector3.UP); var e := h - a * 2.5 + x * 0.75 + Vector3(0, 1.05, 0); e.y = maxf(e.y, F.height(e.x, e.z) + .4); return [Transform3D(Basis.looking_at(h + a * 2.4 + Vector3(0, 0.95, 0) - e, Vector3.UP), e), 54.0]
	if orbit > 0.0 and orbit < 2.4:   # сүүлийн цохилт
		var q := orbit / 2.4; var c: Vector3 = D.hero.position.lerp(m.position, 0.55) + Vector3(0, 1.15, 0); var b: float = atan2(-f.to.x, -f.to.z) + 0.35 + 1.0 * smoothstep(0.0, 1.0, q); var e := c + Vector3(sin(b), 0, cos(b)) * lerpf(3.8, 5.6, smoothstep(0.0, 1.0, q)); e.y = maxf(c.y - 0.35 + 0.5 * q, F.height(e.x, e.z) + .4); return [Transform3D(Basis.looking_at(c - e, Vector3.UP), e), 48.0]
	return []
func draw(_ui: Control, _k: float) -> void: pass
func draw_title(ui: Control) -> void:   # нэр: том, алтан, аажим гарна
	if title > 2.4: return
	var k: float = D.u(); var a := smoothstep(0.0, 0.25, title) * (1.0 - smoothstep(1.7, 2.4, title)); var c := Vector2(D.size.x / 2, D.size.y * 0.80); var w := 210.0 * k * smoothstep(0.0, 0.5, title); for y in [-30, 30]: ui.draw_line(c + Vector2(-w, y * k), c + Vector2(w, y * k), Color(0.92, 0.72, 0.36, a), 2.0 * k, true)
	D._text(NAME, c, 40, Color(1.0, 0.90, 0.72, a))
