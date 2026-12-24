class_name AY
# The campaign screens drawn like the current game's own pages (hf/ay/ch.html, st.html): pages of small pictures, soft shadows, letters.
# The unit is the page's own: 941 high. Pictures of one chapter (background, chief, banner) are files of their own and come when needed.
static var AT := {}; static var T := {}; static var late := false; static var dens := 1.0
const A8 := "Al800"; const A9 := "Al900"; const CRM := Color("ffeec2"); const GLD := Color("ffd77a")
const COM := ["ch", "st", "ui", "li", "bu", "hd", "lb", "wn", "felt", "frm", "board", "card", "scroll", "ray", "shade"]
static func here() -> bool:
	if not Assets.need(COM.map(func(n) -> String: return "ay/%s.webp" % n)): return false
	if AT.is_empty() and Assets.has("ay/at.json"):
		AT = JSON.parse_string(Assets.raw("ay/at.json").get_string_from_utf8())
		for w in [A8, A9]: var f := FontFile.new(); f.data = Assets.raw("font/%s.ttf" % w); f.hinting = TextServer.HINTING_NONE; f.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER; Assets.fonts[w] = f
	return not AT.is_empty()
static func t(n: String) -> Texture2D:  # a page, kept until drop()
	if not T.has(n) and Assets.FL.size() and not Assets.ask("ay/%s.webp" % n):
		late = true; return Assets.blank()
	if not T.has(n): T[n] = Assets.pic_raw("ay/" + n, n in ["st", "ui", "ch"])
	return T[n]
static func drop() -> void: T.clear()
static func has(k: String) -> bool: return AT.has(k)
static func rg(k: String) -> Rect2: var a: Array = AT[k]; return Rect2(a[1], a[2], a[3], a[4])
static func im(c: CanvasItem, k: String, r: Rect2, col := Color.WHITE) -> void: c.draw_texture_rect_region(t(AT[k][0]), r, rg(k), col)
static func fit(k: String, r: Rect2) -> Rect2:  # whole picture inside r, on its bottom line
	var a: Array = AT[k]; var s: float = minf(r.size.x / a[3], r.size.y / a[4]); var z := Vector2(a[3], a[4]) * s; return Rect2(r.position.x + (r.size.x - z.x) / 2, r.end.y - z.y, z.x, z.y)
static func sh(c: CanvasItem, k: String, r: Rect2, off: Vector2, col: Color) -> void:  # soft shadow of picture k that is drawn at r
	var a: Array = AT[k]; var s: float = r.size.x / a[3]; var p: float = AT[k + "^"] * s; c.draw_texture_rect_region(t(AT[k + "~"][0]), Rect2(r.position + off - Vector2(p, p), r.size + Vector2(p, p) * 2), rg(k + "~"), col)
# letters: cy = the middle of the line; g = the golden heading style
static func tx(c: CanvasItem, s: String, x: float, cy: float, px: float, col := CRM, a := -1, g := false, f := "", shade := true) -> float:
	var ci := c.get_canvas_item(); var y := cy + px * 0.3355; if f == "": f = A9 if g else A8
	if shade:
		Assets.text(ci, f, s, x, y + 2, px, Color(0, 0, 0, 0), a, 6.0, Color(0, 0, 0, 0.3), 1.0, dens)
		Assets.text(ci, f, s, x, y + (3.0 if g else 2.2), px, Color("3a1c00") if g else Color(0, 0, 0, 0.9), a, 2.0, Color(Color("3a1c00") if g else Color.BLACK, 0.6), 1.0, dens)
	return Assets.text(ci, f, s, x, y, px, col, a, 0.0, Color.BLACK, 1.0, dens)
static func tw(s: String, px: float, f := A8) -> float: return Assets.width(f, s, px)
static func lines(s: String, px: float, w: float, f := A8) -> PackedStringArray:
	var o := PackedStringArray(); var q := ""
	for x in s.split(" "):
		var n := x if q == "" else q + " " + x
		if q != "" and tw(n, px, f) > w: o.append(q); q = x
		else: q = n
	o.append(q); return o
static func cover(tex: Texture2D, box: Vector2, ax := 0.5, ay := 0.5) -> Rect2:  # the part of a picture that fills box
	var s := maxf(box.x / tex.get_width(), box.y / tex.get_height()); var z := box / s; return Rect2((tex.get_width() - z.x) * ax, (tex.get_height() - z.y) * ay, z.x, z.y)

# ---- files of one chapter: b background, s the same blurred and tiny, e chief, f banner.
static var F := {}
static func file(n: String) -> Texture2D:
	if F.has(n): return F[n]
	var b := PackedByteArray()
	if Assets.ask("ay/%s.webp" % n): b = Assets.raw("ay/%s.webp" % n)
	else:
		for p in ["res://ay/"]: if FileAccess.file_exists(p + n + ".webp"): b = FileAccess.get_file_as_bytes(p + n + ".webp"); break
	if b.is_empty():
		return null
	var im := Image.new(); if im.load_webp_from_buffer(b) != OK: return null
	F[n] = ImageTexture.create_from_image(im); return F[n]
static func keep(L: Array) -> void:  # lets go of every other chapter's pictures
	for k in F.keys(): if not L.has(k): F.erase(k)
