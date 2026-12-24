extends RefCounted
class_name Meshes

const TEAM := Color(1, 1, 1, 0)

const SKIN := Color(0.8, 0.58, 0.4)
const FUR := Color(0.45, 0.3, 0.16)
const DARK := Color(0.22, 0.15, 0.1)
const WOOD := Color(0.5, 0.33, 0.17)
const STEEL := Color(0.62, 0.62, 0.66)
const HORSE := Color(0.42, 0.26, 0.14)
const GOLD := Color(0.93, 0.72, 0.25)

static func _add(st: SurfaceTool, mesh: PrimitiveMesh, xf: Transform3D, col: Color) -> void:
	var arr := mesh.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	for i in idx:
		st.set_color(col)
		st.set_normal((xf.basis * n[i]).normalized())
		st.add_vertex(xf * v[i])

static func box(st: SurfaceTool, pos: Vector3, size: Vector3, col: Color, rot := Vector3.ZERO) -> void:
	var m := BoxMesh.new()
	m.size = size
	_add(st, m, Transform3D(Basis.from_euler(rot), pos), col)

static func cyl(st: SurfaceTool, pos: Vector3, rb: float, rt: float, h: float, col: Color, segs := 6, rot := Vector3.ZERO) -> void:
	var m := CylinderMesh.new()
	m.bottom_radius = rb
	m.top_radius = rt
	m.height = h
	m.radial_segments = segs
	m.rings = 0
	_add(st, m, Transform3D(Basis.from_euler(rot), pos), col)

static func ball(st: SurfaceTool, pos: Vector3, r: float, col: Color, segs := 6, rings := 3, squash := 1.0) -> void:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0 * squash
	m.radial_segments = segs
	m.rings = rings
	_add(st, m, Transform3D(Basis.IDENTITY, pos), col)

static func _finish(st: SurfaceTool) -> ArrayMesh:
	return st.commit()

static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st

static func _body(st: SurfaceTool, y: float, armor: Color) -> void:
	box(st, Vector3(0, y + 0.3, 0), Vector3(0.38, 0.46, 0.24), TEAM)
	box(st, Vector3(0, y + 0.1, 0), Vector3(0.42, 0.1, 0.27), armor)
	box(st, Vector3(0.24, y + 0.32, 0), Vector3(0.1, 0.4, 0.12), TEAM)
	box(st, Vector3(-0.24, y + 0.32, 0), Vector3(0.1, 0.4, 0.12), TEAM)
	ball(st, Vector3(0, y + 0.66, 0.01), 0.12, SKIN)
	cyl(st, Vector3(0, y + 0.8, 0), 0.15, 0.03, 0.2, FUR)
	cyl(st, Vector3(0, y + 0.72, 0), 0.16, 0.16, 0.06, FUR)

static func infantry() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0.09, 0.22, 0), Vector3(0.12, 0.44, 0.14), DARK)
	box(st, Vector3(-0.09, 0.22, 0), Vector3(0.12, 0.44, 0.14), DARK)
	_body(st, 0.44, DARK)
	cyl(st, Vector3(-0.32, 0.78, 0.05), 0.2, 0.2, 0.05, WOOD, 8, Vector3(0, 0, PI / 2))
	ball(st, Vector3(-0.35, 0.78, 0.05), 0.05, STEEL, 5, 2)
	box(st, Vector3(0.3, 0.95, 0.05), Vector3(0.04, 1.7, 0.04), WOOD)
	cyl(st, Vector3(0.3, 1.86, 0.05), 0.05, 0.0, 0.18, STEEL, 4)
	return _finish(st)

static func archer() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0.09, 0.22, 0), Vector3(0.12, 0.44, 0.14), DARK)
	box(st, Vector3(-0.09, 0.22, 0), Vector3(0.12, 0.44, 0.14), DARK)
	_body(st, 0.44, FUR)

	box(st, Vector3(-0.3, 0.8, 0.22), Vector3(0.04, 0.42, 0.04), WOOD, Vector3(0.35, 0, 0))
	box(st, Vector3(-0.3, 1.18, 0.16), Vector3(0.04, 0.38, 0.04), WOOD, Vector3(-0.55, 0, 0))
	box(st, Vector3(-0.3, 0.44, 0.16), Vector3(0.04, 0.38, 0.04), WOOD, Vector3(0.55, 0, 0))
	box(st, Vector3(-0.3, 0.82, 0.07), Vector3(0.015, 0.95, 0.015), Color(0.9, 0.85, 0.7))
	box(st, Vector3(0.1, 0.85, -0.16), Vector3(0.12, 0.4, 0.1), DARK, Vector3(0, 0, 0.3))
	return _finish(st)

static func _horse(st: SurfaceTool, col: Color, mane: Color) -> void:
	box(st, Vector3(0, 0.78, 0), Vector3(0.38, 0.4, 1.05), col)
	box(st, Vector3(0, 1.08, 0.55), Vector3(0.22, 0.5, 0.26), col, Vector3(-0.6, 0, 0))
	box(st, Vector3(0, 1.28, 0.78), Vector3(0.18, 0.18, 0.4), col, Vector3(0.35, 0, 0))
	box(st, Vector3(0, 1.25, 0.5), Vector3(0.06, 0.4, 0.2), mane, Vector3(-0.6, 0, 0))
	for p in [Vector3(0.12, 0.3, 0.38), Vector3(-0.12, 0.3, 0.38), Vector3(0.12, 0.3, -0.38), Vector3(-0.12, 0.3, -0.38)]:
		box(st, p, Vector3(0.1, 0.6, 0.12), col.darkened(0.15))
	box(st, Vector3(0, 0.75, -0.6), Vector3(0.08, 0.45, 0.1), mane, Vector3(0.5, 0, 0))
	box(st, Vector3(0, 1.0, 0), Vector3(0.44, 0.06, 0.5), TEAM)

static func cavalry() -> ArrayMesh:
	var st := _begin()
	_horse(st, HORSE, DARK)
	_body(st, 0.95, FUR)
	box(st, Vector3(0.3, 1.55, 0.35), Vector3(0.04, 0.04, 1.9), WOOD, Vector3(-0.35, 0, 0))
	box(st, Vector3(0.3, 1.75, 0.0), Vector3(0.02, 0.22, 0.18), TEAM, Vector3(-0.35, 0, 0))
	return _finish(st)

static func heavy() -> ArrayMesh:
	var st := _begin()
	_horse(st, Color(0.3, 0.22, 0.16), Color(0.12, 0.08, 0.05))
	box(st, Vector3(0, 0.95, 0.25), Vector3(0.44, 0.3, 0.5), STEEL.darkened(0.2))
	_body(st, 0.95, STEEL)
	box(st, Vector3(0, 1.36, 0), Vector3(0.4, 0.3, 0.26), STEEL)
	cyl(st, Vector3(0, 1.73, 0), 0.14, 0.02, 0.28, STEEL, 6)
	box(st, Vector3(0.3, 1.55, 0.35), Vector3(0.05, 0.05, 1.9), DARK, Vector3(-0.35, 0, 0))
	return _finish(st)

static func commander(team: Color) -> ArrayMesh:
	var st := _begin()
	_horse(st, Color(0.92, 0.9, 0.85), Color(0.75, 0.72, 0.68))
	box(st, Vector3(0, 1.0, 0), Vector3(0.46, 0.08, 0.52), GOLD)
	_body(st, 0.95, GOLD)
	box(st, Vector3(0, 1.36, 0), Vector3(0.42, 0.3, 0.27), GOLD)
	cyl(st, Vector3(0, 1.8, 0), 0.18, 0.02, 0.34, GOLD, 8)
	box(st, Vector3(0, 1.3, -0.18), Vector3(0.5, 0.6, 0.05), Color(0.6, 0.1, 0.08))

	box(st, Vector3(-0.35, 2.3, -0.1), Vector3(0.05, 3.2, 0.05), WOOD)
	cyl(st, Vector3(-0.35, 3.95, -0.1), 0.06, 0.0, 0.3, GOLD, 5)
	cyl(st, Vector3(-0.35, 3.55, -0.1), 0.05, 0.22, 0.55, Color(0.96, 0.96, 0.92), 7)
	return _finish(st)

static func corpse_marker() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 0.08, 0), Vector3(0.4, 0.16, 0.9), TEAM)
	ball(st, Vector3(0, 0.1, 0.55), 0.12, SKIN, 5, 2)
	return _finish(st)

static func dead_horse() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 0.2, 0), Vector3(0.45, 0.38, 1.05), HORSE.darkened(0.1))
	box(st, Vector3(0.1, 0.15, 0.75), Vector3(0.2, 0.18, 0.45), HORSE.darkened(0.1))
	box(st, Vector3(-0.3, 0.12, 0.1), Vector3(0.4, 0.14, 0.24), TEAM)
	return _finish(st)

static func arrow() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 0, 0), Vector3(0.05, 0.05, 1.1), Color(0.35, 0.22, 0.1))
	cyl(st, Vector3(0, 0, 0.6), 0.06, 0.0, 0.16, STEEL, 4, Vector3(PI / 2, 0, 0))
	box(st, Vector3(0, 0, -0.5), Vector3(0.14, 0.02, 0.14), Color(0.9, 0.9, 0.85))
	return _finish(st)

static func catapult_base(team: Color) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0.55, 0.55, 0), Vector3(0.18, 0.18, 2.6), WOOD)
	box(st, Vector3(-0.55, 0.55, 0), Vector3(0.18, 0.18, 2.6), WOOD)
	box(st, Vector3(0, 0.55, 1.1), Vector3(1.3, 0.16, 0.16), WOOD)
	box(st, Vector3(0, 0.55, -1.1), Vector3(1.3, 0.16, 0.16), WOOD)
	for z in [1.0, -1.0]:
		for x in [0.72, -0.72]:
			cyl(st, Vector3(x, 0.45, z), 0.45, 0.45, 0.12, DARK, 8, Vector3(0, 0, PI / 2))

	box(st, Vector3(0.5, 1.25, -0.3), Vector3(0.16, 1.5, 0.16), WOOD, Vector3(0.25, 0, 0))
	box(st, Vector3(-0.5, 1.25, -0.3), Vector3(0.16, 1.5, 0.16), WOOD, Vector3(0.25, 0, 0))
	box(st, Vector3(0, 1.95, -0.12), Vector3(1.2, 0.14, 0.14), WOOD)
	box(st, Vector3(0, 0.75, -1.0), Vector3(0.9, 0.4, 0.5), DARK)
	box(st, Vector3(0.8, 2.5, -1.0), Vector3(0.04, 1.6, 0.04), WOOD)
	box(st, Vector3(0.8, 3.1, -0.8), Vector3(0.03, 0.35, 0.4), team)
	return _finish(st)

static func catapult_arm() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 0, 0.9), Vector3(0.14, 0.14, 2.6), WOOD.lightened(0.1))
	box(st, Vector3(0, 0.05, 2.15), Vector3(0.45, 0.12, 0.45), DARK)
	ball(st, Vector3(0, 0.25, 2.15), 0.2, Color(0.55, 0.52, 0.48), 5, 3)
	return _finish(st)

static func rock() -> ArrayMesh:
	var st := _begin()
	ball(st, Vector3.ZERO, 0.45, Color(0.55, 0.52, 0.48), 6, 3)
	return _finish(st)

static func ger(team: Color) -> ArrayMesh:
	var st := _begin()
	var white := Color(0.94, 0.92, 0.86)
	cyl(st, Vector3(0, 0.85, 0), 2.6, 2.6, 1.7, white, 12)
	cyl(st, Vector3(0, 2.2, 0), 2.85, 0.45, 1.05, Color(0.9, 0.88, 0.82), 12)
	cyl(st, Vector3(0, 2.8, 0), 0.45, 0.35, 0.18, WOOD, 8)
	for y in [0.45, 1.3]:
		cyl(st, Vector3(0, y, 0), 2.63, 2.63, 0.1, team.darkened(0.2), 12)
	box(st, Vector3(0, 0.65, 2.6), Vector3(0.8, 1.3, 0.12), Color(0.85, 0.35, 0.12))
	box(st, Vector3(0, 0.65, 2.66), Vector3(0.62, 1.1, 0.04), Color(0.95, 0.65, 0.2))
	return _finish(st)

static func tower(team: Color) -> ArrayMesh:
	var st := _begin()
	for p in [Vector3(0.8, 0, 0.8), Vector3(-0.8, 0, 0.8), Vector3(0.8, 0, -0.8), Vector3(-0.8, 0, -0.8)]:
		box(st, p + Vector3(0, 2.4, 0), Vector3(0.2, 4.8, 0.2), DARK)
	box(st, Vector3(0, 1.6, 0), Vector3(1.8, 0.1, 0.1), WOOD, Vector3(0, 0, 0.7))
	box(st, Vector3(0, 3.2, 0), Vector3(1.8, 0.1, 0.1), WOOD, Vector3(0, 0, -0.7))
	box(st, Vector3(0, 4.8, 0), Vector3(2.2, 0.2, 2.2), WOOD)
	for s in [1, -1]:
		box(st, Vector3(1.05 * s, 5.2, 0), Vector3(0.1, 0.6, 2.2), WOOD.darkened(0.15))
		box(st, Vector3(0, 5.2, 1.05 * s), Vector3(2.2, 0.6, 0.1), WOOD.darkened(0.15))
	cyl(st, Vector3(0, 6.6, 0), 1.7, 0.0, 1.2, DARK.lightened(0.05), 4, Vector3(0, PI / 4, 0))
	for p in [Vector3(0.9, 5.9, 0.9), Vector3(-0.9, 5.9, 0.9), Vector3(0.9, 5.9, -0.9), Vector3(-0.9, 5.9, -0.9)]:
		box(st, p, Vector3(0.12, 1.2, 0.12), DARK)
	box(st, Vector3(0, 7.8, 0), Vector3(0.07, 2.0, 0.07), WOOD)
	box(st, Vector3(0.45, 8.4, 0), Vector3(0.9, 0.55, 0.04), team)
	return _finish(st)

static func fence_post() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 0.5, 0), Vector3(0.14, 1.0, 0.14), WOOD.darkened(0.1))
	box(st, Vector3(0, 0.75, 0.75), Vector3(0.08, 0.08, 1.5), WOOD)
	box(st, Vector3(0, 0.4, 0.75), Vector3(0.08, 0.08, 1.5), WOOD)
	return _finish(st)

static func flag(team: Color) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 1.6, 0), Vector3(0.08, 3.2, 0.08), WOOD)
	box(st, Vector3(0.5, 2.85, 0), Vector3(1.0, 0.6, 0.04), team)
	return _finish(st)

static func pine() -> ArrayMesh:
	var st := _begin()
	var g := Color(0.18, 0.36, 0.16)
	cyl(st, Vector3(0, 0.6, 0), 0.18, 0.14, 1.2, WOOD.darkened(0.2), 5)
	cyl(st, Vector3(0, 1.7, 0), 1.3, 0.25, 1.6, g, 7)
	cyl(st, Vector3(0, 2.7, 0), 1.0, 0.1, 1.5, g.lightened(0.08), 7)
	cyl(st, Vector3(0, 3.6, 0), 0.65, 0.0, 1.3, g.lightened(0.15), 7)
	return _finish(st)

static func rock_pile() -> ArrayMesh:
	var st := _begin()
	var c := Color(0.68, 0.62, 0.52)
	ball(st, Vector3(0, 0.6, 0), 1.4, c, 6, 3, 0.7)
	ball(st, Vector3(1.3, 0.4, 0.5), 0.9, c.darkened(0.1), 5, 3, 0.8)
	ball(st, Vector3(-1.1, 0.35, -0.4), 0.8, c.lightened(0.08), 5, 3, 0.8)
	ball(st, Vector3(0.2, 1.4, 0.1), 0.7, c.lightened(0.12), 5, 2, 1.0)
	return _finish(st)

static func bush() -> ArrayMesh:
	var st := _begin()
	ball(st, Vector3(0, 0.35, 0), 0.55, Color(0.38, 0.42, 0.16), 6, 3, 0.7)
	ball(st, Vector3(0.45, 0.28, 0.2), 0.4, Color(0.45, 0.46, 0.18), 5, 2, 0.7)
	return _finish(st)

static func flowers() -> ArrayMesh:
	var st := _begin()
	for i in 14:
		var a := float(i) * 2.4
		var r := 0.4 + 0.25 * float(i % 4)
		ball(st, Vector3(cos(a) * r, 0.12, sin(a) * r), 0.16, Color(0.72, 0.42, 0.85), 4, 2)
	return _finish(st)

static func larch() -> ArrayMesh:
	var st := _begin()
	var g := Color(0.36, 0.5, 0.2)
	cyl(st, Vector3(0, 1.4, 0), 0.2, 0.08, 2.8, WOOD.darkened(0.25), 5)
	for i in 4:
		var y := 1.9 + i * 1.15
		var r := 1.35 - i * 0.26
		cyl(st, Vector3(0, y, 0), r, r * 0.25, 1.25, g.lightened(0.04 * i), 7)
	cyl(st, Vector3(0, 6.9, 0), 0.3, 0.0, 0.9, g.lightened(0.2), 6)
	return _finish(st)

static func boulder() -> ArrayMesh:
	var st := _begin()
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 1.5
	m.radial_segments = 7
	m.rings = 4
	var arr := m.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var cache := { }
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in idx:
		var p := v[i]
		var key := Vector3i(roundi(p.x * 100), roundi(p.y * 100), roundi(p.z * 100))
		if not cache.has(key):
			cache[key] = p * rng.randf_range(0.82, 1.12)
		var q: Vector3 = cache[key]
		var shade := 0.9 + 0.12 * q.y
		st.set_color(Color(0.56 * shade, 0.53 * shade, 0.49 * shade))
		st.set_normal(q.normalized())
		st.add_vertex(q + Vector3(0, 0.45, 0))
	return _finish(st)

static func grass(col: Color) -> ArrayMesh:
	var st := _begin()
	for i in 4:
		var a := float(i) * 1.6
		var r := 0.12 + 0.06 * float(i % 3)
		var lean := Vector3(cos(a) * 0.35, 0, sin(a) * 0.35)
		cyl(st, Vector3(cos(a) * r, 0.32, sin(a) * r), 0.05, 0.0, 0.65 + 0.1 * float(i % 2), col.lightened(0.05 * float(i % 3)), 3, lean)
	return _finish(st)

static func pebbles() -> ArrayMesh:
	var st := _begin()
	for i in 6:
		var a := float(i) * 2.3
		var r := 0.3 + 0.35 * float(i % 4)
		var c := Color(0.62, 0.6, 0.56).darkened(0.08 * float(i % 3))
		ball(st, Vector3(cos(a) * r, 0.04, sin(a) * r), 0.12 + 0.04 * float(i % 3), c, 5, 2, 0.6)
	return _finish(st)

const STONE := Color(0.74, 0.69, 0.58)
const STONE_D := Color(0.55, 0.5, 0.42)

static func wall_seg(length: float, h: float, thick: float) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, h * 0.5, 0), Vector3(length, h, thick), STONE)
	box(st, Vector3(0, 0.35, 0.05), Vector3(length + 0.1, 0.7, thick + 0.25), STONE_D)
	box(st, Vector3(0, h * 0.55, thick * 0.5 + 0.02), Vector3(length, 0.12, 0.05), STONE_D)
	var n := int(max(2.0, floor(length / 1.6)))
	for i in n:
		var x := -length * 0.5 + (i + 0.5) * length / n
		box(st, Vector3(x, h + 0.45, thick * 0.5 - 0.25), Vector3(length / n * 0.55, 0.9, 0.5), STONE)
		box(st, Vector3(x, h + 0.25, -thick * 0.5 + 0.2), Vector3(length / n * 0.55, 0.5, 0.4), STONE_D)
	return _finish(st)

static func rubble(length: float, thick: float) -> ArrayMesh:
	var st := _begin()
	for i in 9:
		var x := -length * 0.5 + (i + 0.5) * length / 9.0
		var hh := 0.5 + fmod(float(i) * 0.618, 1.0) * 1.1
		box(st, Vector3(x, hh * 0.5, fmod(float(i) * 0.37, 1.0) * thick - thick * 0.5), Vector3(length / 7.0, hh, thick * 0.8), STONE_D if i % 2 == 0 else STONE, Vector3(0, float(i) * 0.7, 0.2))
	return _finish(st)

static func gatehouse(w: float, h: float, thick: float, team: Color) -> ArrayMesh:
	var st := _begin()
	for s in [-1.0, 1.0]:
		var x: float = s * (w * 0.5 + 1.6)
		box(st, Vector3(x, (h + 2.5) * 0.5, 0.3), Vector3(3.2, h + 2.5, thick + 1.4), STONE)
		for mx in [-1.0, 0.0, 1.0]:
			box(st, Vector3(x + mx * 1.1, h + 2.9, 0.3), Vector3(0.6, 0.8, thick + 1.4), STONE)
		cyl(st, Vector3(x, h + 4.0, 0.3), 2.3, 0.0, 2.2, TEAM, 4, Vector3(0, PI / 4, 0))
		box(st, Vector3(x, h + 6.3, 0.3), Vector3(0.08, 2.4, 0.08), WOOD)
		box(st, Vector3(x + 0.5, h + 7.0, 0.3), Vector3(1.0, 0.6, 0.04), TEAM)
	box(st, Vector3(0, h + 0.4, 0.3), Vector3(w + 0.4, 1.8, thick + 0.8), STONE)
	box(st, Vector3(0, h - 0.6, thick * 0.5 + 0.75), Vector3(w * 0.7, 0.7, 0.1), TEAM)
	return _finish(st)

static func gate_door(w: float, h: float) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, h * 0.5, 0), Vector3(w, h, 0.5), WOOD.darkened(0.1))
	for i in 5:
		box(st, Vector3(-w * 0.5 + (i + 0.5) * w / 5.0, h * 0.5, 0.28), Vector3(0.12, h, 0.08), WOOD.darkened(0.35))
	for y in [0.25, 0.75]:
		box(st, Vector3(0, h * y, 0.3), Vector3(w, 0.25, 0.08), STEEL.darkened(0.3))
	return _finish(st)

static func round_tower(h: float, r: float) -> ArrayMesh:
	var st := _begin()
	cyl(st, Vector3(0, h * 0.5, 0), r * 1.08, r, h, STONE, 10)
	cyl(st, Vector3(0, 0.4, 0), r * 1.2, r * 1.15, 0.8, STONE_D, 10)
	for i in 8:
		var a := TAU * i / 8.0
		box(st, Vector3(cos(a) * r * 0.92, h + 0.45, sin(a) * r * 0.92), Vector3(0.7, 0.9, 0.7), STONE, Vector3(0, -a, 0))
	cyl(st, Vector3(0, h + 1.9, 0), r * 1.15, 0.0, 3.0, TEAM, 10)
	box(st, Vector3(0, h + 4.2, 0), Vector3(0.08, 2.2, 0.08), WOOD)
	box(st, Vector3(0.55, h + 4.8, 0), Vector3(1.1, 0.65, 0.04), TEAM)
	for i in 3:
		var a2 := TAU * i / 3.0 + 0.4
		box(st, Vector3(cos(a2) * r * 1.0, h * 0.62, sin(a2) * r * 1.0), Vector3(0.25, 0.9, 0.25), DARK, Vector3(0, -a2, 0))
	return _finish(st)

static func palace(lv: int) -> ArrayMesh:
	var st := _begin()
	var w := 12.0 + lv * 0.8
	box(st, Vector3(0, 0.5, 0), Vector3(w + 3.0, 1.0, w * 0.8 + 3.0), STONE_D)
	for i in 3:
		box(st, Vector3(-w * 0.5 - 1.6 + i * 0.45, 0.25 + i * 0.25, 0), Vector3(1.0, 0.5 + i * 0.5, 4.0), STONE)
	box(st, Vector3(0, 3.2, 0), Vector3(w, 4.4, w * 0.8), Color(0.86, 0.8, 0.68))
	box(st, Vector3(-w * 0.5 - 0.05, 2.4, 0), Vector3(0.1, 2.8, 2.0), DARK)
	for z in [-1.0, 1.0]:
		for i in 4:
			box(st, Vector3(-w * 0.5 - 0.05, 3.6, z * (1.8 + i * 1.3)), Vector3(0.1, 1.2, 0.6), DARK)
	cyl(st, Vector3(0, 6.6, 0), w * 0.78, w * 0.3, 2.6, TEAM, 4, Vector3(0, PI / 4, 0))
	box(st, Vector3(0, 8.6, 0), Vector3(w * 0.55, 2.6, w * 0.45), Color(0.86, 0.8, 0.68))
	cyl(st, Vector3(0, 11.0, 0), w * 0.45, 0.0, 3.0, TEAM, 4, Vector3(0, PI / 4, 0))
	ball(st, Vector3(0, 12.8, 0), 0.5, GOLD, 6, 3)
	box(st, Vector3(0, 14.2, 0), Vector3(0.1, 2.6, 0.1), WOOD)
	box(st, Vector3(0.75, 14.9, 0), Vector3(1.5, 0.9, 0.05), TEAM)
	var n := 2 + mini(lv, 6) / 2
	for i in n:
		var a := TAU * i / n + PI / 4
		var p := Vector3(cos(a) * w * 0.62, 0, sin(a) * w * 0.5)
		cyl(st, p + Vector3(0, 3.5, 0), 1.3, 1.2, 7.0, Color(0.86, 0.8, 0.68), 8)
		ball(st, p + Vector3(0, 7.6, 0), 1.5, TEAM, 8, 4, 0.9)
		cyl(st, p + Vector3(0, 9.2, 0), 0.25, 0.0, 1.2, GOLD, 6)
	return _finish(st)

static func house(team: Color) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 1.2, 0), Vector3(4.0, 2.4, 3.0), Color(0.8, 0.74, 0.62))
	cyl(st, Vector3(0, 3.0, 0), 3.0, 0.2, 1.6, team.darkened(0.25), 4, Vector3(0, PI / 4, 0))
	box(st, Vector3(0, 0.8, 1.52), Vector3(0.8, 1.6, 0.06), DARK)
	return _finish(st)

static func ram(team: Color) -> ArrayMesh:
	var st := _begin()
	for x in [-1.1, 1.1]:
		for z in [-1.6, 1.6]:
			cyl(st, Vector3(x * 1.05, 0.55, z), 0.55, 0.55, 0.25, DARK, 8, Vector3(0, 0, PI / 2))
	box(st, Vector3(0, 0.9, 0), Vector3(2.2, 0.25, 4.6), WOOD)
	for x in [-1.0, 1.0]:
		for z in [-1.9, 0.0, 1.9]:
			box(st, Vector3(x, 1.9, z), Vector3(0.2, 2.0, 0.2), WOOD)
	box(st, Vector3(-0.7, 3.1, 0), Vector3(1.8, 0.15, 5.0), team, Vector3(0, 0, 0.6))
	box(st, Vector3(0.7, 3.1, 0), Vector3(1.8, 0.15, 5.0), team, Vector3(0, 0, -0.6))
	return _finish(st)

static func ram_log() -> ArrayMesh:
	var st := _begin()
	cyl(st, Vector3(0, 0, 0), 0.32, 0.32, 6.0, WOOD.darkened(0.15), 8, Vector3(PI / 2, 0, 0))
	cyl(st, Vector3(0, 0, 3.1), 0.42, 0.2, 0.6, STEEL, 8, Vector3(PI / 2, 0, 0))
	return _finish(st)

static func ladder(h: float) -> ArrayMesh:
	var st := _begin()
	for x in [-0.4, 0.4]:
		box(st, Vector3(x, h * 0.5, 0), Vector3(0.12, h, 0.12), WOOD)
	var n := int(h / 0.6)
	for i in n:
		box(st, Vector3(0, 0.4 + i * 0.6, 0), Vector3(0.8, 0.08, 0.08), WOOD.darkened(0.1))
	return _finish(st)

static func _lump(st: SurfaceTool, pos: Vector3, r: Vector3, col: Color, seed: int, rough := 0.18, segs := 9, rings := 5, lichen := Color(0, 0, 0, 0)) -> void:
	var m := SphereMesh.new()
	m.radius = 1.0
	m.height = 2.0
	m.radial_segments = segs
	m.rings = rings
	var arr := m.get_mesh_arrays()
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var cache := { }
	var g := RandomNumberGenerator.new()
	g.seed = seed
	var fn := FastNoiseLite.new()
	fn.seed = seed
	fn.frequency = 1.3
	for i in idx:
		var p := v[i]
		var key := Vector3i(roundi(p.x * 100), roundi(p.y * 100), roundi(p.z * 100))
		if not cache.has(key):
			var d := 1.0 + fn.get_noise_3dv(p * 1.0) * rough * 2.0 + g.randf_range(-rough, rough) * 0.5
			var q := p * d
			if q.y < -0.35:
				q.y = -0.35 + (q.y + 0.35) * 0.3
			cache[key] = q
		var q: Vector3 = cache[key]
		var shade := 0.82 + 0.22 * (q.y * 0.5 + 0.5)
		var c := col * shade
		if lichen.a > 0.0 and fn.get_noise_3dv(q * 2.3 + Vector3(9, 9, 9)) > 0.25 and q.y > -0.1:
			c = lichen * shade
		c.a = 1.0
		st.set_color(c)
		st.set_normal(q.normalized())
		st.add_vertex(pos + q * r)

static func boulder_v(k: int) -> ArrayMesh:
	var st := _begin()
	var cols := [Color(0.58, 0.56, 0.52), Color(0.66, 0.58, 0.46), Color(0.42, 0.41, 0.4), Color(0.6, 0.55, 0.5)]
	var lich := Color(0.55, 0.58, 0.36, 1.0)
	var c: Color = cols[k % cols.size()]
	match k % 4:
		0:
			_lump(st, Vector3(0, 0.45, 0), Vector3(1.1, 0.8, 0.95), c, 11 + k, 0.2, 10, 6, lich)
		1:
			_lump(st, Vector3(0, 0.55, 0), Vector3(0.9, 1.05, 0.8), c, 23 + k, 0.24, 9, 6, lich)
			_lump(st, Vector3(0.95, 0.25, 0.3), Vector3(0.5, 0.4, 0.45), c.darkened(0.08), 31 + k, 0.22, 7, 4)
		2:
			_lump(st, Vector3(0, 0.3, 0), Vector3(1.4, 0.55, 1.0), c, 47 + k, 0.16, 11, 5, lich)
		3:
			_lump(st, Vector3(-0.3, 0.45, 0), Vector3(0.85, 0.75, 0.8), c, 59 + k, 0.22, 9, 5, lich)
			_lump(st, Vector3(0.7, 0.35, 0.4), Vector3(0.6, 0.55, 0.55), c.lightened(0.06), 61 + k, 0.2, 8, 4)
			_lump(st, Vector3(0.2, 0.2, -0.75), Vector3(0.4, 0.3, 0.35), c.darkened(0.1), 67 + k, 0.2, 6, 3)
	return _finish(st)

static func stones_v(k: int) -> ArrayMesh:
	var st := _begin()
	var g := RandomNumberGenerator.new()
	g.seed = 300 + k
	var base := Color(0.62, 0.58, 0.52)
	for i in 6 + k % 3:
		var a := g.randf() * TAU
		var r := g.randf_range(0.0, 1.3)
		var s := g.randf_range(0.25, 0.7) * (1.4 if i == 0 else 1.0)
		var c := base.darkened(g.randf_range(-0.08, 0.2))
		_lump(st, Vector3(cos(a) * r, s * 0.45, sin(a) * r), Vector3(s, s * 0.75, s * 0.9), c, 400 + k * 10 + i, 0.2, 7, 4)
	return _finish(st)

static func pine_v(k: int) -> ArrayMesh:
	var st := _begin()
	var g := RandomNumberGenerator.new()
	g.seed = 700 + k
	var h := 5.2 + float(k % 3) * 0.9
	var trunk := Color(0.36, 0.24, 0.15)
	cyl(st, Vector3(0, h * 0.25, 0), 0.22, 0.1, h * 0.5, trunk, 6)
	var tiers := 5 + k % 3
	var greens := [Color(0.13, 0.3, 0.15), Color(0.16, 0.34, 0.17), Color(0.11, 0.27, 0.16)]
	for i in tiers:
		var f := float(i) / float(tiers)
		var y := 1.1 + f * (h - 1.6)
		var r := lerpf(1.55, 0.35, f) * g.randf_range(0.88, 1.1)
		var gc: Color = greens[(i + k) % 3]
		gc = gc.lightened(0.05 * f + g.randf_range(0.0, 0.04))
		var tilt := Vector3(g.randf_range(-0.08, 0.08), g.randf() * TAU, g.randf_range(-0.08, 0.08))
		cyl(st, Vector3(g.randf_range(-0.06, 0.06), y, g.randf_range(-0.06, 0.06)), r, r * 0.18, 1.15 + 0.2 * (1.0 - f), gc, 9, tilt)

		cyl(st, Vector3(0, y - 0.55, 0), r * 0.95, r * 1.02, 0.18, gc.darkened(0.18), 9, tilt)
	cyl(st, Vector3(0, h + 0.1, 0), 0.28, 0.0, 0.8, greens[k % 3].lightened(0.12), 6)
	return _finish(st)

static func larch_v(k: int) -> ArrayMesh:
	var st := _begin()
	var g := RandomNumberGenerator.new()
	g.seed = 900 + k
	var h := 7.0 + float(k % 3) * 1.0
	cyl(st, Vector3(0, h * 0.45, 0), 0.24, 0.06, h * 0.9, Color(0.4, 0.27, 0.17), 6)
	var lg := Color(0.4, 0.52, 0.22) if k % 2 == 0 else Color(0.48, 0.55, 0.24)
	var n := 6
	for i in n:
		var f := float(i) / float(n)
		var y := 2.2 + f * (h - 2.6)
		var r := lerpf(1.4, 0.35, f)
		for b in 3:
			var a := g.randf() * TAU
			var off := Vector3(cos(a), 0, sin(a)) * r * 0.45
			_lump(st, Vector3(off.x, y, off.z), Vector3(r * 0.75, 0.45, r * 0.75), lg.lightened(g.randf_range(-0.05, 0.08)), 1000 + k * 50 + i * 3 + b, 0.25, 6, 3)
	return _finish(st)

static func birch_v(k: int) -> ArrayMesh:
	var st := _begin()
	var g := RandomNumberGenerator.new()
	g.seed = 1500 + k
	var h := 4.8 + float(k % 3) * 0.7
	var white := Color(0.88, 0.86, 0.8)
	cyl(st, Vector3(0, h * 0.4, 0), 0.17, 0.09, h * 0.8, white, 6, Vector3(0.04 * (k % 3 - 1), 0, 0.03))
	for i in 5:
		box(st, Vector3(0, 0.6 + i * 0.7, 0), Vector3(0.36, 0.08, 0.36), Color(0.15, 0.13, 0.12), Vector3(0, g.randf() * TAU, 0))
	var leaf := Color(0.46, 0.6, 0.22) if k % 2 == 0 else Color(0.55, 0.64, 0.26)
	for c in 6:
		var a := g.randf() * TAU
		var r := g.randf_range(0.3, 1.0)
		var y := h * 0.72 + g.randf_range(-0.6, 1.0)
		var s := g.randf_range(0.8, 1.25)
		_lump(st, Vector3(cos(a) * r, y, sin(a) * r), Vector3(s, s * 0.85, s), leaf.lightened(g.randf_range(-0.06, 0.1)), 1600 + k * 20 + c, 0.28, 7, 4)
	return _finish(st)

static func tall_grass(k: int) -> ArrayMesh:
	var st := _begin()
	var g := RandomNumberGenerator.new()
	g.seed = 2000 + k
	var cols := [Color(0.56, 0.62, 0.26), Color(0.76, 0.68, 0.34), Color(0.47, 0.58, 0.24), Color(0.82, 0.72, 0.4)]
	for b in 7:
		var a := g.randf() * TAU
		var r := g.randf_range(0.0, 0.32)
		var root := Vector3(cos(a) * r, 0.0, sin(a) * r)
		var h := g.randf_range(0.55, 1.05)
		var w := g.randf_range(0.045, 0.075)
		var lean := Vector3(cos(a), 0, sin(a)) * g.randf_range(0.12, 0.35) * h
		var side := Vector3(-sin(a + 1.2), 0, cos(a + 1.2)) * w
		var mid := root + lean * 0.35 + Vector3(0, h * 0.55, 0)
		var tip := root + lean + Vector3(0, h, 0)
		var c: Color = cols[(b + k) % cols.size()]
		c = c.lightened(g.randf_range(-0.06, 0.06))
		var stiff := g.randf()
		var up := Vector3.UP
		var pts := [[root - side, 0.0], [root + side, 0.0], [mid + side * 0.6, 0.55], [mid - side * 0.6, 0.55], [tip, 1.0]]
		var tris := [[0, 1, 2], [0, 2, 3], [3, 2, 4]]
		for t in tris:
			for vi in t:
				var pv: Array = pts[vi]
				st.set_color(c)
				st.set_normal(up)
				st.set_uv(Vector2(stiff, pv[1]))
				st.add_vertex(pv[0])
	return _finish(st)
