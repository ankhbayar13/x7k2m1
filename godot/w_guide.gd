extends HPage
# «Заавар» (bal/wiki.js and Shigi Khutug's short topics, bal/gd.js), «Тусламж» (the help page) and «Нууц товчоо» (nt.json).
# The long texts are in hud.pak and are read when one of these windows opens for the first time.
static var D := {}
const IC := {"🪙": "i_gold", "🪵": "i_wood", "🌾": "i_grain", "🪨": "i_stone", "🧶": "i_wool", "🟫": "i_esgii", "🔮": "u_em_stn", "🥩": "i_meat", "🥛": "i_milk", "💎": "i_alt"}
const CP_ := {s0 = "u_em_idea", b = "b:ger", t = "u_e_trp", h = "u_em_hero", g = "u_e_gear", s = "u_em_stn", st = "u_em_star", r = "u_e_rs", w = "u_e_tat", m = "u_em_cart", c = "u_em_flag"}
const T0 := [["Гол гэр", "b:ger", "Гол гэр бол нутгийн зүрх. Түүнийг ахиулах тусам шинэ барилга нээгдэнэ. Гол гэрээ ахиулахын өмнө бусад барилгаа түүнтэй ижил түвшинд хүргэ. Жижиг гэр үүнд хамаарахгүй.", "bld:ger"],
	["Мал", "b:hashaa", "Хашаанд мал өсгөнө. Мал мах, сүү, ноос өгнө. Хашааны дээр гарч ирэх бөмбөлгийг дарж хураа. Хашаагаа ахиулбал илүү олон мал багтана.", "mal"],
	["Тариа", "b:tarialan", "Тариаланд тариа ургана. Цэрэг тариа иднэ, гэр ахиулахад ч тариа хэрэгтэй. Тоглоом хаалттай байхад ч ургана.", "bld:tarialan"],
	["Мод, чулуу", "b:modcex", "Модны цех мод бэлтгэнэ. Цех 6-р түвшинд хүрмэгц чулуу ч олборлоно. Тосгон дахь хаднууд дээр дарвал ажилчин чулуу цохиж авчирна.", "bld:modcex"],
	["Цех", "b:airag", "Айраг, ааруул, тос, эсгий, буузыг цехэд захиалж хийнэ. Цехээ дараад хэмжээгээ сонгоод «Захиалах» товч дар. Дууссаны дараа «Хураах» товч дар.", "cehuud"],
	["Эсгий", "b:esgii", "Эсгийг Эсгийн талбайд ноосоор хийнэ. Эсгийн талбай гол гэр %d-р түвшинд нээгдэнэ. Гол гэр 6-р түвшнээс эхлэн гэрээ ахиулахад эсгий хэрэгтэй болно.", "cehuud"],
	["Зах", "b:market", "Илүү гарсан нөөцөө зах дээр зарж зоос ол. Өдөрт тодорхой хэмжээг бүтэн үнээр зарна, түүнээс илүүг хагас үнээр. Дутсан мод, чулуу, тариаг зоосоор худалдаж авч болно.", "market"],
	["Хүн, жижиг гэр", "b:ger2", "Хүн бүр гэрт амьдарна. Гэрт зай дуусвал шинэ хүн гэргүй үлдэнэ. Тэр үед жижиг гэрээ ахиул эсвэл шинэ гэр бариарай. Хүмүүсийг цехүүдэд Ажилчид цонхноос хуваарилна.", "wk"],
	["Цэрэг", "b:hureo", "Цэргийн барилгуудад цэрэг бэлтгэнэ. Цэрэг их байх тусам дайнд хүчтэй. Цэрэг мах, тариа иднэ, тиймээс хүнсээ дутаахгүй байгаарай.", "trn:hureo"],
	["Баатар", "u_hp_jelme", "Баатрууд таны төлөө тулалдана. Түвшин, зэр зэвсэг, сахиус, од нь баатрыг хүчтэй болгоно.", "hero"],
	["Аян, дайн", "u_e_camp", "Түүхэн аянаар аймгуудыг нэг нэгээр нь ялж шагнал авна. Дэлхийн газрын зураг дээр бусад тоглогчидтой тулалдаж газар эзэлнэ.", "dain"],
	["Клан", "u_em_flag", "Бусад тоглогчидтой нэгдэж хамтдаа тулалдана. Кланы нөхөд барилгыг чинь хурдан дуусгахад тусална.", "guild"],
	["Хэрэм", "u_em_cas", "Тосгоны бүх газар нээгдсэний дараа тосгоноо тойруулан хэрэм барина. Хэрэм 15 түвшинтэй: эхлээд модон хашлага, дараа нь чулуун хана, эцэст нь их хэрэм болно. Дайралтаас хамгаалж, дээрэмд алдах нөөцийг багасгана.", "herem"],
	["Хурдасгах", "u_g_sp_b", "Барилга, судалгаа, цехийг хурдасгагч эсвэл Алтаар хурдасгана.", "bag"]]
var ci := 0; var id := ""; var ch := 0; var hq := 0; var t0 := 0.0; static var rd := {}  # chapters that were read: a minute each, then the prize
func has(k: String) -> bool: return k in ["guide", "help", "ntb"]
func title(k: String) -> String: return {guide = "Заавар", help = "Тусламж", ntb = "Нууц товчоо"}[k]
func bg(_k: String) -> String: return "quest"
func got() -> bool:
	if D.size(): return true
	if not Assets.pack("hud") or not Assets.has("tx/guide.json"): return false
	for n in ["guide", "nt", "help"]: D[n] = JSON.parse_string(Assets.raw("tx/%s.json" % n).get_string_from_utf8())
	D.guide.push_front({id = "s0", n = "Эхлэх", P = {}, L = T0.map(func(t): return [t[0], t[0], ""])}); for t in T0: D.guide[0].P[t[0]] = [["h", t[0], ""], ["p", t[2] % GX.breq("esgii") if t[2].contains("%d") else t[2]], ["go", t[3], "Очих"]]
	D.guide.insert(4, {id = "g", n = "Зэр зэвсэг, хуяг", P = {"": gear()}}); return true
func gear() -> Array:  # numbers of the smith's window
	var A := load("res://w_army.gd"); var N := {wood = "🪵", wool = "🧶", meat = "🥩", stn = "🔮"}; var R := []
	for i in 6:
		var m := "🪙" + GS.f(A.GC[i]); for x in A.GM[i]: m += " %s%s" % [N[x], GS.f(A.GM[i][x])]
		R.append([A.GN[i], "+%d%%" % A.GV[i], m, "Lv%d" % A.GR[i]])
	return [["p", "Дарханы газарт цэргийн 3 төрөлд тус бүр 6 эдлэл хийнэ. Дарханы түвшин бүр үнийг 6% хямдруулна."], ["t", ["Зэрэг", "Хүч", "Үнэ", "Дархан"], R], ["p", "Баатрын зэвсэг: дараагийн түвшин бүр 200 зоос, 2 чулуугаар нэмэгдэнэ."], ["t", ["Түвшин", "Үнэ"], range(5).map(func(i): return ["%d → %d" % [i, i + 1], "🪙%s 🔮%d" % [GS.f((i + 1) * 200), (i + 1) * 2]])], ["go", "gear", "Дархан"]]
func cat() -> Dictionary: return D.guide[ci]
func enter(_k: String) -> void: got(); t0 = GS.now()
func live(k: String) -> bool: return k == "ntb" and ch > 0 and not rd.has(ch) and GS.now() - t0 < 62
func parts() -> Array: return [2]
func header(c: Kit, k: String, r: Rect2) -> void: if k == "ntb": c.row([["u_em_book", 24], [Kit.B9, "%d / 12" % rd.size(), 17, Y8]], r.end.x - 6, r.position.y + 23, 6, 1)
func turn(i: int) -> void: ch = i; t0 = GS.now(); w.build(true)
func _done(c: Kit) -> float:
	var S := c.size; var s := ceili(60 - (GS.now() - t0)); c.btn(Rect2(0, 0, 96, 46), "Өмнөх", turn.bind(ch - 1), 1, 15, "", ch < 2); c.btn(Rect2(S.x - 96, 0, 96, 46), "Дараах", turn.bind(ch + 1), 1, 15, "", ch > 11); var r := Rect2(102, 0, S.x - 204, 46)
	if rd.has(ch): c.tx(Kit.B9, "✓ Уншсан", r.get_center().x, 23, 16, Kit.GRN, 0)
	else: c.btn(r, "Уншаад 0:%02d" % s if s > 0 else "Дуусгалаа", take, 0, 16, "", s > 0, "i_alt" if s <= 0 else "")
	return 0
func take() -> void:
	if rd.has(ch): return
	rd[ch] = 1; HU.radd(5); EC.gain(40); HU.give(HU.ga("once", 3), "Нууц товчоо", "%d-р бүлэг" % ch); w.redraw(); w.head.queue_redraw()
func layout(k: String, r: Rect2) -> Array:
	if not got(): return [[r, _wait]]
	var W := roundf(r.size.x * {guide = 0.23, help = 0.4, ntb = 0.34}[k]); var a := Rect2(r.position, Vector2(W, r.size.y + 6))
	if k == "guide":
		var x := r.position.x + W + 7; var R := r.size.x - W - 7; if not cat().has("L"): return [[a, _cats], [Rect2(x, r.position.y, R, r.size.y + 6), _text]]
		var m := roundf(R * 0.34); return [[a, _cats], [Rect2(x, r.position.y, m, r.size.y + 6), _items], [Rect2(x + m + 7, r.position.y, R - m - 7, r.size.y + 6), _text]]
	if k == "ntb" and ch: var x := r.position.x + W + 7; var R := r.size.x - W - 7; return [[a, _chap], [Rect2(x, r.position.y, R, r.size.y - 54), _story], [Rect2(x, r.end.y - 48, R, 48), _done]]
	return [[a, _faq if k == "help" else _chap], [Rect2(r.position.x + W + 7, r.position.y, r.size.x - W - 7, r.size.y + 6), _ans if k == "help" else _story]]
func _wait(c: Kit) -> float: c.tx(Kit.B7, "Ачаалж байна", c.size.x / 2, c.size.y / 2, 16, Kit.CRM, 0); w.get_tree().create_timer(0.5).timeout.connect(w.redraw); return 0

func _row(c: Kit, r: Rect2, s: String, p: String, on: bool, f: Callable, px := 14.5) -> void:
	var dn := c.hit(r, f); c.tile(r, 2.0 if on else 1.0, Color("ffd24a") if on else Color("c99a4a77"), 9); if on or dn: c.box(r.grow(-2), Color("c9972b38"), 0, Color.WHITE, 8)
	var x := r.position.x + 12; if p: c.fit(pc(p), Rect2(r.position.x + 7, r.position.y + 5, r.size.y - 10, r.size.y - 10)); x = r.position.x + r.size.y + 3
	var W := r.end.x - x - 8; var L := c.lines(Kit.B8, s, px, W); var col := Color.WHITE if on else Kit.CRM
	if L.size() > 1 and r.size.y >= 44: for i in 2: c.tx(Kit.B8, L[i] if i == 0 else " ".join(L.slice(1)), x, r.get_center().y + (i - 0.5) * px * 1.15, px if i == 0 else c.fpx(Kit.B8, " ".join(L.slice(1)), px, W), col)
	else: c.tx(Kit.B8, s, x, r.get_center().y, c.fpx(Kit.B8, s, px, W), col)
func pc(p: String) -> String: return GS.pic(p.substr(2)) if p.begins_with("b:") else p
func _cats(c: Kit) -> float:
	var y := 0.0; for i: int in D.guide.size(): var j := i; _row(c, Rect2(0, y, c.size.x, 46), D.guide[i].n, CP_[D.guide[i].id], i == ci, func() -> void: ci = j; id = ""; w.build(true)); y += 51
	return y
func ip(q: Array) -> String:  # picture of an entry
	match cat().id:
		"s0": return T0[cat().L.find(q)][1]
		"b": return "b:" + q[0] if GS.D.bld.has(q[0]) else ""
		"h": return "u_hp_" + q[0] if GS.D.at.has("u_hp_" + q[0]) else ""
	return ""
func cur() -> String:
	if not cat().has("L"): return ""
	if id == "": id = str(cat().L[0][0])
	return id
func _items(c: Kit) -> float:
	var y := 0.0; var o := cur()
	for q in cat().L: var k := str(q[0]); _row(c, Rect2(0, y, c.size.x, 44), q[1], ip(q), k == o, func() -> void: id = k; w.panes[2].off = 0.0; w.redraw(), 14.0); y += 49
	return y
func rich(c: Kit, s: String, x: float, y: float, px: float, W: float, col := Kit.CRM, f := Kit.B7, a := -1, lh := 1.4) -> float:  # words and small pictures, broken into lines; returns the end
	var P := []; var L := [[]]; var n := 0.0; var sp := px * 0.28
	for q in s.split(" ", false):
		var t := []; var z := 0.0; var u := ""
		for ch_ in q:
			if IC.has(ch_):
				if u: t.append([f, u, px, col]); z += c.tw(f, u, px); u = ""
				t.append([IC[ch_], px * 1.25]); z += c.iw(IC[ch_], px * 1.25) + 1
			else: u += ch_
		if u: t.append([f, u, px, col]); z += c.tw(f, u, px)
		P.append([t, z])
	for q in P:
		if L[-1].size() and n + sp + q[1] > W: L.append([]); n = 0.0
		n += q[1] + (sp if L[-1].size() else 0.0); L[-1].append(q)
	for l in L:
		var z := -sp; for q in l: z += q[1] + sp
		var X := x if a < 0 else x + (W - z) / 2
		for q in l:
			for e in q[0]: X += c.tx(e[0], e[1], X, y + px * lh / 2, e[2], e[3]) if e.size() > 2 else c.ich(e[0], X, y + px * lh / 2, e[1]) + 1
			X += sp
		y += px * lh
	return y
func _text(c: Kit) -> float:
	var W := c.size.x; var B: Array = cat().P.get(cur(), []); var y := 14.0; dark(c, maxf(c.size.y - 6, c.h)); var X := 18.0; var R := W - 36
	if cat().id == "s0": var o := {f = 0}; c.fit("u_shigi", Rect2(W - 158, 14, 140, c.size.y - 34), Color.WHITE, true); R = W - 190; o.f = 1
	for b in B:
		match b[0]:
			"h":
				c.tx(Kit.TI, b[1], X, y + 13, c.fpx(Kit.TI, b[1], 22, R), Kit.GLD); y += 31; if b[2]: y = rich(c, b[2], X, y, 14, R, Kit.SM) + 5
			"kv": c.tx(Kit.B7, b[1], X, y + 11, 14, Kit.SM); var z := c.tw(Kit.B7, b[1], 14) + 14; y = maxf(y + 24, rich(c, b[2], X + z, y + 1, 14.5, R - z, Color.WHITE, Kit.B8) + 3)
			"p": y = rich(c, b[1], X, y, 14.5, R, Kit.CRM) + 6
			"t": y = table(c, b[1], b[2], X, y + 2, R) + 10
			"go": c.btn(Rect2(X, y + 4, minf(R, 220), 44), b[2], to(b[1]), 1, 15.5); y += 53
	return y + 10
func to(k: String) -> Callable:
	if k == "wmap": return func() -> void: w.shut(); WG.map(w.main)
	return go(k)
func table(c: Kit, H: Array, L: Array, x: float, y: float, W: float) -> float:
	var n := H.size(); var Z := []; var s := 0.0; var px := 13.0 if n < 6 else 12.0
	for j in n:
		var m := c.tw(Kit.B8, H[j], 12); for r in L: m = maxf(m, minf(W * 0.42, c.tw(Kit.B7, r[j], px) + 2))
		Z.append(m + 12); s += m + 12
	for j in n: Z[j] *= W / s
	c.box(Rect2(x, y, W, 26), Color("5a3614"), 0, Color.WHITE, 6); var X := x
	for j in n: c.tx(Kit.B8, H[j], X + 6, y + 13, c.fpx(Kit.B8, H[j], 12, Z[j] - 6), Y8); X += Z[j]
	y += 28; var i := 0
	for r in L:
		X = x; var y1 := y; var tn: float = minf(1.0, s / W); if i % 2: c.flat(Rect2(x, y, W, 24), Color("ffffff0a"))
		for j in n: y1 = maxf(y1, rich(c, r[j], X + 6, y + 2, px if tn <= 1.0 else px * 0.92, Z[j] - 6, Color.WHITE if j else Kit.CRM)); X += Z[j]
		y = maxf(y + 24, y1 + 2); c.flat(Rect2(x, y - 0.5, W, 1), Color("c99a4a2e")); i += 1
	return y

# ---- questions and answers
func _faq(c: Kit) -> float:
	var y := 0.0; for i: int in D.help.size(): var j := i; _row(c, Rect2(0, y, c.size.x, 50), D.help[i][0], "", i == hq, func() -> void: hq = j; w.redraw(), 15.0); y += 56
	return y
func _ans(c: Kit) -> float:
	var S := c.size; var q: Array = D.help[hq]; dark(c, S.y - 6); var y := c.para(Kit.TI, q[0], 22, 16, 21, S.x - 44, Kit.GLD) + 8; c.flat(Rect2(22, y, S.x - 44, 1), Color("c99a4a88")); y = c.para(Kit.B7, q[1], 22, y + 12, 16, S.x - 44, Kit.CRM, -1, 1.5); c.btn(Rect2(22, S.y - 66, 220, 46), "Заавар", go("guide"), 1, 16); return y

# ---- the old book, 12 parts
func _chap(c: Kit) -> float:
	var y := 0.0; for i: int in range(-1, D.nt.ch.size()):
		var j := i; _row(c, Rect2(0, y, c.size.x, 46), "%d. %s" % [i + 1, D.nt.ch[i].n] if i >= 0 else "Оршил", "u_em_book" if i < 0 else "", i + 1 == ch, turn.bind(j + 1), 14.0); if rd.has(i + 1): c.tx(Kit.B9, "✓", c.size.x - 16, y + 23, 15, Kit.GRN, 0)
		y += 51
	return y
func _story(c: Kit) -> float:
	var W := c.size.x; dark(c, maxf(c.size.y - (6 if ch == 0 else 0), c.h)); var y := 16.0; if ch == 0: c.tx(Kit.TI, "Монголын нууц товчоо", W / 2, 30, 23, Kit.GLD, 0); return c.para(Kit.B6, D.nt.intro, 24, 56, 16.5, W - 48, Kit.CRM, -1, 1.55) + 16
	var q: Dictionary = D.nt.ch[ch - 1]; y = c.para(Kit.TI, q.n, 24, y, 23, W - 48, Kit.GLD, 0) + 2; c.tx(Kit.B7, "%s · %s" % [q.s, q.y], W / 2, y + 9, 13.5, Kit.SM, 0); y += 28
	for p in q.p: y = c.para(Kit.B6, p, 24, y, 16.5, W - 48, Kit.CRM, -1, 1.55) + 10
	return y + 8
