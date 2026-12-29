# Оньсого 8 «Ээжийн исгэрээ» (docs/ZOHIOL.txt): намгийн дөрвөн цэцэг ая гаргана, сонсоод ижил дарааллаар дарна: 3, 4, 5 дуу. Мэлхий вааглаж худал цэцэг анивчуулна. D = demo.gd
# Байр field.gd SWAMP. TUNE нь ээжийн ая: цэцгийн дугаар 0 хойд (цэнхэр), 1 зүүн (шар), 2 баруун (ягаан), 3 урд (нил). Дуугүй утсанд ч гэрэл, тоогоор нь болно
extends "res://nutag.gd"
const Toad := preload("res://foe_melhii.gd")
const TALK := [["hush", "", {"j": "wow", "m": "wow"}, ""], ["m", "Энэ ая… Энэ чинь ээжийн исгэрээ!", {"m": "happy", "j": "wow"}, "chest"], ["j", "Ээж чинь энд ирж байсан юм уу?", {"j": "calm", "m": "wow"}, "open"], ["m", "Магадгүй ээжид ой өөрөө заасан юм.", {"m": "smile", "j": "smile"}, "self"]]
const TUNE := [1, 0, 2, 3, 2]
const POS := [Vector2(0, -1.22), Vector2(-1.42, -.05), Vector2(1.42, -.05), Vector2(0, 1.08)]
const TONE := [1.0, .749, 1.122, .841]
const TINT := [Vector3(.42, .78, 1.35), Vector3(1.35, 1.02, .30), Vector3(1.35, .48, .66), Vector3(.86, .52, 1.30)]
const GLOW := [Color(.45, .80, 1.0), Color(1.0, .82, .30), Color(1.0, .50, .66), Color(.78, .52, 1.0)]
const FALSE := [[], [[1, 3]], [[0, 1], [3, 0]]]   # үе бүрд: [хэддүгээр дууны дараа, худал цэцэг]
var stem: Array = []; var petal: Array = []; var core: Array = []; var halo: Array = []; var toad: Node3D; var pond := MeshInstance3D.new()
var lit := [0.0, 0.0, 0.0, 0.0]; var fake := [0.0, 0.0, 0.0, 0.0]; var open_ := [.35, .35, .35, .35]; var num := {}
var round_ := 0; var phase := "wait"; var pt := 0.0; var idx := 0; var got := 0; var queue: Array = []

func _ready() -> void:
	N = 3; var f: Node3D = D.field; _pond()
	for i in 4:
		var o := kit_("ts_ish", null, .005); o.position = foot(i); o.scale = Vector3(1.0, .82, 1.0); stem.append(o); var P := []
		for k in 7: var q := kit_("ts_del_n", o); q.scale = Vector3(1.25, 1.35, 1.25); P.append(q)
		petal.append(P); var g := kit_("ts_gol_n", o); g.position.y = .70; g.scale = Vector3.ONE * 1.25; core.append(g)
		var h := MeshInstance3D.new(); var z := QuadMesh.new(); z.size = Vector2(1.9, 1.9); h.mesh = z; h.position = foot(i) + Vector3(0, .72, .15); h.material_override = D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 0.; uniform vec3 c = vec3(1.); void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); } void fragment(){ float r = length(UV - .5) * 2.; float a = max(0., 1. - r); ALBEDO = c * a * a * k; }"); h.material_override.set_shader_parameter("c", GLOW[i]); f.add_child(h); halo.append(h); kin.append(h)
		f._block(F.SWAMP + POS[i], .24, 99.0)
	for q in [Vector3(-.7, 1.1, .7), Vector3(.75, 1.0, 1.9), Vector3(-2.0, .75, .3), Vector3(2.05, .8, 2.4), Vector3(.72, -.95, 4.0), Vector3(-.85, -1.2, 5.0), Vector3(.1, -.05, 1.0)]: var l := kit_("navch_us", null, .004); l.position = at(F.SWAMP + Vector2(q.x, q.y)) + Vector3(0, .045, 0); l.rotation.y = q.z; l.scale = Vector3.ONE * (1.1 + .3 * sin(q.z * 3.0))
	toad = Toad.new(); f.add_child(toad); toad.position = at(F.SWAMP + Vector2(2.55, -1.55)); toad.rotation.y = -.75; toad.scale = Vector3.ONE * .72; toad.play("idle"); kin.append(toad)
	_memory(F.SWAMP + Vector2(-3.7, -.75)); _petals(0.0)
func foot(i: int) -> Vector3: return at(F.SWAMP + POS[i])
func head(i: int) -> Vector3: return foot(i) + Vector3(0, .72, .05)
func center() -> Vector2: return F.SWAMP
func goal_at() -> Vector3: return at(F.SWAMP + Vector2(-1.0, 2.2))
func _pond() -> void:
	var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var n := 40
	for j in 9: for i in n: var a := i * TAU / n; var r := j / 8.0; var p := F.SWAMP + Vector2(cos(a) * 3.0, sin(a) * 2.35) * r; V.append(Vector3(p.x, F.base(p.x, p.y) + .030, p.y)); U.append(Vector2(cos(a), sin(a)) * r); if j < 8: var k := j * n + i; var m := j * n + (i + 1) % n; I.append_array([k, m, k + n, m, m + n, k + n])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var g := ArrayMesh.new(); g.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); pond.mesh = g; D.field.add_child(pond); kin.append(pond)
	pond.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform vec4 l = vec4(0.); void fragment(){ vec2 p = UV; float a0 = atan(p.y, p.x); float r = length(p) + .05 * sin(a0 * 3. + 1.) + .035 * sin(a0 * 7.); float w = sin(p.x * 13. + TIME * .8 + sin(p.y * 9.)) * sin(p.y * 15. - TIME * .6); vec3 c = mix(vec3(.055, .17, .20), vec3(.10, .30, .32), smoothstep(-.4, 1., w)); c += vec3(.30, .45, .45) * smoothstep(.93, .99, w); c = mix(c, vec3(.42, .60, .56), smoothstep(.80, .90, r) * .35);
	vec2 q = p * vec2(3., 2.35); c += vec3(.25, .55, .9) * l.x * exp(-3. * length(q - vec2(0., -1.0))) + vec3(1., .75, .2) * l.y * exp(-3. * length(q - vec2(-1.42, .2))) + vec3(1., .35, .5) * l.z * exp(-3. * length(q - vec2(1.42, .2))) + vec3(.7, .4, 1.) * l.w * exp(-3. * length(q - vec2(0., 1.35))); ALBEDO = c; ALPHA = .88 * (1. - smoothstep(.90, .98, r)); }"); pond.material_override.render_priority = -1
func _petals(d: float) -> void:   # нээгдэх, гэрэлтэх
	var W := Vector4(lit[0], lit[1], lit[2], lit[3])
	for i in 4:
		lit[i] = maxf(0.0, lit[i] - d * 1.9); fake[i] = maxf(0.0, fake[i] - d * 2.4); var want: float = .42 + .06 * sin(st * 1.7 + i) + .65 * lit[i]; if done and scene != "mem": want = .95
		open_[i] = lerpf(open_[i], want, 1.0 - exp(-d * 12.0)); var e: float = open_[i]; var c: Vector3 = TINT[i].lerp(Vector3(.40, .62, .22), minf(1.0, fake[i] * 1.6)); var hot: bool = scene == "puzzle" and (D.pad.keys and phase == "in" and i == cur or fails >= 4 and phase == "in" and i == TUNE[got])
		for k in 7: var q: Node3D = petal[i][k]; q.transform = Transform3D(Basis(Vector3.UP, k * TAU / 7) * Basis(Vector3.RIGHT, .10 + 1.05 * e), Vector3(0, .66, 0) + Basis(Vector3.UP, k * TAU / 7) * Vector3(0, 0, .06)).scaled_local(Vector3(1.25, 1.35, 1.25)); paint(q, .45 * lit[i] + (.12 + .08 * sin(st * 7.0) if hot else 0.0), c * (1.0 if k % 2 == 0 else .90))
		core[i].scale = Vector3.ONE * (1.2 + .5 * lit[i]); paint(core[i], .6 * lit[i]); halo[i].material_override.set_shader_parameter("k", .55 * lit[i] + (.12 if done else 0.0)); stem[i].rotation = Vector3(.05 * sin(st * 1.3 + i), 0, .06 * sin(st * 1.1 + i * 2.0) + .10 * lit[i] * sin(st * 18.0))
	pond.material_override.set_shader_parameter("l", W)
func ring(i: int, k := 1.0) -> void:
	lit[i] = 1.0; D.duu.play("note", k, TONE[i]); for n in 5: D.fx.add("star" if D.fx.KIND.has("star") else "leaf", head(i) + Vector3(randf_range(-.2, .2), .1, randf_range(-.2, .2)), Vector3(randf_range(-.5, .5), randf_range(.5, 1.2), randf_range(-.3, .3)), .7)

func step(d: float) -> void:
	if not watch(): return
	st += d; _petals(d); toad.visible = not done and not D.ehlel.beaten("melhii"); if toad.visible: toad.step(d)
	if not ready_(): return
	if far_(F.SWAMP) < 3.3 and not seen.has("talk"): seen.talk = true; begin("talk", TALK)
func use() -> String: return "Цэцгүүд" if seen.has("talk") and ready_() and far_(F.SWAMP) < 3.4 else ""
func pressed() -> void: play_()
func play_() -> void: round_ = 0; got = 0; cur = 1; queue = []; num = {}; begin("puzzle", []); say("Аяыг сонсоод цэцгүүдийг ижил дарааллаар дарна. Чимээгүй… сонс."); _sing(1.3)

# ---- оньсого
func many() -> int: return 3 + round_
func gap_() -> float: return .62 if fails < 2 else .95
func _sing(wait := .8) -> void:   # ая тоглох дараалал: [хугацаа, цэцэг, худал уу, дэс дугаар]
	phase = "show"; pt = 0.0; got = 0; num = {}; queue = []; var a := wait
	for i in many():
		queue.append([a, TUNE[i], false, i + 1]); a += gap_()
		for w in FALSE[round_]: if w[0] == i: queue.append([a + .06, w[1], true, 0]); a += gap_() * .95
	queue.append([a + .1, -1, false, 0])
func hit(i: int) -> void:
	if phase != "in" or scene != "puzzle": return
	cur = i
	if i != TUNE[got]:
		lit[i] = .5; fails += 1; phase = "bad"; pt = 0.0; D.duu.play("wrong", .8); D.munkh.body.face.mood = "doubt"; num = {}
		say(["Өөр юм байна. Дахиад сонсъё.", "Удаан сонсъё. Дугаарыг нь ч хар.", "Мэлхийн дуу худлаа шүү. Ногоон анивчсаныг нь тоохгүй.", "Дараагийн цэцэг нь өөрөө гэрэлтэнэ. Түүнийг дага."][mini(fails - 1, 3)]); return
	ring(i); got += 1; num[i] = [got, st]
	if got == many(): phase = "good"; pt = 0.0; doc = ""
func hear() -> void: if phase == "in": _sing(.3)
func hear_box() -> Rect2: var k: float = D.u(); return Rect2(26 * k, D.size.y - 146 * k, 118 * k, 48 * k)
func input(ev: InputEvent) -> void:
	if scene != "puzzle": super(ev); return
	if ev is InputEventScreenTouch and ev.pressed:
		var p: Vector2 = D.to_l(ev.position); if D.munkh.skip_box().grow(8 * D.u()).has_point(p): _quit(); return
		if hear_box().grow(6 * D.u()).has_point(p): hear(); return
		var i := close_to(p, range(4).map(func(j): return head(j) - Vector3(0, .15, 0)), 74.0); if i >= 0: hit(i)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_ESCAPE: _quit(); return
		var k := key_of(ev); if ev.keycode - KEY_1 in range(4): hit(ev.keycode - KEY_1); return
		if k in ["up", "left", "right", "down"]: hit(["up", "left", "right", "down"].find(k))
		elif k in ["back", "ok"] or ev.keycode == KEY_R: hear()
func _quit() -> void: phase = "wait"; doc = ""; queue = []; num = {}; finish()
func draw(ui: Control) -> void:
	super(ui); if scene != "puzzle": return
	if phase == "in": pill(ui, hear_box(), "Сонсох")
	var k: float = D.u(); var n := many(); for i in n: var p := Vector2(D.size.x / 2 + (i - (n - 1) / 2.0) * 24 * k, 30 * k); ui.draw_circle(p, 9 * k, Color(.09, .08, .09, .8)); ui.draw_circle(p, 6.5 * k, GLOW[TUNE[i]] if i < got and phase != "show" else Color(.5, .5, .55, .7))
	for i in num: var w: Array = num[i]; if st - w[1] < 1.1: D._text(str(w[0]), D.at(head(i) + Vector3(0, .52, 0)), 26, YELLOW)
	if D.pad.keys and phase == "in": for i in 4: D._text(["↑", "←", "→", "↓"][i], D.at(foot(i) + Vector3(0, -.10, .35)), 18, YELLOW)

func stage(d: float) -> void:
	if scene != "talk" or line > 0: pass
	_petals(d); toad.visible = not D.ehlel.beaten("melhii"); toad.step(d)
	if scene == "mem": super(d); return
	doc_t += d; pt += d; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var c := at(F.SWAMP); var a := at(F.SWAMP + Vector2(-2.15, 2.0)); var b := at(F.SWAMP + Vector2(2.25, 1.95)); if scene == "talk": a = at(F.SWAMP + Vector2(-.75, 2.75)); b = at(F.SWAMP + Vector2(.35, 2.75))
	var chat: bool = scene == "talk" and line > 0; go(H, a, yaw_to(a, c) if not chat else yaw_to(a, b) + 25.0, d, 2.0); go(B, b, yaw_to(b, c) if not chat else yaw_to(b, a) - 25.0, d, 2.1); nod(H, Vector3(4, 0, 0), d); nod(B, Vector3(2, 0, 0), d)
	if scene == "talk" and line == 0:   # салхинд бүгд дуугарна
		for i in 4: if D.duu.up("wind%d" % i, st, .6 + .42 * i): ring(TUNE[i], .8)
	if scene == "all":
		for i in 4: if D.duu.up("all%d" % i, st, .2 + .10 * i): ring(i, .9)
		for i in 5: if D.duu.up("song%d" % i, st, 1.2 + .30 * i): ring(TUNE[i], .8)
		B.face.mood = "happy"; H.face.mood = "smile"; if st > 3.2: remember([])
	if scene != "puzzle": return
	read_(6.0 if phase == "show" else 3.0)
	match phase:
		"show":
			while not queue.is_empty() and pt >= queue[0][0]:
				var w: Array = queue.pop_front(); if w[1] < 0: phase = "in"; pt = 0.0; got = 0; num = {}; if doc.begins_with("Аяыг") or doc == "": say("Одоо чи тогло.")
				elif w[2]: fake[w[1]] = 1.0; toad.play("croak"); D.duu.play("croak", .9)
				else: ring(w[1]); if fails >= 2: num[w[1]] = [w[3], st]
		"bad": if pt > 1.5: _sing(.5)
		"good":
			if pt > .7 and round_ == 2: doc = ""; D.duu.play("done", .8); begin("all", [])
			elif pt > .9: round_ += 1; say(["", "Зөв! Одоо арай урт нь. Мэлхий вааглавал битгий тоо.", "Сүүлчийнх нь. Ээж үүнийг ингэж төгсгөдөг байсан."][round_]); _sing(1.4)
func view() -> Array:
	var c := at(F.SWAMP); var wide_: bool = D.size.x > D.size.y * 1.7
	match scene:
		"mem": return mem_view()
		"talk": return [c + Vector3(0, .5, .2), 7.0 - .35 * minf(st, 4.0), 0.0, 20.0, 2.0] if line == 0 else ([D.munkh.body.position + Vector3(-.12, .62, 0), 2.8, -22.0, 6.0] if L_()[0] == "m" else [D.hero.position + Vector3(.08, .78, 0), 2.8, 24.0, 5.0])
		"puzzle": return [c + Vector3(0, .42, .10), 5.6 if wide_ else 6.8, 0.0, 36.0, 2.6]
	return [c + Vector3(0, .55, 0), 5.0, 0.0, 22.0, 2.2]
func closed(n: String) -> void:
	if n == "talk": play_(); return
	if n == "all": remember([]); return
	super(n)
