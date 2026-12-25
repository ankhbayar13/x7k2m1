extends HPage
# Gift centre: new player's 7 days, every day, level gifts, and doors to the other gifts.
const N := ["7 хоног", "Нэвтрэх", "Түвшин", "Даалгавар", "Хүрд", "Найз", "VIP"]; const I := ["u_gt_d7", "u_gt_cal", "u_gt_lv", "u_gt_dq", "u_gt_wh", "u_gt_fr", "u_gt_vip"]
var rot := 0.0; var busy := false; var lab := ""
func has(k: String) -> bool: return k in ["gift", "pickhero", "patrol"]
func enter(k: String) -> void: if k == "patrol": tab.gift = 4; w.key = "gift"
func title(_k: String) -> String: return "Бэлэг"
func bg(_k: String) -> String: return "treasure"
func dots() -> Array:
	var g := HU.gf; var l := 0; for q in HU.D.gift.lv: if EC.pl >= q[0] and not g.lv.has(int(q[0])): l += 1
	return [1 if g.d7t and g.d7 < 7 else 0, 1 if g.calt else 0, l, 0, 1 if HU.pleft() <= 0 else 0, 0, 0]
func header(c: Kit, _k: String, r: Rect2) -> void:
	alt(c, r.end.x, r.position.y + 23); var s: String = ["7 дахь өдөр A баатар сонгож авна", "Энэ сард %d / 28 өдөр нэвтэрсэн" % HU.gf.cal, "Таны түвшин: Lv %d" % EC.pl, "", "", "", ""][t("gift")]; c.tx(Kit.B8, s, r.position.x + 14, r.position.y + 23, c.fpx(Kit.B8, s, 16, r.size.x - 120), Kit.CRM)
func layout(k: String, r: Rect2) -> Array:
	if k == "pickhero": return [[Rect2(r.get_center() - Vector2(260, 145), Vector2(520, 290)), _pick]]
	var a := 162.0; return [[Rect2(r.position, Vector2(a, r.size.y)), func(c): rail(c, "gift", N, dots(), 0, I); return 0], [Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y + 6), [_d7, _cal, _lv, _dq, _wh, _fr, _vip][t("gift")]]]
func box(c: Kit, r: Rect2, s: String, L: Array, st: int, cb: Callable, no: String) -> void:  # st: 0 taken 1 now 2 later
	c.panel(r, 18); if st == 1: c.ring(r.grow(-1), 3, Color("ffe08a"), 9)
	c.tx(Kit.TI, s, r.get_center().x, r.position.y + 21, c.fpx(Kit.TI, s, 16, r.size.x - 24), Kit.GLD, 0); items(c, L, Rect2(r.position.x + 11, r.position.y + 35, r.size.x - 22, r.size.y - 82), 5, 74, 13, r.size.y > 150, st == 0)
	var b := Rect2(r.position.x + 13, r.end.y - 43, r.size.x - 26, 32)
	if st == 0: c.row([["e_ok", 20], [Kit.B8, "Авсан", 14, Kit.GRN]], b.get_center().x, b.get_center().y, 6)
	elif st == 1: c.btn(b, "Авах", cb, 0, 15)
	else: c.tx(Kit.B8, no, b.get_center().x, b.get_center().y, 13.5, Kit.SM, 0)
func _d7(c: Kit) -> float:
	var S := c.size; var g := HU.gf; var W := (S.x - 21) / 4; var H := (S.y - 6 - 7) / 2; var x := 0.0; var y := 0.0
	for i in 7:
		var ww := W if i < 6 else W; if i == 4: x = 0.0; y = H + 7
		if y > 0: ww = (S.x - 14) / 3
		box(c, Rect2(x, y, ww, H), "%d-р өдөр" % (i + 1), HU.gl(HU.D.gift.d7[i]), 0 if i < g.d7 else 1 if i == g.d7 and g.d7t else 2, d7, "Маргааш" if i == g.d7 else "Түгжээтэй"); x += ww + 7
	return 0
func d7() -> void:
	var g := HU.gf; if not g.d7t or g.d7 >= 7: return
	var i: int = g.d7; g.d7 += 1; g.d7t = false; var L := HU.gl(HU.D.gift.d7[i])
	if L[0][0] == "hero": HU.give(L.slice(1)); w.ask("pickhero")
	else: HU.give(L, "%d-р өдрийн бэлэг" % (i + 1), "Маргааш дахин ороорой")
func _pick(c: Kit) -> float:
	var S := c.size; soft(c); c.tx(Kit.TI, "A баатраа сонго", S.x / 2, 34, 23, Kit.GLD, 0); c.tx(Kit.B7, "Байгаа баатар бол хэлтэрхий болно", S.x / 2, 60, 13.5, Kit.CRM, 0); var W := (S.x - 64) / 3; var H: Array = HU.D.hero.filter(func(h): return h[2] == 3 and not h[3]).slice(0, 3)
	for i in 3: var r := Rect2(24 + i * (W + 8), 78, W, S.y - 98); c.panel(r, 18); c.hit(r, func(): HS.give(H[i][0]); GS.say(H[i][1] + " баатар авлаа"); w.unsheet(); w.redraw()); c.fit("u_hp_" + H[i][0], Rect2(r.position + Vector2(16, 14), Vector2(W - 32, r.size.y - 60))); c.tx(Kit.B9, H[i][1], r.get_center().x, r.end.y - 27, c.fpx(Kit.B9, H[i][1], 16, W - 20), Color.WHITE, 0)
	return 0
func calr(d: int) -> Array:
	var o := {7: [["a", 30], ["r", 1, 1]], 14: [["a", 50], ["it", 1, "b8"]], 21: [["a", 60], ["r", 2, 1]], 28: [["a", 100], ["r", 1, 2]]}; return HU.gl(o[d] if o.has(d) else [[["g", 2000]], [["w", 1500]], [["a", 5]], [["m", 1500]], [["it", 1, "b1"]], [["g", 3000]]][d % 7 - 1])
func _cal(c: Kit) -> float:
	var S := c.size; var g := HU.gf; var gp := 5.0; var W := (S.x - 6 * gp) / 7; var H := (S.y - 6 - 3 * gp - 48) / 4
	for i in 28:
		var r := Rect2((i % 7) * (W + gp), (i / 7) * (H + gp), W, H); var got: bool = i < g.cal; var now: bool = i == g.cal and g.calt; var big := i % 7 == 6; var L := calr(i + 1)
		c.ring(r, 3 if now else 1.5, Color("ffe08a") if now or big else Color("c99a4a88"), 9, Color("6b4413f0") if now else Color("4a0f0aee") if big else Color("1c0f08ee")); c.tx(Kit.B8, str(i + 1), r.position.x + 8, r.position.y + 13, 12.5, Kit.GLD); var m := Color(1, 1, 1, 0.35 if got else 1.0); var n := L.size(); var ww := (W - 12) / n
		for j in n: spic(c, L[j], Rect2(r.position.x + (22 if n == 1 else 6) + j * ww, r.position.y + (7 if n == 1 else 17), ww - (18 if n == 1 else 0), H - (30 if n == 1 else 40)), m); c.tx(Kit.B9, "%d★" % L[j][2] if L[j][0] == "rel" else "×1" if L[j][0] == "it" else HU.K(L[j][1]), r.position.x + 6 + (j + 0.5) * ww, r.end.y - 13, 13, Color(1, 1, 1, m.a), 0)
		if got: c.im("e_ok", Rect2(r.get_center() - Vector2(13, 13), Vector2(26, 26)))
		if now: c.hit(r, cal)
	c.btn(Rect2(S.x / 2 - 170, S.y - 50, 340, 46), "Өнөөдрийн бэлгээ авах" if g.calt else "Энэ сарын бэлгээ бүгдийг авсан" if g.cal >= 28 else "Авсан. Маргааш ороорой", cal, 0 if g.calt else 1, 17, "", not g.calt); return 0
func cal() -> void: var g := HU.gf; if g.calt and g.cal < 28: g.calt = false; g.cal += 1; HU.give(calr(g.cal), "Нэвтрэлтийн бэлэг", "%d-р өдөр" % g.cal); w.redraw()
func _lv(c: Kit) -> float:
	var S := c.size; var W := (S.x - 14) / 3; var H := (S.y - 6 - 7) / 2; var i := 0
	for q in HU.D.gift.lv:
		var l := int(q[0]); var L := HU.gl(q[1]); var got: bool = HU.gf.lv.has(l)
		box(c, Rect2((i % 3) * (W + 7), (i / 3) * (H + 7), W, H), "Түвшин %d" % l, L, 0 if got else 1 if EC.pl >= l else 2, func():
			if not HU.gf.lv.has(l): HU.gf.lv[l] = 1; HU.give(L, "Түвшний шагнал", "Lv %d" % l), "Lv %d хүр" % l); i += 1
	return 3 * (H + 7) - 1
func card(c: Kit, p: String, a: String, b: String, L: Array, s: String, cb: Callable) -> float:
	var S := c.size; var H := S.y - 6; c.panel(Rect2(0, 0, S.x, H)); c.fit(p, Rect2(24, 24, S.x * 0.36, H - 48)); var x := S.x * 0.36 + 44; var W := S.x - x - 26; var y := H * 0.17; c.tx(Kit.TI, a, x, y, c.fpx(Kit.TI, a, 25, W), Kit.GLD); y = c.para(Kit.B7, b, x, y + 22, 15, W, Kit.CRM)
	if L.size(): items(c, L, Rect2(x, y + 10, W, 84), 7, 88)
	c.btn(Rect2(x, H - 76, W, 52), s, cb, 0, 19); return 0
func _dq(c: Kit) -> float: return card(c, "u_em_scr", "Өдрийн даалгавар", "Өдөр бүр 5 даалгавар биелүүлээд хайрцаг ав", [["gold", 300], ["alt", 5], ["rel", 1, 3]], "Нээх", func(): w.open("quests", "gift"))
func _wh(c: Kit) -> float:  # the wheel turns right here
	var S := c.size; var H := S.y - 6; var D := H - 34; c.panel(Rect2(0, 0, S.x, H)); var o := Vector2(26 + D / 2, H / 2 + 8); var x := D + 50; var W := S.x - x - 20
	while c.get_child_count() < 9: c.add_child(Kit.new())
	var k: Kit = c.get_child(0); k.visible = true; k.z_index = 0; k.dens = c.dens; k.size = Vector2(D, D); k.pivot_offset = k.size / 2; k.position = o - k.size / 2; k.rotation = rot; k.paint = func(q): q.im("u_pt_wheel", Rect2(0, 0, D, D)); return 0
	for i in 8: _lab(c.get_child(i + 1), o, D, i, c.dens)
	var p: Kit = null
	if c.get_child_count() < 10: c.add_child(Kit.new())
	p = c.get_child(9); p.visible = true; p.dens = c.dens; p.size = Vector2(40, 60); p.position = Vector2(o.x - 20, o.y - D / 2 - 20); p.paint = func(q): q.fit("u_pt_ptr", Rect2(0, 0, 40, 56)); return 0
	for n in c.get_children(): n.queue_redraw()
	var lf := HU.pleft(); var done := lf > 0; c.tx(Kit.TI, "Өдрийн хүрд", x, 32, 22, Kit.GLD); var y := 60.0; var R := HU.WL.duplicate(); R.sort_custom(func(a, b): return a[0] > b[0])
	var step := minf(24, (H - 60 - 96 - (22 if HU.pt.last else 0)) / 8)
	for q in R:
		c.fit(HU.pic(q[1]), Rect2(x, y - 10, 20, 20)); var nm: String = "Баатар дуудах" if q[1][0] == "fsum" else "%s %s" % [GS.f(q[1][1]), HU.nm(q[1])]; c.tx(Kit.B7, nm, x + 28, y, c.fpx(Kit.B7, nm, 13.5, W - 66), Kit.CRM); c.tx(Kit.B9, "%d%%" % q[0], x + W, y, 13.5, Color.WHITE, 1); y += step
	if HU.pt.last and not busy: c.row([[Kit.B7, "Сүүлд:", 13, Kit.SM]] + chips(HU.pt.last, 18, 13.5), x, y + 4, 5, -1)
	var s := "Амжилт хүсье!" if busy else "Дараагийнх: %s" % HU.T2(lf) if done else "24 цагт 1 удаа үнэгүй"; c.tx(Kit.B7, s, x + W / 2, H - 74, 13.5, Kit.CRM, 0)
	c.btn(Rect2(x, H - 62, W, 48), "Эргэж байна" if busy else "Эргүүлсэн" if done else "Эргүүлэх", spin, 0, 18, "", busy or done); return 0
func _lab(k: Kit, o: Vector2, D: float, i: int, dens: float) -> void:
	k.visible = true; k.dens = dens; k.size = Vector2(64, D); k.pivot_offset = k.size / 2; k.position = o - k.size / 2; k.rotation = rot + i * PI / 4; var q: Array = HU.WL[i][1]
	k.paint = func(z): z.fit(HU.pic(q), Rect2(18, D * 0.095, 28, 28)); z.tx(Kit.B9, GS.f(q[1]), 32, D * 0.095 + 38, 14, Color.WHITE, 0); return 0
func turn(v: float) -> void:
	rot = v; if w.key != "gift" or t("gift") != 4 or w.panes.size() < 2: return
	var c: Kit = w.panes[1].k; if c.get_child_count() < 9: return
	c.get_child(0).rotation = v; for i in 8: c.get_child(i + 1).rotation = v + i * PI / 4
func spin() -> void:
	if busy or HU.pleft() > 0: return
	var i := HU.spin(); busy = true; rot = fposmod(rot, TAU); var tw: Tween = w.create_tween(); tw.tween_method(turn, rot, TAU * 6 - deg_to_rad(45 * i + randf_range(-12, 12)), 4.2).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	tw.tween_interval(0.2); tw.tween_callback(func(): busy = false; HU.won(i); w.redraw()); w.redraw()
func _fr(c: Kit) -> float:
	var S := c.size; var H := (S.y - 13) / 2; var i := 0
	for q in [["u_em_cloud", "Бүртгүүлэх", "Имэйл эсвэл Google-ээр", [["alt", 100]], "Бүртгүүлэх", func(): w.open("cloud", "gift")], ["u_em_fr", "Найзаа урь", "Найз бүрт. Найз чинь 5-р түвшинд хүрнэ", [["alt", 50], ["wood", 5000]], "Урих", func(): w.open("invite", "gift")]]:
		var r := Rect2(0, i * (H + 7), S.x, H); c.panel(r); c.fit(q[0], Rect2(r.position + Vector2(20, 22), Vector2(110, H - 44))); c.tx(Kit.TI, q[1], 146, r.position.y + 38, 22, Kit.GLD); c.tx(Kit.B7, q[2], 146, r.position.y + 64, c.fpx(Kit.B7, q[2], 14, S.x - 166), Kit.CRM); c.row(chips(q[3], 28, 18), 146, r.position.y + 100, 6, -1); c.btn(Rect2(S.x - 184, r.end.y - 66, 164, 48), q[4], q[5], 0, 17); i += 1
	return 0
func _vip(c: Kit) -> float:
	var S := c.size; var H := S.y - 6; c.panel(Rect2(0, 0, S.x, H)); cut(c, "u_vhero", Rect2(9, 9, S.x - 18, H - 18), 1.0, 0.5); c.im("u_g_vipb", Rect2(26, 22, 130, 68)); var y := 114.0
	for q in [["u_pf_kh", "Хааны хүрээ", "20 хоног"], ["u_g_plate", "VIP нэрийн хавтан", "20 хоног"], ["u_em_rel", "4★ сахиус", "Шууд 1 ширхэг"], ["i_alt", "Хааны шагналын шат", "630 Алт, 4 сахиус"]]: c.fit(q[0], Rect2(26, y - 16, 38, 32)); c.tx(Kit.B9, q[1], 74, y - 8, 15.5, Kit.GLD); c.tx(Kit.B7, q[2], 74, y + 10, 13, Color.WHITE); y += 39
	money(c, Rect2(24, H - 66, 210, 48), "passvip", 18, "VIP авах"); c.btn(Rect2(242, H - 66, 130, 48), "Нээх", go("vip"), 1, 17); return 0
