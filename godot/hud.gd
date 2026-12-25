extends Control
# The panels over the village, in css pixels, same places as the current game's CSS.
const IB := "Inter-Bold"        # the game's system-ui text
const LB := "LiberationSans-Bold"  # the game's sans-serif / Arial text
const LR := "LiberationSans-Regular"
var dens := 2.0
static var me := "Тоглогч"
var tick_on := true
var pressed := ""
var msg := ""; var msg_t := 0.0
var hot := []  # [id, Rect2]
var res := ["12.5K", "8.3K", "6.2K", "9.9K", "15.2K", "7.5K", "49.2K", "365"]
var acc := 0.0

var cv: CanvasItem = self  # the layer being drawn
var part := {}; var hots := {}; var cur := ""
var news; var chat := []; var sec := -1; var ph_was := ""; var msg_was := false

# Three layers: "still" is drawn once, "clock" once a second, "live" every frame (snow, red dot).
func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for k in ["still", "top", "clock", "live", "bar", "msg"]:
		var c := Control.new(); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(c); part[k] = c; hots[k] = []; c.draw.connect(_part.bind(k))
	var M = load("res://marquee.gd")
	news = M.new(); part.bar.add_child(news)
	news.parts = [["trophy", 14.8, 13.8, -6.4], [LR, " 1-р улирал дуусахад ", Color("fff3cf")], [LB, BN.days(BN.sleft()), Color("ffd770")], [LR, " · ", Color("fff3cf")], ["swords", 14.8, 13.8, -6.4], [LR, " 3 vs 3 Багийн арена", Color("fff3cf")]]
	for i in 2: var q = M.new(); add_child(q); chat.append(q); q.shadow = 1.0; q.hold = 1.6; q.x = 4.0
	var A := Color("ffd770"); var R := Color("fff3cf")
	chat[0].parts = [["e_chat", 14.9, 12.95, -6.5], [LB, " Энд дарж бүх тоглогчтой чатлаарай", Color.WHITE]]
	chat[1].parts = [["swords", 14.9, 12.95, -6.5], [LB, " ", R], [LB, me, A], [LB, " Түүхэн аяны 3-р бүлгийг давлаа", R], ["", 30.6], ["e_party", 14.9, 12.95, -6.5], [LB, " ", R], [LB, me, A], [LB, " тоглоомд шинээр нэгдлээ! Тавтай морил!", R]]
	resized.connect(relay); count()

func relay() -> void:
	places()
	for k in part: part[k].size = size; part[k].queue_redraw()
	news.dens = dens; news.px = 12.0; news.speed = 45.0; news.x0 = g.nx + 1; news.x1 = g.nx + 228 - 21; news.cy = g.ny + 11
	if world_frozen(): news.x = 0.0
	news.build(3.0, 10.0)
	for i in 2:
		var q = chat[i]; var jw: float = g.jw; q.dens = dens; q.px = maxf(9, jw * 0.0305); q.x0 = g.jx + jw * 0.144; q.x1 = q.x0 + jw * 0.804
		q.cy = g.jy + g.jh * [0.144, 0.479][i] + jw * 0.0221; q.build(jw * 0.024, jw * 0.024)

const OPENS := {m0 = "barilga", m1 = "mal", m2 = "hero", m3 = "dain", m4 = "agh", menu = "menu", prof = "prof", vip = "vip", ofb = "new", gift = "gift", box = "summon", clan = "guild", fr = "soc", shop = "buy", chat = "chat", season = "sealock", pwr = "pwr", herd = "mal", ppl = "wk", quest = "quests"}
var tot := ["", ""]
func main() -> Node: return get_parent().get_parent()
func count() -> void:  # numbers of the top line and under the portrait
	var r := []; for k in ["meat", "milk", "wool", "grain", "wood", "stone", "gold", "alt"]: r.append(GS.cn(GS.res[k]))
	var a := 0; for k in GS.an: a += GS.an[k]
	var p := GS.people(); var t := ["%d/%d" % [a, int(GS.D.pencap[GS.lv("hashaa")]) * 5], "%d/%d" % [p.t, p.m]]
	if HU.D.is_empty(): return
	HQ.open(); var c := HQ.cur(); var z := []
	if c: var v := HQ.val(c); z = [c.t, "Шагнал авах" if v >= c.g else "%s / %s" % [GS.f(v), GS.f(c.g)], v >= c.g]
	if r != res: res = r; part.top.queue_redraw()
	var al: int = EC.ready_().size(); if al < 2: al = 0
	if t != tot or z != qst or EC.pl != pl or al != alln: tot = t; qst = z; pl = EC.pl; alln = al; still()
var pl := 0; var alln := 0
func slot(i: int) -> Vector2: return Vector2(xs[i], 21) if i < xs.size() else Vector2(size.x / 2, 21)  # where a resource stands in the top line
var xs := []
func world_frozen() -> bool: return main().frozen

func tick(dt: float) -> void:
	if msg_t > 0: msg_t -= dt
	if msg_was != (msg_t > 0): msg_was = msg_t > 0; part.msg.queue_redraw()
	var s := int(Clk.now); var p := Clk.phase()
	if s != sec or p != ph_was: sec = s; ph_was = p; part.clock.queue_redraw(); count()
	if tick_on != part.bar.visible: part.bar.visible = tick_on
	if not world_frozen():
		if tick_on: news.step(dt)
		for q in chat: q.step(dt)
	part.live.queue_redraw()

func still() -> void: part.still.queue_redraw()

func _part(k: String) -> void:
	cv = part[k]; hots[k] = []; cur = k
	Assets.hold(); call("_" + k); Assets.flush()
	hot = hots.still + hots.top + hots.clock + (hots.bar if tick_on else [])

func press(q: Vector2) -> bool:
	pressed = ""
	for i in range(hot.size() - 1, -1, -1):
		if hot[i][1].has_point(q): pressed = hot[i][0]; still(); return true
	return false

func release(q: Vector2) -> void:
	for h in hot:
		if h[0] == pressed and h[1].has_point(q):
			if pressed == "tickx": tick_on = false
			elif pressed == "all": EC.take_all(); main().world.signs_now(); count()
			elif OPENS.has(pressed): main().win.open(OPENS[pressed])
			elif pressed == "night": Clk.off = not Clk.off; msg = "Шөнийн харанхуй хаалттай" if Clk.off else "Шөнийн харанхуй нээлттэй"; msg_t = 2.0
			elif pressed != "none": msg = "Энэ цонх дараагийн алхамд нээгдэнэ"; msg_t = 2.2
			break
	pressed = ""; still()

func im(k: String, r: Rect2, c := Color.WHITE) -> void: cv.draw_texture_rect(Assets.ui(k), r, false, c)
func ims(k: String, r: Rect2, c := Color.WHITE) -> void:  # picture with the css drop-shadow(0 2px 2px #000)
	for o in [[0.0, 2.6, 0.35], [-0.9, 2.0, 0.25], [0.9, 2.0, 0.25]]: cv.draw_texture_rect(Assets.ui(k), Rect2(r.position + Vector2(o[0], o[1]), r.size), false, Color(0, 0, 0, o[2]))
	im(k, r, c)

# css border-image: slices in shares of the picture, widths in px
func slice(k: String, r: Rect2, sx: float, sy: float, bx: float, by: float) -> void:
	var t := Assets.ui(k); var S := t.get_size()
	var xs := [r.position.x, r.position.x + bx, r.end.x - bx, r.end.x]; var ys := [r.position.y, r.position.y + by, r.end.y - by, r.end.y]
	var us := [0.0, sx * S.x, S.x - sx * S.x, S.x]; var vs := [0.0, sy * S.y, S.y - sy * S.y, S.y]
	for j in 3:
		if ys[j + 1] - ys[j] <= 0: continue
		for i in 3: cv.draw_texture_rect_region(t, Rect2(xs[i], ys[j], xs[i + 1] - xs[i], ys[j + 1] - ys[j]), Rect2(us[i], vs[j], us[i + 1] - us[i], vs[j + 1] - vs[j]))

func asc(f: String, px: float) -> float: return px * (0.3638 if f == IB else 0.3465)

# one line of text centred on cy; sh: 0 none, 1 soft dark edge (buttons), 2 light edge (panels)
func tx(f: String, s: String, x: float, cy: float, px: float, col: Color, a := 0, sh := 1) -> float:
	var ci := cv.get_canvas_item(); var y := cy + asc(f, px)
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
		s.bg_color = bc; cv.draw_style_box(s, r); s.bg_color = bg; s.set_corner_radius_all(int(maxf(0, rad - bw))); cv.draw_style_box(s, r.grow(-bw))
	else: cv.draw_style_box(s, r)

func badge(x: float, y: float, s: String) -> void:
	box(Rect2(x, y, 18, 18), Color("e03a2c"), 2, Color.WHITE, 9)
	tx(IB, s, x + 9, y + 9, 11, Color.WHITE, 0, 0)

func hit(id: String, r: Rect2) -> Color:
	hots[cur].append([id, r])
	return Color(1.25, 1.25, 1.25) if pressed == id else Color.WHITE

# Landscape places. Every picture and label keeps its size; only the place is new.
var sl := 8.0; var sr := 8.0; var sb := 6.0   # clear of the notch (left, right) and the home bar (below)
var g := {}
func places() -> void:
	var W := size.x; var H := size.y
	var bw := minf(73.2, ((W - sl - sr) * 0.5) / 5.0 - 2); var bh := bw * 1.045
	g = {bw = bw, bh = bh, mx = W - sr - 5 * bw - 8, my = H - sb - bh, jw = minf(480, W - sl - sr - 5 * bw - 8 - 12), rx = (W - 378) / 2, c = W - sr - 33, L = sl + 39}
	g.jh = g.jw * 206 / 1180; g.jx = sl; g.jy = H - sb - g.jh; g.ny = 41.0; g.nx = W / 2 - 199

func _top() -> void:
	# --- resources: top, middle
	var R := Rect2(g.rx, 4, 378, 34)
	hots[cur].append(["none", R])
	slice("res_fr", R, 0.2, 0.0, 40, 0)
	var av := 378.0 - 48 - 32; var k := 1.0; var ws := []
	for s in res: ws.append(Assets.width(IB, s, 10.5))
	for _i in 4:
		var tot := 0.0
		for w in ws: tot += (20 + w) * k + 1 + k
		if tot <= av + 0.5: break
		k = maxf(0.62, k * av / tot * 0.98)
	var used := 0.0
	for w in ws: used += (20 + w) * k + k
	var gap := maxf(0, (av - used) / (res.size() - 1)); var x: float = R.position.x + 40.0
	xs = []
	for i in res.size():
		im("r" + str(i), Rect2(x, 21 - 9 * k, 18 * k, 18 * k))
		xs.append(x + 9 * k); tx(IB, res[i], x + 20 * k, 21, 10.5 * k, Color.WHITE, -1, 0)
		x += (20 + ws[i]) * k + k + gap
func _still() -> void:
	var W := size.x; var H := size.y
	# --- left: portrait, name, VIP, then the first gift
	var o := Vector2(g.L - 43, -37)
	for h in [["prof", 42, 77], ["pwr", 119, 32], ["herd", 151, 19], ["ppl", 170, 40], ["vip", 206, 50]]: hots[cur].append([h[0], Rect2(o + Vector2(4, h[1]), Vector2(78, h[2]))])
	im("avi_c", Rect2(o + Vector2(21, 54), Vector2(44, 44))); im("avf", Rect2(o + Vector2(7.72, 41.35), Vector2(71.37, 69.88)))
	tx(LB, str(EC.pl), o.x + 65, o.y + 98.0, 10, Color("ffe9a8"), 0, 2)
	im("hudp", Rect2(o + Vector2(4, 109), Vector2(78, 106.05)), Color(0, 0, 0, 0.4)); im("hudp", Rect2(o + Vector2(4, 107), Vector2(78, 106.05)))
	tx(LB, me, o.x + 43, o.y + 136.13, 11, Color("ffe08a"), 0, 2)
	tx(LB, tot[0], o.x + 51.7, o.y + 161.03, 11.5, Color("fff3cf"), 0, 2); tx(LB, tot[1], o.x + 51.7, o.y + 179.03, 11.5, Color("fff3cf"), 0, 2)
	im("vip", Rect2(o + Vector2(4, 214.05), Vector2(78, 24.44)))
	var e := ev()
	var f := e + Vector2(0, -4)
	cv.draw_texture_rect(_halo(), Rect2(f + Vector2(-39, -9.5), Vector2(78, 78)), false, Color(1, 1, 1, 0.6))
	_btn("ofb", "ofb", Rect2(f + Vector2(-28.69, 0), Vector2(57.39, 58)), f.x, ["Анхны", "бэлэг"], f.y + 64.78)
	tx(LB, "Шинэ", f.x, f.y + 89.35, 10.5, Color("ffe27a"))
	# --- right: menu, clan, friends, shop; beside them gifts and the hero box
	var c: float = g.c; var y := 6.0
	_btn("menu", "bt_menu", Rect2(c - 20.34, y, 40.69, 42), c, ["Цэс"], y + 48.66); y += 65
	_btn("clan", "bt_clan", Rect2(c - 12.67, y, 25.33, 38), c, ["Клан"], y + 44.66); y += 61.3
	if not EC.shut("fr"): _btn("fr", "bt_fr", Rect2(c - 18.7, y, 37.41, 42), c, ["Найз"], y + 48.66); y += 65
	if not EC.shut("shop"): _btn("shop", "bt_shop", Rect2(c - 19.2, y, 38.39, 42), c, ["Дэлгүүр"], y + 48.66)
	c -= 74; y = 6
	_btn("gift", "bt_gift", Rect2(c - 19, y + 2, 38, 38), c, ["Бэлэг"], y + 48.66); if HU.gcount(): badge(c + 14, y - 2, str(HU.gcount())); y += 65
	_btn("box", "bt_box", Rect2(c - 20.07, y - 2, 40.14, 42), c, ["Баатрын", "хайрцаг"], y + 45.78)
	if alln: var A := Rect2(W - sr - 160, g.my - 40, 156, 32); var hc := hit("all", A); box(A, Color("e0a92e") * hc, 2, Color("f6e3a0"), 11); tx(LB, "Бүгдийг авах", A.position.x + 66, A.position.y + 16, 14, Color("3b2200"), 0, 0); badge(A.end.x - 26, A.position.y + 7, str(alln))
	# --- below: chat on the left, the five big buttons on the right
	_quest(); var J := Rect2(g.jx, g.jy, g.jw, g.jh); im("chat", J); hots[cur].append(["chat", J])
	var N := ["Барилга", "Мал", "Баатар", "Дайн", "Зарах"]
	for i in 5:
		var r := Rect2(g.mx + i * (g.bw + 2), g.my, g.bw, g.bh)
		im("m" + str(i), r, hit("m" + str(i), r))
		tx(IB, N[i], r.position.x + g.bw / 2, r.position.y + g.bh * 0.865, 11.5 * g.bw / 73.2, Color("ffe9b0"), 0, 2)
	Assets.text(cv.get_canvas_item(), "LiberationSerif-Bold", "talnutgiinhaan.com", W - sr - 4, H - 4.6, 13.0, Color(1, 1, 1, 0.4), 1, 0.9, Color(0, 0, 0, 0.25), 1.0, dens)

var qst := []  # the quest that is being done: [text, progress, prize is ready]
func _quest() -> void:  # over the chat, beside the first gift
	if qst.is_empty(): return
	var r := Rect2(g.L + 36, g.jy - 42, 226, 36); var on: bool = qst[2]; hit("quest", r)
	box(r, Color("241709e6"), 1.6, Color("ffd24a") if on else Color("c9972b"), 11); cv.draw_circle(Vector2(r.position.x + 18, r.position.y + 18), 6, Color("ffd24a") if on else Color("c9972b"), false, 2.2, true); cv.draw_circle(Vector2(r.position.x + 18, r.position.y + 18), 2.4, Color("ffe9b0"), true, -1, true)
	var px := minf(11.5, 11.5 * 184 / maxf(1, Assets.width(IB, qst[0], 11.5))); tx(IB, qst[0], r.position.x + 33, r.position.y + 12, px, Color("fff3cf"), -1, 0); tx(IB, qst[1], r.position.x + 33, r.position.y + 26, 11, Color("9bf07a") if on else Color("ffd770"), -1, 0)

func ev() -> Vector2: return Vector2(g.L - 6, g.jy - 98)

# --- season and time, then day mark: right of the news line, under the resources
func _clock() -> void:
	var rem := int(ceil(1800.0 - fmod(Clk.now, 1800.0)))
	var st: String = Clk.SEAN[Clk.si()] + " · %d:%02d" % [rem / 60, rem % 60]
	var sw := Assets.width(IB, st, 9); var x: float = g.nx + 236; var y: float = g.ny - 4
	hots[cur].append(["season", Rect2(x, y - 6, 124, 40)]); hots[cur].append(["night", Rect2(x + 128, y - 6, 44, 40)])
	slice("season_fr", Rect2(x, y, sw + 50, 28), 60.0 / 330.0, 18.0 / 72.0, 14, 5)
	im("se_" + Clk.season(), Rect2(x + 14, y + 5, 18, 18)); tx(IB, st, x + 36, y + 13.2, 9, Color("ffe9b0"), -1, 0)
	x += 128
	box(Rect2(x, y + 1, 33.7, 26), Color("241709ee"), 2, Color("c9972b"), 13)
	var ph := Clk.phase()
	im("ph_" + ("dawn" if ph == "evening" else ph), Rect2(x + 8.7, y + 5.55, 16.3, 16.1))

func _live() -> void:
	var t := Clk.t
	var q := Vector2(g.mx + g.bw * 0.9 - 7.5, g.my + g.bh * 0.06 + 7.5); var k := 1 + 0.09 * (1 - cos(t * TAU / 1.4))
	for i in 5: cv.draw_circle(q, (7.5 + 5 - i) * k, Color(1, 0.16, 0.1, 0.10), true, -1, true)
	cv.draw_circle(q, 7.5 * k, Color("ffe9b0"), true, -1, true); cv.draw_circle(q, 5.5 * k, Color("e01b0b"), true, -1, true); cv.draw_circle(q - Vector2(1.2, 1.2) * k, 3.0 * k, Color("f4604f"), true, -1, true); cv.draw_circle(q - Vector2(1.6, 1.6) * k, 1.5 * k, Color("ff8a7a"), true, -1, true)

func _msg() -> void:
	var W := size.x; var H := size.y
	# --- short message, the game's own style
	if msg_t > 0:
		var w := Assets.width(IB, msg, 14) + 36
		var r := Rect2((W - w) / 2, H * 0.5 - 21, w, 42)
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

func _bar() -> void:
	var r := Rect2(g.nx, g.ny, 228, 20)
	box(r, Color("2a1206d9"), 1, Color("c9972b99"), 10)
	hit("tickx", Rect2(r.end.x - 24, r.position.y - 4, 30, 28))
	box(Rect2(r.end.x - 21, g.ny + 1, 20, 18), Color("2a1608"), 0, Color.BLACK, 8)
	tx(LR, "✕", r.end.x - 11, g.ny + 11, 11, Color("e8d6a8"), 0, 0)
