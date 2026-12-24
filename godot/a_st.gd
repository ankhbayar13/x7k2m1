extends APage
# The board of a chapter (hf/ay/st.html): enemy pieces stand on knight's moves, my rider hops to the beaten one, prizes wait in chests.
# res = {s, first, win, n, o} when a fight has just ended.
var ci := 0; var hd := false; var res := {}
const PS := {5: "PRBQK", 7: "PPPRBQK", 10: "PPPPRRBBQK", 12: "PPPPPRRRBBQK"}; const NM := {P = "Хүү", R = "Тэрэг", B = "Тэмээ", Q = "Бэрс", K = "Ноён"}
const RT := {5: [[0, 3], [1, 1], [3, 0], [4, 2], [6, 3], [7, 1]], 6: [[0, 3], [1, 1], [2, 3], [3, 1], [5, 2], [6, 0], [7, 2]], 7: [[0, 3], [1, 1], [2, 3], [3, 1], [4, 3], [5, 1], [6, 3], [7, 1]]}
const PG := {5: [5], 7: [7], 10: [5, 5], 12: [6, 6]}; const RY := [152.0, 272.0, 402.0, 540.0, 684.0]; const CN := ["", "Ялах", "3+ амьд", "Бүгд амьд"]
var bg := TextureRect.new(); var shd := TextureRect.new(); var red: Control; var w := Control.new(); var bd := TextureRect.new(); var pcs: Control; var eb: Control; var ui: Control; var cd := Control.new(); var car := TextureRect.new(); var cdu: Control; var cl: Control; var op: Control; var hs: Control; var toa: Control
var n := 5; var done := 0; var rs := {}; var pg := 0; var sel := -1; var busy := false; var back := false; var C := {}
var wp := Vector2.ZERO; var wz := 0.9; var wx := 0.0; var a0 := {}; var cx := 600.0  # board: place, scale, slide; card slide
var me := Vector2.ZERO; var mez := 0; var hopping := false; var fall := {}; var flg := {}; var seq := []; var ms := ["", "", 0.0]; var clt := -1.0; var opt := -1.0; var opi := {}; var hst := false; var hsy := 0.0; var hsh := 0.0; var ui_a := 1.0
func _init() -> void:
	super()
	for r in [bg, shd, bd, car]: r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_SCALE; r.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg); add_child(shd); add_child(w); w.mouse_filter = MOUSE_FILTER_IGNORE; w.add_child(bd); pcs = layer(_pcs, w); eb = layer(_eb); ui = layer(_ui); add_child(cd); cd.mouse_filter = MOUSE_FILTER_IGNORE; cdu = layer(_card, cd); toa = layer(_toa); cl = layer(_clash); op = layer(_open); hs = layer(_hist); bd.size = Vector2(1672, 941); cd.size = Vector2(520, 923)
func start() -> void:
	hd = CP.hard and CP.all_done(); if res: hd = res.h
	build(false, res.size() > 0 and res.get("win", false) and res.get("first", false)); a0.clear(); _look(true); host.music(ci); if res: _came()
func lay() -> void:
	for c in [eb, ui, toa, cl, op, hs]: c.size = Vector2(W, H)
	bg.position = Vector2(-host.ox - 30, -30); bg.size = Vector2(host.full + 60, H + 60); shd.position = Vector2(-host.ox, 0); shd.size = Vector2(host.full, H); if C: _bg(); _look(true); ui.queue_redraw(); cdu.queue_redraw()
func _bg() -> void:
	var t0 := AY.file("s%d" % (ci + 1)); if t0: var A := AtlasTexture.new(); A.atlas = t0; A.region = AY.cover(t0, bg.size); bg.texture = A
	shd.texture = AY.t("shade2" if hd else "shade"); bd.texture = AY.t("board2" if hd else "board")
func build(keep := false, bk := false) -> void:
	C = CP.D.C[ci]; n = CP.ns(ci); back = bk; get_(); if bk: done -= 1; rs.erase(done)
	if not keep: pg = mini(last(), done / PG[n][0])
	sel = -1; hopping = false; var d := done - p0(); if d >= 0 and (d < cnt() or pg == last()): put(mini(d, cnt())); mez = 1
	else: mez = 0
	fall.clear(); flg.clear(); for i in range(p0(), p0() + cnt()): fall[i] = 1.0 if i < done else 0.0; flg[i] = 1.0 if i < done and not here_(i) else 0.0
	_bg(); ui.queue_redraw(); cdu.queue_redraw()
func get_() -> void: done = CP.cleared(ci, hd); rs = {}; for i in done: rs[i] = maxi(1, CP.st(ci, i, hd))
func p0() -> int: return pg * PG[n][0]
func cnt() -> int: return PG[n][pg]
func last() -> int: return PG[n].size() - 1
func own(i: int) -> bool: return i >= p0() and i < p0() + cnt()
func end_(i: int) -> bool: return i == p0() + cnt() - 1
func here_(i: int) -> bool: return i == done - 1 and (i == n - 1 or not end_(i))  # my rider stands there
static func lx(y: float) -> float: return 222 - 75 * (y - 152) / 532
static func rx(y: float) -> float: return 1455 + 80 * (y - 152) / 532
static func cor(c: float, y: float) -> Vector2: return Vector2(lx(y) + (rx(y) - lx(y)) * (c / 8), y)
func mid(k: int) -> Vector2: var q: Array = RT[cnt()][k]; return cor(q[0] + 0.5, RY[q[1]] * 0.42 + RY[q[1] + 1] * 0.58)
func put(k: int) -> void: me = mid(k)
func rdy(i: int) -> bool: return i < done and CP.box(ci, i, hd).size() > 0 and not CP.empty(CP.box(ci, i, hd))
func ch(i: int, o: int) -> String: return "ch_%s%d%s" % ["b" if i == n - 1 else "s", o, "2" if hd else ""]
func _wait(s: float, f: Callable) -> void: seq.append([s, f])
func say(a: String, b: String, s := 1.7) -> void: ms = [a, b, s]; toa.queue_redraw()

# ---- time
func _look(now := false) -> void:  # the board makes room for the card
	var A := W - (528 if sel >= 0 else 0); var z := minf(0.965, (A - 12) / 1672); var y0 := 156 - 60 * z; var y1 := H - 20 - 880 * z; var p := Vector2((A - 1672 * z) / 2, y0 + maxf(0, y1 - y0) * 0.5)
	if now: wp = p; wz = z; cx = 0.0 if sel >= 0 else 600.0; a0 = {}
	else: a0 = {p = wp, z = wz, q = p, r = z, c = cx, d = 0.0 if sel >= 0 else 600.0, t = 0.0}
	_seat()
func _seat() -> void: w.position = wp + Vector2(wx, 0); w.scale = Vector2(wz, wz); cd.position = Vector2(W - 526 + cx, 9 + (H - 941) / 2); cd.visible = cx < 599
func tick(dt: float) -> void:
	t += dt
	if bg.texture == null: _bg()
	if a0: a0.t = minf(1, a0.t + dt / 0.42); var e := bez(a0.t, 0.3, 0.8, 0.3, 1); wp = a0.p.lerp(a0.q, e); wz = lerpf(a0.z, a0.r, e); cx = lerpf(a0.c, a0.d, bez(a0.t, 0.2, 0.9, 0.3, 1)); if a0.t >= 1: a0 = {}
	_seat(); var ua := 0.0 if sel >= 0 else 1.0; if ui_a != ua: ui_a = move_toward(ui_a, ua, dt / 0.25); ui.queue_redraw()
	if seq: seq[0][0] -= dt; while seq and seq[0][0] <= 0: var f: Callable = seq.pop_front()[1]; f.call()
	for i in fall: fall[i] = move_toward(fall[i], 1.0 if i < done else 0.0, dt / 0.55); flg[i] = move_toward(flg[i], 1.0 if i < done and not here_(i) else 0.0, dt / 0.55)
	if ms[2] > 0: ms[2] -= dt; toa.queue_redraw()
	pcs.queue_redraw(); if hd: eb.queue_redraw()
	if sel >= 0 and rdy(sel): cdu.queue_redraw()
	if clt >= 0: clt += dt; cl.queue_redraw(); var q := (clt - 0.4) / 0.35; if q > 0 and q < 1: wx = sin(q * 25) * 9 * (1 - q); if clt > 1.4: clt = -1; wx = 0; cl.queue_redraw()
	if opt >= 0:
		opt += dt; op.queue_redraw(); if opt > 0.62 + (9.0 if opi.note else 3.6): opt = -1; ui.queue_redraw()
func _came() -> void:  # back from a fight
	var r := res; res = {}; var st: int = r.get("n", 0); var pre := "" if not r.win else "*%d" % st
	if not r.win: return
	if not r.first: say("Ялалт!" + pre, "Шинэ од авлаа! Авдраа дарж нээгээрэй" if st > r.o else "Бүх баатраа амьд үлдээвэл 3 од" if st < 3 else "Авдраа дарж нээгээрэй", 2.2); return
	busy = true; _wait(0.5, func() -> void: get_(); back = false; _hop(st))
func _hop(st: int) -> void:
	var d := done - p0(); var a := me; var b := mid(mini(d, cnt())) if d >= 0 else me; hopping = true; var tw := create_tween(); tw.tween_method(func(k: float) -> void: var e := k * k * (3 - 2 * k); me = a.lerp(b, e) - Vector2(0, 190 * sin(PI * k)), 0.0, 1.0, 0.62)
	tw.finished.connect(func() -> void:
		hopping = false; me = b; busy = false; ui.queue_redraw(); var bo := done == n
		if not bo and not own(done): say("Ялалт!*%d" % st, "Дараагийн хөлөг! Авдраа дарж нээгээрэй", 1.9); busy = true; _wait(1.5, func() -> void: busy = false; turn(pg + 1)); return
		say((C.n + (" дууслаа!" if hd else " нэгдлээ!") if bo else "Ялалт!") + "*%d" % st, "Авдраа дарж нээгээрэй", 3.2 if bo else 1.7))
func turn(q: int) -> void:
	if busy or q < 0 or q > last(): return
	busy = true; var dir := -1 if q > pg else 1; sel = -1; _look(); var far := W + 700; var tw := create_tween()
	tw.tween_method(func(k: float) -> void: wx = dir * far * bez(k, 0.4, 0.1, 0.3, 1), 0.0, 1.0, 0.43); tw.tween_callback(func() -> void: pg = q; build(true))
	tw.tween_method(func(k: float) -> void: wx = -dir * far * (1 - bez(k, 0.4, 0.1, 0.3, 1)), 0.0, 1.0, 0.43); tw.finished.connect(func() -> void: wx = 0; busy = false)

# ---- the pieces
func _pcs(c: Control) -> void:
	if C.is_empty(): return
	var L := []; for j in cnt(): L.append([10 + RT[cnt()][j + 1][1] * 3, p0() + j])
	if mez: var k := 0; var y := me.y; for q in 4: if y > RY[q]: k = q; L.append([45 if hopping else 11 + k * 3, -1])
	L.sort_custom(func(a, b) -> bool: return a[0] < b[0])
	for q in L: if q[1] >= 0: _light(c, q[1])
	for q in L:
		if q[1] < 0: var r := Rect2(me.x - 80, me.y + 14 - 212, 212 * 0.745, 212); AY.sh(c, "me", r, Vector2(0, 7), Color(0, 0, 0, 0.73)); AY.im(c, "me", r)
		else: _piece(c, q[1])
	for q in L: if q[1] >= 0: _marks(c, q[1])
func _light(c: Control, i: int) -> void:
	var P := mid(i - p0() + 1); var d := i < done; var nx := i == done; var k := "b" if d else "r"; var al := 1.0 if d or nx else 0.62; var cc := Vector2(P.x, P.y + 7); var pu := 0.8 + 0.2 * cos(t * TAU / 1.7) if nx else 1.0; var z := 1.06 - 0.06 * cos(t * TAU / 1.7) if nx else 1.0
	AY.im(c, "gl" + k, Rect2(cc.x - 109 * z, cc.y - 50 * z, 218 * z, 100 * z), Color(1, 1, 1, al * pu)); var a := t * TAU / 5 if nx else 0.0
	c.draw_set_transform_matrix(Transform2D(a, Vector2.ZERO).scaled(Vector2(1, 0.46)).translated(cc)); AY.im(c, "rg" + k, Rect2(-109, -109, 218, 218), Color(1, 1, 1, al if d or nx else al * 0.45)); c.draw_set_transform(Vector2.ZERO)
	var b := 0.775 + 0.225 * cos(t * TAU / 1.7) if nx else 0.5 if d else 0.0; if b > 0: AY.im(c, "bm" + k, Rect2(P.x - 74, P.y - 204, 148, 210), Color(1, 1, 1, b))
	if nx:
		for j in 4: var f := fposmod(t + j * 0.6, 2.2) / 2.2; var o := f / 0.2 if f < 0.2 else 1 - (f - 0.2) / 0.8; var y := P.y + 10 - 180 * f; AY.im(c, "soft", Rect2(P.x + [-44, -14, 20, 46][j] - 10, y - 10, 27, 27), Color(1, 0.3, 0.2, o * 0.8)); AY.im(c, "disc", Rect2(P.x + [-44, -14, 20, 46][j], y, 7, 7), Color(Color("ffc2a8"), o))
func _pc(i: int) -> String: var p: String = PS[n][i]; return p if AY.has(p) else p + str(i % 2 + 1)
func _piece(c: Control, i: int) -> void:
	var P := mid(i - p0() + 1); var bo := i == n - 1; var h := 232.0 if bo else 204.0; var f: float = fall.get(i, 0.0); var g: float = flg.get(i, 0.0)
	if f < 1:
		var r := Rect2((-86 if bo else -76) + P.x, P.y + 14 - h, h * 0.745, h); if i == done and f == 0: r.position.y -= 4.5 - 4.5 * cos(t * TAU / 1.3)
		var e := f * f; var pv := Vector2(r.get_center().x, r.position.y + h * 0.92); c.draw_set_transform(pv + Vector2(0, 30 * e).rotated(deg_to_rad(74 * e)), deg_to_rad(74 * e)); r.position -= pv; var col := Color(0.86, 0.86, 0.86, 1 - e) if i > done else Color(1, 1, 1, 1 - e)
		if hd: AY.sh(c, _pc(i), r, Vector2.ZERO, Color(1, 0.29, 0.16, 0.95 * (1 - e)))
		AY.sh(c, _pc(i), r, Vector2(0, 7), Color(0, 0, 0, 0.73 * (1 - e))); AY.im(c, _pc(i), r, col); c.draw_set_transform(Vector2.ZERO)
	if g > 0: var e := bez(g, 0.35, 0, 0.6, 1.25); var k := int(fposmod(t / 1.6 + i * 0.23, 1) * 16); AY.im(c, ("h%d" if hd else "g%d") % k, Rect2(P.x - 37, P.y + 6 - 200 - 190 * (1 - e), 155, 200), Color(1, 1, 1, minf(1, g * 2.7)))
func _marks(c: Control, i: int) -> void:
	var P := mid(i - p0() + 1); var bo := i == n - 1; var d := i < done
	if d: for q in 3: AY.im(c, ("s1" if q < rs.get(i, 0) else "s0") + ("2" if hd else ""), Rect2(P.x - 63 + q * 42, P.y + (32 if bo else 30) - 4, 42, 42))
	if bo: var y := P.y + (56 if d else 46); var r := Rect2(P.x - 114, y, 236, 85); AY.sh(c, "nm2" if hd else "nm", r, Vector2(0, 5), Color(0, 0, 0, 0.6)); AY.im(c, "nm2" if hd else "nm", r); AY.tx(c, C.who, P.x + 4, y + 48, minf(27, roundf(300.0 / C.who.length())), Color("fff0c4"), 0)
	if rdy(i): var r := _chest_at(i); var k := 0.5 - 0.5 * cos(t * TAU / 1.1); r = r.grow_individual(r.size.x * 0.03 * k, r.size.y * 0.06 * k, r.size.x * 0.03 * k, 0); r.position.y -= 10 * k; var q := AY.fit(ch(i, 0), r); AY.sh(c, ch(i, 0), q, Vector2.ZERO, Color(1, 0.89, 0.48, 1)); AY.im(c, ch(i, 0), q); _bang(c, Vector2(r.end.x - 12, r.position.y + 20))
func _bang(c: Control, p: Vector2) -> void: AY.im(c, "disc", Rect2(p.x - 18, p.y - 18, 36, 36)); AY.im(c, "disc", Rect2(p.x - 15, p.y - 15, 30, 30), Color("d8301c")); AY.tx(c, "!", p.x, p.y, 24, Color.WHITE, 0, false, AY.A9, false)
func _chest_at(i: int) -> Rect2:
	var P := mid(i - p0() + 1); var bo := i == n - 1; var h := here_(i); var z := (Vector2(172, 135) if h else Vector2(176, 138)) if bo else Vector2(104, 90) if h else Vector2(112, 97); var x := (-196.0 if h else 0.0) if bo else 50.0 if h else 20.0; return Rect2(P.x + x, P.y + 8 - z.y, z.x, z.y)
func _eb(c: Control) -> void: if hd: for i in 16: var f := fposmod(t / (5 + i % 4) + i * 0.15, 1); var p := Vector2(fposmod(i * 137, 2000) + 120 * f, 980 - 1040 * f); AY.im(c, "soft", Rect2(p.x - 9, p.y - 9, 26, 26), Color(1, 0.35, 0.1, 0.7)); AY.im(c, "disc", Rect2(p.x, p.y, 8, 8), Color("ff9a3c"))

# ---- what stays around the board
func _ui(c: Control) -> void:
	B.clear(); if C.is_empty(): return
	AY.im(c, "title", Rect2(24, 18, 754, 128)); AY.tx(c, C.n, 24 + 190 + 225, 84, 40 if C.n.length() > 12 else 52, AY.GLD, 0, true); btn("x", Rect2(28, 24, 110, 112), _leave); var wd := W > 1600; var a := Color(1, 1, 1, ui_a); var tw := last() > 0
	if tw:
		for q in [["pl", pg > 0, 10.0, -1.0, -1], ["pr", pg < last(), W - 106, 1.0, 1]]:
			if not q[1]: continue
			var r := Rect2(q[2] - 6, 400 + 12, 104, 96); if q[0] == "pr" and sel >= 0: continue
			var m := btn(q[0], r.grow(6), turn.bind(pg + q[4])); c.draw_set_transform(r.get_center(), 0, Vector2(q[3], 1)); AY.sh(c, "arw", Rect2(-r.size / 2, r.size), Vector2(0, 4), Color(1, 0.3, 0.1, 0.9) if hd else Color(0, 0, 0, 0.7)); AY.im(c, "arw", Rect2(-r.size / 2, r.size), m * (Color(1.1, 0.6, 0.5) if hd else Color.WHITE)); c.draw_set_transform(Vector2.ZERO)
			var any := false; for i in range(0 if q[4] < 0 else p0() + cnt(), p0() if q[4] < 0 else n): any = any or rdy(i)
			if any: _bang(c, Vector2(q[2] + 76, 426))
		var x := W / 2 - 32 if wd else W - 110 - 64; var y := H - 18 - 12 if wd else H - 34 - 12
		for i in 2: AY.im(c, "disc", Rect2(x + i * 40, y - 12, 24, 24), Color("d99b35")); AY.im(c, "disc", Rect2(x + i * 40 + 3, y - 9, 18, 18), Color("ffcf4a") if i == pg else Color("1c0d04"))
	if ui_a <= 0: return
	for q in [["u_bk", W - 268, "Түүх", _story], ["u_en", W - 140, "%d/%d" % [CP.energy(), CP.STM], _energy]]: var r := Rect2(q[1], 12, 118, 123); var m := btn(q[0], r, q[3]) if sel < 0 else Color.WHITE; AY.im(c, q[0], r, m * a); AY.tx(c, q[2], r.get_center().x, r.end.y - 12 - 13, 25, Color(AY.CRM, ui_a), 0, false, "", ui_a > 0.9)
	var r := Rect2(W - 780, 28, 500, 89) if wd else Rect2(W / 2 - 250, H - 8 - 89, 500, 89); if sel < 0: btn("md", r, _mode)
	AY.im(c, "u_bar", r, a); AY.im(c, "u_r" if hd else "u_g", Rect2(r.position.x + (250 if hd else 53), r.position.y + 16, 197, 57), a); AY.tx(c, "Энгийн", r.position.x + 152, r.get_center().y, 27, Color("b99d70" if hd else "fff6d8") * a, 0, false, "", ui_a > 0.9)
	var lk := not CP.all_done(); AY.tx(c, "Хэцүү", r.position.x + 348 + (14 if lk else 0), r.get_center().y, 27, Color("fff6d8" if hd else "b99d70") * a, 0, false, "", ui_a > 0.9)
	if lk: var x := r.position.x + 348 - 62; var y := r.get_center().y; var q := Color("b99d70") * a; c.draw_rect(Rect2(x - 9, y - 3, 18, 14), q); c.draw_arc(Vector2(x, y - 4), 6, PI, TAU, 10, q, 3.5)
func pressed() -> void: ui.queue_redraw(); cdu.queue_redraw()
func _leave() -> void:
	if busy: return
	CP.hard = false; CP.at = mini(29, ci + 1) if done == n and not hd and _new() else ci; host.chapters()
func _new() -> bool: return CP.just == ci
func _energy() -> void: host.energy()
func _story() -> void: hst = true; hsy = 0; hs.queue_redraw()
func _mode() -> void:
	if busy: return
	if not hd and not CP.all_done(): say("Хэцүү горим", "30 бүлгийг бүгдийг ялсны дараа нээгдэнэ", 2.4); return
	hd = not hd; CP.hard = hd; build(); _look(); if hd: say("Хэцүү горим", "Бүх зүйл шинээр эхэлнэ", 1.9)

# ---- the card of a piece
func card(i: int) -> void:
	if busy: return
	if i > done: say("Цоожтой", "Эхлээд өмнөх үеийг ялна"); return
	sel = i; _look(); ui.queue_redraw(); cdu.queue_redraw()
func shut() -> void: sel = -1; _look(); ui.queue_redraw()
func _stars(c: Control, k: int, x: float, y: float, z: float, all := 3) -> void: for q in all: AY.im(c, ("s1" if q < k else "s0") + ("2" if hd else ""), Rect2(x + q * z, y, z, z))
func _short(v: float) -> String: return ("%.1f сая" % (v / 1e6)) if v >= 1e6 else ("%dмян" % roundi(v / 1e3)) if v >= 1e4 else fm(v)
var CB := []  # buttons of the card, in its own units
func _card(c: Control) -> void:
	CB.clear(); if sel < 0 or C.is_empty(): return
	var i := sel; var bo := i == n - 1; var d := i < done; var r: int = rs.get(i, 0); var p := CP.need(ci, i, hd); var ok := rdy(i); var b := AY.file("b%d" % (ci + 1)); var m := CP.pow_(CP.crew()); var base := CP.base(ci, i, hd)
	if b: c.draw_texture_rect_region(b, Rect2(38, 104, 444, 282), AY.cover(b, Vector2(444, 282), 0.62, 0.4)); AY.im(c, "soft", Rect2(60, 104, 400, 300), Color(1, 0.85, 0.42, 0.6)); c.draw_polygon(PackedVector2Array([Vector2(38, 104), Vector2(482, 104), Vector2(482, 203), Vector2(38, 203)]), PackedColorArray([Color(0, 0, 0, 0.6), Color(0, 0, 0, 0.6), Color(0, 0, 0, 0), Color(0, 0, 0, 0)]))
	if hd: c.draw_rect(Rect2(38, 104, 444, 282), Color(0.48, 0.05, 0.07, 0.3))
	c.draw_texture_rect(AY.t("card2" if hd else "card"), Rect2(0, 0, 520, 923), false)
	# the chest and what each star brings
	var k := ch(i, 1 if r >= 3 and not ok else 0); var z := Rect2(110, 146, 300, 234) if bo else Rect2(145, 158, 230, 206); var u := 0.5 - 0.5 * cos(t * TAU / 1.1) if ok else 0.0; z = z.grow_individual(z.size.x * 0.025 * u, z.size.y * 0.025 * u, z.size.x * 0.025 * u, z.size.y * 0.025 * u); z.position.y -= 10 * u
	var q := AY.fit(k, z); q.position.y -= (z.size.y - q.size.y) / 2; AY.sh(c, k, q, Vector2(0, 12), Color(0, 0, 0, 0.7)); AY.im(c, k, q); if ok: CB.append([z, chest.bind(i), "cb"]); AY.im(c, "tk2" if hd else "tk", Rect2(260 - 98, z.end.y - 57, 196, 83)); AY.tx(c, "Авах", 260, z.end.y - 16, 29, Color("fff3d0"), 0, false, AY.A9)
	var got: int = CP.box(ci, i, hd).get("a", r) if ok else r
	for s in 3:
		var x := 45 + s * 147.0; var o := s + 1 <= got; var a := 0.55 if o else 1.0; if s + 1 > got and s + 1 <= r: AY.im(c, "soft", Rect2(x - 10, 390, 155, 115), Color(1, 0.71, 0.18, 0.6))
		for j in 3: AY.im(c, ("s1" if j < s + 1 else "s0") + ("2" if hd else ""), Rect2(x + 67.5 - 48 + j * 32, 402, 32, 32), Color(1, 1, 1, a))
		var g: float = base[0] * [1.0, 0.2, 0.3][s] + ((base[0] if hd else 1000.0 * (ci + 1)) if bo and s == 0 else 0.0); var f: float = base[1] * [1.0, 0.2, 0.3][s]
		for e in [["coin", g, 450.0], ["meat", f, 482.0]]: var v := "+" + _short(e[1]); var iw := 28.0 * AY.rg(e[0]).size.x / AY.rg(e[0]).size.y; var ww := iw + 5 + AY.tw(v, 23); AY.im(c, e[0], Rect2(x + 67.5 - ww / 2, e[2] - 14, iw, 28), Color(1, 1, 1, a)); AY.tx(c, v, x + 67.5 - ww / 2 + iw + 5, e[2], 23, Color(AY.CRM, a), -1, false, "", not o)
	var nm: String = "Ноён · " + C.who if bo else "%d. %s" % [i + 1, NM[PS[n][i]]]; AY.tx(c, nm, 260, 135, 31 if bo and C.who.length() > 9 else 40, AY.GLD, 0, true)
	CB.append([Rect2(440, 38, 92, 92), shut, "cx"]); AY.im(c, "ro2" if hd else "ro", Rect2(440, 38, 92, 92), Color(1.25, 1.25, 1.25) if down == "cx" else Color.WHITE); for s in 2: c.draw_line(Vector2(486, 84) + Vector2(-9, -9 + 18 * s), Vector2(486, 84) + Vector2(9, 9 - 18 * s), Color("ffb08a" if hd else "ffd77a"), 5, true)
	AY.tx(c, "Дайсны хүч", 66, 540, 28); AY.tx(c, fm(p), 454, 540, 32, Color("ffd24a"), 1, false, AY.A9); var x := AY.tx(c, "Таны хүч", 66, 577, 28); if not d and not hd and C.rec: AY.tx(c, " · санал Lv %d" % C.rec.lv, 66 + x, 578, 20, Color(AY.CRM, 0.85))
	AY.tx(c, fm(m), 454, 577, 32, Color("a8f08f") if m >= p else Color("ff9a7a"), 1, false, AY.A9)
	for s in 3:
		var on := s + 1 <= r; var ww := (415.0 - 8) / 3; var X := 52 + s * (ww + 4); AY.im(c, ("t1" if on else "t0") + ("2" if hd else ""), Rect2(X, 592, ww, 94)); var col := (Color("fff3d6") if hd else Color("3b1604")) if on else Color("ffe9bd"); AY.tx(c, CN[s + 1], X + ww / 2, 628, 20, col, 0, false, "", not on or hd); for j in s + 1: AY.im(c, "s12" if hd else "s1", Rect2(X + ww / 2 - (s + 1) * 11.5 + j * 23, 641, 25, 25))
	if d and r >= 3: AY.im(c, "coin", Rect2(66, 686, 44, 40)); AY.tx(c, "Шагнал", 120, 706, 28); AY.tx(c, "+" + fm(base[0] * 0.1), 454, 706, 32, Color("ffd24a"), 1, false, AY.A9)
	var gb := "u_r" if hd else "btn"; var R := Rect2(262, 730, 208, 84) if d else Rect2(62, 718, 396, 100)
	if d:
		var G := Rect2(50, 730, 208, 84); var on := r >= 3; if on: CB.append([G, _sweep, "gs"])
		AY.im(c, gb, G, Color(0.42, 0.42, 0.42) if not on else Color(1.25, 1.25, 1.25) if down == "gs" else Color.WHITE); var ff := 23 if on else 19; AY.tx(c, "Шууд" if on else "3 одтой бол", 154, 772 - ff * 0.55, ff, AY.GLD if on else Color("b8a98a"), 0, true); AY.tx(c, "дуусгах" if on else "шууд дуусгана", 154, 772 + ff * 0.6, ff, AY.GLD if on else Color("b8a98a"), 0, true)
	CB.append([R, fight, "gf"]); AY.im(c, gb, R, Color(1.25, 1.25, 1.25) if down == "gf" else Color.WHITE); AY.tx(c, "Дайрах", R.get_center().x, R.get_center().y - 1, 30 if d else 46, AY.GLD, 0, true)
func _sweep() -> void:
	if busy: return
	if CP.sweep(ci, sel, hd): say("Шууд дуусгалаа", "Авдраа дарж нээгээрэй"); cdu.queue_redraw(); ui.queue_redraw()
func fight() -> void:
	if busy or sel < 0: return
	if CP.energy() < CP.COST: host.say("Тэнхээ хүрэхгүй байна"); host.energy(); return
	busy = true; var i := sel; sel = -1; _look(); ui.queue_redraw(); _wait(0.3, func() -> void: clt = 0.0); _wait(1.15, func() -> void: busy = false; host.fight(ci, i, hd))

# ---- places to press: the card first, then the board
func at(p: Vector2) -> int:
	if hst or opt >= 0: return -1
	if sel >= 0 and Rect2(cd.position, cd.size).has_point(p):
		var q := p - cd.position; for i in range(CB.size() - 1, -1, -1): if CB[i][0].has_point(q): B = B.filter(func(b) -> bool: return b[2] != "=card"); B.append([Rect2(p - Vector2(40, 40), Vector2(80, 80)), CB[i][1], CB[i][2]]); return B.size() - 1
		return -1
	return super(p)
func tap(p: Vector2) -> void:
	if hst: hst = false; hs.queue_redraw(); return
	if opt >= 0: if opt > 0.62: opt = -1; op.queue_redraw()
	if opt >= 0 or (sel >= 0 and Rect2(cd.position, cd.size).has_point(p)): return
	var q := (p - w.position) / wz; var best := -1; var bd_ := 1e9
	for i in range(p0(), p0() + cnt()):
		if rdy(i) and _chest_at(i).grow(6).has_point(q): chest(i); return
		var P := mid(i - p0() + 1); var r := Rect2(P.x - 100, P.y - 190, 210, 270) if end_(i) else Rect2(P.x - 84, P.y - 150, 168, 214); if r.has_point(q): var d := q.distance_to(P - Vector2(0, 50)); if d < bd_: bd_ = d; best = i
	if best >= 0: card(best)
	elif sel >= 0: shut()
func swipe(d: float) -> void: if not hst and opt < 0 and not busy: turn(pg + (1 if d < 0 else -1))
func scroll(d: float) -> void: if hst: hsy = clampf(hsy - d, 0, maxf(0, hsh - 447)); hs.queue_redraw()

# ---- over everything: message, crossed swords, the chest that opens, the story
func _toa(c: Control) -> void:
	if ms[2] <= 0: return
	var a := clampf(ms[2] / 0.25, 0, 1); var h: PackedStringArray = ms[0].split("*"); var st := int(h[1]) if h.size() > 1 else 0; var hw := AY.tw(h[0], 46, AY.A9) + (120 if st else 0); var ww := maxf(hw, AY.tw(ms[1], 32)) + 148; var r := Rect2(W / 2 - ww / 2, H * 0.4 - 86, ww, 172); var f := AY.t("frm")
	AY.im(c, "soft", r.grow(60), Color(0, 0, 0, 0.7 * a)); c.draw_rect(r.grow(-9), Color(Color("2a0d07"), 0.97 * a)); AY.im(c, "soft", Rect2(r.position.x + 20, r.position.y - 40, ww - 40, 170), Color(0.42, 0.11, 0.07, 0.8 * a))
	c.draw_style_box(_box(f, a), r); var x := W / 2 - hw / 2; AY.tx(c, h[0], x, r.position.y + 63, 46, Color(AY.GLD, a), -1, true, "", a >= 1); if st: _stars(c, st, x + hw - 106, r.position.y + 46, 34)
	AY.tx(c, ms[1], W / 2, r.position.y + 115, 32, Color(AY.CRM, a), 0, false, "", a >= 1)
var sbx: StyleBoxTexture
func _box(f: Texture2D, a: float) -> StyleBoxTexture:
	if sbx == null: sbx = StyleBoxTexture.new(); sbx.texture = f; sbx.draw_center = false; sbx.set_texture_margin_all(84)
	sbx.modulate_color = Color(1, 1, 1, a); return sbx
func _clash(c: Control) -> void:
	if clt < 0: return
	c.draw_rect(Rect2(-host.ox, 0, host.full, H), Color(0, 0, 0, 0.5 * minf(1, clt * 6) * clampf((1.4 - clt) / 0.25, 0, 1))); var p := clt / 1.35; var m := Vector2(W / 2, H / 2)
	for q in 2:
		var K := [[0.0, -900.0, 260.0, -55.0, 1.0], [0.3, 0.0, 0.0, 0.0, 1.0], [0.38, -46.0, 16.0, -9.0, 1.0], [0.5, 4.0, 0.0, 2.0, 1.0], [0.58, 0.0, 0.0, 0.0, 1.0], [0.82, 0.0, 0.0, 0.0, 1.0], [1.0, 0.0, 0.0, 0.0, 1.12]]; var i := 0; while i < 5 and p > K[i + 1][0]: i += 1
		var f := clampf((p - K[i][0]) / (K[i + 1][0] - K[i][0]), 0, 1); f = bez(f, 0.6, 0, 1, 0.6) if i == 0 else bez(f, 0.25, 0.1, 0.25, 1); var v := []; for j in range(1, 5): v.append(lerpf(K[i][j], K[i + 1][j], f))
		var sx := 1.0 if q == 0 else -1.0; var ctr := m + Vector2(-455 + 320 if q == 0 else -185 + 320, -190 + 257) + Vector2(v[0] * sx, v[1]); var a := clampf((1 - p) / 0.18, 0, 1); var nm := "sw2" if q == 1 and hd else "sw"
		c.draw_set_transform_matrix(Transform2D(deg_to_rad(v[2] * sx), Vector2(sx * v[3], v[3]), 0, ctr)); var r := Rect2(-320, -257, 640, 514); AY.sh(c, nm, r, Vector2(0, 18), Color(0, 0, 0, 0.6 * a)); AY.im(c, nm, r, Color(1, 1, 1, a))
	c.draw_set_transform(Vector2.ZERO); var g := (clt - 0.39) / 0.75
	if g > 0 and g < 1: var a := g / 0.14 if g < 0.14 else 1 - (g - 0.14) / 0.86; var z := lerpf(0.2, 1.15, g / 0.14) if g < 0.14 else lerpf(1.15, 0.8, (g - 0.14) / 0.86); AY.im(c, "boom2" if hd else "boom", Rect2(m.x - 380 * z, m.y - 20 - 380 * z, 760 * z, 760 * z), Color(1.3, 1.3, 1.3, a))
	for k in 26:
		var f := (clt - 0.4 - (k % 4) * 0.02) / 0.6; if f <= 0 or f >= 1: continue
		var e := bez(f, 0.1, 0.7, 0.4, 1); var a := k / 26.0 * TAU + (k % 3) * 0.13; var d := 190 + (k * 67) % 260; c.draw_set_transform(Vector2(m.x + cos(a) * d * 1.3 * e, H * 0.48 + sin(a) * d * e), a, Vector2(lerpf(0.3, 1.2, e), 1)); AY.im(c, "disc", Rect2(-23, -2.5, 46, 5), Color(Color("ff8a4a") if hd else Color("ffd98a"), minf(1, f / 0.08) * (1 - f)))
	c.draw_set_transform(Vector2.ZERO)
func chest(i: int) -> void:
	if busy or not rdy(i): return
	var b := CP.box(ci, i, hd); var a: int = b.get("a", 0); var r: int = rs.get(i, 0); var P := CP.claim(ci, i, hd); opi = {i = i, st = r if r > a else 0, P = P.l, note = P.note}; opt = 0.0; ui.queue_redraw(); cdu.queue_redraw()
func _open(c: Control) -> void:
	if opt < 0 or opi.is_empty(): return
	var a := minf(1, opt / 0.2); c.draw_rect(Rect2(-host.ox, 0, host.full, H), Color(0, 0, 0, 0.73 * a)); var bo: bool = opi.i == n - 1; var o := opt - 0.62; var m := Vector2(W / 2, H * 0.44); var z := Vector2(640, 499) if bo else Vector2(430, 370); var ce := Vector2(W / 2, H * 0.46 - (15 if bo else 0)); var T := AY.t("ray2" if hd else "ray")
	if o > 0:
		var s := lerpf(0.15, 1.08, bez(minf(1, o / 0.42), 0.15, 0.8, 0.3, 1)) if o < 0.42 else lerpf(1.08, 1, minf(1, (o - 0.42) / 0.28)); for q in 2: var R := 820.0 if q == 0 else 620.0; c.draw_set_transform(m, t * TAU / (70.0 if q == 0 else -46.0), Vector2(s, s)); c.draw_texture_rect(T, Rect2(-R, -R, R * 2, R * 2), false, Color(1, 1, 1, minf(1, o * 4) * (1.0 if q == 0 else 0.55)))
	var rot := 0.0; var sc := Vector2.ONE
	if o <= 0: var z3 := opt / 0.62; sc = Vector2.ONE * (lerpf(0.55, 1, z3 / 0.25) if z3 < 0.25 else 1.0); if z3 > 0.25 and z3 < 0.88: rot = sin((z3 - 0.25) * 25) * 0.085
	elif o < 0.4: var z4 := o / 0.4; sc = Vector2(1 + 0.16 * (1 - z4) * cos(z4 * 7), 1 - 0.1 * (1 - z4) * cos(z4 * 7))
	c.draw_set_transform(ce, rot, sc); var k := ch(opi.i, 0 if o <= 0 else 1); var q := AY.fit(k, Rect2(-z / 2, z)); AY.sh(c, k, q, Vector2(0, 22), Color(0, 0, 0, 0.7 * a)); AY.im(c, k, q, Color(1, 1, 1, a)); c.draw_set_transform(Vector2.ZERO)
	if o <= 0: return
	var N := 22 if bo else 14
	for j in N:
		var f := (o - (j % 5) * 0.04) / 1.15; if f <= 0 or f >= 1: continue
		var b := (float(j) / (N - 1) - 0.5) * 2.5; var d := 250 + (j * 83) % 190; var v := Vector2(sin(b) * d * 1.35, -cos(b) * d); var e := bez(f, 0.15, 0.7, 0.4, 1); var cp_ := v * (e / 0.55) if e < 0.55 else v.lerp(Vector2(v.x * 1.25, v.y + 420), (e - 0.55) / 0.45); c.draw_set_transform(m + cp_, deg_to_rad((j * 97) % 360) * minf(2, e * 2)); AY.im(c, "coin", Rect2(-29, -26, 58, 53), Color(1, 1, 1, minf(1, e / 0.12) if e < 0.55 else 1 - (e - 0.55) / 0.45))
	c.draw_set_transform(Vector2.ZERO); var ra := clampf((o - 0.15) / 0.35, 0, 1); if ra <= 0: return
	var y := H * 0.70 + 24 * (1 - ra); if opi.st: for j in 3: var f := clampf((o - 0.3 - j * 0.22) / 0.5, 0, 1); var on: bool = j < opi.st; var x := W / 2 - 150 + j * 100; AY.im(c, "s02" if hd else "s0", Rect2(x, y - 10, 96, 96), Color(1, 1, 1, ra)); if on and f > 0: var s := lerpf(2.6, 1, minf(1, f / 0.6)); AY.im(c, "s12" if hd else "s1", Rect2(x + 48 - 48 * s, y + 38 - 48 * s - 150 * (1 - minf(1, f / 0.6)), 96 * s, 96 * s), Color(1, 1, 1, minf(1, f * 2)))
	if opi.st: y += 92
	y += 40; var ww := -34.0; for e in opi.P: ww += _iw(e) + 10 + AY.tw("+" + fm(e[1]) + e[2], 44, AY.A9) + 34
	var x := W / 2 - ww / 2
	for e in opi.P:
		var iw := _iw(e); var r := Rect2(x, y - 31, iw, 62); var A := []; if not AY.has(e[0]) and GS.D.at.has(_ik(e)): A = Assets.at(_ik(e))
		if AY.has(e[0]): AY.im(c, e[0], r, Color(1, 1, 1, ra))
		elif A: var TT := Assets.pic(A[0]); if TT: c.draw_texture_rect_region(TT, r, Rect2(A[1], A[2], A[3], A[4]), Color(1, 1, 1, ra))
		x += iw + 10 + AY.tw("+" + fm(e[1]) + e[2], 44, AY.A9) + 34
	x = W / 2 - ww / 2; for e in opi.P: var s: String = "+" + fm(e[1]) + e[2]; x += _iw(e) + 10; AY.tx(c, s, x, y, 44, Color(AY.CRM, ra), -1, false, AY.A9, ra >= 1); x += AY.tw(s, 44, AY.A9) + 34
	if opi.note: var NL := AY.lines(opi.note, 28, W - 160); for i in NL.size(): AY.tx(c, NL[i], W / 2, y + 56 + i * 34, 28, Color(AY.CRM, ra), 0, false, "", ra >= 1)
func _ik(e: Array) -> String: return e[0] if e[0].begins_with("hrl_") else "i_" + e[0]
func _iw(e: Array) -> float:
	if AY.has(e[0]): return 62 * AY.rg(e[0]).size.x / AY.rg(e[0]).size.y
	if GS.D.at.has(_ik(e)): var A := Assets.at(_ik(e)); return 62.0 * A[3] / A[4]
	return 0.0
func _hist(c: Control) -> void:
	if not hst: return
	c.draw_rect(Rect2(-host.ox, 0, host.full, H), Color(0, 0, 0, 0.67)); var o := Vector2(W / 2 - 665, H / 2 - 374.5); c.draw_texture_rect(AY.t("scroll"), Rect2(o, Vector2(1330, 749)), false); var x := o.x + 205; var y := o.y + 172; AY.tx(c, C.n, W / 2, y + 25, 50, Color("7a2410"), 0, false, AY.A9, false); y += 70
	var L := []; for q in [["", C.st], ["Яагаад дайн болов?", C.why], ["Түүхэн хүн", C.bio]]:
		if q[1] == "": continue
		if q[0]: L.append(["", 0]); L.append([q[0], 1])
		for l in q[1].split("<br>"): for e in AY.lines(l, 31, 920): L.append([e, 0])
	hsh = L.size() * 44.0; var top := y; var bot := o.y + 749 - 130
	for i in L.size(): var yy := top + i * 44 - hsy; if yy > top - 6 and yy + 40 < bot: AY.tx(c, L[i][0], x, yy + 22, 31, Color("3a1c08"), -1, false, AY.A9 if L[i][1] else AY.A8, false)
	if hsh > bot - top: var k := (bot - top) / hsh; c.draw_rect(Rect2(o.x + 1330 - 196, top, 6, bot - top), Color(0.23, 0.11, 0.03, 0.2)); c.draw_rect(Rect2(o.x + 1330 - 196, top + hsy * k, 6, (bot - top) * k), Color(0.23, 0.11, 0.03, 0.6))
	var h := Rect2(W / 2 + 490, H / 2 - 372, 112, 112); AY.im(c, "ro2" if hd else "ro", h); for s in 2: c.draw_line(h.get_center() + Vector2(-11, -11 + 22 * s), h.get_center() + Vector2(11, 11 - 22 * s), Color("ffb08a" if hd else "ffd77a"), 6, true)
func test(a: String) -> void:
	var q := a.split(",")
	match q[0]:
		"card": card(int(q[1]))
		"clash": clt = float(q[1])
		"chest": chest(int(q[1])); opt = float(q[2])
		"story": _story()
		"hard": hd = true; build()
		"say": say(q[1], q[2], 5.0)
		"pg": pg = int(q[1]); build(true)
