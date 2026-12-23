extends Node2D
# Choosing the place of a new or moved building: the building follows the finger, green = free, red = taken.
var main; var w; var bar := Kit.new(); var k := ""; var moving := false; var p := Vector2.ZERO; var parts := []; var ok := false
var ti := -1; var grab = null
func _ready() -> void:
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; bar.paint = _bar; bar.visible = false; main.layer.add_child(bar); visible = false
func on() -> bool: return k != ""
func begin(q: String, mv: bool) -> void:
	k = q; moving = mv;
	parts = w.parts_of(q); var a = null; var u: float = w.SC * w.Z
	if mv: p = Vector2(w.B[q].r.x, w.B[q].r.y); w.set_cam(p + Vector2(parts[0], parts[1]) / 2 - Vector2(w.W, w.H - 60) / 2 / w.Z)
	else:
		if w.Z < 0.8: w.set_zoom(1.0, w.css / 2)
		a = w.auto_spot(q, Rect2(w.cam + Vector2(20, 50) / (w.SC * w.Z), (w.css - Vector2(40, 170)).max(Vector2(60, 60)) / (w.SC * w.Z)))
		p = a if a != null else ((w.cam + Vector2(w.W, w.H) / w.Z / 2) / 2).round() * 2
		var s: Vector2 = (p + Vector2(parts[0], parts[1]) / 2 - w.cam) * u
		if not Rect2(20, 50, maxf(60, w.css.x - 40), maxf(60, w.css.y - 170)).has_point(s): w.set_cam(p + Vector2(parts[0], parts[1]) / 2 - Vector2(w.W, w.H) / w.Z / 2)
	visible = true; bar.visible = true; main.hud.visible = false; relay(); look()
func relay() -> void:
	bar.scale = main.hud.scale; bar.dens = main.hud.dens; bar.size = Vector2(452, 92); var S: Vector2 = main.hud.size
	bar.position = Vector2((S.x - 452) / 2, S.y - 92 - main.hud.sb) * bar.scale.x; bar.queue_redraw()
func look() -> void:
	var was := ok; ok = w.free_spot(k, p); queue_redraw()
	if was != ok or true: bar.queue_redraw()
func end() -> void: k = ""; visible = false; bar.visible = false; main.hud.visible = not main.nohud
func done() -> void:
	if not ok: return
	var q := k; end()
	if not moving:
		var no := GX.black(q); if no: GS.say(no); return
		GX.put(q)
	w.put_b(q, p)
	if moving: GS.say("Зөөлөө")
func _draw() -> void:
	if k == "": return
	for d in parts[2]: draw_texture_rect_region(d[0], Rect2(d[3].position + p, d[3].size), d[2], Color(1, 1, 1, 0.75 * d[1]))
	var r := Rect2(p, Vector2(parts[0], parts[1] + (w.B[k].r.h - w.B[k].r.sh if w.B.has(k) else 0.0)))
	draw_rect(r, Color(60 / 255.0, 220 / 255.0, 60 / 255.0, 0.3) if ok else Color(230 / 255.0, 50 / 255.0, 50 / 255.0, 0.4)); draw_rect(r, Color("9bf07a") if ok else Color("ff8a6a"), false, 0.6)
func _bar(c: Kit) -> float:
	if k == "": return 0
	c.panel(Rect2(0, 0, 452, 92), 18); var t: String = GS.D.bld[k].n; c.tx(Kit.TI, t, 20, 28, c.fpx(Kit.TI, t, 19, 178), Kit.GLD); c.tx(Kit.B8, "Эндээ тавьж болно" if ok else "Энд болохгүй", 20, 52, 14.5, Kit.GRN if ok else Kit.RED); c.tx(Kit.B7, "Чирээд зөөнө", 20, 71, 12.5, Kit.SM)
	c.btn(Rect2(206, 16, 104, 60), "Болих", end, 1, 17); c.btn(Rect2(316, 16, 120, 60), "Тавих", done, 0, 20, "", not ok); return 0
# touches, in css px of the whole screen
func press(q: Vector2) -> bool:
	ti = -1; grab = null; var b := (q - bar.position) / bar.scale.x
	if Rect2(Vector2.ZERO, bar.size).has_point(b): ti = bar.at(b); bar.down = ti; bar.queue_redraw(); return true
	var v: Vector2 = w.cam + q / (w.SC * w.Z)
	if Rect2(p, Vector2(parts[0], parts[1])).grow(8).has_point(v): grab = v - p; return true
	return false
func drag(q: Vector2) -> void: if grab != null: to(w.cam + q / (w.SC * w.Z) - grab)
func to(v: Vector2) -> void: v = (v / 2).round() * 2; v = v.clamp(Vector2(2, 48), Vector2(w.WW - 2 - parts[0], w.WH - 8 - parts[1])); if v != p: p = v; look()
func tap(q: Vector2) -> void: to(w.cam + q / (w.SC * w.Z) - Vector2(parts[0], parts[1]) / 2)
func release(q: Vector2) -> void:
	var i := ti; ti = -1; grab = null; bar.down = -1; bar.queue_redraw()
	if i >= 0 and i < bar.hits.size() and bar.at((q - bar.position) / bar.scale.x) == i and bar.hits[i][1].is_valid(): bar.hits[i][1].call()
