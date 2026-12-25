extends HPage
# Даалгавар: the main quest, the campaign, a fitting enemy and the side quests; the day; the week.
const PIC := {met = "u_e_met", honi5 = "u_e_herd", hero1 = "u_g_hbox", tat1 = "u_e_war", sell1 = "i_gold", ord1 = "u_e_ord", trp20 = "u_e_trp", trp100 = "u_e_trp", trp300 = "u_e_trp", gear1 = "u_e_gear", wsq1 = "u_e_wsq", res1 = "u_e_rs", nd1 = "u_e_nd", tup1 = "u_em_medal", sch1 = "u_rl_scroll5", heal1 = "u_e_sick", hlv5 = "u_rl_scroll5", hlv10 = "u_rl_scroll5", clan1 = "u_flag0", ta1 = "u_e_ta", wm1 = "u_em_map", herem1 = "u_em_ger",
	tat = "u_e_war", won = "u_e_won", win = "u_em_cup", trp = "u_e_trp", hro = "u_hp_boorchu", hlv = "u_rl_scroll5", hst = "u_em_star", gear = "u_e_gear", rs = "u_e_rs", ta = "u_e_ta", wm = "u_e_wm", wk = "u_e_wk", camp = "u_e_camp", sell = "i_gold", ord = "u_e_ord", wsq = "u_e_wsq", herd = "u_e_herd", col = "u_em_bag", nd = "u_e_nd", up = "u_em_ger"}
const TO := {honi5 = "mal", hero1 = "summon", tat1 = "dain", sell1 = "agh", ord1 = "orders", trp20 = "trn:hureo", trp100 = "trn:hureo", trp300 = "trn:hureo", gear1 = "gear", wsq1 = "cehuud", res1 = "res", nd1 = "naadam", tup1 = "trn:hureo", sch1 = "school", heal1 = "hosp", hlv5 = "school", hlv10 = "school", clan1 = "guild", ta1 = "arena", herem1 = "herem",
	tat = "dain", won = "dain", win = "dain", trp = "trn:hureo", hro = "summon", hlv = "school", hst = "hero", gear = "gear", rs = "res", ta = "arena", camp = "camp", sell = "agh", ord = "orders", wsq = "cehuud", herd = "mal", nd = "naadam", up = "barilga"}
var more := false
func has(k: String) -> bool: return k == "quests"
func title(_k: String) -> String: return "Даалгавар"
func bg(_k: String) -> String: return "quest"
func enter(_k: String) -> void:
	more = false; 	HC.open(); HQ.open(); var d := HQ.dots(); if not tab.has("quests"): tab.quests = 0 if d[0] else 1 if d[1] else 2 if d[2] else 0
func header(c: Kit, k: String, r: Rect2) -> void: tabs(c, k, r, ["Даалгавар", "Өдөр бүр", "7 хоног"], HQ.dots().map(func(n): return n > 0), 110); alt(c, r.end.x, r.position.y + 23)
func layout(k: String, r: Rect2) -> Array:
	var a := roundf(r.size.x * 0.43); var L := Rect2(r.position, Vector2(a, r.size.y + (6 if t(k) == 0 else 0))); var R := Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y + 6)
	match t(k):
		0: return [[L, _main], [R, _side]]
		1: return [[Rect2(r.position, Vector2(r.size.x * 0.55, r.size.y)), _day], [Rect2(r.position.x + r.size.x * 0.55 + 7, r.position.y, r.size.x * 0.45 - 7, r.size.y), _more]]
	return [[r, _week]]
func map() -> void:
	if WG.here(): w.shut(); WG.map(w.main)
	else: w.open("dain", "quests")
func walk(id: String) -> Callable:
	if id in ["wm", "wm1", "wk"]: return map
	if id in ["met", "col"]: return func() -> void: w.shut(); GS.say("Тосгонд Мөнлиг өвгөнийг дар" if id == "met" else "Барилга, мал дээрх бөмбөлгийг дар")
	return go(TO[id])
func build_go(q: Dictionary) -> Callable:
	if q.ty == "x": return walk(q.id)
	var k: String = q.k if q.ty == "b" else "ger"; if GS.lv(k) < 1: return go("barilga")
	if q.ty == "g" and GS.low().size(): return go("bld:" + GS.low()[0])
	return go("bld:" + k)
func prog(c: Kit, x: float, y: float, W: float, v: float, g: float, px := 13.0) -> void:  # bar with its numbers at the end
	var s := "%s/%s" % [GS.f(minf(v, g)), GS.f(g)]; var n := c.tw(Kit.B9, s, px) + 8; c.bar(Rect2(x, y - 6, W - n, 12), minf(1, v / g)); c.tx(Kit.B9, s, x + W, y, px, Color.WHITE, 1)
func pay(c: Kit, L: Array, x: float, y: float, W: float, px := 14.0, a := -1) -> void:  # prizes in one line, smaller when there are many
	var n := 0.0; for q in L: n += 22 + 4 + c.tw(Kit.B9, HU.K(q[1]), px) + 10
	var k := minf(1, W / n); var P := []; for q in L: P += [[HU.pic(q), 22 * k], [Kit.B9, HU.K(q[1]), px * k, Color.WHITE]]
	c.row(P, x, y, 4.5 * k, a)
func _main(c: Kit) -> float:
	var S := c.size; var W := S.x; var q := HQ.cur(); var y := 0.0
	if q.is_empty(): c.panel(Rect2(0, 0, W, 120)); c.tx(Kit.TI, "Бүх гол даалгавар дууслаа", W / 2, 60, 19, Kit.GLD, 0); y = 126
	else:
		var v := HQ.val(q); var ok: bool = v >= q.g; var St: Array = [] if ok else HQ.steps(q); var p := Rect2(18, 36, 74, 66)
		var ly := 116.0; var sl := []; for z in St: var g := c.lines(Kit.B7, z, 13.5, W - 62); sl.append([ly, g]); ly += g.size() * 17 + 5
		var H := ly + 78 + (2 if ok else 0); c.panel(Rect2(0, 0, W, H)); if ok: c.ring(Rect2(1, 1, W - 2, H - 2), 2.5, Color("ffe08a"), 9)
		c.tile(p, 1.5, Color("c99a4a")); c.fit(PIC.get(q.id, "") if q.ty == "x" else GS.pic(q.k if q.ty == "b" else "ger"), p.grow(-4))
		c.tx(Kit.B8, "Даалгавар биеллээ!" if ok else "Одоо үүнийг хий", 20, 23, 14, Kit.GRN if ok else Y8); c.tx(Kit.B7, "%d / %d" % [HQ.mc.size() + 1, HQ.L.size()], W - 20, 23, 13, Kit.SM, 1)
		c.para(Kit.TI, q.t, 104, 38, 19 if q.t.length() < 34 else 16.5, W - 122, Color.WHITE, -1, 1.15); prog(c, 104, 94, W - 122, v, q.g)
		for i in sl.size():
			c.dot(Vector2(30, sl[i][0] + 8), 9.5, Color("ffcf6a")); c.tx(Kit.B8, str(i + 1), 30, sl[i][0] + 8, 12.5, Color("3a1d04"), 0, false); for j in sl[i][1].size(): c.tx(Kit.B7, sl[i][1][j], 46, sl[i][0] + 8 + j * 17, 13.5, Kit.CRM)
		pay(c, HQ.list(q.r), 20, ly + 8, W - 40); c.btn(Rect2(18, ly + 22, W - 36, 44), "Шагналаа авах" if ok else "Явцыг харах" if St[0].contains("байна") else "Хийх газар руу очих", w.act(HQ.take) if ok else build_go(q), 0 if ok else 1, 17); y = H + 6
		var n := HQ.next(1); if n.size(): c.box(Rect2(0, y, W, 30), Color("120804a8"), 1, Color("c99a4a44"), 9); var s: String = "Дараагийнх: " + n[0]; c.tx(Kit.B7, s, 12, y + 15, c.fpx(Kit.B7, s, 13, W - 24), Kit.SM); y += 36
	var ci := HQ.ccur(); if ci >= 0:
		var dn := HQ.cdone(ci); var ns: int = HQ.D.cs[ci]; var v := ns if dn else mini(ns, CP.cleared(ci) if CP.D.size() else 3)
		y = card(c, y, "u_e_camp", "Түүхэн аян · %d / %d" % [ci + 1, HQ.D.camp.size()], HQ.D.camp[ci] + " аймгийг нэгтгэх", HQ.list(HQ.crw(ci)), v, ns, dn, HQ.ctake, go("camp"))
	if HQ.tg.size():
		var e: Dictionary = HQ.tg.e; var dn := HQ.tdone(); if not dn and (WG.army() < 100 or WG.power() < WG.str_of(e) * 0.8): return card(c, y, "u_e_trp", "Цэргээ бэлд", "Цэрэг сургаж, хүчээ өсгө", [], mini(100, WG.army()), 100, false, Callable(), go("trn:hureo"))
		var p := WG.str_of(e); var me := WG.power(); y = card(c, y, "u_em_tgt", "Тохирох дайсан", HQ.tname(e), HQ.list(HQ.trw()), me, p, dn, HQ.ttake, walk("wm"), func(): HQ.tg = HQ.pick_tg(e.id))
	return y
func card(c: Kit, y: float, p: String, a: String, b: String, L: Array, v: float, g: float, ok: bool, take: Callable, to: Callable, other := Callable()) -> float:
	var W := c.size.x; var H := 152.0; c.panel(Rect2(0, y, W, H)); c.fit(p, Rect2(18, y + 18, 52, 52)); c.tx(Kit.B8, a, 82, y + 27, 13, Y8); c.tx(Kit.B9, b, 82, y + 48, c.fpx(Kit.B9, b, 16.5, W - 100), Color.WHITE)
	if other.is_valid(): c.row([["u_em_sw", 16], [Kit.B8, "%s · Таны хүч" % GS.f(g), 13, Kit.CRM], [Kit.B9, GS.f(v), 13, Kit.GRN if v >= g else Kit.RED]], 82, y + 69, 5, -1)
	else: prog(c, 82, y + 69, W - 100, v, g)
	pay(c, L, 20, y + 91, W - 40, 13)
	if ok: c.btn(Rect2(18, y + 104, W - 36, 38), "Шагнал авах", w.act(take), 0, 16)
	elif other.is_valid(): c.btn(Rect2(18, y + 104, W * 0.6 - 22, 38), "Очих", to, 1, 16); c.btn(Rect2(W * 0.6 + 2, y + 104, W * 0.4 - 20, 38), "Өөр", w.act(other), 1, 16)
	else: c.btn(Rect2(18, y + 104, W - 36, 38), "Очих", to, 1, 16)
	return y + H + 6
func _side(c: Kit) -> float:
	var W := c.size.x; var a := HQ.side(); var y := 0.0; var go2: Array = a[1].map(func(s): return [HQ.sval(s) / float(s.T[HQ.sc[s.id]]), s]); go2.sort_custom(func(p, q): return p[0] > q[0]); var B: Array = go2.map(func(z): return z[1])
	if HQ.bag(0).size() > 1: every(c, 0, Rect2(0, 0, W, 46)); y = 52
	for j in 2:
		var L: Array = a[0] if j == 0 else B if more else B.slice(0, 4); if L.is_empty(): continue
		c.tx(Kit.TI, "Шагнал чинь бэлэн" if j == 0 else "Бас хийж болно", 8, y + 13, 17, Kit.GLD); if j == 0: c.tx(Kit.B8, str(L.size()), W - 8, y + 13, 14, Kit.CRM, 1)
		y += 27
		for s in L:
			var i: int = HQ.sc[s.id]; var g: int = s.T[i]; var v := HQ.sval(s); var h := 62.0 if j == 0 else 76.0; var o := 0.0 if j == 0 else 16.0
			c.tile(Rect2(0, y, W, h), 1.6 if j == 0 else 1.0, Color("ffd24a") if j == 0 else Color("c99a4a77"), 10); c.fit(PIC[s.id], Rect2(8, y + h / 2 - 22, 44, 44)); var X := W - 60 - 108
			c.tx(Kit.B8, s.t[i], 60, y + 14, c.fpx(Kit.B8, s.t[i], 15, X), Color.WHITE); if j: var z := HQ.how(s.id); c.tx(Kit.B7, z, 60, y + 31, c.fpx(Kit.B7, z, 12.5, X), Kit.SM)
			prog(c, 60, y + 31 + o, X, v, g, 12); pay(c, HQ.list(HQ.srw(s, i)), 60, y + 49 + o - (1 if j else 0), X, 12)
			c.btn(Rect2(W - 98, y + h / 2 - 21, 92, 42), "Авах" if j == 0 else "Очих", w.act(HQ.stake.bind(s)) if j == 0 else walk(s.id), 0 if j == 0 else 1, 16); y += h + 6
	if B.size() > 4: c.btn(Rect2(0, y, W, 42), "Хураах" if more else "Бусад %d даалгаврыг харах" % (B.size() - 4), w.act(func(): more = not more), 1, 15); y += 48
	if a[2] and (more or B.size() <= 4): c.row([["u_em_lock", 17], [Kit.B7, "Гол гэр Lv %d-аас өөр %d даалгавар нээгдэнэ" % [a[3], a[2]], 14, Kit.CRM]], W / 2, y + 14, 6); y += 32
	return y
func every(c: Kit, p: int, r: Rect2) -> void: c.btn(r, "Бүх шагналыг авах (%d)" % HQ.bag(p).size(), HQ.all.bind(p), 0, 16)
func rows(c: Kit, y0: float, L: Array, H: float, val: Callable, got: Callable, prize: Callable, take: Callable) -> void:
	var W := c.size.x; var i := 0
	for q in L:
		var y := y0 + i * H; var v: int = val.call(q); var g: int = q[2]; var ok: bool = v >= g; var s: String = q[1] % GS.f(g) if q[1].contains("%s") else q[1]; if i: c.flat(Rect2(18, y - 0.5, W - 36, 1), Color("c99a4a44"))
		c.fit(PIC[q[0]], Rect2(18, y + H / 2 - 18, 36, 36)); var X := W - 62 - 146; c.tx(Kit.B8, s, 62, y + H / 2 - 9, c.fpx(Kit.B8, s, 15.5, X), Color.WHITE); prog(c, 62, y + H / 2 + 10, X, v, g, 12.5); c.hit(Rect2(12, y, W - 160, H), walk(q[0]))
		var b := Rect2(W - 136, y + (H - minf(40, H - 5)) / 2, 122, minf(40, H - 5))
		if got.call(q): c.row([[Kit.B9, "✓ Авсан", 15, Kit.GRN]], b.get_center().x, b.get_center().y, 4)
		elif ok: var r: Array = prize.call(q); c.btn(b, HU.K(r[0][1]), w.act(take.bind(q)), 0, 16, "", false, "", HU.pic(r[0]))
		else: var r: Array = prize.call(q); c.row([[HU.pic(r[0]), 21], [Kit.B9, HU.K(r[0][1]), 15.5, Color("d8c7a0")]], b.get_center().x, b.get_center().y, 5)
		i += 1
func chest(c: Kit, y: float, H: float, p: String, L: Array, ok: bool, got: bool, f: Callable) -> void:
	var W := c.size.x; c.flat(Rect2(18, y, W - 36, 1), Color("c99a4a88")); c.fit(p, Rect2(16, y + 5, 56, H - 10), Color(0.6, 0.6, 0.6) if got else Color.WHITE)
	pay(c, L, 80, y + H / 2, W - 80 - 146, 14.5); c.btn(Rect2(W - 136, y + (H - 44) / 2, 122, 44), "Нээсэн" if got else "Нээх" if ok else "Авдар", w.act(f), 0, 17, "", got or not ok)
func _day(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); c.tx(Kit.TI, "Өдрийн даалгавар", 20, 23, 18, Kit.GLD); var B := 58.0; rows(c, 38, HQ.D.dq, (S.y - 38 - B - 8) / 5, func(q): return HQ.dgo(q[0]), func(q): return HQ.day.cl.has(q[0]), HQ.drw, HQ.dtake)
	chest(c, S.y - B - 8, B, "u_g_chest", [["gold", 300 * HQ.ger()], ["alt", 5], ["stn", 10], ["rel", 1, 1]], HQ.day.cl.size() >= 5, HQ.day.box, HQ.dbox); return 0
func _more(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); c.tx(Kit.TI, "Нэмэлт 3", 20, 23, 18, Kit.GLD); if HQ.bag(1).size() > 1: every(c, 1, Rect2(S.x - 200, 6, 188, 36))
	var B := 62.0; rows(c, 40, HQ.day.pk, (S.y - 40 - B - 8) / 3, func(q): return HQ.dgo(q[0]), func(q): return HQ.day.xl.has(q[0]), func(_q): return HQ.xrw(false), HQ.xtake.bind(false))
	chest(c, S.y - B - 8, B, "u_em_gift", HQ.xbr(false), HQ.day.xl.size() >= 3, HQ.day.xb, HQ.xbox.bind(false)); return 0
func _week(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); c.tx(Kit.TI, "7 хоногийн даалгавар", 20, 24, 19, Kit.GLD); var ev := HQ.bag(2).size() > 1; if ev: every(c, 2, Rect2(S.x - 236, 5, 224, 36))
	c.row([["u_em_time", 17], [Kit.B7, "Шинэчлэгдэхэд %s" % HQ.wleft(), 14, Kit.CRM]], S.x - (250 if ev else 20), 24, 6, 1); var B := 60.0
	rows(c, 40, HQ.WEEK, (S.y - 40 - B - 8) / 5, func(q): return HQ.dgo(q[0], true), func(q): return HQ.wk.cl.has(q[0]), func(_q): return HQ.xrw(true), HQ.xtake.bind(true)); chest(c, S.y - B - 8, B, "u_em_cup", HQ.xbr(true), HQ.wk.cl.size() >= 5, HQ.wk.box, HQ.xbox.bind(true)); return 0
