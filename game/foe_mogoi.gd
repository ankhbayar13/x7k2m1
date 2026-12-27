# Мөөгөн могой: газар доогуур орж, Жангарын доороос цухуйна (овгор чичирмэгц бултана). Цухуйсны дараа толгой нь эргэж, цохих зав гарна. Загвар env/mogoi.glb
extends "res://foe.gd"
var hitted := false; var deep := 0.0
func _init() -> void: kind = "mogoi"; rig("mogoi", {"s1": "s0", "s2": "s1", "s3": "s2", "head": "s3", "jaw": "head"})
func hint() -> String: return "Бултах!" if act in ["wind_pop", "wind_bite"] else ("Одоо цохь!" if act == "rest" and t < 0.9 else "")
func reached(h: float) -> bool: return deep < 0.6 and h < 0.75
func solid() -> bool: return deep < 0.6
func wake() -> void: play("sink")
func crown() -> Vector3: return Vector3(part.head.global_position.x, position.y + maxf(0.30, part.head.global_position.y + 0.30), part.head.global_position.z)
func hurt(_n: int) -> void: if act in ["idle", "walk", "run", "rest", "hurt"]: play("hurt")
func ai(d: float, F: Node) -> void:
	var W: Dictionary = F.data(kind); F.tv = 0.0; F.glide = false
	match act:
		"hurt":
			if t > 0.3:
				if F.row >= 4: F.row = 0; play("sink")
				else: play("rest"); t = 0.7
		"sink": if t > 0.4: play("under")
		"under":
			F.tv = clampf(F.dx * 5.0, -W.fast, W.fast)
			if t > 0.8 and F.ad < 0.12 or t > 1.7: play("wind_pop")
		"wind_pop": F.ring(position.x, 0.5, t / W.wind[0]); if t > W.wind[0]: play("pop"); hitted = false; F.shake(0.4)
		"pop":
			if t < 0.18 and F.ad < 0.48 and not hitted and F.open_to("jump", 0.68): hitted = true; F.strike(W.dmg[0])
			if t > 0.35: play("rest"); F.row = 0
		"wind_bite": F.mark(position.x, position.x + F.s * 1.15, t / W.wind[1]); if t > W.wind[1]: play("bite"); hitted = false
		"bite":
			if t > 0.06 and t < 0.2 and F.ad < 1.12 and not hitted and F.open_to("roll"): hitted = true; F.strike(W.dmg[1])
			if t > 0.45: play("rest"); t = 0.6
		"rest": if t > W.rest: play("sink") if randf() < 0.7 or F.ad > 1.3 else play("wind_bite")
		_: if F.cool <= 0.0 or F.ad < 0.9: play("sink")
func pose() -> void:
	ph = fposmod(ph + dt * (0.5 + absf(vel) * 0.9), 1.0); var a := ph * TAU; var bend := 0.0; var side := 9.0; var up := 0.0; var hd := 0.0; var jaw := 4.0; var gone := 0.0; var sh := Vector3.ZERO; var want := 0.0
	match act:
		"walk", "run": bend = 7.0; side = 13.0; hd = -16.0; want = 0.24
		"alert": up = 0.10 * sin(clampf(t / 0.45, 0.0, 1.0) * PI); jaw = 40.0
		"sink": want = smoothstep(0.0, 0.4, t); bend = 6.0
		"under": want = 1.0; sh = Vector3(0, 0.02 * absf(sin(t * 22.0)), 0)
		"wind_pop": want = 1.0; sh = Vector3(sin(t * 70.0) * 0.02, 0.05 + 0.03 * absf(sin(t * 40.0)), 0)
		"pop": want = 1.0 - smoothstep(0.0, 0.10, t); up = 0.16 * sin(clampf(t / 0.35, 0.0, 1.0) * PI); jaw = 46.0; hd = -30.0
		"wind_bite": bend = -13.0 * smoothstep(0.0, 0.3, t); jaw = 44.0; hd = 20.0; sh.x = sin(t * 60.0) * 0.01
		"bite": var f := smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.24, 0.45, t)); bend = 25.0 * f; hd = -34.0 * f; jaw = 40.0 * (1.0 - f) + 4.0
		"rest": bend = 6.0 + sin(t * 6.0) * 3.0; side = 15.0; hd = 10.0
		"stun": bend = 8.0 + sin(t * 3.6) * 6.0; side = 20.0; hd = 14.0; jaw = 20.0; up = 0.05 * sin(clampf(t / 0.35, 0.0, 1.0) * PI)
		"hurt": bend = -15.0 * (1.0 - smoothstep(0.05, 0.3, t)); jaw = 30.0
		"die": var f := smoothstep(0.0, 0.55, t); bend = -22.0 * f; side = 5.0; jaw = 34.0; gone = smoothstep(0.85, 1.5, t)
	deep = want if act in ["sink", "under", "wind_pop", "pop"] else move_toward(deep, want, dt * 3.0); part.head.visible = deep < 0.97
	for i in 4: _r("s%d" % i, bend, 0, sin(a - i * 0.9) * side * (0.4 if i == 0 else 1.0), Vector3(0, up - deep * 0.86 + lift, 0) if i == 0 else Vector3.ZERO)
	_r("head", hd - bend * 1.6, sin(a * 1.0) * 6.0, -sin(a - 3.0) * side); _r("jaw", jaw); _r("mound", 0, 0, 0, sh); fade(gone)
