extends Node
# Lives while a hero window is open and moves what moves in it (the hero's breath, the calling scene).
var w; var t := 0.0
func _process(dt: float) -> void:
	if w.page == null or not w.page.has_method("hero_tick"): w.remove_meta("hw"); queue_free(); return
	t += dt; w.page.hero_tick(t, dt)
static func on(win) -> void:
	HS.open()
	if not win.has_meta("hw"): var n = load("res://hwatch.gd").new(); n.w = win; win.set_meta("hw", n); win.add_child(n)
