extends APage
# Choosing a chapter (hf/ay/ch.html): the chief stands before his land, his banner beside him, the next chapter's banner waits on a pole.
var bg := TextureRect.new(); var shade: Control; var fx: Control; var fl := Control.new(); var f1 := TextureRect.new(); var f2 := TextureRect.new(); var pole: Control; var ew := Control.new(); var en := TextureRect.new(); var sd: Control; var ui: Control; var moon := TextureRect.new(); var go: Control; var cover: Control
var cur := -1; var want := -1; var dx := 0.0; var pt := []; var ph := 0.0; var out := false; var L := 0.0; var part_t := 0.0; var ex := Rect2(); var cov := 1.0; var msgt := 0.0
const KIND := {1: "l", 6: "e", 9: "s", 12: "l", 14: "p", 18: "s", 20: "l", 24: "p", 29: "e"}; const N := {s = 70, l = 18, p = 26, e = 34, d = 26}
const CLOTH := "shader_type canvas_item; uniform float amp = 13.0; uniform float ph = 0.0; uniform vec2 size = vec2(431.0, 608.0); uniform float pad = 20.0; varying vec4 m; void vertex() { m = COLOR; } void fragment() { float k = UV.y; float t = TIME + ph; float o = k * k * amp * (sin(t * 1.7 - k * 3.2) + 0.4 * sin(t * 2.9 - k * 5.0)); float x = (UV.x * (size.x + 2.0 * pad) - pad - o) / size.x; vec4 c = texture(TEXTURE, vec2(x, UV.y)); COLOR = c * m; if (x < 0.0 || x > 1.0) COLOR.a = 0.0; }"
const PENN := "shader_type canvas_item; uniform vec4 rg; varying vec4 m; void vertex() { m = COLOR; } void fragment() { float x = UV.x * 260.0; float y = UV.y * 320.0 - 15.0; float k = max(0.0, (150.0 - x) / 150.0); float o = k * 11.0 * sin(TIME * 2.6 + k * 4.0); float v = (y - o) / 290.0; COLOR = texture(TEXTURE, rg.xy + vec2(x / 260.0, v) * rg.zw) * m; if (v < 0.0 || v > 1.0) COLOR.a = 0.0; }"
# a chapter that is not open yet: a black figure with a golden edge, and beyond the next one nothing is shown
const GLOW := "shader_type canvas_item; uniform vec2 px = vec2(0.02, 0.02); void fragment() { float a = 0.0; for (int i = 0; i < 12; i++) { float w = float(i) * 0.5236; a += texture(TEXTURE, UV + vec2(cos(w), sin(w)) * px).a; a += texture(TEXTURE, UV + vec2(cos(w), sin(w)) * px * 0.5).a; } COLOR = vec4(1.0, 0.843, 0.478, a / 24.0 * 0.75); }"
var gw := TextureRect.new(); var MX := 29
func dark(i: int) -> bool: return i < 30 and not CP.opened(i)
func mat(code: String) -> ShaderMaterial: var s := Shader.new(); s.code = code; var m := ShaderMaterial.new(); m.shader = s; return m
func _init() -> void:
	super(); clip_contents = false
	for r in [bg, f1, f2, en, moon, gw]: r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_SCALE; r.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(bg); shade = layer(_shade); fx = layer(_fx); add_child(fl); pole = layer(_pole, fl); fl.add_child(f2); fl.add_child(f1); add_child(ew); sd = layer(_sd, ew); ew.add_child(gw); ew.add_child(en); gw.material = mat(GLOW); add_child(moon); ui = layer(_ui); go = layer(_go); go.clip_contents = true; cover = layer(_cover)
	f1.material = mat(CLOTH); f2.material = mat(CLOTH); moon.material = mat(PENN); f2.material.set_shader_parameter("amp", 7.0); f2.material.set_shader_parameter("ph", 1.3)
func start() -> void:
	MX = 0
	for i in 30: if CP.opened(i): MX = mini(29, i + 1)
	moon.texture = AY.t("ch"); var g := AY.rg("moon"); var z := moon.texture.get_size(); moon.material.set_shader_parameter("rg", Vector4(g.position.x / z.x, g.position.y / z.y, g.size.x / z.x, g.size.y / z.y)); show_(mini(CP.at, MX))
func lay() -> void:
	dx = (W - 1671) / 2; L = dx * 0.45; for c in [shade, fx, ui, sd, pole, cover]: c.size = Vector2(W, H)
	ew.position = Vector2(20 + L, 0); moon.position = Vector2(1088 + dx * 1.7 + 108, 2 - 15); moon.size = Vector2(260, 320); fl.position = Vector2(440 + dx, 0); go.position = Vector2(1088 + dx * 1.7 + 10, 748); go.size = Vector2(528, 126)
	_seed(); if cur >= 0: _put()
	for c in [shade, ui, go, cover]: c.queue_redraw()
func show_(i: int) -> void:
	if i < 0 or i > MX or want >= 0: return
	want = i; out = true; ph = 0.0 if cur >= 0 else 0.22
func _ready_for(i: int) -> bool:
	var o := true; var L := ["b%d" % (i + 1), "e%d" % (i + 1), "f%d" % (i + 1)]; if i < MX: L.append("f%d" % (i + 2))
	for k in L: if AY.file(k) == null: o = false
	return o
func _put() -> void:
	var b := AY.file("b%d" % (cur + 1)); var e := AY.file("e%d" % (cur + 1)); if b == null or e == null: return
	bg.texture = b; var z := Vector2(host.full * 1.04, H * 1.04); var s := maxf(z.x / b.get_width(), z.y / b.get_height()); bg.size = b.get_size() * s; bg.position = Vector2(-host.ox - host.full * 0.02, -H * 0.02) + (z - bg.size) / 2; bg.pivot_offset = bg.size / 2
	var eh := 745.0; var w := eh * e.get_width() / e.get_height(); if w > 450: w = 450; eh = w * e.get_height() / e.get_width()
	ex = Rect2((450 - w) / 2, 893 - eh, w, eh); en.texture = e; en.position = ex.position; en.size = ex.size; en.pivot_offset = Vector2(w / 2, eh); sd.queue_redraw(); shade.queue_redraw()
	var lk := dark(cur); en.self_modulate = Color.BLACK if lk else Color.WHITE; gw.visible = lk; gw.texture = e; gw.position = ex.position; gw.size = ex.size; gw.material.set_shader_parameter("px", Vector2(10 / w, 10 / eh)); f1.self_modulate = Color(0.06, 0.05, 0.08) if lk else Color.WHITE; f2.self_modulate = Color(0.06, 0.05, 0.08) if dark(cur + 1) else Color.WHITE
	var a := AY.file("f%d" % (cur + 1)); f1.texture = a; f1.position = Vector2(37 - 20, 142); f1.size = Vector2(431 + 40, 431.0 * a.get_height() / a.get_width()); f1.material.set_shader_parameter("size", Vector2(431, f1.size.y))
	var n := AY.file("f%d" % (cur + 2)) if cur < MX else null; f2.visible = n != null; pole.visible = n != null and cur < 10; pole.queue_redraw()
	if n: f2.texture = n; f2.position = Vector2(404 - 20, 232); f2.size = Vector2(196 + 40, 196.0 * n.get_height() / n.get_width()); f2.material.set_shader_parameter("size", Vector2(196, f2.size.y))
func tick(dt: float) -> void:
	t += dt
	if want >= 0:  # the old one leaves, the new one comes
		ph = minf(0.22, ph + dt)
		if ph >= 0.22:
			if _ready_for(want):
				cur = want; CP.at = cur; want = -1; out = false; ph = 0.0; var K := []; for q in range(cur - 1, cur + 3): for k in "befs": K.append(k + str(q + 1))
				AY.keep(K); _put(); _seed(); ui.queue_redraw(); go.queue_redraw(); host.music(cur)
			else: msgt += dt; if msgt > 8: msgt = 0; host.say("Интернэт удаан байна")
	elif ph < 0.22: ph = minf(0.22, ph + dt)
	var a := (1 - ph / 0.22) if out else ph / 0.22; ew.modulate.a = a; fl.modulate.a = a; ew.position.x = 20 + L - 60 * (1 - io(a))
	if cur >= 0 and cov > 0: cov = maxf(0, cov - dt / 0.4); cover.modulate.a = cov; cover.visible = cov > 0
	var p := fposmod(t / 26, 2); p = io(p if p < 1 else 2 - p); var s := lerpf(1.02, 1.06, p); bg.scale = Vector2(s, s); bg.position.x = -host.ox - host.full * 0.02 + (host.full * 1.04 - bg.size.x) / 2 + lerpf(-0.008, 0.008, p) * host.full
	var q := fposmod(t / 4.2, 1); q = io(q * 2 if q < 0.5 else 2 - q * 2); en.scale = Vector2(1 + 0.006 * q, 1 + 0.014 * q)
	part_t += dt; if part_t > 0.03: _move(part_t * 30); part_t = 0; fx.queue_redraw()
	go.queue_redraw()
func _seed() -> void:
	var k: String = KIND.get(cur, "d"); pt = []; for i in N[k]: pt.append([randf() * W, randf() * 941, 0.4 + randf(), randf() * 6.3, 0.5 + randf()])
func _move(f: float) -> void:
	var k: String = KIND.get(cur, "d")
	for p in pt:
		match k:
			"s": p[1] += p[2] * 2.2 * f; p[0] += sin(t + p[3]) * 0.8 * f
			"l", "p": p[1] += p[2] * 1.5 * f; p[0] += (1.6 * p[2] + sin(t * 1.5 + p[3])) * f
			"e": p[1] -= p[2] * 1.8 * f; p[0] += sin(t * 2 + p[3]) * 1.2 * f
			_: p[1] -= p[2] * 0.35 * f; p[0] += p[2] * 0.9 * f
		if p[1] > 950: p[1] = -10.0
		if p[1] < -12: p[1] = 950.0
		if p[0] > W + 12: p[0] = -10.0
func _fx(c: Control) -> void:
	var k: String = KIND.get(cur, "d"); var g := AY.rg("disc"); var T := AY.t("li"); var col := Color({s = "ffffffdd", l = "e8962e", p = "ffb7cf", e = "ffa53c", d = "ffe9a8"}[k])
	for p in pt:
		var a: float = 0.25 + 0.55 * absf(sin(t * 1.2 + p[3])) if k in ["d", "e"] else 0.9; var r: float = (4.0 if k == "s" else 2.8) * p[4]; var q := Color(col, col.a * a)
		if k in ["l", "p"]: c.draw_set_transform(Vector2(p[0], p[1]), t * p[2] + p[3]); c.draw_texture_rect_region(T, Rect2(-8 * p[4], -4 * p[4], 16 * p[4], 8 * p[4]), g, q)
		else: c.draw_texture_rect_region(T, Rect2(p[0] - r, p[1] - r, r * 2, r * 2), g, q)
	c.draw_set_transform(Vector2.ZERO)
func _shade(c: Control) -> void:
	var x0: float = -host.ox; var x1: float = x0 + host.full
	if cur >= 0 and dark(cur): c.draw_rect(Rect2(x0, 0, host.full, H), Color("07060cc8"))
	for q in [[0.0, 0.24, 0.4, 0.0], [0.72, 1.0, 0.0, 0.467]]: c.draw_polygon(PackedVector2Array([Vector2(x0, q[0] * H), Vector2(x1, q[0] * H), Vector2(x1, q[1] * H), Vector2(x0, q[1] * H)]), PackedColorArray([Color(0, 0, 0, q[2]), Color(0, 0, 0, q[2]), Color(0, 0, 0, q[3]), Color(0, 0, 0, q[3])]))
func _pole(c: Control) -> void: AY.im(c, "pole", Rect2(432, 238, 140, 526))
func _sd(c: Control) -> void: if cur >= 0: AY.im(c, "soft", Rect2(ex.position.x - 10, 868, ex.size.x + 20, 46), Color(0, 0, 0, 0.73))
func _cover(c: Control) -> void: c.draw_rect(Rect2(-host.ox, 0, host.full, H), Color("0c0a10")); AY.tx(c, "Ачаалж байна…", W / 2, H / 2, 32, AY.CRM, 0)
func _ui(c: Control) -> void:
	B.clear(); if cur < 0: return
	var C: Dictionary = CP.D.C[cur]; var lk := not CP.opened(cur); var d := CP.cleared(cur); var n := CP.ns(cur); var X := 1088 + dx * 1.7
	AY.im(c, "rib", Rect2(395 + dx, 772, 552, 82)); var who: String = "???" if lk else C.who; AY.tx(c, who, 470 + dx + 201, 808, 33 if who.length() > 16 else 41, AY.CRM, 0)
	if lk: AY.im(c, "n2", Rect2(617 + dx, 325, 150, 150))
	AY.im(c, "title", Rect2(24 + L * 0.3, 18, 754, 128)); AY.tx(c, "Түүхэн аян", 24 + L * 0.3 + 190 + 225, 18 + 22 + 44, 56, AY.GLD, 0, true); btn("x", Rect2(28 + L * 0.3, 24, 110, 112), host.leave)
	for q in [["b_ba", 804, "Баатар", host.heroes], ["b_ra", 934, "Рейтинг", host.rank], ["b_mu", 1064, "Хөгжим" if host.mus else "Унтраасан", host.mustog]]:
		var r := Rect2(q[1] + dx, 10, 120, 127); var m := btn(q[0], r, q[3]); AY.im(c, q[0], r, Color(0.62, 0.62, 0.62) if q[0] == "b_mu" and not host.mus else m); AY.tx(c, q[2], r.get_center().x, r.end.y - 13 - 11.5, 23, AY.CRM, 0)
	for q in [["l", 500, cur > 0, -1.0], ["r", 734, cur < MX, 1.0]]:
		var r := Rect2(q[1] + dx + 5, 852 - 4, 100, 92); var al := 1.0 if q[2] else 0.3; if q[2]: btn(q[0], Rect2(q[1] + dx, 852, 110, 84), show_.bind(cur + int(q[3])))
		if down == q[0]: r = r.grow_individual(7, 7, 7, 7)
		c.draw_set_transform(r.get_center(), 0, Vector2(q[3], 1)); var z := Rect2(-r.size / 2, r.size); AY.sh(c, "arw", z, Vector2(0, 4), Color(0, 0, 0, 0.7 * al)); AY.im(c, "arw", z, Color(1, 1, 1, al)); c.draw_set_transform(Vector2.ZERO)
	AY.tx(c, "%d/30" % (cur + 1), 610 + dx + 62, 894, 32, AY.CRM, 0); if cur < MX: btn("nx", Rect2(850 + dx, 240, 190, 520), show_.bind(cur + 1))
	# the plates on the right
	AY.im(c, "green", Rect2(X, 278, 572, 114)); AY.im(c, "small", Rect2(X + 94, 390, 382, 58)); AY.im(c, "info", Rect2(X + 34, 446, 500, 270)); AY.tx(c, "%d-р бүлэг" % (cur + 1), X + 94 + 190, 334, 54, AY.GLD, 0, true)
	var q: String = "???" if lk else "%s · %s" % [C.n, C.r]; AY.tx(c, q, X + 104 + 181, 419, minf(30, 660.0 / q.length()), AY.CRM, 0)
	var px := X + 62; var z := minf(52, floorf(436.0 / n)); var m := 6 if n < 8 else 0; var x := px + 222 - n * (z + 2 * m) / 2
	for k in n: var bo := k == n - 1; var on := k == d and not lk; AY.im(c, "n0" if k < d else "n3" if bo else "n1" if on else "n2", Rect2(x + m, 446 + 82 - z / 2, z, z), Color(0.72, 0.68, 0.7) if bo and k >= d and not on else Color.WHITE); x += z + 2 * m
	AY.tx(c, "Дайсны хүч", px + 18, 446 + 144, 32); AY.tx(c, "???" if lk else fm(CP.need(cur, n - 1)), px + 426, 446 + 144, 32, Color("ffd24a"), 1, false, AY.A9); AY.tx(c, "Тэнхээ", px + 18, 446 + 200, 32); AY.tx(c, "%d/%d" % [CP.energy(), CP.STM], px + 426, 446 + 200, 32, Color("ffd24a"), 1, false, AY.A9)
	btn("go", Rect2(X + 10, 748, 528, 126), _enter)
func _go(c: Control) -> void:
	if cur < 0: return
	var lk := not CP.opened(cur); AY.im(c, "btn", Rect2(0, 0, 528, 126), Color(0.45, 0.45, 0.45) if lk else Color(1.25, 1.25, 1.25) if down == "go" else Color.WHITE)
	if not lk:
		var p := fposmod(t / 4, 1); var x := lerpf(-120, 560, clampf((p - 0.55) / 0.3, 0, 1)); var k := 126 * tan(deg_to_rad(20)) / 2
		if x > -120 and x < 560: for i in 2: var a := x + 45 * i; var c0 := Color(1, 1, 1, 0.0 if i == 0 else 0.36); var c1 := Color(1, 1, 1, 0.36 if i == 0 else 0.0); c.draw_polygon(PackedVector2Array([Vector2(a + k, 14), Vector2(a + 45 + k, 14), Vector2(a + 45 - k, 112), Vector2(a - k, 112)]), PackedColorArray([c0, c1, c1, c0]))
	AY.tx(c, "Цоожтой" if lk else "Нэгдсэн · орох" if CP.cleared(cur) >= CP.ns(cur) else "Дарж орно", 264, 62, 50, AY.GLD, 0, true)
func _enter() -> void:
	if not CP.opened(cur): host.say("Өмнөх бүлгийг ялснаар нээгдэнэ"); return
	host.board(cur)
func pressed() -> void: ui.queue_redraw()
func swipe(d: float) -> void: show_(cur + (1 if d < 0 else -1))
