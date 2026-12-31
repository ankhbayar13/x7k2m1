# Дэлгэц: joystick, товчнууд, ярианы цонх, амь, 3 камерын товч, график, fps. Бүгд зурж хийсэн, олон хуруу зэрэг ажиллана
extends Control
const GOLD := Color(1.0, 0.85, 0.47)
const CREAM := Color(1.0, 0.965, 0.89)
const NAVY := Color(0.045, 0.075, 0.17)
var T: Node3D
var stick := Vector2.ZERO
var stick_id := -1
var stick_at := Vector2.ZERO
var keys := {}                   # товч -> хурууны дугаар
var shown := 0.0
var line := -1
var fps := 60.0
var info := ""
var tick := 0.0
var font: Font
var pc := not OS.has_feature("mobile")   # компьютерт товчлуурын нэр гарна
var base := Vector2.ZERO
var warn := ""
var safe := Vector2.ZERO         # дэлгэцийн онгорхой (камерын нүх)

func _ready() -> void:
	size = get_viewport_rect().size
	get_viewport().size_changed.connect(func() -> void: size = get_viewport_rect().size)
	mouse_filter = MOUSE_FILTER_IGNORE
	font = ThemeDB.fallback_font
	if pc and OS.has_feature("template"): DisplayServer.window_set_mode.call_deferred(DisplayServer.WINDOW_MODE_MAXIMIZED)
	var a := DisplayServer.get_display_safe_area()
	var w := DisplayServer.window_get_size()
	if RenderingServer.get_current_rendering_method() != "mobile": warn = "Mobile renderer асаагүй: зураг утсныхаас өөр байна"
	if OS.has_feature("mobile") and w.x > 0: safe = Vector2(maxf(a.position.x, w.x - a.end.x) / w.x * 1280.0, 0)

func buttons() -> Array:   # [нэр, бичиг, төв, радиус, өнгө]
	var W := size
	var x := W.x - 40.0 - safe.x
	var out: Array = []
	match T.mode:
		"travel":
			if T.near_old(): out.append(["talk", "Ярих", Vector2(x - 78, W.y - 118), 74.0, Color(0.10, 0.44, 0.26)])
			elif T.near_foe(): out.append(["fight", "Тулалдах", Vector2(x - 78, W.y - 118), 74.0, Color(0.72, 0.16, 0.12)])
		"fight":
			if T.war.over == "":
				out.append(["hit", "Цохих", Vector2(x - 80, W.y - 118), 78.0, Color(0.72, 0.16, 0.12)])
				out.append(["dodge", "Бултах", Vector2(x - 232, W.y - 78), 58.0, Color(0.13, 0.27, 0.62)])
			elif T.war.over_t > 1.2:
				out.append(["fight", "Дахин тулалдах", Vector2(W.x / 2 - 130, W.y - 80), 0.0, Color(0.72, 0.16, 0.12)])
				out.append(["travel", "Буцах", Vector2(W.x / 2 + 130, W.y - 80), 0.0, Color(0.13, 0.27, 0.62)])
		"talk": out.append(["travel", "Алгасах", Vector2(x - 76, 168), 0.0, NAVY])
	for i in 3:   # камер шууд солих
		var m: String = ["travel", "talk", "fight"][i]
		out.append(["go_" + m, ["Аялах", "Ярих", "Тулаан"][i], Vector2(96 + safe.x + i * 132, 40), -1.0, Color(0.55, 0.36, 0.10) if T.mode == m else NAVY])
	for i in 3: out.append(["gfx%d" % i, T.gfx.NAMES[i], Vector2(x - 316 + i * 118, 40), -2.0, Color(0.55, 0.36, 0.10) if T.gfx.level == i else NAVY])
	return out

func _box(b: Array) -> Rect2:
	var w := 224.0 if b[3] == 0.0 else (122.0 if b[3] == -1.0 else 108.0)
	var h := 60.0 if b[3] == 0.0 else 48.0
	if b[0] == "travel" and T.mode == "talk": w = 140.0; h = 48.0
	return Rect2(b[2] - Vector2(w, h) / 2, Vector2(w, h))

func _hit(p: Vector2) -> String:
	for b in buttons():
		if b[3] > 0.0 and p.distance_to(b[2]) < b[3] + 10.0: return b[0]
		if b[3] <= 0.0 and _box(b).grow(6).has_point(p): return b[0]
	return ""

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var p: Vector2 = e.position
		if e.pressed:
			var b := _hit(p)
			if b != "":
				keys[b] = e.index
				_press(b)
			elif T.mode == "talk": T.press()
			elif pc and T.mode == "fight" and p.distance_to(base) > 125.0: T.war.attack()
			elif p.x < size.x * 0.5 and stick_id < 0:
				stick_id = e.index
				stick_at = p
				stick = Vector2.ZERO
		else:
			if e.index == stick_id:
				stick_id = -1
				stick = Vector2.ZERO
			for k in keys.keys(): if keys[k] == e.index: keys.erase(k)
	elif e is InputEventScreenDrag and e.index == stick_id:
		stick = ((e.position - stick_at) / 82.0).limit_length(1.0)
		var over: float = (e.position - stick_at).length() - 105.0
		if over > 0.0: stick_at += (e.position - stick_at).normalized() * over
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT: _press("dodge")
	elif e is InputEventKey and e.pressed and not e.echo:   # компьютерт
		match e.physical_keycode:
			KEY_1: _press("go_travel")
			KEY_2: _press("go_talk")
			KEY_3: _press("go_fight")
			KEY_F1, KEY_F2, KEY_F3: T.level(e.physical_keycode - KEY_F1)
			KEY_J: _press("hit")
			KEY_K: _press("dodge")
			KEY_SPACE: _press("dodge") if T.mode == "fight" else _act()
			KEY_E, KEY_ENTER: _act()
			KEY_F11:
				var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _act() -> void:   # E: ойрын хүн, дайсантай нь тохирох үйлдэл
	if T.mode == "talk": T.press()
	elif T.mode == "fight":
		if T.war.over != "" and T.war.over_t > 1.2: _press("fight")
	elif T.near_old(): _press("talk")
	elif T.near_foe(): _press("fight")

func _key_of(b: String) -> String:
	if not pc: return ""
	return {"talk": "E", "fight": "E", "hit": "J", "dodge": "K", "go_travel": "1", "go_talk": "2", "go_fight": "3", "gfx0": "F1", "gfx1": "F2", "gfx2": "F3"}.get(b, "")

func _press(b: String) -> void:
	match b:
		"talk": T.talk()
		"fight": T.fight(T.mode == "fight")
		"travel", "go_travel": T.travel()
		"go_talk": T.talk(true)
		"go_fight": T.fight(true)
		"hit": if T.mode == "fight": T.war.attack()
		"dodge": if T.mode == "fight": T.war.dodge()
	if b.begins_with("gfx"): T.level(int(b[3]))

func _process(d: float) -> void:
	if stick_id < 0:
		var on := func(a: Key, b: Key) -> float: return 1.0 if Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b) else 0.0
		stick = Vector2(on.call(KEY_D, KEY_RIGHT) - on.call(KEY_A, KEY_LEFT), on.call(KEY_S, KEY_DOWN) - on.call(KEY_W, KEY_UP)).limit_length(1.0)
		if Input.is_physical_key_pressed(KEY_SHIFT): stick *= 0.5   # алхах
	if T.line != line:
		line = T.line
		shown = 0.0
	shown += d * 34.0
	fps = lerpf(fps, 1.0 / maxf(d, 0.001), 0.06)
	tick -= d
	if tick <= 0.0:
		tick = 0.5
		info = "%d fps" % roundi(fps)
	queue_redraw()

func _text(s: String, at: Vector2, z: int, c: Color, mid := true, edge := 5) -> void:
	var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x
	var p := at - Vector2(w / 2 if mid else 0.0, -z * 0.36)
	if edge > 0: draw_string_outline(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, edge, Color(0.03, 0.03, 0.06, 0.85))
	draw_string(font, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, z, c)

func _panel(r: Rect2, c: Color, border := GOLD, w := 2, round_ := 12) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = border
	s.set_border_width_all(w)
	s.set_corner_radius_all(round_)
	s.anti_aliasing = true
	draw_style_box(s, r)

func _draw() -> void:
	if not T.hands: return
	for b in buttons():
		var down: bool = keys.has(b[0])
		if b[3] > 0.0:
			var r: float = b[3] * (0.94 if down else 1.0)
			draw_circle(b[2], r, Color(b[4], 0.86), true, -1.0, true)
			draw_circle(b[2], r, GOLD, false, 3.0, true)
			_text(b[1], b[2], int(b[3] * (0.36 if b[1].length() < 7 else 0.30)), CREAM)
		else:
			var q := _box(b)
			_panel(q, Color(b[4], 0.82), Color(GOLD, 0.9 if b[3] == 0.0 else 0.55), 2, 14)
			_text(b[1], b[2], 25 if b[3] == 0.0 else 21, CREAM, true, 0)
		var key := _key_of(b[0])
		if key != "":
			var at: Vector2 = b[2] + (Vector2(0, b[3] * 0.62) if b[3] > 0.0 else Vector2(0, 40 if b[3] < 0.0 else 44))
			_text(key, at, 19 if b[3] > 0.0 else 17, Color(GOLD, 0.95), true, 6)
	if pc and T.mode == "travel": _text("F11: бүтэн дэлгэц", Vector2(size.x - 40 - safe.x - 250, 104), 17, Color(CREAM, 0.85), false, 4)
	if warn != "": _text(warn, Vector2(size.x / 2, size.y - 24), 20, Color(1, 0.5, 0.4))
	_text(info, Vector2(size.x - 40 - safe.x - 366, 104), 24, Color(0.75, 1.0, 0.65) if fps > 50 else (GOLD if fps > 27 else Color(1, 0.5, 0.4)), false)
	if T.mode != "talk" and T.war.over == "":
		base = Vector2(170 + safe.x, size.y - 160)
		var c := stick_at if stick_id >= 0 else base
		if pc: _text("WASD", c + Vector2(0, 116), 19, Color(GOLD, 0.95), true, 6)
		draw_circle(c, 92, Color(0.05, 0.07, 0.10, 0.30), true, -1.0, true)
		draw_circle(c, 92, Color(GOLD, 0.55), false, 2.5, true)
		draw_circle(c + stick * 60.0, 36, Color(1.0, 0.85, 0.47, 0.85), true, -1.0, true)
	if T.mode == "fight": _war()
	if T.mode == "talk" and line >= 0: _talk()

func _bar(r: Rect2, k: float, c: Color) -> void:
	_panel(r.grow(3), Color(0.03, 0.04, 0.08, 0.80), Color(GOLD, 0.7), 2, 8)
	if k > 0.0: draw_rect(Rect2(r.position, Vector2(r.size.x * k, r.size.y)), c)

func _war() -> void:
	var w: RefCounted = T.war
	_text("Урт цагаан мангас", Vector2(size.x / 2, 96), 22, CREAM)
	_bar(Rect2(size.x / 2 - 210, 114, 420, 13), w.hp / w.FULL, Color(0.80, 0.22, 0.14))
	_text("Жангар", Vector2(38 + safe.x, 140), 20, CREAM, false)
	_bar(Rect2(118 + safe.x, 134, 240, 13), w.me / 100.0, Color(0.38, 0.68, 0.28))
	for n in w.numbers:
		if T.cam.is_position_behind(n[0]): continue
		_text(n[1], T.cam.unproject_position(n[0]) - Vector2(0, n[2] * 60.0), 34, Color(n[3], clampf((0.8 - n[2]) * 4.0, 0, 1)))
	if w.over != "" and w.over_t > 0.5: _text("Яллаа!" if w.over == "win" else "Дахиад оролдоорой", Vector2(size.x / 2, size.y * 0.36), 52, GOLD, true, 10)

func _talk() -> void:
	var w := minf(size.x - 200.0, 940.0)
	var r := Rect2((size.x - w) / 2, size.y - 176, w, 150)
	_panel(r, Color(NAVY, 0.90), GOLD, 3, 16)
	_panel(r.grow(-7), Color(0, 0, 0, 0), Color(GOLD, 0.30), 1, 11)
	var name_ := "Алтанцээж" if T.speaker == "old" else "Жангар"
	var nw := font.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x + 56
	_panel(Rect2(r.position + Vector2(36, -24), Vector2(nw, 46)), Color(0.10, 0.18, 0.42), GOLD, 3, 12)
	_text(name_, r.position + Vector2(36 + nw / 2, -1), 26, GOLD, true, 0)
	var s: String = T.TALK[line][1]
	var z := 31
	var rows := _wrap(s, z, w - 90)
	var left := int(shown)
	for i in rows.size():
		var q: String = rows[i]
		_text(q.substr(0, clampi(left, 0, q.length())), r.position + Vector2(45, 92 + (i - (rows.size() - 1) * 0.5) * 42 - 8), z, CREAM, false, 0)
		left -= q.length() + 1
	if shown > s.length():
		var a := 0.55 + 0.45 * sin(Time.get_ticks_msec() * 0.006)
		var p := r.end - Vector2(38, 30)
		draw_colored_polygon(PackedVector2Array([p + Vector2(-11, -7), p + Vector2(11, -7), p + Vector2(0, 8)]), Color(GOLD, a))

func _wrap(s: String, z: int, w: float) -> PackedStringArray:
	var out: PackedStringArray = []
	var c := ""
	for x in s.split(" "):
		var n: String = x if c == "" else c + " " + x
		if c != "" and font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > w:
			out.append(c)
			c = x
		else: c = n
	out.append(c)
	return out
