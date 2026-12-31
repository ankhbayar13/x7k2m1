# Ярианы цонх: эзний цүнхний төрхөөр (хөх эсгий, алтан хүрээ, өлзий хээтэй нэрийн самбар). Бүх яриа, сонголт, оньсогын зурвас, «Алгасах» эндээс зурагдана. Ярианы зүүн талд ижил үг нь босоо монгол бичгээр (script_).
# Зургийг tools/build_yaria.py бэлдэнэ, tools/web.sh env/yaria.bin болгож хуулна (repo-д байхгүй). Байхгүй бол энгийн хөх хүрээ. D = demo.gd, k = D.u()
extends Node
const FRAME := Rect2(2, 2, 296, 308)                 # 2 дахин томруулсан хүрээ: булан 88, гол 120
const PLATE := Rect2(306, 2, 507, 109); const FELT := Rect2(306, 122, 507, 109)   # нэрийн самбар: алт, саарал эсгий. Тал бүр 231, гол 45
const SOFT := Rect2(2, 330, 604, 84); const BLUE := Rect2(612, 330, 212, 46); const KNOT := Rect2(832, 330, 85, 70)
const GOLD := Color(1.0, .85, .47); const CREAM := Color(1.0, .965, .89); const NAVY := Color(.045, .075, .17)
const Z := 23.0                                      # үсгийн хэмжээ (390 өндөртэй дэлгэцэнд), D.ts() үржинэ
const ROW := 1.30
const SIDE := 134.0                                  # босоо монгол бичгийн зүүн талын өргөн (ярианы цонх); оньсогын зурваст SIDE2
const SIDE2 := 134.0
const MZ := 15.5                                     # монгол бичгийн хамгийн том хэмжээ; урт мөрд багтах хүртлээ жижгэрнэ
const PITCH := 1.27                                  # баганы алхам, үсгийн хэмжээгээр
var D: Node
var art: ImageTexture; var ner: Font
var mon: FontFile; var MAP := {}; var memo := {}; var CUT := RegEx.create_from_string("(?<=[.!?…»]) (?=[А-ЯӨҮЁ…«0-9])"); var NUM := RegEx.create_from_string("^[0-9]+")   # монгол бичиг: tools/build_bichig.py бэлдсэн
var line := StyleBoxFlat.new()

func _ready() -> void:
	art = _load(); var f := FileFont(); ner = f if f else D.font; _bichig()
func FileFont() -> FontFile:   # нэрийн үсэг (Yeseva One, web/ner-OFL.txt), байхгүй үсгийг D.font-оос авна
	var b := FileAccess.get_file_as_bytes("res://env/ner.bin"); if b.is_empty(): return null
	var f := FontFile.new(); f.data = b; f.fallbacks = [D.font]; return f
func _load() -> ImageTexture:   # iPhone: mipmap-гүй, RGBA
	var b := FileAccess.get_file_as_bytes("res://env/yaria.bin"); if b.is_empty(): return null
	var im := Image.new(); if im.load_webp_from_buffer(b) != OK: return null
	im.convert(Image.FORMAT_RGBA8); return ImageTexture.create_from_image(im)
func _notification(w: int) -> void:   # програм руу эргэж ороход дахин илгээнэ (tex.gd again)
	if w == NOTIFICATION_APPLICATION_FOCUS_IN and is_inside_tree() and art: art = _load(); D.ui.queue_redraw()


# ---- босоо монгол бичиг: мөрийн зүүн талд. Багана зүүнээс баруун тийш, дээрээс доош. Дүрсийг урьдчилан хэлбэржүүлсэн тул энд зөвхөн 90 хэм эргүүлж тавина
func _bichig() -> void:
	var b := FileAccess.get_file_as_bytes("res://env/bichigf.bin"); var j := FileAccess.get_file_as_string("res://env/bichig.bin"); if b.is_empty() or j == "": return
	mon = FontFile.new(); mon.data = b; mon.hinting = TextServer.HINTING_NONE; mon.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_ONE_QUARTER; MAP = JSON.parse_string(j)
func script_(s: String) -> String:   # кирилл мөр -> монгол бичгийн үгс (зайгаар), байхгүй бол ""
	if memo.has(s): return memo[s]
	var out := []; var at := 0; var L := []
	for m in CUT.search_all(s): L.append(s.substr(at, m.get_start() - at)); at = m.get_end()
	L.append(s.substr(at))
	for q in L:
		var n := NUM.search(q); var key: String = q if n == null else "%d" + q.substr(n.get_end())
		if not MAP.has(key): out = []; break
		out.append(MAP[key] if n == null else String(MAP[key]).replace("%d", n.get_string()))
	memo[s] = " ".join(out); return memo[s]
func runs(w: String) -> Array:   # үгийг монгол хэсэг ба босоогоор нь тавих тэмдэгт (! ? тоо) болгож салгана: [[бичвэр, монгол уу]]
	var out := []
	for c in w:
		var g := c.unicode_at(0) >= 0xE000
		if g and not out.is_empty() and out[-1][1]: out[-1][0] += c
		else: out.append([c, g])
	return out
var em := {}                                         # үгийн урт, нэг үсгийн хэмжээнд
func tall(w: String, f: int) -> float:
	if not em.has(w):
		var h := 0.0; for q in runs(w): h += mon.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 100).x / 100.0 if q[1] else .66
		em[w] = h
	return em[w] * f
func columns(s: String, w: float, h: float, top: float) -> Array:   # [баганууд, хэмжээ]: w өргөн, h өндөрт (дэлгэцийн цэг) багтах хамгийн том нь. Багана нь [[эхлэл, үг]]
	var key := "%s|%d|%d|%d" % [s, w, h, int(top * 10)]; if memo.has(key): return memo[key]
	var k: float = D.u(); var z := top; var C := []
	while true:
		var f := int(z * k); C = [[]]; var y := 0.0; var fits := true
		for q in s.split(" "):
			var l := tall(q, f); if l > h + 1.0: fits = false
			if y > 0.0 and y + l > h: C.append([]); y = 0.0
			C[-1].append([y, q]); y += l + f * .30
		if fits and C.size() * f * PITCH <= w or z <= 7.0: break
		z -= .25
	memo[key] = [C, z]; return memo[key]
func bichig(ui: Control, Q: Array, x: float, y: float, n: int, a := 1.0) -> void:   # x: эхний баганы зүүн зах, y: дээд зах, n: гарсан үг
	var f := int(float(Q[1]) * D.u()); var o := maxi(1, int(.14 * f)); var c := Color(1, .86, .53, a); var i := 0
	for j in Q[0].size():
		var p := roundf(x + (j * PITCH + .27) * f)
		for q in Q[0][j]:
			if i >= n: return
			i += 1; var t: float = y + q[0]
			for e in runs(q[1]):
				if e[1]:
					ui.draw_set_transform(Vector2(p, roundf(t)), PI / 2, Vector2.ONE); ui.draw_string_outline(mon, Vector2.ZERO, e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, f, o, Color(.01, .02, .06, .75 * a)); ui.draw_string(mon, Vector2.ZERO, e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, f, c); ui.draw_set_transform(Vector2.ZERO)
					t += tall(e[0], f)
				else: var g := int(f * .72); var w: float = D.font.get_string_size(e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, g).x; ui.draw_string(D.font, Vector2(p + f * .10 - w / 2, t + f * .64), e[0], HORIZONTAL_ALIGNMENT_LEFT, -1, g, c); t += f * .66
func many(s: String) -> int: return s.count(" ") + 1
func mz() -> float: return MZ * minf(float(D.ts()), 1.15)
func rule(ui: Control, x: float, a: float, b: float) -> void: var m := (a + b) / 2; var e := Color(GOLD, 0); ui.draw_polyline_colors(PackedVector2Array([Vector2(x, a), Vector2(x, m), Vector2(x, b)]), PackedColorArray([e, Color(GOLD, .75), e]), 1.4 * D.u(), true)   # хоёр бичгийн хоорондох нарийн зураас
func flag(ui: Control, s: String, x: float, bottom: float, h: float, room_: float, a := 1.0) -> void:   # тусдаа туг: x нь баруун зах (дэлгүүрийн үг, явуулын үг)
	var k: float = D.u(); var m := script_(s); if m == "": return
	var Q := columns(m, room_ - 20 * k, h, 13.0); var hh := 0.0; for c in Q[0]: hh = maxf(hh, c[-1][0] + tall(c[-1][1], int(float(Q[1]) * k)))
	var w: float = Q[0].size() * int(float(Q[1]) * k) * PITCH + 18 * k; var r := Rect2(x - w, bottom - hh - 20 * k, w, hh + 20 * k); flat(ui, r, Color(NAVY, .92 * a), Color(GOLD, a), 1.6, 9); bichig(ui, Q, r.position.x + 9 * k, r.position.y + 10 * k, 999, a)

# ---- байрлал, мөр таслах
func box(lifted := false) -> Rect2:   # lifted: доор нь сонголтын товч багтана
	var k: float = D.u(); var h: float = (118 + 120 * (float(D.ts()) - 1.0)) * k; var w := minf(D.size.x - (110 if D.size.x > 780 * k else 56) * k, 734 * k); return Rect2((D.size.x - w) / 2, D.size.y - (14 if not lifted else 70) * k - h, w, h)
func wide(s: String, z: float) -> float: return D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * D.u())).x
func fit(s: String, w: float, h: float, z: float) -> Array:   # [мөрүүд, хэмжээ]: багтах хамгийн том үсэг. w, h дэлгэцийн цэгээр
	while true:
		var R := greedy(s, w, z); if R.size() * z * ROW * D.u() <= h + 1.0 and widest(R, z) <= w or z <= 12.0: return [even(s, w, z) if R.size() == 2 else R, z]
		z -= .5
	return []
func widest(R: PackedStringArray, z: float) -> float:
	var m := 0.0; for q in R: m = maxf(m, wide(q, z))
	return m
func greedy(s: String, w: float, z: float) -> PackedStringArray:
	var out: PackedStringArray = []; var c := ""
	for x in s.split(" "):
		var n: String = x if c == "" else c + " " + x
		if c != "" and wide(n, z) > w: out.append(c); c = x
		else: c = n
	out.append(c); return out
func even(s: String, w: float, z: float) -> PackedStringArray:   # хоёр мөр: өгүүлбэрийн завсраар, эсвэл тэнцүүхэн таслана
	var W := s.split(" "); var best := INF; var at := 1
	for i in range(1, W.size()):
		var a := " ".join(W.slice(0, i)); var b := " ".join(W.slice(i)); var x := wide(a, z); var y := wide(b, z); if x > w or y > w: continue
		var e := absf(x - y) / w - (.55 if a[-1] in ".!?…" else .15 if a[-1] in ",:" else 0.0) + (.08 if y > x else 0.0) + (.25 if W[i].length() <= 2 else 0.0); if e < best: best = e; at = i
	return [" ".join(W.slice(0, at)), " ".join(W.slice(at))]
func room() -> Vector2: var r := box(); return Vector2(r.size.x - (72 + SIDE) * D.u(), r.size.y - 26 * D.u())
func wrap(s: String) -> PackedStringArray: var q := room(); return fit(s, q.x, q.y, Z * float(D.ts()))[0]
func size_of(R: PackedStringArray) -> float:   # wrap()-ийн сонгосон хэмжээ
	var q := room(); var z: float = Z * float(D.ts()); while z > 12.0 and (R.size() * z * ROW * D.u() > q.y + 1.0 or widest(R, z) > q.x): z -= .5
	return z

# ---- хэсгүүд
func cut(ui: Control, S: Rect2, T: Rect2, l: float, r: float, t: float, b: float, g: float, c := Color.WHITE) -> void:   # 9 хэсэг: захын хэмжээ l r t b зургийн цэгээр, g нь нэг цэгийн дэлгэцийн хэмжээ
	var X := [S.position.x, S.position.x + l, S.end.x - r, S.end.x]; var Y := [S.position.y, S.position.y + t, S.end.y - b, S.end.y]; var U := [T.position.x, T.position.x + l * g, T.end.x - r * g, T.end.x]; var V := [T.position.y, T.position.y + t * g, T.end.y - b * g, T.end.y]
	for i in 3: for j in 3: if U[i + 1] - U[i] > .1 and V[j + 1] - V[j] > .1: ui.draw_texture_rect_region(art, Rect2(U[i], V[j], U[i + 1] - U[i], V[j + 1] - V[j]), Rect2(X[i], Y[j], X[i + 1] - X[i], Y[j + 1] - Y[j]), c)
func flat(ui: Control, r: Rect2, c: Color, e: Color, w := 1.5, rad := 12.0, shade := 0.0) -> void:
	var k: float = D.u(); line.bg_color = c; line.border_color = e; line.set_border_width_all(maxi(1, roundi(w * k)) if e.a > 0.0 else 0); line.set_corner_radius_all(roundi(rad * k)); line.shadow_color = Color(0, 0, 0, shade); line.shadow_size = roundi(9 * k) if shade > 0.0 else 0; line.shadow_offset = Vector2(0, 2 * k); line.anti_aliasing = true; ui.draw_style_box(line, r)
func panel(ui: Control, r: Rect2, g := .35, a := 1.0) -> void:   # хөх эсгий самбар. g: хүрээний хэмжээ (2 дахин томруулсан зургийн цэг тутамд)
	var k: float = D.u(); flat(ui, r.grow(-3 * k), Color(NAVY, .96 * a), Color.TRANSPARENT, 0, 12, .45 * a)
	if art == null: flat(ui, r, Color(NAVY, .96 * a), Color(GOLD, a), 2.2, 13); return
	var n := r.grow(-15 * g * k); var s := maxf(n.size.x / SOFT.size.x, n.size.y / SOFT.size.y); var q := n.size / s; ui.draw_texture_rect_region(art, n, Rect2(SOFT.position + (SOFT.size - q) / 2, q), Color(1, 1, 1, a)); cut(ui, FRAME, r, 88, 88, 88, 88, g * k, Color(1, 1, 1, a))
func plate(ui: Control, name_: String, c: Color, x: float, y: float, left: bool, g := .45, z := 19.0) -> void:   # нэр: x нь самбарын зах, y нь гол
	var k: float = D.u(); var f := int(z * k); var w := ner.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x; var m := maxf(w - 44 * g * k, 60 * g * k); var u := g / 1.3 * k; var W := 462 * u + m; var h := 109 * u; var r := Rect2(x if left else x - W, y - h / 2, W, h)
	if art: cut(ui, FELT, r, 231, 231, 54, 54, u, Color(c.r, c.g, c.b) * 1.22); cut(ui, PLATE, r, 231, 231, 54, 54, u)
	else: r = r.grow_individual(-100 * u, -4 * u, -100 * u, -4 * u); flat(ui, r, c, GOLD, 2.0, 12)
	var p := Vector2(r.get_center().x - w / 2, y + f * .33); ui.draw_string_outline(ner, p, name_, HORIZONTAL_ALIGNMENT_LEFT, -1, f, int(.26 * f), Color(.05, .03, .04, .9)); ui.draw_string(ner, p, name_, HORIZONTAL_ALIGNMENT_LEFT, -1, f, GOLD)
func knot(ui: Control, c: Vector2, w: float, a := 1.0) -> void:   # өлзий хээ
	if art: var h := w * KNOT.size.y / KNOT.size.x; ui.draw_texture_rect_region(art, Rect2(c - Vector2(w, h) / 2, Vector2(w, h)), KNOT, Color(1, 1, 1, a))
	else: ui.draw_colored_polygon(PackedVector2Array([c + Vector2(-w * .4, -w * .28), c + Vector2(w * .4, -w * .28), c + Vector2(0, w * .3)]), Color(GOLD, a))
func say(ui: Control, R: PackedStringArray, x: float, cy: float, z: float, n: int) -> void:   # n: гарсан үсэг
	var k: float = D.u(); var f := int(z * k); var y := cy - (R.size() - 1) * z * ROW * k / 2 + f * .36
	for q in R:
		if n > 0: var s := q.left(n); ui.draw_string_outline(D.font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, int(.16 * f), Color(.01, .02, .06, .75)); ui.draw_string(D.font, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, CREAM)
		n -= q.length() + 1; y += z * ROW * k

# ---- бүтэн цонх
func talk(ui: Control, r: Rect2, name_: String, c: Color, left: bool, R: PackedStringArray, n: int, tip: bool, tm: float) -> void:   # tip: дараагийн үгэнд бэлэн
	var k: float = D.u(); var s := " ".join(R); var m := script_(s); var e := SIDE if m != "" else 0.0; panel(ui, r); say(ui, R, r.position.x + (30 + e) * k, r.get_center().y + 5 * k, size_of(R), n)
	if m != "": bichig(ui, columns(m, (SIDE - 12) * k, r.size.y - 25 * k, mz()), r.position.x + 15 * k, r.position.y + 13 * k, ceili(many(m) * minf(1.0, float(n) / maxi(1, s.length())))); rule(ui, r.position.x + (SIDE + 11) * k, r.position.y + 14 * k, r.end.y - 14 * k)
	plate(ui, name_, c, r.position.x + (8 + e) * k if left else r.end.x - 8 * k, r.position.y - 4 * k, left)
	if not tip: return
	var a := .5 + .5 * sin(tm * 5.0); var p := Vector2(r.end.x - 29 * k, r.end.y - 23 * k); for i in 3: ui.draw_circle(p, (17 - i * 4) * k, Color(1, .72, .22, .07 + .07 * a))
	knot(ui, p, (21 + 2 * a) * k)
func strip(ui: Control, r: Rect2, name_: String, c: Color, s: String) -> void:   # оньсогын дундах үг: тоглолт зогсохгүй
	var k: float = D.u(); var m := script_(s); var e := SIDE2 * k if m != "" else 0.0; var q := fit(s, r.size.x - 48 * k - e, r.size.y - 14 * k, 18.0 * minf(float(D.ts()), 1.25)); panel(ui, r, .24); var w := widest(q[0], q[1]); say(ui, q[0], r.get_center().x + e / 2 - w / 2, r.get_center().y + 2.5 * k, q[1], s.length())
	if m != "": bichig(ui, columns(m, SIDE2 * k - 10 * k, r.size.y - 11 * k, 12.5), r.position.x + 11 * k, r.position.y + 5.5 * k, 999); rule(ui, r.position.x + e + 8 * k, r.position.y + 9 * k, r.end.y - 9 * k)
	plate(ui, name_, c, r.end.x - 4 * k, r.position.y - 4 * k, false, .31, 13.5)   # нэр баруун талд: зүүн, дунд талын оньсогын нэрийг халхлахгүй
func pill(ui: Control, r: Rect2, s: String, sel := false, z := 17.0, off := false) -> void:   # сонголтын товч: тод хөх эсгий
	var k: float = D.u(); var a := .55 if off else 1.0; var rad := minf(11.0, r.size.y / k * .3); if sel: flat(ui, r.grow(2 * k), Color(1, .74, .22, .30), Color.TRANSPARENT, 0, rad + 2); flat(ui, r.grow(5 * k), Color(1, .74, .22, .16), Color.TRANSPARENT, 0, rad + 5)
	flat(ui, r, Color(.06, .13, .33, a), Color.TRANSPARENT, 0, rad, .4)
	if art: var q := r.grow(-3 * k); var h := minf(q.size.y / k * 1.25, BLUE.size.y); var w := minf(BLUE.size.x, h * q.size.x / q.size.y); ui.draw_texture_rect_region(art, q, Rect2(BLUE.get_center() - Vector2(w, h) / 2, Vector2(w, h)), Color(.62, .66, .74, a) if not sel else Color(1, 1, 1, a))
	flat(ui, r, Color.TRANSPARENT, Color(.52, .33, .10, a), 3.2, rad); flat(ui, r.grow(-.6 * k), Color.TRANSPARENT, Color(1, .95, .74) if sel else Color(.98, .76, .32, a), 1.8, rad)
	var big := r.size.y > 40 * k; if big and art: for q in [-1.0, 1.0]: knot(ui, Vector2(r.get_center().x + q * (r.size.x / 2 - 17 * k), r.get_center().y), 15 * k, a)
	var room_ := r.size.x - (58 if big else 14) * k; var v := wide(s, z); D._text(s, r.get_center(), z * minf(1.0, room_ / v), Color(CREAM, a))
func skip(ui: Control, r: Rect2, s: String) -> void: flat(ui, r, Color(NAVY, .74), Color(.98, .76, .32, .75), 1.3, 11); D._text(s, r.get_center(), 14)
