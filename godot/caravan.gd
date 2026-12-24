extends Node2D
# The trader's caravan: comes in from the left, stays 100 s, leaves to the right, and is back 450 s later.
const CW := 34.0
const WHO := [45, 32, 13, 10]
var w; var state := ""; var t := 0.0; var gone := 444.0  # the first one comes a few seconds after opening
var p := Vector2(-50, 881.5); var nm := ""; var g := {}; var way := PackedVector2Array()

func step(dt: float) -> void:
	if state == "":
		gone += dt
		if gone > 450:
			gone = 0; state = "in"; t = 0; p.x = -50
			var r := randf() * 99.99
			for i in 4:
				r -= WHO[i]
				if r < 0: g = GX.caravan_in(i); nm = g.n; break
		return
	t += dt
	if w.wall.lv and state in ["in", "out"]:  # with a wall: in through the left gate, out through the right one
		if way.is_empty():
			way = w.wall.route(Vector2(349 + 27, 881.5 + 14), state == "in")
			if state == "in": way.reverse()
		var d := 16 * dt
		while way.size() > 1 and d > 0:
			var l := way[0].distance_to(way[1])
			if d >= l: d -= l; way.remove_at(0)
			else: way[0] = way[0].move_toward(way[1], d); d = 0
		p = way[0] - Vector2(27, 14)
		if way.size() < 2:
			way = PackedVector2Array(); t = 0
			if state == "in": state = "stay"; p = Vector2(349, 881.5)
			else: state = ""; gone = 0; p.y = 881.5
	elif state == "in":
		p.x += 16 * dt
		if p.x >= 349: p.x = 349; state = "stay"; t = 0
	elif state == "stay":
		if t > 100: state = "out"
	else:
		p.x += 16 * dt
		if p.x > w.WW + 60: state = ""; gone = 0

func show_in(v: Rect2) -> void:
	visible = state != "" and v.intersects(Rect2(p.x - 10, p.y - 30, 60, 50))
	if visible: position = Vector2(p.x, p.y + 14); queue_redraw()

func _draw() -> void:
	var T := Clk.t; var h := CW * 331.0 / 720.0; var bob := absf(sin(T * 7)) * 0.7 if state != "stay" else 0.0
	var s := Clk.sun(); var sw := CW * 0.55; var r := Vector2(sw / 2, sw / 6); var off := 0.0; var rot := 0.0; var a := 0.22
	if s.z > 0: off = s.x * sw * 0.38 * s.y; r = Vector2(r.x * (0.9 + 0.55 * s.y), r.y * (1 + 0.1 * s.y)); rot = s.x * 0.12 * s.y; a = 0.30 * s.z
	var D: Array = w.V.disc
	draw_set_transform(Vector2(CW * 0.5 + off, -0.2), rot); draw_texture_rect_region(Assets.t("trees"), Rect2(-r, r * 2), Rect2(D[0], D[1], D[2], D[3]), Color(0, 0, 0, a)); draw_set_transform(Vector2.ZERO)
	draw_texture_rect(Assets.t("caravan"), Rect2(0, -h - bob, CW, h), false)
	if state != "stay": return
	var k: float = maxf(0.12, 9.5 / (w.SC * w.Z) / 7.0); var pw := 70.0 * k; var ph := pw * 143.0 / 340.0; var c := Vector2(CW * 0.5, -h - 2)
	draw_texture_rect(Assets.t("car_sign"), Rect2(c.x - pw / 2, c.y - ph, pw, ph), false)
	Assets.text(get_canvas_item(), "LiberationSans-Bold", "%s · %dс" % [nm, maxi(0, int(ceil(100 - t)))], c.x, c.y - ph * 0.28 + 2.5 * k, 7 * k, Color("ffe9a8"), 0, k, Color(0, 0, 0, 0.9), 1.0, w.SC * w.Z * w.wsc)
	draw_texture_rect(Assets.t("car_pouch"), Rect2(CW - 5, -h * 0.62 + sin(T * 5), 6, 6 * 190.0 / 200.0), false)
