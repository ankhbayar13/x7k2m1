# Наймаачин (docs/ZOHIOL.txt «Наймаачин»): голын эргийн [Кино], дэлгүүр, борц шидэх. D = demo.gd
# Байрлал field.gd SHOP; дүр d3/hun3.glb (tools/build_naimaa.py), тэмээ env/temee.glb, дэлгүүр, тогоо, шанага env/nuudel.glb. **Дүрүүд түр загвар.** Барааны нэр, үзүүлэлт items.gd-д, үнэ, үг нь GOODS-д
extends "res://scene.gd"
const Amitan := preload("res://amitan.gd")
const Hun := preload("res://d3/hun3d.gd")
const TALK := [
	["n", "Ойртвол цохино шүү! Би… би маш аюултай хүн!", {"n": "scared", "j": "wow", "m": "wow"}, "guard"],
	["m", "Толгой дээр чинь тогоо байна.", {"n": "wow", "j": "calm", "m": "doubt"}, "point"],
	["n", "…Дуулга юм. Үнэтэй дуулга.", {"n": "shy", "j": "smile", "m": "doubt"}, ""],
	["hush", "", {"n": "calm", "j": "calm", "m": "calm"}, ""],
	["n", "Гүүр нурсан. Ард маань мангас, урд маань гол. Гурав хонолоо. Та нар хаашаа явж байгаа юм бэ?", {"n": "smile", "j": "calm", "m": "calm"}, "open"],
	["j", "Хавцал руу. Мангасууд нутгийнхныг минь тийш авч явсан.", {"j": "bold", "n": "wow", "m": "bold"}, "point"],
	["hush", "", {"n": "sad", "j": "calm", "m": "calm"}, ""],                                     # 6: инээмсэглэл нь алга болно
	["n", "…Тэр хүмүүсийг би харсан.", {"n": "sad", "j": "wow", "m": "wow"}, ""],
	["m", "Харсан аа?!", {"m": "wow", "j": "wow", "n": "sad"}, ""],
	["n", "Голын цаагуур туугаад, хар манан руу орсон. Нэг эмэгтэй нь хөх алчууртай байсан.", {"n": "sad", "j": "calm", "m": "wow"}, "point"],
	["n", "Намайг хараад «Бүү дуугар» гэж толгой сэгсэрсэн.", {"n": "sad", "j": "sad", "m": "sad"}, ""],   # 10: өөрөө сэгсэрч үзүүлнэ
	["m", "…Миний ээж.", {"m": "sad", "j": "sad", "n": "wow"}, "self"],
	["n", "Би ачааныхаа ард нуугдсан. Юу ч хийж чадаагүй.", {"n": "sad", "j": "calm", "m": "sad"}, "self"],
	["j", "Амьд байсан уу?", {"j": "calm", "n": "sad", "m": "wow"}, ""],
	["n", "Амьд. Бүгд өөрсдөө алхаж явсан.", {"n": "calm", "j": "calm", "m": "smile"}, "open"],
	["j", "Тэгвэл амжина.", {"j": "bold", "n": "wow", "m": "bold"}, "chest"],
	["hush", "", {"n": "sad", "j": "calm", "m": "calm"}, ""],                                     # 16: урагдсан ханцуй, хуучин сэлмийг харна
	["n", "Ингээд явах гэж үү? …Түр хүлээ.", {"n": "calm", "j": "wow", "m": "wow"}, ""],
	["hush", "", {"n": "calm", "j": "calm", "m": "wow"}, ""],                                     # 18: авдраа онгойлгоно
	["n", "Баатрын дээл. Өмссөн хүнийхээ хүч, хурдыг нэмдэг. Гурван алтан зоос.", {"n": "calm", "j": "wow", "m": "wow"}, "open"],
	["m", "Гурав аа?!", {"m": "wow", "j": "calm", "n": "calm"}, ""],
	["n", "Чамд нэгээр өгье.", {"n": "kind", "j": "wow", "m": "wow"}, "chest"],
	["j", "Яагаад?", {"j": "wow", "n": "calm", "m": "calm"}, ""],
	["n", "Тэр өдөр би зүрхлээгүй. Чи харин явж байна.", {"n": "sad", "j": "calm", "m": "calm"}, "self"],
	["n", "…Бас зам нээгдвэл би баяжина. Наймаа л даа.", {"n": "happy", "j": "smile", "m": "calm"}, "open"],
	["m", "Энэ хүн сайн хүн байна.", {"m": "happy", "j": "smile", "n": "calm"}, "self"],         # 25: шивнэнэ
	["n", "Чшш! Битгий хүнд хэлээрэй. Дараа нь бүгд хямдхан авна гэж ирнэ!", {"n": "shy", "j": "laugh", "m": "laugh"}, "point"]]
const BYE := [["n", "Хөөе, хүү минь! Дээлээ урж болохгүй шүү!", {"n": "happy", "j": "wow", "m": "wow"}, "cheer"], ["hush", "", {"n": "calm", "j": "smile", "m": "happy"}, ""], ["hush", "", {"n": "sad", "j": "smile", "m": "happy"}, ""]]
const DEAL := 17                     # TALK-ийн эндээс дээл, дэлгүүрийн үг: зөвхөн зоостой хүнд (2027-01-01 эзэн: «зоос аваагүй бол ярих ёсгүй»)
const POOR := "Зоосгүй юу? Зам нээгдэхээр дахиад ирээрэй."
const GOODS := [["baatar", 1, "Хүч, хурд нэмнэ"], ["chuluu", 1, "Мөнхийн чавх мангасыг илүү удаан тогтооно"], ["borts", 1, "Тулаанд нэг удаа амь нөхнө"]]
const PRICE3 := 3                      # баатрын дээлийн өмнөх үнэ: зурж харуулна
const POT := Transform3D(Basis(), Vector3(0, .118, -.012))   # толгойн ясанд
var body: Node3D; var camel: Node3D; var stall: Node3D; var lid: Node3D; var pot: Node3D; var ladle: Node3D; var lump: MeshInstance3D
var met := false; var paid := {}; var gone := false     # gone: баяртай гэж борцоо өгсөн
var dealt := false; var told := false                    # dealt: дээлийн яриа болсон; told: «дээлээ урчихав аа» гэж хашхирсан, зөвхөн авсан хүнд
var poor := false; var from_ := 0                         # энэ ярианд зоосгүй; play-ийн эхний мөр TALK, BYE-ийн хэд дэх
var note := ["", 0.0]; var notes := 0; var hatless := 0.0; var toss := -1.0; var opened := 0.0; var clock := 0.0

func s_(x: float, z: float) -> Vector2: return F.SHOP + Vector2(x, z)
func _ready() -> void:
	var f: Node3D = D.field; body = Hun.make(3); f.add_child(body); body.set_process(false); body.land = F.height; body.position = at(s_(.15, -.35)); body.rotation_degrees.y = -28.0; body.pose()
	for m in body.part: D.munkh._share(body.part[m], D.hero.part.get(m, D.hero.part.body))
	camel = Amitan.make("temee", 1.0); f.add_child(camel); camel.at(F.SHOP.x + 1.35, F.SHOP.y - .75); camel.rotation_degrees.y = -58.0
	stall = thing("delguur", f); stall.position = at(s_(-.55, .45)) + Vector3(0, .01, 0); stall.rotation_degrees.y = -14.0; lid = Node3D.new(); stall.add_child(lid); lid.position = Vector3(-.36, .29, -.27); thing("delguur_t", lid)
	pot = thing("togoo", body.sk, "nuudel", .004); ladle = thing("shanaga", body.sk, "nuudel", .004); lump = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.30, .30); lump.mesh = q; f.add_child(lump); lump.visible = false
	lump.material_override = ShaderMaterial.new(); lump.material_override.shader = _shader(); lump.material_override.set_shader_parameter("tex", D.Bag.Tex.get_tex()); lump.material_override.set_shader_parameter("at", D.Bag.Tex.item("borts").position)
	for w in [[1.35, -.75, .55], [.75, -.35, .38], [1.95, -1.15, .40], [1.0, .15, .3]]: f._block(s_(w[0], w[1]), w[2], 1.2, false)
	f._block(s_(-.55, .45), .42, .5, false); f._block(s_(.15, -.35), .28, 1.2, false); _wear()
func _shader() -> Shader:
	if D.Bag.pick_shader == null: D.Bag.pick_shader = Shader.new(); D.Bag.pick_shader.code = D.Bag.PICK
	return D.Bag.pick_shader
func keep() -> Dictionary: return {"met": met, "paid": paid, "gone": gone, "dealt": dealt, "told": told}
func restore(d: Dictionary) -> void: met = d.get("met", false); paid = d.get("paid", {}); gone = d.get("gone", false); dealt = d.get("dealt", met); told = d.get("told", gone); hatless = 1.0 if met else 0.0; opened = 1.0 if dealt else 0.0; _wear()
func old(j: Dictionary) -> void:   # энэ хэсгээс өмнөх хадгалалт: гол гаталсан хүн түүнтэй уулзсанд тооцогдоно, борцоо авна
	if j.get("parts", {}).get("quest", {}).get("won", {}).has("boss") or D.hero.position.z < F.DOCK[1].y: met = true; gone = true; dealt = true; told = true; hatless = 1.0; opened = 1.0; D.bag._give("borts", 1)
	_wear()
func coins() -> int: return D.bag.have.get("zoos", 0)
func who_is(k: String) -> Node3D: return body if k == "n" else super(k)
func cast() -> Array: return [D.hero, D.munkh.body, body]
func goal_at() -> Vector3: return at(s_(-1.0, 1.0))
func _wear() -> void:   # дуулга толгой дээр, эсвэл авчихсан; шанага баруун гарт
	var h: Transform3D = body.sk.get_bone_global_pose(body.rest.head); pot.transform = h * POT; pot.visible = hatless < 1.0; pot.scale = Vector3.ONE * 1.0; var r: Transform3D = body.sk.get_bone_global_pose(body.rest.handR); ladle.transform = r * Transform3D(Basis.from_euler(Vector3(.2, 0, 0)), Vector3(0, -.05, .02)); ladle.visible = hatless < 1.0; lid.rotation.x = -1.7 * opened

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	clock += d; var near: bool = far_(F.SHOP) < 19.0; for n in [body, camel, stall]: n.visible = near
	if not near: return
	var h: Vector3 = D.hero.position; _alive(d, h)
	if not idle_() or D.hero.busy() or not pair(): return
	if not met and D.ger.done and (far_(s_(-.6, .6)) < 3.0 or h.z < -121.6 and h.z > -125.5 and far_(F.SHOP) < 8.0): _meet(); return
	if met and not dealt and coins() > 0 and far_(s_(-.75, .85)) < 1.9: _deal(); return   # зоостой эргэж ирэв
	var deel: bool = paid.has("baatar") and not told; if met and (not gone or deel) and far_(s_(-.6, .6)) > 4.4: poor = false; from_ = 0 if deel else 1; begin("bye", BYE.slice(from_) if not gone else BYE.slice(0, 1)); return
func _meet() -> void: poor = coins() <= 0; from_ = 0; begin("meet", TALK if not poor else TALK.slice(0, 16) + _empty())
func _deal() -> void: poor = false; from_ = DEAL; begin("deal", TALK.slice(DEAL))
func _empty() -> Array:   # зоосгүй хүнд хэлэх хоёр үг: дээл, дэлгүүр гарахгүй
	var L := [["n", POOR, {"n": "smile", "j": "calm", "m": "calm"}, "open"]]; var h := _hint(); if h != POOR: L.append(["n", h, {"n": "happy", "j": "wow", "m": "wow"}, "point"])
	return L
func n_() -> int: return line + from_ if not poor or scene == "meet" and line < 16 else 14   # TALK, BYE-ийн хэд дэх мөр: байрлал, камер үүгээр
func _alive(d: float, h: Vector3) -> void:
	var to: Vector3 = h - body.position; var y := clampf(wrapf(rad_to_deg(atan2(to.x, to.z)) - body.rotation_degrees.y, -180, 180), -55.0, 55.0) if to.length() < 6.0 else 0.0; body.vel = 0.0
	if met: body.face.mood = "happy" if to.length() < 2.4 else "calm"
	else: body.face.mood = "scared"; body.duck = lerpf(body.duck, .75, 1.0 - exp(-d * 4.0))
	nod(body, Vector3(0, y, 0), d); body.step(d); camel.gaze_ = camel.gaze_.lerp(Vector2(clampf(wrapf(rad_to_deg(atan2(h.x - camel.position.x, h.z - camel.position.z)) - camel.rotation_degrees.y, -180, 180), -60, 60), 0) if to.length() < 5.0 else Vector2.ZERO, 1.0 - exp(-d * 1.6)); camel.step(d); _wear()
func use() -> String: return "Наймаа" if met and idle_() and pair() and far_(s_(-.75, .85)) < 1.45 else ""
func pressed() -> void:
	if coins() <= 0: poor = true; from_ = 0; begin("none", _empty())
	elif not dealt: _deal()
	else: _open_shop()
func _open_shop() -> void: begin("shop", []); _note("Юу авах вэ? Дээр нь дар." if coins() > 0 else _hint()); cur = 0; D.duu.play("panel", .7)
func _note(w: String) -> void: note = [Yaria.text(w), 0.0]; notes += 1   # дэлгүүрт хэлэх үг; notes: ижил үгийг дахин хэлэхэд дуу нь ч дахина (duu.gd)
func _hint() -> String:
	var G: Array = D.bag.lying.filter(func(w): return w[0] == "zoos" and w[3].z < -95.0)   # авдрынх биш
	if G.is_empty(): return POOR
	return "Давааны тавцан дээр нэг юм гялалзаад байсан шүү." if G.any(func(w): return w[3].x < 5.0) else "Голын эргийн элсэнд нэг юм гялалзаад байсан шүү."

# ---- дэлгүүр
func area() -> Rect2: var k: float = D.u(); var w := minf(560 * k, D.size.x - 40 * k); return Rect2((D.size.x - w) / 2, D.size.y / 2 - 150 * k, w, 300 * k)
func row(i: int) -> Rect2: var k: float = D.u(); var r := area(); return Rect2(r.position + Vector2(16 * k, (50 + i * 66) * k), Vector2(r.size.x - 32 * k, 60 * k))
func shut_box() -> Rect2: var k: float = D.u(); var r := area(); return Rect2(r.end.x - 42 * k, r.position.y - 4 * k, 46 * k, 46 * k)
func buy(i: int) -> void:
	var g: Array = GOODS[i]
	if g[0] != "borts" and paid.has(g[0]): _note("Энийг чи авчихсан шүү дээ."); D.duu.play("wrong", .5); return
	if coins() < g[1]: _note(_hint()); D.duu.play("wrong", .5); body.face.mood = "doubt"; return
	D.bag._give("zoos", -int(g[1])); paid[g[0]] = paid.get(g[0], 0) + 1; D.duu.play("coin", 1.0); D.duu.play("pickup", .6, 1.0, .35); body.face.mood = "happy"
	if g[0] == "baatar": D.bag._give("baatar", 1); D.bag.put_on("baatar"); D.duu.play("cloth", .9); _note("Өө, яг чамд таарч байна!")
	elif g[0] == "chuluu": D.bag._give("chuluu", 1); _note("Хүнд шүү, хөл дээрээ бүү унагаарай!")
	else: D.bag._give("borts", 1); _note("Хатуу ч гэсэн хүч орно шүү.")
func tap(p: Vector2) -> void:
	if scene != "shop": super(p); return
	for i in GOODS.size(): if row(i).has_point(p): cur = i; buy(i); D.ui.queue_redraw(); return
	if shut_box().grow(6 * D.u()).has_point(p) or not area().grow(6 * D.u()).has_point(p): finish()
func input(ev: InputEvent) -> void:
	if scene == "shop" and ev is InputEventKey:
		if not ev.pressed or ev.echo: return
		var k := key_of(ev)
		if ev.keycode == KEY_ESCAPE or ev.keycode == KEY_B: finish()
		elif k in ["up", "down"]: cur = posmod(cur + (1 if k == "down" else -1), GOODS.size()); D.duu.play("tick", .5)
		elif k == "ok": buy(cur)
		return
	super(ev)
func draw(ui: Control) -> void:
	if scene != "shop": super(ui); return
	var k: float = D.u(); var N: Node3D = D.munkh; var r := area(); N._box(ui, r, Color(0.10, 0.085, 0.08, 0.95), YELLOW, 2.5, 16); D._text("Наймаа", r.position + Vector2(74 * k, 26 * k), 21, YELLOW)
	var T: Script = D.Bag.Tex; var c := Vector2(r.end.x - 128 * k, r.position.y + 26 * k); ui.draw_texture_rect_region(T.get_tex(), Rect2(c - Vector2(20, 18) * k, Vector2(36, 36) * k), T.item("zoos")); D._text("%d зоос" % coins(), c + Vector2(48 * k, 0), 17)
	for i in GOODS.size():
		var g: Array = GOODS[i]; var b := row(i); var own: bool = g[0] != "borts" and paid.has(g[0]); var can: bool = coins() >= g[1] and not own; N._box(ui, b, Color(0.27, 0.20, 0.11, 0.95) if D.pad.keys and i == cur else Color(0.17, 0.15, 0.15, 0.95), YELLOW if can else Color(0.5, 0.46, 0.40), 2.0, 12)
		ui.draw_texture_rect_region(T.get_tex(), Rect2(b.position + Vector2(10, 5) * k, Vector2(50, 50) * k), T.item(g[0]), Color(1, 1, 1, .5 if own else 1.0)); var x := b.position.x + 72 * k; D.bi.text(ui, D.Bag.I.ITEM[g[0]][0], Vector2(x, b.position.y + 19 * k), 18, Color.WHITE, -1); D.bi.text(ui, g[2], Vector2(x, b.position.y + 42 * k), minf(13.5, 13.5 * (b.size.x - 176 * k) / D.bi.wide(g[2], 13.5)), Color(.80, .88, .70), -1)
		var q := Vector2(b.end.x - 58 * k, b.get_center().y)
		if own: D._text("Авсан", q, 16, Color(.72, .92, .60)); continue
		if g[0] == "baatar": D._text("%d" % PRICE3, q + Vector2(-46 * k, 0), 17, Color(.75, .55, .5)); ui.draw_line(q + Vector2(-54, 5) * k, q + Vector2(-38, -6) * k, Color(.95, .35, .28), 2.5 * k, true)
		ui.draw_texture_rect_region(T.get_tex(), Rect2(q + Vector2(-26, -15) * k, Vector2(30, 30) * k), T.item("zoos")); D._text("%d" % g[1], q + Vector2(18 * k, 0), 20, YELLOW if can else Color(.8, .7, .6))
	D.uge.flag(ui, note[0], r.position.x - 6 * k, r.end.y, r.size.y - 30 * k, r.position.x - 10 * k)
	var L := Vector2(r.get_center().x, r.end.y - 24 * k); D._text("«%s»" % note[0], L, 15, Color(1, .93, .78)); if D.pad.keys: D._text("↑ ↓ сонгох   Enter авах   Esc гарах", Vector2(r.get_center().x, r.end.y + 16 * k), 13, Color(.9, .9, .85))
	var e := shut_box().get_center(); D.bi.glow(ui, e, 32 * k, Color(.80, .14, .10)); for s in [-1, 1]: ui.draw_line(e + Vector2(-6, -6 * s) * k, e + Vector2(6, 6 * s) * k, Color(1, .97, .9), 3.2 * k, true)

# ---- үзэгдэл
func stage(d: float) -> void:
	var i := n_(); clock += d; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; camel.gaze_ = camel.gaze_.lerp(Vector2(-20, 6), 1.0 - exp(-d * 1.5)); camel.step(d); note[1] += d; body.vel = 0.0; body.duck = lerpf(body.duck, 0.0, 1.0 - exp(-d * 9.0))
	var hx := at(s_(-1.35, 1.25)); var mx := at(s_(-.55, 1.62)); var y0 := yaw_to(body.position, hx)
	match scene:
		"meet", "deal", "none":
			var hop: float = maxf(0.0, sin(clampf((st - .25) / .5, 0.0, 1.0) * PI)) if i == 0 else 0.0; body.lift = hop * .32; if i == 0 and D.duu.up("naimhop", st, .75): D.duu.play("bonk", .8); D.duu.play("clank", .5, 1.3)
			var f: float = 150.0 if i in [5, 9] else 0.0; go(H, hx, yaw_to(hx, body.position) if f != 150.0 else 175.0, d, 2.0); go(B, mx, yaw_to(mx, body.position) if i != 25 else yaw_to(mx, hx), d, 2.2); body.rotation.y = lerp_angle(body.rotation.y, deg_to_rad({18: 200.0, 9: 160.0}.get(i, y0)), 1.0 - exp(-d * 6.0))
			if i == 0: body.tip = Vector3(0, 0, 3.0 * sin(clock * 34.0) * .5)
			elif i == 3:
				hatless = 1.0 if t > .7 else hatless; nod(body, Vector3(12, 30 if t > 1.0 else 0, 0), d); if D.duu.up("naimhat", t, .7): D.duu.play("clank", .6)
			elif i == 10: nod(body, Vector3(4, 15.0 * sin(t * 5.5) * smoothstep(1.9, 1.3, t), 0), d)
			elif i in [6, 12, 16, 18]:
				nod(body, Vector3(13 if i == 12 else 10, 0, 0), d)
				if i == 18:
					opened = maxf(opened, smoothstep(.6, 1.5, t)); if D.duu.up("naimlid", t, .6): D.duu.play("chest", .9)
			else: nod(body, Vector3(-4 if i in [2, 26] else 2, 0, 0), d)
			nod(H, Vector3(2, 0, 0), d); nod(B, Vector3({25: -16, 11: 12}.get(i, -6), 0, 0), d)
		"shop": go(H, hx, yaw_to(hx, body.position), d, 2.0); go(B, mx, yaw_to(mx, body.position), d, 2.2); body.rotation.y = lerp_angle(body.rotation.y, deg_to_rad(y0), 1.0 - exp(-d * 6.0)); nod(body, Vector3(2, 0, 0), d)
		"bye":
			H.vel = 0.0; B.vel = 0.0; var to := yaw_to(H.position, body.position); H.rotation.y = lerp_angle(H.rotation.y, deg_to_rad(to), 1.0 - exp(-d * 7.0)); B.rotation.y = lerp_angle(B.rotation.y, deg_to_rad(to), 1.0 - exp(-d * 7.0)); body.rotation.y = lerp_angle(body.rotation.y, deg_to_rad(to + 180.0), 1.0 - exp(-d * 7.0))
			if i == 1:   # борц нисэж ирнэ
				var a := clampf(t / .85, 0.0, 1.0); var p0: Vector3 = body.position + Vector3(0, 1.1, 0); var p1: Vector3 = H.position + Vector3(0, .85, 0); lump.visible = a < 1.0; lump.position = p0.lerp(p1, a) + Vector3(0, 1.1 * sin(a * PI), 0); lump.rotation = Vector3(-.3, 0, a * 9.0); lump.material_override.set_shader_parameter("when", clock)
				if D.duu.up("borts", t, .85): D.duu.play("pickup", .9)
				if t > .1 and t - d <= .1: D.duu.play("swing", .5)
			elif i == 2: nod(body, Vector3(6, 16.0 * sin(t * 5.0) * smoothstep(2.0, 1.4, t), 0), d); body.face.mood = "sad" if t < 1.7 else "smile"; H.rotation.y += .0
	_wear()
func view() -> Array:
	var i := n_(); var c: Vector3 = body.position; var h := at(s_(-1.35, 1.25))
	match scene:
		"meet", "deal", "none":
			if i in [0, 2]: return [c + Vector3(-.05, .78, 0), 2.9 if i == 0 else 2.3, -26.0, 6.0]
			if i in [1, 25]: return [at(s_(-.95, 1.45)) + Vector3(0, .58, 0), 2.8 if i == 1 else 2.5, 204.0 if i == 1 else 176.0, 9.0 if i == 1 else 11.0]
			if i in [8, 11, 20]: return [D.munkh.body.position + Vector3(.05, .56, 0), 2.35 if i != 11 else 2.0, 176.0, 8.0]
			if i in [5, 13, 15, 22]: return [h + Vector3(.10, .70, .1), 2.4, 158.0, 8.0]
			if i == 16: return [h + Vector3(.0, .66, 0), 1.75, 196.0, 5.0]
			if i in [9, 14]: return [c + Vector3(-.35, .80, .1), 3.3, -44.0, 6.0]
			if i in [18, 19]: return [stall.position + Vector3(-.15, .42, -.1), 2.5, -14.0, 24.0]
			if i == 3: return [c + Vector3(.35, .72, 0), 3.6, -18.0, 9.0]
			return [c + Vector3(-.05, .84, 0), 2.35, -26.0, 5.0]
		"shop": return [c + Vector3(-.4, .55, .3), 4.2, -20.0, 16.0]
	if i == 0: return [c + Vector3(0, .85, 0), 3.0, yaw_to(c, D.hero.position), 5.0]
	if i == 1: return [D.hero.position + Vector3(.1, .72, 0), 3.0, D.hero.rotation_degrees.y - 14.0, 6.0]
	return [c + Vector3(-.05, .88, 0), 2.3, yaw_to(c, D.hero.position) + 12.0, 4.0]
func started(l: Array) -> void: quiet = 2.4 if scene == "bye" and n_() == 2 else (1.6 if scene == "bye" else 2.1); if scene == "meet" and n_() == 0: D.duu.play("creak", .7)
func closed(n: String) -> void:
	body.lift = 0.0; lump.visible = false; body.face.mood = "happy"
	match n:
		"meet", "deal":
			met = true; hatless = 1.0; if not poor: opened = 1.0; dealt = true; _wear(); _open_shop(); return
			_wear()
		"bye":
			if from_ == 0: told = true
			if gone: leave(); return
			gone = true; D.bag._give("borts", 1); D.bag.fresh += 1; leave(); D.bag.say("borts", "Борц цүнхэнд орлоо"); return
	leave()
