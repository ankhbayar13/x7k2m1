extends HPage
# Чат: the world, the tribe's news, the clan, friends one by one. Made-up messages, nothing is sent anywhere (hc.gd).
var dm := -1; var sel := -1; var sub := 0; var K := "chat"; const EM := ["👍", "❤", "😂", "😮", "😢", "🔥"]; var hid := {}
const TN := ["Дэлхий", "Аймаг", "Клан", "Хувийн"]
func has(k: String) -> bool: return k.get_slice(":", 0) == "chat"
func title(_k: String) -> String: return HC.name(dm) if dm >= 0 else "Чат"
func bg(_k: String) -> String: return "u_bchat"
func enter(k: String) -> void:
	HC.open(); K = k; sel = -1; dm = -1; if k.begins_with("chat:dm:"): dm = int(k.substr(8)); tab.chat = 3
	elif k == "chat:clan": tab.chat = 2
	read()
func room() -> String: return "d%d" % dm if dm >= 0 else ["w", "", "c" if HC.my >= 0 else "", ""][t("chat")]
func read() -> void: if room(): HC.seen[room()] = GS.now()
func live(_k: String) -> bool: return HC.pid.size() > 0
func to(i: int) -> Callable: return func() -> void: tab.chat = i; dm = -1; sel = -1; read(); w.open("chat")
func header(c: Kit, _k: String, r: Rect2) -> void:
	if dm >= 0: c.btn(Rect2(r.end.x - 120, r.position.y + 3, 120, 41), "Профайл", go("prof:%d" % dm), 1, 15); return
	var g := 6.0; var W := minf(124, (r.size.x - 10 - g * 3) / 4)
	for i in 4:
		var q := Rect2(r.position.x + 10 + i * (W + g), r.position.y + 3, W, 41); c.btn(q, TN[i], to(i), 0 if t("chat") == i else 1, 15); var n: int = [HC.fresh("w"), 0, HC.fresh("c"), HC.fresh_dm()][i]; if n and i != t("chat"): badge(c, Vector2(q.end.x - 8, q.position.y + 5), n)
func layout(_k: String, r: Rect2) -> Array:
	HC.chat_step(); if room(): read()
	if dm < 0 and t("chat") == 1: return [[Rect2(r.position, r.size + Vector2(0, 6)), _news]]
	if dm < 0 and t("chat") == 3: return [[Rect2(r.position, Vector2(150, r.size.y)), func(c): return subs(c)], [Rect2(r.position.x + 157, r.position.y, r.size.x - 157, r.size.y + 6), _priv]]
	if room() == "": return [[r, _none]]
	var pin: String = HC.cl[HC.my].an if room() == "c" else ""; var y := 38.0 if pin else 0.0; var L := []; if pin: L.append([Rect2(r.position, Vector2(r.size.x, 32)), _pin])
	return L + [[Rect2(r.position + Vector2(0, y), Vector2(r.size.x, r.size.y - 54 - y)), _msgs, false, 1e6], [Rect2(r.position.x, r.end.y - 48, r.size.x, 48), _write]]
func subs(c: Kit) -> float:
	for i in 3: c.btn(Rect2(0, i * 58 + 2, 142, 50), ["Мессеж", "Найзууд", "Бүлгүүд"][i], w.act(func(): sub = i), 0 if sub == i else 1, 15)
	return 0
func _none(c: Kit) -> float: w.find("soc").empty(c, "Та клангүй байна", "Кланд элсээд кланаараа чатлаарай"); c.btn(Rect2(c.size.x / 2 - 80, c.size.y / 2 + 62, 160, 44), "Кланууд", go("guild"), 0, 17); return 0
func _pin(c: Kit) -> float: var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("4a3512"), 1.2, Color("c9972b"), 9); c.fit("u_e_ann", Rect2(10, 5, 22, 22)); var s: String = HC.cl[HC.my].an; c.tx(Kit.B8, s, 40, S.y / 2, c.fpx(Kit.B8, s, 14, S.x - 54), Color("ffe9b0")); return 0
func clock(s: float) -> String: var d := Time.get_datetime_dict_from_unix_time(int(s) + Time.get_time_zone_from_system().bias * 60); return "%02d:%02d" % [d.hour, d.minute]
func _msgs(c: Kit) -> float:
	var W := c.size.x; var L: Array = HC.ch.get(room(), []); var y := 4.0; var X := minf(520, W - 130)
	if L.is_empty(): w.find("soc").empty(c, "Зурвас алга", "Эхний зурвасыг та бичээрэй"); return 0
	for j in L.size():
		var m: Array = L[j]; if hid.has(m[0]): continue
		var y0 := y; var me: bool = m[0] < 0; var p := HC.who(m[0]); var ln := c.lines(Kit.B7, m[1], 15, X - 28); var tw := 0.0; for s in ln: tw = maxf(tw, c.tw(Kit.B7, s, 15))
		var hd := "%s  Lv %d" % [p.name, HC.lvl(m[0])]; var bw := maxf(tw, c.tw(Kit.B8, hd, 12.5) + 46) + 28; var h := 30.0 + ln.size() * 19; var o: float = W - 62 - bw if me else 62.0; var r := Rect2(o, y, bw, h)
		w.find("soc").ava(c, Vector2(W - 28 if me else 28.0, y + 28), 31, m[0]); c.hit(Rect2(W - 56 if me else 0.0, y, 56, 52), go("prof:%d" % m[0]) if not me else go("prof"))
		c.box(r, Color("5a3a10e8") if me else Color("160b05e0"), 1.2, Color("ffd24a99") if me else Color("c99a4a77"), 11); c.hit(r, w.act(func(): sel = -1 if sel == j else j)); c.tx(Kit.B8, p.name, o + 14, y + 14, 12.5, Color("ffd24a") if p.get("vip", false) else Y8); c.tx(Kit.B7, "Lv %d" % HC.lvl(m[0]), o + 20 + c.tw(Kit.B8, p.name, 12.5), y + 14, 11.5, Kit.SM); c.tx(Kit.B7, clock(m[2]), r.end.x - 12, y + 14, 11, Kit.SM, 1)
		for i in ln.size(): c.tx(Kit.B7, ln[i], o + 14, y + 34 + i * 19, 15, Color.WHITE)
		y += h
		if m.size() > 3 and m[3] >= 0: face(c, Vector2(o + 24, y + 3), m[3]); y += 12
		if sel == j:
			for i in 6: var q := Vector2(o + 22 + i * 42, y + 24); c.dot(q, 17, Color("120804e8")); face(c, q, i); c.hit(Rect2(q - Vector2(20, 20), Vector2(40, 40)), w.act(func():
				if m.size() > 3: m[3] = i if m[3] != i else -1
				else: m.append(i)
				sel = -1))
			if not me: c.btn(Rect2(o + 262, y + 6, 90, 36), "Нуух", w.act(func(): hid[m[0]] = 1; sel = -1; GS.say("Энэ хүний зурвасыг нуулаа")), 1, 14)
			y += 46
		y = maxf(y + 8, y0 + 62)
	return y
func face(c: Kit, o: Vector2, i: int) -> void: c.im("u_r%d" % i, Rect2(o - Vector2(11, 11), Vector2(22, 22)))
func _write(c: Kit) -> float:
	var S := c.size; var r := Rect2(0, 0, S.x - 142, 46); c.box(r, Color("0d0704e8"), 1.4, Color("c99a4a"), 11); c.tx(Kit.B7, "Зурвас бичих", 18, 23, 16, Color("9a8a70")); var f := func(): w.find("input").ask("Зурвас", "", 360, func(s): HC.say(room(), s); w.build(true))
	c.hit(r, f); c.btn(Rect2(S.x - 134, 0, 134, 46), "Бичих", f, 0, 17); return 0
const NEWS := [["Жишээ Хулан Их Монголд нэгдлээ", 0], ["Жишээ Барс: Гол гэр Lv 12 боллоо", 1], ["Жишээ Нар Түүхэн аяны 9-р бүлгийг давлаа", 2], ["Жишээ Салхи S баатар гаргалаа: Сүбээдэй", 3], ["Жишээ Гал 20-р түвшинд хүрлээ", 1], ["Жишээ Мөрөн Меркид нутгийг эзэллээ", 4], ["Жишээ Дөл тоглоомд шинээр нэгдлээ. Тавтай морил!", 0], ["Жишээ Начин Хааны шагнал авлаа", 5]]
func _news(c: Kit) -> float:
	var y := 0.0; var W := c.size.x; var j := 0
	for q in NEWS: c.tile(Rect2(0, y, W, 46), 1, Color("c99a4a66"), 10); c.fit(["u_em_hand", "u_em_ger", "u_em_map", "u_em_star", "u_em_flag", "u_em_crown"][q[1]], Rect2(14, y + 9, 28, 28)); c.tx(Kit.B8, q[0], 56, y + 23, 15, Color.WHITE); c.tx(Kit.B7, HC.ago(j * 1500 + 900), W - 16, y + 23, 12.5, Kit.SM, 1); y += 52; j += 1
	return y
func _priv(c: Kit) -> float:
	var W := c.size.x; var y := 0.0; if sub == 2: w.find("soc").empty(c, "Бүлэг чат", "Удахгүй нэмэгдэнэ"); return 0
	var L := HC.friends(); if sub == 0: L = L.filter(func(i): return HC.ch.has("d%d" % i)); L.sort_custom(func(a, b): return HC.ch["d%d" % a][-1][2] > HC.ch["d%d" % b][-1][2])
	if L.is_empty(): w.find("soc").empty(c, "Мессеж алга", "«Найзууд» хэсгээс найзаа сонгоорой"); return 0
	for i in L:
		var p := HC.who(i); var k := "d%d" % i; var r := Rect2(0, y, W, 60); c.tile(r, 1.0, Color("c99a4a88"), 10); c.hit(r, go("chat:dm:%d" % i)); w.find("soc").ava(c, Vector2(36, y + 31), 32, i); c.tx(Kit.B9, p.name, 70, y + 20, 16, Color("ffd24a") if p.vip else Color.WHITE); var s: String = HC.ch[k][-1][1] if HC.ch.has(k) else "Lv %d · %s" % [p.l, HC.ago(p.t)]; c.tx(Kit.B7, s.left(60), 70, y + 41, 13.5, Kit.CRM)
		if HC.fresh(k): badge(c, Vector2(W - 28, y + 30), HC.fresh(k))
		else: c.tx(Kit.B9, "›", W - 26, y + 28, 22, Y8, 0)
		y += 66
	return y
