# Жангарын араас харсан 3D тулаан: бүх жижиг мангас, хоёр босс (B: Урт цагаан мангас boss3.gd, Ойн аварга boss4.gd). D = demo.gd
# Тулаан ойд, байсан газраа: камер буун мангас руу өөрөө эргэнэ, хар манан тойрч талбай болно. Мөнхийн чавх sling3.gd.
# Мангас бүрийн ухаан _navch, _yast, _ervee, _mogoi-д; поз, загвар нь foe_*.gd-ийнх хэвээр.
extends Node3D
const F := preload("res://field.gd")
const J := preload("res://d3/jangar3d.gd")
const Sling3 := preload("res://sling3.gd")
# **Тоонууд түр.** Хор нь хуучин тулааныхтай ижил (foes.gd DATA.navch dmg)
const R0 := 4.7                      # манан цагиргийн радиус
const Haar := preload("res://haar.gd")
const Boss3 := preload("res://boss3.gd")
var R := R0; var tall := 3.2; var half := 0.42      # манангийн өндөр; улаан зурвасын хагас өргөн
const Boss4 := preload("res://boss4.gd")
var B: Node3D; var B3: Node3D; var B4: Node3D   # энэ тулааны босс: B3 Урт цагаан мангас, B4 Ойн аварга
var drift := Vector3.ZERO; var blind := 0.0; var counter := 0.0; var haste_ := 0.0; var dodged := 9.0; var rl := 0.0; var fv := 44.0   # архиралт түлхэх, мангас нуугдсан, төгс бултсаны дараах хүчтэй цохилт, удаашрал
const TOUGH := 1.5                   # амь foes.gd DATA-гаас ингэж их: гурав орчим удаа ойртож цохиход ялна
const WIND_LEAP := 0.85              # үсрэхийн өмнөх анхааруулга; LOCK-оос хойш чиглэлээ солихгүй
const LOCK := 0.55
const WIND_SWEEP := 0.75             # эргэж шүүрэхийн өмнөх анхааруулга
const LEAP := 0.46                   # агаарт байх хугацаа
const SPIN_R := 1.25                 # шүүрэлт хүрэх радиус
const REST := 1.15                   # цохиулах зай
const FOV := 44.0
const BACK := 2.75                   # камер Жангарын ард хэр хол
const HIGH := 1.60
const SIDE := 0.42                   # мөрөн дээгүүр
const YELLOW_ := Color(1.0, 0.85, 0.47)
const SKEW := [0.64, 0.20]           # камер ингэж (радиан) хажуу тийш: ойр, хол үед. Жангар мангасыг халхлахгүй
const HINT := {"wind_leap": "Бултах!", "wind_sweep": "Үсэр!", "wind_roll": "Бултах!", "wind_spit": "Бултах!", "wind_dive": "Бултах!", "wind_pop": "Бултах!", "wind_bite": "Бултах!", "wind_rise": "Холдо!", "wind_slam": "Бултах!", "wind_web": "Бултах!", "wind_gust": "Холдо!", "wind_hop": "Холдо!", "wind_tongue": "Бултах!", "wind_puff": "Үсэр!", "wind_low": "Үсэр!", "wind_high": "Суу!", "wind_jump": "Холдо!", "wind_stomp": "Үсэр!", "stagger": "Одоо цохь!", "stuck": "Одоо цохь!", "rest": "Одоо цохь!", "dizzy": "Одоо цохь!", "stun": "Одоо цохь!"}
var D: Node
var on := false
var state := ""                      # in, fight, out
var pick := "back"                   # "side": хуучин хажуугаас харсан тулаан (хуучин шалгалтууд ашиглана)
var first := false                   # түрүүлж цохисон
var sneak := false; var caught := false   # араас нь чимээгүй цохисон (эхний цохилт хүчтэй); нуруугаараа баригдсан (мангас түрүүлнэ)
var full := 1.0                      # мангасын бүтэн амь
var shots: Array = []                # эрвээхэйн бөмбөлөг: {n, p, v, t}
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
var strip := MeshInstance3D.new(); var ring := MeshInstance3D.new(); var mist := Haar.new(); var up := 0.0
var pal: Node3D; var pal_hp := 0.0; var pal_full := 1.0; var pal_t := 0.0; var pal_v := Vector3.ZERO; var pal_hit := false; var flank := 1.0   # хосолсон тулаан: хамт байгаа хоёр дахь мангас. Ээлжилж дайрна (_swap), хоёуланг нь цохиж болно
var plan := {}; var dead: Array = []     # ehlel.gd plan(): дараалж орох мангасууд, хүч; ялагдаад унаж буй нь
var prey_: Node3D = null              # энэ дайралт Жангар руу биш, хүн рүү (ard.gd): цохивол тасарна
var turn := 0.0; var walk := Vector3.ZERO; var land_ := 0; var puff := 0.0; var old_ := ""; var stuck := false   # мангасын эргэх хурд, явах зүг, мод мананд тулсан эсэх

func _ready() -> void:
	sling = Sling3.new(); sling.D = D; sling.f3 = self; add_child(sling)
	for w in [[strip, "vec2 q = abs(UV - .5) * 2.; float e = max(q.x, q.y); float a = .18 + .34 * step(UV.x, f) + .45 * smoothstep(.90, .95, e);"], [ring, "float e = UV.x; float a = .14 + .32 * step(e, f) + .5 * smoothstep(.90, .94, e); a *= 1. - smoothstep(.985, 1., e);"]]:
		w[0].mesh = ImmediateMesh.new(); w[0].visible = false; w[0].custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); w[0].material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform float f = 0.; uniform vec3 col = vec3(.95, .10, .05); void fragment(){ %s ALBEDO = col; ALPHA = a; }" % w[1]); add_child(w[0])
	mist.D = D; add_child(mist); B3 = Boss3.new(); B4 = Boss4.new(); for b in [B3, B4]: b.D = D; b.f = self; add_child(b)
	B = B3
	_disc(Vector3(0, -40, 0), 0.1); _strip(Vector3(0, -40, 0), Vector3.FORWARD, 0.1)   # шэйдэрийг эхэнд бэлдэнэ

# ---- foes.gd roam(): мангаст хүрлээ. Босс хуучин тулаанаараа
func touch(f: Node3D, hit_first: bool) -> void:
	if pick == "side" and not f.big: D.shift(D._enter.bind(hit_first)); return
	if D.garalt.due(f, hit_first): D.garalt.open(f, hit_first); return   # шинэ төрөл: эхлээд гарч ирэх үзэгдэл
	m = f; first = hit_first; clock = 0.0; _begin()

# ---- эхлэл, төгсгөл
func _begin() -> void:
	var h: Node3D = D.hero; if not D.spot.is_empty(): D._let_go(0.0)
	on = true; state = "in"; t = 0.0; home = h.position; home_yaw = D.yaw; D.fell = m.position; D.hp = D.bag.stat("hp"); D.ate = false; plan = D.ehlel.plan(m); dead.clear(); full = _full(); D.mhp = full; D.over = 0.0; D.low = false; D.combo = 0; D.nums.clear(); D.press.clear(); D.grab.clear(); D.struck = true
	B = B4 if m.kind == "avarga" else B3; R = (R0 if not plan.get("ally", false) else D.ard.ROOM) if not m.big else B.R; tall = 3.2 if not m.big else B.TALL; half = 0.42; drift = Vector3.ZERO; blind = 0.0; counter = 0.0; haste_ = 0.0; dodged = 9.0; mist.mad = 0.0
	if m.big: mid = B.MID
	elif plan.get("ally", false): mid = Vector3(D.ard.PIT.x, 0, D.ard.PIT.y)
	else: _center()
	_mist(); D.field.crisp = D.gfx.crisp(true); up = 0.0; mist.visible = true; mv = Vector3.ZERO; cool = 1.2; row = 0; twice = false; way = 1.0 if randf() < 0.5 else -1.0; m.lift = 0.0; m.run = Vector3.ZERO; m.play("alert")
	if m.big: B.begin(first)
	_measure(); cy = _aim(); look = h.position; far = BACK; was = _plain(D.cam.global_transform); was_fov = D.cam.fov; spot0 = was.origin - was.basis.z * D.dist
	for f in D.foes.all: if f != m and not f.dig: f.visible = false
	D.foes.clear(); m.mind = ""; m.sus = 0.0; _pair(); if m.high() > 0.0: m.spat = 0
	sling.begin(); D.zaa.begin(plan); prey_ = null; D.ard.fight_in(plan); D.ui.queue_redraw()
	if first:
		var n: int = D.hit(10) if not sneak or m.big else maxi(D.hit(24), roundi(full * .25)); if sneak and not m.big: n = roundi(n / maxf(m.soft(), .1))   # нуруу нь хамгаалалтгүй
		hurt_mob(n, 1.0); m.play("alert" if not m.big else "flinch")
		if sneak and not m.big and D.mhp > 0.0: m.play("knock"); m.toss(3.0); D.nums.append([h.position + Vector3(0, 1.5, 0), "Чимээгүй цохилт!", 0.0, YELLOW_, 30]); D.foes.shake(.5)
	elif caught and not m.big: cool = .12; m.play("run"); D.nums.append([h.position + Vector3(0, 1.5, 0), "Гэнэт!", 0.0, Color(1, .36, .26), 30])
	sneak = false; caught = false
	if m.kind == "ervee": m.play("rise")
	elif m.kind == "heree": m.play("up")
	elif m.kind == "suuder": m.play("run")
	mire = 0.0; kv = Vector3.ZERO if m.big else to * (5.6 if m.high() > 0.0 else 4.6)   # хоёр талдаа ухарч зай авна
func _full() -> float: return roundf(D.foes.DATA[m.kind].hp * (TOUGH if not m.big else 1.5) * (1.0 if plan.is_empty() else float(plan.hp[plan.i])))
func more() -> bool: return pal != null or D.ard.hos.left() > 0 or not plan.is_empty() and not plan.rest.is_empty()   # ялсан ч дараагийн мангас хүлээж байна
func _pair() -> void:   # хосолсон тулааны эхэнд
	pal = null; if not plan.get("pair", false) or plan.rest.is_empty(): return
	pal = plan.rest.pop_front(); pal_full = roundf(D.foes.DATA[pal.kind].hp * TOUGH * float(plan.hp[1])); pal_hp = pal_full; pal_t = 0.0; pal_v = Vector3.ZERO; pal_hit = false; flank = way if not plan.get("ally", false) else -1.0; pal.on = true; pal.visible = true; pal.fade(0.0); pal.dig = false; pal.lift = 0.0; if not plan.get("ally", false): pal.position = D.field.solve(inside(m.position - to.cross(Vector3.UP) * flank * 1.5, R - 0.8)); pal.rotation.y = atan2(-to.x, -to.z); pal.play("alert")
func _swap() -> void:   # ээлж солигдоно: нөгөө нь дайрна
	var o := m; m = pal; pal = o; D.mob = m; var a: float = D.mhp; D.mhp = pal_hp; pal_hp = a; a = full; full = pal_full; pal_full = a; pal_v = mv; mv = Vector3.ZERO; kv = Vector3.ZERO; row = 0; twice = false; done = false; prey_ = null; cool = 0.35; pal_t = 0.0; land_ = m.landed; flank = -flank if not plan.get("ally", false) else flank; _quiet(); pal.play("run"); _measure(); old_ = m.act
func _pal(d: float) -> void:
	if pal == null: return
	pal_t += d; var h: Vector3 = D.hero.position; pal.lift = move_toward(pal.lift, pal.high(), d * 1.5) if pal.act != "knock" else pal.lift; var w := Vector3.ZERO; var g: Vector3 = (h - pal.position) * Vector3(1, 0, 1)
	match pal.act:
		"knock": if pal.down > 0.95: pal.play("run")
		"hurt", "tuck", "fall": if pal.t > 0.45: pal.play("run")
		_:
			if D.over <= 0.0:
				if pal.act != "run" and pal.t > 0.5: pal.play("run")
				var p := inside(h + to.rotated(Vector3.UP, 1.05 * flank) * 2.2, R - 0.6); w = ((p - pal.position) * Vector3(1, 0, 1)).limit_length(1.0) * 1.7
	pal_v = pal_v.move_toward(w, d * 7.0); pal.position = D.field.move(inside(pal.position + pal_v * d, R - 0.45), F.height(pal.position.x, pal.position.z)); var e: Vector3 = (pal.position - m.position) * Vector3(1, 0, 1); if e.length() < 0.75: pal.position = D.field.move(pal.position + e.normalized() * (0.75 - e.length()), pal.position.y)
	pal.vel = pal_v.length() if pal.act == "run" else 0.0; if g.length() > 0.05 and pal.act != "knock": pal.rotation.y = lerp_angle(pal.rotation.y, atan2(g.x, g.z), 1.0 - exp(-d * 8.0))
	pal.step(d); if state == "fight" and D.over <= 0.0 and pal.act == "run" and pal.t > 0.3 and (m.act == "run" and pal_t > 1.6 or m.act == "hurt" and row >= 3 and pal_t > 2.2): _swap()
func pal_gap() -> float: return Vector2(pal.position.x - D.hero.position.x, pal.position.z - D.hero.position.z).length() if pal else 99.0
func hit_pal(n: int, hard: int, side_: float) -> void:
	n = maxi(1, roundi(n * pal.soft())); pal_hp = maxf(0.0, pal_hp - n); pal.flash = 1.0; pal.struck(hard, side_); D.nums.append([pal.position + Vector3(0, 0.85 + pal.lift, 0), str(n), 0.0, D.YELLOW, [28, 31, 42][hard]]); var g: Vector3 = (pal.position - D.hero.position) * Vector3(1, 0, 1); g = g.normalized(); D.sparks.append([pal.position + Vector3(0, 0.4 + pal.lift, 0) - g * 0.18, 0.0, hard, Vector2(side_, 0.6)]); D.fx.burst(pal.position + Vector3(0, 0.4, 0), g, pal.kind, [5, 7, 12][hard], 1.6)
	if pal_hp <= 0.0: pal.play("die"); pal.toss(2.6); dead.append(pal); pal = null; D.duu.play("last", .7); return
	if hard == 2 and pal.downs(): pal.play("knock"); pal.toss(3.0)
	elif pal.act == "run": pal.hurt(n)
	pal_v = g * (2.0 + hard)
func _next() -> void:   # дараагийн мангас: цагиргийн захаас (хонгил ухаж байсан бол тэндээсээ) үсэрч орж ирнэ
	if pal: dead.append(m); D.over = 0.0; D.struck = true; D.combo = 0; m = pal; pal = null; D.mob = m; D.mhp = pal_hp; full = pal_full; row = 0; twice = false; cool = 0.8; old_ = ""; land_ = m.landed; mv = pal_v; kv = Vector3.ZERO; m.play("run"); _quiet(); _measure(); return
	if D.ard.hos.pass_on(): D.over = 0.0; D.struck = true; D.combo = 0; row = 0; twice = false; old_ = m.act; mv = Vector3.ZERO; prey_ = null; sling.mood_t = 0.0; _quiet(); _measure(); return
	dead.append(m); var was_: Node3D = m; m = plan.rest.pop_front(); plan.i += 1; D.mob = m; full = _full(); D.mhp = full; D.over = 0.0; D.struck = true; D.combo = 0; row = 0; twice = false; cool = 1.3; old_ = ""; land_ = 0; mv = Vector3.ZERO; kv = Vector3.ZERO; m.on = true; m.visible = true; sling.mood_t = 0.0; _quiet()
	if not m.dig: var o: Vector3 = was_.position - D.hero.position; o.y = 0.0; o = o.normalized() if o.length() > 0.05 else ahead(); var p := Vector3(mid.x, 0, mid.z) + o * (R - 0.7); m.position = D.field.solve(p); D.fx.dust(m.position, 9, 1.4, 6)
	m.dig = false; m.lift = 0.0; m.play("alert"); D.nums.append([m.position + Vector3(0, 1.0, 0), "!", 0.0, Color(1, 0.35, 0.2)]); D.foes.shake(0.4); _measure(); D.zaa.wave(plan)
func _center() -> void:   # ойролцоох хамгийн задгай газар: мод, чулуу цөөн, ирмэг, хаднаас хол, хоёулаа дотор нь
	var a := Vector2(D.hero.position.x, D.hero.position.z); var b := Vector2(m.position.x, m.position.z); var best := INF
	for i in range(-6, 7):
		for j in range(-6, 7):
			var c := (a + b) / 2 + Vector2(i, j) * 0.6; if c.distance_to(a) > R - 0.9 or c.distance_to(b) > R - 0.9: continue
			var s := c.distance_to((a + b) / 2) * 0.25 + maxf(0.0, F.edge(c) + R) * 3.0 + maxf(0.0, R - F.rim(c.x, c.y)) * 3.0 + absf(F.base(c.x, c.y) - F.base(a.x, a.y))
			for q in D.field.solid: var r: float = c.distance_to(q[0]); if r < R: s += (1.6 - 1.2 * r / R) * (1.0 if q[2] > 1.0 else 0.5)
			if s < best: best = s; mid = Vector3(c.x, 0, c.y)
func _end() -> void:   # ялагдвал манангийн ард, ялбал камер дээш гарсны дараа
	var won: bool = D.mhp <= 0.0; var h: Node3D = D.hero; on = false; state = ""; D.cam.fov = D.FOV; _fwd(Vector2(0, 1)); mist.show_(0.0, Vector3.ZERO); strip.visible = false; ring.visible = false; sling.finish(); if m.big: B.end()
	D.unbind()
	_drop_shots(); mire = 0.0; _mire(0.0); D.field.crisp = D.gfx.crisp(false)
	if not won: h.position = home; D.yaw = home_yaw; h.rotation_degrees.y = home_yaw; h.spr.clear()
	h.act_name = ""; h.lift = 0.0; D.v = Vector3.ZERO; D.jv = 0.0; D.over = 0.0; D.want = ""; D.nums.clear(); D.peace = 3.5; D.calm = minf(D.calm, 5.0); D.look = h.position; D.foes.finish(won); D.zaa.ended(plan); D.ehlel.finish(won); var was_ := plan; plan = {}; dead.clear(); pal = null; D._camera(1.0)
	if won:
		D.quest.won[m.kind] = true
		if m.kind == "avarga": D.saga.begin("heal"); return
		if D.mob.kind != "suuder": D.bag.drop(D.fell, m.big)
	D.ard.fight_out(was_, won); if D.mob.kind == "suuder": D.nuuts.after(won)
	D.ui.queue_redraw()

# ---- кадр бүр (demo.gd _process)
func act(d: float) -> void:
	rl = d; if B.on: d *= B.tempo
	if haste_ > 0.0: haste_ -= rl; d *= lerpf(1.0, 0.30, smoothstep(0.0, 0.18, haste_))
	D.pace *= d / maxf(rl, 0.0001); counter = maxf(0.0, counter - rl); dodged += rl; clock += d; D.ui.queue_redraw()
	D._shift(rl); if not on: return
	t += d; D.punch = maxf(0.0, D.punch - d * 4.0); D.stop -= rl; D.foes.quake = maxf(0.0, D.foes.quake - rl * 2.4); D.foes.call[1] += rl
	for n in D.nums: n[2] += d
	D.nums = D.nums.filter(func(n): return n[2] < 0.9)
	for s in D.sparks: s[1] += d
	D.sparks = D.sparks.filter(func(s): return s[1] < 0.22)
	up = move_toward(up, 0.0 if state == "out" else 1.0, d * 1.3)
	if state == "in" and t > 0.8: state = "fight"
	if D.stop <= 0.0:
		D.calm += d; _measure(); _walk(d); _measure(); _strikes(); _monster(d); if B.on: B.fly_step(d, rl); B.waves_step(d); B.marks_step(d); D.flee.fume(d)
		_mire(d); sling.step(d); D.ard.fight_step(d, plan); _bits(d); _shots(d); D.zaa.fight(d)
		for f in dead: if f.visible: f.step(d); if f.t > 1.6: f.visible = false
		_pal(d)
		if not plan.is_empty() and not plan.rest.is_empty() and plan.rest[0].dig: plan.rest[0].step(d)
	if D.over > 0.0 and state == "fight":
		D.over += d; var h: Node3D = D.hero; var won: bool = D.mhp <= 0.0
		if won and more():
			if D.over > 0.8: _next()
		elif won and not B.on and D.over > 0.75 and h.lift < 0.02 and not h.busy() and h.act_name != "win": h.act("win")
		if B.on and won: B.over(d, rl); if not on: return
		if won and B.on:
			if B == B3 and D.over > 2.1 and B.orbit > 2.4 and not B.done and D.flee.start(): return
		elif won and D.over > 2.7 and not more(): _out()
		elif not won and D.over > 2.5 and D.trans < 0.0: D.shift(_end)
	if D.stop > 0.0: m.shiver(sin(D.stop * 190.0) * [0.022, 0.032, 0.050][m.force])
	_camera(d); D._trail(d if D.stop <= 0.0 else 0.0)
	if state == "out" and t > 0.95: _end()
func _measure() -> void: var g: Vector3 = m.position - D.hero.position; g.y = 0.0; gap = g.length(); if gap > 0.02: to = g / gap
func inside(p: Vector3, r: float) -> Vector3:
	if D.ard.hos.on and p.z < D.ard.PIT.y - 2.1: p.z = D.ard.PIT.y - 2.1   # хойд булан хадны цаана орж далдлагдана
	var q := Vector3(p.x - mid.x, 0, p.z - mid.z); return p if q.length() <= r else Vector3(mid.x, p.y, mid.z) + q.normalized() * r

# ---- Жангар: гарын удирдлага камертай хамт эргэнэ
func ahead() -> Vector3: return Vector3(sin(cy), 0, cos(cy))
func right() -> Vector3: return ahead().cross(Vector3.UP)
func stick() -> Vector3: var s: Vector2 = D.stick() if D.over <= 0.0 and state == "fight" and D.foes.bound <= 0 else Vector2.ZERO; return right() * s.x - ahead() * s.y
func do(b: String) -> void:
	if b == "pause":
		if D.trans < 0.0 and state in ["in", "fight"]: D.menu.open()
		return
	if D.over > 0.0 or state != "fight" or b == "wind" or not D.zaa.allow(b): return
	if b == "whistle": sling.whistle(); return
	if D.foes.bound > 0 and b != "sling":   # үндэст баригдсан: аль ч товчийг олон дарж тасална
		D.foes.bound -= 1; D.punch = 0.35; D.duu.play("chop", .5, 1.3); D.hero.rotation_degrees.y += 16.0 * (1 if D.foes.bound % 2 else -1); D.sparks.append([D.hero.position + Vector3(0, 0.5, 0), 0.08]); if D.foes.bound <= 0: D.unbind()
		return
	if B.on and B.flying():
		if b == "dodge": B.fly_dodge()
		return
	if b == "duck":
		if B.on and D.hero.lift < 0.02 and not D.hero.busy(): B.duck = 0.85
		return
	if B.on: B.duck = 0.0
	if mire > 0.0 and b in ["dodge", "jump"]: mire = maxf(0.0, mire - MIRE_CUT); D.duu.play("chop", 0.5, 1.3); D.punch = 0.3; if mire > 0.0: return   # торноос тасарна
	D.zaa.pressed(b); var h: Node3D = D.hero
	if b == "sling": sling.shoot(); return
	if b == "borts": D.eat(); return
	if h.busy() and h.act_t < h.LEN[h.act_name] * D.free_at(): D.want = b; return
	if b == "power": D.want = ""; D.power.use(); return   # power.gd: мангас руу өөрөө эргэнэ
	D.want = ""; var s := stick(); var go := s.length() > 0.2
	match b:
		"jump":
			if h.lift > 0.02: return
			D.jv = D.JUMP; h.lift = 0.021
			if go: D.yaw = rad_to_deg(atan2(s.x, s.z)); D.jv = D.FLIP; h.act("flip"); D.dash = D.ahead() * clampf(D.v.length() * 1.05, 1.25, 2.4)
			elif h.act_name != "sheath": h.act_name = ""
		"hit":   # мангас ойр бол өөрөө түүн рүү эргэж, дутуу зайгаа алхаж нөхнө
			var body: float = 0.72 if not m.big else B.STEP; var near: bool = gap < (2.4 if not m.big else 3.0) and D.mhp > 0.0 and blind <= 0.0 and not B.hidden; var o_: Node3D = D.ard.hos.near(h.position)
			if pal and pal_gap() < 1.7 and pal_gap() < gap - 0.15: near = false; body = 9.0; var q: Vector3 = pal.position - h.position; D.yaw = rad_to_deg(atan2(q.x, q.z))   # ойр байгаа руу нь
			elif o_ and ((o_.position - h.position) * Vector3(1, 0, 1)).length() < gap - 0.15: near = false; body = 9.0; var q: Vector3 = o_.position - h.position; D.yaw = rad_to_deg(atan2(q.x, q.z))   # Хонгорынх нь илүү ойр
			elif near: D.yaw = rad_to_deg(atan2(to.x, to.z))
			elif go: D.yaw = rad_to_deg(atan2(s.x, s.z))
			D.struck = false; h.act(D.next_hit()); var S: Dictionary = D.STRIKE[h.act_name]; var g: Array = S.go
			D.dash = D.ahead() * (clampf((gap - body) / ((g[2] + g[3] - g[0] - g[1]) * 0.5 * h.LEN[h.act_name]), 0.2, 4.8) if near else S.dash); D.calm = 0.0   # яг тулж очих хурд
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
			_: k = D.surge(f)
		v = D.dash * k
	else:
		var tv := Vector3.ZERO; var a := minf(s.length(), 1.0)
		if a > 0.12: tv = s.normalized() * D.bag.stat("spd") / 10.0 * (lerpf(0.45, J.WALK, smoothstep(0.12, 0.45, a)) if a < 0.6 else lerpf(J.WALK, J.RUN, smoothstep(0.6, 0.92, a)))
		v = v.move_toward(tv, d * (11.0 * D.pad.quick() if tv != Vector3.ZERO else 13.0) * (1.0 if h.lift < 0.02 else 0.35))
	if mire > 0.0: v *= 0.34 if not lock else 0.6
	if B.on: B.duck = maxf(0.0, B.duck - rl) if not "duck" in D.press.values() or lock else maxf(B.duck, 0.1); v *= 0.45 if B.duck > 0.0 and not lock else 1.0
	D.v = v
	if D.want != "" and (not lock or h.act_t >= h.LEN[h.act_name] * D.free_at()): do(D.want); v = D.v
	lock = h.busy() and h.act_name != "sheath"
	if not lock and v.length() > 0.05: D.yaw = rad_to_deg(lerp_angle(deg_to_rad(D.yaw), atan2(v.x, v.z), 1.0 - exp(-d * 13.0)))
	elif not lock and D.mhp > 0.0: D.yaw = rad_to_deg(atan2(to.x, to.z)) if not B.on or not B.hidden else D.yaw
	if drift.length() > 0.05: v += drift; drift = drift.move_toward(Vector3.ZERO, d * 9.0)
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
	h.duck = move_toward(h.duck, 1.0 if B.on and B.duck > 0.0 and not lock else 0.0, rl * 8.0); var fw: float = v.dot(h.global_basis.z); h.vel = fw if h.act_name == "flip" else fw * 0.6 if lock else clampf(real.length(), minf(v.length(), 0.35), v.length()); h.step(d)
func _strikes() -> void:   # сэлмийн цохилт онох
	var h: Node3D = D.hero; _pal_strikes(h); D.ard.hos.cut(h); if not h.busy() or not D.DMG.has(h.act_name) or D.struck or D.mhp <= 0.0 or m.act == "up" or m.act == "rise" and m.kind == "ervee": return   # дэгдэж холдож буй эрвээхэйд хүрэхгүй
	var S: Dictionary = D.STRIKE[h.act_name]; var f: float = h.act_t / h.LEN[h.act_name]; var w: Array = S.at
	if f > w[0] and f < w[1] and gap < (1.14 if not m.big else B.REACH) + S.far and not (B.on and B.hidden) and h.global_basis.z.dot(to) > (0.1 if S.force > 0 else 0.35) and m.reached(h.lift):
		D.struck = true; D.stop = S.stop; D.punch = S.punch; var back_: bool = counter > 0.0; hurt_mob(roundi(D.hit(D.DMG[h.act_name]) * (1.8 if back_ else 1.0)), S.push, h.act_name)
		if S.force == 2: D.foes.shake(0.7)
		if back_: counter = 0.0; D.stop = maxf(D.stop, 0.14); D.punch = 1.4; D.foes.shake(0.8)
func _pal_strikes(h: Node3D) -> void:
	if pal == null or not h.busy() or not D.DMG.has(h.act_name): pal_hit = false; return
	var S: Dictionary = D.STRIKE[h.act_name]; var f: float = h.act_t / h.LEN[h.act_name]; if f < S.at[0]: pal_hit = false; return
	var g: Vector3 = (pal.position - h.position) * Vector3(1, 0, 1); if pal_hit or f > S.at[1] or g.length() > 1.14 + S.far or h.global_basis.z.dot(g.normalized()) < (0.0 if S.force > 0 else 0.35) or not pal.reached(h.lift) or pal.act in ["die", "knock"]: return
	pal_hit = true; D.stop = maxf(D.stop, S.stop * 0.7); hit_pal(D.hit(D.DMG[h.act_name]), S.force, S.side)
func hurt_mob(n: int, push: float, how := "hit1") -> void:
	if B.on and m.act != "stun" and m.soft() <= 0.0: D.duu.play("clank", .6); return   # архирч байхад нь цохилт орохгүй
	if B.on and B.take(): return
	D.zaa.hit_(); _hurt(n, push, how)
func _hurt(n: int, push: float, how: String) -> void:   # how: D.STRIKE-ийн нэр, мангас хүчээс нь хамаарч өөр хариулна
	var soft: float = 1.0 if m.act == "stun" else m.soft(); n = maxi(1, roundi(n * soft)); D.mhp = 0.0 if D.ard.hos.fin == 3 else maxf(B.floor_() if B.on else D.ard.hos.floor_() if D.zaa.order.is_empty() else 12.0, D.mhp - n); m.flash = 1.0; row += 1; var S: Dictionary = D.STRIKE.get(how, D.STRIKE.hit1); var hard: int = S.force if soft >= 1.0 else 0; kv = (to * push + right() * S.side * push * 0.35) * (0.3 if soft < 1.0 else 1.0) if not m.big else Vector3.ZERO; m.struck(hard, S.side); var hy: float = 0.85 if not m.big else 1.55
	D.nums.append([m.position + Vector3(0, hy + m.lift, 0) + right() * (0.34 if row % 2 else -0.30), str(n) if soft >= 1.0 else "%d хатуу" % n, 0.0, D.YELLOW if soft >= 1.0 else Color(0.75, 0.75, 0.78), [28, 31, 42][hard]]); var sp: Vector3 = m.position + Vector3(0, (0.40 if not m.big else 0.62) + m.lift, 0) - to * (0.18 if not m.big else 0.75); D.sparks.append([sp, 0.0, hard, S.cut]); D.fx.burst(sp, (to + right() * S.side * 0.8).normalized(), m.kind, [6, 8, 14][hard], [1.3, 1.7, 2.4][hard])
	if m.big:
		if D.mhp <= 0.0: D.over = 0.01; D.want = ""
		B.hurt(n, hard); return
	if D.mhp <= 0.0:
		m.play("die"); m.toss(2.3 + 0.4 * hard); kv = to * (3.4 + 0.8 * hard) + right() * S.side * 0.8; D.over = 0.01; D.want = ""; D.crawl = 0.42; D.stop = maxf(D.stop, 0.10); D.punch = 1.5; _quiet(); _drop_shots()
	elif m.act == "stun": pass
	elif prey_ and m.act.begins_with("wind"):   # хүн рүү дайрах гэж байхад нь цохив: дайралт тасарна
		D.ard.saved_(prey_); prey_ = null; _quiet(); row = 0; cool = 1.2
		if m.kind == "yast": m.play("dizzy")
		else: m.play("knock"); m.toss(3.0)
	elif hard == 2 and m.downs() and not D.zaa.held: m.play("knock"); m.toss(3.0); row = 0; twice = false; _quiet()   # хүчтэй цохилт: шидэгдэж унана, бэлдэж байсан дайралт нь тасарна
	elif m.act == "knock": pass
	elif m.act == "hurt" and row >= (6 if D.zaa.order.is_empty() else 3): m.t = 1.0   # гурван хөнгөн цохилтын дарааллаар тасралтгүй зогсоож болохгүй: дараалан цохиулбал сэргэж хариулна
	elif m.kind == "navch" and m.act.begins_with("wind"): pass   # дайрахаар бэлдчихсэн бол цохилтоос болж зогсохгүй: бултах ёстой
	else:
		var was_: String = m.act; m.hurt(n); if m.act != was_: _quiet()
func _quiet() -> void: strip.visible = false; ring.visible = false
func open() -> bool:   # цохилт хүрэх үү; бултаж эхэлмэгц нь оносон бол төгс бултлаа
	var h: Node3D = D.hero; if h.act_name in ["roll", "hop"] and h.act_t < (0.30 if m.big else 0.24) and D.over <= 0.0: perfect()
	return _open()
func perfect(say := true) -> void:
	if dodged < 1.2: return
	dodged = 0.0; haste_ = 0.75 if say else 0.0; counter = 2.2; D.duu.play("mirror", .8, 1.3); done = true; D.punch = 0.6
func _open() -> bool: var h: Node3D = D.hero; return not (h.act_name in ["roll", "hop"] and h.act_t < h.LEN[h.act_name] * 0.75 or h.act_name in ["hurt", "down"]) and D.over <= 0.0 and D.power.guard <= 0.0 and D.zaa.safe <= 0.0
func strike(n: int) -> void:
	var h: Node3D = D.hero; n = maxi(2, roundi((n - int(D.bag.stat("def"))) * plan.get("dmg", 1.0))); D.hp = maxf(minf(D.hp, plan.get("floor", 0.0)), D.hp - n); var brave: bool = h.act_name == "power" and D.hp > 0.0
	if brave: D.power.guard = 0.6   # «Хүч» цуглуулж байхад цохилт нь тасрахгүй
	else: D.yaw = rad_to_deg(atan2(to.x, to.z)); D.dash = -to * (2.2 if not m.big else 4.2); if m.big and D.hp > 0.0: D.punch = 1.0
	if not brave: h.act("hurt" if D.hp > 0.0 else "down")
	D.want = ""; D.struck = true; D.combo = 0; done = true
	D.nums.append([h.position + Vector3(0, 1.15 + h.lift, 0), str(n), 0.0, Color(1, 0.36, 0.26)]); D.sparks.append([h.position + Vector3(0, 0.55 + h.lift, 0) + to * 0.2, 0.0]); D.punch = 0.6; D.stop = 0.05; D.foes.shake(0.5)
	if D.hp <= 0.0: D.over = 0.01; h.lift = 0.0; D.jv = 0.0; _quiet()

# ---- мангас: газар дээр улаан зураас (бултах), цагираг (үсрэх, холдох) гаргаад дайрна
func _monster(d: float) -> void:
	var W: Dictionary = D.foes.DATA[m.kind]; var lag: float = sling.slow(); turn = 10.0; walk = Vector3.ZERO
	if m.big:
		if state == "fight" and D.over <= 0.0 and m.act != "stun": cool -= d
		if m.act == "stun":
			B._quiet(); B.held(); m.daze -= d; m.gaze = Vector3.INF; m.step(d); _measure(); if m.daze <= 0.0: m.wake(); cool = 0.6
		else: B.ai(d)
		return
	if lag < 1.0: m.t -= d * (1.0 - lag)
	if state == "fight" and D.over <= 0.0: cool -= d
	match m.act:
		"die", "knock":
			turn = 0.0; if m.landed != land_: land_ = m.landed; if land_ > 0: D.foes.shake(0.55 / land_); D.fx.dust(m.position, 8 if land_ == 1 else 4, 1.3 / land_, 3 if land_ == 1 else 0)
			if m.act == "knock" and m.down > 0.95: call("_up_" + m.kind)
		"alert": if m.t > 0.7: m.play("run")
		"stun":
			turn = 0.0; _quiet(); m.lift = maxf(0.0, m.lift - d * 3.0); m.daze -= d
			if m.daze <= 0.0 and D.over <= 0.0: m.wake(); cool = 0.7; row = 0
		_:
			if D.over > 0.0 and not m.act in ["leap", "sweep", "roll", "dive", "pop", "bite", "rise", "slam", "hop", "tongue"]:
				_quiet(); m.lift = move_toward(m.lift, m.high(), d * 2.0); if m.act != "idle" and m.t > 0.4: m.play("idle")
			elif D.zaa.tame(plan): _tame()
			else:
				if D.zaa.hold(m): m.t = minf(m.t, 0.5)   # анх удаа: тоглогч бултах, үсрэхийг хүлээнэ
				if D.zaa.want(plan, sling): cool = maxf(cool, 0.4)   # чавхыг сурах хүртэл дайрахгүй
				call("_" + m.kind, d * lag, W)
	# газрын тоос: өнхрөх, газар доогуур явах, үсрэх, буух
	puff += d; var k: String = m.act; if k != old_: if k in ["leap", "pop", "tuck", "rise", "hop", "slam"] or old_ in ["leap", "dive", "hop", "rise"]: D.fx.dust(m.position, 6, 1.0, 2)
	if puff > 0.07 and k in ["wind_roll", "roll", "under", "wind_pop"] and D.over <= 0.0: puff = 0.0; D.fx.add("dust", m.position + Vector3(0, 0.05, 0) + (to if k == "wind_roll" else -mv.normalized()) * 0.22, (to if k == "wind_roll" else Vector3.ZERO) * 1.2 + Vector3(D.fx.rng.randf_range(-0.3, 0.3), 0.35, D.fx.rng.randf_range(-0.3, 0.3)), 0.9)
	old_ = k
	var fast: bool = m.act in ["leap", "roll", "dive", "hop"] or m.kind == "suuder" and m.act == "slam"; mv = walk if fast else mv.move_toward(walk, d * 9.0)
	kv = kv.move_toward(Vector3.ZERO, d * 9.0); var p: Vector3 = m.position; m.position = D.field.move(inside(p + (mv + kv) * d, R - 0.45), F.height(p.x, p.z))
	stuck = mv.length() > 0.2 and ((m.position - p) * Vector3(1, 0, 1)).length() < 0.35 * mv.length() * d; if m.act == "run" and stuck: way = -way   # мод, мананд тулбал нөгөө тийш
	_measure()
	if gap < 0.46 and m.solid() and not fast and D.mhp > 0.0 and D.hero.act_name != "roll" and D.hero.lift < 0.45: var e: Vector3 = to * (0.46 - gap) * 0.5; m.position = D.field.move(m.position + e, F.height(m.position.x, m.position.z)); D.hero.position = D.field.move(D.hero.position - e, D.hero.position.y + D.hero.lift)
	m.vel = mv.length() if m.act in ["run", "under"] else 0.0
	if prey_:
		if fast and not done and Vector2(m.position.x - prey_.position.x, m.position.z - prey_.position.z).length() < 0.5: done = true; D.ard.bite(prey_); reach *= 0.35
		if not fast and not m.act.begins_with("wind"): prey_ = null
	if turn > 0.0: m.rotation.y = lerp_angle(m.rotation.y, atan2(-to.x, -to.z) if not prey_ else atan2(aim.x, aim.z), 1.0 - exp(-d * turn))
	elif fast or m.act == "bite": m.rotation.y = atan2(aim.x, aim.z)
	m.step(d)
# унаад босмогцоо
func _up_navch() -> void: m.play("run" if D.zaa.tame(plan) else ("wind_leap" if D.zaa.order.is_empty() else D.zaa.order[0]))
func _tame() -> void:   # анхны мангас: дайрахгүй, ойрхон тойрч архирна
	if m.act == "hurt" and m.t < 0.32 + 0.10 * m.force: return
	_circle(1.25, 1.2, 0.35); if state == "fight" and randf() < 0.004: way = -way
func _up_yast() -> void: m.play("run"); cool = 0.7; way = -way
func _up_ervee() -> void: m.play("rise"); kv = to * 4.0
func _up_mogoi() -> void: m.play("sink")
func _up_hojuul() -> void: m.play("sit")
func _up_aalz() -> void: m.play("run"); cool = 0.6; way = -way; kv = to * 3.0
func _up_heree() -> void: m.play("up"); kv = to * 4.0
func _up_suuder() -> void: m.play("run"); cool = .35; way = -way
func _up_melhii() -> void: m.play("wind_puff" if gap < 1.6 else "run"); cool = 0.6
func _circle(near: float, speed: float, side_: float) -> void:   # Жангарыг тойрч, зайгаа барина
	if m.act != "run": m.play("run")
	walk = -to * clampf((gap - near) * 1.6, -0.9, speed) - to.cross(Vector3.UP) * way * side_
func _line(wind: float, lock: float, l: float) -> bool:   # зураас: lock хүртэл Жангарыг дагана, дараа нь чиглэл нь тогтоно. true: дайрах болсон
	if prey_ and plan.get("folk", false): wind *= 2.1; lock = wind * .9   # хүмүүс рүү: удаан бэлдэнэ, тоглогч очиж амжина
	if m.t < lock:
		aim = -to; reach = l; if prey_: var w := prey_.position - m.position; w.y = 0.0; aim = w.normalized() if w.length() > .05 else aim; reach = w.length() + .45
		strip.visible = true; _strip(m.position, aim, reach); strip.material_override.set_shader_parameter("col", Vector3(1.0, .42, .04) if prey_ else Vector3(.95, .10, .05))
	else: turn = 0.0
	strip.material_override.set_shader_parameter("f", clampf(m.t / wind, 0.0, 1.0)); if m.t > wind: strip.visible = false; done = false; return true
	return false
func _ring(wind: float, r: float) -> bool:
	ring.visible = true; _disc(m.position, r); ring.material_override.set_shader_parameter("f", clampf(m.t / wind, 0.0, 1.0)); if m.t > wind: ring.visible = false; done = false; return true
	return false
func _prey() -> Node3D: return null if D.over > 0.0 else D.ard.prey() if plan.get("folk", false) else D.hongor.body if D.ard.hos.prey() else null
func _navch(_d: float, W: Dictionary) -> void:   # үсэрнэ, ойр бол эргэж шүүрнэ
	match m.act:
		"hurt":
			if m.t > 0.32 + 0.10 * m.force:
				m.play("run"); cool = minf(cool, 0.5)
				if state == "fight" and row >= 2 and not D.zaa.order.is_empty(): row = 0; _quiet(); m.play(D.zaa.order[0])   # анхны тулаан: бултах, үсрэхийг сурах хүртэл унахгүй, удаан хүлээлгэхгүй
				if row >= 5 and D.zaa.order.is_empty(): row = 0; twice = false; kv = to * 5.4; m.play("wind_leap")   # тав дараалан цохиулбал үсрэн ухраад шууд дайрна
		"wind_leap": if _line(WIND_LEAP, LOCK, clampf(gap + 0.55, 1.7, 3.1)): m.play("leap")
		"leap":
			turn = 0.0; walk = aim * reach / LEAP; m.lift = maxf(0.0, sin(clampf(m.t / LEAP, 0.0, 1.0) * PI) * 0.62)
			if not done and gap < 0.52 and open() and D.hero.lift < m.lift + 0.55: strike(W.dmg[0]); reach *= 0.35
			if m.t > LEAP:
				m.lift = 0.0; row = 0
				if D.mhp < full * 0.5 and not twice and not done: twice = true; m.play("wind_leap"); m.t = 0.25   # амь нь хагас болбол хоёр дараалан
				else: twice = false; m.play("rest"); D.foes.shake(0.25)
		"wind_sweep": if _ring(WIND_SWEEP, SPIN_R): m.play("sweep")
		"sweep":
			turn = 0.0; walk = -to * 0.5
			if not done and m.t < 0.34 and gap < SPIN_R - 0.05 and D.hero.lift < 0.24 and open(): strike(W.dmg[1])
			if m.t > 0.42: m.play("rest"); row = 0
		"rest": if m.t > REST * (1.0 if plan.get("id", "") != "first" else 1.7): m.play("run"); cool = randf_range(0.5, 1.1); if randf() < 0.5: way = -way
		_:
			var L: Array = D.zaa.order; var near: bool = not L.is_empty() and L[0] == "wind_sweep"; _circle(1.75 if not near else 0.95, 1.35, 0.75)
			if state == "fight" and not L.is_empty():
				if cool <= 0.0 and gap < (3.2 if not near else 1.2): twice = false; _quiet(); m.play(L[0])   # анхны тулаан: эхлээд үсэрнэ, дараа нь эргэнэ
			elif state == "fight" and cool <= 0.0 and gap < 3.2: twice = false; _quiet(); prey_ = _prey(); m.play("wind_leap" if prey_ else "wind_sweep" if gap < 1.25 and randf() < 0.6 or gap < 0.8 else "wind_leap")
# Чулуун яст: хуягтай, шулуун өнхөрнө. Бултвал эсвэл мод, мананд мөргөвөл дээшээ харж унана, тэр үед л цохилт бүрэн орно
func _yast(_d: float, W: Dictionary) -> void:
	match m.act:
		"tuck":
			if m.t < 0.1: kv = to * 3.2   # цохиулбал хумигдаж ухраад, шууд өнхөрнө
			if m.t > 0.45: twice = false; m.play("wind_roll")
		"wind_roll": if _line(0.85, 0.58, 4.2): m.play("roll")
		"roll":
			turn = 0.0; walk = aim * 4.8
			if not done and gap < 0.50 and open() and D.hero.lift < 0.34: strike(W.dmg[0])
			var bump: bool = stuck and m.t > 0.06
			if m.t > (0.88 if not prey_ else reach / 4.8 + .1) or bump:
				if bump: kv = -aim * 1.6; D.foes.shake(0.6); D.sparks.append([m.position + Vector3(0, 0.3, 0) + aim * 0.3, 0.0])
				if D.mhp < full * 0.5 and not twice and not done and not bump: twice = true; m.play("wind_roll"); m.t = 0.25
				else: twice = false; row = 0; m.play("run" if done else "dizzy"); cool = 1.1
		"dizzy": turn = 0.0; if m.t > W.rest: m.play("run"); cool = 0.8; way = -way
		_:
			_circle(2.3, 0.9, 0.55); if state == "fight" and cool <= 0.0 and gap > 0.9 and gap < 3.8: twice = false; prey_ = _prey(); m.play("wind_roll")
# Шөнийн эрвээхэй: холоос тойрч нисээд бөмбөлөг шиднэ (хагас амьтай болбол гурваар), дараа нь шунгаж газардана. Агаарт нь цохивол унана
func _ervee(d: float, W: Dictionary) -> void:
	match m.act:
		"hurt": if m.t > 0.3: m.play("rest"); m.t = 0.5
		"fall": turn = 0.0; m.lift = maxf(0.0, m.lift - d * 2.6); if m.lift <= 0.0: m.play("rest")
		"rest":
			m.lift = move_toward(m.lift, 0.0, d * 2.0); if m.t > W.rest or row >= 5: row = 0; m.play("rise"); kv = to * 5.6   # огцом дэгдэж холдоно
		"rise": m.lift = move_toward(m.lift, m.HIGH, d * 1.5); if m.lift >= m.HIGH: m.play("run"); cool = 0.25; m.spat = 0
		"wind_spit":
			m.lift = move_toward(m.lift, 0.30, d * 1.6)
			if _line(0.80, 0.60, minf(gap + 1.2, 4.2)):
				m.play("spit"); m.spat += 1; for a in ([-0.42, 0.0, 0.42] if D.mhp < full * 0.5 else [0.0]): _shoot(aim.rotated(Vector3.UP, a) * 4.2)
		"spit": if m.t > 0.28: m.play("run"); cool = randf_range(0.6, 1.0); if randf() < 0.4: way = -way
		"wind_dive": m.lift = move_toward(m.lift, m.HIGH + 0.14, d * 1.2); if _line(0.80, 0.55, clampf(gap + 1.0, 2.2, 3.6)): m.play("dive")
		"dive":
			turn = 0.0; var f := clampf(m.t / 0.62, 0.0, 1.0); walk = aim * reach / 0.62; m.lift = lerpf(m.HIGH + 0.14, 0.30, sin(minf(f * 1.25, 1.0) * PI * 0.5)) if f < 0.8 else lerpf(0.30, 0.0, (f - 0.8) / 0.2)
			if not done and gap < 0.48 and open() and D.hero.lift < m.lift + 0.5: strike(W.dmg[1])
			if f >= 1.0: m.lift = 0.0; m.play("rest"); row = 0; D.foes.shake(0.2)
		_:
			m.lift = move_toward(m.lift, m.HIGH + 0.05 * sin(m.clock * 3.0), d * 1.4); _circle(2.5, 1.2, 0.95)
			if state == "fight" and cool <= 0.0 and gap < 4.2:
				if m.spat >= 2: m.spat = 0; m.play("wind_dive")
				else: m.play("wind_spit")
# Мөөгөн могой: газар доогуур хөөж, цагираг гаргаад доороос цухуйна. Цухуйсны дараа цохих зав гарна, ойр байвал хазна
func _mogoi(d: float, W: Dictionary) -> void:
	match m.act:
		"hurt":
			if m.t > 0.3:
				if row >= 5: row = 0; m.play("sink")
				else: m.play("rest"); m.t = 0.7
		"sink": turn = 0.0; if m.t > 0.4: m.play("under")
		"under":
			walk = -to * minf(gap * 5.0, 2.7); if m.t > (0.45 if twice else 0.9) and gap < 0.25 or m.t > 2.4: m.play("wind_pop")
		"wind_pop": turn = 0.0; mv = Vector3.ZERO; if _ring(0.72, 0.72): m.play("pop"); D.foes.shake(0.4)
		"pop":
			if m.t < 0.18 and not done and gap < 0.66 and open() and D.hero.lift < 0.68: strike(W.dmg[0])
			if m.t > 0.35:
				row = 0
				if D.mhp < full * 0.5 and not twice and not done: twice = true; m.play("sink")
				else: twice = false; m.play("rest")
		"wind_bite": if _line(0.70, 0.45, 1.45): m.play("bite")
		"bite":
			turn = 0.0; if m.t > 0.06 and m.t < 0.2 and not done and gap < 1.40 and to.dot(-aim) > 0.80 and open() and D.hero.lift < 0.6: strike(W.dmg[1])
			if m.t > 0.45: m.play("rest"); m.t = 0.5
		"rest": if m.t > W.rest: m.play("wind_bite" if gap < 1.35 and randf() < 0.5 else "sink")
		_:
			if m.act != "run": m.play("run")
			if state == "fight" and cool <= 0.0: twice = false; m.play("sink")
# Хожуул мангас: савж дэлсэнэ. Олон цохиулбал хожуул болж хатуураад (цохилт бараг орохгүй), газар чичирмэгц эргүү босож тойрныхоо бүхнийг цохино. Дараа нь толгой нь эргэнэ
func _hojuul(_d: float, W: Dictionary) -> void:
	match m.act:
		"hurt":
			if m.t > 0.30 + 0.10 * m.force:
				if row >= 4: row = 0; m.play("sit")
				else: m.play("run"); cool = minf(cool, 0.45)
		"sit": turn = 0.0; mv = Vector3.ZERO; if m.t > (0.55 if twice else 1.0): m.play("wind_rise")
		"wind_rise": turn = 0.0; mv = Vector3.ZERO; if _ring(W.wind[0] + 0.15, 1.45): m.play("rise"); D.foes.shake(0.45)
		"rise":
			turn = 0.0; if not done and m.t < 0.24 and gap < 1.42 and D.hero.lift < 0.26 and open(): strike(W.dmg[0])
			if m.t > 0.42:
				row = 0; D.foes.shake(0.3)
				if D.mhp < full * 0.5 and not twice and not done: twice = true; m.play("wind_slam"); m.t = 0.25
				else: twice = false; m.play("rest")
		"wind_slam": if _line(W.wind[1], 0.55, 1.85): m.play("slam")
		"slam":
			turn = 0.0; walk = aim * (2.6 if m.t < 0.16 else 0.0); if m.t > 0.09 and m.t < 0.26 and not done and gap < 1.45 and to.dot(-aim) > 0.72 and D.hero.lift < 0.5 and open(): strike(W.dmg[1])
			if m.t > 0.13 and m.t - _d <= 0.13: D.foes.shake(0.55); D.fx.dust(m.position + aim * 0.75, 8, 1.2, 4)
			if m.t > 0.5: twice = false; row = 0; m.play("rest"); m.t = 0.2
		"rest": if m.t > W.rest: m.play("run"); cool = randf_range(0.5, 0.9); if randf() < 0.5: way = -way
		_:
			_circle(1.45, 1.0, 0.5); if state == "fight" and cool <= 0.0 and gap < 2.6: twice = false; _quiet(); m.play("wind_slam" if randf() < 0.62 else "sit")
# Аалзан шулмас: торон бөмбөлөг шиднэ, оновол хөл орооцолдож удаашрана (бултах товч хурдан тасална); дараа нь үсэрч дайрна
func _aalz(_d: float, W: Dictionary) -> void:
	match m.act:
		"hurt": if m.t > 0.30 + 0.10 * m.force: m.play("run"); cool = minf(cool, 0.5); if row >= 5: row = 0; kv = to * 5.0; m.play("wind_leap")
		"wind_web":
			if _line(W.wind[0], 0.58, minf(gap + 1.3, 4.3)):
				m.play("spit")
				for a in ([-0.34, 0.0, 0.34] if D.mhp < full * 0.5 else [0.0]): _shoot(aim.rotated(Vector3.UP, a) * 4.8, "web")
		"spit": if m.t > 0.34: m.play("run"); cool = 0.45; way = -way
		"wind_leap": if _line(W.wind[1], LOCK, clampf(gap + 0.55, 1.7, 3.3)): m.play("leap")
		"leap":
			turn = 0.0; walk = aim * reach / LEAP; m.lift = maxf(0.0, sin(clampf(m.t / LEAP, 0.0, 1.0) * PI) * 0.62)
			if not done and gap < 0.56 and open() and D.hero.lift < m.lift + 0.55: strike(W.dmg[1]); reach *= 0.35; mire = 0.0
			if m.t > LEAP: m.lift = 0.0; row = 0; m.play("rest"); D.foes.shake(0.25)
		"rest": if m.t > W.rest: m.play("run"); cool = randf_range(0.4, 0.8)
		_:
			_circle(2.35, 1.35, 0.95); if state == "fight" and gap < 3.8 and (cool <= 0.0 or mire > 0.6): twice = not twice; _quiet(); m.play("wind_leap" if mire > 0.0 or not twice else "wind_web")
# Хар хэрээ: өндөрт эргэлдэнэ (сэлэм хүрэхгүй), шунгана. Оносонгүй бол хошуу нь газарт зоогдоно. Чавх унагана. Ойртвол далавчаараа түлхэнэ
func _heree(d: float, W: Dictionary) -> void:
	match m.act:
		"hurt": if m.t > 0.3: m.play("rest"); m.t = 0.4
		"fall": turn = 0.0; m.lift = maxf(0.0, m.lift - d * 3.4); if m.lift <= 0.0: m.play("rest"); D.foes.shake(0.25)
		"rest", "stuck": turn = 0.0; m.lift = move_toward(m.lift, 0.0, d * 3.0); if m.t > W.rest or row >= 5: row = 0; m.play("wind_gust" if gap < 1.3 else "up"); kv = to * 1.0
		"wind_gust": m.lift = move_toward(m.lift, 0.25, d); if _ring(W.wind[1], 1.40): m.play("gust")
		"gust":
			m.lift = move_toward(m.lift, m.HIGH, d * 2.0); if not done and m.t < 0.3 and gap < 1.4 and D.hero.lift < 0.3 and open(): strike(W.dmg[1]); D.dash = -to * 4.4
			if m.t > 0.45: m.play("up")
		"up": m.lift = move_toward(m.lift, m.HIGH, d * 1.9); walk = to * 1.2; if m.lift >= m.HIGH - 0.01: m.play("run"); cool = 0.5
		"wind_dive": m.lift = move_toward(m.lift, m.HIGH + 0.22, d * 1.2); if _line(W.wind[0], 0.58, clampf(gap + 0.9, 2.2, 3.8)): m.play("dive")
		"dive":
			turn = 0.0; var f := clampf(m.t / 0.44, 0.0, 1.0); walk = aim * reach / 0.44; m.lift = lerpf(m.HIGH + 0.22, 0.12, f * f * (3.0 - 2.0 * f)); if not done and f > 0.4 and gap < 0.52 and open() and D.hero.lift < m.lift + 0.5: strike(W.dmg[0])
			if f >= 1.0:
				row = 0; D.foes.shake(0.4); D.fx.dust(m.position, 8, 1.2, 4)
				if done: m.play("up"); twice = false
				elif D.mhp < full * 0.5 and not twice: twice = true; m.play("up"); cool = 0.0
				else: twice = false; m.lift = 0.0; m.play("stuck")
		_:
			m.lift = move_toward(m.lift, m.HIGH + 0.06 * sin(m.clock * 2.6), d * 1.4); _circle(2.4, 1.6, 1.25); if state == "fight" and cool <= 0.0 and gap < 4.2 or twice and gap > 1.4: m.play("wind_dive")
# Намгийн мэлхий: үсрээд дээрээс бууна (цагираг буух газарт), хэлээрээ татна, олон цохиулбал хөөж түлхэнэ
var land_at := Vector3.ZERO; var leap_from := Vector3.ZERO
func _melhii(_d: float, W: Dictionary) -> void:
	match m.act:
		"hurt":
			if m.t > 0.30 + 0.10 * m.force: m.play("run"); cool = minf(cool, 0.5); if row >= 3: row = 0; m.play("wind_puff")
		"wind_hop":
			if m.t < 0.62: var w: Vector3 = D.hero.position - m.position; w.y = 0.0; land_at = inside(m.position + w.limit_length(3.3), R - 0.6)
			else: turn = 0.0
			ring.visible = true; _disc(land_at, 0.95); ring.material_override.set_shader_parameter("f", clampf(m.t / W.wind[0], 0.0, 1.0)); if m.t > W.wind[0]: done = false; leap_from = m.position; aim = (land_at - m.position) * Vector3(1, 0, 1); aim = aim.normalized() if aim.length() > 0.1 else -to; m.play("hop")
		"hop":
			turn = 0.0; var f := clampf(m.t / 0.62, 0.0, 1.0); var l := ((land_at - leap_from) * Vector3(1, 0, 1)).length(); walk = aim * l / 0.62; m.lift = sin(f * PI) * 1.55
			if f >= 1.0:
				m.lift = 0.0; walk = Vector3.ZERO; mv = Vector3.ZERO; row = 0; ring.visible = false; _measure(); D.foes.shake(0.8); D.fx.dust(m.position, 12, 1.7, 5); if gap < 1.0 and D.hero.lift < 0.3 and open(): strike(W.dmg[0])
				if D.mhp < full * 0.5 and not twice and not done: twice = true; m.play("wind_hop"); m.t = 0.2
				else: twice = false; m.play("rest")
		"wind_tongue": if _line(W.wind[1], 0.50, clampf(gap + 0.5, 1.6, 3.3)): m.play("tongue"); m.tongue = reach - 0.35
		"tongue":
			turn = 0.0; if m.t > 0.05 and m.t < 0.20 and not done and gap < reach - 0.05 and to.dot(-aim) > 0.94 and D.hero.lift < 0.6 and open(): m.tongue = gap - 0.35; strike(W.dmg[1]); D.dash = to * clampf((gap - 0.75) * 4.2, 0.0, 9.0)
			if m.t > 0.42: m.play("run" if done else "rest"); cool = 0.25 if done else 0.7; row = 0
		"wind_puff": turn = 6.0; if _ring(0.75, 1.40): m.play("puff"); D.foes.shake(0.4)
		"puff":
			if not done and m.t < 0.26 and gap < 1.36 and D.hero.lift < 0.26 and open(): strike(W.dmg[2]); D.dash = -to * 3.6
			if m.t > 0.45: m.play("rest")
		"rest": if m.t > W.rest: m.play("run"); cool = randf_range(0.4, 0.8); if randf() < 0.5: way = -way
		_:
			_circle(1.9, 1.1, 0.6); if state == "fight" and cool <= 0.0 and gap < 3.9: twice = false; _quiet(); m.play("wind_tongue" if gap > 1.3 and randf() < 0.5 else "wind_hop")
# Жангарын сүүдэр: Жангарын сүүлийн цохилтыг дуурайж дайрна, цохилтоос зайлна, амь нь багасахад газарт шингэж ард нь гарна
var copy := ""; var seen_ := ""; var mark := Vector3.ZERO; var slip := 0.0
func _next_suuder() -> String:
	var L := ["wind_leap", "wind_sweep", "wind_slam"]; if copy != "" and randf() < .55: var c := copy; copy = ""; return c
	if D.mhp < full * .62 and slip <= 0.0 and randf() < .55: slip = 5.0; return "sink"
	return "wind_leap" if gap > 1.9 and randf() < .7 else L[randi() % 3]
func _suuder(d: float, W: Dictionary) -> void:
	slip -= d; var h: Node3D = D.hero; var a: String = h.act_name if D.DMG.has(h.act_name) else ""
	if a != seen_:
		seen_ = a
		if a != "": copy = {"spin": "wind_sweep", "smash": "wind_slam"}.get(a, "wind_leap")
		if a != "" and m.act == "run" and gap < 1.6 and cool > .1 and randf() < .26: _quiet(); m.play("hop"); way = -way; kv = to * 5.0 + to.cross(Vector3.UP) * way * 1.6   # цохихыг нь хармагц ухарна
	match m.act:
		"hurt":
			if m.t > .30 + .10 * m.force:
				m.play("run"); cool = minf(cool, .4)
				if row >= 4: row = 0; twice = false; kv = to * 4.6; m.play("hop" if slip > 0.0 or D.mhp > full * .62 else "sink"); if m.act == "sink": slip = 5.0
		"hop": turn = 9.0; if m.t > .42: row = 0; twice = false; m.play(copy if copy != "" else "wind_leap")
		"wind_leap": if _line(.66, .44, clampf(gap + .6, 1.8, 3.2)): m.play("leap")
		"leap":
			turn = 0.0; walk = aim * reach / .36 if m.t < .36 else Vector3.ZERO
			if not done and m.t < .40 and gap < .72 and h.lift < .62 and open(): strike(W.dmg[0]); reach *= .3
			if m.t > .46:
				row = 0
				if D.mhp < full * .5 and not twice: twice = true; m.play("wind_sweep" if gap < 1.5 else "wind_leap"); m.t = .18
				else: twice = false; m.play("rest")
		"wind_sweep": if _ring(.70, 1.35): m.play("sweep")
		"sweep":
			turn = 0.0; walk = -to * .8
			if not done and m.t > .06 and m.t < .34 and gap < 1.30 and h.lift < .24 and open(): strike(W.dmg[1])
			if m.t > .50: m.play("rest"); row = 0
		"wind_slam":
			if m.t < .55: mark = inside(h.position, R - .6)
			ring.visible = true; _disc(mark, .95); ring.material_override.set_shader_parameter("f", clampf(m.t / .85, 0.0, 1.0)); if m.t > .85: ring.visible = false; done = false; aim = ((mark - m.position) * Vector3(1, 0, 1)); reach = maxf(0.0, aim.length() - .35); aim = aim.normalized() if aim.length() > .05 else -to; m.play("slam")
		"slam":
			turn = 0.0; walk = aim * reach / .42 if m.t < .42 else Vector3.ZERO; m.lift = maxf(0.0, sin(clampf(m.t / .42, 0.0, 1.0) * PI) * .55)
			if not done and m.t > .40:
				done = true; D.foes.shake(.7); D.fx.dust(mark, 10, 1.5, 2); D.fx.burst(mark, Vector3.UP, "suuder", 8, 2.0); if Vector2(h.position.x - mark.x, h.position.z - mark.z).length() < .98 and h.lift < .45 and open(): strike(W.dmg[2])
			if m.t > .78: m.lift = 0.0; m.play("rest"); row = 0
		"sink": turn = 0.0; if m.t > .34: m.play("under"); D.fx.burst(m.position + Vector3(0, .1, 0), Vector3.UP, "suuder", 8, 1.2)
		"under": walk = -to * 3.0 if gap > .3 else Vector3.ZERO; if m.t > .5 and gap < .5 or m.t > 1.7: m.play("wind_pop")
		"wind_pop":
			if m.t < .40: walk = -to * 1.6 if gap > .2 else Vector3.ZERO
			if _ring(.82, 1.0): m.play("pop"); D.foes.shake(.4); D.fx.burst(m.position + Vector3(0, .1, 0), Vector3.UP, "suuder", 10, 1.8)
		"pop":
			turn = 0.0; if not done and m.t < .20 and gap < .98 and open(): strike(W.dmg[3])
			if m.t > .46: m.play("rest"); row = 0
		"rest": if m.t > W.rest * (1.0 if D.mhp > full * .5 else .8): m.play("run"); cool = randf_range(.35, .8); if randf() < .5: way = -way
		_:
			_circle(1.75, 1.5, .75); if state == "fight" and cool <= 0.0 and gap < 3.6: twice = false; _quiet(); m.play(_next_suuder())
func _shoot(v: Vector3, k := "orb") -> void: var p: Vector3 = m.position + Vector3(0, 0.42 + m.lift * 0.4, 0) + v.normalized() * 0.3; shots.append({"n": D.foes._thing("orb", p) if k == "orb" else _webs(p, 0.32), "p": p, "v": v, "t": 0.0, "k": k})
func _drop_shots() -> void:
	for w in shots: w.n.queue_free()
	shots.clear()
func _shots(d: float) -> void:
	for w in shots.duplicate():
		w.t += d; w.p += w.v * d; w.p.y = lerpf(w.p.y, F.height(w.p.x, w.p.z) + 0.45, 1.0 - exp(-d * 4.0)); w.n.position = w.p; w.n.rotation.x += d * (9.0 if w.k == "orb" else 0.0); w.n.rotation.z += d * (0.0 if w.k == "orb" else 7.0); w.n.scale = Vector3.ONE * (1.0 + 0.12 * sin(w.t * 30.0)) * (1.0 if w.k == "orb" else 0.32); var g: Vector3 = w.p - D.hero.position; var over: bool = w.t > 2.6 or Vector2(w.p.x - mid.x, w.p.z - mid.z).length() > R
		if not over and Vector2(g.x, g.z).length() < 0.30 and open() and D.hero.lift < 0.42:
			over = true; if w.k == "orb": strike(D.foes.DATA.ervee.dmg[0])
			else: mire = MIRE; D.want = ""; D.hp = maxf(1.0, D.hp - D.foes.DATA.aalz.dmg[0]); D.duu.play("web", 0.9)
		if over: shots.erase(w); w.n.queue_free()
# аалзны тор: хөлд нь орооцолдоно
const MIRE := 2.8                    # хэдэн секунд удаашрах; бултах, үсрэх бүрд MIRE_CUT-аар багасна
const MIRE_CUT := 1.1
var mire := 0.0; var net_: MeshInstance3D
func _webs(p: Vector3, z: float) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = preload("res://scene.gd").mesh_of("nutag")["web_n"]; n.material_override = D.foes.all[0].bare; n.scale = Vector3.ONE * z; n.position = p; add_child(n); return n
func _mire(d: float) -> void:
	if mire > 0.0 and not net_: net_ = _webs(Vector3.ZERO, 0.62)
	elif mire <= 0.0 and net_: net_.queue_free(); net_ = null; D.fx.burst(D.hero.position + Vector3(0, 0.15, 0), Vector3.UP, "aalz", 7, 1.2)
	mire = maxf(0.0, mire - d); if D.over > 0.0: mire = 0.0
	if net_: var h: Vector3 = D.hero.position; net_.position = _p(h.x, h.z, 0.09); net_.basis = Basis(Vector3.RIGHT, -PI / 2).scaled(Vector3.ONE * (0.62 + 0.03 * sin(clock * 9.0))); net_.position -= net_.basis * Vector3(-0.25, 0.72, 0.0)
func _bits(d: float) -> void:   # чулууны хэлтэрхий (foes.daze)
	for w in D.foes.bits.duplicate():
		w.t += d; w.v.y -= 9.6 * d; w.n.position += w.v * d; w.n.rotation += Vector3(7, 4, 5) * d
		if w.t > 1.2 or w.n.position.y < F.height(w.n.position.x, w.n.position.z): D.foes.bits.erase(w); w.n.queue_free()

# ---- газар дээрх улаан тэмдэг, хар манан: газрын хэлбэрийг дагана
func _p(x: float, z: float, h := 0.055) -> Vector3: return Vector3(x, F.height(x, z) + h, z)
func _strip(o: Vector3, a: Vector3, l: float) -> void:
	var q: ImmediateMesh = strip.mesh; var s := a.cross(Vector3.UP) * half; q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14: for j in 4: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var x: float = (i + c[0]) / 14.0; var y: float = (j + c[1]) / 4.0; var p := o + a * l * x + s * (y * 2.0 - 1.0); q.surface_set_uv(Vector2(x, y)); q.surface_add_vertex(_p(p.x, p.z))
	q.surface_end()
func _disc(o: Vector3, r: float) -> void:
	var q: ImmediateMesh = ring.mesh; q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 28: for j in 4: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var a: float = (i + c[0]) * TAU / 28; var y: float = (j + c[1]) / 4.0; q.surface_set_uv(Vector2(y, 0)); q.surface_add_vertex(_p(o.x + cos(a) * r * y, o.z + sin(a) * r * y))
	q.surface_end()
func _mist() -> void: mist.set_ring(mid, R, tall)

# ---- камер: Жангарын ард, мөрөн дээгүүр; мангас руу өөрөө эргэнэ, гэхдээ гэнэт биш
func _plain(x: Transform3D) -> Transform3D: return Transform3D(x.basis * Basis(Vector3.BACK, -PI / 2), x.origin) if D.side else x   # босоо утасны эргэлтийг авна
func _fwd(v: Vector2) -> void: for q in D.field.mats: q.set_shader_parameter("fwd", v)   # field.gd FADE: камер аль зүгээс харж байгаа (мод нэвт харагдах)
func _aim() -> float: return B.cam_yaw() if m.big else atan2(to.x, to.z) + lerpf(SKEW[0], SKEW[1], smoothstep(0.7, 2.4, gap)) * 0.35 + clampf(angle_difference(atan2(to.x, to.z), atan2(pal.position.x - D.hero.position.x, pal.position.z - D.hero.position.z)) * 0.5, -0.65, 0.65) if pal and D.mhp > 0.0 else atan2(to.x, to.z) + lerpf(SKEW[0], SKEW[1], smoothstep(0.7, 2.4, gap))
func _want() -> Transform3D:
	if m.big: return B.want()
	var h: Vector3 = look; var a := ahead(); var r := right(); var e: Vector3 = h - a * far + r * SIDE + Vector3(0, HIGH, 0); e.y = maxf(e.y, F.height(e.x, e.z) + 0.45); var p := h + a * clampf(gap * 0.45, 0.35, 1.3) + r * SIDE * 0.8 + Vector3(0, 0.50, 0)
	if plan.get("ally", false): e = D.ard.hos.clear(h, e)
	spot = p; return Transform3D(Basis.looking_at(p - e, Vector3.UP), e)
func _between(k: float) -> Transform3D: var e := was.origin.lerp(goal.origin, k); return Transform3D(Basis.looking_at(spot0.lerp(spot, k) - e, Vector3.UP), e)   # хоёр камерын хооронд: Жангар үргэлж дэлгэцэнд
func _camera(d: float) -> void:
	if state != "out":
		look = look.lerp(D.hero.position + Vector3(0, D.hero.lift * 0.4, 0), 1.0 - exp(-d * 11.0))
		if D.over > 0.0 and D.mhp <= 0.0 and not more():
			if D.over > 0.5: cy += angle_difference(cy, D.hero.rotation.y + PI - 0.45) * (1.0 - exp(-d * 2.6)); far = lerpf(far, BACK - 0.5, 1.0 - exp(-d * 2.0))   # ялсны дараа тойроод царайг нь харуулна
		else:
			var g := angle_difference(cy, _aim() + (D.ard.hos.lean(_aim(), look, d) if plan.get("ally", false) else 0.0)); var top: float = (3.4 + 2.2 * smoothstep(1.2, 2.2, absf(g))) * clampf(D.menu.o.turn, 0.6, 2.0); if gap > 0.35 and blind <= 0.0: cy += clampf(g * (1.0 - exp(-d * 5.5 * D.menu.o.turn)), -top * d, top * d)   # мангас ард гарчихвал хурдан эргэнэ
			far = lerpf(far, BACK + (0.45 if plan.get("ally", false) else 0.0) + clampf(gap - 2.2, 0.0, 1.4) * 0.35 - D.punch * 0.22, 1.0 - exp(-d * 8.0))
		goal = _want()
	fv = lerpf(fv, B.fov(), 1.0 - exp(-d * 3.0))
	var k := smoothstep(0.0, 1.0, t / 0.85) if state == "in" else (smoothstep(0.0, 1.0, t / 0.9) if state == "out" else 1.0); var x := goal; var fov: float = FOV if not m.big else fv
	var own: Array = B.cam() if B.on else []
	if not own.is_empty(): x = own[0]; fov = own[1]
	elif state == "in": x = _between(k); fov = lerpf(was_fov, fov, k)
	elif state == "out": x = _between(1.0 - k); fov = lerpf(fov, D.FOV, k)
	x.origin += x.basis.x * sin(clock * 71.0) * D.foes.quake * 0.05 * float(D.quiver()) + x.basis.y * sin(clock * 93.0 + 1.0) * D.foes.quake * 0.05 * float(D.quiver())
	D.cam.fov = fov; D.cam.transform = Transform3D(x.basis * Basis(Vector3.BACK, PI / 2), x.origin) if D.side else x
	var e: Vector3 = x.origin - D.hero.position; _fwd(Vector2(e.x, e.z).normalized() if Vector2(e.x, e.z).length() > 0.1 else Vector2(0, 1)); D.field.follow(D.hero.position + Vector3(0, 0.5 + D.hero.lift, 0), x.origin); mist.show_(up, x.origin)
func resume() -> void: look = D.hero.position; _measure(); cy = _aim(); far = BACK; D.punch = 0.0; mv = Vector3.ZERO; fv = B.fov(); _camera(0.0)   # тулааны доторх үзэгдлийн дараа (saga.gd)
func _out() -> void:   # хэсэх камер руу буцна
	state = "out"; t = 0.0; D.hero.act_name = ""; D.v = Vector3.ZERO; var f: float = D.cam.fov; D.look = D.hero.position; D.cam.fov = D.FOV; D._camera(1.0); was = _plain(D.cam.transform); spot0 = was.origin - was.basis.z * D.dist; D.cam.fov = f; D.cam.transform = Transform3D(goal.basis * Basis(Vector3.BACK, PI / 2), goal.origin) if D.side else goal

# ---- хуруу, товч
func buttons() -> Dictionary:
	var k: float = D.u()
	var c := func(x: float, y: float) -> Vector2: return Vector2(D.size.x - x * k, D.size.y - y * k)
	var all := {"hit": [c.call(100, 90), 48.0 * k], "dodge": [c.call(208, 62), 38.0 * k], "jump": [c.call(112, 196), 36.0 * k]}
	all["pause"] = [Vector2(D.size.x - 80 * k, 40 * k), 21.0 * k]
	if sling.tune(): all["whistle"] = [c.call(206, 158), 36.0 * k]
	elif sling.on: all["sling"] = [c.call(206, 158), 34.0 * k]
	if D.power.have: all["power"] = [c.call(300, 98), 36.0 * k]
	if B.on: all["duck"] = [c.call(292, 74), 34.0 * k]
	if D.can_eat(): all["borts"] = [c.call(300, 184), 31.0 * k]
	return D.pad.place(D.zaa.filter(all))
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		var p: Vector2 = D.to_l(ev.position)
		if not ev.pressed:
			D.press.erase(ev.index); D.grab.erase(ev.index)
			if ev.index == D.joy_id: D.joy_id = -1; D.joy = Vector2.ZERO
			return
		if D.zaa.tap(p): return
		var near := ""; var best := 1.3; var B: Dictionary = D.pad.live(buttons())
		for b in B: var r: float = p.distance_to(B[b][0]) / B[b][1]; if r < best: best = r; near = b
		if near == "" and D.pad.mouse: near = "hit"
		if near != "": D.press[ev.index] = near; do(near); return
		if D.joy_id < 0 and D.pad.mine(p): D.joy_id = ev.index; D.joy_at = p; D.joy = Vector2.ZERO
	elif ev is InputEventScreenDrag and ev.index == D.joy_id:
		var r: float = D.pad.reach(); var o: Vector2 = D.to_l(ev.position) - D.joy_at; D.joy = (o / r).limit_length(1.0)
		if o.length() > r * 1.35: D.joy_at += o.normalized() * (o.length() - r * 1.35)
	elif ev is InputEventKey and not ev.echo:
		var k: String = D.pad.act_of(ev); var a := k
		if a == "use": a = D.pad.pick()   # E: яг одоо байгаа нь (Исгэр эсвэл Чавх)
		elif a == "wind" and buttons().has("whistle"): a = "whistle"   # R бас исгэрнэ
		if not ev.pressed: D.press.erase("k" + k)
		elif a != "" and not a in ["up", "down", "left", "right", "bag"] and (a != "duck" or B.on): D.press["k" + k] = a; do(a)

# ---- дэлгэц
func draw(ui: Control) -> void:
	_paint(ui); if D.menu.on: D.own = true; D.menu.draw(ui); D.own = false
func _paint_boss(ui: Control, k: float, hint: String) -> void:
	var A: Vector2 = D.hud.mid(300 * k); var c := Vector2(A.x, 0); var F_: Dictionary = B.fell
	if haste_ > 0.0 or counter > 0.0 and dodged < 1.0: var a := clampf(haste_ * 3.0, 0.0, 1.0); ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0.20, 0.24, 0.34, 0.34 * a)); if a > 0.0 and D.zaa.brief("w:tugs", 1.6): D._text("Төгс бултлаа!", c + Vector2(0, 150 * k), 26, Color(1.0, 0.86, 0.45, a))
	if D.mhp > 0.0 and state == "fight":
		var w := A.y; D._text(D.foes.DATA[m.kind].name, c + Vector2(0, 16 * k), 15, Color(1, 0.90, 0.80)); D._gauge(Rect2(c + Vector2(-w / 2, 27 * k), Vector2(w, 10 * k)), D.mhp / full, Color(0.86, 0.22, 0.18))
		if D.over <= 0.0 and hint != "" and F_.is_empty(): D._text(hint, c + Vector2(0, 74 * k), 27, Color(0.70, 0.95, 0.50) if hint.ends_with("цохь!") else Color(1, 0.55, 0.3))
		if B.hidden and m.vanish > 0.5:
			var p: Vector3 = m.crown(); if B.hide_ > 1.0 and (D.cam.is_position_behind(p) or not Rect2(Vector2.ZERO, D.size).has_point(D.at(p))): var x: float = right().dot(to); var q := Vector2(D.size.x - 40 * k if x > 0.0 else 40 * k, D.size.y * 0.42); var s := signf(x) if x != 0.0 else 1.0; ui.draw_colored_polygon(PackedVector2Array([q + Vector2(16 * s, 0) * k, q + Vector2(-10 * s, -16) * k, q + Vector2(-10 * s, 16) * k]), Color(1, 0.30, 0.2))
	B.draw(ui, k)
	if B.flying() and not F_.won:   # модноос бултах тэмдэг: хугацаа нь цагираг болж багасна
		var q: float = clampf(F_.t / B.FLY, 0.0, 1.0); var p := Vector2(D.size.x * 0.70, D.size.y * 0.28); var g_: Array = D.pad.live(buttons()).get("dodge", []); if not g_.is_empty(): D.pad.aura(g_[0], g_[1] * (1.02 + 0.08 * sin(F_.real * 16.0)), Color(1, 0.80, 0.35))   # гар, хулганаар тоглоход дэлгэцийн товч байхгүй: шууд .dodge гэж авбал гаргасан хувилбар дээр тоглоом унадаг
		var z := 1.0 + 0.08 * sin(F_.real * 18.0); D.bi.glow(ui, p, 96 * k * z, Color(0.10, 0.05, 0.05, 0.9)); ui.draw_arc(p, 58 * k * z, -PI / 2, -PI / 2 + TAU * (1.0 - q), 48, Color(1, 0.42, 0.20), 7 * k, true); D.pad.icon(ui, "dodge", p, 40 * k)
		if D.zaa.brief("w:mod", 12.0): D._text("Бултах!", p + Vector2(0, 78 * k), 24, Color(1, 0.90, 0.62))
func _paint(ui: Control) -> void:
	var k: float = D.u()
	if state in ["in", "out"] or D.trans >= 0.25 and D.trans < 0.75: return
	for s in D.sparks: D.fx.spark(ui, s, k, 1.1)
	var cry: bool = plan.get("id", "") == "first" and plan.i == 0 and t < 2.6 and D.over <= 0.0   # анхны тулааны эхэнд зорилгыг нь хэлнэ
	var W: Dictionary = D.foes.DATA[m.kind]; var hint: String = HINT.get(m.act, "") if m.act != "rest" or m.t < 1.1 else ""; if prey_ and m.act.begins_with("wind"): hint = "Түүнийг цохь!"
	if B.on: hint = hint if B == B3 or m.act == "stun" else m.hint() if m.act in m.TELL or m.act in ["stuck", "stagger"] else ""
	hint = D.zaa.tell(hint, m.kind) if D.over <= 0.0 and D.mhp > 0.0 and state == "fight" and not (B.on and not B.fell.is_empty()) else ""   # сурсан бол гарахгүй (zaavar.gd)
	if not B.on and haste_ > 0.0: var a := clampf(haste_ * 3.0, 0.0, 1.0); ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0.20, 0.24, 0.34, 0.30 * a)); if D.zaa.brief("w:tugs", 1.6): D._text("Төгс бултлаа!", Vector2(D.size.x / 2, 150 * k), 26, Color(1.0, 0.86, 0.45, a))
	if B.on: _paint_boss(ui, k, hint)
	elif D.mhp > 0.0:
		var w: Vector3 = m.position + Vector3(0, W.tall + 0.08 + m.lift * 0.6, 0); var seen: bool = not D.cam.is_position_behind(w); var p: Vector2 = D.at(w) if seen else Vector2.INF
		if seen and Rect2(Vector2.ZERO, D.size).grow(-20 * k).has_point(p):
			p.y = maxf(p.y, 58 * k); D._gauge(Rect2(p - Vector2(36 * k, 6 * k), Vector2(72 * k, 8 * k)), D.mhp / full, Color(0.86, 0.30, 0.22))
			if D.over <= 0.0 and hint != "": D._text(hint, p - Vector2(0, (36 if m.act == "stun" else 24) * k), 22, Color(0.70, 0.95, 0.50) if hint.ends_with("цохь!") else Color(1, 0.55, 0.3))
			elif D.nums.is_empty() and not cry: D._text(W.name, p - Vector2(0, 18 * k), 13)
		else:   # мангас дэлгэцнээс гарвал захад нь сум
			var x: float = right().dot(to); var q := Vector2(D.size.x - 40 * k if x > 0.0 else 40 * k, D.size.y * 0.42); var s := signf(x) if x != 0.0 else 1.0; ui.draw_colored_polygon(PackedVector2Array([q + Vector2(16 * s, 0) * k, q + Vector2(-10 * s, -16) * k, q + Vector2(-10 * s, 16) * k]), Color(1, 0.42, 0.25))
	if pal and not D.cam.is_position_behind(pal.position): var q: Vector3 = pal.position + Vector3(0, D.foes.DATA[pal.kind].tall + 0.08 + pal.lift * 0.6, 0); var p: Vector2 = D.at(q); p.y = maxf(p.y, 58 * k); if Rect2(Vector2.ZERO, D.size).has_point(p): D._gauge(Rect2(p - Vector2(30 * k, 5 * k), Vector2(60 * k, 7 * k)), pal_hp / pal_full, Color(0.80, 0.42, 0.24))
	sling.draw_stars(ui); D.power.draw(ui)
	for n in D.nums: if not D.cam.is_position_behind(n[0]): D._text(n[1], D.at(n[0]) - Vector2(0, 46 * k * n[2]), n[4] if n.size() > 4 else 28, Color(n[3], 1.0 - smoothstep(0.55, 0.9, n[2])))
	if D.over > 0.5 and D.trans < 0.45 and not (D.mhp <= 0.0 and more()) and not (B.on and D.over < 0.9): D._text(("Яллаа!" if m.kind != "avarga" else "Зангилаа хагарлаа!") if D.mhp <= 0.0 else "Ялагдлаа", Vector2(D.size.x / 2, 92 * k), 40, D.YELLOW if D.mhp <= 0.0 else Color(0.85, 0.80, 0.95))
	if mire > 0.0 and D.over <= 0.0 and D.zaa.brief("w:tor", 10.0): D._text("Торонд орлоо! Бултаж тасал", Vector2(D.size.x / 2, D.size.y - 78 * k), 19, Color(0.92, 0.94, 1.0, minf(1.0, mire * 4.0)))   # мангасын дээрх сануулгатай давхцахгүй, доор
	if cry: D._text("Хүүг авар!", Vector2(D.size.x / 2, 92 * k), 34, Color(YELLOW_, 1.0 - smoothstep(2.0, 2.6, t)))
	if B.on and D.over > 0.0 and D.mhp <= 0.0: return   # сүүлийн цохилт: товчгүй, кино шиг
	D.ard.fight_draw(ui, plan); D.zaa.under(ui); var B_ := buttons(); D.pad.draw_all(ui, B_)
	D.hud.draw(ui)
	D.zaa.over(ui, B_)
	if D.menu.o.fps: D._text("%d FPS" % roundi(D.fps), Vector2(D.size.x * 0.5, 14 * k), 13)
