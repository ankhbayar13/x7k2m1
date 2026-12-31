# Мөнх: ойд гуалингийн цаана нуугдаж байна -> ойртоход анх танилцах яриа (docs/ZOHIOL.txt, 2-р хэсэг) -> дараа нь Жангарыг дагаж явна. D = demo.gd
# Ярианы үед тоглоом зогсоно, камер ойртоно. Мөр бүр: [хэн, бичвэр, Жангарын сэтгэл, Мөнхийн сэтгэл, дохио, харц]. Сэтгэлүүд d3/face.gd MOOD-д, дохио GEST-д.
extends Node3D
const M := preload("res://d3/munkh3d.gd")
const F := preload("res://field.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
const Yaria := preload("res://yaria.gd")
var LINES := Yaria.fix(SAID)
const SAID := [
	["m", "Ойртож болохгүй! Би… би хаздаг шүү!", "wow", "scared", "guard", ""],
	["j", "Би чамд муу юм хийхгүй.", "kind", "scared", "open", ""],
	["m", "Мангас ч бас тэгж хэлсэн.", "kind", "doubt", "guard", ""],
	["j", "Мангас ярьдаг юм уу?", "wow", "doubt", "", ""],
	["m", "…Үгүй л дээ.", "kind", "shy", "", "away"],
	["out", "", "smile", "bold", "", ""],                       # Жангар инээмсэглэнэ, Мөнх хонгилоос гарна
	["j", "Намайг Жангар гэдэг. Нутгийнхнаа хайж явна.", "kind", "calm", "chest", ""],
	["m", "Намайг Мөнх. Ээж, аавыг минь бас аваад явсан.", "sad", "sad", "", "down"],
	["hush", "", "sad", "sad", "", "down"],                     # хоёул чимээгүй болно
	["m", "Чи замаа мэдэхгүй. Би мэднэ. Миний аав анчин. Энэ ойн жим бүрээр хамт явсан.", "kind", "bold", "self", ""],
	["j", "Тэр чавх чинь юу вэ?", "wow", "calm", "point", ""],
	["m", "Аав хийж өгсөн. Мангасын духыг ч онож чадна шүү!", "kind", "smile", "show", ""],
	["j", "Оносон уу?", "smile", "wow", "", ""],
	["m", "…Дөхсөн.", "smile", "shy", "", "away"],
	["j", "За, чи замаа заа. Би урд нь тулалдъя.", "happy", "happy", "open", ""],
	["m", "Явъя!", "laugh", "laugh", "cheer", ""]]
const GEST := {   # яс -> өнцөг. Баруун гар нь Жангарын, зүүн гар нь Мөнхийн камерт ойр
	"guard": {"uarmL": Vector3(-62, 0, 14), "farmL": Vector3(-88, 0, 0), "handL": Vector3(-30, 0, 0), "uarmR": Vector3(-56, 0, -14), "farmR": Vector3(-92, 0, 0), "handR": Vector3(-30, 0, 0), "chest": Vector3(-7, 0, 0)},
	"open": {"uarmL": Vector3(-22, 0, 20), "farmL": Vector3(-46, 0, 0), "uarmR": Vector3(-30, 0, -20), "farmR": Vector3(-52, 0, 0)},
	"chest": {"uarmR": Vector3(-20, 50, -10), "farmR": Vector3(-96, 0, 0), "chest": Vector3(-3, 0, 0)},
	"self": {"uarmL": Vector3(-18, -50, 10), "farmL": Vector3(-94, 0, 0), "chest": Vector3(-6, 0, 0)},
	"point": {"uarmR": Vector3(-58, 6, -6), "farmR": Vector3(-22, 0, 0)},
	"show": {"uarmR": Vector3(-62, 26, -4), "farmR": Vector3(-66, 0, 0), "handR": Vector3(14, 0, 0), "chest": Vector3(-5, 0, 0)},
	"cheer": {"uarmL": Vector3(-168, 0, 12), "farmL": Vector3(-16, 0, 0), "chest": Vector3(-8, 0, 0)}}
const OPEN := {"open": [2, 2], "chest": [0, 2], "point": [0, 2]}   # Жангарын гарын хэлбэр [зүүн, баруун]
const FAR := 0.85                    # дагах зай
var D: Node
var body: Node3D
var state := "hide"                  # hide, talk, follow, away (хүмүүсийг авч явсан: ard.gd)
var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var count := 0
var yj := 0.0; var ym := 0.0         # хоёрын эргэх зүг
var aim := Vector3.ZERO; var far := 2.6; var turn := 0.0; var lift := 0.0   # ярианы камер
var pos := Vector3.ZERO; var mix := 0.0
var trail: Array = []; var run := Vector3.ZERO; var lost := 0.0; var yaw := 0.0; var hop := 0.0; var hv := 0.0
var box := StyleBoxFlat.new()

func _ready() -> void:
	body = M.new(); add_child(body); body.set_process(false); body.land = F.height; _hide()
	for m in body.part: _share(body.part[m], D.hero.part.get(m, D.hero.part.body))
func _share(a: MeshInstance3D, b: MeshInstance3D) -> void:   # шэйдэрийг дахин хөрвүүлэхгүй
	var x: ShaderMaterial = a.material_override; var y: ShaderMaterial = b.material_override
	if x.shader.code == y.shader.code: x.shader = y.shader
	if x.next_pass and y.next_pass: x.next_pass.shader = y.next_pass.shader
func at(q: Vector2) -> Vector3: return Vector3(q.x, F.height(q.x, q.y), q.y)
func _hide() -> void: state = "hide"; body.position = at(F.MUNKH_SPOT); yaw = -70.0; body.rotation_degrees.y = yaw; body.duck = 0.85; body.face.mood = "scared"; body.face.snap()
func talking() -> bool: return state == "talk"
func keep() -> Dictionary: return {"met": state in ["follow", "away"]}
func restore(d: Dictionary) -> void:
	if not d.get("met", false): return
	state = "follow"; line = -1; body.duck = 0.0; body.armed = false; body.gesture({}); body.tip = Vector3.ZERO; body.face.mood = "happy"; body.face.look = Vector2.ZERO; body.face.snap(); body.position = D.field.move(D.hero.position - D.hero.global_basis.z * 0.75, D.hero.position.y); trail = [body.position]; run = Vector3.ZERO; lost = 0.0
	yaw = D.yaw; body.rotation_degrees.y = yaw; body.spr.clear()

# ---- тоглоомын кадр бүрд (хэсэх үед)
func step(d: float) -> void:
	if word != "": word_t += d; D.ui.queue_redraw(); if word_t > 2.0 + word.length() * .055 or state != "follow": word = ""; body.face.hush()
	if state == "hide":
		var to: Vector3 = D.hero.position - body.position; var r := Vector2(to.x, to.z).length(); if r > 14.0: return
		body.duck = lerpf(0.85, 0.35, smoothstep(2.6, 4.5, r)); body.face.look = Vector2(clampf(-to.x, -2.0, 2.0), 0); body.vel = 0.0; body.rotation.y = lerp_angle(body.rotation.y, atan2(to.x, to.z), 1.0 - exp(-d * 4.0)); body.step(d)
		if r < 1.7 and D.ehlel.fought and D.trans < 0.0 and D.spot.is_empty() and D.hero.lift < 0.02 and not D.hero.act_name in ["roll", "flip", "hop", "vault"] and absf(to.y) < 0.6: begin()
	elif state == "follow": _follow(d)
var on: bool: get = talking         # demo.gd _run
var hurry := false
func begin() -> void:
	state = "talk"; line = -1; mix = 0.0; pos = D.cam.position; D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; D.hero.duck = 0.0; D.bag.hush()
	if D.hero.armed: D.hero.act("sheath")
	elif D.hero.act_name != "": D.hero.act_name = ""
	aim = D.look + Vector3(0, 0.5, 0); far = D.dist; turn = 0.0; lift = D.tilt; yj = 52.0; ym = -50.0; next()
func who() -> Node3D: return D.hero if line >= 0 and LINES[line][0] == "j" else body
func next() -> void:
	line += 1; t = 0.0; full = false; hurry = false
	if line >= LINES.size(): finish(); return
	var L: Array = LINES[line]; var H: Node3D = D.hero; H.face.hush(); body.face.hush(); H.face.mood = L[2]; body.face.mood = L[3]; rows = _wrap(L[1]); count = L[1].length(); H.gesture(GEST[L[4]] if L[0] == "j" and L[4] != "" else {}); H.hand = OPEN.get(L[4] if L[0] == "j" else "", [0, 0]).duplicate(); if H.armed: H.hand[1] = 1
	H.hands(); body.gesture(GEST[L[4]] if L[0] == "m" and L[4] != "" else {}); body.armed = L[4] == "show" or L[4] == "" and body.armed and LINES[line][0] == "j"
	if L[0] in ["j", "m"]: who().face.speak(L[1])
	else: full = L[0] != "out"
	var aside := {"away": Vector2(3.2, -1.2), "down": Vector2(0, -3.2)}; body.face.look = aside.get(L[5], Vector2(-1.2, 1.0)); H.face.look = Vector2(0, -3.0) if L[5] == "down" else Vector2(1.2, -1.2)
	D.ui.queue_redraw()
func tap(_p: Vector2) -> void:
	if LINES[line][0] in ["out", "hush"]: hurry = true; return
	if t < .1: return
	if not full: who().face.hush(); full = true
	else: next()
func finish() -> void:
	var H: Node3D = D.hero; state = "follow"; line = -1; H.face.hush(); body.face.hush(); H.face.mood = "calm"; body.face.mood = "happy"; H.face.look = Vector2.ZERO; body.face.look = Vector2.ZERO; H.gesture({}); H.hand = [0, 1 if H.armed else 0]; H.hands(); body.gesture({}); H.tip = Vector3.ZERO; body.tip = Vector3.ZERO; body.armed = false; body.duck = 0.0
	H.position = at(F.TALK_J); body.position = at(F.TALK_M); yaw = ym; D.yaw = yj; H.vel = 0.0; H.turn = 0.0; trail = [body.position]; run = Vector3.ZERO; D.peace = maxf(D.peace, 2.5); D.look = H.position; D.bag.say("", "Мөнх чамтай хамт явна"); D.ui.queue_redraw()
func act(d: float) -> void:   # ярианы үед demo.gd _process-оос зөвхөн энэ ажиллана
	t += d; mix = minf(1.0, mix + d / 0.8); var L: Array = LINES[line]; var H: Node3D = D.hero; var out := line > 5
	_go(H, at(F.TALK_J), yj, d, 1.1); D.yaw = H.rotation_degrees.y
	if L[0] == "out":
		body.duck = move_toward(body.duck, 0.0, d * 2.2); if t > 0.45: _go(body, at(F.TALK_M), ym, d, 0.75)
		if t > 2.3 or t > 0.7 and body.position.distance_to(at(F.TALK_M)) < 0.03 and body.vel < 0.05: next(); return
	else: body.duck = move_toward(body.duck, 0.0 if out else (0.85 if line < 1 else (0.60 if line < 3 else 0.40)), d * 2.0); _go(body, at(F.TALK_M if out else F.MUNKH_SPOT), ym, d, 0.75)
	if L[0] == "hush" and t > 1.5: next(); return
	if L[0] in ["j", "m"] and not full and not who().face.talking: full = true
	# толгой: бие биеэ харна (Жангар доош, Мөнх дээш), ярихдаа зөөлөн дохино
	var s: Node3D = who(); var n: float = 2.6 * sin(s.face.at * 0.85) if s.face.talking else 0.0; var down := 10.0 if L[5] == "down" else 0.0; var a := 1.0 - exp(-d * 8.0)
	H.tip = H.tip.lerp(Vector3(9.0 + down * 0.6 + (n if s == H else 0.0), -8.0, 0.0), a); body.tip = body.tip.lerp(Vector3(-10.0 + down * 1.9 + (n if s == body else 0.0) + body.duck * 6.0, 30.0 if L[5] == "away" else 8.0, 7.0 if L[3] == "shy" else 0.0), a)
	H.step(d); body.step(d); _camera(d); D.ui.queue_redraw()
func _go(n: Node3D, to: Vector3, face: float, d: float, v: float) -> void:   # цэг рүү алхаж очоод зүгээ олно
	var w := to - n.position; w.y = 0.0; var r := w.length(); var go := r > 0.03; var y: float = rad_to_deg(atan2(w.x, w.z)) if go and r > 0.12 else face; var old: float = n.rotation_degrees.y; n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(y), 1.0 - exp(-d * 9.0)); n.turn = wrapf(n.rotation_degrees.y - old, -180, 180) / maxf(d, 0.001)
	if go: var s := minf(r, v * d); n.position += w / r * s; n.position.y = F.height(n.position.x, n.position.z); n.vel = v / n.zoom
	else: n.vel = move_toward(n.vel, 0.0, d * 6.0)
func _camera(d: float) -> void:
	var a: Vector3 = at(F.TALK_J); var b: Vector3 = at(F.TALK_M if line > 5 else F.MUNKH_SPOT); var jang: bool = who() == D.hero; var L: Array = LINES[line]; var both: bool = L[0] in ["out", "hush"] or line == LINES.size() - 1
	var x := 0.5 if both else (0.30 if jang else 0.88); var k := 1.0 - exp(-d * 3.2); var y: float = 0.66 if both else (0.74 if jang else 0.67 - 0.16 * body.duck)
	aim = aim.lerp(a.lerp(b, x) + Vector3(0, y, 0), k); far = lerpf(far, 2.75 if both else (2.05 if jang else 1.84 - 0.22 * body.duck), k); turn = lerpf(turn, 0.0 if both else (15.0 if jang else -17.0), k); lift = lerpf(lift, 7.0, k)
	var z := Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); var c: Camera3D = D.cam; var w := aim - z.y * far * 0.052; pos = w + z.z * far; pos.y = maxf(pos.y, F.base(pos.x, pos.z) + 0.25); c.position = pos; c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = lift; D.dist = far; D.field.follow(D.hero.position + Vector3(0, 0.5, 0), pos)

# ---- дагаж явах: Жангарын мөрөөр, саадыг тойрно. Хаднаас гарвал хэсэг хүлээгээд араас нь гарч ирнэ
func _follow(d: float) -> void:
	var H: Node3D = D.hero; var h: Vector3 = H.position; var p := body.position
	if trail.is_empty() or Vector2(h.x - trail[-1].x, h.z - trail[-1].z).length() > 0.14: trail.append(h)
	for i in range(trail.size() - 1, 0, -1): if Vector2(trail[i].x - p.x, trail[i].z - p.z).length() < 0.30: trail = trail.slice(i); break   # мөрийн хамгийн сүүлийн ойр цэгээс үргэлжлүүлнэ
	if Vector2(h.x - p.x, h.z - p.z).length() < 1.1: trail = [h]   # Жангар буцаж ирвэл хуучин мөрөөр тойрохгүй
	if trail.size() > 90: trail.pop_front()
	var to := h - p; to.y = 0.0; var gap := to.length(); var g: Vector3 = trail[0] - p; g.y = 0.0; var v := Vector3.ZERO; var up: bool = absf(h.y - p.y) > 0.7
	if gap > FAR: v = (g.normalized() if g.length() > 0.05 else to.normalized()) * clampf((gap - FAR) * 3.4 + 0.25, 0.0, 2.9 if gap < 2.4 else 3.3)
	elif gap < 0.42 and gap > 0.001: v = -to / gap * 0.8   # зам тавьж өгнө
	run = run.move_toward(v, d * 9.0); var was := p; body.position = D.field.move(p + run * d, p.y); var real := (body.position - was) * Vector3(1, 0, 1) / maxf(d, 0.001)
	lost = lost + d if gap > 5.5 or up and D.spot.is_empty() or v.length() > 0.5 and real.length() < 0.12 and gap > 1.6 else 0.0
	if lost > 1.6 and D.spot.is_empty() and H.lift < 0.02 and H.act_name != "vault":
		lost = 0.0; var b: Vector3 = H.global_basis.z; for i in 8:
			var q: Vector3 = D.field.move(h - b.rotated(Vector3.UP, i * PI / 4) * 0.75, h.y); if q.distance_to(h) > 0.5 and absf(q.y - h.y) < 0.4: body.position = q; hop = 0.35; hv = 0.0; run = Vector3.ZERO; trail = [q]; break
	if hop > 0.0: hv -= 9.6 * d; hop = maxf(0.0, hop + hv * d)
	body.lift = hop / body.zoom; body.rise = hv; body.duck = move_toward(body.duck, 1.0 if D.low and gap < 1.6 else 0.0, d * 5.0)
	var still := real.length() < 0.08; if not still: yaw = rad_to_deg(atan2(real.x, real.z))
	elif gap < 2.5: yaw = rad_to_deg(atan2(to.x, to.z))
	var old: float = body.rotation_degrees.y; body.rotation.y = lerp_angle(body.rotation.y, deg_to_rad(yaw), 1.0 - exp(-d * (11.0 if not still else 4.0))); body.turn = wrapf(body.rotation_degrees.y - old, -180, 180) / maxf(d, 0.001); body.vel = lerpf(body.vel, real.length() / body.zoom, 1.0 - exp(-d * 14.0)); body.tip = body.tip.lerp(Vector3(-9, 0, 0) if still else Vector3.ZERO, 1.0 - exp(-d * 5.0)); body.step(d)

# ---- бичвэр
func _wrap(s: String) -> PackedStringArray: return D.uge.wrap(s)
func text_box() -> Rect2: return D.uge.box(_asks())
func _asks() -> bool:   # сонголттой мөр: хайрцаг өргөгдөж, товчнууд доор нь багтана, царай халхлахгүй
	if D.flee.on: return D.flee.line >= 0 and D.flee.line < D.flee.seq.size() and D.flee.L_().size() > 6
	for s in D.plays: if s.on: return s.has_method("talking") and s.talking() and s.L_().size() > 4
	return false
func skip_box() -> Rect2:   # оньсогын «Гарах»
	var k: float = D.u(); return Rect2(D.size.x - 148 * k, 16 * k, 92 * k, 36 * k)
func _box(ui: Control, r: Rect2, c: Color, e: Color, _w := 2.0, _rad := 12.0) -> void: D.bi.soft(ui, r, c, 1.0, e.a > 0.0)   # тоглолтын самбар: хүрээгүй (bichees.gd)
func _frame(ui: Control, r: Rect2, c: Color, e: Color, w := 2.0, rad := 12.0) -> void: var k: float = D.u(); box.bg_color = c; box.border_color = e; box.set_border_width_all(maxi(1, roundi(w * k))); box.set_corner_radius_all(roundi(rad * k)); box.anti_aliasing = true; ui.draw_style_box(box, r)
func draw(ui: Control) -> void:
	if line < 0 or line >= LINES.size() or not LINES[line][0] in ["j", "m"]: return
	var L: Array = LINES[line]; var j: bool = L[0] == "j"
	D.uge.talk(ui, text_box(), "Жангар" if j else ("Мөнх" if line > 6 else "Хүү"), Color(0.16, 0.30, 0.62) if j else Color(0.68, 0.36, 0.10), j, rows, L[1].length() if full else int(who().face.at), full, t)
var word := ""; var word_t := 0.0     # явж байхад хэлэх ганц өгүүлбэр: тоглолт зогсохгүй
func bark(s: String) -> void: s = Yaria.text(s); word = s; word_t = 0.0; body.face.mood = "wow"; body.face.speak(s)
func murmur(ui: Control) -> void: if word != "": low(ui, word, minf(1.0, minf(word_t * 6.0, (2.0 + word.length() * .055 - word_t) * 4.0)), true)
func low(ui: Control, s: String, a: float, play := false) -> void:   # дэлгэцийн хамгийн доод зүүн буланд, хүрээгүй алтан мөр, зүүн талд нь монгол бичиг. play: joystick, товчнуудыг тойрно, эрхий хуруунд дарагдахгүй
	if a <= .01: return
	var k: float = D.u(); var x := 40 * k; var y: float = D.size.y - 23 * k; var m: String = D.uge.script_(s); var Q := []; var e := 0.0; var stop: float = D.size.x - 40 * k
	if play and not D.pad.keys:
		var C: Array = [[D.pad.home(), D.pad.base_r()]]; var L: Dictionary = D.buttons(); for b in L: C.append(L[b])
		C.sort_custom(func(p, q): return p[0].x - p[1] < q[0].x - q[1]); for c in C: if c[0].y + c[1] > y - 16 * k and c[0].x - c[1] < x + 150 * k: x = maxf(x, c[0].x + c[1] + 12 * k)
		for c in C: if c[0].y + c[1] > y - 34 * k and c[0].x - c[1] > x: stop = minf(stop, c[0].x - c[1] - 8 * k)
	if m != "": Q = D.uge.columns(m, 80 * k, 118 * k, 13.0); e = Q[0].size() * int(float(Q[1]) * k) * D.uge.PITCH + 12 * k
	var z := 18.0; var n: float = D.bi.wide("Мөнх", 13) + 9 * k; var room: float = stop - x - e - n; var w: float = D.bi.wide(s, z); var R := [s]
	if w > room:   # хоёр мөр: тэнцүү хуваана
		var P := s.split(" "); var best := INF; for i in range(1, P.size()): var a_ := " ".join(P.slice(0, i)); var b_ := " ".join(P.slice(i)); var m_: float = maxf(D.bi.wide(a_, 17.0), D.bi.wide(b_, 17.0)); if m_ < best: best = m_; R = [a_, b_]
		z = 17.0 * minf(1.0, room / best) if R.size() > 1 else maxf(12.0, z * room / w); w = 0.0; for q in R: w = maxf(w, D.bi.wide(q, z))
	var up: float = (R.size() - 1) * 21 * k
	D.bi.band(ui, Rect2(x - 10 * k, y - 15 * k - up, (e + n + w) * 1.12 + 20 * k, 30 * k + up), Color(D.bi.DARK, .74 * a))
	if m != "":
		var h := 0.0; for c in Q[0]: h = maxf(h, c[-1][0] + D.uge.tall(c[-1][1], int(float(Q[1]) * k)))
		D.bi.glow(ui, Vector2(x + e / 2 - 6 * k, y + 8 * k - h / 2), maxf(e, h * .72), Color(D.bi.DARK, .62 * a)); D.uge.bichig(ui, Q, x, y + 10 * k - h, 999, a)
	D.bi.text(ui, "Мөнх", Vector2(x + e, y + 1 * k - up), 13, Color(1.0, .66, .36, a), -1); for i in R.size(): D.bi.text(ui, R[i], Vector2(x + e + n, y - up + i * 21 * k), z, Color(1, .97, .9, a), -1)
func mark() -> void:   # нуугдаж байхад толгой дээр нь
	if state != "hide" or D.trans >= 0.0 or not D.ehlel.fought: return
	var to: Vector3 = body.position - D.hero.position; if to.length() < 7.0 and not D.cam.is_position_behind(body.position): D._text("!", D.at(body.position + Vector3(0, 0.92 + 0.04 * sin(Time.get_ticks_msec() * 0.005), 0)), 26, YELLOW)
