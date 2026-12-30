# Араас харсан тулаан (tul3.gd) дахь Мөнх: Жангарын зүүн талд гүйнэ, «Чавх» товчоор харвана. Тоо, товч, чулуу, од нь sling.gd-ийнх.
extends "res://sling.gd"
var f3: Node; var run := Vector3.ZERO
func begin() -> void:
	on = D.munkh.state == "follow"; pull = -1.0; fly = -1.0; tail.clear(); note = ["", 9.0]; left = rule().n if on else 0; cool = 0.0; song = -1.0; rest = 0.0; run = Vector3.ZERO; _clear(); if not on: return
	body.lift = 0.0; body.tip = Vector3.ZERO; body.armed = true; feel("bold", 1.6)
func finish() -> void:
	_drop(); _clear(); if not on: return
	on = false; body.gesture({}); body.armed = false; body.duck = 0.0; body.tip = Vector3.ZERO; body.face.mood = "happy"; body.face.look = Vector2.ZERO; D.munkh.trail = [body.position]; D.munkh.run = Vector3.ZERO; D.munkh.yaw = body.rotation_degrees.y
	if body.position.distance_to(D.hero.position) > 4.0: body.position = D.field.solve(D.hero.position + Vector3(0.7, 0, 0.3))
func step(d: float) -> void:
	if not on: return
	clock += d; note[1] += d; var h: Vector3 = D.hero.position; var m: Node3D = D.mob; if not busy() and cool > 0.0: cool = maxf(0.0, cool - d)
	# Жангарын зүүн хойно: камерт халхлахгүй, мангасаас хол
	var a: Vector3 = f3.ahead(); var p := body.position; var w: Vector3 = f3.inside(h - f3.right() * 1.05 + a * 0.10, f3.R - 0.4); var e: Vector3 = w - m.position; e.y = 0.0; if e.length() < 1.0 and D.mhp > 0.0: w += e.normalized() * (1.0 - e.length())
	var g := w - p; g.y = 0.0; var v := Vector3.ZERO; if not busy() and D.over <= 0.0 and (g.length() > 0.30 or run.length() > 0.15 and g.length() > 0.08): v = g.normalized() * clampf(g.length() * 3.6, 0.0, 3.1)
	run = run.move_toward(v, d * 11.0); body.position = D.field.move(p + run * d, p.y); var real := (body.position - p) * Vector3(1, 0, 1) / maxf(d, 0.001); var still := real.length() < 0.15; var f: Vector3 = m.position - body.position if still else real
	var old: float = body.rotation_degrees.y; body.rotation.y = lerp_angle(body.rotation.y, atan2(f.x, f.z) + (deg_to_rad(-18.0) if busy() else 0.0), 1.0 - exp(-d * 12.0)); body.turn = wrapf(body.rotation_degrees.y - old, -180, 180) / maxf(d, 0.001); body.vel = lerpf(body.vel, real.length() / body.zoom, 1.0 - exp(-d * 14.0))
	_song(d, m); _act(d, m); _mood(d, m); body.step(d); _draw_lines(m)
func _target(m: Node3D) -> Vector3: return m.crown() - Vector3(0, 0.12, 0) + (body.position - m.position).normalized() * Vector3(1, 0, 1) * 0.10
