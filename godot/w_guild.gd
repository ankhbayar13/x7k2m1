extends HPage
# Клан: home, members, managing; war points, help, studies, gifts, shop, land, order, history; the list of clans, one clan. State and rules: hc.gd.
const TN := {"guild": "Клан", "g:war": "Кланы дайн", "g:help": "Тусламж", "g:tech": "Кланы технологи", "g:gifts": "Кланы бэлэг", "g:shop": "Кланы дэлгүүр", "g:terr": "Кланы нутаг", "g:rank": "Эрэмбэ", "g:logs": "Кланы түүх", "g:list": "Кланууд", "g:top": "Кланы зэрэглэл", "g:reqs": "Хүсэлтүүд", "g:set": "Тохиргоо"}
const RN := ["Гишүүн", "Гишүүн", "Тайж · Мэргэн · Бэхи", "Ноён", "Жанжин", "Хаан"]; const EP := {"🤝": "u_e_help", "📜": "u_em_scr", "🪙": "i_gold", "🐪": "u_e_camel", "📦": "u_e_box", "📚": "u_em_book", "🏹": "u_e_won", "🧭": "u_em_map", "🐎": "u_e_wm", "🎯": "u_e_bow", "🔱": "u_e_tri", "✚": "u_e_sick", "⚔": "u_e_war", "🗡": "u_e_sword", "🛡": "u_e_trp", "❤": "u_e_hp", "🏰": "u_em_ger", "🏺": "u_e_vase", "⛏": "u_e_pick", "🧩": "u_em_puz", "🔮": "u_em_stn", "🪵": "i_wood", "🌾": "i_grain", "⚡": "u_e_spd", "⬆": "u_em_medal"}
var who := -1; var te := {}; var kk := 0
func has(k: String) -> bool: return TN.has(k) or k.begins_with("g:c") or k in ["g:mem", "g:te", "g:ent"]
func title(k: String) -> String: return HC.nm(int(k.substr(3))) if k.begins_with("g:c") else "Кланууд" if k == "guild" and HC.my < 0 else TN.get(k, "")
func bg(_k: String) -> String: return "u_bclan"
func enter(k: String) -> void:
	HC.open(); if k.begins_with("g:c"): kk = int(k.substr(3))
func live(k: String) -> bool: return k == "g:help" and HC.a.rq != null or k.begins_with("g:c") and HC.cl[kk].wb > GS.now()
func coin(c: Kit, x: float, y: float) -> void: c.row([["u_e_coin", 24], [Kit.B9, GS.f(HC.a.co), 17, Y8]], x, y, 5, 1)
func header(c: Kit, k: String, r: Rect2) -> void:
	match k:
		"guild":
			if HC.my >= 0: tabs(c, k, r, ["Клан", "Гишүүд", "Удирдах"], [false, false, HC.king(HC.my) and HC.reqs.size() > 0])
			else: c.btn(Rect2(r.end.x - 124, r.position.y + 3, 124, 41), "Зэрэглэл", go("g:top"), 1, 15)
		"g:list": c.btn(Rect2(r.end.x - 124, r.position.y + 3, 124, 41), "Зэрэглэл", go("g:top"), 1, 15)
		"g:tech": tabs(c, k, r, ["Хөгжил", "Тулаан", "Засаглал"], [], 100); coin(c, r.end.x, r.position.y + 23)
		"g:shop": coin(c, r.end.x, r.position.y + 23)
		"g:rank": tabs(c, k, r, ["Хүч", "Ялалт", "Өдрийн хандив", "7 хоногийн"], [], 0, 13.5)
		"g:logs": tabs(c, k, r, ["Дайн", "Гишүүд", "Үйл явдал"])
		"g:help": c.btn(Rect2(r.end.x - 170, r.position.y + 3, 170, 41), "Бүгдэд тусла" + (" (%d)" % HC.hopen().size() if HC.hopen() else ""), w.act(func(): HC.help(HC.hopen())), 0, 15, "", HC.hopen().is_empty())
		_:
			if k.begins_with("g:c"): alt(c, r.end.x, r.position.y + 23)
func layout(k: String, r: Rect2) -> Array:
	HC.help_step(); var full := Rect2(r.position, r.size + Vector2(0, 6)); var sp := func(q: float) -> Array: return [Rect2(r.position, Vector2(roundf(r.size.x * q), r.size.y)), Rect2(r.position.x + roundf(r.size.x * q) + 7, r.position.y, r.size.x - roundf(r.size.x * q) - 7, r.size.y + 6)]
	if k == "g:mem": return [[Rect2(r.size.x / 2 - 240, 10, 480, minf(r.size.y - 10, 330 if HC.king(HC.my) and who >= 0 else 170)), _mem]]
	if k == "g:te": return [[Rect2(r.size.x / 2 - 260, 8, 520, 330), _te]]
	if k == "g:ent": return [[Rect2(r.size.x / 2 - 240, 30, 480, 250), _ent]]
	if k == "guild" and HC.my < 0: return [[full, _clans]]
	match k:
		"guild": var S: Array = sp.call(0.4); return [[[S[0], _home], [S[1], _tiles]], [[S[0], _kingp], [S[1], _mems]], [[full, _manage]]][t(k)]
		"g:war": var S: Array = sp.call(0.4); return [[S[0], _warl], [S[1], _warr]]
		"g:help": var S: Array = sp.call(0.4); return [[S[0], _helpl], [S[1], _helpr]]
		"g:tech": return [[full, _tech]]
		"g:gifts": return [[r, _gifts]]
		"g:shop": return [[full, _shop]]
		"g:terr": var S: Array = sp.call(0.4); return [[S[0], _terl], [S[1], _terr]]
		"g:rank": return [[Rect2(r.position, r.size - Vector2(0, 50)), _rank], [Rect2(r.position.x, r.end.y - 44, r.size.x, 44), _rankme]]
		"g:logs": return [[full, _logs]]
		"g:list": return [[full, _clans]]
		"g:top": return [[full, _top]]
		"g:reqs": return [[full, _reqs]]
		"g:set": return [[full, _setts]]
	var S: Array = sp.call(0.44); return [[S[0], _cl], [S[1], _clr]]
func flag(c: Kit, k: int, r: Rect2) -> void: c.fit("u_flag%d" % k, r)
func ask(q: String, y: String, f: Callable) -> Callable: return func() -> void: w.find("ask").confirm(q, y, func(): f.call(); w.unsheet(); w.build(true))
# ---- home
func _home(c: Kit) -> float:
	var S := c.size; var k := HC.my; var C: Dictionary = HC.cl[k]; c.panel(Rect2(0, 0, S.x, S.y)); flag(c, k, Rect2(18, 18, 100, 140)); c.tx(Kit.TI, HC.nm(k) + " клан", 130, 36, c.fpx(Kit.TI, HC.nm(k) + " клан", 23, S.x - 150), Kit.GLD); var i := 0
	for q in [["u_em_crown", HC.name(C.ow)], ["u_em_sw", GS.f(HC.force(k))], ["u_e_ppl", "%d / %d" % [HC.cnt(k), C.sl]], ["u_em_flag", "Төв: " + HU.D.clan.n[k][0]]]: c.row([[q[0], 19], [Kit.B8, q[1], 15, Color.WHITE]], 130, 66 + i * 25, 7, -1); i += 1
	var L := HC.lv(); c.box(Rect2(18, 168, 62, 34), Color("7a1c10"), 1.5, Color("ffd770"), 8); c.tx(Kit.B9, "Lv %d" % L[0], 49, 185, 16, Color.WHITE, 0); c.bar(Rect2(90, 178, S.x - 110, 14), L[1] / L[2] if L[2] else 1.0); c.tx(Kit.B8, "%s / %s" % [GS.f(L[1]), GS.f(L[2])] if L[2] else "MAX", S.x - 20, 168, 12.5, Kit.CRM, 1)
	var y := 212.0; if C.wb > GS.now(): c.row([["u_e_flag", 18], [Kit.B8, "Дайны туг · %s · оноо ×1.5" % GS.T(C.wb - GS.now()), 13, Y8]], 20, y + 6, 6, -1); y += 22
	c.box(Rect2(16, y, S.x - 32, S.y - y - 14), Color("120804a8"), 1, Color("c99a4a55"), 10); c.fit("u_e_ann", Rect2(26, y + 10, 24, 24)); c.para(Kit.B7, C.an if C.an else "Кланд тавтай морил! Хамтдаа хөгжинө.", 58, y + 20, 14.5, S.x - 92, Color("ffe9b0"), -1, 1.2); return 0
func _tiles(c: Kit) -> float:
	var S := c.size; var L := [["Дайн", "g:war", "u_e_war", 0], ["Тусламж", "g:help", "u_e_help", HC.hopen().size()], ["Технологи", "g:tech", "u_e_rs", 0], ["Бэлэг", "g:gifts", "u_em_gift", HC.gifts()[0] + HC.gifts()[1]], ["Дэлгүүр", "g:shop", "u_e_shop", 0], ["Нутаг", "g:terr", "u_em_map", 0], ["Эрэмбэ", "g:rank", "u_em_cup", 0], ["Түүх", "g:logs", "u_em_scr", 0]]; var W := (S.x - 18) / 4; var H := (S.y - 6 - 6) / 2
	for i in 8: var q: Array = L[i]; var r := Rect2((i % 4) * (W + 6), (i / 4) * (H + 6), W, H); c.panel(r, 18); var dn := c.hit(r, go(q[1])); c.fit(q[2], Rect2(r.position + Vector2(20, 22), Vector2(W - 40, H - 76)).grow(3 if dn else 0)); c.tx(Kit.TI, q[0], r.get_center().x, r.end.y - 30, c.fpx(Kit.TI, q[0], 18, W - 24), Kit.GLD, 0); if q[3]: badge(c, Vector2(r.end.x - 16, r.position.y + 16), q[3])
	return 0
# ---- members
func ava(c: Kit, o: Vector2, d: float, i: int) -> void: w.find("soc").ava(c, o, d, i) if i > -3 else c.fit("u_em_crown", Rect2(o - Vector2(d, d) / 2, Vector2(d, d)))
func open_mem(i: int) -> Callable: return func() -> void: who = i; w.ask("g:mem")
func _kingp(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var i: int = HC.cl[HC.my].ow; ava(c, Vector2(S.x / 2, 96), 88, i); c.tx(Kit.TI, HC.name(i), S.x / 2, 192, 22, Kit.GLD, 0); c.row([["u_em_crown", 20], [Kit.B8, "Хаан", 15, Y8], ["u_em_sw", 18], [Kit.B9, GS.f(HC.pw(i)), 16, Color.WHITE]], S.x / 2, 220, 6)
	c.hit(Rect2(40, 20, S.x - 80, 210), open_mem(i)); c.row([["u_e_ppl", 20], [Kit.B8, "%d / %d гишүүн" % [HC.cnt(HC.my), HC.cl[HC.my].sl], 16, Kit.CRM]], S.x / 2, S.y - 38, 7); return 0
func mrow(c: Kit, y: float, i: int, side := 0.0) -> void:
	var W := c.size.x; var r := Rect2(0, y, W, 54); var me := i < 0; c.tile(r, 1.6 if me else 1.0, Color("ffd24a") if me else Color("c99a4a77"), 10); c.hit(r, open_mem(i)); ava(c, Vector2(32, y + 28), 30, i); var p := HC.who(i); var ti := HC.title(i); c.tx(Kit.B9, p.name, 64, y + 18, 15.5, Color.WHITE); if ti: c.tx(Kit.B8, HC.TT[ti], 72 + c.tw(Kit.B9, p.name, 15.5), y + 18, 12.5, Kit.GRN)
	var ag := HC.ago(p.get("t", 0)); c.tx(Kit.B7, "Lv %d · %s" % [HC.lvl(i), ag], 64, y + 37, 12.5, Kit.GRN if ag == "онлайн" else Kit.CRM); c.row([["u_em_sw", 17], [Kit.B9, GS.f(HC.pw(i)), 15.5, Color("ffd770")]], W - 14 - side, y + 27, 4, 1)
func _mems(c: Kit) -> float:
	var y := 0.0; var L := HC.mem(HC.my).filter(func(i): return i != HC.cl[HC.my].ow)
	for R in [4, 3, 2, 1]:
		var A := L.filter(func(i): return HC.rank(i) == R); c.box(Rect2(0, y, c.size.x, 28), Color("3a200cd8"), 1, Color("c99a4a88"), 8); c.tx(Kit.B9, "R%d" % R, 14, y + 14, 14, Y8); c.tx(Kit.B8, RN[R], 48, y + 14, 14, Kit.CRM); c.tx(Kit.B9, str(A.size()), c.size.x - 14, y + 14, 14, Color.WHITE, 1); y += 33
		for i in A: mrow(c, y, i); y += 58
		y += 4
	return y
func _mem(c: Kit) -> float:
	var S := c.size; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); ava(c, Vector2(60, 58), 54, who); var p := HC.who(who); c.tx(Kit.TI, HC.name(who), 116, 34, 21, Kit.GLD); c.row([[Kit.B8, "R%d" % HC.rank(who), 14, Y8], [Kit.B8, HC.TT[HC.title(who)] if HC.cl[HC.my].ow != who else "Хаан", 14, Kit.GRN], [Kit.B7, "Lv %d" % HC.lvl(who), 14, Kit.CRM], ["u_em_sw", 17], [Kit.B9, GS.f(HC.pw(who)), 15, Color.WHITE]], 116, 62, 8, -1); c.row([["u_e_war", 16], [Kit.B7, "Дайны оноо %d" % p.get("cs", CW.own), 13, Kit.CRM], ["u_e_help", 16], [Kit.B7, "7 хоногийн хандив %s" % GS.f(p.get("dw", HC.a.dw)), 13, Kit.CRM]], 116, 86, 6, -1)
	var hw := (S.x - 47) / 2; if who < -1: return 0
	c.btn(Rect2(20, 112, hw, 44), "Профайл", go("prof:%d" % who if who >= 0 else "prof"), 1, 16); if who < 0: return 0
	c.btn(Rect2(27 + hw, 112, hw, 44), "Зурвас", go("chat:dm:%d" % who), 1, 16); if not HC.king(HC.my): return 0
	c.tx(Kit.B8, "Цол өгөх", 22, 174, 14, Kit.CRM); var w3 := (S.x - 52) / 3
	for i in 6: c.btn(Rect2(20 + (i % 3) * (w3 + 6), 188 + (i / 3) * 43, w3, 39), HC.TT[i] if i else "Цолгүй", w.act(func(): HU.folk[who].tt = i; HC.log_("title", who, i)), 0 if HC.title(who) == i else 1, 14)
	var nm: String = HC.name(who); c.btn(Rect2(20, 278, hw, 42), "Хаан болгох", ask("%s кланы Хаан болно, та энгийн гишүүн болно" % nm, "Хаан болгох", HC.give.bind(who)), 1, 15); c.btn(Rect2(27 + hw, 278, hw, 42), "Кланаас хасах", ask("%s кланаас хасагдана, 7 хоног эргэж орохгүй" % nm, "Хасах", HC.kick.bind(who)), 1, 15); return 0
# ---- managing
func _manage(c: Kit) -> float:
	var S := c.size; var kg := HC.king(HC.my); var L := [["Тохиргоо", "u_e_set", go("g:set"), 0], ["Бүх клан", "u_em_list", go("g:list"), 0], ["Кланы чат", "u_e_chat", go("chat:clan"), 0], ["Хуралдай", "u_em_hall", go("hural"), 0]]
	if kg: L += [["Хүсэлтүүд", "u_e_pers", go("g:reqs"), HC.reqs.size()], ["Мэдэгдэл", "u_e_ann", ann, 0]]
	L.append(["Гарах", "u_e_door", ask("Кланаас гарах уу? Хандив, оноо хуучин кландаа үлдэнэ", "Гарах", HC.leave), 0]); var W := (S.x - 18) / 4; var H := (S.y - 12) / 2
	for i in L.size(): var q: Array = L[i]; var r := Rect2((i % 4) * (W + 6), (i / 4) * (H + 6), W, H); c.panel(r, 18); var dn := c.hit(r, q[2]); c.fit(q[1], Rect2(r.position + Vector2(30, 22), Vector2(W - 60, H - 74)).grow(3 if dn else 0)); c.tx(Kit.TI, q[0], r.get_center().x, r.end.y - 30, 19, Kit.GLD, 0); if q[3]: badge(c, Vector2(r.end.x - 16, r.position.y + 16), q[3])
	return 0
func ann() -> void: w.find("input").ask("Кланы мэдэгдэл", HC.cl[HC.my].an, 100, func(s): HC.cl[HC.my].an = s.strip_edges(); HC.log_("ann", -1, 0); GS.ver += 1)
func rename() -> void:
	var C: Dictionary = HC.cl[HC.my]; w.find("input").ask("Кланы нэр", HC.nm(HC.my), 14, func(s):
		s = s.strip_edges(); if s == "" or s == HC.nm(HC.my): return
		if C.nm and not HU.spend(1000): return
		C.nm = s; HC.log_("name", -4, 0); HU.me.cl = s + " клан"; GS.ver += 1)
func _setts(c: Kit) -> float:
	var S := c.size; var C: Dictionary = HC.cl[HC.my]; var kg := HC.king(HC.my); var y := 0.0
	for q in [["u_e_log", "Кланы нэр", HC.nm(HC.my), "Солих", rename, "1,000" if C.nm else "", false], ["u_e_ppl", "Гишүүний тоо", "%d / %d · дээд %d" % [HC.cnt(HC.my), C.sl, HC.MAX], "+%d" % HC.SLP, w.act(HC.slots), GS.f(HC.SLC), C.sl >= HC.MAX or not HU.bal(HC.SLC)], ["u_e_door", "Орох нөхцөл", ("Хүч %s+" % GS.f(C.mp) if C.mp else "Хүч шаардахгүй") + " · " + ("хүсэлтээр" if C.jm else "шууд орно"), "Өөрчлөх", func(): w.ask("g:ent"), "", false], ["u_e_ann", "Мэдэгдэл", C.an if C.an else "Хоосон", "Бичих", ann, "", false], ["u_e_flag", "Дайны туг", "24 цаг дайны оноо ×1.5, 7 хоногт нэг", "Ашигласан" if C.wu else "Мандуулах", w.act(HC.banner), "", C.wu]]:
		var r := Rect2(0, y, S.x, 58); c.tile(r, 1.2, Color("c99a4a88"), 10); c.fit(q[0], Rect2(14, y + 12, 34, 34)); c.tx(Kit.B9, q[1], 62, y + 19, 16, Color.WHITE); c.tx(Kit.B7, q[2], 62, y + 40, c.fpx(Kit.B7, q[2], 13.5, S.x - 230), Kit.CRM)
		if kg: c.btn(Rect2(S.x - 146, y + 7, 136, 44), q[3], q[4], 0, 15, q[5], q[6], "", "i_alt" if q[5] else "")
		y += 63
	if not kg: c.tx(Kit.B7, "Зөвхөн Хаан өөрчилнө", S.x / 2, y + 12, 14, Kit.CRM, 0); y += 26
	return y
func _ent(c: Kit) -> float:
	var S := c.size; var C: Dictionary = HC.cl[HC.my]; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, "Орох нөхцөл", 22, 30, 21, Kit.GLD); c.tx(Kit.B8, "Доод хүч", 22, 62, 14, Kit.CRM); var w3 := (S.x - 52) / 3
	for i in 6: c.btn(Rect2(20 + (i % 3) * (w3 + 6), 76 + (i / 3) * 45, w3, 41), GS.f(HC.MP[i]) if i else "Хязгааргүй", w.act(func(): C.mp = HC.MP[i]; HC.log_("mode", -1, C.mp)), 0 if C.mp == HC.MP[i] else 1, 15)
	c.tx(Kit.B8, "Нэгдэх арга", 22, 182, 14, Kit.CRM); for i in 2: c.btn(Rect2(20 + i * (S.x / 2 - 17), 196, S.x / 2 - 23, 42), ["Шууд орно", "Хүсэлтээр"][i], w.act(func(): C.jm = i), 0 if C.jm == i else 1, 15)
	return 0
func _reqs(c: Kit) -> float:
	var y := 0.0; var W := c.size.x; if HC.reqs.is_empty(): w.find("soc").empty(c, "Хүсэлт алга", "Кланд орох хүсэлт ирвэл энд гарна"); return 0
	for i in HC.reqs.duplicate(): mrow(c, y, i, 210); c.btn(Rect2(W - 204, y + 6, 138, 42), "Зөвшөөрөх", w.act(HC.answer.bind(i, true)), 0, 15); c.btn(Rect2(W - 60, y + 6, 50, 42), "✕", w.act(HC.answer.bind(i, false)), 1, 15); y += 60
	return y
# ---- war points
func score(i: int) -> int: return HU.folk[i].cs if i >= 0 else CW.own
func rrow(c: Kit, y: float, n: int, i: int, v: String) -> void:
	var W := c.size.x; var me := i < 0; c.tile(Rect2(0, y, W, 44), 1.6 if me else 1.0, Color("ffd24a") if me else Color("c99a4a66"), 9); c.hit(Rect2(0, y, W, 44), open_mem(i))
	if n <= 3: c.fit("u_medal%d" % n, Rect2(8, y + 5, 30, 34))
	else: c.tx(Kit.B9, str(n), 23, y + 22, 15, Y8, 0)
	ava(c, Vector2(66, y + 23), 25, i); c.tx(Kit.B8, "R%d" % HC.rank(i), 96, y + 22, 12.5, Y8); c.tx(Kit.B9, HC.name(i), 124, y + 22, 15, Color.WHITE); c.tx(Kit.B9, v, W - 14, y + 22, 16, Color("ffd770"), 1)
func _warl(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var L := HC.mem(HC.my).map(score); L.sort(); L.reverse(); var s := 0; for v in L.slice(0, 20): s += v
	c.tx(Kit.B7, "Энэ 7 хоногийн дайны оноо", S.x / 2, 44, 15, Kit.CRM, 0); c.tx(Kit.B9, GS.f(s), S.x / 2, 92, 46, Y8, 0); c.tx(Kit.B7, "Шилдэг 20 гишүүний нийлбэр", S.x / 2, 130, 13.5, Kit.SM, 0); c.row([["u_em_time", 17], [Kit.B8, "%d өдөр %d цаг" % [CW.left() / 86400, int(CW.left() / 3600) % 24], 15, Color.WHITE]], S.x / 2, 160, 6)
	c.btn(Rect2(24, S.y - 116, S.x - 48, 46), "Клан дайн", go("clanwar"), 0, 18); c.btn(Rect2(24, S.y - 64, S.x - 48, 46), "Газрын зураг", w.find("quests").map, 1, 18); return 0
func _warr(c: Kit) -> float:
	var L := HC.mem(HC.my); L.sort_custom(func(a, b): return score(a) > score(b)); var y := 0.0; var n := 1
	for i in L.slice(0, 30): rrow(c, y, n, i, str(score(i))); y += 49; n += 1
	return y
# ---- help
func _helpl(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); c.tx(Kit.TI, "Өнөөдрийн оноо", 22, 32, 18, Kit.GLD); c.tx(Kit.B9, "%d / 300" % HC.a.hp, S.x - 22, 32, 15, Color.WHITE, 1); c.bar(Rect2(22, 48, S.x - 44, 14), HC.a.hp / 300.0); c.flat(Rect2(20, 78, S.x - 40, 1), Color("c99a4a66")); var q = HC.a.rq
	if q != null: c.tx(Kit.TI, "Миний хүсэлт", 22, 102, 18, Kit.GLD); c.para(Kit.B8, GX.jname(q.j), 22, 130, 15, S.x - 44, Color.WHITE); c.bar(Rect2(22, 164, S.x - 96, 14), q.n / 5.0); c.tx(Kit.B9, "%d / 5" % q.n, S.x - 22, 171, 15, Color.WHITE, 1); c.row([["u_em_time", 17], [Kit.B8, GS.T(GX.left(q.j)), 16, Kit.CRM]], 22, 200, 6, -1); c.btn(Rect2(22, S.y - 66, S.x - 44, 46), "Цуцлах", w.act(func(): HC.a.rq = null), 1, 17); return 0
	c.tx(Kit.TI, "Тусламж хүсэх", 22, 102, 18, Kit.GLD); var L := HC.jobs(); var y := 122.0
	if L.is_empty(): c.para(Kit.B7, "Одоо хурдасгах ажил алга. Барилга сайжруулах, цэрэг сургах, эмчлэх үед эндээс тусламж хүснэ.", 22, 138, 14.5, S.x - 44, Kit.CRM)
	for j in L.slice(0, 3): c.tx(Kit.B8, GX.jname(j), 22, y + 14, c.fpx(Kit.B8, GX.jname(j), 14.5, S.x - 150), Color.WHITE); c.tx(Kit.B7, GS.T(GX.left(j)), 22, y + 34, 13, Kit.CRM); c.btn(Rect2(S.x - 118, y + 3, 98, 40), "Хүсэх", w.act(HC.help_me.bind(j)), 0, 15); y += 52
	return 0
func _helpr(c: Kit) -> float:
	var W := c.size.x; var y := 0.0
	for r in HC.hp:
		c.tile(Rect2(0, y, W, 64), 1, Color("c99a4a88"), 10); ava(c, Vector2(36, y + 33), 32, r.i); c.tx(Kit.B9, HC.name(r.i), 72, y + 18, 15.5, Color.WHITE); c.tx(Kit.B7, r.s, 72, y + 36, 13, Kit.CRM); c.bar(Rect2(72, y + 46, W - 250, 10), r.h / float(r.mx)); c.tx(Kit.B9, "%d/%d" % [r.h, r.mx], W - 164, y + 50, 13, Color.WHITE)
		if r.d: c.tx(Kit.B9, "✓", W - 60, y + 32, 24, Kit.GRN, 0)
		elif r.h >= r.mx: c.tx(Kit.B8, "Дүүрсэн", W - 60, y + 32, 14, Kit.SM, 0)
		else: c.btn(Rect2(W - 116, y + 11, 106, 42), "Тусла", w.act(HC.help.bind([r])), 0, 16)
		y += 69
	return y
# ---- studies
func _tech(c: Kit) -> float:
	var S := c.size; var id: String = ["dev", "cmb", "rgn"][t("g:tech")]; var L: Array = HC.X.te.filter(func(q): return q.tab == id); var y := 0.0; var H := 104.0; var R := {}
	for q in L: R[int(q.row)] = R.get(int(q.row), []) + [q]
	for r in R:
		var n: int = R[r].size(); var W := minf(270, (S.x - 12 * (n - 1)) / n); var x0 := (S.x - n * W - 12 * (n - 1)) / 2
		if r: c.flat(Rect2(S.x / 2 - 2, y - 14, 4, 16), Color("c99a4a"))
		for i in n: node(c, Rect2(x0 + i * (W + 12), y, W, H - 14), R[r][i])
		y += H
	return y
func node(c: Kit, r: Rect2, q: Dictionary) -> void:
	var l := HC.tlv(q); var op := HC.topen(q); var mx: bool = l >= q.mx; c.ring(r, 1.6, Color("ffd24a") if mx else Color("c99a4a") if op else Color("c99a4a55"), 11, Color("160b05e0")); c.hit(r, func(): te = q; w.ask("g:te")); c.fit(EP[q.e], Rect2(r.position + Vector2(10, 14), Vector2(58, 58)), Color.WHITE if op else Color(0.45, 0.45, 0.45)); var x := r.position.x + 78; var W := r.size.x - 88
	var y := r.position.y; c.tx(Kit.B9, q.n, x, y + 20, c.fpx(Kit.B9, q.n, 15, W), Color.WHITE if op else Kit.SM); var s: String = q.f[l] if l else q.f[1]; c.tx(Kit.B7, s, x, y + 40, c.fpx(Kit.B7, s, 12.5, W), Kit.GRN if l else Kit.SM)
	if not op: c.row([["u_em_lock", 16], [Kit.B8, "Түгжээтэй", 13, Kit.SM]], x, y + 64, 5, -1)
	elif mx: c.tx(Kit.B9, "MAX", x, y + 64, 14, Y8)
	else: c.bar(Rect2(x, y + 60, W - 48, 11), (HC.texp(q) - 400.0 * l * (l + 1)) / (800.0 * (l + 1))); c.tx(Kit.B9, "%d/%d" % [l, q.mx], r.end.x - 10, y + 65, 13.5, Color.WHITE, 1)
func _te(c: Kit) -> float:
	var S := c.size; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); var l := HC.tlv(te); c.fit(EP[te.e], Rect2(20, 16, 58, 58)); c.tx(Kit.TI, te.n, 92, 32, 21, Kit.GLD); c.tx(Kit.B8, "Түвшин %d / %d" % [l, te.mx], 92, 58, 15, Kit.CRM); var mx: bool = l >= te.mx
	c.tx(Kit.B7, "Одоо", 22, 96, 14, Kit.CRM); c.tx(Kit.B9, te.f[l] if l else "Байхгүй", S.x - 22, 96, 15, Color.WHITE, 1)
	if not mx: c.tx(Kit.B7, "Дараагийн", 22, 120, 14, Kit.CRM); c.tx(Kit.B9, te.f[l + 1], S.x - 22, 120, 15, Kit.GRN, 1)
	if mx: c.tx(Kit.B9, "Дээд түвшин", S.x / 2, 180, 20, Y8, 0); return 0
	if not HC.topen(te): c.para(Kit.B8, "Өмнөх эгнээний аль нэг технологийг 1 түвшинд хүргэвэл нээгдэнэ", S.x / 2, 176, 16, S.x - 80, Kit.ORG, 0); return 0
	var cur := HC.texp(te) - 400 * l * (l + 1); var nd := 800 * (l + 1); c.bar(Rect2(22, 142, S.x - 150, 14), cur / float(nd)); c.tx(Kit.B9, "%s / %s" % [GS.f(cur), GS.f(nd)], S.x - 22, 149, 14, Color.WHITE, 1); c.tx(Kit.B7, "Өнөөдөр үлдсэн хандив: %d / 20" % (20 - HC.a.don), S.x / 2, 178, 13.5, Kit.CRM, 0); var hw := (S.x - 47) / 2
	for i in 4: var o: Array = HC.DON[i]; var r := Rect2(20 + (i % 2) * (hw + 7), 194 + (i / 2) * 64, hw, 58); var no: bool = GS.res[o[0]] < o[1] or (i < 3 and HC.a.don >= 20); c.btn(r, GS.f(o[1]), w.act(HC.donate.bind(te, o)), 0, 19, "+%d туршлага" % o[2], no, "i_" + o[0])
	return 0
# ---- gifts
func _gifts(c: Kit) -> float:
	var S := c.size; var G := HC.gifts(); var L := HC.lv(); var W := (S.x - 7) / 2; var H := S.y - 58; c.box(Rect2(0, 0, S.x, 48), Color("120804c8"), 1.4, Color("c99a4a"), 12); c.tx(Kit.B9, "Клан Lv %d" % L[0], 18, 24, 17, Y8); c.bar(Rect2(130, 17, S.x - 290, 14), L[1] / L[2] if L[2] else 1.0); c.tx(Kit.B9, "%s / %s" % [GS.f(L[1]), GS.f(L[2])], S.x - 18, 24, 14, Color.WHITE, 1)
	for i in 2:
		var r := Rect2(i * (W + 7), 56, W, H); c.panel(r); var cx := r.get_center().x; c.fit(["u_e_box", "u_g_chest"][i], Rect2(cx - 60, 76, 120, 92)); c.tx(Kit.TI, "%s бэлэг ×%d" % [["Энгийн", "Ховор"][i], G[i]] if G[i] else ["Энгийн бэлэг", "Ховор бэлэг"][i], cx, 188, 21, Kit.GLD, 0); c.tx(Kit.B7, ["Клан түвшин ахих бүрт", "Хандивын 5,000 оноо бүрт"][i], cx, 212, 14.5, Kit.CRM, 0)
		if i and not G[i]: c.tx(Kit.B8, "%s / 5,000" % GS.f(HC.a.da % 5000), cx, 236, 14, Color.WHITE, 0)
		c.btn(Rect2(cx - 90, r.end.y - 64, 180, 46), "Нээх", w.act(HC.gopen.bind(i == 1)), 0, 19, "", G[i] < 1)
	return 0
# ---- shop
func _shop(c: Kit) -> float:
	var S := c.size; var W := (S.x - 24) / 5; var H := 158.0; var L: Array = HC.X.it
	for i in L.size():
		var q: Array = L[i]; var r := Rect2((i % 5) * (W + 6), (i / 5) * (H + 6), W, H); c.panel(r, 18); var cx := r.get_center().x; var left: int = q[4] - HC.a.shop.get(q[0], 0); c.fit(EP[q[1]], Rect2(cx - 30, r.position.y + 14, 60, 48)); var ln := c.lines(Kit.B8, q[2], 13, W - 26)
		for j in ln.size(): c.tx(Kit.B8, ln[j], cx, r.position.y + 74 + j * 15 - (0 if ln.size() > 1 else -7), 13, Color.WHITE, 0)
		c.tx(Kit.B7, "Үлдсэн %d" % left, cx, r.position.y + 103, 12, Kit.SM, 0); c.btn(Rect2(r.position.x + 12, r.end.y - 47, W - 24, 38), GS.f(q[3]), w.act(HC.sbuy.bind(q)), 0, 15.5, "", left < 1 or HC.a.co < q[3], "", "u_e_coin")
	return 2 * (H + 6)
# ---- land
func _terl(c: Kit) -> float:
	var S := c.size; var n: Array = HU.D.clan.n[HC.my]; c.panel(Rect2(0, 0, S.x, S.y)); flag(c, HC.my, Rect2(S.x / 2 - 56, 18, 112, 136)); c.tx(Kit.TI, n[0] + " · кланы төв", S.x / 2, 174, 20, Kit.GLD, 0); c.tx(Kit.B7, "X %d · Y %d" % [n[2], n[3]], S.x / 2, 200, 15, Kit.CRM, 0); c.btn(Rect2(24, S.y - 64, S.x - 48, 46), "Газрын зураг", w.find("quests").map, 0, 17); return 0
func _terr(c: Kit) -> float:
	var y := 0.0; var W := c.size.x; c.tx(Kit.TI, "Гишүүн бүрт өгөх бонус", 8, 13, 18, Kit.GLD); y = 30; var L: Array = HC.X.te.filter(func(q): return HC.tlv(q) > 0)
	for q in L: var l := HC.tlv(q); c.tile(Rect2(0, y, W, 50), 1, Color("c99a4a77"), 10); c.fit(EP[q.e], Rect2(10, y + 7, 36, 36)); c.tx(Kit.B9, q.n, 58, y + 17, 15, Color.WHITE); c.tx(Kit.B8, q.f[l], 58, y + 36, 13, Kit.GRN); c.tx(Kit.B9, "%d/%d" % [l, q.mx], W - 14, y + 25, 15, Y8, 1); y += 55
	if L.is_empty(): c.tx(Kit.B7, "Одоохондоо бонус алга", W / 2, 70, 15, Kit.CRM, 0); y = 100
	c.btn(Rect2(W / 2 - 100, y + 2, 200, 44), "Технологи", go("g:tech"), 1, 16); return y + 50
# ---- order
func val(i: int) -> float: var p := HC.who(i); return [HC.pw(i), p.w, p.get("dd", HC.a.dd), p.get("dw", HC.a.dw)][t("g:rank")]
func order() -> Array: var L := HC.mem(HC.my); L.sort_custom(func(a, b): return val(a) > val(b)); return L
func _rank(c: Kit) -> float:
	var y := 0.0; var n := 1
	for i in order(): rrow(c, y, n, i, GS.f(val(i))); y += 49; n += 1
	return y
func _rankme(c: Kit) -> float: c.box(Rect2(Vector2.ZERO, c.size), Color("120804c8"), 0, Color.WHITE, 9); rrow(c, 0, order().find(-1) + 1, -1, GS.f(val(-1))); return 0
# ---- history
const LG := [["war"], ["join", "leave", "kick", "title"], ["lvl", "tech", "help", "name", "slot", "buy", "banner", "ann", "mode", "give"]]; const LP := {war = "u_e_war", lvl = "u_em_gift", tech = "u_e_rs", help = "u_e_help", join = "u_e_pers", leave = "u_e_door", kick = "u_e_door", title = "u_em_medal", banner = "u_e_flag", ann = "u_e_ann", buy = "u_em_crown", give = "u_em_crown"}
func said(q: Array) -> String:
	var n := HC.name(q[1])
	match q[0]:
		"war": return "%s +%d дайны оноо авчирлаа" % [n, q[2]]
		"lvl": return "Клан %d-р түвшинд хүрлээ" % q[2]
		"tech": return "%s %d-р түвшинд хүрлээ" % [q[4] if q.size() > 4 else "Технологи", q[2]]
		"help": return "%s %d гишүүнд тусалсан" % [n, q[2]]
		"join": return n + " нэгдлээ"
		"leave": return n + " кланаас гарлаа"
		"kick": return n + " хасагдлаа"
		"title": return "%s «%s» цол авлаа" % [n, HC.TT[q[2]]] if q[2] else n + " цолгүй боллоо"
		"name": return "Клан «%s» нэртэй боллоо" % n
		"slot": return "Слот %d боллоо" % q[2]
		"buy": return n + " клан авч Хаан боллоо"
		"give": return n + " кланы шинэ Хаан боллоо"
		"banner": return "Дайны туг мандлаа"
		"ann": return n + " мэдэгдэл шинэчиллээ"
	return "Орох нөхцөл өөрчлөгдлөө"
func _logs(c: Kit) -> float:
	var y := 0.0; var W := c.size.x; var L := HC.logs.filter(func(q): return q[0] in LG[t("g:logs")]); if L.is_empty(): w.find("soc").empty(c, "Түүх хоосон", "Энд кланы мэдээ гарна"); return 0
	for q in L.slice(0, 60): c.tile(Rect2(0, y, W, 44), 1, Color("c99a4a66"), 9); c.fit(LP.get(q[0], "u_e_log"), Rect2(12, y + 8, 28, 28)); c.tx(Kit.B8, said(q), 54, y + 22, 15, Color.WHITE); c.tx(Kit.B7, HC.ago(GS.now() - q[3] + 900), W - 14, y + 22, 12.5, Kit.SM, 1); y += 49
	return y
# ---- all clans
func _clans(c: Kit) -> float:
	var W := (c.size.x - 14) / 3; var H := 96.0
	for k in 20:
		var C: Dictionary = HC.cl[k]; var r := Rect2((k % 3) * (W + 7), (k / 3) * (H + 6), W, H); var me := k == HC.my; c.tile(r, 1.8 if me else 1.2, Color("9bf07a") if me else Color("c99a4a99"), 11); c.hit(r, go("guild" if me else "g:c%d" % k)); flag(c, k, Rect2(r.position + Vector2(8, 7), Vector2(56, 82))); var x := r.position.x + 74; var y := r.position.y; c.tx(Kit.TI, HC.nm(k), x, y + 20, 18, Kit.GLD)
		if C.ow == -2: c.tx(Kit.B7, "Эзэнгүй клан", x, y + 42, 13, Kit.CRM); c.row([["u_em_crown", 16], ["i_alt", 17], [Kit.B9, GS.f(HC.BUY), 14, Y8]], x, y + 68, 5, -1); continue
		c.row([["u_em_crown", 15], [Kit.B8, HC.name(C.ow), 13, Color.WHITE]], x, y + 41, 5, -1); c.bar(Rect2(x, y + 53, W - 86, 9), HC.cnt(k) / float(C.sl)); c.tx(Kit.B7, "%d/%d гишүүн" % [HC.cnt(k), C.sl], x, y + 76, 12, Kit.CRM); var s := "Чиний клан" if me else "Дүүрсэн" if HC.cnt(k) >= C.sl else "Хүсэлтээр" if C.jm else "Нээлттэй"; c.tx(Kit.B8, s, r.end.x - 12, y + 76, 12, Kit.GRN if me or s == "Нээлттэй" else Kit.ORG, 1)
	return 7 * (H + 6)
func _top(c: Kit) -> float:
	var L := range(20); var sc := func(k): return 412 if k == 0 else HC.cl[k].ls
	L.sort_custom(func(a, b): return sc.call(a) > sc.call(b)); var W := c.size.x; var y := 26.0; c.tx(Kit.B7, "Клан", 104, 12, 13, Kit.CRM); c.tx(Kit.B7, "Өнгөрсөн 7 хоног", W - 130, 12, 13, Kit.CRM, 1); c.tx(Kit.B7, "Энэ 7 хоног", W - 14, 12, 13, Kit.CRM, 1)
	for j in 20:
		var k: int = L[j]; var C: Dictionary = HC.cl[k]; var me := k == HC.my; c.tile(Rect2(0, y, W, 52), 1.6 if me else 1.0, Color("ffd24a") if me else Color("c99a4a77"), 10); c.hit(Rect2(0, y, W, 52), go("guild" if me else "g:c%d" % k))
		if j < 3: c.fit("u_trophy" if j == 0 else "u_medal%d" % (j + 1), Rect2(8, y + 7, 38, 38))
		else: c.tx(Kit.B9, str(j + 1), 27, y + 26, 16, Y8, 0)
		flag(c, k, Rect2(56, y + 4, 34, 44)); c.tx(Kit.B9, HC.nm(k) + (" · Аварга клан" if j == 0 else ""), 104, y + 17, 15.5, Y8 if j == 0 else Color.WHITE); c.tx(Kit.B7, "%s · %d гишүүн · хүч %s" % [HC.name(C.ow) if C.ow != -2 else "Эзэнгүй", HC.cnt(k), GS.f(HC.force(k))], 104, y + 37, 12.5, Kit.CRM); c.tx(Kit.B9, GS.f(sc.call(k)), W - 130, y + 26, 16, Color("ffd770"), 1); c.tx(Kit.B9, GS.f(CW.total()[0] if me else C.cu), W - 14, y + 26, 16, Color.WHITE, 1); y += 57
	return y
func _cl(c: Kit) -> float:
	var S := c.size; var k := kk; var C: Dictionary = HC.cl[k]; var own: bool = C.ow != -2; c.panel(Rect2(0, 0, S.x, S.y)); flag(c, k, Rect2(20, 20, 94, 132)); c.tx(Kit.TI, HC.nm(k) + " клан", 126, 38, c.fpx(Kit.TI, HC.nm(k) + " клан", 23, S.x - 146), Kit.GLD); c.row([["u_em_crown", 18], [Kit.B8, HC.name(C.ow) if own else "Эзэнгүй", 15, Color.WHITE]], 126, 68, 6, -1); c.row([["u_e_ppl", 18], [Kit.B8, "%d / %d гишүүн" % [HC.cnt(k), C.sl] if own else "%d гишүүн" % HC.cnt(k), 15, Color.WHITE]], 126, 94, 6, -1); c.row([["u_em_sw", 18], [Kit.B8, GS.f(HC.force(k)), 15, Color.WHITE]], 126, 120, 6, -1)
	if not own:
		c.para(Kit.B7, "Хаан болж %d хүний клантай болно. Гишүүддээ цол өгнө. Алт буцаагдахгүй." % HC.SL0, 22, 184, 14.5, S.x - 44, Kit.CRM); c.btn(Rect2(22, S.y - 70, S.x - 44, 50), GS.f(HC.BUY), ask("%s кланыг худалдаж авах уу?" % HC.nm(k), "%s Алт" % GS.f(HC.BUY), HC.buy.bind(k)), 0, 20, "Худалдаж авах", not HU.bal(HC.BUY) or HC.my >= 0 and HC.king(HC.my), "i_alt"); if HC.my >= 0 and HC.king(HC.my): c.tx(Kit.B7, "Чи аль хэдийн Хаан", S.x / 2, S.y - 86, 13.5, Kit.ORG, 0)
		return 0
	c.row([["u_e_door", 19], [Kit.B7, ("Хүч %s+" % GS.f(C.mp) if C.mp else "Хүч шаардахгүй") + " · " + ("хүсэлтээр" if C.jm else "шууд орно"), 14.5, Kit.ORG if WG.power() < C.mp else Kit.CRM]], 22, 178, 7, -1); if HC.ask == k: c.tx(Kit.B8, "Хүсэлт илгээсэн, Хаан зөвшөөрөхийг хүлээж байна", 22, 206, 13, Y8)
	if HC.my >= 0: c.tx(Kit.B7, "Нэгдэхийн тулд эхлээд кланаасаа гарна", S.x / 2, S.y - 42, 14, Kit.CRM, 0)
	elif HC.ask == k: c.btn(Rect2(22, S.y - 70, S.x - 44, 48), "Хүсэлт цуцлах", w.act(func(): HC.ask = -1), 1, 17)
	else: c.btn(Rect2(22, S.y - 70, S.x - 44, 48), "Хүсэлт илгээх" if C.jm else "Нэгдэх", joined.bind(k), 0, 19, "", HC.cnt(k) >= C.sl)
	return 0
func joined(k: int) -> void:
	HC.join(k); w.redraw(); if HC.my == k: w.shut(); w.open("guild")
func _clr(c: Kit) -> float:
	var L := HC.mem(kk); var y := 30.0; c.tx(Kit.TI, "Гишүүд", 8, 13, 18, Kit.GLD); var W := c.size.x
	for i in L: var p := HC.who(i); c.tile(Rect2(0, y, W, 54), 1, Color("c99a4a77"), 10); c.hit(Rect2(0, y, W, 54), go("prof:%d" % i if i >= 0 else "prof")); ava(c, Vector2(32, y + 28), 30, i); c.tx(Kit.B9, p.name, 64, y + 18, 15.5, Color.WHITE); c.tx(Kit.B7, "Lv %d · %s" % [HC.lvl(i), HC.ago(p.get("t", 0))], 64, y + 37, 12.5, Kit.CRM); c.row([["u_em_sw", 17], [Kit.B9, GS.f(HC.pw(i)), 15.5, Color("ffd770")]], W - 14, y + 27, 4, 1); y += 58
	if HC.cnt(kk) > L.size(): c.tx(Kit.B7, "ба бусад %d гишүүн" % (HC.cnt(kk) - L.size()), W / 2, y + 12, 14, Kit.CRM, 0); y += 28
	return y
