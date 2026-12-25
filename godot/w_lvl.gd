extends HPage
# A new level, a new age, what gathered while the player was away. EC puts them in a queue; they show over the village one by one.
func has(k: String) -> bool: return k in ["lvl", "age", "off", "butch"]
func title(_k: String) -> String: return ""
func small(k: String) -> bool: return has(k)
func layout(k: String, r: Rect2) -> Array:
	var Z := {lvl = Vector2(520, 372), age = Vector2(440, 230), off = Vector2(640, 330), butch = Vector2(600, 246)}[k] as Vector2; var z := Rect2(r.get_center() - Z / 2, Z)
	return [[z, {lvl = _lvl, age = _age, off = _off, butch = _butch}[k]]]

func _lvl(c: Kit) -> float:
	var S := c.size; var m := S.x / 2; var u: Dictionary = EC.up if EC.up else {a = EC.pl, b = EC.pl, g = 0, m = 0}; c.hit(Rect2(Vector2.ZERO, S), done)
	c.im("u_rays", Rect2(m - 170, -20, 340, 340), Color(1, 1, 1, 0.9)); c.im("u_lvem", Rect2(m - 170, 0, 340, 255)); c.tx(Kit.TI, "ТҮВШИН АХИЛАА", m, 46, 16.5, Color("3a1c04"), 0, false); c.tx(Kit.TI, str(u.b), m, 140, 62 if u.b < 100 else 48, Color("ffe9a8"), 0)
	var N := EC.opened(u.a, u.b); var y := 264.0
	c.box(Rect2(m - 220, y, 440, 32), Color("1c0f08e0"), 1.5, Color("c9972b"), 8); c.row([[Kit.B8, "Хааны түвшин", 15, Kit.CRM], [Kit.B9, str(u.a), 17, Color("c9b890")], [Kit.B9, "➜ %d" % u.b, 18, Color("ffd770")]], m, y + 16, 8)
	c.box(Rect2(m - 220, y + 37, 440, 32), Color("1c0f08e0"), 1.5, Color("c9972b"), 8); c.row([[Kit.B8, "Шагнал", 15, Kit.CRM], ["i_gold", 24], [Kit.B9, GS.f(u.g), 17, Color.WHITE], ["i_alt", 24], [Kit.B9, str(u.m), 17, Color.WHITE]], m, y + 53, 7)
	var t := "Нээгдлээ: " + ", ".join(PackedStringArray(N)) if N else "Дарж үргэлжлүүл"; c.tx(Kit.B8, t, m, y + 88, c.fpx(Kit.B8, t, 15, S.x - 20), Color("ffe08a") if N else Kit.CRM, 0); return 0
func done() -> void:
	var z: Rect2 = w.sbox; var y := z.position.y + 264 + 53; var L := [["i_gold", Vector2(z.get_center().x - 60, y), 6], ["i_alt", Vector2(z.get_center().x + 50, y), 7]] if EC.up else []
	EC.up = {}; w.unsheet(); w.fly(L)

func _age(c: Kit) -> float:
	var S := c.size; var m := S.x / 2; var a: Array = EC.AGES[EC.age()]; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08f4"), 2, Color("c99a4a"), 14); c.hit(Rect2(Vector2.ZERO, S), w.unsheet)
	c.fit(GS.pic("ger"), Rect2(m - 70, 10, 140, 84)); c.tx(Kit.TI, "%s ҮЕ" % a[1], m, 110, 24, Color("ffd770"), 0); c.tx(Kit.TI, a[0], m, 136, c.fpx(Kit.TI, a[0], 20, S.x - 40), Color.WHITE, 0); c.tx(Kit.B7, "Шинэ судалгаа, хүч чадал нээгдлээ!", m, 160, 14.5, Kit.CRM, 0)
	c.btn(Rect2(m - 100, S.y - 56, 200, 46), "Үргэлжлүүлэх", w.unsheet, 0, 17); return 0

func _butch(c: Kit) -> float:  # the meat shop: one tap, one animal
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08f4"), 2, Color("c99a4a"), 14); c.tx(Kit.TI, "Аль малаа нядлах вэ?", S.x / 2, 28, 21, Kit.GLD, 0); var i := 0; var W := (S.x - 32 - 28) / 5
	for k in ["honi", "yamaa", "uher", "aduu", "temee"]:
		var r := Rect2(16 + i * (W + 7), 52, W, S.y - 68); var n: int = GS.an[k]; var on: bool = n > 0; c.tile(r, 1.5, Color("c99a4a99")); if on: c.hit(r, w.act(EC.slay.bind(k)))
		var cx := r.get_center().x; c.fit("an_" + k, Rect2(r.position + Vector2(8, 8), Vector2(W - 16, 78)), Color.WHITE if on else Color(0.45, 0.45, 0.45)); c.tx(Kit.TI, "Морь" if k == "aduu" else GS.D.an[k].n, cx, r.position.y + 102, 16, Kit.GLD, 0); c.tx(Kit.B9, str(n), cx, r.position.y + 124, 18, Color.WHITE, 0)
		c.row([["i_meat", 22], [Kit.B9, "+%d" % EC.meat_of(k), 16, Kit.GRN]], cx, r.position.y + 152, 4); i += 1
	return 0

const ORD := ["gold", "meat", "milk", "wool", "grain", "wood", "stone"]
func _off(c: Kit) -> float:
	var S := c.size; var O: Dictionary = EC.off if EC.off else {s = 0.0, g = {}}; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08f4"), 2, Color("c99a4a"), 14)
	c.im("u_off", Rect2(6, 6, 262, S.y - 12)); c.box(Rect2(6, S.y - 60, 262, 54), Color("0a0503b0")); c.tx(Kit.TI, "Нүүдлийн шагнал", 137, S.y - 33, 25, Color("ffdf9a"), 0); var x := 284.0; var W := S.x - x - 16; var mx := EC.full_s(); var s: float = O.s
	c.tx(Kit.B8, "Чамайг байхгүй байхад", x, 24, 14.5, Kit.CRM); c.tx(Kit.B9, "%d цаг" % (s / 3600) + (" %d мин" % (int(s) % 3600 / 60) if int(s) % 3600 >= 60 else ""), x + W, 24, 18, Color.WHITE, 1)
	c.bar(Rect2(x, 42, W, 11), s / mx); c.tx(Kit.B7, "Дээд тал нь %d цаг. Байхгүй үед орлого 30%%" % (mx / 3600), x, 68, 13, Kit.SM)
	var K: Array = O.g.keys().filter(func(k): return O.g[k] >= 1); K.sort_custom(func(a, b): return posmod(ORD.find(a), 99) < posmod(ORD.find(b), 99)); K = K.slice(0, 8); var n := 4; var cw := (W - 7 * (n - 1)) / n; var ch := 76.0
	for i in K.size():
		var r := Rect2(x + (i % n) * (cw + 7), 84 + (i / n) * (ch + 7), cw, ch); c.tile(r, 1.5, Color("c99a4a99")); c.fit("i_" + K[i], Rect2(r.position + Vector2(8, 6), Vector2(cw - 16, 40))); c.tx(Kit.B9, GS.N(O.g[K[i]]), r.get_center().x, r.end.y - 16, 15, Color.WHITE, 0)
	c.btn(Rect2(x, S.y - 70, W, 56), "Бүгдийг авах", func(): EC.off_take(); w.unsheet(), 0, 20); return 0
