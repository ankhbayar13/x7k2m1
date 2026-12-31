# Нэрийн дэлгэц, кино: ../game/web/index.html-тэй ижил дараалал. Нээмэгц нэр, «Үргэлжлүүлэх», «Эхлэх», «Кино үзэх» → «Эхлэх»: кино → тэр чигтээ тоглоом. «Үргэлжлүүлэх»: киногүй шууд. P = pc.gd
extends CanvasLayer
const UUS := 53.3                    # киноны зураг дуусна: ой руу уусна, дууных нь төгсгөл ойд дагаж орно
const AV := [41.0, 45.3]             # «Сэлмээ ав», дарахгүй бол төгсгөлд нь өөрөө гялсхийнэ. Кино хэзээ ч зогсохгүй
const CREAM := Color(1, .918, .72)
var P: Node; var js: Node; var at := ""; var used := false; var avsan := false; var time := 0.0; var shine := false; var ran := 0.0; var veil := 1.0   # at: menu, kino, off; shine: кино дуусмагц шинэ тоглоом («Кино үзэх» бол үгүй); ran: киноны эхэлснээс хойш
var back := Control.new(); var pic := TextureRect.new(); var logo := TextureRect.new(); var film := Control.new(); var v := VideoStreamPlayer.new(); var post := TextureRect.new(); var rope := TextureRect.new(); var glow := ColorRect.new()
var row := Control.new(); var ask := Control.new(); var q1 := Label.new(); var q2 := Label.new(); var sword := Button.new(); var go_ := Button.new(); var new_ := Button.new(); var see := Button.new(); var yes := Button.new(); var no := Button.new(); var font: Font; var busy := Label.new()
var leaving := false
static func ok() -> bool: return ResourceLoader.exists("res://pc/kino/nuur.jpg") and ResourceLoader.exists("res://pc/kino/kino.ogv")
func k(f: String) -> Resource: return load("res://pc/kino/" + f)
func _ready() -> void:
	layer = 100; process_mode = Node.PROCESS_MODE_ALWAYS; font = k("ner.woff2"); for c in [back, film]: add_child(c); c.set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new(); bg.color = Color("0b1428"); back.add_child(bg); bg.set_anchors_preset(Control.PRESET_FULL_RECT); pic.texture = k("nuur.jpg"); logo.texture = k("logo.webp")
	for c in [pic, logo]: c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; c.mouse_filter = Control.MOUSE_FILTER_IGNORE; back.add_child(c)
	for c in [row, ask]: back.add_child(c); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_btn(go_, "urgel", _continue, row); _btn(new_, "ehle", _new, row); _btn(see, "kino", _film.bind(false), row)
	_btn(yes, "shine", _film.bind(true), ask); _btn(no, "bolih", func() -> void: ask.hide(); row.show(); _focus(), ask)
	for s in [[q1, "Шинээр эхлэх үү?", Color(1, .92, .66), ask], [q2, "Хадгалсан явц чинь арчигдана", CREAM, ask], [busy, "Нээж байна", CREAM, back]]: var l: Label = s[0]; l.text = s[1]; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; l.add_theme_font_override("font", font); l.add_theme_color_override("font_color", s[2]); l.add_theme_color_override("font_outline_color", Color(.11, .055, .055, .92)); s[3].add_child(l)
	busy.hide()
	var bl := ColorRect.new(); bl.color = Color.BLACK; film.add_child(bl); bl.set_anchors_preset(Control.PRESET_FULL_RECT); v.stream = k("kino.ogv"); v.expand = true; film.add_child(v); post.texture = k("kino.jpg"); post.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; post.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; film.add_child(post); film.hide()
	rope.texture = k("ols.svg"); rope.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; film.add_child(rope)
	_btn(sword, "selem", _sword, film); glow.color = Color(1, .90, .62, 0); glow.mouse_filter = Control.MOUSE_FILTER_IGNORE; film.add_child(glow); glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.finished.connect(func() -> void: v.stop(); js.still = false; if at == "menu": js.ner(true))
	get_viewport().size_changed.connect(_lay); _lay()
func _btn(b: Button, n: String, f: Callable, on: Control) -> void:   # t_нэр_1.webp сонгосон, _0 энгийн (game/tools/ner_zurag.py). Хулгана дээр нь очих, гарын сум хоёул сонголтыг зөөнө
	on.add_child(b); b.set_meta("n", n); b.focus_mode = Control.FOCUS_ALL; b.add_theme_stylebox_override("focus", StyleBoxEmpty.new()); b.pressed.connect(func() -> void: js.hit("tick", 1.0, 1.0, 0.0); f.call())
	b.mouse_entered.connect(b.grab_focus); b.focus_entered.connect(_look.bind(b, true)); b.focus_exited.connect(_look.bind(b, false)); b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _look(b, b == sword)
func _look(b: Button, hot: bool) -> void:
	for q in [["normal", 1.0], ["hover", 1.0], ["pressed", .82], ["hover_pressed", .82]]: var x := StyleBoxTexture.new(); x.texture = k("t_%s_%d.webp" % [b.get_meta("n"), int(hot or b == sword)]); x.modulate_color = Color(q[1], q[1], q[1]); x.expand_margin_left = b.size.x * .125; x.expand_margin_right = b.size.x * .125; b.add_theme_stylebox_override(q[0], x)
func _put(b: Button, x: float, y: float, u: float) -> void: b.size = Vector2(480, 100) * u; b.position = Vector2(x, y) - b.size / 2; _look(b, b.has_focus())
func _lab(l: Label, x: float, y: float, s: float) -> void: l.add_theme_font_size_override("font_size", int(s)); l.add_theme_constant_override("outline_size", int(s * .22)); l.size = Vector2.ZERO; l.size = Vector2(s * 20, s * 1.4); l.position = Vector2(x, y) - l.size / 2
func _lay() -> void:   # бүгд 1920x1080 зургийн нэгжээр. Өргөн дэлгэцэнд доод захаас нь бага зэрэг авч (дээд захыг нь хэзээ ч үгүй: ордны орой), зүүн талын нэмэлт тэнгэрийг (640) гаргана: баатар, орд, лого, товч бүтэн үлдэнэ
	var S := get_viewport().get_visible_rect().size; var H := S.y; var u := maxf(H / 1080, maxf(minf(H / 965, S.x / 1920), S.x / 2560))
	pic.size = Vector2(2560, 1080) * u; pic.position = Vector2(maxf(-640 * u, S.x - 2560 * u), 0); var ui := minf(u, H / 965); var cx := 380 * ui + maxf(0.0, S.x - 1920 * u) * .5
	logo.size = Vector2(760, 360) * ui; logo.position = Vector2(cx - 380 * ui, 4 * ui); var y := [440, 542, 632]; var i := 0
	for b in [go_, new_, see]: if b.visible: _put(b, cx, y[i] * ui, ui); i += 1
	_lab(q1, cx, 398 * ui, 46 * ui); _lab(q2, cx, 450 * ui, 30 * ui); _put(yes, cx, 528 * ui, ui); _put(no, cx, 626 * ui, ui); _lab(busy, cx, 440 * ui, 42 * ui)
	var fw := minf(S.x, H * 1.7778); v.size = Vector2(fw, fw * .5625); v.position = (S - v.size) / 2; post.size = v.size; post.position = v.position
	_put(sword, S.x / 2, H * .74, H / 900); rope.size = Vector2(.088, .9) * H; rope.pivot_offset = Vector2(rope.size.x / 2, 0)

# ---- байдал
func open() -> void: show(); back.show(); leaving = false; busy.hide(); veil = 1.0; back.modulate.a = 1.0; film.modulate.a = 1.0; js.still = false; _menu()
func _focus() -> void: (go_ if go_.visible else new_).grab_focus()
func _menu(song := false) -> void:   # song: киноны дууны төгсгөл дуустал үргэлжилнэ
	at = "menu"; if not song: v.stop(); film.modulate.a = 0.0; film.hide()
	if not v.is_playing(): js.ner(true)
	ask.hide(); go_.visible = used or js.has(); row.show(); _lay(); _focus()
func _film(start: bool) -> void:   # «Эхлэх», «Кино үзэх»: олс өөрөө татагдаж, кино эхэлнэ
	shine = start; at = "kino"; ran = 0.0; avsan = false; row.hide(); ask.hide(); sword.hide(); get_viewport().gui_release_focus(); js.ner(false, .3); film.show(); film.modulate.a = 1.0; post.show(); post.modulate = Color.WHITE; rope.show()
	js.hit("cloth", 1.0, .8, 0.0); v.stop(); v.volume_db = linear_to_db(maxf(.0001, float(js.set_.get("music", .7)) ** 2 * 1.4)); v.paused = false; v.play()
func _sword() -> void: avsan = true; sword.hide(); js.hit("draw", 1.0, .8, 0.0); js.hit("bloom", .7, 1.0, .15); glow.color.a = 1.0
func _end() -> void:   # кино дууссан, эсвэл тоглож чадаагүй
	sword.hide(); if shine: _start("new")
	else: _menu(true)
func _new() -> void:
	if used or js.has(): row.hide(); ask.show(); _lay(); no.grab_focus()
	else: _film(true)
func _continue() -> void: _start("go" if used else "load")
func _start(how: String) -> void:
	if leaving: return
	leaving = true; busy.visible = how != "go"; row.hide(); ask.hide(); js.ner(false, 1.5); P.enter(how, used); used = true
func done() -> void:   # тоглоом зурагдаж эхэлсэн: уусна. Киноноос бол дууны төгсгөлийг дуустал тоглоомын хөгжим хүлээнэ
	if at == "kino": back.hide()
	at = "off"; js.still = v.is_playing()
func _process(d: float) -> void:
	time += d; var S := get_viewport().get_visible_rect().size; var H := S.y
	if at == "off":
		veil = move_toward(veil, 0.0, d / 1.1); back.modulate.a = veil; film.modulate.a = minf(film.modulate.a, veil); if veil <= 0.0 and visible: hide(); film.hide()
		return
	glow.color.a = move_toward(glow.color.a, 0.0, d / 1.1)
	if at == "menu": film.modulate.a = move_toward(film.modulate.a, 0.0, d / 1.5); film.visible = film.modulate.a > 0.0
	if at != "kino" or leaving: return
	ran += d; var up := smoothstep(.45, 1.1, ran); rope.rotation = sin(time * TAU / 3.2) * .028; rope.position = Vector2(S.x / 2 - rope.size.x / 2, H * (-.32 + .22 * smoothstep(0.0, .45, ran) - .92 * up)); rope.visible = up < 1.0; post.modulate.a = 1.0 - smoothstep(.2, .9, ran); post.visible = post.modulate.a > 0.0
	var t := v.stream_position; sword.visible = not avsan and t >= AV[0] and t < AV[1]; if sword.visible: sword.modulate = Color(1, 1, 1).lerp(Color(1.25, 1.2, 1.05), .5 + .5 * sin(time * 5.7))
	if t >= AV[1] and not avsan: _sword()
	if t >= UUS or ran > 1.0 and not v.is_playing(): _end()
func _input(e: InputEvent) -> void:
	if at == "off" or not visible or not (e is InputEventKey and e.pressed and not e.echo): return
	if at == "kino" and sword.visible and e.keycode in [KEY_ENTER, KEY_SPACE]: _sword()
	elif at == "kino" and not shine and e.keycode == KEY_ESCAPE: _menu()   # «Кино үзэх»-ээс буцах
	elif e.keycode == KEY_ESCAPE and ask.visible: ask.hide(); row.show(); _focus()
	else: return
	get_viewport().set_input_as_handled()
