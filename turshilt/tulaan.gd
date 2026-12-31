# Нэг дайсантай тулаан: Урт цагаан мангас. Дайралт бүрийн өмнө газарт улбар шар талбай гарна, бултвал өнгөрнө. Тоонууд түр
extends RefCounted
const HIT := ["hit1", "hit2", "stab", "spin", "smash"]
const DMG := {"hit1": 9, "hit2": 9, "stab": 12, "spin": 14, "smash": 22}
const FULL := 420.0
const REACH := 1.95
var T: Node3D
var hp := FULL
var me := 100.0
var over := ""                 # "", "win", "lose"
var over_t := 0.0
var cool := 1.2
var combo := 0
var last := 0.0
var want := false
var done := false              # энэ дайралт аль хэдийн хүрсэн
var landed := false            # энэ цохилт аль хэдийн хүрсэн
var stop_ := 0.0               # оносон агшны зогсолт
var safe := 0.0                # бултсан үе
var poise := 0.0
var strip := MeshInstance3D.new()
var fan := MeshInstance3D.new()
var paint: Array = []
var numbers: Array = []        # [байрлал, тоо, нас, өнгө]

func _init(t: Node3D) -> void:
	T = t
	var sh := Shader.new()
	sh.code = "shader_type spatial; render_mode unshaded, shadows_disabled, depth_draw_never; uniform float k = 0.; uniform float round = 0.; void fragment(){ vec2 p = UV; float r = round > .5 ? length(p) : p.y; if (round > .5 && (r > 1. || abs(atan(p.x, p.y)) > 1.35)) discard; float e = round > .5 ? smoothstep(.93, .97, r) : max(smoothstep(.44, .47, abs(p.x - .5)), smoothstep(.97, .985, p.y)); float f = step(r, k); ALBEDO = mix(vec3(1., .34, .08), vec3(1., .72, .25), e); ALPHA = max(e * .85, f * .34 + .10); }"
	for n in [strip, fan]:
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("round", 1.0 if n == fan else 0.0)
		n.material_override = m
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		T.add_child(n)
		paint.append(m)

func _lay(n: MeshInstance3D, at: Vector3, dir: Vector3, len_: float, half: float) -> void:   # газрын хэлбэрийг дагасан талбай
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var side := Vector3(dir.z, 0, -dir.x)
	var round_ := n == fan
	var K := 10
	for j in K + 1:
		for i in K + 1:
			var u := float(i) / K
			var v := float(j) / K
			var p: Vector3
			if round_: p = at + side * (u * 2.0 - 1.0) * len_ + dir * (v * 1.25 - 0.25) * len_
			else: p = at + side * (u * 2.0 - 1.0) * half + dir * v * len_
			st.set_uv(Vector2(u * 2.0 - 1.0, v * 1.25 - 0.25) if round_ else Vector2(u, v))
			st.add_vertex(Vector3(p.x, T.land.height(p.x, p.z) + 0.035, p.z))
	for j in K:
		for i in K:
			var q := j * (K + 1) + i
			for w in [0, 1, K + 1, 1, K + 2, K + 1]: st.add_index(q + w)
	n.mesh = st.commit()

func start(jump: bool) -> void:
	hp = FULL
	me = 100.0
	over = ""
	cool = 1.6
	combo = 0
	want = false
	poise = 0.0
	numbers.clear()
	var F: Node3D = T.foe
	F.position = T.foe_at
	F.vanish = 0.0
	F.tossed = false
	var h: Node3D = T.hero
	if jump or h.position.distance_to(F.position) > 5.4 or h.position.distance_to(F.position) < 2.2:
		h.position = T.land.at(F.position.x + 3.0, F.position.z + 2.7)
	h.vel = 0.0
	h.rotation.y = T._yaw(F.position - h.position)
	F.rotation.y = T._yaw(h.position - F.position)
	F.play("roar")
	h.act_name = ""
	if not h.armed: h.act("draw")
	h.face.mood = "angry"

func stop() -> void:
	strip.visible = false
	fan.visible = false
	over = ""
	var F: Node3D = T.foe
	if hp <= 0.0: F.play("kneel")
	else: F.play("idle")
	T.hero.act_name = ""
	T.hero.anim = "move"

func attack() -> void: want = true

func dodge() -> void:
	var h: Node3D = T.hero
	if over != "" or h.act_name in ["roll", "hop", "hurt"]: return
	var s: Vector2 = T.ui.stick
	want = false
	safe = 0.46
	if s.length() > 0.25:
		h.rotation.y = T._yaw(Vector3(s.x, 0, s.y)) + _cam_yaw()
		h.act("roll")
	else: h.act("hop")

func _cam_yaw() -> float:
	var w: Vector3 = T.cam.way
	return atan2(-w.x, -w.z)

func idle(d: float) -> void:   # тулаангүй үед мангас амьсгаална
	var F: Node3D = T.foe
	F.gaze = T.head(T.hero) if T.near_foe() else Vector3.INF
	F.step(d)
	_numbers(d)

func _numbers(d: float) -> void:
	for n in numbers: n[2] += d
	while not numbers.is_empty() and numbers[0][2] > 0.8: numbers.pop_front()

func step(d: float) -> void:
	var h: Node3D = T.hero
	var F: Node3D = T.foe
	_numbers(d)
	if stop_ > 0.0:   # цохилт тусах агшинд хормын төдий зогсоно
		stop_ -= d
		h.speed = 0.05
		F.shiver(sin(stop_ * 160.0) * 0.012)
		return
	h.speed = 1.0
	safe -= d
	last += d
	F.gaze = T.head(h)
	var to := h.position - F.position
	to.y = 0.0
	var gap := to.length()
	var s: Vector2 = T.ui.stick
	# ---- Жангар
	if over == "lose":
		h.vel = 0.0
	elif h.act_name in ["roll", "hop"]:
		var f: float = h.act_t / h.LEN[h.act_name]
		h.vel = 0.0
		var go: Vector3 = h.global_basis.z.normalized() * (3.9 if h.act_name == "roll" else -3.2) * smoothstep(0.0, 0.12, f) * (1.0 - smoothstep(0.62, 0.95, f))
		h.position = T.land.push_out(h.position + go * d, 0.2)
	elif h.act_name in HIT:
		h.vel = 0.0
		h.rotation.y = lerp_angle(h.rotation.y, T._yaw(-to), 1.0 - exp(-d * 12.0))
		var f: float = h.act_t / h.LEN[h.act_name]
		if f < 0.45 and gap > 1.35: h.position += -to.normalized() * 2.6 * d
		if not landed and f > 0.36:
			landed = true
			if gap < REACH + (0.25 if h.act_name in ["stab", "smash"] else 0.0): _strike(h, F, to)
	elif h.act_name == "hurt": h.vel = 0.0
	else:
		if want and over == "" and not h.act_name in ["draw"]:
			want = false
			combo = (combo + 1) % 5 if last < 0.85 else 0
			landed = false
			h.act(HIT[combo])
		else:
			T._walk(d, s if over == "" else Vector2.ZERO, _cam_yaw())
			if s.length() <= 0.12: h.rotation.y = lerp_angle(h.rotation.y, T._yaw(-to), 1.0 - exp(-d * 6.0))
	if h.act_name in HIT: last = 0.0
	var a: Array = T.land.data.arena   # талбайгаас гарахгүй
	var c := Vector2(h.position.x - a[0], h.position.z - a[1])
	if c.length() > a[2]:
		c = c.normalized() * a[2]
		h.position.x = a[0] + c.x
		h.position.z = a[1] + c.y
	if gap < 0.95 and gap > 0.01 and over == "":
		h.position += to.normalized() * (0.95 - gap)
	# ---- мангас
	if over != "":
		over_t += d
		F.step(d)
		return
	_mind(d, F, to, gap)
	F.step(d)
	for q in F.thuds:
		T.fx.puff(q[0], 6, 0.6)
		T.cam.shake = maxf(T.cam.shake, 0.22)
	F.thuds.clear()

func _turn(F: Node3D, to: Vector3, d: float, v: float) -> void:
	F.rotation.y = rotate_toward(F.rotation.y, T._yaw(to), d * v)

func _mind(d: float, F: Node3D, to: Vector3, gap: float) -> void:
	match F.act:
		"roar": if F.t > 1.5: F.play("walk")
		"wind_slam":
			if F.t < 0.72: _turn(F, to, d, 3.0)
			var dir: Vector3 = F.global_basis.z.normalized()
			_lay(strip, F.position + dir * 0.5, dir, 2.9, 0.62)
			strip.visible = true
			paint[0].set_shader_parameter("k", F.t / 1.05)
			if F.t > 1.05: _swing(F, "slam")
		"slam":
			if F.t > 0.10 and not done:
				done = true
				var dir: Vector3 = F.global_basis.z.normalized()
				var p: Vector3 = F.position + dir * 2.25
				p.y = T.land.height(p.x, p.z)
				T.fx.puff(p, 16, 1.0)
				T.cam.shake = 1.0
				var along := to.dot(dir)
				if along > 0.2 and along < 3.3 and absf(to.cross(dir).y) < 0.70: _hurt(24.0, dir)
			if F.t > 0.40: F.play("stuck")
		"stuck": if F.t > 1.5: F.play("pull")
		"pull": if F.t > 0.6: _rest(F, 0.7)
		"wind_low":
			if F.t < 0.6: _turn(F, to, d, 3.0)
			_lay(fan, F.position, F.global_basis.z.normalized(), 2.55, 0.0)
			fan.visible = true
			paint[1].set_shader_parameter("k", F.t / 0.95)
			if F.t > 0.95: _swing(F, "low")
		"low":
			if F.t > 0.10 and not done:
				done = true
				T.cam.shake = 0.5
				if gap < 2.7 and to.normalized().dot(F.global_basis.z.normalized()) > 0.15: _hurt(18.0, to.normalized())
			if F.t > 0.45: F.play("rest")
		"rest": if F.t > 1.0: _rest(F, 0.6)
		"flinch": if F.t > 0.45: _rest(F, 0.5)
		"stagger": if F.t > 1.9: _rest(F, 0.8)
		_:
			if F.act != "walk": F.play("walk")
			_turn(F, to, d, 2.4)
			if gap > 1.9: F.position += F.global_basis.z.normalized() * 0.85 * d
			F.position.y = T.land.height(F.position.x, F.position.z)
			cool -= d
			if cool <= 0.0 and gap < 2.9: F.play("wind_slam" if randf() < 0.6 else "wind_low")

func _rest(F: Node3D, c: float) -> void:
	F.play("walk")
	cool = c

func _swing(F: Node3D, a: String) -> void:
	strip.visible = false
	fan.visible = false
	done = false
	F.play(a)

func _strike(h: Node3D, F: Node3D, to: Vector3) -> void:
	var n: float = DMG[h.act_name] * (1.35 if F.act in ["stuck", "stagger"] else 1.0) * randf_range(0.92, 1.08)
	hp = maxf(0.0, hp - n)
	var b: Array = h.blade()
	var tip := (b[0] as Vector3).lerp(b[1], 0.7)
	T.fx.spark(tip, (to.normalized() + Vector3(0, 0.6, 0)).normalized(), 16)
	numbers.append([F.position + Vector3(randf_range(-0.3, 0.3), 1.9, 0) + to.normalized() * 0.5, str(int(n)), 0.0, Color(1, 0.90, 0.55)])
	F.flash = 0.8
	F.struck(1 if h.act_name != "smash" else 2, 1.0 if combo % 2 == 0 else -1.0)
	stop_ = 0.055 if h.act_name != "smash" else 0.10
	T.cam.shake = maxf(T.cam.shake, 0.35 if h.act_name != "smash" else 0.7)
	poise += n
	if hp <= 0.0:
		over = "win"
		over_t = 0.0
		strip.visible = false
		fan.visible = false
		F.play("kneel")
		h.act("win")
		h.face.mood = "happy"
	elif poise > 95.0 and F.act in ["walk", "stuck", "pull", "rest", "flinch"]:
		poise = 0.0
		F.play("stagger")
	elif F.act in ["walk", "rest"] and randf() < 0.35: F.play("flinch")

func _hurt(n: float, dir: Vector3) -> void:
	if safe > 0.0 or over != "": return
	var h: Node3D = T.hero
	me = maxf(0.0, me - n)
	numbers.append([T.head(h) + Vector3(0, 0.25, 0), str(int(n)), 0.0, Color(1, 0.42, 0.30)])
	h.position = T.land.push_out(h.position + dir * 0.35, 0.2)
	T.cam.shake = 1.0
	want = false
	if me <= 0.0:
		over = "lose"
		over_t = 0.0
		h.act("down")
		T.foe.play("threat")
	else: h.act("hurt")
