extends Page
# Order house, the visiting caravan, winter, far pasture, feast and medicine, hospital, bag, speed-up items.
const T := {orders = "Захиалгын байр", trade = "Караван", winter = "Өвөл", otor = "Отор", feast = "Найр, эм", hosp = "Эмнэлэг", bag = "Цүнх"}
var j := ""; var tab := "sp"; var hrs := 2; var sk := ""; var sr := {}
func has(k: String) -> bool: return T.has(k) or k in ["spd", "site"]
func title(k: String) -> String: return T[k]
func bg(k: String) -> String: return {orders = "trade", trade = "trade", winter = "mal", otor = "steppe", feast = "life", hosp = "life", bag = "bag"}[k]
func live(k: String) -> bool:
	if k == "spd" and GX.left(j) <= 0 or k == "site" and not GX.sites.has(sk): w.unsheet.call_deferred(); return false
	return k in ["spd", "site", "trade", "winter"] or k == "orders" and GX.trips.size() > 0 or k == "otor" and GX.otor != null or k == "hosp" and GX.heal != null
func parts() -> Array: return [0] if w.key != "orders" else [0, 1]
func enter(k: String) -> void:
	if k in ["bag", "feast"]: HS.open()
	if k == "hosp": GX.pick = {}; for q in GX.hurt: GX.pick[q] = GX.su(GX.hurt[q])
func gold(c: Kit, x: float, y: float) -> void: c.row([["i_gold", 25], [Kit.B9, GS.cn(GS.res.gold), 17, Color("ffe08a")], ["i_alt", 24], [Kit.B9, GS.cn(GS.res.alt), 17, Color("ffe08a")]], x, y, 6, 1)
func header(c: Kit, k: String, r: Rect2) -> void:
	var y := r.position.y + 23; var x := r.end.x - 4
	if k in ["orders", "hosp"]: var b: String = {orders = "orders", hosp = "healer"}[k]; c.btn(Rect2(r.end.x - 104, r.position.y + 3, 104, 40), "Ахиж байна" if GS.upg.has(b) else "Lv %d ▲" % GS.lv(b), go("bld:" + b), 0, 15); x -= 116
	if k == "bag":
		var L := [["sp", "Хурдасгагч"], ["ot", "Бусад"], ["", "Баатар"]]; var W := minf(118, (r.size.x - 20) / 3)
		for i in 3: c.btn(Rect2(r.position.x + 10 + i * (W + 5), r.position.y + 3, W, 40), L[i][1], go("book") if i == 2 else w.act(func(): tab = L[i][0]), 0 if tab == L[i][0] else 1, 14.5)
		return
	gold(c, x, y)
func layout(k: String, r: Rect2) -> Array:
	if k == "spd": var z := Rect2(r.get_center() - Vector2(250, 128), Vector2(500, 256)); return [[z, _spd]]
	if k == "site": var z := Rect2(r.get_center() - Vector2(190, 90), Vector2(380, 180)); return [[z, _site]]
	if k == "bag": return [[Rect2(r.position, r.size + Vector2(0, 6)), _bag]]
	var a := roundf(r.size.x * {orders = 0.27, trade = 0.36, hosp = 0.36, feast = 0.5, otor = 0.42, winter = 0.44}[k]); var L := Rect2(r.position, Vector2(a, r.size.y)); var R := Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y)
	match k:
		"orders": return [[L, _carts], [R, _orders]]
		"trade": R.size.y += 6; return [[L, _guest], [R, _sells]]
		"winter": return [[L, _cold], [R, _prep]]
		"otor": return [[L, _past], [R, _sendoff]]
		"feast": return [[L, _feast], [R, _tos]]
	return [[L, _herbs], [R, _hurt]]

# ---- orders
func _carts(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var n := GX.trips.size(); var H := S.y - 36; var ph := H * 0.36
	c.fit("cart_" + GX.cart(), Rect2(18, 14, S.x - 36, ph)); var t: String = {ox = "Үхэр тэрэг", horse = "Морин тэрэг", camel = "Тэмээн жин"}[GX.cart()]; c.tx(Kit.TI, t, cx, ph + 28, 19, Kit.GLD, 0)
	c.row([[Kit.B8, "Замд", 15, Kit.CRM], [Kit.B9, "%d / %d" % [n, GX.carts()], 19, Color.WHITE]], cx, ph + 53, 8); var y := ph + 74; var h := (S.y - y - 14) / 3
	if n == 0:
		c.row([[Kit.B8, "Нэг замд", 14.5, Kit.CRM], [Kit.B9, GS.tm(GX.trip()), 17, Color.WHITE]], cx, y + 22, 7); c.para(Kit.B7, "Lv 10, 20 болоход тэрэг нэмэгдэнэ", 18, y + 42, 13.5, S.x - 36, Kit.SM, 0); return 0
	for i in n:
		var q: Dictionary = GX.trips[i]; var r := Rect2(13, y + i * h, S.x - 26, minf(62, h - 5)); c.tile(r); c.disc("firm%d" % q.firm, Rect2(r.position + Vector2(5, 5), Vector2(r.size.y - 10, r.size.y - 10))); var x := r.position.x + r.size.y; var L := maxf(0, q.end - GX.now())
		c.tx(Kit.B9, GS.tm(L), x, r.position.y + r.size.y * 0.3, 15, Color.WHITE); c.row([["i_gold", 17], [Kit.B9, GS.N(q.gold), 14, Color("ffe08a")]], r.end.x - 8, r.position.y + r.size.y * 0.3, 4, 1); c.bar(Rect2(x, r.end.y - r.size.y * 0.32, r.end.x - x - 10, 8), 1 - L / maxf(1, q.end - q.start))
	return 0
func _orders(c: Kit) -> float:
	var S := c.size; var N := maxi(3, GX.omax()); var W := (S.x - 7 * (N - 1)) / N; var busy := GX.trips.size() >= GX.carts()
	for i in N:
		var r := Rect2(i * (W + 7), 0, W, S.y); c.panel(r, 18); var cx := r.get_center().x
		if i >= GX.orders.size(): c.tx(Kit.TI, "Шинэ захиалга", cx, S.y * 0.42, c.fpx(Kit.TI, "Шинэ захиалга", 17, W - 24), Kit.GLD, 0); c.tx(Kit.B7, "удахгүй ирнэ", cx, S.y * 0.42 + 24, 13.5, Kit.CRM, 0); continue
		var o: Dictionary = GX.orders[i]; var d := minf(68, S.y * 0.21); c.disc("firm%d" % o.firm, Rect2(cx - d / 2, 13, d, d)); c.hoop(Vector2(cx, 13 + d / 2), d / 2 - 1, 2, Color("d9a441"))
		var L := c.lines(Kit.TI, GX.FIRM[o.firm], 15.5, W - 26); var y := d + 27.0
		for q in L: c.tx(Kit.TI, q, cx, y, c.fpx(Kit.TI, q, 15.5, W - 22), Kit.GLD, 0); y += 17
		var K: Array = o.need.keys(); var y1 := S.y - 100; var gh := (y1 - y) / K.size()
		for m in K.size():
			var g: String = K[m]; var ok: bool = GS.res[g] >= o.need[g]; var gy := y + gh * (m + 0.5); var ih := minf(gh - 4, 46.0)
			var P := [["i_" + g, ih], [Kit.B9, GS.N(o.need[g]), 20, Kit.GRN if ok else Kit.RED]]
			if not ok: P = [["i_" + g, ih], [Kit.B9, GS.cn(GS.res[g]), 18, Kit.RED], [Kit.B8, "/ " + GS.cn(o.need[g]), 14, Kit.CRM]]
			c.row(P, cx, gy, 6)
		var G := [["i_gold", 24], [Kit.B9, GS.N(GX.gain(o)), 19, Color("ffe08a")]]; if o.alt: G += [["i_alt", 22], [Kit.B9, str(o.alt), 18, Color("ffe08a")]]
		c.row(G, cx, S.y - 84, 6); var can := GS.has(o.need); c.btn(Rect2(r.position.x + 13, S.y - 66, W - 26, 52), "Илгээх" if can and not busy else "Тэрэг замд" if can else "Бараа дутуу", w.act(GX.send.bind(o)), 0, 18, "", not can or busy)
	return 0

# ---- the caravan
func cv(): return GX.world.caravan
func here() -> bool: return cv().state == "stay"
func _guest(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2
	if not here(): c.fit("caravan", Rect2(26, 20, S.x - 52, S.y * 0.4)); c.tx(Kit.TI, "Караван явсан", cx, S.y * 0.6, 22, Kit.GLD, 0); c.tx(Kit.B7, "7 минутын дараа дахин ирнэ", cx, S.y * 0.6 + 28, c.fpx(Kit.B7, "7 минутын дараа дахин ирнэ", 14.5, S.x - 36), Kit.CRM, 0); return 0
	var g: Dictionary = cv().g; var n: int = g.offers.size(); var oh := 62.0; var y0 := S.y - 14 - n * (oh + 5); c.fit("caravan", Rect2(26, 10, S.x - 52, y0 - 92 if n > 1 else y0 - 96)); c.tx(Kit.TI, g.n, cx, y0 - 68, c.fpx(Kit.TI, g.n, 18, S.x - 34), Kit.GLD, 0)
	c.row([[Kit.B8, "Явахад", 14, Kit.CRM], [Kit.B9, "%dс" % maxi(0, ceili(100 - cv().t)), 17, Color.WHITE]], cx, y0 - 46, 7); c.row([["i_" + g.want, 26], [Kit.B9, "×%s" % g.hi, 17, Kit.GRN], [Kit.B8, "бусад ×1.35", 14, Kit.CRM]], cx, y0 - 20, 7)
	for i in n:
		var o: Dictionary = g.offers[i]; var r := Rect2(13, y0 + i * (oh + 5), S.x - 26, oh); c.tile(r); c.fit("rl_" + o.r.id, Rect2(r.position + Vector2(4, 4), Vector2(oh - 8, oh - 8))); var bw := clampf(r.size.x * 0.36, 80, 106); var x := r.position.x + oh + 2; var W := r.size.x - oh - bw - 12
		c.tx(Kit.TI, o.r.n, x, r.position.y + 21, c.fpx(Kit.TI, o.r.n, 15.5, W), Kit.GLD); c.tx(Kit.B8, "%s +%d%%" % ["Цохилт" if o.r.st == "atk" else "Бие", int(o.r.v)], x, r.position.y + 42, 13, Kit.GRN)
		c.btn(Rect2(r.end.x - bw - 6, r.position.y + 9, bw, oh - 18), "Авсан" if o.sold else GS.cn(o.price), w.act(GX.tbuy.bind(o)), 0, 15, "", o.sold or GS.res.gold < o.price, "" if o.sold or bw < 95 else "i_gold")
	return 0
func _sells(c: Kit) -> float:
	var S := c.size; if not here(): c.panel(Rect2(0, 0, S.x, S.y - 6)); c.tx(Kit.B8, "Караван тосгонд ирэхэд дээр нь дар", S.x / 2, S.y / 2, 16, Kit.CRM, 0); return 0
	var G := GX.TR.filter(func(k): return GS.res[k] >= 1); G.sort_custom(func(a, b): return a == cv().g.want and b != cv().g.want); var N := 3; var W := (S.x - 7 * (N - 1)) / N; var H := (S.y - 6 - 7) / 2
	for i in G.size():
		var k: String = G[i]; var r := Rect2((i % N) * (W + 7), (i / N) * (H + 7), W, H); c.panel(r, 18); var cx := r.get_center().x; var ih := H - 104
		c.fit("i_" + k, Rect2(r.position.x + 20, r.position.y + 14, W - 40, ih)); c.row([[Kit.B8, GX.nm(k), 14, Kit.CRM], [Kit.B9, GS.N(GS.res[k]), 16, Color.WHITE]], cx, r.position.y + ih + 28, 6)
		if k == cv().g.want: c.tag(Rect2(r.end.x - 52, r.position.y + 10, 42, 22), "×%s" % cv().g.hi, 13)
		var v := floorf(floorf(GS.res[k]) * GX.tprice(k)); c.btn(Rect2(r.position.x + 13, r.end.y - 58, W - 26, 45), GS.N(v), w.act(GX.tsell.bind(k)), 0, 17, "", v < 1, "i_gold")
	return ceilf(G.size() / float(N)) * (H + 7)

# ---- winter
func hms(s: float) -> String: return GS.tm(maxf(0, s))
func _cold(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var p := GX.ph(); var t := GX.wstart() - GX.ct(); c.fit("snow", Rect2(cx - 34, 18, 68, 62)); var s := GX.sev()
	if p == "far":
		c.tx(Kit.TI, "Өвөл болоход", cx, 104, 22, Kit.GLD, 0); c.tx(Kit.B9, hms(t), cx, 142, 34, Color.WHITE, 0); c.para(Kit.B7, "Намар ямар өвөл ирэх нь мэдэгдэнэ", 26, 170, 14.5, S.x - 52, Kit.CRM, 0); last(c, S.y - 62); return 0
	c.tx(Kit.TI, GX.ZN[s], cx, 102, 23, Kit.GLD if s < 2 else Kit.ORG, 0); c.row([[Kit.B8, "Дуусахад" if p == "winter" else "Эхлэхэд", 15, Kit.CRM], [Kit.B9, hms(t + (GX.SL if p == "winter" else 0.0)), 24, Color.WHITE]], cx, 134, 9)
	var W := (S.x - 40 - 15) / 4
	for i in 4: var r := Rect2(20 + i * (W + 5), 158, W, 30); c.box(r, Color("671609") if i == s else Color("0d0704bb"), 1.5, Color("ffd770") if i == s else Color("c99a4a66"), 7); var q: String = ["Хэвийн", "Хөнгөн", "Дунд", "Хар зуд"][i]; c.tx(Kit.B8, q, r.get_center().x, 173, c.fpx(Kit.B8, q, 13.5, W - 6), Color.WHITE if i == s else Kit.SM, 0)
	last(c, S.y - 62); return 0
func last(c: Kit, y: float) -> void:
	var L = GX.zlog; if L == null: return
	c.tx(Kit.TI, "Өнгөрсөн өвөл", c.size.x / 2, y, 16, Kit.GLD, 0); var s := "%s · %d мал үхсэн" % [["Хэвийн", "Хөнгөн", "Дунд", "Хар зуд"][L.sev], L.lost] + (" · %d аварсан" % L.saved if L.saved else ""); c.tx(Kit.B7, s, c.size.x / 2, y + 24, c.fpx(Kit.B7, s, 14, c.size.x - 36), Kit.CRM, 0)
func _prep(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var p := GX.ph(); var s := GX.sev()
	if p == "far" or p == "winter" or s < 1:
		var a: String = {far = "Бэлтгэл намар эхэлнэ", winter = "Өвөл болж байна"}.get(p, "Энэ жил зуд болохгүй"); c.tx(Kit.TI, a, cx, 40, 22, Kit.GLD, 0); c.tx(Kit.B7, "Тариа, ноос, эсгий өгвөл мал үхэх нь багасна", cx, 72, c.fpx(Kit.B7, "Тариа, ноос, эсгий өгвөл мал үхэх нь багасна", 15, S.x - 40), Kit.CRM, 0); var w3 := (S.x - 36 - 14) / 3; var i := 0
		for k in GX.GIVE: var r := Rect2(18 + i * (w3 + 7), 96, w3, S.y - 96 - 18); c.tile(r); c.fit("i_" + k, Rect2(r.position + Vector2(12, 12), Vector2(w3 - 24, r.size.y - 62))); c.tx(Kit.B9, GS.N(GS.res[k]), r.get_center().x, r.end.y - 34, 19, Color.WHITE, 0); c.tx(Kit.B7, GX.nm(k), r.get_center().x, r.end.y - 14, 13, Kit.CRM, 0); i += 1
		return 0
	var nd := GX.need(); var pt := GX.pts(); c.row([[Kit.B8, "Бэлтгэхгүй бол", 14.5, Kit.CRM], [Kit.B9, "−%d мал" % GX.loss(0), 17, Kit.RED], [Kit.B8, "Бүрэн бол", 14.5, Kit.CRM], [Kit.B9, "−%d" % GX.loss(1), 17, Kit.GRN]], cx, 32, 7)
	c.bar(Rect2(20, 54, S.x - 40, 20), pt / nd); c.tx(Kit.B9, "%d%%" % roundi(100 * pt / nd), cx, 64, 14, Color.WHITE, 0)
	if pt >= nd: c.tx(Kit.TI, "Бэлтгэл бүрэн", cx, S.y * 0.5, 26, Kit.GRN, 0); c.tx(Kit.B8, "Өвөл эхлэхэд туршлага, 1 Алт авна", cx, S.y * 0.5 + 34, 15, Kit.CRM, 0); return 0
	var h := (S.y - 88 - 14) / 3; var n := 0
	for k in GX.GIVE:
		var g: Array = GX.GIVE[k]; var r := Rect2(16, 86 + n * h, S.x - 32, h - 6); c.tile(r); c.fit("i_" + k, Rect2(r.position + Vector2(6, 5), Vector2(56, r.size.y - 10))); c.tx(Kit.B8, GX.nm(k), r.position.x + 70, r.get_center().y - 11, 15, Kit.CRM); c.tx(Kit.B9, GS.N(GS.res[k]), r.position.x + 70, r.get_center().y + 11, 17, Color.WHITE)
		var bw := (r.size.x - 158) / 2; var x := minf(ceilf((nd - pt) / g[1]), floorf(GS.res[k] / g[0])); var bh := minf(50, r.size.y - 10); var by := r.get_center().y - bh / 2
		c.btn(Rect2(r.end.x - 2 * bw - 13, by, bw, bh), "%d өгөх" % g[0], w.act(GX.give.bind(k, false)), 1, 15, "", x < 1); c.btn(Rect2(r.end.x - bw - 7, by, bw, bh), GS.N(x * g[0]), w.act(GX.give.bind(k, true)), 0, 16, "Дүүргэх" if x >= ceilf((nd - pt) / g[1]) else "Бүгдийг", x < 1); n += 1
	return 0

# ---- far pasture
func _past(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var O = GX.otor; var s: Dictionary = O.sent if O != null else GX.sent(); var L = GX.otlog; var f := 74.0 if L != null else 0.0
	c.tx(Kit.TI, "Отор явж байна" if O != null else "%d мал явна" % GX.sum(s), cx, 32, 22, Kit.GLD, 0); var K: Array = s.keys(); var H := S.y - 62 - f - (96 if O != null else 74); var W := (S.x - 36) / maxi(1, K.size())
	var N := 3; var rh := H / 2; W = (S.x - 36) / N
	for i in K.size(): var n := N if i < 3 else K.size() - 3; var x := cx - n * W / 2 + (i % 3) * W; var y0 := 50 + (i / 3) * rh; c.fit("an_" + K[i], Rect2(x + 6, y0, W - 12, rh - 22)); c.tx(Kit.B9, str(int(s[K[i]])), x + W / 2, y0 + rh - 11, 17, Color.WHITE, 0)
	var y := 62 + H + 10
	if O != null:
		var t := maxf(0, O.t1 - GX.now()); c.tx(Kit.B9, hms(t), cx, y + 12, 26, Color.WHITE, 0); c.bar(Rect2(22, y + 32, S.x - 44, 10), 1 - t / (O.t1 - O.t0)); c.tx(Kit.B7, "Мах, сүү, ноос, төл авчирна", cx, y + 62, 14, Kit.CRM, 0)
	else:
		c.tx(Kit.B7, "Мах, сүү, ноос, төл авчирна", cx, y + 8, c.fpx(Kit.B7, "Мах, сүү, ноос, төл авчирна", 15, S.x - 36), Kit.CRM, 0); var g := GS.lv("hureo") > 0; c.row([["wolf", 26], [Kit.B8, "Чонын эрсдэл бага" if g else "Чонын эрсдэл өндөр", 15, Kit.GRN if g else Kit.ORG]], cx, y + 38, 8)
	if L != null:
		var q := S.y - 66; c.tx(Kit.TI, "Сүүлийн отор", cx, q, 16, Kit.GLD, 0); var P := []; for u in ["meat", "milk", "wool"]: P += [["i_" + u, 21], [Kit.B9, "+" + GS.cn(L.gain[u]), 14, Color.WHITE]]
		var e := "+%d төл" % L.born if L.kind != "wolf" else "−%d мал" % L.lost; P.append([Kit.B9, e, 14, Kit.GRN if L.kind != "wolf" else Kit.RED]); c.row(P, cx, q + 30, 5 if S.x > 300 else 3)
	return 0
func _sendoff(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var P := GS.people(); var no := GX.ot_why()
	if GX.otor != null:
		var i := maxi(0, GX.otor.who); c.face(i, Rect2(cx - 46, 34, 92, 92)); c.tx(Kit.TI, GS.D.npc[i % GS.D.npc.size()][0], cx, 152, 21, Kit.GLD, 0); c.tx(Kit.B8, "%d цагийн отор" % GX.otor.h, cx, 182, 16, Kit.CRM, 0); c.btn(Rect2(22, S.y - 82, S.x - 44, 62), "Шууд дуусгах", func(): w.find("ask").confirm("Оторыг шууд дуусгах уу?", "%d Алт" % GX.ot_cost(), GX.ot_rush), 0, 20, "%d Алт" % GX.ot_cost(), false, "", "i_alt"); return 0
	c.tx(Kit.TI, "Хэн явах вэ?", 20, 30, 19, Kit.GLD); var n := mini(12, P.w); var N := 6; var fw := minf((S.x - 36) / N, (S.y - 48 - 30 - 92) / 2); if GX.who < 0 or GX.who >= n: GX.who = 8 if n > 8 else 0
	for i in n:
		var r := Rect2(cx - N * fw / 2 + (i % N) * fw + 3, 48 + (i / N) * fw, fw - 6, fw - 6); c.hit(r, w.act(func(): GX.who = i)); c.face(i, r); if i == GX.who: c.hoop(r.get_center(), r.size.x / 2 + 0.5, 4, Color("9bf07a"))
	var nm: Array = GS.D.npc[GX.who % GS.D.npc.size()]; c.tx(Kit.B8, nm[0], S.x - 20, 30, 16, Color.WHITE, 1); var y := S.y - 104; c.tx(Kit.TI, "Хэдэн цаг явах вэ?", 20, y, 19, Kit.GLD); var W := (S.x - 36 - 14) / 3
	if no: c.tx(Kit.B8, no, cx, S.y - 50, 17, Kit.ORG, 0); return 0
	for i in 3: var h: int = [2, 8, 24][i]; c.btn(Rect2(18 + i * (W + 7), S.y - 80, W, 62), "%d цаг" % h, w.act(GX.ot_go.bind(h)), 0, 20, "төл %d%%" % [10, 25, 50][i])
	return 0

# ---- feast and medicine
func _feast(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var C := GX.fcost(); c.tx(Kit.TI, "Найр", 22, 32, 23, Kit.GLD); c.row([[Kit.B8, "Өнөөдөр", 14.5, Kit.CRM], [Kit.B9, "%d / 5" % GX.feasts, 18, Color.WHITE]], S.x - 20, 32, 7, 1)
	c.row([["stn", 40], [Kit.B9, "+1", 22, Kit.GRN], [Kit.B8, "Ид шидийн чулуу", 15, Kit.CRM]], cx, 76, 8); c.tx(Kit.B7, "Одоо %d байна. Туршлага +%d" % [HS.stn(), 30 * GS.lv("ger")], cx, 107, 14, Kit.SM, 0)
	c.coststile(C, Rect2(20, 124, S.x - 40, S.y - 124 - 92)); var ful := GX.feasts >= 5; c.btn(Rect2(20, S.y - 82, S.x - 40, 62), "Маргааш дахин" if ful else "Найр хийх", w.act(GX.feast), 0, 21, "", ful or not GS.has(C)); return 0
func _tos(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var C := GX.mcost(1); c.tx(Kit.TI, "Тосоор эм хийх", 22, 32, c.fpx(Kit.TI, "Тосоор эм хийх", 23, S.x - 130), Kit.GLD); c.row([["med", 27], [Kit.B9, str(GX.med), 19, Color.WHITE]], S.x - 20, 32, 7, 1)
	c.row([["med", 40], [Kit.B9, "+1", 22, Kit.GRN]], cx, 76, 8); c.tx(Kit.B7, "1 эм %d шархтан эдгээнэ" % GX.mheal(), cx, 107, 14, Kit.SM, 0); c.coststile(C, Rect2(20, 124, S.x - 40, S.y - 124 - 92)); var hw := (S.x - 47) / 2
	for i in 2: var n: int = [1, 10][i]; c.btn(Rect2(20 + i * (hw + 7), S.y - 82, hw, 62), "%d эм" % n, w.act(GX.make.bind(n)), 1 - i, 21, "%s зоос" % GS.N(GX.mcost(n).gold), not GS.has(GX.mcost(n)))
	return 0

# ---- hospital
const HK := [["t_spr", "Явган", "f"], ["t_cav", "Морьт", "c"], ["t_arc", "Харваач", "a"]]
func _herbs(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var h := int(GX.herb); var hw := (S.x - 36 - 7) / 2; var th := S.y - 206
	for i in 2: var r := Rect2(18 + i * (hw + 7), 16, hw, th); c.tile(r); c.fit(["herb", "med"][i], Rect2(r.position + Vector2(10, 8), Vector2(hw - 20, th - 62))); c.tx(Kit.B9, "%d / %d" % [h, GX.hcap()] if i == 0 else str(GX.med), r.get_center().x, r.end.y - 36, 19, Color.WHITE, 0); c.tx(Kit.B7, ["Ургамал", "Эм"][i], r.get_center().x, r.end.y - 14, 13.5, Kit.CRM, 0)
	c.tx(Kit.B7, "Цагт %s ургамал ургана" % str(GX.herbs()).trim_suffix(".0"), cx, 16 + th + 17, 13.5, Kit.SM, 0); var y := S.y - 158; var n := h / 5; var g := GX.hgold(1)
	c.btn(Rect2(18, y, hw, 62), "Эм хийх", w.act(GX.brew.bind(1)), 1, 17, "%s зоос" % GS.N(g), n < 1 or GS.res.gold < g); c.btn(Rect2(25 + hw, y, hw, 62), "Бүгд %d" % n if n > 1 else "Бүгд", w.act(GX.brew.bind(n)), 1, 17, "%s зоос" % GS.N(GX.hgold(maxi(1, n))), n < 2 or GS.res.gold < GX.hgold(n))
	c.btn(Rect2(18, S.y - 84, S.x - 36, 64), "Эм хэрэглэх", w.act(func(): GX.cure(); enter("hosp")), 0, 20, "%d шархтан эдгээнэ" % GX.mheal(), GX.med < 1 or GX.hsum() < 1); return 0
func _hurt(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; var tot := GX.hsum(); var cap := GX.hroom(); c.tx(Kit.TI, "Шархтан цэрэг", 22, 32, 21, Kit.GLD); c.tx(Kit.B9, "%d / %s" % [tot, GS.f(cap)], S.x - 58, 32, 19, Kit.RED if tot >= cap else Color.WHITE, 1); c.bar(Rect2(22, 50, S.x - 44, 8), tot / float(cap)); c.im("rb_info", Rect2(S.x - 48, 16, 30, 30)); c.hit(Rect2(S.x - 56, 8, 46, 46), func(): GS.say("Унасан 10 цэргийн 6 нь энд ирнэ, 4 нь үхнэ"))
	if GX.heal != null:
		var t := maxf(0, GX.heal.end - GX.now()); c.tx(Kit.TI, "%d цэрэг эдгэж байна" % GX.heal.n, cx, S.y * 0.36, 21, Kit.GLD, 0); c.tx(Kit.B9, GS.T(t), cx, S.y * 0.36 + 36, 28, Color.WHITE, 0); c.bar(Rect2(30, S.y * 0.36 + 64, S.x - 60, 14), 1 - t / maxf(1, GX.heal.end - GX.heal.start)); var hw := (S.x - 47) / 2
		c.btn(Rect2(20, S.y - 82, hw, 62), "Хурдасгагч", speed.bind("h:"), 1, 18); c.btn(Rect2(27 + hw, S.y - 82, hw, 62), "Шууд", func(): w.find("ask").confirm("Шууд дуусгах уу?", "%d Алт" % GX.hskip(), GX.hnow), 0, 20, "%d Алт" % GX.hskip(), false, "", "i_alt"); return 0
	if tot < 1: c.tx(Kit.TI, "Бүх цэрэг эрүүл", cx, S.y / 2, 24, Kit.GRN, 0); return 0
	var h := (S.y - 62 - 106) / 3; sr.clear()
	for i in 3:
		var k: String = HK[i][0]; var n := GX.su(GX.hurt[k]); GX.pick[k] = clampi(GX.pick.get(k, 0), 0, n); var y := 62 + i * h; var d := minf(h - 6, 48); var cc := Color.WHITE if n else Color(1, 1, 1, 0.45); c.disc("th_%s3" % HK[i][2], Rect2(22, y + (h - d) / 2, d, d), cc); c.hoop(Vector2(22 + d / 2, y + h / 2), d / 2 - 1, 2, Color(Color("d9a441"), cc.a))
		c.tx(Kit.TI, HK[i][1], 82, y + h / 2, 16.5, Color(Kit.GLD, cc.a)); c.tx(Kit.B9, "%d / %d" % [GX.pick[k], n], S.x - 22, y + h / 2, 17, Color(1, 1, 1, cc.a), 1); if n: sr[k] = [Rect2(168, y + h / 2 - 16, S.x - 168 - 100, 32), n]; load("res://w_army.gd").slider(c, sr[k][0], GX.pick[k] / float(n), slide)
	var q := GX.hcalc(); var P := []; for u in q.c: if q.c[u] > 0: P += [["i_" + u, 23], [Kit.B9, GS.N(q.c[u]), 16, Kit.GRN if GS.res[u] >= q.c[u] else Kit.RED]]
	var hw := S.x * 0.3; var all: bool = q.n >= tot; c.btn(Rect2(20, S.y - 72, hw, 54), "Болих" if all else "Бүгдийг", w.act(func(): for k in GX.hurt: GX.pick[k] = 0 if all else GX.su(GX.hurt[k])), 1, 16)
	if P.size(): c.row(P, cx, S.y - 90, 7)
	c.btn(Rect2(27 + hw, S.y - 72, S.x - 47 - hw, 54), "Эдгээх" + (" %d" % q.n if q.n else ""), w.act(func(): GX.hgo()), 0, 19, GS.T(q.t) if q.n else "", q.n < 1 or not GS.has(q.c)); return 0
func slide(p: Vector2) -> void:
	for k in sr:
		var r: Rect2 = sr[k][0]; if p.y < r.position.y - 6 or p.y > r.end.y + 6: continue
		var m := roundi(sr[k][1] * clampf((p.x - r.position.x) / r.size.x, 0, 1)); if m != GX.pick[k]: GX.pick[k] = m; w.panes[1].k.queue_redraw()
		return

# ---- bag
func _bag(c: Kit) -> float:
	var S := c.size
	if tab == "ot":
		var L := [["med", "Эм", GX.med, "Эмнэлэг", "hosp"], ["herb", "Ургамал", int(GX.herb), "Эм хийх", "hosp"], ["stn", "Ид шидийн чулуу", HS.stn(), "Найр", "feast"], ["", "Сахиус", HS.rel.values().reduce(func(a, b): return a + int(b), 0), "", ""]]; var W := (S.x - 21) / 4; var H := S.y - 6
		for i in 4:
			var q: Array = L[i]; var r := Rect2(i * (W + 7), 0, W, H); c.panel(r); var cx := r.get_center().x; var d := minf(W - 50, H - 150)
			if i < 3: c.fit(q[0], Rect2(cx - d / 2, 22, d, d))
			else:
				var K: Array = HS.rel.keys().filter(func(o): return int(HS.rel[o]) > 0); K.sort_custom(func(o, p): return HS.R[o].s > HS.R[p].s); var N := 2; var s := d / N; for m in mini(4, K.size()): c.fit("hrl_" + K[m], Rect2(cx - d / 2 + (m % N) * s + 2, 22 + (m / N) * s + 2, s - 4, s - 4))
				if K.is_empty(): c.tx(Kit.B7, "Караванаас авна", cx, 22 + d / 2, 14, Kit.SM, 0)
			c.tx(Kit.TI, q[1], cx, H - 110, c.fpx(Kit.TI, q[1], 17, W - 24), Kit.GLD, 0); c.tx(Kit.B9, "×%d" % q[2], cx, H - 84, 21, Color.WHITE, 0); if q[4]: c.btn(Rect2(r.position.x + 14, H - 62, W - 28, 48), q[3], go(q[4]), 1, 16)
		return 0
	var H := (S.y - 6 - 14) / 3; var a := 128.0
	for i in 3:
		var t: String = "brt"[i]; var y := i * (H + 7); c.panel(Rect2(0, y, S.x, H), 18); c.fit("sp_" + t, Rect2(12, y + 10, 50, H - 20)); var nm: String = GX.ST[t].replace(", ", "\n"); var ls := nm.split("\n"); for m in ls.size(): c.tx(Kit.TI, ls[m], 68, y + H / 2 + (m - (ls.size() - 1) / 2.0) * 18, c.fpx(Kit.TI, ls[m], 15.5, a - 64), Kit.GLD)
		var W := (S.x - a - 22 - 36) / 7
		for m in 7:
			var n := int(GS.it.get(t + str(GX.SZ[m][0]), 0)); var r := Rect2(a + 10 + m * (W + 6), y + 12, W, H - 24); c.tile(r, 1.5 if n else 1.0, Color("e0a94a") if n else Color("c99a4a44"), 10); var ca := 1.0 if n else 0.4
			c.tx(Kit.B9, GX.SZ[m][1], r.get_center().x, r.position.y + r.size.y * 0.36, minf(21, W * 0.36), Color(Color("ffd770"), ca), 0); c.tx(Kit.B9, "×%d" % n, r.get_center().x, r.position.y + r.size.y * 0.72, 16, Color(1, 1, 1, ca), 0); if n: c.hit(r, item.bind(t))
	return 0
func item(t: String) -> void:
	var L := GX.jobs(t); if L.is_empty(): GS.say({b = "Одоо барьж байгаа зүйл алга", r = "Одоо судалж байгаа зүйл алга", t = "Одоо хийж байгаа ажил алга"}[t]); return
	speed(L[0])

# ---- speed-up sheet: one tap uses one item, the big button takes the fewest that finish the work
func speed(q: String) -> void: if GX.left(q) > 0: j = q; w.ask("spd")
func _spd(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); var t := GX.kind(j); var L := GX.left(j); var J := GX.jobs(t)
	if L <= 0: w.unsheet.call_deferred(); return 0
	c.fit("sp_" + t, Rect2(16, 12, 42, 54)); c.tx(Kit.TI, GX.jname(j), 68, 28, c.fpx(Kit.TI, GX.jname(j), 19, S.x - 220), Kit.GLD); c.tx(Kit.B9, GS.tm(L), 68, 52, 19, Color.WHITE)
	if J.size() > 1: c.btn(Rect2(S.x - 138, 14, 120, 42), "Дараагийнх", func(): j = J[(J.find(j) + 1) % J.size()]; w.build_sheet(), 1, 14.5)
	var W := (S.x - 36 - 36) / 7; var any := 0
	for i in 7:
		var n := int(GS.it.get(t + str(GX.SZ[i][0]), 0)); any += n; var r := Rect2(18 + i * (W + 6), 76, W, 74); var dn := n > 0 and c.hit(r, w.act(GX.use.bind(j, i))); c.ring(r, 2 if n else 1, Color("e0a94a") if n else Color("c99a4a44"), 10, Color("6b1c10") if dn else Color("0d0704")); var ca := 1.0 if n else 0.4
		c.tx(Kit.B9, GX.SZ[i][1], r.get_center().x, 102, 19, Color(Color("ffd770"), ca), 0); c.tx(Kit.B9, "×%d" % n, r.get_center().x, 130, 15, Color(1, 1, 1, ca), 0)
	var p := GX.plan(t, L, 0.0); var b: bool = j[0] == "w" and GX.bank >= 60; var hw := S.x - 36 - (150 if b else 0)
	c.tx(Kit.B7, p.txt if p.txt else "Хурдасгагч алга. Найр, даалгавар, дэлгүүрээс олно" if any == 0 else "", S.x / 2, 168, c.fpx(Kit.B7, p.txt, 14, S.x - 40), Kit.SM, 0)
	if b: c.btn(Rect2(18, S.y - 72, 143, 56), "Үлдэгдэл", w.act(func(): GX.usebank(j)), 1, 16, GS.tm(GX.bank))
	c.btn(Rect2(S.x - 18 - hw, S.y - 72, hw, 56), "Дуусгах" if p.left <= 0 else "Бүгдийг хэрэглэх", w.act(GX.doplan.bind(j)), 0, 19, "" if p.left <= 0 else "%s үлдэнэ" % GS.tm(p.left), p.txt == ""); return 0

# ---- a building that is being built
func site(k: String) -> void: sk = k; w.ask("site")
func _site(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); if not GX.sites.has(sk): return 0
	var q: Dictionary = GX.sites[sk]; var t := maxf(0, q.end - GX.now()); var n: String = GS.D.bld[sk].n; c.fit(GS.pic(sk), Rect2(18, 14, 104, 78)); c.tx(Kit.TI, n, 136, 32, c.fpx(Kit.TI, n, 20, S.x - 154), Kit.GLD); c.tx(Kit.B9, GS.tm(t), 136, 59, 20, Color.WHITE); c.bar(Rect2(138, 80, S.x - 158, 10), 1 - t / maxf(1, q.end - q.start)); var hw := (S.x - 43) / 2; var a := GS.rush_cost(t)
	c.btn(Rect2(18, S.y - 72, hw, 56), "Хурдасгагч", speed.bind("s:" + sk), 1, 17); c.btn(Rect2(25 + hw, S.y - 72, hw, 56), "Шууд дуусгах", func(): GX.site_rush(sk); w.unsheet(), 0, 17, "%d Алт" % a if a else "Үнэгүй", false, "", "i_alt" if a else ""); return 0
