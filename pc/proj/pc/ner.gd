# Кино, нэрийн дэлгэц: ../game/web/index.html-тэй ижил дараалал. «Өрхөө тат» → кино («Сэлмээ ав») → нэрийн хөдөлгөөн → «Үргэлжлүүлэх», «Эхлэх», «Кино үзэх». P = pc.gd
extends CanvasLayer
const UUS := 53.3                    # кино уусаж нэр тодорно
const AV := [41.0, 45.3]             # «Сэлмээ ав», дарахгүй бол төгсгөлд нь кино хүлээнэ
const GARAH := UUS + 2.6             # нэр бүтэн тодорсон: товчнууд гарна
const GOLD := Color(1, .843, .44); const CREAM := Color(1, .918, .72)
var P: Node; var js: Node; var at := ""; var used := false; var avsan := false; var bound := false; var time := 0.0
var back := Control.new(); var pic := TextureRect.new(); var nv := VideoStreamPlayer.new(); var far: Array[TextureRect] = []; var film := Control.new(); var v := VideoStreamPlayer.new(); var post := TextureRect.new(); var rope := TextureRect.new(); var hint := Label.new(); var glow := ColorRect.new(); var fade := ColorRect.new()
var row := HBoxContainer.new(); var ask := PanelContainer.new(); var skip := Button.new(); var sword := Button.new(); var go_ := Button.new(); var new_ := Button.new(); var see := Button.new(); var yes := Button.new(); var no := Button.new(); var font: Font; var busy := Label.new()
var pull := 0.0; var y0 := INF; var gone := 0.0; var out := 0.0; var leaving := false
static func ok() -> bool: return ResourceLoader.exists("res://pc/kino/ner.jpg") and ResourceLoader.exists("res://pc/kino/kino.ogv")
func k(f: String) -> Resource: return load("res://pc/kino/" + f)
func _ready() -> void:
	layer = 100; process_mode = Node.PROCESS_MODE_ALWAYS; font = k("ner.woff2"); for c in [back, film]: add_child(c); c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new(); bg.color = Color("1d1420"); back.add_child(bg); bg.set_anchors_preset(Control.PRESET_FULL_RECT); pic.texture = k("ner.jpg"); nv.stream = k("ner.ogv"); nv.expand = true; pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; back.add_child(pic); back.add_child(nv)
	for i in 2: for j in 3: var m := TextureRect.new(); m.texture = k(["manan_hol.webp", "manan_oir.webp"][i]); m.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; m.modulate.a = [.40, .55][i]; back.add_child(m); far.append(m)
	back.add_child(row); row.alignment = BoxContainer.ALIGNMENT_CENTER; _btn(go_, "Үргэлжлүүлэх", true, _continue); _btn(new_, "Эхлэх", true, _new); _btn(see, "Кино үзэх", false, func() -> void: _rope()); for b in [go_, new_, see]: row.add_child(b)
	var box := StyleBoxFlat.new(); box.bg_color = Color(.08, .027, .098, .95); box.border_color = GOLD; box.set_border_width_all(2); box.set_corner_radius_all(26); box.set_content_margin_all(34); ask.add_theme_stylebox_override("panel", box); back.add_child(ask); var vb := VBoxContainer.new(); vb.add_theme_constant_override("separation", 14); ask.add_child(vb)
	for s in [["Шинээр эхлэх үү?", 44, Color(1, .878, .54)], ["Хадгалсан явц чинь арчигдана", 27, CREAM]]: var l := Label.new(); l.text = s[0]; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.add_theme_font_override("font", font); l.add_theme_font_size_override("font_size", s[1]); l.add_theme_color_override("font_color", s[2]); vb.add_child(l)
	var h := HBoxContainer.new(); h.alignment = BoxContainer.ALIGNMENT_CENTER; h.add_theme_constant_override("separation", 24); vb.add_child(h); _btn(yes, "Шинээр эхлэх", true, _start.bind("new")); _btn(no, "Болих", false, func() -> void: ask.hide(); row.show(); _focus()); h.add_child(yes); h.add_child(no)
	var bl := ColorRect.new(); bl.color = Color.BLACK; film.add_child(bl); bl.set_anchors_preset(Control.PRESET_FULL_RECT); v.stream = k("kino.ogv"); v.expand = true; film.add_child(v); post.texture = k("kino.jpg"); post.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; post.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; film.add_child(post); fade.color = Color(.04, .012, .055, .45); film.add_child(fade); fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	rope.texture = k("ols.svg"); rope.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; film.add_child(rope); hint.text = "Өрхөө тат"; hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hint.add_theme_font_override("font", font); hint.add_theme_color_override("font_color", Color(1, .878, .54)); hint.add_theme_color_override("font_outline_color", Color(.10, .03, .05, .95)); hint.add_theme_constant_override("outline_size", 12); film.add_child(hint)
	_btn(sword, "Сэлмээ ав", true, _sword); film.add_child(sword); glow.color = Color(1, .90, .62, 0); glow.mouse_filter = Control.MOUSE_FILTER_IGNORE; film.add_child(glow); glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	busy.text = "Нээж байна"; busy.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; busy.add_theme_font_override("font", font); busy.add_theme_color_override("font_color", CREAM); busy.hide(); back.add_child(busy)
	_btn(skip, "Алгасах", false, func() -> void: _menu()); add_child(skip); v.finished.connect(func() -> void: v.stop(); if at in ["menu", "ner"]: js.ner(true); if at == "ner": _menu()); nv.finished.connect(func() -> void: nv.modulate.a = 0.0)
	get_viewport().size_changed.connect(_lay); _lay()
func _btn(b: Button, s: String, red: bool, f: Callable) -> void:
	b.text = s; b.add_theme_font_override("font", font); b.set_meta("red", red); b.focus_mode = Control.FOCUS_ALL; b.pressed.connect(func() -> void: js.hit("tick", 1.0, 1.0, 0.0); f.call())
	for q in [["normal", 1.0], ["hover", 1.14], ["pressed", .86], ["focus", 1.14]]: var x := StyleBoxTexture.new(); x.texture = k("ulaan.svg" if red else "huh.svg"); x.modulate_color = Color(q[1], q[1], q[1]); b.add_theme_stylebox_override(q[0], x)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]: b.add_theme_color_override(c, Color(1, .878, .54) if red else CREAM)
func _lay() -> void:
	var S := get_viewport().get_visible_rect().size; var H := S.y; var iw := maxf(S.x, H * 1.7778); var r := Rect2((S.x - iw) / 2, minf(0.0, (H * 2.2 - S.x) * .12), iw, iw * .5625); for c in [pic, nv]: c.position = r.position; c.size = r.size
	var fw := minf(S.x, H * 1.7778); v.size = Vector2(fw, fw * .5625); v.position = (S - v.size) / 2; post.size = v.size; post.position = v.position
	for b in [go_, new_, see, yes, no, sword, skip]: var big: bool = b.get_meta("red"); b.custom_minimum_size = Vector2(.60 if b in [go_, yes] else .50, .135) * H if big else Vector2(.40, .11) * H; b.add_theme_font_size_override("font_size", int(H * (.062 if big else .045)))
	skip.custom_minimum_size = Vector2(.32, .09) * H; skip.size = skip.custom_minimum_size; skip.position = Vector2(S.x - H * .37, H * .05); sword.size = sword.custom_minimum_size; sword.position = Vector2(S.x / 2 - sword.size.x / 2, H * .68)
	row.add_theme_constant_override("separation", int(H * .05)); row.size = Vector2(S.x, H * .18); row.position = Vector2(0, H * .785); ask.reset_size(); ask.position = (S - ask.size) / 2; hint.add_theme_font_size_override("font_size", int(H * .074)); busy.add_theme_font_size_override("font_size", int(H * .05)); busy.size = Vector2(S.x, H * .1); busy.position = Vector2(0, H * .84); hint.size = Vector2(S.x, H * .1); hint.position = Vector2(0, H * .74); rope.size = Vector2(.088, .9) * H; rope.pivot_offset = Vector2(rope.size.x / 2, 0)

# ---- байдал: rope (өрх), kino, ner (нэр тодорч байна), menu, off (тоглоом)
func open() -> void:
	show(); leaving = false; busy.hide(); back.modulate.a = 1.0
	if js.has() or used: _menu()
	else: _rope()
func _focus() -> void: (go_ if go_.visible else new_).grab_focus()
func _rope() -> void:
	at = "rope"; js.ner(false, .3); v.stop(); film.show(); film.modulate.a = 1.0; post.show(); post.modulate = Color.WHITE; fade.show(); rope.show(); hint.show(); sword.hide(); row.hide(); ask.hide(); skip.show(); pull = 0.0; gone = 0.0; y0 = INF; avsan = false; get_viewport().gui_release_focus()
func _play() -> void: at = "kino"; js.hit("cloth", 1.0, .8, 0.0); v.volume_db = linear_to_db(maxf(.0001, float(js.set_.get("music", .7)) ** 2 * 1.4)); v.play()
func _sword() -> void: avsan = true; sword.hide(); js.hit("draw", 1.0, .8, 0.0); js.hit("bloom", .7, 1.0, .15); glow.color.a = 1.0; v.paused = false
func _name() -> void: at = "ner"; sword.hide(); nv.modulate.a = 1.0; nv.play()
func _menu() -> void:
	var song := at == "ner" and v.is_playing(); at = "menu"; if not song: v.stop(); film.hide(); nv.stop(); nv.modulate.a = 0.0; js.ner(true)
	skip.hide(); ask.hide(); var h: bool = used or js.has(); go_.visible = h; new_.set_meta("red", not h); new_.add_theme_stylebox_override("normal", go_.get_theme_stylebox("normal") if not h else see.get_theme_stylebox("normal")); row.show(); _lay(); _focus()
func _new() -> void:
	if used or js.has(): row.hide(); ask.show(); _lay(); no.grab_focus()
	else: _start("new")
func _continue() -> void: _start("go" if used else "load")
func _start(how: String) -> void:
	if leaving: return
	leaving = true; busy.visible = how != "go"; row.hide(); ask.hide(); js.ner(false, 1.5); P.enter(how, used); used = true
func done() -> void:
	at = "off"; if v.is_playing(): var t := create_tween(); t.tween_property(v, "volume_db", -50.0, 5.0); t.tween_callback(func() -> void: if at == "off": v.stop())   # тоглоом зурагдаж эхэлсэн: уусна
func _process(d: float) -> void:
	time += d; var S := get_viewport().get_visible_rect().size; var H := S.y
	if at == "off":
		back.modulate.a = move_toward(back.modulate.a, 0.0, d / .9); film.modulate.a = minf(film.modulate.a, back.modulate.a); if back.modulate.a <= 0.0 and visible: hide(); film.hide()
		return
	for i in 6: var m := far[i]; var h: float = H * [.34, .42][i / 3]; var w := h * 4.6154; w = floorf(w); m.size = Vector2(w, h); var p := fposmod(time / [95.0, 60.0][i / 3], 1.0); m.position = Vector2((i % 3) * w - floorf((p if i < 3 else 1.0 - p) * w), H * [.60, .70][i / 3])
	glow.color.a = move_toward(glow.color.a, 0.0, d / 1.1)
	if at == "rope":
		rope.rotation = sin(time * TAU / 3.2) * .028; if gone > 0.0: gone += d
		rope.position = Vector2(S.x / 2 - rope.size.x / 2, H * (-.32 + .24 * pull - (.7 * smoothstep(0.0, .5, gone) if gone > 0.0 else 0.0))); post.modulate = Color.WHITE.lerp(Color(.25, .25, .25), maxf(pull, smoothstep(0.0, .5, gone)))
		if y0 == INF and gone == 0.0: pull = move_toward(pull, 0.0, d * 4.0)
		hint.modulate.a = .9 + .1 * sin(time * 4.0); if gone > .45: post.hide(); fade.hide(); rope.hide(); hint.hide(); _play()
	elif at == "kino":
		var t := v.stream_position; sword.visible = not avsan and t >= AV[0] and t < AV[1] + 1.0; if sword.visible: sword.modulate = Color(1, 1, 1).lerp(Color(1.25, 1.2, 1.05), .5 + .5 * sin(time * 5.7)); if t >= AV[1]: v.paused = true
		if t >= UUS: _name()
		elif not v.is_playing() and not v.paused: _menu()
	elif at in ["ner", "menu"]:
		film.modulate.a = move_toward(film.modulate.a, 0.0, d / 1.5); if at == "ner" and v.stream_position >= GARAH: _menu()
func _input(e: InputEvent) -> void:
	if at == "off" or not visible: return
	if at == "rope" and gone == 0.0:
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
			if e.pressed and not skip.get_global_rect().has_point(e.position): y0 = e.position.y
			elif not e.pressed and y0 != INF: var dy: float = e.position.y - y0; y0 = INF; if pull > .5 or absf(dy) < 8.0: gone = .001
		elif e is InputEventMouseMotion and y0 != INF: pull = clampf((e.position.y - y0) / (get_viewport().get_visible_rect().size.y * .24), 0.0, 1.0)
		elif e is InputEventKey and e.pressed and e.keycode in [KEY_ENTER, KEY_SPACE, KEY_DOWN]: gone = .001; get_viewport().set_input_as_handled()
	elif at == "kino" and sword.visible and e is InputEventKey and e.pressed and e.keycode in [KEY_ENTER, KEY_SPACE]: _sword(); get_viewport().set_input_as_handled(); return
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE and at in ["rope", "kino", "ner"]: _menu(); get_viewport().set_input_as_handled()
	elif e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE and ask.visible: ask.hide(); row.show(); _focus(); get_viewport().set_input_as_handled()
