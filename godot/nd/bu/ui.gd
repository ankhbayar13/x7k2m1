# Naadam: wrestling, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Control
const Body = preload("res://nd/bu/body.gd")
const Hat = preload("res://nd/bu/hat.gd")
var m; var fps:= 0.0; var pop:={}
var S:= Vector2(1280, 590); var k:= 1.0; var F:= ThemeDB.fallback_font
var bt:={}
const JC:= Vector2(212, 425); const JR:= 84.0
const HX:= 158.0
const TIER:= [Color(0.8, 0.52, 0.3), Color(0.8, 0.84, 0.9), Color(1.0, 0.8, 0.28)]
func hat(p: Vector2, i: int, r: int, z: float) -> void:
	var n:= Hat.stripes(r); var L:= z * (0.66 + 0.08 * n)
	for q in 2:
		var x0:= (q * 2.0 - 1.0) * z * 0.13; var hw:= z * 0.165; var N:= 7; var C: Array[Vector2] = []
		var at:= func(k: float) -> Vector2: return p + Vector2(x0 * (1.0 + 0.3 * k) + sin(m.swx[i] * 0.9) * L * k * k * 0.55 + sin(m.gt * 2.6 + q * 1.1 + k * 4.0) * z * 0.03 * k, z * 0.5 + L * k)
		for j in N + 1: C.append(at.call(float(j) / N))
		for e in 2:
			var h_:= hw + (1.3 if e == 0 else -0.2); var rc:= Color(0.92, 0.62, 0.18) if e == 0 else Color(0.74, 0.06, 0.06) if q == 0 else Color(0.66, 0.045, 0.05); var X:= Vector2(h_, 0)
			for j in N: quad((C[j] - X) * k, (C[j] + X) * k, (C[j + 1] + X) * k, (C[j + 1] - X) * k, rc, rc)
			draw_primitive(PackedVector2Array([(C[N] - X) * k, (C[N] + X) * k, (C[N] + Vector2(0, z * 0.14 + (1.8 if e == 0 else -0.2))) * k]), PackedColorArray([rc, rc, rc]), UV0)
		for j in n:
			var v: Vector2 = at.call(0.97 - j * 0.118); var d:= Vector2(0, z * 0.13); var t2:= Vector2(0, z * 0.021); var X:= Vector2(hw * 0.95, 0); var gc:= Color(1.0, 0.84, 0.3)
			quad((v - X - t2) * k, (v + d - t2) * k, (v + d + t2) * k, (v - X + t2) * k, gc, gc); quad((v + d - t2) * k, (v + X - t2) * k, (v + X + t2) * k, (v + d + t2) * k, gc, gc)
	var w:= z * 2.1; draw_texture_rect_region(Body.tx("hatp"), Rect2((p - Vector2(w * 0.5, z * 0.8)) * k, Vector2(w, w * 0.75) * k), Rect2(Hat.tier(r) * 320, 0, 320, 240))
	if r < 0: return
	var bw:= z * 0.62; var c:= p + Vector2(0, z * 0.4)
	draw_texture_rect_region(Body.tx("wrb"), Rect2((c - Vector2(bw * 0.5, bw * 0.6)) * k, Vector2(bw, bw * 1.2) * k), Rect2(r % 4 * 160, r / 4 * 192, 160, 192))
const UK:={"pan": [0.0, 0.0, 760.0, 567.0], "qr": [764.0, 0.0, 280.0, 280.0], "rr": [1048.0, 0.0, 260.0, 273.0], "rg": [0.0, 571.0, 260.0, 273.0], "rb": [264.0, 571.0, 260.0, 273.0], "pr": [528.0, 571.0, 420.0, 231.0], "pg": [952.0, 571.0, 420.0, 231.0], "pb": [0.0, 848.0, 420.0, 231.0], "hm": [424.0, 848.0, 220.0, 220.0], "sk": [648.0, 848.0, 210.0, 210.0], "ht": [862.0, 848.0, 200.0, 200.0], "b0": [1066.0, 848.0, 184.0, 184.0], "run": [1254.0, 848.0, 168.0, 168.0], "jump": [0.0, 1083.0, 168.0, 168.0], "stretch": [172.0, 1083.0, 168.0, 168.0], "stone": [344.0, 1083.0, 168.0, 168.0], "flex": [516.0, 1083.0, 168.0, 168.0], "cloth": [688.0, 1083.0, 168.0, 168.0], "ar0": [860.0, 1083.0, 160.0, 160.0], "ar1": [1024.0, 1083.0, 160.0, 160.0], "ar2": [1188.0, 1083.0, 160.0, 160.0], "ar3": [1352.0, 1083.0, 160.0, 160.0], "frm": [0.0, 1255.0, 1000.0, 150.0], "back": [1004.0, 1255.0, 150.0, 150.0], "ubar": [0.0, 1409.0, 760.0, 135.0], "trophy": [764.0, 1409.0, 132.0, 132.0], "flags": [900.0, 1409.0, 132.0, 132.0], "lock": [1036.0, 1409.0, 120.0, 120.0], "btx": [0.0, 1548.0, 520.0, 104.0], "son": [524.0, 1548.0, 380.0, 104.0], "soff": [908.0, 1548.0, 380.0, 104.0], "btn": [0.0, 1656.0, 520.0, 102.0], "lvb": [524.0, 1656.0, 520.0, 90.0], "star": [1048.0, 1656.0, 64.0, 64.0], "star0": [1116.0, 1656.0, 64.0, 64.0]}
const DARK:= Color(0.18, 0.09, 0.02)
func spr(n: String, c: Vector2, w: float, a:= 1.0, tint:= Color.WHITE) -> void:
	var q: Array = UK[n]; var h: float = w * q[3] / q[2]; draw_texture_rect_region(Body.tx("ui"), Rect2((c - Vector2(w, h) * 0.5) * k, Vector2(w, h) * k), Rect2(q[0], q[1], q[2], q[3]), Color(tint, a))
func cut(n: String, x: float, y: float, w: float, h: float, xs: Array, ys: Array, xd: Array, yd: Array, a:= 1.0) -> void:
	var q: Array = UK[n]; var tx:= Body.tx("ui")
	for i in xs.size() - 1:
		for j_ in ys.size() - 1:
			if xd[i + 1] - xd[i] > 0.2 and yd[j_ + 1] - yd[j_] > 0.2: draw_texture_rect_region(tx, Rect2((x + xd[i]) * k, (y + yd[j_]) * k, (xd[i + 1] - xd[i]) * k + 0.5, (yd[j_ + 1] - yd[j_]) * k + 0.5), Rect2(q[0] + xs[i], q[1] + ys[j_], xs[i + 1] - xs[i], ys[j_ + 1] - ys[j_]), Color(1, 1, 1, a))
func pill(n: String, c: Vector2, w: float, h: float, a:= 1.0) -> void:
	var q: Array = UK[n]; var m0: float ={"btn": 66.0, "btx": 66.0, "son": 84.0, "soff": 84.0, "lvb": 46.0, "ubar": 108.0}[n]; var md:= minf(m0 * h / q[3], w * 0.5); cut(n, c.x - w * 0.5, c.y - h * 0.5, w, h, [0.0, m0, q[2] - m0, q[2]], [0.0, q[3]], [0.0, md, w - md, w], [0.0, h], a)
func gem(n: String, c: Vector2, w: float, h: float, a:= 1.0) -> void:
	var q: Array = UK[n]; var H:= h * 1.22; var z: float = H / q[3]; var e:= minf(112.0 * z, w * 0.3); var o:= minf(72.0 * z, w * 0.2); cut(n, c.x - w * 0.5, c.y - H * 0.5, w, H, [0.0, 112.0, 138.0, 282.0, 308.0, 420.0], [0.0, q[3]], [0.0, e, w * 0.5 - o, w * 0.5 + o, w - e, w], [0.0, H], a)
func rim(c: Vector2, w: float, H: float) -> void:
	var z:= H / 150.0; cut("frm", c.x - w * 0.5, c.y - H * 0.5, w, H, [0.0, 130.0, 386.0, 614.0, 870.0, 1000.0], [0.0, 150.0], [0.0, 130.0 * z, w * 0.5 - 114.0 * z, w * 0.5 + 114.0 * z, w - 130.0 * z, w], [0.0, H])
func wood(x: float, y: float, w: float, h: float, z:= 0.4, a:= 1.0) -> void:
	z = minf(z, minf(w / 520.0, h / 270.0)); var c:= 126.0 * z; var o:= 130.0 * z; cut("pan", x, y, w, h, [0.0, 126.0, 250.0, 510.0, 634.0, 760.0], [0.0, 126.0, 441.0, UK.pan[3]], [0.0, c, w * 0.5 - o, w * 0.5 + o, w - c, w], [0.0, c, h - c, h], a)
const GOLD:= Color(1, 0.82, 0.3); const CREAM:= Color(1, 0.97, 0.88)
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE
var SL:= 0.0; var FS:= Vector2.ZERO
func veil(c: Color) -> void: draw_rect(Rect2(-SL, 0, FS.x, FS.y), c)
func lay() -> void:
	var s: Vector2 = get_viewport().get_visible_rect().size; var por: bool = s.x < s.y
	FS = Vector2(s.y, s.x) if por else s; SL = m.safe.x; S = Vector2(FS.x - SL - m.safe.y, FS.y); k = S.y / 590.0
	draw_set_transform_matrix((Transform2D(Vector2(0, 1), Vector2(-1, 0), Vector2(s.x, 0)) if por else Transform2D.IDENTITY) * Transform2D(0.0, Vector2(SL, 0)))
	var W:= S.x / k; bt ={}
	match m.st:
		"make":
			var px:= W - 268.0; bt ={"done": [Vector2(px + 110, 540), 204.0, 58.0]}
			if m.mset == 0:
				bt["undo"] = [Vector2(px - 110, 540), 204.0, 58.0]
				for i in 3: bt["-%d" % i] = [Vector2(px - 188, 262 + i * 84), 56.0, 56.0]; bt["+%d" % i] = [Vector2(px + 188, 262 + i * 84), 56.0, 56.0]
			else:
				bt["buy" if m.shop else "rnd"] = [Vector2(px - 110, 540), 204.0, 58.0]
				for i in 4: bt["c%d" % i] = [Vector2(px - 165 + i * 110, 52), 108.0, 46.0]
				if not m.shop:
					for i in 8: bt["t%d" % (i + 1)] = [Vector2(px - 165 + (i % 4) * 110, 98 + (i / 4) * 40), 106.0, 38.0]
					if m.fchg(): bt["undo"] = [Vector2(px + 130, 484), 150.0, 40.0]
				var op: Array = m.mk_opts(); var c3:= 4 if m.mkt == 1 or m.shop else 3 if m.mkt == 6 else 1; var bw:= 436.0 / c3 - (8.0 if m.shop else 12.0); var bh:= 90.0 if m.shop else 84.0 if m.mkt == 1 else 92.0 if m.mkt == 6 else 52.0
				var y0:= 128.0 if m.shop else 212.0 if c3 > 1 else 192.0
				for i in op.size(): bt["o%d" % i] = [Vector2(px - 218 + (i % c3 + 0.5) * 436.0 / c3, y0 + (i / c3) * (bh + (7.0 if m.shop else 8.0))), bw, bh]
				if m.sld().size() > 0: bt["zero"] = [Vector2(px - 130, 484), 150.0, 40.0]
		"gym":
			bt ={"back": [Vector2(64, 52), 76.0, 76.0]}
			if m.gph == 1:
				if m.gk == "run": bt["gL"] = [Vector2(W - 300, 470), 80.0]; bt["gR"] = [Vector2(W - 118, 470), 80.0]
				else: bt["gT"] = [Vector2(W - 136, 450), 96.0]
			elif m.gph == 2: bt["gdone"] = [Vector2(W * 0.5, 470), 250.0, 66.0]
		"menu":
			if m.scr == "find": bt ={}
			elif m.scr in ["rank", "train", "nad"]:
				bt ={"back": [Vector2(64, 52), 76.0, 76.0]}
				if m.scr == "train": for i in 4: bt["g%d" % i] = [Vector2(W * 0.5 + (i - 1.5) * 256.0, 482), 196.0, 56.0]
				if m.scr == "nad":
					if m.nv.k >= 0: bt["fight"] = [Vector2(W * 0.5, 526), 270.0, 68.0]
					else: for i in 3: bt["n%d" % i] = [Vector2(W * 0.5 + (i - 1) * 336.0, 462), 230.0, 60.0]
			else:
				bt ={"find": [Vector2(W - 178, 452), 306.0, 82.0], "prac": [Vector2(W - 178, 540), 306.0, 74.0], "a-": [Vector2(174, 184), 40.0, 40.0], "a+": [Vector2(314, 184), 40.0, 40.0]}
				if m.live: bt["exit"] = [Vector2(W - 92, 96), 150.0, 46.0]
				for i in 5: bt["m%d" % i] = [Vector2(64, 82 + i * 107), 84.0, 78.0]
		"end":
			if m.edone():
				var two: bool = m.mode != "nad" or m.nadnext(); bt ={"menu": [Vector2(W * 0.5 + (170.0 if two else 0.0), 492), 300.0, 80.0]}
				if two: bt["next" if m.mode == "nad" else "again"] = [Vector2(W * 0.5 - 170.0, 492), 300.0, 80.0]
		"free": bt ={"grip": [Vector2(W - 126, 452), 76.0], "shoot": [Vector2(W - 288, 492), 60.0]}
		"grip": bt ={"throw": [Vector2(W - 126, 452), 80.0], "break": [Vector2(W - 288, 492), 54.0]}
	if m.st in ["free", "grip", "throw", "fall"] and m.prac >= 0: bt["menu"] = [Vector2(96, 40), 104.0, 42.0]
func slider(q: Vector2) -> int:
	for i in m.sld().size(): if absf(q.y - (224.0 + i * 94.0)) < 38.0 and q.x > S.x / k - 268.0 - 235.0: return i
	return -1
func sval(q: Vector2) -> float: return (q.x - (S.x / k - 268.0 - 200.0)) / 400.0
func money(p: Vector2, a: Array, z: float, al:= 0) -> void:
	var t:= ""; if a[0] > 0: t = "%d Зоос" % a[0]
	if a[1] > 0: t += ("  " if t != "" else "") + "%d Алт" % a[1]
	txt(p, t if t != "" else "Үнэгүй", z, GOLD, al, 4)
func makeui(W: float) -> void:
	var px:= W - 268.0; wood(px - 258, 2, 516, 586, 0.36)
	if m.mset == 1:
		for i in 4: tab("c%d" % i, ["Зодог", "Шуудаг", "Гутал", "Царай"][i], (i == m.mkt) if m.shop else i == 3)
		if not m.shop: for i in 8: tab("t%d" % (i + 1), m.MKT[i + 1], i + 1 == m.mkt)
	txt(Vector2(170, 562), "Чирж эргүүлнэ", 18, Color(1, 1, 1, 0.8), 1); wallet(16.0, 34.0)
	var fc: int = m.fcost(); box("done", "Болсон" if fc == 0 else "%d Алт" % fc, Color(0.2, 0.5, 0.34) if fc == 0 else Color(0.76, 0.16, 0.1))
	if m.shop: shopui(W, px); return
	if bt.has("rnd"): box("rnd", "Санамсаргүй", Color(0.3, 0.26, 0.24))
	if bt.has("undo"): box("undo", "Болих", Color(0.3, 0.26, 0.24))
	if m.smt > 0.0: txt(Vector2((W - 516) * 0.5, 220), m.smsg, 28, GOLD, 1, 8)
	var cm: Array = m.cm(m.look, 0.0); var sl: Array = m.sld()
	for i in sl.size():
		var y:= 224.0 + i * 94.0; var v: float = m.sget(i); var x:= px - 200 + 400 * v; txt(Vector2(px - 200, y - 34), sl[i][0], 23, CREAM); var c0: float = px - 200.0 if sl[i][2] < 0 else px
		txt(Vector2(px + 200, y - 34), "%d%%" % roundi(v * 100.0) if sl[i][2] < 0 else "%+d" % roundi(v * 200.0 - 100.0), 23, GOLD, 2)
		draw_line(Vector2(px - 200, y) * k, Vector2(px + 200, y) * k, Color(0.02, 0.01, 0.01, 0.8), 16 * k, true); draw_line(Vector2(c0, y) * k, Vector2(x, y) * k, Color(0.93, 0.72, 0.24), 10 * k, true)
		if sl[i][2] >= 0: draw_line(Vector2(px, y - 11) * k, Vector2(px, y + 11) * k, Color(1, 1, 1, 0.5), 3 * k)
		spr("b0", Vector2(x, y), 50.0)
	if m.mset == 0:
		txt(Vector2(px, 72), "Биеийн хүч", 32, GOLD, 1, 7); var lf: int = m.pleft(); txt(Vector2(px, 124), "Үлдсэн оноо: %d" % lf, 27, GOLD if lf > 0 else Color(1, 1, 1, 0.7), 1); txt(Vector2(px, 160), m.rname(m.rk[0]), 18, Color(1, 0.95, 0.85, 0.85), 1)
		for i in 3:
			var y:= 262.0 + i * 84.0; txt(Vector2(px - 155, y - 24), ["Өндөр", "Жин", "Булчин"][i], 22, CREAM); txt(Vector2(px + 155, y - 24), ["%d см" % cm[0], "%d кг" % cm[1], "%d%%" % roundi(m.look.m * 100.0)][i], 22, GOLD, 2)
			for q in m.PMAX: draw_rect(Rect2((px - 155 + q * 15.5) * k, (y + 2) * k, 12.5 * k, 20 * k), (Color(1, 0.55, 0.2) if q >= m.pb0[i] else Color(0.93, 0.72, 0.24)) if q < m.pb[i] else Color(0.02, 0.01, 0.01, 0.9))
			box("-%d" % i, "–", Color(0.42, 0.36, 0.34) if m.pb[i] > m.pb0[i] else Color(0.2, 0.17, 0.15)); box("+%d" % i, "+", Color(0.2, 0.5, 0.34) if lf > 0 and m.pb[i] < m.PMAX else Color(0.2, 0.17, 0.15))
		txt(Vector2(px, 488), "Шинэ цол авахад 3 оноо нэмэгдэнэ", 18, Color(1, 0.95, 0.85, 0.85), 1)
	if bt.has("zero"): box("zero", "Анхных нь", Color(0.3, 0.26, 0.24))
	if sl.is_empty() and m.mset == 1:
		var op: Array = m.mk_opts(); var cur: int = m.look[m.MKK[m.mkt]]
		for i in op.size():
			if m.mkt == 6:
				var b: Array = bt["o%d" % i]; var tn: Color = Body.TONE[i]; box("o%d" % i, "", Color(0.7 * tn.r, 0.465 * tn.g, 0.335 * tn.b) * 1.18)
				if i == cur: arc_(b[0] * k, 30 * k, 0, TAU, 40, CREAM, 6 * k, true)
			else: tab("o%d" % i, op[i], i == cur)
const TN:= ["Энгийн", "Торгон", "Хатгамал", "Хааны", "Цолны"]
const TC:= [Color(0.75, 0.72, 0.66), Color(0.45, 0.8, 0.95), Color(0.8, 0.55, 1.0), Color(1.0, 0.8, 0.28), Color(1.0, 0.45, 0.32)]
func shopui(W: float, px: float) -> void:
	pass
	var op: Array = m.mk_opts(); var cur: int = m.look[m.SK[m.mkt]]
	for i in op.size():
		var d: Array = m.item(i); var b: Array = bt["o%d" % i]; var c: Vector2 = b[0]; var h: Vector2 = Vector2(b[1], b[2]); var g:= Rect2((c - h * 0.5) * k, h * k); var bd:= (5.0 if i == m.pick else 2.5) * k; rbox(g, 12 * k, CREAM if i == m.pick else (TC[d[1]] as Color).darkened(0.2)); rbox(g.grow(-bd), 12 * k - bd, Color(0.16, 0.12, 0.09))
		var r:= Rect2((c + Vector2(-h.x * 0.5 + 9, -h.y * 0.5 + 9)) * k, Vector2(h.x - 18, 38) * k); draw_rect(r, Color(d[2])); draw_rect(Rect2(r.position + Vector2(0, r.size.y - 9 * k), Vector2(r.size.x, 4 * k)), Color(d[3]))
		if m.mkt < 2 and d[5] > 0: draw_texture_rect_region(patt(d[5]), Rect2(r.position, r.size - Vector2(0, 11 * k)), Rect2(0, 0, 256, 256.0 * 27.0 / (h.x - 18)), Color(d[4]))
		var nm: String = d[0]; txt(c + Vector2(0, 14), nm, 15 if nm.length() < 12 else 13 if nm.length() < 13 else 11.5, CREAM, 1, 3)
		if i == cur: txt(c + Vector2(0, 33), "Өмссөн", 14, Color(0.6, 1, 0.6), 1, 3)
		elif m.has(i): txt(c + Vector2(0, 33), "Байгаа", 14, Color(0.8, 0.9, 1), 1, 3)
		elif d[1] == 4: txt(c + Vector2(0, 33), "Цолоор", 14, TC[4], 1, 3)
		else: money(c + Vector2(0, 33), m.cost(i), 14, 1)
	var p: Array = m.item(m.pick); wood(12, 62, 330, 96, 0.26); txt(Vector2(177, 98), p[0], 23, CREAM, 1); txt(Vector2(177, 126), TN[p[1]], 18, TC[p[1]], 1)
	var hv: bool = m.has(m.pick); box("buy", ("Өмссөн" if m.pick == cur else "Өмсөх") if hv else "Түгжээтэй" if p[1] == 4 else "Авах", Color(0.3, 0.26, 0.24) if m.pick == cur or (p[1] == 4 and not hv) else Color(0.2, 0.45, 0.66) if hv else Color(0.76, 0.16, 0.1))
	if m.smt > 0.0: txt(Vector2((W - 516) * 0.5, 220), m.smsg, 28, GOLD, 1, 8)
var pts:={}
func patt(i: int) -> Texture2D:
	if not pts.has(i):
		var im:= Body.tx("pat").get_image(); im.convert(Image.FORMAT_RGBA8); var o:= Image.create_empty(256, 256, false, Image.FORMAT_RGBA8)
		for y in 256: for x in 256: var c:= im.get_pixel(x * 2, y * 2); o.set_pixel(x, y, Color(1, 1, 1, c[i - 1]))
		pts[i] = ImageTexture.create_from_image(o)
	return pts[i]
func wallet(x: float, y: float) -> void:
	pill("lvb", Vector2(x + 160, y), 320.0, 46.0); txt(Vector2(x + 160, y), "%d Зоос    %d Алт" % m.wal, 20, GOLD, 1, 3)
func clock(c: float) -> void:
	var q: Array = m.nclock(); var sx: int = q[1]; pill("ubar", Vector2(c, 48), 470.0, 84.0); txt(Vector2(c, 34), "Наадам дуусахад" if q[0] else "Наадам эхлэхэд", 17, Color(1, 0.92, 0.76), 1, 3); txt(Vector2(c, 60), "%02d:%02d:%02d" % [sx / 3600, sx / 60 % 60, sx % 60], 27, Color(0.55, 1, 0.55) if q[0] else GOLD, 1, 4)
func menuui(W: float) -> void:
	var c:= W * 0.5; clock(c); wallet(W - 336.0, 34.0)
	var on: bool = m.nclock()[0]; var todo: bool = m.gtodo() > 0
	icb("m0", "cloth", "Хувцас"); icb("m1", "flex", "Хүч", m.pleft() > 0); icb("m2", "trophy", "Наадам", on or m.nv.k >= 0); icb("m3", "flags", "Чансаа"); icb("m4", "run", "Бэлтгэл", todo)
	hat(Vector2(244, 48), 0, m.rk[0], 54.0); txt(Vector2(244, 152), m.rname(m.rk[0]), 18 if m.rname(m.rk[0]).length() < 17 else 13, TIER[0 if m.rk[0] < 2 else 1 if m.rk[0] < 8 else 2].lightened(0.35), 1); box("a-", "<", Color(0.42, 0.3, 0.16)); box("a+", ">", Color(0.42, 0.3, 0.16)); txt(Vector2(244, 184), "Туршилт", 14, Color(1, 1, 1, 0.85), 1, 4)
	if bt.has("exit"): box("exit", "Гарах", Color(0.3, 0.26, 0.24))
	box("find", "Тоглогч хайх", Color(0.76, 0.16, 0.1)); box("prac", "Мэх давтах", Color(0.2, 0.5, 0.34))
func rankui(W: float) -> void:
	var c:= W * 0.5; veil(Color(0.05, 0.03, 0.02, 0.5)); spr("back", bt.back[0], 76.0); var L: Array = m.ranking(); wood(c - 380, 6, 760, 578, 0.4); txt(Vector2(c, 66), "Чансаа", 36, GOLD, 1, 7); var y:= 108.0; var me:= -1
	for i in L.size(): if L[i].me: me = i
	for i in 11:
		var z:= i; if i == 10:
			if me < 10: break
			z = me
		var q: Dictionary = L[z]; var cy:= y + i * 38.0 + (8.0 if i == 10 else 0.0)
		draw_rect(Rect2((c - 336) * k, (cy - 17) * k, 672 * k, 34 * k), Color(0.95, 0.7, 0.2, 0.3) if q.me else Color(0, 0, 0, 0.28 if i % 2 == 0 else 0.12)); txt(Vector2(c - 304, cy), str(z + 1), 21, [GOLD, Color(0.85, 0.9, 0.96), Color(0.9, 0.58, 0.34)][z] if z < 3 else CREAM, 1)
		if q.r >= 0: draw_texture_rect_region(Body.tx("wrb"), Rect2((c - 274) * k, (cy - 18) * k, 30 * k, 36 * k), Rect2(int(q.r) % 4 * 160, int(q.r) / 4 * 192, 160, 192))
		txt(Vector2(c - 226, cy), q.n, 20, Color(0.6, 1, 0.6) if q.me else Color(0.72, 0.7, 0.66) if q.c and m.neton else CREAM); txt(Vector2(c + 60, cy), m.rname(q.r), 17 if m.rname(q.r).length() < 18 else 13, TIER[0 if q.r < 2 else 1 if q.r < 8 else 2].lightened(0.35), 1); txt(Vector2(c + 318, cy), "%d давсан" % q.w, 18, GOLD, 2)
	txt(Vector2(c, 540), "Саарал нь компьютерын бөх" if m.neton else "Онлайн болтол компьютерын бөхчүүд", 15, Color(1, 1, 1, 0.7), 1)
func trainui(W: float) -> void:
	var c:= W * 0.5; veil(Color(0.05, 0.03, 0.02, 0.45)); spr("back", bt.back[0], 76.0); var f: float = m.formv(); txt(Vector2(c, 40), "Бэлтгэл", 36, GOLD, 1, 7); meter(Vector2(c, 88), 460.0, f / 100.0, Color(0.4, 0.8, 0.3) if f >= 65.0 else Color(0.96, 0.73, 0.2) if f >= 45.0 else Color(0.95, 0.35, 0.2)); txt(Vector2(c, 88), "%d%%" % roundi(f), 20, CREAM, 1)
	for i in 4:
		var x:= c + (i - 1.5) * 256.0; var kk: String = m.GK[i]; var dn: bool = m.gdone(kk); wood(x - 122, 120, 244, 408, 0.32); txt(Vector2(x, 168), m.GN[i], 24, GOLD, 1, 6); spr(["run", "jump", "stretch", "stone"][i], Vector2(x, 258), 150.0); txt(Vector2(x, 350), m.GE[i], 17, CREAM, 1); meter(Vector2(x, 380), 180.0, m.fm[kk] / 100.0, Color(0.4, 0.8, 0.3) if m.fm[kk] >= 65.0 else Color(0.96, 0.73, 0.2)); txt(Vector2(x, 380), "%d%%" % roundi(m.fm[kk]), 15, CREAM, 1, 4)
		txt(Vector2(x, 420), "Өнөөдөр хийсэн" if dn else m.GH[i], 14, Color(0.6, 1, 0.6) if dn else Color(1, 1, 1, 0.75), 1, 3); box("g%d" % i, "Дахин" if dn else "Хийх", Color(0.3, 0.26, 0.24) if dn else Color(0.2, 0.5, 0.34))
	txt(Vector2(c, 562), "Өдөрт 10%-иар буурна, 30%-иас доош орохгүй", 16, Color(1, 1, 1, 0.8), 1)
func meter(p: Vector2, w: float, v: float, c: Color) -> void: pill("lvb", p, w, 30.0); var f:= (w - 22.0) * clampf(v, 0.0, 1.0); draw_rect(Rect2((p.x - w * 0.5 + 11) * k, (p.y - 7.5) * k, f * k, 15 * k), c); draw_rect(Rect2((p.x - w * 0.5 + 11) * k, (p.y - 7.5) * k, f * k, 6 * k), Color(1, 1, 1, 0.22))
func gymui(W: float) -> void:
	var c:= W * 0.5; var i: int = m.GK.find(m.gk); spr("back", bt.back[0], 76.0); pill("ubar", Vector2(c, 48), 430.0, 78.0); txt(Vector2(c, 48), m.GN[i], 30, GOLD, 1, 5)
	if m.gph == 0: txt(Vector2(c, 150), m.GH[i], 25, CREAM, 1, 7); txt(Vector2(c, 250), str(ceili(3.0 - m.gt0)), 90, GOLD, 1, 12); return
	if m.gph == 1:
		meter(Vector2(c, 104), 320.0, 1.0 - m.gt0 / m.GT, Color(0.35, 0.75, 1.0)); txt(Vector2(c, 104), "%d" % ceili(m.GT - m.gt0), 17, CREAM, 1, 4)
		if m.gk == "run": btn("gL", "Зүүн", true, Color(0.76, 0.16, 0.1), m.gnext == 0); btn("gR", "Баруун", true, Color(0.24, 0.4, 0.66), m.gnext == 1); vmeter(Vector2(170, 330), m.gv, -1.0, 0.0)
		elif m.gk == "jump":
			btn("gT", "Үсрэх", true, Color(0.2, 0.5, 0.34), absf(m.gm - 0.5) < 0.09); var bx:= Vector2(c, 520); pill("lvb", bx, 520.0, 46.0); var wd:= 490.0
			draw_rect(Rect2((bx.x - wd * 0.2) * k, (bx.y - 12) * k, wd * 0.4 * k, 24 * k), Color(0.85, 0.65, 0.15, 0.75)); draw_rect(Rect2((bx.x - wd * 0.08) * k, (bx.y - 12) * k, wd * 0.16 * k, 24 * k), Color(0.3, 0.8, 0.25)); spr("star", bx + Vector2((m.gm - 0.5) * wd, 0), 44.0)
			for q in 6: spr("star" if q < m.gsc.size() and m.gsc[q] > 0.5 else "star0", Vector2(c + (q - 2.5) * 40, 152), 34.0)
		elif m.gk == "str": btn("gT", "Дараад тогтоо", true, Color(0.2, 0.5, 0.34), absf(m.gm - m.gz) < 0.13); vmeter(Vector2(170, 330), m.gm, m.gz, 0.13)
		else: btn("gT", "Хурдан дар", true, Color(0.76, 0.16, 0.1), true); vmeter(Vector2(170, 330), m.gv, -1.0, 0.0); txt(Vector2(c, 152), "Өргөсөн: %d" % m.grep, 28, CREAM, 1, 7)
	else:
		wood(c - 230, 170, 460, 350, 0.4); txt(Vector2(c, 226), ["Дахиад үзээрэй", "Дажгүй", "Сайн!", "Гайхалтай!"][0 if m.gres < 0.35 else 1 if m.gres < 0.65 else 2 if m.gres < 0.9 else 3], 34, GOLD, 1, 7)
		for q in 3: spr("star" if m.gres > [0.2, 0.55, 0.88][q] else "star0", Vector2(c + (q - 1) * 74, 296), 64.0)
		txt(Vector2(c, 366), "Өнөөдрийнх аль хэдийн тооцогдсон" if m.ggain < 0.0 else "%s +%d%%" % [m.GE[i], roundi(m.ggain)], 21 if m.ggain >= 0.0 else 17, Color(0.6, 1, 0.6) if m.ggain >= 0.0 else CREAM, 1); txt(Vector2(c, 402), "Бэлтгэл: %d%%" % roundi(m.formv()), 20, CREAM, 1); box("gdone", "Болсон", Color(0.2, 0.5, 0.34))
func vmeter(p: Vector2, v: float, z: float, hw: float) -> void:
	var h:= 300.0; var g:= Rect2((p.x - 23) * k, (p.y - h * 0.5 - 6) * k, 46 * k, (h + 12) * k); rbox(g, 22 * k, GOLD); rbox(g.grow(-4 * k), 18 * k, Color(0.1, 0.065, 0.04))
	if z >= 0.0: draw_rect(Rect2((p.x - 17) * k, (p.y + h * 0.5 - (z + hw) * h) * k, 34 * k, hw * 2.0 * h * k), Color(0.3, 0.8, 0.25, 0.85)); spr("star", Vector2(p.x, p.y + h * (0.5 - v)), 46.0)
	else: draw_rect(Rect2((p.x - 15) * k, (p.y + h * 0.5 - v * h) * k, 30 * k, v * h * k), Color(0.95, 0.35, 0.2).lerp(Color(0.96, 0.75, 0.2), v))
func hit(p: Vector2) -> String:
	var q:= p / k; var best:= ""; var bd:= 1.3
	for n in bt:
		var b: Array = bt[n]; var x: float
		if b.size() == 3: x = maxf(absf(q.x - b[0].x) / (b[1] * 0.5), absf(q.y - b[0].y) / (b[2] * 0.5))
		else: x = (q - b[0]).length() / b[1]
		if x < bd: bd = x; best = n
	if best == "menu" and m.st in ["free", "grip", "throw", "fall"]: m.st = "end"; m.t = 9.0; m.winner = 0; m.ep = 2; m.et = 9.0
	return best
func txt(p: Vector2, s: String, z: float, c: Color, al:= 0, out:= 5) -> void:
	var fs:= int(z * k); var w:= F.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; var q:= p * k
	if al == 1: q.x -= w * 0.5
	if al == 2: q.x -= w
	q.y += fs * 0.36
	if out > 0: draw_string_outline(F, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, int(out * k), Color(0.08, 0.05, 0.03, 0.85 * c.a))
	draw_string(F, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c); draw_string(F, q + Vector2(0.6 * k, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)
static var dtx: ImageTexture = null
static func dtex() -> ImageTexture:
	if dtx == null:
		var n:= 256; var im:= Image.create_empty(n, n, true, Image.FORMAT_LA8)
		for y in n:
			for x in n: im.set_pixel(x, y, Color(1, 1, 1, clampf(n * 0.5 - Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length(), 0.0, 1.0)))
		im.generate_mipmaps(); dtx = ImageTexture.create_from_image(im)
	return dtx
func disc(p: Vector2, r: float, c: Color) -> void: draw_texture_rect(dtex(), Rect2((p - Vector2(r, r)) * k, Vector2(r, r) * 2.0 * k), false, c)
var UV0:= PackedVector2Array()
func quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, ca: Color, cb: Color) -> void: draw_primitive(PackedVector2Array([a, b, c, d]), PackedColorArray([ca, ca, cb, cb]), UV0)
func arc_(c: Vector2, r: float, a0: float, a1: float, n: int, col: Color, w: float, _aa:= true) -> void:
	if a1 - a0 < 0.002: return
	var z:= Color(col, 0.0); var h:= w * 0.5; var R:= [r - h - 0.7, r - h + 0.5, r + h - 0.5, r + h + 0.7]; var d0:= Vector2.from_angle(a0); var m_:= maxi(2, ceili(n * (a1 - a0) / TAU))
	for i in m_:
		var d1:= Vector2.from_angle(lerpf(a0, a1, float(i + 1) / m_))
		quad(c + d0 * R[0], c + d1 * R[0], c + d1 * R[1], c + d0 * R[1], z, col); quad(c + d0 * R[1], c + d1 * R[1], c + d1 * R[2], c + d0 * R[2], col, col); quad(c + d0 * R[2], c + d1 * R[2], c + d1 * R[3], c + d0 * R[3], col, z); d0 = d1
func pl_(P: PackedVector2Array, col: Color, w: float) -> void:
	for i in P.size() - 1: draw_line(P[i], P[i + 1], col, w, true)
func rbox(q: Rect2, rad: float, c: Color) -> void:
	var t:= dtex(); var x:= [q.position.x, q.position.x + rad, q.end.x - rad, q.end.x]; var y:= [q.position.y, q.position.y + rad, q.end.y - rad, q.end.y]; var s:= [0.0, 128.0, 128.0, 256.0]
	for i in 3:
		for j in 3:
			var g:= Rect2(x[i], y[j], x[i + 1] - x[i], y[j + 1] - y[j])
			if g.size.x <= 0.0 or g.size.y <= 0.0: continue
			if i == 1 or j == 1: draw_rect(g, c)
			else: draw_texture_rect_region(t, g, Rect2(s[i], s[j], 128, 128), c)
func btn(n: String, s: String, on: bool, col: Color, hot:= false) -> void:
	var p: Vector2 = bt[n][0]; var r: float = bt[n][1]; pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.08); r *= 1.0 - 0.1 * pop[n]
	var a:= 1.0 if on else 0.38
	if hot: disc(p, r + 11.0 + 5.0 * sin(m.gt * 14.0), Color(1, 0.85, 0.3, 0.55))
	var im:= "rr" if col.r > 0.6 and col.g < 0.3 else "rg" if col.g > col.r * 1.5 and col.g > 0.4 else "rb"; var gy:= absf(col.r - col.b) < 0.1
	disc(p + Vector2(0, 4), r * 0.96, Color(0, 0, 0, 0.3 * a)); spr(im, p, r * 2.12, a, Color(1, 1, 1) if not gy else Color(0.72, 0.72, 0.74))
	var w:= s.split(" "); var z:= 28.0
	for q in w: z = minf(z, r * 2.15 / maxf(q.length(), 4.0))
	for i in w.size(): txt(p + Vector2(0, (i - (w.size() - 1) * 0.5) * z * 1.05), w[i], z, Color(CREAM, a), 1, 4)
func box(n: String, s: String, col: Color) -> void:
	var b: Array = bt[n]; pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.08); var e: float = 1.0 - 0.06 * pop[n]; var w: float = b[1] * e; var h: float = b[2] * e; var c: Vector2 = b[0]; var rd:= col.r > 0.6 and col.g < 0.3; var gr:= col.g > col.r * 1.5 and col.g > 0.4
	if w < 90.0: spr("b0", c, minf(w, h) * 1.12); disc(c, minf(w, h) * 0.4, Color(col, 0.55)); txt(c, s, h * 0.52, CREAM, 1); return
	if rd or gr: gem("pr" if rd else "pg", c, w, h)
	else: pill("btn" if col.r + col.g + col.b > 1.15 else "btx", c, w, h)
	var z:= minf(27.0, h * 0.42); var tw:= F.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x / k; z *= minf(1.0, (w - h * 0.75) / maxf(tw, 1.0))
	if not rd and not gr and col.r + col.g + col.b > 1.15: txt(c, s, z, DARK, 1, 0)
	else: txt(c, s, z, CREAM, 1)
func tab(n: String, s: String, on: bool) -> void:
	var b: Array = bt[n]; pill("son" if on else "soff", b[0], b[1], b[2]); var z:= minf(20.0, b[2] * 0.42); var tw:= F.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x / k; z *= minf(1.0, (b[1] - b[2] * 0.8) / maxf(tw, 1.0)); txt(b[0], s, z, DARK if on else CREAM, 1, 0 if on else 4)
func icb(n: String, ic: String, s: String, dot:= false) -> void:
	var b: Array = bt[n]; pop[n] = maxf(0.0, pop.get(n, 0.0) - 0.08); var z: float = b[2] * (1.0 - 0.08 * pop[n]); var c: Vector2 = b[0]; disc(c + Vector2(0, 4), z * 0.5, Color(0, 0, 0, 0.35)); spr("b0", c, z); spr(ic, c, z * 0.74); txt(c + Vector2(0, z * 0.5 + 3), s, 15.5, CREAM, 1, 5)
	if dot: disc(c + Vector2(z * 0.36, -z * 0.36), 9, CREAM); disc(c + Vector2(z * 0.36, -z * 0.36), 7, Color(0.9, 0.12, 0.08))
func bar(x: float, w: float, v: float, bl: float, rt: bool) -> void:
	draw_rect(Rect2((x + 4) * k, 45 * k, (w - 8) * k, 26 * k), Color(0.09, 0.05, 0.03, 0.95))
	for i in 2:
		var q: float = clampf(v if i == 0 else bl, 0.0, 1.0); var x0:= x + 6.0; var w0:= w - 12.0; var y:= 46.0 if i == 0 else 61.0; var h:= 14.0 if i == 0 else 8.0; var f:= w0 * q
		if i == 0 and bl < -1.0: h = 23.0
		if i == 1 and bl < -1.0: continue
		var c:= (Color(0.96, 0.73, 0.2) if q > 0.3 else Color(0.95, 0.3, 0.16)) if i == 0 else Color(0.35, 0.75, 1.0) if q > 0.4 else Color(1, 0.45, 0.25) if fmod(m.gt, 0.5) < 0.25 else Color(1, 0.8, 0.5)
		var r0:= Rect2((x0 + (w0 - f if rt else 0.0)) * k, y * k, f * k, h * k); draw_rect(r0, c); draw_rect(Rect2(r0.position, Vector2(r0.size.x, r0.size.y * 0.4)), Color(1, 1, 1, 0.28))
	rim(Vector2(x + w * 0.5, 57.5), w + 56.0, 68.0)
func arrow(p: Vector2, dir: int, r: float, c: Color) -> void:
	var v: Vector2 = [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN][dir]; var n:= Vector2(-v.y, v.x); var q:= PackedVector2Array()
	for z in [v * 1.0, v * 0.1 + n * 0.78, v * 0.1 + n * 0.32, v * -0.85 + n * 0.32, v * -0.85 - n * 0.32, v * 0.1 - n * 0.32, v * 0.1 - n * 0.78]: q.append((p + z * r) * k)
	draw_primitive(PackedVector2Array([q[0], q[1], q[6]]), PackedColorArray([c, c, c]), UV0); quad(q[2], q[3], q[4], q[5], c, c)
func joystick() -> void:
	var g: bool = m.st == "grip"; var v: Vector2 = m.jv
	disc(JC, JR, Color(0.1, 0.07, 0.05, 0.55)); spr("sk", JC, JR * 2.36)
	for i in 4: arrow(JC + [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN][i] * JR * 0.74, i, 9.0, Color(1, 1, 1, 0.4))
	disc(JC + Vector2(v.x, -v.y) * JR * 0.55 + Vector2(0, 3), 37, Color(0, 0, 0, 0.3)); spr("b0", JC + Vector2(v.x, -v.y) * JR * 0.55, 80.0)
	if g:
		var sel: String = m.sel_kind()
		for q in [["hook", Vector2(JC.x + JR + 12, JC.y), 0], ["hip", Vector2(JC.x - JR - 10, JC.y), 2], ["sweep", Vector2(JC.x, JC.y - JR - 24), 1], ["twist", Vector2(JC.x, JC.y + JR + 26), 1]]:
			var hot: bool = m.hotT[q[0]] > 0.0; txt(q[1], m.NM[q[0]], (24.0 if q[0] == sel else 20.0), GOLD if hot else (CREAM if q[0] == sel else Color(1, 1, 1, 0.72)), q[2], 6 if hot else 4)
	elif m.st == "free": txt(JC + Vector2(JR + 12, 0), "Ойртох", 17, Color(1, 1, 1, 0.75), 0, 4)
func qte() -> void:
	var W:= S.x / k; var p:= Vector2(W - 200, 372); var q: Dictionary = m.qt; var c0: Array = q.seq[q.i]; var f: float = clampf(q.t / m.q_lim(), 0.0, 1.0); var R:= 74.0
	disc(p + Vector2(0, 5), R * 1.05, Color(0, 0, 0, 0.3)); spr("rr" if q.atk else "rg", p, R * 2.3)
	arc_(p * k, (R + 17.0) * k, 0, TAU, 56, Color(0.08, 0.04, 0.02, 0.55), 11.0 * k, true); arc_(p * k, (R + 17.0) * k, -PI * 0.5, -PI * 0.5 + TAU * (1.0 - f), 56, Color(1, 0.86, 0.32) if f < 0.65 else Color(1, 0.35, 0.2), 7.0 * k, true)
	spr("qr", p, R * 2.42); var lab:= ""
	match c0[0]:
		"tap":
			var z:= lerpf(2.1, 0.75, f); var good:= f > 0.52 and f < 0.86; spr("ht", p + Vector2(10, -4.0 + (3.0 if good else 0.0)), 104.0)
			arc_(p * k, R * z * k, 0, TAU, 56, Color(0.45, 1, 0.45) if good else Color(1, 1, 1, 0.95), (9.0 if good else 5.0) * k, true); lab = "Цагираг давхцахад дар"
		"swipe":
			var v: Vector2 = [Vector2.RIGHT, Vector2.UP, Vector2.LEFT, Vector2.DOWN][c0[1]]; spr("ar%d" % c0[1], p + v * (sin(m.gt * 11.0) * 9.0), 104.0); lab = "Гулсуул"
		"mash":
			var u: float = float(q.taps) / q.need; arc_(p * k, R * 0.74 * k, -PI * 0.5, -PI * 0.5 + TAU * u, 48, Color(0.5, 1, 0.5), 10.0 * k, true); spr("hm", p + Vector2(4, 4.0 * sin(m.gt * 40.0)), 108.0); lab = "Олон удаа хурдан дар"
	txt(p + Vector2(0, R + 48), lab, 23, CREAM, 1)
	for i in q.seq.size(): disc(p + Vector2((i - (q.seq.size() - 1) * 0.5) * 26.0, -R * 1.05 - 40.0), 8.0, Color(0.1, 0.06, 0.03, 0.8)); disc(p + Vector2((i - (q.seq.size() - 1) * 0.5) * 26.0, -R * 1.05 - 40.0), 6.0, GOLD if i < q.i else Color(1, 1, 1, 0.9 if i == q.i else 0.35))
	txt(Vector2(W * 0.5, 90), (m.NM[m.th.k] if q.atk else "Хамгаал!"), 34, GOLD if q.atk else Color(0.65, 1, 0.65), 1, 8)
func _draw() -> void:
	lay(); var W:= S.x / k; var st: String = m.st; var c:= W * 0.5
	if st == "intro": introui(W); return
	if st == "make": makeui(W); return
	if st == "gym": gymui(W); return
	if st != "menu":
		var bw:= minf(320.0, W * 0.27)
		if m.prac < 0: txt(Vector2(c - 70 - bw, 20), "Та", 21, Color.WHITE)
		txt(Vector2(c + 70 + bw, 20), m.ONM, 21, Color.WHITE, 2); bar(c - 70 - bw, bw, m.w[0].stam, m.bal[0] if m.prac < 0 else -9.0, true); bar(c + 70, bw, m.w[1].stam, m.bal[1] if m.prac < 0 else -9.0, false)
		if m.prac < 0:
			for i in 2:
				var x:= c - 70 - bw if i == 0 else c + 70; txt(Vector2(x if i == 0 else x + bw, 95), m.rname(m.rk[i]), 16, TIER[0 if m.rk[i] < 2 else 1 if m.rk[i] < 8 else 2].lightened(0.35), 0 if i == 0 else 2, 4); hat(Vector2(c - 70 - bw - 84 if i == 0 else c + 70 + bw + 84, 50), i, m.rk[i], 62.0)
		if m.prac >= 0: txt(Vector2(c, 40), "%d / %d" % [m.prac + 1, m.PR.size()], 32, Color(1, 0.88, 0.5), 1)
		elif m.mode == "nad": txt(Vector2(c, 34), "VS", 26, Color(1, 0.88, 0.5), 1)
		else: txt(Vector2(c, 40), "%d : %d" % m.score, 32, Color(1, 0.88, 0.5), 1)
	if st in ["free", "grip", "throw"]: joystick()
	if st == "free":
		btn("grip", "Барьц", true, Color(0.2, 0.5, 0.34), m.d < 1.35); btn("shoot", "Хөлд орох", true, Color(0.7, 0.34, 0.1), m.prac >= 0 and m.PR[m.prac] == "shoot" and m.d < 1.75)
	elif st == "grip":
		var sel: String = m.sel_kind(); btn("throw", m.NM[sel], true, Color(0.76, 0.16, 0.1), m.hotT[sel] > 0.0); if m.cmb.who == 0 and m.cmb.t > 0.0: txt(bt["throw"][0] - Vector2(0, 112 + 6.0 * sin(m.gt * 16.0)), "ЗАЛГА!", 38, GOLD, 1, 8)
		btn("break", "Салах", true, Color(0.42, 0.36, 0.34))
	if not m.qt.is_empty(): qte()
	if m.qfbt > 0.0: txt(Vector2(W - 200, 235), m.qfb, 34, Color(1, 0.45, 0.3, minf(1.0, m.qfbt * 4.0)) if m.qfb == "Алдлаа" else Color(GOLD, minf(1.0, m.qfbt * 4.0)), 1, 8)
	var h:= ""
	if m.prac >= 0 and st in ["free", "grip"]:
		h = m.PRT[m.PR[m.prac]]; if st == "free" and m.PR[m.prac] != "shoot": h = "Эхлээд ойртоод «Барьц» дар"
		var fs:= int(24 * k); var tw:= F.get_string_size(h, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x / k; rbox(Rect2((c - tw * 0.5 - 20) * k, 74 * k, (tw + 40) * k, 44 * k), 12 * k, Color(0.1, 0.07, 0.04, 0.82)); txt(Vector2(c, 96), h, 24, CREAM, 1, 0)
	elif st == "free": h = "Ойртоод «Барьц» эсвэл «Хөлд орох»"
	elif st == "grip" and m.score[0] + m.score[1] < 3: h = "Шар болсон зүг рүү барьж «Мэх» дар"
	if m.prac < 0 and h != "": txt(Vector2(c, 562), h, 20, Color(1, 0.95, 0.8), 1)
	if m.edone(): veil(Color(0.04, 0.02, 0.01, 0.45)); txt(Vector2(c, 112), "ЯЛЛАА!" if m.winner == 0 else "ЯЛАГДЛАА", 46, GOLD if m.winner == 0 else Color(1, 0.62, 0.5), 1, 9)
	elif m.msgt > 0.0 and m.qt.is_empty(): txt(Vector2(c, 104 if m.prac < 0 else 150), m.msg, 42 if st in ["fall", "end"] else 32, Color(m.msgc, minf(1.0, m.msgt * 4.0)), 1, 9)
	if st == "menu" and m.scr == "nad": nadui(W)
	elif st == "menu" and m.scr == "find": findui(W)
	elif st == "menu" and m.scr == "rank": rankui(W)
	elif st == "menu" and m.scr == "train": trainui(W)
	elif st == "menu": menuui(W)
	if st == "end" and not m.edone(): txt(Vector2(W - 24, 568), "Дарж алгасна", 17, Color(1, 1, 1, 0.7), 2, 4)
	if st == "end" and m.rew[0] > 0: txt(Vector2(c, 158 if m.edone() else 150), "+%d Зоос   +%d Алт" % m.rew, 26, GOLD, 1, 7)
	if st in ["fall", "end"] and m.prac < 0 and m.mode == "nad" and m.nres != "": txt(Vector2(c, 198 if m.edone() else 186), m.nres, 28, CREAM, 1, 8)
	if st == "end" and m.newt >= 0 and m.prac < 0:
		var ox: float = c - 200.0 if m.edone() else 18.0; var oy: float = 232.0 if m.edone() else 316.0; wood(ox, oy, 400, 176, 0.34); draw_texture_rect_region(Body.tx("wrb"), Rect2((ox + 26) * k, (oy + 30) * k, 96 * k, 115 * k), Rect2(m.newt % 4 * 160, m.newt / 4 * 192, 160, 192))
		txt(Vector2(ox + 142, oy + 46), "Шинэ цол!", 26, GOLD); var nn: String = m.rname(m.newt); txt(Vector2(ox + 142, oy + 86), nn, 24 if nn.length() < 16 else 16, CREAM); txt(Vector2(ox + 142, oy + 128), "Биеийн оноо: %d" % m.pleft(), 21, Color(0.6, 1, 0.6))
	if bt.has("again"): box("again", "Үргэлжлүүлэх", Color(0.2, 0.5, 0.34))
	if m.edone(): box("menu", "Дуусгах", Color(0.76, 0.16, 0.1))
	if bt.has("next"): box("next", "Үргэлжлүүлэх", Color(0.2, 0.5, 0.34))
	if m.prac >= 0 and bt.has("menu") and st != "end": box("menu", "Цэс", Color(0.3, 0.26, 0.24))
	if m.ui_fps: txt(Vector2(12, 14), "%d" % fps, 14, Color.WHITE)
func introui(W: float) -> void:
	var c:= W * 0.5
	if m.t < m.I2:
		var i:= 1 if m.t < m.I1 else 0; var e: float = fmod(m.t, m.I1); var a:= clampf(e * 3.0, 0.0, 1.0) * clampf((m.I1 - e) * 5.0, 0.0, 1.0); var r: int = m.rk[i]; var tc: Color = TIER[0 if r < 2 else 1 if r < 8 else 2]; var x:= c + (1.0 if i == 0 else -1.0) * (235.0 + 60.0 * (1.0 - a))
		draw_rect(Rect2((x - 235) * k, 400 * k, 470 * k, 132 * k), Color(0.07, 0.05, 0.03, 0.72 * a)); for y in [400.0, 528.0]: draw_rect(Rect2((x - 235) * k, y * k, 470 * k, 4 * k), Color(tc, a))
		var nm: String = m.rname(r); txt(Vector2(x, 440), nm, 40 if nm.length() < 18 else 24, Color(tc.lightened(0.25), a), 1, 7); txt(Vector2(x, 494), "Та" if i == 0 else m.ONM, 32, Color(CREAM, a), 1, 6)
	txt(Vector2(W - 24, 568), "Дарж алгасна", 17, Color(1, 1, 1, 0.7), 2, 4)
func rankt(p: Vector2, r: int, z:= 1.0) -> void:
	var nm: String = m.rname(r); var ws:= nm.split(" "); var l2:= " ".join(ws.slice(1)); txt(p, ws[0], 19 * z, CREAM, 1); txt(p + Vector2(0, 25 * z), l2, (21 if l2.length() < 14 else 16) * z, TIER[0 if r < 2 else 1 if r < 8 else 2].lightened(0.3), 1)
func panel(x: float, y: float, w: float, h: float, b: Color) -> void: wood(x, y, w, h); if b.a < 0.7 or b.r < 0.7: draw_rect(Rect2((x + 12) * k, (y + 12) * k, (w - 24) * k, (h - 24) * k), Color(0, 0, 0, 0.25))
func nadui(W: float) -> void:
	var c:= W * 0.5; veil(Color(0.05, 0.03, 0.02, 0.55)); spr("back", bt.back[0], 76.0); wallet(W - 336.0, 34.0)
	if m.nv.k < 0:
		clock(c)
		if m.nclock()[2]: txt(Vector2(c, 566), "Туршилтад наадам үргэлж нээлттэй", 15, Color(1, 1, 1, 0.8), 1)
		for i in 3:
			var d: Dictionary = m.ND[i]; var x:= c + (i - 1) * 336.0; var ok: bool = m.rk[0] >= d.need; panel(x - 160, 96, 320, 414, GOLD if ok else Color(0.5, 0.45, 0.4)); txt(Vector2(x, 146), d.n, 25, TIER[i].lightened(0.25), 1); txt(Vector2(x, 178), "%d бөх, %d даваа" % [d.b, d.d], 19, CREAM, 1)
			var y:= 212.0
			for q in d.t: txt(Vector2(x - 130, y), "%d давбал" % q if q < d.d else "Түрүүлбэл", 18, Color(1, 1, 1, 0.85)); txt(Vector2(x + 130, y), str(m.RK[d.t[q]]).get_slice(" ", 1), 18, GOLD if m.rk[0] < d.t[q] else Color(0.6, 1, 0.6), 2); y += 30.0
			txt(Vector2(x, 372), "Түрүү: %d Зоос, %d Алт" % [d.z, d.a], 17, GOLD, 1)
			if not ok: txt(Vector2(x, 404), "Сумын цол хэрэгтэй" if i == 1 else "Аймгийн цол хэрэгтэй", 17, Color(1, 0.6, 0.45), 1)
			box("n%d" % i, "Зодоглох" if ok else "Түгжээтэй", Color(0.76, 0.16, 0.1) if ok else Color(0.3, 0.26, 0.24))
	else:
		var d: Dictionary = m.ND[m.nv.k]; var r: int = m.nv.r; txt(Vector2(c, 48), d.n, 40, GOLD, 1, 8); var n: int = d.d; var wd:= minf(118.0, (W - 80.0) / n); panel(c - wd * n * 0.5 - 20, 96, wd * n + 40, 190, GOLD)
		for i in n:
			var x:= c + (i - (n - 1) * 0.5) * wd; var cc:= Color(0.2, 0.6, 0.3) if i < r else Color(0.8, 0.2, 0.12) if i == r else Color(0.28, 0.24, 0.21)
			if i > 0: draw_line(Vector2(x - wd + 28, 160) * k, Vector2(x - 28, 160) * k, Color(GOLD, 0.9 if i <= r else 0.3), 5 * k)
			disc(Vector2(x, 160), 29, GOLD if i <= r else Color(0.5, 0.45, 0.38)); disc(Vector2(x, 160), 25, cc); txt(Vector2(x, 160), str(i + 1), 24, CREAM, 1);
			if d.t.has(i + 1): txt(Vector2(x, 216), str(m.RK[d.t[i + 1]]).get_slice(" ", 1), 17, GOLD, 1)
			if i < r: txt(Vector2(x, 246), "Давсан", 15, Color(0.6, 1, 0.6), 1)
		panel(c - 260, 306, 520, 150, Color(GOLD, 0.6)); var o: int = m.nopp(m.nv.k, r); txt(Vector2(c - 60, 340), "%d-р даваа" % (r + 1), 28, CREAM, 1); txt(Vector2(c - 60, 384), "Өрсөлдөгч: " + m.rname(o), 21, TIER[0 if o < 2 else 1 if o < 8 else 2].lightened(0.3), 1); txt(Vector2(c - 60, 424), "%d бөх үлдсэн" % (int(d.b) >> r), 18, Color(1, 1, 1, 0.8), 1)
		hat(Vector2(c + 190, 352), 1, o, 74.0); box("fight", "Барилдах", Color(0.76, 0.16, 0.1))
	if m.smt > 0.0: txt(Vector2(c, 540), m.smsg, 28, GOLD, 1, 8)
func findui(W: float) -> void:
	var c:= W * 0.5; veil(Color(0.05, 0.03, 0.02, 0.6)); var t: float = m.scrt; var got: bool = t >= 2.3; var y:= 285.0
	txt(Vector2(c, 70), "Өрсөлдөгч оллоо!" if got else "Бөх хайж байна" + ".".repeat(int(t * 3.0) % 4), 40, GOLD, 1, 8)
	for i in 2:
		var x:= c + (-1.0 if i == 0 else 1.0) * 250.0; panel(x - 150, 118, 300, 380, GOLD if i == 0 or got else Color(1, 0.55, 0.3, 0.6 + 0.4 * sin(t * 18.0)))
		var r: int = m.rk[0]; var nm:= "Та"
		if i == 1:
			if got: r = m.rk[1]; nm = m.ONM
			else: var q: int = m.fidx + int(t * 11.0); r = clampi(m.rk[0] - 1 + q % 4, -1, 15); nm = m.NMS[q * 7 % m.NMS.size()]
		hat(Vector2(x, 205), i, r, 104.0); txt(Vector2(x, 400), nm, 32, CREAM, 1); rankt(Vector2(x, 440), r, 1.05)
	txt(Vector2(c, y), "VS", 58 + (8.0 * maxf(0.0, 1.0 - (t - 2.3) * 3.0) if got else 0.0), Color(1, 0.45, 0.25) if got else Color(1, 1, 1, 0.5), 1, 9)
	if not got: arc_(Vector2(c, y) * k, 62 * k, t * 6.0, t * 6.0 + 4.2, 40, GOLD, 7 * k, true)
	txt(Vector2(c, 545), "" if not got else "Компьютерын бөх" if m.osh.is_empty() else "Тоглогчийн сүүдэр бөх. Компьютер удирдана", 19, Color(1, 1, 1, 0.7), 1)
static func nd_free() -> void: dtx = null
