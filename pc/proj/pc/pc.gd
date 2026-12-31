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
	if land and is_instance_valid(land): land.queue_free()
	kam = Kamer.new(); kam.P = self; kam.D = D; land = Orchin.new(); land.P = self; land.D = D; D.add_child(land); nut = Nutag.new(); nut.P = self; nut.D = D; D.field.add_child(nut); var g := Grafik.new(); g.P = self; g.D = D; D.gfx.queue_free(); D.gfx = g; D.add_child(g); g.set_level()
func _dress() -> void:
	for n in fresh: if is_instance_valid(n): _node(n); all.append(n)
	fresh.clear()
	for i in mini(40, all.size()):   # дараа нь солигдсон материалыг ээлжлэн шалгана
		at = (at + 1) % all.size()
		if is_instance_valid(all[at]): _node(all[at])
		else:
			all[at] = all[-1]; all.pop_back()
			if all.is_empty(): break
var quiet := OS.has_environment("PC_TEST")
func _process(d: float) -> void:
	if quiet and D and is_instance_valid(D) and D.ui: D.ui.visible = RenderingServer.render_loop_enabled   # шалгалтын горим: зураггүй кадрт бичвэр зурахгүй
	if land and D and is_instance_valid(D) and not D.menu.on: kam.step(d); land.step(d); var c: Transform3D = D.cam.global_transform; nut.step(c.origin, D.hero.position if c.basis.z.y > .5 else c.origin - c.basis.z * 7.0)

func _node(n: GeometryInstance3D) -> void:
	if n.has_meta("pc") or n.material_override is ShaderMaterial and n.material_override.shader and n.material_override.shader.resource_path.begins_with("res://pc/"): return
	if n is MeshInstance3D and nut and n.mesh and n.mesh.resource_name.begins_with("forest_") and nut.swap(n): return
	var m := n.material_override
	if m is ShaderMaterial and m.shader and not n.has_meta("k") and _body(n, m): return
	if m is ShaderMaterial and m.shader and not m.shader.code.begins_with(Tur.MARK): _mat(n, m)
	if m is ShaderMaterial and m.next_pass and m.next_pass is ShaderMaterial and m.next_pass.shader and not m.next_pass.shader.code.begins_with(Tur.MARK): _mat(n, m.next_pass)
	if m is ShaderMaterial and m.shader and not n.has_meta("k"):
		var k: String = m.shader.get_meta("k", "fx"); n.set_meta("k", k)
		if k in ["line", "blob"]: n.layers = 0
		elif k in ["world", "foe", "toon"]: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
# хүн дүр (jangar3d.gd ба удамшсан): dur.py-ийн бэлдсэн гадаргуу. Нуугдмал дүрийн хар төрх (foe_suuder.gd) өөрийн шэйдэртэй тул хэвээр
const BIET := preload("res://pc/sh/biet.gdshader")
var fsh: Shader
func _body(n: Node, m: ShaderMaterial) -> bool:
	var w := n.get_parent(); while w and not w.has_method("_who"): w = w.get_parent()
	if w == null or not ResourceLoader.exists("res://pc/tex/%s_a.webp" % w._who()) or m.shader.code.begins_with(Tur.MARK) and Tur.kind(m.shader.code) != "": return false
	var who: String = w._who()
	if Tur.kind(m.shader.code) == "line": n.set_meta("k", "line"); n.layers = 0; return true
	if Tur.kind(m.shader.code) != "toon" and not m.shader.code.contains("vec3 c = face(UV"): return false
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON; n.set_meta("k", "body"); m.next_pass = null
	if n.name == "face":
		if fsh == null: fsh = Shader.new(); fsh.code = Tur.face(m.shader.code)
		m.shader = fsh; m.set_shader_parameter("orm", t(who + "_o.webp")); m.set_shader_parameter("pore", t("arisnuh.png")); return true
	m.shader = BIET; for k in [["alb", "a"], ["nrm", "n"], ["orm", "o"]]: m.set_shader_parameter(k[0], t("%s_%s.webp" % [who, k[1]]))
	return true
func _mat(_n: GeometryInstance3D, m: ShaderMaterial) -> void:
	var s := m.shader; var k := Tur.kind(s.code); s.code = Tur.turn(s.code); s.set_meta("k", k)
	for n in ["had_a", "had_n", "uvs_a", "uvs_n", "shoroo_a", "shoroo_n"]: if s.code.contains("uniform sampler2D " + n): RenderingServer.shader_set_default_texture_parameter(s.get_rid(), n, t(n + ".png").get_rid())
