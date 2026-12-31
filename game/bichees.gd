# Тоглолтын бичиг, товчны төрх (2027-01-01, эзэн «хүрээ таалагдахгүй», jangar/ner_zurag_2027-01-01/zaavar_1.jpg): хүрээгүй алтан үсэг (Alegreya Bold, web/Alegreya-OFL.txt), зөөлөн сүүдэр, нимгэн алтан зураас, улаан алтан хээ, торгон туяа.
# Цүнх, «Тохиргоо», ярианы цонх (uge.gd talk, strip), туулийн хуудас эндээс ЗУРАГДАХГҮЙ: эзний өөрийн төрх. D = demo.gd, хандах нь D.bi. Нэг мөр: D._text(), хайрцаг: D.munkh._box(), сонголтын товч: D.uge.pill() бүгд эндүүр дамжина.
# Үсэг, хээний зургийг tools/build_useg.py бэлдэнэ: env/useg*.bin, env/hee.bin. Үсэг бүр өнгөний шилжилттэйгээ зурагтай тул шэйдэргүй, нэг мөр хоёр л зурах дуудлага
extends Node
const SIZES := [20, 36, 56]
const BIG := 1.14                                    # Alegreya жижиг харагддаг тул D.font-ийн хэмжээг ингэж томруулна
const BAND := Rect2(2, 2, 252, 60); const GLOW := Rect2(2, 66, 124, 124); const LINE := Rect2(260, 3, 248, 4); const TAIL := Rect2(260, 13, 248, 4); const DIA := Rect2(132, 66, 60, 60); const ARROW := Rect2(196, 66, 60, 60)
const GOLD := Color(1, 1, 1); const DARK := Color(.055, .031, .047); const RED := Color(.50, .055, .07); const NIGHT := Color(.024, .035, .09)
var D: Node
var f := {}                                          # {хэмжээ: [алтан, цайвар, сүүдэр]}
var hee: ImageTexture

func _ready() -> void: _load()
func _image(n: String) -> Image:
	var b := FileAccess.get_file_as_bytes("res://env/%s.bin" % n); var im := Image.new(); if b.is_empty() or im.load_webp_from_buffer(b) != OK: return null
	im.convert(Image.FORMAT_RGBA8); return im
func _load() -> void:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://env/useg.bin")); if j == null: push_error("env/useg.bin"); return
	f = {}; for S in SIZES: f[S] = ["a", "t", "s"].map(func(n): return _font(S, _image("useg_%d_%s" % [S, n]), j[str(S)], j.k))
	hee = ImageTexture.create_from_image(_image("hee"))
func _font(S: int, im: Image, q: Dictionary, kern: Array) -> FontFile:
	var o := FontFile.new(); var z := Vector2i(S, 0); o.fixed_size = S; o.fixed_size_scale_mode = TextServer.FIXED_SIZE_SCALE_ENABLED; o.antialiasing = TextServer.FONT_ANTIALIASING_GRAY; o.allow_system_fallback = false
	o.set_cache_ascent(0, S, q.asc); o.set_cache_descent(0, S, q.desc); o.set_cache_scale(0, S, 1.0); o.set_texture_image(0, z, 0, im)
	for g in q.g:
		var c := int(g[0]); o.set_glyph_advance(0, S, c, Vector2(g[1], 0)); o.set_glyph_offset(0, z, c, Vector2(g[2], g[3])); o.set_glyph_size(0, z, c, Vector2(g[4], g[5])); o.set_glyph_uv_rect(0, z, c, Rect2(g[6], g[7], g[4], g[5])); o.set_glyph_texture_idx(0, z, c, 0)
	o.set_glyph_advance(0, S, 32, Vector2(S * .235, 0)); o.set_glyph_size(0, z, 32, Vector2.ZERO)
	for i in range(0, kern.size(), 3): o.set_kerning(0, S, Vector2i(int(kern[i]), int(kern[i + 1])), Vector2(kern[i + 2] * S, 0))
	if D: o.fallbacks = [D.font]
	return o
func _notification(w: int) -> void:   # iPhone: програм руу эргэж ороход зургийг дахин илгээнэ (tex.gd again)
	if w == NOTIFICATION_APPLICATION_FOCUS_IN and is_inside_tree() and hee: _load(); D.ui.queue_redraw()

# ---- үсэг. z нь D.u() нэгжээр, D.font-ийн хэмжээгээр (BIG-ийг өөрөө нэмнэ)
func px(z: float) -> int: return maxi(1, roundi(z * D.u() * BIG))
func _of(p: int) -> Array:
	for S in SIZES: if p <= S * 1.08: return f[S]
	return f[SIZES[-1]]
func wide(s: String, z: float) -> float: var p := px(z); return _of(p)[0].get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, p).x
static func plain(c: Color) -> bool: return c.r >= .74 and c.g >= .66 and c.b <= c.r + .001   # цагаан, шар: алтан үсэг. Улаан (аюул), ногоон (болсон), цэнхэр нь утгатай тул өөрийн өнгөөр
func text(ui: CanvasItem, s: String, p: Vector2, z: float, c := Color.WHITE, side := 0) -> void:   # p: голын цэг; side -1 бол зүүн зах, 1 бол баруун зах
	var q := px(z); var F := _of(q); var w: float = F[0].get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, q).x; var o := (p + Vector2([0.0, -w / 2, -w][side + 1], q * .32)).round(); var gold := plain(c); var v := minf(1.0, maxf(c.r, c.g) * 1.02)
	for i in (1 if gold else 2): ui.draw_string(F[2], o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, q, Color(DARK, c.a))
	ui.draw_string(F[0] if gold else F[1], o, s, HORIZONTAL_ALIGNMENT_LEFT, -1, q, Color(v, v, v, c.a) if gold else c)

# ---- хээ, туяа
func _put(ui: CanvasItem, r: Rect2, src: Rect2, c: Color) -> void: if hee: ui.draw_texture_rect_region(hee, r, src, c)
func band(ui: CanvasItem, r: Rect2, c: Color) -> void: _put(ui, r, BAND, c)   # торгон туяа, бараан сүүдэр: хүрээний оронд
func glow(ui: CanvasItem, p: Vector2, r: float, c: Color) -> void: _put(ui, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), GLOW, c)
func line(ui: CanvasItem, a: Vector2, w: float, al := 1.0, tail := false) -> void: var h := maxf(1.0, roundf(.85 * D.u())); _put(ui, Rect2(a.x, roundf(a.y), w, h), TAIL if tail else LINE, Color(1, 1, 1, al))
func dia(ui: CanvasItem, p: Vector2, r: float, al := 1.0) -> void: _put(ui, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), DIA, Color(1, 1, 1, al))
func arrow(ui: CanvasItem, p: Vector2, to: Vector2, r: float, al := 1.0) -> void:
	glow(ui, p, r * 1.5, Color(DARK, .75 * al)); ui.draw_set_transform(p, to.angle() + PI / 2, Vector2.ONE); _put(ui, Rect2(Vector2(-r, -r), Vector2(r, r) * 2.0), ARROW, Color(1, 1, 1, al)); ui.draw_set_transform(Vector2.ZERO)
func soft(ui: CanvasItem, r: Rect2, c: Color, al := 1.0, lines := true) -> void:   # хайрцагны оронд: зөөлөн захтай туяа, доор дээр нь нимгэн зураас
	band(ui, r.grow_individual(r.size.x * .12, r.size.y * .10, r.size.x * .12, r.size.y * .10), Color(c, c.a * al)); if lines: line(ui, Vector2(r.position.x, r.end.y), r.size.x, .85 * al)
func item(ui: CanvasItem, r: Rect2, s: String, sel: bool, z: float, al := 1.0) -> void:   # дарах мөр: эхлэх дэлгэцийн товчтой адил. sel: улаан туяа, хоёр зураас, хоёр хээ
	var k: float = D.u(); var room := r.size.x - (46 if r.size.y > 40 * k else 16) * k; var w := wide(s, z); if w > room: z *= room / w; w = room
	var g := r.grow_individual(r.size.x * .10, 1 * k, r.size.x * .10, 1 * k)
	if sel: band(ui, g, Color(RED, .92 * al)); line(ui, r.position + Vector2(0, 2 * k), r.size.x, al); line(ui, Vector2(r.position.x, r.end.y - 2 * k), r.size.x, al)
	else: band(ui, g, Color(NIGHT, .74 * al)); line(ui, Vector2(r.position.x + r.size.x * .12, r.end.y - 3 * k), r.size.x * .76, .8 * al)
	var c := r.get_center(); var h := minf(6.5, r.size.y / k * .15) * k; if r.size.y > 34 * k: for q in [-1.0, 1.0]: dia(ui, c + Vector2(q * (w / 2 + 13 * k), 0), h, al * (1.0 if sel else .8))
	text(ui, s, c, z, Color(1, 1, 1, al) if sel else Color(.96, .92, .84, al))
