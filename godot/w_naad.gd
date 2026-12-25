extends HPage
# Наадам (bal/ndh.js): «Орох» opens the three new games at once, as for the admin of the current game (nd_host.gd, ndg.gd). The pages of the old small games
# (attempts, record, title, festivals of the wrestlers, training) stay below but nothing leads to them: the new games have their own training, titles and prizes.
const NEW := {a = "su", r = "mr", w = "bu"}
func start(k: String) -> void: w.main.go_nd(NEW[k])
const PIC := {horseS = "u_em_horse", horseL = "u_em_horse", wrest = "u_em_wr", arch = "u_em_bow"}
func has(k: String) -> bool: return k == "naadam" or k.get_slice(":", 0) == "nd"
func title(k: String) -> String: return "Наадам" if k == "naadam" else "Бөхийн цол" if k == "nd:ti" else BN.GM[k[3]][0]
func bg(_k: String) -> String: return "build"
func live(k: String) -> bool: return k != "naadam" and k != "nd:ti"
func parts() -> Array: return [1]
func layout(k: String, r: Rect2) -> Array:
	if k == "naadam": return [[r, _hub]]
	if k == "nd:ti": return [[Rect2(r.position, r.size + Vector2(0, 6)), _wt]]
	var W := roundf(r.size.x * 0.4); return [[Rect2(r.position, Vector2(W, r.size.y)), _me], [Rect2(r.position.x + W + 7, r.position.y, r.size.x - W - 7, r.size.y + 6), _more]]
var gk := "a"
func g() -> String: return gk
func enter(k: String) -> void:
	if k == "naadam" and not NDG.early: NDG.early = true; NDG.all(["c", "d"])  # what two or three of the games share comes while the player is still choosing
	if k in ["nd:a", "nd:r", "nd:w"]: gk = k[3]
func dots(c: Kit, x: float, y: float, n: int, h := 8.0) -> void:
	for i in 3: c.dot(Vector2(x + h + i * (h * 2 + 6), y), h, Color("8a6a3a")); c.dot(Vector2(x + h + i * (h * 2 + 6), y), h - 2, Color("f0b53c") if i < n else Color("0a0503"))
func pic(c: Kit, k: String, r: Rect2) -> void: cut(c, "u_ndb_" + k, r, 0.5, 0.5)
func _hub(c: Kit) -> float:
	var S := c.size; var W := (S.x - 14) / 3
	for i in 3:
		var k: String = ["a", "r", "w"][i]; var r := Rect2(i * (W + 7), 0, W, S.y); var dn := c.hit(r, start.bind(k)); pic(c, k, r.grow(-4)); if dn: c.flat(r.grow(-4), Color(1, 1, 1, 0.1))
		shade(c, Rect2(r.position.x + 4, S.y * 0.4, W - 8, S.y * 0.6 - 4), 0.88); c.nine("h_frm", r, 50.4, 18, false); var x := r.position.x + 20; var y := S.y - 126
		c.tx(Kit.TI, BN.GM[k][0], x, y, c.fpx(Kit.TI, BN.GM[k][0], 25, W - 40), Kit.GLD); var t: String = NDG.title[k]; c.tx(Kit.B8, t, x, y + 30, c.fpx(Kit.B8, t, 14, W - 40), Kit.CRM)
		c.btn(Rect2(x - 4, S.y - 66, W - 32, 48), "Орох", start.bind(k), 0, 19)
	return 0
func val(k: String) -> String: var v: float = BN.nd[k].best; return "—" if v <= 0 else GS.f(v) + " оноо" if k == "a" else "%.1f сек" % (v / 10) if k == "r" else GS.f(v) + " ялалт"
func _me(c: Kit) -> float:
	var S := c.size; var k := g(); var n: int = 3 - BN.nd[k].n; c.panel(Rect2(Vector2.ZERO, S)); var p := Rect2(10, 10, S.x - 20, S.y - 196); pic(c, k, p); shade(c, Rect2(p.position.x, p.end.y - 40, p.size.x, 40), 0.7); var W := (S.x - 32) / 3; var y := p.end.y + 7
	for i in 3:
		var r := Rect2(12 + i * (W + 4), y, W, 54); c.tile(r, 1.2, Color("c99a4a"), 9); c.tx(Kit.B7, ["Өнөөдөр", "Нийт" if k == "w" else "Рекорд", "Цол"][i], r.get_center().x, y + 15, 12, Kit.SM, 0)
		if i == 0: dots(c, r.get_center().x - 27, y + 37, n, 7)
		else: var s: String = val(k) if i == 1 else BN.ntitle(k) if BN.ntitle(k) else "Цолгүй"; c.tx(Kit.B9, s, r.get_center().x, y + 37, c.fpx(Kit.B9, s, 15, W - 8), Color.WHITE if i == 1 else Y8, 0)
	if k == "w": c.btn(Rect2(16, S.y - 116, S.x - 32, 48), "Дадлага", play, 0, 18, "үнэгүй"); c.btn(Rect2(16, S.y - 64, S.x - 32, 46), "Цол, шагнал", go("nd:ti"), 1, 17)
	else: c.btn(Rect2(16, S.y - 118, S.x - 32, 52), "Оролцох" if n else "Маргааш дахин", play, 0, 20, "100", n < 1, "", "i_gold"); c.btn(Rect2(16, S.y - 64, S.x - 32, 46), "Дадлага", play, 1, 17, "үнэгүй")
	return 0
func play() -> void: w.say("Энэ тоглоом дараагийн алхамд орно")
func _more(c: Kit) -> float:
	var k := g(); var W := c.size.x; var y := 0.0
	if k == "w": y = fest(c)
	y = train(c, y, k); if k == "w": return y
	var T: Array = HU.D["art" if k == "a" else "rat"]; var H: Array = BN.AHOW if k == "a" else BN.RHOW; var A: Array = BN.AALT if k == "a" else BN.RALT; c.tx(Kit.TI, "Цолнууд", 8, y + 12, 18, Kit.GLD); y += 27
	for i in T.size():
		var on: bool = BN.nd[k].t >= i; var r := Rect2(0, y, W, 50); c.tile(r, 1.6 if on else 1.0, Color("8fe36a") if on else Color("c99a4a66"), 9); c.fit("u_em_medal" if on else "u_em_lock", Rect2(10, y + 11, 28, 28)); c.tx(Kit.B8, T[i], 48, y + 16, 15, Color.WHITE); c.tx(Kit.B7, H[i], 48, y + 35, c.fpx(Kit.B7, H[i], 12.5, W - 140), Kit.SM); c.row([["i_alt", 20], [Kit.B9, "+%d" % A[i], 15, Y8]], W - 12, y + 25, 5, 1); y += 55
	return y
func train(c: Kit, y: float, k: String) -> float:
	var W := c.size.x; c.tx(Kit.TI, "Бэлтгэл", 8, y + 12, 18, Kit.GLD); y += 27
	for t in BN.GM[k][1]:
		var l := BN.nl(t); var co := BN.ncost(t); var lf: float = BN.ntT.get(t, 0.0) - GS.now(); var full := l >= 10; c.tile(Rect2(0, y, W, 74), 1.0, Color("c99a4a88"), 10); c.fit(PIC[t], Rect2(10, y + 13, 48, 48)); var X := W - 68 - 142
		c.tx(Kit.B8, BN.TRN[t][0], 68, y + 17, 15.5, Color.WHITE); c.tx(Kit.B9, "%d / 10" % l, 68 + X, y + 17, 14, Y8, 1); c.bar(Rect2(68, y + 31, X, 9), l / 10.0); var P := []
		if not full: for x in co: P += [["i_" + x, 19], [Kit.B9, GS.f(co[x]), 14, Kit.GRN if GS.res[x] >= co[x] else Kit.RED]]
		if P: c.row(P, 68, y + 57, 5, -1)
		c.btn(Rect2(W - 130, y + 14, 120, 46), "Дүүрсэн" if full else GS.T(lf) if lf > 0 else "Бэлтгэх", w.act(BN.ntrain.bind(t)), 0, 16, "", full or lf > 0 or not GS.has(co)); y += 80
	return y + 6
func fest(c: Kit) -> float:
	var W := c.size.x; var y := 0.0; c.tx(Kit.TI, "Барилдаан", 8, 12, 18, Kit.GLD); c.tx(Kit.B7, "19–23 цагт", W - 8, 12, 14, Y8, 1); y = 27
	for i in 3:
		var F: Array = BN.WST[i]; var e := BN.wev(i); var lk := BN.wlock(i); var op: bool = lk == "" and GS.now() >= e[0]; var r := Rect2(0, y, W, 70); c.tile(r, 1.8 if op else 1.0, Color("8fe36a") if op else Color("c99a4a88"), 10); c.fit("u_wr%d" % [1, 5, 15][i], Rect2(8, y + 6, 58, 58), Color(0.35, 0.33, 0.32) if lk else Color.WHITE); var X := W - 78 - 136
		c.tx(Kit.B8, F[0], 78, y + 17, 15.5, Color.WHITE); c.tx(Kit.B7, F[1], 78, y + 36, 13, Kit.SM); var s: String = lk if lk else "Нээлттэй! %s үлдсэн" % BN.dhm(e[1] - GS.now()) if op else "Эхлэхэд %s" % BN.dhm(e[0] - GS.now()); c.tx(Kit.B8, s, 78, y + 55, c.fpx(Kit.B8, s, 13, X), Kit.ORG if lk else Kit.GRN if op else Y8)
		c.btn(Rect2(W - 130, y + 12, 120, 46), "Эхлэх" if op else "Түгжээтэй" if lk else "Хүлээнэ", play, 0, 16, str(100 + 30 * (BN.nd.w.t + 1)) if op else "", not op, "", "i_gold"); y += 76
	return y + 4
func _wt(c: Kit) -> float:
	var W := c.size.x; var y := 0.0; var n := 4; var q := (W - 18) / n; var me: int = BN.nd.w.t
	for i in 3:
		var F: Array = BN.WST[i]; c.tx(Kit.TI, F[0], 8, y + 12, 19, Color(BN.WCOL[i])); c.tx(Kit.B7, F[1] + " 19–23 цаг", W - 8, y + 12, 13.5, Kit.SM, 1); y += 28; var L: Array = F[2]
		for j in L.size():
			var a: Array = L[j]; var on: bool = me >= a[0]; var r := Rect2((j % n) * (q + 6), y + (j / n) * 146, q, 140); c.tile(r, 1.6 if on else 1.0, Color(BN.WCOL[i]) if on else Color("c99a4a66"), 10); c.fit("u_wr%d" % a[0], Rect2(r.position + Vector2(8, 8), Vector2(q - 16, 72)), Color.WHITE if on else Color(0.5, 0.48, 0.46))
			var t: String = HU.D.wrt[a[0]]; c.tx(Kit.B8, t, r.get_center().x, r.position.y + 92, c.fpx(Kit.B8, t, 14, q - 12), Color(BN.WCOL[i]), 0); var h: String = "%d дараалж ял" % a[1] if a[1] else "%sтай барилдаж ял" % HU.D.wrt[a[0] - 1]
			c.tx(Kit.B7, h, r.get_center().x, r.position.y + 109, c.fpx(Kit.B7, h, 12, q - 12), Kit.SM, 0); c.row([["i_gold", 17], [Kit.B9, GS.f(500 * (a[0] + 1)), 13.5, Color.WHITE]] + ([["i_alt", 17], [Kit.B9, str(BN.WALT[a[0]]), 13.5, Color.WHITE]] if BN.WALT[a[0]] else []), r.get_center().x, r.position.y + 126, 5)
		y += ceili(L.size() / float(n)) * 146 + 8
	return y
