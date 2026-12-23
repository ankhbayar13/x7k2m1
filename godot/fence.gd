extends Node2D
# Fence on the border of closed zones, one row (hz) or a 20-unit piece of a column (vt). Same shapes and colours as the current game.
var w; var st := {}; var hz = null; var vt = null; var a := 0.0; var b := 0.0
var c := {}

func show_in(v: Rect2) -> void:
	var r := Rect2(hz.a - 6, hz.y - 14, hz.b - hz.a + 12, 16) if hz else Rect2(vt.x - 8, a - 14, 18, b - a + 16)
	visible = v.intersects(r)
	if visible: queue_redraw()

func R(x: float, y: float, ww: float, hh: float, col: String) -> void: draw_rect(Rect2(x, y, ww, hh), c[col])
func tri(p: Array, col: String) -> void: draw_colored_polygon(PackedVector2Array(p), c[col])

func _ready() -> void:
	for k in ["wood", "lite", "rail", "ink"]: c[k] = Color(st[k])
	c.blue = Color("2e6db4"); c.gold = Color("e2b64a"); c.snow = Color("f3f7fa"); c.s1 = Color("625d54"); c.s2 = Color("8c867b"); c.s3 = Color("c4bfb1"); c.sh = Color(0, 0, 0, 0.2)

func post(x: float, y: float, h: float, big: bool) -> void:
	var q := 0.95 if big else 0.62
	R(x - q - 0.2, y - 0.2, q * 2 + 1, 0.7, "sh"); R(x - q - 0.3, y - h - 0.3, q * 2 + 0.6, h + 0.3, "ink"); R(x - q, y - h, q * 2, h, "wood"); R(x - q, y - h, q * 0.7, h, "lite")
	tri([Vector2(x - q - 0.3, y - h - 0.3), Vector2(x, y - h - 1.8), Vector2(x + q + 0.3, y - h - 0.3)], "ink")
	tri([Vector2(x - q, y - h - 0.2), Vector2(x, y - h - 1.4), Vector2(x + q, y - h - 0.2)], "snow" if w.season == 3 else "gold" if st.gold else "lite")

func pillar(x: float, y: float, wy: float) -> void:
	var h: float = st.h * 1.6; post(x, y, h, true)
	R(x - 1.05, y - h * 0.55, 2.1, 1, "blue"); R(x - 1.05, y - h * 0.55, 2.1, 0.28, "gold")
	var t := y - h - 1.6; var v := sin(Clk.t * 3 + x * 0.7) * 0.55
	R(x - 0.18, t - 3, 0.36, 1.7, "ink"); tri([Vector2(x + 0.15, t - 3), Vector2(x + 4.6 + v, t - 1.9 + v * 0.3), Vector2(x + 0.15, t - 0.8)], "blue"); R(x + 0.15, t - 3, 1.1, 0.4, "gold")

func _draw() -> void:
	var s: Dictionary = st; var x0: float = w.cam.x - 10; var x1: float = w.cam.x + w.W / w.Z + 10
	if hz:
		var p := maxf(hz.a, x0); var q := minf(hz.b, x1)
		if q <= p: return
		if s.stone: R(p, -2.3, q - p, 2.3, "s1"); R(p, -2.1, q - p, 1.6, "s2"); R(p, -2.1, q - p, 0.55, "s3")
		for f in [0.74, 0.36]:
			var y: float = -s.h * f
			R(p, y - 0.55, q - p, 1.1, "ink"); R(p, y - 0.35, q - p, 0.7, "rail"); R(p, y - 0.35, q - p, 0.25, "lite")
			if w.season == 3: R(p, y - 0.75, q - p, 0.4, "snow")
		var ln: float = hz.b - hz.a; var n := maxi(1, roundi(ln / 4)); var d := ln / n
		for i in range(maxi(0, int((p - hz.a) / d) - 1), n + 1):
			var x: float = hz.a + i * d
			if x >= p - 1 and x <= q + 1: post(x, 0, s.h, false)
		n = maxi(1, roundi(ln / 70))
		for i in n + 1:
			var x: float = hz.a + i * ln / n
			if x >= p - 3 and x <= q + 3: pillar(x, 0, 0)
		return
	var X: float = vt.x; var ry: float = a - b - s.h * 0.62; var le := b - a
	if s.stone: R(X - 1.2, -le - 2.3, 2.4, le + 2.3, "s1"); R(X - 1, -le - 2.1, 2, le + 1.6, "s2"); R(X - 1, -le - 2.1, 2, le + 0.4, "s3")
	R(X - 0.6, ry, 1.2, le, "ink"); R(X - 0.38, ry, 0.76, le, "rail"); R(X - 0.38, ry, 0.26, le, "lite")
	var ln: float = vt.b - vt.a; var n := maxi(1, roundi(ln / 4)); var d := ln / n; var last: bool = b >= vt.b - 0.01
	for i in range(ceili((a - vt.a) / d - 1e-6), (n if last else ceili((b - vt.a) / d - 1e-6) - 1) + 1): post(X, vt.a + i * d - b, s.h, false)
	n = maxi(1, roundi(ln / 70))
	for i in n + 1:
		var y: float = vt.a + i * ln / n
		if y >= a - 0.01 and (y < b or last) and y <= b + 0.01: pillar(X, y - b, 0)
