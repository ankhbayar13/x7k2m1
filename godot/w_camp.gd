extends Page
# «Түүхэн аян» (30 chapters, their stages and stories), «Аймгийн дайн» (raids), «3v3 арена».
const TN := {camp = "Түүхэн аян", cstory = "Түүх", tribe = "Аймгийн дайн", arena = "3v3 арена"}
var sel := -1
func has(k: String) -> bool: return TN.has(k)
func title(k: String) -> String: return CP.D.C[CP.at].n if k == "cstory" and CP.here() else TN[k]
func bg(_k: String) -> String: return "field"
func enter(k: String) -> void:
	WG.open(); if not CP.here(): return
	if not GS.D.at.has("cc1"): for i in 30: GS.D.at["cc%d" % (i + 1)] = ["camp/c%d" % (i + 1), 0, 0, 280, 395]
	if k == "camp": sel = -1
func header(c: Kit, k: String, r: Rect2) -> void:
	if not CP.here(): return
	var x := r.end.x - 4; var y := r.get_center().y
	if k == "camp": var e := "%d / %d" % [CP.energy(), CP.STM]; var w := c.tw(Kit.B9, e, 17); c.tx(Kit.B9, e, x, y, 17, Color("9fd4ff"), 1); c.tx(Kit.B9, "⚡", x - w - 6, y, 17, Color("ffd24a"), 1)
	if k == "tribe": c.tx(Kit.B9, "Өнөөдөр %d / %d" % [WG.today(), WG.DAY], x, y, 17, Kit.GLD, 1)
	if k == "arena": CP.aday(); c.tx(Kit.B9, "Үнэгүй %d / 5" % maxi(0, 5 - CP.an), x, y, 17, Kit.GLD, 1)
func layout(k: String, r: Rect2) -> Array:
	if not CP.here(): return [[r, _wait]]
	match k:
		"camp": var W := floorf(r.size.x * 0.4); return [[Rect2(r.position, Vector2(W, r.size.y)), _list], [Rect2(r.position + Vector2(W + 10, 0), Vector2(r.size.x - W - 10, r.size.y)), _chap]]
		"cstory": return [[r, _story]]
		"tribe": return [[r, _tribes]]
	var W := floorf(r.size.x * 0.4); return [[Rect2(r.position, Vector2(W, r.size.y)), _mine], [Rect2(r.position + Vector2(W + 10, 0), Vector2(r.size.x - W - 10, r.size.y)), _rivals]]
func _wait(c: Kit) -> float: c.tx(Kit.B7, "Зураг ачаалж байна", c.size.x / 2, c.size.y / 2, 16, Kit.CRM, 0); w.get_tree().create_timer(0.5).timeout.connect(w.redraw); return 0.0

# ---- chapters
func _list(c: Kit) -> float:
	var W := (c.size.x - 12) / 3; var H := W * 1.22
	for i in 30:
		var r := Rect2((i % 3) * (W + 6), (i / 3) * (H + 6), W, H); var op := CP.opened(i, CP.hard); var on := i == CP.at; var dn := c.hit(r, _pick.bind(i)); var q := r.grow(-3); var t := c.pick("camp/c%d" % (i + 1))
		c.flat(q, Color("1a0d06")); if t: c.tex(t, q, Color(1.15, 1.15, 1.15) if dn else Color.WHITE if op else Color(0.32, 0.3, 0.3), Rect2(0, 12, 280, 280 * q.size.y / q.size.x))
		c.flat(Rect2(q.position.x, q.end.y - 30, q.size.x, 30), Color(0.06, 0.03, 0.01, 0.72)); c.ring(q, 2.4 if on else 1.2, Color("ffd24a") if on else Color("c99a4a99"), 5)
		var nm: String = CP.D.C[i].n; c.tx(Kit.B9, "%d" % (i + 1), q.position.x + 6, q.position.y + 11, 12, Kit.GLD); c.tx(Kit.B7, nm, r.get_center().x, q.end.y - 21, c.fpx(Kit.B7, nm, 12, W - 12), Kit.CRM if op else Kit.SM, 0)
		if op: var g := CP.got(i, CP.hard); var m := CP.ns(i) * 3; c.im("st1", Rect2(r.get_center().x - 26, q.end.y - 14, 11, 11)); c.tx(Kit.B9, "%d/%d" % [g, m], r.get_center().x - 12, q.end.y - 8, 10.5, Kit.GRN if g == m else Kit.WH)
		else: c.tx(Kit.B7, "Түгжээтэй", r.get_center().x, q.end.y - 8, 10, Kit.SM, 0)
	return 10 * (H + 6)
func _pick(i: int) -> void:
	if not CP.opened(i, CP.hard): w.say("Өмнөх бүлгийг дуусга"); return
	CP.at = i; sel = -1; w.redraw()
func _chap(c: Kit) -> float:
	var S := c.size; var i := CP.at; var C: Dictionary = CP.D.C[i]; var n := CP.ns(i); var d := CP.cleared(i, CP.hard); if sel < 0: sel = mini(d, n - 1)
	c.panel(Rect2(0, 0, S.x, S.y), 18)
	c.tx(Kit.TI, "%d. %s" % [i + 1, C.n], 20, 24, c.fpx(Kit.TI, C.n, 23, S.x - 270), Kit.GLD); c.tx(Kit.B7, "%s · %s" % [C.who, C.r], 20, 45, c.fpx(Kit.B7, C.who + C.r, 12, S.x - 260), Kit.SM)
	c.btn(Rect2(S.x - 236, 14, 66, 32), "Түүх", go("cstory"), 1, 14); c.btn(Rect2(S.x - 164, 14, 74, 32), "Энгийн", _mode.bind(false), 0 if not CP.hard else 1, 14); c.btn(Rect2(S.x - 86, 14, 74, 32), "Хэцүү", _mode.bind(true), 0 if CP.hard else 1, 14)
	# the way: one round place for each battle, the chief at the end
	var K := 6 if n > 7 else n - 1 if n > 5 else 4; var P := []; var rows := ceili(float(n - 1) / K); var bx := S.x - 62; var W := bx - 34 - 66
	for s in n - 1:
		var rw := s / K; var f := s % K
		P.append(Vector2(34 + W * f / maxf(1, K - 1), (98 + rw * 60 if rows > 1 else 126) + (6 if f % 2 else -4)))
	P.append(Vector2(bx, 126))
	for s in n - 1:
		var a: Vector2 = P[s]; var b: Vector2 = P[s + 1]; if s < n - 2 and s / K != (s + 1) / K: continue
		for j in range(1, 6): c.dot(a.lerp(b, j / 6.0), 1.8, Color("ffd24a") if s < d else Color("7a6a50"))
	for s in n:
		var p: Vector2 = P[s]; var boss := s == n - 1; var rad := 31.0 if boss else 17.0; var op := s <= d; var on := s == sel; var st := CP.st(i, s, CP.hard); var dn := c.hit(Rect2(p - Vector2(rad + 5, rad + 5), Vector2(rad * 2 + 10, rad * 2 + 10)), _stage.bind(s))
		if on: c.dot(p, rad + 5, Color(1, 0.82, 0.3, 0.45))
		c.dot(p, rad, Color("5a3414") if op else Color("2a1c12")); c.hoop(p, rad, 2.4 if on or dn else 1.6, Color("ffd24a") if op else Color("6a5a44"))
		if boss: _chief(c, i, p, rad, op)
		else: c.tx(Kit.B9, str(s + 1), p.x, p.y, 15, Color.WHITE if op else Kit.SM, 0)
		if st: for j in 3: c.im("st1" if j < st else "st0", Rect2(p.x - 17 + j * 12, p.y + rad - 5, 11, 11))
	# the chosen battle
	var y := S.y - 118; c.flat(Rect2(18, y - 6, S.x - 36, 1), Color("c99a4a55")); var nd := CP.need(i, sel, CP.hard); var me := CP.pow_(CP.team if CP.team.size() else CP.best()); var b := CP.base(i, sel, CP.hard); var st := CP.st(i, sel, CP.hard); var op := sel <= d
	c.tx(Kit.B9, CP.sname(i, sel), 22, y + 13, c.fpx(Kit.B9, CP.sname(i, sel), 17, S.x - 250), Kit.GLD if sel == n - 1 else Kit.CRM); c.ich("b_att", 20, y + 38, 22); c.tx(Kit.B9, GS.f(nd), 48, y + 38, 16, Kit.GRN if me >= nd else Kit.RED); c.tx(Kit.B7, "миний %s" % GS.f(me), 56 + c.tw(Kit.B9, GS.f(nd), 16), y + 39, 12, Kit.SM)
	if sel == n - 1 and not CP.hard and C.req: c.tx(Kit.B7, "%s заавал орно" % HS.H[C.req].n, 22, y + 61, 12, Kit.ORG)
	elif sel == n - 1: c.tx(Kit.B7, "Босс: %s" % CP.D.boss[i][2], 22, y + 61, 12, Kit.SM)
	var x := 22.0; var k := 1.0 if st == 0 else 0.1; for q in [["gold", b[0] * k], ["meat", b[1] * k], ["stn", 3.0]]: x += c.ich("i_" + q[0], x, y + 86, 22) + 5; c.tx(Kit.B9, GS.N(roundf(q[1])), x, y + 87, 14, Kit.CRM); x += 14 + c.tw(Kit.B9, GS.N(roundf(q[1])), 14)
	if st == 3: c.btn(Rect2(S.x - 306, y + 44, 130, 50), "Шууд авах", _sweep, 1, 15, "тулаангүй")
	c.btn(Rect2(S.x - 168, y + 44, 150, 50), "Тулах", _fight, 0, 21, "%d тэнхээ" % CP.COST, not op); return 0.0
func _chief(c: Kit, i: int, p: Vector2, rad: float, op: bool) -> void:
	var t := c.pick("camp/e%d" % (i + 1)); if t == null: return
	var w := rad * 1.44; var sw := t.get_width() * 0.62; var x := (t.get_width() - sw) / 2; c.tex(t, Rect2(p.x - w / 2, p.y + rad * 0.76 - w * 1.32, w, w * 1.32), Color.WHITE if op else Color(0.3, 0.3, 0.3), Rect2(x, 0, sw, sw * 1.32)); c.hoop(p, rad, 2.4, Color("ffd24a") if op else Color("6a5a44"))
func _mode(h: bool) -> void:
	if h and not CP.all_done(): w.say("Хэцүү горим: 30 бүлгээ дуусгасны дараа"); return
	CP.hard = h; sel = -1; if not CP.opened(CP.at, h): CP.at = 0
	w.redraw()
func _stage(s: int) -> void:
	if s > CP.cleared(CP.at, CP.hard): w.say("Өмнөх тулааныг яла"); return
	sel = s; w.redraw()
func _fight() -> void: CP.camp(w.main, CP.at, sel, CP.hard)
func _sweep() -> void: CP.sweep(CP.at, sel, CP.hard); w.redraw()
func _story(c: Kit) -> float:
	var C: Dictionary = CP.D.C[CP.at]; var x := 236.0; var W := c.size.x - x - 20; c.flat(Rect2(x - 14, 0, W + 28, 1500), Color(0.06, 0.03, 0.015, 0.72)); c.im("cc%d" % (CP.at + 1), Rect2(6, 4, 212, 299)); c.ring(Rect2(6, 4, 212, 299), 2, Color("c99a4a"), 6); var y := 8.0
	for q in [["", C.st], ["Яагаад дайн болов", C.why], ["Түүхэн хүн", C.bio], ["Төгсгөл", C.en if CP.cleared(CP.at) == CP.ns(CP.at) else ""]]:
		if q[1] == "": continue
		if q[0]: c.tx(Kit.TI, q[0], x, y + 12, 18, Kit.GLD); y += 28
		y = c.para(Kit.B7, q[1].replace("<br>", " "), x, y + 8, 14, W, Kit.CRM, -1, 1.45) + 10
	return maxf(y, 310)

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
func _ar(o: Dictionary) -> void: CP.arena(w.main, o)
