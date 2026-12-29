# Сахиулын нутгийн оньсогын суурь: ovoo5.gd, shagai.gd, jil.gd, ayalguu.gd үүнээс удамшина. Тайлмагц remember(): эргэн тойрон ногоорч (field.gd lamps[N]), чулуун дээр сахиулын дурсамж гэрэлтэж, haalga.gd дэнг асаана.
# Загвар env/nutag.glb (tools/build_nutag.py). D = demo.gd
extends "res://scene.gd"
const WIDE := 9.5                    # дэнгийн ногооруулах радиус
var N := 0; var MEM := Vector2.ZERO  # хэддүгээр дэн; дурсамжийн чулууны байр
var done := false; var seen := {}; var fails := 0
var kin: Array = []                  # ойртоход л харагдах зүйлс
var art: Array = []; var glow := 0.0; var wide := 0.0
func kit_(n: String, to: Node3D = null, ink := 0.0055) -> Node3D:
	var o := thing(n, D.field if to == null else to, "nutag", ink); if to == null: kin.append(o)
	return o
func _memory(q: Vector2, bare := false) -> void:   # bare: чулуугүй, зөвхөн зураг (шагайн хаалганы ард)
	MEM = q; var o := kit_("ds") if not bare else Node3D.new(); if bare: D.field.add_child(o); kin.append(o)
	o.position = at(q); art = [kit_("d%d_n" % N, o), kit_("d%db_n" % N, o)]
	if not bare: for x in [-.62, -.2, .2, .62]: D.field._block(q + Vector2(x, -.12), .30, 99.0)
	_art()
func _art() -> void: for i in 2: ghost(art[i], 1.0 - smoothstep(.30 * i, .7 + .30 * i, glow))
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
func started(l: Array) -> void: quiet = 4.4 if scene == "mem" else 2.2
func closed(n: String) -> void:
	if n == "mem": glow = 1.0; _art(); _lamp(WIDE); leave(); D.haalga.light(N)
	else: leave()
func read_(s: float) -> void: if scene == "puzzle" and doc_t > s: doc = ""   # уншсаны дараа доод зурвас нуугдана: юуг ч халхлахгүй
func quit_word() -> String: return "Гарах" if scene == "puzzle" else "Алгасах"
func mem_spots() -> Array: return [MEM + Vector2(-.85, 2.15), MEM + Vector2(.80, 2.05)]
func stage(d: float) -> void:
	doc_t += d; if scene != "mem": return
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var P := mem_spots(); var a := at(P[0]); var b := at(P[1]); var m := at(MEM); var talk_ := line > 0
	go(H, a, yaw_to(a, m) if not talk_ else 60.0, d, 2.4); go(B, b, yaw_to(b, m) if not talk_ or L_()[0] == "m" else -70.0, d, 2.6); nod(H, Vector3(-7, 0, 0), d); nod(B, Vector3(-13, 0, 0), d)
	if D.duu.up("mem%d" % N, st, .05): D.duu.play("bloom", 1.0)
	wide = WIDE * smoothstep(0.0, 1.0, minf(1.0, st / 2.6)); _lamp(wide); if st < 2.6 and randf() < d * 40.0: var q := Vector2.from_angle(randf() * TAU) * minf(wide, 5.0); D.fx.add("leaf", at(MEM + Vector2(0, 1.6) + q) + Vector3(0, .1, 0), Vector3(randf_range(-.4, .4), randf_range(.8, 1.8), randf_range(-.4, .4)))
	var was := glow; glow = maxf(glow, clampf((st - 1.5) / 2.0, 0.0, 1.0)); _art(); if was == 0.0 and glow > 0.0: D.duu.play("mirror", .9)
	art[1].position.y = {0: .0, 1: .22 * (1.0 - smoothstep(.45, 1.0, glow)), 2: .0, 3: .0}[N]
	for i in 2: paint(art[i], 0.0, Vector3.ONE * (.86 + .14 * sin(st * 3.0 + i)))
func mem_view() -> Array:
	var m := at(MEM)
	if line == 0: return [m + Vector3(0, .84 - .06 * minf(st, 4.0), .3), 6.6 - .62 * minf(st, 4.0), -9.0 + 3.0 * minf(st, 4.0), 13.0 - 1.2 * minf(st, 4.0), 2.6]
	return [D.munkh.body.position + Vector3(-.10, .60, 0), 2.7, 152.0, 5.0, 3.0]
