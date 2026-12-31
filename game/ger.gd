# Оньсого 2 «Анчны гэр» (docs/ZOHIOL.txt): хөмөрсөн 6 зүйлийг ёсоор нь байранд нь тавина. Дараа нь гал дүрэлзэж, авдраас аавын зураг гарна. D = demo.gd
# Байрлал field.gd GER, гарцын ороонго VINE; загвар env/nuudel.glb. Зүйлийг чирнэ, эсвэл дараад байр руу нь дарна; гараар: сум, Enter. Хоёр буруудсан зүйлийн байр өөрөө гялалзана
extends "res://scene.gd"
const Amitan := preload("res://amitan.gd")
const ITEMS := ["emeel", "hazaar", "num", "suuu", "ayaga", "avdar"]
const NAME := {"emeel": "Эмээл", "hazaar": "Хазаар", "num": "Нум", "suuu": "Саалийн сав", "ayaga": "Аяга, шанага", "avdar": "Авдар"}
const MEMO := {"emeel": "Аав ирээд эмээлээ үүдний баруун талд буулгадаг.", "hazaar": "Хазаар эмээлээсээ хол байдаггүй. Гэхдээ үүдэнд биш.", "num": "Нумаа аав баруун ханад, хойморт ойр өлгөдөг. Би хүрдэггүй байлаа.", "suuu": "Ээж саасан сүүгээ оруулаад, үүдний зүүн талд тавьдаг.", "ayaga": "Аяга шанага зүүн талд, галынхаа яг тушаа байдаг.", "avdar": "Авдар үүднийхээ өөдөөс харж зогсдог."}
# байр (гэрийн төвөөс, +z нь хаалга, -x нь баруун тал): сүүлийнх нь хоосон үлдэх
const SLOT := [Vector2(-1.06, .74), Vector2(-1.30, -.04), Vector2(-1.02, -.80), Vector2(1.06, .74), Vector2(1.28, -.04), Vector2(0, -1.24), Vector2(1.02, -.80)]
const MESS := [Vector2(.60, -.36), Vector2(.16, .92), Vector2(.70, .36), Vector2(-.66, -.42), Vector2(-.56, .40), Vector2(-.04, -.74)]
const FACE := {"emeel": 90.0, "hazaar": 90.0, "num": 55.0, "suuu": 0.0, "ayaga": -90.0, "avdar": 0.0}
const FELL := {"emeel": Vector3(0, 40, 62), "hazaar": Vector3(74, 20, 0), "num": Vector3(-78, 65, 0), "suuu": Vector3(0, 30, -84), "ayaga": Vector3(0, 24, 160), "avdar": Vector3(0, 24, 0)}
const LIFT := {"emeel": .13, "hazaar": .06, "num": .10, "suuu": .15, "ayaga": .20, "avdar": 0.0}
const TALK := [["hush", "", {"m": "sad", "j": "calm"}, ""], ["m", "…Би ингэж орхихгүй.", {"m": "sad", "j": "kind"}, ""], ["m", "Ээж ирэхэд гэр нь гэр шигээ байх ёстой.", {"m": "bold", "j": "kind"}, "self"]]
const MAP := [["m", "Аавын зураг!", {"m": "wow", "j": "smile"}, ""], ["m", "Голын цаана нэг хавцал байна. Хүмүүсийг тийш нь л авч явсан байж таарна.", {"m": "bold", "j": "bold"}, "point"]]
const BYE := [["hush", "", {"m": "calm", "j": "calm"}, ""], ["m", "Удахгүй ирнэ ээ.", {"m": "happy", "j": "kind"}, ""],
	["hush", "", {"m": "wow", "j": "calm"}, ""],                     # Мөнхийн ямаа гэрийн цаанаас гарч ирнэ
	["m", "Ямаа минь! Чи нуугдаж чадсан юм уу!", {"m": "happy", "j": "smile"}, "cheer"],
	["m", "Ганцаараа бүү үлд. Биднийг дагаад яв.", {"m": "smile", "j": "smile"}, "point"]]
const PEN := [Vector2(-2.5, .1), Vector2(-1.35, 2.75)]                 # ямаа: гэрийн цаана, дараа нь Мөнхийн дэргэд
var pet: Node3D
var done := false; var seen := {}; var fails := 0; var miss := {}
var home: Node3D; var inside: Node3D; var fire: MeshInstance3D; var map_: Node3D; var lid: Node3D; var item := {}; var rest := {}; var ring: Array = []; var vine: Array = []; var lock: Array = []
var held := ""; var finger := -1; var moved := 0.0; var down := Vector2.ZERO; var spot := -1; var blaze := 0.0; var fly := {}; var parted := 0.0; var told := 0.0

func g(q: Vector2, y := 0.0) -> Vector3: return at(F.GER) + Vector3(q.x, y, q.y)
func _ready() -> void:
	var f: Node3D = D.field; var M := mesh_of("nuudel"); home = f._prop(M.ger, at(F.GER), "step", f); inside = f._prop(M.ger_in, at(F.GER), "step", f); inside.visible = false; f.soft(home, .22); f.soft(inside, .28)
	for i in 14: f._block(F.GER + Vector2.from_angle(i * TAU / 14) * 1.42, .36, 9.0, false)
	f._block(F.GER, 1.2, 9.0, false)
	var t := thing("tulga", inside); t.position = Vector3(0, .03, 0); lid = Node3D.new()
	for n in ITEMS: item[n] = thing(n, inside)
	item.avdar.add_child(lid); lid.position = Vector3(0, .31, -.16); var q := thing("avdar_t", lid); q.name = "t"; map_ = thing("zurag", inside, "nuudel", .003); map_.visible = false
	fire = MeshInstance3D.new(); var fq := QuadMesh.new(); fq.size = Vector2(.50, .74); fq.center_offset = Vector3(0, .37, 0); fire.mesh = fq; fire.material_override = D.tseej.flame; fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; inside.add_child(fire); fire.position = Vector3(0, .10, .10); fire.visible = false
	var sh: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled; uniform vec4 c = vec4(1.); uniform float k = 1.; void fragment(){ vec2 p = UV * 2. - 1.; float r = length(p); float w = fwidth(r) + .01; float a = atan(p.y, p.x); float e = smoothstep(.94 + w, .94, r) * smoothstep(.80 - w, .80, r) * mix(1., step(0., sin(a * 12. + TIME * 1.5)), .75); ALBEDO = c.rgb; ALPHA = c.a * k * max(e, .22 * smoothstep(.86, .80, r)); }")
	for i in SLOT.size(): var n := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(.54, .54); n.mesh = p; n.material_override = sh.duplicate(); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; inside.add_child(n); n.position = Vector3(SLOT[i].x, .06, SLOT[i].y); n.visible = false; ring.append(n)
	for i in 2: var v: Node3D = f._prop(D.road.part["hana%d" % i], at(F.VINE) + Vector3(0, 0, -.5), "fern2", f); v.rotation.y = PI / 2; vine.append(v)
	for x in [-1.05, -.55, 0.0, .55, 1.05]: f._block(F.VINE + Vector2(x, -.5), .34, 99.0, false); f.solid[-1].append("lock"); lock.append(f.solid[-1])
	pet = Amitan.make("yamaa"); f.add_child(pet); pet.visible = false
	_mess()
func _mess() -> void:
	rest = {}; for i in 6: _put(ITEMS[i], MESS[i], true)
	lid.rotation.x = -.5; item.avdar.rotation_degrees.y = 24.0
func _put(n: String, p: Vector2, fell: bool) -> void:
	var o: Node3D = item[n]; o.position = Vector3(p.x, .04 + (LIFT[n] if fell else 0.0), p.y); o.rotation_degrees = FELL[n] if fell else Vector3(0, FACE[n], 0)
	if n == "avdar": lid.rotation.x = -.5 if fell else 0.0
func _tidy() -> void: for i in 6: rest[ITEMS[i]] = i; _put(ITEMS[i], SLOT[i], false)
func keep() -> Dictionary: return {"done": done, "seen": seen, "rest": rest}
func restore(d: Dictionary) -> void:
	done = d.get("done", false); seen = d.get("seen", {}); _mess(); var r: Dictionary = d.get("rest", {}); for n in r: if item.has(n) and int(r[n]) == ITEMS.find(n): rest[n] = int(r[n]); _put(n, SLOT[rest[n]], false)
	parted = 0.0; for s in lock: s[1] = .34
	if done: _tidy(); _open()
func old(j: Dictionary) -> void: if j.get("parts", {}).get("quest", {}).get("won", {}).has("boss") or D.hero.position.z < F.VINE.y: done = true; seen.go = true; _tidy(); _open()
func _open() -> void: parted = 1.0; for s in lock: s[1] = -1.0
func left() -> Array: return ITEMS.filter(func(n): return not rest.has(n))
func goal_at() -> Vector3: return g(Vector2(0, 1.9))

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	told = maxf(0.0, told - d); home.visible = far_(F.GER) < 21.0; var near: bool = far_(F.VINE) < 19.0
	for i in 2: vine[i].visible = near and parted < 1.0; vine[i].position.y = at(F.VINE).y - 2.4 * parted
	pet.visible = home.visible and done and (scene == "bye" or not D.gol.met or D.gol.done)   # голоос наана үлдсэн, эсвэл буцаж ирээд гэрээ сахиж байна
	if pet.visible and scene != "bye":
		if pet.goal.distance_to(g(PEN[1])) > 2.0: pet.position = g(PEN[1]); pet.goal = pet.position; pet.rotation_degrees.y = 70.0
		pet.graze = lerpf(pet.graze, 1.0, 1.0 - exp(-d)); pet.gaze_ = Vector2.ZERO; pet.live(d, .8)
	if done and parted < 1.0 and (parted > 0.0 or far_(F.VINE) < 3.4):
		if parted == 0.0: D.duu.play("leaf", .9, .8)
		parted = minf(1.0, parted + d / .9); if parted >= 1.0: _open()
	if not idle_() or D.hero.busy() or not pair() or done: return
	if far_(F.VINE + Vector2(0, -.2)) < 1.3 and told <= 0.0: told = 7.0; D.bag.say("", "Ороонго замыг хаажээ. Эхлээд Мөнхийн гэрт ор")
	if not seen.has("in") and far_(F.GER + Vector2(0, 2.1)) < 1.5: seen["in"] = true; begin("in", TALK)
func use() -> String: return "Гэрт ор" if not done and seen.has("in") and idle_() and pair() and far_(F.GER + Vector2(0, 2.1)) < 1.5 else ""
func pressed() -> void: play_()
func play_() -> void:
	begin("puzzle", []); held = ""; finger = -1; spot = -1; fly = {}; say("Зүйл бүрийг өмнөх шигээ байранд нь тавья. Аль нэгийг нь ав." if not D.pad.keys else "Сумаар зүйлээ сонгоод Enter дар. Дараа нь байрыг нь сонгоно."); cur = 0

# ---- оньсого
func _hold(n: String) -> void:
	if held == n: return
	held = n; spot = -1; D.duu.play("pickup", .6); say(MEMO[n])
func _try(i: int) -> void:   # held-ийг i байранд
	var n := held; held = ""; spot = -1; if n == "" or i < 0: return
	if i == ITEMS.find(n):
		rest[n] = i; _put(n, SLOT[i], false); fly[n] = 0.0; miss.erase(n); D.duu.play("step_wood", .9); D.munkh.body.face.mood = "happy"
		if left().is_empty(): doc = ""; begin("fire", [])
		else: say(["Яг тэнд!", "Тийм ээ, тэнд байсан.", "Одоо гэр шиг болж байна."][rest.size() % 3])
	else:
		fails += 1; miss[n] = miss.get(n, 0) + 1; D.duu.play("wrong", .7); D.munkh.body.face.mood = "doubt"; _put(n, MESS[ITEMS.find(n)], true)
		say("Энд нэг хоосон зай байдаг байсан. Миний ор." if i == 6 else Yaria.text("Үгүй ээ, энд биш байсан.") + " " + Yaria.text(MEMO[n]))
func _slot_at(p: Vector2) -> int: return close_to(p, range(7).map(func(i): return null if rest.values().has(i) else g(SLOT[i], .12)), 46.0)
func _item_at(p: Vector2) -> int: return close_to(p, ITEMS.map(func(n): return null if rest.has(n) else item[n].global_position + Vector3(0, .12, 0)), 44.0)
func input(ev: InputEvent) -> void:
	if scene != "puzzle": super(ev); return
	if ev is InputEventScreenTouch:
		var p: Vector2 = D.to_l(ev.position)
		if ev.pressed:
			if D.munkh.skip_box().grow(8 * D.u()).has_point(p): leave_(); return
			if finger >= 0: return
			var s := _slot_at(p); var i := _item_at(p)
			if held != "" and s >= 0 and (i < 0 or ITEMS[i] == held or D.at(g(SLOT[s], .12)).distance_to(p) < D.at(item[ITEMS[i]].global_position).distance_to(p)): _try(s); return
			if i >= 0: _hold(ITEMS[i]); finger = ev.index; moved = 0.0; down = p
			elif held != "": _put(held, MESS[ITEMS.find(held)], true); held = ""
		elif ev.index == finger:
			finger = -1
			if held != "" and moved > 14.0 * D.u():
				var s := _slot_at(p); if s >= 0: _try(s)
				else: _put(held, MESS[ITEMS.find(held)], true)
	elif ev is InputEventScreenDrag and ev.index == finger and held != "":
		var p: Vector2 = D.to_l(ev.position); moved = maxf(moved, p.distance_to(down)); if moved > 10.0 * D.u(): var w := on_floor(p, at(F.GER).y + .25) - at(F.GER); var q := Vector2(w.x, w.z).limit_length(1.5); item[held].position = Vector3(q.x, .30, q.y); item[held].rotation_degrees = Vector3(0, FACE[held], 0); spot = _slot_at(p)
	elif ev is InputEventKey and ev.pressed:
		if ev.keycode == KEY_ESCAPE:
			if held != "": _put(held, MESS[ITEMS.find(held)], true); held = ""
			else: leave_()
			return
		var k := key_of(ev); var L := left(); if L.is_empty() or ev.echo: return
		if held == "":
			if k in ["left", "right", "up", "down"]: cur = posmod(cur + (1 if k in ["right", "down"] else -1), L.size()); D.duu.play("tick", .5); say(NAME[L[cur]] + ".")
			elif k == "ok": cur = posmod(cur, L.size()); _hold(L[cur]); spot = _next(6, 1)
		elif k == "ok": _try(spot); cur = 0
		elif k == "back": _put(held, MESS[ITEMS.find(held)], true); held = ""
		elif k != "": spot = _next(spot, 1 if k in ["right", "up"] else -1); D.duu.play("tick", .5)
func _next(i: int, s: int) -> int:   # чөлөөтэй байруудыг дараалж (баруун талаас цагийн зүүний дагуу)
	var O := [0, 1, 2, 5, 6, 4, 3]; var a := O.find(i); for n in 7: a = posmod(a + s, 7); if not rest.values().has(O[a]): return O[a]
	return i
func leave_() -> void:
	if held != "": _put(held, MESS[ITEMS.find(held)], true)
	held = ""; doc = ""; finish()

# ---- үзэгдэл
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var within: bool = scene in ["in", "puzzle", "fire", "map"]; home.visible = not within; inside.visible = within; fire.visible = blaze > 0.0; fire.scale = Vector3.ONE * (maxf(blaze, .01) * (1.0 + .05 * sin(st * 13.0)))
	var a := g(Vector2(-.36, 1.98)); var b := g(Vector2(.36, 1.90)); if scene == "bye": a = g(Vector2(-.55, 3.1)); b = g(Vector2(.10, 2.30 if line < 1 else 2.35)); _goat(d)
	var ya := yaw_to(a, g(Vector2.ZERO)); var yb := yaw_to(b, g(Vector2.ZERO)); if scene == "map": yb = 215.0
	if scene == "bye" and line >= 2: yb = yaw_to(b, pet.position); a = g(Vector2(.75, 3.05)); ya = yb
	go(H, a, ya if scene != "bye" else yaw_to(a, b if line < 2 else pet.position), d, 1.8); go(B, b, yb, d, 1.8); nod(H, Vector3(6, 0, 0), d); nod(B, Vector3(8 if scene in ["in", "puzzle"] else -4, 0, 0), d)
	for n in fly.keys(): fly[n] += d / .45; var e: float = fly[n]; item[n].scale = Vector3.ONE * (1.0 + .16 * sin(minf(e, 1.0) * PI)); paint(item[n], .7 * maxf(0.0, 1.0 - e)); if e >= 1.0: fly.erase(n)
	for i in 7: ring[i].visible = scene == "puzzle" and not rest.values().has(i) and (held != "" or i < 0)
	match scene:
		"puzzle":
			var L := left(); for n in L:
				var on_: bool = n == held or held == "" and D.pad.keys and L[posmod(cur, L.size())] == n; paint(item[n], (.16 + .10 * sin(st * 6.0)) if on_ else 0.0); if n == held and finger < 0: item[n].position.y = lerpf(item[n].position.y, .04 + LIFT[n] + .16 + .02 * sin(st * 4.0), 1.0 - exp(-d * 9.0))
			if held != "": for i in 7:
				var good: bool = miss.get(held, 0) >= 2 and i == ITEMS.find(held); var m: ShaderMaterial = ring[i].material_override; m.set_shader_parameter("c", Color(1.0, .78, .26) if good or i == spot else Color(.92, .94, 1.0)); m.set_shader_parameter("k", (.75 + .25 * sin(st * 7.0)) if good or i == spot else .62); ring[i].scale = Vector3.ONE * (1.14 if i == spot else 1.0)
		"fire":
			if D.duu.up("gerfire", st, .5): D.duu.play("orb", .8, .7)
			if D.duu.up("gerlid", st, 1.9): D.duu.play("chest", .9)
			if st > .5: blaze = minf(1.0, blaze + d * 1.6)
			if st > 1.9: lid.rotation.x = -1.9 * smoothstep(1.9, 2.6, st)
			if st > 2.5: map_.visible = true; var k := smoothstep(2.5, 3.4, st); map_.position = item.avdar.position + Vector3(0, .25 + .50 * k, .16 + .30 * k); map_.rotation_degrees = Vector3(38, 0, 0); map_.scale = Vector3.ONE * (.35 + .75 * k)
			if st > 3.7: begin("map", MAP)
func _goat(d: float) -> void:
	pet.visible = line >= 2; pet.graze = 0.0; if line < 2: pet.position = g(PEN[0]); pet.goal = pet.position; pet.rotation_degrees.y = 0.0; return
	pet.goal = g(PEN[1]); pet.live(d, 1.25); if pet.off() < .1: pet.gaze_ = pet.gaze_.lerp(Vector2(24, -10), 1.0 - exp(-d * 3.0)); pet.rotation.y = lerp_angle(pet.rotation.y, deg_to_rad(105.0), 1.0 - exp(-d * 4.0))
func view() -> Array:
	var c := at(F.GER)
	if scene == "bye" and line >= 2: return [g(Vector2(-.75, 2.55), .50), 3.5, -14.0, 10.0]
	match scene:
		"in": return [c + Vector3(0, .30, .30), 5.0 - .3 * minf(st, 3.0), 0.0, 40.0, 2.2] if line == 0 else [D.munkh.body.position + Vector3(-.12, .58, 0), 2.7, 152.0, 6.0]
		"puzzle": return [c + Vector3(0, .02, .36), 7.3 if D.size.x > D.size.y * 1.7 else 9.2, 0.0, 54.0, 2.6]
		"fire": return [c + Vector3(0, .25, -.15), 4.0, 0.0, 44.0, 2.4] if st < 1.7 else [c + Vector3(0, .50, -1.0), 2.7, 0.0, 38.0, 2.4]
		"map": return [map_.global_position + Vector3(0, -.05, 0), 1.85, 0.0, 50.0, 3.0] if line != 1 or t < 0.0 else [map_.global_position + Vector3(.02, -.02, 0), 1.70, 0.0, 50.0, 3.0]
	return [g(Vector2(.05, 2.4), .78), 4.6, 26.0, 8.0] if line == 0 else [D.munkh.body.position + Vector3(0, .62, 0), 2.7, 76.0, 5.0]
func draw(ui: Control) -> void:
	super(ui); if scene != "puzzle": return
	for q in [["Баруун тал", Vector3(-2.35, .3, 0)], ["Зүүн тал", Vector3(2.35, .3, 0)], ["Хоймор", Vector3(0, .98, -1.72)], ["Үүд", Vector3(0, 0, 1.36)]]:
		var p: Vector2 = D.at(at(F.GER) + q[1]); if doc != "": p.y = minf(p.y, strip_box().position.y - 14 * D.u())   # доод зурвасны ард орохгүй
		D._text(q[0], p, 14, Color(1, .90, .62))
func quit_word() -> String: return "Гарах" if scene == "puzzle" else "Алгасах"
func started(_l: Array) -> void: quiet = 2.2 if scene != "bye" or line < 2 else 2.8; if scene == "map": D.duu.play("page", .6)
func closed(n: String) -> void:
	doc = ""; veil = 0.0
	match n:
		"in": play_(); return
		"fire", "map": lid.rotation.x = -1.9; done = true; blaze = 1.0; map_.visible = false; begin("bye", BYE); return
		"bye": seen.go = true; D.bag.say("", "Гол гатлаад хавцал руу яв")
	home.visible = true; inside.visible = false; D.munkh.body.face.mood = "happy"; leave()
