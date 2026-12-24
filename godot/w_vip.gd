extends HPage
# VIP: the king's ladder, the seven days, the ranks, and the VIP shop.
var rv := -1  # rank shown on the last tab
func has(k: String) -> bool: return k in ["vip", "vshop", "vipinfo"]
func title(k: String) -> String: return "VIP" if k == "vip" else "VIP дэлгүүр"
func bg(_k: String) -> String: return "khan"
func enter(_k: String) -> void: rv = -1
func header(c: Kit, k: String, r: Rect2) -> void:
	if k == "vip": tabs(c, k, r, ["Багц", "Шагнал", "7 хоног", "Зэрэг"], HU.vdots(), 88)
	alt(c, r.end.x, r.position.y + 23)
func layout(k: String, r: Rect2) -> Array:
	if k == "vipinfo": return [[Rect2(r.get_center() - Vector2(230, 150), Vector2(460, 300)), _info]]
	var a := roundf(r.size.x * 0.36); var L := Rect2(r.position, Vector2(a, r.size.y)); var R := Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y)
	if k == "vshop": return [[L, _spec], [Rect2(R.position, R.size + Vector2(0, 6)), _deals]]
	match t(k):
		0: var b := roundf(r.size.x * 0.46); return [[Rect2(r.position, Vector2(b, r.size.y)), _hero], [Rect2(r.position.x + b + 7, r.position.y, r.size.x - b - 7, r.size.y), _perk]]
		1: var d := maxf(0, (mini(HU.ps.c, 19) - 1) * 112.0); return [[Rect2(r.position, Vector2(r.size.x, 46)), _bar], [Rect2(r.position + Vector2(0, 50), Vector2(r.size.x, r.size.y - 104)), _road, true, d], [Rect2(r.position + Vector2(0, r.size.y - 50), Vector2(r.size.x, 50)), _claim]]
		2: return [[r, _week]]
	return [[L, _me], [R, _rank]]
# ---- the package
func _hero(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); var p := Rect2(9, 9, S.x - 18, S.y - 18); cut(c, "u_vhero", p, 1.0, 0.5); c.im("u_g_vipb", Rect2(24, 22, 118, 62)); c.tx(Kit.TI, "Хааны", 30, 112, 32, Color("ffd770")); c.tx(Kit.TI, "шагнал", 30, 146, 32, Color("ffd770"))
	c.tx(Kit.B8, "20 хоног", 32, 180, 17, Color.WHITE); money(c, Rect2(24, S.y - 78, S.x * 0.52, 54), "passvip", 20, "VIP авах"); return 0
func _perk(c: Kit) -> float:
	var S := c.size; var H := S.y - 92; c.panel(Rect2(0, 0, S.x, H)); var h := (H - 28) / 4; var y := 14.0
	for q in [["u_pf_kh", "Хүрээ, гэрэлтсэн нэр, чатын хавтан", "20 хоног"], ["u_g_chest", "20 шатны шагнал", "630 Алт"], ["u_em_rel", "4★ сахиус", "Авмагц 1 ширхэг"], ["u_em_sw", "Тулаан ×3 хурд", "Улирал дуустал"]]:
		c.fit(q[0], Rect2(18, y + 3, 50, h - 6)); c.tx(Kit.B8, q[1], 80, y + h / 2 - 10, c.fpx(Kit.B8, q[1], 16, S.x - 100), Kit.GLD); c.tx(Kit.B7, q[2], 80, y + h / 2 + 11, 14, Color.WHITE); y += h
		if q[0] != "u_em_sw": c.flat(Rect2(18, y - 0.5, S.x - 36, 1), Color("c99a4a44"))
	var r := Rect2(0, H + 6, S.x, 86); c.panel(r); c.fit("u_x_shop_crown", Rect2(18, r.position.y + 16, 54, 54)); c.tx(Kit.TI, "Хааны тэтгэмж", 82, r.position.y + 27, 18, Kit.GLD); c.row([[Kit.B8, "30 хоног, өдөрт", 13.5, Kit.CRM], ["i_alt", 18], [Kit.B9, "25", 15, Color.WHITE]], 82, r.position.y + 48, 5, -1); c.tx(Kit.B7, "Үйлдвэрлэл +10%", 82, r.position.y + 66, 13, Kit.GRN); money(c, Rect2(S.x - 134, r.position.y + 20, 118, 46), "month", 17); return 0
# ---- the ladder
func _bar(c: Kit) -> float:
	var S := c.size; var n := HU.reached(); c.box(Rect2(0, 0, S.x, 44), Color("1c0f08e6"), 1.5, Color("c99a4a"), 10); c.tx(Kit.TI, "%d-р шат" % mini(20, n + 1), 18, 22, 19, Kit.GLD); var q := Rect2(122, 14, S.x - 290, 16); c.bar(q, fmod(HU.ps.p, 50) / 50.0 if n < 20 else 1.0)
	c.tx(Kit.B9, "%d / 50 оноо" % (int(HU.ps.p) % 50) if n < 20 else "Дууссан", q.get_center().x, 22, 12, Color.WHITE, 0); c.row([["u_em_time", 20], [Kit.B8, "11 өдөр", 15, Color.WHITE]], S.x - 16, 22, 5, 1); return 0
func _road(c: Kit) -> float:
	var S := c.size; var W := 106.0; var h := (S.y - 44) / 2; var n := HU.reached(); var P := HU.ps
	c.flat(Rect2(0, h + 20, 20 * 112, 4), Color("8a6630"))
	for i in 20:
		var x := i * 112.0; var ok := i < n
		for j in 2:
			var got: bool = i < (P.c if j == 0 else P.vc); var can: bool = ok and not got and (j == 0 or P.vip); var r := Rect2(x, j * (h + 44), W, h); c.ring(r, 3 if can else 1.5, Color("ffd770") if can else Color("6f8fd0") if j == 0 else Color("d9a441"), 10, [Color("0d1836e6"), Color("4a0f0ae6")][j])
			var L := HU.dict(HU.D.pass[["f", "k"][j]][i]); if HU.D.pass[["f", "k"][j]][i].get("frame", "") == "kh": L.append(["frame", 1])
			var m := Color(1, 1, 1, 0.35) if got else Color.WHITE; var w2 := (W - 8) / maxi(1, mini(2, L.size())); var e := 0
			var rn := ceili(L.size() / 2.0); var rh := (h - 8) / rn
			for q in L:
				var z := Rect2(r.position + Vector2(4 + (e % 2) * w2, 4 + (e / 2) * rh), Vector2(w2 if e < L.size() - L.size() % 2 or L.size() == 1 else W - 8, rh)); var a := minf(36, rh - 20)
				c.fit("u_pf_kh" if q[0] == "frame" else HU.pic(q), Rect2(z.position.x, z.position.y + (rh - a - 17) / 2, z.size.x, a), m); c.tx(Kit.B9, "Хүрээ" if q[0] == "frame" else "%d★" % q[2] if q[0] == "rel" else HU.K(q[1]), z.get_center().x, z.position.y + (rh + a - 1) / 2 + 2, 13.5, Color(1, 1, 1, m.a), 0); e += 1
			if got: c.im("e_ok", Rect2(r.end.x - 27, r.position.y + 4, 22, 22))
			elif j == 1 and not P.vip: c.im("u_em_lock", Rect2(r.end.x - 21, r.position.y + 3, 18, 18))
			if can: c.hit(r, HU.pclaim)
			elif j == 1 and not P.vip: c.hit(r, pick("vip", 0))
		var o := Vector2(x + W / 2, h + 22); c.im("u_v_now" if i == n else "u_v_done" if ok else "u_v_lock", Rect2(o - Vector2(26, 26) if i == n else o - Vector2(20, 20), Vector2(52, 52) if i == n else Vector2(40, 40))); c.tx(Kit.B9, str(i + 1), o.x, o.y, 15, Kit.DK if i <= n else Color.WHITE, 0, i > n)
	return 20 * 112 - 6
func _claim(c: Kit) -> float:
	var S := c.size; var can := HU.pcan(); var W := (S.x - 7) / 2; c.btn(Rect2(0, 2, W, 48), "Шагнал авах" if can else "Шагнал алга", HU.pclaim, 0, 18, "", not can); money(c, Rect2(W + 7, 2, W, 48), "passvip", 18, "Хааны шат нээх"); return 0
# ---- seven days
func _week(c: Kit) -> float:
	var S := c.size; var g := 6.0; var W := (S.x - 6 * g - 60) / 7; var H := S.y - 70; var x := 0.0; c.tx(Kit.B7, "Нэг өдөр алгасвал 1-р өдрөөс эхэлнэ", S.x / 2, S.y - 58, 12.5, Kit.CRM, 0)
	for i in 7:
		var got: bool = i < HU.lg.i or (i == HU.lg.i and HU.lg.got); var now: bool = i == HU.lg.i and not HU.lg.got; var ww := W + (60 if i == 6 else 0); var r := Rect2(x, 0, ww, H); x += ww + g
		c.ring(r, 3 if now else 1.6, Color("ffe08a") if now else Color("7f8fb0") if not got else Color("6b5a40"), 14, Color("8a5a10f2") if now else Color("0d1836e6") if not got else Color("17130ee0"))
		c.tx(Kit.B9, "Өнөөдөр" if now else "%d-р өдөр" % (i + 1), r.get_center().x, 22, c.fpx(Kit.B9, "Өнөөдөр" if now else "%d-р өдөр" % (i + 1), 15, ww - 10), Color.WHITE if now else Kit.GLD, 0)
		var L := HU.dict(HU.D.log[i]); var h := minf(100, (H - 48) / L.size()); var y := 38 + (H - 48 - h * L.size()) / 2; var m := 0.4 if got else 1.0
		for q in L: c.fit(HU.pic(q), Rect2(r.position.x + 8, y + 2, ww - 16, h - 24), Color(1, 1, 1, m)); c.tx(Kit.B9, "%d★ сахиус" % q[2] if q[0] == "rel" else HU.K(q[1]), r.get_center().x, y + h - 12, 15, Color(1, 1, 1, m), 0); y += h
		if got: c.im("e_ok", Rect2(r.get_center() - Vector2(19, 19), Vector2(38, 38)))
		if now: c.hit(r, HU.lclaim)
	c.btn(Rect2(S.x * 0.25, S.y - 48, S.x * 0.5, 48), "Өнөөдөр авсан" if HU.lg.got else "%d-р өдрийн шагнал авах" % (HU.lg.i + 1), HU.lclaim, 0, 18, "", HU.lg.got); return 0
# ---- ranks
func _me(c: Kit) -> float:
	var S := c.size; var l := HU.rlv(); var H := S.y - 55; var T: Array = HU.D.rk.th; c.panel(Rect2(0, 0, S.x, H)); var z := minf(H - 116, S.x - 60); c.im("u_kz%d" % l, Rect2(S.x / 2 - z / 2, 14, z, z)); var nm := "Lv %d · %s" % [l, HU.D.rk.n[l]]; c.tx(Kit.TI, nm, S.x / 2, H - 84, c.fpx(Kit.TI, nm, 21, S.x - 40), Kit.GLD, 0)
	var q := Rect2(28, H - 64, S.x - 56, 17); var a: float = T[l]; var b: float = T[mini(10, l + 1)]; c.bar(q, (HU.rk.p - a) / maxf(1, b - a)); c.tx(Kit.B9, "%s / %s" % [GS.f(HU.rk.p), GS.f(b)] if l < 10 else "Дээд зэрэг", S.x / 2, q.get_center().y, 12.5, Color.WHITE, 0)
	c.tx(Kit.B7, "«%s» хүртэл %s оноо" % [HU.D.rk.n[l + 1], GS.f(b - HU.rk.p)] if l < 10 else "", S.x / 2, H - 28, 13, Kit.CRM, 0); c.btn(Rect2(0, S.y - 48, S.x, 46), "Оноо хэрхэн авах вэ?", func(): w.ask("vipinfo"), 1, 15); return 0
func _rank(c: Kit) -> float:
	var S := c.size; var l := HU.rlv(); if rv < 0: rv = mini(10, l + 1)
	var H := S.y - 88; c.panel(Rect2(0, 0, S.x, H)); c.im("u_kz%d" % rv, Rect2(S.x / 2 - 128, 9, 44, 44)); c.tx(Kit.TI, "Lv %d · %s" % [rv, HU.D.rk.n[rv]], S.x / 2 + 22, 31, 19, Kit.GRN if l >= rv else Kit.GLD, 0)
	for j in 2: c.btn(Rect2(18 if j == 0 else S.x - 66, 11, 48, 40), ["‹", "›"][j], w.act(func(): rv = clampi(rv + [-1, 1][j], 1, 10)), 1, 24, "", rv <= 1 if j == 0 else rv >= 10)
	var L := []; var g: Array = HU.D.rk.g[rv]
	for q in HU.D.rk.pk[rv - 1]:
		if "(Мөнгө)" in q[0]: continue
		if "(Алт)" in q[0]: L.append(["Өдрийн авдар", (str(g[0][0]) + " Алт · " if g[0][0] else "") + GS.f(g[0][1]) + " зоос"]); continue
		L.append([q[0], "%d Алт · %s зоос" % [g[1][0], GS.f(g[1][1])]] if q[0] == "Зэрэг ахих шагнал" else [q[0], q[1]])
	lift(c, L, 24, 72, S.x - 48, 15, minf(30, (H - 66) / L.size())); var W := (S.x - 7) / 2; var y := S.y - 81
	for j in 2:
		var r := Rect2(j * (W + 7), y, W, 81); c.panel(r, 18); c.fit(["u_g_chest", "u_x_shop_crown"][j], Rect2(r.position + Vector2(14, 14), Vector2(50, 53))); c.tx(Kit.B9, ["Өдрийн авдар", "VIP дэлгүүр"][j], r.position.x + 72, y + 23, c.fpx(Kit.B9, ["Өдрийн авдар", "VIP дэлгүүр"][j], 14, W - 86), Kit.GLD)
		var b := Rect2(r.position.x + 70, y + 35, W - 84, 34)
		if j == 0: c.btn(b, "Lv 1-д нээгдэнэ" if l < 1 else "Авсан" if HU.rk.got else "Авах", HU.rgift, 0, 14, "", l < 1 or HU.rk.got)
		else: c.btn(b, "Нээх", go("vshop"), 0, 14)
	return 0
func _info(c: Kit) -> float:
	var S := c.size; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Оноо хэрхэн авах вэ?", 24, 32, 21, Kit.GLD); lift(c, [["Өдөр бүр тоглох", "+10"], ["Өдрийн 5 даалгавар дуусгах", "+5"], ["Хааны тэтгэмж авах", "+100"], ["Хааны тэтгэмжтэй өдөр бүр", "+5"], ["Дэлгүүрээс Алт авах", "Дүнгээс хамаарна"]], 24, 74, S.x - 48, 15.5, 33)
	c.btn(Rect2(24, S.y - 62, (S.x - 55) / 2, 46), "Дэлгүүр", func(): w.unsheet(); w.open("buy", "vip"), 0, 16); c.btn(Rect2(31 + (S.x - 55) / 2, S.y - 62, (S.x - 55) / 2, 46), "Аяны Топ 10", func(): w.unsheet(); w.open("camptop", "vip"), 1, 16); return 0
# ---- VIP shop
func _spec(c: Kit) -> float:
	var S := c.size; var p: Dictionary = HU.D.vs.pk; var P: float = HU.D.vs.P; var l := HU.rlv(); c.panel(Rect2(Vector2.ZERO, S)); c.fit("u_g_chest", Rect2(24, 14, S.x - 48, S.y - 226)); c.tx(Kit.TI, "Тусгай багц", S.x / 2, S.y - 196, 20, Kit.GLD, 0); var L := [["alt", p.alt], ["gold", p.gold * P], ["meat", p.meat * P], ["milk", p.milk * P], ["wool", p.wool * P]]
	var W := (S.x - 48) / 3; for i in 5: c.row(chips([L[i]], 24, 15), 24 + (i % 3) * W + (W / 2 if i / 3 else 0.0), S.y - 162 + (i / 3) * 30, 4, -1)
	c.tx(Kit.B7, "Нэг удаа", S.x / 2, S.y - 96, 13, Kit.SM, 0); var off: bool = HU.vs.pk or l < p.l
	c.btn(Rect2(20, S.y - 78, S.x - 40, 56), "Авсан" if HU.vs.pk else "Lv %d хэрэгтэй" % p.l if l < p.l else GS.f(p.c), func():
		if HU.spend(p.c): HU.vs.pk = true; HU.give(L, "Тусгай багц"), 0, 19, "", off or GS.res.alt < p.c, "" if off else "i_alt"); return 0
func _deals(c: Kit) -> float:
	var S := c.size; var I: Array = HU.D.vs.it; var P: float = HU.D.vs.P; var W := (S.x - 14) / 3; var H := (S.y - 6 - 7) / 2; var l := HU.rlv()
	for i in I.size():
		var q: Dictionary = I[i]; var r := Rect2((i % 3) * (W + 7), (i / 3) * (H + 7), W, H); c.panel(r, 18); var lk: bool = l < q.l; var n: int = HU.vs.b.get(q.id, 0); var m := Color(1, 1, 1, 0.5) if lk else Color.WHITE; var cx := r.get_center().x
		c.fit("i_" + q.k, Rect2(r.position + Vector2(16, 12), Vector2(W - 32, H - 104)), m); c.tx(Kit.B9, "+" + GS.f(q.a * P), cx, r.end.y - 80, 17, Color(1, 1, 1, m.a), 0); c.tx(Kit.B7, HU.D.rk.n[q.l] if lk else "Үлдсэн %d" % (q.m - n), cx, r.end.y - 61, 12.5, Kit.SM, 0)
		c.btn(Rect2(r.position.x + 13, r.end.y - 50, W - 26, 38), "Lv %d" % q.l if lk else "Маргааш" if n >= q.m else GS.f(q.c), w.act(func():
			if HU.spend(q.c): HU.vs.b[q.id] = n + 1; HU.give([[q.k, q.a * P]]); GS.say("+%s %s" % [GS.f(q.a * P), HU.NM[q.k]])), 0, 16, "", lk or n >= q.m or GS.res.alt < q.c, "u_em_lock" if lk else "" if n >= q.m else "i_alt")
	return 0
