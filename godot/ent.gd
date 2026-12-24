extends Node2D
# One person, animal, dog, guard or wild animal. Where it is and what it does comes from days/*.gz: one full day
# recorded from the current game (10 samples a second), so the walking is the game's own.
# The picture is only rebuilt when the frame changes; between samples just the transforms move.
var w; var d := {}
var i := 0
var pf := false; var leg := false
var ew := 10.0; var eh := 10.0; var cx := 5.0
var pos := Vector2.ZERO
var body := RID(); var shd := RID(); var tag := RID(); var icn := RID()
var pg := ""; var key := ""; var fl := false; var dw := 0.0; var dh := 0.0; var ds := 0.0; var fx := 0.0
var tag_on := true; var icn_on := true; var icon := -2
var says := []; var say := ""
var on := true; var side := 0  # with a wall: 1 lives inside, 2 outside

func setup(world, e: Dictionary, n: int) -> void:
	w = world; d = e; i = n
	pf = e.kind == "person" or e.fr
	leg = e.base == ""
	ew = e.w; eh = e.h; cx = e.cx
	shd = item(); body = item()
	if pf: tag = item(); icn = item(); build_tag()
	tam()

func item() -> RID:
	var r := RenderingServer.canvas_item_create()
	RenderingServer.canvas_item_set_parent(r, get_canvas_item())
	RenderingServer.canvas_item_set_default_texture_filter(r, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	return r

func _exit_tree() -> void:
	for r in [shd, body, tag, icn, mk]:
		if r.is_valid(): RenderingServer.free_rid(r)

var mk := RID()
func tam() -> void:  # the player's seal on the side of an animal
	if d.kind != "animal": return
	if mk.is_valid(): RenderingServer.canvas_item_clear(mk)
	if GX.seal.is_empty() or not GX.seal_on: return
	if not mk.is_valid(): mk = item()
	var z := clampf(ew * 0.2, 3, 4.5); RenderingServer.canvas_item_add_texture_rect(mk, Rect2(-z / 2, -z / 2, z, z), w.seal_tex().get_rid(), false, Color(1, 1, 1, 0.8)); mk_at()
func mk_at() -> void: RenderingServer.canvas_item_set_transform(mk, Transform2D(0, Vector2(ew * (0.66 if key.contains("_l") else 0.34), -eh * 0.58)))
func set_key(k: String, f: bool) -> void:
	if k == key and f == fl: return
	key = k; fl = f; if mk.is_valid(): mk_at()
	var s: Array = w.V.spr[k]
	if s[0] != pg: pg = s[0]; shade()
	if leg: ds = ew; dh = ew * float(s[4]) / float(s[3]); dw = 0.0
	else:
		ds = s[5]; dh = s[6]; dw = ds - float(s[7]) if fl else float(s[7])
	fx = ew / 2 if leg else cx
	RenderingServer.canvas_item_clear(body)
	# drawn upwards from the feet, so breathing is only a scale
	RenderingServer.canvas_item_add_texture_rect_region(body, Rect2(-(ew / 2) if leg else -dw, -dh, -ds if fl else ds, dh), Assets.t(s[0]).get_rid(), Rect2(s[1], s[2], s[3], s[4]), Color.WHITE, false, false)

# fg: 2 breathing, 4 working bob, 8 flying, 32 moving; sb = steps walked
func put(p: Vector2, k: String, fg: int, sb: float, ic: int, sun: Vector3) -> void:
	pos = p
	var t: float = Clk.t; var fly := fg & 8 != 0
	var f := fg & 1 != 0
	if leg: f = (fg & 64 != 0) != k.contains("_r")
	set_key(k, f)
	position = Vector2(p.x, p.y + eh + (40.0 if fly else 0.0))
	var up := 0.0; var sy := 1.0
	if leg: up = absf(sin(t * 9.0)) * 0.8 if fg & 32 else 0.0
	elif fg & 4: up = absf(sin(t * 8.0)) * 0.55
	elif sb >= 0.0: up = 0.21 * (1.0 - cos(PI * sb / 2.0))
	if fg & 2: sy = 1.0 + 0.022 * sin(t * 4.5)
	if fly: up += 11.0 + 2.0 * sin(t * 2.2 + float(d.get("hx", 0.0)))
	var y0 := -40.0 if fly else 0.0
	if leg: y0 += dh - eh
	RenderingServer.canvas_item_set_transform(body, Transform2D(Vector2(1, 0), Vector2(0, sy), Vector2(fx, y0 - up)))
	# shadow: one dark disc, moved and stretched by the sun
	var sw := eh * 0.62 if pf else (ew * 0.9 if leg else ds * (0.45 if fly else 0.75))
	var r := Vector2(sw / 2, sw / 6); var off := 0.0; var rot := 0.0; var a := 0.22
	if sun.z > 0:
		off = sun.x * sw * 0.38 * sun.y; r = Vector2(r.x * (0.9 + 0.55 * sun.y), r.y * (1 + 0.1 * sun.y)); rot = sun.x * 0.12 * sun.y; a = 0.30 * sun.z
	RenderingServer.canvas_item_set_transform(shd, Transform2D(rot, r, 0.0, Vector2(fx + off, (-40.0 if fly else 0.0) - (0.4 if leg else 0.3))))
	RenderingServer.canvas_item_set_modulate(shd, Color(1, 1, 1, a))
	if not pf: return
	# name and job picture are built once; zooming only changes their scale
	var ts: float = w.tag_s; var tv: bool = w.Z >= 0.7; var iv: bool = w.Z >= 0.5
	if tv != tag_on: tag_on = tv; RenderingServer.canvas_item_set_visible(tag, tv)
	if iv != icn_on: icn_on = iv; RenderingServer.canvas_item_set_visible(icn, iv)
	if tv: RenderingServer.canvas_item_set_transform(tag, Transform2D(0.0, Vector2(ts, ts), 0.0, Vector2(fx, -dh - 1.5)))
	if iv and icon > 0: RenderingServer.canvas_item_set_transform(icn, Transform2D(0.0, Vector2(ts, ts), 0.0, Vector2(fx + maxf(3, eh * 0.42), -dh + 1)))
	if ic != icon: icon = ic; build_icon()

func shade() -> void:
	var D: Array = w.V.disc_e if pg.begins_with("ents") else w.V.disc
	RenderingServer.canvas_item_clear(shd)
	RenderingServer.canvas_item_add_texture_rect_region(shd, Rect2(-1, -1, 2, 2), Assets.t(pg if pg.begins_with("ents") else "trees").get_rid(), Rect2(D[0], D[1], D[2], D[3]), Color.BLACK, false, false)

func build_tag() -> void:
	if d.nm == "": return
	var u := 9.5 / 7.0; var y := -(maxi(0, int(d.idx)) % 3) * 17.0; var F := "LiberationSans-Bold"; var K := Color(0, 0, 0, 0.85)
	Assets.text(tag, F, d.role, 0, y, 6 * u, Color("e6c98a"), 0, u, K, 1.0, w.wsc)
	Assets.text(tag, F, d.nm, 0, y - 7.6 * u, 7 * u, Color("fff6dc"), 0, u, K, 1.0, w.wsc)
	RenderingServer.canvas_item_add_texture_rect(tag, Rect2(-8 * u, y - 27.5 * u, 16 * u, 12 * u), Assets.eye().get_rid())

# the small picture of the job in hand (axe, wood, bow ...), 15 css px label size
func build_icon() -> void:
	RenderingServer.canvas_item_clear(icn)
	if icon <= 0 or w.icons[icon] == null: return
	var q: Array = w.icons[icon]; var s := Vector2(q[1], q[2]) * 18.75 / maxf(q[1], q[2]); var u: AtlasTexture = Assets.ui(q[0])
	RenderingServer.canvas_item_add_texture_rect_region(icn, Rect2(-s / 2, s), u.atlas.get_rid(), u.region, Color.WHITE, false, false)

func draw_say(c: Node2D) -> void:
	var px: float = 1.0 / (w.SC * w.Z); var k := maxf(0.12, 10.5 * px / 7.0)
	var p := Vector2(pos.x + cx, pos.y - 14 * px - 6 - (maxi(0, int(d.idx)) % 3) * 10 * px)
	var F := "LiberationSans-Bold"; var L := [say]
	if Assets.width(F, say, 7) > 96:
		L = ["", ""]; var j := 0
		for q in say.split(" "):
			if j == 0 and Assets.width(F, (L[0] + " " + q).strip_edges(), 7) > 90: j = 1
			L[j] = (L[j] + " " + q).strip_edges()
	var bw := 0.0
	for q in L: bw = maxf(bw, Assets.width(F, q, 7))
	bw += 8; var bh := L.size() * 9 + 5.0
	c.draw_set_transform(p, 0, Vector2(k, k))
	var r := Rect2(-bw / 2, -bh - 4, bw, bh)
	c.draw_rect(r, Color(1, 0.988, 0.941, 0.97)); c.draw_rect(r, Color("5b3d1e"), false, 1.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-3, -4), Vector2(3, -4), Vector2(0, 1)]), Color(1, 0.988, 0.941, 0.97))
	c.draw_set_transform(Vector2.ZERO)
	for j in L.size(): Assets.text(c.get_canvas_item(), F, L[j], p.x, p.y + (-bh + 4 + j * 9) * k, 7 * k, Color("2b1d12"), 0, 0, Color.BLACK, 1.0, w.SC * w.Z * w.wsc)
