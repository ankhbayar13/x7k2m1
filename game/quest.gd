# Даалгаврын мөр, зам заагч. Бүх даалгавар LIST-д, дарааллаараа. D = demo.gd
# Шинэ даалгавар нэмэх: LIST-д зөв байранд нь нэг мөр. id; say зүүн дээд буланд гарах өгүүлбэр; at() хаана байгаа (Vector3); tall тэмдгийн өндөр; done() дууссан уу; has() тоглоомд байгаа юу (байхгүй бол алгасна, заавал биш); now() эхэлчихсэн бол дарааллыг үл харгалзан түрүүлнэ, live() явцтай нь өгүүлбэр (заавал биш)
# Дараалал: хамгийн эхний дуусаагүй нь. Түрүүлж хийчихсэн нь ээлж нь болоход өөрөө алгасагдана, сүүлийнх нь дуусвал бүгд дуусна. Газар нутаг хаахгүй.
# Мангас ялсныг demo.gd _leave() won-д бичнэ: won.boss, won.avarga г.м.
# Зам: field.gd-ийн саад, жимээс 0.5 м-ийн тор (AStarGrid2D) үүсгэнэ, сум шууд бус жимээр заана.
extends Control
var LIST := [
	{"id": "trail", "say": "Чирсэн мөрийг дага", "tall": 1.1, "at": func(): return D.ehlel.at("first"), "done": func(): return D.ehlel.fought},
	{"id": "munkh", "say": "Нуугдсан хүүтэй ярь", "tall": 1.28, "at": func(): return D.munkh.body.position, "done": func(): return D.munkh.state in ["follow", "away"]},
	{"id": "mur", "say": "Зөв мөрийг ол", "tall": 1.3, "at": func(): return D.mur.goal_at(), "done": func(): return D.puzzles_done("mur"), "live": func(): return D.mur.words()},
	{"id": "utas", "say": "Өргөстэй бутыг үз", "tall": 1.1, "at": func(): return D.mur.at(D.mur.BUSH), "done": func(): return D.mur.seen.has("utas")},
	{"id": "ger", "say": "Мөнхийн гэрт ор", "tall": 1.7, "at": func(): return D.ger.goal_at(), "done": func(): return D.puzzles_done("ger")},
	{"id": "naim", "say": "Голын эрэг дээрх хүнтэй ярь", "tall": 1.7, "at": func(): return D.naimaa.goal_at(), "done": func(): return D.naimaa.met},
	{"id": "gol", "say": "Гурвууланг нь голоор гарга", "tall": 1.3, "at": func(): return D.gol.goal_at(), "done": func(): return D.puzzles_done("gol")},
	{"id": "gurav", "say": "Гурван хөшөөний оньсогыг тайл", "tall": 2.0, "at": func(): return D.gurav.goal_at(), "done": func(): return D.puzzles_done("gurav"), "live": func(): return D.gurav.words()},
	{"id": "boss", "say": "Урт цагаан мангасыг ял", "tall": 3.0, "at": func(): return D.foes.all[-2].home, "done": func(): return won.has("boss")},
	{"id": "net", "say": "Баригдсан хүмүүсийг сулла", "tall": 1.7, "at": func(): return D.hongor.at(D.Field.NET), "done": func(): return D.hongor.freed},
	{"id": "hongor", "say": "Хавцлын ам дахь залуу руу оч", "tall": 1.4, "at": func(): return D.hongor.body.position, "done": func(): return D.hongor.state != "wait"},
	{"id": "ard", "say": "Хүмүүсийг морь хүртэл хүргэ", "tall": 1.6, "at": func(): return D.ard.goal_at(), "done": func(): return D.hongor.state in ["back", "saved"], "live": func(): return D.ard.words()},
	{"id": "am", "say": "Хонгор руу буцаж гүй", "tall": 1.4, "at": func(): return D.ard.at(D.Field.HOLD), "done": func(): return D.hongor.saved()},
	{"id": "tseej", "say": "Алтанцээжтэй уулз", "tall": 1.45, "at": func(): return D.tseej.body.position, "done": func(): return D.tseej.done or not D.tseej.state in ["wait", "meet"]},
	{"id": "door", "say": "Сүүдрийн хаалгыг нээ", "tall": 1.3, "at": func(): return D.tseej.goal_at(), "done": func(): return D.tseej.done},
	{"id": "ovoo", "say": "Нурсан овоог зас", "tall": 1.9, "at": func(): return D.ovoo.goal_at(), "done": func(): return D.puzzles_done("ovoo"), "live": func(): return D.ovoo.words()},
	{"id": "shagai", "say": "Шагайтай хаалгыг нээ", "tall": 2.0, "at": func(): return D.shagai.goal_at(), "done": func(): return D.puzzles_done("shagai")},
	{"id": "jil", "say": "Арван хоёр жилийг байранд нь тавь", "tall": 1.2, "at": func(): return D.jil.goal_at(), "done": func(): return D.puzzles_done("jil")},
	{"id": "aya", "say": "Намгийн цэцгүүдийг сонс", "tall": 1.4, "at": func(): return D.aya.goal_at(), "done": func(): return D.puzzles_done("aya")},
	{"id": "gate", "say": "Чулуун хаалга руу оч", "tall": 3.4, "at": func(): return D.haalga.goal_at(), "done": func(): return D.haalga.done},
	{"id": "avarga", "say": "Ойн аваргыг ол", "tall": 4.0, "at": func(): return D.foes.avarga().home, "done": func(): return won.has("avarga")},
	{"id": "stone", "say": "Нээгдсэн замаар яв", "tall": 2.3, "at": func(): return D.road.stone_at() + Vector3(0, 0, 1.3), "done": func(): return D.road.broken},
	{"id": "rim", "say": "Ойн зах руу гар", "tall": 1.6, "at": func(): return D.road.rim_at(), "done": func(): return D.road.ended}]
const YELLOW := Color(1.0, 0.85, 0.47)
const GREEN := Color(0.62, 0.92, 0.45)
const DARK := Color(0.12, 0.07, 0.06)
const STEP := 0.5                    # нэг алхам хэдэн м
const AHEAD := 3.0                   # сум жимийн хэдэн м цаад цэг рүү заах
const TICK := 1.5                    # дууссан даалгавар ✓-тэй хэдэн сек харагдах
const LAST := 6.0                    # бүгд дууссан гэсэн бичиг хэдэн сек харагдах
const CELL := 0.5
const AREA := Rect2i(-32, -602, 72, 620)   # торны нүднүүд: x -16..19.5, z -301..8.5
var D: Node
var won := {}
var now := -1                        # LIST дахь одоогийн даалгавар, LIST.size() бол бүгд дууссан
var said := ""                       # ✓-тэй харагдаж буй өмнөх
var t := 99.0                        # солигдсоноос хойш
var path: PackedVector2Array = []; var left := 0.0   # жим, үлдсэн зай (м)
var wait := 0.0; var from := Vector3.INF
var dir := Vector2.ZERO; var pin := Vector2.INF       # сумны зүг, байр (дэлгэцийн)
var mark := Vector2.INF              # тэмдгийн байр, эсвэл INF
var grid := AStarGrid2D.new()
var box := StyleBoxFlat.new()

func _ready() -> void:
	for g in D.Ehlel.GUARDS: LIST.insert(LIST.find_custom(func(q): return q.id == g.before), {"id": "g_" + g.id, "say": g.say, "tall": 1.3, "at": func(): return D.ehlel.at(g.id) if not g.has("mark") else D.haalga.at(g.mark), "done": func(): return D.ehlel.beaten(g.id)})   # замын тулаанууд (ehlel.gd)
	mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_FULL_RECT); box.anti_aliasing = true; _grid(); now = _first()
func keep() -> Dictionary: return {"won": won}   # бусад нь тухайн хэсгийнхээ төлвөөс мэдэгдэнэ
func restore(d: Dictionary) -> void: won = d.get("won", {})
func sync() -> void: now = _first(); said = ""; t = TICK; path = []; from = Vector3.INF; dir = Vector2.ZERO; pin = Vector2.INF   # ачаалсны дараа: ✓ гаргахгүй
func goal() -> Dictionary: return LIST[now] if now >= 0 and now < LIST.size() else {}
func _say(q: Dictionary) -> String: return q.live.call() if q.has("live") else q.say
func _is_done(q: Dictionary) -> bool: return q.done.call()
func _first() -> int:
	if _is_done(LIST[-1]): return LIST.size()
	for i in LIST.size(): if LIST[i].has("now") and LIST[i].now.call() and not _is_done(LIST[i]): return i   # эхэлчихсэн ажил нь түрүүлнэ
	for i in LIST.size(): if (not LIST[i].has("has") or LIST[i].has.call()) and not _is_done(LIST[i]): return i
	return LIST.size()
func free_() -> bool: return not (D.fight or D.trans >= 0.0 or D.over > 0.0 or D.menu.on or D.bag.open or D.flee.on or D.saga.on or D.munkh.talking() or D.tseej.on or D.hongor.on or D.plays.any(func(s): return s.on) or D.f3.on or D.zaa.step_ == "move")   # зөвхөн чөлөөтэй хэсэх үед харагдана

func _process(d: float) -> void:
	visible = free_(); if not visible: pin = Vector2.INF; return
	var n := _first()
	if n != now:   # дууссан, эсвэл дараагийнх нь гарч ирсэн
		var q := goal(); said = _say(q) if not q.is_empty() and _is_done(q) else ""; now = n; t = 0.0 if said != "" else TICK; wait = 0.0; dir = Vector2.ZERO; pin = Vector2.INF
	t += d; wait -= d; mark = Vector2.INF
	if now < LIST.size() and t >= TICK: _guide(d)
	queue_redraw()

# ---- жим
func _grid() -> void:
	var F: Script = D.Field; var M: Dictionary = F.map; grid.region = AREA; grid.cell_size = Vector2(CELL, CELL); grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; grid.update()
	for y in range(AREA.position.y, AREA.end.y):
		for x in range(AREA.position.x, AREA.end.x):
			var c := Vector2i(x, y); var p := Vector2(c) * CELL
			if F.edge(p) > 0.0 and not (absf(p.x - F.DOCK[0].x) < 0.3 and p.y < F.DOCK[0].y + 0.6 and p.y > F.DOCK[1].y - 0.6):   # салаар гатлана
				grid.set_point_solid(c); continue
			var climb := false
			if p.y < -94.0 and p.y > -106.0: for w in F.WALL.size():   # хадан даваа: хананы ирмэгээр зөвхөн авирах газраар гарна
				if absf(F.terr(w, p.x, p.y)) > 0.3: continue
				if absf(p.y - F.WALL[w].z) < 0.8 and F.WALL[w].at.any(func(a): return absf(p.x - a[1]) < 0.3): climb = true
				else: grid.set_point_solid(c)
			if climb: grid.set_point_weight_scale(c, 3.0); continue
			var i := clampi(roundi((p.x - M.x) / M.s), 0, M.nx - 1) + clampi(roundi((p.y - M.z) / M.s), 0, M.nz - 1) * int(M.nx); grid.set_point_weight_scale(c, lerpf(2.6, 1.0, smoothstep(0.15, 0.6, M.c[i * 4] / 255.0)))   # жимээр явах нь хямд
	for s in D.field.solid:
		if s.size() > 4: continue   # нээгдэх хаалт (road.gd, signs.gd): зам түүгээр явна
		if s[3] != F.level(s[0].x, s[0].y) or not s[3] and s[2] - F.base(s[0].x, s[0].y) < 0.12: continue   # өөр шатных, намхан
		var r: float = s[1] + 0.14; var a := Vector2i(((s[0] - Vector2(r, r)) / CELL).ceil()); var b := Vector2i(((s[0] + Vector2(r, r)) / CELL).floor())
		for x in range(a.x, b.x + 1): for y in range(a.y, b.y + 1): var c := Vector2i(x, y); if grid.is_in_boundsv(c) and (Vector2(c) * CELL).distance_to(s[0]) < r: grid.set_point_solid(c)
func _cell(p: Vector3) -> Vector2i:   # хамгийн ойрын чөлөөтэй нүд
	var q := Vector2(p.x, p.z); var c := Vector2i((q / CELL).round()); var best := c; var far := INF
	for r in 12:
		for x in range(-r, r + 1): for y in range(-r, r + 1):
			if maxi(absi(x), absi(y)) != r: continue
			var e := c + Vector2i(x, y); if grid.is_in_boundsv(e) and not grid.is_point_solid(e): var l := (Vector2(e) * CELL).distance_to(q); if l < far: far = l; best = e
		if far < INF: break
	return best
func route(a: Vector3, b: Vector3) -> PackedVector2Array: var L := grid.get_point_path(_cell(a), _cell(b)); L.append(Vector2(b.x, b.z)); return L
func crosses() -> bool:   # жим голыг гатална: сал хэрэгтэй
	if path.is_empty(): return false
	var m: float = (D.Field.DOCK[0].y + D.Field.DOCK[1].y) / 2; return (D.hero.position.z > m) != (path[-1].y > m)
func _along(h: Vector2) -> Vector2:   # жимээр AHEAD м урагшхи цэг; left-ийг тооцно
	var k := 0; var near := INF
	for i in path.size(): var l := path[i].distance_to(h); if l < near: near = l; k = i
	left = near; var out := path[-1]; var got := false
	for i in range(k, path.size() - 1):
		left += path[i].distance_to(path[i + 1])
		if not got and (left >= AHEAD or not _clear(h, path[i + 1])): got = true; out = path[i + 1] if left >= AHEAD else path[maxi(i, mini(k + 1, path.size() - 1))]   # хашлага, мод дундуур заахгүй
	return out
func _clear(a: Vector2, b: Vector2) -> bool:
	var l := a.distance_to(b); var n := int(l / 0.12); for i in range(3, n): var c := Vector2i((a.lerp(b, i / float(n)) / CELL).round()); if grid.is_in_boundsv(c) and grid.is_point_solid(c): return false
	return true

# ---- тэмдэг, сум: байрыг нь тооцно
func _guide(d: float) -> void:
	var k: float = D.u(); var S: Vector2 = D.size; var h: Vector3 = D.hero.position; var g: Vector3 = goal().at.call()
	if wait <= 0.0 or path.is_empty(): wait = 0.4; if path.is_empty() or from.distance_to(h) > 0.3 or path[-1].distance_to(Vector2(g.x, g.z)) > 0.3: from = h; path = route(h, g)
	var to := _along(Vector2(h.x, h.z)); var up: float = goal().tall
	if not D.cam.is_position_behind(g):
		var foot: Vector2 = D.at(g + Vector3(0, minf(up, 1.2) * 0.5, 0))
		if Rect2(Vector2.ZERO, S).grow_individual(-20 * k, 0.0, -20 * k, -20 * k).has_point(foot):
			mark = D.at(g + Vector3(0, up, 0)); mark = Vector2(clampf(mark.x, 30 * k, S.x - 30 * k), maxf(mark.y, (70 if D.bag.quiet() or absf(mark.x - S.x / 2) > 230 * k else D.bag.low() + 40) * k)); pin = Vector2.INF; dir = Vector2.ZERO; return
	var c: Vector2 = D.at(h + Vector3(0, 0.5, 0)); var a := Vector3(to.x - h.x, 0, to.y - h.z); if a.length() < 0.05: return
	var w: Vector2 = (D.at(h + Vector3(0, 0.5, 0) + a.normalized() * 0.5) - c).normalized(); dir = w if dir == Vector2.ZERO else Vector2.from_angle(lerp_angle(dir.angle(), w.angle(), 1.0 - exp(-d * 6.0)))
	var p := _edge(c, dir); pin = p if pin == Vector2.INF or p == Vector2.INF or not D.bag.quiet() and Rect2(S.x / 2 - 255 * k, 0, 510 * k, (D.bag.low() + 12) * k).has_point(pin) else pin.lerp(p, 1.0 - exp(-d * 9.0))
func zones(m: float) -> Array:   # сум ийм дугуй, хайрцагт орохгүй: товч, joystick, даалгаврын мөр, тохируулагч, зурвас бичиг. m захын зай
	var k: float = D.u(); var Z := []; var B: Dictionary = D.pad.live(D.buttons()); m *= k
	for b in B: Z.append([B[b][0], B[b][1] + m])
	if D.pad.keys: Z.append(D.pad.list_box(D.buttons()).grow(m * 0.5))
	else: Z.append([D.joy_at if D.joy_id >= 0 else D.pad.home(), D.pad.base_r() + m])
	Z.append(line_box().grow(m))
	if D.foes.boss_near() < 0.6 and D.menu.o.tools: Z.append(D.bar("tilt").merge(D.bar("dist")).grow_individual(20 * k, 40 * k, 20 * k, 6 * k + m))
	if D.zaa.busy(): Z.append(D.zaa.card().grow(m))
	if D.zaa.early(): Z.append(D.zaa.skip_box().grow(m))
	if not D.bag.quiet(): Z.append(Rect2(D.size.x / 2 - 255 * k, 0, 510 * k, D.bag.low() * k + m))
	return Z
func _edge(c: Vector2, to: Vector2) -> Vector2:   # баатраас to зүгт дэлгэцийн захад хүрээд, саадгүй болтол дотогшоо. Товч халхалбал хажуу тийш нь шилжинэ (зүг нь хэвээр)
	var k: float = D.u(); var R := Rect2(Vector2.ZERO, D.size).grow_individual(-64 * k, -40 * k, -64 * k, -58 * k); var A := zones(36.0); var B := zones(23.0)
	for turn in [0.0, 0.25, -0.25, 0.5, -0.5, 0.75, -0.75, 1.0, -1.0]:
		var w := to.rotated(turn); var far := INF
		if absf(w.x) > 0.001: far = minf(far, ((R.end.x if w.x > 0 else R.position.x) - c.x) / w.x)
		if absf(w.y) > 0.001: far = minf(far, ((R.end.y if w.y > 0 else R.position.y) - c.y) / w.y)
		for m in 2:
			var r := far
			while r > (84.0 if m == 0 else 66.0) * k:
				var p := c + w * r; var ok := true
				for z in (A if m == 0 else B): ok = ok and not (z.has_point(p) if z is Rect2 else p.distance_to(z[0]) < z[1])
				var q := p + (Vector2(0, 30 * k) if to.y > -0.6 else Vector2((56 if to.x >= 0.0 else -56) * k, 0)); for z in B:   # алхамын тоо ч товчинд дарагдахгүй
					if z is Array: for e in [-40.0, -20.0, 0.0, 20.0, 40.0]: ok = ok and (q + Vector2(e * k, 0)).distance_to(z[0]) > z[1] - 12.0 * k
				if ok: return p
				r -= 5.0 * k
	return Vector2.INF

# ---- зурах
func _font() -> int: return int(15 * D.u() * float(D.ts()))
func _wide(s: String, f: int) -> float: return D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x
func _rows(s: String, w: float) -> PackedStringArray:
	var out: PackedStringArray = []; var cur := ""
	for x in s.split(" "):
		var n: String = x if cur == "" else cur + " " + x
		if cur != "" and _wide(n, _font()) > w: out.append(cur); cur = x
		else: cur = n
	out.append(cur); return out
func refresh() -> void: wait = 0.0; queue_redraw()   # тохиргоо өөрчлөгдөв
func line() -> String: return said if t < TICK else (_say(goal()) if now < LIST.size() else ("Нэгдүгээр бүлэг төгслөө" if t < TICK + LAST else ""))
func room() -> float: return D.bar("tilt").position.x - (22 + 4 + 40) * D.u()   # тохируулагч хүртэлх чөлөөт өргөн
func line_box() -> Rect2:   # зүүн дээд булан; багтахгүй бол тохируулагчийн доор
	var k: float = D.u(); var top := room() > 128 * k; var L := _rows(line(), ((room() if top else 210 * k) - 40 * k)); var w := 0.0
	for s in L: w = maxf(w, _wide(s, _font()))
	return Rect2(40 * k, (11 if top else (62 if D.bag.quiet() else D.bag.low() + 6)) * k, w + 40.5 * k, (15 + 19 * float(D.ts()) * L.size()) * k)
func _t(s: String, p: Vector2, z: float, c: Color) -> void:   # голлуулсан бичвэр
	var f := int(z * D.u()); var q := p + Vector2(-_wide(s, f) / 2, f * 0.35); draw_string_outline(D.font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, int(z * 0.24 * D.u()), Color(DARK, c.a)); draw_string(D.font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, c)
func _gem(p: Vector2, r: float, c: Color) -> void: draw_colored_polygon(PackedVector2Array([p + Vector2(0, -r), p + Vector2(r * 0.72, 0), p + Vector2(0, r), p + Vector2(-r * 0.72, 0)]), c)
func _draw() -> void:
	var s := line(); if s == "": return
	var k: float = D.u(); var tick := t < TICK; var over := now >= LIST.size() and not tick; var a := clampf((TICK + LAST - t) / 0.6, 0.0, 1.0) if over else 1.0; var pop := 1.0 - smoothstep(0.0, 1.2, t - TICK) if not tick and not over else 0.0   # шинэ даалгавар гэрэлтэж орж ирнэ
	var r := line_box(); r.position.x -= 26 * k * pow(pop, 3.0); box.bg_color = Color(0.10, 0.11, 0.14, 0.74 * a).lerp(Color(0.50, 0.36, 0.10, 0.90 * a), pop); box.border_color = Color(GREEN if tick or over else YELLOW, (0.75 + 0.25 * pop) * a); box.set_border_width_all(maxi(1, roundi((1.5 + 2.0 * pop) * k))); box.set_corner_radius_all(roundi(13 * k)); draw_style_box(box, r)
	var i := Vector2(r.position.x + 16 * k, r.get_center().y)
	if tick or over: var e := smoothstep(0.0, 0.25, t) if tick else 1.0; draw_polyline(PackedVector2Array([i + Vector2(-7, 0) * k * e, i + Vector2(-2, 6) * k * e, i + Vector2(8, -7) * k * e]), Color(GREEN, a), 3.5 * k, true)
	else: _gem(i, (9 + 4 * pop) * k, DARK); _gem(i, (7 + 4 * pop) * k, YELLOW)
	var L := _rows(s, r.size.x - 40 * k); var y := r.get_center().y - (L.size() - 1) * 9.5 * float(D.ts()) * k + _font() * 0.35
	for q in L: draw_string(D.font, Vector2(r.position.x + 30 * k, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, _font(), Color(1, 0.97, 0.90, a)); y += 19 * float(D.ts()) * k
	var steps := "%d алхам" % maxi(1, roundi(left / STEP)); var b := sin(Time.get_ticks_msec() * 0.0045)
	if mark != Vector2.INF:
		var p := mark + Vector2(0, (-16 + 4 * b) * k); var big: bool = goal().tall > 2.5
		if big: p.y = minf(p.y, mark.y - 14 * k)
		for g in 4: draw_circle(p, (30 - g * 6) * k, Color(1.0, 0.80, 0.30, 0.10 + 0.03 * b))
		_gem(p, 17 * k, DARK); _gem(p, 14 * k, YELLOW); _gem(p + Vector2(-2, -3) * k, 6 * k, Color(1, 0.98, 0.86))
		if not big: _t(steps, p + Vector2(0, (-27 if mark.y > 118 * k else 26) * k), 12, Color(1, 0.94, 0.80))
	elif pin != Vector2.INF:
		var p := pin + dir * 3.0 * b * k; var n := Vector2(-dir.y, dir.x); draw_circle(p, 19 * k, Color(DARK, 0.55)); draw_arc(p, 19 * k, 0, TAU, 40, Color(YELLOW, 0.8), 2 * k, true)
		for w in [[1.28, DARK], [1.0, YELLOW]]: var z: float = w[0] * k; draw_colored_polygon(PackedVector2Array([p + dir * 14 * z, p + (n * 10 - dir * 8) * z, p - dir * 3 * z, p - (n * 10 + dir * 8) * z]), w[1])
		_t(steps, pin + (Vector2(0, 30 * k) if dir.y > -0.6 else Vector2((56 if dir.x >= 0.0 else -56) * k, 0)), 13, Color(1, 0.94, 0.80))   # дээшээ бол бичиг нь хажууд: толгойг халхлахгүй
