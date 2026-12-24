extends Page
# «Дайн»: the wars, one picture each. Raids and the hero wars are in w_camp.gd and arena files, the map in m_host.gd.
const L := [["cm", "Түүхэн аян"], ["tr", "Аймгийн дайн"], ["wm", "Дэлхийн дайн"], ["ar", "3v3 арена"], ["cl", "Клан дайн"], ["se", "Усан флот"]]
func has(k: String) -> bool: return k == "dain" or k == "wtest"
func title(k: String) -> String: return "Дайн" if k == "dain" else "Дэлхийн дайн"
func bg(_k: String) -> String: return "field"
func enter(_k: String) -> void: WG.open()
func header(c: Kit, _k: String, r: Rect2) -> void:
	if WG.here(): var t := GS.f(WG.power()); var w := c.tw(Kit.B9, t, 19); c.ich("b_att", r.end.x - w - 36, r.get_center().y, 26); c.tx(Kit.B9, t, r.end.x - 4, r.get_center().y, 19, Kit.GLD, 1)
func layout(k: String, r: Rect2) -> Array: return [[r, _grid if k == "dain" else _test]]
func _sub(k: String) -> String: return WG.sub(k)
func _grid(c: Kit) -> float:
	var S := c.size; var W := (S.x - 16) / 3; var H := (S.y - 8) / 2
	if not WG.here(): c.tx(Kit.B7, "Зураг ачаалж байна", S.x / 2, S.y / 2, 16, Kit.CRM, 0); w.get_tree().create_timer(0.5).timeout.connect(c.queue_redraw); return 0
	for i in 6:
		var k: String = L[i][0]; var r := Rect2((i % 3) * (W + 8), (i / 3) * (H + 8), W, H); var lock := WG.locked(k); var dn := c.hit(r, _go.bind(k)); var q := r.grow(-5)
		var D := c.dim("w_" + k); var h := q.size.x * D.y / D.x; var a := Assets.at("w_" + k); var t := c.pick(a[0])
		if t: var vis := minf(1.0, q.size.y / h); c.tex(t, q, Color(0.42, 0.4, 0.4) if lock else Color(1.12, 1.12, 1.12) if dn else Color.WHITE, Rect2(0, D.y * (1 - vis) * 0.35, D.x, D.y * vis))
		c.flat(Rect2(q.position.x, q.end.y - 52, q.size.x, 52), Color(0.05, 0.02, 0.01, 0.62)); c.nine("h_frm", r, 50.4, 17, false)
		c.tx(Kit.TI, L[i][1], q.position.x + 14, q.end.y - 36, 21, Kit.GLD); c.tx(Kit.B7, _sub(k), q.position.x + 14, q.end.y - 15, c.fpx(Kit.B7, _sub(k), 12.5, q.size.x - 26), Kit.WH)
	return 0
func _go(k: String) -> void:
	if WG.locked(k): w.say(WG.sub(k)); return
	match k:
		"wm": WG.map(w.main)
		"cm": w.open("camp", w.key)
		"tr": w.open("tribe", w.key)
		"ar": w.open("arena", w.key)
		"cl": w.open("clanwar", w.key)
		"se": w.open("fleet", w.key)
func _test(c: Kit) -> float:
	var S := c.size
	for i in 2:
		var r := Rect2(S.x / 2 - 250 + i * 256, S.y / 2 - 90, 244, 160); c.panel(r); c.tx(Kit.TI, ["Хээрийн тулаан", "Цайз бүслэлт"][i], r.get_center().x, r.position.y + 50, 22, Kit.GLD, 0); c.btn(Rect2(r.get_center().x - 75, r.end.y - 72, 150, 44), "Дайрах", _fight.bind(i))
	return 0
func _fight(i: int) -> void: WG.fight(w.main, [{n = "Мэргид", p = 9000, ty = "cav", kt = "camp", bi = 1}, {n = "Татар", p = 11000, ty = "heavy", kt = "kingdom", bi = 2}][i], func(_r): w.open("dain"))
