# Цөөн particle: агаарт хөвөх алтан тоос, хөлийн тоос, оч, сэлэмний мөр
extends Node3D
var air: CPUParticles3D
var step_: CPUParticles3D
var trail := MeshInstance3D.new()
var mesh := ImmediateMesh.new()
var path: Array = []                # [суурь, үзүүр, нас]
var bits := 1.0
var soft: GradientTexture2D

func _ready() -> void:
	soft = GradientTexture2D.new()
	soft.width = 64
	soft.height = 64
	soft.fill = GradientTexture2D.FILL_RADIAL
	soft.fill_from = Vector2(0.5, 0.5)
	soft.fill_to = Vector2(0.5, 0.0)
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	soft.gradient = g
	air = _make(30, 6.0, Color(1.0, 0.86, 0.52, 0.55), 0.018, true)
	air.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	air.emission_box_extents = Vector3(5, 1.2, 5)
	air.gravity = Vector3(0.05, 0.02, 0.03)
	air.initial_velocity_max = 0.12
	air.preprocess = 6.0
	air.emitting = true
	step_ = _make(14, 0.9, Color(0.46, 0.36, 0.25, 0.22), 0.15, false)
	step_.gravity = Vector3(0, 0.10, 0)
	step_.direction = Vector3.UP
	step_.spread = 70.0
	step_.initial_velocity_min = 0.10
	step_.initial_velocity_max = 0.35
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	trail.mesh = mesh
	trail.material_override = m
	trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(trail)

func _make(n: int, life: float, c: Color, size: float, add: bool) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = n
	p.lifetime = life
	p.emitting = false
	p.local_coords = false
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if add else BaseMaterial3D.BLEND_MODE_MIX
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = soft
	q.material = m
	p.mesh = q
	p.color = c
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	g.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	p.color_ramp = g
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.4
	add_child(p)
	return p

func level(b: float) -> void:
	bits = b
	air.amount = maxi(8, int(30 * b))
	step_.amount = maxi(6, int(14 * b))

func puff(at: Vector3, n: int, power := 1.0) -> void:   # газар дэлсэх тоос
	var p := _make(maxi(4, int(n * bits)), 1.0, Color(0.46, 0.36, 0.25, 0.26), 0.42 * power, false)
	p.one_shot = true
	p.explosiveness = 0.95
	p.direction = Vector3.UP
	p.spread = 85.0
	p.initial_velocity_min = 0.5 * power
	p.initial_velocity_max = 1.5 * power
	p.damping_min = 1.5
	p.damping_max = 2.5
	p.gravity = Vector3(0, 0.15, 0)
	_fire(p, at)

func spark(at: Vector3, dir: Vector3, n := 16) -> void:   # сэлэм шүргэх оч
	var p := _make(maxi(5, int(n * bits)), 0.42, Color(2.2, 1.35, 0.55, 1.0), 0.035, true)
	p.one_shot = true
	p.explosiveness = 1.0
	p.direction = dir
	p.spread = 48.0
	p.initial_velocity_min = 1.6
	p.initial_velocity_max = 4.2
	p.gravity = Vector3(0, -7, 0)
	p.particle_flag_align_y = false
	_fire(p, at)
	var f := _make(1, 0.10, Color(1.6, 1.15, 0.6, 0.9), 0.55, true)   # гялс хийх гэрэл
	f.one_shot = true
	f.explosiveness = 1.0
	f.gravity = Vector3.ZERO
	_fire(f, at)

func _fire(p: CPUParticles3D, at: Vector3) -> void:
	p.position = at
	p.emitting = true
	p.finished.connect(p.queue_free)

func step(d: float, eye: Vector3, hero: Node3D, swing: bool) -> void:
	air.position = Vector3(eye.x, hero.position.y + 0.9, eye.z)
	step_.position = hero.position + Vector3(0, 0.09, 0)
	step_.emitting = hero.vel > 1.3 or hero.act_name in ["roll", "hop"]
	for p in path: p[2] += d
	while not path.is_empty() and path[0][2] > 0.12: path.pop_front()
	if swing:
		var b: Array = hero.blade()
		var tip: Vector3 = b[1]
		if not path.is_empty():   # кадр хооронд нугалаагүй мөр
			var last: Array = path[-1]
			var far: float = (last[1] as Vector3).distance_to(tip)
			var n := clampi(int(far / 0.10), 1, 8)
			var c := hero.position + Vector3(0, 0.55, 0)
			for i in range(1, n):
				var u := float(i) / n
				var q: Vector3 = (last[1] as Vector3).lerp(tip, u)
				q = c + (q - c).normalized() * lerpf((last[1] - c).length(), (tip - c).length(), u)
				path.append([(last[0] as Vector3).lerp(b[0], u), q, d * (1.0 - u)])
		path.append([b[0], tip, 0.0])
	mesh.clear_surfaces()
	if path.size() < 2: return
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for p in path:
		var a := clampf(1.0 - p[2] / 0.12, 0.0, 1.0)
		a = a * a
		mesh.surface_set_color(Color(0, 0, 0))
		mesh.surface_add_vertex((p[0] as Vector3).lerp(p[1], 0.45))
		mesh.surface_set_color(Color(1.0, 0.80, 0.50) * a * 0.5)
		mesh.surface_add_vertex(p[1])
	mesh.surface_end()
