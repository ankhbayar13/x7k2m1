# Удирдлага нэг дор: дэлгэцийн товч, joystick (хэмжээ, тод байдал, байрлал, зүүн гар), компьютерын гар, хулгана. D = demo.gd, хандах нь D.pad
# Дугуй бүрийг нэг шэйдэр, нэг удаагийн зурах дуудлагаар зурна (disc): кадр бүр шинэ хэлбэр үүсгэдэггүй тул утсанд хөнгөн.
# keys үнэн бол сүүлд гар, хулгана хөдөлсөн: дэлгэцийн товч алга болж, оронд нь товчлуурын нэр гарна. Хуруу хүрмэгц товчнууд буцаж ирнэ.
# Шинэ товч: demo.gd buttons()-д байрлал, доорх FILL-д өнгө, demo.gd NAME-д нэр. Гарын товчлуур нэмэх бол KEYS, WHAT.
extends Control
const YELLOW := Color(1.0, 0.85, 0.47)
const FILL := {"hit": Color(0.76, 0.20, 0.13, 0.95), "dodge": Color(0.15, 0.30, 0.66, 0.95), "duck": Color(0.42, 0.28, 0.17, 0.95), "jump": Color(0.16, 0.45, 0.24, 0.95), "bag": Color(0.13, 0.16, 0.22, 0.88), "sling": Color(0.68, 0.36, 0.10, 0.95), "whistle": Color(0.12, 0.42, 0.56, 0.95), "mirror": Color(0.66, 0.46, 0.10, 0.95), "power": Color(0.80, 0.50, 0.06, 0.95), "borts": Color(0.50, 0.20, 0.14, 0.95), "pause": Color(0.13, 0.16, 0.22, 0.88), "use": Color(0.66, 0.46, 0.10, 0.95), "wind": Color(0.12, 0.42, 0.56, 0.95)}
const ICON := ["hit", "dodge", "jump", "duck", "sling", "whistle", "power", "borts", "use", "mirror", "bag", "pause"]   # эзний зурсан дүрсний хуудас (env/tovch.bin, tools/build_tovch.py) дахь дараалал, 4x3 нүд. Файл байхгүй бол өнгөт зөөлөн дугуй хэвээр
const FIXED := ["pause"]             # баруун дээд булангийнх: томордоггүй, зөөгддөггүй, компьютер дээр ч үлдэнэ
const KEYS := {"up": KEY_W, "down": KEY_S, "left": KEY_A, "right": KEY_D, "hit": KEY_J, "jump": KEY_SPACE, "dodge": KEY_SHIFT, "duck": KEY_C, "use": KEY_E, "sling": KEY_1, "borts": KEY_2, "wind": KEY_R, "bag": KEY_B, "pause": KEY_ESCAPE}
const WHAT := {"up": "Урагш", "down": "Хойш", "left": "Зүүн тийш", "right": "Баруун тийш", "hit": "Цохих", "jump": "Үсрэх", "dodge": "Бултах", "duck": "Суух", "use": "Ярих, хэрэглэх", "sling": "Чавх", "borts": "Борц идэх", "wind": "Салхи дуудах", "bag": "Цүнх", "pause": "Цэс"}
const MORE := {KEY_K: "dodge", KEY_L: "duck", KEY_P: "pause", KEY_U: "use", KEY_Q: "sling", KEY_F: "borts", KEY_KP_1: "sling", KEY_KP_2: "borts"}   # өмнөх товчлуурууд: сул бол хэвээр ажиллана
const HELP := ["sling", "borts"]     # туслах зүйлс ҮРГЭЛЖ тоон товчлуурт (эзэн 2027-01-01): 1, 2, дараагийнх нь 3, 4... Дэлгэцийн жижиг дүрс дээр тоо нь үлдэнэ
const SHORT := {KEY_SPACE: "Зай", KEY_SHIFT: "Shift", KEY_ESCAPE: "Esc", KEY_CTRL: "Ctrl", KEY_ALT: "Alt", KEY_TAB: "Tab", KEY_ENTER: "Enter", KEY_UP: "↑", KEY_DOWN: "↓", KEY_LEFT: "←", KEY_RIGHT: "→", KEY_BACKSPACE: "⌫"}
const TOUCH := 9                     # хулганы товшилтыг ийм дугаартай хуруу болгоно
var D: Node
var L: Array = []; var was: Array = []; var glow := 1.0   # энэ кадрын дугуйнууд: [Rect2, src, өнгө]
var keys := false; var mouse := false; var touched := -9.0   # mouse: одоо боловсруулж буй хуруу нь хулгана
var edit := false; var held := ""; var grip := Vector2.ZERO  # байрлал засах горим
var white: ImageTexture; var icons: ImageTexture; var cell := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE; icons = _icons(); var im := Image.create(2, 2, false, Image.FORMAT_RGBA8); im.fill(Color.WHITE); white = ImageTexture.create_from_image(im); keys = not DisplayServer.is_touchscreen_available() and not OS.has_feature("mobile") and OS.has_feature("web")
	# UV-ийн бүхэл хэсэг: x хүрээний төрөл, y тод байдал 0..20
	var sh := Shader.new(); sh.code = "shader_type canvas_item; render_mode unshaded; void fragment(){ vec2 id = floor(UV); vec2 q = fract(UV) * 2. - 1.; float d = length(q); float px = max(fwidth(d), .002); float al = id.y * .05; vec4 c = COLOR; vec3 dk = vec3(.055, .031, .047); if (id.x < 1.){ d *= 1.35; float h = .62 * (1. - smoothstep(.72, 1.35, d)); float co = 1. - smoothstep(.70, 1.06, d); float a = c.a * co; float s = a + h * (1. - a); c = vec4(mix(dk, c.rgb * (1.16 - .42 * d * d), a / max(s, .001)), s); } else if (id.x < 2.){ d *= 1.12; float co = 1. - smoothstep(.84, 1.0, d); float h = .5 * (1. - smoothstep(.8, 1.12, d)); float a = c.a * co; float s = a + h * (1. - a); c = vec4(mix(dk, mix(vec3(1., .96, .80), vec3(.95, .70, .30), clamp(d * .55 + (q.y + .4) * .5, 0., 1.)), a / max(s, .001)), s); } else if (id.x < 3.){ d *= 1.18; float g = .10 * smoothstep(.30, .98, d) * (1. - smoothstep(.94, 1.12, d)); float a = c.a * (1. - smoothstep(.70, 1.14, d)) * (.85 + .5 * d); c = vec4(mix(c.rgb, vec3(1., .85, .47), g / max(a + g, .001)), a + g); } else if (id.x < 4.) c.a *= 1. - smoothstep(1. - px * 1.5, 1., d); else if (id.x > 7.5) c.a *= pow(1. - smoothstep(0., 1., d), 1.35); else if (id.x > 6.5) c.a *= 1. - smoothstep(.70, 1., d); else if (id.x > 5.5){ d *= 1.6; c.a *= smoothstep(.62, 1.0, d) * (1. - smoothstep(1.0, 1.6, d)); c.a *= c.a * .4 + .6; } else if (id.x > 4.5) c = vec4(mix(dk, c.rgb, .25), .60 * (1. - smoothstep(.15, 1., d))); COLOR = vec4(c.rgb, c.a * al); }"
	var m := ShaderMaterial.new(); m.shader = sh; material = m   # эхлээд код: дэлгэцийн шэйдэр гэдгээ мэдсэн байх ёстой
func _icons() -> ImageTexture:
	var b := FileAccess.get_file_as_bytes("res://env/tovch.bin"); var im := Image.new(); if b.is_empty() or im.load_webp_from_buffer(b) != OK: return null
	im.convert(Image.FORMAT_RGBA8); cell = im.get_width() / 4.0; return ImageTexture.create_from_image(im)
func _notification(w: int) -> void: if w == NOTIFICATION_APPLICATION_FOCUS_IN and is_inside_tree() and icons: icons = _icons(); D.ui.queue_redraw()   # iPhone: дахин илгээнэ
func icon(ui: Control, b: String, p: Vector2, r: float, c := Color.WHITE, part := 1.0) -> bool:   # эзний дүрс: зурсан бол true. part: доороос нь хэдий хэсгийг (сэргэж байгаа)
	var i := ICON.find("whistle" if b == "wind" else b); if icons == null or i < 0: return false
	var z := cell; var o := Vector2.ZERO; if r * 2.0 < cell * .30: z = cell / 4.0; o = Vector2(cell * 2.0, cell * 3.0)
	elif r * 2.0 < cell * .62: z = cell / 2.0; o = Vector2(0, cell * 3.0)
	var s := Rect2(o + Vector2(i % 4, i / 4) * z, Vector2(z, z)); var d := Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0); if part < 1.0: s = Rect2(s.position + Vector2(0, z * (1.0 - part)), Vector2(z, z * part)); d = Rect2(d.position + Vector2(0, r * 2.0 * (1.0 - part)), Vector2(r * 2.0, r * 2.0 * part))
	ui.draw_texture_rect_region(icons, d, s, c); return true
func cools(b: String) -> float:   # хэр сэргэсэн 0..1; 1 бол бэлэн
	var S: Node3D = D.f3.sling if D.f3.on else D.sling
	match b:
		"power": return 1.0 - clampf(D.power.cool / D.power.DATA.cool, 0.0, 1.0)
		"sling": return 1.0 - clampf(S.cool / maxf(S.rule().cool, 1.0), 0.0, 1.0) if S.left > 0 and not S.busy() else (0.0 if not S.call("ready") else 1.0)
		"whistle": return 1.0 if not D.fight and not D.f3.on else (0.0 if S.song >= 0.0 else 1.0 - clampf(S.rest / S.AGAIN, 0.0, 1.0))
	return 1.0
func own_(ui: Control, b: String, p: Vector2, r: float, a: float, on := false, named := 1.0) -> void:   # эзний дүрс товч: дугуй, хүрээгүй. Дарахад томорч гэрэлтэнэ, сэргэж байхад бүдэг, доороосоо дүүрнэ
	var k: float = D.u(); var q := p - Vector2(0, 4 * k * named if not b in FIXED else 0.0); var z := r * ((1.16 if on else 1.04) + (.08 * (1.0 - named) if not b in FIXED else 0.0)); var f := cools(b); if on: disc(q, r * 1.25, Color(1.0, .84, .46, .75), 8)
	if f < 1.0:
		icon(ui, b, q, z, Color(.50, .47, .50, a * .62)); if f > 0.0: icon(ui, b, q, z, Color(1, 1, 1, a), f)
	else: icon(ui, b, q, z, Color(1.12, 1.10, 1.04, a) if on else Color(1, 1, 1, a))
func open() -> void: L = []; glow = 1.0
func shut() -> void:   # зурах зүйл өөрчлөгдсөн үед л
	if L != was: was = L.duplicate(); queue_redraw()
func _draw() -> void: for q in was: draw_texture_rect_region(white, q[0], q[1], q[2], false, false)
# rim: 0 товч (өөрийн өнгө, зөөлөн зах, бараан сүүдэр; хүрээгүй), 1 joystick-ийн бөмбөг, 2 суурь, 3 тод захтай дугуй, 5 зөвхөн бараан сүүдэр, 6 эргэн тойрны гэрэл, 7 зөөлөн захтай бүрхүүл, 8 дүрсний ард зөөлөн гэрэл
func disc(p: Vector2, r: float, c: Color, rim := 3) -> void: r *= [1.35, 1.12, 1.18, 1.0, 1.0, 1.35, 1.6, 1.1, 1.5][rim]; L.append([Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), Rect2(rim * 2, roundi(20 * glow) * 2, 2, 2), c])
func aura(p: Vector2, r: float, c: Color) -> void: disc(p, r * (1.0 if icons == null else 1.12), c, 6 if icons == null else 8)     # «одоо дар»: товчны эргэн тойронд лугшина
func shade(p: Vector2, r: float) -> void: if icons == null: disc(p, r, Color(.03, .03, .05, .66), 7)   # бэлэн биш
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
func _moved(b: String) -> Vector2:
	if b == "bag" and not o("bt_at").has(b): b = "dodge"   # зөөсөн «Бултах»-аа дагана
	var a: Variant = o("bt_at").get(b); return Vector2(a[0], a[1]) * D.u() if a is Array and a.size() == 2 else Vector2.ZERO
func _in(p: Vector2, r: float) -> Vector2: var m: float = 6.0 * D.u(); return Vector2(clampf(p.x, r + m, D.size.x - r - m), clampf(p.y, r + m, D.size.y - r - m))
func place(B: Dictionary) -> Dictionary:   # анхны байрлал -> тоглогчийн тохиргоогоор
	var z: float = big(); var S: Vector2 = D.size
	if keys and B.has("bag"): B["bag"] = [S - Vector2(64, 37) * D.u(), 22.0 * D.u()]   # компьютер: баруун доод буланд, жагсаалтын доор
	for b in B:
		if b in FIXED or keys and b == "bag": continue
		var r: float = B[b][1] * z; var p: Vector2 = S + (B[b][0] - S) * z; if o("left"): p.x = S.x - p.x
		B[b] = [_in(p + _moved(b), r), r]
	return B
func live(B: Dictionary) -> Dictionary:   # хуруу, хулганаар дарагдах товчнууд
	if not keys: return B
	var k: float = D.u(); var out := {}; for b in B: if b in FIXED or b == "bag": out[b] = B[b]
	for b in rows_(B): if b in LIVE: out[b] = [icon_at(b, B), 13.0 * k]   # жагсаалтад үлдсэн дүрс дээр нь дарж болно
	for b in MIDDLE:
		if B.has(b): var w: float = 0.0 if short_(b) else D.bi.wide(label(b), 17) / 2 + 43 * k; out[b] = [middle() - Vector2(28 * k if w > 0.0 else 0.0, 0), maxf(w / 1.3, 27.0 * k)]; break
	return out

# ---- гар, хулгана
func code(a: String) -> int: return int(o("keys").get(a, KEYS[a]))
func act_of(ev: InputEventKey) -> String:
	var c := int(ev.physical_keycode) if ev.physical_keycode != 0 else int(ev.keycode)
	for a in KEYS: if o("keys").has(a) and code(a) == c: return a   # тоглогчийн өөрийн сонголт түрүүлнэ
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
		if D.menu.on: D.menu.over(D.to_l(ev.position))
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
	var k: float = D.u(); var r: float = r0 * D.zaa.pop(b); var on: bool = D.press.values().has(b) or b == "duck" and D.low and not D.f3.on; var a: float = 1.0 if b in FIXED else maxf(o("bt_alpha"), 0.45); glow = 1.0 if b in FIXED else float(o("bt_alpha")); var own := icons != null; if not own: disc(p, r, FILL[b].lerp(Color.WHITE, 0.25) if on else FILL[b], 0 if not b in FIXED else 5)
	if off_(b): a *= 0.5 if not own else 0.7
	var lab: String = (D.NAME[b] if b != "bag" or not keys else "Цүнх  " + cap("bag")) if b != "use" else D.using().use(); var na: float = D.zaa.name_a(b, lab if b == "use" else "") if own else 1.0
	if own: own_(ui, b, p, r, 1.0 if b in FIXED else maxf(o("bt_alpha"), .45), on, na)   # эзний дүрс. Нэр нь доор нь, анх дартал л
	var z: float = r0 / (46.0 * k) if b == "hit" else r0 / (35.0 * k); if na > .01: D._text(lab, p - Vector2(0, 5 * k if b == "sling" else 0.0) if not own else p + Vector2(0, r + 1 * k), clampf((18 if b == "hit" else 14) * z, 10.0, 24.0) if not own else 12.0, Color(1, 0.97, 0.9, a * na))
	match b:
		"bag": D.bag.draw_button(ui, p, r, own)
		"pause": if not own: D.menu.draw_button(ui, p)
		"sling": (D.f3.sling if D.f3.on else D.sling).draw_button(ui, p, r)
		"whistle":
			if D.f3.on: D.f3.sling.draw_whistle(ui, p, r)
			else: D.signs.draw_whistle(ui, p, r)
		"power": D.power.draw_button(ui, p, r)
		"wind": if D.salhi.song >= 0.0: aura(p, r + 3.0 * sin(D.salhi.song * 16.0) * k, Color(.75, .95, 1.0, .95))
		"borts": aura(p, r + 3.0 * sin(Time.get_ticks_msec() * 0.006) * k, Color(1, 0.90, 0.55, 0.95))
func off_(b: String) -> bool:   # одоо дарж болохгүй: бичиг нь бүдэг
	var S: Node3D = D.f3.sling if D.f3.on else D.sling; return b == "sling" and not S.call("ready") or b == "power" and D.power.cool > 0.0 or b == "whistle" and (D.fight or D.f3.on) and (S.song >= 0.0 or S.rest > 0.0)
# компьютер: баруун доод буланд товчлуурын жижиг жагсаалт, хийх зүйлийнх нь дунд доор
const LIVE := ["borts", "power", "sling"]   # сурсан ч дүрс нь үлдэнэ: бэлэн эсэхийг нь харуулна
const MIDDLE := ["mirror", "whistle", "use"]   # E: дунд доор гарах нь
func label(b: String) -> String: return D.NAME[b] if b != "use" else D.using().use()
func short_(b: String) -> bool: return icons != null and D.zaa.name_a(b, label(b) if b == "use" else "") <= .01   # нэргүй, дүрс нь л
func icon_at(b: String, B: Dictionary) -> Vector2: var k: float = D.u(); var p := spot_of(b, B); return Vector2(D.size.x - 40 * k, p.y) if icons and D.zaa.name_a(b) <= .01 else p - Vector2(maxf(26 * k, D.bi.wide(cap(b), 14) + 18 * k) / 2 + 23 * k + D.bi.wide(D.NAME[b], 14), 0)
func middle() -> Vector2: return Vector2(D.size.x / 2, D.size.y - (62 if not D.fight else 74) * D.u())
func rows_(B: Dictionary) -> Array:
	var out := []; for b in HELP + ["wind", "power", "duck", "dodge", "jump", "hit"]: if B.has(b) and (b in LIVE or not icons or D.zaa.name_a(b) > .01): out.append(b)
	return out
func spot_of(b: String, B: Dictionary) -> Vector2:   # заавар аль мөрийг заахыг асууна
	var k: float = D.u(); var M := rows_(B); var i := M.find(b); return Vector2(D.size.x - 74 * k, D.size.y - ((74 if B.has("bag") else 22) + 27 * (M.size() - 1 - i)) * k) if i >= 0 else (B[b][0] if B.has(b) else Vector2.INF)
func list_box(B: Dictionary) -> Rect2: var k: float = D.u(); var n := rows_(B).size(); return Rect2(D.size.x - 196 * k, D.size.y - (12 + 27 * n + (52 if B.has("bag") else 0)) * k, 190 * k, (12 + 27 * n + (52 if B.has("bag") else 0)) * k)
func plate(ui: Control, s: String, p: Vector2, c := Color(1, 1, 1), z := 14.0) -> float:   # товчлуурын нэр: улаан торгон туяан дээр алтан үсэг. Төв нь p, буцаах нь өргөн
	var k: float = D.u(); var w: float = maxf(26 * k, D.bi.wide(s, z) + 18 * k); var h := 12.5 * k; var q := Rect2(p.x - w / 2, p.y - h, w, h * 2); D.bi.band(ui, q.grow_individual(4 * k, 0, 4 * k, 0), Color(D.bi.RED.lightened(.22) if c == YELLOW else D.bi.RED, c.a)); D.bi.line(ui, Vector2(q.position.x, q.end.y - 1.5 * k), w, .8 * c.a); D.bi.text(ui, s, p, z, Color(1, 1, 1, c.a)); return w
func _hints(ui: Control, B: Dictionary) -> void:
	var k: float = D.u(); for b in B: if b in FIXED or b == "bag": _button(ui, b, B[b][0], B[b][1])
	for b in rows_(B):
		var p := spot_of(b, B); var on: bool = D.press.values().has(b) or b == "duck" and D.low; var off := off_(b); var na: float = D.zaa.name_a(b) if icons else 1.0
		if na <= .01:
			own_(ui, b, Vector2(D.size.x - 40 * k, p.y), 15 * k, 1.0, on); if b in HELP: D.bi.text(ui, cap(b), Vector2(D.size.x - 66 * k, p.y), 14, Color(1, 1, 1, .5 if off else 1.0))
			continue
		var w := plate(ui, cap(b), p, Color(1, 1, 1, .45 * na) if off else Color(YELLOW if on else Color.WHITE, na)); D.bi.text(ui, D.NAME[b], p - Vector2(w / 2 + 7 * k, 0), 14, Color(1, 0.97, 0.9, (0.45 if off else 1.0) * na), 1); if icons: icon(ui, b, p - Vector2(w / 2 + 7 * k + D.bi.wide(D.NAME[b], 14) + 16 * k, 0), 13.5 * k, Color(1, 1, 1, (0.45 if off else 1.0) * na))
	for b in MIDDLE:
		if B.has(b):
			var s := label(b); var q := middle(); if short_(b): icon(ui, b, q, 23 * k); break
			var tw: float = D.bi.wide(s, 17); D.bi.soft(ui, Rect2(q.x - tw / 2 - 40 * k, q.y - 19 * k, tw + 62 * k, 38 * k), Color(D.bi.DARK, .78)); plate(ui, cap("use"), q - Vector2(tw / 2 + 18 * k, 0)); D._text(s, q + Vector2(14 * k, 0), 17); icon(ui, b, q - Vector2(tw / 2 + 52 * k, 0), 19 * k); break
func say(s: String) -> String:   # зааврын өгүүлбэр компьютер дээр (zaavar.gd)
	var M := {"move": "%s %s %s %s дарж яв" % [cap("up"), cap("left"), cap("down"), cap("right")], "jump": "%s дарж модыг үсэрч дав" % cap("jump"), "bag": "%s дарж олсон зүйлээ өмс" % cap("bag"), "hit": "Хулганаар дараалан дарж цохь" if cap("hit") == "Хулгана" else "%s дараалан дарж цохь" % cap("hit"),
		"dodge": "Улаан зураас гарвал %s дарж булт" % cap("dodge"), "leap": "Цагираг гарвал %s дарж үсэр" % cap("jump"), "sling": "Хуяг нь хатуу. %s дарж чавхаар мануул" % cap("sling"), "duck": "Дээгүүр савахад %s дарж суу" % cap("duck"), "wind": "%s дарвал Мөнх исгэрч, салхи зам заана" % cap("wind")}
	return M.get(s, "")

# ---- байрлал засах: товчийг чирнэ (menu.gd «Товчийг зөөх»)
func sample() -> Dictionary:   # бүх товч нэг дор
	var k: float = D.u(); var c := func(x: float, y: float) -> Vector2: return Vector2(D.size.x - x * k, D.size.y - y * k)
	return place({"hit": [c.call(96, 86), 46.0 * k], "dodge": [c.call(204, 102), 34.0 * k], "bag": [c.call(204, 36), 22.0 * k], "duck": [c.call(190, 177), 34.0 * k], "jump": [c.call(98, 188), 36.0 * k], "sling": [c.call(194, 252), 33.0 * k], "power": [c.call(284, 96), 36.0 * k], "wind": [c.call(290, 178), 31.0 * k]})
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
	var B := sample(); var k: float = D.u(); var out := [[Vector2(D.size.x - 80 * k, 40 * k), 24 * k]]; for q in B: if q != b: out.append(B[q])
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
	for b in B:
		if icons: own_(ui, b, B[b][0], B[b][1], 1.0, held == b); D._text(D.NAME[b], B[b][0] + Vector2(0, B[b][1] + 1 * k), 12)
		else: disc(B[b][0], B[b][1], FILL[b].lerp(Color.WHITE, 0.25) if held == b else FILL[b], 0); D._text(D.NAME[b], B[b][0], 14)
	glow = 1.0; var r := done_box(); D.bi.item(ui, r, "Болсон", true, 18); D._text("Товчоо чирж тохирох газартаа тавь", Vector2(D.size.x / 2, 80 * k), 16)
