# Урт цагаан мангас ялагдаад зугтах үзэгдэл (docs/ZOHIOL.txt, 4): өвдөг сөгдөнө -> сэлмийг таньж хөшинө -> Сонголт 2 (буулгах, цохих) -> заналхийлнэ -> хар мананд алга болно -> Мөнх, Жангар хоёрын үг. D = demo.gd
# Тулаан болсон газраа (хавцалд) болно: O мангасын газар, U мангасаас Жангар руух зүг, x нь энэ шулуунаар, z нь камер тал. Мөнхтэй уулзаагүй бол түүний мөр байхгүй. Сонголт нь spared-д хадгалагдана: шийдмийн ховил (foe_boss.gd notch), сүүлийн үзэгдэл үүнийг харна. Мөр: [хэн, бичвэр, Жангарын сэтгэл, Мөнхийн сэтгэл, боссын поз, Мөнх/Жангарын дохио, сонголт]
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
const F := preload("res://field.gd")
const GAP := 2.85                    # ярих үеийн зай
var D: Node
var on := false; var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var pair := false
var spared := -1                     # Сонголт 2: 1 буулгасан, 0 дахин цохисон, -1 хараахан сонгоогүй
var seq: Array = []; var cur := 0; var jolt := 0.0; var hold := 0.0; var hit_ := false; var near := 0.0   # near: цохихоор ойртсон зай
var way := 1.0                       # камерт Жангар баруун талд бол +1
var O := Vector3.ZERO; var U := Vector3.RIGHT; var yaw0 := 0.0; var mx := 0.0; var jx := 0.0; var bx := 0.0; var bz := 0.0   # мангас, Жангар, Мөнхийн байр шулуун дээр
var hx := 0.0; var aim := Vector3.ZERO; var far := 8.0; var turn := 0.0; var lift := 13.0
var puffs: Array = []
var smoke: ShaderMaterial; var ball := QuadMesh.new()

func _ready() -> void:
	smoke = D._mat("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; varying float s_; varying vec2 o_; float n(vec2 p){ return sin(p.x + sin(p.y * 1.7)) * sin(p.y + sin(p.x * 1.3)) * .5 + .5; } void vertex(){ s_ = length(MODEL_MATRIX[0].xyz); o_ = MODEL_MATRIX[3].xz; POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.) + vec4(VERTEX.xy * s_ * 1.7, 0., 0.)); } void fragment(){ vec2 q = (UV - .5) * 2.; float r = length(q); float a = n(q * 3.1 + o_ * 5. + vec2(TIME * .6, -TIME * .9)) * .6 + n(q * 6.7 - o_ * 3. - vec2(TIME * .8, TIME)) * .4; float k = 1. - smoothstep(.35, 1., r + (a - .5) * .7); if (k < .01) discard; ALBEDO = mix(vec3(.020, .010, .040), vec3(.17, .09, .27), smoothstep(.45, .95, a) * (.4 + .6 * r)); ALPHA = k * .92; }")
	ball.size = Vector2(1, 1)
func keep() -> Dictionary: return {"spared": spared}
func restore(d: Dictionary) -> void: spared = int(d.get("spared", -1)); D.foes.all[-2].notch(spared == 0)
func L_() -> Array: return SAY[seq[line]]
func at_() -> String: return seq[line]
func asks() -> bool: return line >= 0 and L_().size() > 6 and full
func pick(i: int) -> void: spared = 1 - i; D.duu.play("tick", .8); seq = START + (SPARE if spared else CUT) + END.filter(func(q): return pair or SAY[q][0] != "m"); next()
func start() -> bool:   # ялсны дараа demo.gd _battle дуудна
	if D.mob.kind != "boss" or D.mhp > 0.0: return false
	on = true; line = -1; seq = START.duplicate(); near = 0.0; hit_ = false; jolt = 0.0; hold = 0.0; cur = 0; var H: Node3D = D.hero; var m: Node3D = D.mob; var M: Node3D = D.munkh; var S: Node3D = D.f3.sling; pair = S.on
	O = m.position; U = H.position - O; U.y = 0.0; U = U.normalized() if U.length() > 0.1 else Vector3.BACK; mx = 0.0; jx = (H.position - O).dot(U); hx = GAP; m.rotation.y = atan2(U.x, U.z); m.gaze = Vector3.INF; m.eyes(0.0); way = 1.0
	for w in [1.0, -1.0]: var c: Vector3 = O + U * 1.4 + U.cross(Vector3.UP) * w * 7.0; if F.base(c.x, c.z) < F.base(O.x, O.z) + 1.6 or w < 0.0: way = w; break   # камер задгай талаас
	yaw0 = atan2(-U.z * way, U.x * way)
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; H.duck = 0.0; H.lift = 0.0; H.act_name = ""; aim = O + U * 1.4 + Vector3(0, 1.2, 0); far = 8.0; turn = 0.0; lift = 6.0; D.f3.mist.show_(0.0, Vector3.ZERO); D.f3._drop_shots(); D.trail.mesh.clear_surfaces(); D.hist.clear(); D.f3.B3.orbit = 9.0
	if pair: S._drop(); S._clear(); var b: Node3D = M.body; b.gesture({}); b.armed = false; b.lift = 0.0; b.duck = 0.0; b.turn = 0.0; b.spr.clear(); bx = (b.position - O).dot(U); bz = (b.position - O).dot(_side())   # sling3.gd дуусгана
	next(); return true
func _side() -> Vector3: return U.cross(Vector3.UP) * way   # камер тал
func _at(x: float, z := 0.0) -> Vector3: var p := O + U * x + _side() * z; return Vector3(p.x, F.height(p.x, p.z), p.z)
func _yaw(a: float) -> float: return atan2(U.x, U.z) - deg_to_rad(a) * way   # a: 0 мангасаас гадагш, 180 мангас руу, 90 камер руу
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
	D.f3.B3.done = true; D.shift(D.f3._end)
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
	m.rotation.y = lerp_angle(m.rotation.y, _yaw(16.0) if L[0] != "fog" else _yaw(202.0), 1.0 - exp(-d * (6.0 if L[0] != "fog" else 1.6))); m.vel = 0.0
	if L[0] == "hush":
		if t > HUSH[w]: next(); return
		if w == "glint":
			D.power.burst = 3.2 * smoothstep(0.35, 0.60, t) * (1.0 - smoothstep(0.95, 1.7, t))
			if t > 0.75 and m.act != "recoil": m.play("recoil"); jolt = 0.5; D.duu.play("knot", 0.5)
		if w == "cut": near = 1.32 * smoothstep(0.15, 0.5, t) * (1.0 - smoothstep(1.15, 1.6, t)); _cut(H, m)
	for s in D.sparks: s[1] += d
	D.sparks = D.sparks.filter(func(s): return s[1] < 0.22); for s in D.foes.bits.duplicate(): s.t += d; s.v.y -= 9.6 * d; s.n.position += s.v * d; if s.t > 1.0: D.foes.bits.erase(s); s.n.queue_free()
	if m.act == "recoil" and m.t > 0.2 and m.t < 0.75 and t < 1.6: mx -= d * 0.6
	if L[0] == "fog":
		mx -= d * 0.75; m.vanish = smoothstep(0.75, 1.65, t)
		if t < 1.3 and puffs.size() < 44 and fmod(t, 0.03) < d: _puff(m.position)
		if t > 2.5: next()
		if not on: return
	fume(d); m.position = _at(mx)
	var face_: bool = L[0] in ["b", "fog", "hush"] or w == "fell"; jx = _walk(H, jx, hx - near, d, 4.2 if w == "cut" else 1.5); H.position = _at(jx); H.rotation.y = lerp_angle(H.rotation.y, _yaw(168.0 if face_ else 50.0), 1.0 - exp(-d * 8.0)); D.yaw = H.rotation_degrees.y; H.tip = H.tip.lerp(Vector3(-17 if face_ and L[4] != "bow" else -3 if L[4] == "bow" else 20 if L[0] == "t" else 7, 0, 0), 1.0 - exp(-d * 6.0)); H.step(d)
	if pair: bx = _walk(B, bx, hx + 0.62, d); bz = move_toward(bz, 0.12, d * 1.2); B.position = _at(bx, bz); var up: bool = L[0] in ["b", "fog", "hush"]; B.rotation.y = lerp_angle(B.rotation.y, _yaw(164.0 if up else 130.0), 1.0 - exp(-d * 8.0)); B.tip = B.tip.lerp(Vector3(-19 if up else -9, 0, 0), 1.0 - exp(-d * 6.0)); B.step(d)
	m.thuds.clear()
	m.step(d); D.foes.clock += d; _camera(d); D.ui.queue_redraw()
func _cut(H: Node3D, m: Node3D) -> void:   # дахин цохино: мангас шийдмээрээ хаана, шийдэм дээр нь гүн ховил үлдэнэ
	if t > 0.32 and not hit_ and H.act_name != "hit3": H.armed = true; H.act("hit3")
	if H.act_name == "hit3" and not hit_ and H.act_t > H.LEN.hit3 * 0.46:
		hit_ = true; hold = 0.16; jolt = 1.3; m.notch(true); m.flash = 0.6; D.duu.play("hit_big", 1.0); D.duu.play("chop", 1.0); var p := _at(lerpf(mx, jx, 0.62), 0.15) + Vector3(0, 0.95, 0)
		for i in 3: D.sparks.append([p + Vector3(randf_range(-.12, .12), randf_range(-.12, .16), 0), 0.0])
		for i in 9: var n: MeshInstance3D = D.foes._thing("stone", p, randf_range(.25, .6)); D.foes.bits.append({"n": n, "t": 0.0, "v": U * randf_range(-.6, 1.6) + Vector3(0, randf_range(1.0, 2.8), 0) + _side() * randf_range(-.6, 1.0)})
func _walk(n: Node3D, x0: float, x: float, d: float, v := 1.5) -> float:   # шулуун дагуу алхаж x руу очно -> шинэ байр
	var go := clampf(x - x0, -v * d, v * d); var f: float = go / maxf(d, 0.001) * U.dot(n.global_basis.z); n.vel = lerpf(n.vel, absf(f) / n.get("zoom") if n.get("zoom") != null else absf(f), 1.0 - exp(-d * 10.0)); n.turn = 0.0; return x0 + go
func fume(d: float) -> void:   # хар мананы бөөгнөрөл: saga.gd ч хэрэглэнэ
	for p in puffs.duplicate():
		p.t += d; var f: float = p.t / p.life; p.n.position += p.v * d; p.n.scale = Vector3.ONE * p.z * smoothstep(0.0, 0.28, f) * (1.0 - smoothstep(0.55, 1.0, f)); if f >= 1.0: puffs.erase(p); p.n.queue_free()
func wipe() -> void:
	for p in puffs: p.n.queue_free()
	puffs.clear()
func _puff(at: Vector3) -> void:
	var n := MeshInstance3D.new(); n.mesh = ball; n.material_override = smoke; n.position = at + Vector3(randf_range(-0.75, 0.75), randf_range(0.05, 2.1), randf_range(0.1, 0.8)); n.scale = Vector3.ONE * 0.01; add_child(n); puffs.append({"n": n, "v": Vector3(randf_range(-0.25, 0.25), randf_range(0.1, 0.5), 0), "z": randf_range(0.55, 1.15), "life": randf_range(1.1, 1.6), "t": 0.0})
func _camera(d: float) -> void:
	var L: Array = L_(); var a := Vector2(lerpf(mx, hx, 0.40), 1.38); var f := 7.5; var r := 14.0; var up := 3.0; var k := 1.0 - exp(-d * 3.0)   # a: шулуун дээрх x, өндөр
	if L[4] in ["threat", "rage"]: a = Vector2(lerpf(mx, hx, 0.38), 1.78); f = 9.6
	elif L[0] == "fog": a = Vector2(lerpf(mx, hx, 0.45), 1.7); f = 9.6; r = 0.0
	elif at_() == "glint": a = Vector2(lerpf(mx, hx, 0.70 if t < 0.8 else 0.40), 1.05 if t < 0.8 else 1.5); f = 4.2 if t < 0.8 else 8.2
	elif at_() == "cut": a = Vector2(lerpf(mx, hx, 0.42), 1.2); f = 6.6; k = 1.0 - exp(-d * 6.0)
	elif at_() == "lower" or at_() == "mute": a = Vector2(lerpf(mx, hx, 0.45), 1.2); f = 6.4
	elif L[4] == "recoil": a = Vector2(lerpf(mx, hx, 0.42), 1.5); f = 8.2
	elif L[0] in ["m", "j", "t"]: a = Vector2(hx + (0.36 if L[0] == "m" else 0.24), 0.66); f = 2.35; r = -10.0 if L[0] == "m" else 6.0; up = 5.0
	var g := O + U * a.x; aim = aim.lerp(Vector3(g.x, F.height(g.x, g.z) + a.y, g.z), k); far = lerpf(far, f, k); turn = lerpf(turn, r * way, k); lift = lerpf(lift, up, k)
	var z := Basis.from_euler(Vector3(deg_to_rad(-lift), yaw0 + deg_to_rad(turn), 0)); var c: Camera3D = D.cam; c.fov = D.FOV; var j := Vector3(sin(t * 71.0), sin(t * 93.0 + 1.0), 0) * jolt * 0.05 * float(D.quiver()); c.position = aim + j - z.y * far * 0.045 + z.z * far; c.position.y = maxf(c.position.y, F.base(c.position.x, c.position.z) + 0.25); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = lift; D.dist = far; D.f3._fwd(Vector2(z.z.x, z.z.z).normalized()); D.field.follow(D.hero.position + Vector3(0, 0.5, 0), c.position)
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
