extends Page
# «Цэс»: the windows that already open, one tap each.
const L := [["hero", "Баатар", "ha_chinggis"], ["summon", "Дуудах", "hch0"], ["barilga", "Барилга", "b:ger"], ["res", "Судалгаа", "r_c6"], ["trn:hureo", "Цэрэг", "b:hureo"], ["gear", "Дархан", "b:smith"], ["cehuud", "Цехүүд", "b:airag"], ["agh", "Агуулах", "b:horgo"], ["market", "Зах", "b:market"], ["mal", "Мал", "cp0_1"], ["wk", "Ажилчид", "b:ger2"], ["fam", "Гэр бүл", "f_n8"]]
func has(k: String) -> bool: return k == "menu"
func title(_k: String) -> String: return "Цэс"
func bg(_k: String) -> String: return "steppe"
func layout(_k: String, r: Rect2) -> Array: return [[r, _grid]]
func _grid(c: Kit) -> float:
	var S := c.size; var W := (S.x - 35) / 6; var H := (S.y - 7) / 2
	HS.open()
	for i in L.size():
		var q: Array = L[i]; var r := Rect2((i % 6) * (W + 7), (i / 6) * (H + 7), W, H); c.panel(r, 20); var dn := c.hit(r, go(q[0])); var p := Rect2(r.position + Vector2(18, 16), Vector2(W - 36, H - 62)); var s: String = q[2]
		if s[0] == "f": var d := minf(p.size.x, p.size.y); c.disc(s, Rect2(p.get_center() - Vector2(d, d) / 2, Vector2(d, d)))
		else: c.fit(GS.pic(s.substr(2)) if s[1] == ":" else s, p.grow(3) if dn else p)
		c.tx(Kit.TI, q[1], r.get_center().x, r.end.y - 30, 19, Kit.GLD, 0)
	return 0
