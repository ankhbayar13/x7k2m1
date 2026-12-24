extends HPage
# "You got this": the reward window, in the game's own golden frame.
var ti := ""; var su := ""; var L := []
func has(k: String) -> bool: return k == "rw"
func show(a: String, b: String, l: Array) -> void: ti = a; su = b; L = l; w.ask("rw")
func layout(_k: String, r: Rect2) -> Array: var W := clampf(150 + L.size() * 92, 420, 700); return [[Rect2(r.get_center() - Vector2(W, 280) / 2, Vector2(W, 280)), _rw]]
func _rw(c: Kit) -> float:
	var S := c.size; var m := S / 2; c.im("u_rays", Rect2(m.x - 140, 0, 280, 280), Color(1, 1, 1, 0.9)); c.im("u_rwf", Rect2(0, 20, S.x, 240)); c.tx(Kit.TI, ti, m.x, 74, c.fpx(Kit.TI, ti, 21, S.x - 150), Color("ffe27a"), 0)
	if su: c.tx(Kit.B7, su, m.x, 97, c.fpx(Kit.B7, su, 13.5, S.x - 150), Kit.CRM, 0)
	items(c, L, Rect2(62, 110 if su else 98, S.x - 124, 92), 7, 92); c.hit(Rect2(Vector2.ZERO, S), func(): w.unsheet()); c.tx(Kit.B7, "Агуулахад орлоо", m.x, 219 if su else 212, 12, Kit.SM, 0); return 0
