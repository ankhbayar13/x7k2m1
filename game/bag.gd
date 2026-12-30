# Цүнх, өмсөх нүд, үзүүлэлт, газар дээрх зүйл. Нэр, тоо нь items.gd. D = demo.gd
# Самбарт тоглоом зогсоно: ойг нууж, хажууд нь тусдаа Жангарыг (doll) урдаас нь харуулна. Зөвхөн хар хувцас (items.gd-д төрхтэй зүйл) дүр дээр харагдана.
extends Node3D
const I := preload("res://items.gd")
const J := preload("res://d3/jangar3d.gd")
const Tex := preload("res://tex.gd")
const Uut := preload("res://uut.gd")
const AT := Vector3(60, 0, 0)          # doll зогсох газар
const BG := Color(0.215, 0.235, 0.285)
const CELL := Vector2(94, 88)
const LENS := 7.6                      # холоос, нарийн өнцгөөр: дүр гажихгүй
const YELLOW := Color(1.0, 0.85, 0.47)
const PICK := "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; " + Tex.HEAD + "uniform vec2 at; uniform vec2 size = vec2(2048., 1024.); uniform float when = 0.;
void fragment(){ vec2 q = (UV - .5) * 1.75; vec4 c = textureLod(tex, (at + clamp(q + .5, .01, .99) * 126.) / size, 0.); c.a *= step(max(abs(q.x), abs(q.y)), .5); if (tex_ok() < .5) c = vec4(.93, .62, .16, step(abs(q.x) + abs(q.y), .42));
	float r = length(UV - .5) * 2.; float g = smoothstep(1., .1, r) * (.62 + .16 * sin(when * 3.5)); ALBEDO = mix(vec3(1., .80, .32), pow(c.rgb, vec3(2.2)), c.a); ALPHA = max(c.a, g * g * 1.3); }"
static func full(n: String) -> String: return I.ITEM[n][3] if I.ITEM[n].size() > 3 else I.ITEM[n][0]
func dress() -> void:   # бүтэн хувцас өмссөн бол Жангарын төрхийг солино (ой, тулаан, самбар дахь дүр)
	var b: Array = I.ITEM[worn.body] if worn.has("body") else []; var l: String = b[4] if b.size() > 4 else "deel"
	for h in [D.hero, doll]: if h.look != l: h.look = l
static var pick_shader: Shader
var D: Node
var open := false
var lvl := {}                  # хувцас -> түвшин (LEVELS)
var page := 0                  # самбарын хуудас: 0 хувцас, 1 чадвар (chadvar.gd)
var worn := {}                 # нүд -> зүйл
var have := {}                 # цүнхэнд: зүйл -> тоо
var fresh := 0                 # хараагүй шинэ зүйл
var lying: Array = []          # газар дээр: [зүйл, node, хугацаа]
var kills := 0
var toast: Array = []          # [зураг, бичвэр, хугацаа]
var card: Array = []           # уутнаас гарсан хувцас дэлгэцэнд: [зүйл, түвшин, мөр, хугацаа, уутны байрлал]
var opening: Array = []        # нээгдэж байгаа уутнууд
var after: Array = []          # [хэдэн секундийн дараа, газар дээрх мөр]: Мөнхийн үг
var note := ""
var diff := {}                 # сүүлийн солилтоор үзүүлэлт хэд өөрчлөгдсөн
var diff_t := 0.0
var clock := 0.0
var doll: Node3D
var disc := MeshInstance3D.new()
var box := StyleBoxFlat.new()
var env_was := Color.BLACK

func _ready() -> void:
	for n in I.START: worn[I.ITEM[n][1]] = n
	doll = J.new(); add_child(doll); doll.set_process(false); doll.position = AT
	for m in doll.part: var a: ShaderMaterial = doll.part[m].material_override; var b: ShaderMaterial = D.hero.part[m].material_override; a.shader = b.shader; if a.next_pass: a.next_pass.shader = b.next_pass.shader   # шэйдэрийг дахин хөрвүүлэхгүй
	var c := CylinderMesh.new(); c.top_radius = 0.27; c.bottom_radius = 0.27; c.height = 0.02; c.radial_segments = 48; disc.mesh = c; disc.position = AT - Vector3(0, 0.012, 0); disc.material_override = D._mat("shader_type spatial; render_mode unshaded; void fragment(){ ALBEDO = vec3(.022, .026, .038); }"); add_child(disc)
	for g in I.GROUND: _lay(g[0], D.field.solve(Vector3(g[1], D.Field.height(g[1], g[2]), g[2])))
	doll.position = D.hero.position; doll.visible = true   # warm() хүртэл нэг удаа зурагдана
func keep() -> Dictionary: return {"worn": worn, "have": have, "lvl": lvl, "fresh": fresh, "kills": kills, "ground": I.GROUND.size(), "lying": lying.map(func(w): return [w[0], snappedf(w[3].x, 0.01), snappedf(w[3].y, 0.01), snappedf(w[3].z, 0.01)] + ([1] if w[1] is Uut and w[1].big else []))}
func restore(d: Dictionary) -> void:
	for w in lying: w[1].queue_free()
	for u in opening: u.queue_free()
	opening.clear(); after = []; card = []
	lying.clear(); worn = {}; have = {}; fresh = int(d.get("fresh", 0)); kills = int(d.get("kills", 0)); var W: Dictionary = d.get("worn", {}); var X: Dictionary = d.get("have", {})
	lvl = {}; var V: Dictionary = d.get("lvl", {}); for n in V: if n in I.LEVELS: lvl[n] = clampi(int(V[n]), 1, 3)
	var was := not d.has("lvl"); var A := {"muruvch": "huyag", "gutal2": "gutal"} if was else {}   # түвшин нэмэгдэхээс өмнөх хадгалалт: үслэг мөрөвч -> хуяг, хөнгөн гутал -> 2-р түвшний гутал
	for s in W: var n: String = A.get(W[s], W[s]); if I.SLOT.has(s) and I.ITEM.has(n): worn[s] = n; if W[s] == "gutal2" and was: lvl.gutal = 2
	for k in X:
		var n: String = A.get(k, k); if not I.ITEM.has(n): continue
		if k == "gutal2" and was: lvl.gutal = 2
		if not n in I.LEVELS: have[n] = int(X[k])
		elif not owns(n): have[n] = 1
	for w in d.get("lying", []):
		var n: String = A.get(w[0], w[0]); if I.ITEM.has(n) and not (was and I.ITEM[n][1] != "" and not A.has(w[0]) and w[0] != "bugui2"): _lay(n, Vector3(w[1], w[2], w[3]), w.size() > 4)   # хуучин ойд газарт хэвтэж байсан хувцас алга болно
	for i in range(maxi(0, int(d.get("ground", 0)) - (4 if was else 0)), I.GROUND.size()): var g: Array = I.GROUND[i]; _lay(g[0], D.field.solve(Vector3(g[1], D.Field.height(g[1], g[2]), g[2])))   # хадгалснаас хойш нэмэгдсэн зүйлс
	dress()
func warm() -> void: doll.position = AT; doll.visible = open; disc.visible = open
func stat(k: String) -> float:
	var s: float = I.BASE[k]
	for w in worn: s += plus(worn[w], k)
	return s + D.chad.bonus(k)
func owns(n: String) -> bool: return have.get(n, 0) > 0 or worn.values().has(n)
func level(n: String) -> int: return int(lvl.get(n, 1)) if n in I.LEVELS else 0   # 0: түвшингүй
func plus(n: String, k: String) -> int: var v: Variant = I.ITEM[n][2].get(k, 0); return int(v[level(n) - 1]) if v is Array else int(v)
func ahead(n: String) -> int: return mini(level(n) + (1 if owns(n) else 0), 3)   # олдвол ямар түвшинтэй болох
func effect(n: String) -> String:
	for k in I.ITEM[n][2]: return "%s +%d" % [I.STAT[k], plus(n, k)]
	return I.USE.get(n, ["Өмсөхгүй"])[0]

# ---- газар дээрх зүйл
func _lay(n: String, p: Vector3, big := false) -> void:   # мангасаас унадаг хувцас үргэлж уутандаа, бусад нь зургаараа
	if n in I.DROP: var u := Uut.new(big); u.base = p; u.position = p; D.field.add_child(u); lying.append([n, u, 0.0, p]); return
	if pick_shader == null: pick_shader = Shader.new(); pick_shader.code = PICK
	var m := ShaderMaterial.new(); m.shader = pick_shader; var P := Tex.pic(n, ahead(n)); m.set_shader_parameter("tex", P[0]); m.set_shader_parameter("at", P[1].position); m.set_shader_parameter("size", P[0].get_size())
	var q := MeshInstance3D.new(); var mesh := QuadMesh.new(); mesh.size = Vector2(0.62, 0.62); q.mesh = mesh; q.material_override = m; q.position = p; D.field.add_child(q); lying.append([n, q, 0.0, p])
func next_() -> String:   # дараа нь юу унах: шинэ хувцас, дараа нь түвшин ахиулах. Газарт авалгүй үлдээснээ давтахгүй
	for up in [false, true]: for n in I.DROP: if owns(n) == up and level(n) < (I.TOP if up else 9) and not lying.any(func(w): return w[0] == n): return n
	return ""
func drop(p: Vector3, big := false) -> void:   # мангас ялсны дараа. p мангасын унасан газар
	kills += 1; var n := next_(); if n == "": return
	var h: Vector3 = D.hero.position; var to := p - h; to.y = 0.0; if to.length() < 0.05: to = Vector3.LEFT
	var best := h; for i in 8:   # Жангараас 0.9 зайд, саадгүй газар
		var q: Vector3 = D.field.solve(h + to.normalized().rotated(Vector3.UP, i * PI / 4) * 0.9); best = q; if q.distance_to(h) > 0.7 and absf(q.y - h.y) < 0.5: break
	_lay(n, best, big); lying[-1].append(true); var a := Vector3(p.x, best.y, p.z); lying[-1][1].from = best + (a - best).limit_length(2.2); say("", "Мангасаас алтан уяатай уут уналаа" if big else "Мангасаас уут уналаа"); D.duu.play("cloth", .7, .8)
func say(n: String, s: String) -> void: toast = [n, s, 2.6]
func quiet() -> bool: return toast.is_empty() and card.is_empty()
func low() -> float: return 114.0 if not card.is_empty() else 106.0 if not toast.is_empty() else 0.0   # дэлгэцийн дээд голын мэдэгдэл хаа хүрч байгаа (D.u() нэгж)
func hush() -> void:   # үзэгдэл эхлэхэд
	toast = []; card = []
	for u in opening: u.queue_free()
	opening.clear()
func step(d: float) -> void:
	clock += d; if not toast.is_empty(): toast[2] -= d; D.ui.queue_redraw(); if toast[2] <= 0.0: toast = []
	var h: Vector3 = D.hero.position + Vector3(0, D.hero.lift, 0); D.field.chest_step(self, h, d)
	for w in lying.duplicate():
		w[2] += d; var o: Vector3 = h - w[3]; var near: bool = w[2] > 0.6 and Vector2(o.x, o.z).length() < 0.48 and o.y > -0.3 and o.y < 0.7
		if w[1] is Uut:
			w[1].tick(d, clock); if near: lying.erase(w); _unpack(w)
			continue
		var q: MeshInstance3D = w[1]; q.position = w[3] + Vector3(0, 0.36 + 0.04 * sin(clock * 2.6 + w[3].x) + 0.5 * maxf(0.0, sin(minf(w[2] * 2.2, 1.0) * PI)), 0); q.rotation.x = -deg_to_rad(D.tilt); q.material_override.set_shader_parameter("when", clock)
		if near: lying.erase(w); q.queue_free(); take(w[0])
	for u in opening.duplicate(): if u.tick(d, clock): opening.erase(u); u.queue_free()
	if not after.is_empty(): after[0] -= d; if after[0] <= 0.0: var w: Array = after[1]; after = []; _ours(w)
	if not card.is_empty(): card[3] += d; D.ui.queue_redraw(); if card[3] > SHOW: card = []
const SHOW := 3.4
func _unpack(w: Array) -> void:   # уут задарна: хувцас нь тэр даруй цүнхэнд орно, зураг, нэр, тоо нь дэлгэцэнд гарна
	var n: String = w[0]; var up := owns(n); take(n); toast = []; card = [n, level(n), "%d-р түвшинд хүрлээ" % level(n) if up else "Шинэ хувцас", 0.0, w[3]]; w[1].start(); opening.append(w[1]); D.duu.play("rope", .7, 1.5); D.duu.play("orb", .8, 1.0, .25); after = [1.5, w]
	for i in 3: D.fx.burst(w[3] + Vector3(0, .25 + .1 * i, 0), Vector3.UP, "ervee", 5, 1.6)

func take(n: String) -> void:   # авах: байгаа хувцас дахин олдвол түвшин нь ахина
	fresh += 1; if n in I.LEVELS and owns(n): lvl[n] = mini(level(n) + 1, 3); say(n, "%s %d-р түвшинд хүрлээ" % [full(n), level(n)]); D.duu.play("orb", .8); return
	have[n] = have.get(n, 0) + 1; say(n, "%s цүнхэнд орлоо" % full(n))
func _ours(w: Array) -> void:   # мангасаас авсан анхны хувцас: Мөнх таньна
	if I.ITEM[w[0]][1] == "" or not w.size() > 4 or D.munkh.state != "follow" or "uur" in D.garalt.seen: return
	D.garalt.seen.append("uur"); D.munkh.bark("Энэ манай нутгийнхны юм! Дээрэмдсэн байна.")

# ---- самбар нээх, хаах
func show_panel(on: bool) -> void:
	open = on; doll.visible = on; disc.visible = on; D.field.visible = not on; D.hero.visible = not on; D.munkh.visible = not on; D.trail.visible = not on; D.foes.show_all(not on)
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.ui.queue_redraw()
	if on: env_was = D.env.background_color; D.env.background_color = BG; D.cam.fov = LENS; turn_page(0); diff = {}; toast = []; idle(0.0)
	else: D.env.background_color = env_was; D.cam.fov = D.FOV; fresh = 0; D._camera(1.0)
func turn_page(i: int) -> void:
	page = i; doll.act_name = ""; doll.armed = i == 1; note = "Дарж өмсөнө. Өмссөнийг дарж тайлна." if i == 0 else D.chad.words(); D.ui.queue_redraw()
func idle(d: float) -> void:   # зогссон үед зөвхөн энэ ажиллана
	var x: float = 94 + 10 + 73; var far: float = 12.0 * D.size.y / 390.0 / un(); var w: float = 2.0 * far * tan(deg_to_rad(LENS) / 2) / D.size.y; var side: float = (D.size.x / 2 - px(Vector2(x, 0)).x) * w; doll.rotation.y = atan2(side, far) * 0.8; doll.step(d)
	var cam: Camera3D = D.cam; var y: float = (px(Vector2(0, 330)).y - D.size.y / 2) * w; cam.position = AT + Vector3(side, y, far); cam.basis = Basis(Vector3.BACK, PI / 2) if D.side else Basis.IDENTITY
	if diff_t > 0.0: diff_t -= d; D.ui.queue_redraw()
	elif not diff.is_empty(): diff = {}; D.ui.queue_redraw()

# ---- байрлал: 764 x 366 нэгжийн самбар дэлгэцийн голд
func un() -> float: return minf(D.size.y / 390.0, D.size.x / (784.0 if D.size.x < D.size.y * 2.0 else 864.0))   # урт дэлгэцэнд камерын хонхороос зай авна
func px(p: Vector2) -> Vector2: return D.size / 2 + (p - Vector2(382, 183)) * un()
func area(r: Rect2) -> Rect2: return Rect2(px(r.position), r.size * un())
func slot_at(i: int) -> Rect2: return Rect2(Vector2(0 if i < 3 else 94 + 166, 42 + (i % 3) * 98), CELL)
func cell_at(i: int) -> Rect2: return Rect2(Vector2(370 + (i % 4) * 100, 124 + (i / 4) * 74), Vector2(94, 70))
const CLOSE := Rect2(726, -4, 44, 44)
const TABS := [Rect2(370, 0, 150, 34), Rect2(528, 0, 150, 34)]
func list() -> Array: return I.ITEM.keys().filter(func(n): return have.get(n, 0) > 0)
func tap(p: Vector2) -> void:
	if area(CLOSE).grow(6 * un()).has_point(p): show_panel(false); return
	for i in 2:
		if not area(TABS[i]).grow(4 * un()).has_point(p): continue
		if page != i: D.duu.play("panel", .6); turn_page(i)
		return
	if page == 1: D.chad.tap_page(p); return
	var k: Array = I.SLOT.keys()
	for i in k.size(): if area(slot_at(i)).grow(3 * un()).has_point(p): take_off(k[i]); return
	var L: Array = list(); for i in L.size(): if area(cell_at(i)).grow(3 * un()).has_point(p): put_on(L[i]); return
func _change(f: Callable) -> void:
	var was := {}; for k in I.STAT: was[k] = stat(k)
	f.call(); diff = {}; for k in I.STAT: if stat(k) != was[k]: diff[k] = int(stat(k) - was[k])
	diff_t = 2.5; D.ui.queue_redraw()
func _give(n: String, c: int) -> void: have[n] = have.get(n, 0) + c; if have[n] <= 0: have.erase(n)
func put_on(n: String) -> void:
	var s: String = I.ITEM[n][1]
	if s == "": note = "%s: %s" % [I.ITEM[n][0], I.USE[n][1] if not "%d" in I.USE[n][1] else I.USE[n][1] % roundi((I.HEAVY - 1.0) * 100.0)]; D.ui.queue_redraw(); return
	_change(func():
		_give(n, -1); if worn.has(s): _give(worn[s], 1)
		worn[s] = n)
	note = "%s өмслөө." % full(n); dress()
func take_off(s: String) -> void:
	if not worn.has(s): note = "%s: цүнхнээсээ дарж өмсөнө." % I.SLOT[s][0]; D.ui.queue_redraw(); return
	var n: String = worn[s]; note = "%s тайллаа." % full(n)
	_change(func():
		_give(n, 1); worn.erase(s)
		if n != "deel" and have.has("deel"): _give("deel", -1); worn[s] = "deel"; note = "%s тайлж, цэнхэр дээлээ өмслөө." % full(n))
	dress()

# ---- зурах
func _t(s: String, p: Vector2, z: float, c := Color(1, 0.97, 0.9)) -> void: D._text(s, px(p), z * un() / D.u(), c)
func _box(ui: Control, r: Rect2, fill: Color, edge: Color, w := 1.5) -> void: box.bg_color = fill; box.border_color = edge; box.set_border_width_all(maxi(1, roundi(w * un()))); box.set_corner_radius_all(roundi(9 * un())); box.anti_aliasing = true; ui.draw_style_box(box, area(r))
func _icon(ui: Control, n: String, r: Rect2, c := Color.WHITE, l := 1) -> void: var P := Tex.pic(n, l); ui.draw_texture_rect_region(P[0], r, P[1], c)
func _cell(ui: Control, r: Rect2, n: String, count: int, on: bool) -> void:
	_box(ui, r, Color(0.33, 0.31, 0.30) if on else Color(0.13, 0.145, 0.18), YELLOW if on else Color(0.55, 0.52, 0.48)); var m := r.get_center().x; var h := r.size.y; var z := h * 0.59; _icon(ui, n, area(Rect2(m - z / 2, r.position.y + 2, z, z)), Color.WHITE, level(n)); _dots(ui, r, level(n)); _t(I.ITEM[n][0], Vector2(m, r.position.y + h * 0.70), 12); _t(effect(n), Vector2(m, r.position.y + h * 0.88), 11, Color(0.72, 0.90, 0.62) if I.ITEM[n][1] != "" else Color(0.78, 0.76, 0.72))
	if count > 1: _t("x%d" % count, Vector2(r.end.x - 14, r.position.y + 12), 13, YELLOW)
func _dots(ui: Control, r: Rect2, l: int) -> void:   # түвшин: 3 цэг, 1-р бүлэгт гурав дахь нь хоосон
	if l > 0: for i in 3: var p := px(r.position + Vector2(10, 11 + i * 11)); ui.draw_circle(p, 4.6 * un(), Color(0.05, 0.05, 0.07)); ui.draw_circle(p, 3.5 * un(), YELLOW if i < l else Color(0.24, 0.25, 0.30))
func draw(ui: Control) -> void:
	for i in 2: _box(ui, TABS[i], Color(0.33, 0.27, 0.16) if page == i else Color(0.14, 0.155, 0.19), YELLOW if page == i else Color(0.42, 0.42, 0.46), 2.0 if page == i else 1.5); _t(["Хувцас", "Чадвар"][i], TABS[i].get_center(), 17, YELLOW if page == i else Color(0.78, 0.77, 0.74))
	_stats(ui); var c := px(CLOSE.get_center()); ui.draw_circle(c, 19 * un(), Color(0.70, 0.20, 0.15)); ui.draw_arc(c, 19 * un(), 0, TAU, 40, YELLOW, 2.5 * un(), true)
	for s in [-1, 1]: ui.draw_line(c + Vector2(-7, -7 * s) * un(), c + Vector2(7, 7 * s) * un(), Color(1, 0.97, 0.9), 3.5 * un(), true)
	_t(note, Vector2(565, 354), 13.5, Color(0.92, 0.89, 0.82))
	if page == 1: D.chad.draw_page(ui); return
	_t("Цүнх", Vector2(565, 111), 16, YELLOW)
	var k: Array = I.SLOT.keys()
	for i in k.size():
		var r := slot_at(i)
		if worn.has(k[i]): _cell(ui, r, worn[k[i]], 1, true)
		else: _box(ui, r, Color(0.13, 0.145, 0.18, 0.75), Color(0.42, 0.42, 0.44)); _icon(ui, I.SLOT[k[i]][1], area(Rect2(r.get_center().x - 26, r.position.y + 3, 52, 52)), Color(0.5, 0.5, 0.55, 0.28)); _t(I.SLOT[k[i]][0], Vector2(r.get_center().x, r.position.y + 68), 12, Color(0.72, 0.71, 0.70))
	var L := list()
	for i in 12:
		if i < L.size(): _cell(ui, cell_at(i), L[i], have[L[i]], false)
		else: _box(ui, cell_at(i), Color(0.13, 0.145, 0.18, 0.55), Color(0.34, 0.35, 0.40))
func _stats(ui: Control) -> void:
	var j := 0
	for s in I.STAT:
		var r := Rect2(370 + j * 100, 42, 94, 56); j += 1; _box(ui, r, Color(0.16, 0.18, 0.225), Color(0.36, 0.38, 0.44)); var m := r.get_center().x; _t(I.STAT[s], Vector2(m, 55), 12.5, Color(0.82, 0.81, 0.78)); _t("%d" % stat(s), Vector2(m, 78), 21)
		if diff.has(s): _t("%+d" % diff[s], Vector2(m + 32, 78), 13, Color(0.55, 0.92, 0.50) if diff[s] > 0 else Color(1, 0.50, 0.40))
func draw_button(ui: Control, p: Vector2, r: float) -> void:
	var k: float = D.u(); _icon(ui, "tsunh", Rect2(p - Vector2(24, 25) * k, Vector2(48, 48) * k)); D._text("Цүнх", p + Vector2(0, r + 10 * k), 13)
	if fresh > 0: var q := p + Vector2(23, -21) * k; ui.draw_circle(q, 11 * k, Color(0.82, 0.20, 0.14)); D._text(str(fresh), q, 13)
func draw_card(ui: Control) -> void:   # уутнаас гарсан хувцас: зураг нь уутнаас хөөрч ирээд, нэр, тоо нь дэлгэгдэнэ
	if card.is_empty() or card[3] < .22: return
	var k: float = D.u(); var c := Vector2(D.size.x / 2, 60 * k); var a := 1.0 - smoothstep(SHOW - .35, SHOW, card[3]); var u := clampf((card[3] - .22) / .42, 0.0, 1.0); u = 1.0 - pow(1.0 - u, 3.0); var v := smoothstep(.50, .75, card[3]); var n: String = card[0]; var name_ := full(n)
	var fx: String = effect(n); var w: float = maxf(D.font.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, int(21 * k)).x, D.font.get_string_size(fx, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * k)).x + 2 * k); w = maxf(w, D.font.get_string_size(card[2], HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 * k)).x) + 14 * k; var full_: float = w + 104 * k
	if v > 0.0: var r := Rect2(c.x - full_ / 2 * v, c.y - 48 * k, full_ * v, 96 * k); box.bg_color = Color(0.10, 0.11, 0.14, 0.90 * a * v); box.border_color = Color(YELLOW, 0.9 * a * v); box.set_border_width_all(maxi(1, int(2 * k))); box.set_corner_radius_all(int(16 * k)); box.anti_aliasing = true; ui.draw_style_box(box, r)
	var from: Vector2 = D.at(card[4] + Vector3(0, .3, 0)) if not D.cam.is_position_behind(card[4]) else c; var seat := c + Vector2(-full_ / 2 + 52 * k, 0) * v; var p := from.lerp(seat, u) - Vector2(0, sin(u * PI) * 40 * k); var z := lerpf(26, lerpf(112, 82, v), u) * k; _icon(ui, n, Rect2(p - Vector2(z, z) / 2, Vector2(z, z)), Color(1, 1, 1, a), maxi(1, card[1]))
	if v > .6: var b := a * (v - .6) / .4; var x: float = c.x - full_ / 2 + 98 * k + (w - 14 * k) / 2; D._text(card[2], Vector2(x, c.y - 26 * k), 14, Color(YELLOW, b)); D._text(name_, Vector2(x, c.y - 1 * k), 21, Color(1, .97, .9, b)); D._text(fx, Vector2(x, c.y + 26 * k), 17, Color(.55, .92, .50, b))
func draw_toast(ui: Control) -> void:
	draw_card(ui)
	if toast.is_empty(): return
	var k: float = D.u(); var a := clampf(toast[2] / 0.4, 0.0, 1.0); var w: float = D.font.get_string_size(toast[1], HORIZONTAL_ALIGNMENT_LEFT, -1, int(16 * k)).x; var c := Vector2(D.size.x / 2, 78 * k); box.bg_color = Color(0.10, 0.11, 0.14, 0.82 * a); box.border_color = Color(YELLOW, 0.8 * a); box.set_border_width_all(maxi(1, int(1.5 * k))); box.set_corner_radius_all(int(20 * k)); ui.draw_style_box(box, Rect2(c.x - w / 2 - 34 * k, c.y - 21 * k, w + 60 * k, 42 * k))
	if toast[0] == "": D._text(toast[1], c, 16, Color(1, 0.97, 0.9, a)); return
	_icon(ui, toast[0], Rect2(c.x - w / 2 - 26 * k, c.y - 18 * k, 36 * k, 36 * k), Color(1, 1, 1, a), ahead(toast[0]) if lying.any(func(q): return q[0] == toast[0]) else maxi(1, level(toast[0]))); D._text(toast[1], c + Vector2(14 * k, 0), 16, Color(1, 0.97, 0.9, a))
