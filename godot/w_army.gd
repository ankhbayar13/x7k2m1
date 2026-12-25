extends Page
# Soldiers (training, raising) and the smith's gear.
const TY := [["foot", "t_spr", "f", "yard", "ti_w4"], ["archer", "t_arc", "a", "range", "ti_w6"], ["cav", "t_cav", "c", "stable", "ti_w5"], ["siege", "", "s", "", "ti_w7"]]
const NM := [["Тариачин цэрэг", "Жадчин", "Жад бамбайт", "Сүхт дайчин", "Хүнд явган", "Шилдэг харуул", "Хишигтэн"], ["Анчин", "Нумчин", "Харваач", "Ахмад харваач", "Хүнд харваач", "Шилдэг харваач", "Хааны мэргэн"], ["Малчин морьтон", "Жадтай морьтон", "Морин харваач", "Жадчин морьтон", "Хүнд морьтон", "Морин жанжин", "Хааны морин цэрэг"], ["Чулуу шидэгч", "Хөнгөн катапульт", "Олсон катапульт", "Төмөр катапульт", "Их катапульт", "Галт катапульт", "Хааны их катапульт"]]
const RN := ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
var t := 0; var sel := 0; var n := 10; var sr := Rect2(); var art := ""
const GT := [["cav", "Морьт"], ["archer", "Харваач"], ["foot", "Явган"]]
const SL := {cav = [["helm", "Дуулга", "h"], ["armor", "Хуяг", "h"], ["boots", "Гутал", "a"], ["sabre", "Сэлэм", "a"], ["saddle", "Эмээл", "h"], ["belt", "Бүс", "a"]], archer = [["helm", "Малгай", "h"], ["armor", "Хуяг", "h"], ["boots", "Гутал", "a"], ["bow", "Нум", "a"], ["quiver", "Сумны уут", "a"], ["belt", "Бүс", "h"]], foot = [["helm", "Дуулга", "h"], ["armor", "Хуяг", "h"], ["boots", "Гутал", "a"], ["spear", "Жад", "a"], ["shield", "Бамбай", "h"], ["belt", "Бүс", "a"]]}
const GV := [3, 6, 10, 14, 19, 25]; const GC := [200, 800, 3000, 9000, 25000, 60000]; const GR := [1, 1, 2, 3, 5, 7]; const GM := [{}, {}, {wood = 300}, {wood = 600, wool = 400}, {wood = 1000, wool = 800, meat = 600}, {wood = 1500, wool = 1200, meat = 1000, stn = 200}]
const GN := ["Энгийн", "Сайн", "Ховор", "Онцгой", "Баатарлаг", "Домогт"]; const GCOL := ["b8a88a", "6fd04a", "4aa3ff", "b46cff", "ff9f3a", "ff5a4a"]
var gt := "cav"
func has(k: String) -> bool: return k == "gear" or k.begins_with("trn")
func title(k: String) -> String: return "Дархан" if k == "gear" else "Цэрэг сургах"
func bg(k: String) -> String: return "fac" if k == "gear" else "army"
func live(k: String) -> bool: return k != "gear" and (GS.trj != null or GS.uj != null)
func enter(k: String) -> void:
	if k == "gear": return
	var b := k.substr(4); for i in 3: if TY[i][3] == b: t = i
	pick(t, 0)
func pick(i: int, s: int) -> void:
	t = i; sel = s; n = mini(10, most()); art = "tr_%s%d" % [TY[t][2], mini(7, sel + 1)]
func tier() -> int: return 1 if t == 3 else mini(10, 1 + maxi(1, GS.lv(TY[t][3])))
func tname() -> String: return NM[t][sel] if sel < 7 else NM[t][6] + " " + RN[sel]
func arr() -> Array: return [1, 0, 0, 0, 0, 0, 0] if t == 3 else GS.tt[TY[t][1]]
func most() -> int:
	if t == 3: return 0
	return int(arr()[sel - 1]) if sel else int(clampf(minf(minf(GS.res.grain / 6, GS.res.wood / 4), WG.acap() - WG.army()), 0, 1000))
func calc() -> Dictionary:
	var c := maxi(1, n); if sel == 0: return {c = {grain = 6.0 * c, wood = 4.0 * c}, s = maxf(5, 3 * c)}
	var f := float(sel); return {c = {"gold": ceilf(30 * f * c), ("wood" if t == 1 else "meat"): ceilf(3 * f * c), "wool": float(sel * c)}, s = maxf(1, ceilf(1.5 * f * c / (1 + 0.1 * (GS.lv(TY[t][3]) - 1))))}
func header(c: Kit, k: String, r: Rect2) -> void:
	if k == "gear":
		var x := r.position.x + 6; var tw := minf(100, (r.size.x - 290) / 3); for g in GT: c.btn(Rect2(x, r.position.y + 3, tw, 40), g[1], w.act(func(): gt = g[0]), 0 if gt == g[0] else 1, 15); x += tw + 3
		var a := 0; var h := 0
		for s in SL[gt]:
			var l: int = GS.gear[gt].get(s[0], 0); var v: int = GV[l - 1] if l else 0; a += v if s[2] == "a" else 0; h += v if s[2] == "h" else 0
		c.row([[Kit.B8, "Цохилт", 13, Kit.CRM], [Kit.B9, "+%d%%" % a, 16, Kit.GRN], [Kit.B8, "Бие", 13, Kit.CRM], [Kit.B9, "+%d%%" % h, 16, Kit.GRN]], (x + r.end.x - 104) / 2, r.position.y + 23)
	else:
		var U := [[Kit.B8, "Арми цагт", 13, Kit.CRM], ["i_meat", 20], [Kit.B9, GS.N(EC.foodh()), 14, Color.WHITE], ["i_grain", 20], [Kit.B9, GS.N(EC.foodh()), 14, Color.WHITE]]; if EC.payh() > 0: U += [["i_gold", 20], [Kit.B9, GS.N(EC.payh()), 14, Color.WHITE]]
		if r.size.x > 520: c.row(U, r.position.x + 8, r.position.y + 23, 5, -1)
		c.row([["i_grain", 25], [Kit.B9, GS.cn(GS.res.grain), 16, Color.WHITE], ["i_wood", 25], [Kit.B9, GS.cn(GS.res.wood), 16, Color.WHITE]], r.end.x - 126, r.position.y + 23, 7, 1)
	var b := "smith" if k == "gear" else "hureo"; c.btn(Rect2(r.end.x - 100, r.position.y + 3, 100, 40), "Lv %d ▲" % GS.lv(b), go("bld:" + b), 0, 15)
func layout(k: String, r: Rect2) -> Array:
	if k == "gear": return [[Rect2(r.position, r.size + Vector2(0, 6)), _gear]]
	var a := roundf(r.size.x * 0.46); var R := Rect2(r.position.x + a, r.position.y, r.size.x - a, r.size.y)
	return [[Rect2(r.position, Vector2(a, r.size.y)), _stage], [R, _box], [Rect2(R.position + Vector2(16, 44), Vector2(R.size.x - 32, 82)), _tiers, true, maxf(0, sel * 64.0 - 150)]]
func _stage(c: Kit) -> float:
	var S := c.size; var z := minf(66, (S.y - 21) / 4); var y := (S.y - z * 4 - 21) / 2
	var s := c.dim(art); var q := minf((S.x - z - 100) / s.x, (S.y - 14) / s.y); var W := s * q; var lk := sel >= tier()
	c.im(art, Rect2(z + (S.x - z - 92 - W.x) / 2, S.y - 10 - W.y, W.x, W.y), Color(0.25, 0.25, 0.25) if lk else Color.WHITE)
	for i in 4:
		var r := Rect2(0, y + i * (z + 7), z, z); c.hit(r, w.act(pick.bind(i, 0))); c.ring(r, 3 if i == t else 2, Color("ffd770") if i == t else Color("a8742c"), 12, Color("6b1c10") if i == t else Color("1a0d06d9")); c.fit(TY[i][4], r.grow(-8))
	if t < 3:
		var A := arr(); var sum := 0; for v in A: sum += v
		var pw: float = GS.D.pw[TY[t][1]][sel]; for i in 2:
			var r := Rect2(S.x - 92, S.y / 2 - 62 + i * 64, 84, 56); c.ring(r, 2, Color("a8742c"), 12, Color("1a0d06d9")); c.tx(Kit.B9, GS.N([roundf(pw), sum][i]), r.get_center().x, r.position.y + 21, 21, Color.WHITE, 0); c.tx(Kit.B7, ["хүч", "нийт"][i], r.get_center().x, r.position.y + 42, 13, Kit.GLD, 0)
	return 0
func _tiers(c: Kit) -> float:
	var A := arr(); var T := tier(); var N := 7 if t == 3 else 10
	for i in N:
		var o := Vector2(32 + i * 64, 31); var lk := i >= T; c.hit(Rect2(i * 64, 0, 64, 82), w.act(func(): pick(t, i); w.panes[2].put(Rect2(w.panes[2].position, w.panes[2].size), w.dens, _tiers, true)))
		if i == sel: c.dot(o, 29, Color("ffc85a66"))
		c.dot(o, 26, Color("1a0d06")); c.disc("th_%s%d" % [TY[t][2], mini(7, i + 1)], Rect2(o - Vector2(26, 26), Vector2(52, 52)), Color(0.35, 0.35, 0.35) if lk else Color.WHITE)
		c.hoop(o, 26, 2.5, Color("ffd770") if i == sel else Color("a8742c")); c.tag(Rect2(o + Vector2(9, -28), Vector2(24, 18)), str(i + 1), 12)
		if lk: c.tex(Assets.lock(), Rect2(o - Vector2(11, 11), Vector2(22, 22)))
		else: c.tx(Kit.B9, GS.N(A[i]), o.x, 71, 15, Color("ffe08a") if i == sel else Color.WHITE, 0)
	return N * 64.0
func job(c: Kit, j: Dictionary, y: float, s: String, f: Callable) -> void:
	var W := c.size.x - 44; var l: float = j.end - GS.now(); c.tx(Kit.B8, s, 22, y, 15.5, Kit.CRM); c.tx(Kit.B9, GS.T(l), 22 + W - 118, y, 15.5, Color.WHITE, 1); c.bar(Rect2(23, y + 15, W - 126, 9), 1 - l / maxf(1, j.end - j.start)); c.btn(Rect2(22 + W - 106, y - 14, 106, 42), "%d Алт" % maxi(1, ceili(l / 300)), f, 1, 16, "", false, "i_alt")
func _box(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var x := 22.0; var W := S.x - 44; c.tx(Kit.TI, tname(), S.x / 2, 28, 22, Kit.GLD, 0); var y := 138.0
	if t == 3: c.para(Kit.B8, "Дайнд 1 катапульт оролцоно" if sel == 0 else "Нээх судалгаа: 0 / %d" % (1 + sel * 3), x, S.y * 0.52, 17, W, Kit.CRM, 0); c.btn(Rect2(x, S.y - 80, W, 60), "Судалгаа", go("res"), 0, 20); return 0
	var J: Array = [[GS.trj, "сурч байна", "trj"], [GS.uj, "ахиж байна", "uj"]][1 if sel else 0]
	if J[0] != null: job(c, J[0], S.y - 116, "%s цэрэг %s" % [GS.N(J[0].n), J[1]], w.act(skip.bind(J[2]))); c.btn(Rect2(22, S.y - 74, S.x - 44, 54), "Хурдасгагч", w.find("spd").speed.bind("t:" + J[2]), 1, 18); return 0
	if sel >= tier(): c.tx(Kit.B8, "Хуаран Lv %d-д нээгдэнэ" % sel, S.x / 2, S.y * 0.6, 18, Kit.ORG, 0); c.btn(Rect2(x, S.y - 80, W, 60), "Хуаран ахиулах", go("bld:hureo"), 0, 20); return 0
	if sel and most() < 1: c.tx(Kit.B8, "%d-р шатны цэрэг алга" % sel, S.x / 2, S.y * 0.6, 18, Kit.ORG, 0); c.btn(Rect2(x, S.y - 80, W, 60), "%d-р шат сургах" % sel, w.act(pick.bind(t, sel - 1)), 0, 20); return 0
	if sel == 0 and EC.hungry: c.tx(Kit.B8, "Тариа дууссан тул сургахгүй", S.x / 2, S.y * 0.6, 17, Kit.ORG, 0); c.btn(Rect2(x, S.y - 80, W, 60), "Зах", go("market"), 0, 20); return 0
	if sel == 0 and WG.army() >= WG.acap(): c.tx(Kit.B8, "Арми дүүрсэн: %s" % GS.N(WG.acap()), S.x / 2, S.y * 0.6, 18, Kit.ORG, 0); c.btn(Rect2(x, S.y - 80, W, 60), "Хуаран ахиулах", go("bld:hureo"), 0, 20); return 0
	n = clampi(n, 0, most()); var q := calc(); var ok: bool = n > 0 and GS.has(q.c); var g := maxi(1, ceili(q.s / 300))
	c.tx(Kit.B9, str(n), x + 30, y + 21, 27, Color.WHITE, 0); sr = Rect2(x + 78, y, W - 78 - 92, 42); slider(c, sr, float(n) / maxf(1, most()), slide); c.btn(Rect2(x + W - 82, y, 82, 42), "Бүгд", w.act(func(): n = most()), 1, 15)
	var P := []; for k in q.c: P += [["i_" + k, 27], [Kit.B9, GS.N(q.c[k]), 18, Color.WHITE if GS.res[k] >= q.c[k] else Kit.RED]]
	c.row(P, S.x / 2, (y + 42 + S.y - 82) / 2, 8)
	if sel: c.btn(Rect2(x, S.y - 82, W, 62), "Ахиулах", w.act(train.bind(false)), 0, 21, GS.T(q.s), not ok)
	else: var hw := W * 0.36; c.btn(Rect2(x, S.y - 82, hw, 62), "Шууд", w.act(train.bind(true)), 1, 19, "%d Алт" % g, not ok, "", "i_alt"); c.btn(Rect2(x + hw + 7, S.y - 82, W - hw - 7, 62), "Сургах", w.act(train.bind(false)), 0, 21, GS.T(q.s), not ok)
	return 0
static func slider(c: Kit, r: Rect2, p: float, f: Callable) -> void:
	c.hit(r.grow_individual(10, 4, 10, 4), f); var y := r.get_center().y; c.bar(Rect2(r.position.x, y - 5, r.size.x, 10), p); var o := Vector2(r.position.x + r.size.x * clampf(p, 0, 1), y)
	c.dot(o, 13, Color("5a3410")); c.dot(o, 11.5, Color("ffe08a")); c.dot(o, 7, Color("d9982e"))
func slide(p: Vector2) -> void:
	var m := roundi(most() * clampf((p.x - sr.position.x) / sr.size.x, 0, 1)); if m != n: n = m; w.panes[1].k.queue_redraw()
func skip(j: String) -> void:
	var q: Dictionary = GS.trj if j == "trj" else GS.uj; var g := maxi(1, ceili((q.end - GS.now()) / 300)); if GS.res.alt < g: GS.say("Алт хүрэхгүй байна"); return
	GS.res.alt -= g; q.end = 0.0; GS.step()
func train(inst: bool) -> void:
	var q := calc(); if n < 1 or not GS.has(q.c): GS.say("Нөөц хүрэхгүй"); return
	var k: String = TY[t][1]; var g := maxi(1, ceili(q.s / 300)); var now := GS.now()
	if inst:
		if GS.res.alt < g: GS.say("Алт хүрэхгүй байна"); return
		GS.res.alt -= g; GS.pay(q.c); GS.tt[k][0] += n; GS.say("+%d %s" % [n, tname()]); return
	GS.pay(q.c)
	if sel: GS.tt[k][sel - 1] -= n; GS.uj = {k = k, i = sel, n = n, start = now, end = now + q.s}
	else: GS.trj = {k = k, n = n, start = now, end = now + q.s}

# ---- smith
func gcost(l: int) -> float: return roundf(GC[l] * maxf(0.5, 1 - 0.06 * GS.lv("smith")))
func _gear(c: Kit) -> float:
	var S := c.size; var W := (S.x - 14) / 3; var H := (S.y - 6 - 7) / 2
	for i in 6:
		var s: Array = SL[gt][i]; var r := Rect2((i % 3) * (W + 7), (i / 3) * (H + 7), W, H); var l: int = GS.gear[gt].get(s[0], 0); var col := Color(GCOL[l - 1]) if l else Color("6b5a44"); c.panel(r, 18)
		var q := Rect2(r.position + Vector2(16, 16), Vector2(74, 74)); c.ring(q, 2, col, 12, Color("0d0704bb")); c.fit("g_%s_%s" % [gt, s[0]], q.grow(-6), Color.WHITE if l else Color(0.6, 0.6, 0.6)); var x := q.end.x + 12
		c.tx(Kit.TI, s[1], x, r.position.y + 30, 18, Kit.GLD); c.tx(Kit.B8, "%s +%d%%" % [GN[l - 1], GV[l - 1]] if l else "Байхгүй", x, r.position.y + 52, 14, col if l else Kit.SM)
		if l >= 6: c.tx(Kit.B8, "Дээд түвшин", r.get_center().x, r.end.y - 34, 16, Kit.GRN, 0); continue
		var ok := true; var y := r.position.y + 76; var xx := x
		for m in GM[l]:
			var hv: float = GS.res.get(m, 0.0); var good: bool = hv >= GM[l][m]; ok = ok and good; xx += c.ich("i_" + m if m != "stn" else "i_alt", xx, y, 19) + 2; xx += c.tx(Kit.B9, GS.cn(GM[l][m]), xx, y, 13, Kit.GRN if good else Kit.RED) + 6
		if GS.lv("smith") < GR[l]: c.tx(Kit.B8, "Дархан Lv %d" % GR[l], r.get_center().x, r.end.y - 38, 16, Kit.ORG, 0); continue
		var g := gcost(l); c.btn(Rect2(r.position.x + 15, r.end.y - 63, W - 30, 50), ("Ахиулах" if l else "Хийх") + "  +%d%%" % GV[l], w.act(forge.bind(s[0], l)), 0, 17, GS.f(g), not ok or GS.res.gold < g, "", "i_gold")
	return 0
func forge(id: String, l: int) -> void: GS.res.gold -= gcost(l); GS.pay(GM[l]); GS.gear[gt][id] = l + 1; GS.say("%s боллоо" % GN[l])

