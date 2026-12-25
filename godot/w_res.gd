extends Page
# Research. The tree lies on its side: time runs to the right, every branch is on screen. It is drawn in pieces, so what is off screen costs nothing.
const CW := 124.0; const X0 := 92.0; const BIT := 4  # one column; where the first one starts; columns in one piece
var tab := "m"; var cur := ""; var bits := []; var pos := {}; var ln := 0.0
func has(k: String) -> bool: return k in ["res", "study", "vic"]
func title(_k: String) -> String: return "Судалгаа"
func bg(_k: String) -> String: return "quest"
func live(k: String) -> bool: return k == "res" and (GS.tal.q != null or GS.tal.q2 != null)
func parts() -> Array: return [0]  # only the left side changes every second
func enter(_k: String) -> void: bits = []
func header(c: Kit, _k: String, r: Rect2) -> void:
	var W := minf(118, (r.size.x - 8) / 5 - 5); var x := r.end.x - 5 * (W + 5) + 5; c.btn(Rect2(x + 4 * (W + 5), r.position.y + 2, W, 42), "Ялалт", go("vic"), 1, 14.5)
	if _k == "vic": return
	for i in 4:
		var t: Dictionary = GS.D.tal.tabs[i]; var q := Rect2(x + i * (W + 5), r.position.y + 2, W, 42); var on: bool = t.b == tab
		c.btn(q, t.n, w.act(func(): tab = t.b; w.panes[1].off = 0.0; w.panes[1].v = 0.0; w.panes[1].place()), 0 if on else 1, 14.5)
func layout(k: String, r: Rect2) -> Array:
	if k == "vic": return [[r, _vic]]
	if k == "study": var h := 268.0; var z := Rect2(r.get_center() - Vector2(235, h / 2), Vector2(470, h)); return [[z, _study]]
	var a := clampf(r.size.x * 0.25, 190, 214); return [[Rect2(r.position, Vector2(a, r.size.y)), _side], [Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7 + w.sr, r.size.y), _tree, true]]

# ---- left: the academy and what is being studied
func _side(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y), 18); var T: Dictionary = GS.tal; var W := S.x - 28; var x := 14.0
	var A := Rect2(x, 13, W, 54); c.tile(A, 1.0, Color("c99a4a88"), 10); c.hit(A, show.bind("ak")); c.disc("r_c6", Rect2(x + 6, 18, 44, 44)); c.tx(Kit.TI, "Академи", x + 58, 31, 17, Kit.GLD); c.tx(Kit.B9, "Lv %d" % T.ak, x + 58, 52, 14, Color.WHITE)
	c.tx(Kit.B9, GS.f(GS.tpts("m") + GS.tpts("e") + GS.tpts("c")), x + W - 10, 31, 17, Color("ffd770"), 1); c.tx(Kit.B7, "оноо", x + W - 10, 51, 12.5, Kit.SM, 1)
	var h := (S.y - 13 - 54 - 14 - 14) / 2
	for i in 2:
		var q: String = ["q", "q2"][i]; var r := Rect2(x, 74 + i * (h + 7), W, h); c.tile(r, 1.0, Color("c99a4a66"), 10); var B := Rect2(r.position + Vector2(8, h - 44), Vector2(W - 16, 38)); var cx := r.get_center().x
		if T[q] != null:
			var id: String = T[q].id; var n: Dictionary = GS.tnode(id) if id != "ak" else {ic = "r_c6", n = "Академи"}; var left: float = maxf(0, T[q].end - GS.now()); c.disc(n.ic, Rect2(r.position + Vector2(8, 8), Vector2(40, 40)))
			c.tx(Kit.TI, n.n, x + 56, r.position.y + 18, c.fpx(Kit.TI, n.n, 15, W - 64), Kit.GLD); c.tx(Kit.B9, GS.tm(left), x + 56, r.position.y + 38, 14, Color.WHITE); c.bar(Rect2(x + 10, r.position.y + 56, W - 20, 8), 1 - left / T[q].tot)
			c.btn(Rect2(B.position, Vector2(48, 38)), "", w.find("spd").speed.bind("r:" + q), 1, 20, "", false, "sp_r"); c.btn(Rect2(B.position + Vector2(53, 0), B.size - Vector2(53, 0)), "%d Алт" % GS.trush(q), w.act(GS.tnow.bind(q)), 0, 15, "", false, "i_alt")
		elif i == 0 or GS.tq2():
			var n = GS.tnext(tab); c.tx(Kit.TI, "Чөлөөтэй", cx, r.position.y + 22, 17, Kit.GLD, 0)
			if i: c.tx(Kit.B7, GS.T(GS.tal.q2u - GS.now()), cx, r.position.y + 44, 13, Kit.SM, 0)
			elif n: c.tx(Kit.B7, n.n, cx, r.position.y + 45, c.fpx(Kit.B7, n.n, 13.5, W - 12), Kit.CRM, 0)
			if n: c.btn(B, "Судлах" if tab != "w" else "Барих", show.bind(n.id), 0, 16)
		else: c.tx(Kit.TI, "2 дахь судалгаа", cx, r.position.y + 22, c.fpx(Kit.TI, "2 дахь судалгаа", 16, W - 12), Kit.GLD, 0); c.tx(Kit.B7, "2 хоног", cx, r.position.y + 45, 13.5, Kit.CRM, 0); c.btn(B, "200 Алт", func(): w.find("ask").confirm("2 дахь судалгааг 2 хоног нээх үү?", "200 Алт", open2), 0, 16, "", GS.res.alt < 200, "i_alt")
	return 0
func open2() -> void: GS.res.alt -= 200; GS.tal.q2u = maxf(GS.now(), GS.tal.q2u) + 172800; GS.ver += 1
func show(id: String) -> void: cur = id; w.ask("study")

# ---- the tree
func at(n: Dictionary, H: float) -> Vector2:
	var y: float = n.x - 325; y *= (H * 0.27 / 125 if n.cc == "#b57cff" else (H - 82) / 488); return Vector2(X0 + CW * ((round((n.y - 220) / 172.0) if tab != "w" else float(n.get("st", 0))) + 0.5), H / 2 - 13 + y)
func _tree(c: Kit) -> float:
	var N: Array = GS.D.tal.n[tab]; var H := c.size.y; var last := 0.0
	for n in N: var p := at(n, H); last = maxf(last, p.x); c.hit(Rect2(p.x - CW / 2 + 3, p.y - 26, CW - 6, 70), show.bind(n.id))
	var L := last + CW / 2 + 10; var m := ceili((L - X0) / (CW * BIT)) + 1
	c.box(Rect2(0, 0, L, H), Color("0a0503a0"), 0, Color.WHITE, 10)
	while c.get_child_count() < m: var k := Kit.new(); c.add_child(k)
	for i in c.get_child_count():
		var k: Kit = c.get_child(i); k.visible = i < m; if i >= m: continue
		k.dens = c.dens; k.position = Vector2(0 if i == 0 else X0 + (i - 1) * CW * BIT, 0); k.size = Vector2(X0 if i == 0 else CW * BIT, H); k.paint = _lanes if i == 0 else _bit.bind(i - 1)
		if k.position.x < w.panes[1].off + w.panes[1].size.x and k.position.x + k.size.x > w.panes[1].off: k.queue_redraw()
		else: w.slow.append(k)
	return L
func _lanes(c: Kit) -> float:
	for q in GS.D.tal.cols[tab]:
		var p := at({x = q.x, y = 220, cc = ""}, c.size.y); var r := Rect2(6, p.y - 19, X0 - 12, 38); c.box(r, Color("1c0f08e6"), 1.5, Color(q.c), 9); var g: PackedStringArray = q.n.split(" ")
		for i in g.size(): c.tx(Kit.B8, g[i], r.get_center().x, r.get_center().y + (i - (g.size() - 1) / 2.0) * 15, c.fpx(Kit.B8, g[i], 13, X0 - 22), Color(q.c), 0)
	return 0
func ln2(c: Kit, a: Vector2, b: Vector2, col: Color, tk: float) -> void:
	c.flat(Rect2(minf(a.x, b.x), a.y - tk / 2, absf(b.x - a.x), tk) if a.y == b.y else Rect2(a.x - tk / 2, minf(a.y, b.y), tk, absf(b.y - a.y)), col)
func _bit(c: Kit, i: int) -> float:
	var H := c.size.y; var N: Array = GS.D.tal.n[tab]; var ox := X0 + i * CW * BIT; var W := CW * BIT; var J := []
	for n in N:
		var p := at(n, H) - Vector2(ox, 0); if p.x > -CW and p.x < W + CW * 6: J.append([n, p])
	for q in J:  # lines first
		var n: Dictionary = q[0]; var p: Vector2 = q[1]; var on := GS.tlv(n) > 0; var P: Array = n.par2.duplicate(); if n.par != null and not (n.wd and n.st == 0): P.append(n.par)
		var E := []; for id in P: var z := GS.tnode(id); E.append([at(z, H) - Vector2(ox, 0), z.cc if n.hub else n.cc, on and GS.tlv(z) > 0])
		if P.is_empty(): E.append([Vector2(-30 - i * CW * BIT, p.y), n.cc, on])
		for e in E:
			var a: Vector2 = e[0] + Vector2(24, 0); var b := p - Vector2(24, 0); if b.x < 0 or a.x > W: continue
			var col := Color(e[1], 1.0 if e[2] else 0.42); var tk := 3.5 if e[2] else 2.5; var mx := b.x - (CW - 48) / 2; a.x = maxf(a.x, 0); b.x = minf(b.x, W)
			if absf(a.y - b.y) < 1: ln2(c, a, b, col, tk)
			else: ln2(c, a, Vector2(mx - tk / 2, a.y), col, tk); ln2(c, Vector2(mx, a.y - tk / 2 * signf(b.y - a.y)), Vector2(mx, b.y + tk / 2 * signf(b.y - a.y)), col, tk); ln2(c, Vector2(mx + tk / 2, b.y), b, col, tk)
	for q in J:
		var n: Dictionary = q[0]; var p: Vector2 = q[1]; if p.x < 0 or p.x > W: continue
		var l := GS.tlv(n); var lk := l < 1 and GS.twhy(n) != ""; var o := p; var R := 25.0 if n.hub else 22.0; var col := Color(n.cc); var bz := GS.tbusy(n.id) != ""; var im: String = n.ic; var dimc := Color(0.42, 0.42, 0.45) if lk else Color.WHITE
		c.dot(o, R + 3.5, Color("0d0704")); c.hoop(o, R + 1.5, 3.0, Color("ffffff") if bz else Color("ffd770") if l >= 5 else Color(col, 0.55 if lk else 1.0))
		if n.wd: c.fit(im, Rect2(o - Vector2(R, R) * 0.92, Vector2(R, R) * 1.84), dimc)
		else: c.disc(im, Rect2(o - Vector2(R, R), Vector2(R, R) * 2), dimc)
		if lk: c.tex(Assets.lock(), Rect2(o + Vector2(8, -26), Vector2(20, 20)))
		else: var s := ("✓" if l else "%d/5" % (n.st + 1)) if n.wd else "%d/5" % l; var t := Rect2(o.x + 9, o.y - 27, 30, 17); c.box(t, Color("6b1c10") if l < 5 else Color("8a6414"), 1.2, Color("ffd770") if l else Color(col), 8); c.tx(Kit.B9, s, t.get_center().x, t.get_center().y, 11, Color.WHITE, 0)
		var g := c.lines(Kit.B8, n.n, 11.5, CW - 12); var px := 11.5
		if g.size() > 1 and H < 316: g = PackedStringArray([n.n]); px = c.fpx(Kit.B8, n.n, 11.5, CW - 4)
		for j in g.size(): c.tx(Kit.B8, g[j], p.x, o.y + R + 11 + j * 13, px, Color(Kit.SM, 0.8) if lk else Kit.WH, 0)
	return 0

# ---- three ways to win the world (vicProg): a title and 300 Алт each
static func done5(b := "") -> int: return HU.D.tech.filter(func(x): return (b == "" or x[1] == b) and int(GS.tal.l.get(x[0], 0)) >= 5).size()
func vics() -> Array:
	var won := 0; for ch in CP.at if CP.here() else 0: won += CP.ns(ch)
	if CP.here(): won += CP.cleared(CP.at)
	var hk := 0; for n in GS.D.tal.n.w: if n.get("wd", false) and str(n.id).begins_with("w_hk"): hk += mini(1, GS.tlv(n))
	return [["m", "Дэлхийн байлдан дагуулагч", "Аян дайны 224 тулалдаан", won, 224, "u_it_conq" if GS.D.at.has("u_it_conq") else "u_it_ch_conq"], ["e", "Их эдийн засагч", "Хархорумын 5 шат, 13 эдийн засгийн судалгаа", hk + done5("e"), 18, "u_it_ch_base"], ["c", "Мэргэн хаан", "Бүх 38 судалгаа", done5(), 38, "u_it_ch_leg"]]
func _vic(c: Kit) -> float:
	var S := c.size; var V := vics(); var W := (S.x - 14) / 3; var H := S.y - 6
	for i in 3:
		var q: Array = V[i]; var r := Rect2(i * (W + 7), 0, W, H); var ok: bool = q[3] >= q[4]; var got: bool = HU.vic.has(q[0]); c.panel(r); if ok and not got: c.ring(r.grow(-1), 3, Color("ffe08a"), 9)
		c.fit(q[5], Rect2(r.position + Vector2(20, 16), Vector2(W - 40, H - 222))); var y := H - 196; y = c.para(Kit.TI, q[1], r.position.x + 14, y, 19, W - 28, Kit.GLD, 0, 1.1); y = c.para(Kit.B7, q[2], r.position.x + 14, y + 5, 13.5, W - 28, Kit.CRM, 0)
		c.bar(Rect2(r.position.x + 20, H - 92, W - 40, 13), minf(1, q[3] / float(q[4]))); c.tx(Kit.B9, "%d / %d" % [q[3], q[4]], r.get_center().x, H - 85.5, 12, Color.WHITE, 0); var L := HU.ga("once", 300); var b := Rect2(r.position.x + 16, H - 66, W - 32, 48)
		if got: c.row([["e_ok", 22], [Kit.B9, "Авсан", 17, Kit.GRN]], b.get_center().x, b.get_center().y, 6)
		elif ok: c.btn(b, "Авах", vget.bind(q), 0, 18)
		else: c.row([[HU.pic(L[0]), 21], [Kit.B9, HU.K(L[0][1]), 15, Color.WHITE]] + ([[HU.pic(L[1]), 21], [Kit.B9, HU.K(L[1][1]), 15, Color.WHITE]] if L.size() > 1 else []), b.get_center().x, b.get_center().y, 6)
	return 0
func vget(q: Array) -> void: HU.vic[q[0]] = 1; HU.give(HU.ga("once", 300), q[1], "Цол авлаа")

# ---- one study
func _study(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); var ak := cur == "ak"; var n: Dictionary = GS.tnode(cur) if not ak else {}; var B := Rect2(18, S.y - 66, S.x - 36, 52); var ic: String = "r_c6" if ak else n.ic
	var l: int = GS.tal.ak if ak else GS.tlv(n); var mx: int = GS.D.tal.ak.size() + 1 if ak else 5; var why := "" if ak else GS.twhy(n); var cost := {}; var sec := 0.0; var now := ""; var nxt := ""
	if ak:
		if l < mx: var k: Dictionary = GS.D.tal.ak[l - 1]; cost = k.c; sec = roundf(k.s * GS.tfast()); why = "Гол гэр Lv %d хэрэгтэй" % k.g if GS.lv("ger") < k.g else ""; nxt = "%s шат нээгдэнэ" % ["I", "II", "III", "IV", "V"][l]
		now = "I–%s шат нээлттэй" % ["I", "II", "III", "IV"][l - 1]
	elif n.wd: nxt = n.d; now = n.d if l else ""; cost = n.c[0]
	else:
		if l: now = n.f[l - 1]
		if l < 5: nxt = n.f[l]; cost = n.c[l]; sec = GS.tsecs(n)
	if not ak and n.wd: c.fit(ic, Rect2(16, 12, 84, 76))
	else: c.disc(ic, Rect2(20, 14, 70, 70)); c.hoop(Vector2(55, 49), 36, 2.5, Color("c99a4a"))
	var t: String = "Академи" if ak else (n.nm + ": " + n.n if n.wd else n.n); c.tx(Kit.TI, t, 108, 30, c.fpx(Kit.TI, t, 22, S.x - 180), Kit.GLD); c.tx(Kit.B9, ("✓" if l else "%d/5" % (n.st + 1)) if not ak and n.wd else "%d/%d" % [l, mx], S.x - 20, 30, 18, Color.WHITE, 1)
	if now: c.tx(Kit.B7, now, 108, 56, c.fpx(Kit.B7, now, 14.5, S.x - 128), Kit.CRM)
	if l >= mx: c.tx(Kit.TI, "Дээд түвшин" if ak or not n.wd else "Баригдсан", S.x / 2, S.y * 0.6, 24, Kit.GLD, 0); c.btn(B, "Хаах", w.unsheet, 1, 18); return 0
	c.row([[Kit.B9, "▲", 12, Kit.GRN], [Kit.B8, nxt, c.fpx(Kit.B8, nxt, 15.5, S.x - 150), Kit.GRN]], 108, 78 if now else 62, 6, -1)
	c.coststile(cost, Rect2(18, 98, S.x - 36, S.y - 98 - 76)); var bz := GS.tbusy(cur)
	if bz: c.btn(B, "Шууд дуусгах", w.act(GS.tnow.bind(bz)), 0, 19, "%d Алт" % GS.trush(bz), false, "", "i_alt"); return 0
	if why: c.btn(B, why, Callable(), 1, 17, "", true); return 0
	if not ak and n.wd: c.btn(B, "Барих", w.act(GS.tbuild.bind(n)), 0, 20, "", not GS.has(cost)); return 0
	c.btn(B, "Судлах" if not ak else "Ахиулах", func(): if GS.tstart(cur): w.unsheet(); w.redraw(), 0, 20, GS.T(sec) if GS.tfree() else "Судалгаа явагдаж байна", GS.tfree() == "" or not GS.has(cost)); return 0
