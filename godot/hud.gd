extends Control
# The panels over the village, in css pixels, same places as the current game's CSS.
const IB := "Inter-Bold"        # the game's system-ui text
const LB := "LiberationSans-Bold"  # the game's sans-serif / Arial text
const LR := "LiberationSans-Regular"
var dens := 2.0
var tick_on := true
var pressed := ""
var msg := ""; var msg_t := 0.0
var hot := []  # [id, Rect2]
var res := ["12.5K", "8.3K", "6.2K", "9.9K", "15.2K", "7.5K", "49.2K", "365"]
var acc := 0.0

func _ready() -> void:
	res = Assets.V.res
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

func tick(dt: float) -> void:
	if msg_t > 0: msg_t -= dt
	queue_redraw()

func press(q: Vector2) -> bool:
	pressed = ""
	for i in range(hot.size() - 1, -1, -1):
		if hot[i][1].has_point(q): pressed = hot[i][0]; return true
	return false

func release(q: Vector2) -> void:
	for h in hot:
		if h[0] == pressed and h[1].has_point(q):
			if pressed == "tickx": tick_on = false
			elif pressed != "none": msg = "Энэ цонх дараагийн алхамд нээгдэнэ"; msg_t = 2.2
			break
	pressed = ""

func im(k: String, r: Rect2, c := Color.WHITE) -> void: draw_texture_rect(Assets.ui(k), r, false, c)
func ims(k: String, r: Rect2, c := Color.WHITE) -> void:  # picture with the css drop-shadow(0 2px 2px #000)
	for o in [[0.0, 2.6, 0.35], [-0.9, 2.0, 0.25], [0.9, 2.0, 0.25]]: draw_texture_rect(Assets.ui(k), Rect2(r.position + Vector2(o[0], o[1]), r.size), false, Color(0, 0, 0, o[2]))
	im(k, r, c)

# css border-image: slices in shares of the picture, widths in px
func slice(k: String, r: Rect2, sx: float, sy: float, bx: float, by: float) -> void:
	var t := Assets.ui(k); var S := t.get_size()
	var xs := [r.position.x, r.position.x + bx, r.end.x - bx, r.end.x]; var ys := [r.position.y, r.position.y + by, r.end.y - by, r.end.y]
	var us := [0.0, sx * S.x, S.x - sx * S.x, S.x]; var vs := [0.0, sy * S.y, S.y - sy * S.y, S.y]
	for j in 3:
		if ys[j + 1] - ys[j] <= 0: continue
		for i in 3: draw_texture_rect_region(t, Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j]), Rect2(us[i], vs[j], us[i + 1] - us[i], vs[j + 1] - vs[j]))

func asc(f: String, px: float) -> float: return px * (0.3638 if f == IB else 0.3465)

# one line of text centred on cy; sh: 0 none, 1 soft dark edge (buttons), 2 light edge (panels)
func tx(f: String, s: String, x: float, cy: float, px: float, col: Color, a := 0, sh := 1) -> float:
	var ci := get_canvas_item(); var y := cy + asc(f, px)
	if sh == 1:
		Assets.text(ci, f, s, x, y, px, Color(0, 0, 0, 0), a, 3.2, Color(0, 0, 0, 0.13), 1.0, dens)
		Assets.text(ci, f, s, x, y, px, Color(0, 0, 0, 0), a, 1.6, Color(0, 0, 0, 0.30), 1.0, dens)
		Assets.text(ci, f, s, x, y + 1, px, Color.BLACK, a, 0.0, Color.BLACK, 1.0, dens)
	elif sh == 2:
		Assets.text(ci, f, s, x, y + 0.7, px, Color(0, 0, 0, 0), a, 1.1, Color(0, 0, 0, 0.45), 1.0, dens)
		Assets.text(ci, f, s, x, y + 1, px, Color(0, 0, 0, 0.8), a, 0.0, Color.BLACK, 1.0, dens)
	return Assets.text(ci, f, s, x, y, px, col, a, 0.0, Color.BLACK, 1.0, dens)

func box(r: Rect2, bg: Color, bw: float, bc: Color, rad: float) -> void:
	var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = bc
	s.set_border_width_all(0); s.set_corner_radius_all(int(rad)); s.corner_detail = 10
	s.anti_aliasing_size = 1.0 / dens
	if bw > 0:
		s.bg_color = bc; draw_style_box(s, r); s.bg_color = bg; s.set_corner_radius_all(int(maxf(0, rad - bw))); draw_style_box(s, r.grow(-bw))
	else: draw_style_box(s, r)

func badge(x: float, y: float, s: String) -> void:
	box(Rect2(x, y, 18, 18), Color("e03a2c"), 2, Color.WHITE, 9)
	tx(IB, s, x + 9, y + 9, 11, Color.WHITE, 0, 0)

func hit(id: String, r: Rect2) -> Color:
	hot.append([id, r])
	return Color(1.25, 1.25, 1.25) if pressed == id else Color.WHITE

func _draw() -> void:
	hot.clear()
	var W := size.x; var H := size.y; var t := Clk.t
	# --- resources
	hot.append(["none", Rect2(6, 6, W - 12, 34)])
	slice("res_fr", Rect2(6, 6, W - 12, 34), 0.2, 0.0, 40, 0)
	var av := W - 12 - 48 - 32; var k := 1.0; var ws := []
	for s in res: ws.append(Assets.width(IB, s, 10.5))
	for _i in 4:
		var tot := 0.0
		for w in ws: tot += (20 + w) * k + 1 + k
		if tot <= av + 0.5: break
		k = maxf(0.62, k * av / tot * 0.98)
	var used := 0.0
	for w in ws: used += (20 + w) * k + k
	var gap := maxf(0, (av - used) / (res.size() - 1)); var x := 46.0
	for i in res.size():
		im("r" + str(i), Rect2(x, 23 - 9 * k, 18 * k, 18 * k))
		tx(IB, res[i], x + 20 * k, 23, 10.5 * k, Color.WHITE, -1, 0)
		x += (20 + ws[i]) * k + k + gap
	# --- profile
	hot.append(["prof", Rect2(8, 42, 71, 200)])
	im("avi_c", Rect2(21, 54, 44, 44)); im("avf", Rect2(7.72, 41.35, 71.37, 69.88))
	tx(LB, "18", 65, 98.0, 10, Color("ffe9a8"), 0, 2)
	im("hudp", Rect2(4, 109, 78, 106.05), Color(0, 0, 0, 0.4)); im("hudp", Rect2(4, 107, 78, 106.05))
	tx(LB, "Тоглогч", 43, 136.13, 11, Color("ffe08a"), 0, 2)
	tx(LB, "26/195", 51.7, 161.03, 11.5, Color("fff3cf"), 0, 2); tx(LB, "21/21", 51.7, 179.03, 11.5, Color("fff3cf"), 0, 2)
	im("vip", Rect2(4, 214.05, 78, 24.44))
	# --- season
	var rem := int(ceil(1800.0 - fmod(Clk.now, 1800.0)))
	var st: String = Clk.SEAN[Clk.si()] + " · %d:%02d" % [rem / 60, rem % 60]
	var sw := Assets.width(IB, st, 9)
	slice("season_fr", Rect2(178, 58, sw + 50, 28), 60.0 / 330.0, 18.0 / 72.0, 14, 5)
	im("se_" + Clk.season(), Rect2(192, 63, 18, 18)); tx(IB, st, 214, 71.2, 9, Color("ffe9b0"), -1, 0)
	# --- right column
	var c := W - 41
	_btn("menu", "bt_menu", Rect2(c - 20.34, 60, 40.69, 42), c, ["Цэс"], 108.66)
	_btn("clan", "bt_clan", Rect2(c - 12.67, 125.31, 25.33, 38), c, ["Клан"], 169.97)
	_btn("fr", "bt_fr", Rect2(c - 18.7, 186.62, 37.41, 42), c, ["Найз"], 235.28)
	_btn("gift", "bt_gift", Rect2(c - 19, 251.93, 38, 38), c, ["Бэлэг"], 296.6); badge(c + 22, 243.93, "5")
	_btn("shop", "bt_shop", Rect2(c - 19.2, 313.24, 38.39, 42), c, ["Дэлгүүр"], 361.9)
	_btn("box", "bt_box", Rect2(c - 20.07, 378.55, 40.14, 42), c, ["Баатрын", "хайрцаг"], 426.33)
	# --- left column
	_btn("obb", "obb", Rect2(24.1, 252, 45.8, 48), 47, ["Баяр"], 305.8)
	tx(IB, "14 өдөр", 47, 317.05, 10, Color("bfe6ff")); badge(62, 247, "!")
	_flakes(t)
	draw_texture_rect(_halo(), Rect2(8, 325.5, 78, 78), false, Color(1, 1, 1, 0.6))
	_btn("ofb", "ofb", Rect2(18.31, 335, 57.39, 58), 47, ["Анхны", "бэлэг"], 399.78)
	tx(LB, "Шинэ", 47, 424.35, 10.5, Color("ffe27a"))
	# --- news line
	if tick_on: _tick(W)
	# --- day mark
	var dx := W * 0.5 + 98
	box(Rect2(dx, 63, 33.7, 26), Color("241709ee"), 2, Color("c9972b"), 13)
	var ph := Clk.phase()
	im("ph_" + ("dawn" if ph == "evening" else ph), Rect2(dx + 8.7, 67.55, 16.3, 16.1))
	# --- chat line and bottom menu
	var bw := (W - 16) / 5.0; var bh := bw * 1.045; var my := H - bh - 11
	var jw := minf(W - 4, 480); var jh := jw * 206 / 1180
	im("chat", Rect2(2, H - round(bh + 11) - jh, jw, jh)); hot.append(["chat", Rect2(2, H - bh - 11 - jh, jw, jh)])
	hot.append(["none", Rect2(0, my, W, H - my)])
	draw_rect(Rect2(0, my, W, H - my), Color("2c1d0f")); draw_rect(Rect2(0, my, W, 3), Color("c9972b"))
	var N := ["Барилга", "Мал", "Баатар", "Дайн", "Зарах"]
	for i in 5:
		var r := Rect2(4 + i * (bw + 2), my + 7, bw, bh)
		im("m" + str(i), r, hit("m" + str(i), r))
		tx(IB, N[i], r.position.x + bw / 2, r.position.y + bh * 0.865, 11.5, Color("ffe9b0"), 0, 2)
	var q := Vector2(4 + bw * 0.9 - 7.5, my + 7 + bh * 0.06 + 7.5); var g := 1 + 0.09 * (1 - cos(t * TAU / 1.4))
	for i in 5: draw_circle(q, (7.5 + 5 - i) * g, Color(1, 0.16, 0.1, 0.10), true, -1, true)
	draw_circle(q, 7.5 * g, Color("ffe9b0"), true, -1, true); draw_circle(q, 5.5 * g, Color("e01b0b"), true, -1, true); draw_circle(q - Vector2(1.2, 1.2) * g, 3.0 * g, Color("f4604f"), true, -1, true); draw_circle(q - Vector2(1.6, 1.6) * g, 1.5 * g, Color("ff8a7a"), true, -1, true)
	Assets.text(get_canvas_item(), "LiberationSerif-Bold", "talnutgiinhaan.com", W - 8, H - 4.6, 13.0, Color(1, 1, 1, 0.4), 1, 0.9, Color(0, 0, 0, 0.25), 1.0, dens)
	# --- short message, the game's own style
	if msg_t > 0:
		var w := Assets.width(IB, msg, 14) + 36
		var r := Rect2((W - w) / 2, H - 175 - 42, w, 42)
		box(r, Color(0, 0, 0, 0.87), 2, Color("ffd770"), 10); tx(IB, msg, W / 2, r.position.y + 21, 14, Color("f3e6c8"), 0, 0)

func _btn(id: String, k: String, r: Rect2, c: float, L: Array, y: float) -> void:
	var m := hit(id, Rect2(c - 35, r.position.y - 2, 70, y + 8 + (L.size() - 1) * 11.55 - r.position.y))
	ims(k, r, m)
	for i in L.size(): tx(IB, L[i], c, y + i * 11.55, 11, Color("fff3cf"))

var halo_t: GradientTexture2D
func _halo() -> Texture2D:
	if halo_t == null:
		halo_t = GradientTexture2D.new(); halo_t.fill = GradientTexture2D.FILL_RADIAL; halo_t.fill_from = Vector2(0.5, 0.5); halo_t.fill_to = Vector2(1, 0.5); halo_t.width = 128; halo_t.height = 128
		var g := Gradient.new(); g.offsets = PackedFloat32Array([0, 0.55, 1]); g.colors = PackedColorArray([Color("ffd35acc"), Color("ff8a1a55"), Color("ff8a1a00")]); halo_t.gradient = g
	return halo_t

# snow falling over the feast button
func _flakes(t: float) -> void:
	var F := Assets.ui("flakes"); var fw := F.get_width() / 9.0; var fh := F.get_height()
	for f in [[0, 15, 0, 4.2, 0.0], [20, 20, 1, 5.4, 1.6], [42, 14, 4, 3.8, 0.9], [9, 13, 6, 4.8, 2.9], [33, 17, 3, 4.6, 3.3], [47, 13, 7, 5.1, 2.2], [24, 12, 8, 4.4, 0.4]]:
		var u: float = fmod(t + f[4], f[3]) / f[3]; var y: float = 224 + 92 * u; var h: float = y + f[1] * 0.5
		var a := clampf((h - 240) / 11.8, 0, 1) * clampf((314 - h) / 19.0, 0, 1)
		if a <= 0: continue
		var dx: float = 10 * u if u < 0.5 else 5 - 14 * (u - 0.5)
		draw_set_transform(Vector2(6 + f[0] + f[1] * 0.5 + dx, h), deg_to_rad(220 * u))
		draw_texture_rect_region(F, Rect2(-f[1] / 2.0, -f[1] / 2.0, f[1], f[1]), Rect2(f[2] * fw, 0, fw, fh), Color(1, 1, 1, a))
	draw_set_transform(Vector2.ZERO)

var tick_c: Control
func _tick(W: float) -> void:
	var r := Rect2(84, 43, W - 162, 20)
	box(r, Color("2a1206d9"), 1, Color("c9972b99"), 10)
	hit("tickx", Rect2(r.end.x - 24, r.position.y - 4, 30, 28))
	var parts := [["trophy", 14.8], [LR, " 1-р улирал дуусахад "], [LB, "40 өдөр"], [LR, " · "], ["swords", 14.8], [LR, " 3 vs 3 Багийн арена"]]
	var tot := 0.0
	for p in parts: tot += p[1] if p[1] is float else Assets.width(p[0], p[1], 12)
	var vw := r.size.x - 22; var x := r.position.x + 1
	if not get_parent().get_parent().frozen: x += vw - fmod(Clk.t * 45.0, vw + tot)
	for p in parts:
		if p[1] is float:
			if x > r.position.x - 4 and x + 8 < r.end.x - 14: im(p[0], Rect2(x + 0.6, 46.6, 13.4, 13.8))
			x += p[1]
			continue
		# only the letters inside the strip are drawn
		var s: String = p[1]
		for ch in s:
			var cw := Assets.width(p[0], ch, 12)
			if x > r.position.x + 1 and x + cw < r.end.x - 20:
				var a := clampf(minf((x - r.position.x) / 13.0, (r.end.x - 20 - x) / 10.0), 0.15, 1.0)
				tx(p[0], ch, x, 54.0, 12, Color(Color("ffd770") if p[0] == LB else Color("fff3cf"), a), -1, 0)
			x += cw
	box(Rect2(r.end.x - 21, 44, 20, 18), Color("2a1608"), 0, Color.BLACK, 8)
	tx(LR, "✕", r.end.x - 11, 54, 11, Color("e8d6a8"), 0, 0)
