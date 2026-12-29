# Шэйдэр бэлдэх: дүрс бүрийн будалтыг ачаалах үед нэг удаа (харагдахааргүй жижгээр) зурна. Үгүй бол хөтөч анх харагдах агшинд нь орчуулж, тулаан дунд гацна.
# Модонд байгаа бүх материалыг өөрөө олдог тул шинэ мангас, эффект нэмэхэд энд юу ч бичихгүй: зөвхөн _ready() дотроо материалаа үүсгэсэн байхад болно.
# Шалгах: shotspeed.gd-г MESA_GLSL=dump-тай ажиллуулахад тулааны үед шинэ шэйдэр гарах ёсгүй
extends Node3D
var D: Node
const EACH := 3
var count := 0; var done := false
func _ready() -> void:
	await get_tree().process_frame; var flat := {}; var many := {}; var ink := {}
	for n in D.find_children("*", "", true, false):
		if n is GeometryInstance3D:
			var into: Dictionary = many if n is MultiMeshInstance3D else flat; _take(n.material_override, into); _take(n.material_overlay, into); var m: Mesh = n.mesh if n is MeshInstance3D else (n.multimesh.mesh if n is MultiMeshInstance3D and n.multimesh else null)
			if m:
				for i in m.get_surface_count():
					_take(m.surface_get_material(i), into)
					if n is MeshInstance3D and i < n.get_surface_override_material_count(): _take(n.get_surface_override_material(i), into)
		elif n is CanvasItem and n.material is ShaderMaterial and n.material.shader: ink[n.material.shader] = n.material
	for s in D.Foes.Foe.shaders.values(): if not flat.has(s): var sm := ShaderMaterial.new(); sm.shader = s; flat[s] = sm
	var q := QuadMesh.new(); q.size = Vector2(0.0004, 0.0004); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q; mm.instance_count = 1; var todo := []; var old := []
	for m in flat.values(): todo.append([0, m])
	for m in many.values(): todo.append([1, m])
	for m in ink.values(): todo.append([2, m])
	count = todo.size()
	while not todo.is_empty() or not old.is_empty():   # кадр бүрд гуравхан: кино тоглож байх зуур ачаална (web/index.html WARM кадрын дотор)
		var now := []
		for w in todo.slice(0, EACH):
			var g: Node = MultiMeshInstance3D.new() if w[0] == 1 else (MeshInstance3D.new() if w[0] == 0 else ColorRect.new())
			if w[0] == 2: g.size = Vector2.ONE; g.material = w[1]; g.mouse_filter = Control.MOUSE_FILTER_IGNORE; D.ui.get_parent().add_child(g); D.ui.get_parent().move_child(g, 0)
			else:
				if w[0] == 1: g.multimesh = mm
				else: g.mesh = q
				g.material_override = w[1]; g.position = Vector3(0, 0, -0.6); g.extra_cull_margin = 9999.0; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; D.cam.add_child(g)
			now.append(g)
		D.field._soil_near(D.field.here, 9); todo = todo.slice(EACH); await get_tree().process_frame
		for g in old: g.queue_free()
		old = now
	done = true
func _take(m: Material, into: Dictionary) -> void:
	while m:
		if m is ShaderMaterial and m.shader and not into.has(m.shader): into[m.shader] = m
		m = m.next_pass
