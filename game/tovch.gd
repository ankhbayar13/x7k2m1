# Удирдлага нэг дор: дэлгэцийн товч, joystick (хэмжээ, тод байдал, байрлал, зүүн гар), компьютерын гар, хулгана. D = demo.gd, хандах нь D.pad
# Дугуй бүрийг нэг шэйдэр, нэг удаагийн зурах дуудлагаар зурна (disc): кадр бүр шинэ хэлбэр үүсгэдэггүй тул утсанд хөнгөн.
# keys үнэн бол сүүлд гар, хулгана хөдөлсөн: дэлгэцийн товч алга болж, оронд нь товчлуурын нэр гарна. Хуруу хүрмэгц товчнууд буцаж ирнэ.
# Шинэ товч: demo.gd buttons()-д байрлал, доорх FILL-д өнгө, demo.gd NAME-д нэр. Гарын товчлуур нэмэх бол KEYS, WHAT.
extends Control
const YELLOW := Color(1.0, 0.85, 0.47)
const FILL := {"hit": Color(0.76, 0.20, 0.13, 0.95), "dodge": Color(0.15, 0.30, 0.66, 0.95), "duck": Color(0.42, 0.28, 0.17, 0.95), "jump": Color(0.16, 0.45, 0.24, 0.95), "bag": Color(0.13, 0.16, 0.22, 0.88), "sling": Color(0.68, 0.36, 0.10, 0.95), "whistle": Color(0.12, 0.42, 0.56, 0.95), "mirror": Color(0.66, 0.46, 0.10, 0.95), "power": Color(0.80, 0.50, 0.06, 0.95), "borts": Color(0.50, 0.20, 0.14, 0.95), "pause": Color(0.13, 0.16, 0.22, 0.88), "use": Color(0.66, 0.46, 0.10, 0.95)}
const FIXED := ["bag", "pause"]      # баруун дээд булангийнх: томордоггүй, зөөгддөггүй, компьютер дээр ч үлдэнэ
const KEYS := {"up": KEY_W, "down": KEY_S, "left": KEY_A, "right": KEY_D, "hit": KEY_J, "jump": KEY_SPACE, "dodge": KEY_SHIFT, "duck": KEY_C, "use": KEY_E, "sling": KEY_Q, "power": KEY_R, "borts": KEY_F, "bag": KEY_B, "pause": KEY_ESCAPE}
const WHAT := {"up": "Урагш", "down": "Хойш", "left": "Зүүн тийш", "right": "Баруун тийш", "hit": "Цохих", "jump": "Үсрэх", "dodge": "Бултах", "duck": "Суух", "use": "Ярих, хэрэглэх", "sling": "Чавх", "power": "Хүч", "borts": "Борц идэх", "bag": "Цүнх", "pause": "Цэс"}
const MORE := {KEY_K: "dodge", KEY_L: "duck", KEY_P: "pause", KEY_U: "use", KEY_I: "power"}   # өмнөх товчлуурууд: сул бол хэвээр ажиллана
const SHORT := {KEY_SPACE: "Зай", KEY_SHIFT: "Shift", KEY_ESCAPE: "Esc", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_TAB: "Tab", KEY_ENTER: "Enter", KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→", KEY_BACKSPACE: "⌫"}
const TOUCH := 9                     # хулганы товшилтыг ийм дугаартай хуруу болгоно
var D: Node
var L: Array = []; var was: Array = []; var glow := 1.0   # энэ кадрын дугуйнууд: [Rect2, src, өнгө]
var keys := false; var mouse := false; var touched := -9.0   # mouse: одоо боловсруулж буй хуруу нь хулгана
var edit := false; var held := ""; var grip := Vector2.ZERO  # байрлал засах горим
var white: ImageTexture

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE; var im := Image.create(2, 2, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE); white = ImageTexture.create_from_image(im); keys = not DisplayServer.is_touchscreen_available() and not OS.has_feature("mobile") and OS.has_feature("web")
	# UV-ийн бүхэл хэсэг: x хүрээний төрөл, y тод байдал 0..20
	var sh := Shader.new(); sh.code = "shader_type canvas_item; render_mode unshaded; void fragment(){ vec2 id = floor(UV); vec2 q = fract(UV) * 2. - 1.; float d = length(q); float px = max(fwidth(d), .002); float al = id.y * .05; vec4 c = COLOR; if (id.x < 4.){ float w = id.x < 1. ? .068 : (id.x < 2. ? .10 : (id.x < 3. ? .045 : 0.)); vec4 rim = id.x < 1. ? vec4(1., .85, .47, 1.) : (id.x < 2. ? vec4(.35, .20, .08, 1.) : vec4(1., .85, .47, .75)); c = mix(c, rim, id.x < 3. ? smoothstep(1. - w - px, 1. - w, d) : 0.); c.a *= 1. - smoothstep(1. - px * 1.5, 1., d); } COLOR = vec4(c.rgb, c.a * al); }"
	var m := ShaderMaterial.new(); m.shader = sh; material = m   # эхлээд код: дэлгэцийн шэйдэр гэдгээ мэдсэн байх ёстой
func open() -> void: L = []; glow = 1.0
func shut() -> void:   # зурах зүйл өөрчлөгдсөн үед л
	if L != was: was = L.duplicate(); queue_redraw()
func _draw() -> void: for q in was: draw_texture_rect_region(white, q[0], q[1], q[2], false, false)
# rim: 0 шар хүрээ, 1 бор хүрээ, 2 нимгэн шар, 3 хүрээгүй
func disc(p: Vector2, r: float, c: Color, rim := 3) -> void: L.append([Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), Rect2(rim * 2, roundi(20 * glow) * 2, 2, 2), c])
func dim(c: Color) -> void: L.append([Rect2(Vector2.ZERO, D.size), Rect2(8, 40, 2, 2), c])   # товчны доогуур бүрхүүл

# ---- тохиргоо
func o(k: String) -> Variant: return D.menu.o[k]
func side_() -> float: return -1.0 if o("left") else 1.0
func big() -> float: return minf(minf(o("bt_size"), (D.size.x / D.u() - 8.0) / 517.0), 1.13 if D.size.x <= 776.0 * D.u() else 9.0)   # өргөн биш дэлгэцэд (iPad) хоёр тал давхцахгүй
func home() -> Vector2:   # joystick-ийн суурь байр
	var k: float = D.u(); var z: float = clampf(big(), 0.9, 1.25); var p := Vector2(122 * k * z, D.size.y - 96 * k * z); if o("left"): p.x = D.size.x - p.x
	return _in(p + _moved("joy"), 58 * k * z)
func base_r() -> float: return 58.0 * D.u() * clampf(big(), 0.9, 1.25)
func reach() -> float: return 56.0 * D.u() / float(o("move"))   # joystick-ийг ийм хол чирэхэд бүтэн хурд
func quick() -> float: return clampf(o("move"), 0.6, 1.6)
func mine(p: Vector2) -> bool: return (p.x > D.size.x * 0.5) if home().x > D.size.x * 0.5 else (p.x < D.size.x * 0.5)   # joystick-ийн тал
func _moved(b: String) -> Vector2: var a: Variant = o("bt_at").get(b); return Vector2(a[0], a[1]) * D.u() if a is Array and a.size() == 2 else Vector2.ZERO
func _in(p: Vector2, r: float) -> Vector2: var m: float = 6.0 * D.u(); return Vector2(clampf(p.x, r + m, D.size.x - r - m), clampf(p.y, r + m, D.size.y - r - m))
func place(B: Dictionary) -> Dictionary:   # анхны байрлал -> тоглогчийн тохиргоогоор
	var z: float = big(); var S: Vector2 = D.size
	for b in B:
		if b in FIXED: continue
		var r: float = B[b][1] * z; var p: Vector2 = S + (B[b][0] - S) * z; if o("left"): p.x = S.x - p.x
		B[b] = [_in(p + _moved(b), r), r]
	return B
func live(B: Dictionary) -> Dictionary:   # хуруу, хулганаар дарагдах товчнууд
	if not keys: return B
	var out := {}; for b in B: if b in FIXED: out[b] = B[b]
	return out

# ---- гар, хулгана
func code(a: String) -> int: return int(o("keys").get(a, KEYS[a]))
func act_of(ev: InputEventKey) -> String:
	var c := int(ev.physical_keycode) if ev.physical_keycode != 0 else int(ev.keycode)
	for a in KEYS: if code(a) == c: return a
	return MORE.get(c, "")
func cap(a: String) -> String: var c := code(a); return "Хулгана" if a == "hit" and not o("keys").has("hit") else name_of(c)
func name_of(c: int) -> String: return SHORT.get(c, OS.get_keycode_string(c))
func vec() -> Vector2:   # сум, WASD
	var f := func(a: String, u: String) -> float: return 1.0 if Input.is_physical_key_pressed(code(a)) or Input.is_action_pressed(u) else 0.0
	return Vector2(f.call("right", "ui_right") - f.call("left", "ui_left"), f.call("down", "ui_down") - f.call("up", "ui_up")).limit_length(1.0)
func pick() -> String:   # E: энд хийх зүйл
	var B: Dictionary = D.buttons() if not D.f3.on else D.f3.buttons(); for b in ["mirror", "whistle", "use", "sling"]: if B.has(b): return b
	return ""
func set_keys(v: bool) -> void: if keys != v: keys = v; D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.ui.queue_redraw(); D.quest.queue_redraw()
func route(ev: InputEvent) -> bool:   # demo.gd _input эхэнд: true бол энд дууссан
	if ev is InputEventScreenTouch and not mouse: touched = Time.get_ticks_msec() * 0.001; set_keys(false); return false
	if ev is InputEventKey and ev.pressed: set_keys(true); return false
	if ev is InputEventMouse and (ev.device == InputEvent.DEVICE_ID_EMULATION or Time.get_ticks_msec() * 0.001 - touched < 1.0): return true   # хурууг хөтөч хулгана болгож давтсан
	if ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed: set_keys(true)
			var e := InputEventScreenTouch.new(); e.index = TOUCH; e.position = ev.position; e.pressed = ev.pressed; mouse = true; D._input(e); mouse = false
		elif ev.button_index == MOUSE_BUTTON_RIGHT and ev.pressed: set_keys(true); if D.quest.free_() or D.fight or D.f3.on: (D.f3 if D.f3.on else D).do("dodge")
		return true
	if ev is InputEventMouseMotion:
		if ev.button_mask & MOUSE_BUTTON_MASK_LEFT: var e := InputEventScreenDrag.new(); e.index = TOUCH; e.position = ev.position; e.relative = ev.relative; mouse = true; D._input(e); mouse = false
		return true
	return false

# ---- зурах: demo.gd, tul3.gd хоёулаа
func draw_all(ui: Control, B: Dictionary) -> void:
	if keys: _hints(ui, B); return
	glow = o("bt_alpha"); var c: Vector2 = D.joy_at if D.joy_id >= 0 else home(); var R := base_r(); disc(c, R, Color(0.07, 0.10, 0.12, 0.34), 2); disc(c + D.joy * R * 0.86, R * 0.44, Color(YELLOW, 0.95), 1)
	for b in B: _button(ui, b, B[b][0], B[b][1])
	glow = 1.0
func _button(ui: Control, b: String, p: Vector2, r0: float) -> void:
	var k: float = D.u(); var r: float = r0 * D.zaa.pop(b); var on: bool = D.press.values().has(b) or b == "duck" and D.low and not D.f3.on; var a: float = 1.0 if b in FIXED else maxf(o("bt_alpha"), 0.45); glow = 1.0 if b in FIXED else float(o("bt_alpha")); disc(p, r + 1.5 * k, FILL[b].lerp(Color.WHITE, 0.25) if on else FILL[b], 0)
	var z: float = r0 / (46.0 * k) if b == "hit" else r0 / (35.0 * k); D._text(D.NAME[b] if b != "use" else D.using().use(), p - Vector2(0, 5 * k if b == "sling" else 0.0), clampf((18 if b == "hit" else 14) * z, 10.0, 24.0), Color(1, 0.97, 0.9, a))
	match b:
		"bag": D.bag.draw_button(ui, p, r)
		"pause": D.menu.draw_button(ui, p)
		"sling": (D.f3.sling if D.f3.on else D.sling).draw_button(ui, p, r)
		"whistle":
			if D.fight: D.sling.draw_whistle(ui, p, r)
			else: D.signs.draw_whistle(ui, p, r)
		"power": D.power.draw_button(ui, p, r)
		"borts": ui.draw_arc(p, r + (5.0 + 3.0 * sin(Time.get_ticks_msec() * 0.006)) * k, 0, TAU, 40, Color(1, 0.92, 0.6, 0.9), 3 * k, true)
# компьютер: баруун доод буланд товчлуурын жижиг жагсаалт, хийх зүйлийнх нь дунд доор
func rows_(B: Dictionary) -> Array:
	var out := []; for b in ["borts", "power", "sling", "duck", "dodge", "jump", "hit"]: if B.has(b): out.append(b)
	return out
func spot_of(b: String, B: Dictionary) -> Vector2:   # заавар аль мөрийг заахыг асууна
	var k: float = D.u(); var M := rows_(B); var i := M.find(b); return Vector2(D.size.x - 74 * k, D.size.y - (22 + 27 * (M.size() - 1 - i)) * k) if i >= 0 else (B[b][0] if B.has(b) else Vector2.INF)
func list_box(B: Dictionary) -> Rect2: var k: float = D.u(); var n := rows_(B).size(); return Rect2(D.size.x - 196 * k, D.size.y - (12 + 27 * n) * k, 190 * k, (12 + 27 * n) * k)
func plate(ui: Control, s: String, p: Vector2, c := Color(0.95, 0.92, 0.84), z := 13.0) -> float:   # товчлуур: төв нь p, буцаах нь өргөн
	var k: float = D.u(); var w: float = maxf(24 * k, D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x + 14 * k); D.munkh._box(ui, Rect2(p.x - w / 2, p.y - 11.5 * k, w, 23 * k), c, Color(0.28, 0.20, 0.14), 1.5, 5); var f := int(z * k)
	ui.draw_string(D.font, Vector2(p.x - w / 2 + 7 * k if w > 24.5 * k else p.x - D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x / 2, p.y + f * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, Color(0.16, 0.10, 0.07)); return w
func _hints(ui: Control, B: Dictionary) -> void:
	var k: float = D.u(); for b in B: if b in FIXED: _button(ui, b, B[b][0], B[b][1])
	for b in rows_(B):
		var p := spot_of(b, B); var on: bool = D.press.values().has(b) or b == "duck" and D.low; var off: bool = b == "sling" and not (D.f3.sling if D.f3.on else D.sling).ready() or b == "power" and D.power.cool > 0.0
		var w := plate(ui, cap(b), p, Color(0.62, 0.60, 0.56) if off else (YELLOW if on else Color(0.95, 0.92, 0.84))); var f := int(13 * k); var tw: float = D.font.get_string_size(D.NAME[b], HORIZONTAL_ALIGNMENT_LEFT, -1, f).x; D._text(D.NAME[b], p - Vector2(w / 2 + tw / 2 + 8 * k, 0), 13, Color(1, 0.97, 0.9, 0.45 if off else 0.95))
	for b in ["mirror", "whistle", "use"]:
		if B.has(b): var s: String = D.NAME[b] if b != "use" else D.using().use(); var q := Vector2(D.size.x / 2, D.size.y - (62 if not D.fight else 74) * k); var tw: float = D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * k)).x; D.munkh._box(ui, Rect2(q.x - tw / 2 - 40 * k, q.y - 19 * k, tw + 62 * k, 38 * k), Color(0.09, 0.09, 0.12, 0.82), YELLOW, 2.0, 18); plate(ui, cap("use"), q - Vector2(tw / 2 + 18 * k, 0)); D._text(s, q + Vector2(14 * k, 0), 17); break
func say(s: String) -> String:   # зааврын өгүүлбэр компьютер дээр (zaavar.gd)
	var M := {"move": "%s %s %s %s дарж яв" % [cap("up"), cap("left"), cap("down"), cap("right")], "jump": "%s дарж модыг үсэрч дав" % cap("jump"), "bag": "%s дарж олсон зүйлээ өмс" % cap("bag"), "hit": "Хулганаар дараалан дарж цохь" if cap("hit") == "Хулгана" else "%s дараалан дарж цохь" % cap("hit"),
		"dodge": "Улаан зураас гарвал %s дарж булт" % cap("dodge"), "leap": "Цагираг гарвал %s дарж үсэр" % cap("jump"), "sling": "Хуяг нь хатуу. %s дарж чавхаар мануул" % cap("sling"), "duck": "Дээгүүр савахад %s дарж суу" % cap("duck")}
	return M.get(s, "")

# ---- байрлал засах: товчийг чирнэ (menu.gd «Товчийг зөөх»)
func sample() -> Dictionary:   # бүх товч нэг дор
	var k: float = D.u(); var c := func(x: float, y: float) -> Vector2: return Vector2(D.size.x - x * k, D.size.y - y * k)
	return place({"hit": [c.call(96, 86), 46.0 * k], "dodge": [c.call(200, 54), 34.0 * k], "duck": [c.call(184, 138), 34.0 * k], "jump": [c.call(98, 188), 36.0 * k], "sling": [c.call(194, 224), 33.0 * k], "power": [c.call(284, 96), 36.0 * k]})
func done_box() -> Rect2: var k: float = D.u(); return Rect2(D.size.x / 2 - 100 * k, 16 * k, 200 * k, 42 * k)
func touch_edit(p: Vector2, down: bool, moving: bool) -> bool:   # true бол дуусгав
	var B := sample(); var k: float = D.u()
	if moving:
		if held != "": var a: Vector2 = home() if held == "joy" else B[held][0]; var to := p - grip; var m := _moved(held) + to - a; _put(held, m)
	elif down:
		if done_box().grow(6 * k).has_point(p): return true
		var best := 1.25; held = ""
		for b in B: var r: float = p.distance_to(B[b][0]) / B[b][1]; if r < best: best = r; held = b; grip = p - B[b][0]
		if held == "" and p.distance_to(home()) < base_r(): held = "joy"; grip = p - home()
	else:
		if held != "": _settle(held); D.save.save_settings(D.menu.o); D.duu.play("tick")
		held = ""
	D.ui.queue_redraw(); return false
func _put(b: String, m: Vector2) -> void: var k: float = D.u(); o("bt_at")[b] = [snappedf(m.x / k, 0.5), snappedf(m.y / k, 0.5)]
func _rest(b: String) -> Array:   # бусад товч, самбар: [төв, радиус]
	var B := sample(); var k: float = D.u(); var out := [[Vector2(D.size.x - 80 * k, 50 * k), 34 * k], [Vector2(D.size.x - 148 * k, 40 * k), 24 * k]]; for q in B: if q != b: out.append(B[q])
	if b != "joy": out.append([home(), base_r()])
	return out
func _hit(b: String, p: Vector2, r: float) -> bool:
	for q in _rest(b): if p.distance_to(q[0]) < q[1] + r + 2.0 * D.u(): return true
	return D.quest.visible and Rect2(D.size.x / 2 - 130 * D.u(), D.size.y - 62 * D.u(), 250 * D.u(), 62 * D.u()).grow(r * 0.6).has_point(p)
func _settle(b: String) -> void:   # давхцвал хамгийн ойрын сул газар руу
	var k: float = D.u(); var at_: Vector2 = home() if b == "joy" else sample()[b][0]; var r: float = base_r() if b == "joy" else sample()[b][1]; if not _hit(b, at_, r): return
	for i in range(1, 60):
		for j in 24:
			var q := at_ + Vector2.from_angle(j * TAU / 24.0) * i * 5.0 * k; if q == _in(q, r) and not _hit(b, q, r): _put(b, _moved(b) + q - at_); return
	o("bt_at").erase(b)
func draw_edit(ui: Control) -> void:
	var k: float = D.u(); dim(Color(0.03, 0.02, 0.05, 0.60)); glow = o("bt_alpha"); disc(home(), base_r(), Color(0.07, 0.10, 0.12, 0.34), 2); disc(home(), base_r() * 0.44, Color(YELLOW, 0.95), 1); var B := sample()
	for b in B: disc(B[b][0], B[b][1] + 1.5 * k, FILL[b].lerp(Color.WHITE, 0.25) if held == b else FILL[b], 0); D._text(D.NAME[b], B[b][0], 14)
	glow = 1.0; var r := done_box(); D.munkh._box(ui, r, Color(0.62, 0.14, 0.12), YELLOW, 2.0, 14); D._text("Болсон", r.get_center(), 18); D._text("Товчоо чирж тохирох газартаа тавь", Vector2(D.size.x / 2, 80 * k), 16)
