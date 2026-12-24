class_name Kit
extends Control
# A layer that is drawn once and then only moved: panes, headers, sheets. Holds the drawing helpers and what can be pressed.
const TI := "LiberationSerif-Bold"; const B9 := "Inter-Black"; const B8 := "Inter-ExtraBold"; const B7 := "Inter-Bold"; const B6 := "Inter-SemiBold"
const CRM := Color("ffe9bd"); const GLD := Color("ffdf9a"); const GRN := Color("9bf07a"); const ORG := Color("ffb46a"); const RED := Color("ff8a6a"); const DK := Color("2e1704"); const WH := Color("fff1cf"); const SM := Color("dccaa6")
var dens := 2.0; var hits := []; var down := -1; var paint: Callable; var h := 0.0; var W := 100.0; var cap := 0.0; var after := Callable()  # after: shapes drawn over the pictures, below the text
static var spent := 0  # microseconds used for drawing, for test/wtime.gd
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; draw.connect(_dr)
func _enter_tree() -> void: add_to_group("kits")
func _dr() -> void:
	hits.clear(); if not paint.is_valid(): return
	var t := Time.get_ticks_usec(); W = size.x; Q.clear(); was = uses; uses = {}; miss = {}; after = Callable(); Assets.hold(true); var q = paint.call(self); _out()
	if after.is_valid(): after.call()
	was = {}; Assets.flush(); spent += Time.get_ticks_usec() - t
	if q is float or q is int: h = float(q)
	RenderingServer.canvas_item_set_custom_rect(get_canvas_item(), false)  # a Control is hidden once its own rect leaves the pane; long lists reach past it
# ---- hits
func hit(r: Rect2, cb: Callable) -> bool: hits.append([r, cb]); return down == hits.size() - 1
func at(p: Vector2) -> int:
	for i in range(hits.size() - 1, -1, -1): if hits[i][0].has_point(p): return i
	return -1
# ---- pictures. Everything is collected first and then drawn picture page by picture page (never past something it
# overlaps), so that the graphics chip gets a few big jobs instead of hundreds of small ones.
var Q := []  # [texture, bounds, [[place, part of the texture], ..], colour]
func _put(t: Texture2D, b: Rect2, L: Array, c: Color) -> void: Q.append([t, b, L, c])
func _out() -> void:
	var B := []  # batches: [texture, items, bounds]
	for q in Q:
		var at := -1; var i := B.size() - 1; var stop := maxi(0, i - 11)
		while i >= stop:
			var b: Array = B[i]
			if b[0] == q[0]: at = i
			if b[2].intersects(q[1]) and b[1].any(func(o): return o[1].intersects(q[1])): break
			i -= 1
		if at < 0: B.append([q[0], [q], q[1]])
		else: B[at][1].append(q); B[at][2] = B[at][2].merge(q[1])
	var ci := get_canvas_item()
	for b in B:
		var id: RID = b[0].get_rid(); for q in b[1]: for p in q[2]: RenderingServer.canvas_item_add_texture_rect_region(ci, p[0], id, p[1], q[3])
	Q.clear()
var uses := {}; var was := {}; var miss := {}  # pictures this layer holds on to; pictures it still waits for
func pick(id: String) -> Texture2D:
	var t: Texture2D = was[id] if was.has(id) else Assets.pic(id)
	if t: uses[id] = t
	else: miss[id] = 1
	return t
func im(k: String, r: Rect2, c := Color.WHITE) -> void:
	var a := Assets.at(k); var t := pick(a[0]); if t: _put(t, r, [[r, Rect2(a[1], a[2], a[3], a[4])]], c)
func tex(t: Texture2D, r: Rect2, c := Color.WHITE, src := Rect2()) -> void: _put(t, r, [[r, src if src.has_area() else Rect2(Vector2.ZERO, t.get_size())]], c)
func dim(k: String) -> Vector2: var a := Assets.at(k); return Vector2(a[3], a[4])
# shapes: white tiles on the common page (winart.py): 0 full disc, 1-4 rings, 5 flat
const SHT := [0.0, 0.11, 0.16, 0.23, 0.32]
func _page() -> Texture2D: return Assets.tex("win/core")
func flat(r: Rect2, c: Color) -> void: _put(_page(), r, [[r, Rect2(452, 12, 8, 8)]], c)
func shape(n: int, r: Rect2, rad: float, c: Color, mid := true) -> void:
	rad = minf(rad, minf(r.size.x, r.size.y) / 2); var o := Vector2(8 + n * 88, 8)
	if r.size.x <= rad * 2 + 0.01 and r.size.y <= rad * 2 + 0.01: _put(_page(), r, [[r, Rect2(o, Vector2(72, 72))]], c); return
	_put(_page(), r, _nine(r, rad, Rect2(o, Vector2(72, 72)), 35.5, mid), c)
func dot(p: Vector2, rad: float, c: Color) -> void: var r := Rect2(p - Vector2(rad, rad), Vector2(rad, rad) * 2); shape(0, r, rad, c)
func hoop(p: Vector2, rad: float, bw: float, c: Color) -> void: rad += bw / 2; shape(_near(bw / rad), Rect2(p - Vector2(rad, rad), Vector2(rad, rad) * 2), rad, c)
func _near(q: float) -> int:
	var b := 1
	for i in [2, 3, 4]: if absf(SHT[i] - q) < absf(SHT[b] - q): b = i
	return b
func _nine(r: Rect2, bw: float, S: Rect2, px: float, mid: bool) -> Array:
	var X := [r.position.x, r.position.x + bw, r.end.x - bw, r.end.x]; var Y := [r.position.y, r.position.y + bw, r.end.y - bw, r.end.y]; var U := [S.position.x, S.position.x + px, S.end.x - px, S.end.x]; var V := [S.position.y, S.position.y + px, S.end.y - px, S.end.y]; var L := []
	for j in 3:
		for i in 3:
			if (i == 1 and j == 1 and not mid) or X[i + 1] <= X[i] or Y[j + 1] <= Y[j]: continue
			L.append([Rect2(X[i], Y[j], X[i + 1] - X[i], Y[j + 1] - Y[j]), Rect2(U[i], V[j], U[i + 1] - U[i], V[j + 1] - V[j])])
	return L
func fit(k: String, r: Rect2, c := Color.WHITE, bottom := false) -> void:  # whole picture inside r
	if k == "": return
	if r.size.x * dens < 330 and GS.D.at.has("s_" + k): k = "s_" + k  # the small copy, with others on one page
	var s := dim(k); var q := minf(r.size.x / s.x, r.size.y / s.y); var z := s * q
	im(k, Rect2(r.position + Vector2((r.size.x - z.x) / 2, (r.size.y - z.y) * (1.0 if bottom else 0.5)), z), c)
func ich(k: String, x: float, cy: float, hh: float) -> float:  # picture by height, returns its width
	var s := dim(k); var w := s.x * hh / s.y; im(k, Rect2(x, cy - hh / 2, w, hh)); return w
func iw(k: String, hh: float) -> float: var s := dim(k); return s.x * hh / s.y
func nine(k: String, r: Rect2, px: float, bw: float, mid := true, c := Color.WHITE) -> void: var a := Assets.at(k); var t := pick(a[0]); if t: _put(t, r, _nine(r, bw, Rect2(a[1], a[2], a[3], a[4]), px, mid), c)
func panel(r: Rect2, bw := 20.0) -> void: nine("h_pan", r, 50.4, bw)
func box(r: Rect2, bg: Color, bw := 0.0, bc := Color.WHITE, rad := 9.0) -> void:
	if bw > 0: shape(0, r, rad, bc); shape(0, r.grow(-bw), maxf(1, rad - bw), bg)
	else: shape(0, r, rad, bg)
func ring(r: Rect2, bw: float, bc: Color, rad: float, bg := Color(0, 0, 0, 0)) -> void:  # border kept see-through inside
	var n := _near(bw / rad); if bg.a > 0: shape(0, r, rad, bg)
	shape(n, r, rad if absf(SHT[n] - bw / rad) < 0.04 else bw / SHT[n], bc, false)
func tile(r: Rect2, bw := 1.0, bc := Color("c99a4a66"), rad := 9.0) -> void: ring(r, bw, bc, rad, Color("0d0704bb"))
# ---- text. a: -1 left 0 middle 1 right; sh: dark shadow below
func tx(f: String, s: String, x: float, cy: float, px: float, col := CRM, a := -1, sh := true) -> float:
	var y := cy + px * (0.33 if f == TI else 0.3638); var ci := get_canvas_item()
	if sh: Assets.text(ci, f, s, x, y + 1.3, px, Color(0, 0, 0, 0.85), a, 0.0, Color.BLACK, 1.0, dens)
	return Assets.text(ci, f, s, x, y, px, col, a, 0.0, Color.BLACK, 1.0, dens)
func tw(f: String, s: String, px: float) -> float: return Assets.width(f, s, px)
func fpx(f: String, s: String, px: float, w: float) -> float: var q := px * w / maxf(1, tw(f, s, px)); return px if q >= px else floorf(q * 2) / 2  # smaller when too wide
func lines(f: String, s: String, px: float, w: float) -> PackedStringArray:
	var o := PackedStringArray(); var c := ""
	for q in s.split(" "):
		var t := q if c == "" else c + " " + q
		if c != "" and tw(f, t, px) > w: o.append(c); c = q
		else: c = t
	o.append(c); return o
func para(f: String, s: String, x: float, y: float, px: float, w: float, col := CRM, a := -1, lh := 1.25, sh := true) -> float:
	for l in lines(f, s, px, w): tx(f, l, x + (0.0 if a < 0 else w / 2 if a == 0 else w), y + px * lh / 2, px, col, a, sh); y += px * lh
	return y
# a row of parts in the middle: [font, text, px, colour] or [picture, height] or gap
func row(P: Array, cx: float, cy: float, gap := 6.0, a := 0) -> float:
	var w := -gap
	for p in P: w += (tw(p[0], p[1], p[2]) if p.size() > 2 else iw(p[0], p[1])) + gap
	var x := cx - (w / 2 if a == 0 else 0.0 if a < 0 else w)
	for p in P: x += (tx(p[0], p[1], x, cy, p[2], p[3]) if p.size() > 2 else ich(p[0], x, cy, p[1])) + gap
	return w
# ---- buttons: gold (k = 0) or grey (1); small = second line; off = cannot be used
func btn(r: Rect2, s: String, cb: Callable, k := 0, px := 18.0, small := "", off := false, ic := "", sic := "") -> void:
	var dn := hit(r, Callable() if off else cb) and not off
	if dn: r = r.grow_individual(-r.size.x * 0.015, -r.size.y * 0.03, -r.size.x * 0.015, -r.size.y * 0.03)
	var g := k == 1 or off; var c := (WH if g else DK); if off: c.a = 0.6
	im("h_btx" if g else "h_btn", r, Color(1, 1, 1, 0.6) if off else Color(1.12, 1.12, 1.12) if dn else Color.WHITE)
	var cx := r.get_center().x; var cy := r.get_center().y - 0.5; var w := r.size.x - minf(34, r.size.x * 0.2); var iww := iw(ic, px * 1.25) + 5 if ic else 0.0
	px = fpx(B9, s, px, w - iww)
	if small: cy -= px * 0.42
	var x := cx - (tw(B9, s, px) + iww) / 2
	if ic: ich(ic, x, cy, px * 1.25); x += iww
	tx(B9, s, x, cy, px, c, -1, g)
	if small:
		var iw2 := iw(sic, 16) + 4 if sic else 0.0; var q := maxf(10, fpx(B7, small, 13.0, w + 8 - iw2)); var x2 := cx - (tw(B7, small, q) + iw2) / 2; var y2 := cy + px * 0.55 + q * 0.62
		if sic: ich(sic, x2, y2, 16); x2 += iw2
		tx(B7, small, x2, y2, q, c, -1, g)
func bar(r: Rect2, p: float, col := Color("eeb33f")) -> void:
	box(r.grow(1.5), Color("c99a4a"), 0, Color.WHITE, r.size.y / 2 + 1.5); box(r, Color("0a0503"), 0, Color.WHITE, r.size.y / 2)
	if p > 0.0: box(Rect2(r.position, Vector2(maxf(r.size.y, r.size.x * clampf(p, 0, 1)), r.size.y)), col, 0, Color.WHITE, r.size.y / 2)
func tag(r: Rect2, s: String, px := 14.0) -> void: box(r, Color("671609"), 1.5, Color("e0a94a"), 6); tx(B9, s, r.get_center().x, r.get_center().y, px, Color.WHITE, 0)
func face(i: int, r: Rect2, g := false, e := false) -> void:  # round portrait
	var c := r.get_center(); var a := 0.45 if e else 1.0; dot(c, r.size.x / 2, Color("1a0d06"))
	if not e: disc("f_n%d" % (i % 12 + 1) if not g else "th_f%d" % (i % 3 + 3), r)
	hoop(c, r.size.x / 2 - 1, 2.0, Color(Color("6fb0ff") if g else Color("d9a441"), a))
func disc(k: String, r: Rect2, c := Color.WHITE) -> void: im("o_" + k, r, c)  # picture cut to a circle
func coststile(c: Dictionary, r: Rect2, gap := 7.0) -> void:
	var n := maxi(3, c.size()); var w := (r.size.x - gap * (n - 1)) / n; var i := 0; var x := r.position.x + (r.size.x - (w + gap) * c.size() + gap) / 2
	for k in c:
		var q := Rect2(x + i * (w + gap), r.position.y, w, r.size.y); tile(q); var ok: bool = GS.res.get(k, 0.0) >= c[k]
		fit("i_" + k, Rect2(q.position + Vector2(4, 6), Vector2(w - 8, r.size.y - 33))); 
		if ok: tx(B9, GS.N(c[k]), q.get_center().x, q.end.y - 15, 17, GRN, 0)
		else: row([[B9, GS.cn(GS.res.get(k, 0.0)), 16, RED], [B8, "/ " + GS.cn(c[k]), 14, CRM]], q.get_center().x, q.end.y - 15, 3)
		i += 1
