# Ярианы үзэгдлийн суурь: road.gd (ойн зах), signs.gd (тэмдэг, суудал, исгэрээ) үүнээс удамшина. D = demo.gd
# play дахь мөр: [хэн, бичвэр, {хэн: сэтгэл}, ярьж буй хүний дохио]. хэн: j Жангар, m Мөнх, h Хонгор, s Алтанцээж, w эмэгтэй, hush чимээгүй.
# Удамшигч нь: who_is(k) дүр, stage(d) байрлал хөдөлгөөн, view() камер [хараа, зай, эргэлт, налуу], closed(n) дууссаны дараа.
extends Node3D
const F := preload("res://field.gd")
const H3 := preload("res://d3/hongor3d.gd")
const T3 := preload("res://d3/tseej3d.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
const TAG := {"j": ["Жангар", Color(0.16, 0.30, 0.62), 108.0], "m": ["Мөнх", Color(0.68, 0.36, 0.10), 108.0], "h": ["Хонгор", Color(0.62, 0.13, 0.11), 112.0], "s": ["Алтанцээж", Color(0.13, 0.36, 0.24), 142.0], "w": ["Аврагдсан эмэгтэй", Color(0.20, 0.38, 0.30), 196.0]}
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
	for k in ["j", "m", "h", "s"]:
		var n: Node3D = who_is(k); if not n in cast(): continue
		var G: Dictionary = {"h": H3.POSE, "s": T3.POSE}.get(k, D.munkh.GEST); n.gesture(G[l[3]] if l[0] == k and G.has(l[3]) else {})
	D.hero.hand = [2, 2] if l[0] == "j" and l[3] != "" else [0, 0]; D.hero.hands(); rows = D.munkh._wrap(l[1]); if l[0] != "hush": who_is(l[0]).face.speak(l[1])
	started(l); D.ui.queue_redraw()
func finish() -> void:   # дууссан, эсвэл алгассан
	var n := scene; for c in cast(): c.face.hush(); c.tip = Vector3.ZERO; c.face.look = Vector2.ZERO; c.gesture({})
	line = -1; play = []; D.hero.hand = [0, 1 if D.hero.armed else 0]; D.hero.hands(); D.hero.face.mood = "calm"; if pair(): D.munkh.body.face.mood = "happy"
	closed(n)
func leave() -> void:   # тоглогчид удирдлагыг буцаана
	var H: Node3D = D.hero; var M: Node3D = D.munkh; on = false; scene = ""; H.vel = 0.0; H.position = D.field.solve(H.position); D.yaw = H.rotation_degrees.y; H.spr.clear()
	if pair(): M.body.position = D.field.solve(M.body.position); M.yaw = M.body.rotation_degrees.y; M.trail = [H.position]; M.run = Vector3.ZERO; M.body.spr.clear()
	D.look = H.position; D.peace = maxf(D.peace, 2.5); D.ui.queue_redraw()
func skip() -> void: finish()
func tap(p: Vector2) -> void:
	if D.munkh.skip_box().grow(8 * D.u()).has_point(p): skip(); return
	if not talking() or t < 0.2 or L_()[0] == "hush": return
	if not full: full = true; who_is(L_()[0]).face.hush()
	else: next()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo: tap(D.munkh.skip_box().get_center() if ev.keycode == KEY_ESCAPE else Vector2.ZERO)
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
	var z := Basis.from_euler(Vector3(deg_to_rad(-up), deg_to_rad(r), 0)); var c: Camera3D = D.cam; c.position = a - z.y * f * (0.05 if talking() else 0.0) + z.z * f; c.position.y = maxf(c.position.y, F.base(c.position.x, c.position.z) + 0.25); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = up; D.dist = f; D.field.follow(D.hero.position + Vector3(0, 0.5, veil), c.position)

# ---- зурах
func draw(ui: Control) -> void: _skip(ui); if talking(): speech(ui)
func _skip(ui: Control) -> void: var k: float = D.u(); var N: Node3D = D.munkh; var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Алгасах", s.get_center(), 14)
func speech(ui: Control) -> void:
	var l := L_(); if l[1] == "": return
	box(ui, TAG[l[0]], l[0] == "j", rows, l[1].length() if full else int(who_is(l[0]).face.at), full, t)
func box(ui: Control, g: Array, left: bool, R: PackedStringArray, c: int, tip_: bool, tm: float) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; var r: Rect2 = N.text_box(); N._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var tag := Rect2(r.position.x + 22 * k if left else r.end.x - (22 + g[2]) * k, r.position.y - 19 * k, g[2] * k, 32 * k); N._box(ui, tag, g[1], YELLOW, 2.0, 16); D._text(g[0], tag.get_center(), 17); var y := r.position.y + (r.size.y - (R.size() - 1) * 26 * float(D.ts()) * k) / 2 + 9 * k
	for q in R:
		if c > 0: ui.draw_string(D.font, Vector2(r.position.x + 26 * k, y), q.left(c), HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * float(D.ts()) * k), Color(1, 0.97, 0.90))
		c -= q.length() + 1; y += 26 * float(D.ts()) * k
	if tip_: var e := Vector2(r.end.x - 20 * k, r.end.y - 17 * k + 2.5 * k * sin(tm * 6.0)); ui.draw_colored_polygon(PackedVector2Array([e + Vector2(-7, -5) * k, e + Vector2(7, -5) * k, e + Vector2(0, 5) * k]), YELLOW)
