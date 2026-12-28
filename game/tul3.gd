# Туршилт: Жангарын араас харсан 3D тулаан, ганц Навчин шулмас дээр (foes.all[0], эхлэх газрын зүүн талд). D = demo.gd
# Мангаст хүрэхэд «Араас / Хажуугаас» гэж асууна. Хуучин тулаан (demo.gd _enter, foes.gd battle) огт өөрчлөгдөөгүй.
# Тулаан ойд, байсан газраа: камер буун мангас руу өөрөө эргэнэ, хар манан тойрч талбай болно. Мөнхийн чавх sling3.gd.
extends Node3D
const F := preload("res://field.gd")
const J := preload("res://d3/jangar3d.gd")
const Sling3 := preload("res://sling3.gd")
# **Тоонууд түр.** Хор нь хуучин тулааныхтай ижил (foes.gd DATA.navch dmg)
const R := 4.7                       # манан цагиргийн радиус
const HP := 96                       # хуучин тулаанд 64: энд гурван удаа ойртож цохиход ялна
const WIND_LEAP := 0.85              # үсрэхийн өмнөх анхааруулга; LOCK-оос хойш чиглэлээ солихгүй
const LOCK := 0.55
const WIND_SWEEP := 0.75             # эргэж шүүрэхийн өмнөх анхааруулга
const LEAP := 0.46                   # агаарт байх хугацаа
const SPIN_R := 1.25                 # шүүрэлт хүрэх радиус
const REST := 1.15                   # цохиулах зай
const FOV := 44.0
const BACK := 2.75                   # камер Жангарын ард хэр хол
const HIGH := 1.60
const SIDE := 0.30                   # мөрөн дээгүүр
const SKEW := [0.52, 0.15]           # камер ингэж (радиан) хажуу тийш: ойр, хол үед. Жангар мангасыг халхлахгүй
const CRISP := 7.0                   # үүнээс хол модыг хөнгөн загвараар зурна (хэсэх үед 10)
const AGAIN := 8.0                   # туршилтын мангас ингэж хурдан дахин гарна
const HINT := {"wind_leap": "Бултах!", "wind_sweep": "Үсэр!", "rest": "Одоо цохь!", "stun": "Одоо цохь!"}
var D: Node
var on := false
var state := ""                      # ask, in, fight, out
var pick := ""                       # шалгалтад: "side" эсвэл "back" бол асуухгүй
var first := false                   # түрүүлж цохисон
var mine: Node3D                     # туршилтын мангас
var m: Node3D
var sling: Node3D
var t := 0.0; var clock := 0.0
var mid := Vector3.ZERO              # цагиргийн төв
var home := Vector3.ZERO; var home_yaw := 0.0
# камер
var cy := 0.0; var look := Vector3.ZERO; var far := BACK
var was := Transform3D(); var was_fov := 24.0; var goal := Transform3D(); var spot := Vector3.ZERO; var spot0 := Vector3.ZERO   # spot: камерын харж буй цэг, spot0: хэсэх камерынх
# мангас
var mv := Vector3.ZERO; var kv := Vector3.ZERO; var aim := Vector3.FORWARD; var reach := 2.0
var cool := 1.0; var row := 0; var way := 1.0; var twice := false; var done := false; var gap := 2.0; var to := Vector3.FORWARD
var strip := MeshInstance3D.new(); var ring := MeshInstance3D.new(); var mist := MeshInstance3D.new(); var up := 0.0
var used := {}                       # алийг нь үзсэн: "back", "side"

func _ready() -> void:
	mine = D.foes.all[0]; sling = Sling3.new(); sling.D = D; sling.f3 = self; add_child(sling)
	for w in [[strip, "vec2 q = abs(UV - .5) * 2.; float e = max(q.x, q.y); float a = .18 + .34 * step(UV.x, f) + .45 * smoothstep(.90, .95, e);"], [ring, "float e = UV.x; float a = .14 + .32 * step(e, f) + .5 * smoothstep(.90, .94, e); a *= 1. - smoothstep(.985, 1., e);"]]:
		w[0].mesh = ImmediateMesh.new(); w[0].visible = false; w[0].custom_aabb = AABB(Vector3(-60, -5, -90), Vector3(120, 20, 150)); w[0].material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform float f = 0.; void fragment(){ %s ALBEDO = vec3(.95, .10, .05); ALPHA = a; }" % w[1]); add_child(w[0])
	mist.visible = false; mist.mesh = ArrayMesh.new(); mist.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform float up = 0.; uniform vec3 eye; varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
float n(vec2 p){ return sin(p.x + sin(p.y * 1.7)) * sin(p.y + sin(p.x * 1.3)) * .5 + .5; }
void fragment(){ vec2 q = vec2(UV.x * 44., UV.y * 3.2); float a = n(q + vec2(TIME * .5, -TIME * .7)) * .6 + n(q * 2.3 + vec2(-TIME * .7, -TIME * 1.1)) * .4; float h = UV.y + (a - .5) * .75; float k = smoothstep(up * 1.05, up * .15 - .1, h) * step(.001, up);
	ALBEDO = mix(vec3(.030, .014, .055), vec3(.20, .10, .30), smoothstep(.45, .95, a) * smoothstep(.1, .8, UV.y)); ALPHA = k * .93 * smoothstep(1.6, 3.6, length(wp.xz - eye.xz)); }"); add_child(mist)
	_disc(Vector3(0, -40, 0), 0.1); _strip(Vector3(0, -40, 0), Vector3.FORWARD, 0.1)   # шэйдэрийг эхэнд бэлдэнэ
func _process(_d: float) -> void:
	if not mine.on and mine.wait > AGAIN: mine.wait = AGAIN   # хоёуланг нь дараалан үзэхэд удаан хүлээхгүй

# ---- foes.gd roam(): мангаст хүрлээ. Туршилтынхаас бусад нь хуучин тулаанаараа
func touch(f: Node3D, hit_first: bool) -> void:
	if f != mine or pick == "side": D.shift(D._enter.bind(hit_first)); return
	m = f; first = hit_first; on = true; clock = 0.0; t = 0.0; state = "ask"; D.want = ""
	if pick == "back": _begin()
func choose(back: bool) -> void:
	used["back" if back else "side"] = true
	if back: _begin()
	else: on = false; state = ""; D.shift(D._enter.bind(first))
func cards() -> Array:   # [араас, хажуугаас]
	var k: float = D.u(); var w := minf(250 * k, D.size.x * 0.36); var h := 168 * k; var y: float = D.size.y / 2 - h / 2 + 22 * k; return [Rect2(D.size.x / 2 - w - 12 * k, y, w, h), Rect2(D.size.x / 2 + 12 * k, y, w, h)]

# ---- эхлэл, төгсгөл
func _begin() -> void:
	var h: Node3D = D.hero; if not D.spot.is_empty(): D._let_go(0.0)
	on = true; state = "in"; t = 0.0; home = h.position; home_yaw = D.yaw; D.fell = m.position; D.hp = D.bag.stat("hp"); D.mhp = float(HP); D.over = 0.0; D.low = false; D.combo = 0; D.nums.clear(); D.press.clear(); D.grab.clear(); D.struck = true
	_center(); _mist(); D.field.crisp = CRISP; up = 0.0; mist.visible = true; mv = Vector3.ZERO; cool = 1.2; row = 0; twice = false; way = 1.0 if randf() < 0.5 else -1.0; m.lift = 0.0; m.run = Vector3.ZERO; m.play("alert")
	_measure(); cy = _aim(); look = h.position; far = BACK; was = _plain(D.cam.global_transform); was_fov = D.cam.fov; spot0 = was.origin - was.basis.z * D.dist
	for f in D.foes.all: if f != m: f.visible = false
	D.foes.clear(); sling.begin(); D.ui.queue_redraw()
	if first: hurt_mob(D.hit(10), 1.0); m.play("alert")
	kv = to * 4.6   # хоёр талдаа ухарч зай авна
func _center() -> void:   # ойролцоох хамгийн задгай газар: мод, чулуу цөөн, ирмэг, хаднаас хол, хоёулаа дотор нь
	var a := Vector2(D.hero.position.x, D.hero.position.z); var b := Vector2(m.position.x, m.position.z); var best := INF
	for i in range(-6, 7):
		for j in range(-6, 7):
			var c := (a + b) / 2 + Vector2(i, j) * 0.6; if c.distance_to(a) > R - 0.9 or c.distance_to(b) > R - 0.9: continue
			var s := c.distance_to((a + b) / 2) * 0.25 + maxf(0.0, F.edge(c) + R) * 3.0 + maxf(0.0, R - F.rim(c.x, c.y)) * 3.0 + absf(F.base(c.x, c.y) - F.base(a.x, a.y))
			for q in D.field.solid: var r: float = c.distance_to(q[0]); if r < R: s += (1.6 - 1.2 * r / R) * (1.0 if q[2] > 1.0 else 0.5)
			if s < best: best = s; mid = Vector3(c.x, 0, c.y)
func _end() -> void:   # ялагдвал манангийн ард, ялбал камер дээш гарсны дараа
	var won: bool = D.mhp <= 0.0; var h: Node3D = D.hero; on = false; state = ""; D.cam.fov = D.FOV; _fwd(Vector2(0, 1)); mist.visible = false; strip.visible = false; ring.visible = false; sling.finish(); D.field.crisp = 10.0
	if not won: h.position = home; D.yaw = home_yaw; h.rotation_degrees.y = home_yaw; h.spr.clear()
	h.act_name = ""; h.lift = 0.0; D.v = Vector3.ZERO; D.jv = 0.0; D.over = 0.0; D.want = ""; D.nums.clear(); D.peace = 3.5; D.calm = minf(D.calm, 5.0); D.look = h.position; D.foes.finish(won); D._camera(1.0); used["back"] = true
	if won: D.quest.won[m.kind] = true; D.bag.drop(D.fell)
	D.ui.queue_redraw()

# ---- кадр бүр (demo.gd _process)
func act(d: float) -> void:
	clock += d; D.ui.queue_redraw()
	if state == "ask": m.step(d * 0.3); return
	D._shift(d); if not on: return
	t += d; D.punch = maxf(0.0, D.punch - d * 4.0); D.stop -= d; D.foes.quake = maxf(0.0, D.foes.quake - d * 2.4)
	for n in D.nums: n[2] += d
	D.nums = D.nums.filter(func(n): return n[2] < 0.9)
	for s in D.sparks: s[1] += d
	D.sparks = D.sparks.filter(func(s): return s[1] < 0.22)
	up = move_toward(up, 0.0 if state == "out" else 1.0, d * 1.3); mist.material_override.set_shader_parameter("up", up)
	if state == "in" and t > 0.8: state = "fight"
	if D.stop <= 0.0:
		D.calm += d; _measure(); _walk(d); _measure(); _strikes(); _monster(d); sling.step(d); _bits(d)
	if D.over > 0.0 and state == "fight":
		D.over += d; var h: Node3D = D.hero; var won: bool = D.mhp <= 0.0
		if won and D.over > 0.75 and h.lift < 0.02 and not h.busy() and h.act_name != "win": h.act("win")
		if won and D.over > 2.7: _out()
		elif not won and D.over > 2.5 and D.trans < 0.0: D.shift(_end)
	_camera(d); D._trail(d)
	if state == "out" and t > 0.95: _end()
func _measure() -> void: var g: Vector3 = m.position - D.hero.position; g.y = 0.0; gap = g.length(); if gap > 0.02: to = g / gap
func inside(p: Vector3, r: float) -> Vector3: var q := Vector3(p.x - mid.x, 0, p.z - mid.z); return p if q.length() <= r else Vector3(mid.x, p.y, mid.z) + q.normalized() * r

# ---- Жангар: гарын удирдлага камертай хамт эргэнэ
func ahead() -> Vector3: return Vector3(sin(cy), 0, cos(cy))
func right() -> Vector3: return ahead().cross(Vector3.UP)
func stick() -> Vector3: var s: Vector2 = D.stick() if D.over <= 0.0 and state == "fight" else Vector2.ZERO; return right() * s.x - ahead() * s.y
func do(b: String) -> void:
	if b == "pause":
		if D.trans < 0.0 and state in ["in", "fight"]: D.menu.open()
		return
	if D.over > 0.0 or state != "fight": return
	var h: Node3D = D.hero
	if b == "sling": sling.shoot(); return
	if h.busy() and h.act_t < h.LEN[h.act_name] * D.free_at(): D.want = b; return
	D.want = ""; var s := stick(); var go := s.length() > 0.2
	match b:
		"jump":
			if h.lift > 0.02: return
			D.jv = D.JUMP; h.lift = 0.021
			if go: D.yaw = rad_to_deg(atan2(s.x, s.z)); D.jv = D.FLIP; h.act("flip"); D.dash = D.ahead() * clampf(D.v.length() * 1.05, 1.25, 2.4)
			elif h.act_name != "sheath": h.act_name = ""
		"hit":   # мангас ойр бол өөрөө түүн рүү эргэж, дутуу зайгаа алхаж нөхнө
			var near: bool = gap < 2.4 and D.mhp > 0.0
			if near: D.yaw = rad_to_deg(atan2(to.x, to.z))
			elif go: D.yaw = rad_to_deg(atan2(s.x, s.z))
			D.struck = false; var base := 0.9
			if not h.armed: h.act("draw"); D.combo = 0
			else: D.combo = D.combo % 3 + 1 if D.calm < 1.1 else 1; h.act("hit%d" % D.combo); base = [0.9, 0.9, 1.9][D.combo - 1]
			D.dash = D.ahead() * (clampf((gap - 0.72) / 0.13, 0.2, 4.8) if near else base); D.calm = 0.0
		"dodge":
			if h.lift > 0.02: return
			D.combo = 0
			if go: D.yaw = rad_to_deg(atan2(s.x, s.z)); h.act("roll"); D.dash = D.ahead() * 3.6
			else: D.yaw = rad_to_deg(atan2(to.x, to.z)); h.act("hop"); D.dash = D.ahead() * -2.9
func _walk(d: float) -> void:   # demo.gd _walk-ийн тулааны хувилбар
	var h: Node3D = D.hero; var s := stick(); var lock: bool = h.busy() and h.act_name != "sheath"; var v: Vector3 = D.v
	if lock:
		var f: float = h.act_t / h.LEN[h.act_name]; var k := 1.0
		match h.act_name:
			"roll": k = smoothstep(0.0, 0.12, f) * (1.0 - smoothstep(0.78, 1.0, f))
			"hop": k = smoothstep(0.02, 0.12, f) * (1.0 - smoothstep(0.42, 0.66, f))
			"hurt": k = 1.0 - smoothstep(0.1, 0.8, f)
			"down": k = 1.0 - smoothstep(0.1, 0.5, f)
			"win": k = 0.0
			"flip": k = 1.0
			_: k = smoothstep(0.2, 0.32, f) * (1.0 - smoothstep(0.5, 0.66, f))
		v = D.dash * k
	else:
		var tv := Vector3.ZERO; var a := minf(s.length(), 1.0)
		if a > 0.12: tv = s.normalized() * D.bag.stat("spd") / 10.0 * (lerpf(0.45, J.WALK, smoothstep(0.12, 0.45, a)) if a < 0.6 else lerpf(J.WALK, J.RUN, smoothstep(0.6, 0.92, a)))
		v = v.move_toward(tv, d * (11.0 if tv != Vector3.ZERO else 13.0) * (1.0 if h.lift < 0.02 else 0.35))
	D.v = v
	if D.want != "" and (not lock or h.act_t >= h.LEN[h.act_name] * D.free_at()): do(D.want); v = D.v
	lock = h.busy() and h.act_name != "sheath"
	if not lock and v.length() > 0.05: D.yaw = rad_to_deg(lerp_angle(deg_to_rad(D.yaw), atan2(v.x, v.z), 1.0 - exp(-d * 13.0)))
	elif not lock and D.mhp > 0.0: D.yaw = rad_to_deg(atan2(to.x, to.z))
	D._turn(d); var from: Vector3 = h.position; var feet: float = from.y + h.lift
	h.position = D.field.move(inside(from + v * d, R - 0.35), feet); var real: Vector3 = (h.position - from) * Vector3(1, 0, 1) / maxf(d, 0.001)
	if h.lift > 0.02 or from.y - h.position.y > 0.3:
		if h.lift <= 0.02: D.jv = 0.0
		D.jv -= D.GRAV * d; h.lift = feet + D.jv * d - h.position.y; h.rise = D.jv
		if h.lift <= 0.0:
			h.lift = 0.0; D.jv = 0.0
			if h.act_name == "" and not lock: D.v *= 0.6
			elif h.act_name == "flip": h.act_t = maxf(h.act_t, h.LEN.flip * 0.84)
	else: h.lift = 0.0; D.jv = 0.0
	h.duck = move_toward(h.duck, 0.0, d * 7.0); var fw: float = v.dot(h.global_basis.z); h.vel = fw if h.act_name == "flip" else fw * 0.6 if lock else clampf(real.length(), minf(v.length(), 0.35), v.length()); h.step(d)
func _strikes() -> void:   # сэлмийн цохилт онох
	var h: Node3D = D.hero; if not h.busy() or not D.DMG.has(h.act_name) or D.struck or D.mhp <= 0.0: return
	var heavy: bool = h.act_name == "hit3"; var f: float = h.act_t / h.LEN[h.act_name]; var w := [0.44, 0.62] if heavy else [0.32, 0.58]
	if f > w[0] and f < w[1] and gap < 1.14 and h.global_basis.z.dot(to) > (0.1 if heavy else 0.35) and absf(h.lift - m.lift) < 0.75: D.struck = true; hurt_mob(D.hit(D.DMG[h.act_name]), 3.4 if heavy else 1.7); D.stop = 0.075 if heavy else 0.05; D.punch = 1.0 if heavy else 0.6
func hurt_mob(n: int, push: float) -> void:
	D.mhp = maxf(0.0, D.mhp - n); m.flash = 1.0; row += 1; kv = to * push; D.nums.append([m.position + Vector3(0, 0.85 + m.lift, 0) + right() * (0.34 if row % 2 else -0.30), str(n), 0.0, D.YELLOW]); D.sparks.append([m.position + Vector3(0, 0.40 + m.lift, 0) - to * 0.18, 0.0])
	if D.mhp <= 0.0: m.play("die"); kv = to * 3.0; D.over = 0.01; D.want = ""; m.lift = 0.0; _quiet()
	elif not m.act in ["stun", "leap", "sweep", "wind_leap", "wind_sweep"]: m.play("hurt")   # дайрахаар бэлдчихсэн бол цохилтоос болж зогсохгүй: бултах ёстой
func _quiet() -> void: strip.visible = false; ring.visible = false
func open() -> bool: var h: Node3D = D.hero; return not (h.act_name in ["roll", "hop"] and h.act_t < h.LEN[h.act_name] * 0.75 or h.act_name in ["hurt", "down"]) and D.over <= 0.0
func strike(n: int) -> void:
	var h: Node3D = D.hero; n = maxi(2, n - int(D.bag.stat("def"))); D.hp = maxf(0.0, D.hp - n); D.yaw = rad_to_deg(atan2(to.x, to.z)); D.dash = -to * 2.2; h.act("hurt" if D.hp > 0.0 else "down"); D.want = ""; D.struck = true; D.combo = 0; done = true
	D.nums.append([h.position + Vector3(0, 1.15 + h.lift, 0), str(n), 0.0, Color(1, 0.36, 0.26)]); D.sparks.append([h.position + Vector3(0, 0.55 + h.lift, 0) + to * 0.2, 0.0]); D.punch = 0.6; D.stop = 0.05; D.foes.shake(0.5)
	if D.hp <= 0.0: D.over = 0.01; h.lift = 0.0; D.jv = 0.0; _quiet()

# ---- мангас: тойрч алхана, зураас гаргаад үсэрнэ (хажуу тийш бултана), цагираг гаргаад эргэнэ (үсэрнэ эсвэл холдоно)
func _monster(d: float) -> void:
	var a := -to; var W: Dictionary = D.foes.DATA[m.kind]; var v := Vector3.ZERO; var turn := 10.0; var lag: float = sling.slow()
	if lag < 1.0: m.t -= d * (1.0 - lag)
	if state == "fight" and D.over <= 0.0: cool -= d
	match m.act:
		"die": turn = 0.0
		"alert": if m.t > 0.7: m.play("run")
		"stun":
			turn = 0.0; _quiet(); m.lift = maxf(0.0, m.lift - d * 3.0); m.daze -= d
			if m.daze <= 0.0 and D.over <= 0.0: m.play("run"); cool = 0.7; row = 0
		"hurt":
			if m.t > 0.32:
				m.play("run"); cool = minf(cool, 0.5)
				if row >= 3: row = 0; twice = false; kv = to * 5.4; m.play("wind_leap")   # гурав дараалан цохиулбал үсрэн ухраад шууд дайрна
		"wind_leap":
			if m.t < LOCK: aim = a; reach = clampf(gap + 0.55, 1.7, 3.1); strip.visible = true; _strip(m.position, aim, reach)
			else: turn = 0.0
			strip.material_override.set_shader_parameter("f", clampf(m.t / WIND_LEAP, 0.0, 1.0))
			if m.t > WIND_LEAP: m.play("leap"); done = false; strip.visible = false
		"leap":
			turn = 0.0; v = aim * reach / LEAP; m.lift = maxf(0.0, sin(clampf(m.t / LEAP, 0.0, 1.0) * PI) * 0.62)
			if not done and gap < 0.52 and open() and D.hero.lift < m.lift + 0.55: strike(W.dmg[0]); reach *= 0.35
			if m.t > LEAP:
				m.lift = 0.0; row = 0
				if D.mhp < HP * 0.5 and not twice and not done: twice = true; m.play("wind_leap"); m.t = 0.25   # амь нь хагас болбол хоёр дараалан
				else: twice = false; m.play("rest"); D.foes.shake(0.25)
		"wind_sweep":
			ring.visible = true; _disc(m.position, SPIN_R); ring.material_override.set_shader_parameter("f", clampf(m.t / WIND_SWEEP, 0.0, 1.0))
			if m.t > WIND_SWEEP: m.play("sweep"); done = false; ring.visible = false
		"sweep":
			turn = 0.0; v = a * 0.5
			if not done and m.t < 0.34 and gap < SPIN_R - 0.05 and D.hero.lift < 0.24 and open(): strike(W.dmg[1])
			if m.t > 0.42: m.play("rest"); row = 0
		"rest": if m.t > REST: m.play("run"); cool = randf_range(0.5, 1.1); if randf() < 0.5: way = -way
		_:
			if D.over > 0.0:
				if m.act != "idle" and m.t > 0.4: m.play("idle")
			else:
				if m.act != "run": m.play("run")
				v = a * clampf((gap - 1.75) * 1.6, -0.9, 1.35) + a.cross(Vector3.UP) * way * 0.75
				if state == "fight" and cool <= 0.0 and gap < 3.2: twice = false; _quiet(); m.play("wind_sweep" if gap < 1.25 and randf() < 0.6 or gap < 0.8 else "wind_leap")
	mv = mv.move_toward(v, d * 9.0) if m.act != "leap" else v
	kv = kv.move_toward(Vector3.ZERO, d * 9.0); var p: Vector3 = m.position; var q: Vector3 = inside(p + (mv + kv) * d, R - 0.45); m.position = D.field.move(q, F.height(p.x, p.z))
	if m.act == "run" and (m.position - p).length() < 0.3 * mv.length() * d: way = -way   # мод, мананд тулбал нөгөө тийш
	_measure()
	if gap < 0.46 and m.act != "leap" and D.mhp > 0.0 and D.hero.act_name != "roll" and D.hero.lift < 0.45: var e: Vector3 = to * (0.46 - gap) * 0.5; m.position = D.field.move(m.position + e, F.height(m.position.x, m.position.z)); D.hero.position = D.field.move(D.hero.position - e, D.hero.position.y + D.hero.lift)
	m.vel = mv.length() if m.act == "run" else 0.0
	if turn > 0.0: m.rotation.y = lerp_angle(m.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-d * turn))
	elif m.act == "leap": m.rotation.y = atan2(aim.x, aim.z)
	m.step(d)
func _bits(d: float) -> void:   # чулууны хэлтэрхий (foes.daze)
	for w in D.foes.bits.duplicate():
		w.t += d; w.v.y -= 9.6 * d; w.n.position += w.v * d; w.n.rotation += Vector3(7, 4, 5) * d
		if w.t > 1.2 or w.n.position.y < F.height(w.n.position.x, w.n.position.z): D.foes.bits.erase(w); w.n.queue_free()

# ---- газар дээрх улаан тэмдэг, хар манан: газрын хэлбэрийг дагана
func _p(x: float, z: float, h := 0.055) -> Vector3: return Vector3(x, F.height(x, z) + h, z)
func _strip(o: Vector3, a: Vector3, l: float) -> void:
	var q: ImmediateMesh = strip.mesh; var s := a.cross(Vector3.UP) * 0.42; q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14: for j in 4: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var x: float = (i + c[0]) / 14.0; var y: float = (j + c[1]) / 4.0; var p := o + a * l * x + s * (y * 2.0 - 1.0); q.surface_set_uv(Vector2(x, y)); q.surface_add_vertex(_p(p.x, p.z))
	q.surface_end()
func _disc(o: Vector3, r: float) -> void:
	var q: ImmediateMesh = ring.mesh; q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28: for j in 4: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var a: float = (i + c[0]) * TAU / 28; var y: float = (j + c[1]) / 4.0; q.surface_set_uv(Vector2(y, 0)); q.surface_add_vertex(_p(o.x + cos(a) * r * y, o.z + sin(a) * r * y))
	q.surface_end()
func _mist() -> void:
	var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var n := 72
	for i in n + 1: for j in 4: var a := i * TAU / n; var r := R + 0.10 + 0.12 * j; var p := Vector2(mid.x + cos(a) * r, mid.z + sin(a) * r); V.append(Vector3(p.x, F.base(p.x, p.y) - 0.15 + j * 0.62, p.y)); U.append(Vector2(i / float(n), j / 3.0)); if i < n and j < 3: var k := i * 4 + j; I.append_array([k, k + 1, k + 4, k + 1, k + 5, k + 4])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; mist.mesh.clear_surfaces(); mist.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)

# ---- камер: Жангарын ард, мөрөн дээгүүр; мангас руу өөрөө эргэнэ, гэхдээ гэнэт биш
func _plain(x: Transform3D) -> Transform3D: return Transform3D(x.basis * Basis(Vector3.BACK, -PI / 2), x.origin) if D.side else x   # босоо утасны эргэлтийг авна
func _fwd(v: Vector2) -> void: for q in D.field.mats: q.set_shader_parameter("fwd", v)   # field.gd FADE: камер аль зүгээс харж байгаа (мод нэвт харагдах)
func _aim() -> float: return atan2(to.x, to.z) + lerpf(SKEW[0], SKEW[1], smoothstep(0.7, 2.4, gap))
func _want() -> Transform3D:
	var h: Vector3 = look; var a := ahead(); var r := right(); var e: Vector3 = h - a * far + r * SIDE + Vector3(0, HIGH, 0); e.y = maxf(e.y, F.height(e.x, e.z) + 0.45); var p := h + a * clampf(gap * 0.45, 0.35, 1.3) + r * SIDE * 0.8 + Vector3(0, 0.50, 0)
	spot = p; return Transform3D(Basis.looking_at(p - e, Vector3.UP), e)
func _between(k: float) -> Transform3D: var e := was.origin.lerp(goal.origin, k); return Transform3D(Basis.looking_at(spot0.lerp(spot, k) - e, Vector3.UP), e)   # хоёр камерын хооронд: Жангар үргэлж дэлгэцэнд
func _camera(d: float) -> void:
	if state != "out":
		look = look.lerp(D.hero.position + Vector3(0, D.hero.lift * 0.4, 0), 1.0 - exp(-d * 11.0))
		if D.over > 0.0 and D.mhp <= 0.0:
			if D.over > 0.5: cy += angle_difference(cy, D.hero.rotation.y + PI - 0.45) * (1.0 - exp(-d * 2.6)); far = lerpf(far, BACK - 0.5, 1.0 - exp(-d * 2.0))   # ялсны дараа тойроод царайг нь харуулна
		else:
			var g := angle_difference(cy, _aim()); if gap > 0.35: cy += clampf(g * (1.0 - exp(-d * 5.5)), -3.4 * d, 3.4 * d)
			far = lerpf(far, BACK + clampf(gap - 2.2, 0.0, 1.4) * 0.35 - D.punch * 0.22, 1.0 - exp(-d * 8.0))
		goal = _want()
	var k := smoothstep(0.0, 1.0, t / 0.85) if state == "in" else (smoothstep(0.0, 1.0, t / 0.9) if state == "out" else 1.0); var x := goal; var fov := FOV
	if state == "in": x = _between(k); fov = lerpf(was_fov, FOV, k)
	elif state == "out": x = _between(1.0 - k); fov = lerpf(FOV, D.FOV, k)
	x.origin += x.basis.x * sin(clock * 71.0) * D.foes.quake * 0.05 + x.basis.y * sin(clock * 93.0 + 1.0) * D.foes.quake * 0.05
	D.cam.fov = fov; D.cam.transform = Transform3D(x.basis * Basis(Vector3.BACK, PI / 2), x.origin) if D.side else x
	var e: Vector3 = x.origin - D.hero.position; _fwd(Vector2(e.x, e.z).normalized() if Vector2(e.x, e.z).length() > 0.1 else Vector2(0, 1)); D.field.follow(D.hero.position + Vector3(0, 0.5 + D.hero.lift, 0), x.origin); mist.material_override.set_shader_parameter("eye", x.origin)
func _out() -> void:   # хэсэх камер руу буцна
	state = "out"; t = 0.0; D.hero.act_name = ""; D.v = Vector3.ZERO; var f: float = D.cam.fov; D.look = D.hero.position; D.cam.fov = D.FOV; D._camera(1.0); was = _plain(D.cam.transform); spot0 = was.origin - was.basis.z * D.dist; D.cam.fov = f; D.cam.transform = Transform3D(goal.basis * Basis(Vector3.BACK, PI / 2), goal.origin) if D.side else goal

# ---- хуруу, товч
func buttons() -> Dictionary:
	var k: float = D.u()
	var c := func(x: float, y: float) -> Vector2: return Vector2(D.size.x - x * k, D.size.y - y * k)
	var all := {"hit": [c.call(100, 90), 48.0 * k], "dodge": [c.call(208, 62), 38.0 * k], "jump": [c.call(112, 196), 36.0 * k]}
	all["pause"] = [Vector2(D.size.x - 80 * k, 40 * k), 21.0 * k]
	if sling.on: all["sling"] = [c.call(206, 158), 34.0 * k]
	return all
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		var p: Vector2 = D.to_l(ev.position)
		if not ev.pressed:
			D.press.erase(ev.index); D.grab.erase(ev.index)
			if ev.index == D.joy_id: D.joy_id = -1; D.joy = Vector2.ZERO
			return
		if state == "ask":
			var C := cards(); if clock > 0.25: for i in 2: if C[i].grow(6 * D.u()).has_point(p): choose(i == 0); return
			return
		var near := ""; var best := 1.3; var B := buttons()
		for b in B: var r: float = p.distance_to(B[b][0]) / B[b][1]; if r < best: best = r; near = b
		if near != "": D.press[ev.index] = near; do(near); return
		if D.joy_id < 0 and p.x < D.size.x * 0.5: D.joy_id = ev.index; D.joy_at = p; D.joy = Vector2.ZERO
	elif ev is InputEventScreenDrag and ev.index == D.joy_id:
		var r: float = 56.0 * D.u(); var o: Vector2 = D.to_l(ev.position) - D.joy_at; D.joy = (o / r).limit_length(1.0)
		if o.length() > r * 1.35: D.joy_at += o.normalized() * (o.length() - r * 1.35)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if state == "ask":
			if ev.keycode in [KEY_1, KEY_J]: choose(true)
			elif ev.keycode in [KEY_2, KEY_K]: choose(false)
			return
		match ev.keycode:
			KEY_J: do("hit")
			KEY_K, KEY_SHIFT: do("dodge")
			KEY_SPACE: do("jump")
			KEY_U: do("sling")
			KEY_P, KEY_ESCAPE: do("pause")

# ---- дэлгэц
func mark() -> void:   # хэсэх үед: туршилтын мангасыг таниулна
	if D.trans >= 0.0 or not mine.on or not mine.visible or D.cam.is_position_behind(mine.position) or mine.position.distance_to(D.hero.position) > 9.0: return
	D._text("Шинэ тулаан", D.at(mine.position + Vector3(0, 1.12, 0)), 15, D.YELLOW)
func _card(ui: Control, r: Rect2, name_: String, sub: String, back: bool) -> void:
	var k: float = D.u(); D.munkh._box(ui, r, Color(0.09, 0.12, 0.18, 0.96), D.YELLOW, 3.0, 16.0); var c := Vector2(r.get_center().x, r.position.y + 62 * k); var g := Rect2(c - Vector2(78, 44) * k, Vector2(156, 88) * k); ui.draw_rect(g, Color(0.20, 0.32, 0.36)); ui.draw_rect(Rect2(g.position + Vector2(0, 50 * k), Vector2(g.size.x, 38 * k)), Color(0.24, 0.36, 0.15))
	var man := func(p: Vector2, z: float, blue: bool) -> void: ui.draw_circle(p - Vector2(0, 26 * z) * k, 8 * z * k, Color(0.10, 0.06, 0.06) if blue else Color(0.50, 0.68, 0.20)); ui.draw_colored_polygon(PackedVector2Array([p + Vector2(-7, -19) * z * k, p + Vector2(7, -19) * z * k, p + Vector2(11, 6) * z * k, p + Vector2(-11, 6) * z * k]), Color(0.16, 0.36, 0.74) if blue else Color(0.32, 0.46, 0.14))
	if back: ui.draw_colored_polygon(PackedVector2Array([c + Vector2(-26, 44) * k, c + Vector2(26, 44) * k, c + Vector2(12, 8) * k, c + Vector2(2, 8) * k]), Color(0.52, 0.40, 0.22)); man.call(c + Vector2(12, 10) * k, 0.8, false); man.call(c + Vector2(-14, 34) * k, 1.55, true)
	else: ui.draw_rect(Rect2(c + Vector2(-78, 22) * k, Vector2(156, 12) * k), Color(0.52, 0.40, 0.22)); man.call(c + Vector2(-34, 22) * k, 1.1, true); man.call(c + Vector2(34, 22) * k, 1.0, false)
	D._text(name_, Vector2(c.x, r.end.y - 42 * k), 20, D.YELLOW); D._text(sub, Vector2(c.x, r.end.y - 18 * k), 14)
func draw(ui: Control) -> void:
	_paint(ui); if D.menu.on: D.menu.draw(ui)
func _paint(ui: Control) -> void:
	var k: float = D.u()
	if state == "ask":
		ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0.02, 0.02, 0.05, 0.55 * minf(1.0, clock / 0.2))); D._text("Энэ мангастай хаанаас харж тулалдах вэ?", Vector2(D.size.x / 2, cards()[0].position.y - 32 * k), 22)
		_card(ui, cards()[0], "Араас", "шинэ 3D тулаан" + (", үзсэн" if used.has("back") else ""), true); _card(ui, cards()[1], "Хажуугаас", "хуучин тулаан" + (", үзсэн" if used.has("side") else ""), false); return
	if state in ["in", "out"] or D.trans >= 0.25 and D.trans < 0.75: return
	for s in D.sparks:
		if D.cam.is_position_behind(s[0]): continue
		var p: Vector2 = D.at(s[0]); var f: float = s[1] / 0.22; var r := 52.0 * k * (0.5 + f); for i in 8: var a := Vector2.from_angle(i * TAU / 8 + 0.3) * r * (1.0 if i % 2 == 0 else 0.62); ui.draw_line(p + a * (0.25 + 0.6 * f), p + a, Color(1, 0.97, 0.8, 1.0 - f), 5 * k * (1.0 - f) + 1.0, true)
	var W: Dictionary = D.foes.DATA[m.kind]; var hint: String = HINT.get(m.act, "")
	if D.mhp > 0.0:
		var w: Vector3 = m.position + Vector3(0, W.tall + 0.08 + m.lift * 0.6, 0); var seen: bool = not D.cam.is_position_behind(w); var p: Vector2 = D.at(w) if seen else Vector2.INF
		if seen and Rect2(Vector2.ZERO, D.size).grow(-20 * k).has_point(p):
			p.y = maxf(p.y, 58 * k); D._gauge(Rect2(p - Vector2(36 * k, 6 * k), Vector2(72 * k, 8 * k)), D.mhp / HP, Color(0.86, 0.30, 0.22))
			if D.over <= 0.0 and hint != "": D._text(hint, p - Vector2(0, (36 if m.act == "stun" else 24) * k), 22, Color(0.70, 0.95, 0.50) if hint.ends_with("цохь!") else Color(1, 0.55, 0.3))
			elif D.nums.is_empty(): D._text(W.name, p - Vector2(0, 18 * k), 13)
		else:   # мангас дэлгэцнээс гарвал захад нь сум
			var x: float = right().dot(to); var q := Vector2(D.size.x - 40 * k if x > 0.0 else 40 * k, D.size.y * 0.42); var s := signf(x) if x != 0.0 else 1.0; ui.draw_colored_polygon(PackedVector2Array([q + Vector2(16 * s, 0) * k, q + Vector2(-10 * s, -16) * k, q + Vector2(-10 * s, 16) * k]), Color(1, 0.42, 0.25))
	sling.draw_stars(ui)
	for n in D.nums: if not D.cam.is_position_behind(n[0]): D._text(n[1], D.at(n[0]) - Vector2(0, 46 * k * n[2]), 28, Color(n[3], 1.0 - smoothstep(0.55, 0.9, n[2])))
	if D.over > 0.5 and D.trans < 0.45: D._text("Яллаа!" if D.mhp <= 0.0 else "Ялагдлаа", Vector2(D.size.x / 2, 92 * k), 40, D.YELLOW if D.mhp <= 0.0 else Color(0.85, 0.80, 0.95))
	var c: Vector2 = D.joy_at if D.joy_id >= 0 else Vector2(122 * k, D.size.y - 96 * k); ui.draw_circle(c, 58 * k, Color(0.07, 0.10, 0.12, 0.34)); ui.draw_arc(c, 58 * k, 0, TAU, 56, Color(D.YELLOW, 0.75), 2.5 * k, true); var o: Vector2 = c + D.joy * 50 * k; ui.draw_circle(o, 25 * k, Color(D.YELLOW, 0.95)); ui.draw_arc(o, 25 * k, 0, TAU, 40, Color(0.35, 0.20, 0.08), 2.5 * k, true)
	var B := buttons()
	for b in B:
		var p: Vector2 = B[b][0]; var r: float = B[b][1]; ui.draw_circle(p, r, {"hit": Color(0.76, 0.20, 0.13, 0.95), "dodge": Color(0.15, 0.30, 0.66, 0.95), "jump": Color(0.16, 0.45, 0.24, 0.95), "sling": Color(0.68, 0.36, 0.10, 0.95), "pause": Color(0.13, 0.16, 0.22, 0.88)}[b]); if D.press.values().has(b): ui.draw_circle(p, r, Color(1, 1, 1, 0.25))
		ui.draw_arc(p, r, 0, TAU, 56, D.YELLOW, 3 * k, true); D._text(D.NAME[b], p - Vector2(0, 5 * k if b == "sling" else 0.0), 18 if b == "hit" else 14); if b == "sling": sling.draw_button(ui, p, r)
		elif b == "pause": D.menu.draw_button(ui, p)
	var w2 := 190 * k; var q2 := Vector2(D.size.x / 2 - w2 / 2 + 12 * k, D.size.y - 34 * k); D._gauge(Rect2(q2, Vector2(w2, 12 * k)), D.hp / D.bag.stat("hp"), Color(0.36, 0.72, 0.30) if D.hp > 30 else Color(0.90, 0.55, 0.18)); D._text("Жангар  %d" % roundi(D.hp), q2 + Vector2(w2 / 2 + 6 * k, -11 * k), 13)
	var f2 := q2 + Vector2(-20 * k, -2 * k); ui.draw_circle(f2, 27 * k, Color(0.16, 0.30, 0.52)); ui.draw_texture_rect_region(F.Tex.get_tex(), Rect2(f2 - Vector2(25, 26) * k, Vector2(50, 50) * k), F.Tex.FACE); ui.draw_arc(f2, 27 * k, 0, TAU, 48, D.YELLOW, 3 * k, true)
	if D.menu.o.tools: D._text("%d FPS" % roundi(D.fps), Vector2(D.size.x * 0.5, 14 * k), 13)
