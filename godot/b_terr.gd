extends RefCounted
class_name Terrain

const WATER_Y := -0.6
const CELL := 4.0
const HX := 460.0
const HZ := 340.0

const NAMES := ["Тал нутаг", "Уулын хөндий", "Голын эрэг"]

var idx := 0
var nx := 0
var nz := 0
var hts := PackedFloat32Array()
var wet := PackedFloat32Array()  # 1 beside real water, 0 on dry ground (only there the shore is painted)
var rivers: Array = []
var lakes: Array = []
var hills: Array = []
var homes: Array = []
static var castle_half := 0.0
var bounds := Rect2(-140, -70, 280, 140)
var inner := Vector2(175, 105)
var ramp := 90.0
var mtn_base := 18.0
var mtn_h := 70.0
var roll := 2.2
var forest := 0.5

var n_roll := FastNoiseLite.new()
var n_mtn := FastNoiseLite.new()
var n_warp := FastNoiseLite.new()
var n_det := FastNoiseLite.new()

func _init(map_idx: int, home_a: Vector2, home_b: Vector2) -> void:
	idx = map_idx % NAMES.size()
	homes = [home_a, home_b]
	n_roll.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n_roll.frequency = 0.011
	n_roll.seed = 11 + idx
	n_mtn.noise_type = FastNoiseLite.TYPE_SIMPLEX
	n_mtn.fractal_type = FastNoiseLite.FRACTAL_RIDGED
	n_mtn.fractal_octaves = 5
	n_mtn.frequency = 0.0065
	n_mtn.seed = 3 + idx
	n_warp.frequency = 0.01
	n_warp.seed = 21 + idx
	n_det.frequency = 0.06
	n_det.seed = 5
	_setup()
	_build_grid()

func name() -> String:
	return NAMES[idx]

func _setup() -> void:
	match idx:
		0:
			inner = Vector2(175, 105); ramp = 90.0; mtn_base = 18.0; mtn_h = 70.0; roll = 2.2; forest = 0.5
			bounds = Rect2(-140, -72, 280, 144)
			hills = [[0, -50, 24, 7], [55, 42, 20, 6], [-35, 46, 16, 5], [100, -40, 16, 5], [-125, -44, 18, 6], [140, 30, 22, 8], [-150, 20, 20, 6]]
			_river([Vector2(30, -340), Vector2(44, -210), Vector2(52, -125), Vector2(62, -84), Vector2(90, -68), Vector2(130, -61), Vector2(200, -58), Vector2(300, -36), Vector2(470, -24)], 4.0, 1.3)
			_river([Vector2(-110, 350), Vector2(-96, 230), Vector2(-82, 140), Vector2(-66, 84)], 2.6, 1.0)
			lakes.append({ "c": Vector2(-58, 66), "r": Vector2(24, 12), "bed": WATER_Y - 2.6 })
		1:
			inner = Vector2(190, 56); ramp = 48.0; mtn_base = 26.0; mtn_h = 90.0; roll = 2.4; forest = 0.9
			bounds = Rect2(-140, -50, 280, 100)
			hills = [[-20, -40, 18, 6], [40, 40, 16, 5], [125, -36, 14, 5], [-150, 30, 16, 6]]
			_river([Vector2(-470, 42), Vector2(-300, 47), Vector2(-200, 38), Vector2(-120, 44), Vector2(-40, 36), Vector2(30, 42), Vector2(120, 36), Vector2(200, 45), Vector2(470, 40)], 3.2, 1.2)
			lakes.append({ "c": Vector2(-145, -36), "r": Vector2(17, 9), "bed": WATER_Y - 2.4 })
		_:
			inner = Vector2(180, 110); ramp = 80.0; mtn_base = 20.0; mtn_h = 72.0; roll = 2.0; forest = 0.6
			bounds = Rect2(-140, -72, 280, 144)
			hills = [[40, -42, 20, 6], [30, 46, 22, 7], [-100, 46, 18, 5], [-112, -50, 16, 6], [130, 30, 18, 6]]
			var up := PackedVector2Array([Vector2(-60, -350), Vector2(-48, -240), Vector2(-40, -160), Vector2(-34, -104)])
			_river(Array(up), 4.0, 1.2)
			var pts := []
			var z := -76.0
			while z <= 350.0:
				pts.append(Vector2(-38.0 + 9.0 * sin(z * 0.035), z))
				z += 18.0
			_river(pts, 6.0, 1.0)
			lakes.append({ "c": Vector2(-32, -92), "r": Vector2(34, 16), "bed": WATER_Y - 2.8 })

func _river(pts: Array, w: float, depth: float) -> void:
	var out := PackedVector2Array()
	for i in pts.size() - 1:
		var p0: Vector2 = pts[max(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[min(i + 2, pts.size() - 1)]
		var steps := int(max(2.0, p1.distance_to(p2) / 4.0))
		for s in steps:
			var t := float(s) / steps
			var t2 := t * t
			var t3 := t2 * t
			out.append(0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3))
	out.append(pts[pts.size() - 1])
	rivers.append({ "pts": out, "w": w, "bed": WATER_Y - depth })

static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)

func _raw(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var h := n_roll.get_noise_2d(x, z) * roll + n_det.get_noise_2d(x, z) * 0.35
	for hl in hills:
		var d := p.distance_to(Vector2(hl[0], hl[1])) / float(hl[2])
		if d < 3.0:
			h += float(hl[3]) * exp(-d * d) * (0.85 + 0.3 * n_det.get_noise_2d(x * 0.5, z * 0.5))

	var wx := n_warp.get_noise_2d(x, z) * 26.0
	var dx := maxf(0.0, absf(x) - inner.x + wx)
	var dz := maxf(0.0, absf(z) - inner.y - wx)
	var m := clampf(sqrt(dx * dx + dz * dz) / ramp, 0.0, 1.0)
	if m > 0.0:
		var ridge := (n_mtn.get_noise_2d(x, z) + 1.0) * 0.5
		h += pow(m, 1.5) * (mtn_base + mtn_h * ridge * ridge) + m * 6.0 * n_roll.get_noise_2d(x * 2.0, z * 2.0)

	for hm in homes:
		var d: float = p.distance_to(hm)
		if d < 34.0:
			h = lerpf(h, 0.4, 1.0 - smoothstep(18.0, 34.0, d))
	if castle_half > 0.0:
		var cd := maxf(absf(x - homes[1].x), absf(z - homes[1].y))
		h = lerpf(h, 0.4, 1.0 - smoothstep(castle_half + 8.0, castle_half + 26.0, cd))
	for lk in lakes:
		var lc: Vector2 = lk["c"]
		var lr: Vector2 = lk["r"]
		var e := ((p - lc) / lr).length()
		if e < 1.6:
			h = lerpf(h, lk["bed"], 1.0 - smoothstep(0.7, 1.35, e))
	return h

func _build_grid() -> void:
	nx = int(HX * 2.0 / CELL) + 1
	nz = int(HZ * 2.0 / CELL) + 1
	hts.resize(nx * nz)
	wet.resize(nx * nz)
	for j in nz:
		var z := -HZ + j * CELL
		for i in nx:
			hts[j * nx + i] = _raw(-HX + i * CELL, z)
	for lk in lakes:
		var a: Vector2 = lk["c"] - lk["r"] * 2.0
		var b: Vector2 = lk["c"] + lk["r"] * 2.0
		for j in range(maxi(0, int((a.y + HZ) / CELL)), mini(nz, int((b.y + HZ) / CELL) + 1)):
			for i in range(maxi(0, int((a.x + HX) / CELL)), mini(nx, int((b.x + HX) / CELL) + 1)):
				wet[j * nx + i] = maxf(wet[j * nx + i], 1.0 - smoothstep(1.25, 1.7, ((Vector2(-HX + i * CELL, -HZ + j * CELL) - lk["c"]) / lk["r"]).length()))

	for r in rivers:
		var w: float = r["w"]
		var reach := w + 7.0
		var dist := PackedFloat32Array()
		dist.resize(nx * nz)
		dist.fill(1000000000.0)
		var pts: PackedVector2Array = r["pts"]
		for s in pts.size() - 1:
			var a := pts[s]
			var b := pts[s + 1]
			var i0 := int(floor((minf(a.x, b.x) - reach - 8.0 + HX) / CELL))
			var i1 := int(ceil((maxf(a.x, b.x) + reach + 8.0 + HX) / CELL))
			var j0 := int(floor((minf(a.y, b.y) - reach - 8.0 + HZ) / CELL))
			var j1 := int(ceil((maxf(a.y, b.y) + reach + 8.0 + HZ) / CELL))
			for j in range(maxi(j0, 0), mini(j1, nz - 1) + 1):
				for i in range(maxi(i0, 0), mini(i1, nx - 1) + 1):
					var k := j * nx + i
					var d := _seg_dist(Vector2(-HX + i * CELL, -HZ + j * CELL), a, b)
					if d < dist[k]:
						dist[k] = d
		for k in nx * nz:
			if dist[k] < reach + 8.0: wet[k] = maxf(wet[k], 1.0 - smoothstep(reach - 1.0, reach + 7.0, dist[k]))
			if dist[k] < reach and hts[k] > r["bed"]:
				hts[k] = lerpf(hts[k], r["bed"], 1.0 - smoothstep(w * 0.6, reach, dist[k]))

func _at(i: int, j: int) -> float:
	return hts[clampi(j, 0, nz - 1) * nx + clampi(i, 0, nx - 1)]

func h(x: float, z: float) -> float:
	var fx := (x + HX) / CELL
	var fz := (z + HZ) / CELL
	var i := int(floor(fx))
	var j := int(floor(fz))
	var tx := fx - i
	var tz := fz - j
	var a := lerpf(_at(i, j), _at(i + 1, j), tx)
	var b := lerpf(_at(i, j + 1), _at(i + 1, j + 1), tx)
	return lerpf(a, b, tz)

func hv(p: Vector2) -> float:
	return h(p.x, p.y)

var deck_rect := Rect2()
var deck_y := 0.0

func stand(p: Vector2) -> float:
	if deck_rect.size.x > 0.0 and deck_rect.has_point(p):
		return maxf(hv(p), deck_y)
	return maxf(hv(p), WATER_Y - 0.75)

func in_water(p: Vector2) -> bool:
	return hv(p) < WATER_Y - 0.15

func slope(x: float, z: float) -> float:
	var dx := h(x + 2.0, z) - h(x - 2.0, z)
	var dz := h(x, z + 2.0) - h(x, z - 2.0)
	return sqrt(dx * dx + dz * dz) / 4.0

func clamp_pos(p: Vector2) -> Vector2:
	p.x = clampf(p.x, bounds.position.x, bounds.end.x)
	p.y = clampf(p.y, bounds.position.y, bounds.end.y)
	for lk in lakes:
		var c: Vector2 = lk["c"]
		var r: Vector2 = lk["r"]
		var q := (p - c) / r
		var e := q.length()
		if e < 0.95:
			if e < 0.001:
				q = Vector2(0, 1)
				e = 1.0
			p = c + q / e * 0.95 * r
	return p

func ray_hit(o: Vector3, d: Vector3) -> Variant:
	var t := 0.0
	var prev := 0.0
	var stepl := 2.0
	while t < 1400.0:
		var p := o + d * t
		var gy := maxf(h(p.x, p.z), WATER_Y)
		if p.y <= gy:
			var lo := prev
			var hi := t
			for k in 12:
				var mid := (lo + hi) * 0.5
				var q := o + d * mid
				if q.y <= maxf(h(q.x, q.z), WATER_Y):
					hi = mid
				else:
					lo = mid
			return o + d * hi
		prev = t
		t += stepl
		stepl = minf(stepl * 1.04, 8.0)
	return null

func ground_mesh() -> ArrayMesh:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	verts.resize(nx * nz)
	norms.resize(nx * nz)
	for j in nz:
		for i in nx:
			var k := j * nx + i
			verts[k] = Vector3(-HX + i * CELL, hts[k], -HZ + j * CELL)
			var dx := _at(i + 1, j) - _at(i - 1, j)
			var dz := _at(i, j + 1) - _at(i, j - 1)
			norms[k] = Vector3(-dx, 2.0 * CELL, -dz).normalized()
	var ids := PackedInt32Array()
	ids.resize((nx - 1) * (nz - 1) * 6)
	var o := 0
	for j in nz - 1:
		for i in nx - 1:
			var a := j * nx + i
			var b := a + 1
			var c := a + nx
			var d := c + 1
			if (i + j) % 2 == 0:
				ids[o] = a; ids[o + 1] = b; ids[o + 2] = d
				ids[o + 3] = a; ids[o + 4] = d; ids[o + 5] = c
			else:
				ids[o] = a; ids[o + 1] = b; ids[o + 2] = c
				ids[o + 3] = b; ids[o + 4] = d; ids[o + 5] = c
			o += 6
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_INDEX] = ids
	var uv := PackedVector2Array()
	uv.resize(nx * nz)
	for k in nx * nz: uv[k] = Vector2(wet[k], 0)
	arr[Mesh.ARRAY_TEX_UV] = uv
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m

func water_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rivers:
		var pts: PackedVector2Array = r["pts"]
		var hw: float = r["w"] + 8.0
		var along := 0.0
		var prev_l := Vector3.ZERO
		var prev_r := Vector3.ZERO
		var prev_v := 0.0
		for i in pts.size():
			var a := pts[max(i - 1, 0)]
			var b := pts[min(i + 1, pts.size() - 1)]
			var dir := (b - a).normalized()
			var n := Vector2(-dir.y, dir.x) * hw
			if i > 0:
				along += pts[i].distance_to(pts[i - 1])
			var l := Vector3(pts[i].x + n.x, WATER_Y, pts[i].y + n.y)
			var rr := Vector3(pts[i].x - n.x, WATER_Y, pts[i].y - n.y)
			var v := along / 4.0
			if i > 0:
				var u := hw / 4.0
				for q in [[prev_l, -u, prev_v], [prev_r, u, prev_v], [rr, u, v], [prev_l, -u, prev_v], [rr, u, v], [l, -u, v]]:
					st.set_color(Color(1, 0, 0))
					st.set_normal(Vector3.UP)
					st.set_uv(Vector2(q[1], q[2]))
					st.add_vertex(q[0])
			prev_l = l
			prev_r = rr
			prev_v = v
	for lk in lakes:
		var c: Vector2 = lk["c"]
		var rad: Vector2 = lk["r"] * 1.45
		var segs := 40
		for s in segs:
			var a0 := TAU * s / segs
			var a1 := TAU * (s + 1) / segs
			for q in [c, c + Vector2(cos(a1) * rad.x, sin(a1) * rad.y), c + Vector2(cos(a0) * rad.x, sin(a0) * rad.y)]:
				st.set_color(Color(0, 0, 0))
				st.set_normal(Vector3.UP)
				st.set_uv(q / 4.0)
				st.add_vertex(Vector3(q.x, WATER_Y, q.y))
	return st.commit()
