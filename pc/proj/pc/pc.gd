# Компьютерын хувилбарын шинэ төрх. Автоматаар ачаалагдаж, ../game-ийн ажиллаж байгаа тоглоомыг ажиглана: тоглоомын кодод гар хүрэхгүй.
# Материал: шинэ node бүрийн шэйдэрийг tur.gd-ээр хувиргана (зурахын яг өмнө). Орчин: orchin.gd нар, тэнгэр, уул, өнгө.
extends Node
const Tur := preload("res://pc/tur.gd")
const Orchin := preload("res://pc/orchin.gd")
const Kamer := preload("res://pc/kamer.gd")
const Grafik := preload("res://pc/grafik.gd")
const Nutag := preload("res://pc/nutag.gd")
var D: Node                      # demo.gd
var kam: RefCounted; var land: Node3D; var nut: Node3D   # orchin.gd, nutag.gd
var fresh: Array = []            # дараагийн зураг хүртэл хувиргах node-ууд
var all: Array = []; var at := 0
var off := OS.has_environment("PC_OFF")
var tex := {}
func t(n: String) -> Texture2D:
	if not tex.has(n): tex[n] = load("res://pc/tex/%s" % n)
	return tex[n]

func _enter_tree() -> void:
	process_priority = 1000
	if off: return
	get_tree().node_added.connect(_added)
	RenderingServer.frame_pre_draw.connect(_dress)
func _added(n: Node) -> void:
	if n is GeometryInstance3D: fresh.append(n)
	elif n.scene_file_path == "res://demo.tscn": D = n; _begin.call_deferred()
func _begin() -> void:
	_bind()
	if land and is_instance_valid(land): land.queue_free()
	kam = Kamer.new(); kam.P = self; kam.D = D; D.kino.lit = true; land = Orchin.new(); land.P = self; land.D = D; D.add_child(land); nut = Nutag.new(); nut.P = self; nut.D = D; D.field.add_child(nut); var g := Grafik.new(); g.P = self; g.D = D; D.gfx.queue_free(); D.gfx = g; D.add_child(g); g.set_level(); preload("res://pc/mur.gd").fix(self, D); _early()
func _early() -> void:   # тоглолтын дундуур анх үүсдэг хоёр материалыг (Урт цагаан мангасын улаан нүд, хар утаа) эхэнд нь модонд гаргана: beldel.gd бусадтай хамт бэлдэнэ
	for f in D.foes.all: if f.has_method("eyes") and f.has_method("notch"): f.eyes(.02); f.eyes(0.0)
	var n := MeshInstance3D.new(); n.mesh = D.flee.ball; n.material_override = D.flee.smoke; n.visible = false; D.flee.add_child(n)
func _dress() -> void:
	for n in fresh: if is_instance_valid(n): _node(n); all.append(n)
	fresh.clear()
	for i in mini(40, all.size()):   # дараа нь солигдсон материалыг ээлжлэн шалгана
		at = (at + 1) % all.size()
		if is_instance_valid(all[at]): _node(all[at])
		else:
			all[at] = all[-1]; all.pop_back()
			if all.is_empty(): break
# ---- дуу, хадгалалт (duu.gd), кино ба нэрийн дэлгэц (ner.gd). Шалгалтын скриптэд (-s) асахгүй
const Duu := preload("res://pc/duu.gd")
const Ner := preload("res://pc/ner.gd")
var js: Node; var ner: CanvasLayer; var ice := false; var warm := 0
func _bind() -> void:
	if quiet or get_tree().current_scene != D: return
	if js == null: js = Duu.new(); js.P = self; add_child(js); if Ner.ok(): js.held = true; ner = Ner.new(); ner.P = self; ner.js = js; add_child(ner); ner.open(); warm = 64
	D.save.js = js; D.duu.js = js; D.options(D.save.settings())
	if ner == null and not js.has_meta("on"): js.set_meta("on", true); D.save._from_page(["load", js.rec.text] if js.has() else ["go"])
func _ice(on: bool) -> void: ice = on; D.process_mode = Node.PROCESS_MODE_DISABLED if on else Node.PROCESS_MODE_INHERIT; get_viewport().disable_3d = on
func enter(how: String, again: bool) -> void:   # ner.gd: new, load, go (зогссон газраасаа)
	warm = 0; _ice(false); js.held = false
	if how == "new" and again: js.rec = {}; D.save._from_page(["new"])
	elif how == "load": D.save._from_page(["load", js.rec.text])
	else:
		if how == "new": js.rec = {}; D.save._from_page(["go"])
		ner.done()
func shown() -> void: if ner: ner.done()
func title() -> void: D.save.now(); js.talk("", ""); js.held = true; _ice(true); ner.open()
func _notification(w: int) -> void: if w in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT] and js and not js.held and is_instance_valid(D): D.save.now()
func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.echo and e.keycode == KEY_F11: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_MAXIMIZED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

var quiet := OS.has_environment("PC_TEST")
func _process(d: float) -> void:
	if quiet and D and is_instance_valid(D) and D.ui: D.ui.visible = RenderingServer.render_loop_enabled   # шалгалтын горим: зураггүй кадрт бичвэр зурахгүй
	if D and is_instance_valid(D) and D.is_inside_tree() and not D.nums.is_empty(): _nums(d)
	if warm > 0: warm -= 1; if warm == 0: _ice(true)   # энэ хооронд beldel.gd бүх шэйдэрийг бэлдэнэ
	if land and D and is_instance_valid(D) and D.is_inside_tree() and is_instance_valid(land) and not D.menu.on and not ice: kam.step(d); land.step(d); var c: Transform3D = D.cam.global_transform; nut.step(c.origin, D.hero.position if c.basis.z.y > .5 else c.origin - c.basis.z * 7.0)

func _pass(n: MeshInstance3D) -> void:   # ойн захын уулын ам: цаасан уулын оронд tools/uul_am.py-ийн зураг. Саварын сүүдэр хэвээр
	var q := QuadMesh.new(); q.size = Vector2(140, 51); q.center_offset = Vector3(0, 17, -4.5); n.mesh = q; n.set_meta("pc", true); n.set_meta("k", "fx")
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = "shader_type spatial; render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled; uniform vec3 dim = vec3(1.); uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_disable; void fragment(){ vec4 c = texture(pic, UV); ALBEDO = mix(c.rgb, vec3(.62, .56, .50), .04 + .20 * smoothstep(.35, .85, UV.y)) * pow(dim, vec3(2.2)); ALPHA = c.a; }"
	m.set_shader_parameter("pic", t("uul_am.webp")); n.material_override = m; D.road.gate.dims.append(m); n.sorting_offset = -100.0
	for g in n.get_parent().get_parent().gate.mats: for w in GATE: g.set_shader_parameter(w, GATE[w])   # урд нь зогсох 3D хавцал, хаалга (uulam.gd): энэ зургийн манан, чулуутай нэг өнгө
const GATE := {"air": Vector3(.86, .79, .67), "tint": Vector3(.98, .91, .82), "soil": Vector3(1.02, .98, .66), "mist": .30}
func _nums(d: float) -> void:   # хохирлын тоо сануулгыг ("Үсэр!") халхлахгүй: доошоо гулсана
	var T: Node3D = D.f3; if not T.on or T.m == null or T.m.big or T.HINT.get(T.m.act, "") == "": return
	for n in D.nums:
		if n.size() < 5 or not String(n[1]).left(1).is_valid_int(): continue
		if n.size() == 5: n.append(0.0)
		var q := minf(d * 5.0, .62 - float(n[5])); n[0].y -= q; n[5] += q
func _node(n: GeometryInstance3D) -> void:
	if n.has_meta("pc") or n.material_override is ShaderMaterial and n.material_override.shader and n.material_override.shader.resource_path.begins_with("res://pc/"): return
	if n is MeshInstance3D and n.mesh and n.mesh.resource_name == "zam_uul": _pass(n); return
	if n is MeshInstance3D and nut and n.mesh and n.mesh.resource_name.begins_with("forest_") and nut.swap(n): return
	if n is MeshInstance3D and n.mesh is ArrayMesh and n.mesh.resource_name in SOFT and not n.mesh.has_meta("soft"): n.mesh.set_meta("soft", true); _soft(n.mesh)
	elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh is ArrayMesh and n.multimesh.mesh.resource_name in SOFT and not n.multimesh.mesh.has_meta("soft"): n.multimesh.mesh.set_meta("soft", true); _soft(n.multimesh.mesh)
	if n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh and n.multimesh.mesh.resource_name.ends_with("avmod"): n.custom_aabb = AABB(Vector3(-250, -30, -450), Vector3(500, 90, 700))
	var m := n.material_override
	if m is ShaderMaterial and m.shader and not n.has_meta("k") and _body(n, m): return
	if m is ShaderMaterial and m.shader and not m.shader.code.begins_with(Tur.MARK): _mat(n, m)
	if m is ShaderMaterial and m.next_pass and m.next_pass is ShaderMaterial and m.next_pass.shader and not m.next_pass.shader.code.begins_with(Tur.MARK): _mat(n, m.next_pass)
	if m is ShaderMaterial and m.shader and not n.has_meta("k"):
		var k: String = m.shader.get_meta("k", "fx"); n.set_meta("k", k)
		if k in ["line", "blob"]: n.layers = 0
		elif k in ["world", "foe", "toon"]: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
# том хад, хожуул, хана: ирмэгийг нь зөөлрүүлнэ (60 градусаас их ирмэг хурц хэвээр)
const SOFT := ["davaa_davaa0", "davaa_davaa1", "forest_ancient", "shine_broot", "shine_stump", "seer_hana", "zam_hana0", "zam_hana1", "nutag_gate", "zam_bul", "forest_menhir", "forest_deerstone", "forest_log", "forest_ovoo", "yum_ruin", "havtsal_yas"]
func _soft(m: ArrayMesh) -> void:
	var all_ := []
	for s in m.get_surface_count():
		var A := m.surface_get_arrays(s); all_.append([A, m.surface_get_material(s)]); var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]; var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]; if N.is_empty(): continue
		var by := {}; var keys: Array[Vector3i] = []; keys.resize(V.size())
		for i in V.size():
			var q := Vector3i((V[i] * 500.0).round()); keys[i] = q
			if by.has(q): by[q].append(i)
			else: by[q] = [i]
		var O := PackedVector3Array(); O.resize(N.size())
		for i in N.size():
			var a := Vector3.ZERO; var n := N[i]
			for j in by[keys[i]]: if n.dot(N[j]) > .42: a += N[j]
			O[i] = a.normalized()
		A[Mesh.ARRAY_NORMAL] = O
	m.clear_surfaces()
	for w in all_: m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, w[0]); m.surface_set_material(m.get_surface_count() - 1, w[1])
# хүн дүр (jangar3d.gd ба удамшсан): dur.py-ийн бэлдсэн гадаргуу. Нуугдмал дүрийн хар төрх (foe_suuder.gd) өөрийн шэйдэртэй тул хэвээр
const BIET := preload("res://pc/sh/biet.gdshader")
var fsh: Shader
func _body(n: Node, m: ShaderMaterial) -> bool:
	if m.shader.code.contains("uniform float melt"): return false   # нууц дүр: нүүр, үс, хувцас, гар бүгд өөрийн хав хар шэйдэрээрээ (эзэн 2026-12-30)
	var w := n.get_parent(); while w and not w.has_method("_who"): w = w.get_parent()
	if w == null or not ResourceLoader.exists("res://pc/tex/%s_a.webp" % w._who()) or m.shader.code.begins_with(Tur.MARK) and Tur.kind(m.shader.code) != "": return false
	var who: String = w._who()
	if Tur.kind(m.shader.code) == "line": n.set_meta("k", "line"); n.layers = 0; return true
	if Tur.kind(m.shader.code) != "toon" and not m.shader.code.contains("vec3 c = face(UV"): return false
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; n.set_meta("k", "body"); m.next_pass = null
	if n.name == "face":
		if fsh == null: fsh = Shader.new(); fsh.code = Tur.face(m.shader.code)
		m.shader = fsh; m.set_shader_parameter("orm", t(who + "_o.webp")); m.set_shader_parameter("pore", t("arisnuh.png")); return true
	m.shader = BIET; m.set_shader_parameter("gild", 1.0 if who in ["jangar", "hongor"] else 0.0); for k in [["alb", "a"], ["nrm", "n"], ["orm", "o"]]: m.set_shader_parameter(k[0], t("%s_%s.webp" % [who, k[1]]))
	return true
func _mat(_n: GeometryInstance3D, m: ShaderMaterial) -> void:
	if m.shader.code.contains("float claw") and _n is MeshInstance3D: var U: PackedVector2Array = _n.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]; m.set_shader_parameter("len", U[-1].y)
	if not conv.has(m.shader.code): conv[m.shader.code] = _turned(m.shader.code)
	raws.append(m.shader); m.shader = conv[m.shader.code]
# Хувиргасан шэйдэр нь үргэлж ШИНЭ Shader: хэрэглэгдэж байгаа шэйдэрийн code-ийг хэзээ ч бүү соль. Godot 4.5 (Mobile) тэр шэйдэрийн pipeline-ууд ард бэлдэгдэж
# байхад кодыг нь солиход гол урсгал, бэлдэгч хоёр бие биеэ хүлээж, тоглоом алдаа бичихгүйгээр бүрмөсөн гацдаг (godot#123060-тай нэг цоож)
var conv := {}; var raws: Array[Shader] = []   # эх код -> хувиргасан шэйдэр; raws: эх шэйдэрүүдийг устгахгүй барина (устгах нь мөн бэлдэгчийг хүлээдэг)
func _turned(c: String) -> Shader:
	var s := Shader.new(); s.code = Tur.turn(c); s.set_meta("k", Tur.kind(c))
	for n in ["had_a", "had_n", "uvs_a", "uvs_n", "shoroo_a", "shoroo_n"]: if s.code.contains("uniform sampler2D " + n): RenderingServer.shader_set_default_texture_parameter(s.get_rid(), n, t(n + ".png").get_rid())
	return s
