# Цүнхний цонхны төрх: эзний AI-аар хийсэн хоёр хуудас (гэр, хүрээ), дүрс, гэрэлтэлт, бичиг. Зургийг tools/build_tsonh.py бэлдэнэ, tools/web.sh env/tsonh0..2.bin болгож хуулна (repo-д байхгүй).
# Бүх байрлал зургийн цэгээр (1671 x 941), хуудас бүрийг өөрийнх нь зургаас хэмжсэн. Зураг байхгүй, ачаалагдаагүй бол энгийн хүрээ зурна (_frames). B = bag.gd
extends Node3D
const Tex := preload("res://tex.gd")
const PIC := Vector2(1671, 941)
const HX := 453.0                      # Жангарын зогсох газар: сарны туяан доор, ширдэг дээр
const FEET := 872.0
const TALL := [622.0, 690.0]           # Жангарын өндөр хуудас бүрд
# байрлал: хүрээний дотор тал
const SLOT := [Rect2(90, 125, 189, 190), Rect2(90, 354, 189, 197), Rect2(90, 591, 189, 201), Rect2(627, 125, 188, 190), Rect2(628, 354, 188, 197), Rect2(628, 590, 188, 202)]
const COL := [904, 1082, 1262, 1440]; const ROW := [[404, 138], [556, 116], [685, 116]]
const RING := [Vector2(965, 480), Vector2(1110, 480), Vector2(1254, 480), Vector2(1399, 480), Vector2(1543, 480)]; const RR := 61.0
const PLATE := [Rect2(903, 656, 214, 129), Rect2(1147, 656, 213, 129), Rect2(1390, 656, 214, 129)]
const STAT := [990.0, 1172.0, 1350.0, 1526.0]
const TAB := [[Vector2(1066, 78), Vector2(1397, 84)], [Vector2(1066, 82), Vector2(1397, 74)]]
const GOLD := Color(1.0, .84, .45); const CREAM := Color(1.0, .95, .86); const GREEN := Color(.62, .93, .32); const DIM := Color(.80, .74, .66)
const ART := ["hp", "atk", "def", "spd", "on", "off", "", "", "deel", "tulhuur", "zoos", "borts", "bugui2"]   # build_tsonh.py CUT
# ард талын зураг: дэлгэцийн захад зургийг толин тусгалаар үргэлжлүүлж харанхуйлна, өндөр дэлгэцэнд (iPad) дээр доор нь хар мод; галын гэрэл, сарны туяан дахь тоос хөдөлнө
const BACK := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled; uniform sampler2D tex: filter_linear, repeat_disable; uniform sampler2D side: filter_linear, repeat_disable; uniform float have = 0.; uniform float pg = 0.; uniform vec4 box = vec4(0., 0., 1., 1.);
float h1(vec2 p){ return fract(sin(dot(p, vec2(12.71, 31.17))) * 437.585); }
void fragment(){ vec2 q = (UV - box.xy) / box.zw; vec2 o = max(max(-q, q - 1.), 0.); vec2 m = clamp(mix(mix(q, -q, step(q, vec2(0.))), 2. - q, step(vec2(1.), q)), .001, .999); vec2 p = m * vec2(1671., 941.);
	vec3 c = have > .5 ? textureLod(tex, m, 0.).rgb : mix(vec3(.17, .09, .07), vec3(.06, .04, .06), m.y);
	float f = sin(TIME * 7.1) * .45 + sin(TIME * 11.7 + 1.3) * .35 + sin(TIME * 17.3) * .2; c *= 1. + (.07 + .05 * f) * exp(-dot((p - vec2(40., 690.)) / vec2(330., 300.), (p - vec2(40., 690.)) / vec2(330., 300.)));
	float beam = smoothstep(250., 40., abs(p.x - 453.)) * smoothstep(110., 260., p.y) * smoothstep(860., 560., p.y); for (int i = 0; i < 2; i++){ float k = 26. + 13. * float(i); vec2 g = p / k + vec2(sin(TIME * .21 + float(i)) * .5, -TIME * (.10 + .05 * float(i))); vec2 e = floor(g); vec2 r = vec2(h1(e), h1(e + 7.3)); float s = step(.86, h1(e + 3.1)) * smoothstep(.075, .0, length(fract(g) - .2 - r * .6)); c += vec3(.55, .72, 1.) * s * beam * (.35 + .35 * sin(TIME * 1.7 + r.x * 6.3)); }
	float d = o.x * 1671.; if (have > .5 && d > 0.){ vec2 u = vec2(640. + 64. * (pg * 2. + step(1., q.x)) + .5 + 63. * min(d / 380., 1.), 129.5 + 125. * m.y) / vec2(1024., 256.); c = mix(c, textureLod(side, u, 0.).rgb, smoothstep(0., 16., d)); }
	c *= mix(1., .82 * exp(-o.x * 3.2) * (1. - .65 * exp(-max(d - 17., 0.) / 16.)), step(17., d)) ;
	if (d > 0. && d < 17.){ float a = d / 17.; c = vec3(.34, .165, .085) * (.45 + 1.1 * sin(a * 3.14)) * (.85 + .25 * h1(floor(vec2(p.y / 3., a * 5.)))); c = mix(c, vec3(.93, .62, .20) * (.6 + .4 * sin(p.y * .02 + 1.)), smoothstep(.13, .0, abs(a - .5)) * .85); }
	if (o.y > 0.) c = vec3(.13, .068, .042) * mix(.35, 1., min(o.y * 60., 1.)) * exp(-o.y * 5.); ALBEDO = max(c, 0.); }"
const FLOOR := "shader_type spatial; render_mode unshaded, depth_draw_never, blend_mix, cull_disabled; void fragment(){ vec2 p = UV * 2. - 1.; float a = smoothstep(1., .15, length(p)); ALBEDO = vec3(.010, .006, .016); ALPHA = a * .80; }"
var B: Node3D
var back := MeshInstance3D.new(); var foot := MeshInstance3D.new(); var bm: ShaderMaterial
var art: ImageTexture; var page: Array = [null, null]
static var fat: FontVariation
var line := StyleBoxFlat.new()

func _ready() -> void:   # материалаа энд үүсгэнэ: beldel.gd ачаалах зуур бэлдэнэ
	bm = B.D._mat(BACK); var q := QuadMesh.new(); q.size = Vector2.ONE; back.mesh = q; back.material_override = bm; back.extra_cull_margin = 99.0; back.visible = false; add_child(back)
	var s := QuadMesh.new(); s.size = Vector2(.74, .085); foot.mesh = s; foot.material_override = B.D._mat(FLOOR); foot.visible = false; add_child(foot); art = _load(0)
	for m in B.doll.part: var a: ShaderMaterial = B.doll.part[m].material_override; a.set_shader_parameter("sun", Vector3(-.34, .74, .58)); a.set_shader_parameter("shade", Color(.50, .47, .74)); a.set_shader_parameter("warm", Color(.93, .72, .66)); a.set_shader_parameter("glow_", .13)   # гэрийн гэрэл: дээрээс сар, зүүн талаас гал
static func _load(i: int) -> ImageTexture:   # iPhone: mipmap-гүй, RGBA
	var f := FileAccess.open("res://env/tsonh%d.bin" % i, FileAccess.READ); if f == null: return null
	var im := Image.new(); if im.load_webp_from_buffer(f.get_buffer(f.get_length())) != OK: return null
	im.convert(Image.FORMAT_RGBA8); return ImageTexture.create_from_image(im)
func _notification(w: int) -> void:   # програм руу эргэж ороход дахин илгээнэ (tex.gd again)
	if w != NOTIFICATION_APPLICATION_FOCUS_IN or not is_inside_tree(): return
	if art: art = _load(0)
	for i in 2: if page[i]: page[i] = _load(i + 1)
	if B.open: turn(B.page)
func show_(on: bool) -> void: back.visible = on; foot.visible = on
func turn(i: int) -> void:   # хуудсыг анх нээхэд нь л ачаална
	if page[i] == null: page[i] = _load(i + 1)
	bm.set_shader_parameter("tex", page[i]); bm.set_shader_parameter("have", 1.0 if page[i] and art else 0.0); bm.set_shader_parameter("side", art); bm.set_shader_parameter("pg", float(i))
func ready_() -> bool: return page[B.page] != null

# ---- камер: зураг дэлгэцийн голд, Жангар ширдэг дээр
func un() -> float: return minf(B.D.size.y / PIC.y, B.D.size.x / PIC.x)
func px(p: Vector2) -> Vector2: return B.D.size / 2 + (p - PIC / 2) * un()
func stand(at: Vector3, lens: float, d: float) -> void:
	var S: Vector2 = B.D.size; var V: float = .993 * S.y / (TALL[B.page] * un()); var t := tan(deg_to_rad(lens) / 2); var far := V / 2 / t; var f := px(Vector2(HX, FEET)); var side := (S.x / 2 - f.x) / S.y * V; var y := (f.y / S.y - .5) * V
	var cam: Camera3D = B.D.cam; cam.position = at + Vector3(side, y, far); cam.basis = Basis(Vector3.BACK, PI / 2) if B.D.side else Basis.IDENTITY
	B.doll.rotation.y = atan2(side, far) * .8; B.doll.step(d); foot.position = at + Vector3(0, .012, -.35)
	var Z := far + 2.0; var h := 2 * Z * t; back.position = at + Vector3(side, y, -2.0); back.scale = Vector3(h * S.x / S.y, h, 1); var o := px(Vector2.ZERO) / S; var w := PIC * un() / S; bm.set_shader_parameter("box", Vector4(o.x, o.y, w.x, w.y))

# ---- бичиг: нарийн, тод үсэг. z = 390 өндөртэй дэлгэцийн цэг
static func font() -> Font:
	if fat == null: fat = FontVariation.new(); fat.base_font = ThemeDB.fallback_font; fat.variation_embolden = .55; fat.variation_transform = Transform2D(Vector2(.88, 0), Vector2(0, 1), Vector2.ZERO)
	return fat
func t(s: String, p: Vector2, z: float, c := CREAM, wide := 9999.0, al := 0.0) -> float:   # al: 0 голд, -1 зүүнээс, 1 баруунаас. wide: багтахгүй бол жижгэрнэ
	var ui: Control = B.D.ui; var g := z * un() * PIC.y / 390.0; var F := font(); var w := F.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(g)).x; if w > wide * un(): g *= wide * un() / w; w = F.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(g)).x
	var q := px(p) + Vector2(-w / 2 * (1.0 + al), g * .35); ui.draw_string_outline(F, q + Vector2(0, g * .05), s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(g), maxi(2, int(g * .30)), Color(.05, .025, .03, .92 * c.a)); ui.draw_string(F, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(g), c); return w / un()

# ---- зурах
func area(r: Rect2) -> Rect2: return Rect2(px(r.position), r.size * un())
func has(n: String) -> bool: return art != null and n in ART
func pic(n: String, c: Vector2, z: float, l := 1, k := Color.WHITE) -> void:   # эд зүйлийн зураг
	var P: Array = [art, Rect2(ART.find(n) % 8 * 128 + 1, ART.find(n) / 8 * 128 + 1, 126, 126)] if has(n) else Tex.pic(n, l); B.D.ui.draw_texture_rect_region(P[0], area(Rect2(c - Vector2(z, z) / 2, Vector2(z, z))), P[1], k)
func icon(n: String, c: Vector2, z: float, k := Color.WHITE) -> void:   # үзүүлэлтийн дүрс
	if has(n): pic(n, c, z, 1, k)
	elif n != "spd": B.D.chad.glyph(B.D.ui, n, px(c), z * .42 * un(), k.a)
	else: B.D.ui.draw_polyline(PackedVector2Array([px(c + Vector2(-z * .3, z * .25)), px(c + Vector2(z * .3, -z * .25))]), Color(GOLD, k.a), z * .14 * un(), true)
func box(r: Rect2, edge: Color, w: float, fill := Color.TRANSPARENT, glow := 0.0, round_ := 20.0) -> void:
	line.draw_center = fill.a > 0; line.bg_color = fill; line.border_color = edge; line.set_border_width_all(maxi(1, roundi(w * un()))); line.set_corner_radius_all(roundi(round_ * un())); line.shadow_color = Color(1.0, .74, .22, .55 * glow) if glow > 0 else Color.TRANSPARENT; line.shadow_size = roundi(26 * un()) if glow > 0 else 0; line.anti_aliasing = true; B.D.ui.draw_style_box(line, area(r))
func lit(r: Rect2, a := 1.0) -> void:   # сонгосон нүд алтаар гэрэлтэнэ
	box(r.grow(3), Color(1, .80, .28, .0), 0, Color(1, .72, .20, .05 + .06 * a), 0, 16); box(r.grow(9), Color(1, .86, .42), 6, Color.TRANSPARENT, a, 22); box(r.grow(5), Color(1, .97, .78, .9), 2, Color.TRANSPARENT, 0, 19)
func dots(r: Rect2, l: int) -> void:   # түвшин: 3 цэг
	if l > 0: for i in 3:
		var c := r.position + Vector2(21, 21 + i * 25)
		if has("on"): pic("on" if i < l else "off", c, 27)
		else: B.D.ui.draw_circle(px(c), 10 * un(), Color(.05, .05, .07)); B.D.ui.draw_circle(px(c), 8 * un(), GOLD if i < l else Color(.24, .25, .30))
func tag(c: Vector2) -> void: box(Rect2(c - Vector2(37, 16), Vector2(74, 32)), GOLD, 2.5, Color(.74, .13, .10), 0, 10); t("Шинэ", c, 10.5, Color(1, .98, .90), 66)   # «Шинэ» тэмдэг
func arrow(c: Vector2) -> void:   # илүү сайн хувцас
	var ui: Control = B.D.ui; ui.draw_circle(px(c), 19 * un(), Color(.03, .10, .03)); ui.draw_circle(px(c), 16.5 * un(), Color(.16, .56, .16)); ui.draw_arc(px(c), 17 * un(), 0, TAU, 32, Color(.70, .98, .48), 2.6 * un(), true)
	var P := PackedVector2Array(); for v in [Vector2(0, -11), Vector2(10, 1), Vector2(4, 1), Vector2(4, 10), Vector2(-4, 10), Vector2(-4, 1), Vector2(-10, 1)]: P.append(px(c + v))
	ui.draw_colored_polygon(P, Color(.95, 1, .88))
func frames() -> void:   # зураггүй үеийн энгийн хүрээ
	var dark := Color(.10, .09, .11, .94); var edge := Color(.72, .50, .20); var P: int = B.page
	box(Rect2(850, 8, 806, 910), Color(.35, .20, .12), 6, Color(.15, .09, .07), 0, 26); box(Rect2(896, 150, 720, 146), edge, 4, Color(.05, .09, .20)); box(Rect2(1132, 318, 230, 66), edge, 4, Color(.08, .17, .40)); box(Rect2(905, 824, 694, 60), Color(.42, .25, .14), 3, Color(.20, .11, .08))
	for i in 2: box(B.TABS[i], edge if i == P else Color(.42, .25, .14), 4, Color(.08, .17, .40) if i == P else Color(.24, .13, .09))
	if P == 0:
		for r in SLOT: box(r.grow(6), edge, 5, dark)
		for i in 12: box(B.cell_at(i).grow(3), Color(.45, .26, .14), 3, dark)
	else:
		for c in RING: B.D.ui.draw_circle(px(c), (RR + 6) * un(), edge); B.D.ui.draw_circle(px(c), RR * un(), dark)
		for r in PLATE: box(r.grow(4), edge, 4, dark)
		box(Rect2(1000, 580, 508, 48), Color(.42, .25, .14), 3, Color(.20, .11, .08))
	var c := px(B.CLOSE.get_center()); var ui: Control = B.D.ui; ui.draw_circle(c, 44 * un(), edge); ui.draw_circle(c, 37 * un(), Color(.62, .13, .10)); for s in [-1, 1]: ui.draw_line(c + Vector2(-16, -16 * s) * un(), c + Vector2(16, 16 * s) * un(), CREAM, 9 * un(), true)
