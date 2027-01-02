# Бүх дүрийн доорх зөөлөн сүүдэр: Жангар, Мөнх, бусад хүн, мангас, морь, амьтан. D = demo.gd
# Нэг MultiMesh, нэг удаагийн зураг (утсанд хямд). "suuder" бүлэгт орсон node бүрийн shade() хэлбэрээ хэлнэ: jangar3d.gd (хүн), foe.gd (мангас, морь, амьтан) өөрсдөө бүртгүүлдэг, шинэ дүрт юу ч нэмэх хэрэггүй.
extends MultiMeshInstance3D
const MAX := 60
var FAR := 13.0                      # үүнээс хол дүрд сүүдэр хийхгүй: «Тохиргоо» Сүүдэр (grafik.gd shade)
const SUN := Vector2(0.34, -0.10)    # нарны эсрэг зүг: дүрийн өндрийн хувиар
var DARK := 1.0; var CAST := 0.0     # «Сүүдэр» Бага: бүдэг. Өндөр: нарны эсрэг зүгт сунаж тусна
var D: Node
var buf := PackedFloat32Array(); var n := 0

func _ready() -> void:
	process_priority = 20; var q := PlaneMesh.new(); q.size = Vector2(2, 2); multimesh = MultiMesh.new(); multimesh.transform_format = MultiMesh.TRANSFORM_3D; multimesh.mesh = q; multimesh.instance_count = MAX; multimesh.visible_instance_count = 0; buf.resize(MAX * 12)
	custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# хүчийг хувиргалтын Y баганад дамжуулна (хавтгай торонд нөлөөгүй): нэмэлт өгөгдөл хэрэггүй. Камер руу бага зэрэг ойртуулж газарт шигдүүлэхгүй
	material_override = D._mat("shader_type spatial; render_mode unshaded, blend_mul, depth_draw_never, world_vertex_coords; varying float k; void vertex(){ k = length(MODEL_MATRIX[1].xyz); VERTEX += normalize(CAMERA_POSITION_WORLD - VERTEX) * .07; } void fragment(){ float r = length(UV - .5) * 2.; ALBEDO = mix(vec3(1.), vec3(.075, .105, .19), k * (1. - smoothstep(.22, 1., r))); }"); material_override.render_priority = -1
func _process(_d: float) -> void:
	n = 0; var S: Dictionary = D.gfx.pick("shadow"); FAR = S.shade; DARK = S.get("dark", 1.0); CAST = S.get("cast", 0.0); var eye: Vector3 = D.cam.global_position; var vp := get_viewport()
	if not D.bag.open: for c in get_tree().get_nodes_in_group("suuder"):
		if n > MAX - 3: break
		if not c.is_visible_in_tree() or c.get_viewport() != vp: continue
		var far: float = (c.global_position as Vector3).distance_to(eye); if far > FAR: continue
		for s in c.shade():
			var f := 1.0 - smoothstep(FAR - 4.0, FAR, far); _put(s, f); var l := minf(s[4] * .95, 2.6); if CAST > 0.0 and s[4] > .3 and n < MAX - 3: var to := SUN.normalized(); var up := maxf(0.0, s[3] - _h(s[0].x, s[0].y)); _put([s[0] + to * (l * .55 + up), Vector2(s[1].x * .72, l * .62), atan2(to.x, to.y), _h(s[0].x, s[0].y), 0.0, s[5] * CAST * (1.0 - clampf(up, 0.0, .8))], f)
	if n > 0: multimesh.buffer = buf
	multimesh.visible_instance_count = n
func _h(x: float, z: float) -> float: return 0.0 if D.fight else D.Field.height(x, z)
# s: [төв (x, z), хагас хэмжээ (хажуу, урт), өнцөг, улны өндөр (дэлхийн), биеийн өндөр, хүч]
func _put(s: Array, fade: float) -> void:
	var c: Vector2 = s[0]; var g := _h(c.x, c.y); var up := maxf(0.0, s[3] - g); if up > 2.4: return
	c += SUN * s[4] * (0.25 + up); g = _h(c.x, c.y); var e := 0.16; var gx := 0.0; var gz := 0.0
	if not D.fight: gx = clampf((_h(c.x + e, c.y) - _h(c.x - e, c.y)) / (2.0 * e), -1.0, 1.0); gz = clampf((_h(c.x, c.y + e) - _h(c.x, c.y - e)) / (2.0 * e), -1.0, 1.0)
	var w: float = s[1].x * (1.0 + up * 0.35); var l: float = s[1].y * (1.0 + up * 0.35); var a := Vector2(cos(s[2]), -sin(s[2])) * w; var b := Vector2(sin(s[2]), cos(s[2])) * l; var k: float = DARK * s[5] * fade * (1.0 - clampf(up * 0.42, 0.0, 0.75)); if k < 0.02: return
	var o := n * 12; buf[o] = a.x; buf[o + 1] = 0.0; buf[o + 2] = b.x; buf[o + 3] = c.x; buf[o + 4] = a.x * gx + a.y * gz; buf[o + 5] = k; buf[o + 6] = b.x * gx + b.y * gz; buf[o + 7] = g + 0.015; buf[o + 8] = a.y; buf[o + 9] = 0.0; buf[o + 10] = b.y; buf[o + 11] = c.y; n += 1
