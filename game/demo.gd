# Утсан дээр турших талбай: joystick, цохих, бултах товч. Дүр нь d3/jangar3d.gd.
# Утас босоо байвал зургийг өөрөө 90 хэм эргүүлнэ (зарим апп дэлгэц эргүүлдэггүй).
extends Node3D
const J := preload("res://d3/jangar3d.gd")
const Field := preload("res://field.gd")
# дэлгэцийн дээд талын тохируулга: [нэр, бага, их, алхам, бичих хэлбэр]
const KNOB := {"tilt": ["Камерын өнцөг", 15.0, 80.0, 1.0, "%d°"], "dist": ["Камерын зай", 3.0, 10.0, 0.1, "%.1f"]}
const FOV := 24.0
const YELLOW := Color(1.0, 0.85, 0.47)
var hero: Node3D
var cam := Camera3D.new()
var ui: Control
var trail: MeshInstance3D
var field: Node3D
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
var combo := 0
var want := ""                # дарааллаар хийх үйлдэл
var calm := 9.0               # сүүлийн цохилтоос хойш
var dash := Vector3.ZERO
var fps := 60.0
var slow := 0.0
var font: Font

func _ready() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Field.FOG; add_child(e)
	field = Field.new(); add_child(field); hero = J.new(); add_child(hero); hero.set_process(false); hero.land = Field.height; hero.position = field.solve(Vector3(0.9, 0, -0.7))
	trail = MeshInstance3D.new(); trail.mesh = ImmediateMesh.new(); trail.material_override = _mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; void fragment(){ ALBEDO = mix(vec3(.70, .88, 1.), vec3(1.), UV.y); ALPHA = COLOR.a * smoothstep(0., .55, UV.y) * smoothstep(0., .3, UV.x) * .85; }"); trail.custom_aabb = AABB(Vector3(-60, -5, -60), Vector3(120, 10, 120)); add_child(trail)
	cam.fov = FOV; cam.near = 0.3; cam.far = 60.0; add_child(cam); cam.current = true
	font = ThemeDB.fallback_font
	var cl := CanvasLayer.new(); add_child(cl); ui = Control.new(); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(ui); ui.draw.connect(_draw_ui)
	get_viewport().size_changed.connect(_fit); _fit(); _camera(1.0)
func _mat(code: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code; return m
# ---- дэлгэц: L нь хэвтээ зургийн цэг, S нь жинхэнэ дэлгэцийн цэг
func _fit() -> void:
	var s := Vector2(get_viewport().get_visible_rect().size); side = s.y > s.x; size = Vector2(maxf(s.x, s.y), minf(s.x, s.y))
	ui.size = size; ui.rotation = PI / 2 if side else 0.0; ui.position = Vector2(s.x, 0) if side else Vector2.ZERO
	cam.keep_aspect = Camera3D.KEEP_WIDTH if side else Camera3D.KEEP_HEIGHT; ui.queue_redraw()
func to_l(p: Vector2) -> Vector2: return Vector2(p.y, size.y - p.x) if side else p
func u() -> float: return size.y / 390.0        # 1 нэгж = iPhone-ы 1 pt орчим
func buttons() -> Dictionary: return {"hit": [Vector2(size.x - 104 * u(), size.y - 92 * u()), 50.0 * u()], "dodge": [Vector2(size.x - 214 * u(), size.y - 66 * u()), 38.0 * u()]}

func bar(n: String) -> Rect2: var w := 168 * u(); return Rect2(size.x * 0.5 + (-w - 26 * u() if n == "tilt" else 26 * u()), 34 * u(), w, 8 * u())
func tune(n: String, x: float) -> void: var b := bar(n); var k: Array = KNOB[n]; knob[n] = snappedf(lerpf(k[1], k[2], clampf((x - b.position.x) / b.size.x, 0.0, 1.0)), k[3]); ui.queue_redraw()

func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		var p := to_l(ev.position)
		if ev.pressed:
			for n in KNOB:
				var q := bar(n); if p.y < q.end.y + 16 * u() and p.x > q.position.x - 22 * u() and p.x < q.end.x + 22 * u(): grab[ev.index] = n; tune(n, p.x); return
			for b in buttons():
				if p.distance_to(buttons()[b][0]) < buttons()[b][1] * 1.25: press[ev.index] = b; do(b); ui.queue_redraw(); return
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
		if ev.keycode in [KEY_J, KEY_SPACE]: do("hit")
		elif ev.keycode in [KEY_K, KEY_SHIFT]: do("dodge")
func stick() -> Vector2:
	var k := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down")); return k.limit_length(1.0) if k != Vector2.ZERO else joy
func do(b: String) -> void:
	if hero.busy() and hero.act_t < hero.LEN[hero.act_name] * (0.62 if hero.act_name != "roll" else 0.8): want = b; return
	want = ""; var s := stick(); var on := s.length() > 0.2
	if on: yaw = rad_to_deg(atan2(s.x, s.y))
	var f := Vector3(sin(deg_to_rad(yaw)), 0, cos(deg_to_rad(yaw)))
	if b == "hit":
		combo = combo % 3 + 1 if calm < 1.1 else 1; calm = 0.0; hero.armed = true; hero.act("hit%d" % combo); dash = f * [0.9, 0.9, 1.9][combo - 1]
	elif on: hero.act("roll"); dash = f * 3.4; combo = 0
	else: hero.act("hop"); dash = f * -2.7; combo = 0

func _process(d: float) -> void:
	fps = lerpf(fps, 1.0 / maxf(d, 0.001), 0.06); d = minf(d, 0.05); var s := stick(); calm += d
	var tv := Vector3.ZERO
	if hero.busy():
		var f: float = hero.act_t / hero.LEN[hero.act_name]; var k := 1.0
		match hero.act_name:
			"roll": k = smoothstep(0.0, 0.12, f) * (1.0 - smoothstep(0.78, 1.0, f))
			"hop": k = smoothstep(0.02, 0.12, f) * (1.0 - smoothstep(0.42, 0.66, f))
			_: k = smoothstep(0.2, 0.32, f) * (1.0 - smoothstep(0.5, 0.66, f))
		tv = dash * k; v = tv
	else:
		if s.length() > 0.12:
			# бага зэрэг түлхвэл алхана, бүтэн түлхвэл гүйнэ
			var a := s.length(); var sp: float = lerpf(0.45, J.WALK, smoothstep(0.12, 0.45, a)) if a < 0.6 else lerpf(J.WALK, J.RUN, smoothstep(0.6, 0.92, a)); tv = Vector3(s.x, 0, s.y).normalized() * sp
		v = v.move_toward(tv, d * (9.0 if tv != Vector3.ZERO else 11.0))
		if want != "": do(want)
	if want != "" and hero.busy() and hero.act_t >= hero.LEN[hero.act_name] * (0.62 if hero.act_name != "roll" else 0.8): do(want)
	if not hero.busy() and v.length() > 0.05: yaw = rad_to_deg(lerp_angle(deg_to_rad(yaw), atan2(v.x, v.z), 1.0 - exp(-d * 13.0)))
	var old: float = hero.rotation_degrees.y; hero.rotation.y = lerp_angle(hero.rotation.y, deg_to_rad(yaw), 1.0 - exp(-d * 20.0)); hero.turn = wrapf(hero.rotation_degrees.y - old, -180.0, 180.0) / maxf(d, 0.001)
	# өгсөхдөө удаан, уруудахдаа арай хурдан; мод чулууг тойрч гулгана
	var from := hero.position; var dir := v.normalized(); var up: float = (Field.height(from.x + dir.x * .15, from.z + dir.z * .15) - Field.height(from.x - dir.x * .15, from.z - dir.z * .15)) / .3
	hero.position = field.solve(from + v * d * clampf(1.0 - up * 0.45, 0.72, 1.12)); var real := (hero.position - from) * Vector3(1, 0, 1) / maxf(d, 0.001)
	var fw := v.dot(hero.global_basis.z); hero.vel = fw if not hero.busy() else fw * 0.6
	if not hero.busy(): hero.vel = clampf(real.length(), minf(v.length(), 0.35), v.length())   # саадад тулбал алхаа нь ч удааширна
	if hero.armed and calm > 5.0 and not hero.busy(): hero.armed = false
	hero.step(d)
	_camera(1.0 - exp(-d * 7.0)); _trail(d)
	# удаан утсанд 3D зургийн нягтыг нэг удаа багасгана
	slow = slow + d if fps < 40.0 else 0.0
	if slow > 4.0 and get_viewport().scaling_3d_scale > 0.9: get_viewport().scaling_3d_scale = 0.75
	if Engine.get_process_frames() % 20 == 0: ui.queue_redraw()
var look := Vector3.ZERO
func _camera(k: float) -> void:
	look = look.lerp(hero.position + v * 0.12 + Vector3(0, 0, 0.15), k); dist = lerpf(dist, knob.dist, minf(1.0, k * 2.0)); var c := look + Vector3(0, 0.50, 0); var t: float = knob.tilt
	# дов дүрийг халхалбал камер өөрөө арай дээш гарна
	while t < 70.0:
		var z := Basis(Vector3.RIGHT, deg_to_rad(-t)).z; var ok := true
		for i in range(1, 9): var p: Vector3 = c + z * dist * i / 8.0; ok = ok and p.y > Field.height(p.x, p.z) + 0.25
		if ok: break
		t += 2.0
	tilt = lerpf(tilt, t, minf(1.0, k * 2.0)); var b := Basis(Vector3.RIGHT, deg_to_rad(-tilt)); cam.position = c + b.z * dist; field.follow(hero.position + Vector3(0, 0.5 + hero.air, 0), cam.position)
	cam.basis = b * Basis(Vector3.BACK, PI / 2) if side else b
func _trail(d: float) -> void:
	for h in hist: h[2] -= d / 0.13
	while not hist.is_empty() and hist[0][2] <= 0.0: hist.pop_front()
	var f: float = hero.act_t / hero.LEN[hero.act_name] if hero.busy() else 0.0
	if hero.armed and hero.act_name.begins_with("hit") and f > 0.2 and f < 0.72: var b: Array = hero.blade(); hist.append([b[0], b[1], 1.0])
	var m: ImmediateMesh = trail.mesh; m.clear_surfaces()
	if hist.size() < 3: return
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := hist.size() - 1
	for i in n * 4 + 1:   # гөлгөр муруй
		var x := i / 4.0; var j := mini(int(x), n - 1); var w := x - j; var a: Array = hist[maxi(j - 1, 0)]; var b: Array = hist[j]; var c: Array = hist[j + 1]; var e: Array = hist[mini(j + 2, n)]
		for z in 2: m.surface_set_color(Color(1, 1, 1, lerpf(b[2], c[2], w))); m.surface_set_uv(Vector2(x / n, z)); m.surface_add_vertex((b[z] as Vector3).cubic_interpolate(c[z], a[z], e[z], w))
	m.surface_end()

# ---- товч
func _draw_ui() -> void:
	var k := u(); var c := joy_at if joy_id >= 0 else Vector2(122 * k, size.y - 96 * k)
	ui.draw_circle(c, 58 * k, Color(0.07, 0.10, 0.12, 0.34)); ui.draw_arc(c, 58 * k, 0, TAU, 56, Color(YELLOW, 0.75), 2.5 * k, true); var n := c + joy * 50 * k
	ui.draw_circle(n, 25 * k, Color(YELLOW, 0.95)); ui.draw_arc(n, 25 * k, 0, TAU, 40, Color(0.35, 0.20, 0.08), 2.5 * k, true)
	for b in buttons():
		var p: Vector2 = buttons()[b][0]; var r: float = buttons()[b][1]; var on: bool = press.values().has(b)
		ui.draw_circle(p, r, Color(0.76, 0.20, 0.13, 0.95) if b == "hit" else Color(0.15, 0.30, 0.66, 0.95)); if on: ui.draw_circle(p, r, Color(1, 1, 1, 0.25))
		ui.draw_arc(p, r, 0, TAU, 56, YELLOW, 3 * k, true); _text("Цохих" if b == "hit" else "Бултах", p, 19 if b == "hit" else 15)
	for n2 in KNOB:
		var w: Array = KNOB[n2]; var b := bar(n2); var x: float = b.position.x + b.size.x * (knob[n2] - w[1]) / (w[2] - w[1]); var m := b.position.y + b.size.y / 2
		ui.draw_line(Vector2(b.position.x, m), Vector2(b.end.x, m), Color(0.07, 0.10, 0.12, 0.55), 8 * k); ui.draw_line(Vector2(b.position.x, m), Vector2(x, m), YELLOW, 5 * k); ui.draw_circle(Vector2(x, m), 11 * k, Color(1, 0.97, 0.9)); ui.draw_arc(Vector2(x, m), 11 * k, 0, TAU, 32, Color(0.35, 0.20, 0.08), 2.5 * k, true)
		_text("%s  %s" % [w[0], w[4] % knob[n2]], Vector2(b.get_center().x, 14 * k), 14)
	_text("%d FPS" % roundi(fps), Vector2(size.x * 0.5, size.y - 16 * k), 13)
func _text(s: String, p: Vector2, z: float) -> void:
	var f := int(z * u()); var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x; var q := p + Vector2(-w / 2, f * 0.35); ui.draw_string_outline(font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, int(4 * u()), Color(0.12, 0.07, 0.06)); ui.draw_string(font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, Color(1, 0.97, 0.9))
