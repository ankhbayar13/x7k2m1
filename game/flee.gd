# Урт цагаан мангас ялагдаад зугтах үзэгдэл (docs/ZOHIOL.txt, 4.3): өвдөг сөгдөнө -> сэлмийг таньж хөшинө -> заналхийлнэ -> хар мананд алга болно -> Мөнх, Жангар хоёрын үг. D = demo.gd
# Тулааны талбар дээр болно. Мөнхтэй уулзаагүй бол сүүлийн гурван мөр байхгүй. Мөр: [хэн, бичвэр, Жангарын сэтгэл, Мөнхийн сэтгэл, боссын поз, Мөнх/Жангарын дохио]
extends Node3D
const Arena := preload("res://arena.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
const LINES := [
	["b", "Миний хүч сэргээгүй л байна…", "calm", "scared", "kneel", ""],
	["b", "Тэр сэлэм…", "wow", "wow", "recoil", ""],
	["b", "Энэ удаа чи азтай байлаа, хүү минь. Дараа би чамайг иднэ!", "wow", "scared", "threat", ""],
	["fog", "", "wow", "scared", "leave", ""],
	["m", "Тэр… буцаж ирэх үү?", "calm", "scared", "gone", ""],
	["j", "Ирэг. Би бэлэн байна.", "bold", "wow", "gone", ""],
	["t", "Надаас биш, сэлмээс айсан. Яагаад?", "sad", "calm", "gone", "show"]]   # t: Жангарын дотоод бодол, ам хөдлөхгүй
const GAP := 2.45                    # ярих үеийн зай
var D: Node
var on := false; var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var pair := false
var way := 1.0                       # босс -> Жангар чиг
var hx := 0.0; var aim := Vector3.ZERO; var far := 8.0; var turn := 0.0; var lift := 13.0
var puffs: Array = []
var smoke: ShaderMaterial; var ball := SphereMesh.new()

func _ready() -> void:
	ball.radius = 0.5; ball.height = 1.0; ball.radial_segments = 22; ball.rings = 11
	smoke = D._mat("shader_type spatial; render_mode unshaded; varying vec3 n; void vertex(){ n = NORMAL; VERTEX *= 1. + .06 * sin(VERTEX.y * 13. + TIME * 3.) + .05 * sin(VERTEX.x * 15. - TIME * 4.); } void fragment(){ float l = smoothstep(-.1, .1, dot(normalize(n), normalize(vec3(-.42, .62, .66))) - .25); float r = pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 2.5); ALBEDO = mix(vec3(.020, .011, .042), vec3(.085, .050, .155), l) + vec3(.24, .14, .46) * r; }")
func start() -> bool:   # ялсны дараа demo.gd _battle дуудна
	if D.mob.kind != "boss" or D.mhp > 0.0: return false
	on = true; line = -1; var H: Node3D = D.hero; var m: Node3D = D.mob; var M: Node3D = D.munkh; pair = D.sling.on; way = signf(H.position.x - m.position.x); if way == 0.0: way = -1.0
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; H.duck = 0.0; H.lift = 0.0; H.act_name = ""; D.foes.s = way; aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = 13.0; hx = clampf(m.position.x + way * GAP, -D.foes.half - 0.6, D.foes.half + 0.6)
	if pair: D.sling._drop(); D.sling._clear(); var b: Node3D = M.body; b.gesture({}); b.armed = false; b.lift = 0.0; b.duck = 0.0; b.turn = 0.0; b.spr.clear()   # sling.gd түүнийг талбарт авчирсан, буцаахыг нь ч хийнэ
	next(); return true
func next() -> void:
	line += 1; t = 0.0; full = false; var n := LINES.size() if pair else 4
	if line >= n: finish(); return
	var L: Array = LINES[line]; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.face.hush(); B.face.hush(); H.face.mood = L[2]; H.face.look = Vector2(1.2, 2.0 if L[0] == "b" else -1.2); B.face.look = Vector2(-1.2, 1.6); rows = D.munkh._wrap(L[1]); if pair: B.face.mood = L[3]
	H.gesture(D.munkh.GEST[L[5]] if L[5] != "" else {}); if D.mob.act != L[4]: D.mob.play(L[4])
	if L[0] == "j": H.face.speak(L[1])
	elif L[0] == "m": B.face.speak(L[1])
	D.ui.queue_redraw()
func finish() -> void:
	on = false; line = -1; var H: Node3D = D.hero; H.face.hush(); H.face.mood = "calm"; H.face.look = Vector2.ZERO; H.gesture({}); H.tip = Vector3.ZERO; D.mob.jaw = 0.0; D.mob.play("gone"); for p in puffs: p.n.queue_free()
	puffs.clear()
	if pair: D.munkh.body.face.hush()
	D.shift(D._leave)
func tap(p: Vector2) -> void:
	if D.munkh.skip_box().grow(8 * D.u()).has_point(p): finish(); return
	if t < 0.25 or LINES[line][0] == "fog": return
	if not full: full = true; D.hero.face.hush(); D.munkh.body.face.hush()
	else: next()
func said() -> int: return LINES[line][1].length() if full else int(maxf(0.0, t - 0.25) * 16.0)
func act(d: float) -> void:
	t += d; var L: Array = LINES[line]; var H: Node3D = D.hero; var m: Node3D = D.mob; var B: Node3D = D.munkh.body
	if not full and L[1] != "" and said() >= L[1].length(): full = true
	# боссын эрүү: эгшиг дээр ангайна
	m.jaw = lerpf(m.jaw, (18.0 if "аэиоуөүяеёюыАЭИОУӨҮЯЕЁЮ".contains(L[1][clampi(said(), 0, L[1].length() - 1)]) else 3.0) if L[0] == "b" and not full else 0.0, 1.0 - exp(-d * 22.0))
	m.rotation.y = lerp_angle(m.rotation.y, D.foes.facing() if L[0] == "b" else deg_to_rad(-112.0 * way), 1.0 - exp(-d * (6.0 if L[0] == "b" else 2.6))); m.vel = 0.0
	if L[4] == "recoil" and t > 0.2 and t < 0.75: m.position.x -= way * d * 0.6; m.vel = -0.6
	if L[0] == "fog":
		m.position.x -= way * d * 0.55; m.vel = 0.55; m.vanish = smoothstep(0.75, 1.65, t)
		if t < 1.3 and puffs.size() < 44 and fmod(t, 0.03) < d: _puff(m.position)
		if t > 2.5: next()
		if not on: return
	for p in puffs.duplicate():
		p.t += d; var f: float = p.t / p.life; p.n.position += p.v * d; p.n.scale = Vector3.ONE * p.z * smoothstep(0.0, 0.28, f) * (1.0 - smoothstep(0.55, 1.0, f)); if f >= 1.0: puffs.erase(p); p.n.queue_free()
	_walk(H, hx, d); H.rotation.y = lerp_angle(H.rotation.y, deg_to_rad((-78.0 if L[0] in ["b", "fog"] else 40.0) * way), 1.0 - exp(-d * 8.0)); D.yaw = H.rotation_degrees.y; H.tip = H.tip.lerp(Vector3(-13 if L[0] in ["b", "fog"] else 20 if L[0] == "t" else 7, 0, 0), 1.0 - exp(-d * 6.0)); H.step(d)
	if pair: _walk(B, hx + way * 0.62, d); B.position.z = move_toward(B.position.z, 0.12, d * 0.9); var up: bool = L[0] in ["b", "fog"]; B.rotation.y = lerp_angle(B.rotation.y, deg_to_rad((-74.0 if up else -40.0) * way), 1.0 - exp(-d * 8.0)); B.tip = B.tip.lerp(Vector3(-15 if up else -9, 0, 0), 1.0 - exp(-d * 6.0)); B.step(d)
	m.step(d); D.foes.clock += d; _camera(d); D.ui.queue_redraw()
func _walk(n: Node3D, x: float, d: float) -> void:
	var w := x - n.position.x; var go := clampf(w, -1.5 * d, 1.5 * d); n.position.x += go; var f: float = go / maxf(d, 0.001) * sin(n.rotation.y); n.vel = lerpf(n.vel, absf(f) / n.get("zoom") if n.get("zoom") != null else absf(f), 1.0 - exp(-d * 10.0)); n.turn = 0.0
func _puff(at: Vector3) -> void:
	var n := MeshInstance3D.new(); n.mesh = ball; n.material_override = smoke; n.position = at + Vector3(randf_range(-0.75, 0.75), randf_range(0.05, 2.1), randf_range(0.1, 0.8)); n.scale = Vector3.ONE * 0.01; add_child(n); puffs.append({"n": n, "v": Vector3(randf_range(-0.25, 0.25), randf_range(0.1, 0.5), 0), "z": randf_range(0.55, 1.15), "life": randf_range(1.1, 1.6), "t": 0.0})
func _camera(d: float) -> void:
	var L: Array = LINES[line]; var mx: float = D.mob.position.x; var a := Vector3(lerpf(mx, hx, 0.36), 1.02, 0); var f := 5.0; var r := 14.0 * way; var up := 3.0; var k := 1.0 - exp(-d * 3.0)
	if L[4] == "threat": a = Vector3(lerpf(mx, hx, 0.40), 1.40, 0); f = 6.9
	elif L[0] == "fog": a = Vector3(lerpf(mx, hx, 0.45), 1.36, 0); f = 7.2; r = 0.0
	elif L[4] == "recoil": a = Vector3(lerpf(mx, hx, 0.42), 1.42, 0); f = 6.7
	elif L[0] in ["m", "j", "t"]: a = Vector3(hx + way * (0.36 if L[0] == "m" else 0.24), 0.66, 0.1); f = 2.35; r = (-10.0 if L[0] == "m" else 6.0) * way; up = 5.0
	aim = aim.lerp(a, k); far = lerpf(far, f, k); turn = lerpf(turn, r, k); lift = lerpf(lift, up, k)
	var z := Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); var c: Camera3D = D.cam; c.position = aim - z.y * far * 0.045 + z.z * far; c.position.y = maxf(c.position.y, 0.25); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = lift; D.dist = far; D.arena.follow(D.hero.position + Vector3(0, 0.5, 0), c.position)
func draw(ui: Control) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Алгасах", s.get_center(), 14); var L: Array = LINES[line]; if L[1] == "": return
	var r: Rect2 = N.text_box(); N._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var n: String = {"b": "Урт цагаан мангас", "m": "Мөнх", "j": "Жангар", "t": "Жангар (дотроо)"}[L[0]]; var w := (186.0 if L[0] in ["b", "t"] else 108.0) * k; var left: bool = (L[0] != "m") == (way > 0.0); var tag := Rect2(r.position.x + 22 * k if left else r.end.x - 22 * k - w, r.position.y - 19 * k, w, 32 * k)
	N._box(ui, tag, {"b": Color(0.46, 0.10, 0.12), "m": Color(0.68, 0.36, 0.10), "j": Color(0.16, 0.30, 0.62), "t": Color(0.24, 0.26, 0.40)}[L[0]], YELLOW, 2.0, 16); D._text(n, tag.get_center(), 17); var c := said(); var y := r.position.y + (r.size.y - (rows.size() - 1) * 26 * float(D.ts()) * k) / 2 + 9 * k
	for q in rows:
		if c > 0: ui.draw_string(D.font, Vector2(r.position.x + 26 * k, y), q.left(c), HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * float(D.ts()) * k), Color(1, 0.97, 0.90))
		c -= q.length() + 1; y += 26 * float(D.ts()) * k
	if full: var e := Vector2(r.end.x - 20 * k, r.end.y - 17 * k + 2.5 * k * sin(t * 6.0)); ui.draw_colored_polygon(PackedVector2Array([e + Vector2(-7, -5) * k, e + Vector2(7, -5) * k, e + Vector2(0, 5) * k]), YELLOW)
