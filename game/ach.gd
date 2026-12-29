# Сонголт 1-ийн хариу (docs/ZOHIOL.txt 8, нэгдүгээр үе): бэлтрэгт борцоо өгсөн бол эх чоно манангаас гарч ирж, Ойн аваргын хөлийг хазна. Тулаан бүрд нэг удаа. D = demo.gd
extends Node3D
const Amitan := preload("res://amitan.gd")
const HELD := 3.2                    # **Түр тоо**: аварга хэдэн сек саатах
var D: Node; var n: Node3D; var mode := "off"; var t := 0.0; var way := 1.0   # off, wait хүлээнэ, run гүйж ирнэ, bite хазна, go буцна, done
func begin() -> void: mode = "wait" if D.mob.kind == "avarga" and D.gol.gave == 1 else "off"; t = 0.0
func end() -> void:
	mode = "off"; if n: n.queue_free(); n = null
func step(d: float) -> void:   # тулаанд кадр бүрд
	if mode in ["off", "done"]: return
	t += d; var m: Node3D = D.mob
	if mode == "wait":
		if D.over > 0.0 or m.stage > 0: mode = "done"
		elif m.act == "walk" and (t > 9.0 or D.foes.left() < .86): _come()
		return
	var leg := m.position + Vector3(-way * .72, 0, .46)
	match mode:
		"run":
			D.foes.cool = maxf(D.foes.cool, .5); n.fade(1.0 - smoothstep(.0, .35, t)); _go(leg, 5.6, d)
			if n.position.distance_to(leg) < .12: mode = "bite"; t = 0.0; m.play("stun"); m.daze = HELD; m.flash = .8; D.stop = .08; D.punch = .8; D.foes.shake(.8); D.foes.dust(leg.x); D.foes.call_out("Эх чоно хөлийг нь хазлаа! Одоо цохь!"); D.duu.play("growl", .9, 1.5)
		"bite":
			n.vel = 0.0; n.position = leg + Vector3(.03 * sin(t * 31.0), 0, 0); n.rotation.y = lerp_angle(n.rotation.y, way * PI / 2, 1.0 - exp(-d * 12.0)); n.gaze_ = Vector2(26.0 * sin(t * 17.0), 14.0 + 6.0 * sin(t * 23.0))
			if t > HELD - .5 or m.act != "stun" or D.over > 0.0: mode = "go"; t = 0.0; n.gaze_ = Vector2.ZERO
		"go":
			_go(m.position + Vector3(-way * 7.5, 0, -1.6), 4.6, d); n.fade(smoothstep(.7, 1.2, t)); if t > 1.25: mode = "done"; n.visible = false
	if n: n.step(d)
func _come() -> void:
	mode = "run"; t = 0.0; way = signf(D.hero.position.x - D.mob.position.x); if way == 0.0: way = -1.0
	if n == null: n = Amitan.make("chono", 1.35); D.arena.add_child(n)
	n.visible = true; n.fade(1.0); n.position = D.mob.position + Vector3(-way * 4.6, 0, .9); n.rotation.y = way * PI / 2; D.duu.play("growl", .7, 1.9)
func _go(p: Vector3, v: float, d: float) -> void:
	var w := p - n.position; w.y = 0.0; if w.length() < .01: return
	n.rotation.y = lerp_angle(n.rotation.y, atan2(w.x, w.z), 1.0 - exp(-d * 10.0)); n.position += w.normalized() * minf(v * d, w.length()); n.vel = 2.8
