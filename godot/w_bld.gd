extends Page
# Buildings: one window for any building, the main ger, the small gers / fields / wood shops as groups, the building list.
const BGS := {market = "trade", orders = "trade", healer = "life", school = "army", tower = "army", hashaa = "mal", mahcex = "mal", naadamring = "summer", ovoo = "steppe", tarialan = "field", temple = "khan", suvarga = "khan", hushuu = "khan", khk = "khan", lsm = "khan", hsm = "khan"}
const GRP := {ger = ["Жижиг гэр", ["ger2", "ger3", "ger4", "ger5"]], tar = ["Тариалан", ["tarialan", "tarialan2", "tarialan3", "tarialan4", "tarialan5"]], mod = ["Модны цех", ["modcex", "modcex2", "modcex3", "modcex4", "modcex5"]]}
const TABS := [["life", "Нутаг"], ["fac", "Цех"], ["army", "Цэрэг"], ["stat", "Дурсгал"]]
var tab := "life"; var more := false; var qtext := ""; var qyes := ""; var qdo := Callable(); var info := ""
func has(k: String) -> bool: return k in ["barilga", "ask", "info", "herem", "hlog"] or k.begins_with("bld:") or k.begins_with("grp:")
func enter(_k: String) -> void: more = false
func b(k: String) -> String: return k.substr(4)
func title(k: String) -> String:
	if k == "barilga": return "Барилга"
	if k == "herem": return "Хэрэм"
	if k.begins_with("grp:"): return GRP[b(k)][0]
	return "Гол гэр" if b(k) == "ger" else "Жижиг гэр" if b(k) in GS.GERS else GS.D.bld[b(k)].sn
func bg(k: String) -> String: return BGS.get(b(k).rstrip("2345"), "build") if k.begins_with("bld:") else "army" if k == "herem" else "build"
func live(k: String) -> bool: return wl().fx != null if k == "herem" else GS.upg.size() + GX.sites.size() > 0 if not k.begins_with("bld:") else GS.upg.has(b(k))
func header(c: Kit, k: String, r: Rect2) -> void:
	if k == "barilga":
		var tw := minf(104, (r.size.x - 112) / 4 - 4); var x := r.position.x + 8
		for t in TABS:
			c.btn(Rect2(x, r.position.y + 3, tw, 40), t[1], w.act(func(): tab = t[0]; w.panes[-1].off = 0.0; w.panes[-1].place()), 0 if tab == t[0] else 1, 14.5)
			if cards(t[0]).any(func(q): return q[0] == "k" and GS.lack(q[1]) == ""): c.dot(Vector2(x + tw - 8, r.position.y + 6), 6.5, Color("2a0b05")); c.dot(Vector2(x + tw - 8, r.position.y + 6), 5, Color("e0301c"))
			x += tw + 4
		c.row([["i_gold", 25], [Kit.B9, GS.cn(GS.res.gold), 17, Color("ffe08a")]], r.end.x - 4, r.position.y + 23, 5, 1)
	elif k.begins_with("bld:"): lvl(c, r, GS.lv(b(k)))
	elif k == "herem" and wl().lv: lvl(c, r, wl().lv)

func layout(k: String, r: Rect2) -> Array:
	if k == "ask": var z := Rect2(r.get_center() - Vector2(190, 82), Vector2(380, 164)); return [[z, _ask]]
	if k == "info": var z := Rect2(r.get_center() - Vector2(200, 90), Vector2(400, 180)); return [[z, _info]]
	if k == "hlog": var z := Rect2(r.get_center() - Vector2(210, 150), Vector2(420, 300)); return [[z, _hlog]]
	if k == "herem": var a := roundf(r.size.x * 0.46); return [[Rect2(r.position, Vector2(a, r.size.y)), _wall], [Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y), _wall_up]]
	if k == "barilga": return [[Rect2(r.position, Vector2(252, r.size.y)), _side], [Rect2(r.position.x + 260, r.position.y, r.size.x - 260, r.size.y + 6), _list]]
	if k.begins_with("grp:"): return [[Rect2(r.position, Vector2(r.size.x, r.size.y + 6)), _group.bind(b(k))]]
	var a := roundf(r.size.x * 0.43); var q := b(k); var L := Rect2(r.position, Vector2(a, r.size.y)); var R := Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y)
	if q in GS.GERS: return [[L, _home.bind(q)], [R, _raise.bind(q)]]
	return [[L, _what.bind(q)], [R, _raise.bind(q)]]

# ---- left: what it is
func _what(c: Kit, k: String) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var E := GS.eff(k, GS.lv(k)); var F := GS.eff(k, GS.lv(k) + 1) if GS.lv(k) < GS.D.maxb else E; var eh := E.size() * 31.0 + (8 if E.size() else 0)
	c.fit(GS.pic(k), Rect2(24, 18, S.x - 48, S.y - 38 - eh)); var y := S.y - 17 - eh + 14
	c.im("rb_info", Rect2(S.x - 44, 12, 32, 32), Color(1.2, 1.2, 1.2) if c.hit(Rect2(S.x - 52, 4, 48, 48), tell.bind(k)) else Color.WHITE)
	for i in E.size():
		var P := [[Kit.B8, E[i][0], 15.5, Kit.CRM], [Kit.B9, E[i][1], 19, Color.WHITE]]
		if i < F.size() and F[i][1] != E[i][1]: P += [[Kit.B9, "➜", 17, Color("ffd770")], [Kit.B9, F[i][1], 19, Kit.GRN]]
		c.row(P, S.x / 2, y, 8); y += 31
	return 0
func tell(k: String) -> void: info = k; w.ask("info")
func _info(c: Kit) -> float:
	if info == "herem": return _winfo(c)
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); c.tx(Kit.TI, GS.D.bld[info].n, S.x / 2, 30, 21, Kit.GLD, 0); c.para(Kit.B7, GS.D.bld[info].d, 24, 52, 15, S.x - 48, Kit.CRM, 0, 1.4); return 0
func _home(c: Kit, k: String) -> float:
	var S := c.size; var H := S.y - 55; c.panel(Rect2(0, 0, S.x, H)); var P := GS.people(); var left: int = P.t; var gl: int = P.g; var wi := 0; var n := 0; var g := 0; var cp := GS.hm(k, GS.lv(k))
	for q in GS.GERS:
		if GS.lv(q) < 1: continue
		n = mini(GS.hm(q, GS.lv(q)), left); g = mini(n, gl)
		if q == k: break
		left -= n; gl -= g; wi += n - g
	c.fit(GS.pic(k), Rect2(24, 14, S.x - 48, H - 118)); c.row([[Kit.B9, "%d / %d" % [n, cp], 28, Color.WHITE], [Kit.B8, "хүн", 17, Kit.GLD]], S.x / 2, H - 84)
	var fw := minf(36, (S.x - 40) / cp); var x := S.x / 2 - fw * cp / 2
	for i in cp: c.face(i if i < g else wi + i - g, Rect2(x + i * fw + 1.5, H - 58, fw - 3, fw - 3), i < g, i >= n)
	var hw := (S.x - 8) / 3; var A := [["Ажилчид", "wk"], ["Гэр бүл", "fam"], ["Барилга", "barilga"]]
	for i in 3: c.btn(Rect2(i * (hw + 4), S.y - 48, hw, 46), A[i][0], go(A[i][1]), 1, 15.5)
	return 0

# ---- right: the next level, everything on one panel
func _raise(c: Kit, k: String) -> float:
	var S := c.size; var L := GS.lv(k); var extra := acts(k); var H := S.y - (55 if extra.size() else 0); c.panel(Rect2(0, 0, S.x, H)); var low := GS.low() if k == "ger" else []; var x := 22.0; var W := S.x - 44
	if extra.size():
		var ew := (S.x - 7 * (extra.size() - 1)) / extra.size(); for i in extra.size(): c.btn(Rect2(i * (ew + 7), S.y - 48, ew, 46), extra[i][0], extra[i][1], 1, 17)
	if GS.upg.has(k):
		var u: Dictionary = GS.upg[k]; var t: float = u.end - GS.now(); c.tx(Kit.TI, "Lv %d болж байна" % (L + 1), S.x / 2, H * 0.24, 24, Kit.GLD, 0); c.tx(Kit.B9, GS.T(t), S.x / 2, H * 0.40, 26, Color.WHITE, 0)
		c.bar(Rect2(x + 10, H * 0.53, W - 20, 16), 1.0 - t / maxf(1, u.end - u.start)); var sw := W * 0.42
		c.btn(Rect2(x, H - 82, sw, 62), "Хурдасгагч", w.find("spd").speed.bind("b:" + k), 1, 17); c.btn(Rect2(x + sw + 7, H - 82, W - sw - 7, 62), "Шууд дуусгах", rush.bind(k), 0, 20, price(GS.rush_cost(t)), false, "", "i_alt" if GS.rush_cost(t) else ""); return 0
	if L >= GS.D.maxb: c.tx(Kit.TI, "Дээд түвшин", S.x / 2, H / 2, 26, Kit.GLD, 0); return 0
	c.tx(Kit.TI, "Lv %d болгох" % (L + 1), x, 34, 23, Kit.GLD); c.row([["e_hammer", 20], [Kit.B9, "%d/%d" % [GS.upg.size(), GS.upq()], 17, Color.WHITE if GS.upg.size() < GS.upq() else Kit.RED]], S.x - x, 34, 5, 1)
	if low.size():
		c.row([[Kit.B9, str(low.size()), 18, Kit.ORG], [Kit.B8, "барилгаа Lv %d болго" % L, 16, Kit.CRM]], x, 61, 6, -1); var N := 8; var g := 6.0; var gw := (W - g * 3) / 4; var gh := (H - 78 - 76 - g) / 2
		for i in mini(N, low.size()):
			var r := Rect2(x + (i % 4) * (gw + g), 78 + (i / 4) * (gh + g), gw, gh); c.tile(r); var q: String = low[i]
			if i == N - 1 and low.size() > N: c.hit(r, go("barilga")); c.tx(Kit.B9, "+%d" % (low.size() - N + 1), r.get_center().x, r.get_center().y, 20, Color("ffd770"), 0); break
			c.hit(r, go("bld:" + q)); c.fit(GS.pic(q), Rect2(r.position + Vector2(6, 4), Vector2(gw - 12, gh - 23))); c.tag(Rect2(r.position + Vector2(3, 3), Vector2(24, 18)), str(GS.lv(q)), 12)
			var nm: String = "Ахиж байна" if GS.upg.has(q) else GS.D.bld[q].sn; c.tx(Kit.B8, nm, r.get_center().x, r.end.y - 10, c.fpx(Kit.B8, nm, 12.5, gw - 6), Kit.GRN if GS.upg.has(q) else Kit.CRM, 0)
		c.btn(Rect2(x, H - 72, W, 54), "Дараагийн барилга", go("bld:" + low[0]), 0, 20); return 0
	var bl := GS.block(k); var y := 56.0
	if k in GS.GERS:
		for i in range(L + 1, 26): if GS.hm(k, i) > GS.hm(k, L): c.row([[Kit.B8, "Lv %d:" % i, 15, Kit.CRM], [Kit.B9, "+%d хүн" % (GS.hm(k, i) - GS.hm(k, L)), 17, Kit.GRN]], x, 62, 7, -1); y = 76.0; break
	if bl == "Судалгаа": c.tx(Kit.B8, "Судалгаагаар ахина", S.x / 2, H * 0.45, 18, Kit.ORG, 0); c.btn(Rect2(x, H - 84, W, 64), "Судалгаа", go("res"), 0, 21); return 0
	var C := GS.costs(k); c.coststile(C, Rect2(x, y, W, H - y - 94))
	if bl: c.btn(Rect2(x, H - 82, W, 62), "Гол гэр Lv %d" % (L + 1), go("bld:ger"), 0, 21, "Эхлээд гэрээ ахиулна", "Хамт" in bl); return 0
	var ok := GS.lack(k) == ""; var rc := GS.rush_cost(GS.up_time(k)); var gw := W * 0.34
	c.btn(Rect2(x, H - 82, gw, 62), "Шууд", now.bind(k), 1, 19, price(rc), not ok, "", "i_alt" if rc else ""); c.btn(Rect2(x + gw + 7, H - 82, W - gw - 7, 62), "Ахиулах", w.act(GS.upgrade.bind(k)), 0, 22, GS.T(GS.up_time(k)), not ok)
	return 0
func price(n: int) -> String: return "%d Алт" % n if n else "Үнэгүй"
func begin(k: String) -> void:
	var no := GX.bwhy(k); if no == "": no = GX.black(k)
	if no: GS.say(no); return
	w.shut(); w.main.place.begin(k, false)
func move(k: String) -> void: w.shut(); w.main.place.begin(k, true)
func acts(k: String) -> Array: return acts1(k) + ([["Зөөх", move.bind(k)]] if GX.placed.has(k) and not GX.sites.has(k) else [])
func acts1(k: String) -> Array:
	var g := k.rstrip("2345")
	if g in ["tarialan", "modcex"]: return [["Ажилчид", go("wk")], ["Бүгд", go("grp:" + ("tar" if g == "tarialan" else "mod"))]]
	if k in GS.GERS: return []
	if k == "horgo": return [["Агуулах нээх", go("agh")]]
	if k in GS.WS: return [["Цех нээх", go("cex:" + k)]]
	if k in ["hureo", "yard", "stable", "range"]: return [["Цэрэг сургах", go("trn:" + k)]]
	if k == "healer": return [["Эмнэлэг", go("hosp")]]
	if k == "orders": return [["Захиалга", go("orders")]]
	if k == "market": return [["Зах нээх", go("market")]]
	if k == "hashaa": return [["Мал", go("mal")]]
	if k == "school": return [["Баатар сургах", go("school")]]
	if k == "mahcex": return [["Мал нядлах", go("butch")]]
	if k == "smith": return [["Зэвсэг хийх", go("gear")]]
	return []
func now(k: String) -> void:
	var c := GS.rush_cost(GS.up_time(k)); var f := func(): if GS.upgrade(k): GS.rush(k)
	if c == 0: f.call(); w.redraw()
	else: confirm("%s Lv %d-г шууд дуусгах уу?" % [GS.D.bld[k].n, GS.lv(k) + 1], "%d Алт" % c, f)
func rush(k: String) -> void:
	var c := GS.rush_cost(GS.upg[k].end - GS.now()); if c == 0: GS.rush(k); w.redraw()
	else: confirm("Шууд дуусгах уу?", "%d Алт" % c, GS.rush.bind(k))
func confirm(t: String, y: String, f: Callable) -> void: qtext = t; qyes = y; qdo = f; w.ask("ask")
func _ask(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); var L := c.lines(Kit.B8, qtext, 18, S.x - 50); c.para(Kit.B8, qtext, 25, 48 - L.size() * 12.0 + 4, 18, S.x - 50, Kit.WH, 0, 1.3)
	c.btn(Rect2(18, S.y - 72, S.x / 2 - 22, 56), "Болих", w.unsheet, 1, 18); c.btn(Rect2(S.x / 2 + 4, S.y - 72, S.x / 2 - 22, 56), qyes, func(): w.unsheet(); qdo.call(); w.redraw(), 0, 19); return 0

# ---- the list
func cards(t: String) -> Array:
	var o := []
	for q in GS.D.cards[t]:
		var m: String = q.oc; if "bld:ger'" in m: continue
		if "grp:" in m: o.append(["g", m.get_slice("grp:", 1).get_slice("'", 0), q])
		elif "bld:" in m: o.append(["k", m.get_slice("bld:", 1).get_slice("'", 0), q])
		else: o.append(["x", "", q])
	return o
func _side(c: Kit) -> float:
	var S := c.size; var H := S.y - 60; var L := GS.lv("ger"); var r := Rect2(0, 0, S.x, H); var t := c.pick("win/bg_steppe"); var ts := Vector2(1024, 574); c.hit(r, go("bld:ger")); var tw := ts.y * S.x / H
	if t: c.tex(t, r.grow(-3), Color(0.62, 0.6, 0.58), Rect2((ts.x - tw) / 2, 0, tw, ts.y))
	c.nine("h_frm", r, 50.4, 22, false)
	c.fit(GS.pic("ger"), Rect2(20, 50, S.x - 40, H - 132)); c.tx(Kit.TI, "Гол гэр", 22, 30, 23, Kit.GLD); c.tx(Kit.B9, "Lv %d" % L, S.x - 22, 30, 18, Color.WHITE, 1)
	if GS.upg.has("ger"): c.tx(Kit.B9, GS.T(GS.upg.ger.end - GS.now()), S.x / 2, H - 78, 18, Color("ffd770"), 0)
	else: var no := GS.lack("ger"); c.tx(Kit.B8, no if no not in ["", "max"] else "", S.x / 2, H - 76, c.fpx(Kit.B8, no, 14, S.x - 36), Kit.WH, 0)
	c.btn(Rect2(20, H - 62, S.x - 40, 46), "Нээх", go("bld:ger"), 0, 18)
	c.panel(Rect2(0, S.y - 54, S.x, 54), 18); c.row([["e_hammer", 19], [Kit.B9, "%d/%d" % [GS.upg.size(), GS.upq()], 16, Color.WHITE], ["", 0], ["rb_ger", 24], [Kit.B9, str(GS.people().w), 16, Color.WHITE], ["", 0], ["i_gold", 18], [Kit.B9, "%d%%" % roundi(GS.sell_mult() * 100), 16, Color.WHITE]].filter(func(p): return p[0] != ""), S.x / 2, S.y - 27, 9)
	return 0
func card(c: Kit, r: Rect2, nm: String, pic: String, lv: int, tx: String, col: Color, up: bool, bt: String, gold: bool, open: Callable, act: Callable, nw := false) -> void:
	c.panel(r, 18); c.hit(r, open); var W := r.size.x; var cx := r.get_center().x; var a := 44.0 if lv else 13.0; var b := 36.0 if up else 13.0; var F := W - a - b  # room between the level tag and the arrow
	var L := PackedStringArray([nm]); var px := c.fpx(Kit.TI, nm, 16, F)
	if px < 13: L = c.lines(Kit.TI, nm, 15, F); px = 15.0; for q in L: px = minf(px, c.fpx(Kit.TI, q, 15, F))
	for i in L.size():
		var h := c.tw(Kit.TI, L[i], px) / 2; c.tx(Kit.TI, L[i], clampf(cx, r.position.x + a + h, r.end.x - b - h), r.position.y + 24 + i * 16 - (L.size() - 1) * 4, px, Kit.GLD, 0)
	c.fit(pic, Rect2(r.position + Vector2(18, 42), Vector2(W - 36, r.size.y - 122))); c.tx(Kit.B7, tx, cx, r.end.y - 66, c.fpx(Kit.B7, tx, 13.5, W - 26), col, 0)
	if lv: c.tag(Rect2(r.position + Vector2(9, 9), Vector2(32, 25)), str(lv))
	if nw: c.box(Rect2(r.end.x - 58, r.position.y - 2, 50, 21), Color("d3301f"), 1.5, Color("ffd9a0"), 6); c.tx(Kit.B9, "Шинэ", r.end.x - 33, r.position.y + 8.5, 11.5, Color.WHITE, 0, false)
	elif up: var q := Vector2(r.end.x - 22, r.position.y + 21); c.dot(q, 12, Color("eaffd0")); c.dot(q, 10.5, Color("43a02c")); c.tx(Kit.B9, "↑", q.x, q.y, 15, Color.WHITE, 0, false)
	if bt: c.btn(Rect2(r.position.x + 13, r.end.y - 54, W - 26, 41), bt, act, 0 if gold else 1, 15)
func one(c: Kit, r: Rect2, k: String, nm: String, pic := "") -> void:
	var L := GS.lv(k); if pic == "": pic = GS.pic(k)
	if GX.sites.has(k): var s: Callable = w.find("site").site.bind(k); card(c, r, nm, pic, 0, GS.T(GX.sites[k].end - GS.now()), Color("ffd770"), false, "Түргэсгэх", true, s, s); return
	if not GX.placed.has(k):
		var no := GX.bwhy(k); if no: card(c, r, nm, pic, 0, no, Kit.ORG, false, "", false, func(): GS.say(no), Callable()); return
		var C := GX.bcost(k); no = GX.black(k); var t := " · ".join(PackedStringArray(C.keys().map(func(q): return "%s %s" % [GS.f(C[q]), {gold = "зоос", wood = "мод", stone = "чулуу"}[q]])))
		card(c, r, nm, pic, 0, no if no else t, Color("ffb98f") if no else Kit.CRM, false, "Барих", no == "", begin.bind(k), begin.bind(k)); return
	if GS.upg.has(k): card(c, r, nm, pic, L, GS.T(GS.upg[k].end - GS.now()), Color("ffd770"), false, "Түргэсгэх", true, go("bld:" + k), rush.bind(k)); return
	var no := GS.lack(k); card(c, r, nm, pic, L, "Дээд түвшин" if no == "max" else no if no else GS.T(GS.up_time(k)), Color("ffb98f") if no else Kit.GRN, no == "", "Харах" if no == "max" else "Сайжруулах", no == "", go("bld:" + k), go("bld:" + k))
func grid(c: Kit, n: int, f: Callable) -> float:
	var S := c.size; var N := 5 if n == 5 and S.x > 700 else maxi(3, int((S.x + 7) / 180)); var W := (S.x - 7 * (N - 1)) / N; var H := 214.0
	for i in n: f.call(i, Rect2((i % N) * (W + 7), 3 + (i / N) * (H + 7), W, H))
	return 3 + ceilf(n / float(N)) * (H + 7) + 6
func _list(c: Kit) -> float:
	var C := cards(tab); if tab == "fac": C.push_front(["h", "", {}])
	return grid(c, C.size(), func(i: int, r: Rect2) -> void: cell(c, r, C[i]))
func cell(c: Kit, r: Rect2, q: Array) -> void:
	if q[0] == "k": one(c, r, q[1], q[2].n)
	elif q[0] == "h": card(c, r, "Бүх цех", "b_nb_buuz1", 0, "%d зогссон" % GS.WS.filter(func(k): return GS.wstate(k) in ["idle", "lack"]).size(), Kit.ORG, false, "Нээх", true, go("cehuud"), go("cehuud"))
	elif q[0] == "g":
		var K: Array = GRP[q[1]][1].filter(func(k): return GS.lv(k) > 0); var m := 99
		for k in K: m = mini(m, GS.lv(k))
		var up := K.any(func(k): return GS.lack(k) == ""); card(c, r, q[2].n, GS.pic(K[0]), m, "%d / %d" % [K.size(), GRP[q[1]][1].size()], Kit.CRM, up, "Нээх", true, go("grp:" + q[1]), go("grp:" + q[1]))
	elif "startPlace" in q[2].oc: one(c, r, q[2].oc.get_slice("'", 1), q[2].n, "" if GX.placed.has(q[2].oc.get_slice("'", 1)) else q[2].im)
	elif "herem" in q[2].oc: wall_card(c, r, q[2].n)
	elif "decOpen" in q[2].oc: card(c, r, q[2].n, q[2].im, 0, "Хавтан, хашаа, цэцэг, суварга", Kit.CRM, false, "Чимэглэх", true, deco, deco)
	else: card(c, r, q[2].n, q[2].im, 0, "", Kit.CRM, false, "Харах", true, w.later, w.later, q[2].nw != "")
func _group(c: Kit, g: String) -> float:
	var K: Array = GRP[g][1]; return grid(c, K.size(), func(i: int, r: Rect2) -> void: one(c, r, K[i], GRP[g][0] + " %d" % (i + 1)))

# ---- decorating
var du
func deco() -> void:
	var k: String = w.key; var n := 0
	while not w.main.world.deco.ready():  # the pictures are on their way: starts by itself when they are here
		if n % 90 == 0: w.say("Зураг ачаалж байна")
		n += 1; await w.get_tree().process_frame
		if w.key != k or n > 900: return
	w.shut()
	if du == null: du = load("res://deco_ui.gd").new(); du.start(w.main)
	du.begin()

# ---- the village wall (wall.gd)
func wl(): return w.main.world.wall
func wpic(c: Kit, r: Rect2, t: int, col := Color.WHITE) -> void:  # wall, gate, wall
	var X = c.pick("deco/w%d" % t); if X == null: return
	var P: Dictionary = wl().meta["w%d" % t]; var C: Array = wl().HC[t]; var gw: float = P.d[2]; var gh: float = P.d[3]; var aw: float = P.a[2] * (C[1] - C[0]) * 0.42; var z := minf(r.size.x / (gw + aw * 2 - 20), r.size.y / maxf(gh, P.a[3])); var y := r.get_center().y + maxf(gh, P.a[3]) * z / 2; var x := r.get_center().x
	for i in 2:
		var q := Rect2(x + ((-gw / 2 - aw + 10) if i == 0 else (gw / 2 - 10)) * z, y - (P.a[3] + 4) * z, aw * z, P.a[3] * z); c.tex(X, q, col, Rect2(P.a[0] + P.a[2] * (C[0] if i else C[0] + (C[1] - C[0]) * 0.58), P.a[1], aw, P.a[3]))
	c.tex(X, Rect2(x - gw * z / 2, y - gh * z, gw * z, gh * z), col, Rect2(P.d[0], P.d[1], gw, gh))
func _wall(c: Kit) -> float:
	var S := c.size; var W = wl(); var H := S.y - 55; c.panel(Rect2(0, 0, S.x, H)); var t := maxi(1, W.tier(W.lv)); wpic(c, Rect2(24, 40, S.x - 48, H - (142 if W.lv else 92)), t, Color.WHITE if W.lv else Color(0.55, 0.52, 0.5))
	c.tx(Kit.TI, W.TN[t] if W.lv else "Баригдаагүй", 22, 28, 21, Kit.GLD); c.im("rb_info", Rect2(S.x - 44, 12, 32, 32), Color(1.2, 1.2, 1.2) if c.hit(Rect2(S.x - 52, 4, 48, 48), tell.bind("herem")) else Color.WHITE); var P := func(v: float) -> String: return "%d%%" % roundi(v * 100)
	if W.lv:
		var p: float = W.part(); c.bar(Rect2(28, H - 92, S.x - 56, 17), p, Color("6fd04a") if p > 0.6 else Color("ffb347") if p > 0.3 else Color("ff5a3a")); c.tx(Kit.B9, "%d / %d" % [W.hp, W.max_hp(W.lv)] if W.hp > 0 else "Нурсан", S.x / 2, H - 83.5, 13, Color.WHITE, 0)
	var full: bool = W.part() >= 0.999; var A := [[Kit.B8, "Хамгаалалт", 15.5, Kit.CRM], [Kit.B9, "+" + P.call(W.bonus() if W.lv else W.base(1)), 19, Color.WHITE if W.lv and full else Kit.GRN if not W.lv else Kit.ORG]]
	if W.lv and not full: A.append([Kit.B7, "(бүтэн үед %s)" % P.call(W.base(W.lv)), 13.5, Kit.SM])
	elif W.lv and W.lv < W.MAXL: A += [[Kit.B9, "➜", 17, Color("ffd770")], [Kit.B9, "+" + P.call(W.base(W.lv + 1)), 19, Kit.GRN]]
	c.row(A, S.x / 2, H - 55, 8); c.row([[Kit.B8, "Дээрэмд алдах нь", 15.5, Kit.CRM], [Kit.B9, "−" + P.call(W.bonus() if W.lv else W.base(1)), 19, Kit.GRN]], S.x / 2, H - 27, 8)
	var hw := (S.x - 6) / 2; c.btn(Rect2(0, S.y - 48, hw, 46), "Дайралтын түүх", w.ask.bind("hlog"), 1, 16); c.btn(Rect2(hw + 6, S.y - 48, hw, 46), "Хэрмээ харах", func(): w.shut(); W.look(), 1, 16, "", W.lv < 1); return 0
func _wall_up(c: Kit) -> float:
	var S := c.size; var W = wl(); var x := 22.0; var ww := S.x - 44; var top := 0.0
	if W.lv and W.part() < 0.999:  # repair first, the next level below it
		var H := 132.0; top = H + 7; c.panel(Rect2(0, 0, S.x, H))
		if W.fx != null:
			var l: float = maxf(0, W.fx.t1 - GS.now()); c.tx(Kit.TI, "Засаж байна", x, 32, 20, Kit.GLD); c.tx(Kit.B9, GS.T(l), S.x - x, 32, 17, Color.WHITE, 1); c.bar(Rect2(x + 2, 52, ww - 4, 13), 1.0 - l / maxf(1, W.fx.t1 - W.fx.t0)); c.btn(Rect2(x, H - 60, ww, 48), "Хурдасгах", w.act(W.fast), 0, 18, "%d Алт" % W.fast_cost(), false, "", "i_alt")
		else:
			var C: Dictionary = W.fix_cost(); var no: String = W.short(C); c.tx(Kit.TI, "%d%% гэмтэлтэй" % roundi((1 - W.part()) * 100), x, 32, 20, Kit.ORG); var P := []
			for q in C: P += [["i_" + q, 21], [Kit.B9, GS.N(C[q]), 16, Kit.GRN if GS.res[q] >= C[q] else Kit.RED]]
			c.row(P, x, 58, 6, -1); c.btn(Rect2(x, H - 60, ww, 48), "Засуулах", w.act(W.fix), 0, 19, GS.T(W.fix_time()), no != "")
	var Q := Rect2(0, top, S.x, S.y - top); c.panel(Q); if W.lv >= W.MAXL: c.tx(Kit.TI, "Дээд түвшин", S.x / 2, Q.get_center().y, 25, Kit.GLD, 0); return 0
	var no: String = W.why(); var C: Dictionary = W.cost(W.lv + 1); var y := top + 34; c.tx(Kit.TI, "Lv %d болгох" % (W.lv + 1) if W.lv else "Хэрэм барих", x, y, 22, Kit.GLD)
	if W.lv and W.tier(W.lv + 1) != W.tier(W.lv): c.tx(Kit.B8, W.TN[W.tier(W.lv + 1)] + " болно", S.x - x, y, 14.5, Color("ffd770"), 1)
	if no == "Бүх газар нээгдэхэд": c.para(Kit.B8, "Тосгоны бүх газар нээгдсэний дараа хэрэм барина", x, Q.get_center().y - 20, 17, ww, Kit.ORG, 0, 1.3); return 0
	if top > 0:
		var P := []; for q in C: P += [["i_" + q, 24], [Kit.B9, GS.N(C[q]), 18, Kit.GRN if GS.res[q] >= C[q] else Kit.RED]]
		c.row(P, S.x / 2, (y + Q.end.y - 66) / 2, 8)
	else: c.coststile(C, Rect2(x, y + 22, ww, Q.end.y - 80 - y - 34))
	var sh: String = W.short(C)
	if no: c.btn(Rect2(x, Q.end.y - 74, ww, 58), "Гол гэр Lv %d" % maxi(2, W.lv + 1), go("bld:ger"), 0, 20, "Эхлээд гэрээ ахиулна")
	else: c.btn(Rect2(x, Q.end.y - 74, ww, 58), "Ахиулах" if W.lv else "Барих", w.act(W.up), 0, 21, sh, sh != "")
	return 0
func _hlog(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); c.tx(Kit.TI, "Дайралтын түүх", S.x / 2, 28, 20, Kit.GLD, 0); var L: Array = wl().log; var y := 58.0; var st := minf(34, 232.0 / maxi(1, L.size()))
	if L.is_empty(): c.tx(Kit.B7, "Одоогоор дайралт болоогүй", S.x / 2, S.y / 2, 16, Kit.CRM, 0); return 0
	for q in L:
		c.tx(Kit.B8, q[1], 24, y, c.fpx(Kit.B8, q[1], 15, 130), Kit.CRM); c.tx(Kit.B7, "Няцаасан" if q[3] else "Давж орсон", 162, y, 13, Kit.GRN if q[3] else Kit.RED); c.tx(Kit.B7, ago(GS.now() - q[0]), S.x - 74, y, 12.5, Kit.SM, 1); c.tx(Kit.B9, "−%d%%" % q[2], S.x - 22, y, 15, Kit.ORG if q[3] else Kit.RED, 1); y += st
	return 0
func ago(s: float) -> String: var m := int(s / 60); return "дөнгөж сая" if m < 1 else "%d мин өмнө" % m if m < 60 else "%d цагийн өмнө" % (m / 60) if m < 1440 else "%d өдрийн өмнө" % (m / 1440)
func _winfo(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); var y := 12.0
	for q in ["Lv 1–5 модон хашлага, 6–10 чулуун хана, 11–15 их хэрэм.", "Дайралт няцаавал 5–10%, давж орвол 25–40% эвдэрнэ.", "Эвдэрсэн хэмжээгээр хамгаалалт буурна. Нурвал хамгаалалтгүй.", "«Засуулах» дарж мод эсвэл чулуу, зоосоор засна.", "Хэрэм нурсан, 24 цаг ороогүй бол нөөцийн 50% алдана."]: y = c.para(Kit.B7, "• " + q, 18, y, 13, S.x - 34, Kit.CRM, -1, 1.22) + 3
	return 0
func wall_card(c: Kit, r: Rect2, nm: String) -> void:
	var W = wl(); var no: String = W.why(); var f := go("herem"); var can: bool = no == "" and W.short(W.cost(W.lv + 1)) == ""
	card(c, r, nm, "", W.lv, "%s · %d%%" % [W.TN[W.tier(W.lv)], roundi(W.part() * 100)] if W.lv else no if no else "Барих боломжтой", Kit.CRM if W.lv else Kit.ORG if no else Kit.GRN, W.lv > 0 and can, "Харах" if W.lv else "Барих", can, f, f, W.lv < 1 and no == "")
	wpic(c, Rect2(r.position + Vector2(14, 44), Vector2(r.size.x - 28, r.size.y - 126)), maxi(1, W.tier(W.lv)), Color.WHITE if W.lv else Color(0.6, 0.58, 0.55))
