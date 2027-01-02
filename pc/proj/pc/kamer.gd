# Камер: тоглоомын өөрийн камерыг үндэс болгож 3 байдалд оруулна. Аялах: 52 градус, 40 градусын линз. Ярих: тоглоомын ойр камер (24). Тулаан: доошилж тэнгэр, уул харагдана.
# Линз 1 секунд орчимд гөлгөр шилжинэ. P = pc.gd, D = demo.gd
extends RefCounted
const WIDE := 40.0
const TILT := 52.0
const AHEAD := .55
const BACK := .7
var D: Node; var P: Node
var wide := 1.0; var base := 24.0; var last := -1.0; var fight := false
var fill := 0.0   # яриа, тайз: царайг бага зэрэг гэрэлтүүлнэ (харанхуй газарт илүү)
func roam() -> bool: return not (D.f3.on or D.fight or D.flee.on or D.saga.on or D.tseej.on or D.hongor.on or D.munkh.talking() or D.bag.open or D.plays.any(func(s): return s.on))
func step(d: float) -> void:
	var o: Dictionary = D.menu.o
	if o.get("tilt") == 48.0: o.tilt = TILT; D.knob.tilt = TILT   # эзэн өөрөө тохируулаагүй бол
	var c: Camera3D = D.cam; var T: Node = D.f3
	if D.bag.open: last = -1.0; return
	if D.kino.on: wide = 0.0; base = D.FOV; last = -1.0; say = 0.0; fight = false; fill = .5; RenderingServer.global_shader_parameter_set("fill", .05 + .07 * D.field.dusk); _sharp(c, D.kino.sharp, D.kino.lens) if D.kino.deep > 0.0 else _dull(c); return   # кино өөрийн камертай (../game/kino.gd)
	_dull(c)
	if T.on and not D.saga.on:
		fight = true; if T.state == "out": c.fov = lerpf(T.FOV, WIDE, smoothstep(0.0, 1.0, T.t / .9))
		if not T.m.big: _low(c, T)
		return
	if fight: fight = false; wide = 1.0 if roam() else 0.0; base = D.FOV; last = -1.0
	fill = move_toward(fill, 1.0 if _talking() or D.saga.on or D.hongor.on or D.tseej.on else 0.0, d / .6); RenderingServer.global_shader_parameter_set("fill", fill * lerpf(.20, .05, P.land.day))
	_talk(c, d); var r := roam(); wide = move_toward(wide, 1.0 if r else 0.0, d / .9)
	if r: base = D.FOV
	elif last >= 0.0 and absf(c.fov - last) > .001: base = c.fov
	var bn: float = D.foes.boss_near() if r else 0.0; c.fov = lerpf(base, lerpf(WIDE, 27.0, bn), smoothstep(0.0, 1.0, wide)); last = c.fov
	if D.tilt > 40.0 and bn < 1.0 and wide > 0.0: var f: Vector3 = -c.global_basis.z; f.y = 0.0; c.global_position += (f.normalized() * AHEAD + c.global_basis.z * BACK) * smoothstep(0.0, 1.0, wide) * (1.0 - bn)   # урдаа илүү харна: Жангар дэлгэцийн доод талд
# киноны линз: хурцлах зай, ар нь (ойрын кадарт) зөөлөн бүдгэрнэ. MSAA-тай үед гүний зураг найдваргүй (бүх дэлгэц бүдгэрнэ) тул киноны турш SMAA
var iris: CameraAttributesPractical
func _sharp(c: Camera3D, far_: float, lens: float) -> void:
	if iris == null: iris = CameraAttributesPractical.new(); iris.dof_blur_far_enabled = true; iris.dof_blur_near_enabled = false
	var near := clampf((3.0 - far_) / 2.0, 0.0, 1.0); iris.dof_blur_amount = lerpf(.03, .09, near) * clampf(26.0 / lens, .7, 1.25); iris.dof_blur_far_distance = far_ + .22 + far_ * .12; iris.dof_blur_far_transition = .8 + far_ * 1.8
	var V: Viewport = D.get_viewport(); if V.msaa_3d != Viewport.MSAA_DISABLED: V.msaa_3d = Viewport.MSAA_DISABLED; V.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA
	if c.attributes != iris: c.attributes = iris
func _dull(c: Camera3D) -> void:
	if c.attributes: c.attributes = null
	if iris and D.get_viewport().screen_space_aa != Viewport.SCREEN_SPACE_AA_DISABLED and not D.kino.on: D.get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED; D.gfx.set_level()
func _low(c: Camera3D, T: Node) -> void:   # жижиг тулаан: камер буун, дээш харна
	var k := smoothstep(0.0, 1.0, T.t / .85) if T.state == "in" else (1.0 - smoothstep(0.0, 1.0, T.t / .9) if T.state == "out" else 1.0); if D.side or T.B.on and T.m.big: return
	var e: Vector3 = c.position + Vector3(0, -.58, 0) * k; e.y = maxf(e.y, D.Field.height(e.x, e.z) + .38); var s: Vector3 = T.spot0.lerp(T.spot, k) if T.state != "fight" else T.spot
	c.transform = Transform3D(Basis.looking_at(s + Vector3(0, .20, 0) * k - e, Vector3.UP), e); c.fov = lerpf(c.fov, 54.0, k)

var say := 0.0
func _talking() -> bool: return D.munkh.talking() or D.tseej.on and D.tseej.talking() or D.hongor.on and D.hongor.talking() or D.plays.any(func(s): return s.on and s.has_method("talking") and s.talking())
func _talk(c: Camera3D, d: float) -> void:   # яриа: хүрээ хэвээр, харин доороос харна. Ард нь тэнгэр, уул, мод гарна
	say = move_toward(say, 1.0 if _talking() and not (D.road.on and D.road.scene in ["edge", "go"]) else 0.0, d / .8); if say <= 0.0 or roam() or D.side or D.tilt > 20.0 or D.tilt < -2.0: return
	var g := c.global_transform; var piv: Vector3 = g.origin - g.basis.z * D.dist; var a := deg_to_rad(12.0) * smoothstep(0.0, 1.0, say); var b: Basis = g.basis.rotated(g.basis.x, a); var e: Vector3 = piv + b.z * D.dist
	var y: float = D.Field.height(e.x, e.z) + .30; if e.y < y: e.y = y; b = Basis.looking_at(piv - e, Vector3.UP)
	c.global_transform = Transform3D(b, e)
