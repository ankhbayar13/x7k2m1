# Түр зогсоох цэс ба «Тохиргоо» цонх (дуу, график, товчнууд, мэдрэг байдал, гар, бусад). D = demo.gd
# Нээлттэй үед тоглоом зогсоно (demo.gd _process, _input, _draw_ui эхэнд). Товч нь demo.gd buttons() "pause"
# Шинэ тохиргоо: save.gd FIRST-д анхны утга, энд TABS-д нэг мөр, шууд хэрэгжүүлэх зүйл байвал _apply()
extends Node
const YELLOW := Color(1.0, 0.85, 0.47); const INK := Color(1, 0.97, 0.9)
const W := 372.0; const H := 270.0           # үндсэн самбар
const WS := 590.0; const HS := 356.0         # тохиргоо
const X := 150.0                             # тохиргооны баруун хэсгийн эхлэл
# [төрөл, түлхүүр, нэр, ...]: s гулсуур [бага, их, алхам, хувь эсэх], p сонголт [нэрс, утгууд], f асаах, b товч, k гарын товчлуур
const TABS := [
	["Дуу", [["s", "music", "Хөгжим", 0.0, 1.0, 0.05, "%d%%", 100.0], ["s", "sfx", "Дуу чимээ", 0.0, 1.0, 0.05, "%d%%", 100.0], ["t", "Дуу, хөгжим: ElevenLabs (Eleven Music)"]]],
	["График", [["p", "gfx", "Зургийн чанар", ["Бага", "Дунд", "Өндөр"], [0.0, 1.0, 2.0]], ["f", "fps", "Хурд (FPS) харуулах"], ["t", "Бага: хуучин утсанд. Өвс, холын мод цөөн, зураг арай бүдэг."], ["t", "Дунд: ихэнх утсанд. Өндөр: бүгд дүүрэн, хүчтэй утас, компьютерт."]]],
	["Товчнууд", [["s", "bt_size", "Хэмжээ", 0.75, 1.35, 0.05, "%d%%", 100.0], ["s", "bt_alpha", "Тод байдал", 0.3, 1.0, 0.05, "%d%%", 100.0], ["f", "left", "Зүүн гараар тоглох"], ["b", "edit", "Байрлал", "Товчийг зөөх"], ["b", "spots", "Зөөснийг буцаах", "Анхны байрлал"]]],
	["Мэдрэг байдал", [["s", "move", "Явах дугуй", 0.5, 1.6, 0.1, "%d%%", 100.0], ["s", "turn", "Камерын хурд", 0.5, 2.0, 0.1, "%d%%", 100.0], ["s", "tilt", "Камерын өнцөг", 15.0, 80.0, 1.0, "%d°", 1.0], ["s", "dist", "Камерын зай", 3.0, 10.0, 0.1, "%.1f", 1.0], ["f", "tools", "Камерыг тоглож байхдаа тохируулах"]]],
	["Гар, хулгана", [["k"]]],
	["Бусад", [["f", "shake", "Цохилтод дэлгэц чичрэх"], ["p", "txt", "Бичвэрийн хэмжээ", ["Энгийн", "Том", "Маш том"], [1.0, 1.15, 1.3]], ["b", "reset", "Бүх тохиргоо", "Анхных нь болгох"]]]]
const KEYROWS := [["up", "down", "left", "right", "hit", "jump"], ["dodge", "duck", "use", "sling", "borts", "bag", "wind"]]
var D: Node
var on := false
var page := "main"; var tab := 1
var o := {}                          # бүх тохиргоо: save.gd FIRST
var held := ""; var finger := -1; var down := ""; var t := 0.0; var sure := 0.0; var wait := ""   # wait: шинэ товчлуур хүлээж буй үйлдэл
var box := StyleBoxFlat.new()

func off_limits() -> bool: return D.fight or D.trans >= 0.0 or D.over > 0.0 or scene()   # хадгалж болохгүй үе
func scene() -> bool:   # яриа, үзэгдэл, оньсого: дэлгэцийг өөр хэсэг эзэлсэн. on туг бүхий шинэ хэсэг өөрөө тооцогдоно
	for n in D.get_children(): if n != self and n != D.save and n != D.sling and n.get("on") is bool and n.on: return true
	return D.munkh.talking()
func open() -> void: on = true; page = "main"; t = 0.0; held = ""; finger = -1; down = ""; wait = ""; D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.duu.play("panel"); D.save.now(); D.ui.queue_redraw()
func close() -> void: on = false; D.pad.edit = false; D.save.save_settings(o); D.duu.play("panel", 0.8, 0.85); D.quest.refresh(); D.ui.queue_redraw()
func act(d: float) -> void: t += d; sure = maxf(0.0, sure - d); if int(t * 2.0) != int((t - d) * 2.0): D.ui.queue_redraw()
func go(p: String) -> void: page = p; t = 0.0; wait = ""; sure = 0.0; D.duu.play("tick"); D.ui.queue_redraw()

# ---- байрлал, нэгжээр (u)
func dim() -> Vector2: return Vector2(W, H) if page == "main" else Vector2(WS, HS)
func un() -> float: return minf(D.u(), minf(D.size.x / (dim().x + 24.0), D.size.y / (dim().y + 16.0)))
func area(r: Rect2) -> Rect2: return Rect2(D.size / 2 + (r.position - dim() / 2) * un(), r.size * un())
func rows() -> Array: return TABS[tab][1]
func y_of(i: int) -> float: return 82.0 + 49.0 * i
func track(i: int) -> Rect2: return Rect2(X + 172, y_of(i) - 4, WS - X - 172 - 84, 8)
func boxes() -> Dictionary:   # дарж болох бүх зүйл: нэр -> хайрцаг
	if page == "main": return {"go": Rect2(26, 50, W - 52, 50), "set": Rect2(26, 112, W - 52, 48), "title": Rect2(26, 172, W - 52, 48)}
	var B := {"back": Rect2(WS - 52, 10, 40, 36)}
	for i in TABS.size(): B["tab%d" % i] = Rect2(12, 56 + i * 48, X - 28, 42)
	for i in rows().size():
		var q: Array = rows()[i]; var y := y_of(i)
		match q[0]:
			"s": B["s%d" % i] = track(i).grow_individual(20, 18, 24, 18)
			"f": B["f%d" % i] = Rect2(X + 4, y - 20, WS - X - 20, 40)
			"b": B["b%d" % i] = Rect2(WS - 204, y - 19, 184, 38)
			"p": for j in q[3].size(): var w: float = (WS - X - 172 - 20) / q[3].size(); B["p%d_%d" % [i, j]] = Rect2(X + 172 + w * j, y - 19, w - 6, 38)
			"k":
				for c in 2: for r in KEYROWS[c].size(): B["k" + KEYROWS[c][r]] = Rect2(X + 4 + c * 212, 60 + r * 35, 204, 31)
	return B
func hit(p: Vector2) -> String:
	var B := boxes(); for n in B: if area(B[n]).has_point(p): return n
	return "" if area(Rect2(Vector2.ZERO, dim())).has_point(p) else "out"
func slide(p: Vector2) -> void: var i := int(held.substr(1)); var q: Array = rows()[i]; var r := area(track(i)); o[q[1]] = snappedf(lerpf(q[3], q[4], clampf((p.x - r.position.x) / r.size.x, 0.0, 1.0)), q[5]); _apply(q[1]); D.ui.queue_redraw()
func input(ev: InputEvent) -> void:
	if D.pad.edit:
		if ev is InputEventScreenTouch and (finger < 0 or ev.index == finger):
			finger = ev.index if ev.pressed else -1; if D.pad.touch_edit(D.to_l(ev.position), ev.pressed, false): D.pad.edit = false; finger = -1; D.duu.play("tick"); D.ui.queue_redraw()
		elif ev is InputEventScreenDrag and ev.index == finger: D.pad.touch_edit(D.to_l(ev.position), true, true)
		elif ev is InputEventKey and ev.pressed and ev.keycode in [KEY_ESCAPE, KEY_ENTER]: D.pad.edit = false; D.ui.queue_redraw()
		return
	if ev is InputEventScreenTouch:
		var p: Vector2 = D.to_l(ev.position)
		if ev.pressed and finger < 0:
			finger = ev.index; down = hit(p); if down.begins_with("s") and down != "set": held = down; slide(p)
			D.ui.queue_redraw()
		elif not ev.pressed and ev.index == finger:
			finger = -1; if held != "": held = ""; D.duu.play("tick"); D.save.save_settings(o)
			elif down == hit(p): press(down)
			down = ""; D.ui.queue_redraw()
	elif ev is InputEventScreenDrag and ev.index == finger and held != "": slide(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if wait != "": _bind(ev)
		elif ev.keycode == KEY_ESCAPE or D.pad.act_of(ev) == "pause":
			if page == "main": close()
			else: go("main")
func press(n: String) -> void:
	match n:
		"": return
		"go": if t > 0.25: close(); return
		"out":
			if t < 0.25: return
			if page == "main": close()
			else: go("main")
			return
		"set": go("set"); return
		"back": D.save.save_settings(o); go("main"); return
		"title": D.duu.play("tick"); close(); if D.save.js: D.save.js.title(); return
	D.duu.play("tick")
	if n.begins_with("tab"): tab = int(n.substr(3)); wait = ""; sure = 0.0
	elif n[0] == "k": wait = n.substr(1) if wait != n.substr(1) else ""
	elif n[0] == "f": var k: String = rows()[int(n.substr(1))][1]; o[k] = not o[k]; _apply(k)
	elif n[0] == "p": var a := n.substr(1).split("_"); var q: Array = rows()[int(a[0])]; o[q[1]] = q[4][int(a[1])]; _apply(q[1])
	elif n[0] == "b":
		match rows()[int(n.substr(1))][1]:
			"edit": D.pad.edit = true; D.pad.held = ""
			"spots": o.bt_at = {}; _apply("bt_at")
			"reset":
				if sure <= 0.0: sure = 4.0
				else: sure = 0.0; o = D.save.FIRST.duplicate(true); D.options(o)
	D.save.save_settings(o); D.ui.queue_redraw()
func _bind(ev: InputEventKey) -> void:   # шинэ товчлуур. Өөр үйлдэл эзэлсэн бол хоорондоо солигдоно
	var c := int(ev.physical_keycode) if ev.physical_keycode != 0 else int(ev.keycode); var a := wait; wait = ""
	if c != KEY_ESCAPE and c != 0:
		for b in D.pad.KEYS: if b != a and D.pad.code(b) == c: o.keys[b] = D.pad.code(a)
		o.keys[a] = c; D.save.save_settings(o)
	D.duu.play("tick"); D.ui.queue_redraw()
func _apply(k: String) -> void:   # шууд харагдана, сонсогдоно
	match k:
		"music", "sfx": D.duu.levels(o)
		"gfx": D.gfx.set_level()
		"tilt", "dist": D.knob[k] = o[k]
	D.quest.refresh()

# ---- зурах
func _box(ui: Control, r: Rect2, c: Color, e: Color, w := 2.0, rad := 12.0) -> void: box.bg_color = c; box.border_color = e; box.set_border_width_all(maxi(1, roundi(w * un()))); box.set_corner_radius_all(roundi(rad * un())); box.anti_aliasing = true; ui.draw_style_box(box, area(r))
func _t(s: String, p: Vector2, z: float, c := INK) -> void: D._text(s, area(Rect2(p, Vector2.ZERO)).position, z * un() / D.u(), c)
func _left(s: String, p: Vector2, z: float, c := INK) -> void: _t(s, p + Vector2(D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * un())).x / un() / 2, 0), z, c)
func _btn(ui: Control, n: String, r: Rect2, s: String, c: Color, z := 18.0) -> void: _box(ui, r, c.lightened(0.2) if down == n else c, YELLOW, 2.0, 14); _t(s, r.get_center(), z)
func draw(ui: Control) -> void:
	ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0.03, 0.02, 0.05, 0.62)); _box(ui, Rect2(Vector2.ZERO, dim()), Color(0.11, 0.10, 0.13, 0.97), YELLOW, 2.5, 18); var B := boxes()
	if page == "main":
		_t("Түр зогслоо", Vector2(W / 2, 26), 20, YELLOW)
		_btn(ui, "go", B.go, "Үргэлжлүүлэх", Color(0.62, 0.14, 0.12)); _btn(ui, "set", B.set, "Тохиргоо", Color(0.36, 0.27, 0.12)); _btn(ui, "title", B.title, "Нэрийн дэлгэц", Color(0.13, 0.24, 0.44))
		var w: String = D.save.where(); _t({"cloud": "Явц чинь хадгалагдсан", "local": "Явц зөвхөн энэ хөтөчид түр хадгалагдана"}.get(w, "Энэ хөтөч явц хадгалахгүй байна"), Vector2(W / 2, 246), 13, Color(0.70, 0.92, 0.60) if w == "cloud" else Color(1, 0.72, 0.42)); return
	_t("Тохиргоо", Vector2(WS / 2, 28), 20, YELLOW); _box(ui, B.back, Color(0.70, 0.20, 0.15) if down != "back" else Color(0.85, 0.35, 0.25), YELLOW, 1.8, 12); var c := area(B.back).get_center(); var e := 7.0 * un(); for s in [-1, 1]: ui.draw_line(c + Vector2(-e, -e * s), c + Vector2(e, e * s), INK, 3.5 * un(), true)
	for i in TABS.size(): var n := "tab%d" % i; _box(ui, B[n], Color(0.62, 0.14, 0.12) if i == tab else (Color(0.26, 0.25, 0.30) if down == n else Color(0.17, 0.17, 0.21)), YELLOW if i == tab else Color(0.45, 0.44, 0.48), 1.6, 12); _t(TABS[i][0], B[n].get_center(), 14)
	for i in rows().size():
		var q: Array = rows()[i]; var y := y_of(i)
		if q[0] == "k": _keys(ui, B); continue
		if q[0] == "t": _left(q[1], Vector2(X + 8, y), 12, Color(0.80, 0.78, 0.74)); continue
		_left(q[2], Vector2(X + 8, y), 15)
		match q[0]:
			"s":
				var a := area(track(i)); var x: float = a.position.x + a.size.x * (float(o[q[1]]) - q[3]) / (q[4] - q[3]); var m := a.get_center().y; var k := un()
				ui.draw_line(Vector2(a.position.x, m), Vector2(a.end.x, m), Color(0.32, 0.31, 0.36), 8 * k); ui.draw_line(Vector2(a.position.x, m), Vector2(x, m), YELLOW, 6 * k); ui.draw_circle(Vector2(x, m), 13 * k, INK); ui.draw_arc(Vector2(x, m), 13 * k, 0, TAU, 32, Color(0.35, 0.20, 0.08), 2.5 * k, true)
				var v: float = float(o[q[1]]) * q[7]; _t(q[6] % (roundi(v) if q[6].begins_with("%d") else v), Vector2(WS - 40, y), 14, YELLOW)
			"f": var r: Rect2 = B["f%d" % i]; var s := Rect2(r.end.x - 60, y - 13, 52, 26); var v: bool = o[q[1]]; _box(ui, s, Color(0.30, 0.55, 0.26) if v else Color(0.30, 0.30, 0.34), Color(0.75, 0.73, 0.68), 1.5, 13); ui.draw_circle(area(Rect2(s.position + Vector2(39 if v else 13, 13), Vector2.ZERO)).position, 9.5 * un(), INK)
			"b": var n := "b%d" % i; _btn(ui, n, B[n], q[3] if q[1] != "reset" or sure <= 0.0 else "Дахин дарж батал", Color(0.13, 0.24, 0.44) if q[1] != "reset" else Color(0.45, 0.13, 0.11), 14)
			"p":
				for j in q[3].size(): var n := "p%d_%d" % [i, j]; var v: bool = absf(o[q[1]] - q[4][j]) < 0.01; _box(ui, B[n], Color(0.62, 0.42, 0.10) if v else (Color(0.26, 0.25, 0.30) if down == n else Color(0.17, 0.17, 0.21)), YELLOW if v else Color(0.45, 0.44, 0.48), 2.0 if v else 1.4, 12); _t(q[3][j], B[n].get_center(), 14)
func _keys(ui: Control, B: Dictionary) -> void:
	for col in KEYROWS:
		for a in col:
			var n: String = "k" + a; var r: Rect2 = B[n]; var v: bool = wait == a; _box(ui, r, Color(0.40, 0.28, 0.08) if v else Color(0.17, 0.17, 0.21), YELLOW if v else Color(0.40, 0.39, 0.43), 1.5, 10); _left(D.pad.WHAT[a], r.position + Vector2(10, r.size.y / 2), 13)
			if v: _t("Дар...", Vector2(r.end.x - 34, r.get_center().y), 13, YELLOW)
			else: var s: String = D.pad.name_of(D.pad.code(a)) if a != "hit" or o.keys.has("hit") else "Хулгана, J"; var w: float = maxf(26, D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(12 * un())).x / un() + 14); _box(ui, Rect2(r.end.x - w - 8, r.position.y + 7, w, r.size.y - 14), Color(0.95, 0.92, 0.84), Color(0.28, 0.20, 0.14), 1.2, 5); var f := int(12 * un()); var q := area(Rect2(r.end.x - w - 1, r.get_center().y, 0, 0)).position; ui.draw_string(D.font, q + Vector2(0, f * 0.35), s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, Color(0.16, 0.10, 0.07))
	_left("Үйлдэл дээр дараад шинэ товчлуураа дар. Esc цэсийг нээнэ.", Vector2(X + 8, HS - 28), 12, Color(0.80, 0.78, 0.74))
func draw_button(ui: Control, p: Vector2) -> void: var k: float = D.u(); for s in [-1, 1]: var r := Rect2(p + Vector2(4.6 * s - 2.3, -8.6) * k, Vector2(4.6, 17.2) * k); ui.draw_rect(r.grow(1.6 * k), Color(D.bi.DARK, .45)); ui.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([Color(1, .95, .78), Color(1, .95, .78), Color(.98, .80, .44), Color(.98, .80, .44)]))   # хоёр алтан зураас
