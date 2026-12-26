# Утсан дээр турших тоглоом: хэсэх (дээрээс), авирах, мангаст хүрэхэд хар манан хагарч хажуугаас тулалдах.
# Дүр d3/jangar3d.gd, талбай field.gd, тулааны талбар arena.gd, мангас mob.gd.
# Утас босоо байвал зургийг өөрөө 90 хэм эргүүлнэ (зарим апп дэлгэц эргүүлдэггүй).
extends Node3D
const J := preload("res://d3/jangar3d.gd")
const Field := preload("res://field.gd")
const Arena := preload("res://arena.gd")
const Mob := preload("res://mob.gd")
const Bag := preload("res://bag.gd")
# дэлгэцийн дээд талын тохируулга: [нэр, бага, их, алхам, бичих хэлбэр]
const KNOB := {"tilt": ["Камерын өнцөг", 15.0, 80.0, 1.0, "%d°"], "dist": ["Камерын зай", 3.0, 10.0, 0.1, "%.1f"]}
const FOV := 24.0
const YELLOW := Color(1.0, 0.85, 0.47)
const GRAV := 9.6
const JUMP := 3.7             # 0.7 биеийн өндөр
const FLIP := 4.00              # эргэж давах үсрэлт арай өндөр
const SHEATH := 10.0          # ингэж удаан цохихгүй бол сэлмээ хийнэ
const MOB_HP := 64.0
const DMG := {"draw": 9, "hit1": 8, "hit2": 9, "hit3": 15}
const HOME := Vector3(-3.0, 0, 1.6)   # мангасын үүр
var hero: Node3D
var bag: Node3D               # цүнх, хувцас, газар дээрх зүйл (bag.gd)
var fell := Vector3.ZERO      # мангастай тулгарсан газар
var cam := Camera3D.new()
var env := Environment.new()
var ui: Control
var fog: ColorRect
var trail: MeshInstance3D
var field: Node3D
var arena: Node3D
var knob := {"tilt": 48.0, "dist": 5.6}   # камер хэдэн хэм дээрээс, хэр холоос харах
var grab := {}                # хуруу -> тохируулагч
var tilt := 48.0
var dist := 5.6
var hist: Array = []          # сэлмийн ирний сүүлийн байрлалууд
var side := false             # утас босоо, зураг эргэсэн
var size := Vector2.ZERO      # хэвтээ дэлгэцийн хэмжээ
var joy_id := -1
var joy_at := Vector2.ZERO
var joy := Vector2.ZERO       # -1..1
var press := {}               # хуруу -> товч
var yaw := 50.0
var v := Vector3.ZERO
var jv := 0.0                 # босоо хурд
var low := false              # сууж байна
var combo := 0
var want := ""                # дарааллаар хийх үйлдэл
var calm := 9.0               # сүүлийн цохилтоос хойш
var dash := Vector3.ZERO
var fps := 60.0
var slow := 0.0
var font: Font
# авирах
var spot: Array = []          # [төрөл, x]
var vault := Vector3.ZERO     # ирмэг давах эхлэл
# мангас, тулаан
var mob: Node3D
var mob_on := true
var mob_wait := 0.0           # дахин гарч ирэх хугацаа
var mob_v := Vector3.ZERO
var mob_yaw := 90.0
var mob_goal := HOME
var peace := 2.0              # хэсэг хугацаанд дайрахгүй
var fight := false
var hp := 100.0
var mhp := MOB_HP
var cool := 1.0
var mvx := 0.0
var struck := false           # энэ цохилт аль хэдийн оносон
var row := 0                  # дараалан авсан цохилт
var back := Vector3.ZERO      # тулааны өмнө зогсож байсан газар
var back_yaw := 0.0
var over := 0.0               # тулаан дууссанаас хойш
var trans := -1.0             # шилжилт 0..1, -1 байхгүй
var trans_do := Callable()
var stop := 0.0               # цохилтын агшны саатал
var punch := 0.0              # камер ойртох
var nums: Array = []          # хөвөх тоо: [байрлал, бичвэр, хугацаа, өнгө]
var sparks: Array = []        # цохилтын оч: [байрлал, хугацаа]

func _ready() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var e := WorldEnvironment.new(); e.environment = env; env.background_mode = Environment.BG_COLOR; env.background_color = Field.FOG; add_child(e)
	field = Field.new(); add_child(field); arena = Arena.new(); add_child(arena); hero = J.new(); add_child(hero); hero.set_process(false); hero.land = Field.height; hero.position = field.solve(Vector3(0.9, 0, -0.7))
	mob = Mob.new(); add_child(mob); mob.position = field.solve(HOME)
	bag = Bag.new(); bag.D = self; add_child(bag)
	trail = MeshInstance3D.new(); trail.mesh = ImmediateMesh.new(); trail.material_override = _mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; void fragment(){ ALBEDO = mix(vec3(.70, .88, 1.), vec3(1.), UV.y); ALPHA = COLOR.a * smoothstep(0., .55, UV.y) * smoothstep(0., .3, UV.x) * .85; }"); trail.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 10, 120)); add_child(trail)
	cam.fov = FOV; cam.near = 0.3; cam.far = 60.0; add_child(cam); cam.current = true
	font = ThemeDB.fallback_font
	var cl := CanvasLayer.new(); add_child(cl)
	# хар манан: захаас бүрхэж, дараа нь шил шиг хагарч унана. p 0..0.45 бүрхэх, 0.45..1 хагарах
	fog = ColorRect.new(); fog.mouse_filter = Control.MOUSE_FILTER_IGNORE; fog.visible = false; var m := ShaderMaterial.new(); cl.add_child(fog); var sh := Shader.new()
	sh.code = "shader_type canvas_item; uniform float p = 0.; uniform float ar = 2.16; uniform float when = 0.;
vec2 h2(vec2 q){ return fract(sin(vec2(dot(q, vec2(127.1, 311.7)), dot(q, vec2(269.5, 183.3)))) * 43758.5453); }
float n2(vec2 q){ vec2 i = floor(q), f = fract(q); f = f * f * (3. - 2. * f); return mix(mix(h2(i).x, h2(i + vec2(1., 0.)).x, f.x), mix(h2(i + vec2(0., 1.)).x, h2(i + vec2(1., 1.)).x, f.x), f.y); }
void fragment(){
	vec2 q = (UV - .5) * vec2(ar, 1.); float r = length(q); float sm = n2(q * 4. + vec2(when * 1.6, -when)) * .6 + n2(q * 9. - vec2(when * 2., when)) * .4; vec3 dark = mix(vec3(.035, .02, .06), vec3(.16, .09, .22), sm * smoothstep(.0, .9, r));
	if (p < .45){ float k = p / .45; float a = smoothstep(-.12, .16, r + (sm - .5) * .5 - mix(1.25, -.35, k * k * (3. - 2. * k))); COLOR = vec4(dark, a); }
	else {
		float k = (p - .45) / .55; vec2 g = q * 5.; g.y += k * k * -2.6; vec2 b = floor(g); float d1 = 9., d2 = 9.; vec2 id = vec2(0.);
		for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++){ vec2 c = b + vec2(float(x), float(y)); float d = length(g - c - .15 - .7 * h2(c)); if (d < d1){ d2 = d1; d1 = d; id = c; } else if (d < d2) d2 = d; }
		float edge = d2 - d1; float go = h2(id + 3.).x * .35 + length(id / 5.) * .32; float l = clamp((k * 1.25 - go) / .28, 0., 1.); float shard = step(l * .95, edge * 1.3 + .001) * (1. - step(.999, l)); float crack = (1. - smoothstep(.0, .10, edge)) * smoothstep(.0, .12, k);
		COLOR = vec4(mix(dark, vec3(.72, .62, 1.), crack * .9 + l * .25), shard); }
}"
	m.shader = sh; fog.material = m
	ui = Control.new(); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(ui); ui.draw.connect(_draw_ui)
	get_viewport().size_changed.connect(_fit); _fit(); _camera(1.0); _warm()
func _notification(w: int) -> void:   # өөр програмаас эргэж ороход зургийг дахин ачаална
	if w == NOTIFICATION_APPLICATION_FOCUS_IN and is_inside_tree(): Field.Tex.again()
func _mat(code: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code; return m
# эхний кадруудад бүх материалыг нэг удаа зурж, дараа нь гацахаас сэргийлнэ
func _warm() -> void:
	fog.visible = true; fog.material.set_shader_parameter("p", 0.0); hist = [[Vector3.ZERO, Vector3.UP * .01, 1.0], [Vector3.RIGHT * .01, Vector3.UP * .01, 1.0], [Vector3.RIGHT * .01, Vector3.UP * .02, 1.0]]; await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame; arena.visible = false; bag.warm(); if trans < 0.0: fog.visible = false

# ---- дэлгэц: L нь хэвтээ зургийн цэг, S нь жинхэнэ дэлгэцийн цэг
func _fit() -> void:
	var s := Vector2(get_viewport().get_visible_rect().size); side = s.y > s.x; size = Vector2(maxf(s.x, s.y), minf(s.x, s.y))
	for c in [ui, fog]: c.size = size; c.rotation = PI / 2 if side else 0.0; c.position = Vector2(s.x, 0) if side else Vector2.ZERO
	fog.material.set_shader_parameter("ar", size.x / size.y); cam.keep_aspect = Camera3D.KEEP_WIDTH if side else Camera3D.KEEP_HEIGHT; ui.queue_redraw()
func to_l(p: Vector2) -> Vector2: return Vector2(p.y, size.y - p.x) if side else p
func u() -> float: return size.y / 390.0        # 1 нэгж = iPhone-ы 1 pt орчим
const NAME := {"bag": "", "hit": "Цохих", "dodge": "Бултах", "duck": "Суух", "jump": "Үсрэх"}
func buttons() -> Dictionary:
	var c := func(x: float, y: float) -> Vector2: return Vector2(size.x - x * u(), size.y - y * u())
	var all := {"hit": [c.call(96, 86), 46.0 * u()], "dodge": [c.call(200, 54), 34.0 * u()], "duck": [c.call(184, 138), 34.0 * u()], "jump": [c.call(98, 188), 36.0 * u()]}
	if not fight: all["bag"] = [Vector2(size.x - 80 * u(), (50 if size.x > 660 * u() else 104) * u()), 31.0 * u()]
	return all
func bar(n: String) -> Rect2: var w := 168 * u(); return Rect2(size.x * 0.5 + (-w - 26 * u() if n == "tilt" else 26 * u()), 34 * u(), w, 8 * u())
func tune(n: String, x: float) -> void: var b := bar(n); var k: Array = KNOB[n]; knob[n] = snappedf(lerpf(k[1], k[2], clampf((x - b.position.x) / b.size.x, 0.0, 1.0)), k[3]); ui.queue_redraw()

func _input(ev: InputEvent) -> void:
	if bag.open:
		if ev is InputEventScreenTouch and ev.pressed: bag.tap(to_l(ev.position))
		elif ev is InputEventScreenTouch: press.erase(ev.index); grab.erase(ev.index)
		elif ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_B, KEY_ESCAPE]: bag.show_panel(false)
		return
	if ev is InputEventScreenTouch:
		var p := to_l(ev.position)
		if ev.pressed:
			if not fight:
				for n in KNOB:
					var q := bar(n); if p.y < q.end.y + 16 * u() and p.x > q.position.x - 22 * u() and p.x < q.end.x + 22 * u(): grab[ev.index] = n; tune(n, p.x); return
			var near := ""; var best := 1.3   # хамгийн ойрын товч
			for b in buttons(): var r: float = p.distance_to(buttons()[b][0]) / buttons()[b][1]; if r < best: best = r; near = b
			if near != "": press[ev.index] = near; do(near); ui.queue_redraw(); return
			if joy_id < 0 and p.x < size.x * 0.5: joy_id = ev.index; joy_at = p; joy = Vector2.ZERO
		else:
			press.erase(ev.index); grab.erase(ev.index)
			if ev.index == joy_id: joy_id = -1; joy = Vector2.ZERO
		ui.queue_redraw()
	elif ev is InputEventScreenDrag and grab.has(ev.index): tune(grab[ev.index], to_l(ev.position).x)
	elif ev is InputEventScreenDrag and ev.index == joy_id:
		var r := 56.0 * u(); var o := to_l(ev.position) - joy_at; joy = (o / r).limit_length(1.0)
		if o.length() > r * 1.35: joy_at += o.normalized() * (o.length() - r * 1.35)   # хуруу хол явбал joystick дагана
		ui.queue_redraw()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_J: do("hit")
			KEY_K, KEY_SHIFT: do("dodge")
			KEY_SPACE: do("jump")
			KEY_C, KEY_L: do("duck")
			KEY_B: do("bag")
func stick() -> Vector2:
	var k := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down")).limit_length(1.0); if k == Vector2.ZERO: k = joy
	return Vector2(k.x, 0.0) if fight and absf(k.x) > 0.12 else (Vector2.ZERO if fight else k)
func free_at() -> float: return {"roll": 0.8, "flip": 0.94, "hurt": 0.9, "vault": 1.0, "down": 9.0, "win": 9.0, "sheath": 0.0}.get(hero.act_name, 0.62)
func ahead() -> Vector3: return Vector3(sin(deg_to_rad(yaw)), 0, cos(deg_to_rad(yaw)))
func do(b: String) -> void:
	if trans >= 0.0 or over > 0.0: return
	if b == "bag":
		if not fight: bag.show_panel(true)
		return
	if not spot.is_empty():   # авирч байхад үсрэх, бултах товч = тавьж үсрэх
		if b in ["jump", "dodge"]: _let_go(1.3)
		return
	if hero.busy() and hero.act_t < hero.LEN[hero.act_name] * free_at():
		if b != "duck": want = b
		return
	want = ""; var s := stick(); var on := s.length() > 0.2
	match b:
		"duck": if hero.lift < 0.02: low = not low
		"jump":
			if hero.lift > 0.02: return
			low = false; jv = JUMP; hero.lift = 0.021
			if on:   # явж байвал агаарт урагш эргэж давна
				yaw = rad_to_deg(atan2(s.x, s.y)); jv = FLIP; hero.act("flip"); dash = ahead() * clampf(v.length() * 1.05, 1.25, 2.4)
			elif hero.act_name != "sheath": hero.act_name = ""
		"hit":
			low = false
			if fight and absf(mob.position.x - hero.position.x) < 1.7 and mhp > 0.0: yaw = 90.0 if mob.position.x > hero.position.x else -90.0
			elif on: yaw = rad_to_deg(atan2(s.x, s.y))
			struck = false
			if not hero.armed: hero.act("draw"); combo = 0; dash = ahead() * 0.9
			else: combo = combo % 3 + 1 if calm < 1.1 else 1; hero.act("hit%d" % combo); dash = ahead() * [0.9, 0.9, 1.9][combo - 1]
			calm = 0.0
		"dodge":
			if hero.lift > 0.02: return
			low = false; combo = 0
			if on: yaw = rad_to_deg(atan2(s.x, s.y)); hero.act("roll"); dash = ahead() * 3.4
			else: hero.act("hop"); dash = ahead() * -2.7

func _process(d: float) -> void:
	fps = lerpf(fps, 1.0 / maxf(d, 0.001), 0.06); slow = slow + d if fps < 40.0 else 0.0
	if slow > 4.0 and get_viewport().scaling_3d_scale > 0.9: get_viewport().scaling_3d_scale = 0.75   # удаан утсанд 3D зургийн нягтыг нэг удаа багасгана
	d = minf(d, 0.05)
	if bag.open: bag.idle(d); return   # самбар нээлттэй үед тоглоом зогсоно
	_shift(d); punch = maxf(0.0, punch - d * 4.0); stop -= d
	for n in nums: n[2] += d
	nums = nums.filter(func(n): return n[2] < 0.9)
	for s in sparks: s[1] += d
	sparks = sparks.filter(func(s): return s[1] < 0.22)
	if stop <= 0.0:
		if trans < 0.45 and trans >= 0.0: d *= 0.25   # манан бүрхэх үед удааширна
		calm += d
		if not spot.is_empty(): _climb(d)
		elif hero.act_name == "vault": _vault(d)
		else: _walk(d)
		if fight: _battle(d)
		else: _roam(d); bag.step(d)
	_camera(1.0 - exp(-d * (7.0 if not fight else 9.0))); _trail(d)
	if Engine.get_process_frames() % 20 == 0 or fight or trans >= 0.0 or not nums.is_empty() or peace > 0.0: ui.queue_redraw()

func _walk(d: float) -> void:
	var s := stick() if over <= 0.0 and trans < 0.0 else Vector2.ZERO; var tv := Vector3.ZERO; var lock: bool = hero.busy() and hero.act_name != "sheath"
	if lock:
		var f: float = hero.act_t / hero.LEN[hero.act_name]; var k := 1.0
		match hero.act_name:
			"roll": k = smoothstep(0.0, 0.12, f) * (1.0 - smoothstep(0.78, 1.0, f))
			"hop": k = smoothstep(0.02, 0.12, f) * (1.0 - smoothstep(0.42, 0.66, f))
			"hurt": k = 1.0 - smoothstep(0.1, 0.8, f)
			"down": k = 1.0 - smoothstep(0.1, 0.5, f)
			"win": k = 0.0
			"flip":   # агаарт бага зэрэг жолооддог, буугаад гүйлтийн хурдандаа шилжинэ
				k = 1.0
				if s.length() > 0.12: yaw += clampf(rad_to_deg(angle_difference(deg_to_rad(yaw), atan2(s.x, s.y))), -110.0 * d, 110.0 * d); dash = ahead() * dash.length()
			_: k = smoothstep(0.2, 0.32, f) * (1.0 - smoothstep(0.5, 0.66, f))
		tv = dash * k; if hero.lift > 0.02 and hero.act_name.begins_with("hit"): tv = v.lerp(tv, 0.2)
		v = tv
	else:
		if s.length() > 0.12:
			# бага зэрэг түлхвэл алхана, бүтэн түлхвэл гүйнэ, суусан бол мөлхөнө
			var a := s.length(); var sp: float = lerpf(0.45, J.WALK, smoothstep(0.12, 0.45, a)) if a < 0.6 else lerpf(J.WALK, J.RUN, smoothstep(0.6, 0.92, a)); tv = Vector3(s.x, 0, s.y).normalized() * bag.stat("spd") / 10.0 * (sp if not low else minf(sp, 0.6))
		v = v.move_toward(tv, d * (9.0 if tv != Vector3.ZERO else 11.0) * (1.0 if hero.lift < 0.02 else 0.35))
		if want != "": do(want)
	if want != "" and hero.busy() and hero.act_t >= hero.LEN[hero.act_name] * free_at(): do(want)
	if not lock and v.length() > 0.05: yaw = rad_to_deg(lerp_angle(deg_to_rad(yaw), atan2(v.x, v.z), 1.0 - exp(-d * 13.0)))
	elif not lock and fight and mhp > 0.0: yaw = 90.0 if mob.position.x > hero.position.x else -90.0   # тулаанд зогсвол дайсан руугаа харна
	_turn(d)
	# өгсөхдөө удаан, уруудахдаа арай хурдан; мод чулууг тойрч гулгана, хаднаас бууж үсэрнэ
	var from := hero.position; var dir := v.normalized(); var feet: float = from.y + hero.lift
	if fight: hero.position.x = clampf(from.x + v.x * d, -Arena.HALF, Arena.HALF)
	else:
		var up: float = (Field.base(from.x + dir.x * .15, from.z + dir.z * .15) - Field.base(from.x - dir.x * .15, from.z - dir.z * .15)) / .3; hero.position = field.move(from + v * d * clampf(1.0 - up * 0.45, 0.72, 1.12), feet)
	var real := (hero.position - from) * Vector3(1, 0, 1) / maxf(d, 0.001)
	if hero.lift > 0.02 or from.y - hero.position.y > 0.3:
		if hero.lift <= 0.02: jv = 0.0
		jv -= GRAV * d; hero.lift = feet + jv * d - hero.position.y; hero.rise = jv
		if hero.lift <= 0.0:
			hero.lift = 0.0; jv = 0.0
			if hero.act_name == "" and not lock: v *= 0.6
			elif hero.act_name == "flip": hero.act_t = maxf(hero.act_t, hero.LEN.flip * 0.84)   # өгсүүрт эрт буувал эргэлтээ дуусгасан байна
	else: hero.lift = 0.0; jv = 0.0
	hero.duck = move_toward(hero.duck, 1.0 if low else 0.0, d * 7.0)
	var fw := v.dot(hero.global_basis.z); hero.vel = fw if hero.act_name == "flip" else fw * 0.6 if lock else clampf(real.length(), minf(v.length(), 0.35), v.length())   # саадад тулбал алхаа нь ч удааширна
	if hero.armed and calm > SHEATH and not hero.busy() and not fight and hero.lift < 0.02: hero.act("sheath")
	hero.step(d)
	if not fight and over <= 0.0 and trans < 0.0 and not lock and s.y < -0.5 and absf(s.x) < 0.75:
		var q: Array = Field.spot(hero.position + Vector3(0, hero.lift, 0))
		if not q.is_empty(): spot = q; low = false; hero.duck = 0.0; hero.armed = false; hero.act_name = ""; hero.climb = q[0]; hero.position = Vector3(hero.position.x, hero.position.y + hero.lift, hero.position.z); hero.lift = 0.0; hero.cy = hero.position.y; v = Vector3.ZERO; jv = 0.0; want = ""
func _turn(d: float) -> void:
	var old: float = hero.rotation_degrees.y; hero.rotation.y = lerp_angle(hero.rotation.y, deg_to_rad(yaw), 1.0 - exp(-d * 20.0)); hero.turn = wrapf(hero.rotation_degrees.y - old, -180.0, 180.0) / maxf(d, 0.001)

# ---- авирах
func _climb(d: float) -> void:
	var s := stick(); yaw = 180.0; _turn(d); var sp: float = {"ladder": 1.0, "holds": 0.75, "rope": 0.85}[spot[0]]; var g: float = Field.base(spot[1], Field.FACE + 0.3); var go := -s.y if absf(s.y) > 0.2 else 0.0
	hero.position.x = move_toward(hero.position.x, spot[1], d * 1.6); hero.position.z = move_toward(hero.position.z, Field.FACE + {"ladder": 0.34, "holds": 0.25, "rope": 0.30}[spot[0]], d * 1.6)
	hero.position.y = maxf(g, hero.position.y + go * sp * d); hero.cy = hero.position.y; hero.vel = 0.0; hero.turn = 0.0
	if hero.position.y > Field.TOP - 0.62: vault = hero.position; spot = []; hero.climb = ""; hero.act("vault")
	elif go < 0.0 and hero.position.y <= g + 0.01: _let_go(0.0)
	hero.step(d)
func _let_go(push: float) -> void:   # тавих: push > 0 бол хойш үсэрнэ
	var y := hero.position.y; spot = []; hero.climb = ""; hero.position.z = Field.FACE + 0.42; var g := Field.base(hero.position.x, hero.position.z); hero.position.y = g; hero.lift = maxf(0.021, y - g) if push > 0.0 else 0.0; v = Vector3(0, 0, push); jv = 1.6 if push > 0.0 else 0.0; yaw = 0.0 if push > 0.0 else 180.0
func _vault(d: float) -> void:
	hero.step(d); var f: float = hero.act_t / hero.LEN.vault if hero.act_name == "vault" else 1.0
	hero.position = Vector3(vault.x, lerpf(vault.y, Field.TOP, smoothstep(0.05, 0.72, f)), lerpf(vault.z, Field.FACE - 0.34, smoothstep(0.42, 0.95, f))); v = Vector3.ZERO; hero.vel = 0.0
	if f >= 1.0: hero.position = Vector3(vault.x, Field.TOP, Field.FACE - 0.34)

# ---- шилжилт
func shift(f: Callable) -> void: trans = 0.0; trans_do = f; fog.visible = true; want = ""
func _shift(d: float) -> void:
	if trans < 0.0: return
	var was := trans; trans += d / 1.05; fog.material.set_shader_parameter("p", clampf(trans, 0.0, 1.0)); fog.material.set_shader_parameter("when", trans)
	if was < 0.45 and trans >= 0.45: trans_do.call()
	if trans >= 1.0: trans = -1.0; fog.visible = false
func _enter(first: bool) -> void:
	if not spot.is_empty(): _let_go(0.0)
	back = hero.position; back_yaw = yaw; fell = mob.position; fight = true; field.visible = false; arena.visible = true; env.background_color = arena.fog; hero.land = Arena.flat; hero.position = Vector3(-1.35, 0, 0); hero.rotation_degrees.y = 90.0; yaw = 90.0; hero.act_name = ""; hero.lift = 0.0; hero.duck = 0.0; hero.spr.clear(); low = false; v = Vector3.ZERO; jv = 0.0; combo = 0; calm = 5.0
	mob.position = Vector3(1.05, 0, 0); mob.rotation_degrees.y = -90.0; mob_yaw = -90.0; mob.lift = 0.0; mob.play("idle"); mhp = MOB_HP; cool = 1.1; mvx = 0.0; row = 0; over = 0.0; hp = bag.stat("hp"); nums.clear()
	if first: _hurt_mob(hit(10), 1.0)
	look = Vector3.ZERO; _camera(1.0)
func _leave() -> void:
	var won := mhp <= 0.0; fight = false; field.visible = true; arena.visible = false; env.background_color = Field.FOG; hero.land = Field.height; hero.position = back; yaw = back_yaw; hero.rotation_degrees.y = yaw; hero.act_name = ""; hero.lift = 0.0; hero.spr.clear(); v = Vector3.ZERO; over = 0.0; nums.clear(); peace = 3.5; calm = minf(calm, 5.0)
	mob_on = not won; mob_wait = 12.0; mob.visible = mob_on; mob.position = field.solve(HOME); mob.lift = 0.0; mob.play("idle"); mob_goal = HOME; look = hero.position; _camera(1.0)
	if won: bag.drop(fell)

# ---- мангас газрын зураг дээр: тэнүүчилнэ, харвал хөөнө
func _roam(d: float) -> void:
	peace = maxf(0.0, peace - d)
	if not mob_on:
		mob_wait -= d; if mob_wait <= 0.0 and hero.position.distance_to(field.solve(HOME)) > 1.6: mob_on = true; mob.visible = true; mob.play("alert"); peace = maxf(peace, 1.0)
		return
	if trans >= 0.0: mob.step(d); return
	var to := hero.position - mob.position; to.y = 0.0; var far := to.length(); var reach: bool = peace <= 0.0 and spot.is_empty() and hero.act_name != "vault" and hero.position.y < Field.TOP - 0.3; var see := 1.7 if low else 3.1; var tv := Vector3.ZERO
	match mob.act:
		"alert": if mob.t > 0.5: mob.play("run")
		"run":
			if not reach or far > 4.6: mob.play("idle"); mob_goal = HOME
			else: tv = to.normalized() * 1.5
		_:
			if reach and far < see: mob.play("alert"); nums.append([mob.position + Vector3(0, 0.95, 0), "!", 0.0, Color(1, 0.35, 0.2)])
			else:
				var g := mob_goal - mob.position; g.y = 0.0
				if g.length() < 0.25:
					if mob.act != "idle": mob.play("idle")
				elif mob.act != "walk": mob.play("walk")
				if mob.act == "walk": tv = g.normalized() * 0.5
				if mob.act == "idle" and mob.t > 1.6 or mob.t > 6.0: mob_goal = HOME + Vector3(randf_range(-1.3, 1.3), 0, randf_range(-1.1, 1.1)); mob.t = 0.0
	mob_v = mob_v.move_toward(tv, d * 7.0); var q := mob.position; mob.position = field.move(q + mob_v * d, 0.0); mob.vel = mob_v.length()
	if mob_v.length() > 0.1 or mob.act == "alert": var a := atan2(mob_v.x, mob_v.z) if mob.act != "alert" else atan2(to.x, to.z); mob.rotation.y = lerp_angle(mob.rotation.y, a, 1.0 - exp(-d * 10.0))
	mob.step(d)
	if peace > 0.0 or not spot.is_empty() or absf(hero.position.y + hero.lift - mob.position.y) > 0.6: return
	var f: float = hero.act_t / hero.LEN[hero.act_name] if hero.busy() else 0.0
	if DMG.has(hero.act_name) and f > 0.3 and f < 0.6 and far < 1.05 and hero.global_basis.z.dot(to.normalized()) > 0.3: mob.flash = 1.0; sparks.append([mob.position + Vector3(0, 0.4, 0), 0.0]); shift(_enter.bind(true))   # түрүүлж цохивол давуутай эхэлнэ
	elif far < 0.52: shift(_enter.bind(false))

# ---- тулаан
func _hurt_mob(n: int, push: float) -> void:
	mhp = maxf(0.0, mhp - n); mob.flash = 1.0; row += 1; var s := signf(mob.position.x - hero.position.x); mvx = push * (s if s != 0.0 else 1.0); nums.append([mob.position + Vector3(0, 0.85 + mob.lift, 0), str(n), 0.0, YELLOW]); sparks.append([mob.position + Vector3(-s * 0.12, 0.38 + mob.lift, 0.2), 0.0])
	if mhp <= 0.0: mob.play("die"); mvx *= 1.6; over = 0.01; low = false; want = ""
	elif not mob.act in ["leap", "sweep"]: mob.play("hurt")
func hit(n: int) -> int: return roundi(n * bag.stat("atk") / 10.0)   # довтолгоо 10 бол DMG хэвээрээ
func _hurt_hero(n: int) -> void:
	n = maxi(2, n - int(bag.stat("def"))); hp = maxf(0.0, hp - n); var s := signf(hero.position.x - mob.position.x); if s == 0.0: s = -1.0
	yaw = -90.0 * s; dash = Vector3(s * 2.0, 0, 0); hero.act("hurt" if hp > 0.0 else "down"); low = false; want = ""; nums.append([hero.position + Vector3(0, 1.15 + hero.lift, 0), str(n), 0.0, Color(1, 0.36, 0.26)]); sparks.append([hero.position + Vector3(0, 0.55 + hero.lift, 0.2), 0.0]); punch = 0.6; stop = 0.05; struck = true
	if hp <= 0.0: over = 0.01; hero.lift = 0.0; jv = 0.0
func _battle(d: float) -> void:
	if trans >= 0.0 and trans < 0.7: mob.step(d); return
	if over > 0.0:
		over += d
		if mhp <= 0.0 and over > 0.75 and hero.lift < 0.02 and not hero.busy(): hero.act("win"); hero.armed = true
		if over > 2.5 and trans < 0.0: shift(_leave)
	var dx := hero.position.x - mob.position.x; var ad := absf(dx); var s := signf(dx)
	# Жангарын цохилт
	if hero.busy() and DMG.has(hero.act_name) and not struck and mhp > 0.0:
		var f: float = hero.act_t / hero.LEN[hero.act_name]; var w := [0.44, 0.62] if hero.act_name == "hit3" else [0.32, 0.58]
		if f > w[0] and f < w[1] and ad < 1.08 and -s * hero.global_basis.z.x > 0.2 and absf(hero.lift - mob.lift) < 0.75: struck = true; _hurt_mob(hit(DMG[hero.act_name]), 3.4 if hero.act_name == "hit3" else 1.7); stop = 0.075 if hero.act_name == "hit3" else 0.05; punch = 1.0 if hero.act_name == "hit3" else 0.6
	# мангас
	cool -= d; mob.vel = 0.0; var safe: bool = hero.act_name in ["roll", "hop"] and hero.act_t < hero.LEN[hero.act_name] * 0.75 or hero.act_name in ["hurt", "down"]; var tv := 0.0
	match mob.act:
		"die": pass
		"hurt":
			if mob.t > 0.32:
				if row >= 3: row = 0; mob.play("run"); cool = 0.7; mvx = -s * 4.6   # гурав дараалан цохиулбал ухарна
				else: mob.play("run"); cool = minf(cool, 0.45)
		"wind_leap": if mob.t > 0.60: mob.play("leap"); mvx = clampf(dx + s * 0.45, -2.3, 2.3) / 0.46
		"leap":
			mob.lift = maxf(0.0, sin(clampf(mob.t / 0.46, 0.0, 1.0) * PI) * 0.62)
			if ad < 0.42 and not safe and not (hero.duck > 0.6) and hero.lift < mob.lift + 0.55: _hurt_hero(15); mvx *= -0.4
			if mob.t > 0.46: mob.lift = 0.0; mvx = 0.0; mob.play("rest"); row = 0
		"wind_sweep": if mob.t > 0.55: mob.play("sweep"); mvx = s * 2.9
		"sweep":
			if ad < 0.58 and not safe and hero.lift < 0.24: _hurt_hero(11)
			if mob.t > 0.42: mvx = 0.0; mob.play("rest"); row = 0
		"rest": if mob.t > 0.75: mob.play("run"); cool = randf_range(0.5, 1.2)
		_:
			if over > 0.0:
				if mob.act != "idle": mob.play("idle")
			else:
				if mob.act != "run": mob.play("run")
				tv = s * 1.15 if ad > 1.35 else (-s * 0.7 if ad < 0.8 else 0.0)
				if cool <= 0.0 and ad < 1.9: mob.play("wind_leap" if randf() < 0.55 else "wind_sweep"); mob.rotation_degrees.y = 90.0 * s
	mvx = move_toward(mvx, 0.0, d * (0.0 if mob.act in ["leap", "sweep"] else 9.0)); mob.position.x = clampf(mob.position.x + (tv + mvx) * d, -Arena.HALF - 0.3, Arena.HALF + 0.3); mob.vel = tv
	if not mob.act in ["leap", "sweep", "die"] and s != 0.0: mob.rotation.y = lerp_angle(mob.rotation.y, PI / 2 * s, 1.0 - exp(-d * 14.0))
	if not mob.act in ["leap", "die"] and not hero.act_name in ["roll", "down"] and hero.lift < 0.45 and ad < 0.44 and mhp > 0.0: var p := (0.44 - ad) * (s if s != 0.0 else -1.0); hero.position.x = clampf(hero.position.x + p * 0.5, -Arena.HALF, Arena.HALF); mob.position.x -= p * 0.5
	mob.step(d)

# ---- камер
var look := Vector3.ZERO
func _camera(k: float) -> void:
	if fight:   # хажуугаас, жаахан дээрээс; хоёулаа багтахаар ойртож, холдоно
		var a := hero.position.x; var b := mob.position.x; var mid := clampf((a + b) / 2, -2.6, 1.8); look = look.lerp(Vector3(mid, hero.lift * 0.62, 0), k); dist = lerpf(dist, clampf(absf(a - b) * 0.75 + 3.7, 4.5, 6.4) - punch * 0.35, k) if k < 1.0 else 4.7
		var n := Basis(Vector3.RIGHT, deg_to_rad(-13.0)); cam.position = look + Vector3(0.32, 0.46, 0) + n.z * dist; cam.basis = n * Basis(Vector3.BACK, PI / 2) if side else n; tilt = 13.0; arena.follow(hero.position + Vector3(0, 0.5 + hero.lift, 0), cam.position); return
	look = look.lerp(hero.position + Vector3(0, hero.lift * 0.5, 0) + v * 0.12 + Vector3(0, 0, 0.15), k); dist = lerpf(dist, knob.dist, minf(1.0, k * 2.0)); var c := look + Vector3(0, 0.50, 0); var t: float = knob.tilt
	# дов дүрийг халхалбал камер өөрөө арай дээш гарна
	while t < 70.0:
		var z := Basis(Vector3.RIGHT, deg_to_rad(-t)).z; var ok := true
		for i in range(1, 9): var p: Vector3 = c + z * dist * i / 8.0; ok = ok and p.y > Field.base(p.x, p.z) + 0.25
		if ok: break
		t += 2.0
	tilt = lerpf(tilt, t, minf(1.0, k * 2.0)); var b := Basis(Vector3.RIGHT, deg_to_rad(-tilt)); cam.position = c + b.z * dist; field.follow(hero.position + Vector3(0, 0.5 + hero.air + hero.lift, 0), cam.position)
	cam.basis = b * Basis(Vector3.BACK, PI / 2) if side else b
func _trail(d: float) -> void:
	for h in hist: h[2] -= d / 0.13
	while not hist.is_empty() and hist[0][2] <= 0.0: hist.pop_front()
	var f: float = hero.act_t / hero.LEN[hero.act_name] if hero.busy() else 0.0
	if hero.armed and DMG.has(hero.act_name) and f > 0.2 and f < 0.72: var b: Array = hero.blade(); hist.append([b[0], b[1], 1.0])
	var m: ImmediateMesh = trail.mesh; m.clear_surfaces()
	if hist.size() < 3: return
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := hist.size() - 1
	for i in n * 4 + 1:   # гөлгөр муруй
		var x := i / 4.0; var j := mini(int(x), n - 1); var w := x - j; var a: Array = hist[maxi(j - 1, 0)]; var b: Array = hist[j]; var c: Array = hist[j + 1]; var e: Array = hist[mini(j + 2, n)]
		for z in 2: m.surface_set_color(Color(1, 1, 1, lerpf(b[2], c[2], w))); m.surface_set_uv(Vector2(x / n, z)); m.surface_add_vertex((b[z] as Vector3).cubic_interpolate(c[z], a[z], e[z], w))
	m.surface_end()

# ---- товч, цус, бичвэр
func at(p: Vector3) -> Vector2: return to_l(cam.unproject_position(p))
func _gauge(r: Rect2, f: float, c: Color) -> void:
	var k := u(); ui.draw_rect(r.grow(2.5 * k), Color(0.12, 0.07, 0.06, 0.9)); ui.draw_rect(r, Color(0.28, 0.22, 0.22)); ui.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(f, 0.0, 1.0), r.size.y)), c); ui.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(f, 0.0, 1.0), r.size.y * 0.35)), Color(1, 1, 1, 0.22))
func _draw_ui() -> void:
	if bag.open: bag.draw(ui); return
	var k := u(); var hide := trans >= 0.25 and trans < 0.75
	for s in sparks:
		var p := at(s[0]); var f: float = s[1] / 0.22; var r := 46.0 * k * (0.5 + f)
		for i in 8: var a := Vector2.from_angle(i * TAU / 8 + 0.3) * r * (1.0 if i % 2 == 0 else 0.62); ui.draw_line(p + a * (0.25 + 0.6 * f), p + a, Color(1, 0.97, 0.8, 1.0 - f), 5 * k * (1.0 - f) + 1.0, true)
	if not hide:
		if fight and mhp > 0.0:
			var p := at(mob.position + Vector3(0, 0.86 + mob.lift * 0.6, 0)); _gauge(Rect2(p - Vector2(34 * k, 6 * k), Vector2(68 * k, 7 * k)), mhp / MOB_HP, Color(0.86, 0.30, 0.22))
			if mob.act.begins_with("wind") and over <= 0.0: _text("Суу!" if mob.act == "wind_leap" else "Үсэр!", p - Vector2(0, 20 * k), 19, Color(1, 0.55, 0.3))
		for n in nums: _text(n[1], at(n[0]) - Vector2(0, 46 * k * n[2]), 26 if n[1] != "!" else 34, Color(n[3], 1.0 - smoothstep(0.55, 0.9, n[2])))
		if over > 0.5 and trans < 0.45: _text("Яллаа!" if mhp <= 0.0 else "Ялагдлаа", Vector2(size.x / 2, 92 * k), 40, YELLOW if mhp <= 0.0 else Color(0.85, 0.80, 0.95))
	if trans < 0.0 and not fight and spot.is_empty() and hero.act_name != "vault" and not Field.spot(hero.position).is_empty(): _text("Дээш түлхэж авирна", at(hero.position + Vector3(0, 1.3, 0)), 15)
	var c := joy_at if joy_id >= 0 else Vector2(122 * k, size.y - 96 * k)
	ui.draw_circle(c, 58 * k, Color(0.07, 0.10, 0.12, 0.34)); ui.draw_arc(c, 58 * k, 0, TAU, 56, Color(YELLOW, 0.75), 2.5 * k, true); var o := c + joy * 50 * k
	ui.draw_circle(o, 25 * k, Color(YELLOW, 0.95)); ui.draw_arc(o, 25 * k, 0, TAU, 40, Color(0.35, 0.20, 0.08), 2.5 * k, true)
	for b in buttons():
		var p: Vector2 = buttons()[b][0]; var r: float = buttons()[b][1]; var on: bool = press.values().has(b) or (b == "duck" and low)
		ui.draw_circle(p, r, {"hit": Color(0.76, 0.20, 0.13, 0.95), "dodge": Color(0.15, 0.30, 0.66, 0.95), "duck": Color(0.42, 0.28, 0.17, 0.95), "jump": Color(0.16, 0.45, 0.24, 0.95), "bag": Color(0.13, 0.16, 0.22, 0.88)}[b]); if on: ui.draw_circle(p, r, Color(1, 1, 1, 0.25))
		ui.draw_arc(p, r, 0, TAU, 56, YELLOW, 3 * k, true); _text(NAME[b], p, 18 if b == "hit" else 14)
		if b == "bag": bag.draw_button(ui, p, r)
	if fight:
		var w := 190 * k; var q := Vector2(size.x / 2 - w / 2 + 12 * k, size.y - 34 * k); _gauge(Rect2(q, Vector2(w, 12 * k)), hp / bag.stat("hp"), Color(0.36, 0.72, 0.30) if hp > 30 else Color(0.90, 0.55, 0.18)); _text("Жангар  %d" % roundi(hp), q + Vector2(w / 2 + 6 * k, -11 * k), 13)
		var f := q + Vector2(-20 * k, -2 * k); ui.draw_circle(f, 27 * k, Color(0.16, 0.30, 0.52)); ui.draw_texture_rect_region(Field.Tex.get_tex(), Rect2(f - Vector2(25, 26) * k, Vector2(50, 50) * k), Field.Tex.FACE); ui.draw_arc(f, 27 * k, 0, TAU, 48, YELLOW, 3 * k, true)
	else:
		for n in KNOB:
			var w: Array = KNOB[n]; var b := bar(n); var x: float = b.position.x + b.size.x * (knob[n] - w[1]) / (w[2] - w[1]); var m := b.position.y + b.size.y / 2
			ui.draw_line(Vector2(b.position.x, m), Vector2(b.end.x, m), Color(0.07, 0.10, 0.12, 0.55), 8 * k); ui.draw_line(Vector2(b.position.x, m), Vector2(x, m), YELLOW, 5 * k); ui.draw_circle(Vector2(x, m), 11 * k, Color(1, 0.97, 0.9)); ui.draw_arc(Vector2(x, m), 11 * k, 0, TAU, 32, Color(0.35, 0.20, 0.08), 2.5 * k, true)
			_text("%s  %s" % [w[0], w[4] % knob[n]], Vector2(b.get_center().x, 14 * k), 14)
	if not fight: bag.draw_toast(ui)
	_text("%d FPS" % roundi(fps), Vector2(size.x * 0.5, 14 * k if fight else size.y - 16 * k), 13)
func _text(s: String, p: Vector2, z: float, c := Color(1, 0.97, 0.9)) -> void:
	var f := int(z * u()); var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x; var q := p + Vector2(-w / 2, f * 0.35); ui.draw_string_outline(font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, int(z * 0.24 * u()), Color(0.12, 0.07, 0.06, c.a)); ui.draw_string(font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, c)
