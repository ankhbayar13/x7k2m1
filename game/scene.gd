# Ярианы үзэгдлийн суурь: road.gd (ойн зах), signs.gd (тэмдэг, суудал, исгэрээ) үүнээс удамшина. D = demo.gd
# play дахь мөр: [хэн, бичвэр, {хэн: сэтгэл}, ярьж буй хүний дохио]. хэн: j Жангар, m Мөнх, h Хонгор, s Алтанцээж, w эмэгтэй, hush чимээгүй.
# Сонголттой мөр: 5 дахь нь хариултууд ["Өгөх", "Үлдээх"], сонгоход picked(i) дуудагдана. Оньсого: begin("puzzle", []) нээгээд doc, say(), tip-ийг хэрэглэнэ (доод хэсэг).
# Удамшигч нь: who_is(k) дүр, stage(d) байрлал хөдөлгөөн, view() камер [хараа, зай, эргэлт, налуу], closed(n) дууссаны дараа.
extends Node3D
const F := preload("res://field.gd")
const H3 := preload("res://d3/hongor3d.gd")
const T3 := preload("res://d3/tseej3d.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
const TAG := {"j": ["Жангар", Color(0.16, 0.30, 0.62), 108.0], "m": ["Мөнх", Color(0.68, 0.36, 0.10), 108.0], "h": ["Хонгор", Color(0.62, 0.13, 0.11), 112.0], "s": ["Алтанцээж", Color(0.13, 0.36, 0.24), 142.0], "w": ["Аврагдсан эмэгтэй", Color(0.20, 0.38, 0.30), 196.0], "n": ["Наймаачин", Color(0.12, 0.38, 0.40), 136.0]}
var D: Node
var on := false; var scene := ""; var play: Array = []; var line := -1; var t := 0.0; var st := 0.0; var full := false; var rows: PackedStringArray = []
var aim := Vector3.ZERO; var far := 5.0; var turn := 0.0; var lift := 30.0; var quiet := 2.0; var veil := 0.0   # veil: дүрийн яг ард байгаа мод тунгалагших ёсгүй үед

func at(q: Vector2) -> Vector3: return Vector3(q.x, F.height(q.x, q.y), q.y)
func pair() -> bool: return D.munkh.state == "follow"
func far_(p: Vector2) -> float: return Vector2(D.hero.position.x, D.hero.position.z).distance_to(p)
func idle_() -> bool: return D.trans < 0.0 and D.hero.lift < 0.02 and D.spot.is_empty() and not D.hero.act_name in ["roll", "flip", "hop", "vault", "power"]
func who_is(k: String) -> Node3D: return {"j": D.hero, "m": D.munkh.body, "h": D.hongor.body, "s": D.tseej.body, "w": D.hongor.folk[0]}.get(k)
func cast() -> Array: return [D.hero, D.munkh.body]          # энэ үзэгдэлд хөдөлгөх дүрүүд
func stage(_d: float) -> void: pass
func view() -> Array: return [D.hero.position + Vector3(0, .7, 0), 3.0, 0.0, 6.0]
func closed(_n: String) -> void: pass
func step(_d: float) -> void: pass                      # хэсэх үед кадр бүрд
func use() -> String: return ""                         # энд хийх зүйлийн товч: үг нь, "" бол товч алга
func pressed() -> void: pass                            # тэр товчийг дарахад
func started(_l: Array) -> void: pass
func begin(n: String, L: Array) -> void:   # L хоосон бол яриагүй үзэгдэл: удамшигч өөрөө finish() дуудна
	if not on:
		D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; D.jv = 0.0; D.hero.duck = 0.0; D.hero.lift = 0.0; D.bag.toast = []; D.hist.clear(); (D.trail.mesh as ImmediateMesh).clear_surfaces(); D.stop = 0.0
		if D.hero.armed: D.hero.act("sheath")
		elif D.hero.act_name != "": D.hero.act_name = ""
		if pair(): D.munkh.body.armed = false; D.munkh.body.duck = 0.0; D.munkh.body.lift = 0.0
		for q in D.foes.all: if q.guard == "" and not q.big: q.visible = false   # ярианд тэнүүлч мангас харагдахгүй; дараа нь foes.gd өөрөө гаргана
		aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = D.tilt
	scene = n; on = true; play = L; line = -1; t = 0.0; st = 0.0
	if not L.is_empty(): next()
	D.ui.queue_redraw()
func talking() -> bool: return line >= 0 and line < play.size()
func L_() -> Array: return play[line]
func next() -> void:
	line += 1; t = 0.0; full = false; if line >= play.size(): finish(); return
	var l := L_(); for n in cast(): n.face.hush()
	for k in l[2]: who_is(k).face.mood = l[2][k]
	for k in ["j", "m", "h", "s", "n"]:
		var n: Node3D = who_is(k); if not n in cast(): continue
		var G: Dictionary = {"h": H3.POSE, "s": T3.POSE}.get(k, D.munkh.GEST); n.gesture(G[l[3]] if l[0] == k and G.has(l[3]) else {})
	D.hero.hand = [2, 2] if l[0] == "j" and l[3] != "" else [0, 0]; D.hero.hands(); rows = D.munkh._wrap(l[1]); if l[0] != "hush": who_is(l[0]).face.speak(l[1])
	cur = 0; started(l); D.ui.queue_redraw()
func finish() -> void:   # дууссан, эсвэл алгассан
	var n := scene; for c in cast(): c.face.hush(); c.tip = Vector3.ZERO; c.face.look = Vector2.ZERO; c.gesture({})
	line = -1; play = []; D.hero.hand = [0, 1 if D.hero.armed else 0]; D.hero.hands(); D.hero.face.mood = "calm"; if pair(): D.munkh.body.face.mood = "happy"
	closed(n)
func picked(_i: int) -> void: next()                    # сонголттой мөрөнд хариулахад
func leave() -> void:   # тоглогчид удирдлагыг буцаана
	focus = Vector3.INF; dark = 0.0
	var H: Node3D = D.hero; var M: Node3D = D.munkh; on = false; scene = ""; H.vel = 0.0; H.position = D.field.solve(H.position); D.yaw = H.rotation_degrees.y; H.spr.clear()
	if pair(): M.body.position = D.field.solve(M.body.position); M.yaw = M.body.rotation_degrees.y; M.trail = [H.position]; M.run = Vector3.ZERO; M.body.spr.clear()
	D.look = H.position; D.peace = maxf(D.peace, 2.5); D.ui.queue_redraw()
func skip() -> void: finish()
func tap(p: Vector2) -> void:
	if D.munkh.skip_box().grow(8 * D.u()).has_point(p): skip(); return
	if not talking() or t < 0.2 or L_()[0] == "hush": return
	if not full: full = true; who_is(L_()[0]).face.hush()
	elif L_().size() > 4: for i in L_()[4].size(): if choice_box(i).grow(6 * D.u()).has_point(p): D.duu.play("tick", .8); picked(i); return
	if L_().size() <= 4 and t > 0.0: next()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if talking() and L_().size() > 4 and full and ev.keycode != KEY_ESCAPE:   # сонголт: сумаар шилжээд Enter, эсвэл 1, 2
			var n: int = L_()[4].size(); var k := key_of(ev)
			if k in ["left", "right"]: cur = posmod(cur + (1 if k == "right" else -1), n); D.ui.queue_redraw()
			elif k == "ok": tap(choice_box(cur).get_center())
			elif ev.keycode - KEY_1 in range(n): tap(choice_box(ev.keycode - KEY_1).get_center())
			return
		tap(D.munkh.skip_box().get_center() if ev.keycode == KEY_ESCAPE else Vector2.ZERO)
func act(d: float) -> void:   # demo.gd _process-оос зөвхөн энэ ажиллана
	t += d; st += d; D.v = Vector3.ZERO; D.punch = 0.0
	if talking():
		var l := L_()
		if l[0] == "hush":
			if t > quiet: next()
			if not on or not talking(): return
		elif not full and not who_is(l[0]).face.talking: full = true
	stage(d); if not on: return
	for n in cast(): if n.visible: n.step(d)
	_camera(d); D.ui.queue_redraw()
func go(n: Node3D, p: Vector3, y: float, d: float, v: float) -> void: D.munkh._go(n, p, y, d, v)
func yaw_to(a: Vector3, b: Vector3) -> float: return rad_to_deg(atan2(b.x - a.x, b.z - a.z))
func nod(n: Node3D, v: Vector3, d: float) -> void: n.tip = n.tip.lerp(v, 1.0 - exp(-d * 5.0))
func _camera(d: float) -> void:
	var W := view(); var k := 1.0 - exp(-d * (W[4] if W.size() > 4 else 3.4))
	if absf(wrapf(W[2] - turn, -180, 180)) > 50.0: turn = W[2]; aim = W[0]; far = W[1]; lift = W[3]
	aim = aim.lerp(W[0], k); far = lerpf(far, W[1], k); turn = lerpf(turn, W[2], k); lift = lerpf(lift, W[3], k); eye(aim, far, turn, lift)
func eye(a: Vector3, f: float, r: float, up: float) -> void:
	var z := Basis.from_euler(Vector3(deg_to_rad(-up), deg_to_rad(r), 0)); var c: Camera3D = D.cam; c.position = a - z.y * f * (0.05 if talking() else 0.0) + z.z * f; c.position.y = maxf(c.position.y, F.base(c.position.x, c.position.z) + 0.25); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = up; D.dist = f; D.field.follow(D.hero.position + Vector3(0, 0.5, veil) if focus == Vector3.INF else focus, c.position)
var focus := Vector3.INF             # манан, ой энэ цэгийг тойрч зурагдана: баатруудаас хол газрыг харуулахад
func snap() -> void: var W := view(); aim = W[0]; far = W[1]; turn = W[2]; lift = W[3]   # камерыг шууд шилжүүлнэ

# ---- зурах
func draw(ui: Control) -> void:
	if dark > 0.0: ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(0.03, 0.02, 0.05, dark))
	_skip(ui)
	if talking():
		speech(ui); if L_().size() > 4 and full: for i in L_()[4].size(): pill(ui, choice_box(i), L_()[4][i], D.pad.keys and i == cur, 20)
	elif doc != "": strip(ui)
func quit_word() -> String: return "Алгасах" if scene != "puzzle" else "Гарах"
func _skip(ui: Control) -> void: var k: float = D.u(); var N: Node3D = D.munkh; var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text(quit_word(), s.get_center(), 14)
func speech(ui: Control) -> void:
	var l := L_(); if l[1] == "": return
	box(ui, TAG[l[0]], l[0] == "j", rows, l[1].length() if full else int(who_is(l[0]).face.at), full, t)
func box(ui: Control, g: Array, left: bool, R: PackedStringArray, c: int, tip_: bool, tm: float) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; var r: Rect2 = N.text_box(); N._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var tag := Rect2(r.position.x + 22 * k if left else r.end.x - (22 + g[2]) * k, r.position.y - 19 * k, g[2] * k, 32 * k); N._box(ui, tag, g[1], YELLOW, 2.0, 16); D._text(g[0], tag.get_center(), 17); var y := r.position.y + (r.size.y - (R.size() - 1) * 26 * float(D.ts()) * k) / 2 + 9 * k
	for q in R:
		if c > 0: ui.draw_string(D.font, Vector2(r.position.x + 26 * k, y), q.left(c), HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * float(D.ts()) * k), Color(1, 0.97, 0.90))
		c -= q.length() + 1; y += 26 * float(D.ts()) * k
	if tip_: var e := Vector2(r.end.x - 20 * k, r.end.y - 17 * k + 2.5 * k * sin(tm * 6.0)); ui.draw_colored_polygon(PackedVector2Array([e + Vector2(-7, -5) * k, e + Vector2(7, -5) * k, e + Vector2(0, 5) * k]), YELLOW)

# ---- сонголт, оньсогын нийтлэг хэсэг
var dark := 0.0                # дэлгэцийг харанхуйлах 0..1
var cur := 0                   # гарын сумаар сонгож буй нь
var doc := ""                  # оньсогын үед доод зурваст гарах үг, хэн хэлж байна
var doc_who := "m"; var doc_t := 0.0
func choice_box(i: int) -> Rect2: var k: float = D.u(); var n: int = L_()[4].size(); var w := minf(232 * k, (D.size.x - 60 * k) / n - 14 * k); var r: Rect2 = D.munkh.text_box(); return Rect2(D.size.x / 2 + (i - (n - 1) / 2.0) * (w + 18 * k) - w / 2, r.end.y + 12 * k, w, 48 * k)
func pill(ui: Control, r: Rect2, s: String, sel := false, z := 17) -> void: D.munkh._box(ui, r, Color(0.30, 0.22, 0.08, 0.96) if sel else Color(0.12, 0.16, 0.22, 0.94), Color.WHITE if sel else YELLOW, 3.0 if sel else 2.5, 22); D._text(s, r.get_center(), z)
func say(s: String, w := "m") -> void:   # оньсогын дундах үг: тоглолт зогсохгүй
	doc = s; doc_who = w; doc_t = 0.0; for c in cast(): c.face.hush()
	who_is(w).face.speak(s)
func strip_box() -> Rect2: var k: float = D.u(); var w := minf(D.size.x - 60 * k, 620 * k); return Rect2((D.size.x - w) / 2, D.size.y - 72 * k, w, 58 * k)
func strip(ui: Control) -> void:
	var k: float = D.u(); var r := strip_box(); D.munkh._box(ui, r, Color(0.09, 0.08, 0.09, 0.86), YELLOW, 2.0, 14); var g: Array = TAG[doc_who]; var tag := Rect2(r.position.x + 18 * k, r.position.y - 15 * k, g[2] * k * 0.82, 26 * k); D.munkh._box(ui, tag, g[1], YELLOW, 1.5, 13); D._text(g[0], tag.get_center(), 14)
	var z := 16.0 * minf(float(D.ts()), 1.25); while z > 11.0 and D.font.get_string_size(doc, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x > (r.size.x - 40 * k) * (1.0 if z > 14.0 else 1.9): z -= 0.5
	var L := [doc]
	if D.font.get_string_size(doc, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x > r.size.x - 40 * k:   # хоёр мөр болгоно
		z = maxf(z, 14.0); var W := doc.split(" "); var a := ""; var n := 0; while n < W.size() and D.font.get_string_size(a + W[n], HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x < r.size.x - 40 * k and a.length() < doc.length() * 0.56: a += W[n] + " "; n += 1
		L = [a.strip_edges(), " ".join(W.slice(n))]
	for i in L.size(): D._text(L[i], r.get_center() + Vector2(0, (3 + (i - (L.size() - 1) / 2.0) * z * 1.35) * k), z)
func key_of(ev: InputEventKey) -> String:   # сум, WASD, Enter, E, зай
	if ev.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_E]: return "ok"
	if ev.keycode == KEY_BACKSPACE: return "back"
	var a: String = D.pad.act_of(ev); return {KEY_LEFT: "left", KEY_RIGHT: "right", KEY_UP: "up", KEY_DOWN: "down"}.get(ev.keycode, a if a in ["left", "right", "up", "down"] else "")
func close_to(p: Vector2, P: Array, r: float) -> int:   # дэлгэцийн цэгт хамгийн ойр 3D цэгийн дугаар, r нэгжээс хол бол -1
	var best := r * float(D.u()); var out := -1
	for i in P.size(): if P[i] is Vector3: var l: float = D.at(P[i]).distance_to(p); if l < best: best = l; out = i
	return out
func on_floor(p: Vector2, y: float) -> Vector3:   # дэлгэцийн цэг газрын y өндөр дээр хаана буух
	var q: Vector2 = Vector2(D.size.y - p.y, p.x) if D.side else p; var a: Vector3 = D.cam.project_ray_origin(q); var v: Vector3 = D.cam.project_ray_normal(q); return a + v * ((y - a.y) / minf(v.y, -0.05))
# оньсогын хөдөлдөг эд зүйл: дайсны будалттай (tint, flash), хар хүрээтэй. key нь торны нэр, "_n" нь хүрээгүй хэсэг
const Foe := preload("res://foe.gd")
static var kit := {}
static func mesh_of(file: String) -> Dictionary:
	if not kit.has(file):
		var g: Node3D = load("res://env/%s.glb" % file).instantiate(); var d := {}; for m in g.find_children("*", "MeshInstance3D", true, false): d[String(m.name)] = m.mesh
		g.free(); kit[file] = d
	return kit[file]
func thing(n: String, to: Node3D, file := "nuudel", ink := 0.0045) -> Node3D:
	var M := mesh_of(file); var o := Node3D.new(); to.add_child(o); var all := []; var m := ShaderMaterial.new(); m.shader = Foe._shader("c1.350", Foe.CODE.replace("GAMMA", "1.350")); var l := ShaderMaterial.new(); l.shader = Foe._shader("line", Foe.LINE); l.set_shader_parameter("w", ink); m.next_pass = l; o.set_meta("m", m)
	for k in [n, n + "_n"]:
		if not M.has(k): continue
		var q := MeshInstance3D.new(); q.mesh = M[k]; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var b := m; if k.ends_with("_n"): b = m.duplicate(); b.next_pass = null
		q.material_override = b; o.add_child(q); all.append(b)
	o.set_meta("all", all); o.set_meta("line", l)
	return o
func paint(o: Node3D, flash := 0.0, tint := Vector3.ONE) -> void: for m in o.get_meta("all"): m.set_shader_parameter("flash", flash); m.set_shader_parameter("tint", tint)
func ghost(o: Node3D, g: float) -> void:   # 0 бүтэн .. 1 алга болсон
	o.visible = g < 1.0; o.get_meta("line").set_shader_parameter("gone", g); for m in o.get_meta("all"): m.set_shader_parameter("gone", g)
