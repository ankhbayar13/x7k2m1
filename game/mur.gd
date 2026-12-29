# Оньсого 1 «Анчны мөр» (docs/ZOHIOL.txt): гурван салаа тус бүрийн гурван жимээс гүн, шинэ, чирсэн мөртэйг нь дагана. Буруу жим эргээд салаандаа ирнэ. Дараа нь хөх утас. D = demo.gd
# Байрлал field.gd FORK, TRAIL, TRUE_; загвар env/nuudel.glb mur_*, utas (tools/build_nuudel.py). Мөрийг ойроос харах: «Мөр хар» товч. Хоёр буруудвал Мөнх сэжүүр өгч, гурвын дараа зөв жим нь гялалзана
extends "res://scene.gd"
# салаа бүрийн [зүүн, дунд, баруун] жим: [мөр, чирсэн зураас, ойроос харахад Мөнхийн хэлэх нь]
const SIGN := [
	[["mur_gun", "mur_chir", "Гүн мөр, ирмэг нь шинэхэн. Хажууд нь хүнд юм чирчээ."], ["mur_us", "mur_chir", "Гүн мөр. Гэхдээ дотор нь ус тогтож, навч унажээ."], ["mur_guy", "", "Гүехэн мөр. Гар хоосон хүн өнгөрсөн байна."]],
	[["mur_guy", "mur_mochir", "Гүехэн мөр. Хажууд нь мөчрөөр арчсан юм шиг зураас."], ["mur_us", "mur_chir", "Ус нь хүйтэн, ирмэг нь нурсан. Хэд хоносон мөр."], ["mur_gun", "mur_chir", "Гүн мөр, ирмэг нь хурц. Бас чирсэн зураастай."]],
	[["mur_gun", "mur_chir", "Гүн, шинэ, чирсэн. Аавын гутлын ул шиг хээтэй."], ["mur_sav", "mur_chir", "Гүн, шинэ, чирсэн. Гэхдээ урд нь гурван хурц зураас байна."], ["mur_us", "", "Ус тогтсон хуучин мөр."]]]
const TALK := [["hush", "", {"m": "wow", "j": "calm"}, ""], ["m", "Яарах хэрэггүй. Аав мөрийг уншдаг байсан.", {"m": "calm", "j": "calm"}, "self"], ["m", "Гүн мөр ачаатай. Ус тогтсон мөр хуучин.", {"m": "bold", "j": "wow"}, "point"]]
const FALSE_ := [["m", "Хүлээ. Энд нэг мөр нь худлаа юм шиг байна.", {"m": "doubt", "j": "wow"}, "point"], ["j", "Мангас биднийг хуурах гэж байна. Сайн харъя.", {"j": "bold", "m": "bold"}, ""]]
const THREAD := [["hush", "", {"m": "wow", "j": "calm"}, ""], ["m", "Ээжийн алчуурын утас…", {"m": "sad", "j": "kind"}, "self"], ["m", "Санаатай үлдээсэн байна.", {"m": "happy", "j": "smile"}, ""]]
const LOOP := ["Эргээд энд ирчихлээ…", "Аав гүн, шинэ, чирсэн мөрийг л дагадаг байсан.", "Гурвууланг нь зэрэг хар: гүн үү, шинэ үү, юм чирсэн үү?"]
const LAST := ["Эргээд энд ирчихлээ…", "Хоёр мөр яг адилхан юм шиг. Урд талыг нь сайн хараарай.", "Хүн хумстай байдаггүй шүү дээ!"]
const BUSH := Vector2(-4.05, -60.6)    # хөх утастай бут
var solved := 0; var fails := 0; var seen := {}
var lane: Array = []; var bush: Node3D; var shine: ShaderMaterial; var spark: MeshInstance3D; var look_ := [0, 0]; var from := Vector3.ZERO

func _ready() -> void:
	var f: Node3D = D.field; var M := mesh_of("nuudel")
	for i in 3:
		var row := []
		for j in 3:
			var P: Array = F.TRAIL[i][j]; var c := Curve2D.new(); for n in P.size(): var a: Vector2 = P[maxi(n - 1, 0)]; var b: Vector2 = P[mini(n + 1, P.size() - 1)]; c.add_point(P[n], (a - b) / 6.0, (b - a) / 6.0)
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var s := 1.05; var n := 0; var end := minf(c.get_baked_length() - 0.6, 5.2)
			while s < end:   # баруун, зүүн хөл ээлжилж
				_print(st, M[SIGN[i][j][0]], c, s, 0.15 if n % 2 else -0.15, 1.12); s += 0.44; n += 1
			s = 1.2
			while SIGN[i][j][1] != "" and s < end: _print(st, M[SIGN[i][j][1]], c, s, 0.52 if j != 0 else -0.52, 0.94); s += 0.98
			var o: Node3D = f._prop(st.commit(), Vector3.ZERO, "step", f); (o.get_child(0) as Node3D).visible = false; row.append([o, c])
		lane.append(row)
	bush = f._prop(M.utas, at(BUSH), "step", f); var u: Node3D = thing("utas_n", bush); u.name = "utas"; f._block(BUSH, .22, 1.0, false)
	shine = D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 0.; void fragment(){ float w = fract(UV.y * .55 + TIME * .55); ALBEDO = vec3(1., .74, .26) * k * smoothstep(0., .5, UV.x) * smoothstep(1., .5, UV.x) * (.18 + .9 * smoothstep(.55, .98, w) * smoothstep(1., .98, w)); }")
	spark = MeshInstance3D.new(); spark.material_override = shine; spark.mesh = PlaneMesh.new(); spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; f.add_child(spark); spark.visible = false
func _print(st: SurfaceTool, m: Mesh, c: Curve2D, s: float, side: float, z: float) -> void:
	var p := c.sample_baked(s); var v := (c.sample_baked(s + 0.08) - c.sample_baked(s - 0.08)).normalized(); var q := p + Vector2(-v.y, v.x) * side; var y: float = F.base(q.x, q.y); var fw := Vector3(v.x, F.base(q.x + v.x * .3, q.y + v.y * .3) - F.base(q.x - v.x * .3, q.y - v.y * .3), v.y); fw.y /= 0.6; fw = fw.normalized(); var rt := fw.cross(Vector3.UP).normalized(); st.append_from(m, 0, Transform3D(Basis(rt, rt.cross(fw), -fw).scaled(Vector3.ONE * z), Vector3(q.x, y + 0.012, q.y)))
func _band(i: int, j: int) -> ArrayMesh:   # зөв жимийн дээгүүр гялалзах зурвас
	var c: Curve2D = lane[i][j][1]; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := 24
	for a in n + 1:
		var s := 0.5 + 4.8 * a / n; var p := c.sample_baked(s); var v := (c.sample_baked(s + .08) - c.sample_baked(s - .08)).normalized() * .55
		for e in [-1.0, 1.0]: st.set_uv(Vector2(e * .5 + .5, -s)); st.add_vertex(Vector3(p.x - v.y * e, F.base(p.x - v.y * e, p.y + v.x * e) + .05, p.y + v.x * e))
	return st.commit()
func keep() -> Dictionary: return {"solved": solved, "seen": seen}
func restore(d: Dictionary) -> void: solved = int(d.get("solved", 0)); seen = d.get("seen", {}); _dress()
func old(j: Dictionary) -> void:   # энэ хэсэг нэмэгдэхээс өмнөх хадгалалт: өнгөрсөн хүнийг буцаахгүй
	var z: float = D.hero.position.z; if j.get("parts", {}).get("quest", {}).get("won", {}).has("boss") or z < F.FORK[2].y - 6.0: solved = 3; seen = {"talk": true, "false": true, "utas": true}
	else: for i in 3: if z < F.FORK[i].y - 5.0: solved = i + 1; seen.talk = true
	_dress()
func _dress() -> void: bush.get_node("utas").visible = not seen.has("utas")
func goal_at() -> Vector3: return at(F.FORK[mini(solved, 2)])
func words() -> String: return "Зөв мөрийг ол  %d/3" % solved
func lane_near() -> Array:   # тоглогч аль жимийн мөрний дэргэд байна
	if solved > 2: return []
	var h := Vector2(D.hero.position.x, D.hero.position.z); var best := 1.15; var out := []
	for j in 3: for s in [1.7, 2.6]: var l: float = (lane[solved][j][1] as Curve2D).sample_baked(s).distance_to(h); if l < best: best = l; out = [solved, j]
	return out

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	var h: Vector3 = D.hero.position; for i in 3: var v: bool = absf(h.z - F.FORK[i].y) < 15.0; for q in lane[i]: q[0].visible = v
	bush.visible = far_(BUSH) < 15.0; spark.visible = solved < 3 and fails > 2 and absf(h.z - F.FORK[solved].y) < 12.0; if spark.visible: shine.set_shader_parameter("k", minf(1.0, float(shine.get_shader_parameter("k")) + d))
	if not idle_() or D.hero.busy() or not pair(): return
	if solved < 3:
		var here := far_(F.FORK[solved])
		if not seen.has("talk") and solved == 0 and here < 2.1: seen.talk = true; begin("talk", TALK); return
		if not seen.has("false") and solved == 2 and here < 1.9: seen["false"] = true; begin("false", FALSE_); return
		var q := Vector2(h.x, h.z)
		for j in 3:
			var P: Array = F.TRAIL[solved][j]
			if j == F.TRUE_[solved]:
				if q.distance_to(P[-1]) < 1.6 or q.distance_to(P[-2]) < 0.9: solved += 1; fails = 0; spark.visible = false; D.duu.play("done", .8); D.bag.say("", ["Зөв мөр! Цаашаа яв", "Зөв мөр! Нэг салаа үлдлээ", "Зөв мөрийг оллоо"][solved - 1]); return
			elif q.distance_to(P[-1]) < 0.95: fails += 1; begin("back", []); D.duu.play("fog", .7); return
	elif not seen.has("utas") and far_(BUSH) < 1.7: begin("utas", THREAD)
func use() -> String: return "Мөр хар" if idle_() and pair() and not lane_near().is_empty() else ""
func pressed() -> void: look_ = lane_near(); if not look_.is_empty(): begin("look", [["m", SIGN[look_[0]][look_[1]][2], {"m": "calm", "j": "calm"}, "point"]])

# ---- үзэгдэл
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body
	match scene:
		"talk", "false":
			var c: Vector2 = F.FORK[solved]; go(H, at(c + Vector2(-.35, 1.0)), 180.0 if line == 0 else 158.0, d, 1.4); go(B, at(c + Vector2(.45, .75)), 180.0 if line == 0 else -62.0, d, 1.6); nod(H, Vector3(10 if line == 0 else 3, 26 if line > 0 else 0, 0), d); nod(B, Vector3(14 if line == 0 else -8, 0, 0), d)
		"look":
			var c: Curve2D = lane[look_[0]][look_[1]][1]; var p := c.sample_baked(1.9); var v := (c.sample_baked(2.1) - c.sample_baked(1.7)).normalized(); var r := Vector2(-v.y, v.x); var sd := 1.0 if look_[1] == 0 else -1.0; var a := p + r * sd * .95 - v * .25; var b := p + r * sd * .75 + v * .60
			go(H, at(a), yaw_to(at(a), at(p)), d, 1.8); go(B, at(b), yaw_to(at(b), at(p)), d, 2.0); H.duck = lerpf(H.duck, .55, 1.0 - exp(-d * 4.0)); B.duck = lerpf(B.duck, .8, 1.0 - exp(-d * 4.0)); nod(H, Vector3(16, 0, 0), d); nod(B, Vector3(12, 0, 0), d)
		"back":   # манан бүрхэж, салаандаа эргэж ирнэ
			dark = clampf(st / .55, 0.0, 1.0) if st < .75 else clampf(1.0 - (st - .85) / .7, 0.0, 1.0); var c: Vector2 = F.FORK[solved]
			if st < .75: H.position += H.global_basis.z * d * .9; H.vel = 1.0; B.vel = 0.0
			elif st - d < .75: H.position = at(c + Vector2(-.3, 1.5)); B.position = at(c + Vector2(.45, 1.9)); H.rotation_degrees.y = 180.0; B.rotation_degrees.y = 180.0; H.vel = 0.0; aim = view()[0]; turn = view()[2]; spark.mesh = _band(solved, F.TRUE_[solved]); shine.set_shader_parameter("k", 0.0)
			else: H.vel = 0.0; B.vel = 0.0
			if st > 1.6: dark = 0.0; begin("again", [["m", (LAST if solved == 2 else LOOP)[mini(fails - 1, 2)] if fails < 4 else "Тэр гялалзсан мөрийг дагаад үзье.", {"m": "doubt" if fails < 3 else "bold", "j": "calm"}, ""]])
		"again": H.vel = 0.0; B.vel = 0.0; B.rotation.y = lerp_angle(B.rotation.y, deg_to_rad(-70.0), 1.0 - exp(-d * 6.0)); nod(B, Vector3(-8, 0, 0), d)
		"utas":
			var a := at(BUSH + Vector2(.95, .55)); var b := at(BUSH + Vector2(-.62, .50)); go(H, a, yaw_to(a, at(BUSH)), d, 1.5); go(B, b, yaw_to(b, at(BUSH)) if line < 2 else yaw_to(b, a), d, 1.7); nod(B, Vector3(4 if line < 2 else -10, 0, 0), d); nod(H, Vector3(4, 0, 0), d); bush.get_node("utas").visible = line < 1; veil = .9
func view() -> Array:
	match scene:
		"talk", "false": var c := at(F.FORK[solved]); return [c + Vector3(0, .1, -1.2), 6.4, 0.0, 46.0, 2.4] if line == 0 else [c + Vector3(.1, .62, .85), 3.0, 18.0, 8.0]
		"look": var p := (lane[look_[0]][look_[1]][1] as Curve2D).sample_baked(1.95); return [at(p) + Vector3(0, .12, .1), 3.1, 0.0, 58.0]
		"back": return [D.hero.position + Vector3(0, .5, 0), 5.0, 0.0, 44.0, 6.0]
		"again": return [D.munkh.body.position + Vector3(-.2, .60, 0), 3.0, 14.0, 9.0]
	return [at(BUSH) + Vector3(.10, .56, .2), 2.7, 6.0, 10.0]
func started(_l: Array) -> void: quiet = 1.8; if scene == "utas" and line == 1: D.duu.play("pickup", .7)
func closed(n: String) -> void:
	dark = 0.0; D.hero.duck = 0.0; D.munkh.body.duck = 0.0; veil = 0.0
	if n == "utas": seen.utas = true; _dress()
	elif n == "back": D.hero.position = at(F.FORK[solved] + Vector2(-.3, 1.5))
	leave()
