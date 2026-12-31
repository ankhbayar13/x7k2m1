# Бүх зураг нэг дор: env/tex.png (tools/pack_tex.py). iPhone дээр mipmap-тай зургууд хар гарсан тул mipmap-гүй, RGBA, ажиллах үедээ үүсгэнэ.
# Зураг огт ачаалагдахгүй бол шэйдэр цагаан цэгийг хараад мэдэж, нөөц өнгө (d3/pal.gd), тооцоолсон хээгээр зурна: хар гарахгүй.
extends RefCounted
static var img: Image
static var tex: ImageTexture
static func get_tex() -> ImageTexture:
	if tex == null: img = load("res://env/tex.png"); if img.get_format() != Image.FORMAT_RGBA8: img.convert(Image.FORMAT_RGBA8)
	if tex == null: tex = ImageTexture.create_from_image(img)
	return tex
static var fimg: Image
static var ftex: ImageTexture
static func get_face() -> ImageTexture:   # царайны SDF зураг (tools/build_face.py): мөн mipmap-гүй RGBA
	if ftex == null: fimg = load("res://env/tsarai.png"); if fimg.get_format() != Image.FORMAT_RGBA8: fimg.convert(Image.FORMAT_RGBA8)
	if ftex == null: ftex = ImageTexture.create_from_image(fimg)
	return ftex
static var cimg: Image
static var ctex: ImageTexture
static func get_cloth() -> ImageTexture:   # эзний зурсан хувцас (tools/build_huvtsas.py): мөн mipmap-гүй RGBA
	if ctex == null: cimg = load("res://env/huvtsas.png"); if cimg.get_format() != Image.FORMAT_RGBA8: cimg.convert(Image.FORMAT_RGBA8)
	if ctex == null: ctex = ImageTexture.create_from_image(cimg)
	return ctex
const CLOTH := ["malgai", "malgai2", "huyag", "huyag2", "bugui", "bugui2", "bus", "bus2", "gutal", "gutal2", "sahiul"]   # build_huvtsas.py L-тэй ижил
static func pic(n: String, l := 1) -> Array:   # зүйлийн зураг: [texture, хэсэг]. l түвшин
	var i := 10 if n == "bugui2" else CLOTH.find(n + ("2" if l > 1 else "")); if n in ["malgai", "huyag", "bugui", "bus", "gutal", "bugui2"]: return [get_cloth(), Rect2(i % 8 * 128 + 1, i / 8 * 128 + 1, 126, 126)]
	return [get_tex(), item(n)]
static func again() -> void: get_cloth().update(cimg); get_face().update(fimg); get_tex().update(img)   # дахин ачаалах: програм руу эргэж ороход
const FACE := Rect2(1300, 700, 160, 160)
const ITEMS := ["malgai", "muruvch", "deel", "bugui", "bus", "gutal", "gutal2", "tulhuur", "tsunh", "har", "zoos", "baatar", "chuluu", "borts", "sahius"]   # tools/build_icons.py-ийн дараалал
const MORE := [Vector2(1102, 772), Vector2(1793, 512), Vector2(1920, 512), Vector2(1793, 640), Vector2(1920, 640), Vector2(1102, 898), Vector2(1300, 866), Vector2(1409, 512)]   # tools/pack_tex.py ITEM_AT
static func item(n: String) -> Rect2:
	var i := ITEMS.find(n)
	if i > 7: return Rect2(MORE[i - 8], Vector2(126, 126))
	return Rect2(1538 + i % 4 * 127, 769 + i / 4 * 127, 126, 126)
const HEAD := "uniform sampler2D tex: filter_linear, repeat_disable;
float tex_ok(){ return step(.5, textureLod(tex, vec2(1062. / 2048., 832. / 1024.), 0.).g); }
float lod_of(vec2 p){ vec2 d = max(abs(dFdx(p)), abs(dFdy(p))); return log2(max(max(d.x, d.y), 1e-4)); }
"
# өвсөн хээ: p-ийн 1 нэгж = нэг давталт
const GRASS := HEAD + "float gh(vec2 q){ q = mod(q, 24.); return fract(sin(dot(q, vec2(12.71, 31.17))) * 437.585); }
float gn(vec2 q){ vec2 i = floor(q); vec2 f = q - i; f = f * f * (3. - 2. * f); return mix(mix(gh(i), gh(i + vec2(1., 0.)), f.x), mix(gh(i + vec2(0., 1.)), gh(i + vec2(1.)), f.x), f.y); }
float hee(vec2 p){ float l = clamp(lod_of(p * 508.) - .3, 0., 1.); if (tex_ok() < .5) return .5 + (gn(p * 24.) - .5) * .30 + (gn(p * 8.) - .5) * .22; vec2 f = fract(p); return mix(textureLod(tex, (vec2(1538., 2.) + f * 508.) / vec2(2048., 1024.), 0.).r, textureLod(tex, (vec2(1538., 514.) + f * 252.) / vec2(2048., 1024.), 0.).r, l); }
"
