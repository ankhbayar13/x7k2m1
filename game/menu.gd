# Түр зогсоох цэс (жижиг цонх) ба «Тохиргоо» (бүтэн дэлгэц: хайрцаг, хүрээгүй алтан үсэг; ар тал, алтан тоос нь tohir.gd). D = demo.gd
# Нээлттэй үед тоглоом зогсоно (demo.gd _process, _input, _draw_ui эхэнд). Товч нь demo.gd buttons() "pause"
# Шинэ тохиргоо: save.gd FIRST-д анхны утга, энд TABS-д нэг мөр, INFO-д нэг өгүүлбэр тайлбар, шууд хэрэгжүүлэх зүйл байвал _apply()
extends Node
const YELLOW := Color(1.0, 0.85, 0.47); const INK := Color(1, 0.97, 0.9)
const W := 372.0; const H := 270.0           # түр зогсоох цэсний самбар
# «Тохиргоо»-ны байрлал нэгжээр (1 нэгж = iPhone-ы 1 pt орчим): хамгийн багадаа 640 өргөнд багтана
const MINW := 640.0; const SIDE := 148.0; const TOP := 66.0; const FOOT := 54.0
# [төрөл, түлхүүр, нэр, ...]: s гулсуур [бага, их, алхам, хувь эсэх], p сонголт [нэрс, утгууд], f асаах, b товч, k гарын товчлуур, t бичиг
const TABS := [
	["Дуу", [["s", "music", "Хөгжим", 0.0, 1.0, 0.05, "%d%%", 100.0], ["s", "voice", "Яриа", 0.0, 1.0, 0.05, "%d%%", 100.0], ["s", "sfx", "Чимээ", 0.0, 1.0, 0.05, "%d%%", 100.0], ["t", "Дуу, хөгжим: ElevenLabs (Eleven Music)"]]],
	["График", [["p", "gfx", "Зургийн чанар", ["Бага", "Дунд", "Өндөр"], [0.0, 1.0, 2.0]], ["p", "hz", "Хурд (FPS)", ["30", "60"], [30.0, 60.0]], ["p", "res", "Нягтрал", ["Бага", "Дунд", "Өндөр"], [0.0, 1.0, 2.0]], ["p", "shadow", "Сүүдэр", ["Бага", "Дунд", "Өндөр"], [0.0, 1.0, 2.0]], ["p", "aa", "Ирмэг зөөлрүүлэх", ["Үгүй", "Дунд", "Өндөр"], [0.0, 1.0, 2.0]], ["f", "fps", "Хурд (FPS) харуулах"]]],
	["Товчнууд", [["s", "bt_size", "Хэмжээ", 0.75, 1.35, 0.05, "%d%%", 100.0], ["s", "bt_alpha", "Тод байдал", 0.3, 1.0, 0.05, "%d%%", 100.0], ["f", "left", "Зүүн гараар тоглох"], ["b", "edit", "Байрлал", "Товчийг зөөх"], ["b", "spots", "Зөөснийг буцаах", "Анхны байрлал"]]],
	["Мэдрэг байдал", [["s", "move", "Явах дугуй", 0.5, 1.6, 0.1, "%d%%", 100.0], ["s", "turn", "Камерын хурд", 0.5, 2.0, 0.1, "%d%%", 100.0], ["s", "tilt", "Камерын өнцөг", 15.0, 80.0, 1.0, "%d°", 1.0], ["s", "dist", "Камерын зай", 3.0, 10.0, 0.1, "%.1f", 1.0], ["f", "tools", "Камерыг тоглож байхдаа тохируулах"]]],
	["Гар, хулгана", [["k"]]],
	["Бусад", [["f", "shake", "Цохилтод дэлгэц чичрэх"], ["p", "txt", "Бичвэрийн хэмжээ", ["Энгийн", "Том", "Маш том"], [1.0, 1.15, 1.3]], ["b", "reset", "Бүх тохиргоо", "Анхных нь болгох"]]]]
# «i» дарахад доод талд гарах нэг өгүүлбэр
const INFO := {
	"music": "Тулаан, аяллын үеийн хөгжмийн чанга.", "voice": "Жангар, Мөнх болон бусад дүрийн ярих дууны чанга.", "sfx": "Сэлэм, алхаа, салхи, амьтны дууны чанга.",
	"gfx": "Доорх нягтрал, сүүдэр, ирмэгийг нэг дор тааруулж, өвс, холын модыг нэмж хасна.", "hz": "60 бол хөдөлгөөн зөөлөн, 30 бол утас бага халж, цэнэг удаан барина.", "res": "Өндөр байх тусам зураг тод, харин утас илүү ачаална.",
	"shadow": "Өндөр байх тусам холын дүр, мангас ч доороо сүүдэртэй харагдана.", "aa": "Мод, дүрийн ирмэг дээрх шатласан зураасыг арилгана.", "fps": "Тоглож байхад секундэд хэдэн зураг гарч байгааг тоогоор харуулна.",
	"bt_size": "Дэлгэц дээрх тоглох товчнуудыг томруулж, жижигрүүлнэ.", "bt_alpha": "Багасгавал товчнууд бүдгэрч, цаад зураг нь илүү харагдана.", "left": "Явах дугуй баруун талд, цохих товчнууд зүүн талд гарна.", "edit": "Товч бүрийг чирж, гартаа тохирох газарт тавина.", "spots": "Зөөсөн бүх товчийг анхны газарт нь буцаана.",
	"move": "Их байх тусам дугуйг бага чирэхэд л гүйнэ.", "turn": "Их байх тусам камер Жангарыг хурдан дагаж эргэнэ.", "tilt": "Их байх тусам дээрээс, бага байх тусам нуруун талаас нь харна.", "dist": "Их байх тусам камер Жангараас хол байна.", "tools": "Камерын өнцөг, зайг тохируулах хоёр гулсуур тоглоомын дээд талд гарна.",
	"shake": "Хүчтэй цохилтод дэлгэц бага зэрэг доргино.", "txt": "Яриа, даалгаврын үсгийн хэмжээ.", "reset": "Бүх тохиргоо анхны байдалдаа орно, тоглоомын явц хэвээр үлдэнэ."}
const KEYSAY := "Үйлдэл дээр дараад шинэ товчлуураа дар. Esc цэсийг нээнэ."
const KEYROWS := [["up", "down", "left", "right", "hit", "jump"], ["dodge", "duck", "use", "sling", "borts", "bag", "wind"]]
var D: Node
var on := false
var page := "main"; var tab := 1
var o := {}                          # бүх тохиргоо: save.gd FIRST
var held := ""; var finger := -1; var down := ""; var t := 0.0; var sure := 0.0; var wait := ""   # wait: шинэ товчлуур хүлээж буй үйлдэл
var tell := ""; var over_ := -1       # tell: тайлбар нь гарсан мөрийн түлхүүр; over_: хулганы доорх мөр
var look: Node                       # tohir.gd
var box := StyleBoxFlat.new()

func _ready() -> void: look = load("res://tohir.gd").new(); look.D = D; add_child(look)
func full() -> bool: return on and page == "set" and not D.pad.edit   # бүтэн дэлгэц: цаад тоглоом зурагдахгүй

func off_limits() -> bool: return D.fight or D.trans >= 0.0 or D.over > 0.0 or scene()   # хадгалж болохгүй үе
func scene() -> bool:   # яриа, үзэгдэл, оньсого: дэлгэцийг өөр хэсэг эзэлсэн. on туг бүхий шинэ хэсэг өөрөө тооцогдоно
	for n in D.get_children(): if n != self and n != D.save and n != D.sling and n.get("on") is bool and n.on: return true
	return D.munkh.talking()
func open() -> void: on = true; page = "main"; t = 0.0; held = ""; finger = -1; down = ""; wait = ""; D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.duu.play("panel"); D.save.now(); D.ui.queue_redraw()
func close() -> void: on = false; D.pad.edit = false; look.turn(false); tell = ""; D.save.save_settings(o); D.duu.play("panel", 0.8, 0.85); D.quest.refresh(); D.ui.queue_redraw()
func act(d: float) -> void: t += d; look.turn(full()); look.step(d); sure = maxf(0.0, sure - d); if int(t * 2.0) != int((t - d) * 2.0): D.ui.queue_redraw()
func go(p: String) -> void: page = p; t = 0.0; tell = ""; over_ = -1; wait = ""; sure = 0.0; D.duu.play("tick"); D.ui.queue_redraw()

# ---- байрлал, нэгжээр (un)
func un() -> float: return minf(D.u(), minf(D.size.x / (W + 24.0), D.size.y / (H + 16.0))) if page == "main" else minf(D.u(), D.size.x / MINW)
func dim() -> Vector2: return Vector2(W, H) if page == "main" else D.size / un()
func area(r: Rect2) -> Rect2: return Rect2(D.size / 2 + (r.position - dim() / 2) * un(), r.size * un())
func rows() -> Array: return TABS[tab][1]
func edge() -> float: var d := dim(); return maxf((d.x - 790.0) / 2.0, clampf((d.x - 660.0) * .4, 16.0, 60.0))   # хажуугийн зай: урт iPhone-ы камерын ховил, дугуй буланд бичиг орохгүй
func x0() -> float: return edge() + SIDE + 14.0                                # баруун хэсэг
func x1() -> float: return dim().x - edge()
func wide_() -> float: return minf(300.0, (x1() - x0()) * .55)                 # гулсуур, сонголтын өргөн
func step_() -> float: return minf(50.0, (dim().y - TOP - FOOT) / 6.0)          # мөр хоорондын зай
func y_of(i: int) -> float: return TOP + step_() * (i + .5)
func track(i: int) -> Rect2: return Rect2(x1() - wide_() + 12, y_of(i) - 4, wide_() - 74, 8)
func opts(q: Array) -> Array:   # сонголтын [нэрс, утгууд]. Дэлгэц нь 60-аас хурдан бол гурав дахь нь нэмэгдэнэ
	return [["30", "60", "Дээд"], [30.0, 60.0, 0.0]] if q[1] == "hz" and D.gfx.fast else [q[3], q[4]]
func value(k: String) -> float: return 60.0 if k == "hz" and o.hz == 0.0 and not D.gfx.fast else float(o[k])
func cell(i: int, j: int, n: int) -> Rect2: var w := minf(wide_() / 3.0, 92.0); return Rect2(x1() - w * (n - j), y_of(i) - step_() / 2 + 1, w, step_() - 2)
func size_(s: String, z: float, room: float) -> float: var w: float = D.bi.wide(s, z * un() / D.u()) / un(); return z if w <= room else z * room / w   # багтахгүй бол жижгэрнэ
func name_w(i: int) -> float: var q: Array = rows()[i]; return minf(D.bi.wide(q[2], 17 * un() / D.u()) / un(), _left_of(i) - x0() - 34)
func _left_of(i: int) -> float: var q: Array = rows()[i]; return cell(i, 0, 2).position.x if q[0] == "f" else (cell(i, 0, opts(q)[0].size()).position.x if q[0] == "p" else x1() - wide_())
func boxes() -> Dictionary:   # дарж болох бүх зүйл: нэр -> хайрцаг
	if page == "main": return {"go": Rect2(26, 50, W - 52, 50), "set": Rect2(26, 112, W - 52, 48), "title": Rect2(26, 172, W - 52, 48)}
	var h := step_(); var B := {"back": Rect2(edge() - 8, 10, 190, 48)}
	for i in TABS.size(): B["tab%d" % i] = Rect2(edge() - 8, y_of(i) - h / 2 + 1, SIDE, h - 2)
	for i in rows().size():
		var q: Array = rows()[i]; var y := y_of(i); if q[0] in ["s", "f", "b", "p"]: B["i%d" % i] = Rect2(x0() - 4, y - h / 2 + 1, name_w(i) + 38, h - 2)
		match q[0]:
			"s": B["s%d" % i] = track(i).grow_individual(10, h / 2 - 5, 14, h / 2 - 5)
			"f": B["f%d" % i] = cell(i, 0, 2).merge(cell(i, 1, 2))
			"b": B["b%d" % i] = Rect2(x1() - 190, y - h / 2 + 1, 190, h - 2)
			"p": var n: int = opts(q)[0].size(); for j in n: B["p%d_%d" % [i, j]] = cell(i, j, n)
			"k":
				var w := (x1() - x0() - 22) / 2; var kh := (dim().y - TOP - FOOT + 8) / 7.0
				for c in 2: for r in KEYROWS[c].size(): B["k" + KEYROWS[c][r]] = Rect2(x0() + c * (w + 22), TOP + r * kh, w, kh - 1)
	return B
func hit(p: Vector2) -> String:
	var B := boxes(); for n in B: if area(B[n]).has_point(p): return n
	return "" if page != "main" or area(Rect2(Vector2.ZERO, dim())).has_point(p) else "out"
func over(p: Vector2) -> void:   # хулгана аль мөрөн дээр байна (tovch.gd route)
	if page != "set" or D.pad.edit: return
	var was := over_; over_ = -1; for i in rows().size(): if rows()[i][0] != "k" and absf((p.y - D.size.y / 2) / un() + dim().y / 2 - y_of(i)) < step_() / 2 and p.x > area(Rect2(x0() - 10, 0, 0, 0)).position.x: over_ = i
	if was != over_: D.ui.queue_redraw()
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
			finger = -1; if held != "": var q: Array = rows()[int(held.substr(1))]; held = ""; _heard(q[1]); D.save.save_settings(o)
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
	if n[0] != "i": tell = ""
	if n.begins_with("tab"): tab = int(n.substr(3)); wait = ""; sure = 0.0; over_ = -1
	elif n[0] == "i": var k: String = rows()[int(n.substr(1))][1]; tell = k if tell != k else ""
	elif n[0] == "k": wait = n.substr(1) if wait != n.substr(1) else ""
	elif n[0] == "f": var k: String = rows()[int(n.substr(1))][1]; o[k] = not o[k]; _apply(k)
	elif n[0] == "p": var a := n.substr(1).split("_"); var q: Array = rows()[int(a[0])]; o[q[1]] = opts(q)[1][int(a[1])]; _apply(q[1])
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
		"music", "sfx", "voice": D.duu.levels(o)
		"gfx": var g: Dictionary = D.gfx.now(); o.res = o.gfx; o.shadow = o.gfx; o.aa = float(g.msaa); D.gfx.set_level()
		"hz", "res", "shadow", "aa": D.gfx.set_level()
		"tilt", "dist": D.knob[k] = o[k]
	D.quest.refresh()
func own_mix() -> bool: return o.res != o.gfx or o.shadow != o.gfx or o.aa != float(D.gfx.now().msaa)   # чанарын түвшнээс өөрөөр тохируулсан
func _heard(k: String) -> void:   # гулсуурыг тавихад шинэ чангаар нь сонсгоно. Яриа зогссон үед л (ярианы дундуур биш)
	if k == "voice" and D.duu.js and not scene(): D.duu.js.talk(SAMPLE, "")
	else: D.duu.play("tick")
const SAMPLE := "b1_01"                # Жангар: «Зүгээр ээ, зүгээр...» (yaria.gd LINE)

# ---- зурах
func _box(ui: Control, r: Rect2, c: Color, e: Color, w := 2.0, rad := 12.0) -> void: box.bg_color = c; box.border_color = e; box.set_border_width_all(maxi(1, roundi(w * un()))); box.set_corner_radius_all(roundi(rad * un())); box.anti_aliasing = true; ui.draw_style_box(box, area(r))
func _t(s: String, p: Vector2, z: float, c := INK) -> void: D._text(s, area(Rect2(p, Vector2.ZERO)).position, z * un() / D.u(), c)
func _left(s: String, p: Vector2, z: float, c := INK) -> void: _t(s, p + Vector2(D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * un())).x / un() / 2, 0), z, c)
func _btn(ui: Control, n: String, r: Rect2, s: String, c: Color, z := 18.0) -> void: _box(ui, r, c.lightened(0.2) if down == n else c, YELLOW, 2.0, 14); _t(s, r.get_center(), z)
func draw(ui: Control) -> void:
	if page == "set": _draw_full(ui); return
	ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0.03, 0.02, 0.05, 0.62)); _box(ui, Rect2(Vector2.ZERO, dim()), Color(0.11, 0.10, 0.13, 0.97), YELLOW, 2.5, 18); var B := boxes()
	if true:
		_t("Түр зогслоо", Vector2(W / 2, 26), 20, YELLOW)
		_btn(ui, "go", B.go, "Үргэлжлүүлэх", Color(0.62, 0.14, 0.12)); _btn(ui, "set", B.set, "Тохиргоо", Color(0.36, 0.27, 0.12)); _btn(ui, "title", B.title, "Нэрийн дэлгэц", Color(0.13, 0.24, 0.44))
		var w: String = D.save.where(); _t({"cloud": "Явц чинь хадгалагдсан", "local": "Явц зөвхөн энэ хөтөчид түр хадгалагдана"}.get(w, "Энэ хөтөч явц хадгалахгүй байна"), Vector2(W / 2, 246), 13, Color(0.70, 0.92, 0.60) if w == "cloud" else Color(1, 0.72, 0.42)); return
func draw_button(ui: Control, p: Vector2) -> void: var k: float = D.u(); for s in [-1, 1]: var r := Rect2(p + Vector2(4.6 * s - 2.3, -8.6) * k, Vector2(4.6, 17.2) * k); ui.draw_rect(r.grow(1.6 * k), Color(D.bi.DARK, .45)); ui.draw_polygon(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), PackedColorArray([Color(1, .95, .78), Color(1, .95, .78), Color(.98, .80, .44), Color(.98, .80, .44)]))   # хоёр алтан зураас

# ---- «Тохиргоо»: бүтэн дэлгэц. Хайрцаггүй: сонгосон нь тод алтан үсэг, ард нь зөөлөн гэрэл, доор нь нимгэн зураас; бусад нь бүдэг
const PALE := Color(.93, .89, .80); const DIM := Color(.80, .74, .62, .62)
func _g(ui: Control, s: String, p: Vector2, z: float, c := Color.WHITE, side := 0) -> void: D.bi.text(ui, s, area(Rect2(p, Vector2.ZERO)).position, z * un() / D.u(), c, side)
func _mark(ui: Control, r: Rect2, al := 1.0) -> void:   # сонгосон утга
	var q := area(r); D.bi._put(ui, q.grow_individual(q.size.x * .28, 7 * un(), q.size.x * .28, 7 * un()), D.bi.GLOW, Color(.86, .46, .10, .62 * al)); D.bi.line(ui, Vector2(q.position.x + q.size.x * .14, q.get_center().y + 13 * un()), q.size.x * .72, .95 * al)
func _pick(ui: Control, n: String, r: Rect2, s: String, v: bool, al := 1.0) -> void:
	if v: _mark(ui, r, al)
	_g(ui, s, r.get_center(), size_(s, 16, r.size.x - 6), Color(1, 1, 1, .55 + .45 * al) if v else (PALE if down == n else DIM))
func _draw_full(ui: Control) -> void:
	var B := boxes(); var u_ := un(); var h := step_(); var d := dim(); look.bands = [area(Rect2(edge() - 8, y_of(tab) - h * .36, SIDE - 16, h * .72))]
	ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(.02, .015, .04, .16)); D.bi.arrow(ui, area(Rect2(edge() + 8, 34, 0, 0)).position, Vector2.LEFT, (11.0 if down != "back" else 13.0) * u_); _g(ui, "Тохиргоо", Vector2(edge() + 30, 34), 25, Color.WHITE, -1)
	var l := area(Rect2(edge() - 8, 58, d.x - edge() * 2 + 8, 0)); D.bi.line(ui, l.position, l.size.x, .55, true)
	for i in TABS.size():
		var y := y_of(i); var v := i == tab; if v: D.bi.dia(ui, area(Rect2(edge() + 2, y, 0, 0)).position, 6.0 * u_)
		_g(ui, TABS[i][0], Vector2(edge() + 16, y), size_(TABS[i][0], 19 if v else 17.5, SIDE - 28), Color.WHITE if v else (PALE if down == "tab%d" % i else Color(.86, .80, .68, .80)), -1)
	for i in rows().size():
		var q: Array = rows()[i]; var y := y_of(i); var r := Rect2(x0() - 10, y - h / 2, x1() - x0() + 16, h)
		if q[0] == "k": _keys(ui, B); continue
		if q[0] == "t": _g(ui, q[1], Vector2(x0(), y), 13.5, Color(.80, .78, .74, .8), -1); continue
		var hot: bool = i == over_ or held == "s%d" % i or down in ["i%d" % i, "f%d" % i, "b%d" % i] or tell == q[1]; var a := area(r); D.bi.band(ui, a.grow_individual(0, -2 * u_, 0, -2 * u_), Color(D.bi.NIGHT, .62) if not hot else Color(.34, .17, .05, .72)); D.bi.line(ui, Vector2(a.position.x, a.end.y), a.size.x, .22 if not hot else .6, true)
		_g(ui, q[2], Vector2(x0(), y), size_(q[2], 17, name_w(i)), INK, -1); _g(ui, "i", Vector2(x0() + name_w(i) + 17, y), 16, Color.WHITE if tell == q[1] else Color(.92, .84, .66, .78)); if tell == q[1]: D.bi.glow(ui, area(Rect2(x0() + name_w(i) + 17, y, 0, 0)).position, 13 * u_, Color(1, .70, .25, .45))
		match q[0]:
			"s":
				var w := area(track(i)); var f: float = clampf((float(o[q[1]]) - q[3]) / (q[4] - q[3]), 0.0, 1.0); var x := w.position.x + w.size.x * f; var m := w.get_center().y; ui.draw_line(Vector2(w.position.x, m), Vector2(w.end.x, m), Color(.05, .04, .07, .75), 4 * u_); ui.draw_line(Vector2(w.position.x, m), Vector2(w.end.x, m), Color(.75, .66, .48, .40), 1.4 * u_)
				ui.draw_line(Vector2(w.position.x, m), Vector2(x, m), Color(1.0, .80, .40), 2.6 * u_); var z := 15.0 if held == "s%d" % i else 11.0; D.bi.glow(ui, Vector2(x, m), z * 1.8 * u_, Color(1.0, .66, .22, .55)); D.bi.dia(ui, Vector2(x, m), z * u_)
				var v: float = float(o[q[1]]) * q[7]; _g(ui, q[6] % (roundi(v) if q[6].begins_with("%d") else v), Vector2(x1(), y), 16, Color.WHITE, 1)
			"f": for j in 2: _pick(ui, "f%d" % i, cell(i, j, 2), ["Үгүй", "Тийм"][j], bool(o[q[1]]) == (j == 1))
			"p":
				var P := opts(q); for j in P[0].size(): _pick(ui, "p%d_%d" % [i, j], cell(i, j, P[0].size()), P[0][j], absf(value(q[1]) - P[1][j]) < 0.01, .35 if q[1] == "gfx" and own_mix() else 1.0)
			"b":
				var b: Rect2 = B["b%d" % i]; var s: String = q[3] if q[1] != "reset" or sure <= 0.0 else "Дахин дарж батал"; var e := area(b); if down == "b%d" % i or q[1] == "reset" and sure > 0.0: D.bi.band(ui, e.grow_individual(0, -3 * u_, 0, -3 * u_), Color(D.bi.RED, .95))
				_g(ui, s, b.get_center(), size_(s, 17, b.size.x - 16)); D.bi.line(ui, Vector2(e.position.x + e.size.x * .10, e.get_center().y + 14 * u_), e.size.x * .80, .8)
	var say: String = INFO.get(tell, KEYSAY if tab == 4 else "")
	if tell == "shadow" and not OS.has_feature("web"): say = D.gfx.SHADE_SAY
	if say != "": var b := area(Rect2(x0() - 10, d.y - FOOT + 8, x1() - x0() + 16, 32)); D.bi.band(ui, b, Color(D.bi.DARK, .80)); _g(ui, say, Vector2(x0(), d.y - FOOT + 24), size_(say, 15.5, x1() - x0()), Color(1, .96, .86), -1)
func _keys(ui: Control, B: Dictionary) -> void:
	for col in KEYROWS:
		for a in col:
			var n: String = "k" + a; var r: Rect2 = B[n]; var v: bool = wait == a; var q := area(r); D.bi.band(ui, q.grow_individual(6 * un(), -1 * un(), 6 * un(), -1 * un()), Color(.34, .17, .05, .8) if v or down == n else Color(D.bi.NIGHT, .62)); D.bi.line(ui, Vector2(q.position.x, q.end.y), q.size.x, .22 if not v else .9, true); if v: look.bands.append(q)
			var s: String = "Дар..." if v else (D.pad.name_of(D.pad.code(a)) if a != "hit" or o.keys.has("hit") else "Хулгана, J"); _g(ui, D.pad.WHAT[a], Vector2(r.position.x + 4, r.get_center().y), size_(D.pad.WHAT[a], 15.5, r.size.x * .58), INK, -1); _g(ui, s, Vector2(r.end.x - 4, r.get_center().y), size_(s, 15.5, r.size.x * .40), Color.WHITE, 1)
