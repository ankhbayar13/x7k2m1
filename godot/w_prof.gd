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
	return [[Rect2(r.position, Vector2(a, r.size.y)), func(c): rail(c, "prof", T, [], 46, ["u_pi_me", "u_pi_st", "u_pi_hr", "u_pi_se", "u_pi_ti"]); return 0], [R, _lock if hid and t("prof") else [_p0, _p1, _p2, _p3, _p4][t("prof")]]]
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
	ava(c, Vector2(54, 54), 58, p.sp, p.fr); var nx := 112.0; c.tx(Kit.B9, p.name, nx, 20, 21, Color.WHITE); c.tx(Kit.B7, "Lv %d · #%d" % [p.get("l", EC.pl), p.id], nx, 41, 14, Kit.CRM); c.tx(Kit.B7, p.cl, nx, 58 if mine() else 61, 14, Kit.CRM); if mine(): c.bar(Rect2(nx + 118, 37, 92, 9), EC.xp / EC.need()); c.tx(Kit.B7, "%s / %s" % [GS.N(EC.xp), GS.N(EC.need())], nx + 164, 55, 11.5, Kit.CRM, 0)
	c.row([["u_em_sw", 22], [Kit.B9, GS.f(p.get("pw", 0.0) if not mine() else WG.rank()), 22, Color("ffd770")]], nx, 85, 5, -1)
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
	var B := []; if mine(): B = [["Нуулттай" if p.pvt else "Нээлттэй", "u_pb_lk" if p.pvt else "u_pb_0", w.act(func(): p.pvt = not p.pvt; GS.say("Зөвхөн найзууд харна" if p.pvt else "Бүгдэд харагдана"))]]
	elif p.get("f", 0) == 1: B = [["Захидал", "u_em_msg", func(): w.open("chat:dm:%d" % p.i, w.key)]]
	for i in B.size(): var q := Rect2(S.x - 74, S.y - 92 - i * 84, 66, 66); c.fit(B[i][1], q.grow(-5)); c.hit(q.grow(6), B[i][2]); c.tx(Kit.B8, B[i][0], q.get_center().x, q.end.y + 6, 13, Kit.CRM, 0)
	return 0
func war() -> void: GS.say("Дайны алхамд нээгдэнэ")
func line(c: Kit, x: float, y: float, W: float, a: String, b: String) -> void: c.tx(Kit.B7, a, x, y, 14.5, Kit.CRM); c.tx(Kit.B9, b, x + W, y, 16, Color.WHITE, 1); c.flat(Rect2(x, y + 13, W, 1), Color("c99a4a33"))
const GR := [[0.9, "S+"], [0.8, "S"], [0.65, "A"], [0.45, "B"], [0.0, "C"]]; var beat := false
func live(k: String) -> bool: return k != "deco" and mine() and t("prof") == 1
func parts() -> Array: return [1]
func power6() -> Array:  # six corners: name, picture, 0..1, window that raises it
	var p := P(); var pc := func(a, b): return float(a) / b if b else 0.0
	var av := 0.0; var n := 0; var st := 0.28; var ar := 0.31
	if mine():
		for k in GS.bld: av += GS.lv(k); n += int(GS.lv(k) > 0)
		av /= maxf(1, n) * 25; ar = WG.army() / float(WG.acap()); st = HU.D.tech.filter(func(x): return int(GS.tal.l.get(x[0], 0)) >= 5).size() / 38.0
	var R: Array = p.get("rad", [p.hc / 27.0, ar, av, pc.call(p.cp[1], p.cp[0]), st, (p.er - 800) / 1400.0]); if p.has("rad"): R = [R[0], R[1], R[2], R[3], R[4], R[5]]
	return [["Баатар", "u_rs_m5", R[0], "hero"], ["Цэрэг", "u_rs_m2", R[1], "bld:hureo"], ["Барилга", "u_rs_e10", R[2], "barilga"], ["Аян", "u_rs_mA", R[3], "camp"], ["Судалгаа", "u_rs_c1", R[4], "res"], ["Арена", "u_rs_mB", R[5], "arena"]].map(func(q): q[2] = clampf(q[2], 0, 1); return q)
func _p1(c: Kit) -> float:
	var S := c.size; var p := P(); var W := S.x * 0.52; var pc := func(a, b): return roundi(100.0 * a / b) if b else 0
	dark(c); var w3 := W / 3; var ci := c.get_canvas_item(); var arcs := []
	var M := [["u_ob_war", Color("ffc84a"), 1.0, GS.f(p.b), "Тулаан"], ["u_rs_c5", Color("7ddb6a"), pc.call(p.w, p.b) / 100.0, "%d%%" % pc.call(p.w, p.b), "Ялалт"], ["u_pi_se", Color("ff8a5a"), minf(1, p.ms / 20.0), str(p.ms), "Дээд цуврал"]]
	for i in 3:
		var o := Vector2((i + 0.5) * w3, 52); var m: Array = M[i]; c.dot(o, 47, Color("3a2412")); c.dot(o, 42.5, Color("2a0f08")); c.hoop(o, 41, 2, Color("d9a441")); arcs.append([o, m[2], m[1]]); c.fit(m[0], Rect2(o.x - 21, o.y - 36, 42, 42)); c.tx(Kit.B9, m[3], o.x, o.y + 18, c.fpx(Kit.B9, m[3], 18, 74), Color.WHITE, 0); c.tx(Kit.B8, m[4], o.x, 110, 13.5, Kit.CRM, 0)
	var bn: int = p.get("bn2", GS.bld.keys().filter(func(k): return GS.lv(k) > 0).size()); var y := 124.0; var h := (S.y - 6 - y - 14) / 3
	var L := [["u_rs_mB", GS.f(p.ta[1]), "Арена ялалт", pc.call(p.ta[1], p.ta[0])], ["u_rs_mA", "%d / %d" % [p.cp[1], p.cp[0]], "Аян ялалт", pc.call(p.cp[1], p.cp[0])], ["u_pi_me", str(p.hc), "Баатар", -1], ["u_pb_vl", "Lv %d" % p.get("ger", GS.lv("ger")), "Гол гэр", -1], ["u_rs_c4", str(bn), "Барилга", -1], ["u_ob_map", str(int(p.get("z", HU.D.snap.z))), "Нээсэн газар", -1]]
	for i in 6:
		var r := Rect2(6 + (i % 2) * (W / 2 - 1), y + (i / 2) * (h + 5), W / 2 - 7, h); c.panel(r, 14); c.fit(L[i][0], Rect2(r.position.x + 10, r.get_center().y - 20, 40, 40)); var x := r.position.x + 58; var bar: bool = L[i][3] >= 0
		c.tx(Kit.B9, L[i][1], x, r.get_center().y - (13 if bar else 8), c.fpx(Kit.B9, L[i][1], 17, r.end.x - x - 10), Color.WHITE); c.tx(Kit.B7, L[i][2], x, r.get_center().y + (4 if bar else 11), c.fpx(Kit.B7, L[i][2], 12.5, r.end.x - x - 8), Kit.CRM); if bar: c.bar(Rect2(x, r.get_center().y + 14, r.end.x - x - 14, 6), L[i][3] / 100.0)
	var V := power6(); var o := Vector2(W + (S.x - W) / 2, S.y / 2 - 1); var rr := minf((S.x - W) / 2 - 62, S.y / 2 - 60); var pt := func(i, k): var a: float = -PI / 2 + i * PI / 3; return o + Vector2(cos(a), sin(a)) * rr * k
	c.fit("u_rs_w2", Rect2(o - Vector2(rr, rr) * 1.42, Vector2(rr, rr) * 2.84), Color(0.75, 0.75, 0.75)); var sum := 0.0; var lo := 0
	for i in 6: sum += V[i][2] / 6; if V[i][2] < V[lo][2]: lo = i
	var ph := func(f):
		var a := PackedVector2Array(); for i in 7: a.append(pt.call(i % 6, f.call(i % 6)))
		return a
	c.after = func():
		for q in arcs: if q[1] > 0: RenderingServer.canvas_item_add_polyline(ci, PackedVector2Array(range(33).map(func(j): return q[0] + Vector2.from_angle(-PI / 2 + TAU * q[1] * j / 32.0) * 45)), PackedColorArray([q[2]]), 4, true)
		RenderingServer.canvas_item_add_polygon(ci, ph.call(func(_i): return 1.0).slice(0, 6), PackedColorArray([Color("0d0704b0")]))
		for k in [1.0, 0.66, 0.33]: RenderingServer.canvas_item_add_polyline(ci, ph.call(func(_i): return k), PackedColorArray([Color(Color("ffd98a"), 0.9 if k == 1.0 else 0.35)]), 2.0 if k == 1.0 else 1.0, true)
		for i in 6: RenderingServer.canvas_item_add_line(ci, o, pt.call(i, 1.0), Color(Color("ffd98a"), 0.3), 1, true)
		RenderingServer.canvas_item_add_polygon(ci, ph.call(func(i): return maxf(0.08, V[i][2])).slice(0, 6), PackedColorArray([Color("ffc04ab0")])); RenderingServer.canvas_item_add_polyline(ci, ph.call(func(i): return maxf(0.08, V[i][2])), PackedColorArray([Color("fff0b0")]), 2.5, true)
	var g: String = GR.filter(func(q): return sum >= q[0])[0][1]; c.tx(Kit.TI, g, o.x, o.y, rr * 0.72, Color("fff3c4"), 0); beat = not beat
	for i in 6:
		var q: Vector2 = o + ((pt.call(i, 1.0) - o) as Vector2).normalized() * (rr + 36); if i % 3: q.y += 4
		var low: bool = mine() and i == lo and V[i][2] < 0.9; if low: c.dot(q + Vector2(0, -13), 21, Color("ff4a2a", 0.55 if beat else 0.25))
		c.fit(V[i][1], Rect2(q.x - 18, q.y - 31, 36, 36)); c.tx(Kit.B9, "%d%%" % roundi(100 * V[i][2]), q.x, q.y + 10, 14.5, Color("ff8063") if low else Color("ffe08a"), 0); c.tx(Kit.B8, V[i][0], q.x, q.y + 24, 11.5, Color.WHITE, 0)
		if mine(): c.hit(Rect2(q.x - 32, q.y - 32, 64, 64), go(V[i][3]))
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
	c.hit(r, f); c.tx(Kit.B7, "Дараагийн нэр солилт: %d хоногийн дараа" % nleft() if nleft() else "200 Алт, 7 хоногт 1 удаа" if m.nset else "Эхний удаа үнэгүй. Дараа нь 200 Алт", 24, 122, 13.5, Kit.CRM); c.btn(Rect2(22, 142, W - 44, 46), "Нэр солих", f, 0, 17)
	var o := Vector2(W + 7, 0); c.panel(Rect2(o, Vector2(W, 96))); c.tx(Kit.TI, "Хүйс", o.x + 24, 27, 19, Kit.GLD)
	for i in 2: c.btn(Rect2(o.x + 18 + i * (W - 30) / 2, 43, (W - 42) / 2, 42), ["Эрэгтэй", "Эмэгтэй"][i], w.act(func(): m.g = ["m", "f"][i]), 0 if m.g == ["m", "f"][i] else 1, 16)
	c.panel(Rect2(o + Vector2(0, 103), Vector2(W, 97))); c.tx(Kit.TI, "Миний мэдээлэл", o.x + 24, 130, 19, Kit.GLD); c.btn(Rect2(o.x + 18, 146, W - 36, 42), "Нуулттай: зөвхөн найзууд" if m.pvt else "Нээлттэй: бүгд харна", w.act(func(): m.pvt = not m.pvt), 1, 15)
	c.btn(Rect2(0, 210, S.x, 46), "Бүртгэл, бусад", go("cloud"), 1, 16); return 0
func nleft() -> int: return maxi(0, ceili((HU.me.get("nt", -INF) + 7 * 86400 - GS.now()) / 86400)) if HU.me.has("nt") else 0  # days until the next change
func rename(s: String) -> void:
	s = s.strip_edges(); if s == "" or s == HU.me.name: return
	if nleft() > 0: GS.say("Нэрийг 7 хоногт 1 удаа солино"); return
	if HU.me.nset and not HU.spend(200): return
	HU.me.name = s; HU.me.nset = true; HU.me.nt = GS.now(); load("res://hud.gd").me = s; GS.say("Нэр солигдлоо"); w.redraw()
