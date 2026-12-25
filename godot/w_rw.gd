extends HPage
# "You got this": the reward window, in the game's own golden frame.
var ti := ""; var su := ""; var L := []
func has(k: String) -> bool: return k == "rw"
func show(a: String, b: String, l: Array) -> void: ti = a; su = b; L = l; w.ask("rw")
func top() -> String:  # the picture above, by the kind of prize (bal.js rvHead)
	for q in [["VIP", "u_gt_vip"], ["Хааны", "u_gt_vip"], ["Цол", "u_trophy"], ["Медал", "u_trophy"], ["Аварга", "u_trophy"], ["Ялалт", "u_ob_war"], ["дайн", "u_ob_war"], ["Түүхэн", "u_ob_war"], ["сав", "u_ob_chest2"], ["багц", "u_ob_chest2"], ["аалгавр", "u_ob_chest2"]]: if ti.contains(q[0]) or su.contains(q[0]): return q[1]
	return "u_ob_gift"
func layout(_k: String, r: Rect2) -> Array: var W := clampf(150 + mini(L.size(), 7) * 92, 420, 740); return [[Rect2(r.get_center() - Vector2(W, 348) / 2, Vector2(W, 348)), _rw]]
func _rw(c: Kit) -> float:
	var S := c.size; var m := S / 2; c.im("u_rays", Rect2(m.x - 150, 10, 300, 300), Color(1, 1, 1, 0.9)); c.im("u_rwf", Rect2(0, 46, S.x, 258)); c.fit(top(), Rect2(m.x - 48, 0, 96, 84)); c.tx(Kit.TI, ti, m.x, 104, c.fpx(Kit.TI, ti, 21, S.x - 150), Color("ffe27a"), 0)
	c.tx(Kit.B7, su if su else "Таны авсан зүйлс", m.x, 128, c.fpx(Kit.B7, su, 13.5, S.x - 150), Kit.CRM, 0); var n := L.size(); var a := L if n <= 8 else L.slice(0, ceili(n / 2.0)); var h := 92.0 if n <= 8 else 60.0
	items(c, a, Rect2(62, 141, S.x - 124, h), 7, 92, 15, n <= 8); if n > 8: items(c, L.slice(a.size()), Rect2(62, 206, S.x - 124, h), 7, 92, 15, false)
	c.hit(Rect2(Vector2.ZERO, S), func(): w.unsheet()); c.btn(Rect2(m.x - 90, 284, 180, 50), "Авлаа", func(): w.unsheet(), 0, 18); return 0
