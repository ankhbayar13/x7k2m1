class_name Assets
# Loads assets.pak (made by tools/pack.py): the pictures, fonts and village.json taken from the current game.
static var idx := {}
static var f: FileAccess
static var base := 0
static var cache := {}
static var V := {}
static var fonts := {}

static func open() -> void:
	f = FileAccess.open("res://assets.pak", FileAccess.READ)
	var n := f.get_32()
	idx = JSON.parse_string(f.get_buffer(n).get_string_from_utf8())
	base = 4 + n
	V = JSON.parse_string(raw("village.json").get_string_from_utf8())
	for k in ["Inter-Bold.otf", "LiberationSans-Bold.ttf", "LiberationSans-Regular.ttf", "LiberationSerif-Bold.ttf"]:
		var ff := FontFile.new()
		ff.data = raw("font/" + k)
		ff.generate_mipmaps = false
		ff.hinting = TextServer.HINTING_NONE
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER
		fonts[k.get_basename()] = ff

static func raw(k: String) -> PackedByteArray:
	var e = idx[k]
	f.seek(base + int(e[0]))
	return f.get_buffer(int(e[1]))

static func tex(k: String) -> Texture2D:
	if cache.has(k): return cache[k]
	var im := Image.new()
	im.load_webp_from_buffer(raw(k + ".webp"))
	im.generate_mipmaps()
	var t := ImageTexture.create_from_image(im)
	cache[k] = t
	return t

static func t(k: String) -> Texture2D: return tex("tex/" + k)
static func ui(k: String) -> Texture2D: return tex("ui/" + k)

const NOM := 24
# text at any fractional size: anchor -1 left, 0 centre, 1 right; y = baseline. scale = local units per css px, dens = device px per css px
static func text(ci: RID, font: String, s: String, x: float, y: float, px: float, col: Color, anchor := -1, out := 0.0, ocol := Color.BLACK, scale := 1.0, dens := 2.0, rot := 0.0) -> float:
	var fo: FontFile = fonts[font]
	var k := px / NOM
	var w := fo.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, NOM).x * k
	var ox := 0.0 if anchor < 0 else (-w * 0.5 if anchor == 0 else -w)
	RenderingServer.canvas_item_add_set_transform(ci, Transform2D(rot, Vector2(k, k) * scale, 0.0, Vector2(x, y)))
	var os := k * dens
	if out > 0.0:
		fo.draw_string_outline(ci, Vector2(ox / k, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, NOM, int(round(out / k * 4.0)), ocol, 3, 0, 0, os)
	if col.a > 0.0:
		fo.draw_string(ci, Vector2(ox / k, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, NOM, col, 3, 0, 0, os)
	RenderingServer.canvas_item_add_set_transform(ci, Transform2D.IDENTITY)
	return w

static func width(font: String, s: String, px: float) -> float:
	return fonts[font].get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, NOM).x * px / NOM

# the blue "eye" tag above names, drawn once from vector so its edges stay clean
static var _eye: Texture2D
static func eye() -> Texture2D:
	if _eye == null:
		var im := Image.new()
		im.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="16" height="12" viewBox="-8 -5 16 12"><path d="M-5.4-3.6H5.4Q6.6-3.6 6.6-2.4V2.4Q6.6 3.6 5.4 3.6H1.6L0 5.6L-1.2 3.6H-5.4Q-6.6 3.6-6.6 2.4V-2.4Q-6.6-3.6-5.4-3.6Z" fill="#122246" fill-opacity=".88" stroke="#f4efe4" stroke-width=".8"/><path d="M-4.4 0Q0-3.6 4.4 0Q0 3.6-4.4 0Z" fill="#fff"/><circle r="1.7" fill="#3d7be0"/><circle r=".75" fill="#0a1430"/></svg>', 10.0)
		im.generate_mipmaps(); _eye = ImageTexture.create_from_image(im)
	return _eye
