# Гурван камер: аялах (дээрээс 52 градус), ярих (царайд ойр), тулаан (Жангарын ард). Хооронд нь 1 секундэд гөлгөр шилжинэ
extends Camera3D
const TILT := 52.0
const MOVE := 1.0
var mode := "travel"
var want := Transform3D()
var want_fov := 40.0
var from := Transform3D()
var from_fov := 40.0
var k := 1.0                # шилжилтийн явц
var len_ := MOVE
var shake := 0.0
var t := 0.0
var T: Node3D               # taiz.gd
var spot := Vector3.INF     # аялах камерын зөөлөн дагах цэг
var way := Vector3(0, 0, -1)

func go(m: String, sec := MOVE) -> void:
	mode = m
	from = global_transform
	from_fov = fov
	k = 0.0
	len_ = sec
	if m == "fight": way = _to_foe()

func cut(m: String) -> void:
	go(m, 0.001)

func settled() -> bool: return k >= 1.0

func _to_foe() -> Vector3:
	var d: Vector3 = T.foe.position - T.hero.position
	d.y = 0.0
	return d.normalized() if d.length() > 0.2 else way

func step(d: float) -> void:
	t += d
	match mode:
		"travel": _travel(d)
		"talk": _talk()
		"fight": _fight(d)
	k = minf(1.0, k + d / len_)
	var u := k * k * k * (k * (k * 6.0 - 15.0) + 10.0)
	var x := _blend(u) if k < 1.0 else want
	fov = lerpf(from_fov, want_fov, u)
	shake = maxf(0.0, shake - d * 2.6)
	var s := shake * shake * 0.10
	x.origin += x.basis * Vector3(sin(t * 61.0) * s, cos(t * 53.0) * s, 0)
	global_transform = x

func _blend(u: float) -> Transform3D:   # байрлал, хажуу, босоо өнцгийг тус тусад нь: шилжихэд тэнгэрийн хаяа налахгүй
	var a := from.basis.get_euler()
	var b := want.basis.get_euler()
	return Transform3D(Basis.from_euler(Vector3(lerp_angle(a.x, b.x, u), lerp_angle(a.y, b.y, u), 0)), from.origin.lerp(want.origin, u))

func _travel(d: float) -> void:
	var p: Vector3 = T.hero.position + Vector3(0, 0.45, 0) + T.hero.global_basis.z * clampf(T.hero.vel, 0.0, 2.3) * 0.28
	spot = p if spot == Vector3.INF else spot.lerp(p, 1.0 - exp(-d * 5.0))
	var a := deg_to_rad(TILT)
	want = Transform3D(Basis(Vector3.RIGHT, -a), spot + Vector3(0, sin(a), cos(a)) * 5.7)
	want_fov = 40.0

# ярьж буй хүний царайд, нөгөөгийнхөө мөрөн дээгүүр. Хоёр өнцөг хоёулаа аялах камертай нэг зүг харна: эргэлдэхгүй, зүгээр доошилно
func _talk() -> void:
	var up := Vector3(0, 0.88, 0)   # байрандаа алхаж очиж байхад нь камер хөдлөхгүй
	var a: Vector3 = T.npc + up * T.old.zoom
	var b: Vector3 = T.jt + up
	var h := a if T.speaker == "old" else b
	var o := b if T.speaker == "old" else a
	var side := (h - o) * Vector3(1, 0, 1)
	side = side.normalized()
	var back := Vector3(0, 0, 1)
	var dir := (back * 0.92 - side * 0.50).normalized()
	var p := h + dir * 1.02 + Vector3(0, -0.07 + sin(t * 0.5) * 0.008, 0)
	var look := h - side * 0.16 + Vector3(0, -0.085, 0)
	want = Transform3D(Basis(), p).looking_at(look)
	want_fov = 42.0

func _fight(d: float) -> void:
	way = way.slerp(_to_foe(), 1.0 - exp(-d * 4.0)).normalized()
	var right := way.cross(Vector3.UP)
	var h: Vector3 = T.hero.position
	var gap: float = (T.foe.position - h).length()
	var p := h - way * 2.40 + right * 0.55 + Vector3(0, 0.96, 0)
	p.y = maxf(p.y, T.land.height(p.x, p.z) + 0.35)
	var look := h + way * clampf(gap, 1.4, 5.0) + Vector3(0, lerpf(1.50, 1.24, smoothstep(1.4, 4.0, gap)), 0) + right * 0.10
	want = Transform3D(Basis(), p).looking_at(look)
	want_fov = 58.0
