# График, камерын туршилтын тайз. Аялах -> Ярих -> Тулаан. Жинхэнэ тоглоомоос (../game) тусдаа, түүнд нөлөөлөхгүй
extends Node3D
const Jangar := preload("res://d3/jangar3d.gd")
const Old := preload("res://d3/tseej3d.gd")
const Boss := preload("res://foe_boss.gd")
const TALK := [
	["old", "Удлаа шүү, удлаа. Цай хөрөх нь ээ.", "calm", ""],
	["hero", "Та намайг ирнэ гэж мэдэж байсан юм уу?", "wow", ""],
	["old", "Би ч олон юм мэднэ дээ. Харин чи өөрийгөө мэдэх үү?", "happy", ""],
	["hero", "Мангас миний сэлмээс л айсан. Надаас биш.", "sad", "self"],
	["old", "Эзэн нь унтаж байгааг сэлэм андахгүй ээ. Чи сэрвэл тэр ч сэрнэ.", "calm", "raise"],
	["hero", "Тэгвэл би яаж сэрэх юм?", "calm", "ask"],
	["old", "Өвлийн мөсийг цохиод хагалбал ус гарна. Цохиод хавар болгож чадахгүй дээ.", "happy", ""]]
const ASK := {   # Жангарын гарын дохио
	"ask": {"uarmL": Vector3(-30, 0, 16), "farmL": Vector3(-62, 0, 0), "uarmR": Vector3(-34, 0, -16), "farmR": Vector3(-62, 0, 0), "chest": Vector3(4, 0, 0)},
	"self": {"uarmL": Vector3(-20, -50, 10), "farmL": Vector3(-96, 0, 0)}}
var land: Node3D
var hero: Node3D
var old: Node3D
var foe: Node3D
var cam: Camera3D
var fx: Node3D
var ui: Control
var war: RefCounted
var gfx := preload("res://grafik.gd").new()
var mode := "travel"
var speaker := "old"
var line := -1
var busy := 0.0
var auto := Vector3.INF          # өөрөө алхаж очих цэг
var auto_yaw := 0.0
var away := false                # мангас түр харагдахгүй
var via := Vector3.INF           # хүнийг тойрч очих завсрын цэг
var npc: Vector3
var jt: Vector3
var foe_at: Vector3
var hands := true                # зураг авах үед false: товчгүй

func _ready() -> void:
	Engine.max_fps = 60
	land = preload("res://talbai.gd").new()
	add_child(land)
	gfx.grade(land.env)
	npc = land.at(land.data.npc[0], land.data.npc[1])
	jt = land.at(land.data.jt[0], land.data.jt[1])
	foe_at = land.at(land.data.foe[0], land.data.foe[1])
	hero = Jangar.new()
	old = Old.new()
	foe = Boss.new()
	for c in [hero, old]:
		add_child(c)
		c.land = land.height
	add_child(foe)
	foe.ground = land.height
	old.armed = true
	old.position = npc
	hero.position = land.at(land.data.start[0], land.data.start[1])
	hero.rotation.y = PI * 0.92
	foe.position = foe_at
	fx = preload("res://och.gd").new()
	add_child(fx)
	war = preload("res://tulaan.gd").new(self)
	cam = preload("res://camer.gd").new()
	cam.T = self
	cam.near = 0.08
	cam.far = 220.0
	add_child(cam)
	cam.current = true
	var top := CanvasLayer.new()
	add_child(top)
	ui = preload("res://ui.gd").new()
	ui.T = self
	top.add_child(ui)
	old.rotation.y = _yaw(jt - npc)
	foe.rotation.y = _yaw(Vector3(land.data.start[0], 0, land.data.start[1]) - foe_at)
	level(1)
	cam.cut("travel")
	cam.step(0.01)

func level(i: int) -> void:
	gfx.apply(i, get_viewport(), land)
	fx.level(gfx.bits)

static func _yaw(v: Vector3) -> float: return atan2(v.x, v.z)

func head(c: Node3D) -> Vector3: return c.position + Vector3(0, 0.88 * c.zoom, 0)

func near_old() -> bool: return hero.position.distance_to(npc) < 2.6
func near_foe() -> bool: return hero.position.distance_to(foe.position) < 5.4

# ---- горим солих
func travel() -> void:
	mode = "travel"
	auto = Vector3.INF
	line = -1
	hero.gesture({})
	old.gesture({})
	for c in [hero, old]:
		c.face.hush()
		c.face.mood = "calm"
		c.tip = Vector3.ZERO
	war.stop()
	cam.go("travel")

func talk(jump := false) -> void:
	if mode == "fight": war.stop()
	if jump and hero.position.distance_to(jt) > 5.0: hero.position = land.at(jt.x - 1.3, jt.z + 0.9)
	mode = "talk"
	line = -1
	busy = 0.55
	auto = jt
	via = land.at(npc.x - 0.25, npc.z + 1.05) if hero.position.x > npc.x - 0.45 else Vector3.INF
	auto_yaw = _yaw(npc - jt)
	if hero.armed: hero.act("sheath")
	speaker = "old"
	cam.go("talk")

func next() -> void:
	line += 1
	if line >= TALK.size():
		travel()
		return
	var L: Array = TALK[line]
	var who: Node3D = old if L[0] == "old" else hero
	var other: Node3D = hero if L[0] == "old" else old
	other.face.hush()
	who.face.mood = L[2]
	who.face.speak(L[1])
	other.gesture({})
	who.gesture((Old.POSE if L[0] == "old" else ASK).get(L[3], {}))
	if speaker != L[0]:
		speaker = L[0]
		cam.go("talk", 0.9)

func press() -> void:   # ярианы цонхыг товших
	if mode != "talk" or line < 0: return
	var who: Node3D = old if speaker == "old" else hero
	if who.face.talking and ui.shown < TALK[line][1].length(): ui.shown = 999.0
	else: next()

func fight(jump := false) -> void:
	travel()
	mode = "fight"
	war.start(jump)
	cam.go("fight")

# ---- кадр бүр
func _process(d: float) -> void:
	d = minf(d, 0.05)
	match mode:
		"travel": _walk(d, ui.stick, 0.0)
		"talk": _talk(d)
		"fight": war.step(d)
	if mode != "fight": war.idle(d)
	hero.position.y = land.height(hero.position.x, hero.position.z)
	cam.step(d)
	if mode == "talk" and cam.settled(): away = true   # яриан дээр ард нь мангас зогсохгүй
	elif mode == "fight" or mode == "travel" and cam.k > 0.45: away = false
	foe.visible = not away
	land.horizon(mode != "travel" or not cam.settled())
	var f: Array = []
	for s in ["footL", "footR"]:
		var p: Vector3 = hero.sk.global_transform * hero.sk.get_bone_global_pose(hero.rest[s]).origin
		f.append(Vector4(p.x, p.y, p.z, 0.13))
	land.step(d, cam.global_position, f)
	var swing: bool = hero.act_name in war.HIT and hero.act_t / hero.LEN[hero.act_name] > 0.16 and hero.act_t / hero.LEN[hero.act_name] < 0.72
	fx.step(d, cam.spot if mode == "travel" else hero.position, hero, swing)

func _walk(d: float, stick: Vector2, yaw: float) -> void:
	if auto != Vector3.INF:   # ярих байрандаа өөрөө очно
		if via != Vector3.INF and Vector2(via.x - hero.position.x, via.z - hero.position.z).length() < 0.30: via = Vector3.INF
		var g := (auto if via == Vector3.INF else via) - hero.position
		g.y = 0.0
		if via == Vector3.INF and g.length() < 0.06:
			auto = Vector3.INF
			stick = Vector2.ZERO
		else: stick = Vector2(g.x, g.z).normalized() * (clampf(g.length() * 1.6, 0.34, 0.85) if via == Vector3.INF else 0.85)
	var s := stick.length()
	var v := 0.0
	if s > 0.12: v = lerpf(0.55, 2.3, smoothstep(0.35, 0.95, s))
	hero.vel = move_toward(hero.vel, v, d * (9.0 if v > hero.vel else 11.0))
	if s > 0.12:
		var to := _yaw(Vector3(stick.x, 0, stick.y)) + yaw
		var was: float = hero.rotation.y
		hero.rotation.y = lerp_angle(was, to, 1.0 - exp(-d * 11.0))
		hero.turn = rad_to_deg(angle_difference(was, hero.rotation.y)) / maxf(d, 0.001)
	else: hero.turn = move_toward(hero.turn, 0.0, d * 900.0)
	hero.position += hero.global_basis.z.normalized() * hero.vel * d
	hero.position = land.push_out(hero.position, 0.20)
	for c in [[npc, 0.42], [foe.position, 0.95 if war.hp > 0.0 else 0.6]]:
		var o: Vector3 = hero.position - c[0]
		o.y = 0.0
		if o.length() < c[1] and o.length() > 0.001: hero.position = Vector3(c[0].x, 0, c[0].z) + o.normalized() * c[1]

func _talk(d: float) -> void:
	_walk(d, Vector2.ZERO, 0.0)
	if auto == Vector3.INF: hero.rotation.y = lerp_angle(hero.rotation.y, lerp_angle(auto_yaw, 0.0, 0.30), 1.0 - exp(-d * 7.0))
	old.rotation.y = lerp_angle(old.rotation.y, lerp_angle(_yaw(hero.position - npc), 0.0, 0.30), 1.0 - exp(-d * 5.0))
	hero.tip = hero.tip.lerp(Vector3(-3, -12, 0), 1.0 - exp(-d * 4.0))
	old.tip = old.tip.lerp(Vector3(2, 12, 0), 1.0 - exp(-d * 4.0))
	if line < 0:
		busy -= d
		if busy <= 0.0 and (auto == Vector3.INF or busy < -2.5): next()
