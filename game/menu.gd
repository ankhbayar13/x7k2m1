# Түр зогсоох цэс: үргэлжлүүлэх, хөгжим, дуу чимээ, туршилтын хэрэгсэл (камерын тохируулга, FPS), нэрийн дэлгэц. D = demo.gd
# Нээлттэй үед тоглоом зогсоно (demo.gd _process, _input, _draw_ui эхэнд). Товч нь demo.gd buttons() "pause"
extends Node
const YELLOW := Color(1.0, 0.85, 0.47)
const W := 372.0; const H := 330.0
var D: Node
var on := false
var o := {}                          # music, sfx 0..1; tools: камерын хоёр тохируулга, FPS дэлгэцэнд харагдах эсэх; tilt, dist
var held := ""; var finger := -1; var down := ""; var t := 0.0
var box := StyleBoxFlat.new()

func off_limits() -> bool: return D.fight or D.trans >= 0.0 or D.over > 0.0 or scene()   # хадгалж болохгүй үе
func scene() -> bool:   # яриа, үзэгдэл, оньсого: дэлгэцийг өөр хэсэг эзэлсэн. on туг бүхий шинэ хэсэг өөрөө тооцогдоно
	for n in D.get_children(): if n != self and n != D.save and n != D.sling and n.get("on") is bool and n.on: return true
	return D.munkh.talking()
func open() -> void: on = true; t = 0.0; held = ""; finger = -1; down = ""; D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.duu.play("panel"); D.save.now(); D.ui.queue_redraw()
func close() -> void: on = false; D.save.save_settings(o); D.duu.play("panel", 0.8, 0.85); D.ui.queue_redraw()
func act(d: float) -> void: t += d; if int(t * 2.0) != int((t - d) * 2.0): D.ui.queue_redraw()

# ---- байрлал, нэгжээр (u)
func un() -> float: return minf(D.u(), D.size.x / 420.0)
func area(r: Rect2) -> Rect2: return Rect2(D.size / 2 + (r.position - Vector2(W, H) / 2) * un(), r.size * un())
func box_of(n: String) -> Rect2: return {"go": Rect2(26, 48, W - 52, 48), "music": Rect2(150, 120, W - 186, 8), "sfx": Rect2(150, 162, W - 186, 8), "tools": Rect2(26, 190, W - 52, 40), "title": Rect2(26, 240, W - 52, 44)}[n]
func hit(p: Vector2) -> String:
	for n in ["go", "tools", "title"]: if area(box_of(n)).has_point(p): return n
	for n in ["music", "sfx"]: if area(box_of(n).grow_individual(20, 17, 24, 17)).has_point(p): return n
	return "" if area(Rect2(0, 0, W, H)).has_point(p) else "out"
func slide(p: Vector2) -> void: var r := area(box_of(held)); o[held] = snappedf(clampf((p.x - r.position.x) / r.size.x, 0.0, 1.0), 0.05); D.duu.levels(o); D.ui.queue_redraw()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		var p: Vector2 = D.to_l(ev.position)
		if ev.pressed and finger < 0:
			finger = ev.index; down = hit(p); if down in ["music", "sfx"]: held = down; slide(p)
			D.ui.queue_redraw()
		elif not ev.pressed and ev.index == finger:
			finger = -1; if held != "": held = ""; D.duu.play("tick"); D.save.save_settings(o)
			elif down == hit(p): press(down)
			down = ""; D.ui.queue_redraw()
	elif ev is InputEventScreenDrag and ev.index == finger and held != "": slide(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_ESCAPE, KEY_P]: close()
func press(n: String) -> void:
	match n:
		"go", "out": if t > 0.25: close()
		"tools": o.tools = not o.tools; D.duu.play("tick"); D.save.save_settings(o)
		"title": D.duu.play("tick"); close(); if D.save.js: D.save.js.title()

# ---- зурах
func _box(ui: Control, r: Rect2, c: Color, e: Color, w := 2.0, rad := 12.0) -> void: box.bg_color = c; box.border_color = e; box.set_border_width_all(maxi(1, roundi(w * un()))); box.set_corner_radius_all(roundi(rad * un())); box.anti_aliasing = true; ui.draw_style_box(box, area(r))
func _t(s: String, p: Vector2, z: float, c := Color(1, 0.97, 0.9)) -> void: D._text(s, area(Rect2(p, Vector2.ZERO)).position, z * un() / D.u(), c)
func _left(s: String, p: Vector2, z: float, c := Color(1, 0.97, 0.9)) -> void: _t(s, p + Vector2(D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * un())).x / un() / 2, 0), z, c)
func draw(ui: Control) -> void:
	ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0.03, 0.02, 0.05, 0.62)); _box(ui, Rect2(0, 0, W, H), Color(0.11, 0.10, 0.13, 0.97), YELLOW, 2.5, 18); _t("Түр зогслоо", Vector2(W / 2, 25), 20, YELLOW)
	for b in [["go", "Үргэлжлүүлэх", Color(0.62, 0.14, 0.12)], ["title", "Нэрийн дэлгэц", Color(0.13, 0.24, 0.44)]]:
		var r := box_of(b[0]); _box(ui, r, b[2].lightened(0.2) if down == b[0] else b[2], YELLOW, 2.0, 14); _t(b[1], r.get_center(), 18)
	for b in [["music", "Хөгжим"], ["sfx", "Дуу чимээ"]]:
		var r := box_of(b[0]); var m := r.get_center().y; _left(b[1], Vector2(30, m), 16); var a := area(r); var x: float = a.position.x + a.size.x * o[b[0]]; var y := a.get_center().y; var k := un()
		ui.draw_line(Vector2(a.position.x, y), Vector2(a.end.x, y), Color(0.32, 0.31, 0.36), 8 * k); ui.draw_line(Vector2(a.position.x, y), Vector2(x, y), YELLOW, 6 * k); ui.draw_circle(Vector2(x, y), 13 * k, Color(1, 0.97, 0.9)); ui.draw_arc(Vector2(x, y), 13 * k, 0, TAU, 32, Color(0.35, 0.20, 0.08), 2.5 * k, true)
	var r := box_of("tools"); _box(ui, r, Color(0.17, 0.18, 0.22), Color(0.45, 0.44, 0.48), 1.5, 12); _left("Камерын тохируулга, FPS", Vector2(40, r.get_center().y), 14.5); var s := Rect2(r.end.x - 62, r.get_center().y - 12, 48, 24); _box(ui, s, Color(0.30, 0.55, 0.26) if o.tools else Color(0.30, 0.30, 0.34), Color(0.75, 0.73, 0.68), 1.5, 12); ui.draw_circle(area(Rect2(s.position + Vector2(36 if o.tools else 12, 12), Vector2.ZERO)).position, 9 * un(), Color(1, 0.97, 0.9))
	var w: String = D.save.where(); _t({"cloud": "Явц чинь хадгалагдсан", "local": "Явц зөвхөн энэ хөтөчид түр хадгалагдана"}.get(w, "Энэ хөтөч явц хадгалахгүй байна"), Vector2(W / 2, 306), 13, Color(0.70, 0.92, 0.60) if w == "cloud" else Color(1, 0.72, 0.42))
func draw_button(ui: Control, p: Vector2) -> void: var k: float = D.u(); for s in [-1, 1]: ui.draw_line(p + Vector2(5.5 * s, -8) * k, p + Vector2(5.5 * s, 8) * k, Color(1, 0.97, 0.9), 5 * k)
