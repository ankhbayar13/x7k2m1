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
var B := {}
const Day = preload("res://day.gd")
var day: Day
var icons := []
var lock := false
var L := {}
var fog: Node2D
var bobs: Node2D
var arrs: Node2D
var caravan: Node2D
var fences := []
var say_on := []
var drawn_z := -1.0
var cells := {}
var shown := Rect2i()
var slow := 0
var seas := {}
var wall; var deco; var tree_at := {}  # wall.gd, deco.gd; tree -> its picture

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
	SC = maxf(2.0, floor(minf(c.x, c.y) / 120))  # same size on the screen as upright, so landscape shows more to the sides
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
	cull()
	if fog: fog.queue_redraw()

# Trees, stones and buildings stand in cells of 64 units; only cells near the view stay in the sorted list.
const CELL := 64.0
func cull() -> void:
	if cells.is_empty(): return
	var a := Vector2i(((cam - Vector2(16, 8)) / CELL).floor()); var b := Vector2i(((cam + Vector2(W / Z + 16, H / Z + 48)) / CELL).floor())
	var r := Rect2i(a, b - a + Vector2i.ONE)
	if r == shown: return
	if wall: wall.cull(Rect2(Vector2(r.position) * CELL, Vector2(r.size) * CELL))
	for c in cells:
		var v := r.has_point(c)
		if v != shown.has_point(c):
			for q in cells[c]: RenderingServer.canvas_item_set_visible(q, v)
	shown = r

func seen_rect() -> Rect2: return Rect2(Vector2(shown.position) * CELL, Vector2(shown.size) * CELL)
func rid_out(r: RID) -> void:  # this one is gone for good
	RenderingServer.canvas_item_set_visible(r, false); for c in cells: cells[c].erase(r)
func uncell(r: RID, p: Vector2) -> void: var c := Vector2i((p / CELL).floor()); if cells.has(c): cells[c].erase(r)
func celled(r: RID, p: Vector2) -> void:
	var c := Vector2i((p / CELL).floor())
	if not cells.has(c): cells[c] = []
	cells[c].append(r); RenderingServer.canvas_item_set_visible(r, shown.has_point(c))

static func im32(x: int) -> int:
	x &= 0xffffffff
	return x - 0x100000000 if x >= 0x80000000 else x
static func ghash(i: int, j: int, s: int) -> float:
	var h := im32(im32(i * 374761393) + im32(j * 668265263) + im32(s * 1442695041))
	h = im32((h ^ ((h & 0xffffffff) >> 13)) * 1274126177)
	return float((h ^ ((h & 0xffffffff) >> 16)) & 0xffffffff) / 4294967296.0

func start() -> void:
	V = Assets.V
	if lock:
		L = JSON.parse_string(Assets.raw("lock.json").get_string_from_utf8())
		for i in V.b.size():
			if V.b[i].k == "ger": V.b[i] = L.ger
		V.arrows = V.arrows.filter(func(q): return true)
	WW = V.WW; WH = V.WH
	for b in V.b: B[b.k] = b
	resize(css, wsc)
	var g = B.ger.r
	cam = Vector2(g.x + 15 - W * 0.5, g.y + 18 - H * 0.44)
	if frozen: Z = V.Z
	rad = GradientTexture2D.new()
	rad.fill = GradientTexture2D.FILL_RADIAL; rad.fill_from = Vector2(0.5, 0.5); rad.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.5, 1.0]); gr.colors = PackedColorArray([Color(1, 0.667, 0.275, 0.5), Color(1, 0.51, 0.157, 0.18), Color(1, 0.471, 0.118, 0)])
	rad.gradient = gr
	GX.world = self; GX.placed = B
	build_ground()
	build_under()
	wall = load("res://wall.gd").new(self); deco = load("res://deco.gd").new(self)
	ysort = layer("ysort"); ysort.y_sort_enabled = true
	build_static()
	if lock: build_fence()
	caravan = load("res://caravan.gd").new(); caravan.w = self; ysort.add_child(caravan)
	wall.trial(); deco.trial()
	if lock: fog = layer("fog"); fog.draw.connect(draw_fog)
	build_marks()
	var mm := CanvasItemMaterial.new(); mm.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	for k in 2:
		var c := ColorRect.new(); c.material = mm; c.size = Vector2(WW, WH); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(c)
		if k == 0: warmr = c
		else: night = c
	var am := CanvasItemMaterial.new(); am.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow = layer("glow", am); glow.draw.connect(draw_glow)
	top = layer("top"); top.draw.connect(draw_top)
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
	# the patches never change, so they are baked into meshes, 8 rows each: one draw call, no work per frame
	var pv := PackedVector2Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array(); var j0 := int(floor(-PS / CS)); var j1 := int(ceil((WH + PS) / CS))
	for j in range(j0, j1 + 1):
		for i in range(int(floor(-PS / CS)), int(ceil((WW + PS) / CS)) + 1):
			if ghash(i, j, 1) > 0.72: continue
			var k := int(floor(ghash(i, j, 2) * 7))
			var c := Vector2((i + 0.5 + (ghash(i, j, 3) - 0.5) * 0.9) * CS, (j + 0.5 + (ghash(i, j, 4) - 0.5) * 0.9) * CS)
			var h := PS * (0.8 + 0.4 * ghash(i, j, 5)) / 2; var u := Vector2((k % 4) * 0.25, (k / 4) * 0.5); var n := pv.size()
			pv.append_array([c + Vector2(-h, -h), c + Vector2(h, -h), c + Vector2(h, h), c + Vector2(-h, h)])
			uv.append_array([u, u + Vector2(0.25, 0), u + Vector2(0.25, 0.5), u + Vector2(0, 0.5)])
			ix.append_array([n, n + 1, n + 2, n, n + 2, n + 3])
		if (j - j0) % 8 == 7 or j == j1:
			var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = pv; ar[Mesh.ARRAY_TEX_UV] = uv; ar[Mesh.ARRAY_INDEX] = ix
			var ms := ArrayMesh.new(); ms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES); keep.append(ms)
			r = item(ground, Vector2.ZERO, m); rids.append(r); RenderingServer.canvas_item_add_mesh(r, ms.get_rid(), Transform2D.IDENTITY, Color.WHITE, patch.get_rid())
			pv = PackedVector2Array(); uv = PackedVector2Array(); ix = PackedInt32Array()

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
	sh.code = TINT.replace("uniform int sk", "uniform sampler2D dirt : repeat_enable, filter_linear_mipmap; uniform vec2 org; uniform vec2 sz; uniform int sk").replace("vec4 c = texture(TEXTURE, UV);", "vec4 c = texture(dirt, (org + UV * sz) / 7.7); c.a = texture(TEXTURE, UV).r;")
	var m := ShaderMaterial.new(); m.shader = sh; tint_mats.append(m); keep.append(m)
	m.set_shader_parameter("dirt", Assets.t("gd0")); m.set_shader_parameter("w", 0.62)
	var q: Array = V.road
	m.set_shader_parameter("org", Vector2(q[0], q[1])); m.set_shader_parameter("sz", Vector2(q[2], q[3]))
	r = item(under, Vector2.ZERO, m); rids.append(r); road_mat = m; road_rid = r
	img(r, Assets.t("road_mask"), Rect2(q[0], q[1], q[2], q[3]))

func build_static() -> void:
	var pm := mat(0.5)
	for p in V.props:
		var tx := Assets.t(p[0]); var w: float = p[3]; var h := w * aspect(p[0])
		var r := item(ysort, Vector2(p[1], p[2] + h), pm); rids.append(r); celled(r, Vector2(p[1], p[2] + h))
		img(r, tx, Rect2(0, -h, w, h))
		stones[r] = Rect2(p[1], p[2], w, h)
	for b in V.b: raise_b(b)
	var sh := Shader.new(); sh.code = TREE
	tree_mat = ShaderMaterial.new(); tree_mat.shader = sh

# everything that has another picture in another season
func set_season(s: int) -> void:
	season = s
	for c in cells: cells[c] = cells[c].filter(func(r): return not r in seas)
	seas.clear(); tree_at.clear()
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
	img(pr, Assets.t("pn3"), Rect2(V.pen[0], V.pen[1], V.pen[2], V.pen[3])); pen_rid = pr; RenderingServer.canvas_item_set_transform(pr, Transform2D(0, pen_off))
	for i in V.peaks.size():
		var p: Dictionary = V.peaks[i]
		var k: String = ("mt_w" if win else "mt_s") + str(i % 6)
		var w: float = 64.0 + ((i * 7) % 3) * 6; var h: float = w * aspect(k)
		var r := item(ysort, Vector2(p.x + p.w / 2, p.y + p.h), pondm); tree_rids.append(r)
		img(r, Assets.t(k), Rect2(-w / 2, 5 - h, w, h))
	for tr in V.trees: grow(tr)

func grow(tr: Array) -> void:  # one tree's picture
	var at := Assets.t("trees"); var D: Array = V.disc; var th: float = V.treeH; var win := season == 3; var s := season
	var hh := (im32(int(tr[0]) * 73856093) ^ im32(int(tr[1]) * 19349663)) & 0xffffffff
	var u := float(hh % 1000) / 1000.0
	var k := 3 if win else ((4 if u < 0.4 else 5 if u < 0.75 else 2) if s == 2 else ((0 if u < 0.5 else 1) if s == 0 else (1 if u < 0.55 else 0 if u < 0.9 else 2)))
	var c: Array = V.hg[k]
	var w: float = 16 * 1.7; var h: float = w * float(c[3]) / float(c[2])
	var r := item(ysort, Vector2(tr[0] + 8, tr[1] + th), tree_mat); tree_rids.append(r); celled(r, Vector2(tr[0] + 8, tr[1] + th)); seas[r] = true
	RenderingServer.canvas_item_set_custom_rect(r, true, Rect2(-w / 2 - 8, -h, w + 16, h + 6))
	RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(-6.4, -3.1333, 12.8, 4.2667), at.get_rid(), Rect2(D[0], D[1], D[2], D[3]), Color(0, 0, 0, 0.3), false, false)
	img(r, at, Rect2(-w / 2, -h * 0.9, w, h), Rect2(c[0], c[1], c[2], c[3]))
	tree_at[Vector2(tr[0], tr[1])] = r
func fell(tr: Array) -> void:
	var k := Vector2(tr[0], tr[1]); V.trees.erase(tr); if not tree_at.has(k): return
	var r: RID = tree_at[k]; tree_at.erase(k); uncell(r, k + Vector2(8, V.treeH)); seas.erase(r); tree_rids.erase(r); RenderingServer.free_rid(r)
func replant() -> void:  # trees, rocks and water drawn anew
	set_season(season); shown = Rect2i(); for c in cells: for q in cells[c]: RenderingServer.canvas_item_set_visible(q, false)
	cull()

func out() -> bool:
	var p := Clk.phase()
	return p != "sleep" and p != "evening"

func anchor(k: String) -> Vector2: return Vector2(V.gz[k].x, V.gz[k].y)
func pen_cell(k: String) -> Rect2:
	var i: int = maxi(0, ["honi", "yamaa", "uher", "aduu", "temee"].find(k)); var g: Array = V.pen
	var cw := 0.91 / 3.0; var ch := 0.35
	return Rect2(g[0] + (0.05 + (i % 3) * cw) * g[2], g[1] + (0.1 + (i / 3) * ch) * g[3], cw * g[2], ch * g[3])

# move = false on frames where only the camera may have changed
func tick(dt: float, move := true) -> void:
	if ysort == null: return
	if Clk.si() != season:
		season = Clk.si(); replant(); load_day()
	if Z != drawn_z:
		drawn_z = Z; fit_marks()
	if not move: return
	var su := Clk.sun()
	tree_mat.set_shader_parameter("sun", su)
	var view := Rect2(cam - Vector2(24, 24), Vector2(W / Z + 48, H / Z + 64))
	var f := Clk.p() * day.n if not frozen else 0.0; var i := int(f)
	slow = (slow + 1) % 10; say_on.clear()
	for e in ents:
		if frozen:
			var q: Dictionary = e.d; var p := Vector2(q.x, q.y)
			e.visible = view.has_point(p) and not q._in
			if e.visible: e.put(p, q.k, (1 if q.fl else 0) | (8 if q.type == "eagle" else 0) | (64 if q.dir and q.dir < 0 else 0), -1.0, 0, su)
			continue
		# far ones are only looked at three times a second
		if not e.visible and e.i % 10 != slow: continue
		var j := day.src(e.i, i); var fg := day.at(3, e.i, j); var p := day.pos(e.i, f) + (pen_off if e.d.kind == "animal" else Vector2.ZERO)
		if e.side: p = wall.keep(e, p)
		e.visible = fg & 16 != 0 and view.has_point(p)
		if not e.visible: continue
		var sb := day.at(4, e.i, j); var s1 := day.at(4, e.i, day.src(e.i, mini(i + 1, day.n - 1))); var st := -1.0
		if sb > 0: st = (sb - 1) / 100.0; st += ((s1 - 1) / 100.0 - st) * (f - i) if s1 > sb and s1 - sb < 200 else 0.0
		e.put(p, day.K[day.at(2, e.i, j)], fg, st, day.at(5, e.i, i), su)
		e.say = day.said(e.i, i) if e.pf else ""
		if e.say != "": say_on.append(e)
	if not frozen: caravan.step(dt)
	wall.step(dt, view); deco.step(dt)
	if bars.size() and int(GX.now()) != bar_s:
		bar_s = int(GX.now()); for q in bars: q[0].queue_redraw(); fade(q[1])
	caravan.show_in(view)
	bobs.position.y = sin(Clk.t * 3) * 0.6; arrs.position.y = -absf(sin(Clk.t * 4)) * 0.8
	for q in fences: q.show_in(view)
	top.queue_redraw()
	var n := Clk.night(); var w := Clk.warm()
	warmr.visible = w > 0.02; night.visible = n > 0.01; glow.visible = n > 0.01
	warmr.color = Color(1, (255 - 34 * w) / 255.0, (255 - 82 * w) / 255.0)
	var k := 0.72 * n
	night.color = Color(1 + (70 / 255.0 - 1) * k, 1 + (88 / 255.0 - 1) * k, 1 + (160 / 255.0 - 1) * k)
	if glow.visible: glow.queue_redraw()

func load_day() -> void:
	for e in ents: e.queue_free()
	ents.clear(); icons = []
	var src: Array = V.ents
	if not frozen:
		day = Day.new(); day.open(season); src = day.ents; icons = day.icons
	for i in src.size():
		var n = load("res://ent.gd").new()
		n.setup(self, src[i], i); ysort.add_child(n); ents.append(n)
	if wall.lv: wall.sides()
	if home.size(): guide()

# --- closed zones: fence along the border, dark cover with the level that opens them
func build_fence() -> void:
	var F = load("res://fence.gd")
	for l in L.hz: var q = F.new(); q.w = self; q.st = L.st; q.hz = l; ysort.add_child(q); q.position.y = l.y; fences.append(q)
	for l in L.vt:
		var a: float = l.a
		while a < l.b:
			var b: float = minf(l.b, a + 20.0); var q = F.new(); q.w = self; q.st = L.st; q.vt = l; q.a = a; q.b = b; ysort.add_child(q); q.position.y = b; fences.append(q); a += 20.0

func draw_fog() -> void:
	var vw := W / Z; var vh := H / Z; var ci := fog.get_canvas_item(); var dn := SC * Z * wsc; var LM := "LiberationMono-Bold"
	for q in L.zones:
		var r := Rect2(q[0] * L.zw, q[1] * L.zh, L.zw, L.zh); var v := r.intersection(Rect2(cam, Vector2(vw, vh)))
		if v.size.x <= 0 or v.size.y <= 0: continue
		fog.draw_rect(r, Color(36 / 255.0, 40 / 255.0, 48 / 255.0, 0.95))
		fog.draw_rect(r.grow(-1), Color(150 / 255.0, 160 / 255.0, 180 / 255.0, 0.55), false, 0.7)
		var c := v.get_center(); var s := minf(1.0, minf(v.size.x / L.zw * 1.6, v.size.y / L.zh * 1.6)); var g := maxf(0.6, s)
		var a := roundf(46 * maxf(0.5, s)); var h := roundf(9 * g); var e := roundf(14 * g)
		Assets.text(ci, LM, "?", c.x, c.y - 4 + a * 0.30, a, Color("8f98a8"), 0, 0, Color.BLACK, 1.0, dn)
		fog.draw_texture_rect(Assets.lock(), Rect2(c.x - e * 0.6, c.y + 22 * g - e * 0.62, e * 1.2, e * 1.2), false)
		Assets.text(ci, LM, "Lv " + str(int(q[2])), c.x, c.y + 36 * g + h * 0.30, h, Color("ffd770"), 0, 0, Color.BLACK, 1.0, dn)

func bsc() -> float: return 1.0 / pow(maxf(Z, 0.6), 0.7)

# Level labels, star marks, collect bubbles, red marks and green arrows. Each is drawn once in its own small node;
# zooming only sets the nodes' place and scale (fit_marks), nothing is redrawn and no letters are made again.
const PX := 9.5  # css px of a label
var marks := []  # [node, kind, x, y, ...]
var named := false
func mark(par: Node2D, kind: String, q: Array, f: Callable) -> Node2D:
	var n := Node2D.new(); par.add_child(n); n.draw.connect(f.bind(n)); marks.append([n, kind] + q)
	return n

func build_marks() -> void:
	var lo := layer("lab_out"); var lf := layer("lab"); var st := layer("stars"); bars.clear()
	for b in V.b:
		if GX.sites.has(b.k):
			var n := mark(st, "site", [b.r.x + b.r.w / 2, b.r.y - 3.0], func(n: Node2D) -> void:
				var q: Dictionary = GX.sites.get(b.k, {start = 0.0, end = 1.0}); var p := clampf((GX.now() - q.start) / maxf(1, q.end - q.start), 0.03, 1)
				n.draw_rect(Rect2(-9, -1.5, 18, 3), Color.BLACK); n.draw_rect(Rect2(-8.5, -1, 17, 2), Color("3a2a1a")); n.draw_rect(Rect2(-8.5, -1, 17 * p, 2), Color("7fc24a")))
			bars.append([n, b.k]); continue
		var x: float = b.r.x + b.r.w / 2; var y: float = b.r.y - (4.0 if b.k == "hashaa" else 0.5)
		for k in 2:
			mark([lo, lf][k], "label", [x, y], func(n: Node2D) -> void:
				var s: String = (b.n + " " if named else "Lv ") + str(int(b.lv))
				Assets.text(n.get_canvas_item(), "LiberationSans-Bold", s, 0, 0, PX, Color("fff6dc") if k else Color(0, 0, 0, 0), 0, 0.0 if k else PX / 7.0, Color(0, 0, 0, 0.85), 1.0, wsc))
		mark(st, "gold" if b.lv >= 10 else "white", [x, y - 3.2], func(n: Node2D) -> void:
			var l := int(b.lv); stars(n, (1 if l < 15 else 2 if l < 20 else 3) if l >= 10 else clampi(l - 1, 0, 6), l >= 10)); marks[-1].append(b)
	bobs = layer("bobs"); arrs = layer("arrs"); tops = [lo, lf, st, bobs, arrs]
	signs()
	fit_marks()
var shopn := {}  # workshop -> [node, number on its bubble]
func signs() -> void:  # bubbles, red marks and arrows: made again when one of them changes
	var hk := "hashaa" if B.has("hashaa") else "ger"; var r: Dictionary = B[hk].r; var m: int = V.bub.size(); var D: Array = V.disc; var dr := Rect2(D[0], D[1], D[2], D[3]); shopn.clear()
	for i in m: mark(bobs, "bub", [r.x + r.w / 2, r.y - 7, i - m / 2.0], func(n: Node2D) -> void: n.draw_texture_rect(Assets.t("b_" + V.bub[i]), Rect2(0, 0, 11, 11 * aspect("b_" + V.bub[i])), false))
	for q in V.get("shop", []):
		var b: Dictionary = B[q[0]].r; var n := mark(bobs, "shop", [b.x + b.w / 2, b.y - 6], func(n: Node2D) -> void:
			var h := 11.0; for i in 2: n.draw_texture_rect_region(Assets.t("trees"), Rect2(-5.5, 0, 11, 11).grow(-0.7 * i), dr, [Color("c9862a"), Color("fff1d0")][i])
			var t := icon("i_" + q[1]); if t == null: up_ver = -1; sgn = ""; return
			var z := t.get_size() * 7.4 / maxf(t.get_width(), t.get_height()); n.draw_texture_rect(t, Rect2(Vector2(0, 5.5) - z / 2, z), false)
			var s := str(int(GS.ws[q[0]].ready)); for k in 2: Assets.text(n.get_canvas_item(), "LiberationSans-Bold", s, 0, h + 1.5, 5.2, Color("ffe9a0") if k else Color(0, 0, 0, 0), 0, 0.0 if k else 0.9, Color(0, 0, 0, 0.85), 1.0, wsc * 3))
		shopn[q[0]] = [n, int(GS.ws[q[0]].ready)]
	for q in V.warn:
		var b: Dictionary = B[q[0]].r; var at := [b.x + b.w / 2, b.y - 6]
		mark(bobs, "ring", at, func(n: Node2D) -> void: n.draw_texture_rect_region(Assets.t("trees"), Rect2(-1, -1, 2, 2), dr, Color("4a1a10")))
		mark(bobs, "disc", at, func(n: Node2D) -> void: n.draw_texture_rect_region(Assets.t("trees"), Rect2(-1, -1, 2, 2), dr, Color("e8a820") if q[1] else Color("d9443a")))
		mark(bobs, "bang", at, func(n: Node2D) -> void: n.draw_texture_rect(Assets.bang(), Rect2(-0.25, -0.75, 0.5, 1.0), false))
	for a in V.arrows: mark(arrs, "arrow", [a[1], a[2]], func(n: Node2D) -> void: n.draw_texture_rect(arrow(), Rect2(-1.5, -0.9, 9, 9), false))
func bub_at(p: Vector2) -> String:  # the bubble under the finger
	var bw := 11 * bsc()
	for q in marks:
		if not q[1] in ["bub", "shop"]: continue
		var o := Vector2(q[2], q[3]) + (Vector2(q[4] * (bw + 1.5) + 0.75, -bw * 1.1) if q[1] == "bub" else Vector2(-bw / 2, -bw * 1.1))
		if Rect2(o, Vector2(bw, bw * 1.1)).grow(1.5).has_point(p): return V.bub[int(round(q[4] + V.bub.size() / 2.0))] if q[1] == "bub" else V.shop[shopn.values().map(func(z): return z[0]).find(q[0])][0]
	return ""
func pick(k: String) -> void:
	var h := not GS.ws.has(k); var n := EC.take(k) if h else int(GS.wtake(k)); if n < 1: return
	rise("hashaa" if h else k, "+%d" % n if h else "+%d %s" % [n, GX.nm(GS.wdef(k).out)], {meat = "ff8a7a", milk = "ffffff", wool = "d8c7ff", gold = "ffd770"}.get(k, "ffe9a0"))
	signs_now()
# once a second: what stands ready, which shop is idle, what can go up
var sgn := ""; var up_ver := -1; var up_l := []
func signs_now() -> void:
	if frozen or bobs == null: return
	var bu := EC.HERD.filter(func(x): return EC.pend[x] >= 2) if B.has("hashaa") or B.has("ger") else []; var sh := []; var wn := []; var ar := []
	for k in GS.WS + ["yard", "stable", "range"]:
		if GS.lv(k) < 1 or not B.has(k) or GX.sites.has(k): continue
		if GS.ws.has(k):
			if GS.ws[k].ready >= 1: sh.append([k, GS.wdef(k).out])
			elif not GS.ws[k].n: wn.append([k, 0])
		elif EC.men(EC.TRB[k][0]) >= maxi(60 + 40 * (GS.lv(k) - 1), WG.acap() / 3) or WG.army() >= WG.acap(): wn.append([k, 1])
		elif EC.TRB[k][1].keys().any(func(x): return GS.res[x] < EC.TRB[k][1][x]): wn.append([k, 0])
	if up_ver != GS.ver:  # which buildings could go up and for how much: looked at again only after a change
		up_ver = GS.ver; up_l = []
		for k in B: if GS.lv(k) > 0 and not GX.sites.has(k) and not GS.upg.has(k) and GS.lv(k) < GS.D.maxb and GS.block(k) == "": up_l.append([k, GS.costs(k).get("gold", 0.0)])
	for q in up_l: if GS.res.gold >= q[1]: var r: Dictionary = B[q[0]].r; ar.append([q[0], r.x + r.w + 0.5, r.y + r.sh * 0.2])
	for k in shopn: var n := int(GS.ws[k].ready); if n != shopn[k][1]: shopn[k][1] = n; shopn[k][0].queue_redraw()
	var s := str([bu, sh, wn, ar]); if s == sgn: return
	sgn = s; V.bub = bu; V.shop = sh; V.warn = wn; V.arrows = ar
	for q in marks.duplicate(): if q[1] in ["bub", "shop", "ring", "disc", "bang", "arrow"]: q[0].queue_free(); marks.erase(q)
	signs(); fit_marks()
# numbers that rise over a building and fade
var nums := []; var lk := 0
func rise(k: String, t: String, col := "ffe9a0") -> void:
	if not B.has(k) or frozen or nums.size() > 7: return
	var r: Dictionary = B[k].r; var n := Node2D.new(); add_child(n); n.position = Vector2(r.x + r.w / 2, r.y - 8 - 7 * nums.filter(func(q): return absf(q[0].position.x - r.x - r.w / 2) < 9 and q[1] < 0.6).size()); n.scale = Vector2(tag_s, tag_s)
	n.draw.connect(func() -> void: for i in 2: Assets.text(n.get_canvas_item(), "LiberationSans-Bold", t, 0, 0, 13, Color(col) if i else Color(0, 0, 0, 0), 0, 0.0 if i else 2.2, Color(0, 0, 0, 0.8), 1.0, wsc)); nums.append([n, 0.0])
func flow(dt: float) -> void:
	var s := int(GS.now() + 0.5); if s != lk: lk = s; signs_now()
	for q in nums.duplicate():
		q[1] += dt; q[0].position.y -= dt * 7; q[0].modulate.a = maxf(0, 1 - q[1] / 1.8); if q[1] >= 1.8: q[0].queue_free(); nums.erase(q)

static var ics := {}
static func icon(k: String) -> Texture2D:  # a small picture of its own, kept after the windows let their pages go
	if ics.has(k): return ics[k]
	var a := Assets.at(k); var t := Assets.now(a[0]); if t == null: return null
	var g := t.get_image(); g.decompress(); g = g.get_region(Rect2i(a[1], a[2], a[3], a[4])); g.generate_mipmaps(); ics[k] = ImageTexture.create_from_image(g); return ics[k]
static var arw: Texture2D
static func arrow() -> Texture2D:  # the green arrow in its golden ring (HUD pictures)
	if arw == null: HU.load_all(HU.W); var a := Assets.at("u_arrow"); var g := Assets.now(a[0]).get_image(); g.decompress(); g = g.get_region(Rect2i(a[1], a[2], a[3], a[4])); g.generate_mipmaps(); arw = ImageTexture.create_from_image(g)
	return arw
# a building went up: new number and stars
func relevel() -> void:
	for b in V.b:
		if b.lv != GS.lv(b.k): b.lv = GS.lv(b.k); if FRESH.has(b.k): raise_b(b)
	for q in marks:
		if q[1] == "label" or q.size() > 4 and q[4] is Dictionary: q[0].queue_redraw()
		if q.size() > 4 and q[4] is Dictionary: q[1] = "gold" if q[4].lv >= 10 else "white"
	fit_marks()

var tag_s := 1.0  # world units of one css px of a label
func fit_marks() -> void:
	tag_s = maxf(0.12, PX / (SC * Z) / 7.0) * 7.0 / PX
	if named != (Z >= 1.1):
		named = Z >= 1.1
		for q in marks: if q[1] == "label": q[0].queue_redraw()
	var s := bsc(); var bw := 11 * s
	for q in marks:
		var n: Node2D = q[0]; var p := Vector2(q[2], q[3]); var k := s
		match q[1]:
			"label": k = tag_s
			"gold", "white":
				n.visible = Z >= (1.1 if q[1] == "gold" else 1.8)
				if not n.visible: continue
				k = tag_s / wsc
			"bub": p += Vector2(q[4] * (bw + 1.5) + 0.75, -bw * 1.1)
			"shop": p.y -= bw * 1.1
			"ring", "disc": p.y -= bw * 0.6; k = bw * 0.43 + (0.3 if q[1] == "ring" else -0.3)
			"bang": k = bw * 0.78; p.y += bw * (-0.6 + 0.04 + 0.78 * 0.345)
		n.position = p; n.scale = Vector2(k, k)

# star marks above a building's name, in device pixels
func stars(nd: Node2D, n: int, gold: bool) -> void:
	var k := PX * wsc; var w := k * (1.245 if gold else 0.985)
	for i in n:
		var c := Vector2((i - (n - 1) / 2.0) * w, -k * 0.345); var R := k * (0.56 if gold else 0.48)
		var p := PackedVector2Array()
		for q in 10: p.append(c + Vector2.from_angle(-PI / 2 + q * PI / 5) * R * (1.0 if q % 2 == 0 else 0.5 if gold else 0.385))
		var o := p.duplicate(); o.append(p[0])
		if not gold:
			for q in 10: nd.draw_line(o[q], o[q + 1], Color(0, 0, 0, 0.8), k * 0.26, true)
			for q in 10: nd.draw_circle(o[q], k * 0.13, Color(0, 0, 0, 0.8), true, -1, true)
		nd.draw_colored_polygon(p, Color("fdd835") if gold else Color("fff6dc"))

func disc(c: Vector2, R: float, col: Color) -> void:
	var D: Array = V.disc
	top.draw_texture_rect_region(Assets.t("trees"), Rect2(c - Vector2(R, R), Vector2(R, R) * 2), Rect2(D[0], D[1], D[2], D[3]), col)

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
		if r.x > cam.x + W / Z or r.x + r.w < cam.x or r.y - 20 > cam.y + H / Z or r.y + r.sh < cam.y: continue
		for i in 5:
			if win:
				var ph := fmod(t * 0.3 + i / 5.0, 1.0); var q := 1.0 + roundf(ph * 2.0)
				top.draw_rect(Rect2(r.x + r.w * 0.5 + sin(ph * 7 + i) * 1.6 + ph * 2 - q / 2, r.y + r.sh * 0.06 - ph * 15 - q / 2, q, q), Color(0.9, 0.9, 0.92, 0.5 * (1 - ph)))
				continue
			var ph := fmod(t * 0.20 + i / 5.0 + gi * 0.17, 1.0)
			var al := sin(PI * minf(1, ph * 1.2)) * 0.30 * act * (1 - nt * 0.35)
			if al > 0.01: disc(Vector2(r.x + r.w * 0.5 + sin(ph * 6 + gi * 2 + i) * 1.2 + ph * ph * (5 + 8 * wind), r.y + r.sh * 0.10 - ph * 17), 0.8 + ph * 2.6, Color(0.667, 0.69, 0.769, al) if nt > 0.5 else Color(0.839, 0.839, 0.855, al))
	if Z >= 0.6:
		for e in say_on: e.draw_say(top)
	if season == 1: return
	var u := 1.0 / (SC * Z); top.draw_set_transform(cam, 0, Vector2(u, u))
	var cw := W * SC; var chh := H * SC; var n := 70 if win else 26 if season == 2 else 18
	for i in n:
		var v := 38.0 + (i % 5) * 9 if win else 24.0 + (i % 4) * 7
		var x := fposmod(fmod(i * 137.5, cw) + sin(t * 0.7 + i) * 14 + t * (18 if season == 2 else 6), cw)
		var y := fmod(i * 91.7 + t * v, chh); var s := 2.0 + (i % 3) if win else 4.0
		top.draw_rect(Rect2(x, y, s, s if win else s * 0.6), Color(1, 1, 1, .88) if win else ((Color8(222, 110, 30, 235) if i % 2 else Color8(205, 165, 40, 235)) if season == 2 else Color8(255, 175, 205, 230)))
	top.draw_set_transform(Vector2.ZERO)

# ---- buildings that are moved or added while playing
const EDGE := 6.0; const FRESH := ["ger5", "tarialan2", "tarialan3", "tarialan4", "tarialan5", "modcex2", "modcex3", "modcex4", "modcex5", "khk", "lsm", "hsm"]
var stones := {}; var bit := {}; var road_mat: ShaderMaterial; var road_rid: RID; var road_vp: SubViewport; var pen_rid := RID(); var pen_off := Vector2.ZERO; var tops := []; var bars := []; var bar_s := 0
func main_full() -> bool: return get_parent().get_parent().win.full()

# size and pictures of a building standing at (0, 0): [w, h, [[texture, alpha, part of it, place], ..]]
func look(k: String, L: int) -> Array:
	if k in ["khk", "lsm", "hsm"]:
		var S: Vector2 = {khk = Vector2(75.4, 63.6456), lsm = Vector2(70.2, 53.4857), hsm = Vector2(70.2, 51.2232)}[k]; var big: float = {khk = 526.0, lsm = 462.0, hsm = 492.0}[k]
		var t := Assets.tex("win/v/%s%d" % [k, clampi(L, 1, 5)]); var z := t.get_size() * (S.x / big); return [S.x, S.y, [[t, 0.6 if L < 1 else 1.0, Rect2(Vector2.ZERO, t.get_size()), Rect2(Vector2((S.x - z.x) / 2, S.y - z.y), z)]]]
	if k.begins_with("tarialan"):
		var w := 44.2; var h := 19.7256; var o := [[Assets.t("fm_locked"), 1.0, Rect2(0, 0, 242, 108), Rect2(0, 0, w, h)]]
		for i in [1, 2, 4, 6, 8][clampi(L, 1, 5) - 1]: var c: int = i / 2; var r: int = i % 2; o.append([Assets.t("fm_plow"), 1.0, Rect2(c * 60.5, r * 54, 60.5, 54), Rect2(c * w / 4, r * h / 2, w / 4, h / 2)])
		return [w, h, o]
	var tx: Texture2D = Assets.t("gerT1") if k == "ger5" else Assets.t("mod2") if L > 7 else Assets.tex("win/v/mod1"); var W0 := 39.0 if k == "ger5" else 36.4 if L > 7 else 28.6
	var s := tx.get_size() if k != "ger5" else Vector2(237, 176); var H0 := W0 * s.y / s.x; return [W0, H0, [[tx, 1.0, Rect2(Vector2.ZERO, s), Rect2(0, 0, W0, H0)]]]
func parts_of(k: String) -> Array:  # the same for any building, as it stands now
	if not B.has(k) or FRESH.has(k): return look(k, maxi(1, GS.lv(k)) if not k in ["khk", "lsm", "hsm"] else GS.lv(k))
	var b: Dictionary = B[k]; var o := []
	if k == "hashaa": o.append([Assets.t("pn3"), 1.0, Rect2(Vector2.ZERO, Assets.t("pn3").get_size()), Rect2(V.pen[0] + pen_off.x - b.r.x, V.pen[1] + pen_off.y - b.r.y, V.pen[2], V.pen[3])])
	for d in b.d: o.append([Assets.t(d[0]), d[1], Rect2(d[2], d[3], d[4], d[5]), Rect2(d[6] - b.r.x, d[7] - b.r.y, d[8], d[9])])
	return [b.r.w, b.r.sh, o]
func raise_b(b: Dictionary) -> void:
	if b.k == "hashaa": return
	if bit.has(b.k):
		RenderingServer.free_rid(bit[b.k]); rids.erase(bit[b.k])
	var P := parts_of(b.k); if FRESH.has(b.k): b.r.w = P[0]; b.r.h = P[1]; b.r.sh = P[1]
	var y: float = b.r.y + b.r.sh; var r := item(ysort, Vector2(b.r.x, y)); rids.append(r); bit[b.k] = r
	for d in P[2]: img(r, d[0], Rect2(d[3].position - Vector2(0, b.r.sh), d[3].size), d[2], d[1])
	if GX.seal.size() and b.k.begins_with("ger"):  # the player's seal over the door
		var sz: float = clampf(b.r.w * 0.1, 5, 8); var q := Rect2(b.r.w * 0.5 - sz / 2, b.r.h * 0.30 - b.r.sh, sz, sz); var c := Color("c9972b")
		RenderingServer.canvas_item_add_rect(r, q.grow(0.6), Color("3b2815")); RenderingServer.canvas_item_add_rect(r, Rect2(q.position - Vector2(0.6, 0.6), Vector2(sz + 1.2, 0.5)), c); RenderingServer.canvas_item_add_rect(r, Rect2(q.position + Vector2(-0.6, sz + 0.1), Vector2(sz + 1.2, 0.5)), c)
		RenderingServer.canvas_item_add_texture_rect(r, q, seal_tex().get_rid())
	fade(b.k)
func fade(k: String) -> void:  # a building that is being built is half seen
	if not bit.has(k): return
	var a := 1.0; if GX.sites.has(k): var q: Dictionary = GX.sites[k]; a = 0.35 + 0.4 * clampf((GX.now() - q.start) / maxf(1, q.end - q.start), 0, 1)
	RenderingServer.canvas_item_set_modulate(bit[k], Color(1, 1, 1, a))
func ready_b(k: String) -> void: B[k].lv = GS.lv(k); raise_b(B[k]); remark()

# the same rule as the current game: inside the open land, 6 away from other buildings, not on water, rocks or trees
func free_spot(k: String, p: Vector2) -> bool:
	var P := parts_of(k); var ex: float = B[k].r.h - B[k].r.sh if B.has(k) else 0.0; var r := Rect2(p, Vector2(P[0], P[1] + ex))
	if r.position.x < 2 or r.end.x > WW - 2 or r.position.y < 48 or r.end.y > WH - 8: return false
	if lock: for q in L.zones: if Rect2(q[0] * L.zw, q[1] * L.zh, L.zw, L.zh).grow(2).intersects(r): return false
	for j in B: if j != k and Rect2(B[j].r.x, B[j].r.y, B[j].r.w, B[j].r.h).grow(EDGE).intersects(r): return false
	for q in V.ponds + V.peaks: if Rect2(q.x, q.y, q.w, q.h).intersects(r): return false
	for t in V.trees: if Rect2(t[0] + 3, t[1] + 6, 10, V.treeH - 6).intersects(r): return false
	return true
func auto_spot(k: String, view: Rect2):  # nearest free place, first inside what is seen
	var P := parts_of(k); var g: Dictionary = B.ger.r
	for go in 2:
		var o: Vector2 = view.get_center() if go == 0 else Vector2(g.x + g.w / 2, g.y + g.h / 2)
		for i in 37:
			var q := i * 6.0; var n := maxi(8, roundi(q / 3)) if i else 1
			for j in n:
				var a := float(j) / n * TAU; var p := ((o + Vector2(q * cos(a), q * 0.85 * sin(a)) - Vector2(P[0], P[1]) / 2) / 2).round() * 2
				if (go or view.encloses(Rect2(p, Vector2(P[0], P[1])))) and free_spot(k, p): return p
	return null
func put_b(k: String, p: Vector2) -> void:
	if B.has(k):
		var b: Dictionary = B[k]; if not home.has(k): home[k] = Rect2(b.r.x, b.r.y, b.r.w, b.r.h)
		var d := p - Vector2(b.r.x, b.r.y); b.r.x = p.x; b.r.y = p.y
		for q in b.d: q[6] += d.x; q[7] += d.y
		for a in V.arrows: if a[0] == k: a[1] += d.x; a[2] += d.y
		if k == "hashaa": pen_off += d; RenderingServer.canvas_item_set_transform(pen_rid, Transform2D(0, pen_off))
		raise_b(b)
	else:
		var P := look(k, 1); var b := {k = k, lv = GS.lv(k), n = GS.D.bld[k].n, d = [], r = {x = p.x, y = p.y, w = P[0], h = P[1], sh = P[1]}}; V.b.append(b); B[k] = b; raise_b(b)
	road(); remark(); if home.has(k): guide()

# people go to a moved building's new place. home: where the recorded day has it
var home := {}; var run := 0
func guide() -> void:
	run += 1; var me := run; if frozen: return
	var M := {}; for k in B: var r: Rect2 = home.get(k, Rect2(B[k].r.x, B[k].r.y, B[k].r.w, B[k].r.h)); M[k] = [r, Vector2(B[k].r.x, B[k].r.y) - r.position]
	for e in ents:
		if e.d.kind != "person": continue
		await get_tree().process_frame
		if run != me: return
		await day.lead(e.i, Vector2(e.cx, e.eh), M, get_tree(), func() -> bool: return run == me)
		if run != me: return
func remark() -> void:  # labels, stars and signs again, in the same place among the layers
	var i: int = tops[0].get_index(); for q in tops: remove_child(q); q.queue_free()
	marks.clear(); build_marks(); for q in tops: move_child(q, i); i += 1
	fit_marks()

# roads run from the main ger down and from every door to it; drawn anew into a small picture after a change
func road() -> void:
	var R := []; var g: Dictionary = B.ger.r; var gx: float = g.x + g.w / 2; var gy: float = g.y + g.sh; var mx := roundf(gx - 3); var far := gy + 8; var D := []
	for b in V.b: if b.k != "ger": D.append(Vector2(b.r.x + b.r.w / 2, b.r.y - 3 if b.k == "hashaa" else b.r.y + b.r.sh + 1)); far = maxf(far, D[-1].y + 3)
	R.append(Rect2(mx, gy, 6, far - gy))
	for d in D: var a := minf(d.x, mx + 3); var z := maxf(d.x, mx + 3); R.append(Rect2(roundf(a - 2), roundf(d.y - 1), roundf(z - a + 4), 5))
	var o: Rect2 = R[0]; for r in R: o = o.merge(r)
	o = Rect2(o.position.floor() - Vector2(4, 4), Vector2.ZERO).expand(o.end.ceil() + Vector2(4, 4)); var K := minf(5, 2048 / maxf(o.size.x, o.size.y))
	if road_vp: road_vp.queue_free()
	road_vp = SubViewport.new(); road_vp.size = Vector2i((o.size * K).ceil()); road_vp.disable_3d = true; road_vp.render_target_update_mode = SubViewport.UPDATE_ONCE; add_child(road_vp)
	var bk := ColorRect.new(); bk.color = Color.BLACK; bk.size = road_vp.size; road_vp.add_child(bk); var n := Node2D.new(); n.scale = Vector2(K, K); n.position = -o.position * K; road_vp.add_child(n)
	n.draw.connect(func() -> void:
		for t in 6: for r in R: n.draw_rect(r.grow((5 - t) * 0.45 - 0.6), Color(1, 1, 1, 0.2)))
	road_mat.set_shader_parameter("org", o.position); road_mat.set_shader_parameter("sz", o.size)
	RenderingServer.canvas_item_clear(road_rid); img(road_rid, road_vp.get_texture(), o)
	for r in stones.keys():  # small stones and grass under a building or on a road go away
		if R.any(func(q): return q.grow(3).intersects(stones[r])) or V.b.any(func(b): return Rect2(b.r.x, b.r.y, b.r.w, b.r.h).grow(3).intersects(stones[r])):
			RenderingServer.canvas_item_set_visible(r, false); stones.erase(r); for c in cells: cells[c].erase(r)

var _seal: ImageTexture
func seal_tex() -> ImageTexture:
	if _seal == null: _seal = ImageTexture.create_from_image(load("res://w_seal.gd").image(GX.seal))
	return _seal
func reseal() -> void:
	_seal = null; for k in B: if k.begins_with("ger"): raise_b(B[k])
	for e in ents: e.tam()
