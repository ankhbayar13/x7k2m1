extends Page
# «Клан дайн» (clanwar) and the dock with the sea battles: «Усан флот» (fleet), «Хөлөг ба чадвар» (ships).
const TN := {clanwar = "Клан дайн", fleet = "Усан флот", ships = "Хөлөг ба чадвар"}
var sel := 0; var tac := -1
func has(k: String) -> bool: return TN.has(k)
func title(k: String) -> String: return TN[k]
func bg(_k: String) -> String: return "field"
func live(_k: String) -> bool: return true
func ok(k: String) -> bool: return WG.here() if k == "clanwar" else NV.here() and WG.here()
func enter(k: String) -> void: ok(k)
func header(c: Kit, k: String, r: Rect2) -> void:
	if not ok(k): return
	var x := r.end.x - 4; var y := r.get_center().y
	if k == "clanwar": c.tx(Kit.B7, "Дуусахад %s" % _days(CW.left()), x, y, 15, Kit.CRM, 1)
	elif k == "ships": var p := x; for q in ["alt", "gold", "wood"]: var s := GS.N(GS.res.get(q, 0.0)); c.tx(Kit.B9, s, p, y, 15, Kit.CRM, 1); p -= c.tw(Kit.B9, s, 15) + 6; p -= c.iw("i_" + q, 22); c.ich("i_" + q, p, y, 22); p -= 16
	else: var e := "%d / %d" % [CP.energy(), CP.STM]; c.tx(Kit.B9, e, x, y, 17, Color("9fd4ff"), 1); c.tx(Kit.B9, "⚡", x - c.tw(Kit.B9, e, 17) - 6, y, 17, Color("ffd24a"), 1)
func _days(s: float) -> String: return "%dө %dц" % [s / 86400, fmod(s, 86400) / 3600]
func layout(k: String, r: Rect2) -> Array:
	if not ok(k): return [[r, _wait]]
	var o := r.position; var S := r.size
	match k:
		"clanwar": var W := floorf(S.x * 0.62); return [[Rect2(o, Vector2(S.x, 78)), _score], [Rect2(o + Vector2(0, 86), Vector2(W, S.y - 86)), _bases], [Rect2(o + Vector2(W + 10, 86), Vector2(S.x - W - 10, S.y - 86)), _plan]]
		"ships": return [[r, _ships]]
	var W := floorf(S.x * 0.4); return [[Rect2(o, Vector2(W, S.y)), _dock], [Rect2(o + Vector2(W + 10, 0), Vector2(S.x - W - 10, S.y)), _seas]]
func _wait(c: Kit) -> float: c.tx(Kit.B7, "Зураг ачаалж байна", c.size.x / 2, c.size.y / 2, 16, Kit.CRM, 0); w.get_tree().create_timer(0.5).timeout.connect(w.redraw); return 0.0

# ---- clan war
func _score(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y), 15); var T := CW.total(); var a: Array = CW.CL[CW.my]; var b: Array = CW.CL[CW.opp()]; var x := S.x / 2
	for i in 2:
		var q: Array = [a, b][i]; var fx := 20.0 if i == 0 else S.x - 20 - 38; c.flat(Rect2(fx, 14, 38, 40), Color(q[1])); c.shape(0, Rect2(fx, 40, 38, 22), 10, Color(q[1])); c.fit("b_flag", Rect2(fx + 4, 18, 30, 34)); var tx_ := 70.0 if i == 0 else S.x - 70
		c.tx(Kit.TI, q[0], tx_, 26, 21, Kit.GLD, -1 if i == 0 else 1); c.tx(Kit.B7, ("Таны оноо %d" % CW.own) if i == 0 else "Энэ 7 хоногийн дайсан", tx_, 51, 12.5, Kit.SM, -1 if i == 0 else 1)
	var W := minf(300, S.x - 480); var f := float(T[0]) / maxf(1, T[0] + T[1]); var r := Rect2(x - W / 2, 45, W, 12); c.box(r.grow(1.5), Color("c99a4a"), 0, Color.WHITE, 7); c.flat(r, Color(b[1])); c.flat(Rect2(r.position, Vector2(W * f, 12)), Color(a[1])); c.flat(Rect2(r.position.x + W * f - 1, 43, 2, 16), Color.WHITE)
	c.tx(Kit.B9, str(T[0]), r.position.x, 26, 25, Kit.WH); c.tx(Kit.B9, str(T[1]), r.end.x, 26, 25, Kit.WH, 1); c.tx(Kit.B7, "оноо", x, 27, 13, Kit.SM, 0); return 0.0
func _bases(c: Kit) -> float:
	var S := c.size; var W := (S.x - 8) / 2; var H := (S.y - 16) / 3; var L := CW.bases(); var me := WG.power()
	for i in 6:
		var e: Dictionary = L[i]; var r := Rect2((i % 2) * (W + 8), (i / 2) * (H + 8), W, H); var on := i == sel; var dn := c.hit(r, _pick.bind(i)); var wt := WG.left(e.id); c.tile(r, 2.4 if on else 1.0, Color("ffd24a") if on or dn else Color("c99a4a66")); var z := minf(54, H - 14); var y := r.get_center().y
		c.ring(Rect2(r.position.x + 8, y - z / 2, z, z), 1.4, Color("c99a4a"), 7, Color("2a1408")); c.fit(CW.TI[e.ty], Rect2(r.position.x + 12, y - z / 2 + 4, z - 8, z - 8), Color(0.5, 0.5, 0.5) if wt > 0 else Color.WHITE)
		var x := r.position.x + z + 18; c.tx(Kit.B9, e.n, x, y - 15, c.fpx(Kit.B9, e.n, 15, W - z - 80), Kit.GLD if e.real else Kit.CRM); c.ich("b_att", x, y + 13, 19); c.tx(Kit.B9, GS.f(e.p), x + 24, y + 14, 15, Kit.GRN if e.p < me * 0.85 else Kit.ORG if e.p < me * 1.1 else Kit.RED)
		if wt > 0: c.tx(Kit.B7, GS.tm(wt), r.end.x - 12, y + 14, 12, Kit.SM, 1); c.tx(Kit.B9, "Ялсан", r.end.x - 12, y - 13, 13, Kit.GRN, 1)
		else: c.tx(Kit.B9, "+%d" % CW.pts(e, -1), r.end.x - 12, y - 6, 18, Kit.WH, 1); c.tx(Kit.B7, "оноо", r.end.x - 12, y + 14, 11, Kit.SM, 1)
	return 0.0
func _pick(i: int) -> void: sel = i; w.redraw()
func _tac(i: int) -> void: tac = -1 if tac == i else i; w.redraw()
func _plan(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y), 16); var e: Dictionary = CW.bases()[sel]; c.tx(Kit.B9, "Тактик", 20, 20, 15, Kit.GLD); var last := CW.won_last() and not CW.got
	if last: c.btn(Rect2(S.x - 142, 8, 130, 28), "Өмнөх шагнал", _claim, 0, 12)
	var H := minf(33, (S.y - 146) / 4)
	for i in 4:
		var r := Rect2(14, 38 + i * (H + 3), S.x - 28, H); var on := tac == i; var dn := c.hit(r, _tac.bind(i)); var good := CW.right(e, i); c.tile(r, 2.2 if on else 1.0, Color("ffd24a") if on or dn else Color("8be08a") if good else Color("c99a4a55")); var t: Array = CW.TAC[i]; var y := r.get_center().y
		c.tx(Kit.B7, t[0], 26, y, 14, Kit.CRM); if t[1]: c.fit(CW.TI[t[1]], Rect2(S.x - 48, y - 12, 24, 24)); c.tx(Kit.B9, "−22%", S.x - 56, y, 13, Kit.GRN if good else Kit.SM, 1)
		else: c.tx(Kit.B9, "−5%", S.x - 26, y, 13, Kit.SM, 1)
	var P := CW.prize(e, tac); var x := 18.0; var y := S.y - 74
	for q in P: x += c.ich("i_" + q[0], x, y, 20) + 4; c.tx(Kit.B9, GS.N(q[1]), x, y + 1, 13, Kit.CRM); x += c.tw(Kit.B9, GS.N(q[1]), 13) + 10
	c.tx(Kit.B9, "+%d оноо" % CW.pts(e, tac), S.x - 20, y + 1, 15, Kit.GLD, 1); c.btn(Rect2(14, S.y - 58, S.x - 28, 48), "Дайрах", _hit, 0, 17, "дайсны хүч %s" % GS.f(CW.might(e, tac)), WG.left(e.id) > 0); return 0.0
func _claim() -> void: CW.claim(); w.redraw()
func _hit() -> void: CW.attack(w.main, CW.bases()[sel], tac)

# ---- the dock and the sea battles
func _cost(c: Kit, C: Dictionary, cx: float, y: float, px: float) -> void:
	var W := -8.0; for k in ["wood", "gold", "alt"]: if C.has(k): W += c.iw("i_" + k, px * 1.35) + 3 + c.tw(Kit.B9, GS.N(C[k]), px) + 8
	var x := cx - W / 2; for k in ["wood", "gold", "alt"]: if C.has(k): x += c.ich("i_" + k, x, y, px * 1.35) + 3; c.tx(Kit.B9, GS.N(C[k]), x, y + 1, px, Kit.CRM if GS.res.get(k, 0.0) >= C[k] else Kit.RED); x += c.tw(Kit.B9, GS.N(C[k]), px) + 8
func _dock(c: Kit) -> float:
	NV.tick(); var S := c.size; c.panel(Rect2(0, 0, S.x, S.y), 18); var L := NV.lv; c.tx(Kit.TI, NV.DN[L], 22, 26, c.fpx(Kit.TI, NV.DN[L], 20, S.x - 100), Kit.GLD); c.tx(Kit.B9, "Lv %d" % L, S.x - 22, 26, 17, Kit.CRM, 1)
	var h := S.y - 196; c.fit("ny%d" % maxi(1, L), Rect2(20, 42, S.x - 40, h), Color.WHITE if L else Color(0.5, 0.5, 0.5)); var y := 56 + h
	c.tx(Kit.B7, "Бие", S.x * 0.18, y, 13, Kit.SM); c.tx(Kit.B9, "+%d%%" % roundi((NV.HM[L] - 1) * 100), S.x * 0.18 + 32, y, 16, Kit.GRN); c.tx(Kit.B7, "Хүч", S.x * 0.58, y, 13, Kit.SM); c.tx(Kit.B9, "+%d%%" % roundi((NV.AM[L] - 1) * 100), S.x * 0.58 + 32, y, 16, Kit.GRN); y += 26
	var C := NV.cost(-1)
	if NV.job: c.tx(Kit.B7, "%s Lv %d: %s" % ["Зогсоол" if NV.job.k < 0 else NV.TY[NV.job.k].n, NV.job.lv, GS.tm(NV.left())], S.x / 2, y, 13.5, Kit.CRM, 0); c.btn(Rect2(20, S.y - 102, S.x - 40, 46), "Хурдасгах", _hurry, 0, 16, "%d Алт" % NV.rush())
	elif C: _cost(c, C, S.x / 2, y, 14); c.btn(Rect2(20, S.y - 102, S.x - 40, 46), "Lv %d болгох" % (L + 1), _build.bind(-1), 0, 16, GS.tm(C.t))
	else: c.tx(Kit.B7, "Хамгийн дээд түвшин", S.x / 2, S.y - 76, 14, Kit.SM, 0)
	c.btn(Rect2(20, S.y - 52, S.x - 40, 40), "Хөлөг ба чадвар", go("ships"), 1, 16); return 0.0
func _seas(c: Kit) -> float:
	var S := c.size; var H := (S.y - 24) / 4
	for i in 4:
		var r := Rect2(0, i * (H + 8), S.x, H); c.tile(r); var y := r.get_center().y; var ch := 21 + i; var n := CP.ns(ch) if i else 0; var d := CP.cleared(ch) if i else 0; var st := NV.stage(ch) if i else 0; var col: Color = NV.FAC[ch][1] if i else Color.WHITE; var p := CP.need(ch, st) if i else WG.power()
		var A: Array = NV.AT["nr%d" % (2 if i else 0)]; var t := c.pick(A[0]); var h := H - 8; var W: float = h * A[3] / A[4]; if t: c.tex(t, Rect2(14 + (90 - W) / 2, r.position.y + 4, W, h), col, Rect2(A[1], A[2], A[3], A[4]))
		c.tx(Kit.TI, "%s" % NV.FAC[ch][0] if i else "Дасгалын тулаан", 118, y - 15, 18, Kit.GLD); if i: c.tx(Kit.B7, "%d / %d" % [d, n], 126 + c.tw(Kit.TI, NV.FAC[ch][0], 18), y - 14, 13, Kit.GRN if d == n else Kit.SM)
		c.ich("b_att", 118, y + 14, 20); c.tx(Kit.B9, GS.f(p), 144, y + 15, 16, Kit.GRN if p <= WG.power() * 1.02 else Kit.RED)
		if i: var b := CP.base(ch, st, false); var x := 154 + c.tw(Kit.B9, GS.f(p), 16); x += c.ich("i_gold", x, y + 14, 18) + 4; c.tx(Kit.B9, GS.cn(b[0]), x, y + 15, 13, Kit.CRM); x += c.tw(Kit.B9, GS.cn(b[0]), 13) + 10; x += c.ich("i_meat", x, y + 14, 18) + 4; c.tx(Kit.B9, GS.cn(b[1]), x, y + 15, 13, Kit.CRM)
		else: c.tx(Kit.B7, "Адил хүчтэй флот", 158 + c.tw(Kit.B9, GS.f(p), 16), y + 15, 12.5, Kit.SM)
		c.btn(Rect2(S.x - 128, y - 24, 116, 48), "Тулах", _sail.bind(ch), 0, 18, "%d тэнхээ" % CP.COST if i else "үнэгүй")
	return 0.0
func _sail(ch: int) -> void:
	if ch < 22: NV.drill(w.main)
	else: NV.start(w.main, ch, NV.stage(ch))
func _hurry() -> void: NV.hurry(); w.redraw()
func _build(k: int) -> void: NV.build(k); w.redraw()
func _turn(k: int) -> void: NV.turn(k); w.redraw()
func _learn(k: int) -> void: NV.learn(k); w.redraw()
func _ships(c: Kit) -> float:
	NV.tick(); var S := c.size; var W := (S.x - 32) / 5; var H := maxf(196, S.y * 0.6)
	for k in 5:
		var L: int = NV.sh[k]; var r := Rect2(k * (W + 8), 0, W, H); var on: bool = NV.eq[k] and L > 0; c.tile(r, 1.8 if on else 1.0, Color("ffd24a") if on else Color("c99a4a66")); var x := r.get_center().x; var T: Dictionary = NV.TY[k]
		c.fit("nb%d" % k, Rect2(r.position + Vector2(10, 26), Vector2(W - 20, H - 128)), Color.WHITE if on else Color(0.55, 0.55, 0.58)); c.tx(Kit.B9, T.n, x, 15, c.fpx(Kit.B9, T.n, 14, W - 12), Kit.GLD, 0)
		c.tx(Kit.B9, "Lv %d" % L, r.position.x + 10, H - 90, 14, Kit.CRM); c.tx(Kit.B7, "♥ %d   ⚔ %d" % [roundi(T.hp * NV.HM[NV.lv] * NV.HL[L]), roundi(14 * T.at * NV.AM[NV.lv] * NV.AL[L])], r.end.x - 10, H - 90, 12.5, Kit.SM, 1)
		var C := NV.cost(k); if C: _cost(c, C, x, H - 68, 11.5)
		var bw := (W - 18) / 2
		c.btn(Rect2(r.position.x + 6, H - 52, bw, 42), "Орно" if on else "Амарна", _turn.bind(k), 1, 13, "", L < 1)
		if NV.job and NV.job.k == k: c.btn(Rect2(r.position.x + 12 + bw, H - 52, bw, 42), "%d Алт" % NV.rush(), _hurry, 0, 13, GS.tm(NV.left()))
		elif C: c.btn(Rect2(r.position.x + 12 + bw, H - 52, bw, 42), "Lv %d" % (L + 1), _build.bind(k), 0, 15, "", NV.job.size() > 0)
	var y := H + 8; var h := S.y - y
	for i in 5:
		var id: String = NV.SKI.keys()[i]; var a := 5 if i == 4 else i; var L: int = NV.sk[i]; var r := Rect2(i * (W + 8), y, W, h); c.tile(r); var z := minf(46, h * 0.44); c.fit("ni%d" % a, Rect2(r.position + Vector2(8, 8), Vector2(z, z))); var A: String = NV.ACT[a].n
		c.tx(Kit.B9, A, r.position.x + z + 14, y + 18, c.fpx(Kit.B9, A, 13, W - z - 20), Kit.GLD); c.tx(Kit.B7, "Lv %d" % L, r.position.x + z + 14, y + 37, 12.5, Kit.CRM); var N := c.lines(Kit.B7, NV.tell(id), 10.5, W - 14)
		for j in mini(2, N.size()): c.tx(Kit.B7, N[j], r.position.x + 8, y + z + 19 + j * 12, 10.5, Kit.SM)
		if L < 3: _cost(c, NV.KC[L + 1], r.position.x + (W - 58) / 2 - 2, r.end.y - 20, 11.5); c.btn(Rect2(r.end.x - 64, r.end.y - 35, 58, 30), "Lv %d" % (L + 1), _learn.bind(i), 0, 13)
	return 0.0
