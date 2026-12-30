# Тулаан дахь Мөнх: Жангарын ард зогсож, «Чавх» товчоор чулуу харваж мангасыг мануулна (эзэн 2026-12-27-нд товчоор гэж шийдсэн). D = demo.gd
# Зөвхөн танилцсаны дараа (munkh.state == "follow"). Мангас Мөнхөд хүрэхгүй. Мангас цохих гэж байхад харвал цохилт нь тасарна: чулуу нисэх хооронд мангас саатна (slow()).
extends Node3D
const Arena := preload("res://arena.gd")
const Field := preload("res://field.gd")
# **Тоонууд түр.** n нэг тулаанд хэдэн чулуу; sec манарах хугацаа; dmg чулууны хор; cool дараагийн харвалт хүртэл
const DATA := {"small": {"n": 1, "sec": 2.5, "dmg": 4, "cool": 0.0}, "heree": {"n": 3, "sec": 3.0, "dmg": 6, "cool": 3.0}, "boss": {"n": 2, "sec": 2.0, "dmg": 8, "cool": 12.0}, "avarga": {"n": 2, "sec": 1.4, "dmg": 6, "cool": 14.0}}
const SONG := 0.95                   # Ойн аваргын 3-р үе: «Исгэр» дарснаас аварга зогсох хүртэл
const AGAIN := 9.0                   # дахин исгэрэх хүртэл (аварга 4 секунд зогсоно)
const BLOW := {"uarmR": Vector3(-46, 38, -8), "farmR": Vector3(-128, 0, 0), "handR": Vector3(-20, 0, 0), "uarmL": Vector3(-46, -38, 8), "farmL": Vector3(-128, 0, 0), "handL": Vector3(-20, 0, 0), "chest": Vector3(-6, 0, 0)}
const PULL := 0.26                   # чавхаа татах хугацаа
const FAST := 11.0                   # чулууны хурд
const LANE := -0.58                  # Жангарын цаана энэ шугамаар явна
const AIM := {"uarmR": Vector3(-88, 0, 4), "farmR": Vector3(-4, 0, 0), "handR": Vector3(0, 0, 0), "uarmL": Vector3(-88, -67, 5), "farmL": Vector3(-37, 0, 0), "handL": Vector3(0, 0, 0), "chest": Vector3(-3, 0, 0), "thighL": Vector3(-20, 0, 4), "shinL": Vector3(22, 0, 0), "thighR": Vector3(12, 0, -6), "shinR": Vector3(12, 0, 0), "footR": Vector3(-22, 0, 0)}
const CHEER := {"uarmL": Vector3(-168, 0, 12), "farmL": Vector3(-16, 0, 0), "uarmR": Vector3(-160, 0, -14), "farmR": Vector3(-20, 0, 0), "chest": Vector3(-8, 0, 0)}
var D: Node
var body: Node3D
var on := false                      # энэ тулаанд Мөнх байгаа эсэх
var left := 0; var cool := 0.0       # үлдсэн чулуу, хүлээх хугацаа
var pull := -1.0                     # татаж эхэлснээс хойш, -1 татаагүй
var fly := -1.0; var need := 0.3; var from := Vector3.ZERO; var stone: MeshInstance3D   # нисэж буй чулуу
var song := -1.0; var rest := 0.0    # исгэрээ
var mood_t := 0.0; var side := -1.0; var clock := 0.0; var note := ["", 9.0]
var home := Vector3.ZERO; var tail: Array = []
var lines := MeshInstance3D.new()    # сунасан резин, чулууны мөр

func _ready() -> void:
	body = D.munkh.body; lines.mesh = ImmediateMesh.new(); lines.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; void fragment(){ ALBEDO = COLOR.rgb; ALPHA = COLOR.a; }"); lines.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); add_child(lines)
	_strip([[Vector3.ZERO, Vector3.UP * 0.01, Color.WHITE], [Vector3.RIGHT * 0.01, Vector3.UP * 0.01, Color.WHITE]])   # шэйдэрийг эхэнд нь нэг зурж бэлдэнэ
func rule() -> Dictionary: return DATA.get(D.mob.kind, DATA.small)
func begin() -> void:   # foes.begin()-ий дараа
	on = D.munkh.state == "follow"; D.munkh.visible = on; pull = -1.0; fly = -1.0; tail.clear(); note = ["", 9.0]; left = rule().n if on else 0; cool = 0.0; song = -1.0; rest = 0.0; _clear(); if not on: return
	home = body.position; side = -1.0; body.land = Arena.flat; body.position = Vector3(_goal(), 0, LANE); body.rotation_degrees.y = 72.0; body.lift = 0.0; body.duck = 0.0; body.vel = 0.0; body.turn = 0.0; body.tip = Vector3.ZERO; body.spr.clear(); body.armed = true; feel("scared" if D.mob.big else "bold", 1.6)
func finish() -> void:   # ой руу буцна
	_drop(); _clear(); D.munkh.visible = true; if not on: return
	on = false; body.gesture({}); body.armed = false; body.land = Field.height; body.position = home; body.spr.clear(); body.vel = 0.0; body.duck = 0.0; body.tip = Vector3.ZERO; body.face.mood = "happy"; body.face.look = Vector2.ZERO; D.munkh.trail = [home]; D.munkh.run = Vector3.ZERO
func feel(m: String, sec: float) -> void: body.face.mood = m; mood_t = sec
func tune() -> bool: return on and D.mob.kind == "avarga" and D.mob.stage == 2   # чавх биш, исгэрээний үе
func whistle() -> void:
	if not tune() or song >= 0.0 or rest > 0.0 or D.over > 0.0 or D.mob.act in ["still", "flinch", "die"]: return
	song = 0.0; body.gesture(BLOW); body.armed = false; feel("wow", 1.6)
func can() -> bool: return D.mhp > 0.0 and not tune() and not D.mob.act in ["die", "roar", "jump", "tree", "wind_tree"] and not (D.f3.B.on and (D.f3.B.turn_ >= 0 or D.f3.B.hidden or D.f3.B.hide_ >= 0.0))   # архирах, агаарт үсрэх үед нь босс мэдрэхгүй
func busy() -> bool: return pull >= 0.0 or fly >= 0.0 or song >= 0.0
func ready() -> bool: return on and left > 0 and cool <= 0.0 and not busy()
func slow() -> float: return (0.35 if song >= 0.0 else 0.12) if busy() and D.mob.act.begins_with("wind") else 1.0
func shoot() -> void:
	if not ready(): return
	if D.mob.act == "stun": return
	if not can(): note = ["Одоо онохгүй", 0.0]; return
	left -= 1; pull = 0.0; body.gesture(AIM); feel("angry", 1.2)
func _goal() -> float: return clampf(D.hero.position.x + side * (0.60 if D.mob.big else 0.78), -D.foes.half - 0.35, D.foes.half + 0.35)
func _bone(b: String, p: Vector3) -> Vector3: return body.sk.global_transform * body.sk.get_bone_global_pose(body.rest[b]) * p

func step(d: float) -> void:
	if not on: return
	clock += d; note[1] += d; var h: Node3D = D.hero; var m: Node3D = D.mob; var gap: float = h.position.x - m.position.x; if absf(gap) > 0.5 and not busy(): side = signf(gap)
	if not busy() and cool > 0.0: cool = maxf(0.0, cool - d)
	# Жангарын ард зогсоно; харваж байхдаа хөдлөхгүй
	var to := _goal() - body.position.x; var v := 0.0; if not busy() and D.over <= 0.0 and (absf(to) > 0.22 or absf(body.vel) > 0.1 and absf(to) > 0.05): v = clampf(to * 4.0, -2.7, 2.7)
	var now := move_toward(body.vel * body.zoom * signf(body.global_basis.z.x), v, d * 11.0); body.position.x += now * d; var still := absf(now) < 0.25
	var face: float = (90.0 if now > 0.0 else -90.0) if not still else (72.0 if m.position.x > body.position.x else -72.0); var old: float = body.rotation_degrees.y; body.rotation.y = lerp_angle(body.rotation.y, deg_to_rad(face), 1.0 - exp(-d * 12.0)); body.turn = wrapf(body.rotation_degrees.y - old, -180, 180) / maxf(d, 0.001); body.vel = absf(now) / body.zoom
	_song(d, m)
	_act(d, m); _mood(d, m); body.step(d); _draw_lines(m)
func _song(d: float, m: Node3D) -> void:   # исгэрээ
	rest = maxf(0.0, rest - d)
	if song >= 0.0:
		song += d; if D.over > 0.0: song = -1.0
		elif song >= SONG:
			if m.act in ["roar"]: song = SONG   # архирч дуусахыг хүлээнэ
			else: song = -1.0; rest = AGAIN; m.lull(); feel("wow", 1.2)
func _mood(d: float, m: Node3D) -> void:
	if mood_t > 0.0: mood_t -= d
	elif D.over > 0.0:
		if D.mhp <= 0.0 and m.kind == "avarga": feel("wow", 9.0); body.gesture({})
		elif D.mhp <= 0.0: feel("laugh", 9.0); body.gesture(CHEER)
		else: feel("cry", 9.0); body.gesture({})
	elif not busy():
		body.gesture({}); var s := "bold"
		if m.act == "stun": s = "happy"
		elif m.act.begins_with("wind"): s = "wow"
		elif D.hero.act_name == "hurt": s = "scared"
		body.face.mood = s
	body.duck = move_toward(body.duck, 0.45 if m.big and m.act in ["roar", "high", "jump"] and not busy() else 0.0, d * 5.0)
func _act(d: float, m: Node3D) -> void:
	if D.over > 0.0 and pull >= 0.0: pull = -1.0; left += 1
	if pull >= 0.0:
		pull += d
		if pull >= PULL:
			pull = -1.0; from = _pouch(); need = clampf(from.distance_to(_target(m)) / FAST, 0.12, 0.42); fly = 0.0; tail = [from]; stone = D.foes._thing("stone", from, 1.25); mood_t = 0.5
	if fly < 0.0: return
	fly += d; var f := minf(1.0, fly / need); var p := from.lerp(_target(m), f) + Vector3(0, 0.10 * sin(f * PI), 0); stone.position = p; stone.rotation += Vector3(9, 5, 14) * d; tail.append(p); if tail.size() > 7: tail.pop_front()
	if f < 1.0: return
	_drop()
	if not can() or D.over > 0.0: left += 1; cool = 1.0; note = ["Оносонгүй", 0.0]; return   # чулуу нь буцаж тоологдоно
	var cut: bool = m.act.begins_with("wind"); cool = rule().cool; D.foes.daze(rule().sec * (D.Bag.I.HEAVY if D.bag.have.has("chuluu") else 1.0), rule().dmg, p); note = ["Тасаллаа!" if cut else "Оносон!", 0.0]; feel("happy", 1.1); body.gesture(CHEER)
func _drop() -> void:
	if fly >= 0.0: fly = -1.0; stone.queue_free(); stone = null
	pull = -1.0; tail.clear()
func _target(m: Node3D) -> Vector3: return m.crown() - Vector3(0, 0.30 if m.big else 0.12, 0) + Vector3(signf(body.position.x - m.position.x) * (0.25 if m.big else 0.10), 0, 0)
func _pouch() -> Vector3: return _bone("handL", Vector3(0, -0.05, 0.02))

# ---- сунасан резин, чулууны мөр
func _clear() -> void: (lines.mesh as ImmediateMesh).clear_surfaces()
func _strip(q: Array) -> void:   # [нэг ирмэг, нөгөө ирмэг, өнгө] ...
	var m: ImmediateMesh = lines.mesh; m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for w in q: for i in 2: m.surface_set_color(w[2]); m.surface_add_vertex(w[i])
	m.surface_end()
func _line(a: Vector3, b: Vector3, r: float, c: Color) -> void:
	var n: Vector3 = (b - a).cross(D.cam.global_basis.z).normalized() * r; _strip([[a - n, a + n, c], [b - n, b + n, c]])
func _draw_lines(_m: Node3D) -> void:
	_clear()
	if pull > 0.05:
		var p := _pouch()
		for s in [-1.0, 1.0]: var q := _bone("handR", Vector3(0.012 + s * 0.0425, -0.047, 0.092)); var z: Vector3 = D.cam.global_basis.z * 0.006; _line(q, p, 0.0070, Color(0.20, 0.10, 0.04)); _line(q + z, p + z, 0.0042, Color(1.0, 0.72, 0.28))
	if tail.size() > 1:
		var q := []; for i in tail.size(): var a: Vector3 = tail[i]; var g: Vector3 = tail[maxi(i, 1)] - tail[maxi(i, 1) - 1]; var n: Vector3 = g.cross(D.cam.global_basis.z).normalized() * 0.032 * i / tail.size(); q.append([a - n, a + n, Color(1.0, 0.93, 0.72, 0.75 * i / tail.size())])
		_strip(q)

# ---- товчны чулуу, манарсан мангасын толгой дээрх од
func draw_whistle(ui: Control, p: Vector2, r: float) -> void:
	var k: float = D.u(); var m: Node3D = D.mob; var can_: bool = song < 0.0 and rest <= 0.0 and not m.act in ["still", "flinch", "die"]
	if can_: ui.draw_arc(p, r + (6.0 + 3.0 * sin(clock * 9.0)) * k, 0, TAU, 48, Color(0.75, 0.95, 1.0, 0.9), 4 * k, true)
	else: ui.draw_circle(p, r, Color(0.05, 0.05, 0.07, 0.5)); if rest > 0.0: ui.draw_arc(p, r - 5 * k, -PI / 2, -PI / 2 + TAU * (1.0 - rest / AGAIN), 40, Color(1, 0.97, 0.9, 0.85), 4 * k, true)
func draw_song(ui: Control) -> void:   # исгэрээний долгион: Мөнхийн амнаас
	if song < 0.0: return
	var k: float = D.u(); var p: Vector2 = D.at(body.position + Vector3(0, 0.66, 0)); var q: Vector2 = D.at(D.mob.position + Vector3(0, 1.8, 0)); var a: float = (q - p).angle()
	for i in 4: var f := fposmod(song * 1.6 + i * 0.25, 1.0); ui.draw_arc(p, (16.0 + 150.0 * f) * k, a - 0.55, a + 0.55, 20, Color(0.78, 0.96, 1.0, (1.0 - f) * 0.9), 4.0 * k * (1.0 - 0.5 * f), true)
func draw_button(ui: Control, p: Vector2, r: float) -> void:
	var k: float = D.u(); var n: int = rule().n
	if ready() and can() and D.mob.act.begins_with("wind"): ui.draw_arc(p, r + (6.0 + 3.0 * sin(clock * 14.0)) * k, 0, TAU, 48, Color(1, 0.97, 0.8, 0.9), 4 * k, true)   # одоо харвал цохилтыг нь тасална
	if not ready(): ui.draw_circle(p, r, Color(0.05, 0.05, 0.07, 0.55))
	if cool > 0.0 and left > 0 and not busy(): ui.draw_arc(p, r - 5 * k, -PI / 2, -PI / 2 + TAU * (1.0 - cool / maxf(rule().cool, 1.0)), 40, Color(1, 0.97, 0.9, 0.85), 4 * k, true)
	for i in n: var q := p + Vector2((i - (n - 1) / 2.0) * 15.0, 17.0) * k; ui.draw_circle(q, 5.5 * k, Color(0.12, 0.07, 0.06)); ui.draw_circle(q, 4.0 * k, Color(0.80, 0.77, 0.72) if i < left else Color(0.34, 0.28, 0.25))
	if note[1] < 1.0: D._text(note[0], p - Vector2(0, r + 15 * k), 15, Color(1, 0.97, 0.9, 1.0 - smoothstep(0.7, 1.0, note[1])))
func draw_stars(ui: Control) -> void:
	draw_song(ui); var m: Node3D = D.mob; if m.act != "stun" or m.t < 0.12 or D.mhp <= 0.0: return
	var k: float = D.u(); var big: bool = m.big; var rx: float = 0.40 if big else 0.22; var c: Vector3 = m.crown(); var fade: float = 1.0 if m.daze > 0.6 or fposmod(m.daze, 0.2) > 0.08 else 0.35; var L := []
	for i in 3: var a: float = clock * 5.0 + i * TAU / 3; L.append([sin(a), c + Vector3(cos(a) * rx, sin(a * 2.0) * 0.015, sin(a) * rx), i])
	L.sort_custom(func(x, y): return x[0] < y[0])
	for w in L:
		var p: Vector2 = D.at(w[1]); var r: float = (12.5 if big else 9.5) * k * (1.0 + 0.24 * w[0]); var P := PackedVector2Array(); for i in 11: P.append(p + Vector2.from_angle(i * PI / 5 - PI / 2 + clock * 2.0) * r * (1.0 if i % 2 == 0 else 0.46))
		ui.draw_colored_polygon(P.slice(0, 10), Color(1.0, 0.84, 0.22, fade)); ui.draw_polyline(P, Color(0.30, 0.14, 0.04, fade), 2.0 * k, true)
