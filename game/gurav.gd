# Оньсого 4 «Ертөнцийн гурав» (docs/ZOHIOL.txt): гурван хөшөөний нүхэнд таарах зурагтай чулууг дарааллаар нь тавина. Гурвуулаа эргэхэд хавцал нээгдэнэ. D = demo.gd
# Байрлал field.gd STATUE; загвар env/nuudel.glb hosh0-2, z_*. Чулуун дээр дарахад дараагийн хоосон нүхэнд орно, тавьсан чулуун дээр дарвал буцна. Буруу нь унаж, зөв нь үлдэнэ. Гурав буруудвал Мөнх сэжүүр өгнө
extends "res://scene.gd"
const TALK := [["hush", "", {"j": "wow", "m": "wow"}, ""],
	["m", "Хүмүүсийг энүүгээр авч явсан. Яагаад хаалттай байгаа юм бэ?", {"m": "doubt", "j": "calm"}, "point"], ["j", "Мангасууд ард нь замаа хаажээ.", {"j": "calm", "m": "wow"}, ""], ["m", "Биднээс айж байна!", {"m": "happy", "j": "smile"}, "self"],
	["j", "Өсөхөд цагаан, өтлөхөд цагаан, үхэхэд цагаан… Энэ чинь оньсого юм байна.", {"j": "wow", "m": "doubt"}, "point"], ["m", "Ертөнцийн гурав! Аав галын дэргэд асуудаг байсан.", {"m": "happy", "j": "smile"}, "self"]]
const TITLE := ["Гурван цагаан", "Гурван баян", "Гурван хурдан"]
const LINES := [[["Өсөхөд", "цагаан"], ["Өтлөхөд", "цагаан"], ["Үхэхэд", "цагаан"]], [["Хөх тэнгэр", "юугаар баян?"], ["Хөрст газар", "юугаар баян?"], ["Хөлгүй далай", "юугаар баян?"]], [["Тэнгэрт", "юу хурдан?"], ["Ухаантанд", "юу хурдан?"], ["Морьтонд", "юу хурдан?"]]]
const ANSWER := [["shud", "us", "yas"], ["uul", "undes", "zagas"], ["uul", "sanaa", "davhil"]]
const HINT := [["Хүүхэд өсөхөд аманд нь юу цухуйдаг билээ?", "Өвөөгийн толгой дээр юу цайдаг вэ?", "Хээр хоносон хуучин сэгнээс юу үлддэг вэ?"], ["Тэнгэр өөд хар даа. Юу хөвж байна?", "Мод газар доор юугаараа тогтдог вэ?", "Далайд юу сэлж явдаг вэ?"], ["Тэнгэрээр салхитай уралддаг нь юу билээ?", "Хаана ч хормын дотор хүрдэг юм толгойд чинь бий.", "Морь хамгийн хурдан явахдаа яадаг вэ?"]]
const NAME := {"shud": "Шүд", "us": "Үс", "yas": "Яс", "uul1": "Үүл", "uul2": "Үүл", "undes": "Үндэс", "zagas": "Загас", "sanaa": "Санаа", "davhil": "Морины давхил", "tsas": "Цас", "suu": "Сүү", "gal": "Гал", "sum": "Сум", "alt": "Алт"}
const TRAY := ["gal", "us", "undes", "uul1", "tsas", "davhil", "yas", "sanaa", "alt", "shud", "zagas", "sum", "uul2", "suu"]   # 7 x 2
const HOLE := [.98, .66, .34]          # нүхний өндөр
var done := false; var seen := {}; var fails := 0; var now := 0; var solved := [false, false, false]
var hosh: Array = []; var tile := {}; var put := ["", "", ""]; var fly := {}; var lock: Array = []; var check := -1.0; var turned := [0.0, 0.0, 0.0]; var fallen := {}; var glow := 0.0

func _ready() -> void:
	var f: Node3D = D.field; var M := mesh_of("nuudel")
	for i in 3: var o: Node3D = f._prop(M["hosh%d" % i], at(F.STATUE[i]), "step", f); hosh.append(o); f._block(F.STATUE[i], .33, 9.0, false)
	for x in [-1.98, -.98, -.58, .58, .98, 1.98]: f._block(Vector2(x, F.STATUE[1].y + .15), .34, 99.0, false); f.solid[-1].append("lock"); lock.append(f.solid[-1])
	for n in TRAY: tile[n] = thing("z_" + n, f, "nuudel", .004)
	_lay()
func bed(n: String) -> Transform3D: var i := TRAY.find(n); var p := at(Vector2((i % 7 - 3) * .42, -149.84 + (i / 7) * .58)); return Transform3D(Basis.from_euler(Vector3(.42, .05 * sin(i * 2.3), 0)).scaled(Vector3.ONE * 1.24), p + Vector3(0, .10, 0))
func nest(s: int, j: int) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(PI / 2, 0, 0)), at(F.STATUE[s]) + Vector3(0, HOLE[j], .195))
func _lay() -> void:   # байр байранд нь: шийдсэн хөшөөний чулуу нүхэндээ
	var used := {}
	for s in 3: if solved[s]: for j in 3: var n := _find(ANSWER[s][j], s); used[n] = true; tile[n].transform = nest(s, j)
	for n in TRAY: if not used.has(n): tile[n].transform = bed(n)
func _find(a: String, s: int) -> String: return a if a != "uul" else ("uul1" if s == 1 else "uul2")
func keep() -> Dictionary: return {"done": done, "seen": seen, "solved": solved}
func restore(d: Dictionary) -> void:
	done = d.get("done", false); seen = d.get("seen", {}); solved = d.get("solved", [false, false, false]).duplicate(); put = ["", "", ""]; if done: solved = [true, true, true]
	for i in 3: turned[i] = 1.0 if done else 0.0
	for s in lock: s[1] = .34
	for i in 3: hosh[i].rotation.y = 0.0
	_lay(); _turn(); if done: _open()
func old(j: Dictionary) -> void: if j.get("parts", {}).get("quest", {}).get("won", {}).has("boss") or D.hero.position.z < F.STATUE[1].y: restore({"done": true, "seen": {"talk": true}})
func _open() -> void: for s in lock: s[1] = -1.0
func _turn() -> void:
	for i in 3:
		hosh[i].rotation.y = -PI / 2 * smoothstep(0.0, 1.0, turned[i]) * (1 if i != 2 else -1); if turned[i] > 0.0: for j in 3: var n := _find(ANSWER[i][j], i); tile[n].transform = Transform3D(hosh[i].basis, hosh[i].position) * Transform3D(Basis.from_euler(Vector3(PI / 2, 0, 0)), Vector3(0, HOLE[j], .195))
func goal_at() -> Vector3: return at(F.STATUE[1] + Vector2(0, 1.0))
func words() -> String: return "Гурван хөшөөний оньсогыг тайл  %d/3" % solved.count(true)

# ---- хэсэх үед кадр бүрд
func step(_d: float) -> void:
	var near: bool = far_(F.STATUE[1]) < 19.0; for o in hosh: o.visible = near
	for n in tile: tile[n].visible = near and far_(F.STATUE[1]) < 14.0 and (not done or solved_tile(n))
	if done or not near or not idle_() or D.hero.busy() or not pair() or far_(F.STATUE[1]) > 3.0: return
	if not seen.has("talk"): seen.talk = true; begin("talk", TALK)
func solved_tile(n: String) -> bool: return n in ["shud", "us", "yas", "uul1", "undes", "zagas", "uul2", "sanaa", "davhil"]
func use() -> String: return "Оньсого" if not done and seen.has("talk") and idle_() and pair() and far_(F.STATUE[1]) < 3.0 else ""
func pressed() -> void: play_()
func play_() -> void: put = ["", "", ""]; fly = {}; fallen = {}; check = -1.0; _lay(); now = maxi(0, solved.find(false)); begin("puzzle", []); cur = 0; say("Таарах гурван зургийг дарааллаар нь тавь. Илүү зураг ч бас байна шүү.")

# ---- оньсого
func free_slot() -> int: return put.find("")
func place(n: String) -> void:
	if check >= 0.0: return
	if n in put: back(put.find(n)); return
	for s in 3: if solved[s]: for a in ANSWER[s]: if _find(a, s) == n: return
	var j := free_slot(); if j < 0: return
	put[j] = n; _send(n, nest(now, j)); D.duu.play("step_stone", .8); doc = ""; if free_slot() < 0: check = 0.0
func back(j: int) -> void:
	if j < 0 or put[j] == "" or check >= 0.0: return
	_send(put[j], bed(put[j])); put[j] = ""; D.duu.play("tick", .6)
func _send(n: String, to: Transform3D) -> void: fly[n] = [tile[n].transform, to, 0.0]
func right_(j: int) -> bool: return put[j].trim_suffix("1").trim_suffix("2") == ANSWER[now][j]
func _judge() -> void:
	check = -1.0; var bad := range(3).filter(func(j): return not right_(j))
	if bad.is_empty():
		# хоёр үүлний аль нь ч болно: байрыг нь солиод бодит байдалд тааруулна
		for j in 3: var n: String = _find(ANSWER[now][j], now); if put[j] != n: tile[n].transform = nest(now, j); tile[put[j]].transform = bed(put[j])
		solved[now] = true; glow = 1.0; put = ["", "", ""]; fails = 0; D.duu.play("done", 1.0); D.munkh.body.face.mood = "happy"
		if solved.has(false): now = solved.find(false); cur = 0; say(["Зөв! Нэг нь тайлагдлаа.", "Зөв! Одоо сүүлчийнх нь.", ""][solved.count(true) - 1])
		else: doc = ""; begin("open", [])
		return
	fails += 1; D.duu.play("wrong", .8); D.munkh.body.face.mood = "doubt"
	for j in bad: _send(put[j], bed(put[j])); fly[put[j]].append(true); put[j] = ""
	say(HINT[now][bad[0]] if fails >= 2 else ("Дөхөж байна! Зөв нь үлдлээ." if bad.size() < 3 else "Үгүй юм байна. Дахиад бодъё."))
func _tile_at(p: Vector2) -> int: return close_to(p, TRAY.map(func(n): return tile[n].position), 34.0)
func input(ev: InputEvent) -> void:
	if scene != "puzzle": super(ev); return
	if ev is InputEventScreenTouch and ev.pressed:
		var p: Vector2 = D.to_l(ev.position); if D.munkh.skip_box().grow(8 * D.u()).has_point(p): _quit(); return
		var i := _tile_at(p); if i >= 0: cur = i; place(TRAY[i]); return
		for s in 3:
			if s == now or solved[s] or check >= 0.0 or close_to(p, [at(F.STATUE[s]) + Vector3(0, 1.0, .2), at(F.STATUE[s]) + Vector3(0, .5, .2), at(F.STATUE[s]) + Vector3(0, 1.5, .1)], 52.0) < 0: continue
			for j in 3: back(j)
			now = s; fails = 0; D.duu.play("tick", .7); return
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_ESCAPE: _quit(); return
		var k := key_of(ev)
		if k in ["left", "right"]: cur = cur / 7 * 7 + posmod(cur % 7 + (1 if k == "right" else -1), 7); D.duu.play("tick", .5)
		elif k in ["up", "down"]: cur = posmod(cur + 7, 14); D.duu.play("tick", .5)
		elif k == "ok": place(TRAY[cur])
		elif k == "back":
			for j in [2, 1, 0]:
				if put[j] != "": back(j); break
func _quit() -> void:
	check = -1.0; for j in 3: back(j)
	fly = {}; doc = ""; finish(); _lay()
func draw(ui: Control) -> void:
	super(ui); if scene != "puzzle": return
	var k: float = D.u(); var w := minf(500 * k, D.size.x - 176 * k); var r := Rect2(minf((D.size.x - w) / 2, D.size.x - 162 * k - w), 12 * k, w, 74 * k); D.munkh._box(ui, r, Color(0.09, 0.08, 0.09, 0.86), YELLOW, 2.0, 14); D._text(TITLE[now], r.position + Vector2(w / 2, 15 * k), 16, YELLOW); var f := free_slot()
	for j in 3:
		var c := r.position + Vector2(w * (j + .5) / 3, 47 * k); var on_ := j == f; if on_: D.munkh._box(ui, Rect2(c.x - w / 6 + 5 * k, c.y - 19 * k, w / 3 - 10 * k, 40 * k), Color(0.32, 0.23, 0.08, 0.9), YELLOW, 1.5, 9)
		var n: String = put[j]; D._text("%d. %s" % [j + 1, LINES[now][j][0]], c - Vector2(0, 8 * k), 14); D._text(LINES[now][j][1] if n == "" else NAME[n], c + Vector2(0, 10 * k), 14, Color(1, .97, .9) if n == "" else Color(.70, .95, .60))
	var show: String = TRAY[cur] if D.pad.keys and not TRAY[cur] in put else ""   # гараар сонгож буй чулууны нэр
	for n in TRAY:
		if n in put or fly.has(n) or range(3).any(func(s): return solved[s] and ANSWER[s].any(func(a): return _find(a, s) == n)): continue
		var p: Vector2 = D.at(tile[n].position + Vector3(0, -.06, .20)); D._text(NAME[n] if n != "davhil" else "Давхил", p, 12.5 if n != show else 14, Color(1, .97, .9) if n != show else YELLOW)

# ---- үзэгдэл
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; glow = maxf(0.0, glow - d * .8); var c := at(F.STATUE[now]); doc_t += d
	if scene == "talk": var a := at(Vector2(-.50, -148.7)); var b := at(Vector2(.60, -148.6)); go(H, a, yaw_to(a, at(F.STATUE[0])), d, 1.8); go(B, b, yaw_to(b, at(F.STATUE[1])) if line in [0, 1, 4] else yaw_to(b, a), d, 2.0); nod(H, Vector3(-4, 0, 0), d); nod(B, Vector3(-12, 0, 0), d); return
	var a := at(Vector2(-2.0, -148.9)); var b := at(Vector2(2.1, -148.9)); go(H, a, yaw_to(a, c), d, 2.0); go(B, b, yaw_to(b, c), d, 2.0); nod(H, Vector3(-3, 0, 0), d); nod(B, Vector3(-10, 0, 0), d)
	for n in fly.keys():
		var w: Array = fly[n]; w[2] += d / .42; var e := minf(1.0, w[2]); var T: Transform3D = (w[0] as Transform3D).interpolate_with(w[1], smoothstep(0.0, 1.0, e)); T.origin += Vector3(0, .30 * sin(e * PI), .22 * sin(e * PI)); tile[n].transform = T
		if e >= 1.0: tile[n].transform = w[1]; fly.erase(n); D.duu.play("step_stone", .5 if w.size() < 4 else .9)
	for n in TRAY: var hot: bool = scene == "puzzle" and D.pad.keys and TRAY[cur] == n; paint(tile[n], .22 + .10 * sin(st * 6.0) if hot else (glow * .6 if range(3).any(func(s): return solved[s] and s != now and ANSWER[s].any(func(q): return _find(q, s) == n)) else 0.0))
	if scene == "puzzle":
		if check >= 0.0 and fly.is_empty():
			check += d; if check > .45: _judge()
	elif scene == "open":
		for i in 3:
			var was: float = turned[i]; turned[i] = clampf((st - .6 - i * .55) / 1.3, 0.0, 1.0); if was == 0.0 and turned[i] > 0.0: D.duu.play("grind", .9, 1.0 - i * .08)
		_turn(); if D.duu.up("havtsal", st, 2.4): D.duu.play("fog", 1.0)
		if st > 2.2 and randf() < d * 16.0: D.fx.add("dust", at(F.STATUE[1] + Vector2(randf_range(-1.6, 1.6), -1.0)) + Vector3(0, randf_range(.1, 1.0), 0), Vector3(randf_range(-.3, .3), .1, 1.6), 2.2)
		B.face.mood = "scared" if st > 2.5 else "wow"; H.face.mood = "bold" if st > 2.5 else "wow"; if st > 4.4: finish()
func view() -> Array:
	var wide: bool = D.size.x > D.size.y * 1.7
	if scene == "talk": return [at(Vector2(0, -150.2)) + Vector3(0, .85, 0), 5.4 - .25 * minf(st, 4.0), 0.0, 5.0, 2.0] if line == 0 else ([D.hero.position + Vector3(.2, .74, 0), 2.7, 150.0, 4.0] if L_()[0] == "j" else [D.munkh.body.position + Vector3(-.1, .60, 0), 2.6, -20.0, 5.0])
	if scene == "puzzle": return [at(Vector2(0, -149.55)) + Vector3(0, .54, 0), 5.9 if wide else 7.2, 0.0, 31.0, 2.6]
	return [at(Vector2(0, -150.4)) + Vector3(0, .80, 0), 5.8 - .5 * smoothstep(2.0, 4.4, st), 0.0, 14.0, 2.0]
func quit_word() -> String: return "Гарах" if scene == "puzzle" else "Алгасах"
func started(_l: Array) -> void: quiet = 2.4
func closed(n: String) -> void:
	doc = ""
	if n == "talk": play_(); return
	if n == "open": done = true; turned = [1.0, 1.0, 1.0]; _turn(); _open(); leave(); D.bag.say("", "Хавцал нээгдлээ"); return
	leave()
