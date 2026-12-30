# Мөнх: ойд гуалингийн цаана нуугдаж байна -> ойртоход анх танилцах яриа (docs/ZOHIOL.txt, 2-р хэсэг) -> дараа нь Жангарыг дагаж явна. D = demo.gd
# Ярианы үед тоглоом зогсоно, камер ойртоно. Мөр бүр: [хэн, бичвэр, Жангарын сэтгэл, Мөнхийн сэтгэл, дохио, харц]. Сэтгэлүүд d3/face.gd MOOD-д, дохио GEST-д.
extends Node3D
const M := preload("res://d3/munkh3d.gd")
const F := preload("res://field.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
const LINES := [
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
func begin() -> void:
	state = "talk"; line = -1; mix = 0.0; pos = D.cam.position; D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; D.hero.duck = 0.0; D.bag.toast = []
	if D.hero.armed: D.hero.act("sheath")
	elif D.hero.act_name != "": D.hero.act_name = ""
	aim = D.look + Vector3(0, 0.5, 0); far = D.dist; turn = 0.0; lift = D.tilt; yj = 52.0; ym = -50.0; next()
func who() -> Node3D: return D.hero if line >= 0 and LINES[line][0] == "j" else body
func next() -> void:
	line += 1; t = 0.0; full = false
	if line >= LINES.size(): finish(); return
	var L: Array = LINES[line]; var H: Node3D = D.hero; H.face.hush(); body.face.hush(); H.face.mood = L[2]; body.face.mood = L[3]; rows = _wrap(L[1]); count = L[1].length(); H.gesture(GEST[L[4]] if L[0] == "j" and L[4] != "" else {}); H.hand = OPEN.get(L[4] if L[0] == "j" else "", [0, 0]).duplicate(); if H.armed: H.hand[1] = 1
	H.hands(); body.gesture(GEST[L[4]] if L[0] == "m" and L[4] != "" else {}); body.armed = L[4] == "show" or L[4] == "" and body.armed and LINES[line][0] == "j"
	if L[0] in ["j", "m"]: who().face.speak(L[1])
	else: full = L[0] != "out"
	var aside := {"away": Vector2(3.2, -1.2), "down": Vector2(0, -3.2)}; body.face.look = aside.get(L[5], Vector2(-1.2, 1.0)); H.face.look = Vector2(0, -3.0) if L[5] == "down" else Vector2(1.2, -1.2)
	D.ui.queue_redraw()
func tap(p: Vector2) -> void:
	if skip_box().grow(8 * D.u()).has_point(p): finish(); return
	if t < 0.18 or LINES[line][0] in ["out", "hush"]: return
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
func _wrap(s: String) -> PackedStringArray:
	var out: PackedStringArray = []; var w: float = text_box().size.x - 52 * D.u(); var f := int(19 * float(D.ts()) * D.u()); var cur := ""
	for x in s.split(" "):
		var n: String = x if cur == "" else cur + " " + x
		if D.font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x > w and cur != "": out.append(cur); cur = x
		else: cur = n
	out.append(cur); return out
func text_box() -> Rect2: var k: float = D.u(); var h: float = (92 + 130 * (float(D.ts()) - 1.0)) * k; var w := minf(D.size.x - 120 * k, 640 * k); return Rect2((D.size.x - w) / 2, D.size.y - (20 if not _asks() else 76) * k - h, w, h)
func _asks() -> bool:   # сонголттой мөр: хайрцаг өргөгдөж, товчнууд доор нь багтана, царай халхлахгүй
	if D.flee.on: return D.flee.line >= 0 and D.flee.line < D.flee.seq.size() and D.flee.L_().size() > 6
	for s in D.plays: if s.on: return s.has_method("talking") and s.talking() and s.L_().size() > 4
	return false
func skip_box() -> Rect2: var k: float = D.u(); return Rect2(D.size.x - 148 * k, 16 * k, 92 * k, 36 * k)
func _box(ui: Control, r: Rect2, c: Color, e: Color, w := 2.0, rad := 12.0) -> void: var k: float = D.u(); box.bg_color = c; box.border_color = e; box.set_border_width_all(maxi(1, roundi(w * k))); box.set_corner_radius_all(roundi(rad * k)); box.anti_aliasing = true; ui.draw_style_box(box, r)
func draw(ui: Control) -> void:
	var k: float = D.u(); var s := skip_box(); _box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Алгасах", s.get_center(), 14)
	if line < 0 or line >= LINES.size() or not LINES[line][0] in ["j", "m"]: return
	var L: Array = LINES[line]; var r := text_box(); var j: bool = L[0] == "j"; _box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14)
	var n := "Жангар" if j else ("Мөнх" if line > 6 else "Хүү"); var tag := Rect2(r.position.x + 22 * k if j else r.end.x - 130 * k, r.position.y - 19 * k, 108 * k, 32 * k); _box(ui, tag, Color(0.16, 0.30, 0.62) if j else Color(0.68, 0.36, 0.10), YELLOW, 2.0, 16); D._text(n, tag.get_center(), 17)
	var left: int = count if full else int(who().face.at); var f := int(19 * float(D.ts()) * k); var y := r.position.y + (r.size.y - (rows.size() - 1) * 26 * float(D.ts()) * k) / 2 + 9 * k
	for q in rows:
		if left > 0: ui.draw_string(D.font, Vector2(r.position.x + 26 * k, y), q.left(left), HORIZONTAL_ALIGNMENT_LEFT, -1, f, Color(1, 0.97, 0.90))
		left -= q.length() + 1; y += 26 * float(D.ts()) * k
	if full: var c := Vector2(r.end.x - 20 * k, r.end.y - 17 * k + 2.5 * k * sin(t * 6.0)); ui.draw_colored_polygon(PackedVector2Array([c + Vector2(-7, -5) * k, c + Vector2(7, -5) * k, c + Vector2(0, 5) * k]), YELLOW)
var word := ""; var word_t := 0.0     # явж байхад хэлэх ганц өгүүлбэр: тоглолт зогсохгүй
func bark(s: String) -> void: word = s; word_t = 0.0; body.face.mood = "wow"; body.face.speak(s)
func murmur(ui: Control) -> void:
	if word == "": return
	var k: float = D.u(); var z := 15.0; var w: float = D.font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k)).x + 34 * k; var p: Vector2 = D.at(body.position + Vector3(0, 1.12, 0)) if not D.cam.is_position_behind(body.position) else Vector2(D.size.x / 2, D.size.y * .6)
	var c := Vector2(clampf(p.x, w / 2 + 12 * k, D.size.x - w / 2 - 12 * k), clampf(p.y - 14 * k, 120 * k, D.size.y - 128 * k)); var a := minf(1.0, minf(word_t * 6.0, (2.0 + word.length() * .055 - word_t) * 4.0))
	_box(ui, Rect2(c - Vector2(w / 2, 17 * k), Vector2(w, 34 * k)), Color(0.09, 0.08, 0.09, 0.88 * a), Color(YELLOW, a), 2.0, 15); D._text(word, c, z, Color(1, .97, .9, a))
func mark() -> void:   # нуугдаж байхад толгой дээр нь
	if state != "hide" or D.trans >= 0.0 or not D.ehlel.fought: return
	var to: Vector3 = body.position - D.hero.position; if to.length() < 7.0 and not D.cam.is_position_behind(body.position): D._text("!", D.at(body.position + Vector3(0, 0.92 + 0.04 * sin(Time.get_ticks_msec() * 0.005), 0)), 26, YELLOW)
