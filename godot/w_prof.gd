extends HPage
# The player's card: profile, numbers, heroes, seasons, titles; and dressing it up (picture, frame, background, name).
# "prof" = own card, "prof:3" = another player (sample people of HU), "deco" = dressing up.
var hs := 0; var K := ""
const T := ["Профайл", "Статистик", "Баатрууд", "Улирал", "Цолууд"]
const BGS := [["0", "Тал нутаг", ""], ["s1", "Ноосон тэрэгний шөнө", "1-р улиралд «Баатар» цол"]]
func has(k: String) -> bool: return k == "deco" or k.get_slice(":", 0) == "prof"
func title(k: String) -> String: return "Чимэглэл" if k == "deco" else T[t("prof")]
func bg(_k: String) -> String: return "u_pbg_" + P().bg
func enter(k: String) -> void: K = k; hs = 0; HC.open(); HU.mine()
func P() -> Dictionary: return HU.other(int(K.substr(5))) if K.begins_with("prof:") else HU.me
func mine() -> bool: return not K.begins_with("prof:")
func header(c: Kit, k: String, r: Rect2) -> void:
	if k == "deco": tabs(c, k, r, ["Зураг", "Хүрээ", "Арын зураг", "Нэр"])
	elif mine(): c.btn(Rect2(r.end.x - 134, r.position.y + 3, 134, 41), "Чимэглэл", go("deco"), 1, 15)
func layout(k: String, r: Rect2) -> Array:
	if k == "deco": return [[Rect2(r.position, r.size + Vector2(0, 6)), [_d0, _d1, _d2, _d3][t(k)]]]
	var a := 146.0; var R := Rect2(r.position.x + a + 8, r.position.y, r.size.x - a - 8, r.size.y + 6); var hid: bool = not mine() and P().pvt
	return [[Rect2(r.position, Vector2(a, r.size.y)), func(c): rail(c, "prof", T, [], 46); return 0], [R, _lock if hid and t("prof") else [_p0, _p1, _p2, _p3, _p4][t("prof")]]]
func ava(c: Kit, o: Vector2, d: float, sp: String, fr := "0") -> void:  # round picture of width d with its frame, middle at o
	c.im("o_f_n" + sp.substr(3) if sp.begins_with("npc") else "u_hp_" + sp, Rect2(o - Vector2(d, d) / 2, Vector2(d, d)))
	for f in HU.D.fr: if f[0] == fr: var q: float = d / f[7]; c.im("u_pf_" + fr, Rect2(o.x - (f[5] + f[7] / 2) * q, o.y - (f[6] + f[7] / 2) * q, f[3] * q, f[4] * q))
func _lock(c: Kit) -> float: c.panel(Rect2(0, 60, c.size.x, 150)); c.fit("u_em_lock", Rect2(c.size.x / 2 - 24, 78, 48, 48)); c.tx(Kit.B8, "Мэдээлэл нуулттай. Найз болоход харагдана", c.size.x / 2, 160, 17, Kit.CRM, 0); return 0
func badge3(c: Kit, x: float, y: float, W: float, p: String, a: String, b: String, col := Color.WHITE) -> void: c.fit(p, Rect2(x, y, W, 56)); c.tx(Kit.B9, a, x + W / 2, y + 66, c.fpx(Kit.B9, a, 13, W - 4), col, 0); c.tx(Kit.B7, b, x + W / 2, y + 82, 12, Kit.CRM, 0)
func _p0(c: Kit) -> float:
	var S := c.size; var p := P(); var hid: bool = not mine() and p.pvt; var F: Array = [] if hid else p.tp; var X = F[mini(hs, F.size() - 1)] if F.size() else null
	if X: c.fit("ha_" + X[0], Rect2(S.x - 372, 0, 290, S.y - 4), Color.WHITE, true)
	if not p.bn: c.box(Rect2(0, 0, 330, 200), Color("160b05b0"), 1.2, Color("c99a4a88"), 14)
	c.box(Rect2(0, S.y - 114, 330, 54), Color("160b05b0"), 1.2, Color("c99a4a88"), 14)
	if p.bn: var b := Rect2(0, 0, 366, 104); cut(c, "u_pbn_s1", b, 1.0, 0.2); frame(c, b, 14)
	ava(c, Vector2(54, 54), 58, p.sp, p.fr); var nx := 112.0; c.tx(Kit.B9, p.name, nx, 20, 21, Color.WHITE); c.tx(Kit.B7, "Lv %d · #%d" % [p.get("l", HU.PL), p.id], nx, 43, 14, Kit.CRM); c.tx(Kit.B7, p.cl, nx, 61, 14, Kit.CRM); c.row([["u_em_sw", 22], [Kit.B9, GS.f(p.get("pw", HU.D.pow)), 22, Color("ffd770")]], nx, 85, 5, -1)
	var r := HU.rank3(p.er); var kz: int = p.get("kz", HU.rlv()); badge3(c, 0, 116, 118, "u_rk%d" % r.i, r.n, "Одоогийн цол", Color(r.c)); badge3(c, 124, 116, 118, "u_kz%d" % kz, HU.D.rk.n[kz], "Хааны зэрэг"); var y := S.y - 108
	for i in F.size():
		var q := Rect2(4 + i * 52, y, 46, 46); c.dot(q.get_center(), 26, Color("fff0b8") if i == hs else Color("d9a441")); c.im("u_hp_" + F[i][0], q); c.hit(q.grow(4), w.act(func(): hs = i))
	if X: c.tx(Kit.TI, HU.hn(X[0]), 168, y + 13, 18, Kit.GLD); c.tx(Kit.B7, "%d тулаан · %d%% ялалт" % [X[1], roundi(100.0 * X[2] / X[1])], 168, y + 34, 13.5, Color.WHITE)
	elif hid: c.tx(Kit.B8, "Мэдээлэл нуулттай", 4, y + 22, 17, Kit.CRM)
	var by := S.y - 54
	if mine(): c.btn(Rect2(0, by, 178, 46), "Зураг, хүрээ, нэр", go("deco"), 1, 14.5); c.btn(Rect2(184, by, 140, 46), "Статистик", pick("prof", 1), 0, 15)
	else:
		var f: int = p.get("f", 0); c.btn(Rect2(0, by, 150, 46), "3v3 тулах", war, 1, 15)
		c.btn(Rect2(156, by, 168, 46), ["Найз болох", "Найзаас хасах", "Хүсэлт явсан", "Зөвшөөрөх"][f], w.act(HU.friend.bind(p)), 0 if f != 1 else 1, 15, "", f == 2)
	var B := []; if mine(): B = [["Нуулттай" if p.pvt else "Нээлттэй", "u_em_lock" if p.pvt else "u_em_eye", w.act(func(): p.pvt = not p.pvt; GS.say("Зөвхөн найзууд харна" if p.pvt else "Бүгдэд харагдана"))]]
	elif p.get("f", 0) == 1: B = [["Захидал", "u_em_msg", func(): w.open("chat:dm:%d" % p.i, w.key)]]
	for i in B.size(): var q := Rect2(S.x - 74, S.y - 92 - i * 84, 66, 66); c.dot(q.get_center(), 27, Color("c99a4a")); c.dot(q.get_center(), 25, Color("1a0d06")); c.fit(B[i][1], q.grow(-17)); c.hit(q.grow(6), B[i][2]); c.tx(Kit.B8, B[i][0], q.get_center().x, q.end.y + 6, 13, Kit.CRM, 0)
	return 0
func war() -> void: GS.say("Дайны алхамд нээгдэнэ")
func line(c: Kit, x: float, y: float, W: float, a: String, b: String) -> void: c.tx(Kit.B7, a, x, y, 14.5, Kit.CRM); c.tx(Kit.B9, b, x + W, y, 16, Color.WHITE, 1); c.flat(Rect2(x, y + 13, W, 1), Color("c99a4a33"))
func _p1(c: Kit) -> float:
	var S := c.size; var p := P(); var W := S.x * 0.5; var pc := func(a, b): return roundi(100.0 * a / b) if b else 0
	for i in 3:
		var q := Rect2(i * (W / 3), 0, W / 3 - 6, 84); var L: Array = [[GS.f(p.b), "Тулаан", Color("ffc84a")], ["%d%%" % pc.call(p.w, p.b), "Ялалт", Color("7ddb6a")], [str(p.ms), "Дараалсан", Color("ff8a5a")]][i]; c.panel(q, 16); c.tx(Kit.B9, L[0], q.get_center().x, 33, 24, L[2], 0); c.tx(Kit.B7, L[1], q.get_center().x, 60, 13, Kit.CRM, 0)
	var H := S.y - 6 - 91; c.panel(Rect2(0, 91, W - 6, H)); var bl: Dictionary = HU.D.snap.b; var L := [["Арена ялалт", "%d / %d" % [p.ta[1], p.ta[0]]], ["Түүхэн аян ялалт", "%d / %d" % [p.cp[1], p.cp[0]]], ["Баатар", str(p.hc)], ["Гол гэр", "Lv %d" % p.get("ger", GS.lv("ger"))], ["Барилга", str(p.get("bn2", bl.size()))], ["Нээсэн газар", str(int(p.get("z", HU.D.snap.z)))]]; var dy := (H - 30) / 6
	for i in 6: line(c, 22, 91 + 17 + dy * (i + 0.45), W - 50, L[i][0], L[i][1])
	var R := Rect2(W + 1, 0, S.x - W - 1, S.y - 6); c.panel(R); var o := R.get_center() + Vector2(0, 4); var rr := minf(R.size.x / 2 - 72, R.size.y / 2 - 52); var pt := func(i, k): var a: float = -PI / 2 + i * PI / 3; return o + Vector2(cos(a), sin(a)) * rr * k
	var ci := c.get_canvas_item(); var V: Array = p.get("rad", [p.hc / 27.0, 0.62, 0.31, pc.call(p.cp[1], p.cp[0]) / 100.0, 0.28, (p.er - 800) / 1400.0]).map(func(v): return clampf(v, 0.08, 1)); var ph := func(f):
		var a := PackedVector2Array(); for i in 7: a.append(pt.call(i % 6, f.call(i % 6)))
		return a
	c.after = func():
		RenderingServer.canvas_item_add_polygon(ci, ph.call(func(_i): return 1.0).slice(0, 6), PackedColorArray([Color("0d0704aa")]))
		for k in [1.0, 0.75, 0.5, 0.25]: RenderingServer.canvas_item_add_polyline(ci, ph.call(func(_i): return k), PackedColorArray([Color(Color("c99a4a"), 0.9 if k == 1.0 else 0.35)]), 1.3, true)
		RenderingServer.canvas_item_add_polygon(ci, ph.call(func(i): return V[i]).slice(0, 6), PackedColorArray([Color("ffc84a80")])); RenderingServer.canvas_item_add_polyline(ci, ph.call(func(i): return V[i]), PackedColorArray([Color("ffe08a")]), 2.4, true)
	var N := ["Баатар", "Цэрэг", "Барилга", "Аян", "Судалгаа", "Арена"]; for i in 6: var q: Vector2 = pt.call(i, 1.0); c.tx(Kit.B8, N[i], q.x + [0, 8, 8, 0, -8, -8][i], q.y + [-15, 0, 0, 17, 0, 0][i], 14.5, Kit.CRM, [0, -1, -1, 0, 1, 1][i])
	return 0
func _p2(c: Kit) -> float:
	var S := c.size; var p := P(); var W := (S.x - 7) / 2; var w3 := (W - 14) / 3; dark(c, 240 + ceilf(p.hs.size() / floorf(S.x / 62)) * 62)
	for j in 2:
		c.tx(Kit.TI, ["Дуртай баатрууд", "Хамгийн хүчтэй"][j], j * (W + 7) + 6, 12, 18, Kit.GLD); var L: Array = [p.tp, p.sg][j]
		for i in L.size():
			var h: Array = L[i]; var r := Rect2(j * (W + 7) + i * (w3 + 6), 28, w3, 180); c.panel(r, 16); cut(c, "ha_" + h[0], r.grow(-7), 0.5, 0.0); shade(c, Rect2(r.position.x + 7, r.end.y - 74, w3 - 14, 67), 0.95); c.tx(Kit.B9, HU.hn(h[0]), r.get_center().x, r.end.y - 38, c.fpx(Kit.B9, HU.hn(h[0]), 14, w3 - 18), Color.WHITE, 0)
			var s: String = "%d%% ялалт" % roundi(100.0 * h[2] / h[1]) if j == 0 else GS.f(h[1]); c.tx(Kit.B8, s, r.get_center().x, r.end.y - 20, 13, Color("ffd770"), 0)
	c.tx(Kit.TI, "Бүх баатар · %d" % p.hs.size(), 6, 224, 18, Kit.GLD); var n := int(S.x / 62)
	for i in p.hs.size(): var q := Rect2(4 + (i % n) * 62, 240 + (i / n) * 62, 54, 54); c.dot(q.get_center(), 29, Color("d9a441")); c.im("u_hp_" + p.hs[i], q)
	return 240 + ceilf(p.hs.size() / float(n)) * 62 + 6
func _p3(c: Kit) -> float:
	var S := c.size; var p := P(); var r := HU.rank3(p.er); c.panel(Rect2(0, 0, S.x, 200)); c.tx(Kit.TI, "Энэ улирал", 26, 32, 21, Kit.GLD); c.fit("u_rk%d" % r.i, Rect2(26, 54, 126, 126)); c.tx(Kit.B9, r.n, 172, 84, 24, Color(r.c)); for i in 5: c.im("u_em_star", Rect2(172 + i * 27, 102, 23, 23), Color.WHITE if i < r.st else Color(0.3, 0.3, 0.3, 0.8))
	c.tx(Kit.B8, "1-р улирал · %s оноо" % GS.f(p.er), 172, 148, 16, Kit.CRM); return 0
func _p4(c: Kit) -> float:
	var S := c.size; var p := P(); var kz: int = p.get("kz", HU.rlv()); var r := HU.rank3(p.er); c.panel(Rect2(0, 0, S.x, 122)); var W := (S.x - 24) / 5; var B := [["u_kz%d" % kz, HU.D.rk.n[kz], "Хааны зэрэг"], ["u_rk%d" % r.i, r.n, "Арена"], ["u_nd_w", HU.D.wrt[p.wr], "Бөх"], ["u_nd_a", HU.D.art[p.at], "Сур"], ["u_nd_r", HU.D.rat[p.rt], "Хурдан морь"]]
	for i in 5: badge3(c, 12 + i * W, 17, W, B[i][0], B[i][1], B[i][2])
	if not mine(): return 0
	var y := 130.0; var own := [["", "Цолгүй", "#e6d3a6"], ["r0", HU.D.rk.n[0], "#ffd770"]]; var x := 16.0; c.panel(Rect2(0, y, S.x, 88)); c.tx(Kit.TI, "Нэмэлт цол", 20, y + 24, 18, Kit.GLD)
	for q in own: var ww := c.tw(Kit.B8, q[1], 15) + 30; var z := Rect2(x, y + 42, ww, 32); var on: bool = HU.me.ti == q[0]; c.box(z, Color("6b4413") if on else Color("1a0d06"), 2, Color("ffe08a") if on else Color("6b4a24"), 16); c.tx(Kit.B8, q[1], z.get_center().x, z.get_center().y, 15, Color(q[2]), 0); c.hit(z, w.act(func(): HU.me.ti = q[0])); x += ww + 8
	y += 96; c.panel(Rect2(0, y, S.x, 262)); c.tx(Kit.TI, "Медаль", 20, y + 24, 18, Kit.GLD); W = (S.x - 24) / 4
	for i in 8:
		var m: Array = HU.D.med[i]; var got: bool = HU.me.md.has(i); var can: bool = m[1] and not got; var q := Rect2(12 + (i % 4) * W, y + 40 + (i / 4) * 108, W, 104); c.fit("u_md%d" % i, Rect2(q.position, Vector2(W, 62)), Color.WHITE if m[1] else Color(0.4, 0.4, 0.4)); c.tx(Kit.B9, m[0], q.get_center().x, q.position.y + 73, 14, Color.WHITE, 0)
		if can: c.btn(Rect2(q.position.x + 20, q.position.y + 82, W - 40, 26), "Авах", func(): HU.me.md[i] = 1; HU.give([["alt", HU.D.medalt]], m[0], "Медалийн шагнал"), 0, 13)
		else: var s: String = "Авсан" if got else m[2]; c.tx(Kit.B7, s, q.get_center().x, q.position.y + 90, c.fpx(Kit.B7, s, 12.5, W - 6), Kit.GRN if got else Kit.SM, 0)
	y += 270; c.panel(Rect2(0, y, S.x, 44 + HU.D.ttl.size() * 27.0 + 8)); c.tx(Kit.TI, "Авах боломжтой цол", 20, y + 24, 18, Kit.GLD); y += 56
	for q in HU.D.ttl: c.tx(Kit.B8, q[1], 20, y, 14, Color(q[2])); c.tx(Kit.B7, q[3], S.x - 20, y, c.fpx(Kit.B7, q[3], 13, S.x - 60 - c.tw(Kit.B8, q[1], 14)), Kit.CRM, 1); y += 27
	return y + 6
# ---- dressing up
func _d0(c: Kit) -> float:
	var S := c.size; var n := 8; var W := (S.x - 7.0 * (n - 1)) / n; var L := [["+", "Утаснаас"]]; for h in HU.me.hs: L.append([h, HU.hn(h)])
	dark(c, ceilf((L.size() + HU.D.npc.size()) / float(n)) * 104)
	for i in HU.D.npc.size(): L.append(["npc%d" % (i + 1), HU.D.npc[i]])
	for i in L.size():
		var r := Rect2((i % n) * (W + 7), (i / n) * 104 + 5, W, 98); var on: bool = HU.me.sp == L[i][0]; var o := Vector2(r.get_center().x, r.position.y + 37); c.dot(o, 36, Color("ffe08a") if on else Color("8a6a3a")); c.dot(o, 34 if on else 34.5, Color("3b2413"))
		if L[i][0] == "+": c.tx(Kit.B9, "+", o.x, o.y - 2, 38, Kit.GLD, 0); c.hit(r, func(): GS.say("Утасны зургийг аппын хувилбарт нэмнэ"))
		else: ava(c, o, 66, L[i][0], "-"); c.hit(r, w.act(func(): HU.me.sp = L[i][0]; GS.say("Зураг солигдлоо")))
		c.tx(Kit.B7, L[i][1], o.x, r.end.y - 11, c.fpx(Kit.B7, L[i][1], 12.5, W), Kit.CRM, 0)
	return ceilf(L.size() / float(n)) * 104
func _d1(c: Kit) -> float:
	var S := c.size; var n := 5; var W := (S.x - 7.0 * (n - 1)) / n; var H := 158.0; var F: Array = HU.D.fr
	for i in F.size():
		var f: Array = F[i]; var r := Rect2((i % n) * (W + 7), (i / n) * (H + 7), W, H); var on: bool = HU.me.fr == f[0]; var own := i == 0; c.panel(r, 18); if on: c.ring(r.grow(-1), 3, Color("ffe08a"), 9)
		ava(c, Vector2(r.get_center().x, r.position.y + 62), 50, HU.me.sp, f[0]); c.tx(Kit.B9, f[1], r.get_center().x, r.end.y - 38, c.fpx(Kit.B9, f[1], 14, W - 18), Kit.GLD, 0)
		var s: String = "Сонгосон" if on else f[2]; c.tx(Kit.B7, s, r.get_center().x, r.end.y - 20, c.fpx(Kit.B7, s, 12.5, W - 18), Kit.GRN if on else Kit.CRM, 0); c.hit(r, w.act(func():
			if own: HU.me.fr = f[0]
			else: GS.say(f[2])))
	return ceilf(F.size() / float(n)) * (H + 7)
func _d2(c: Kit) -> float:
	dark(c)
	var S := c.size; var W := (S.x - 14) / 3; var H := S.y - 6 - 30
	for i in 3:
		var r := Rect2(i * (W + 7), 28, W, minf(H, W * 0.72)); c.panel(r); cut(c, ["u_pbg_0t", "u_pbg_s1t", "u_pbn_s1"][i], r.grow(-9), 1.0 if i == 2 else 0.5, 0.4); shade(c, Rect2(r.position.x + 9, r.end.y - 75, W - 18, 66), 0.95); var on: bool = i == 0; var N := ["Тал нутаг", "Ноосон тэрэгний шөнө", "Баннер: Сорхон шар"]; var q := ["Сонгосон", "1-р улиралд «Баатар» цол", "1-р улиралд «Түмэнтийн ноён» цол"]
		c.tx(Kit.B9, N[i], r.get_center().x, r.end.y - 42, 15, Color.WHITE, 0); c.tx(Kit.B7, q[i], r.get_center().x, r.end.y - 22, c.fpx(Kit.B7, q[i], 13, W - 30), Kit.GRN if on else Kit.CRM, 0); c.hit(r, func(): GS.say(q[i] if i else "Энэ зураг сонгоотой байна"))
	c.tx(Kit.TI, "Арын зураг", 6, 12, 18, Kit.GLD); c.tx(Kit.TI, "Баннер", 2 * (W + 7) + 6, 12, 18, Kit.GLD); return 0
func _d3(c: Kit) -> float:
	var S := c.size; var W := (S.x - 7) / 2; var m := HU.me; c.panel(Rect2(0, 0, W, 200)); c.tx(Kit.TI, "Нэр", 24, 32, 21, Kit.GLD); var r := Rect2(22, 54, W - 44, 48); c.box(r, Color("120804"), 2, Color("c99a4a"), 10); c.tx(Kit.B8, m.name, 38, 78, 20, Color.WHITE); c.fit("u_em_pen", Rect2(r.end.x - 42, 62, 32, 32))
	var f := func(): w.find("input").ask("Нэр", m.name, 14, rename)
	c.hit(r, f); c.tx(Kit.B7, "Эхний удаа үнэгүй. Дараа нь 200 Алт", 24, 122, 13.5, Kit.CRM); c.btn(Rect2(22, 142, W - 44, 46), "Нэр солих", f, 0, 17)
	var o := Vector2(W + 7, 0); c.panel(Rect2(o, Vector2(W, 96))); c.tx(Kit.TI, "Хүйс", o.x + 24, 27, 19, Kit.GLD)
	for i in 2: c.btn(Rect2(o.x + 18 + i * (W - 30) / 2, 43, (W - 42) / 2, 42), ["Эрэгтэй", "Эмэгтэй"][i], w.act(func(): m.g = ["m", "f"][i]), 0 if m.g == ["m", "f"][i] else 1, 16)
	c.panel(Rect2(o + Vector2(0, 103), Vector2(W, 97))); c.tx(Kit.TI, "Миний мэдээлэл", o.x + 24, 130, 19, Kit.GLD); c.btn(Rect2(o.x + 18, 146, W - 36, 42), "Нуулттай: зөвхөн найзууд" if m.pvt else "Нээлттэй: бүгд харна", w.act(func(): m.pvt = not m.pvt), 1, 15)
	c.btn(Rect2(0, 210, S.x, 46), "Бүртгэл, бусад", go("cloud"), 1, 16); return 0
func rename(s: String) -> void:
	s = s.strip_edges(); if s == "" or s == HU.me.name: return
	if HU.me.nset and not HU.spend(200): return
	HU.me.name = s; HU.me.nset = true; load("res://hud.gd").me = s; GS.say("Нэр солигдлоо"); w.redraw()
