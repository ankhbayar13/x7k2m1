extends HPage
# «Аймгийн дайн» (raids) and «3v3 арена». The campaign itself is a_host.gd.
const TN := {tribe = "Аймгийн дайн", arena = "3v3 арена"}
const PZ := [[1000, 3], [600, 3], [300, 2]]
func has(k: String) -> bool: return TN.has(k)
func title(k: String) -> String: return TN[k]
func bg(_k: String) -> String: return "field"
func enter(k: String) -> void:
	WG.open(); if not CP.here(): return
func header(c: Kit, k: String, r: Rect2) -> void:
	if not CP.here(): return
	var x := r.end.x - 4; var y := r.get_center().y
	if k == "tribe": c.tx(Kit.B9, "Өнөөдөр %d / %d" % [WG.today(), WG.DAY], x, y, 17, Kit.GLD, 1)
	if k == "arena": CP.aday(); tabs(c, k, r, ["Тулалдах", "Лиг", "Шагнал", "Топ 50"], [], 118, 14.0); c.tx(Kit.B9, "Үнэгүй %d / 5" % maxi(0, 5 - CP.an), x, y, 15, Kit.GLD, 1)
func layout(k: String, r: Rect2) -> Array:
	if not CP.here() or (k == "tribe" and not Assets.pack("fx")): return [[r, _wait]]
	match k:
		"tribe": return [[r, _tribes]]
	if t(k): return [[Rect2(r.position, r.size + Vector2(0, 6)), [_lg, _pz, _top][t(k) - 1]]]
	var W := floorf(r.size.x * 0.4); return [[Rect2(r.position, Vector2(W, r.size.y)), _mine], [Rect2(r.position + Vector2(W + 10, 0), Vector2(r.size.x - W - 10, r.size.y)), _rivals]]
func _wait(c: Kit) -> float: c.tx(Kit.B7, "Зураг ачаалж байна", c.size.x / 2, c.size.y / 2, 16, Kit.CRM, 0); w.get_tree().create_timer(0.5).timeout.connect(w.redraw); return 0.0

# ---- raids
func _tribes(c: Kit) -> float:
	var L := CP.tribes(); var W := (c.size.x - 10) / 2; var me := WG.power()
	for i in L.size():
		var e: Dictionary = L[i]; var r := Rect2((i % 2) * (W + 10), (i / 2) * 92, W, 86); c.tile(r); var t := c.pick("camp/c%d" % (int(e.c) + 1)); if t: c.tex(t, Rect2(r.position + Vector2(6, 6), Vector2(66, 74)), Color.WHITE, Rect2(0, 20, 280, 314))
		c.ring(Rect2(r.position + Vector2(6, 6), Vector2(66, 74)), 1.4, Color("c99a4a"), 5); var x := r.position.x + 84; c.tx(Kit.B9, e.n, x, r.position.y + 18, c.fpx(Kit.B9, e.n, 16, W - 200), Kit.GLD)
		c.ich("b_att", x, r.position.y + 42, 19); c.tx(Kit.B9, GS.f(e.p), x + 24, r.position.y + 43, 15, Kit.GRN if e.p < me * 0.8 else Kit.ORG if e.p < me * 1.1 else Kit.RED)
		var z := x; for q in [["gold", e.g], ["meat", e.m], ["stn", 3.0 + e.bi]]: z += c.ich("i_" + q[0], z, r.position.y + 67, 18) + 4; var s := GS.N(q[1]); c.tx(Kit.B7, s, z, r.position.y + 68, 12.5, Kit.CRM); z += 12 + c.tw(Kit.B7, s, 12.5)
		c.btn(Rect2(r.end.x - 104, r.position.y + 10, 94, 40), "Дайрах", _raid.bind(e), 0, 16, "", WG.today() < 1)
	return ceili(L.size() / 2.0) * 92
func _raid(e: Dictionary) -> void: CP.raid(w.main, e)

# ---- arena
func _mine(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(Vector2.ZERO, S), 18); var T := CP.tri(); var g: Array = CP.LG[CP.ali()]; var nx: int = CP.LG[mini(6, CP.ali() + 1)][1]
	c.tx(Kit.TI, g[0], S.x / 2, 26, 21, Color(g[2]), 0); c.tx(Kit.B9, "%d оноо" % CP.er, S.x / 2, 50, 16, Kit.CRM, 0); c.bar(Rect2(40, 64, S.x - 80, 7), float(CP.er - g[1]) / maxf(1, nx - g[1])); c.tx(Kit.B7, "Ялалт %d · Ялагдал %d" % [CP.aw, CP.al], S.x / 2, 86, 12.5, Kit.SM, 0)
	var W := (S.x - 44) / 3
	for i in T.size():
		var id: String = T[i]; var r := Rect2(16 + i * (W + 6), 102, W, S.y - 152); c.tile(r); c.fit("ha_" + id, Rect2(r.position + Vector2(2, 6), Vector2(W - 4, r.size.y - 38)), Color.WHITE, true); var nm: String = HS.H[id].n.split(" ")[0]
		c.tx(Kit.B7, nm, r.get_center().x, r.end.y - 24, c.fpx(Kit.B7, nm, 13, W - 6), Kit.CRM, 0); c.tx(Kit.B9, GS.f(HS.power0(id)), r.get_center().x, r.end.y - 9, 12.5, Kit.GLD, 0)
	c.tx(Kit.B7, "Багийн хүч", S.x / 2 - 6, S.y - 27, 13, Kit.SM, 1); c.tx(Kit.B9, GS.f(CP.tpow3(T)), S.x / 2 + 6, S.y - 27, 17, Kit.GLD); return 0.0
func _rivals(c: Kit) -> float:
	var S := c.size; var L := CP.rivals(); var H := (S.y - 16) / 3
	for i in 3:
		var o: Dictionary = L[i]; var r := Rect2(0, i * (H + 8), S.x, H); c.tile(r); var y := r.position.y; var p := CP.apts(o)
		c.tx(Kit.TI, o.n, 16, y + 20, 18, Kit.GLD); c.tx(Kit.B7, ["Сул", "Адил", "Хүчтэй"][o.j], 24 + c.tw(Kit.TI, o.n, 18), y + 21, 12.5, [Kit.GRN, Kit.GLD, Kit.RED][o.j]); var z := minf(52, H - 46)
		for j in 3: var q := Rect2(16 + j * (z + 10), y + 34, z, z); c.tile(q); c.im("hd_" + o.h[j].id, q.grow(-3)); c.dot(q.position + Vector2(z - 4, z - 4), 7, Color("2a1408")); c.dot(q.position + Vector2(z - 4, z - 4), 5.5, {fire = Color("ff7a3a"), water = Color("4fb4ff"), wind = Color("6fe0a0")}[CP.D.el[o.h[j].id]])
		var x := 40 + 3 * (z + 10); c.ich("b_att", x, y + 48, 20); c.tx(Kit.B9, GS.f(o.tp), x + 26, y + 49, 16, Kit.CRM); c.tx(Kit.B9, "+%d" % p[0], x, y + 74, 14, Kit.GRN); c.tx(Kit.B9, "−%d" % p[1], x + 40, y + 74, 14, Kit.RED)
		c.btn(Rect2(S.x - 148, r.get_center().y - 25, 134, 50), "Тулалдах", _ar.bind(o), 0, 18, "" if CP.an < 5 else "20 Алт", CP.an >= 10)
	return 0.0
func _lg(c: Kit) -> float:  # the leagues, best first
	var W := c.size.x; var y := 0.0; var me := CP.ali()
	for j in 7:
		var i := 6 - j; var g: Array = CP.LG[i]; var on := i == me; c.tile(Rect2(0, y, W, 50), 2.0 if on else 1.0, Color("ffd24a") if on else Color("c99a4a66"), 10); c.fit("u_rk%d" % i, Rect2(10, y + 4, 44, 42)); c.tx(Kit.TI, g[0], 66, y + 25, 18, Color(g[2])); c.tx(Kit.B8, "%s+ Эло" % GS.f(g[1]), W * 0.42, y + 25, 14.5, Kit.CRM)
		if on: c.tx(Kit.B9, "Та %d%s" % [CP.er, " · дараагийнх хүртэл %d" % (CP.LG[i + 1][1] - CP.er) if i < 6 else ""], W - 16, y + 25, 14.5, Y8, 1)
		y += 55
	return y
func _pz(c: Kit) -> float:  # prizes of the season for the first three; everyone's rank prize is in the season window
	var S := c.size; var W := (S.x - 14) / 3; c.tx(Kit.B8, "Улирлын эцэст Эло-гоор эхний 3 байр", S.x / 2, 16, 15, Kit.CRM, 0)
	for i in 3: var r := Rect2(i * (W + 7), 34, W, 200); c.panel(r); c.fit("u_medal%d" % (i + 1), Rect2(r.get_center().x - 42, 50, 84, 84)); c.tx(Kit.TI, "%d-р байр" % (i + 1), r.get_center().x, 152, 19, Kit.GLD, 0); c.row([["i_alt", 24], [Kit.B9, str(PZ[i][0]), 19, Color.WHITE]], r.get_center().x, 180, 6); c.tx(Kit.B7, "%d-р зэргийн зэвсэг" % PZ[i][1], r.get_center().x, 207, 13, Kit.SM, 0)
	c.btn(Rect2(S.x / 2 - 130, 246, 260, 46), "Улирлын шагнал", go("season"), 1, 16); return 0
func _top(c: Kit) -> float: var S := c.size; dark(c, S.y - 6); c.fit("u_em_cup", Rect2(S.x / 2 - 40, 50, 80, 80)); c.tx(Kit.TI, "Топ 50 хоосон байна", S.x / 2, 160, 21, Kit.GLD, 0); c.tx(Kit.B7, "Нэвтрэлт орсны дараа тоглогчид энд гарна", S.x / 2, 190, 15, Kit.CRM, 0); return 0
func _ar(o: Dictionary) -> void: CP.arena(w.main, o)
