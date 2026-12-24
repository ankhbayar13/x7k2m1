extends RefCounted
# Decorations: tiles, fences, things, plants, stupa, tower. Rules, prices and places of the current game:
# a diamond grid of 16 x 8 units; half the price back when removed; trees under them go and grow again later.
const TW := 16.0; const TH := 8.0; const K := TW / 96.0; const GROW := 720.0
const COST := {tile = 5, fence = 8, prop = 40, plant = 25, stupa = 500, tower = 400}; const MAX := {tile = 4000, fence = 3000, prop = 500, plant = 500, stupa = 300, tower = 300}
const PLANT := ["pBedY", "pBedB", "pBush", "pSpruce", "pBirch", "pBox"]; const SW := {stupa = 14.0, tower = 22.0}
const SH := """shader_type canvas_item;
uniform int sk = 1; uniform float w = 0.5; varying vec4 vc;
void vertex(){ vc = COLOR; }
void fragment(){ vec4 c = texture(TEXTURE, UV);
 if (sk == 2) { if (c.g >= c.r*0.95 && c.g > c.b) c.rgb = min(vec3(1.0), vec3(c.r*0.55+c.g*0.55, c.g*0.84+c.r*0.04, c.b*0.55)); }
 else if (sk == 3) c.rgb = mix(c.rgb, vec3(0.9255,0.949,0.9882), vc.r);
 else if (sk == 0) c.rgb = min(vec3(1.0), vec3(c.r*1.02+0.0157, c.g*1.07+0.0235, c.b));
 COLOR = vec4(c.rgb, c.a * vc.a); }"""
var w; var M := {}; var tex: Texture2D; var mt: ShaderMaterial; var par: Node2D
var t := {}; var e := {}; var o := {}; var s := {}  # cell -> tile; [side, i, j] -> fence; cell -> thing; [x, y, kind] -> 1
var pic := {}; var rows := {}; var stale := {}; var due := {}; var later := []; var gone := {}; var tb := {}; var undo := []; var cur = null; var sec := 0.0
func _init(world) -> void:
	w = world; load("res://wall.gd").pak(); M = load("res://wall.gd").meta; par = w.layer("deco")
	var x := Shader.new(); x.code = SH; mt = ShaderMaterial.new(); mt.shader = x; w.tint_mats.append(mt); w.keep.append(mt)
func ready() -> bool:
	if tex == null and Assets.ask("deco/page.webp"): tex = Assets.tex("deco/page")
	return tex != null
func trial() -> void:
	for a in OS.get_cmdline_user_args(): if a.begins_with("--deco"): load("res://test/deco.gd").fill.call_deferred(self)

# ---- the grid
static func at(c: Vector2i) -> Vector2: return Vector2((c.x - c.y) * TW / 2, (c.x + c.y) * TH / 2)
static func uv(p: Vector2) -> Vector2: return Vector2(p.x / (TW / 2) + p.y / (TH / 2), p.y / (TH / 2) - p.x / (TW / 2)) / 2
static func cell(p: Vector2) -> Vector2i: return Vector2i((uv(p) + Vector2(0.5, 0.5)).floor())
static func edge(p: Vector2) -> Array:  # nearest side of a cell: [side, i, j]
	var g := uv(p); var q := cell(p); var f := g.floor(); return ["A", q.x, int(f.y)] if absf(g.y - f.y - 0.5) <= absf(g.x - f.x - 0.5) else ["B", int(f.x), q.y]
static func mid(q: Array) -> Vector2: return at(Vector2i(q[1], q[2])) + Vector2(-TW / 4 if q[0] == "A" else TW / 4, TH / 4)
func high(c: String) -> float: var q: Array = M.at[c]; return SW[c] * q[3] / q[2]
func spot(c: String, p: Vector2) -> Array: var q := at(cell(p)) + Vector2(0, TH / 4); return [roundi(q.x - SW[c] / 2), roundi(q.y - high(c)), c]
func count(c: String) -> int: return t.size() if c == "tile" else e.size() if c == "fence" else o.size() if c in ["prop", "plant"] else s.keys().filter(func(q): return q[2] == c).size()
func price(c: String) -> int: return roundi(COST[c] * (1 + 0.02 * count(c)) / 10.0) * 10 if c in SW else COST[c]

# ---- may it stand here
func fits(p: Vector2, h: Vector2, nob := false) -> bool:
	return p.x >= 4 and p.x <= w.WW - 4 and p.y >= 50 and p.y <= w.WH - 8 and land(p) and clear(Rect2(p - h, h * 2), nob)
func land(p: Vector2) -> bool: return not w.lock or not w.L.zones.any(func(q): return Rect2(q[0] * w.L.zw, q[1] * w.L.zh, w.L.zw, w.L.zh).has_point(p))
func clear(r: Rect2, nob: bool) -> bool:
	if not nob: for k in w.B: var b: Dictionary = w.B[k].r; if Rect2(b.x, b.y, b.w, b.h).intersects(r): return false
	for q in w.V.ponds + w.V.peaks: if Rect2(q.x, q.y, q.w, q.h).intersects(r): return false
	return true
func ok(c: String, p: Vector2) -> bool:
	if c in ["tile", "prop", "plant"]: return fits(at(cell(p)), Vector2(6, 3), c == "tile")
	if c == "fence": return fits(mid(edge(p)), Vector2(3, 1.5))
	p = at(cell(p)) + Vector2(0, TH / 4); var r := Rect2(p.x - SW[c] / 2, p.y - 8, SW[c], 8)
	if p.x < 4 or p.x > w.WW - 4 or p.y < 50 or p.y > w.WH - 8 or not land(p) or not clear(r, false): return false
	for q in w.V.trees: if Rect2(q[0] + 3, q[1] + 6, 10, w.V.treeH - 6).intersects(r): return false
	return true

# ---- placing, removing, taking back
func begin() -> void:
	ready(); undo.clear(); cur = null; tb.clear()
	for q in w.V.trees: _tb(q)
func _tb(q: Array) -> void:
	var c := Vector2i(int((q[0] + 8) / 32), int((q[1] + w.V.treeH) / 32)); if not tb.has(c): tb[c] = []
	tb[c].append(q)
func open() -> void: cur = {ops = [], g = GS.res.gold}
func shut() -> void:
	if cur != null and cur.ops.size(): cur.dg = GS.res.gold - cur.g; undo.append(cur); if undo.size() > 150: undo.pop_front()
	cur = null
func setv(m: String, k, v) -> void:
	var D: Dictionary = get(m)
	if cur != null: cur.ops.append([m, k, D.get(k)])
	_sv(m, k, v)
func _sv(m: String, k, v) -> void:
	var D: Dictionary = get(m)
	if v == null: D.erase(k)
	else: D[k] = v
	if m == "t": stale[(k.x + k.y) >> 4] = 1
	else: show(m, k)
func back(quiet := false) -> void:
	if undo.is_empty(): GS.say("Буцаах зүйл алга"); return
	var c: Dictionary = undo.pop_back(); c.ops.reverse()
	for q in c.ops:
		if q[0] == "tree": gone.erase(q[1]); w.V.trees.append(q[1]); w.grow(q[1]); _tb(q[1])
		elif q[0] == "seed": gone[q[1]] = 1; later = later.filter(func(x): return x[1] != q[1])
		else: _sv(q[0], q[1], q[2])
	GS.res.gold = maxf(0, GS.res.gold - c.dg); if not quiet: GS.say("Буцаалаа")
func near(q: Array, p: Vector2) -> bool: return absf(q[0] + 8 - p.x) / (TW / 2) + absf(q[1] + w.V.treeH - p.y) / (TH / 2) <= 1.1
func fell(p: Vector2) -> void:
	var c := Vector2i((p / 32).floor())
	for y in 3: for x in 3: for q in tb.get(c + Vector2i(x - 1, y - 1), []).duplicate(): if near(q, p): tb[c + Vector2i(x - 1, y - 1)].erase(q); w.fell(q); gone[q] = 1; if cur != null: cur.ops.append(["tree", q])
func sow(p: Vector2) -> void: for q in gone.keys(): if near(q, p): gone.erase(q); later.append([GS.now() + GROW, q]); if cur != null: cur.ops.append(["seed", q])
func pay(c: int, first: bool) -> bool:
	if GS.res.gold < c: if first: GS.say("Зоос хүрэхгүй байна")
	if GS.res.gold < c: return false
	GS.res.gold -= c; return true
func stop(first: bool, m: String) -> void: if first: GS.say(m)
func wipe(c: String, p: Vector2, first: bool) -> void:
	var b := floorf(COST[c] / 2.0); var q := cell(p)
	if c == "tile": if t.has(q): setv("t", q, null); GS.res.gold += b; sow(at(q))
	if c == "fence": var k := edge(p); if e.has(k): setv("e", k, null); GS.res.gold += b
	if c in ["prop", "plant"] and first and o.has(q): setv("o", q, null); GS.res.gold += b; sow(at(q))
	if c in SW and first:
		var bk = null; var bd := 1e9; var h := high(c)
		for k in s: if k[2] == c and Rect2(k[0] - 2, k[1] - 2, SW[c] + 4, h + 5).has_point(p) and absf(p.y - k[1] - h) < bd: bd = absf(p.y - k[1] - h); bk = k
		if bk != null: setv("s", bk, null); GS.res.gold += b
func put(c: String, it: int, p: Vector2, first: bool) -> void:
	if c in ["prop", "plant"] and not first: return
	if not ok(c, p): stop(first, "Энд тавьж болохгүй"); return
	if c in SW:
		if not first: return
		var k := spot(c, p); if s.has(k): GS.say("Энд аль хэдийн байна"); return
		if count(c) >= MAX[c]: GS.say("Дээд хэмжээнд хүрлээ"); return
		if pay(price(c), true): setv("s", k, 1)
		return
	var m := "t" if c == "tile" else "e" if c == "fence" else "o"; var D: Dictionary = get(m); var k = edge(p) if c == "fence" else cell(p); if D.get(k, -1) == it: return
	if not D.has(k) and D.size() >= MAX[c]: stop(first, "Дээд хэмжээнд хүрлээ"); return
	if not pay(COST[c], first): return
	setv(m, k, it); if c != "fence": fell(at(k))
func plaza(p: Vector2) -> Array:  # 5 x 5 tiles and a fence on two sides
	var c := cell(p); var T := []; var F := []
	for a in range(-2, 3):
		for b in range(-2, 3): T.append([c + Vector2i(a, b), 5 if maxi(absi(a), absi(b)) == 2 else 16 if a == 0 and b == 0 else 10 if posmod(a + b, 2) == 0 else 11])
		F.append(["A", c.x + a, c.y - 3]); F.append(["B", c.x - 3, c.y + a])
	return [T, F]
func square(p: Vector2, fence: int) -> void:
	var P := plaza(p); var T: Array = P[0].filter(func(q): return fits(at(q[0]), Vector2(6, 3), true) and t.get(q[0], -1) != q[1]); var F: Array = P[1].filter(func(q): return fits(mid(q), Vector2(3, 1.5)) and e.get(q, -1) != fence)
	if T.is_empty() and F.is_empty(): GS.say("Энд талбай тавьж болохгүй"); return
	if t.size() + T.size() > MAX.tile or e.size() + F.size() > MAX.fence: GS.say("Дээд хэмжээнд хүрлээ"); return
	var c := T.size() * 5 + F.size() * 8; if GS.res.gold < c: GS.say("Талбайд %d зоос хэрэгтэй" % c); return
	GS.res.gold -= c
	for q in T: setv("t", q[0], q[1]); fell(at(q[0]))
	for q in F: setv("e", q, fence)
	GS.say("Талбай тавилаа: −%d зоос" % c)

# ---- pictures
func weight(m: String, i: int) -> float: return 0.42 if m == "e" else 0.16 if M.props[i].id[0] == "l" else 0.5 if M.props[i].id in PLANT else 0.38
static func src(q: Array) -> Rect2: return Rect2(q[0], q[1], q[2], q[3])
func tile_r(i: int, p: Vector2) -> Rect2: var m: Dictionary = M.tiles[i]; var x: float = TW / m.W; var y: float = 1.6 * TH / m.W; return Rect2(p.x - m.cx * x - 0.15, p.y - m.cy * y - 0.15, m.w * x + 0.3, m.h * y + 0.3)
func fence_x(k: Array, i: int) -> Transform2D:  # leans the picture along the side of the cell
	var m: Dictionary = M.fences[i]; var T := 0.5 if k[0] == "A" else -0.5; var fl: bool = (m.m > 0) != (T > 0); var z: float = TW / 2 * 1.15 / m.w; var h: float = -m.m - T if fl else T - m.m; return Transform2D(Vector2(-z if fl else z, z * h), Vector2(0, z), Vector2.ZERO)
func fence_r(i: int) -> Rect2: var m: Dictionary = M.fences[i]; return Rect2(-m.xc, -m.yc, m.w, m.h)
func prop_r(i: int) -> Rect2: var m: Dictionary = M.props[i]; return Rect2(-m.ax * K, (0.0 if m.k == "tile" else 1.0) - m.ay * K, m.w * K, m.h * K)
func show(m: String, k) -> void:
	var pk := [m, k]; if not ready(): due[pk] = 1; return  # drawn when the pictures are here
	if pic.has(pk): for q in pic[pk]: w.uncell(q[0], q[1]); RenderingServer.free_rid(q[0])
	pic.erase(pk); var D: Dictionary = get(m); if not D.has(k): return
	var i: int = D[k]; var L := []
	if m == "e":
		var p := mid(k) + Vector2(0, 1); var r: RID = w.item(w.ysort, p, mt); var X := fence_x(k, i); X.origin = Vector2(0, -1); RenderingServer.canvas_item_add_set_transform(r, X)
		RenderingServer.canvas_item_add_texture_rect_region(r, fence_r(i), tex.get_rid(), src(M.at["f%d" % i]), Color(weight(m, i), 0, 0), false, false); L = [[r, p]]
	elif m == "o":
		var p := at(k) + Vector2(0, 2); var r: RID = w.item(w.ysort, p, mt); var q := prop_r(i); q.position.y -= 2; RenderingServer.canvas_item_add_texture_rect_region(r, q, tex.get_rid(), src(M.at["p%d" % i]), Color(weight(m, i), 0, 0), false, false); L = [[r, p]]
	else:
		var c: String = k[2]; var h := high(c); var p := Vector2(k[0], k[1] + h); var z: float = SW[c]; var g: RID = w.item(w.ysort, p - Vector2(0, 0.01)); var d: Array = w.V.disc
		RenderingServer.canvas_item_add_texture_rect_region(g, Rect2(z * 0.1, -0.5 - z * 0.8 / 6, z * 0.8, z * 0.8 / 3), Assets.t("trees").get_rid(), src(d), Color(0, 0, 0, 0.22), false, false)
		var r: RID = w.item(w.ysort, p, mt); RenderingServer.canvas_item_add_texture_rect_region(r, Rect2(0, -h, z, h), tex.get_rid(), src(M.at[c]), Color(0.3, 0, 0), false, false); L = [[g, p], [r, p]]
	for q in L: w.celled(q[0], q[1])
	pic[pk] = L
func bake(n: int) -> void:  # 16 rows of tiles are one shape, drawn in one go
	ready(); var L := []; for c in t: if (c.x + c.y) >> 4 == n: L.append(c)
	if rows.has(n): RenderingServer.free_rid(rows[n][0]); rows.erase(n)
	if L.is_empty(): return
	L.sort_custom(func(a, b): return a.x + a.y < b.x + b.y or a.x + a.y == b.x + b.y and a.x < b.x)
	var v := PackedVector2Array(); var u := PackedVector2Array(); var x := PackedInt32Array(); var z := tex.get_size()
	for c in L:
		var r := tile_r(t[c], at(c)); var q := src(M.at["t%d" % t[c]]); var a := q.position / z; var b := q.end / z; var i := v.size()
		v.append_array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]); u.append_array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)]); x.append_array([i, i + 1, i + 2, i, i + 2, i + 3])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = v; A[Mesh.ARRAY_TEX_UV] = u; A[Mesh.ARRAY_INDEX] = x; var ms := ArrayMesh.new(); ms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A, [], {}, Mesh.ARRAY_FLAG_USE_2D_VERTICES)
	var g: RID = w.item(par, Vector2.ZERO, mt); RenderingServer.canvas_item_set_draw_index(g, 1000 + n); RenderingServer.canvas_item_add_mesh(g, ms.get_rid(), Transform2D.IDENTITY, Color(0.62, 0, 0), tex.get_rid()); rows[n] = [g, ms]
func step(dt: float) -> void:
	if (stale.size() or due.size()) and ready():
		for q in due: show(q[0], q[1])
		for n in stale: bake(n)
		due.clear(); stale.clear()
	sec += dt; if sec < 1: return
	sec = 0.0; if later.is_empty() or cur != null: return
	var T := GS.now(); for q in later: if T >= q[0]: w.V.trees.append(q[1]); w.grow(q[1]); if tb.size(): _tb(q[1])
	later = later.filter(func(q): return T < q[0])
