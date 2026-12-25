extends Page
# Store, market, animals, workers and family.
const IN6 := ["meat", "milk", "wool", "grain", "wood", "stone"]; const NM6 := {stone = "Чулуу"}
const AN := ["honi", "yamaa", "uher", "aduu", "temee"]; const WKS := ["modcex", "airag", "aaruul", "tos", "esgii", "buuz"]; const WN := ["Мод, чулуу", "Айраг", "Ааруул", "Тос", "Эсгий", "Бууз"]
var item := ""; var n := 0.0; var sr := Rect2(); var fr := "meat"; var to := "wood"; var q := {honi = 1, yamaa = 1, uher = 1, aduu = 1, temee = 1}; var wt := 0
func has(k: String) -> bool: return k in ["agh", "sell", "market", "mal", "wk", "fam"]
func title(k: String) -> String: return {agh = "Агуулах", market = "Зах", mal = "Мал", wk = "Ажилчид", fam = "Гэр бүл"}[k]
func bg(k: String) -> String: return {agh = "agh", market = "trade", mal = "mal"}.get(k, "life")
func nm(k: String) -> String: return NM6.get(k, GS.D.items.get(k, [""])[0])
func gold(c: Kit, x: float, y: float) -> void: c.row([["i_gold", 25], [Kit.B9, GS.cn(GS.res.gold), 17, Color("ffe08a")]], x, y, 5, 1)
func up(c: Kit, r: Rect2, b: String) -> void: c.btn(Rect2(r.end.x - 104, r.position.y + 3, 104, 40), "Ахиж байна" if GS.upg.has(b) else "Lv %d ▲" % GS.lv(b), go("bld:" + b), 0, 15)
func header(c: Kit, k: String, r: Rect2) -> void:
	var y := r.position.y + 23
	if k in ["agh", "market", "mal"]: up(c, r, {agh = "horgo", market = "market", mal = "hashaa"}[k]); gold(c, r.end.x - 120, y)
	elif k == "wk":
		var P := GS.people(); for i in 2: c.btn(Rect2(r.position.x + 10 + i * 144, r.position.y + 3, 138, 40), ["Ажилчин %d", "Харуул %d"][i] % [P.w, P.g][i], w.act(func(): wt = i), 0 if wt == i else 1, 15)
		if wt == 0: c.btn(Rect2(r.end.x - 90, r.position.y + 3, 90, 40), "Авто", w.act(auto), 1, 15)
func layout(k: String, r: Rect2) -> Array:
	if k == "sell": var z := Rect2(r.get_center() - Vector2(230, 120), Vector2(460, 240)); return [[z, _sell]]
	var a := roundf(r.size.x * 0.32); var L := Rect2(r.position, Vector2(a, r.size.y)); var R := Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y + 6)
	match k:
		"agh": return [[L, _agh], [R, _goods]]
		"mal": return [[L, _pen], [R, _herd]]
		"wk": return [[L, _ppl], [R, _jobs if wt == 0 else _guard]]
		"fam": return [[Rect2(r.position, r.size + Vector2(0, 6)), _fam]]
	var W := (r.size.x - 14) / 3; return [[Rect2(r.position, Vector2(W, r.size.y)), _swap], [Rect2(r.position + Vector2(W + 7, 0), Vector2(W, r.size.y)), _deal], [Rect2(r.position + Vector2(2 * W + 14, 0), Vector2(W, r.size.y)), _buy]]

# ---- store
func keep(k: String) -> float:  # «sell everything» leaves what the village needs: food for 12 hours, felt for the gers, butter for medicine
	match k:
		"grain", "wood": return INF
		"aaruul": return ceilf(EC.foodh() * 1.2)
		"meat": return ceilf(EC.foodh() * 12)
		"tos": return 40.0
		"esgii": var s := 0.0; for g in GS.GERS: s += GS.costs(g).get("esgii", 0.0) if GS.lv(g) > 0 else 0.0; return s
	return 0.0
func goods() -> Array: return ["meat", "milk", "wool", "grain", "wood", "stone"] + ["airag", "aaruul", "tos", "esgii", "buuz", "arkhi", "eezgii", "boortsog", "shirdeg", "guril"].filter(func(k): return GS.res[k] >= 1)
func total() -> float:
	var s := 0.0
	for k in goods(): if k != "stone" and GS.res[k] > keep(k): s += floorf((GS.res[k] - keep(k)) * GS.price(k) * GS.sell_mult())
	return s
func _agh(c: Kit) -> float:
	var S := c.size; var H := S.y - 55; c.panel(Rect2(0, 0, S.x, H)); c.fit(GS.pic("horgo"), Rect2(24, 14, S.x - 48, H - 164)); var y := H - 140; var cx := S.x / 2
	c.row([[Kit.B8, "Багтаамж", 14.5, Kit.CRM], [Kit.B9, GS.N(GS.cap()), 18, Color.WHITE]], cx, y, 7); c.row([[Kit.B8, "Цехийн бараа", 14.5, Kit.CRM], [Kit.B9, GS.N(round(GS.cap() / 10)), 18, Color.WHITE]], cx, y + 26, 7)
	c.row([[Kit.B8, "Бүтэн үнэ", 14.5, Kit.CRM], [Kit.B9, "%s / %s" % [GS.cn(GS.sold), GS.cn(GS.quota())], 16, Color("ffd770")]], cx, y + 58, 7); c.bar(Rect2(24, y + 74, S.x - 48, 9), GS.sold / GS.quota()); c.tx(Kit.B7, "Дараа нь 50% үнээр", cx, y + 100, 13, Kit.SM, 0)
	var hw := (S.x - 7) / 2; c.btn(Rect2(0, S.y - 48, hw, 46), "Солилцоо", go("market"), 1, 16); c.btn(Rect2(hw + 7, S.y - 48, hw, 46), "Цүнх", go("bag"), 1, 16); return 0
func _goods(c: Kit) -> float:
	var S := c.size; var G := goods(); var N := 3; var W := (S.x - 7 * (N - 1)) / N; var t := total(); var H := (S.y - 6 - 62 - 7) / 2
	for i in G.size():
		var k: String = G[i]; var r := Rect2((i % N) * (W + 7), (i / N) * (H + 7), W, H); c.panel(r, 18); c.hit(r, pick.bind(k)); var p: float = GS.res[k] / GS.cap_of(k); var cx := r.get_center().x
		c.fit("i_" + k, Rect2(r.position + Vector2(18, 14), Vector2(W - 36, H - 78))); c.tx(Kit.B9, GS.N(GS.res[k]), cx, r.end.y - 49, 18, Color.WHITE, 0); c.tx(Kit.B7, nm(k), cx, r.end.y - 31, 13, Kit.CRM, 0); c.bar(Rect2(r.position.x + 18, r.end.y - 20, W - 36, 5), p, Color("7fc24a") if p < 0.9 else Color("e0603a"))
	var h := ceilf(G.size() / float(N)) * (H + 7)
	c.btn(Rect2(S.x * 0.12, maxf(h, S.y - 64), S.x * 0.76, 58), "Бүгдийг зарах", func(): w.find("ask").confirm("Тариа, мод, хэрэгтэй нөөцийг үлдээгээд бусдыг зарна", "%s зоос" % GS.N(t), sell_all), 0, 20, GS.f(t), t < 1, "", "i_gold"); return maxf(h, S.y - 64) + 64
func sell_all() -> void:
	var g: float = GS.res.gold
	for k in goods(): if k != "stone" and GS.res[k] > keep(k): GS.sell(k, GS.res[k] - keep(k))
	GS.say("+%s зоос" % GS.f(GS.res.gold - g))
func pick(k: String) -> void:
	if k == "stone": GS.say("Чулууг барилгад зарцуулна, зарахгүй"); return
	item = k; n = floorf(GS.res[k]); if n < 1: GS.say(nm(k) + " алга"); return
	w.ask("sell")
func _sell(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); var M := floorf(GS.res[item]); n = clampf(n, 0, M)
	c.tile(Rect2(18, 18, 74, 74), 2, Color("c99a4a99"), 12); c.fit("i_" + item, Rect2(24, 24, 62, 62)); c.tx(Kit.TI, nm(item), 106, 36, 22, Kit.GLD); c.row([[Kit.B9, GS.f(n), 24, Color.WHITE], [Kit.B8, "/ " + GS.f(M), 15, Kit.SM]], 106, 70, 6, -1)
	sr = Rect2(36, 104, S.x - 72, 36); load("res://w_army.gd").slider(c, sr, n / maxf(1, M), slide); var W := (S.x - 57) / 4
	for i in 4: c.btn(Rect2(18 + i * (W + 7), 144, W, 32), ["25%", "50%", "75%", "Бүгд"][i], w.act(func(): n = floorf(M * (i + 1) / 4.0)), 1, 13)
	c.btn(Rect2(18, 184, S.x - 36, 48), "Зарах  +" + GS.f(n * GS.price(item) * GS.sell_mult()), func(): GS.sell(item, n); w.unsheet(); w.redraw(), 0, 19, "", n < 1, "i_gold"); return 0
func slide(p: Vector2) -> void: n = roundf(floorf(GS.res[item]) * clampf((p.x - sr.position.x) / sr.size.x, 0, 1)); w.spanes[0].k.queue_redraw()

# ---- market
func loss() -> float: return maxf(0.1, 0.3 - 0.015 * (maxi(1, GS.lv("market")) - 1))
func blim() -> float: return 15000.0 + 6000 * (maxi(1, GS.lv("market")) - 1)
func buylim() -> float: return 20000.0 + 5000 * (maxi(1, GS.lv("market")) - 1)
func get_for(a: float) -> float: return floorf(a * GS.price(fr) * (1 - loss()) / GS.price(to))
func _swap(c: Kit) -> float:
	var S := c.size; var H := S.y - 55; c.panel(Rect2(0, 0, S.x, H)); var g := 6.0; var W := (S.x - 36 - 2 * g) / 3; var h := (H - 84 - 2 * g - 6) / 4
	for j in 2:
		var y := 16 + j * (2 * h + g + 30); c.tx(Kit.TI, ["Өгөх", "Авах"][j], S.x / 2, y + 11, 18, Kit.GLD, 0)
		for i in 6:
			var k: String = IN6[i]; var r := Rect2(18 + (i % 3) * (W + g), y + 26 + (i / 3) * (h + g), W, h); var on: bool = k == (fr if j == 0 else to)
			c.hit(r, w.act(set_br.bind(j, k))); c.ring(r, 3 if on else 1.5, Color("ffd770") if on else Color("c99a4a66"), 10, Color("6b1c10") if on else Color("0d0704bb")); c.fit("i_" + k, r.grow(-6))
	var hw := (S.x - 7) / 2; c.btn(Rect2(0, S.y - 48, hw, 46), "Агуулах", go("agh"), 1, 15); c.btn(Rect2(hw + 7, S.y - 48, hw, 46), "Захиалга", go("orders"), 1, 15); return 0
func set_br(j: int, k: String) -> void:
	if j == 0: fr = k; to = to if to != k else ("wood" if k != "wood" else "meat")
	else: to = k; fr = fr if fr != k else ("meat" if k != "meat" else "wood")
func _deal(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var hv := floorf(GS.res[fr]); var lim := blim(); var left := lim - GS.brd; var h := (S.y - 100) / 3; var room: float = GS.cap_of(to) - GS.res[to]
	c.row([["i_" + fr, 34], [Kit.B9, "➜", 22, Color("ffd770")], ["i_" + to, 34]], S.x / 2, 34, 12)
	for i in 3:
		var a: float = minf([10.0, 50.0, hv][i], left); var g := get_for(a); c.btn(Rect2(18, 60 + i * h, S.x - 36, minf(62, h - 7)), "%s ➜ %s" % [GS.N(a), GS.N(minf(g, room))], w.act(trade.bind(a)), 0, 19, "" if i < 2 else "Бүгд", a < 1 or a > hv or g < 1 or room < 1)
	var ft := "Өнөөдөр %s / %s · Хураамж %d%%" % [GS.cn(GS.brd), GS.cn(lim), int(loss() * 100)]; c.tx(Kit.B7, ft, S.x / 2, S.y - 24, c.fpx(Kit.B7, ft, 13, S.x - 36), Kit.SM, 0); return 0
func trade(a: float) -> void:
	var g := get_for(a); var room := floorf(GS.cap_of(to) - GS.res[to]); if g > room: g = room; a = minf(GS.res[fr], ceilf(g * GS.price(to) / (GS.price(fr) * (1 - loss()))))
	GS.res[fr] -= a; GS.res[to] += g; GS.brd += int(a); GS.say("%s %s ➜ %s %s" % [GS.f(a), nm(fr), GS.f(g), nm(to)])
func _buy(c: Kit) -> float:
	var S := c.size; var H := S.y - 55; c.panel(Rect2(0, 0, S.x, H)); c.tx(Kit.TI, "Зоосоор авах", S.x / 2, 30, 20, Kit.GLD, 0); var h := (H - 84) / 3; var W := (S.x - 36 - 44 - 7) / 2
	for i in 3:
		var k: String = ["wood", "stone", "grain"][i]; var y := 52 + i * h; c.fit("i_" + k, Rect2(16, y, 40, h - 8))
		for j in 2: var a: int = [1000, 10000][j]; var p := ceilf(a * GS.price(k) * GS.sell_mult() * 4); c.btn(Rect2(62 + j * (W + 7), y, W, minf(56, h - 7)), "+" + GS.f(a), w.act(func(): GS.res.gold -= p; GS.res[k] += a; GS.buyd += a), 0, 15, GS.f(p), GS.res.gold < p or GS.buyd + a > buylim() or GS.res[k] + a > GS.cap(), "", "i_gold")
	c.tx(Kit.B7, "Өнөөдөр %s / %s" % [GS.cn(GS.buyd), GS.cn(buylim())], S.x / 2, H - 22, 13, Kit.SM, 0); c.btn(Rect2(0, S.y - 48, S.x, 46), "Найр, эм", go("feast"), 1, 16); return 0

# ---- animals
func cap1() -> int: return int(GS.D.pencap[GS.lv("hashaa")])
func cost(k: String, m: int) -> float:
	var s := 0.0
	for i in m: s += EC.herd_cost(k, GS.an[k] + i)
	return s
func _pen(c: Kit) -> float:
	var S := c.size; var H := S.y - 55; c.panel(Rect2(0, 0, S.x, H)); c.fit("cp0_1", Rect2(24, 14, S.x - 48, H - 94)); var t := 0; for k in AN: t += GS.an[k]
	c.tx(Kit.B9, "%d / %d" % [t, cap1() * 5], S.x / 2, H - 58, 24, Color.WHITE, 0); c.bar(Rect2(24, H - 34, S.x - 48, 11), t / float(cap1() * 5))
	var hw := (S.x - 8) / 3; for i in 3: c.btn(Rect2(i * (hw + 4), S.y - 48, hw, 46), ["Өвөл", "Отор", "Тамга"][i], go(["winter", "otor", "seal"][i]), 1, 15)
	return 0
func _herd(c: Kit) -> float:
	var S := c.size; var W := (S.x - 14) / 3; var H := (S.y - 6 - 7) / 2; var M := cap1()
	for i in 5:
		var k: String = AN[i]; var a: Dictionary = GS.D.an[k]; var r := Rect2((i % 3) * (W + 7), (i / 3) * (H + 7), W, H); c.panel(r, 18); c.fit("an_" + k, Rect2(r.position + Vector2(12, 12), Vector2(W * 0.4, H - 104))); var x := r.position.x + W * 0.4 + 20; var bw := r.end.x - 16 - x
		c.tx(Kit.TI, a.n if k != "aduu" else "Морь", x, r.position.y + 21, 17, Kit.GLD); c.bar(Rect2(x, r.position.y + 34, bw, 14), GS.an[k] / float(M)); c.tx(Kit.B9, "%d / %d" % [GS.an[k], M], x + bw / 2, r.position.y + 41, 11.5, Color.WHITE, 0)
		var P := []; for u in ["meat", "milk", "wool", "gold"]: if a[u] > 0: P += [["i_" + u, 16 if u == "gold" else 18], [Kit.B9, str(int(a[u])), 14, Color.WHITE]]
		if P.size() > 4: c.row(P.slice(0, 4), x, r.position.y + 62, 4, -1); c.row(P.slice(4), x, r.position.y + 82, 4, -1)
		else: c.row(P, x - (8 if H < 155 else 0), r.position.y + (60 if H < 155 else 63), 2 if H < 155 else 3, -1)
		var room: int = M - GS.an[k]; var lo := H < 155; var y := r.end.y - (75 if lo else 81); var bx := r.position.x + 14; var BW := W - 28
		if room < 1: c.tx(Kit.B8, "Хашаа дүүрэн", bx + BW / 2, y + 40, 15, Kit.ORG, 0); continue
		q[k] = clampi(q[k], 1, room); var p := cost(k, q[k])
		for j in 2: c.btn(Rect2(bx + j * (BW - 46), y, 46, 29 if lo else 32), ["−", "+"][j], w.act(func(): q[k] = clampi(q[k] + [-1, 1][j], 1, room)), 1, 20)
		c.tx(Kit.B9, str(q[k]), bx + BW / 2, y + 15, 19, Color.WHITE, 0); c.btn(Rect2(bx, y + (30 if lo else 34), BW, 34 if lo else 36), "Авах " + GS.N(p), w.act(func(): GS.res.gold -= p; GS.an[k] += q[k]; GS.say("+%d %s" % [q[k], a.n]); q[k] = 1), 0, 15, "", GS.res.gold < p, "i_gold")
	var z := Rect2(2 * (W + 7), H + 7, W, H); c.panel(z, 18); c.tx(Kit.TI, "Минутад", z.get_center().x, z.position.y + 26, 18, Kit.GLD, 0); var n := 0
	var R := EC.rate()
	for u in EC.HERD:
		var o := z.position + Vector2(18 + (n % 2) * (W - 28) / 2, 44 + (n / 2) * (H - 56) / 2); var iw := minf(34, W * 0.16); c.fit("i_" + u, Rect2(o, Vector2(iw, (H - 60) / 2))); c.tx(Kit.B9, "+%d" % roundi(R[u]), o.x + iw + 4, o.y + (H - 60) / 4, minf(15, W * 0.082), Kit.GRN); n += 1
	return 0

# ---- workers, guards, family
func _ppl(c: Kit) -> float:
	var S := c.size; var P := GS.people(); c.panel(Rect2(0, 0, S.x, S.y)); var cx := S.x / 2; c.row([[Kit.B9, "%d / %d" % [P.t, P.m], 28, Color.WHITE], [Kit.B8, "хүн", 17, Kit.GLD]], cx, 40); c.bar(Rect2(26, 64, S.x - 52, 12), P.t / float(P.m)); var fw := minf(minf(38, (S.x - 40) / 6), (S.y - 190) / ceilf(P.t / 6.0) - 2)
	for i in P.t: var r: int = i / 6; c.face(i, Rect2(cx - fw * 3 + (i % 6) * fw + 2, 92 + r * (fw + 2), fw - 4, fw - 4), i >= P.w)
	var work := 0; for k in GS.wk: work += GS.wk[k]
	var fr2: int = P.w - work; c.tx(Kit.B8, "%d хүн сул" % fr2 if fr2 > 0 else "Бүгд ажилтай", cx, S.y - 80, 16, Kit.GRN if fr2 > 0 else Kit.CRM, 0); c.btn(Rect2(18, S.y - 62, S.x - 36, 46), "Гэр бүл", go("fam"), 1, 16); return 0
func auto() -> void: GS.wauto = true; GS.staff()
func adj(k: String, d: int) -> void:
	var s := 0; for x in GS.wk: s += GS.wk[x]
	if d > 0 and s >= GS.people().w: GS.say("Сул хүн алга"); return
	GS.wauto = false; GS.wk[k] = clampi(GS.wk[k] + d, 0, GS.wslots(k))
func _jobs(c: Kit) -> float:
	var S := c.size; var W := (S.x - 7) / 2; var H := (S.y - 6 - 14) / 3; var si := 0
	for i in 6:
		var k: String = WKS[i]; var r := Rect2((i % 2) * (W + 7), (i / 2) * (H + 7), W, H); c.panel(r, 18); c.fit(GS.pic(k), Rect2(r.position + Vector2(12, 12), Vector2(70, H - 24))); var x := r.position.x + 90; var N := GS.wslots(k); var m: int = GS.wk[k]; var fw := minf(28, (W - 90 - 112) / N)
		var nr := fw < 17; c.tx(Kit.TI, WN[i], x, r.position.y + 23, c.fpx(Kit.TI, WN[i], 17, W - (104 if nr else 196)), Kit.GLD)
		if nr: c.tx(Kit.B9, "%d/%d" % [m, N], x, r.position.y + 50, 17, Color.WHITE)
		else: for j in N: c.face(si + j, Rect2(x + j * fw, r.position.y + 38, fw - 2, fw - 2), false, j >= m)
		si += m; var v := roundi(GS.wspeed(k) * 100); c.tx(Kit.B9, "%d%%" % v, x, r.end.y - 21, 15, Kit.GRN if v >= 100 else Kit.ORG)
		for j in 2: c.btn(Rect2(r.end.x - 104 + j * 46, r.get_center().y - (12 if nr else 24), 44, 44 if nr else 48), ["−", "+"][j], w.act(adj.bind(k, [-1, 1][j])), 0, 24, "", m < 1 if j == 0 else m >= N)
	return 0
func _guard(c: Kit) -> float:
	var S := c.size; var P := GS.people(); c.panel(Rect2(0, 0, S.x, S.y - 6)); c.tx(Kit.TI, "Харуулын байр", S.x / 2, 36, 22, Kit.GLD, 0); c.tx(Kit.B9, "%d / %d" % [P.g, P.P], S.x / 2, 82, 32, Color.WHITE, 0)
	for i in P.P: c.face(i, Rect2(S.x / 2 - P.P * 27 + i * 54 + 3, 112, 48, 48), true, i >= P.g)
	for j in 2: c.btn(Rect2(S.x / 2 - 74 + j * 78, 180, 70, 54), ["−", "+"][j], w.act(func(): GS.guards = clampi(P.g + [-1, 1][j], 0, P.P)), 0, 28, "", P.g < 1 if j == 0 else P.g >= P.P)
	return 0
func _fam(c: Kit) -> float:
	var S := c.size; var P := GS.people(); var N := 4; var W := (S.x - 21) / N; var H := 92.0
	for i in P.t:
		var r := Rect2((i % N) * (W + 7), (i / N) * (H + 7), W, H); var g: bool = i >= P.w; var o: Array = GS.D.npc[i % GS.D.npc.size()]; c.panel(r, 18); c.face(i, Rect2(r.position + Vector2(14, 20), Vector2(52, 52)), g); var t: String = o[0] if not g else "Харуул %d" % (i - P.w + 1)
		c.tx(Kit.TI, t, r.position.x + 74, r.position.y + 36, c.fpx(Kit.TI, t, 16, W - 88), Kit.GLD); var s: String = o[1] if not g else "Харуул"; c.tx(Kit.B7, s, r.position.x + 74, r.position.y + 58, c.fpx(Kit.B7, s, 13, W - 88), Kit.CRM)
	return ceilf(P.t / float(N)) * (H + 7)
