# Сахиулын нутгийн оньсогын суурь: ovoo5.gd, shagai.gd, jil.gd, ayalguu.gd үүнээс удамшина. Тайлмагц remember(): эргэн тойрон ногоорч (field.gd lamps[N]), хадан дээр хоёр мөр үг алтан монгол бичгээр бичигдэж (hadan.gd), haalga.gd дэнг асаана.
# Загвар env/nutag.glb (tools/build_nutag.py), хад env/hadan.glb (tools/build_hadan.py). D = demo.gd
extends "res://scene.gd"
const Hadan := preload("res://hadan.gd")
const PEN := [.9, 4.8, 8.9]          # бичиж эхлэх, бичих хугацаа, уншиж дуустал нийт (сек)
const WIDE := 9.5                    # дэнгийн ногооруулах радиус
var N := 0; var MEM := Vector2.ZERO  # хэддүгээр дэн; бичээстэй хадны байр
var done := false; var seen := {}; var fails := 0
var kin: Array = []                  # ойртоход л харагдах зүйлс
var art: MeshInstance3D; var glow := 0.0; var wide := 0.0
func kit_(n: String, to: Node3D = null, ink := 0.0055) -> Node3D:
	var o := thing(n, D.field if to == null else to, "nutag", ink); if to == null: kin.append(o)
	return o
func _memory(q: Vector2, bare := false) -> void:   # bare: шагайн хаалганы цаад хананы хад
	MEM = q; var o := thing("had2" if bare else "had", D.field, "hadan", .006); kin.append(o); o.position = at(q); art = Hadan.new(); art.D = D; o.add_child(art); art.setup(N); art.position = Vector3(0, .58 if bare else 1.01, .066)
	if not bare:
		for x in [-.70, -.23, .23, .70]: D.field._block(q + Vector2(x, -.12), .30, 99.0)
		for z in [.9, 2.3]: D.field.open_.append(q + Vector2(.1, z))
	_art()
func _art(hot := 0.0) -> void: art.write(glow, hot)
func _lamp(r: float) -> void: wide = r; D.field.lamps[N] = Vector4(MEM.x, MEM.y + 1.6, r, 0.0)
func keep() -> Dictionary: return {"done": done, "seen": seen}
func restore(d: Dictionary) -> void: done = d.get("done", false); seen = d.get("seen", {}); fails = 0; glow = 1.0 if done else 0.0; _art(); _lamp(WIDE if done else 0.0); _lay()
func old(j: Dictionary) -> void: if j.get("parts", {}).get("quest", {}).get("won", {}).has("avarga") or D.hero.position.z < F.GATE.y + 1.0: restore({"done": true})   # өмнө нь энд хаалгагүй байсан
func _lay() -> void: pass                               # төлөвт тааруулж байрлуулна
func center() -> Vector2: return MEM
func goal_at() -> Vector3: return at(center())
func watch(r := 17.0) -> bool:   # step()-ийн эхэнд: ойр үед л зурна
	var near := far_(center()) < r; for o in kin: o.visible = near
	return near
func ready_() -> bool: return not done and idle_() and not D.hero.busy() and pair()
func remember(L: Array) -> void: done = true; doc = ""; begin("mem", [["hush", "", {"j": "wow", "m": "wow"}, ""]] + L)
func started(_l: Array) -> void: quiet = (PEN[2] if line == 0 else .7) if scene == "mem" else 2.2
func closed(n: String) -> void:
	if n == "mem": glow = 1.0; _art(); _lamp(WIDE); leave(); D.haalga.light(N)
	else: leave()
func read_(s: float) -> void: if scene == "puzzle" and doc_t > s: doc = ""   # уншсаны дараа доод зурвас нуугдана: юуг ч халхлахгүй
func mem_spots() -> Array: return [MEM + Vector2(-1.30, 1.55), MEM + Vector2(1.28, 1.50)]
func stage(d: float) -> void:
	doc_t += d; if scene != "mem": return
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var P := mem_spots(); var a := at(P[0]); var b := at(P[1]); var m := at(MEM); var talk_: bool = L_()[0] != "hush"
	go(H, a, yaw_to(a, m) if not talk_ else 60.0, d, 2.4); go(B, b, yaw_to(b, m) if not talk_ or L_()[0] == "m" else -70.0, d, 2.6); nod(H, Vector3(-7, 0, 0), d); nod(B, Vector3(-13, 0, 0), d)
	if D.duu.up("mem%d" % N, st, .05): D.duu.play("bloom", 1.0)
	wide = WIDE * smoothstep(0.0, 1.0, minf(1.0, st / 2.6)); _lamp(wide); if st < 2.6 and randf() < d * 40.0: var q := Vector2.from_angle(randf() * TAU) * minf(wide, 5.0); D.fx.add("leaf", at(MEM + Vector2(0, 1.6) + q) + Vector3(0, .1, 0), Vector3(randf_range(-.4, .4), randf_range(.8, 1.8), randf_range(-.4, .4)))
	var was := glow; glow = maxf(glow, clampf((st - PEN[0]) / PEN[1], 0.0, 1.0)); _art(1.0 - smoothstep(0.0, 1.4, st - PEN[0] - PEN[1])); if was == 0.0 and glow > 0.0: D.duu.play("mirror", .9)
	if glow > 0.0 and glow < 1.0 and randf() < d * 26.0: var q: Vector3 = art.tip(); if q.is_finite(): D.fx.add("alt", q + Vector3(randf_range(-.05, .05), 0, .02), Vector3(randf_range(-.25, .25), randf_range(-.1, .4), randf_range(.1, .4)))
func draw(ui: Control) -> void:   # кирилл хадмал: хүрээгүй, мөр нь хадан дээр бичигдэж эхлэхэд гарна
	super(ui); if scene != "mem" or L_()[0] != "hush": return
	var k: float = D.u(); var z: float = 19.0 * float(D.ts()); var y: float = D.size.y - 24 * k; var w := 470 * k * float(D.ts()); D.bi.band(ui, Rect2(D.size.x / 2 - w / 2, y - z * 2.5 * k, w, z * 3.6 * k), Color(D.bi.NIGHT, .62 * smoothstep(0.0, .9, st - PEN[0])))
	for i in 2: var t0: float = PEN[0] + PEN[1] * (art.me.second * i) - .2; D._text(art.me.ru[i], Vector2(D.size.x / 2, y - (1 - i) * z * 1.45 * k), z, Color(1, .97, .9, smoothstep(0.0, .7, st - t0)))
func mem_view() -> Array:
	if L_()[0] == "hush": var e := smoothstep(0.0, 1.0, minf(1.0, st / PEN[2])); return [at(MEM) + Vector3(0, .93, .1), lerpf(6.2, 5.5, e), lerpf(-7.0, 3.0, e), lerpf(8.0, 4.0, e), 2.6]
	return [D.munkh.body.position + Vector3(-.10, .60, 0), 2.7, 152.0, 5.0, 3.0]
