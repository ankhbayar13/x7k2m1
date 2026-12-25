class_name Pane
extends Control
# A clipped area; its Kit is drawn once and slides up and down (or sideways) under the finger.
var k := Kit.new(); var off := 0.0; var v := 0.0; var side := false; var held := false
func _init() -> void: clip_contents = true; mouse_filter = MOUSE_FILTER_IGNORE; add_child(k)
func put(r: Rect2, dens: float, paint: Callable, sideways := false) -> void:
	if k.get_child_count() and str(k.paint) != str(paint): for n in k.get_children(): n.visible = false
	position = r.position; size = r.size; side = sideways; k.dens = dens; k.paint = paint; k.size = r.size; k.queue_redraw()
func room() -> float: return maxf(0, k.h - (size.x if side else size.y))
func move(d: float) -> void:  # finger moved by d
	var n := off - d; if n < 0 or n > room(): d *= 0.4
	off -= d; place()
func step(dt: float) -> void:
	if held: return
	var lim := clampf(off, 0, room())
	if off - lim > 2000 and k.h > 0: off = lim; place()  # opened at its end (chat)
	if absf(off - lim) > 0.3: off = lerpf(off, lim, 1.0 - exp(-14.0 * dt)); v = 0.0; place()
	elif off != lim: off = lim; place()
	elif absf(v) > 8: off = clampf(off - v * dt, 0, room()); v *= exp(-3.2 * dt); place()
func place() -> void: var q := -roundf(off * k.dens) / k.dens; k.position = Vector2(q, 0) if side else Vector2(0, q)
