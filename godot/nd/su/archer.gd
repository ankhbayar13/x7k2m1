# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends RefCounted
const Body = preload("res://nd/su/body.gd")
const Bokh = preload("res://nd/su/bokh.gd")
const Bow = preload("res://nd/su/bow.gd")
var b: Body; var q: Bokh; var bow: Bow; var up:= 0.0; var dr:= 0.0; var nk:= 1.0; var sit:= 0.0; var joy:= 0.0; var cel:= 0.0; var sad:= 0.0
var A:= Vector3(0, 0, -1); var walk:= 0.0; var N:= Vector3.ZERO; var G:= Vector3.ZERO; var trem:= Vector3.ZERO; var tm:= randf() * 9.0; var face:= Vector3.ZERO; var bb:= Basis(); var p0:= Vector3.ZERO; var out:= 0.0
func _init(body: Body, has_bow:= true) -> void:
	b = body; q = Bokh.new(b)
	if has_bow: bow = Bow.new(); b.get_parent().add_child(bow)
func place(r: Vector3, f: Vector3) -> void: q.place(r, f); p0 = r
func pose(dt: float) -> void:
	tm += dt; var sc:= q.sc; var stand:= walk < 0.01 and sit < 0.02; var r:= q.root; var l:= q.left(); var U:= Vector3.UP
	q.lean_t = lerpf(-0.02, 0.1, sit) - 0.05 * up; q.crouch_t = lerpf(0.015, 0.4 * sc, sit); q.tight_t = 0.0; q.wid = 0.62; q.twist_t = 0.1 * up + 0.3 * dr * up; q.sway = Vector2.ZERO
	var hw:= lerpf(0.13, 0.19, up)
	if sit > 0.02:
		for i in 2: q.fover[i] = r + q.f * 0.4 * sc + l * (0.17 if i == 0 else -0.17)
	elif stand:
		for i in 2: q.fover[i] = r + l * (hw if i == 0 else -hw) * sc + q.f * (0.03 if i == 0 else 0.0)
	else: q.fover = [null, null]
	b.toe = [(q.f + l * lerpf(0.35, 0.8, up)).normalized(), (q.f - l * 0.35).normalized()] if stand else [null, null]
	q.feet(dt, (r - p0) / maxf(dt, 0.001)); p0 = r; q.trunk(dt)
	var sm:= (q.j[8] + q.j[9]) * 0.5; var Ar: Vector3 = (l * 0.72 + q.f * 0.42 - U * 0.55).normalized(); var ln:= r + q.f * 0.135 * sc; ln.y = 1.5 * sc
	var d: Vector3 = Ar.slerp(A, up).normalized() if walk < 0.5 and sit < 0.5 else (q.f * 0.8 - U * 0.45 + l * 0.2).normalized()
	var h0: Vector3 = (sm + l * 0.27 + q.f * 0.3 - U * 0.33).lerp(ln + A * 0.68 * sc, up) + trem * 0.35
	if walk > 0.0 or sit > 0.0: h0 = h0.lerp(sm + l * 0.27 - U * 0.47 + q.f * (0.1 + 0.05 * sin(tm * 6.0) * walk), maxf(walk, sit * 0.4))
	if sit > 0.0: h0 = h0.lerp((q.j[Body.KL] + U * 0.09 - q.f * 0.02), sit)
	var hd1:= sm - l * 0.27 - U * 0.45 + q.f * (0.1 - 0.05 * sin(tm * 6.0) * walk)
	if sit > 0.0: hd1 = hd1.lerp(q.j[Body.KR] + U * 0.09 - q.f * 0.02, sit)
	if cel > 0.0:
		for i in 2: var s:= l * (1.0 if i == 0 else -1.0); var g: Vector3 = q.j[8 + i] + s * (0.2 + 0.1 * sin(tm * 3.0 + i * 0.4)) + U * (0.42 + 0.05 * sin(tm * 3.0)) + q.f * (0.1 + 0.08 * cos(tm * 3.0)); h0 = h0.lerp(g, cel if i == 0 else 0.0); hd1 = hd1.lerp(g, cel if i == 1 else 0.0)
	if out > 0.0:
		for i in 2: var s:= l * (1.0 if i == 0 else -1.0); var g: Vector3 = q.j[8 + i] + s * 0.4 - U * 0.16 + q.f * 0.12; h0 = h0.lerp(g, out if i == 0 else 0.0); hd1 = hd1.lerp(g, out if i == 1 else 0.0)
	q.hand = [h0, hd1]; var pf: Vector3 = q.f if cel < 0.5 else q.f * 0.9 + U * 0.3
	q.palm = [(-l * 0.9 + q.f * 0.3).normalized().lerp(q.f, maxf(up, cel)).normalized(), (l * 0.9 + q.f * 0.3).normalized().lerp(pf, cel).normalized()]
	if sit > 0.5: q.palm = [Vector3.DOWN, Vector3.DOWN]
	q.look_at = q.j[Body.HD] + (q.f + l * 0.35 - U * 0.08 * (1.0 + 3.0 * sad)).lerp(A - U * 0.02, up) if face == Vector3.ZERO else face
	q.open = maxf(cel, out); q.limbs(dt)
	if bow != null:
		G = q.j[Body.WL] + (q.j[Body.PL] - q.j[Body.WL]) * 1.05 + (b.palm[0] as Vector3) * 0.022
		var y:= U.rotated(A, 0.3) if up > 0.0 else U; var y0: Vector3 = (U * 0.75 + q.f * 0.45 - l * 0.1).normalized(); y = y0.lerp(y, up); y = (y - d * d.dot(y)).normalized(); bb = Basis(d, y, d.cross(y)).orthonormalized()
		bow.transform = Transform3D(bb.scaled(Vector3.ONE * sc), G); var rx:= Bow.rest_x(); var full: float = (ln - A * 0.0 - G).dot(d) / sc if up > 0.5 else -0.72
		var n:= Vector3(lerpf(rx, minf(full, rx - 0.1), dr), 0.012 * nk, 0.0); bow.set_draw(dr, n if nk > 0.5 else Vector3(rx, 0.0, 0.0)); N = bow.transform * n
		if nk > 0.0:
			var w: Vector3 = (N - d * 0.085 * sc - bb.y * 0.01).lerp(q.hcur[1], 0.0); w = hd1.lerp(w, smoothstep(0.0, 1.0, nk)); var sh:= q.j[Body.SR]; var v:= w - sh; if v.length() > q.AU + q.AF - 0.004: w = sh + v.normalized() * (q.AU + q.AF - 0.004)
			var el:= Bokh.ik(sh, w, q.AU, q.AF, (-l * lerpf(0.35, 1.0, up) - U * lerpf(0.75, -0.12, up) + q.f * 0.12)); q.j[Body.WR] = w; q.j[Body.ER] = el; q.j[Body.PR] = w + d.lerp((w - el).normalized(), 0.35).normalized() * 0.085 * sc; b.palm[1] = (l * 0.05 - q.f * 0.55 - U * 0.6).normalized(); q.hcur[1] = w
	q.show(dt)
func hide(x: bool) -> void:
	b.visible = not x; if bow != null: bow.visible = not x
