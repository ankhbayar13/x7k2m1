class_name Assets
# Loads assets.pak (made by tools/pack.py): the pictures, fonts and village.json taken from the current game.
static var idx := {}
static var cache := {}
static var V := {}
static var fonts := {}

# assets.pak: the village and what every window shares; win, hero, war, camp: the rest. On the web (tools/web.py) pictures are files of their
# own named in files.json: ask() makes the page bring one into /w/, has() is false until it is there and pictures appear when it comes.
static var paks: Array = []; static var FL := {}; static var root := "/w/"; static var sim := ""; static var ax := {}  # sim: test, files come from this folder a little later
static func ask(k: String) -> bool:  # is it here? if not, it is sent for
	if has(k): return true
	if FL.has(k) and not ax.has(k):
		ax[k] = Time.get_ticks_msec()
		if sim == "": JavaScriptBridge.eval("window.gfile('%s')" % k)
	return false
static func need(L: Array) -> bool:  # all of them; every missing one is sent for at once
	var o := true; for k in L: if not ask(k): o = false
	return o
static func group(a: String) -> Array: return FL.keys().filter(func(k) -> bool: return k.begins_with(a))
static func pack(n: String) -> bool:  # fight: models of the 3D battle, land: the world map
	if FL.is_empty() or paks.has(n): return true
	if not ax.has(n):
		ax[n] = Time.get_ticks_msec()
		if sim == "": JavaScriptBridge.eval("window.gfile('%s.pak')" % n)
	if sim and Time.get_ticks_msec() - int(ax[n]) < 700: return false
	if _pak(("/tmp/god/web/" if sim else root) + n + ".pak"): paks.append(n); return true
	return false
static func open() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--sim="): sim = a.substr(6)
	_pak("res://assets.pak"); if FileAccess.file_exists("res://files.json"): FL = JSON.parse_string(FileAccess.get_file_as_string("res://files.json"))
	more()
	V = JSON.parse_string(raw("village.json").get_string_from_utf8())
	for k in ["Inter-Bold.otf", "LiberationSans-Bold.ttf", "LiberationSans-Regular.ttf", "LiberationSerif-Bold.ttf", "LiberationMono-Bold.ttf", "Inter-Black.otf", "Inter-ExtraBold.otf", "Inter-SemiBold.otf"]:
		var ff := FontFile.new()
		ff.data = raw("font/" + k)
		ff.generate_mipmaps = false
		ff.hinting = TextServer.HINTING_NONE
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER
		fonts[k.get_basename()] = ff

static func _pak(p: String) -> bool:
	var h := FileAccess.open(p, FileAccess.READ); if h == null: return false
	var n := h.get_32(); var d: Dictionary = JSON.parse_string(h.get_buffer(n).get_string_from_utf8())
	for k in d: idx[k] = [h, 4 + n + int(d[k][0]), int(d[k][1])]
	paks.append(p); return true
const LATE := ["win.pak", "hero.pak", "war.pak", "camp.pak"]
static func more() -> bool:  # true when nothing that is waited for is still on its way
	if want.any(func(i) -> bool: return i.contains("/u_") or i.begins_with("win/u/")) and not pack("hud"): return false
	if FL.size(): return want.all(func(i) -> bool: return not FL.has(i + ".webp") or has(i + ".webp"))
	var all := true
	for p in LATE: if not (paks.has("res://" + p) or paks.has("/" + p) or _pak("res://" + p) or _pak("/" + p)): all = false
	return all
static func here() -> bool: return want.any(func(id): return has(id + ".webp"))  # a waiting picture can be loaded now
static func has(k: String) -> bool:
	if idx.has(k): return true
	if not FL.has(k): return false
	if sim and not k.begins_with("tex/") and not k in ["ui/page.webp", "win/core.webp"]: if not ax.has(k) or Time.get_ticks_msec() - int(ax[k]) < 250: return false
	var p := (sim if sim else root) + k; if not FileAccess.file_exists(p): return false
	idx[k] = [null, p]; return true
static func raw(k: String) -> PackedByteArray:
	var e: Array = idx[k]; if e[0] == null: return FileAccess.get_file_as_bytes(e[1])
	e[0].seek(e[1]); return e[0].get_buffer(e[2])

static func tex(k: String) -> Texture2D:
	if cache.has(k): return cache[k]
	if FL.size() and not ask(k + ".webp"): return blank()
	var t := _load(k); cache[k] = t; return t
static func blank() -> Texture2D:
	if not cache.has("-"): cache["-"] = ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	return cache["-"]
static func pic_raw(k: String, mips := false) -> Texture2D:  # a picture the caller keeps himself (battle, world map)
	var im := Image.new(); im.load_webp_from_buffer(raw(k + ".webp")); if mips: im.generate_mipmaps()
	return ImageTexture.create_from_image(im)
static func _load(k: String) -> Texture2D:
	var im := Image.new()
	im.load_webp_from_buffer(raw(k + ".webp"))
	if k == "tex/road_mask": im.convert(Image.FORMAT_R8)  # only how strong the road is: a quarter of the memory
	if not k.begins_with("win/bg_"): im.generate_mipmaps()
	return ImageTexture.create_from_image(im)

# ---- window pictures. at[name] = [picture file, place in it]. Files other than win/core are loaded when a window
# shows them, one in a frame, and let go again: the most recent ones stay while windows are open, none in the village.
const KEEP := 24.0  # MB of pictures kept besides what is on the screen
static var pics := {}; static var want: Array = []; static var clockn := 0
static func at(k: String) -> Array: return GS.D.at[k]
static func pic(id: String) -> Texture2D:  # null: not here yet, it is on its way
	if id == "win/core": return tex(id)
	if pics.has(id): clockn += 1; pics[id][1] = clockn; return pics[id][0]
	if not want.has(id): want.append(id); ask(id + ".webp")
	return null
static func now(id: String) -> Texture2D:  # wait for it (backgrounds)
	if pics.has(id): return pic(id)
	if not ask(id + ".webp"): return null
	var t := _load(id); clockn += 1; pics[id] = [t, clockn, t.get_width() * t.get_height() * (4e-6 if id.begins_with("win/bg_") else 5.33e-6)]; want.erase(id); return t
static func next() -> bool:  # loads one waiting picture
	for id in want: if has(id + ".webp"): now(id); return true
	return false
static func fit_now(L: Array) -> void: for id in L: now(id)
static func trim(mb := KEEP) -> void:
	var s := 0.0; for k in pics: s += pics[k][2]
	while s > mb and pics.size():
		var o := ""; for k in pics: if o == "" or pics[k][1] < pics[o][1]: o = k
		s -= pics[o][2]; pics.erase(o)

static func t(k: String) -> Texture2D: return tex("tex/" + k)
# panel pictures all sit on one page (tools/atlas.py)
static func ui(k: String) -> Texture2D:
	k = "ui/" + k
	if cache.has(k): return cache[k]
	var q: Array = V.ui[k.substr(3)]; var a := AtlasTexture.new()
	a.atlas = tex("ui/page"); a.region = Rect2(q[0], q[1], q[2], q[3]); cache[k] = a
	return a

# Between hold() and flush() text is collected and then drawn all outlines first, letters after, font by font,
# so that the renderer can join it into a few draw calls.
static var held = null
static var packed := false  # windows: a shadow and its letters go together, one job for each letter size
static func hold(p := false) -> void: held = []; packed = p
static func flush() -> void:
	var h: Array = held; held = null
	for i in h.size(): h[i][0] = h[i][0] * 1000 + i + (500 if packed and h[i][7].v > 0 else 0)
	h.sort_custom(func(a, b): return a[0] < b[0])
	for q in h: _put.callv(q.slice(1))

const NOM := 24
# text at any fractional size: anchor -1 left, 0 centre, 1 right; y = baseline. scale = local units per css px, dens = device px per css px
static func text(ci: RID, font: String, s: String, x: float, y: float, px: float, col: Color, anchor := -1, out := 0.0, ocol := Color.BLACK, scale := 1.0, dens := 2.0, rot := 0.0) -> float:
	var fo: FontFile = fonts[font]
	var k := px / NOM
	var w := fo.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, NOM).x * k
	var ox := 0.0 if anchor < 0 else (-w * 0.5 if anchor == 0 else -w)
	var tr := Transform2D(rot, Vector2(k, k) * scale, 0.0, Vector2(x, y)); var os := snappedf(k * dens, 1.0 / 64.0); var fi := fonts.keys().find(font); var sz := int(px * 10)
	if out > 0.0: _add((0 if col.a <= 0.0 and out > 2 else 1 if col.a <= 0.0 else 2) * 100000 + fi * 10000 + sz, [ci, fo, tr, ox / k, s, int(round(out / k * 4.0)), ocol, os])
	if col.a > 0.0: _add((3 if col.r + col.g + col.b == 0 or packed else 4) * 100000 + fi * 10000 + sz, [ci, fo, tr, ox / k, s, 0, col, os])
	return w

static func _add(o: int, q: Array) -> void:
	if held == null: _put.callv(q)
	else: held.append([o] + q)

static func _put(ci: RID, fo: FontFile, tr: Transform2D, ox: float, s: String, out: int, col: Color, os: float) -> void:
	RenderingServer.canvas_item_add_set_transform(ci, tr)
	if out: fo.draw_string_outline(ci, Vector2(ox, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, NOM, out, col, 3, 0, 0, os)
	else: fo.draw_string(ci, Vector2(ox, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, NOM, col, 3, 0, 0, os)
	RenderingServer.canvas_item_add_set_transform(ci, Transform2D.IDENTITY)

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

static var _lock: Texture2D
static func lock() -> Texture2D:
	if _lock == null:
		var im := Image.new()
		im.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><path d="M7 11V7.5a5 5 0 0 1 10 0V11" fill="none" stroke="#8d9aa3" stroke-width="2.6"/><rect x="3.6" y="10.2" width="16.8" height="12.4" rx="2" fill="#ffb636"/><path d="M4 13.5h16M4 16.5h16M4 19.5h16" stroke="#f2a11f" stroke-width=".8"/><circle cx="12" cy="15.4" r="1.9" fill="#3a2a10"/><path d="M11.1 16h1.8l.5 3.6h-2.8z" fill="#3a2a10"/></svg>', 8.0)
		im.generate_mipmaps(); _lock = ImageTexture.create_from_image(im)
	return _lock

# the "!" of the red marks: letter shape as a picture, so that zooming never makes new letter sizes. 1 unit = 1 font size
static var _bang: Texture2D
static func bang() -> Texture2D:
	if _bang == null:
		var im := Image.new()
		im.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="128" viewBox="-171 -1536 1024 2048"><path transform="scale(1,-1)" fill="#fff" d="M455 426H225L193 1409H487ZM193 0V270H481V0Z"/></svg>', 1.0)
		im.generate_mipmaps(); _bang = ImageTexture.create_from_image(im)
	return _bang
