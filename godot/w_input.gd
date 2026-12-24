extends HPage
# Writing a line of text. In a browser the phone's own box asks for it, in the app the keyboard opens under this sheet.
var ti := ""; var cb := Callable(); var ed: LineEdit
func has(k: String) -> bool: return k == "input"
func ask(s: String, old: String, mx: int, f: Callable) -> void:
	ti = s; cb = f
	if OS.has_feature("web"):
		var v = JavaScriptBridge.eval("prompt(%s,%s)" % [JSON.stringify(s), JSON.stringify(old)], true)
		if v != null: f.call(str(v).left(mx))
		return
	w.ask("input"); ed = LineEdit.new(); ed.max_length = mx; ed.text = old; ed.add_theme_font_override("font", Assets.fonts["Inter-Bold"]); ed.add_theme_font_size_override("font_size", 19); var r: Rect2 = w.spanes[0].get_rect(); ed.position = Vector2(20, 54); ed.size = Vector2(r.size.x - 40, 46); w.spanes[0].add_child(ed); ed.grab_focus(); ed.text_submitted.connect(func(_s): ok())
func ok() -> void:
	var s := ed.text if ed else ""; ed = null; w.unsheet(); cb.call(s)
func layout(_k: String, r: Rect2) -> Array: return [[Rect2(r.size.x / 2 - 230, 14, 460, 168), _in]]
func _in(c: Kit) -> float:
	var S := c.size; soft(c); x_btn(c, Rect2(Vector2.ZERO, S)); c.tx(Kit.TI, ti, 22, 29, 20, Kit.GLD); c.btn(Rect2(20, 110, S.x - 40, 46), "Болсон", ok, 0, 18); return 0
