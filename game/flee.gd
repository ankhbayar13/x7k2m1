# Урт цагаан мангас ялагдаад зугтах үзэгдэл (docs/ZOHIOL.txt, 4): өвдөг сөгдөнө -> сэлмийг таньж хөшинө -> Сонголт 2 (буулгах, цохих) -> заналхийлнэ -> хар мананд алга болно -> Мөнх, Жангар хоёрын үг. D = demo.gd
# Тулааны талбар дээр болно. Мөнхтэй уулзаагүй бол түүний мөр байхгүй. Сонголт нь spared-д хадгалагдана: шийдмийн ховил (foe_boss.gd notch), сүүлийн үзэгдэл үүнийг харна. Мөр: [хэн, бичвэр, Жангарын сэтгэл, Мөнхийн сэтгэл, боссын поз, Мөнх/Жангарын дохио, сонголт]
extends Node3D
const YELLOW := Color(1.0, 0.85, 0.47)
const SAY := {
	"weak": ["b", "Миний хүч сэргээгүй л байна…", "calm", "scared", "kneel", ""],
	"glint": ["hush", "", "wow", "wow", "kneel", ""],            # сэлмийн ир нэг агшин алтан гэрлээр гялсхийнэ, мангас хөшиж ухарна
	"sword": ["b", "Тэр сэлэм…", "wow", "wow", "recoil", "", ["Сэлмээ буулгах", "Дахин цохих"]],   # Сонголт 2
	# буулгах
	"lower": ["hush", "", "calm", "wow", "bow", ""],
	"why": ["b", "Яагаад цохихгүй байгаа юм бэ?", "calm", "wow", "bow", ""],
	"fell": ["j", "Чи хэдийнэ унасан.", "calm", "calm", "bow", ""],
	"mute": ["hush", "", "calm", "calm", "bow", ""],
	# цохих
	"cut": ["hush", "", "bold", "wow", "guard", ""],
	"never": ["b", "Үүнийг чинь би мартахгүй!", "bold", "scared", "rage", ""],
	"threat": ["b", "Энэ удаа чи азтай байлаа, хүү минь. Дараа би чамайг иднэ!", "wow", "scared", "threat", ""],
	"fog": ["fog", "", "wow", "scared", "leave", ""],
	"back": ["m", "Тэр… буцаж ирэх үү?", "calm", "scared", "gone", ""],
	"come": ["j", "Ирэг. Би бэлэн байна.", "bold", "wow", "gone", ""],
	"doubt": ["t", "Надаас биш, сэлмээс айсан. Яагаад?", "sad", "calm", "gone", "show"]}   # t: Жангарын дотоод бодол, ам хөдлөхгүй
const START := ["weak", "glint", "sword"]
const SPARE := ["lower", "why", "fell", "mute"]
const CUT := ["cut", "never"]
const END := ["threat", "fog", "back", "come", "doubt"]
const HUSH := {"glint": 1.9, "lower": 1.5, "mute": 1.8, "cut": 1.7}
const GAP := 2.45                    # ярих үеийн зай
var D: Node
var on := false; var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var pair := false
var spared := -1                     # Сонголт 2: 1 буулгасан, 0 дахин цохисон, -1 хараахан сонгоогүй
var seq: Array = []; var cur := 0; var jolt := 0.0; var hold := 0.0; var hit_ := false; var near := 0.0   # near: цохихоор ойртсон зай
var way := 1.0                       # босс -> Жангар чиг
var hx := 0.0; var aim := Vector3.ZERO; var far := 8.0; var turn := 0.0; var lift := 13.0
var puffs: Array = []
var smoke: ShaderMaterial; var ball := SphereMesh.new()

func _ready() -> void:
	ball.radius = 0.5; ball.height = 1.0; ball.radial_segments = 22; ball.rings = 11
	smoke = D._mat("shader_type spatial; render_mode unshaded; varying vec3 n; void vertex(){ n = NORMAL; VERTEX *= 1. + .06 * sin(VERTEX.y * 13. + TIME * 3.) + .05 * sin(VERTEX.x * 15. - TIME * 4.); } void fragment(){ float l = smoothstep(-.1, .1, dot(normalize(n), normalize(vec3(-.42, .62, .66))) - .25); float r = pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 2.5); ALBEDO = mix(vec3(.020, .011, .042), vec3(.085, .050, .155), l) + vec3(.24, .14, .46) * r; }")
func keep() -> Dictionary: return {"spared": spared}
func restore(d: Dictionary) -> void: spared = int(d.get("spared", -1)); D.foes.all[-2].notch(spared == 0)
func L_() -> Array: return SAY[seq[line]]
func at_() -> String: return seq[line]
func asks() -> bool: return line >= 0 and L_().size() > 6 and full
func pick(i: int) -> void: spared = 1 - i; D.duu.play("tick", .8); seq = START + (SPARE if spared else CUT) + END.filter(func(q): return pair or SAY[q][0] != "m"); next()
func start() -> bool:   # ялсны дараа demo.gd _battle дуудна
	if D.mob.kind != "boss" or D.mhp > 0.0: return false
	on = true; line = -1; seq = START.duplicate(); near = 0.0; hit_ = false; jolt = 0.0; hold = 0.0; cur = 0; var H: Node3D = D.hero; var m: Node3D = D.mob; var M: Node3D = D.munkh; pair = D.sling.on; way = signf(H.position.x - m.position.x); if way == 0.0: way = -1.0
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; H.duck = 0.0; H.lift = 0.0; H.act_name = ""; D.foes.s = way; aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = 13.0; hx = clampf(m.position.x + way * GAP, -D.foes.half - 0.6, D.foes.half + 0.6)
	if pair: D.sling._drop(); D.sling._clear(); var b: Node3D = M.body; b.gesture({}); b.armed = false; b.lift = 0.0; b.duck = 0.0; b.turn = 0.0; b.spr.clear()   # sling.gd түүнийг талбарт авчирсан, буцаахыг нь ч хийнэ
	next(); return true
func next() -> void:
	line += 1; t = 0.0; full = false; hit_ = false
	if line >= seq.size(): finish(); return
	var L: Array = L_(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.face.hush(); B.face.hush(); H.face.mood = L[2]; H.face.look = Vector2(1.2, 2.0 if L[0] == "b" else -1.2); B.face.look = Vector2(-1.2, 1.6); rows = D.munkh._wrap(L[1]); if pair: B.face.mood = L[3]
	H.gesture(D.munkh.GEST[L[5]] if L[5] != "" else {}); if D.mob.act != L[4]: D.mob.play(L[4])
	match at_():
		"lower": H.act("sheath")
		"threat": near = 0.0
		"never": jolt = 1.0; D.duu.play("growl", 1.0)
	if L[0] == "j": H.face.speak(L[1])
	elif L[0] == "m": B.face.speak(L[1])
	D.ui.queue_redraw()
func finish() -> void:
	on = false; line = -1; var H: Node3D = D.hero; H.face.hush(); H.face.mood = "calm"; H.face.look = Vector2.ZERO; H.gesture({}); H.tip = Vector3.ZERO; D.power.burst = 0.0; D.mob.jaw = 0.0; D.mob.play("gone"); wipe()
	if pair: D.munkh.body.face.hush()
	D.shift(D._leave)
func tap(p: Vector2) -> void:
	if D.munkh.skip_box().grow(8 * D.u()).has_point(p):   # алгасах: сонгоогүй бол сонголт руу нь
		if spared_() or asks(): if spared_(): finish(); return
		line = seq.find("sword") - 1; next(); full = true; return
	if asks():
		for i in 2: if choice_box(i).grow(6 * D.u()).has_point(p): pick(i); return
		return
	if t < 0.25 or L_()[0] in ["fog", "hush"]: return
	if not full: full = true; D.hero.face.hush(); D.munkh.body.face.hush()
	else: next()
func spared_() -> bool: return seq.size() > START.size()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k: String = D.gol.key_of(ev); if asks() and ev.keycode != KEY_ESCAPE:
			if k in ["left", "right"]: cur = 1 - cur; D.ui.queue_redraw()
			elif k == "ok": pick(cur)
			elif ev.keycode in [KEY_1, KEY_2]: pick(ev.keycode - KEY_1)
			return
		tap(D.munkh.skip_box().get_center() if ev.keycode == KEY_ESCAPE else Vector2.ZERO)
func choice_box(i: int) -> Rect2: var k: float = D.u(); var w := minf(232 * k, (D.size.x - 60 * k) / 2 - 14 * k); var r: Rect2 = D.munkh.text_box(); return Rect2(D.size.x / 2 + (i - 0.5) * (w + 18 * k) - w / 2, r.position.y - 84 * k, w, 50 * k)
func said() -> int: return L_()[1].length() if full else int(maxf(0.0, t - 0.25) * 16.0)
func act(d: float) -> void:
	hold -= d; if hold > 0.0: d *= 0.04
	t += d; jolt = maxf(0.0, jolt - d * 2.2); var L: Array = L_(); var w: String = at_(); var H: Node3D = D.hero; var m: Node3D = D.mob; var B: Node3D = D.munkh.body
	if not full and L[1] != "" and said() >= L[1].length(): full = true
	# боссын эрүү: эгшиг дээр ангайна
	m.jaw = lerpf(m.jaw, (18.0 if "аэиоуөүяеёюыАЭИОУӨҮЯЕЁЮ".contains(L[1][clampi(said(), 0, L[1].length() - 1)]) else 3.0) if L[0] == "b" and not full else 0.0, 1.0 - exp(-d * 22.0))
	m.rotation.y = lerp_angle(m.rotation.y, D.foes.facing() if L[0] != "fog" else deg_to_rad(-112.0 * way), 1.0 - exp(-d * (6.0 if L[0] != "fog" else 2.6))); m.vel = 0.0
	if L[0] == "hush":
		if t > HUSH[w]: next(); return
		if w == "glint":
			D.power.burst = 3.2 * smoothstep(0.35, 0.60, t) * (1.0 - smoothstep(0.95, 1.7, t))
			if t > 0.75 and m.act != "recoil": m.play("recoil"); jolt = 0.5; D.duu.play("knot", 0.5)
		if w == "cut": near = 1.32 * smoothstep(0.15, 0.5, t) * (1.0 - smoothstep(1.15, 1.6, t)); _cut(H, m)
	for s in D.sparks: s[1] += d
	D.sparks = D.sparks.filter(func(s): return s[1] < 0.22); for s in D.foes.bits.duplicate(): s.t += d; s.v.y -= 9.6 * d; s.n.position += s.v * d; if s.t > 1.0: D.foes.bits.erase(s); s.n.queue_free()
	if m.act == "recoil" and m.t > 0.2 and m.t < 0.75 and t < 1.6: m.position.x -= way * d * 0.6; m.vel = -0.6
	if L[0] == "fog":
		m.position.x -= way * d * 0.55; m.vel = 0.55; m.vanish = smoothstep(0.75, 1.65, t)
		if t < 1.3 and puffs.size() < 44 and fmod(t, 0.03) < d: _puff(m.position)
		if t > 2.5: next()
		if not on: return
	fume(d)
	var face_: bool = L[0] in ["b", "fog", "hush"] or w == "fell"; _walk(H, hx - way * near, d, 4.2 if w == "cut" else 1.5); H.rotation.y = lerp_angle(H.rotation.y, deg_to_rad((-78.0 if face_ else 40.0) * way), 1.0 - exp(-d * 8.0)); D.yaw = H.rotation_degrees.y; H.tip = H.tip.lerp(Vector3(-13 if face_ and L[4] != "bow" else 2 if L[4] == "bow" else 20 if L[0] == "t" else 7, 0, 0), 1.0 - exp(-d * 6.0)); H.step(d)
	if pair: _walk(B, hx + way * 0.62, d); B.position.z = move_toward(B.position.z, 0.12, d * 0.9); var up: bool = L[0] in ["b", "fog", "hush"]; B.rotation.y = lerp_angle(B.rotation.y, deg_to_rad((-74.0 if up else -40.0) * way), 1.0 - exp(-d * 8.0)); B.tip = B.tip.lerp(Vector3(-15 if up else -9, 0, 0), 1.0 - exp(-d * 6.0)); B.step(d)
	m.step(d); D.foes.clock += d; _camera(d); D.ui.queue_redraw()
func _cut(H: Node3D, m: Node3D) -> void:   # дахин цохино: мангас шийдмээрээ хаана, шийдэм дээр нь гүн ховил үлдэнэ
	if t > 0.32 and not hit_ and H.act_name != "hit3": H.armed = true; H.act("hit3")
	if H.act_name == "hit3" and not hit_ and H.act_t > H.LEN.hit3 * 0.46:
		hit_ = true; hold = 0.16; jolt = 1.3; m.notch(true); m.flash = 0.6; D.duu.play("hit_big", 1.0); D.duu.play("chop", 1.0); var p := Vector3(lerpf(m.position.x, H.position.x, 0.55), 0.95, 0.15)
		for i in 3: D.sparks.append([p + Vector3(randf_range(-.12, .12), randf_range(-.12, .16), 0), 0.0])
		for i in 9: var n: MeshInstance3D = D.foes._thing("stone", p, randf_range(.25, .6)); D.foes.bits.append({"n": n, "t": 0.0, "v": Vector3(way * randf_range(-.6, 1.6), randf_range(1.0, 2.8), randf_range(-.6, 1.0))})
func _walk(n: Node3D, x: float, d: float, v := 1.5) -> void:
	var w := x - n.position.x; var go := clampf(w, -v * d, v * d); n.position.x += go; var f: float = go / maxf(d, 0.001) * sin(n.rotation.y); n.vel = lerpf(n.vel, absf(f) / n.get("zoom") if n.get("zoom") != null else absf(f), 1.0 - exp(-d * 10.0)); n.turn = 0.0
func fume(d: float) -> void:   # хар мананы бөөгнөрөл: saga.gd ч хэрэглэнэ
	for p in puffs.duplicate():
		p.t += d; var f: float = p.t / p.life; p.n.position += p.v * d; p.n.scale = Vector3.ONE * p.z * smoothstep(0.0, 0.28, f) * (1.0 - smoothstep(0.55, 1.0, f)); if f >= 1.0: puffs.erase(p); p.n.queue_free()
func wipe() -> void:
	for p in puffs: p.n.queue_free()
	puffs.clear()
func _puff(at: Vector3) -> void:
	var n := MeshInstance3D.new(); n.mesh = ball; n.material_override = smoke; n.position = at + Vector3(randf_range(-0.75, 0.75), randf_range(0.05, 2.1), randf_range(0.1, 0.8)); n.scale = Vector3.ONE * 0.01; add_child(n); puffs.append({"n": n, "v": Vector3(randf_range(-0.25, 0.25), randf_range(0.1, 0.5), 0), "z": randf_range(0.55, 1.15), "life": randf_range(1.1, 1.6), "t": 0.0})
func _camera(d: float) -> void:
	var L: Array = L_(); var mx: float = D.mob.position.x; var a := Vector3(lerpf(mx, hx, 0.36), 1.02, 0); var f := 5.0; var r := 14.0 * way; var up := 3.0; var k := 1.0 - exp(-d * 3.0)
	if L[4] in ["threat", "rage"]: a = Vector3(lerpf(mx, hx, 0.40), 1.40, 0); f = 6.9
	elif L[0] == "fog": a = Vector3(lerpf(mx, hx, 0.45), 1.36, 0); f = 7.2; r = 0.0
	elif at_() == "glint": a = Vector3(lerpf(mx, hx, 0.60 if t < 0.8 else 0.40), 1.05 if t < 0.8 else 1.45, 0); f = 4.2 if t < 0.8 else 7.4
	elif at_() == "cut": a = Vector3(lerpf(mx, hx, 0.40), 1.05, 0); f = 5.6; k = 1.0 - exp(-d * 6.0)
	elif at_() == "lower" or at_() == "mute": a = Vector3(lerpf(mx, hx, 0.45), 1.0, 0); f = 5.2
	elif L[4] == "recoil": a = Vector3(lerpf(mx, hx, 0.42), 1.45, 0); f = 7.4
	elif L[0] in ["m", "j", "t"]: a = Vector3(hx + way * (0.36 if L[0] == "m" else 0.24), 0.66, 0.1); f = 2.35; r = (-10.0 if L[0] == "m" else 6.0) * way; up = 5.0
	aim = aim.lerp(a, k); far = lerpf(far, f, k); turn = lerpf(turn, r, k); lift = lerpf(lift, up, k)
	var z := Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); var c: Camera3D = D.cam; var j := Vector3(sin(t * 71.0), sin(t * 93.0 + 1.0), 0) * jolt * 0.05 * float(D.quiver()); c.position = aim + j - z.y * far * 0.045 + z.z * far; c.position.y = maxf(c.position.y, 0.25); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = lift; D.dist = far; D.arena.follow(D.hero.position + Vector3(0, 0.5, 0), c.position)
func draw(ui: Control) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Алгасах", s.get_center(), 14); var L: Array = L_()
	for q in D.sparks: D.fx.spark(ui, q, k, 1.3)
	if L[1] == "": return
	var r: Rect2 = N.text_box(); N._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var n: String = {"b": "Урт цагаан мангас", "m": "Мөнх", "j": "Жангар", "t": "Жангар (дотроо)"}[L[0]]; var w := (186.0 if L[0] in ["b", "t"] else 108.0) * k; var left: bool = (L[0] != "m") == (way > 0.0); var tag := Rect2(r.position.x + 22 * k if left else r.end.x - 22 * k - w, r.position.y - 19 * k, w, 32 * k)
	N._box(ui, tag, {"b": Color(0.46, 0.10, 0.12), "m": Color(0.68, 0.36, 0.10), "j": Color(0.16, 0.30, 0.62), "t": Color(0.24, 0.26, 0.40)}[L[0]], YELLOW, 2.0, 16); D._text(n, tag.get_center(), 17); var c := said(); var y := r.position.y + (r.size.y - (rows.size() - 1) * 26 * float(D.ts()) * k) / 2 + 9 * k
	for q in rows:
		if c > 0: ui.draw_string(D.font, Vector2(r.position.x + 26 * k, y), q.left(c), HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * float(D.ts()) * k), Color(1, 0.97, 0.90))
		c -= q.length() + 1; y += 26 * float(D.ts()) * k
	if asks(): for i in 2: D.gol.pill(ui, choice_box(i), L[6][i], D.pad.keys and i == cur, 20)
	if full: var e := Vector2(r.end.x - 20 * k, r.end.y - 17 * k + 2.5 * k * sin(t * 6.0)); ui.draw_colored_polygon(PackedVector2Array([e + Vector2(-7, -5) * k, e + Vector2(7, -5) * k, e + Vector2(0, 5) * k]), YELLOW)
