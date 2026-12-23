class_name Page
extends RefCounted
var w  # the window manager (win.gd)
func has(_k: String) -> bool: return false
func title(_k: String) -> String: return ""
func bg(_k: String) -> String: return "build"
func live(_k: String) -> bool: return false
func parts() -> Array: return []  # areas that change every second when live; empty = all
func layout(_k: String, _r: Rect2) -> Array: return []
func header(_c: Kit, _k: String, _r: Rect2) -> void: pass
func go(k: String) -> Callable: return func() -> void: w.open(k, w.key)
func lvl(c: Kit, r: Rect2, L: int) -> void: var q := Rect2(r.end.x - 96, r.position.y + 4, 96, 38); c.im("h_lvb", q); c.tx(Kit.B9, "Lv %d" % L, q.get_center().x, q.get_center().y, 18, Color.WHITE, 0)
