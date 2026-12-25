class_name ADlg
extends Kit
# The two windows of the campaign as they are in the current game: «Рейтинг» (cpLbOpen, laid sideways) and «Нөөц нэмэх» with energy (supHTML).
var host; var kind := ""; var tab := "top"; var off := 0.0; var room := 0.0; var clipk := Kit.new(); var box_ := Control.new()
const HR := {2: "Хөхчү", 6: "Жочи", 9: "Бэлгүтэй", 12: "Мухулай", 29: "Есүхэй баатар"}
func _init() -> void: super(); paint = _paint; add_child(box_); box_.clip_contents = true; box_.mouse_filter = MOUSE_FILTER_IGNORE; box_.add_child(clipk); clipk.paint = _body
func open(k: String) -> void: et = 0; clip_contents = true; kind = k; off = 0; tab = "top"; box_.visible = k in ["rank", "sup"]; queue_redraw(); clipk.queue_redraw()
func close() -> void: kind = ""; box_.visible = false; queue_redraw()
func ai(c: Kit, n: String, r: Rect2, col := Color.WHITE) -> void: c.tex(AY.t(AY.AT[n][0]), r, col, AY.rg(n))
func _frame(r: Rect2) -> void:  # felt inside, carved wood around (border-image 95 of ui_rect, 22 wide)
	var f := AY.t("felt"); var q := r.grow(-8); var x := q.position.x
	while x < q.end.x:
		var y := q.position.y; var w := minf(320, q.end.x - x)
		while y < q.end.y: var h := minf(320, q.end.y - y); tex(f, Rect2(x, y, w, h), Color.WHITE, Rect2(0, 0, w * 2, h * 2)); y += 320
		x += 320
	var g := AY.rg("w_rect"); var a := 95.0; var b := 22.0; var X := [r.position.x, r.position.x + b, r.end.x - b]; var Y := [r.position.y, r.position.y + b, r.end.y - b]; var sx := [b, r.size.x - 2 * b, b]; var sy := [b, r.size.y - 2 * b, b]; var GX_ := [0.0, a, g.size.x - a]; var gw := [a, g.size.x - 2 * a, a]; var GY := [0.0, a, g.size.y - a]; var gh := [a, g.size.y - 2 * a, a]
	for i in 3: for j in 3: tex(AY.t("wn"), Rect2(X[i], Y[j], sx[i], sy[j]), Color.WHITE, Rect2(g.position + Vector2(GX_[i], GY[j]), Vector2(gw[i], gh[j])))
var R := Rect2(); var V := Rect2()
# «Шинэ баатар сонго» (hpOpen): three cards, one of them joins
func _pick(c: Kit) -> void:
	var S := size; c.hit(Rect2(Vector2.ZERO, S), Callable()); c.flat(Rect2(Vector2.ZERO, S), Color(0, 0, 0, 0.87)); var r := Rect2(S.x / 2 - 230, S.y / 2 - 112, 460, 224); c.box(r, Color("2b1d12"), 3, Color("c9972b"), 14); c.tx(Kit.TI, "Шинэ баатар сонго", S.x / 2, r.position.y + 26, 19, Color("ffd770"), 0)
	c.tx(Kit.B7, "%d-р бүлгийн шагнал. Нэг баатрыг сонго, үлдсэн нь танд ирэхгүй." % (CP.hpick.c + 1), S.x / 2, r.position.y + 50, 12, Color("dccaa6"), 0); var L: Array = CP.hpick.o.filter(func(q) -> bool: return not HS.has(q)); var w := (436.0 - 8 * (L.size() - 1)) / L.size()
	for i in L.size():
		var q := Rect2(r.position.x + 12 + i * (w + 8), r.position.y + 68, w, 144); var dn := c.hit(q, _picked.bind(L[i])); c.tile(q, 1.5, Color("ffd770") if dn else Color("8a6630")); var m := q.get_center().x; c.hoop(Vector2(m, q.position.y + 46), 38, 2.5, Color("e8c36a")); if AY.has("o_" + L[i]): ai(c, "o_" + L[i], Rect2(m - 37, q.position.y + 9, 74, 74))
		var n: String = HS.H[L[i]].n; c.tx(Kit.B9, n, m, q.position.y + 102, c.fpx(Kit.B9, n, 14, w - 12), Color("ffe9b0"), 0); c.tx(Kit.B9, "★".repeat(int(HS.H[L[i]].s)), m, q.position.y + 124, 14, Color("ffd24a"), 0)
func _picked(id: String) -> void: CP.hpick = {}; CP.join(id); GS.ver += 1; close(); host.say("%s танд нэгдлээ!" % HS.H[id].n)
# the closing page after chapter 30 (cpEndShow), laid sideways: the story on the left, the prizes on the right
var et := 0.0
func tick(dt: float) -> void: if kind == "end": et += dt; queue_redraw()
const ETX := ["Онон голын хөвөөнд төрсөн Тэмүжин өнчин хүүхэд байхаасаа эхлэн үнэнч нөхдөө цуглуулж, тал нутгийн тархай бутархай аймгуудыг нэгтгэв.", "1206 онд Чингис хаан цол хүртэж, Их Монгол Улсыг байгуулав. Түүний үр хойчис Хятад, Төв Ази, Перс, Орос, Европ хүртэл дэлхийн хамгийн том эзэнт гүрнийг цогцлоожээ.", "Та энэ бүх замыг туулж, түүхийн 30 бүлгийг давлаа. Таны нэр Их Хаадын дунд мөнхөрлөө."]
func _in(t0: float, d := 1.4) -> float: var f := clampf((et - t0) / d, 0, 1); return 1 - pow(1 - f, 3)
func _closing(c: Kit) -> void:
	var S := size; c.hit(Rect2(Vector2.ZERO, S), Callable()); c.flat(Rect2(Vector2.ZERO, S), Color("120a04", _in(0, 1.2))); var T := AY.file("end"); var a := _in(0, 1.2)
	if T: var z := lerpf(1.15, 1, minf(1, et / 30)); var k := maxf(S.x / T.get_width(), S.y / T.get_height()) * z; var g := Vector2(T.get_width(), T.get_height()) * k; c.tex(T, Rect2((S - g) * Vector2(0.5, 0.6), g), Color(1, 1, 1, a))
	c.flat(Rect2(Vector2.ZERO, S), Color(Color("120a04"), 0.62 * a)); var f := _in(0.2); var X := S.x / 2; var y := S.y * 0.1
	c.tx(Kit.TI, "Их Хааны аян", X, y + 14 * (1 - f), 32, Color(Color("ffd770"), f), 0, f >= 1); f = _in(0.5); c.tx(Kit.B9, "30 БҮЛЭГ БҮГД ДУУСЛАА", X, y + 28 + 14 * (1 - f), 13, Color(Color("e8c98a"), f), 0, f >= 1); var w := minf(400, S.x * 0.46); var x := X - w - 14; y = S.y * 0.29
	for i in 3: f = _in(0.9 * (i + 1), 1.6); y = c.para(Kit.B7, ETX[i], x, y + 14 * (1 - f), 15.0 if S.x > 760 else 13.0, w, Color(Color("ffe9a8") if i == 2 else Color("f6e7c4"), f), -1, 1.42, f >= 1) - 14 * (1 - f) + 12
	f = _in(3.4); var o := Vector2(X + 24, S.y * 0.23 + 14 * (1 - f)); var L := [["ya", "Их Хааны аян", "Үүрдийн хүрээ"], ["i_alt", "500 Алт", ""]]; var r: Dictionary = CP.ended.r; if r: L.append(["hrl_" + r.id, r.n, "★★★★★"])
	L.append(["o_yesukhei", "Есүхэй баатар", ""]); L.append(["o_chinggis", "Баатар сонгох", ""]); var cw := minf(108, (X - 56) / 3)
	for i in (L.size() if f > 0 else 0):
		var q := Rect2(o + Vector2((i % 3) * (cw + 8), (i / 3) * 104), Vector2(cw, 96)); var m := q.get_center().x; var e: Array = L[i]; c.ring(q, 2, Color(Color("c9972b"), f), 12, Color(Color("2c1c0e"), f)); var p := Rect2(m - 26, q.position.y + 8, 52, 52); var ic := Color(1, 1, 1, f)
		if e[0] == "ya":
			var Y := AY.file("ya")
			if Y: c.tex(Y, p.grow(4), ic)
		elif AY.has(e[0]): ai(c, e[0], p, ic)
		else: c.fit(e[0], p, ic)
		c.tx(Kit.B9, e[1], m, q.position.y + (70 if e[2] else 76), c.fpx(Kit.B9, e[1], 12, cw - 8), Color(Color("ffd770"), f), 0, f >= 1); if e[2]: c.tx(Kit.B7, e[2], m, q.position.y + 85, 10, Color(Color("e0c080"), f), 0, f >= 1)
	f = _in(4.2, 1.6); c.tx(Kit.TI, "Үргэлжлэл тун удахгүй…", X + 32 + cw * 1.5, o.y + 222, 20, Color(Color("ffe9a8"), f * (1.0 if et < 5.8 else 0.775 + 0.225 * cos((et - 5.8) * TAU / 2.6))), 0, false); f = _in(4.8, 1.2)
	if f > 0.4: var q := Rect2(X - 62 + cw * 1.5, S.y - 56, 188, 42); var dn := c.hit(q, _closed); c.box(q, Color("ffe08a") if dn else Color("e9bd5a"), 2, Color("ffd770"), 21); c.tx(Kit.B9, "Үргэлжлүүлэх", q.get_center().x, q.get_center().y, 15, Color("2a1604"), 0, false)
func _closed() -> void:
	CP.ended = {}; AY.F.erase("end"); AY.F.erase("ya"); var L := CP.free3(); if L: CP.hpick = {c = 29, o = L}
	else: HU.paid("once", 100)
	close()
func _paint(c: Kit) -> void:
	if kind == "": return
	if kind == "pick": _pick(c); return
	if kind == "end": _closing(c); return
	var S := size; c.hit(Rect2(Vector2.ZERO, S), close); c.flat(Rect2(Vector2.ZERO, S), Color(0, 0, 0, 0.73)); var w := minf(760, S.x * 0.94) if kind == "rank" else 430.0; var h := S.y * (0.94 if kind == "rank" else 0.96); R = Rect2((S.x - w) / 2, (S.y - h) / 2, w, h); c.hit(R, Callable()); _frame(R); var x := R.position.x + 16; var y := R.position.y + 14
	if kind == "rank":
		var t := Rect2(x, y, 210 * 0.98, 210 * 0.98 * 287 / 900); ai(c, "w_ttl", t); c.tx(Kit.TI, "Түүхэн аян", t.get_center().x, t.get_center().y + 5, 17, Color("ffe9a8"), 0)
		for i in 3: var k: String = ["top", "rw", "pt"][i]; var r := Rect2(x + 28, y + 76 + i * 47, 150, 44); var dn := c.hit(r, _tab.bind(k)); ai(c, "w_tab1" if tab == k else "w_tab", r, Color(1.15, 1.15, 1.15) if dn else Color.WHITE); c.tx(Kit.TI, ["Топ 10", "Шагнал", "Оноо"][i], r.get_center().x, r.get_center().y + 3, 13, Color.WHITE if tab == k else Color("f1dfb5"), 0)
		if tab != "rw": var m := Rect2(x, R.end.y - 16 - (58 if tab == "top" else 36), 206, 58 if tab == "top" else 36); c.box(m, Color("2f1d0ee6"), 2, Color("c9972b"), 10); c.tx(Kit.B7, "Таны оноо", m.position.x + 11, m.position.y + 18, 13, Color("f3e2bf")); c.tx(Kit.B9, GS.N(CP.points()), m.end.x - 11, m.position.y + 18, 13, Color("ffd770"), 1); if tab == "top": c.tx(Kit.B7, "Таны байр", m.position.x + 11, m.position.y + 40, 13, Color("f3e2bf")); c.tx(Kit.B9, "…", m.end.x - 11, m.position.y + 40, 13, Color("ffd770"), 1)
		V = Rect2(x + 220, R.position.y + 14, R.end.x - 16 - x - 220, R.size.y - 28)
	else: c.tx(Kit.TI, "Нөөц нэмэх", S.x / 2, y + 14, 19, Color("ffd770"), 0); V = Rect2(x, y + 32, R.size.x - 32, R.size.y - 60)
	var q := Rect2(R.end.x - 30, R.position.y - 4 if R.position.y > 8 else R.position.y, 34, 34); c.dot(q.get_center(), 17, Color("e8c36a")); c.dot(q.get_center(), 15, Color("9a251a") if c.hit(q, close) else Color("a82c20")); c.tx(Kit.B9, "✕", q.get_center().x, q.get_center().y, 15, Color.WHITE, 0)
	box_.position = V.position; box_.size = V.size; clipk.size = V.size; clipk.dens = dens; clipk.queue_redraw()
func _tab(k: String) -> void: tab = k; off = 0; clipk.position = Vector2.ZERO; queue_redraw()
func _line(c: Kit, y: float, s: String, px := 12.0, col := Color("c9a46a")) -> float: return c.para(Kit.B7, s, 4, y + px * 0.7, px, c.size.x - 8, col, 0, 1.4) + 8
func _item(c: Kit, y: float, no: String, t: String, L: Array, dn := false, fin := false) -> float:  # .cpl-r
	var W := c.size.x; var N := []; for s in L: N.append_array(c.lines(Kit.B7, s, 11, W - 68))
	var h := 20.0 + N.size() * 13 + 8; var a := 0.6 if dn else 1.0; c.box(Rect2(1, y, W - 2, h), Color(Color("5a3a12") if fin else Color("3c2612"), 0.95 * a), 1.5, Color(Color("ffd770") if fin else Color("8a6630"), a), 10); var p := Vector2(27, y + h / 2); c.dot(p, 15, Color(Color("9fe08a") if dn else Color("c9972b"), a)); c.dot(p, 13, Color(Color("2c4a18") if dn else Color("4a3218"), a)); c.tx(Kit.B9, no, p.x, p.y, 13, Color(Color("ffe9a8"), a), 0)
	c.tx(Kit.B7, t, 50, y + 14, c.fpx(Kit.B7, t, 14, W - 62), Color(Color("f3e2bf"), a)); for i in N.size(): c.tx(Kit.B7, N[i], 50, y + 30 + i * 13, 11, Color(Color("c9a46a"), a), -1)
	return y + h + 6
func _body(c: Kit) -> float:
	var y := 2.0; var W := c.size.x; if W < 60: return 0.0
	if kind == "sup": return _sup(c)
	if tab == "top":
		y = _line(c, 20, "Топ 10 жагсаалт нэвтрэлт орсны дараа гарна."); y = _line(c, y + 6, "Жагсаалтад орохын тулд бүртгүүлнэ үү.", 12, Color("ffd770"))
		y = _line(c, y + 6, "Алхам бүр: бүлгийн дугаар ×10 оноо, босс ×3. Од: 1 од ×0.5, 2 од ×1, 3 од ×2 (түвшин бүр 1 удаа).", 11)
	elif tab == "rw":
		y = _line(c, y, "Бүлэг бүрийг анх дуусгахад:")
		for ci in 30:
			var ex := []; if HR.has(ci): ex.append("Баатар: " + HR[ci])
			if ci in [15, 19, 24]: ex.append("Баатар сонгох")
			if ci < 13 or ci in [17, 21, 25]: ex.append("Сахиус")
			if ci == 29: ex.append_array(["Их Хааны аян хүрээ", "500 Алт", "5★ сахиус", "Баатар сонгох"])
			var n := CP.ns(ci); var J := CP.cleared(ci) >= n; var L := ["%s зоос · %d Алт · %s оноо" % [GS.N(1000 * (ci + 1)), 3 + ci, GS.N((n - 1) * CP.base_pt(ci, 0) + CP.base_pt(ci, n - 1))]]; if ex: L.append(" · ".join(PackedStringArray(ex)))
			y = _item(c, y, "✓" if J else str(ci + 1), CP.D.C[ci].n, L, J, ci == 29)
	else:
		y = _item(c, y, "1", "Алхам бүрийг анх ялахад: бүлгийн дугаар × 10", ["1-р бүлэг 10 · 15-р бүлэг 150 · 30-р бүлэг 300"]); y = _item(c, y, "2", "Босс (сүүлийн тулаан): ×3", ["30-р бүлгийн босс 900 оноо"]); y = _item(c, y, "3", "Од: 1 од ×0.5 · 2 од ×1 · 3 од ×2", ["Ялах · 3+ баатар амьд · бүх баатар амьд"]); y = _line(c, y + 4, "Хамгийн их оноотой 10 тоглогч Топ 10-д гарна.")
	return y
func _sup(c: Kit) -> float:
	var W := c.size.x; var e := CP.energy(); var y := 2.0; var alt: float = GS.res.get("alt", 0.0); var r := Rect2(1, y, W - 2, 104); c.tile(r, 1.5, Color("8a6630")); c.tx(Kit.B9, "⚡ Тэнхээ %d/%d" % [e, CP.STM], 14, y + 18, 16, Color("ffe9b0")); c.tx(Kit.B7, "Түүхэн аян бүр %d тэнхээ зарцуулна. %s" % [CP.COST, "Дүүрэн" if e >= CP.STM else "%d сек-д +1" % ceili(90 - fposmod(GS.now() - CP.stt, 90))], 14, y + 38, 12, Color("dccaa6"))
	var wt := ceili((CP.free_at - GS.now()) / 60) if CP.free_at > GS.now() else 0; c.btn(Rect2(12, y + 52, W / 2 - 18, 42), "+25 үнэгүй" if wt == 0 else "%dц %dм" % [wt / 60, wt % 60], _free, 0, 16, "", wt > 0); c.btn(Rect2(W / 2 + 6, y + 52, W / 2 - 18, 42), "+50 · 20 Алт", _buy, 0, 16, "", alt < 20); y += 112
	c.tile(Rect2(1, y, W - 2, 34), 1.5, Color("8a6630")); var x := 14 + c.ich("i_alt", 14, y + 17, 20) + 6; c.tx(Kit.B9, GS.N(alt) + " Алт", x, y + 17, 15, Kit.GLD); c.tx(Kit.B9, GS.f(GS.res.gold), W - 14, y + 17, 14, Kit.CRM, 1); c.ich("i_gold", W - 20 - c.tw(Kit.B9, GS.f(GS.res.gold), 14) - c.iw("i_gold", 18), y + 17, 18); y += 42
	for i in 3: var p: Array = [[10, 2000], [30, 7500], [100, 30000]][i]; c.tile(Rect2(1, y, W - 2, 54), 1.5, Color("8a6630")); var ix := 16 + c.ich("i_gold", 16, y + 27, 34) + 12; c.tx(Kit.B9, GS.f(p[1]) + " зоос", ix, y + 19, 15, Color("ffe9b0")); c.tx(Kit.B7, "Зоосны уут", ix, y + 37, 12, Color("dccaa6")); c.btn(Rect2(W - 112, y + 7, 100, 40), "%d Алт" % p[0], _coin.bind(p), 0, 15, "", alt < p[0]); y += 60
	return y + 4
func _free() -> void: CP.free_at = GS.now() + 4 * 3600; CP.fill(25, CP.STM + 25); host.say("+25 тэнхээ"); clipk.queue_redraw(); host.pg.pressed()
func _buy() -> void: GS.res.alt -= 20; GS.ver += 1; CP.fill(50, 9999); host.say("+50 тэнхээ"); clipk.queue_redraw(); host.pg.pressed()
func _coin(p: Array) -> void: GS.res.alt -= p[0]; GS.res.gold += p[1]; GS.ver += 1; host.say("+%s зоос" % GS.f(p[1])); clipk.queue_redraw()
# ---- fingers
var kt: Kit; var hn := -1; var a0 := Vector2.ZERO; var mv := false; var lp := Vector2.ZERO
func touch(p: Vector2, dn: bool) -> void:
	if dn:
		a0 = p; lp = p; mv = false; kt = null
		for k: Kit in ([clipk, self] if kind in ["rank", "sup"] else [self]):
			var q: Vector2 = p - box_.position - clipk.position if k == clipk else p
			if k == clipk and not Rect2(box_.position, box_.size).has_point(p): continue
			var i := k.at(q); if i >= 0: kt = k; hn = i; k.down = i; k.queue_redraw(); break
		return
	if kt == null: return
	var k := kt; kt = null; k.down = -1; k.queue_redraw(); if not mv and hn < k.hits.size() and k.hits[hn][1].is_valid(): k.hits[hn][1].call()
func drag(p: Vector2) -> void:
	if a0.distance_to(p) > 9: mv = true
	if mv and Rect2(box_.position, box_.size).has_point(a0): off = clampf(off - (p.y - lp.y), 0, maxf(0, clipk.h - box_.size.y)); clipk.position = Vector2(0, -off)
	lp = p
