# Оньсого 7 «Арван хоёр жил» (docs/ZOHIOL.txt): дугуй талбайд чулуун амьтад, байр нь холилдсон, нэг нь илүү. Мөрний сууриуд 0 хулганаас нар зөв 11 гахай, 12 төв, 13 унасан тахиа. D = demo.gd
# Байр field.gd JIL. Амьтан дээр дараад дараа нь байр (эсвэл өөр амьтан) дээр дарвал солигдоно. Хар хэрээ (foe_heree.gd) тахиаг модон дээр барьж суугаа: дээр нь дарвал Мөнх чавхаараа унагана
extends "res://nutag.gd"
const Sling := preload("res://sling.gd")
const Crow := preload("res://foe_heree.gd")
const TALK := [["hush", "", {"j": "wow", "m": "wow"}, ""], ["m", "Арван гурав? Нэг нь илүү байна.", {"m": "doubt", "j": "calm"}, "point"], ["j", "Аль нь арван хоёр жилд ордоггүй вэ?", {"j": "calm", "m": "doubt"}, "open"], ["m", "Тэмээ! Хулганатай мөрийцөөд хожигдсон шүү дээ.", {"m": "happy", "j": "smile"}, "self"]]
const ID := ["hulgana", "uher", "bar", "tuulai", "luu", "mogoi", "mori", "honi", "bich", "tahia", "nohoi", "gahai", "temee"]
const NAME := ["Хулгана", "Үхэр", "Бар", "Туулай", "Луу", "Могой", "Морь", "Хонь", "Бич", "Тахиа", "Нохой", "Гахай", "Тэмээ"]
const FIRST := [0, 5, 2, 11, 4, 7, 6, 1, 8, 12, 10, 3, -1, -1]   # суурь -> амьтан. Тахиа (9) хэрээнд байна
const R := 2.05
const FALLEN := Vector2(-3.15, 1.55)  # тахиа унах газар
const TREE := Vector2(-3.40, -.30)
var ani: Array = []; var ped: Array = []; var tree: Node3D; var crow: Node3D; var on_at: Array = FIRST.duplicate(); var held := -1; var fly := {}; var check := -1.0; var lock_ := {}; var glow_ := 0.0
var shot := -1.0; var loose := false; var ball: Node3D; var from := Vector3.ZERO; var bad_ := {}; var tail: Array = []; var lines := MeshInstance3D.new()

func _ready() -> void:
	N = 2; for i in 12: var p := kit_("j_ped", null, .005); p.position = slot(i); ped.append(p)
	var c := kit_("j_tov", null, .005); c.position = at(F.JIL); ped.append(c)
	for i in 13: ani.append(kit_("j_" + ID[i], null, .0048))
	tree = kit_("j_mod", null, .006); tree.position = at(F.JIL + TREE); tree.rotation.y = PI / 2; D.field._block(F.JIL + TREE, .24, 99.0)
	crow = Crow.new(); D.field.add_child(crow); crow.play("perch"); kin.append(crow); ball = D.foes._thing("orb", Vector3.ZERO); ball.visible = false; ball.scale = Vector3.ONE * .45
	for i in 12: D.field._block(F.JIL + spot(i), .24, at(F.JIL).y + .55)
	_memory(F.JIL + Vector2(4.05, .95)); _lay()
func spot(i: int) -> Vector2: return Vector2(sin(i * TAU / 12), -cos(i * TAU / 12)) * R if i < 12 else (Vector2.ZERO if i == 12 else FALLEN)
func slot(i: int) -> Vector3: return at(F.JIL + spot(i))
func top_(i: int) -> Vector3: return slot(i) + Vector3(0, .11 if i < 12 else .06 if i == 12 else .02, 0)
func center() -> Vector2: return F.JIL
func goal_at() -> Vector3: return at(F.JIL + Vector2(1.2, 2.9))
func perch() -> Vector3: return tree.position + Vector3(.2, 1.66, 1.22)
func nest(i: int) -> Transform3D: return Transform3D(Basis(Vector3.UP, -.42 * spot(i).x / R if i < 12 else (0.0 if i == 12 else -.5)).scaled(Vector3.ONE * 1.12), top_(i))
func keep() -> Dictionary: var d := super(); d.at = on_at; d.loose = loose; return d
func restore(d: Dictionary) -> void:
	loose = d.get("loose", false) or d.get("done", false); var a: Array = d.get("at", []); on_at = FIRST.duplicate(); if a.size() == 14: on_at = a.map(func(v): return int(v))
	if d.get("done", false): on_at = range(13) + [-1]
	held = -1; fly = {}; check = -1.0; bad_ = {}; shot = -1.0; lock_ = {}; super(d)
func _lay() -> void:
	if ani.is_empty(): return
	for i in 14: if on_at[i] >= 0: ani[on_at[i]].transform = nest(i)
	if not loose: _hang()
	crow.visible = not loose; crow.position = perch(); crow.rotation.y = .35; crow.scale = Vector3.ONE * .82; if ball: ball.visible = false
func _hang() -> void: ani[9].transform = Transform3D(Basis.from_euler(Vector3(.25, -.4, .5 + .10 * sin(st * 2.0))), perch() + Vector3(.02, -.62, .10))   # хэрээний хөлд
func fixed(i: int) -> bool: return i < 12 and i % 2 == 0 or lock_.has(i)

func step(d: float) -> void:
	if not watch(16.0): return
	if not loose: st += d; crow.step(d); _hang()
	elif crow.visible: crow.visible = false
	if ready_() and far_(F.JIL) < 4.0 and not seen.has("talk"): seen.talk = true; begin("talk", TALK)
func use() -> String: return "Жилүүд" if seen.has("talk") and ready_() and far_(F.JIL) < 4.2 else ""
func pressed() -> void: play_()
func play_() -> void: held = -1; check = -1.0; bad_ = {}; cur = 1; begin("puzzle", []); say("Хулгана хамгийн дээр байна. Нар зөв эргээд дарааллаар нь тавья. Илүүг нь голд." if loose else "Хулгана хамгийн дээр байна. Нар зөв дарааллаар нь тавья. Тахиа хаана байна?")

# ---- оньсого
func grab(i: int) -> void:
	if check >= 0.0 or shot >= 0.0 or not fly.is_empty() or scene != "puzzle": return
	if fixed(i): D.duu.play("tick", .4); if held < 0: say("Энэ байрандаа байна."); return
	if held < 0:
		if on_at[i] >= 0: held = i; D.duu.play("step_stone", .6)
		return
	if held == i: held = -1; D.duu.play("tick", .5); return
	if i == 13 and on_at[13] < 0: return
	var a: int = on_at[held]; var b: int = on_at[i]; on_at[i] = a; on_at[held] = b; _send(a, i); if b >= 0: _send(b, held)
	held = -1; doc = ""; bad_ = {}; D.duu.play("swing_low", .4)
	if not on_at[12] == -1 and on_at.slice(0, 12).find(-1) < 0: check = 0.0
	elif not loose and on_at[9] == -1 and on_at[12] >= 0: say("Тахиа алга. Дээшээ хар даа: хэрээ булаагаад суучихаж!")
func _send(a: int, to: int) -> void: fly[a] = [ani[a].transform, nest(to), 0.0]
func shoot_() -> void:   # Мөнх хэрээг харвана
	if loose or shot >= 0.0 or scene != "puzzle": return
	shot = 0.0; held = -1; say("Тахиаг минь өг!"); D.munkh.body.armed = true; D.munkh.body.gesture(Sling.AIM)
func _judge() -> void:
	check = -1.0; var B := range(13).filter(func(i): return on_at[i] != i)
	if B.is_empty(): doc = ""; glow_ = 1.0; D.duu.play("done", 1.0); begin("camel", []); return
	fails += 1; D.duu.play("wrong", .8); D.munkh.body.face.mood = "doubt"; bad_ = {}; for i in B: bad_[i] = st
	for i in 13: if on_at[i] == i: lock_[i] = true
	say([Yaria.text("Зөв нь гэрэлтэж байна. %d нь буруу.") % B.size(), "Хулгана, үхэр, бар, туулай, луу, могой… Цааш нь?", "Хулгана, үхэр, бар, туулай, луу, могой, морь, хонь, бич, тахиа, нохой, гахай."][mini(fails - 1, 2)])
func input(ev: InputEvent) -> void:
	if scene != "puzzle": super(ev); return
	if ev is InputEventScreenTouch and ev.pressed:
		var p: Vector2 = D.to_l(ev.position); if D.munkh.skip_box().grow(8 * D.u()).has_point(p): _quit(); return
		if not loose and close_to(p, [perch() + Vector3(0, .2, 0), perch() + Vector3(0, -.4, .1)], 60.0) >= 0: shoot_(); return
		var i := close_to(p, range(14).map(func(j): return top_(j) + Vector3(0, .20 if on_at[j] >= 0 else 0.0, 0) if j < 13 or on_at[13] >= 0 else null), 46.0); if i >= 0: cur = i; grab(i)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_ESCAPE: _quit(); return
		var k := key_of(ev)
		if k in ["left", "right"]: _step(1 if k == "right" else -1); D.duu.play("tick", .5)
		elif k in ["up", "down"]: cur = (12 if cur != 12 else (13 if on_at[13] >= 0 or not loose else 0)) if k == "down" else (13 if (on_at[13] >= 0 or not loose) and cur != 13 else 0); D.duu.play("tick", .5)
		elif k == "ok" and cur == 13 and not loose: shoot_()
		elif k == "ok": grab(cur)
		elif k == "back": held = -1
func _step(s: int) -> void:   # сумаар тойрно: түгжээтэйг алгасна
	for n in 14:
		cur = posmod(cur + s, 14); if not fixed(cur) and (cur != 13 or not loose or on_at[13] >= 0): return
func _quit() -> void:
	held = -1; fly = {}; check = -1.0; shot = -1.0; doc = ""; D.munkh.body.armed = false; D.munkh.body.gesture({}); if loose or ball.visible: ball.visible = false
	_lay(); finish()
func draw(ui: Control) -> void:
	if scene == "puzzle": _names()
	super(ui)
func _names() -> void:   # нэрс: доод зурваст далдлагдана
	for i in 14:
		var a: int = on_at[i]; if a >= 0 and not fly.has(a): var c := Color(.70, .95, .60) if fixed(i) or lock_.has(i) else (Color(1, .62, .5) if bad_.has(i) and st - bad_[i] < 1.6 else (YELLOW if i == held or D.pad.keys and i == cur else Color(1, .97, .9))); D._text(NAME[a], D.at(top_(i) + Vector3(0, -.05, .34)), 13.5, c)
		elif i < 13 and (fails >= 4 and i < 12 or D.pad.keys and i == cur): D._text(NAME[i] if fails >= 4 and i < 12 else "Хоосон", D.at(top_(i)), 13, Color(1, .92, .7, .8))
	if not loose and shot < 0.0: D._text("Хар хэрээ", D.at(perch() + Vector3(0, .72, 0)), 14, YELLOW if cur == 13 and D.pad.keys else Color(1, .97, .9))

func stage(d: float) -> void:
	if scene == "mem": super(d); if line > 0: nod(D.munkh.body, Vector3(-10, 0, 0), d)
	if scene == "mem": return
	doc_t += d; glow_ = maxf(0.0, glow_ - d * .7); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var c := at(F.JIL); var a := at(F.JIL + Vector2(1.6, 3.45)); var b := at(F.JIL + Vector2(-1.35, 3.40)); if scene == "talk": a = at(F.JIL + Vector2(-.45, 3.55)); b = at(F.JIL + Vector2(.65, 3.45))
	var chat: bool = scene == "talk" and line > 0; go(H, a, yaw_to(a, c) if not chat else yaw_to(a, b) + 30.0, d, 2.0); go(B, b, (yaw_to(b, c) if not chat else yaw_to(b, a) - 30.0) if shot < 0.0 else yaw_to(b, crow.position), d, 2.1); nod(H, Vector3(5, 0, 0), d); nod(B, Vector3(4, 0, 0) if shot < 0.0 else Vector3(-14, 0, 0), d)
	if not loose: crow.step(d); if shot < .9: _hang()
	_crow(d)
	for k in fly.keys():
		var w: Array = fly[k]; w[2] += d / .45; var e := minf(1.0, w[2]); var T: Transform3D = (w[0] as Transform3D).interpolate_with(w[1], smoothstep(0.0, 1.0, e)); T.origin.y += .55 * sin(e * PI); ani[k].transform = T; if e >= 1.0: ani[k].transform = w[1]; fly.erase(k); D.duu.play("stone_put", .7, 1.25); D.fx.dust(T.origin, 3, .6)
	for i in 14:
		var k: int = on_at[i]; if k < 0: continue
		var f := glow_ * .5; if scene == "puzzle": f += .26 + .10 * sin(st * 7.0) if i == held else (.12 + .06 * sin(st * 6.0) if D.pad.keys and i == cur else 0.0)
		var g: bool = lock_.has(i) and i % 2 == 1; paint(ani[k], f, Vector3(.88, 1.12, .84) if g else Vector3.ONE)
		if not fly.has(k): ani[k].transform = nest(i); ani[k].position.y += .10 if i == held else 0.0; if bad_.has(i): ani[k].rotation.z = .22 * sin((st - bad_[i]) * 26.0) * exp(-(st - bad_[i]) * 3.5)
	read_(5.5)
	if scene == "puzzle" and check >= 0.0 and fly.is_empty(): check += d; if check > .4: _judge()
	if scene == "camel":   # тэмээ толгойгоо өргөнө
		var g := smoothstep(.5, 1.6, st); ani[12].transform = nest(12); ani[12].rotation.x = -.20 * g; ani[12].position.y += .10 * g + .02 * sin(st * 9.0) * g * (1.0 - smoothstep(1.6, 2.4, st)); paint(ani[12], .30 * g * absf(sin(st * 3.0))); B.face.mood = "wow"; H.face.mood = "smile"; if D.duu.up("camel", st, .5): D.duu.play("creak", .8, .8)
		if st > 2.6: remember([["hush", "", {"m": "sad", "j": "calm"}, ""], ["m", "Тэр хүү… малгай нь миний малгай шиг байна.", {"m": "wow", "j": "calm"}, "self"]])
func _crow(d: float) -> void:   # чулуу онож, хэрээ нисэн зугтаж, тахиа унана
	if shot < 0.0: return
	var was := shot; shot += d; var hit := perch() + Vector3(0, .30, 0); if was < .55 and shot >= .55: D.duu.play("sling", .9); from = D.munkh.body.position + Vector3(0, .78, 0)
	ball.visible = shot > .55 and shot < .85; if ball.visible: ball.position = from.lerp(hit, (shot - .55) / .30) + Vector3(0, .25 * sin((shot - .55) / .30 * PI), 0)
	if was < .85 and shot >= .85: D.duu.play("bonk", .9); D.duu.play("caw", 1.0); D.fx.burst(hit, Vector3.UP, "heree", 12, 1.6); crow.play("up"); crow.flash = 1.0; D.munkh.body.gesture(Sling.CHEER); fly[9] = [ani[9].transform, nest(13), 0.0]; on_at[13] = 9; doc = ""
	if shot >= .85: var e := shot - .85; crow.position = perch() + Vector3(-1.0 * e, .5 * e + 1.6 * e * e, -2.2 * e * e); crow.rotation.y = lerp_angle(.35, 3.6, minf(1.0, e * 2.0)); crow.fade(smoothstep(1.0, 1.7, e))
	if shot > 2.6: loose = true; shot = -1.0; crow.visible = false; D.munkh.body.gesture({}); D.munkh.body.armed = false; say("Унагалаа! Одоо тахиаг байранд нь тавья.")
func mem_view() -> Array:
	return [at(MEM) + Vector3(0, .80, .3), 4.4 - .25 * minf(t, 4.0), -4.0, 9.0, 2.0] if line == 1 else super()
func view() -> Array:
	var c := at(F.JIL)
	match scene:
		"mem": return mem_view()
		"talk": return [c + Vector3(0, .2, .2), 10.2 - .3 * minf(st, 4.0), 0.0, 36.0, 2.0] if line == 0 else ([D.munkh.body.position + Vector3(-.12, .62, 0), 2.8, -22.0, 6.0] if L_()[0] == "m" else [D.hero.position + Vector3(.08, .78, 0), 2.8, 24.0, 5.0])
		"puzzle": return [c + Vector3(-.35, .20, .52), maxf(10.2, 3.75 / (.2045 * D.size.x / D.size.y)), 0.0, 52.0, 2.6] if shot < 0.0 else [c + Vector3(-2.1, .85, 1.3), 5.6, 14.0, 14.0, 3.6]
	return [c + Vector3(0, .38, 0), 3.4, 0.0, 16.0, 2.4]
func started(l: Array) -> void: super(l); if scene == "mem" and line == 1: quiet = 2.6
func closed(n: String) -> void:
	if n == "talk": play_(); return
	if n == "camel": remember([]); return
	super(n)
