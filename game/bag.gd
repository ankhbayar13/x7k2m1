# Цүнх, өмсөх нүд, үзүүлэлт, газар дээрх зүйл. Нэр, тоо нь items.gd. D = demo.gd
# Самбарт тоглоом зогсоно: ойг нууж, хажууд нь тусдаа Жангарыг (doll) урдаас нь харуулна. Зөвхөн хар хувцас (items.gd-д төрхтэй зүйл) дүр дээр харагдана.
extends Node3D
const I := preload("res://items.gd")
const J := preload("res://d3/jangar3d.gd")
const Tex := preload("res://tex.gd")
const Uut := preload("res://uut.gd")
const Win := preload("res://tsonh.gd")
const AT := Vector3(60, 0, 0)          # doll зогсох газар
const BG := Color(0.215, 0.235, 0.285)
const LENS := 7.6                      # холоос, нарийн өнцгөөр: дүр гажихгүй
const YELLOW := Color(1.0, 0.85, 0.47)
const HAND := 1.15                    # уутанд ийм ойртоход нээж болно (м)
const SAY := "Нээх"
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
var neu: Array = []            # «Шинэ» тэмдэгтэй зүйлс: самбарыг хаахад арилна
var pick := ""                 # самбарт сонгосон нүд ("head"...) эсвэл цүнхний зүйл: алтаар гэрэлтэнэ
var win: Node3D                # цонхны зураг, байрлал, бичиг (tsonh.gd)
var lying: Array = []          # газар дээр: [зүйл, node, хугацаа]
var kills := 0
var toast: Array = []          # [зураг, бичвэр, хугацаа]
var card: Array = []           # уутнаас гарсан хувцас дэлгэцэнд: [зүйл, түвшин, мөр, хугацаа, уутны байрлал]
var opening: Array = []        # нээгдэж байгаа уутнууд
var hand: Array = []           # яг одоо дарж нээж болох уут (lying-ийн мөр)
var hand_at := -99             # hand хамгийн сүүлд аль кадрт шалгагдсан: тулаан, үзэгдлийн үед өөрөө хүчингүй болно
var after: Array = []          # [хэдэн секундийн дараа, газар дээрх мөр]: Мөнхийн үг
var note := ""
var diff := {}                 # сүүлийн солилтоор үзүүлэлт хэд өөрчлөгдсөн
var diff_t := 0.0
var clock := 0.0
var doll: Node3D
var box := StyleBoxFlat.new()
var env_was := Color.BLACK

func _ready() -> void:
	for n in I.START: worn[I.ITEM[n][1]] = n
	doll = J.new(); add_child(doll); doll.set_process(false); doll.position = AT
	for m in doll.part: var a: ShaderMaterial = doll.part[m].material_override; var b: ShaderMaterial = D.hero.part[m].material_override; a.shader = b.shader; if a.next_pass: a.next_pass.shader = b.next_pass.shader   # шэйдэрийг дахин хөрвүүлэхгүй
	win = Win.new(); win.B = self; add_child(win)
	for g in I.GROUND: _lay(g[0], D.field.solve(Vector3(g[1], D.Field.height(g[1], g[2]), g[2])))
	doll.position = D.hero.position; doll.visible = true   # warm() хүртэл нэг удаа зурагдана
func keep() -> Dictionary: return {"worn": worn, "have": have, "lvl": lvl, "fresh": fresh, "neu": neu, "kills": kills, "ground": I.GROUND.size(), "lying": lying.map(func(w): return [w[0], snappedf(w[3].x, 0.01), snappedf(w[3].y, 0.01), snappedf(w[3].z, 0.01)] + ([1] if w[1] is Uut and w[1].big else []))}
func restore(d: Dictionary) -> void:
	for w in lying: w[1].queue_free()
	for u in opening: u.queue_free()
	opening.clear(); after = []; card = []
	lying.clear(); hand = []; worn = {}; have = {}; fresh = int(d.get("fresh", 0)); neu = d.get("neu", []).filter(func(n): return I.ITEM.has(n)); kills = int(d.get("kills", 0)); var W: Dictionary = d.get("worn", {}); var X: Dictionary = d.get("have", {})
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
func warm() -> void: doll.position = AT; doll.visible = open; win.show_(open)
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
	_lay(n, best, big); lying[-1].append(true); var a := Vector3(p.x, best.y, p.z); lying[-1][1].from = best + (a - best).limit_length(2.2); if D.zaa.first("w:uut" + ("_" if big else "")): say("", "Мангасаас алтан уяатай уут уналаа" if big else "Мангасаас уут уналаа")

# ---- уутыг дарж нээнэ (эзэн 2027-01-01). demo.gd using(), buttons(): ойртоход «Нээх» дүрс, компьютер дээр E; уутыг өөрийг нь дарж бас болно
func use() -> String: return SAY if not hand.is_empty() and Engine.get_process_frames() - hand_at < 3 else ""
func pressed() -> void: if use() != "": var w := hand; hand = []; lying.erase(w); _unpack(w)
func touch(p: Vector2) -> bool:   # дэлгэцийн p дээр яг нээж болох уут байна уу. Цохиж, дарж гүйлгэж байхад үгүй
	if use() == "" or D.gap < .35 or D.calm < 1.0 or D.cam.is_position_behind(hand[3]): return false
	return D.at(hand[3] + Vector3(0, .2, 0)).distance_to(p) < 34.0 * D.u()
func _reach(h: Vector3) -> void:   # аль уутанд гар хүрэх вэ. Дөнгөж унасан, эсвэл тоглогч товч дарж гүйлгэж байвал түр хүлээнэ: санамсаргүй нээгдэхгүй
	var best := HAND; var w: Array = []
	for q in lying:
		if not q[1] is Uut or q[2] < Uut.HOP + .5: continue
		var o: Vector3 = h - q[3]; var l := Vector2(o.x, o.z).length() - (.2 if is_same(q, hand) else 0.0)
		if l < best and absf(o.y) < .7: best = l; w = q
	if w.is_empty() or not is_same(w, hand) and (D.calm < .8 or D.idle < .35): hand = []
	elif not is_same(w, hand): hand = w; D.ui.queue_redraw()
	hand_at = Engine.get_process_frames(); for q in lying: if q[1] is Uut: q[1].near = is_same(q, hand)
func _landed(w: Array) -> void:   # уут газарт буулаа
	D.duu.play("uut_buuh", 1.0, .84 if w[1].big else 1.0); D.fx.dust(w[3], 5, .7, 1)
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
			var t0: float = w[1].t; w[1].tick(d, clock); if w[1].from != Vector3.INF and t0 < Uut.HOP and w[1].t >= Uut.HOP: _landed(w)
			continue
		var q: MeshInstance3D = w[1]; q.position = w[3] + Vector3(0, 0.36 + 0.04 * sin(clock * 2.6 + w[3].x) + 0.5 * maxf(0.0, sin(minf(w[2] * 2.2, 1.0) * PI)), 0); q.rotation.x = -deg_to_rad(D.tilt); q.material_override.set_shader_parameter("when", clock)
		if near: lying.erase(w); q.queue_free(); take(w[0])
	_reach(h)
	for u in opening.duplicate(): if u.tick(d, clock): opening.erase(u); u.queue_free()
	if not after.is_empty(): after[0] -= d; if after[0] <= 0.0: var w: Array = after[1]; after = []; _ours(w)
	if not card.is_empty(): card[3] += d; D.ui.queue_redraw(); if card[3] > SHOW: card = []
const SHOW := 3.4
func _unpack(w: Array) -> void:   # уут задарна: хувцас нь тэр даруй цүнхэнд орно, зураг, нэр, тоо нь дэлгэцэнд гарна
	var n: String = w[0]; var up := owns(n); take(n); toast = []; card = [n, level(n), "%d-р түвшинд хүрлээ" % level(n) if up else "Шинэ хувцас", 0.0, w[3]]; w[1].start(); opening.append(w[1]); D.duu.play("uut_neeh", 1.0, .92 if w[1].big else 1.0); after = [1.5, w]
	for i in 3: D.fx.burst(w[3] + Vector3(0, .25 + .1 * i, 0), Vector3.UP, "ervee", 5, 1.6)

func take(n: String) -> void:   # авах: байгаа хувцас дахин олдвол түвшин нь ахина
	fresh += 1; if not n in neu: neu.append(n)
	if n in I.LEVELS and owns(n): lvl[n] = mini(level(n) + 1, 3); say(n, "%s %d-р түвшинд хүрлээ" % [full(n), level(n)]); D.duu.play("orb", .8); return
	have[n] = have.get(n, 0) + 1; say(n, "%s цүнхэнд орлоо" % full(n))
func _ours(w: Array) -> void:   # мангасаас авсан анхны хувцас: Мөнх таньна
	if I.ITEM[w[0]][1] == "" or not w.size() > 4 or D.munkh.state != "follow" or "uur" in D.garalt.seen: return
	D.garalt.seen.append("uur"); D.munkh.bark("Энэ манай нутгийнхны юм! Дээрэмдсэн байна.")

# ---- самбар нээх, хаах
func show_panel(on: bool) -> void:
	open = on; doll.visible = on; win.show_(on); D.field.visible = not on; D.hero.visible = not on; D.munkh.visible = not on; D.trail.visible = not on; D.foes.show_all(not on)
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.ui.queue_redraw()
	if on: env_was = D.env.background_color; D.env.background_color = BG; D.cam.fov = LENS; pick = ""; turn_page(0); diff = {}; toast = []; idle(0.0)
	else: D.env.background_color = env_was; D.cam.fov = D.FOV; fresh = 0; neu = []; D._camera(1.0)
func turn_page(i: int) -> void:
	page = i; win.turn(i); doll.act_name = ""; doll.armed = i == 1; pick = ""; note = "Дарж өмсөнө. Өмссөнийг дарж тайлна." if i == 0 else D.chad.words(); D.ui.queue_redraw()
	if i == 1: D.chad.first()
func idle(d: float) -> void:   # зогссон үед зөвхөн энэ ажиллана
	win.stand(AT, LENS, d)
	if diff_t > 0.0: diff_t -= d; D.ui.queue_redraw()
	elif not diff.is_empty(): diff = {}; D.ui.queue_redraw()

# ---- байрлал: эзний зургийн цэгээр (tsonh.gd), зураг дэлгэцийн голд
func un() -> float: return win.un()
func px(p: Vector2) -> Vector2: return win.px(p)
func area(r: Rect2) -> Rect2: return win.area(r)
func slot_at(i: int) -> Rect2: return Win.SLOT[i]
func cell_at(i: int) -> Rect2: return Rect2(Win.COL[i % 4], Win.ROW[i / 4][0], 163, Win.ROW[i / 4][1])
const CLOSE := Rect2(1565, 5, 94, 94)
const TABS := [Rect2(896, 33, 342, 96), Rect2(1244, 33, 306, 96)]
func list() -> Array: return I.ITEM.keys().filter(func(n): return have.get(n, 0) > 0)
func tap(p: Vector2) -> void:
	if area(CLOSE).grow(6 * un()).has_point(p): show_panel(false); return
	for i in 2:
		if not area(TABS[i]).grow(4 * un()).has_point(p): continue
		if page != i: D.duu.play("panel", .6); turn_page(i)
		return
	if page == 1: D.chad.tap_page(p); return
	var k: Array = I.SLOT.keys()
	for i in k.size(): if area(slot_at(i)).grow(9 * un()).has_point(p): take_off(k[i]); return
	var L: Array = list(); for i in L.size(): if area(cell_at(i)).grow(7 * un()).has_point(p): put_on(L[i]); return
func better(n: String) -> bool:   # өмсвөл аль нэг үзүүлэлт өсөж, нэг нь ч буурахгүй
	var s: String = I.ITEM[n][1]; if s == "": return false
	var up := false
	for k in I.STAT:
		var c: int = plus(n, k) - (plus(worn[s], k) if worn.has(s) else 0); if c < 0: return false
		up = up or c > 0
	return up
func _change(f: Callable) -> void:
	var was := {}; for k in I.STAT: was[k] = stat(k)
	f.call(); diff = {}; for k in I.STAT: if stat(k) != was[k]: diff[k] = int(stat(k) - was[k])
	diff_t = 2.5; D.ui.queue_redraw()
func _give(n: String, c: int) -> void: have[n] = have.get(n, 0) + c; if have[n] <= 0: have.erase(n)
func put_on(n: String) -> void:
	var s: String = I.ITEM[n][1]
	pick = s if s != "" else n; if s == "": note = "%s: %s" % [I.ITEM[n][0], I.USE[n][1] if not "%d" in I.USE[n][1] else I.USE[n][1] % roundi((I.HEAVY - 1.0) * 100.0)]; D.ui.queue_redraw(); return
	_change(func():
		_give(n, -1); if worn.has(s): _give(worn[s], 1)
		worn[s] = n)
	note = "%s өмслөө." % full(n); dress()
func take_off(s: String) -> void:
	pick = s; if not worn.has(s): note = "%s: цүнхнээсээ дарж өмсөнө." % I.SLOT[s][0]; D.ui.queue_redraw(); return
	var n: String = worn[s]; note = "%s тайллаа." % full(n)
	_change(func():
		_give(n, 1); worn.erase(s)
		if n != "deel" and have.has("deel"): _give("deel", -1); worn[s] = "deel"; note = "%s тайлж, цэнхэр дээлээ өмслөө." % full(n))
	dress()

# ---- зурах
func _icon(ui: Control, n: String, r: Rect2, c := Color.WHITE, l := 1) -> void: var P := Tex.pic(n, l); ui.draw_texture_rect_region(P[0], r, P[1], c)
func draw(ui: Control) -> void:
	if not win.ready_(): win.frames()
	for i in 2: win.t(["Хувцас", "Чадвар"][i], Win.TAB[page][i], 17 if page == i else 15.5, Color(1, .90, .60) if page == i else Color(.80, .68, .54))
	_stats(); win.t(note, Vector2(1252, 856), 12, Win.CREAM, 550)
	if page == 1: D.chad.draw_page(ui); return
	win.t("Цүнх", Vector2(1248, 351), 15.5, Color(1, .90, .60)); var k: Array = I.SLOT.keys()
	for i in k.size(): _slot(slot_at(i), k[i])
	var L := list(); for i in mini(L.size(), 12): _cell(cell_at(i), L[i])
func _slot(r: Rect2, s: String) -> void:   # өмссөн хувцас
	var c := r.get_center().x; if pick == s: win.lit(r, 1.0 + clampf(diff_t - 1.7, 0.0, .8))
	if not worn.has(s): win.pic(I.SLOT[s][1], Vector2(c, r.position.y + 76), 112, 1, Color(.75, .75, .85, .22)); win.t(I.SLOT[s][0], Vector2(c, r.end.y - 36), 12, Color(.72, .68, .62), 176); return
	var n: String = worn[s]; win.pic(n, Vector2(c + (8 if level(n) > 0 else 0), r.position.y + 74), 126, level(n)); win.dots(r, level(n)); win.t(I.ITEM[n][0], Vector2(c, r.end.y - 48), 12, Win.CREAM, 166); win.t(effect(n), Vector2(c, r.end.y - 20), 11.5, Win.GREEN, 164)
	if n in neu: win.tag(Vector2(r.end.x - 34, r.position.y + 14))
func _cell(r: Rect2, n: String) -> void:   # цүнхэнд байгаа зүйл
	var c := r.get_center().x; var h := r.size.y; var z := h - 54; var wear: bool = I.ITEM[n][1] != ""; if pick == n: win.lit(r)
	win.pic(n, Vector2(c + (13 if n in neu else 0), r.position.y + z / 2 + 3), z, maxi(1, level(n))); win.t(I.ITEM[n][0], Vector2(c, r.end.y - 42), 11, Win.CREAM, 148); win.t(effect(n), Vector2(c, r.end.y - 17), 10.5, Win.GREEN if wear else Win.DIM, 146)
	if have[n] > 1: win.t("x%d" % have[n], Vector2(r.end.x - 26, r.position.y + 21), 12.5, Win.GOLD)
	if better(n): win.arrow(Vector2(r.end.x - 17, r.position.y + 17))
	if n in neu: win.tag(Vector2(r.position.x + 34, r.position.y + 10))
func _stats() -> void:
	var j := 0
	for s in I.STAT:
		var x: float = Win.STAT[j]; j += 1; win.icon(s, Vector2(x, 181), 58); win.t(I.STAT[s], Vector2(x, 222), 11.5, Win.CREAM, 164); var g: bool = diff.has(s); var v := "%d" % stat(s)
		if not g: win.t(v, Vector2(x, 262), 18); continue
		var w: float = win.t(v, Vector2(x - 24, 262), 18); win.t("%+d" % diff[s], Vector2(x - 24 + w / 2 + 8, 262), 15, Win.GREEN if diff[s] > 0 else Color(1, .48, .38), 80, -1.0)
func draw_button(ui: Control, p: Vector2, r: float, own := false) -> void:
	var k: float = D.u(); if not own: _icon(ui, "tsunh", Rect2(p - Vector2(24, 25) * k, Vector2(48, 48) * k))
	if not own: D._text("Цүнх", p + Vector2(0, r + 8 * k), 12)   # дүрстэй үед нэрийг tovch.gd бичнэ
	if fresh > 0: var q := p + Vector2(.72, -.68) * r; ui.draw_circle(q, 9 * k, Color(0.82, 0.20, 0.14)); D._text(str(fresh), q, 12)
func draw_card(ui: Control) -> void:   # уутнаас гарсан хувцас: зураг нь уутнаас хөөрч ирээд, нэр, тоо нь дэлгэгдэнэ
	if card.is_empty() or card[3] < .22: return
	var k: float = D.u(); var c := Vector2(D.size.x / 2, 60 * k); var a := 1.0 - smoothstep(SHOW - .35, SHOW, card[3]); var u := clampf((card[3] - .22) / .42, 0.0, 1.0); u = 1.0 - pow(1.0 - u, 3.0); var v := smoothstep(.50, .75, card[3]); var n: String = card[0]; var name_ := full(n)
	var fx: String = effect(n); var w: float = maxf(D.font.get_string_size(name_, HORIZONTAL_ALIGNMENT_LEFT, -1, int(21 * k)).x, D.font.get_string_size(fx, HORIZONTAL_ALIGNMENT_LEFT, -1, int(17 * k)).x + 2 * k); w = maxf(w, D.font.get_string_size(card[2], HORIZONTAL_ALIGNMENT_LEFT, -1, int(14 * k)).x) + 14 * k; var full_: float = w + 104 * k
	if v > 0.0: var r := Rect2(c.x - full_ / 2 * v, c.y - 48 * k, full_ * v, 96 * k); D.bi.soft(ui, r, Color(D.bi.DARK, .84), a * v); D.bi.line(ui, r.position, r.size.x, .85 * a * v)
	var from: Vector2 = D.at(card[4] + Vector3(0, .3, 0)) if not D.cam.is_position_behind(card[4]) else c; var seat := c + Vector2(-full_ / 2 + 52 * k, 0) * v; var p := from.lerp(seat, u) - Vector2(0, sin(u * PI) * 40 * k); var z := lerpf(26, lerpf(112, 82, v), u) * k; _icon(ui, n, Rect2(p - Vector2(z, z) / 2, Vector2(z, z)), Color(1, 1, 1, a), maxi(1, card[1]))
	if v > .6: var b := a * (v - .6) / .4; var x: float = c.x - full_ / 2 + 98 * k + (w - 14 * k) / 2; D._text(card[2], Vector2(x, c.y - 26 * k), 14, Color(YELLOW, b)); D._text(name_, Vector2(x, c.y - 1 * k), 21, Color(1, .97, .9, b)); D._text(fx, Vector2(x, c.y + 26 * k), 17, Color(.55, .92, .50, b))
func draw_toast(ui: Control) -> void:
	draw_card(ui)
	if toast.is_empty(): return
	var k: float = D.u(); var a := clampf(toast[2] / 0.4, 0.0, 1.0); var w: float = D.bi.wide(toast[1], 16); var c := Vector2(D.size.x / 2, 78 * k); D.bi.soft(ui, Rect2(c.x - w / 2 - 34 * k, c.y - 21 * k, w + 60 * k, 42 * k), Color(D.bi.DARK, .76), a)
	if toast[0] == "": D._text(toast[1], c, 16, Color(1, 0.97, 0.9, a)); return
	_icon(ui, toast[0], Rect2(c.x - w / 2 - 26 * k, c.y - 18 * k, 36 * k, 36 * k), Color(1, 1, 1, a), ahead(toast[0]) if lying.any(func(q): return q[0] == toast[0]) else maxi(1, level(toast[0]))); D._text(toast[1], c + Vector2(14 * k, 0), 16, Color(1, 0.97, 0.9, a))
