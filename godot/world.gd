extends Node2D
# The village. Every size and position is in the current game's world units (738 x 1751).
var V := {}
var css := Vector2(390, 844)
var wsc := 2.0
var SC := 3.0
var W := 130.0
var H := 282.0
var Z := 1.0
var Zmin := 0.17
var Zmax := 2.6
var cam := Vector2.ZERO
var WW := 738.0
var WH := 1751.0
var frozen := false
var season := -1
var ground: Node2D
var under: Node2D
var ysort: Node2D
var over: Node2D
var night: ColorRect
var warmr: ColorRect
var glow: Node2D
var top: Node2D
var rids: Array[RID] = []
var tint_mats := []
var keep := []
var tree_mat: ShaderMaterial
var tree_rids: Array[RID] = []
var ents := []
var rad: GradientTexture2D
var chat_t := 6.0
var B := {}
var was_out := true

const TINT := """shader_type canvas_item;
uniform int sk = 1; uniform float w = 0.5; uniform bool au = true; varying vec4 vc;
void vertex(){ vc = COLOR; }
void fragment(){ vec4 c = texture(TEXTURE, UV);
 if (sk == 2 && au) { if (c.g >= c.r*0.95 && c.g > c.b) c.rgb = min(vec3(1.0), vec3(c.r*0.55+c.g*0.55, c.g*0.84+c.r*0.04, c.b*0.55)); }
 else if (sk == 3) c.rgb = mix(c.rgb, vec3(0.9255,0.949,0.9882), w);
 else if (sk == 0 && au) c.rgb = min(vec3(1.0), vec3(c.r*1.02+0.0157, c.g*1.07+0.0235, c.b));
 COLOR = c * vc; }"""
const TREE := """shader_type canvas_item;
uniform vec3 sun = vec3(0.0); uniform float spring = 0.0; varying float sh; varying vec4 vc;
void vertex(){ sh = 0.0; if (COLOR.r < 0.1) { sh = 1.0; vec2 c = vec2(0.0,-1.0); vec2 u = (VERTEX - c) / vec2(6.4, 2.1333);
  if (sun.z > 0.0) { float L = sun.y; vec2 p = u * vec2(6.4*(0.9+0.55*L), 2.1333*(1.0+0.1*L)); float a = sun.x*0.12*L; VERTEX = c + vec2(sun.x*12.8*0.38*L, 0.0) + vec2(p.x*cos(a)-p.y*sin(a), p.x*sin(a)+p.y*cos(a)); COLOR.a = 0.30*sun.z; }
  else COLOR.a = 0.22; } vc = COLOR; }
void fragment(){ vec4 c = texture(TEXTURE, UV); if (sh < 0.5) c.rgb = mix(c.rgb, vec3(0.588,0.9216,0.3529), 0.22*spring); COLOR = c * vc; }"""

var order := 100
func mat(w: float, au := true) -> ShaderMaterial:
	var sh := Shader.new(); sh.code = TINT
	var m := ShaderMaterial.new(); m.shader = sh
	m.set_shader_parameter("w", w); m.set_shader_parameter("au", au)
	tint_mats.append(m); keep.append(m)
	return m

func item(par: Node2D, pos: Vector2, m: Material = null) -> RID:
	var r := RenderingServer.canvas_item_create(); order += 1
	RenderingServer.canvas_item_set_parent(r, par.get_canvas_item())
	RenderingServer.canvas_item_set_draw_index(r, order) # equal indexes are not kept in order
	RenderingServer.canvas_item_set_transform(r, Transform2D(0, pos))
	RenderingServer.canvas_item_set_default_texture_filter(r, RenderingServer.CANVAS_ITEM_TEXTURE_FILTER_LINEAR_WITH_MIPMAPS)
	if m: RenderingServer.canvas_item_set_material(r, m.get_rid())
	return r

func img(r: RID, tx: Texture2D, d: Rect2, s := Rect2(), a := 1.0) -> void:
	if s.size.x == 0: s = Rect2(Vector2.ZERO, tx.get_size())
	RenderingServer.canvas_item_add_texture_rect_region(r, d, tx.get_rid(), s, Color(1, 1, 1, a), false, false)

func layer(n: String, m: Material = null) -> Node2D:
	var x := Node2D.new(); x.name = n
	if m: x.material = m
	add_child(x)
	return x

func spr(k: String) -> Array: return V.spr[k]
func region(k: String) -> Rect2:
	var s: Array = V.spr[k]
	return Rect2(s[1], s[2], s[3], s[4])
func aspect(k: String) -> float:
	var s: Array = V.spr[k]
	return float(s[4]) / float(s[3])

func resize(c: Vector2, w: float) -> void:
	css = c; wsc = w
	SC = maxf(2.0, minf(floor(c.x / 120), floor(c.y / 200))) if c.x >= 900 else maxf(2.0, floor(c.x / 120))
	W = ceil(c.x / SC); H = ceil(c.y / SC)
	Zmin = maxf(W / WW, H / WH)
	var mid := cam
	set_zoom(Z, c * 0.5)
	if ground == null: return
	cam = mid; apply()

func set_zoom(z: float, at: Vector2) -> void:
	var w := cam + at / (SC * Z)
	Z = clampf(z, Zmin, Zmax)
	cam = w - at / (SC * Z)
	apply()

func set_cam(c: Vector2) -> void:
	cam = c
	apply()

func apply() -> void:
	cam.x = clampf(cam.x, 0, maxf(0, WW - W / Z)); cam.y = clampf(cam.y, 0, maxf(0, WH - H / Z))
	var P := SC * Z * wsc
	scale = Vector2(P, P); position = -cam * P

static func im32(x: int) -> int:
	x &= 0xffffffff
	return x - 0x100000000 if x >= 0x80000000 else x
static func ghash(i: int, j: int, s: int) -> float:
	var h := im32(im32(i * 374761393) + im32(j * 668265263) + im32(s * 1442695041))
	h = im32((h ^ ((h & 0xffffffff) >> 13)) * 1274126177)
	return float((h ^ ((h & 0xffffffff) >> 16)) & 0xffffffff) / 4294967296.0

func start() -> void:
	V = Assets.V
	WW = V.WW; WH = V.WH
	for b in V.b: B[b.k] = b
	resize(css, wsc)
	var g = B.ger.r
	cam = Vector2(g.x + 15 - W * 0.5, g.y + 12 - H * 0.5)
	if frozen: cam = Vector2(V.cam.x, V.cam.y); Z = V.Z
	rad = GradientTexture2D.new()
	rad.fill = GradientTexture2D.FILL_RADIAL; rad.fill_from = Vector2(0.5, 0.5); rad.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.5, 1.0]); gr.colors = PackedColorArray([Color(1, 0.667, 0.275, 0.5), Color(1, 0.51, 0.157, 0.18), Color(1, 0.471, 0.118, 0)])
	rad.gradient = gr
	build_ground()
	build_under()
	ysort = layer("ysort"); ysort.y_sort_enabled = true
	build_static()
	for e in V.ents:
		var n = load("res://ent.gd").new()
		n.setup(self, e)
		ysort.add_child(n)
		ents.append(n)
	over = layer("over"); over.draw.connect(draw_over)
	var mm := CanvasItemMaterial.new(); mm.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	for k in 2:
		var c := ColorRect.new(); c.material = mm; c.size = Vector2(WW, WH); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(c)
		if k == 0: warmr = c
		else: night = c
	var am := CanvasItemMaterial.new(); am.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow = layer("glow", am); glow.draw.connect(draw_glow)
	top = layer("top"); top.draw.connect(draw_top)
	was_out = out()
	apply()
	tick(0.0)

func build_ground() -> void:
	ground = layer("ground")
	var m := mat(0.62)
	var GT: float = V.GTW
	var r := item(ground, Vector2.ZERO, m); rids.append(r)
	RenderingServer.canvas_item_set_default_texture_repeat(r, RenderingServer.CANVAS_ITEM_TEXTURE_REPEAT_ENABLED)
	img(r, Assets.t("gt0"), Rect2(-1, -1, WW + 2, WH + 2), Rect2(-256.0 / GT, -256.0 / GT, (WW + 2) * 256.0 / GT, (WH + 2) * 256.0 / GT))
	var patch := Assets.t("patch")
	var CS := GT * 0.8; var PS := GT * 1.7
	for j in range(int(floor(-PS / CS)), int(ceil((WH + PS) / CS)) + 1):
		r = item(ground, Vector2.ZERO, m); rids.append(r)
		for i in range(int(floor(-PS / CS)), int(ceil((WW + PS) / CS)) + 1):
			if ghash(i, j, 1) > 0.72: continue
			var k := int(floor(ghash(i, j, 2) * 7))
			var px := (i + 0.5 + (ghash(i, j, 3) - 0.5) * 0.9) * CS
			var py := (j + 0.5 + (ghash(i, j, 4) - 0.5) * 0.9) * CS
			var sz := PS * (0.8 + 0.4 * ghash(i, j, 5))
			img(r, patch, Rect2(px - sz / 2, py - sz / 2, sz, sz), Rect2((k % 4) * 256, (k / 4) * 256, 256, 256))

func build_under() -> void:
	under = layer("under")
	# dark edges of the world
	var bm := mat(0.62)
	var r := item(under, Vector2.ZERO, bm); rids.append(r)
	var a := Color(0, 0, 0, 0.30); var z := Color(0, 0, 0, 0)
	var quad := func(p: Array, c: Array) -> void: RenderingServer.canvas_item_add_polygon(r, PackedVector2Array(p), PackedColorArray(c))
	quad.call([Vector2(0, 44), Vector2(22, 44), Vector2(22, WH), Vector2(0, WH)], [a, z, z, a])
	quad.call([Vector2(WW - 22, 44), Vector2(WW, 44), Vector2(WW, WH), Vector2(WW - 22, WH)], [z, a, a, z])
	quad.call([Vector2(0, WH - 26), Vector2(WW, WH - 26), Vector2(WW, WH), Vector2(0, WH)], [z, z, a, a])
	# mountains on the top edge
	r = item(under, Vector2.ZERO, mat(0.4)); rids.append(r)
	var tw := WW / 3.0; var th := tw * aspect("pano")
	for i in 3: RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(i * tw, 47 - th, -tw if i % 2 else tw, th), Assets.t("pano").get_rid(), region("pano"))
	# roads
	var sh := Shader.new()
	sh.code = TINT.replace("uniform int sk", "uniform sampler2D dirt : repeat_enable, filter_linear_mipmap; uniform vec2 org; uniform vec2 sz; uniform int sk").replace("vec4 c = texture(TEXTURE, UV);", "vec4 c = texture(dirt, (org + UV * sz) / 7.7); c.a = texture(TEXTURE, UV).a;")
	var m := ShaderMaterial.new(); m.shader = sh; tint_mats.append(m); keep.append(m)
	m.set_shader_parameter("dirt", Assets.t("gd0")); m.set_shader_parameter("w", 0.62)
	var q: Array = V.road
	m.set_shader_parameter("org", Vector2(q[0], q[1])); m.set_shader_parameter("sz", Vector2(q[2], q[3]))
	r = item(under, Vector2.ZERO, m); rids.append(r)
	img(r, Assets.t("road_mask"), Rect2(q[0], q[1], q[2], q[3]))

func build_static() -> void:
	var pm := mat(0.5)
	for p in V.props:
		var tx := Assets.t(p[0]); var w: float = p[3]; var h := w * aspect(p[0])
		var r := item(ysort, Vector2(p[1], p[2] + h), pm); rids.append(r)
		img(r, tx, Rect2(0, -h, w, h))
	for b in V.b:
		if b.k == "hashaa": continue
		var y: float = b.r.y + b.r.sh
		var r := item(ysort, Vector2(b.r.x, y)); rids.append(r)
		for d in b.d: img(r, Assets.t(d[0]), Rect2(d[6] - b.r.x, d[7] - y, d[8], d[9]), Rect2(d[2], d[3], d[4], d[5]), d[1])
	var sh := Shader.new(); sh.code = TREE
	tree_mat = ShaderMaterial.new(); tree_mat.shader = sh

# everything that has another picture in another season
func set_season(s: int) -> void:
	season = s
	for r in tree_rids: RenderingServer.free_rid(r)
	tree_rids.clear()
	for m in tint_mats: m.set_shader_parameter("sk", s)
	tree_mat.set_shader_parameter("spring", 1.0 if s == 0 else 0.0)
	var win := s == 3
	var pondm := mat(0.0); pondm.set_shader_parameter("sk", 2 if s == 2 else 1); tint_mats.erase(pondm)
	for i in V.ponds.size():
		var q: Dictionary = V.ponds[i]
		if q.has("_yl"): continue
		var k: String = ("pond_w" if win else "pond_s") + str(i % 3)
		var w: float = q.w * 1.2; var h := w * aspect(k)
		var r := item(under, Vector2.ZERO, pondm); tree_rids.append(r)
		img(r, Assets.t(k), Rect2(q.x + q.w / 2 - w / 2, q.y + q.h / 2 - h / 2, w, h))
	if V.has("lake"):
		var r := item(under, Vector2.ZERO); tree_rids.append(r)
		img(r, Assets.t("lake"), Rect2(V.lake[1], V.lake[2], V.lake[3], V.lake[4]))
	var pr := item(under, Vector2.ZERO); tree_rids.append(pr)
	img(pr, Assets.t("pn3"), Rect2(V.pen[0], V.pen[1], V.pen[2], V.pen[3]))
	for i in V.peaks.size():
		var p: Dictionary = V.peaks[i]
		var k: String = ("mt_w" if win else "mt_s") + str(i % 6)
		var w: float = 64.0 + ((i * 7) % 3) * 6; var h: float = w * aspect(k)
		var r := item(ysort, Vector2(p.x + p.w / 2, p.y + p.h), pondm); tree_rids.append(r)
		img(r, Assets.t(k), Rect2(-w / 2, 5 - h, w, h))
	var at := Assets.t("trees"); var D: Array = V.disc; var th: float = V.treeH
	for tr in V.trees:
		var hh := (im32(int(tr[0]) * 73856093) ^ im32(int(tr[1]) * 19349663)) & 0xffffffff
		var u := float(hh % 1000) / 1000.0
		var k := 3 if win else ((4 if u < 0.4 else 5 if u < 0.75 else 2) if s == 2 else ((0 if u < 0.5 else 1) if s == 0 else (1 if u < 0.55 else 0 if u < 0.9 else 2)))
		var c: Array = V.hg[k]
		var w: float = 16 * 1.7; var h: float = w * float(c[3]) / float(c[2])
		var r := item(ysort, Vector2(tr[0] + 8, tr[1] + th), tree_mat); tree_rids.append(r)
		RenderingServer.canvas_item_set_custom_rect(r, true, Rect2(-w / 2 - 8, -h, w + 16, h + 6))
		RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(-6.4, -3.1333, 12.8, 4.2667), at.get_rid(), Rect2(D[0], D[1], D[2], D[3]), Color(0, 0, 0, 0.3), false, false)
		img(r, at, Rect2(-w / 2, -h * 0.9, w, h), Rect2(c[0], c[1], c[2], c[3]))

func out() -> bool:
	var p := Clk.phase()
	return p != "sleep" and p != "evening"

func anchor(k: String) -> Vector2: return Vector2(V.gz[k].x, V.gz[k].y)
func pen_cell(k: String) -> Rect2:
	var i: int = maxi(0, ["honi", "yamaa", "uher", "aduu", "temee"].find(k)); var g: Array = V.pen
	var cw := 0.91 / 3.0; var ch := 0.35
	return Rect2(g[0] + (0.05 + (i % 3) * cw) * g[2], g[1] + (0.1 + (i / 3) * ch) * g[3], cw * g[2], ch * g[3])

func tick(dt: float) -> void:
	if ysort == null: return
	if Clk.si() != season: set_season(Clk.si())
	var su := Clk.sun()
	tree_mat.set_shader_parameter("sun", su)
	var o := out()
	if o != was_out:
		was_out = o
		for e in ents: e.day_change(o)
	if not frozen:
		chat_t -= dt
		if chat_t <= 0: chat_t = randf_range(14, 30); chat()
	var view := Rect2(cam - Vector2(24, 24), Vector2(W / Z + 48, H / Z + 64))
	for e in ents:
		if not frozen: e.step(dt)
		e.show_in(view)
	over.queue_redraw(); top.queue_redraw()
	var n := Clk.night(); var w := Clk.warm()
	warmr.visible = w > 0.02; night.visible = n > 0.01; glow.visible = n > 0.01
	warmr.color = Color(1, (255 - 34 * w) / 255.0, (255 - 82 * w) / 255.0)
	var k := 0.72 * n
	night.color = Color(1 + (70 / 255.0 - 1) * k, 1 + (88 / 255.0 - 1) * k, 1 + (160 / 255.0 - 1) * k)
	if glow.visible: glow.queue_redraw()

const LINES := ["Сайн уу?", "Малын үнэ яасан бэ?", "Өнөөдөр салхи хүчтэй байна.", "Хонь сайн бэлчиж байна.", "Чоно ойрхон ирлээ гэсэн.", "Мах хүрэлцэх байх даа.", "Шинэ барилга баригдах юм байна.", "Дарга маань сайн хүн.", "Өнөөдөр сайхан өдөр.", "Хүйтэн болох нь ээ."]
func chat() -> void:
	var ps := ents.filter(func(e): return e.kind == "person" and not e.moving)
	if ps.size() < 2 or not out(): return
	ps.shuffle()
	ps[0].say_it(LINES.pick_random(), 0.6); ps[1].say_it(LINES.pick_random(), 3.5)

func bsc() -> float: return 1.0 / pow(maxf(Z, 0.6), 0.7)

# level labels, collect bubbles, green arrows, red marks
func draw_over() -> void:
	var ci := over.get_canvas_item(); var px := 1.0 / (SC * Z); var t := Clk.t
	var lk := maxf(0.12, 9.5 * px / 7.0) * 7.0  # world units of the 9.5 css px label
	for b in V.b:
		var y: float = b.r.y - (4.0 if b.k == "hashaa" else 0.5)
		label(ci, "LiberationSans-Bold", (b.n + " " if Z >= 1.1 else "Lv ") + str(int(b.lv)), b.r.x + b.r.w / 2, y, lk, Color("fff6dc"))
		var l := int(b.lv)
		if l >= 10 and Z >= 1.1: stars(1 if l < 15 else 2 if l < 20 else 3, b.r.x + b.r.w / 2, y - 3.2, lk, true)
		elif l >= 2 and l < 10 and Z >= 1.8: stars(mini(6, l - 1), b.r.x + b.r.w / 2, y - 3.2, lk, false)
	var bob := sin(t * 3) * 0.6; var s := bsc(); var bw := 11 * s; var sp := bw + 1.5
	var r: Dictionary = B.hashaa.r; var n: int = V.bub.size()
	for i in n: over.draw_texture_rect(Assets.t("b_" + V.bub[i]), Rect2(r.x + r.w / 2 - n * sp / 2 + i * sp + 0.75, r.y - bw * 1.1 - 7 + bob, bw, bw * aspect("b_" + V.bub[i])), false)
	var aw := 6 * s
	for a in V.arrows: over.draw_texture_rect(Assets.t("arrow"), Rect2(a[1], a[2] - absf(sin(t * 4)) * 0.8, aw, aw * 1.2), false)
	for q in V.warn:
		var b: Dictionary = B[q[0]].r
		var c := Vector2(b.x + b.w / 2, b.y - bw * 1.1 - 6 + bw / 2 + bob); var R := bw / 2 * 0.86
		over.draw_circle(c, R + 0.3, Color("4a1a10"), true, -1, true)
		over.draw_circle(c, R - 0.3, Color("e8a820") if q[1] else Color("d9443a"), true, -1, true)
		Assets.text(ci, "LiberationSans-Bold", "!", c.x, c.y + bw * 0.04 + bw * 0.78 * 0.345, bw * 0.78, Color.WHITE, 0, 0, Color.BLACK, 1.0, SC * Z * wsc)

# level marks above a building's name
func stars(n: int, x: float, y: float, k: float, gold: bool) -> void:
	var u := 1.0 / (SC * Z * wsc); k /= u # in pixels, so that the soft edge stays 1 px
	var w := k * (1.245 if gold else 0.985)
	over.draw_set_transform(Vector2.ZERO, 0, Vector2(u, u))
	for i in n:
		var c := Vector2(x / u + (i - (n - 1) / 2.0) * w, y / u - k * 0.345); var R := k * (0.56 if gold else 0.48)
		var p := PackedVector2Array()
		for q in 10: p.append(c + Vector2.from_angle(-PI / 2 + q * PI / 5) * R * (1.0 if q % 2 == 0 else 0.5 if gold else 0.385))
		var o := p.duplicate(); o.append(p[0])
		if not gold:
			for q in 10: over.draw_line(o[q], o[q + 1], Color(0, 0, 0, 0.8), k * 0.26, true)
			for q in 10: over.draw_circle(o[q], k * 0.13, Color(0, 0, 0, 0.8), true, -1, true)
		over.draw_colored_polygon(p, Color("fdd835") if gold else Color("fff6dc"))
	over.draw_set_transform(Vector2.ZERO)

# text whose size is given in world units
func label(ci: RID, font: String, s: String, x: float, y: float, wpx: float, col: Color, ol := 2.0 / 7.0) -> void:
	Assets.text(ci, font, s, x, y, wpx, col, 0, wpx * ol * 0.5, Color(0, 0, 0, 0.85), 1.0, SC * Z * wsc)

func draw_glow() -> void:
	var a := Clk.night()
	for k in ["ger", "ger2", "ger3", "ger4", "ger5"]:
		if not B.has(k): continue
		var r: Dictionary = B[k].r
		var R := maxf(34, r.w * 0.9) * (1 + 0.08 * sin(Clk.t * 7 + r.x))
		glow.draw_texture_rect(rad, Rect2(r.x + r.w * 0.52 - R, r.y + r.sh * 0.72 - R, R * 2, R * 2), false, Color(1, 1, 1, a))

# smoke, speech, weather: drawn over the night colour
func draw_top() -> void:
	var t := Clk.t; var p := Clk.p(); var Q := Clk.q(); var nt := Clk.night(); var win := season == 3
	var act := 1.0 if p < Q[0] + 0.12 else 0.22 if p < 0.45 else 0.55 if p < 0.52 else 0.22 if p < Q[3] - 0.04 else 1.0
	var wind := sin(t * 0.13) * 0.5 + 0.6; var gi := -1
	for k in ["ger", "ger2", "ger3", "ger4", "ger5"]:
		gi += 1
		if not B.has(k): continue
		var r: Dictionary = B[k].r
		for i in 5:
			if win:
				var ph := fmod(t * 0.3 + i / 5.0, 1.0); var q := 1.0 + roundf(ph * 2.0)
				top.draw_rect(Rect2(r.x + r.w * 0.5 + sin(ph * 7 + i) * 1.6 + ph * 2 - q / 2, r.y + r.sh * 0.06 - ph * 15 - q / 2, q, q), Color(0.9, 0.9, 0.92, 0.5 * (1 - ph)))
				continue
			var ph := fmod(t * 0.20 + i / 5.0 + gi * 0.17, 1.0)
			var al := sin(PI * minf(1, ph * 1.2)) * 0.30 * act * (1 - nt * 0.35)
			if al > 0.01: top.draw_circle(Vector2(r.x + r.w * 0.5 + sin(ph * 6 + gi * 2 + i) * 1.2 + ph * ph * (5 + 8 * wind), r.y + r.sh * 0.10 - ph * 17), 0.8 + ph * 2.6, Color(0.667, 0.69, 0.769, al) if nt > 0.5 else Color(0.839, 0.839, 0.855, al), true, -1, true)
	if Z >= 0.6:
		for e in ents: e.draw_say(top)
	if season == 1: return
	var u := 1.0 / (SC * Z); top.draw_set_transform(cam, 0, Vector2(u, u))
	var cw := W * SC; var chh := H * SC; var n := 70 if win else 26 if season == 2 else 18
	for i in n:
		var v := 38.0 + (i % 5) * 9 if win else 24.0 + (i % 4) * 7
		var x := fposmod(fmod(i * 137.5, cw) + sin(t * 0.7 + i) * 14 + t * (18 if season == 2 else 6), cw)
		var y := fmod(i * 91.7 + t * v, chh); var s := 2.0 + (i % 3) if win else 4.0
		top.draw_rect(Rect2(x, y, s, s if win else s * 0.6), Color(1, 1, 1, .88) if win else ((Color8(222, 110, 30, 235) if i % 2 else Color8(205, 165, 40, 235)) if season == 2 else Color8(255, 175, 205, 230)))
	top.draw_set_transform(Vector2.ZERO)
