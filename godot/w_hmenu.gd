extends HPage
# «Цэс» in groups and the windows only it opens: the season, laws, the clan's council, energy and coins, letters, the day's opponents,
# music, inviting a friend, and the season of the village picture.
const G := [["Тулалдаан", [["camp", "Түүхэн аян", 3], ["tour", "Тэмцээн", 4], ["naadam", "Наадам", 5], ["wmap", "Дэлхий", 6]]],
	["Хөгжил", [["res", "Судалгаа", 7], ["dain", "Дайн", 8], ["quests", "Даалгавар", 9], ["orders", "Захиалга", 10], ["zasag", "Их Засаг", 11], ["hural", "Хуралдай", 12]]],
	["Хөрөнгө", [["bag", "Цүнх", 13], ["agh", "Агуулах", 14], ["buy", "Дэлгүүр", 15], ["sup", "Нөөц нэмэх", 16], ["patrol", "Өдрийн бэлэг", 17]]],
	["Бусад", [["ntb", "Нууц товчоо", 18], ["mail", "Шуудан", 19], ["invite", "Найзаа урь", 20], ["music", "Хөгжим", 21], ["prof", "Хөрөг", 22], ["cloud", "Cloud", 23], ["pwr", "Хүч", 24], ["vip", "Хааны зэрэг", 25], ["help", "Тусламж", 26], ["guide", "Заавар", 27]]]]
const TN := {menu = "Цэс", season = "Улирал", zasag = "Их Засаг", hural = "Клан хуралдай", sup = "Нөөц нэмэх", mail = "Шуудан", tour = "Тэмцээн"}
var ml := 0
func has(k: String) -> bool: return TN.has(k) or k in ["music", "invite", "sealock"]
func small(k: String) -> bool: return not TN.has(k)
func title(k: String) -> String: return TN[k]
func bg(k: String) -> String: return {season = "u_seas", tour = "field", zasag = "quest", hural = "quest", menu = "build"}.get(k, "steppe")
func live(k: String) -> bool: return k in ["sup", "hural"]
func enter(k: String) -> void:
	HC.open(); HQ.open(); if not CP.here(): Assets.more()
	if k == "mail": ml = 0; BN.read(0)
	if k == "tour": BN.tnew()
	if k == "hural" and HC.my >= 0 and HC.hr.is_empty(): HC.hr.v = {i = 1, t = GS.now(), y = 1, n = 0, me = -1}  # a sample vote
func header(c: Kit, k: String, r: Rect2) -> void:
	var y := r.position.y + 23
	match k:
		"zasag": var s := "%d / %d" % [BN.used(), BN.budget()]; var x := r.end.x - 6 - c.tw(Kit.B9, s, 19); c.tx(Kit.B9, s, r.end.x - 6, y, 19, Y8, 1); c.tx(Kit.B8, "Хуулийн оноо", x - 8, y, 14, Kit.CRM, 1)
		"sup": alt(c, r.end.x, y)
		"mail": if BN.unread(): c.btn(Rect2(r.end.x - 164, y - 20, 160, 40), "Бүгдийг уншсан", w.act(BN.read), 1, 14)
		"tour": c.tx(Kit.B9, "Үнэгүй %d / 5" % maxi(0, 5 - BN.tu.n), r.end.x - 4, y, 17, Kit.GLD, 1)
		"season": c.row([["u_em_time", 18], [Kit.B8, BN.days(BN.sleft()) + " үлдсэн", 15, Kit.CRM]], r.end.x - 6, y, 6, 1)
func layout(k: String, r: Rect2) -> Array:
	var two := func(q: float, a: Callable, b: Callable) -> Array: var W := roundf(r.size.x * q); return [[Rect2(r.position, Vector2(W, r.size.y)), a], [Rect2(r.position.x + W + 7, r.position.y, r.size.x - W - 7, r.size.y + 6), b]]
	match k:
		"menu": return [[Rect2(r.position, r.size + Vector2(0, 6)), _menu]]
		"season": return two.call(0.3, _sme, _sea)
		"zasag": return [[Rect2(r.position, r.size + Vector2(0, 6)), _laws]]
		"hural": return two.call(0.46, _vote, _decs)
		"sup": return two.call(0.42, _energy, _coins)
		"mail": return two.call(0.4, _list, _letter)
		"tour": return two.call(0.32, _tme, _foes)
	var H: float = {music = 206, invite = 262, sealock = 232}[k]; var W := 430.0; return [[Rect2(r.get_center() - Vector2(W, H) / 2, Vector2(W, H)), {music = _music, invite = _invite, sealock = _sealock}[k]]]

# ---- the menu
func go(k: String) -> Callable:
	if k == "wmap": return func() -> void: w.shut(); WG.map(w.main)
	if k == "cloud": return func() -> void: w.say("Нэвтрэлт, хадгалалт сүүлд нэмэгдэнэ")
	return super(k)
func badges() -> Dictionary:
	var q := HQ.dots(); var n := 0; for x in q: n += x
	return {quests = n, mail = BN.unread(), patrol = 1 if HU.pleft() <= 0 else 0, vip = 1 if HU.rlv() >= 1 and not HU.rk.got else 0, sup = 1 if BN.efree() <= 0 and CP.energy() < CP.STM else 0}
func _menu(c: Kit) -> float:
	var S := c.size; var B := badges(); var n := 6 if S.x >= 820 else 5 if S.x >= 700 else 4; var W := (S.x - 6.0 * (n - 1)) / n; var H := W * 0.5; var y := _band(c, Rect2(0, 0, S.x, 64)) + 10
	for g in G:
		c.tx(Kit.TI, g[0], 8, y + 11, 18, Kit.GLD); var x0 := c.tw(Kit.TI, g[0], 18) + 20; c.flat(Rect2(x0, y + 11, S.x - x0, 1), Color("c99a4a66")); y += 26
		var L: Array = g[1]
		for i in L.size():
			var q: Array = L[i]; var r := Rect2((i % n) * (W + 6), y + (i / n) * (H + 5), W, H); var dn := c.hit(r, go(q[0])); var z := r.grow(-W * 0.012) if dn else r; var wheel: bool = q[2] == 17
			var p := Rect2(z.position + Vector2(0, z.size.y * 0.18), Vector2(z.size.x, z.size.x * 0.319)) if wheel else z; c.im("u_mn%d" % q[2], p, Color(1.15, 1.15, 1.15) if dn else Color.WHITE)
			var cx := p.position.x + p.size.x * (0.655 if wheel else 0.5); var cy := p.position.y + p.size.y * (0.5 if wheel else 0.7); c.tx(Kit.TI, q[1], cx, cy, c.fpx(Kit.TI, q[1], 17, p.size.x * (0.44 if wheel else 0.53)), Color("fff3d6"), 0)
			if B.get(q[0], 0): badge(c, Vector2(z.end.x - W * 0.13, z.position.y + 14), B[q[0]] if B[q[0]] > 1 else true)
		y += ceili(L.size() / float(n)) * (H + 5) + 8
	return y
func _band(c: Kit, r: Rect2) -> float:  # the season in one line
	var k := HU.rank3(CP.er); cut(c, "u_pbn_s1", r.grow(-3), 0.5, 0.3, Color(0.7, 0.62, 0.6)); c.nine("h_frm", r, 50.4, 14, false); var y := r.get_center().y; c.hit(r, go("season"))
	c.fit("u_rk%d" % k.i, Rect2(r.position + Vector2(12, 5), Vector2(54, r.size.y - 10))); c.tx(Kit.TI, "%d-р улирал" % BN.sno(), 76, y - 10, 18, Kit.GLD); var x := 76 + c.tx(Kit.B8, k.n, 76, y + 13, 13.5, Color(k.c)) + 10; stars(c, k, x, y + 13, 14)
	c.row([["u_em_time", 17], [Kit.B8, BN.days(BN.sleft()), 14, Color.WHITE]], r.end.x - 18, y - 10, 5, 1); var j := BN.jready()
	if j: c.row([["u_em_gift", 19], [Kit.B8, "Шагнал авах", 14, Kit.GRN]], r.end.x - 18, y + 13, 5, 1)
	else: c.tx(Kit.B7, "Аялал %d / %d" % [CP.sn, BN.jnext()], r.end.x - 18, y + 13, 13.5, Kit.CRM, 1)
	return r.end.y
func stars(c: Kit, k: Dictionary, x: float, y: float, h: float) -> void:
	if k.i == 6: c.row([["u_em_star", h], [Kit.B9, str((CP.er - 2100) / 40), h, Color.WHITE]], x, y, 4, -1); return
	for i in 5: c.fit("u_em_star", Rect2(x + i * (h + 2), y - h / 2, h, h), Color.WHITE if i < k.st else Color(0.25, 0.22, 0.2, 0.8))

# ---- the season
func _sme(c: Kit) -> float:
	var S := c.size; var k := HU.rank3(CP.er); c.panel(Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Тэмүжиний мандал", S.x / 2, 27, c.fpx(Kit.TI, "Тэмүжиний мандал", 20, S.x - 34), Kit.GLD, 0); c.fit("u_rk%d" % k.i, Rect2(20, 42, S.x - 40, S.y - 190)); var y := S.y - 134
	c.tx(Kit.TI, k.n, S.x / 2, y, c.fpx(Kit.TI, k.n, 21, S.x - 30), Color(k.c), 0); stars(c, k, S.x / 2 - (47 if k.i < 6 else 20), y + 24, 17); c.tx(Kit.B8, "%s Эло · %d тулаан" % [GS.f(CP.er), CP.sn], S.x / 2, y + 49, 14, Kit.CRM, 0); c.btn(Rect2(18, S.y - 62, S.x - 36, 46), "3v3 тулалдах", go("arena"), 0, 17); return 0
func _sea(c: Kit) -> float:
	var W := c.size.x; var y := 0.0; c.tx(Kit.TI, "Улирлын аялал", 8, 12, 18, Kit.GLD); c.tx(Kit.B7, "3v3 тулаан бүр тоологдоно", W - 8, 12, 13, Kit.SM, 1); y = 27
	var H := W * 0.262; c.im("u_jr", Rect2(0, y, W, W * 0.334)); H = W * 0.334
	var X := [0.13, 0.315, 0.508, 0.703, 0.899]; var Y := [0.57, 0.47, 0.485, 0.43, 0.465]; var z := H * 0.52
	for i in 5:
		var j: Array = BN.JR[i]; var got := BN.jgot.has(j[0]); var ok: bool = CP.sn >= j[0] and not got; var r := Rect2(W * X[i] - z / 2, y + H * Y[i] - z / 2, z, z); c.im("u_jc%d" % (2 if got else 1 if ok else 0), r)
		var s := str(j[0]); c.box(Rect2(r.get_center().x - 17, r.end.y - 7, 34, 18), Color("1c0f08"), 1.2, Color("c99a4a"), 8); c.tx(Kit.B9, s, r.get_center().x, r.end.y + 2, 12.5, Kit.GLD, 0); if ok: c.hit(r.grow(8), w.act(BN.jtake.bind(j)))
	y += H + 6; var q := (W - 24) / 5
	for i in 5:
		var j: Array = BN.JR[i]; var got := BN.jgot.has(j[0]); var ok: bool = CP.sn >= j[0] and not got; var r := Rect2(i * (q + 6), y, q, 74); c.tile(r, 1.8 if ok else 1.0, Color("ffd24a") if ok else Color("c99a4a77")); var L: Array = (([["hs", 1]] if j[0] == 20 else []) + j[1])
		for n in L.size():
			var e: Array = L[n]; var cy := r.position.y + (22 if L.size() == 1 else 13 + n * 21)
			if e[0] == "hs": c.row([["u_hp_sorkhan", 21], [Kit.B8, "Сорхон шар", minf(12, q / 9), Color.WHITE]], r.get_center().x, cy, 3)
			else: c.row([["i_" + e[0], 19], [Kit.B9, HU.K(e[1]), 14, Color.WHITE]], r.get_center().x, cy, 4)
		if ok: c.btn(Rect2(r.position.x + 5, r.end.y - 30, q - 10, 27), "Авах", w.act(BN.jtake.bind(j)), 0, 13)
		else: c.tx(Kit.B8, "✓ Авсан" if got else "%d / %d" % [mini(CP.sn, j[0]), j[0]], r.get_center().x, r.end.y - 14, 12.5, Kit.GRN if got else Kit.SM, 0)
	y += 86; c.tx(Kit.TI, "Онцгой шагнал", 8, y + 10, 18, Kit.GLD); c.tx(Kit.B7, "Зөвхөн энэ улиралд", W - 8, y + 10, 13, Kit.SM, 1); y += 26
	var P := [["u_pf_s1", "Мандал хүрээ", 3], ["u_pbn_s1", "Профайлын баннер", 4], ["u_pbg_s1t", "Арын зураг", 5], ["u_pf_s1k", "Их Хааны хүрээ", 6]]; var hq := (W - 18) / 4; var me: int = HU.rank3(maxi(CP.er, BN.best)).i  # the best rank of this season counts
	for i in 4:
		var p: Array = P[i]; var r := Rect2(i * (hq + 6), y, hq, 128); c.tile(r, 1.6 if me >= p[2] else 1.0, Color("8fe36a") if me >= p[2] else Color("c99a4a77")); c.fit(p[0], Rect2(r.position + Vector2(8, 8), Vector2(hq - 16, 66))); c.tx(Kit.B8, p[1], r.get_center().x, r.position.y + 87, c.fpx(Kit.B8, p[1], 13, hq - 10), Color.WHITE, 0)
		c.row([["u_rk%d" % p[2], 22], [Kit.B7, HU.D.rkt[p[2]][0], c.fpx(Kit.B7, HU.D.rkt[p[2]][0], 12, hq - 38), Color(HU.D.rkt[p[2]][3])]], r.get_center().x, r.position.y + 110, 4)
	y += 140; c.tx(Kit.TI, "Цол ба улирлын шагнал", 8, y + 10, 18, Kit.GLD); y += 26
	for i in 7:
		var t: Array = HU.D.rkt[i]; var r := Rect2(0, y, W, 42); c.tile(r, 1.8 if i == me else 1.0, Color("ffd24a") if i == me else Color("c99a4a55")); c.fit("u_rk%d" % i, Rect2(8, y + 4, 36, 34)); c.tx(Kit.B8, t[0], 54, y + 21, 15, Color(t[3])); c.tx(Kit.B7, "%s+ Эло" % GS.f(t[1]), W * 0.44, y + 21, 13, Kit.SM)
		c.row([["i_gold", 19], [Kit.B9, HU.K(BN.SREW[i][0]), 14.5, Color.WHITE], ["i_alt", 19], [Kit.B9, str(BN.SREW[i][1]), 14.5, Color.WHITE]], W - 12, y + 21, 5, 1); y += 47
	return y

# ---- laws
func _laws(c: Kit) -> float:
	var S := c.size; var W := (S.x - 7) / 2; var H := 78.0; var i := 0; var b := BN.budget(); var u := BN.used()
	for l in HU.D.law:
		var r := Rect2((i % 2) * (W + 7), (i / 2) * (H + 6), W, H); var on := BN.law.has(l.id); var can: bool = on or u + int(l.c) <= b; c.tile(r, 2.0 if on else 1.0, Color("ffd24a") if on else Color("c99a4a88"), 10); if on: c.box(r.grow(-2), Color("c9972b30"), 0, Color.WHITE, 9)
		var x := r.position.x + 14; var X := W - 150; c.tx(Kit.B8, l.n, x, r.position.y + (19 if l.has("bad") else 25), c.fpx(Kit.B8, l.n, 15, X), Color.WHITE); c.tx(Kit.B8, l.d, x, r.position.y + (40 if l.has("bad") else 51), c.fpx(Kit.B8, l.d, 14, X), Kit.GRN)
		if l.has("bad"): c.tx(Kit.B8, l.bad, x, r.position.y + 60, c.fpx(Kit.B8, l.bad, 13.5, X), Kit.RED)
		c.btn(Rect2(r.end.x - 122, r.position.y + 26, 112, 44), "Цуцлах" if on else "Батлах", w.act(BN.toggle.bind(l)), 1 if on else 0, 15.5, "", not can); c.tx(Kit.B8, "%d оноо" % int(l.c), r.end.x - 66, r.position.y + 15, 12.5, Y8, 0); i += 1
	return ceili(i / 2.0) * (H + 6)

# ---- the clan's council
func _vote(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); HC.council(); var x := 20.0; var W := S.x - 40; var h: Dictionary = HC.hr
	if HC.my < 0: c.para(Kit.TI, "Кланд нэгдсэний дараа санал өгнө", x, S.y / 2 - 60, 20, W, Kit.GLD, 0); c.btn(Rect2(S.x / 2 - 80, S.y / 2 + 6, 160, 46), "Клан", go("guild"), 0, 17); return 0
	if h.has("v"):
		var v: Dictionary = h.v; var d: Dictionary = HU.D.dec[v.i]; var T := maxf(1, v.y + v.n); c.tx(Kit.B8, "Санал хураалт", x, 26, 14, Y8); c.row([["u_em_time", 16], [Kit.B8, BN.dhm(v.t + 86400 - GS.now()), 13, Kit.CRM]], S.x - x, 26, 5, 1); c.tx(Kit.TI, d.n, x, 56, c.fpx(Kit.TI, d.n, 21, W), Color.WHITE); c.para(Kit.B8, d.d, x, 74, 15, W, Kit.GRN)
		c.box(Rect2(x, 126, W, 18), Color("8a2f20"), 1.5, Color("c99a4a"), 8); if v.y: c.box(Rect2(x + 1.5, 127.5, (W - 3) * v.y / T, 15), Color("5aa83e"), 0, Color.WHITE, 7)
		c.tx(Kit.B9, "Дэмжсэн %d" % v.y, x, 160, 14, Kit.GRN); c.tx(Kit.B9, "Эсрэг %d" % v.n, S.x - x, 160, 14, Kit.RED, 1); var y := S.y - 68
		if int(v.get("me", -1)) >= 0: c.tx(Kit.B8, "Та дэмжсэн" if v.me else "Та эсрэг санал өгсөн", S.x / 2, y + 22, 16, Kit.CRM, 0)
		else: c.btn(Rect2(x, y, W / 2 - 4, 48), "Дэмжих", w.act(HC.vote.bind(true)), 0, 17); c.btn(Rect2(S.x / 2 + 4, y, W / 2 - 4, 48), "Эсрэг", w.act(HC.vote.bind(false)), 1, 17)
	elif h.has("a") and h.u > GS.now():
		var d: Dictionary = HU.D.dec[h.a]; c.tx(Kit.B8, "Хүчинтэй зарлиг", S.x / 2, 34, 15, Kit.GRN, 0); c.fit("u_em_scr", Rect2(S.x / 2 - 40, 52, 80, 80)); c.tx(Kit.TI, d.n, S.x / 2, 156, c.fpx(Kit.TI, d.n, 21, W), Color.WHITE, 0); c.para(Kit.B8, d.d, x, 174, 15.5, W, Kit.GRN, 0); c.row([["u_em_time", 18], [Kit.B8, BN.dhm(h.u - GS.now()) + " үлдсэн", 15, Kit.CRM]], S.x / 2, S.y - 34, 6)
	else: c.fit("u_em_vote" if GS.D.at.has("u_em_vote") else "u_em_hall", Rect2(S.x / 2 - 50, 40, 100, 100)); c.para(Kit.TI, "Одоо санал хураалт алга", x, 156, 20, W, Kit.GLD, 0); c.para(Kit.B7, "Зарлиг батлагдвал бүх гишүүд 7 хоног бонус авна" if HC.rank(-1) >= 4 else "Зарлигийг кланы удирдагч санал болгоно", x, 190, 14.5, W, Kit.CRM, 0)
	return 0
func _decs(c: Kit) -> float:
	var W := c.size.x; var y := 0.0; var busy: bool = HC.my < 0 or HC.hr.has("v") or (HC.hr.has("a") and HC.hr.u > GS.now()); var lead: bool = HC.my >= 0 and HC.rank(-1) >= 4; var i := 0
	for d in HU.D.dec:
		var r := Rect2(0, y, W, 58); c.tile(r, 1.0, Color("c99a4a88"), 10); var X := W - (150 if lead else 24); c.tx(Kit.B8, d.n, 12, y + 19, c.fpx(Kit.B8, d.n, 15, X), Color.WHITE); c.tx(Kit.B8, d.d, 12, y + 41, c.fpx(Kit.B8, d.d, 13.5, X), Kit.GRN)
		if lead: c.btn(Rect2(W - 130, y + 8, 120, 42), "Санал болгох", w.act(HC.propose.bind(i)), 0, 14, "", busy)
		y += 64; i += 1
	return y

# ---- energy and coins
func _energy(c: Kit) -> float:
	var S := c.size; var e := CP.energy(); c.panel(Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Тэнхээ", S.x / 2, 30, 22, Kit.GLD, 0); c.fit("u_em_en", Rect2(S.x / 2 - 34, 48, 68, 68)); c.tx(Kit.B9, "%d / %d" % [e, CP.STM], S.x / 2, 138, 26, Color.WHITE, 0); c.bar(Rect2(34, 158, S.x - 68, 13), minf(1, e / CP.STM), Color("6fd04a"))
	var s := "%d тулаанд хүрнэ" % int(e / CP.COST) + ("" if e >= CP.STM else " · %d сек-д +1" % ceili(90 - fposmod(GS.now() - CP.stt, 90))); c.tx(Kit.B7, s, S.x / 2, 190, c.fpx(Kit.B7, s, 14, S.x - 40), Kit.CRM, 0)
	var f := BN.efree(); c.btn(Rect2(20, S.y - 118, S.x - 40, 46), "+25 үнэгүй" if f <= 0 else BN.dhm(f), w.act(BN.ego), 0, 18, "", f > 0); c.btn(Rect2(20, S.y - 66, S.x - 40, 48), "+50", w.act(BN.ebuy), 1, 18, "20", GS.res.alt < 20, "", "i_alt"); return 0
func _coins(c: Kit) -> float:
	var S := c.size; var L: Array = HU.D.sup; var H := (S.y - 6 - 16) / 3
	for i in 3:
		var p: Dictionary = L[i]; var r := Rect2(0, i * (H + 8), S.x, H); c.tile(r, 1.3, Color("c99a4a"), 11); c.fit("u_sup%d" % i, Rect2(14, r.position.y + 8, S.x * 0.32, H - 16)); c.tx(Kit.B9, GS.f(p.g), S.x * 0.4, r.get_center().y - 10, 25, Color.WHITE); c.tx(Kit.B7, "зоос", S.x * 0.4, r.get_center().y + 17, 14, Kit.CRM)
		c.btn(Rect2(S.x - 150, r.get_center().y - 26, 136, 52), GS.f(p.a), w.act(BN.coins.bind(p)), 0, 19, "", GS.res.alt < p.a, "i_alt")
	return 0

# ---- letters
func _list(c: Kit) -> float:
	var W := c.size.x; var y := 0.0; var i := 0
	for m in HU.D.mail:
		var r := Rect2(0, y, W, 56); var on := i == ml; var j := i; c.tile(r, 2.0 if on else 1.0, Color("ffd24a") if on else Color("c99a4a77"), 10); c.fit("u_e_mail2" if not BN.red.has(i) else "u_em_mail", Rect2(10, y + 10, 36, 36)); c.tx(Kit.B8, m[0], 56, y + 28, c.fpx(Kit.B8, m[0], 15, W - 86), Color.WHITE if not BN.red.has(i) or on else Kit.SM)
		if not BN.red.has(i): dot(c, Vector2(W - 16, y + 28))
		c.hit(r, func() -> void: ml = j; BN.read(j); w.redraw()); y += 62; i += 1
	return y
func _letter(c: Kit) -> float:
	var S := c.size; var m: Array = HU.D.mail[ml]; dark(c, S.y - 6); c.tx(Kit.TI, m[0], 22, 32, c.fpx(Kit.TI, m[0], 22, S.x - 44), Kit.GLD); c.flat(Rect2(22, 52, S.x - 44, 1), Color("c99a4a88")); return c.para(Kit.B7, m[1], 22, 66, 16, S.x - 44, Kit.CRM, -1, 1.5) + 16

# ---- the day's three opponents
func _tme(c: Kit) -> float:
	var S := c.size; var a := BN.trank(); var i := BN.ARR.find(a); var nx: float = BN.ARR[mini(5, i + 1)][1]; c.panel(Rect2(Vector2.ZERO, S)); c.fit("u_em_cup", Rect2(S.x / 2 - 38, 20, 76, 76)); c.tx(Kit.TI, a[0], S.x / 2, 116, c.fpx(Kit.TI, a[0], 22, S.x - 30), Kit.GLD, 0)
	c.tx(Kit.B9, "%d оноо" % BN.tu.r, S.x / 2, 143, 17, Color.WHITE, 0); c.bar(Rect2(30, 160, S.x - 60, 10), 1.0 if i == 5 else (BN.tu.r - a[1]) / maxf(1, nx - a[1])); c.tx(Kit.B7, "Ялалт %d · Ялагдал %d" % [BN.tu.w, BN.tu.l], S.x / 2, 188, 13.5, Kit.SM, 0)
	c.btn(Rect2(18, S.y - 114, S.x - 36, 45), "3v3 арена", go("arena"), 1, 16); c.btn(Rect2(18, S.y - 63, S.x - 36, 45), "Усан флот", go("fleet"), 1, 16); return 0
func _foes(c: Kit) -> float:
	var S := c.size; if not (WG.here() and CP.here() and Assets.pack("fx")): c.tx(Kit.B7, "Зураг ачаалж байна", S.x / 2, S.y / 2, 16, Kit.CRM, 0); w.get_tree().create_timer(0.5).timeout.connect(w.redraw); return 0
	var L := BN.tfoes(); var H := (S.y - 6 - 16) / 3; var me := WG.power()
	for i in 3:
		var o: Dictionary = L[i]; var r := Rect2(0, i * (H + 8), S.x, H); c.tile(r, 1.2, Color("c99a4a"), 10); var y := r.position.y; var t := c.pick("camp/c%d" % (int(o.c) + 1)); var p := Rect2(8, y + 8, (H - 16) * 0.9, H - 16)
		if t: c.tex(t, p, Color.WHITE, Rect2(0, 20, 280, 311)); c.ring(p, 1.4, Color("c99a4a"), 5)
		var x := p.end.x + 14; var X := S.x - x - 158; c.tx(Kit.TI, o.n, x, y + 22, c.fpx(Kit.TI, o.n, 19, X), Kit.GLD); c.ich("b_att", x, y + 48, 19); c.tx(Kit.B9, GS.f(o.p), x + 25, y + 49, 16, Kit.GRN if o.p < me * 0.95 else Kit.ORG if o.p < me * 1.2 else Kit.RED)
		c.row([[Kit.B9, "+%d оноо" % o.pts, 13.5, Kit.GRN], ["i_gold", 17], [Kit.B8, GS.N(o.g), 13.5, Kit.CRM]], x, y + 74, 5, -1); c.btn(Rect2(S.x - 146, r.get_center().y - 25, 134, 50), "Тулалдах", func() -> void: CP.tour(w.main, o), 0, 18, "" if BN.tu.n < 5 else "5 Алт")
	return 0

# ---- small sheets
func _music(c: Kit) -> float:
	var S := c.size; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Хөгжим", 24, 32, 22, Kit.GLD); var v := MU.vol; c.fit("u_em_mus", Rect2(24, 70, 40, 40)); c.bar(Rect2(130, 82, S.x - 268, 16), v if MU.on else 0.0); c.tx(Kit.B9, "%d%%" % roundi(v * 100), S.x / 2, 118, 15, Kit.CRM, 0)
	c.btn(Rect2(76, 66, 48, 48), "−", w.act(func(): MU.set_vol(MU.vol - 0.05)), 1, 22, "", v <= 0.0); c.btn(Rect2(S.x - 130, 66, 48, 48), "+", w.act(func(): MU.set_vol(MU.vol + 0.05)), 1, 22, "", v >= 1.0); c.btn(Rect2(24, S.y - 62, S.x - 48, 46), "Унтраах" if MU.on else "Асаах", w.act(func(): MU.set_on(not MU.on)), 1 if MU.on else 0, 17); return 0
func _invite(c: Kit) -> float:
	var S := c.size; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Найзаа урь", 24, 32, 22, Kit.GLD); c.para(Kit.B7, "Найз чинь бүртгүүлээд 5-р түвшинд хүрвэл хоёулаа бэлэг авна. Хамгийн ихдээ 20 найз.", 24, 54, 14.5, S.x - 48, Kit.CRM)
	for i in 2:
		var r := Rect2(24 + i * (S.x / 2 - 20), 106, S.x / 2 - 28, 82); c.tile(r, 1.4, Color("c99a4a"), 10); c.tx(Kit.B8, ["Чамд", "Найзад"][i], r.get_center().x, 124, 14, Kit.SM, 0); c.row([["i_alt", 25], [Kit.B9, "50", 19, Color.WHITE], ["i_wood", 25], [Kit.B9, "5K", 19, Color.WHITE]] if i == 0 else [["i_alt", 25], [Kit.B9, "20", 19, Color.WHITE]], r.get_center().x, 157, 6)
	c.btn(Rect2(24, S.y - 62, S.x - 48, 46), "Холбоос илгээх", func(): w.say("Нэвтрэлт орсны дараа ажиллана"), 0, 17); return 0
func _sealock(c: Kit) -> float:
	var S := c.size; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Тосгоны улирал", 24, 32, 22, Kit.GLD); c.tx(Kit.B7, "Зөвхөн харагдах байдал солигдоно", 24, 59, 14, Kit.CRM); var N := ["Хавар", "Зун", "Намар", "Өвөл"]; var W := (S.x - 48 - 18) / 4; var F := Clk.force_season
	for i in 4: c.btn(Rect2(24 + i * (W + 6), 82, W, 60), N[i], w.act(func(): Clk.force_season = i), 0 if F == i else 1, 16)
	c.btn(Rect2(24, S.y - 68, S.x - 48, 50), "Автомат", w.act(func(): Clk.force_season = -1), 0 if F < 0 else 1, 17); return 0
