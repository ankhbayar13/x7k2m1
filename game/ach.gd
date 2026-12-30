# Сонголт 1-ийн хариу (docs/ZOHIOL.txt 8, нэгдүгээр үе): бэлтрэгт борцоо өгсөн бол эх чоно манангаас гарч ирж, Ойн аваргын хөлийг хазна. Тулаан бүрд нэг удаа (boss4.gd дуудна). D = demo.gd
extends Node3D
const Amitan := preload("res://amitan.gd"); const F := preload("res://field.gd")
const HELD := 3.2                    # **Түр тоо**: аварга хэдэн сек саатах
var D: Node; var n: Node3D; var mode := "off"; var t := 0.0; var way := Vector3.RIGHT   # off, wait хүлээнэ, run гүйж ирнэ, bite хазна, go буцна, done. way: аваргаас чоно руу
func begin() -> void: mode = "wait" if D.mob.kind == "avarga" and D.gol.gave == 1 else "off"; t = 0.0
func end() -> void:
	mode = "off"; if n: n.queue_free(); n = null
func step(d: float) -> void:   # тулаанд кадр бүрд
	if mode in ["off", "done"]: return
	t += d; var m: Node3D = D.mob
	if mode == "wait":
		if D.over > 0.0 or m.stage > 0: mode = "done"
		elif m.act == "walk" and (t > 9.0 or D.f3.B.left() < .86): _come()
		return
	var leg: Vector3 = m.position + way * .82 - D.f3.to * .50
	match mode:
		"run":
			D.f3.cool = maxf(D.f3.cool, .5); n.fade(1.0 - smoothstep(.0, .35, t)); _go(leg, 5.6, d)
			if n.position.distance_to(leg) < .14: mode = "bite"; t = 0.0; D.f3.B._quiet(); m.play("stun"); m.daze = HELD; m.flash = .8; D.stop = .08; D.punch = .8; D.foes.shake(.8); D.foes.dust(leg.x, leg.z); D.foes.call_out("Эх чоно хөлийг нь хазлаа!"); D.duu.play("alert", 1.0, 1.1)
		"bite":
			n.vel = 0.0; n.position = leg + way * .03 * sin(t * 31.0); n.rotation.y = lerp_angle(n.rotation.y, atan2(-way.x, -way.z), 1.0 - exp(-d * 12.0)); n.gaze_ = Vector2(26.0 * sin(t * 17.0), 14.0 + 6.0 * sin(t * 23.0))
			if t > HELD - .5 or m.act != "stun" or D.over > 0.0: mode = "go"; t = 0.0; n.gaze_ = Vector2.ZERO
		"go":
			_go(m.position + way * 8.0, 4.6, d); n.fade(smoothstep(.7, 1.2, t)); if t > 1.25: mode = "done"; n.visible = false
	if n: n.step(d)
func _come() -> void:
	mode = "run"; t = 0.0; way = -D.f3.right(); var g: Vector3 = D.mob.position + way * 4.6; if g.distance_to(D.f3.mid) > D.f3.R + 1.0: way = -way
	if n == null: n = Amitan.make("chono", 1.35); add_child(n)
	n.visible = true; n.fade(1.0); n.position = _y(D.mob.position + way * 4.6); n.rotation.y = atan2(-way.x, -way.z); D.duu.play("howl", .8)
func _y(p: Vector3) -> Vector3: return Vector3(p.x, F.height(p.x, p.z), p.z)
func _go(p: Vector3, v: float, d: float) -> void:
	var w := p - n.position; w.y = 0.0; if w.length() < .01: return
	n.rotation.y = lerp_angle(n.rotation.y, atan2(w.x, w.z), 1.0 - exp(-d * 10.0)); n.position = _y(n.position + w.normalized() * minf(v * d, w.length())); n.vel = 2.8
