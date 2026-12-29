# Шөнийн эрвээхэй: дээгүүр нисэж, гэрэлт бөмбөлөг шиднэ (доогуур бол үсэрнэ, дээгүүр бол сууна), дараа нь шунгаж газардана. Агаарт байхад нь үсэрч цохиж унагаж болно. Загвар env/ervee.glb
extends "res://foe.gd"
const HIGH := 0.56
var low := false; var spat := 0; var again := false; var hitted := false; var way := 1.0
func _init() -> void: kind = "ervee"; rig("ervee", {"wingL": "body", "wingR": "body", "hindL": "body", "hindR": "body", "tail": "body"})
func high() -> float: return HIGH
func hint() -> String: return {"wind_spit": "Үсэр!" if low else "Суу!", "wind_dive": "Суу!", "rest": "Одоо цохь!" if t < 0.9 else ""}.get(act, "")
func reached(h: float) -> bool: return h - lift > -0.62 and h - lift < 0.75
func solid() -> bool: return lift < 0.4
func wake() -> void: play("rise"); again = false
func crown() -> Vector3: return position + Vector3(0, 0.62 + lift, 0)
func hurt(_n: int) -> void:
	if act in ["dive", "wind_dive", "wind_spit", "idle", "run", "walk"] and lift > 0.3: play("fall")
	elif act != "fall": play("hurt")
func ai(d: float, F: Node) -> void:
	var W: Dictionary = F.data(kind); F.tv = 0.0; F.glide = act == "dive"
	match act:
		"hurt": if t > 0.3: play("rest"); t = 0.5
		"fall": lift = maxf(0.0, lift - d * 2.6); if lift <= 0.0: play("rest")
		"rest": lift = move_toward(lift, 0.0, d * 2.0); if t > W.rest or F.row >= 4: F.row = 0; play("rise"); F.vx = -F.s * 3.2
		"rise": lift = move_toward(lift, HIGH, d * 1.7); if lift >= HIGH: play("run"); F.cool = 0.7; spat = 0
		"wind_spit":
			lift = move_toward(lift, 0.12 if low else 0.52, d * 2.4)   # шидэх өндөр рүүгээ очиж харуулна
			if t > W.wind[0]: F.shot("orb", position.x + F.s * 0.3, 0.27 if low else 0.90, F.s * W.fast, W.dmg[0]); play("spit"); spat += 1
		"spit":
			if t > 0.28:
				if F.left() < 0.5 and not again: again = true; low = not low; play("wind_spit"); t = 0.1
				else: again = false; play("run"); F.cool = 0.75
		"wind_dive": lift = move_toward(lift, HIGH + 0.14, d * 1.2); if t > W.wind[1]: play("dive"); way = F.s; hitted = false; F.vx = way * clampf(F.ad + 1.1, 2.0, 3.2) / 0.62
		"dive":
			var f := clampf(t / 0.62, 0.0, 1.0); lift = lerpf(HIGH + 0.14, 0.42, sin(minf(f * 1.25, 1.0) * PI * 0.5)) if f < 0.8 else lerpf(0.42, 0.0, (f - 0.8) / 0.2)
			if F.ad < 0.40 and f < 0.85 and not hitted and F.open_to("duck"): hitted = true; F.strike(W.dmg[1])
			if f >= 1.0 or absf(position.x) > F.half: lift = 0.0; F.vx = 0.0; play("rest"); F.row = 0
		_:
			if act != "run": play("run")
			lift = move_toward(lift, HIGH + 0.05 * sin(clock * 3.0), d * 1.4); F.tv = F.s * 1.0 if F.ad > 2.3 else (-F.s * 1.1 if F.ad < 1.6 else 0.0)
			if F.cool <= 0.0:
				if spat >= 2: play("wind_dive"); spat = 0
				else: low = randf() < 0.5; play("wind_spit")
func pose() -> void:
	var fast := {"dive": 26.0, "rest": 3.4, "stun": 4.0, "die": 2.0, "wind_dive": 24.0, "idle": 9.0, "rise": 27.0, "wind_spit": 7.0, "fall": 30.0, "hurt": 26.0}.get(act, 13.0) as float; ph = fposmod(ph + dt * fast / TAU, 1.0); var f := sin(ph * TAU); var c := cos(ph * TAU)
	# салхинд хөвж байгаа мэт найман тоогоор савлана
	var w := clock * 1.8; var up := 22.0; var amp := 46.0; var lean := 12.0 + sin(w * 2.0) * 5.0; var y := 0.045 * c + 0.03 * sin(w * 2.0); var x := 0.07 * sin(w); var roll := -cos(w) * 11.0; var gone := 0.0; var tw := sin(w) * 8.0; var z := 0.0; var big_ := 1.0; var tail := 0.0
	match act:
		"rest": up = 40.0 + 22.0 * sin(t * 3.4); amp = 4.0; lean = 24.0 + sin(t * 8.0) * 5.0; y = -0.10 + 0.012 * sin(t * 8.0); x = 0.0; roll = sin(t * 2.6) * 6.0; tw = sin(t * 1.9) * 10.0   # далавчаа аажуухан дэлгэж амьсгаадна
		"hurt": var g := hit_(); up = 30.0; amp = 34.0; lean = 20.0 - (52.0 + 14.0 * force) * g; tw = -side * 62.0 * g; roll = -side * 30.0 * g; x = 0.0; y = -0.10 + 0.08 * g
		"wind_spit": var g := smoothstep(0.0, 0.45, t); var e := smoothstep(0.5, 0.8, t); up = lerpf(22.0, 68.0, g); amp = lerpf(40.0, 6.0, g); lean = -30.0 * g; z = -0.10 * g; tw = sin(t * 60.0) * 3.0 * e; big_ = 1.0 + 0.10 * g + 0.03 * sin(t * 40.0) * e; tail = 30.0 * g; x *= 1.0 - g; roll *= 1.0 - g
		"spit": var g := 1.0 - smoothstep(0.05, 0.28, t); up = lerpf(22.0, -26.0, g); amp = 10.0; lean = 50.0 * g; z = 0.16 * g; big_ = 1.0 - 0.10 * g; tail = -36.0 * g
		"wind_dive": var g := smoothstep(0.0, 0.35, t); up = lerpf(22.0, 60.0, g); amp = lerpf(46.0, 24.0, g); lean = -42.0 * g; z = -0.12 * g; roll = sin(t * 30.0) * 6.0 * g; tail = 26.0 * g
		"dive": var g := smoothstep(0.02, 0.42, t); lean = 74.0; up = 74.0; amp = 5.0; roll = 0.0; tw = 360.0 * g; x = 0.0; tail = -20.0   # өрөм шиг эргэж шунгана
		"rise": lean = -8.0 + 10.0 * f; up = 14.0; amp = 62.0; y = 0.07 * c; roll = 0.0; tail = 14.0
		"stun": var g := smoothstep(0.25, 0.0, lift); up = lerpf(20.0, 62.0, g); amp = lerpf(30.0, 5.0, g); roll = sin(t * 15.0) * 26.0 * (1.0 - g) + sin(t * 3.4) * 12.0 * g; lean = lerpf(-24.0, 20.0, g) + sin(t * 4.4) * 7.0; y = -0.10 * g; x = 0.0
		"fall": roll = t * 640.0; lean = -26.0; up = 48.0; amp = 24.0; x = 0.0
		"alert": var g := sin(clampf(t / 0.45, 0.0, 1.0) * PI); y = 0.18 * g; up = 60.0 * g; big_ = 1.0 + 0.08 * g
		"knock", "die":   # далавч нь дэрвэж эргэлдээд газарт наалдтал унана
			var g := smoothstep(0.50, 0.85, down) if act == "knock" else 0.0; x = 0.0; tw = 0.0
			if down < 0.0: roll = 720.0 * fly(); lean = lerpf(-50.0, 82.0, fly()); up = 40.0; amp = 26.0; y = 0.0
			else: roll = 0.0; lean = lerpf(82.0, 16.0, g); up = lerpf(2.0, 30.0, g) + 26.0 * (1.0 - smoothstep(0.0, 0.22, down)); amp = lerpf(3.0, 50.0, g); y = lerpf(-0.24, 0.0, g); ph = fposmod(ph + dt * 4.0 * g, 1.0)
			if act == "die": gone = smoothstep(0.85, 1.5, t); if down >= 0.0: up += 34.0 * smoothstep(0.2, 0.8, down)
			if not tossed: lift = move_toward(lift, 0.0, dt * 2.4)
	if act in ["idle", "walk", "run", "alert"] and lift == 0.0: y += 0.34   # газрын зураг дээр ч нисэж явна
	var a := up + f * amp; var h := up + sin(ph * TAU - 0.7) * amp   # хойд далавч нь хоцорч дагана
	_s("wingL", 0, -a, 6.0 + c * amp * 0.16); _s("wingR", 0, a, -6.0 - c * amp * 0.16); _s("hindL", 0, -h * 0.8 - 6.0, 0); _s("hindR", 0, h * 0.8 + 6.0, 0); _s("tail", -lean * 0.35 + c * 8.0 + tail, 0, -roll * 0.3 if absf(roll) < 60.0 else 0.0); part.body.scale = Vector3.ONE * big_
	if act in ["dive", "fall", "knock", "die"]: _r("body", lean, tw, roll, Vector3(x, y + lift, z)); fade(gone)
	else: _s("body", lean, tw, roll, Vector3(x, y + lift, z)); part.body.position.y = piv.body.y + y + lift; fade(gone)
