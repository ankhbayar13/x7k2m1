# Оньсого 6 «Шагай» (docs/ZOHIOL.txt): дөрвөн том шагайг түлхэж дээрх зурагтай нь адил болгоно. Нэгийг түлхэхэд баруун талынх нь бас эргэнэ: зүүнээс нь эхэлбэл бодогдоно. D = demo.gd
# Байр field.gd SHAGAI. a[i] талын дугаар: 0 морь, 1 тэмээ, 2 хонь, 3 ямаа (загварын талууд ч ийм дараалалтай)
extends "res://nutag.gd"
const TALK := [["hush", "", {"j": "wow", "m": "wow"}, ""], ["m", "Морь, тэмээ, хонь, ямаа! Би энэ тоглоомд аавыг хүртэл хождог.", {"m": "happy", "j": "smile"}, "self"], ["j", "Аав чинь зориуд хожигддог байсан биш үү?", {"j": "smile", "m": "wow"}, "open"], ["m", "…Одоо л бодож байна.", {"m": "doubt", "j": "smile"}, ""]]
const NAME := ["Морь", "Тэмээ", "Хонь", "Ямаа"]
const WANT := [2, 0, 3, 1]             # хаалган дээрх зураг
const FIRST := [3, 3, 2, 0]            # эхний байрлал
const X := [-.96, -.32, .32, .96]
var bone: Array = []; var pic: Array = []; var slab: Node3D; var web: Array = []; var a := []; var spin := [0.0, 0.0, 0.0, 0.0]; var pushes := 0; var open_ := 0.0; var hit := -1; var hit_t := 9.0; var tip_at := -1; var told := {}

func _ready() -> void:
	N = 1; var o := at(F.SHAGAI); kit_("shaal_d", null, .007).position = o; slab = kit_("shaal_s", null, .005); kit_("shaal_p", null, .006).position = at(F.SHAGAI + Vector2(0, 1.05)) + Vector3(0, .02, 0)
	for i in 4: bone.append(kit_("shagai", null, .005)); var p := kit_("bai_%d" % WANT[i], null, .0035); p.position = o + Vector3(X[i], 1.42, .175); pic.append(p)
	for n in ["web_n", "web2_n"]: var w := kit_(n); w.position = o; web.append(w)
	for x in [-2.0, -1.2, -.4, .4, 1.2, 2.0]: D.field._block(F.SHAGAI + Vector2(x, -.45), .62, 99.0)
	for x in [-1.1, -.55, 0.0, .55, 1.1]: D.field._block(F.SHAGAI + Vector2(x, 1.05), .30, o.y + .5)
	_memory(F.SHAGAI + Vector2(0, -.50), true); _lay()
func center() -> Vector2: return F.SHAGAI
func goal_at() -> Vector3: return at(F.SHAGAI + Vector2(0, 2.0))
func mem_spots() -> Array: return [F.SHAGAI + Vector2(-1.0, 2.05), F.SHAGAI + Vector2(1.0, 2.0)]
func keep() -> Dictionary: var d := super(); d.a = a; return d
func restore(d: Dictionary) -> void:
	var b: Array = d.get("a", FIRST); a = b.map(func(v): return posmod(int(v), 4)) if b.size() == 4 else FIRST.duplicate(); if d.get("done", false): a = WANT.duplicate()
	pushes = 0; open_ = 1.0 if d.get("done", false) else 0.0; super(d)
func right_(i: int) -> bool: return a[i] == WANT[i]
func ok_() -> int: return range(4).filter(right_).size()
func _lay() -> void:
	if bone.is_empty(): return
	if a.is_empty(): a = FIRST.duplicate()
	spin = [0.0, 0.0, 0.0, 0.0]; _turn(); _open()
func _turn() -> void: for i in 4: bone[i].transform = Transform3D(Basis(Vector3.RIGHT, deg_to_rad(90.0 * a[i] - spin[i])), at(F.SHAGAI + Vector2(X[i], 1.05)) + Vector3(0, .49 + .05 * absf(sin(deg_to_rad(spin[i] * 2.0))), .04)); bone[i].scale = Vector3.ONE * 1.06
func _open() -> void:
	slab.position = at(F.SHAGAI) + Vector3(.012 * sin(open_ * 90.0) * (1.0 if open_ < 1.0 else 0.0), .02 - 1.30 * smoothstep(.35, 1.0, open_), -.06); slab.visible = open_ < 1.0; var g := smoothstep(0.0, .35, open_)
	for i in 2: ghost(web[i], g); web[i].position = at(F.SHAGAI) - Vector3(0, .8 * g, -.1 * g)

func step(_d: float) -> void:
	if not watch() or not ready_(): return
	if far_(F.SHAGAI + Vector2(0, 1.0)) < 2.3 and not seen.has("talk"): seen.talk = true; begin("talk", TALK)
func use() -> String: return "Шагай" if seen.has("talk") and ready_() and far_(F.SHAGAI + Vector2(0, 1.0)) < 2.3 else ""
func pressed() -> void: play_()
func play_() -> void: cur = 0; tip_at = -1; told = {}; begin("puzzle", []); say("Дээрх зурагтай нь адил болгоё. Гэхдээ нэгийг түлхэхэд баруун талынх нь бас эргэдэг юм байна.")

func push(i: int) -> void:
	if scene != "puzzle" or range(4).any(func(j): return spin[j] > 30.0) or st < .3: return
	hit = i; hit_t = 0.0; tip_at = -1; pushes += 1; D.duu.play("shagai", .9, .94 + .05 * i)
	for j in [i, i + 1]: if j < 4: a[j] = (a[j] + 1) % 4; spin[j] += 90.0
	if ok_() == 4: return
	if pushes == 14: say("Хамгийн зүүн талынхыг эхэлж тааруулъя. Түүнийг өөр нь хөдөлгөдөггүй шүү дээ.")
	elif pushes == 26: say("Зүүнээс баруун тийш ээлж дараалан тааруулна. Гэрэлтэж байгааг нь түлх.")
	elif pushes < 14 and doc_t > 5.0: doc = ""
func next_() -> int:   # тусламж: зүүнээс хамгийн эхний буруу
	for i in 4: if not right_(i): return i
	return -1
func input(ev: InputEvent) -> void:
	if scene != "puzzle": super(ev); return
	if ev is InputEventScreenTouch and ev.pressed:
		var p: Vector2 = D.to_l(ev.position); if D.munkh.skip_box().grow(8 * D.u()).has_point(p): _quit(); return
		var i := close_to(p, bone.map(func(o): return o.position), 60.0); if i >= 0: cur = i; push(i)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_ESCAPE: _quit(); return
		var k := key_of(ev); if ev.keycode - KEY_1 in range(4): cur = ev.keycode - KEY_1; push(cur)
		elif k in ["left", "right"]: cur = posmod(cur + (1 if k == "right" else -1), 4); D.duu.play("tick", .5)
		elif k == "ok": push(cur)
func _quit() -> void: doc = ""; finish()
func draw(ui: Control) -> void:
	if scene == "puzzle": _names()
	super(ui)
func _names() -> void:   # нэрс: доод зурваст далдлагдана
	for i in 4:
		var c: Color = Color(.70, .95, .60) if right_(i) else Color(1, .97, .9); D._text(NAME[a[i]], D.at(bone[i].position + Vector3(0, -.34, .24)), 15, YELLOW if D.pad.keys and i == cur else c)

func stage(d: float) -> void:
	if scene == "mem": super(d); return
	doc_t += d; hit_t += d; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var c := at(F.SHAGAI); var q := [F.SHAGAI + Vector2(-1.85, 1.55), F.SHAGAI + Vector2(1.90, 1.55)] if scene != "talk" else [F.SHAGAI + Vector2(-.55, 2.35), F.SHAGAI + Vector2(.55, 2.30)]; var pa := at(q[0]); var pb := at(q[1]); var talk_: bool = scene == "talk" and line > 0
	go(H, pa, yaw_to(pa, c) if not talk_ else yaw_to(pa, pb) + 20.0, d, 2.0); go(B, pb, yaw_to(pb, c) if not talk_ else yaw_to(pb, pa) - 20.0, d, 2.1); nod(H, Vector3(4, 0, 0), d); nod(B, Vector3(-2, 0, 0), d)
	var moving := false; for i in 4: moving = moving or spin[i] > 0.0; spin[i] = maxf(0.0, spin[i] - d * 340.0)
	if moving: _turn()
	for i in 4:
		var f := .22 * exp(-hit_t * 8.0) if i == hit else 0.0; if scene == "puzzle" and D.pad.keys and i == cur: f += .14 + .08 * sin(st * 6.0)
		if scene == "puzzle" and pushes >= 26 and i == next_(): f += .22 + .14 * sin(st * 7.0)
		paint(bone[i], f); paint(pic[i], .22 if right_(i) and scene != "talk" else 0.0, Vector3(.85, 1.12, .80) if right_(i) and scene != "talk" else Vector3.ONE)
	read_(6.0)
	if scene == "puzzle" and not moving and ok_() == 4: doc = ""; D.duu.play("done", 1.0); begin("open", []); return
	if scene == "open":
		var was := open_; open_ = clampf((st - .5) / 2.0, 0.0, 1.0); _open(); B.face.mood = "wow"; H.face.mood = "wow"; if was == 0.0 and open_ > 0.0: D.duu.play("web", 1.0, .8)
		if was < .35 and open_ >= .35: D.duu.play("grind", 1.0)
		if open_ > .35 and open_ < 1.0 and randf() < d * 14.0: D.fx.add("dust", c + Vector3(randf_range(-1.2, 1.0), .1, .3), Vector3(-.4, .3, .5), 1.4)
		if st > 2.7: remember([])
func mem_view() -> Array:
	var e := smoothstep(0.0, 1.0, minf(1.0, st / PEN[2]))   # 20-оос дээш налуу: компьютерын камер (kamer.gd _talk) доошилж шагайгаар бичгийг халхлахгүй
	return [at(F.SHAGAI) + Vector3(0, .46, -.3), lerpf(5.1, 4.6, e), lerpf(4.0, -2.0, e), 20.6, 2.4] if line == 0 else [D.munkh.body.position + Vector3(-.10, .60, 0), 2.7, 152.0, 5.0, 3.0]
func view() -> Array:
	var c := at(F.SHAGAI); var wide_: bool = D.size.x > D.size.y * 1.7
	match scene:
		"mem": return mem_view()
		"talk": return [c + Vector3(0, .95, .2), 6.2 - .3 * minf(st, 4.0), 0.0, 9.0, 2.0] if line == 0 else ([D.munkh.body.position + Vector3(-.10, .62, 0), 2.7, -24.0, 5.0] if L_()[0] == "m" else [D.hero.position + Vector3(.08, .78, 0), 2.7, 24.0, 4.0])
		"puzzle": return [c + Vector3(0, .58, .6), 5.3 if wide_ else 6.0, 0.0, 14.0, 2.6]
	return [c + Vector3(0, .85, 0), 5.2, 0.0, 9.0, 2.2]
func closed(n: String) -> void:
	if n == "talk": play_(); return
	if n == "open": open_ = 1.0; _open(); remember([]); return   # алгассан ч дурсамж харагдана
	super(n)
