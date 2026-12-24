extends HPage
# Shop: packs, gold, goods, heroes. And "new player": the starter pack and the first gift. Real-money buttons: HPage.money.
var sub := 0; var og := 0; const G := ["Хямдрал", "Багц", "Хурдасгагч", "Хамгаалалт", "Нөөц"]
func has(k: String) -> bool: return k in ["buy", "new"]
func title(k: String) -> String: return "Дэлгүүр" if k == "buy" else "Шинэ тоглогч"
func bg(k: String) -> String: return "trade" if k == "buy" else "treasure"
func live(k: String) -> bool: return k == "new" or k == "buy" and t(k) == 0 and HU.x.free > GS.now()
func parts() -> Array: return [0] if w.key == "new" else []
func left() -> String: var s := int(maxf(0, HU.x.og - GS.now())); return "%d өдөр %02d:%02d:%02d" % [s / 86400, s / 3600 % 24, s / 60 % 60, s % 60]
func header(c: Kit, k: String, r: Rect2) -> void:
	if k == "buy": tabs(c, k, r, ["Багц", "Алт", "Бараа", "Баатар"], [HU.x.free <= GS.now(), false, false, HS.fsum > 0], 88)
	else: tabs(c, k, r, ["Анхны бэлэг", "Эхлэлийн багц"], [], 200)
	alt(c, r.end.x, r.position.y + 23)
func layout(k: String, r: Rect2) -> Array:
	var R := func(a: float, extra := 6.0) -> Rect2: return Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y + extra)
	if k == "new": var b := roundf(r.size.x * 0.5); return [[Rect2(r.position, Vector2(b, r.size.y)), _ogl if t(k) == 0 else _stl], [R.call(b, 0.0), _ogr if t(k) == 0 else _str]]
	match t(k):
		0: var a := roundf(r.size.x * 0.42); return [[Rect2(r.position, Vector2(a, r.size.y)), _ban], [R.call(a), _packs]]
		1: return [[Rect2(r.position, r.size), _gold]]
		2: return [[Rect2(r.position, Vector2(150, r.size.y)), _subs], [R.call(150.0), [_sale, _kits, _speed, _guard, _res][sub]]]
	var a := roundf(r.size.x * 0.3); return [[Rect2(r.position, Vector2(a, r.size.y)), _call], [R.call(a, 0.0), _legs]]
# ---- packs
func _ban(c: Kit) -> float:
	var S := c.size; var H := (S.y - 7) / 2
	for i in 2:
		var r := Rect2(0, i * (H + 7), S.x, H); c.panel(r); cut(c, ["u_vhero", "u_war"][i], r.grow(-9), 1.0, 0.4)
		if i: c.fit("ha_khasar", Rect2(S.x - 150, r.position.y + 9, 150, H - 18), Color.WHITE, true)
		c.tx(Kit.TI, ["Эхлэлийн багц", "Анхны бэлэг"][i], 24, r.position.y + 34, 22, Color("ffd770")); var L: Array = [[["i_alt", 22], [Kit.B9, "500", 16, Color.WHITE], ["i_gold", 22], [Kit.B9, "10K", 16, Color.WHITE]], [["u_g_gr4", 26], [Kit.B9, "баатар", 16, Color.WHITE], ["i_alt", 22], [Kit.B9, "450", 16, Color.WHITE]]][i]
		c.row(L, 24, r.position.y + 63, 5, -1); c.btn(Rect2(22, r.end.y - 56, 130, 42), "Үзэх", at("new", 1 - i), 0, 17); c.hit(Rect2(160, r.position.y, S.x - 160, H), at("new", 1 - i))
	return 0
func line(c: Kit, y: float, H: float, p: String, a: String, L: Array, f: Callable) -> void:  # one offer; f draws its button
	var S := c.size; var r := Rect2(0, y, S.x, H); c.panel(r, 18); c.fit(p, Rect2(16, y + 12, 60, H - 24)); c.tx(Kit.TI, a, 88, y + H / 2 - 13, c.fpx(Kit.TI, a, 18, S.x - 222), Kit.GLD); c.row(L, 88, y + H / 2 + 13, 5, -1); f.call(Rect2(S.x - 128, y + H / 2 - 23, 112, 46))
func _packs(c: Kit) -> float:
	var H := 74.0; var y := 0.0; var s := Color.WHITE; var X := HU.x; var fr: bool = X.free <= GS.now()
	line(c, y, H, "u_g_vipt", "VIP · Хааны шагнал", [[Kit.B7, "20 шат, хүрээ, гэрэлтсэн нэр", 13, Kit.CRM]], func(r): c.btn(r, "Үзэх", at("vip", 0), 0, 16)); y += H + 6
	line(c, y, H, "u_x_shop_crown", "Хааны тэтгэмж", [[Kit.B7, "30 хоног, өдөрт", 13, Kit.CRM], ["i_alt", 18], [Kit.B9, "25", 14, s]], func(r): money(c, r, "month", 16)); y += H + 6
	line(c, y, H, "u_x_shop_pig", "Алтан хадгаламж", [["i_alt", 18], [Kit.B9, "500", 14, s], [Kit.B7, "· %d / 30 өдөр" % X.pig, 13, Kit.CRM]], func(r): money(c, r, "pig", 16) if X.pig >= 30 else c.btn(r, "%d / 30" % X.pig, Callable(), 1, 16, "", true)); y += H + 6
	line(c, y, H, "u_x_shop_free", "Үнэгүй сав", [[Kit.B7, "%d цаг тутам" % HU.D.shop.freeh, 13, Kit.CRM]], func(r): c.btn(r, "Авах" if fr else GS.T(X.free - GS.now()), box_free, 0, 16, "", not fr)); y += H + 6
	for q in HU.D.shop.lvp:
		var L := [["gold", q.g], ["sh", q.sh]]; for i in q.it: L.append(["it", q.it[i], i])
		var got: bool = X.sold.has("lv%d" % q.lv); line(c, y, H, "u_em_gift", "Lv %d багц" % q.lv, chips(L, 20, 13), func(r): c.btn(r, "Авсан" if got else GS.f(q.p), func():
			if HU.spend(q.p): X.sold["lv%d" % q.lv] = 1; HU.give(L, "Lv %d багц" % q.lv), 0, 16, "", got or not HU.bal(q.p), "" if got else "i_alt")); y += H + 6
	return y
func box_free() -> void:
	if HU.x.free > GS.now(): return
	HU.x.free = GS.now() + HU.D.shop.freeh * 3600; HU.give([["gold", randi_range(15, 40) * 10]], "Үнэгүй сав")
# ---- gold
func _gold(c: Kit) -> float:
	var S := c.size; var P: Array = HU.D.shop.packs; var W := (S.x - 28) / 5; var H := S.y - 82
	for i in 5:
		var p: Dictionary = P[i]; var r := Rect2(i * (W + 7), 0, W, H); c.panel(r, 18); c.fit("u_al%d" % i, Rect2(r.position + Vector2(14, 28), Vector2(W - 28, H - 140))); var cx := r.get_center().x
		if p.tag: var s: String = p.tag.split(" · ")[-1]; c.box(Rect2(r.end.x - 66, 7, 58, 22), Color("b3170c"), 1.5, Color("ffd770"), 6); c.tx(Kit.B9, s, r.end.x - 37, 18, 13, Color.WHITE, 0)
		c.row([["i_alt", 24], [Kit.B9, GS.f(p.alt), 22, Color.WHITE]], cx, H - 100, 5); c.tx(Kit.B7, "Эхний удаа ×2", cx, H - 76, 13, Kit.GRN, 0); money(c, Rect2(r.position.x + 12, H - 60, W - 24, 46), p.id, 17)
	var w3 := (S.x - 14) / 3; var j := 0
	for e in [[5, 1000], [20, 5000], [50, 15000]]:
		var r := Rect2(j * (w3 + 7), S.y - 75, w3, 75); c.panel(r, 18); c.row([["i_gold", 34], [Kit.B9, GS.f(e[1]), 18, Color.WHITE]], r.position.x + 18, r.get_center().y, 6, -1)
		c.btn(Rect2(r.end.x - 118, r.position.y + 15, 104, 45), GS.f(e[0]), func():
			if HU.spend(e[0]): HU.give([["gold", e[1]]]); GS.say("+%s зоос" % GS.f(e[1])), 0, 17, "", not HU.bal(e[0]), "i_alt"); j += 1
	return 0
# ---- goods
func _subs(c: Kit) -> float:
	for i in 5: c.btn(Rect2(0, i * 58, c.size.x - 6, 50), G[i], func(): sub = i; w.build(true), 0 if sub == i else 1, 15)
	return 0
static func rew(n: String) -> Array:  # the game's words -> a reward
	var m := {"Барилга": "b", "Судалгаа": "r", "Цэрэг": "t", "Хамгаалалт": "sd"}; var q := n.split(" ")
	if n.begins_with("Хэлтэрхий ×"): return ["sh", int(n.substr(11))]
	if n.begins_with("Ид шидийн чулуу ×"): return ["stn", int(n.substr(17))]
	if m.has(q[0]): var s: String = {"5м": "m5", "15м": "m15", "30м": "m30"}.get(q[1], q[1].trim_suffix("ц")); return ["it", 1, m[q[0]] + s]
	return [n, 1]
func good(c: Kit, r: Rect2, q: Dictionary, id: String, mx: int) -> void:  # a ware for gold
	var e := rew(q.n); var n: int = HU.x.sold.get(id, 0); var left := mx - n; c.panel(r, 18); var cx := r.get_center().x; var own: int = GS.it.get(e[2], 0) if e[0] == "it" else -1
	if e[0] in ["sh", "stn", "it"]: spic(c, e, Rect2(r.position + Vector2(14, 13), Vector2(r.size.x - 28, r.size.y - 102)))
	else: c.fit({"Жижиг ном": "u_em_scr", "Том ном": "u_em_book", "Нэмэлт дараалал": "e_hammer"}.get(q.n, "u_em_scr"), Rect2(r.position + Vector2(14, 13), Vector2(r.size.x - 28, r.size.y - 102)))
	if q.off: c.box(Rect2(r.end.x - 56, r.position.y + 7, 48, 21), Color("b3170c"), 1.5, Color("ffd770"), 6); c.tx(Kit.B9, q.off, r.end.x - 32, r.position.y + 17.5, 12.5, Color.WHITE, 0)
	c.tx(Kit.B9, q.n, cx, r.end.y - 77, c.fpx(Kit.B9, q.n, 14.5, r.size.x - 22), Kit.GLD, 0); c.tx(Kit.B7, "Үлдсэн %d" % left if mx < 900 else "Байгаа %d" % own if own >= 0 else "Одоо %d" % HU.x.qx if "дараалал" in q.n else "", cx, r.end.y - 60, 12.5, Kit.SM, 0)
	c.btn(Rect2(r.position.x + 12, r.end.y - 50, r.size.x - 24, 38), "Дууссан" if left < 1 else GS.f(q.c), w.act(func():
		if HU.spend(q.c):
			HU.x.sold[id] = n + 1; if "дараалал" in q.n: HU.x.qx += 1
			HU.give([e]); GS.say(q.n + " авлаа")), 0, 16, "", left < 1 or not HU.bal(q.c), "" if left < 1 else "i_alt")
func grid(c: Kit, y: float, L: Array, id: String, n := 4, H := 157.0, mx := 999) -> float:
	var W := (c.size.x - 7 * (n - 1)) / n
	for i in L.size(): good(c, Rect2((i % n) * (W + 7), y + (i / n) * (H + 7), W, H), L[i], id + str(i), int(L[i].s.get_slice(": ", 1)) if "Үлдсэн" in L[i].s else mx)
	return y + ceilf(L.size() / float(n)) * (H + 7)
func cap(c: Kit, y: float, a: String, b := "") -> float: c.tx(Kit.TI, a, 6, y + 13, 18, Kit.GLD); c.tx(Kit.B7, b, c.size.x - 6, y + 13, 13, Kit.CRM, 1); return y + 28
func _sale(c: Kit) -> float:
	var S := c.size; var y := cap(c, 0, "7 хоногийн хямдрал", "Тус бүр 1 удаа"); var W := (S.x - 14) / 3; var i := 0
	for q in HU.D.shop.wk:
		var e: Array = {sh = ["sh", 20], g = ["gold", 100000], st = ["stn", 100]}[q.k]; var r := Rect2(i * (W + 7), y, W, 126); var got: bool = HU.x.sold.has("wk" + q.k); c.panel(r, 18); c.fit(HU.pic(e), Rect2(r.position + Vector2(14, 14), Vector2(56, 56))); c.tx(Kit.B9, ("+" if e[0] == "gold" else "×") + HU.K(e[1]), r.position.x + 80, y + 30, 18, Color.WHITE); c.tx(Kit.B7, HU.nm(e), r.position.x + 80, y + 50, c.fpx(Kit.B7, HU.nm(e), 12.5, W - 92), Kit.CRM)
		c.box(Rect2(r.end.x - 56, y + 7, 48, 21), Color("b3170c"), 1.5, Color("ffd770"), 6); c.tx(Kit.B9, "-%d%%" % roundi((1.0 - q.p / q.o) * 100), r.end.x - 32, y + 17.5, 12.5, Color.WHITE, 0)
		c.btn(Rect2(r.position.x + 12, r.end.y - 50, W - 24, 38), "Авсан" if got else GS.f(q.p), func():
			if HU.spend(q.p): HU.x.sold["wk" + q.k] = 1; HU.give([e], "7 хоногийн хямдрал"), 0, 16, "", got or not HU.bal(q.p), "" if got else "i_alt"); i += 1
	return grid(c, cap(c, y + 133, "Өдрийн хямдрал", "Өдөр бүр шинэчлэгдэнэ"), HU.D.shop.dl, "dl")
func _kits(c: Kit) -> float:
	var S := c.size; var y := 0.0
	for p in HU.D.shop.pk:
		var L: Array = p.it.map(func(q): return kit(q)); var rows := ceili(L.size() / 6.0); var H := 44.0 + rows * 84 + 8; var left: int = int(p.l.get_slice(": ", 1)) - HU.x.sold.get(p.n, 0); c.panel(Rect2(0, y, S.x, H)); c.tx(Kit.TI, p.n, 20, y + 25, 19, Kit.GLD); c.tx(Kit.B7, "Үлдсэн %d" % maxi(0, left), S.x - 176, y + 25, 13, Kit.SM, 1)
		c.btn(Rect2(S.x - 160, y + 9, 144, 38), "Дууссан" if left < 1 else GS.f(p.c), func():
			if HU.spend(p.c): HU.x.sold[p.n] = HU.x.sold.get(p.n, 0) + 1; HU.give(L, p.n), 0, 16, "", left < 1 or not HU.bal(p.c), "" if left < 1 else "i_alt")
		for j in rows: var Q := L.slice(j * 6, j * 6 + 6); var ww := minf(92, (S.x - 32 - 30) / 6); items(c, Q, Rect2(16, y + 52 + j * 84, Q.size() * (ww + 6) - 6, 78), 6, ww, 14)
		y += H + 7
	return y
func kit(q: Array) -> Array:
	var n := float(q[1].replace("K", "")) * (1000 if "K" in q[1] else 1); var e := rew(q[0]); if e[0] == "it": return ["it", int(n), e[2]]
	return [{"Зоос": "gold", "Мод": "wood", "Тариа": "grain", "Мах": "meat", "Ид шидийн чулуу": "stn", "Баатрын хэлтэрхий": "sh"}[q[0]], int(n)]
func _speed(c: Kit) -> float: return grid(c, 0, HU.D.shop.sp, "sp", 5, 157)
func _guard(c: Kit) -> float:
	var S := c.size; var on: bool = HU.x.sd > GS.now(); c.box(Rect2(0, 0, S.x, 38), Color("1c0f08e6"), 1.5, Color("c99a4a"), 10); c.row([["u_x_shield", 26], [Kit.B8, "Хамгаалалт " + GS.T(HU.x.sd - GS.now()) if on else "Одоо хамгаалалтгүй", 15, Kit.GRN if on else Kit.ORG]], 14, 19, 8, -1); c.tx(Kit.B7, "Хамгаалалттай үед дайралт ирэхгүй", S.x - 14, 19, 13, Kit.CRM, 1)
	var y := grid(c, 45, HU.D.shop.pr, "pr", 3, 160); c.panel(Rect2(0, y, S.x, 100)); c.tx(Kit.TI, "Нүүлгэгч", 22, y + 28, 19, Kit.GLD); c.para(Kit.B7, "Дэлхийн газрын зураг дээр өөр клан руу нэг удаа нүүнэ. Байгаа: %d" % HU.x.tp, 22, y + 44, 13.5, S.x - 190, Kit.CRM)
	c.btn(Rect2(S.x - 148, y + 27, 130, 46), "60", w.act(func():
		if HU.spend(60): HU.x.tp += 1; GS.say("Нүүлгэгч авлаа")), 0, 17, "", not HU.bal(60), "i_alt"); return y + 106
func _res(c: Kit) -> float:
	var S := c.size; var W := (S.x - 14) / 3; var H := 157.0; var y := 0.0; var i := 0
	for d in HU.D.shop.deals:
		var k: String = d.give.keys()[0]; var r := Rect2((i % 3) * (W + 7), y + (i / 3) * (H + 7), W, H); c.panel(r, 18); c.fit("u_x_" + d.ic, Rect2(r.position + Vector2(14, 13), Vector2(W - 28, H - 102))); c.tx(Kit.B9, d.n, r.get_center().x, r.end.y - 77, 15, Kit.GLD, 0); c.tx(Kit.B8, "+200", r.get_center().x, r.end.y - 60, 13, Color.WHITE, 0)
		c.btn(Rect2(r.position.x + 12, r.end.y - 50, W - 24, 38), GS.f(d.alt), w.act(func():
			if HU.spend(d.alt): GS.add(k, d.give[k]); GS.say(d.n + " авлаа")), 0, 16, "", not HU.bal(d.alt), "i_alt"); i += 1
	var r := Rect2(2 * (W + 7), H + 7, W, H); c.panel(r, 18); c.fit("u_em_bag", Rect2(r.position + Vector2(14, 13), Vector2(W - 28, H - 90))); c.tx(Kit.B9, "Хайрцаг, тоноглол", r.get_center().x, r.end.y - 65, 14.5, Kit.GLD, 0); c.btn(Rect2(r.position.x + 12, r.end.y - 50, W - 24, 38), "Цүнх", go("bag"), 1, 16)
	y = cap(c, 2 * (H + 7), "Ид шидийн чулуу", "Байгаа: %s" % GS.f(GS.res.stn)); i = 0; W = (S.x - 7) / 2
	for q in [[10, 5], [50, 20]]:
		r = Rect2(i * (W + 7), y, W, 74); c.panel(r, 18); c.fit("u_em_stn", Rect2(r.position + Vector2(16, 13), Vector2(48, 48))); c.tx(Kit.B9, "×%d" % q[0], r.position.x + 76, y + 37, 21, Color.WHITE); if i: c.tx(Kit.B8, "20% хямд", r.position.x + 128, y + 37, 13.5, Kit.GRN)
		c.btn(Rect2(r.end.x - 118, y + 15, 104, 44), GS.f(q[1]), w.act(func():
			if HU.spend(q[1]): GS.res.stn += q[0]; GS.say("+%d чулуу" % q[0])), 0, 17, "", not HU.bal(q[1]), "i_alt"); i += 1
	return y + 80
# ---- heroes
func summon(n: int, fr := false) -> void: 
	if fr and HS.fsum < 1 or not fr and not HU.bal(HU.D.shop.sum[0 if n == 1 else 1]): return
	w.open("summon", "buy"); w.find("summon").call_h(n, fr)
func _call(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Баатар дуудах", S.x / 2, 29, 20, Kit.GLD, 0); c.fit("u_g_hbox", Rect2(24, 46, S.x - 48, S.y - 226)); var y := S.y - 170
	c.btn(Rect2(18, y, S.x - 36, 46), "Үнэгүй ×%d" % HS.fsum, w.act(summon.bind(1, true)), 0, 17, "", HS.fsum < 1); for i in 2: c.btn(Rect2(18, y + 51 * (i + 1), S.x - 36, 46), "%d удаа" % [1, 5][i], w.act(summon.bind([1, 5][i])), 0, 17, GS.f(HU.D.shop.sum[i]), not HU.bal(HU.D.shop.sum[i]), "", "i_alt")
	return 0
func _legs(c: Kit) -> float:
	var S := c.size; c.box(Rect2(0, 0, S.x, 34), Color("1c0f08e6"), 1.5, Color("c99a4a"), 10); c.tx(Kit.TI, "Домогт баатар сонгох", 16, 17, 18, Kit.GLD); c.tx(Kit.B7, "30 хоногт 1 удаа", S.x - 14, 17, 13, Kit.CRM, 1); var L: Array = HU.D.shop.legs; var W := (S.x - 21) / 4; var p: float = HU.D.shop.leg
	for i in L.size():
		var r := Rect2(i * (W + 7), 41, W, S.y - 41); c.panel(r, 18); cut(c, "ha_" + L[i][0], r.grow(-8), 0.5, 0.05); shade(c, Rect2(r.position.x + 8, r.end.y - 100, W - 16, 92), 0.85); c.tx(Kit.TI, L[i][1], r.get_center().x, r.end.y - 72, c.fpx(Kit.TI, L[i][1], 18, W - 20), Kit.GLD, 0)
		c.btn(Rect2(r.position.x + 12, r.end.y - 56, W - 24, 42), GS.f(p), func():
			if HU.spend(p): HS.give(L[i][0]); GS.say(L[i][1] + " авлаа"); w.redraw(), 0, 16, "", not HU.bal(p), "i_alt")
	return 0
# ---- new player
func _stl(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S)); cut(c, "u_vhero", Rect2(9, 9, S.x - 18, S.y - 18), 1.0, 0.5); c.tx(Kit.TI, "Эхлэлийн", 30, 54, 31, Color("ffd770")); c.tx(Kit.TI, "багц", 30, 88, 31, Color("ffd770")); c.box(Rect2(30, 114, 118, 26), Color("b3170c"), 1.5, Color("ffd770"), 7); c.tx(Kit.B8, "Ганцхан удаа", 89, 127, 13.5, Color.WHITE, 0); return 0
func tiles(c: Kit, L: Array, N: Array, H: float) -> void:
	var W := (c.size.x - 28 - 14) / 3; var h := (H - 28 - 7) / 2
	for i in 6: var r := Rect2(14 + (i % 3) * (W + 7), 14 + (i / 3) * (h + 7), W, h); c.tile(r); spic(c, L[i], Rect2(r.position + Vector2(8, 8), Vector2(W - 16, h - 52))); c.tx(Kit.B9, "×%d" % L[i][1] if L[i][0] == "it" else HU.K(L[i][1]), r.get_center().x, r.end.y - 30, 17, Color.WHITE, 0); c.tx(Kit.B7, N[i], r.get_center().x, r.end.y - 12, c.fpx(Kit.B7, N[i], 12.5, W - 8), Kit.CRM, 0)
func _str(c: Kit) -> float:
	var S := c.size; var g: Dictionary = HU.D.shop.starter.give; var I: Dictionary = HU.D.shop.starter.it; c.panel(Rect2(0, 0, S.x, S.y - 60)); tiles(c, [["alt", g.alt], ["gold", g.gold], ["sh", HU.D.shop.starter.sh], ["meat", g.meat], ["it", I.b8, "b8"], ["it", I.t8, "t8"]], ["Алт", "Зоос", "Баатрын хэлтэрхий", "Мах, сүү, ноос", "Барилга 8 цаг", "Цэрэг 8 цаг"], S.y - 60); money(c, Rect2(0, S.y - 53, S.x, 53), "starter", 21); return 0
func _ogl(c: Kit) -> float:
	var S := c.size; var h: Array = HU.D.og[og]; c.panel(Rect2(Vector2.ZERO, S)); cut(c, "u_ofbg", Rect2(9, 9, S.x - 18, S.y - 18), 0.5, 0.6); c.fit("ha_" + h[0], Rect2(40, 12, S.x - 80, S.y - 22), Color.WHITE, true); shade(c, Rect2(9, S.y - 88, S.x - 18, 79), 0.9)
	c.box(Rect2(S.x - 190, 18, 170, 30), Color("1c0f08e0"), 1.5, Color("c99a4a"), 15); c.row([["u_em_time", 18], [Kit.B8, left(), 13.5, Color.WHITE]], S.x - 105, 33, 5); c.im("u_g_gr4", Rect2(22, S.y - 66, 48, 48)); c.tx(Kit.TI, h[1], 80, S.y - 52, 22, Kit.GLD); c.tx(Kit.B7, h[2], 80, S.y - 28, c.fpx(Kit.B7, h[2], 13.5, S.x - 104), Color.WHITE)
	for j in 2:
		var r := Rect2(16 if j == 0 else S.x - 66, S.y * 0.42, 50, 34); c.hit(r.grow(12), func(): og = posmod(og + [-1, 1][j], HU.D.og.size()); w.redraw()); c.im(["u_g_ofal", "u_g_ofar"][j], r)
	return 0
func _ogr(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y - 60)); tiles(c, [["alt", 450], ["fsum", 3], ["rel", 1, 5], ["it", 20, "b1"], ["meat", 100000], ["wood", 100000]], ["Алт", "Үнэгүй дуудлага", "5★ сахиус", "Барилга 1 цаг", "Мах", "Мод"], S.y - 60); money(c, Rect2(0, S.y - 53, S.x, 53), "ofh", 21); return 0
