extends RefCounted
class_name Castle

const STONE := Color(0.7, 0.65, 0.56, 0.5)
const STONE_D := Color(0.55, 0.51, 0.44, 0.5)
const STONE_L := Color(0.78, 0.73, 0.63, 0.5)
const WOOD := Color(0.46, 0.3, 0.16, 0.7)
const WOOD_D := Color(0.32, 0.21, 0.11, 0.7)
const PLASTER := Color(0.84, 0.77, 0.64, 0.3)
const MUD := Color(0.7, 0.56, 0.4, 0.3)
const TEAM := Color(1, 1, 1, 0.0)
const TILE := Color(1, 1, 1, 0.12)
const IRON := Color(0.16, 0.16, 0.18, 1.0)
const DARK := Color(0.06, 0.05, 0.05, 1.0)
const GOLD := Color(0.93, 0.72, 0.25, 1.0)
const LACQUER := Color(0.55, 0.11, 0.07, 1.0)
const FELT := Color(0.9, 0.88, 0.82, 0.3)
const HAY := Color(0.82, 0.7, 0.36, 1.0)
const CLOTHS := [Color(0.85, 0.62, 0.2, 1.0), Color(0.22, 0.45, 0.62, 1.0), Color(0.86, 0.82, 0.72, 1.0), Color(0.42, 0.55, 0.25, 1.0)]

static func box(st: SurfaceTool, pos: Vector3, size: Vector3, col: Color, rot := Vector3.ZERO) -> void:
	Meshes.box(st, pos, size, col, rot)

static func cyl(st: SurfaceTool, pos: Vector3, rb: float, rt: float, h: float, col: Color, segs := 8, rot := Vector3.ZERO) -> void:
	Meshes.cyl(st, pos, rb, rt, h, col, segs, rot)

static func _begin() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st

static func window(st: SurfaceTool, pos: Vector3, w: float, h: float, ry: float) -> void:
	var b := Basis(Vector3.UP, ry)
	box(st, pos, Vector3(w, h, 0.12), DARK, Vector3(0, ry, 0))
	for s in [-1.0, 1.0]:
		box(st, pos + b * Vector3(s * (w * 0.5 + 0.06), 0, 0.04), Vector3(0.12, h + 0.12, 0.1), WOOD_D, Vector3(0, ry, 0))
	box(st, pos + b * Vector3(0, h * 0.5 + 0.08, 0.04), Vector3(w + 0.24, 0.14, 0.12), WOOD_D, Vector3(0, ry, 0))
	box(st, pos + b * Vector3(0, -h * 0.5 - 0.06, 0.1), Vector3(w + 0.3, 0.1, 0.24), STONE_L, Vector3(0, ry, 0))
	box(st, pos + b * Vector3(0, 0, 0.05), Vector3(0.05, h, 0.06), WOOD_D, Vector3(0, ry, 0))

static func slit(st: SurfaceTool, pos: Vector3, h: float, ry: float) -> void:
	var b := Basis(Vector3.UP, ry)
	box(st, pos, Vector3(0.14, h, 0.1), DARK, Vector3(0, ry, 0))
	box(st, pos + b * Vector3(0, 0, -0.01), Vector3(0.42, 0.1, 0.12), DARK, Vector3(0, ry, 0))
	box(st, pos + b * Vector3(0, -h * 0.5 - 0.05, 0.03), Vector3(0.36, 0.1, 0.12), STONE_L, Vector3(0, ry, 0))

static func torch(st: SurfaceTool, pos: Vector3, ry: float) -> void:
	var b := Basis(Vector3.UP, ry)
	box(st, pos + b * Vector3(0, 0, 0.18), Vector3(0.06, 0.06, 0.36), IRON, Vector3(0, ry, 0))
	cyl(st, pos + b * Vector3(0, 0.15, 0.36), 0.05, 0.07, 0.55, WOOD_D, 6)
	cyl(st, pos + b * Vector3(0, 0.45, 0.36), 0.09, 0.08, 0.12, DARK, 6)

static func wall_torches(length: float, h: float, thick: float) -> Array:
	var out := []
	var n := int(floor(length / 9.0))
	for i in n:
		var x := -length * 0.5 + (i + 0.5) * length / n
		out.append(Vector3(x, h * 0.62 + 0.55, thick * 0.5 + 0.36))
	return out

static func wall_seg(length: float, h: float, thick: float) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, h * 0.5, 0), Vector3(length, h, thick), STONE)
	box(st, Vector3(0, 0.55, 0.12), Vector3(length + 0.05, 1.1, thick + 0.5), STONE_D)
	box(st, Vector3(0, 1.15, 0.2), Vector3(length + 0.04, 0.14, thick + 0.62), STONE_D, Vector3(0.0, 0, 0))
	box(st, Vector3(0, h - 0.35, 0.0), Vector3(length, 0.22, thick + 0.28), STONE_L)

	box(st, Vector3(0, h + 0.22, thick * 0.5 - 0.28), Vector3(length, 0.45, 0.56), STONE)
	var n := int(max(2.0, floor(length / 1.5)))
	var mw := length / n
	for i in n:
		var x := -length * 0.5 + (i + 0.5) * mw
		box(st, Vector3(x, h + 0.95, thick * 0.5 - 0.28), Vector3(mw * 0.58, 1.05, 0.56), STONE)
		box(st, Vector3(x, h + 1.5, thick * 0.5 - 0.28), Vector3(mw * 0.62, 0.08, 0.62), STONE_L)
		if i % 2 == 0:
			slit(st, Vector3(x, h + 0.95, thick * 0.5 + 0.0), 0.7, 0.0)
	box(st, Vector3(0, h + 0.3, -thick * 0.5 + 0.18), Vector3(length, 0.6, 0.36), STONE_D)

	var ns := int(floor(length / 3.2))
	for i in ns:
		var x := -length * 0.5 + (i + 0.5) * length / ns
		slit(st, Vector3(x, h * 0.55, thick * 0.5 + 0.02), 1.1, 0.0)
		if i % 2 == 1:
			box(st, Vector3(x + 0.8, h - 0.7, thick * 0.5 + 0.25), Vector3(0.22, 0.18, 0.5), STONE_D)
	for p: Vector3 in wall_torches(length, h, thick):
		torch(st, p - Vector3(0, 0.55, 0.36), 0.0)

	if length > 12.0:
		for k in 6:
			box(st, Vector3(-length * 0.25 + k * 0.55, 0.42 + k * 0.78, -thick * 0.5 - 0.7), Vector3(0.6, 0.84 + k * 1.56, 1.4), STONE_D)
	return st.commit()

static func round_tower(h: float, r: float) -> ArrayMesh:
	var st := _begin()
	var segs := 16
	cyl(st, Vector3(0, h * 0.5, 0), r * 1.03, r, h, STONE, segs)
	cyl(st, Vector3(0, 0.7, 0), r * 1.22, r * 1.05, 1.4, STONE_D, segs)
	for y in [h * 0.36, h * 0.72]:
		cyl(st, Vector3(0, y, 0), r * 1.06, r * 1.06, 0.2, STONE_L, segs)

	for i in 14:
		var a := TAU * i / 14.0
		box(st, Vector3(cos(a) * (r + 0.15), h - 0.55, sin(a) * (r + 0.15)), Vector3(0.3, 0.7, 0.5), STONE_D, Vector3(0, -a + PI / 2, 0))
	cyl(st, Vector3(0, h + 0.05, 0), r + 0.45, r + 0.4, 0.5, STONE, segs)
	for i in 10:
		var a := TAU * i / 10.0
		box(st, Vector3(cos(a) * (r + 0.2), h + 0.85, sin(a) * (r + 0.2)), Vector3(0.95, 1.1, 0.5), STONE, Vector3(0, -a + PI / 2, 0))
		box(st, Vector3(cos(a) * (r + 0.2), h + 1.43, sin(a) * (r + 0.2)), Vector3(1.0, 0.08, 0.56), STONE_L, Vector3(0, -a + PI / 2, 0))

	cyl(st, Vector3(0, h + 1.85, 0), r + 1.05, r + 0.75, 0.3, TILE, segs)
	cyl(st, Vector3(0, h + 3.6, 0), r + 0.75, 0.15, 3.3, TILE, segs)
	Meshes.ball(st, Vector3(0, h + 5.35, 0), 0.28, GOLD, 6, 3)
	box(st, Vector3(0, h + 6.4, 0), Vector3(0.09, 2.1, 0.09), WOOD_D)

	for i in 4:
		var a := TAU * i / 4.0 + PI / 4
		var ry := -a + PI / 2
		window(st, Vector3(cos(a) * (r + 0.02), h * 0.82, sin(a) * (r + 0.02)), 0.6, 0.95, ry)
		slit(st, Vector3(cos(a + PI / 4) * (r * 1.02 + 0.02), h * 0.52, sin(a + PI / 4) * (r * 1.02 + 0.02)), 1.0, ry - PI / 4)
		slit(st, Vector3(cos(a) * (r * 1.03 + 0.02), h * 0.26, sin(a) * (r * 1.03 + 0.02)), 0.8, ry)
	tower_torch_brackets(st, h, r)
	return st.commit()

static func tower_torches(h: float, r: float) -> Array:
	var out := []
	for i in 2:
		var a := PI * i + PI / 2
		out.append(Vector3(cos(a) * (r + 0.45), h * 0.62 + 0.55, sin(a) * (r + 0.45)))
	return out

static func tower_torch_brackets(st: SurfaceTool, h: float, r: float) -> void:
	for p: Vector3 in tower_torches(h, r):
		var a := atan2(p.z, p.x)
		torch(st, Vector3(cos(a) * (r + 0.05), p.y - 0.55, sin(a) * (r + 0.05)), -a + PI / 2)

static func gatehouse(w: float, h: float, thick: float) -> ArrayMesh:
	var st := _begin()
	var th := h + 3.0
	for s in [-1.0, 1.0]:
		var x: float = s * (w * 0.5 + 1.9)
		box(st, Vector3(x, th * 0.5, 0.4), Vector3(3.8, th, thick + 2.0), STONE)
		box(st, Vector3(x, 0.6, 0.55), Vector3(4.2, 1.2, thick + 2.5), STONE_D)
		box(st, Vector3(x, th * 0.5, 0.4 + (thick + 2.0) * 0.5 + 0.06), Vector3(0.5, th, 0.12), STONE_L)
		box(st, Vector3(x, th - 0.3, 0.4), Vector3(4.1, 0.24, thick + 2.3), STONE_L)
		for mx in [-1.35, -0.45, 0.45, 1.35]:
			box(st, Vector3(x + mx, th + 0.55, 0.4 + (thick + 2.0) * 0.5 - 0.25), Vector3(0.55, 1.1, 0.5), STONE)
			box(st, Vector3(x + mx, th + 0.55, 0.4 - (thick + 2.0) * 0.5 + 0.25), Vector3(0.55, 1.1, 0.5), STONE)
		for mz in [-0.8, 0.8]:
			box(st, Vector3(x + s * 1.65, th + 0.55, 0.4 + mz), Vector3(0.5, 1.1, 0.55), STONE)

		cyl(st, Vector3(x, th + 1.25, 0.4), 3.1, 2.9, 0.25, TILE, 4, Vector3(0, PI / 4, 0))
		cyl(st, Vector3(x, th + 2.7, 0.4), 2.9, 0.12, 2.7, TILE, 4, Vector3(0, PI / 4, 0))
		Meshes.ball(st, Vector3(x, th + 4.15, 0.4), 0.22, GOLD, 6, 3)
		box(st, Vector3(x, th + 5.1, 0.4), Vector3(0.08, 1.9, 0.08), WOOD_D)
		window(st, Vector3(x, th - 1.6, 0.4 + (thick + 2.0) * 0.5 + 0.02), 0.6, 1.0, 0.0)
		slit(st, Vector3(x, h * 0.45, 0.4 + (thick + 2.0) * 0.5 + 0.02), 1.2, 0.0)
		window(st, Vector3(x, th - 1.6, 0.4 - (thick + 2.0) * 0.5 - 0.02), 0.6, 1.0, PI)
		torch(st, Vector3(x - s * 2.0, h * 0.62, 0.4 + (thick + 2.0) * 0.5 + 0.01), 0.0)

	var ar := w * 0.5 + 0.1
	var spring := h - 0.6 - ar * 0.55
	for i in 11:
		var a := PI * (i + 0.5) / 11.0
		var p := Vector3(cos(a) * (ar + 0.35), spring + sin(a) * (ar + 0.35) * 0.55, thick * 0.5 + 0.55)
		box(st, p, Vector3(0.62 if i != 5 else 0.8, 0.85 if i != 5 else 1.1, 0.4), STONE_L if i == 5 else STONE_D, Vector3(0, 0, a - PI / 2))
	box(st, Vector3(0, h + 0.55, 0.4), Vector3(w + 0.4, 2.3, thick + 1.6), STONE)

	for i in 7:
		var x2 := -w * 0.5 + (i + 0.5) * w / 7.0
		box(st, Vector3(x2, h + 1.6, thick * 0.5 + 1.25), Vector3(0.3, 0.6, 0.6), STONE_D)
	box(st, Vector3(0, h + 2.05, thick * 0.5 + 1.25), Vector3(w + 0.5, 0.5, 0.7), STONE)
	for i in 5:
		var x3 := -w * 0.5 + (i + 0.5) * w / 5.0
		box(st, Vector3(x3, h + 2.75, thick * 0.5 + 1.35), Vector3(0.7, 0.9, 0.45), STONE)

	for i in 7:
		var x4 := -w * 0.5 + 0.4 + i * (w - 0.8) / 6.0
		box(st, Vector3(x4, h - 0.25, thick * 0.5 - 0.15), Vector3(0.1, 0.9, 0.1), IRON)
		cyl(st, Vector3(x4, h - 0.8, thick * 0.5 - 0.15), 0.07, 0.0, 0.25, IRON, 4, Vector3(PI, 0, 0))
	box(st, Vector3(0, h - 0.25, thick * 0.5 - 0.15), Vector3(w - 0.4, 0.1, 0.1), IRON)

	for s in [-1.0, 1.0]:
		box(st, Vector3(s * (w * 0.5 + 1.0), h * 0.72, 0.4 + (thick + 2.0) * 0.5 + 0.1), Vector3(1.1, 3.0, 0.05), TEAM)
		box(st, Vector3(s * (w * 0.5 + 1.0), h * 0.72 + 1.55, 0.4 + (thick + 2.0) * 0.5 + 0.12), Vector3(1.4, 0.1, 0.1), WOOD_D)
		box(st, Vector3(s * (w * 0.5 + 1.0), h * 0.72 - 0.4, 0.4 + (thick + 2.0) * 0.5 + 0.13), Vector3(0.5, 0.5, 0.03), GOLD, Vector3(0, 0, PI / 4))
	return st.commit()

static func gate_torches(w: float, h: float, thick: float) -> Array:
	var out := []
	for s in [-1.0, 1.0]:
		var x: float = s * (w * 0.5 + 1.9) - s * 2.0
		out.append(Vector3(x, h * 0.62 + 0.55, 0.4 + (thick + 2.0) * 0.5 + 0.37))
	return out

static func gate_leaf(w: float, h: float, flip: bool) -> ArrayMesh:
	var st := _begin()
	var sgn := -1.0 if flip else 1.0
	var n := 5
	for i in n:
		var x := sgn * (i + 0.5) * w / n
		var c := WOOD if i % 2 == 0 else Color(0.5, 0.33, 0.18, 0.7)
		box(st, Vector3(x, h * 0.5, 0), Vector3(w / n - 0.03, h - (0.04 if i % 2 == 0 else 0.0), 0.32), c)
	for y in [0.16, 0.5, 0.84]:
		box(st, Vector3(sgn * w * 0.5, h * y, 0.18), Vector3(w, 0.2, 0.05), IRON)
		for i in 7:
			Meshes.ball(st, Vector3(sgn * (0.2 + i * (w - 0.4) / 6.0), h * y, 0.21), 0.045, IRON, 4, 2)
	box(st, Vector3(sgn * w * 0.5, h * 0.5, 0.18), Vector3(0.18, h * 0.62, 0.05), IRON, Vector3(0, 0, sgn * 0.72))
	cyl(st, Vector3(sgn * (w - 0.45), h * 0.42, 0.24), 0.16, 0.16, 0.05, IRON, 8, Vector3(PI / 2, 0, 0))
	for y in [0.2, 0.8]:
		box(st, Vector3(sgn * 0.35, h * y, 0.2), Vector3(0.7, 0.24, 0.06), IRON)
	return st.commit()

static func plank(len: float) -> ArrayMesh:
	var st := _begin()
	box(st, Vector3(0, 0, 0), Vector3(0.55, len, 0.3), WOOD)
	box(st, Vector3(0, len * 0.18, 0.17), Vector3(0.55, 0.2, 0.05), IRON)
	box(st, Vector3(0.12, len * 0.5 + 0.12, 0), Vector3(0.3, 0.3, 0.3), WOOD_D, Vector3(0, 0, 0.6))
	return st.commit()

static func chunk() -> ArrayMesh:
	var st := _begin()
	box(st, Vector3.ZERO, Vector3(0.6, 0.38, 0.45), STONE, Vector3(0.2, 0.4, 0.1))
	box(st, Vector3(0.18, 0.12, 0.05), Vector3(0.3, 0.25, 0.3), STONE_D, Vector3(0.5, 0.1, 0.7))
	return st.commit()

static func palace(lv: int) -> ArrayMesh:
	var st := _begin()
	var w := 12.0 + lv * 0.8
	var d := w * 0.72

	var cw := w + 8.0
	var cd := d + 8.0
	for s in [-1.0, 1.0]:
		box(st, Vector3(0, 1.0, s * cd * 0.5), Vector3(cw, 2.0, 0.6), STONE)
		box(st, Vector3(0, 2.1, s * cd * 0.5), Vector3(cw + 0.3, 0.25, 0.9), TILE)
		if s > 0.0:
			box(st, Vector3(cw * 0.5, 1.0, 0), Vector3(0.6, 2.0, cd), STONE)
	for s in [-1.0, 1.0]:
		box(st, Vector3(-cw * 0.5, 1.0, s * (cd * 0.25 + 1.6)), Vector3(0.6, 2.0, cd * 0.5 - 3.2), STONE)
	box(st, Vector3(cw * 0.5, 2.1, 0), Vector3(0.9, 0.25, cd + 0.3), TILE)
	for s in [-1.0, 1.0]:
		box(st, Vector3(-cw * 0.5, 2.1, s * (cd * 0.25 + 1.6)), Vector3(0.9, 0.25, cd * 0.5 - 3.2), TILE)

		box(st, Vector3(-cw * 0.5, 1.6, s * 2.3), Vector3(0.9, 3.2, 0.9), LACQUER)
		cyl(st, Vector3(-cw * 0.5, 3.45, s * 2.3), 0.95, 0.2, 0.6, TILE, 4, Vector3(0, PI / 4, 0))
	box(st, Vector3(-cw * 0.5, 3.0, 0), Vector3(0.4, 0.35, 4.6), LACQUER)
	cyl(st, Vector3(-cw * 0.5, 3.55, 0), 2.8, 0.6, 0.6, TILE, 4, Vector3(0, PI / 4, 0))

	box(st, Vector3(0, 0.03, 0), Vector3(cw - 0.8, 0.06, cd - 0.8), STONE_L)

	box(st, Vector3(0, 0.6, 0), Vector3(w + 3.0, 1.2, d + 3.0), STONE_D)
	box(st, Vector3(0, 1.24, 0), Vector3(w + 3.2, 0.1, d + 3.2), STONE_L)
	for i in 4:
		box(st, Vector3(-w * 0.5 - 1.5 - 0.4 * (4 - i), 0.15 + i * 0.3, 0), Vector3(0.45, 0.3 + i * 0.6, 4.4), STONE_L)
	for s in [-1.0, 1.0]:
		box(st, Vector3(-w * 0.5 - 2.3, 0.75, s * 2.4), Vector3(1.8, 1.5, 0.4), STONE)
		Meshes.ball(st, Vector3(-w * 0.5 - 3.0, 1.75, s * 2.4), 0.45, STONE_L, 6, 3)

	box(st, Vector3(0, 3.4, 0), Vector3(w - 1.6, 4.3, d - 1.6), PLASTER)
	box(st, Vector3(-w * 0.5 + 0.75, 2.75, 0), Vector3(0.12, 3.0, 2.2), DARK)
	box(st, Vector3(-w * 0.5 + 0.7, 4.45, 0), Vector3(0.14, 0.5, 2.8), GOLD)
	for s in [-1.0, 1.0]:
		for i in 3:
			Castle.window(st, Vector3(-w * 0.5 + 0.78, 3.5, s * (2.3 + i * 1.6)), 0.7, 1.4, -PI / 2)

	var nc := int(w / 1.8)
	for i in nc + 1:
		var x := -w * 0.5 + 0.3 + i * (w - 0.6) / nc
		for s in [-1.0, 1.0]:
			cyl(st, Vector3(x, 3.45, s * (d * 0.5 - 0.3)), 0.22, 0.22, 4.4, LACQUER, 8)
			box(st, Vector3(x, 1.3, s * (d * 0.5 - 0.3)), Vector3(0.6, 0.12, 0.6), STONE_L)
	var nz := int(d / 1.8)
	for i in nz + 1:
		var z := -d * 0.5 + 0.3 + i * (d - 0.6) / nz
		for s in [-1.0, 1.0]:
			cyl(st, Vector3(s * (w * 0.5 - 0.3), 3.45, z), 0.22, 0.22, 4.4, LACQUER, 8)
	box(st, Vector3(0, 5.75, 0), Vector3(w, 0.35, d), LACQUER)
	box(st, Vector3(0, 6.0, 0), Vector3(w + 0.2, 0.18, d + 0.2), Color(0.2, 0.42, 0.4, 1.0))

	var tiers := 2 + mini(lv, 6) / 3
	var y := 6.1
	var rw := w * 0.78
	var rd := d * 0.78
	for t in tiers:
		var sc := 1.0 - t * 0.3
		cyl(st, Vector3(0, y + 0.2, 0), rw * 1.05 * sc, rw * 0.92 * sc, 0.4, TILE, 4, Vector3(0, PI / 4, 0))
		cyl(st, Vector3(0, y + 1.35, 0), rw * 0.9 * sc, rw * 0.42 * sc, 1.9, TILE, 4, Vector3(0, PI / 4, 0))
		for cx in [-1.0, 1.0]:
			for cz in [-1.0, 1.0]:
				cyl(st, Vector3(cx * rw * 0.68 * sc, y + 0.55, cz * rw * 0.68 * sc), 0.12, 0.04, 0.8, GOLD, 4, Vector3(cz * 0.9, 0, -cx * 0.9))
		y += 2.3
		if t < tiers - 1:
			box(st, Vector3(0, y + 0.8, 0), Vector3(rw * 0.95 * (1.0 - (t + 1) * 0.3) * 1.15, 1.6, rw * 0.95 * (1.0 - (t + 1) * 0.3) * 1.15), PLASTER)
			for i in 4:
				var a := TAU * i / 4.0
				Castle.window(st, Vector3(cos(a) * rw * 0.58 * (1.0 - (t + 1) * 0.3), y + 0.8, sin(a) * rw * 0.58 * (1.0 - (t + 1) * 0.3)), 0.6, 0.8, -a + PI / 2)
			y += 1.6
	box(st, Vector3(0, y - 0.2, 0), Vector3(rw * 0.18, 0.5, rw * 0.18), GOLD)
	Meshes.ball(st, Vector3(0, y + 0.35, 0), 0.5, GOLD, 8, 4)
	cyl(st, Vector3(0, y + 1.0, 0), 0.12, 0.0, 1.1, GOLD, 6)
	box(st, Vector3(0, y + 2.5, 0), Vector3(0.1, 3.0, 0.1), WOOD_D)

	for cx in [-1.0, 1.0]:
		for cz in [-1.0, 1.0]:
			var p := Vector3(cx * (cw * 0.5 - 1.6), 0, cz * (cd * 0.5 - 1.6))
			for k in 4:
				var a := TAU * k / 4.0 + PI / 4
				cyl(st, p + Vector3(cos(a) * 1.0, 1.5, sin(a) * 1.0), 0.12, 0.12, 3.0, LACQUER, 6)
			box(st, p + Vector3(0, 0.15, 0), Vector3(2.6, 0.3, 2.6), STONE_L)
			cyl(st, p + Vector3(0, 3.2, 0), 2.0, 1.7, 0.3, TILE, 4, Vector3(0, PI / 4, 0))
			cyl(st, p + Vector3(0, 4.0, 0), 1.7, 0.1, 1.4, TILE, 4, Vector3(0, PI / 4, 0))
			Meshes.ball(st, p + Vector3(0, 4.8, 0), 0.18, GOLD, 6, 3)

	for s in [-1.0, 1.0]:
		box(st, Vector3(-cw * 0.5 - 1.2, 3.5, s * 5.0), Vector3(0.12, 7.0, 0.12), WOOD_D)
		Meshes.ball(st, Vector3(-cw * 0.5 - 1.2, 7.05, s * 5.0), 0.14, GOLD, 6, 3)

	for s in [-1.0, 1.0]:
		box(st, Vector3(-w * 0.5 - 0.3, 4.8, s * 1.8), Vector3(0.05, 0.6, 0.05), DARK)
	return st.commit()

static func palace_flags(lv: int) -> Array:
	var w := 12.0 + lv * 0.8
	var d := w * 0.72
	var cw := w + 8.0
	var tiers := 2 + mini(lv, 6) / 3
	var y := 6.1 + tiers * 2.3 + (tiers - 1) * 1.6
	return [Vector3(0, y + 3.6, 0), Vector3(-cw * 0.5 - 1.2, 6.6, -5.0), Vector3(-cw * 0.5 - 1.2, 6.6, 5.0)]

static func palace_lanterns(lv: int) -> Array:
	var w := 12.0 + lv * 0.8
	return [Vector3(-w * 0.5 - 0.3, 4.4, -1.8), Vector3(-w * 0.5 - 0.3, 4.4, 1.8)]

static func palace_size(lv: int) -> Vector2:
	var w := 12.0 + lv * 0.8
	return Vector2(w + 8.0, w * 0.72 + 8.0)

static func _house_mud(st: SurfaceTool, p: Vector3, ry: float, sx: float, sz: float, rnd: float) -> void:
	var b := Basis(Vector3.UP, ry)
	var h := 2.6 + rnd * 0.8
	var col := MUD if rnd < 0.5 else PLASTER
	box(st, p + Vector3(0, h * 0.5, 0), Vector3(sx, h, sz), col, Vector3(0, ry, 0))
	box(st, p + Vector3(0, h + 0.2, 0), Vector3(sx + 0.15, 0.4, sz + 0.15), col.darkened(0.08), Vector3(0, ry, 0))
	box(st, p + Vector3(0, h + 0.03, 0), Vector3(sx - 0.3, 0.08, sz - 0.3), WOOD_D, Vector3(0, ry, 0))
	for i in int(sx / 0.7):
		box(st, p + b * Vector3(-sx * 0.5 + 0.35 + i * 0.7, h - 0.25, sz * 0.5 + 0.2), Vector3(0.14, 0.14, 0.5), WOOD_D, Vector3(0, ry, 0))
	box(st, p + b * Vector3(-sx * 0.2, 0.95, sz * 0.5 + 0.02), Vector3(0.85, 1.9, 0.08), WOOD_D, Vector3(0, ry, 0))
	Castle.window(st, p + b * Vector3(sx * 0.25, 1.7, sz * 0.5 + 0.03), 0.55, 0.6, ry)
	if rnd > 0.3:
		box(st, p + b * Vector3(sx * 0.4, h + 0.75, -sz * 0.3), Vector3(0.45, 1.1, 0.45), col.darkened(0.15), Vector3(0, ry, 0))

static func _house_timber(st: SurfaceTool, p: Vector3, ry: float, sx: float, sz: float, rnd: float) -> void:
	var b := Basis(Vector3.UP, ry)
	var h := 2.4
	box(st, p + Vector3(0, 0.3, 0), Vector3(sx + 0.2, 0.6, sz + 0.2), STONE_D, Vector3(0, ry, 0))
	box(st, p + Vector3(0, h * 0.5 + 0.3, 0), Vector3(sx, h, sz), PLASTER, Vector3(0, ry, 0))
	for i in 4:
		var x := -sx * 0.5 + i * sx / 3.0
		box(st, p + b * Vector3(x, h * 0.5 + 0.3, sz * 0.5 + 0.03), Vector3(0.16, h, 0.08), WOOD_D, Vector3(0, ry, 0))
		box(st, p + b * Vector3(x, h * 0.5 + 0.3, -sz * 0.5 - 0.03), Vector3(0.16, h, 0.08), WOOD_D, Vector3(0, ry, 0))
	box(st, p + b * Vector3(0, 1.4, sz * 0.5 + 0.03), Vector3(sx, 0.14, 0.08), WOOD_D, Vector3(0, ry, 0))

	var rs := sz * 0.5 + 0.5
	var pitch := 0.62
	for s in [-1.0, 1.0]:
		var xf := Transform3D(Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, -s * pitch), p + b * Vector3(0, h + 0.3 + rs * 0.3, s * rs * 0.42))
		var m := BoxMesh.new()
		m.size = Vector3(sx + 0.6, 0.16, rs * 1.1)
		Meshes._add(st, m, xf, TILE)
	box(st, p + b * Vector3(0, h + 0.3 + rs * 0.62, 0), Vector3(sx + 0.7, 0.18, 0.22), WOOD_D, Vector3(0, ry, 0))
	box(st, p + b * Vector3(sx * 0.2, 1.3, sz * 0.5 + 0.06), Vector3(0.85, 1.9, 0.08), WOOD, Vector3(0, ry, 0))
	Castle.window(st, p + b * Vector3(-sx * 0.25, 1.9, sz * 0.5 + 0.06), 0.6, 0.6, ry)
	if rnd > 0.5:
		box(st, p + b * Vector3(-sx * 0.3, h + 1.2, 0), Vector3(0.5, 1.6, 0.5), STONE_D, Vector3(0, ry, 0))

static func _ger(st: SurfaceTool, p: Vector3, r: float) -> void:
	cyl(st, p + Vector3(0, 0.75, 0), r, r, 1.5, FELT, 12)
	cyl(st, p + Vector3(0, 1.9, 0), r + 0.1, 0.45, 0.85, FELT, 12)
	cyl(st, p + Vector3(0, 2.4, 0), 0.45, 0.4, 0.15, WOOD_D, 8)
	for y in [0.4, 1.1]:
		cyl(st, p + Vector3(0, y, 0), r + 0.03, r + 0.03, 0.08, Color(0.55, 0.12, 0.08, 1.0), 12)
	box(st, p + Vector3(r, 0.65, 0), Vector3(0.1, 1.3, 0.8), Color(0.62, 0.15, 0.08, 1.0))

static func barrel(st: SurfaceTool, p: Vector3) -> void:
	cyl(st, p + Vector3(0, 0.45, 0), 0.34, 0.34, 0.9, WOOD, 8)
	cyl(st, p + Vector3(0, 0.45, 0), 0.38, 0.38, 0.5, WOOD, 8)
	for y in [0.15, 0.75]:
		cyl(st, p + Vector3(0, y, 0), 0.37, 0.37, 0.06, IRON, 8)

static func crate(st: SurfaceTool, p: Vector3, s: float, ry: float) -> void:
	box(st, p + Vector3(0, s * 0.5, 0), Vector3(s, s, s), WOOD, Vector3(0, ry, 0))
	var b := Basis(Vector3.UP, ry)
	box(st, p + Vector3(0, s * 0.5, 0) + b * Vector3(0, 0, s * 0.5 + 0.01), Vector3(s * 0.15, s * 1.25, 0.03), WOOD_D, Vector3(0, ry, PI / 4))

static func well(st: SurfaceTool, p: Vector3) -> void:
	cyl(st, p + Vector3(0, 0.45, 0), 1.1, 1.1, 0.9, STONE, 12)
	cyl(st, p + Vector3(0, 0.92, 0), 1.15, 1.15, 0.08, STONE_L, 12)
	cyl(st, p + Vector3(0, 0.88, 0), 0.8, 0.8, 0.04, Color(0.05, 0.12, 0.16, 1.0), 12)
	for s in [-1.0, 1.0]:
		box(st, p + Vector3(s * 0.95, 1.6, 0), Vector3(0.14, 1.5, 0.14), WOOD_D)
	cyl(st, p + Vector3(0, 2.15, 0), 0.12, 0.12, 2.0, WOOD, 6, Vector3(0, 0, PI / 2))
	box(st, p + Vector3(0, 1.6, 0), Vector3(0.02, 1.0, 0.02), DARK)
	cyl(st, p + Vector3(0, 1.05, 0), 0.16, 0.13, 0.3, WOOD, 6)
	for s in [-1.0, 1.0]:
		var xf := Transform3D(Basis(Vector3.RIGHT, s * 0.7), p + Vector3(0, 2.75, s * 0.45))
		var m := BoxMesh.new()
		m.size = Vector3(2.3, 0.1, 1.2)
		Meshes._add(st, m, xf, TILE)

static func stall(st: SurfaceTool, p: Vector3, ry: float, cloth: Color) -> void:
	var b := Basis(Vector3.UP, ry)
	for x in [-1.1, 1.1]:
		for z in [-0.7, 0.7]:
			box(st, p + b * Vector3(x, 1.1, z), Vector3(0.1, 2.2, 0.1), WOOD_D, Vector3(0, ry, 0))
	box(st, p + Vector3(0, 0.85, 0), Vector3(2.3, 0.1, 1.5), WOOD, Vector3(0, ry, 0))
	var xf := Transform3D(Basis(Vector3.UP, ry) * Basis(Vector3.RIGHT, 0.25), p + b * Vector3(0, 2.25, 0.1))
	var m := BoxMesh.new()
	m.size = Vector3(2.7, 0.05, 1.9)
	Meshes._add(st, m, xf, cloth)
	for i in 4:
		var c: Color = [Color(0.85, 0.35, 0.1, 1), Color(0.9, 0.75, 0.2, 1), Color(0.4, 0.6, 0.2, 1), Color(0.6, 0.3, 0.5, 1)][i]
		Meshes.ball(st, p + b * Vector3(-0.8 + i * 0.53, 1.02, 0.2), 0.17, c, 5, 3)

static func cart(st: SurfaceTool, p: Vector3, ry: float) -> void:
	var b := Basis(Vector3.UP, ry)
	box(st, p + Vector3(0, 0.95, 0), Vector3(1.4, 0.5, 2.2), WOOD, Vector3(0, ry, 0))
	for s in [-1.0, 1.0]:
		cyl(st, p + b * Vector3(s * 0.8, 0.6, 0.2), 0.6, 0.6, 0.12, WOOD_D, 10, Vector3(0, ry, PI / 2))
	box(st, p + b * Vector3(0, 0.75, 1.9), Vector3(0.1, 0.1, 1.6), WOOD_D, Vector3(0, ry, 0))
	box(st, p + Vector3(0, 1.35, 0), Vector3(1.2, 0.4, 1.8), HAY, Vector3(0, ry, 0))

static func hay(st: SurfaceTool, p: Vector3, ry: float) -> void:
	box(st, p + Vector3(0, 0.35, 0), Vector3(1.2, 0.7, 0.8), HAY, Vector3(0, ry, 0))

static func woodpile(st: SurfaceTool, p: Vector3, ry: float) -> void:
	var b := Basis(Vector3.UP, ry)
	for r in 3:
		for i in 4 - r:
			cyl(st, p + b * Vector3((i - (3 - r) * 0.5) * 0.3, 0.15 + r * 0.26, 0), 0.13, 0.13, 1.4, WOOD, 6, Vector3(PI / 2, ry, 0))

static func town(hh: float, lv: int) -> Array:
	var st := _begin()
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242 + lv
	var ps := palace_size(lv)
	var px0 := 4.0 - ps.x * 0.5

	box(st, Vector3((-hh + px0) * 0.5, 0.04, 0), Vector3(px0 + hh - 1.0, 0.08, 5.0), STONE_L)
	for s in [-1.0, 1.0]:
		box(st, Vector3((-hh + px0) * 0.5, 0.09, s * 2.6), Vector3(px0 + hh - 1.0, 0.1, 0.3), STONE_D)

	for s in [-1.0, 1.0]:
		box(st, Vector3(0, 0.02, s * (hh - 5.5)), Vector3(hh * 2.0 - 8.0, 0.04, 3.2), Color(0.5, 0.4, 0.28, 1.0))
		box(st, Vector3(-hh + 5.5 + 3.0 * 0.0, 0.02, s * (hh * 0.5)), Vector3(3.2, 0.04, hh - 6.0), Color(0.5, 0.4, 0.28, 1.0))
	var chim := []

	for s in [-1.0, 1.0]:
		var x := -hh + 7.0
		while x < px0 - 3.0:
			var sx := rng.randf_range(3.2, 4.4)
			var sz := rng.randf_range(2.8, 3.6)
			var p := Vector3(x + sx * 0.5, 0, s * (4.6 + sz * 0.5))
			var rnd := rng.randf()
			if s < 0.0 and x < -hh + 16.0:
				x = -hh + 16.0
				continue
			if rnd < 0.55:
				_house_mud(st, p, 0.0 if s < 0.0 else PI, sx, sz, rnd)
				if rnd > 0.3:
					chim.append(p + Basis(Vector3.UP, 0.0 if s < 0.0 else PI) * Vector3(sx * 0.4, 3.0 + rnd * 0.8 + 1.4, -sz * 0.3))
			else:
				_house_timber(st, p, 0.0 if s < 0.0 else PI, sx, sz, rnd)
			x += sx + rng.randf_range(0.8, 1.8)

	for s in [-1.0, 1.0]:
		var x := -hh + 10.0
		var row_z: float = s * (ps.y * 0.5 + 3.6)
		while x < hh - 4.0:
			var sx := rng.randf_range(3.0, 4.2)
			var sz := rng.randf_range(2.6, 3.4)
			if absf(row_z) + sz * 0.5 > hh - 7.5:
				break
			var p := Vector3(x + sx * 0.5, 0, row_z + s * 0.0)
			var rnd := rng.randf()
			if rnd < 0.35:
				_ger(st, p, 1.7)
			elif rnd < 0.7:
				_house_mud(st, p, PI * 0.5 * (1.0 if s > 0.0 else -1.0) * 0.0 + (PI if s > 0.0 else 0.0), sx, sz, rnd)
				if rnd > 0.3:
					chim.append(p + Basis(Vector3.UP, PI if s > 0.0 else 0.0) * Vector3(sx * 0.4, 3.0 + rnd * 0.8 + 1.4, -sz * 0.3))
			else:
				_house_timber(st, p, PI if s > 0.0 else 0.0, sx, sz, rnd)
			x += sx + rng.randf_range(1.0, 2.2)

	for i in 3:
		_ger(st, Vector3(hh - 6.0, 0, -6.0 + i * 6.0), 1.6)

	well(st, Vector3(-hh + 10.5, 0, -7.0))
	return [st.commit(), chim]

static func clutter(hh: float, lv: int) -> ArrayMesh:
	var st := _begin()
	var rng := RandomNumberGenerator.new()
	rng.seed = 99 + lv
	var ps := palace_size(lv)
	var px0 := 4.0 - ps.x * 0.5
	for i in 3:
		stall(st, Vector3(-hh + 9.0 + i * 3.4, 0, -3.6 + 0.0), PI, CLOTHS[i % CLOTHS.size()])
	stall(st, Vector3(-hh + 18.5, 0, 3.7), 0.0, CLOTHS[3])
	for i in 10:
		var p := Vector3(rng.randf_range(-hh + 7.0, px0 - 2.0), 0, (1.0 if i % 2 == 0 else -1.0) * rng.randf_range(3.4, 4.0))
		match i % 4:
			0: barrel(st, p)
			1: crate(st, p, rng.randf_range(0.6, 0.9), rng.randf() * PI)
			2: hay(st, p, rng.randf() * PI)
			3:
				barrel(st, p)
				crate(st, p + Vector3(0.7, 0, 0.1), 0.7, 0.3)
	cart(st, Vector3(-hh + 6.0, 0, -9.0), 0.4)
	cart(st, Vector3(hh - 10.0, 0, hh - 9.5), 1.9)
	for s in [-1.0, 1.0]:
		woodpile(st, Vector3(hh - 9.0, 0, s * 9.5), PI / 2)
		for k in 3:
			barrel(st, Vector3(-hh + 4.2, 0, s * (6.5 + k * 0.8)))

	box(st, Vector3(-hh + 13.2, 0.3, -8.6), Vector3(2.0, 0.6, 0.6), WOOD)
	box(st, Vector3(-hh + 13.2, 0.55, -8.6), Vector3(1.8, 0.05, 0.4), Color(0.08, 0.18, 0.24, 1.0))
	return st.commit()

static func moat(d0: float, d1: float, bridge_hw: float) -> Array:
	var st := _begin()
	var wt := SurfaceTool.new()
	wt.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wy := 0.24
	for k in [d0, d1]:
		for side in 4:
			var n: Vector2 = [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1)][side]
			var t := Vector2(n.y, n.x)
			var off: float = 0.3 if k == d1 else -0.3
			var len: float = 2.0 * k + (0.6 if k == d1 else -0.6) + 0.6
			var c: Vector2 = n * (k + off)
			box(st, Vector3(c.x, 0.2, c.y), Vector3(absf(t.x) * len + absf(n.x) * 0.6, 0.45, absf(t.y) * len + absf(n.y) * 0.6), STONE_D)

	var strips := [Rect2(-d1, -d1, d1 - d0, 2.0 * d1), Rect2(d0, -d1, d1 - d0, 2.0 * d1), Rect2(-d0, -d1, 2.0 * d0, d1 - d0), Rect2(-d0, d0, 2.0 * d0, d1 - d0)]
	for r: Rect2 in strips:
		var a := Vector3(r.position.x, wy, r.position.y)
		var b := Vector3(r.end.x, wy, r.position.y)
		var c := Vector3(r.end.x, wy, r.end.y)
		var d := Vector3(r.position.x, wy, r.end.y)
		for q in [a, b, c, a, c, d]:
			wt.set_color(Color(0, 0, 0))
			wt.set_normal(Vector3.UP)
			wt.set_uv(Vector2(q.x, q.z) / 4.0)
			wt.add_vertex(q)
	return [st.commit(), wt.commit()]

static func bridge(d0: float, d1: float, hw: float, deck: float) -> ArrayMesh:
	var st := _begin()
	var x0 := -d1 - 1.4
	var x1 := -d0 + 1.4
	var len := x1 - x0
	var n := int(len / 0.45)
	for i in n:
		var x := x0 + (i + 0.5) * len / n
		box(st, Vector3(x, deck - 0.1, 0), Vector3(len / n - 0.04, 0.16, hw * 2.0 - (0.1 if i % 3 == 0 else 0.0)), WOOD if i % 2 == 0 else Color(0.5, 0.34, 0.19, 0.7))
	for s in [-1.0, 1.0]:
		box(st, Vector3((x0 + x1) * 0.5, deck - 0.28, s * (hw - 0.3)), Vector3(len, 0.3, 0.3), WOOD_D)
		for k in 5:
			var x := x0 + 0.3 + k * (len - 0.6) / 4.0
			box(st, Vector3(x, deck + 0.5, s * (hw + 0.05)), Vector3(0.16, 1.1, 0.16), WOOD_D)
		box(st, Vector3((x0 + x1) * 0.5, deck + 1.0, s * (hw + 0.05)), Vector3(len, 0.12, 0.12), WOOD)
		box(st, Vector3((x0 + x1) * 0.5, deck + 0.5, s * (hw + 0.05)), Vector3(len, 0.08, 0.08), WOOD)
	for x in [-d1, -d0]:
		for s in [-1.0, 1.0]:
			cyl(st, Vector3(x, deck * 0.5 - 0.2, s * (hw - 0.6)), 0.22, 0.22, deck + 0.6, WOOD_D, 6)
		box(st, Vector3(x + (0.9 if x == -d1 else -0.9), deck * 0.5 - 0.15, 0), Vector3(1.6, deck + 0.3, hw * 2.0 + 0.6), STONE_D)
	return st.commit()

static func flag_cloth() -> ArrayMesh:
	var st := _begin()
	var nx := 8
	var ny := 3
	for i in nx:
		for j in ny:
			var x0 := 1.6 * i / nx
			var x1 := 1.6 * (i + 1) / nx
			var y0 := 1.0 * j / ny
			var y1 := 1.0 * (j + 1) / ny
			var c := TEAM if i < nx - 1 else GOLD
			for v in [Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, y1, 0), Vector3(x0, y0, 0), Vector3(x1, y1, 0), Vector3(x0, y1, 0)]:
				st.set_color(c)
				st.set_normal(Vector3(0, 0, 1))
				st.set_uv(Vector2(v.x / 1.6, v.y))
				st.add_vertex(v - Vector3(0, 1.0, 0))
	return st.commit()

static func flame() -> ArrayMesh:
	var st := _begin()
	for k in 3:
		var a := PI * k / 3.0
		var dx := Vector3(cos(a), 0, sin(a)) * 0.16
		var top := Vector3(0, 0.62, 0)
		for v in [[-dx, 0.0, 0.0], [dx, 1.0, 0.0], [top, 0.5, 1.0]]:
			st.set_color(Color.WHITE)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(v[1], v[2]))
			st.add_vertex(v[0])
		for v in [[-dx, 0.0, 0.0], [Vector3(0, -0.1, 0), 0.5, -0.2], [dx, 1.0, 0.0]]:
			st.set_color(Color.WHITE)
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(v[1], v[2]))
			st.add_vertex(v[0])
	return st.commit()

const STONE_SHADER := "\nshader_type spatial;\nrender_mode cull_disabled;\nuniform vec4 team : source_color = vec4(1.0);\nuniform float dmg = 0.0;                 // gate leaves: cracks and splinters as the ram works\nuniform vec4 scars[16];                  // catapult hits on the walls: xyz centre, w radius\nuniform int nscars = 0;\nvarying vec3 v_col;\nvarying vec3 wp;\nvarying float kind;\nvarying float ly;\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nfloat noise(vec2 p) {\n\tvec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);\n\treturn mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);\n}\nvoid vertex() {\n\tkind = COLOR.a;\n\tvec3 c = kind < 0.2 ? team.rgb : COLOR.rgb;\n\tif (kind > 0.05 && kind < 0.2) { c = mix(team.rgb, vec3(0.50, 0.22, 0.15), 0.6) * 0.85; }   // fired roof tiles\n\tv_col = pow(c, vec3(2.2));\n\twp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;\n\tly = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y - MODEL_MATRIX[3].y;\n}\nvoid fragment() {\n\tvec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));\n\tif (dot(n, VIEW) < 0.0) { n = -n; }\n\tNORMAL = n;\n\tvec3 wn = normalize((INV_VIEW_MATRIX * vec4(n, 0.0)).xyz);\n\tfloat dist = length(VERTEX);\n\tfloat detail = 1.0 - smoothstep(45.0, 110.0, dist);\n\tvec3 col = v_col;\n\tfloat rough = 0.88;\n\tfloat u = abs(wn.x) > abs(wn.z) ? wp.z : wp.x;\n\tif (kind > 0.4 && kind < 0.6) {\n\t\t// cut stone: blocks in courses, mortar, bevelled edges, colour per block\n\t\tvec2 uv;\n\t\tvec2 sz = vec2(0.74, 0.38);\n\t\tif (abs(wn.y) > 0.7) { uv = wp.xz / vec2(0.85, 0.85); sz = vec2(0.85, 0.85); }\n\t\telse { uv = vec2(u, wp.y) / sz; }\n\t\tfloat row = floor(uv.y);\n\t\tuv.x += mod(row, 2.0) * 0.5 + hash(vec2(row, 3.1)) * 0.35;\n\t\tvec2 cell = floor(uv);\n\t\tvec2 f = fract(uv);\n\t\tfloat hb = hash(cell);\n\t\tfloat e = min(min(f.x, 1.0 - f.x) * sz.x, min(f.y, 1.0 - f.y) * sz.y);\n\t\tfloat mortar = 1.0 - smoothstep(0.015, 0.045, e);\n\t\tcol *= 0.7 + 0.46 * hb;\n\t\tfloat warm = hash(cell + 7.0);\n\t\tcol *= mix(vec3(0.92, 0.95, 1.02), vec3(1.08, 0.98, 0.86), warm);\n\t\tcol *= mix(1.0, 0.86 + 0.14 * smoothstep(0.0, 0.1, e), detail);\n\t\tcol = mix(col, col * 0.5, mortar * detail);\n\t\t// rain streaks and weathering stains\n\t\tfloat streak = noise(vec2(u * 2.2, wp.y * 0.12)) * 0.7 + noise(vec2(u * 6.0, wp.y * 0.3)) * 0.3;\n\t\tcol *= 1.0 - 0.32 * smoothstep(0.5, 0.85, streak) * (abs(wn.y) < 0.7 ? 1.0 : 0.0);\n\t\tfloat stain = noise(vec2(u, wp.y) * 0.22) * 0.7 + noise(wp.xz * 0.1) * 0.3;\n\t\tcol *= 0.78 + 0.36 * stain;\n\t\tcol = mix(col, col * vec3(0.85, 0.78, 0.62), smoothstep(0.6, 0.9, noise(vec2(u, wp.y) * 0.5 + 3.0)) * 0.6);   // old yellowed patches\n\t\t// moss near the ground and on ledges, lichen speckles\n\t\tfloat mz = (1.0 - smoothstep(0.1, 2.0, ly)) + smoothstep(0.75, 0.95, wn.y) * 0.8;\n\t\tfloat mn = noise(vec2(u, wp.y) * 0.9 + wp.xz * 0.3) * 0.6 + noise(vec2(u, wp.y) * 3.1) * 0.4;\n\t\tfloat moss = smoothstep(0.34, 0.62, mn * mz);\n\t\tcol = mix(col, vec3(0.05, 0.085, 0.022), moss * 0.85);\n\t\tfloat lich = step(0.93, hash(floor(vec2(u, wp.y) * 9.0))) * detail * step(abs(wn.y), 0.7);\n\t\tcol = mix(col, vec3(0.38, 0.36, 0.20), lich * 0.5);\n\t\t// cracks running through the stones\n\t\tfloat cn = noise(vec2(u * 0.8, wp.y * 0.8) + vec2(wp.y * 0.15, 0.0));\n\t\tfloat crack = 1.0 - smoothstep(0.0, 0.016, abs(cn - 0.5));\n\t\tfloat cmask = smoothstep(0.58, 0.78, noise(vec2(u * 0.18 + 7.0, wp.y * 0.22)));\n\t\tcol *= 1.0 - crack * cmask * 0.75 * detail;\n\t\trough = 0.92;\n\t} else if (kind > 0.6 && kind < 0.8) {\n\t\t// wood: grain and plank edges\n\t\tfloat g = noise(vec2(u * 1.5, wp.y * 14.0)) * 0.6 + noise(vec2(u * 8.0, wp.y * 40.0)) * 0.4;\n\t\tcol *= 0.8 + 0.35 * g;\n\t\tfloat knot = smoothstep(0.86, 0.95, noise(vec2(u, wp.y) * 3.3));\n\t\tcol *= 1.0 - 0.35 * knot * detail;\n\t\tif (dmg > 0.0) {\n\t\t\tfloat cr = 1.0 - smoothstep(0.0, 0.03, abs(noise(vec2(u * 1.3, wp.y * 0.9)) - 0.5));\n\t\t\tcol *= 1.0 - cr * smoothstep(0.1, 0.6, dmg) * 0.85;\n\t\t\tcol = mix(col, col * vec3(1.25, 1.1, 0.9), smoothstep(0.75, 0.9, noise(vec2(u * 3.0, wp.y * 2.0))) * dmg);\n\t\t}\n\t} else if (kind > 0.2 && kind < 0.4) {\n\t\t// plaster and mud brick: patchy, darker and dirtier at the foot\n\t\tfloat pn = noise(vec2(u, wp.y) * 1.3) * 0.6 + noise(vec2(u, wp.y) * 5.0) * 0.4;\n\t\tcol *= 0.86 + 0.22 * pn;\n\t\tcol *= mix(0.72, 1.0, smoothstep(0.0, 1.1, ly));\n\t\tfloat flake = step(0.9, noise(vec2(u, wp.y) * 2.2));\n\t\tcol = mix(col, col * vec3(0.8, 0.7, 0.6), flake * 0.6 * detail);\n\t} else if (kind > 0.05 && kind < 0.2) {\n\t\t// roof tiles in rows\n\t\tfloat tr = fract(wp.y * 3.2 + noise(wp.xz * 0.5) * 0.2);\n\t\tfloat tc = fract((wp.x + wp.z) * 2.4 + floor(wp.y * 3.2) * 0.5);\n\t\tcol *= 0.78 + 0.3 * hash(floor(vec2((wp.x + wp.z) * 2.4 + floor(wp.y * 3.2) * 0.5, wp.y * 3.2)));\n\t\tcol *= mix(1.0, 0.55 + 0.45 * smoothstep(0.0, 0.25, tr), detail);\n\t\tcol *= mix(1.0, 0.75 + 0.25 * smoothstep(0.0, 0.08, min(tc, 1.0 - tc)), detail);\n\t\trough = 0.7;\n\t}\n\t// catapult scars: blackened, broken stone round each hit\n\tfor (int i = 0; i < 16; i++) {\n\t\tif (i >= nscars) { break; }\n\t\tvec4 s = scars[i];\n\t\tfloat d = length(wp - s.xyz) / s.w;\n\t\tif (d < 1.0) {\n\t\t\tfloat rag = noise(vec2(u, wp.y) * 2.5 + float(i));\n\t\t\tfloat k = smoothstep(1.0, 0.35, d + rag * 0.35);\n\t\t\tcol = mix(col, col * vec3(0.32, 0.29, 0.26), k);\n\t\t\tfloat pits = step(0.6, noise(vec2(u, wp.y) * 7.0 + float(i) * 3.0));\n\t\t\tcol *= 1.0 - pits * k * 0.5;\n\t\t}\n\t}\n\tALBEDO = col;\n\tROUGHNESS = rough;\n}\n"

const FLAG_SHADER := "\nshader_type spatial;\nrender_mode cull_disabled;\nuniform vec4 team : source_color = vec4(1.0);\nvarying vec3 v_col;\nvoid vertex() {\n\tfloat ph = float(INSTANCE_ID) * 1.7;\n\tfloat x = VERTEX.x;\n\tfloat w = sin(x * 3.2 - TIME * 5.5 + ph) * 0.16 + sin(x * 6.1 - TIME * 8.3 + ph * 1.3) * 0.05;\n\tVERTEX.z += w * x * 0.9;\n\tVERTEX.y -= x * x * 0.03;\n\tvec3 c = COLOR.a < 0.5 ? team.rgb : COLOR.rgb;\n\tfloat shade = 0.8 + 0.2 * cos(x * 3.2 - TIME * 5.5 + ph);\n\tv_col = pow(c, vec3(2.2)) * shade;\n}\nvoid fragment() {\n\tALBEDO = v_col;\n\tROUGHNESS = 0.8;\n}\n"

const FLAME_SHADER := "\nshader_type spatial;\nrender_mode unshaded, cull_disabled, blend_add, depth_draw_never;\nvoid vertex() {\n\tfloat ph = float(INSTANCE_ID) * 2.31;\n\tfloat f = 0.85 + 0.15 * sin(TIME * 17.0 + ph) + 0.1 * sin(TIME * 29.0 + ph * 1.7);\n\tVERTEX.y *= f;\n\tVERTEX.x += sin(TIME * 7.0 + ph + VERTEX.y * 6.0) * 0.05 * VERTEX.y;\n}\nvoid fragment() {\n\tfloat core = 1.0 - smoothstep(0.0, 0.5, abs(UV.x - 0.5) * 2.0 * (1.0 - UV.y * 0.3));\n\tfloat tip = 1.0 - smoothstep(0.4, 1.0, UV.y);\n\tvec3 c = mix(vec3(1.0, 0.35, 0.05), vec3(1.0, 0.85, 0.45), core * (1.0 - UV.y));\n\tALBEDO = c * (0.6 + 0.9 * core) * tip;\n}\n"
