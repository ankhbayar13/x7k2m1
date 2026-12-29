# Оньсого 5 «Овоо» (docs/ZOHIOL.txt): хээтэй гурван чулууг доороос нь газар, ус, тэнгэр гэж өрөөд, овоог нар зөв гурав тойрно. Буруу тийш тойрвол манан өтгөрч эхнээсээ. D = demo.gd
# Байр field.gd OVOO5. Чулуун дээр дарахад овоо дээр гарна, овоон дээрх хамгийн дээд чулууг дарвал буцаж бууна. Тойрох нь ердийн хэсэх үед: step()
extends "res://nutag.gd"
const TALK := [["hush", "", {"j": "sad", "m": "sad"}, ""], ["m", "Хэн ингэдэг байна аа…", {"m": "sad", "j": "calm"}, "self"], ["j", "Ёсыг нь мэдэхгүй хүн. Эсвэл айдаг хүн.", {"j": "calm", "m": "wow"}, "open"]]
const BED := [Vector2(.95, 1.72), Vector2(-1.02, 1.66), Vector2(-.02, 1.95)]   # газар, ус, тэнгэр: газарт тархсан байр
const Y := [.40, .77, 1.14]
const NAME := ["Уултай чулуу", "Долгионтой чулуу", "Үүлтэй чулуу"]
const TOP := 1.32
const ROUND := 3
var stone: Array = []; var top: Node3D; var hadag: Node3D; var arrow: Array = []
var pile: Array = []; var fly := {}; var check := -1.0; var stacked := false; var set_ := 0.0; var ang := INF; var acc := 0.0; var peak := 0.0; var wrong := 0; var murk := 0.0; var glow_ := 0.0; var puffs := 0

func _ready() -> void:
	N = 0; kit_("ov_base", null, .006).position = at(F.OVOO5); for i in 3: stone.append(kit_("ov_%d" % i, null, .006))
	top = kit_("ov_top", null, .006); hadag = D.field._prop(mesh_of("nutag").hadag, Vector3.ZERO, "ovoo", D.field); kin.append(hadag); D.field._block(F.OVOO5, .95, 99.0)
	for i in 8:
		var a := i * TAU / 8; var q := MeshInstance3D.new(); var m := QuadMesh.new(); m.size = Vector2(.62, .46); m.orientation = PlaneMesh.FACE_Y; q.mesh = m; q.position = at(F.OVOO5 + Vector2(sin(a), -cos(a)) * 1.75) + Vector3(0, .05, 0); q.rotation.y = -a; D.field.add_child(q); arrow.append(q); kin.append(q)
		q.material_override = D._mat("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; uniform float k = 0.; uniform float o = 0.; void fragment(){ float x = UV.x * 3. - TIME * 1.2; vec2 p = vec2(fract(UV.x * 2.) , abs(UV.y - .5) * 2.); float d = abs(p.x + p.y * .55 - .72); float a = (1. - smoothstep(.10, .20, d)) * smoothstep(1., .8, p.y) * smoothstep(0., .12, UV.x) * smoothstep(1., .88, UV.x); ALBEDO = vec3(1., .84, .42); ALPHA = a * k * (.55 + .45 * sin(TIME * 5. - o)); }"); q.material_override.set_shader_parameter("o", a * 3.0)
	_memory(F.OVOO5 + Vector2(3.3, -1.9)); _lay()
func center() -> Vector2: return F.OVOO5
func goal_at() -> Vector3: return at(F.OVOO5 + Vector2(0, 1.4))
func words() -> String: return "Нурсан овоог зас" if not stacked else "Овоог нар зөв гурав тойр  %d/3" % rounds()
func rounds() -> int: return clampi(int(acc / TAU), 0, ROUND)
func keep() -> Dictionary: var d := super(); d.stacked = stacked; return d
func restore(d: Dictionary) -> void: stacked = d.get("stacked", false) or d.get("done", false); acc = 0.0; peak = 0.0; ang = INF; wrong = 0; murk = 0.0; pile = [0, 1, 2] if stacked else []; fly = {}; check = -1.0; set_ = 1.0 if stacked else 0.0; super(d)
func bed(i: int) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(-.34, [.35, -.30, .05][i], [.10, -.12, .05][i])), at(F.OVOO5 + BED[i]) + Vector3(0, .15, 0))
func nest(j: int) -> Transform3D: return Transform3D(Basis.from_euler(Vector3(0, [.06, -.08, .04][j], 0)), at(F.OVOO5) + Vector3(0, Y[j], 0))
func _lay() -> void:
	if stone.is_empty(): return
	for i in 3: stone[i].transform = nest(pile.find(i)) if i in pile else bed(i)
	_crown()
func _crown() -> void:   # орой, хадаг: унасан байраас овоон дээр
	var c := at(F.OVOO5); var e := smoothstep(0.0, 1.0, set_); var a := Transform3D(Basis.from_euler(Vector3(-1.35, .5, .15)), at(F.OVOO5 + Vector2(-1.78, .55)) + Vector3(0, .20, 0)); var b := Transform3D(Basis.IDENTITY, c + Vector3(0, TOP, 0)); top.transform = a.interpolate_with(b, e); top.position.y += .7 * sin(e * PI)
	hadag.transform = top.transform if e > .5 else Transform3D(Basis.from_euler(Vector3(-PI / 2 + .06, .9, 0)).scaled(Vector3(1, 1, .4)), at(F.OVOO5 + Vector2(-.70, 1.95)) + Vector3(-.45, .05, .35))

# ---- хэсэх үед
func step(d: float) -> void:
	var near := watch(); for q in arrow: q.visible = near and stacked and not done
	if murk > 0.0: murk = maxf(0.0, murk - d / 5.0); D.field.reach = 1.0 - .80 * smoothstep(0.0, .5, murk)
	if not near or done: return
	if stacked: _walk(d); return
	if not ready_(): return
	if far_(F.OVOO5) < 2.9 and D.tseej.done and not seen.has("talk"): seen.talk = true; begin("talk", TALK)
func _walk(d: float) -> void:   # нар зөв тойрсон өнцөг
	var h := Vector2(D.hero.position.x, D.hero.position.z) - F.OVOO5; var r := h.length(); var g := 1.0 if wrong >= 2 else 0.0; for q in arrow: q.material_override.set_shader_parameter("k", g)
	if r > 3.4 or D.fight or D.f3.on: ang = INF; return
	var a := atan2(h.x, -h.y); if ang == INF: ang = a; return
	var was := rounds(); var s := wrapf(a - ang, -PI, PI); ang = a; if absf(s) > .5: return
	acc += s; peak = maxf(peak, acc)
	if acc < peak - 1.25:
		acc = 0.0; peak = 0.0; wrong += 1; murk = 1.0; D.duu.play("fog", 1.0); D.bag.say("", ["Буруу тийш! Манан өтгөрлөө. Эхнээс нь тойр", "Нар шиг эргэ: зүүнээс урдуур баруун тийш", "Газар дээрх сумны дагуу тойр"][mini(wrong - 1, 2)]); return
	var n := rounds()
	if n > was:
		D.duu.play("done" if n == ROUND else "page", .8, 1.0 + .1 * n); if n < ROUND: D.bag.say("", ["", "Нэг тойрлоо", "Хоёр тойрлоо"][n])
	if n >= ROUND and ready_(): murk = 0.0; D.field.reach = 1.0; remember([])
func use() -> String: return "Овоо засах" if not stacked and seen.has("talk") and ready_() and far_(F.OVOO5) < 2.9 else ""
func pressed() -> void: play_()
func play_() -> void: pile = []; fly = {}; check = -1.0; fails = 0; _lay(); cur = 1; begin("puzzle", []); say("Чулуу бүр хээтэй. Доороос нь дээш зөв дарааллаар өрье. Ертөнцийн хамгийн доор юу байдаг вэ?")

# ---- оньсого: өрөх
func put(i: int) -> void:
	if check >= 0.0 or scene != "puzzle": return
	if i in pile:
		if pile[-1] == i: pile.pop_back(); _send(i, bed(i)); D.duu.play("tick", .7)
		return
	_send(i, nest(pile.size())); pile.append(i); D.duu.play("swing_low", .4); doc = "" if fails == 0 else doc
	if pile.size() == 3: check = 0.0
func _send(i: int, to: Transform3D) -> void: fly[i] = [stone[i].transform, to, 0.0]
func _judge() -> void:
	check = -1.0; if pile == [0, 1, 2]: doc = ""; glow_ = 1.0; D.duu.play("done", 1.0); begin("top", []); return
	fails += 1; D.duu.play("slam", .7, 1.2); D.duu.play("wrong", .6); D.munkh.body.face.mood = "doubt"; for i in pile: _send(i, bed(i))
	pile = []; D.fx.dust(at(F.OVOO5) + Vector3(0, .3, .6), 8, 1.3, 2)
	say(["Нурчихлаа. Хээг нь сайн хараарай.", "Уул юун дээр тогтдог вэ? Гол хаагуур урсдаг вэ? Үүл хаана байдаг вэ?", "Доор нь газар, дунд нь ус, дээр нь тэнгэр."][mini(fails - 1, 2)])
func input(ev: InputEvent) -> void:
	if scene != "puzzle": super(ev); return
	if ev is InputEventScreenTouch and ev.pressed:
		var p: Vector2 = D.to_l(ev.position); if D.munkh.skip_box().grow(8 * D.u()).has_point(p): _quit(); return
		var i := close_to(p, stone.map(func(o): return o.position), 58.0); if i >= 0: cur = i; put(i)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_ESCAPE: _quit(); return
		var k := key_of(ev); if ev.keycode - KEY_1 in range(3): put([1, 2, 0][ev.keycode - KEY_1])
		elif k in ["left", "right"]: var o := [1, 2, 0]; cur = o[posmod(o.find(cur) + (1 if k == "right" else -1), 3)]; D.duu.play("tick", .5)
		elif k == "ok": put(cur)
		elif k == "back" and not pile.is_empty(): put(pile[-1])
func _quit() -> void: pile = []; fly = {}; check = -1.0; doc = ""; _lay(); finish()
func draw(ui: Control) -> void:
	if scene == "puzzle": _names()
	super(ui)
func _names() -> void:   # нэрс: доод зурваст далдлагдана
	for i in 3: if not i in pile and not fly.has(i): D._text(NAME[i], D.at(stone[i].position + Vector3(0, -.24, .30)), 14, YELLOW if D.pad.keys and i == cur else Color(1, .97, .9))

func stage(d: float) -> void:
	if scene == "mem": super(d); return
	doc_t += d; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var c := at(F.OVOO5); var a := at(F.OVOO5 + Vector2(-1.95, 1.55)); var b := at(F.OVOO5 + Vector2(1.95, 1.50)); glow_ = maxf(0.0, glow_ - d * .7)
	if scene == "talk": a = at(F.OVOO5 + Vector2(-.55, 2.75)); b = at(F.OVOO5 + Vector2(.55, 2.65))
	go(H, a, yaw_to(a, c) if scene != "talk" or line < 1 else yaw_to(a, b) + 25.0, d, 2.0); go(B, b, yaw_to(b, c) if scene != "talk" or line < 2 else yaw_to(b, a), d, 2.1); nod(H, Vector3(5, 0, 0), d); nod(B, Vector3(3, 0, 0), d)
	for i in fly.keys():
		var w: Array = fly[i]; w[2] += d / .50; var e := minf(1.0, w[2]); var T: Transform3D = (w[0] as Transform3D).interpolate_with(w[1], smoothstep(0.0, 1.0, e)); T.origin += Vector3(0, .62, .10) * sin(e * PI); stone[i].transform = T; if e >= 1.0: fly.erase(i); D.duu.play("stone_put", .8); D.fx.dust(T.origin, 4, .7)
	for i in 3: paint(stone[i], .20 + .10 * sin(st * 6.0) if scene == "puzzle" and D.pad.keys and i == cur and check < 0.0 else glow_ * .6)
	read_(7.0)
	if scene == "puzzle" and check >= 0.0 and fly.is_empty(): check += d; if check > .35: _judge()
	if scene == "top":
		var was := set_; set_ = clampf((st - .3) / .9, 0.0, 1.0); _crown(); if was < 1.0 and set_ >= 1.0: D.duu.play("stone_put", 1.0); D.duu.play("flutter", .8); D.fx.dust(top.position, 6, .8); stacked = true
		B.face.mood = "happy"; H.face.mood = "smile"; if st > 2.3: begin("ask", [["m", "Одоо нар зөв гурав тойрно. Аав үргэлж ингэдэг.", {"m": "happy", "j": "smile"}, "point"]])
func view() -> Array:
	var c := at(F.OVOO5); var wide_: bool = D.size.x > D.size.y * 1.7
	match scene:
		"mem": return mem_view()
		"talk": return [c + Vector3(0, .55, .6), 6.0 - .3 * minf(st, 4.0), 0.0, 18.0, 2.0] if line == 0 else ([D.munkh.body.position + Vector3(-.12, .60, 0), 2.7, -24.0, 5.0] if line == 1 else [D.hero.position + Vector3(.08, .78, 0), 2.7, 24.0, 4.0])
		"puzzle": return [c + Vector3(0, .42, 1.42), 6.0 if wide_ else 7.0, 0.0, 24.0, 2.6]
		"ask": return [D.munkh.body.position + Vector3(-.3, .62, 0), 2.9, -14.0, 6.0]
	return [c + Vector3(0, .95, 0), 4.6, 0.0, 10.0, 2.0]
func closed(n: String) -> void:
	if n == "talk": play_(); return
	if n in ["top", "ask"]: stacked = true; set_ = 1.0; pile = [0, 1, 2]; _lay(); acc = 0.0; peak = 0.0; ang = INF; D.quest.refresh()
	super(n)
