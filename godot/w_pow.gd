extends HPage
# «Миний хүч» (bal/pwh.js): what the power is made of and the best next step. Numbers come from the rules, nothing is typed in here.
func has(k: String) -> bool: return k in ["pwr", "nocl"]
func title(_k: String) -> String: return "Миний хүч"
func bg(_k: String) -> String: return "army"
func enter(_k: String) -> void: HS.open(); CP.here()
func layout(k: String, r: Rect2) -> Array:
	if k == "nocl": return [[Rect2(r.get_center() - Vector2(330, 151), Vector2(660, 302)), _nocl]]
	var a := roundf(r.size.x * 0.46); return [[Rect2(r.position, Vector2(a, r.size.y + 6)), _left], [Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y + 6), _right]]
func tip(q: Array) -> Array:  # [what to do, why, button, where]
	var ids := HS.ids.filter(func(h): return HS.has(h)); var n: int = WG.seats()
	if ids.is_empty(): return ["Баатар дууд", "Баатар бол аян, 3v3-ын хүч", "Дуудах", go("summon")]
	for h in q + ids: if HS.can_star(h): return ["%s-д од нэм" % HS.H[h].n, "Хэлтэрхий хүрсэн байна", "Од нэмэх", hero(h)]
	if q.size() < n and ids.size() < n: return ["Шинэ баатар нэм", "Багт %d / %d баатар байна" % [ids.size(), n], "Дуудах", go("summon")]
	var lo: Array = q.duplicate(); lo.sort_custom(func(a, b): return HS.lv(a) < HS.lv(b)); if lo and HS.lv(lo[0]) < 30: return ["%s-г Lv %d болго" % [HS.H[lo[0]].n, HS.lv(lo[0]) + 1], "Багийн хамгийн бага түвшинтэй баатар (Lv %d)" % HS.lv(lo[0]), "Баатар", hero(lo[0])]
	var t := WG.army(); var cap := WG.acap(); if t < cap * 0.9: return ["Цэргээ нөхөж бэлд", "%s / %s цэрэгтэй байна" % [GS.f(t), GS.f(cap)], "Сургах", go("trn:hureo")]
	for h in q: if ["sw", "bw", "sd"].any(func(k): return HS.wl(h, k) < 10): return ["%s-ийн зэвсгийг ахиул" % HS.H[h].n, "Зэвсэг баатрын цохилт, амийг нэмнэ", "Баатар", hero(h)]
	if GS.tpts("m") + GS.tpts("e") + GS.tpts("c") < 700: return ["Судалгаа хий", "Судалгаа цэргийг хүчтэй болгоно", "Судалгаа", go("res")]
	if GS.lv("hureo") < 25: return ["Цэргийн хуаранг ахиул", "Илүү олон цэрэг багтана", "Ахиулах", go("bld:hureo")]
	return []
func hero(h: String) -> Callable: return func() -> void: w.find("hero").id = h; w.open("hero", "pwr")
func line(c: Kit, y: float, a: String, b: String, col := Color.WHITE) -> void: var W := c.size.x; c.tx(Kit.B7, a, 20, y, c.fpx(Kit.B7, a, 15, W - 130), Kit.CRM); c.tx(Kit.B9, b, W - 20, y, 15.5, col, 1); c.flat(Rect2(20, y + 13, W - 40, 1), Color("c99a4a2e"))
func pc(v: float) -> String: return "+%d%%" % roundi(v * 100)
func _left(c: Kit) -> float:
	var W := c.size.x; var q := WG.squad(); var hp := 0.0; for h in q: hp += HS.power(h)
	var tr := 0.0; for x in WG.K: tr += WG.tpow(x)
	var tot := WG.power(); var k := hp / maxf(1, hp + tr); c.panel(Rect2(0, 0, W, 158)); c.tx(Kit.B8, "Нийт хүч", W / 2, 25, 15, Kit.CRM, 0); c.tx(Kit.B9, GS.f(tot), W / 2, 58, 40, Color("ffd35a"), 0)
	c.box(Rect2(20, 86, W - 40, 15), Color("0a0503"), 1.5, Color("c99a4a"), 7); if k > 0: c.box(Rect2(21.5, 87.5, (W - 43) * k, 12), Color("e5aa42"), 0, Color.WHITE, 6)
	if k < 1: c.box(Rect2(21.5 + (W - 43) * k, 87.5, (W - 43) * (1 - k), 12), Color("5a9ad8"), 0, Color.WHITE, 6)
	for i in 2: var x := 22.0 if i == 0 else W - 22; c.tx(Kit.B8, "%s %d%%" % [["Баатрууд", "Цэрэг"][i], roundi(100 * (k if i == 0 else 1 - k))], x, 115, 14, Color("ffd977") if i == 0 else Color("a5d3ff"), -1 if i == 0 else 1); c.tx(Kit.B9, GS.f([hp, tr][i]), x, 135, 18, Color.WHITE, -1 if i == 0 else 1)
	var y := 164.0; var w3 := (W - 12) / 3; var tm := CP.tri(); var tp := 0.0; for h in tm: tp += HS.power0(h)
	for i in 3:
		var r := Rect2(i * (w3 + 6), y, w3, 82); c.panel(r, 14); var m := r.get_center().x; c.tx(Kit.TI, ["Дэлхийн дайн", "Түүхэн аян", "3 vs 3"][i], m, y + 21, c.fpx(Kit.TI, "Дэлхийн дайн", 14.5, w3 - 22), Kit.GLD, 0); c.tx(Kit.B9, [GS.f(tot), GS.f(CP.pow_(CP.best())), GS.f(tp) if tm else "—"][i], m, y + 42, 18, Color.WHITE, 0); var s: String = ["баатар + цэрэг", "5 баатар", "3 баатар"][i]; c.tx(Kit.B7, s, m, y + 62, c.fpx(Kit.B7, s, 12, w3 - 16), Kit.SM, 0)
	y += 88; var T := tip(q)
	if T: c.panel(Rect2(0, y, W, 84)); c.tx(Kit.B8, "Дараагийн алхам", 20, y + 20, 13, Kit.ORG); c.tx(Kit.TI, T[0], 20, y + 41, c.fpx(Kit.TI, T[0], 18, W - 156), Kit.GLD); c.tx(Kit.B7, T[1], 20, y + 62, c.fpx(Kit.B7, T[1], 13, W - 156), Kit.CRM); c.btn(Rect2(W - 128, y + 21, 112, 42), T[2], T[3], 0, 15.5); y += 90
	var R := [["Нийт хүч", tot]] + WG.fame(); var sm := 0.0; for x in R: sm += x[1]
	c.panel(Rect2(0, y, W, 50 + 27 * (R.size() + 1))); c.tx(Kit.TI, "Топ жагсаалтын хүч", 20, y + 24, 18, Kit.GLD); y += 50
	for x in R: line(c, y, x[0], GS.f(x[1])); y += 27
	line(c, y, "Нийлбэр", GS.f(sm), Kit.GRN); return y + 27
func _right(c: Kit) -> float:
	var W := c.size.x; var q := WG.squad(); var H := 46 + q.size() * 56 + 8.0; c.panel(Rect2(0, 0, W, H)); c.tx(Kit.TI, "Баатрууд %d / %d" % [q.size(), WG.seats()], 20, 25, 18, Kit.GLD); c.btn(Rect2(W - 126, 7, 110, 34), "Бүгд", go("hero"), 1, 14); var y := 44.0
	for h in q:
		c.hit(Rect2(10, y, W - 20, 54), hero(h)); c.im("hd_" + h, Rect2(24, y + 3, 48, 48)); c.im("gr%d" % HS.H[h].s, Rect2(12, y - 3, 28, 28)); c.tx(Kit.B9, HS.H[h].n, 84, y + 17, 16, Color.WHITE); c.tx(Kit.B7, "Lv %d" % HS.lv(h), 84, y + 38, 13.5, Kit.CRM)
		for s in 6: c.im("st1", Rect2(128 + s * 15, y + 31, 14, 14), Color.WHITE if s < HS.star(h) else Color(0.25, 0.2, 0.16, 0.8))
		c.tx(Kit.B9, GS.f(HS.power(h)), W - 22, y + 27, 18, Y8, 1); y += 56; c.flat(Rect2(20, y - 2, W - 40, 1), Color("c99a4a44"))
	y = H + 6; var n := WG.army(); var cap := WG.acap(); var T := WG.kinds(); H = 70 + T.size() * 48 + 6.0; c.panel(Rect2(0, y, W, H)); c.tx(Kit.TI, "Цэрэг %s / %s" % [GS.f(n), GS.f(cap)], 20, y + 25, 18, Kit.GLD); c.btn(Rect2(W - 126, y + 7, 110, 34), "Сургах", go("trn:hureo"), 1, 14); c.bar(Rect2(20, y + 49, W - 40, 12), minf(1, n / maxf(1, cap))); y += 68
	for x in T: c.fit(x[3], Rect2(18, y + 2, 48, 42), Color(1, 1, 1, 1.0 if x[1] >= 1 else 0.5)); c.tx(Kit.B9, x[0], 80, y + 15, 16, Color.WHITE); c.tx(Kit.B7, "%s цэрэг" % GS.f(x[1]), 80, y + 34, 13, Kit.CRM); c.tx(Kit.B9, GS.f(x[2]), W - 22, y + 24, 18, Y8, 1); y += 48
	y += 12; var B := WG.bonus(); H = 50 + 27 * (B.L.size() + 1) + (24 if B.s > B.mx + 0.005 else 0); c.panel(Rect2(0, y, W, H)); c.tx(Kit.TI, "Цэргийн нэмэгдэл", 20, y + 24, 18, Kit.GLD); y += 50
	for x in B.L: line(c, y, x[0], pc(x[1])); y += 27
	line(c, y, "Бодит нэмэгдэл", pc(B.r), Kit.GRN); y += 27
	if B.s > B.mx + 0.005: c.tx(Kit.B7, "Нийлбэр %s, дээд хязгаар %s" % [pc(B.s), pc(B.mx)], 20, y - 2, 13, Kit.SM); y += 24
	return y

# ---- no clan yet: told every time the world map is opened (p32/wmwarn.js)
func _nocl(c: Kit) -> float:
	var S := c.size; soft(c); c.fit("u_gt_fr", Rect2(24, 40, 170, 130)); c.para(Kit.TI, "Та кланд нэгдээгүй байна", 24, 180, 22, 170, Kit.GLD, 0, 1.15); var y := 16.0; var x := 214.0; var W := S.x - x - 18; var R := [["u_e_war", "Дээрэмд өртөж болзошгүй", "Өдөрт 5 хүртэл удаа дээрэмдүүлж, нөөцийн 25% хүртэлхийг алдаж болно"], ["u_x_shield", "Кланд нэгдвэл", "Хамгаалалт +5%, клан дайн, долоо хоногийн шагнал"], ["u_em_ger", "Клангүй бол", "«Нутгийн айл» болж, чөлөөт газарт амьдарна"]]
	for q in R: c.tile(Rect2(x, y, W, 66)); c.fit(q[0], Rect2(x + 10, y + 13, 40, 40)); c.tx(Kit.B8, q[1], x + 62, y + 17, 15, Kit.GLD); c.para(Kit.B7, q[2], x + 62, y + 27, 12.5, W - 74, Kit.CRM, -1, 1.2); y += 73
	c.btn(Rect2(x, S.y - 62, W / 2 - 4, 48), "Клан сонгох", func(): WG.warned = false; w.open("guild"), 0, 16); c.btn(Rect2(x + W / 2 + 4, S.y - 62, W / 2 - 4, 48), "Ойлголоо", func(): w.unsheet(); WG.map(w.main), 1, 16); return 0
