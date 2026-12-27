# Шөнийн эрвээхэй: дээгүүр нисэж, гэрэлт бөмбөлөг шиднэ (доогуур бол үсэрнэ, дээгүүр бол сууна), дараа нь шунгаж газардана. Агаарт байхад нь үсэрч цохиж унагаж болно. Загвар env/ervee.glb
extends "res://foe.gd"
const HIGH := 0.56
var low := false; var spat := 0; var again := false; var hitted := false; var way := 1.0
func _init() -> void: kind = "ervee"; rig("ervee", {"wingL": "body", "wingR": "body", "hindL": "body", "hindR": "body", "tail": "body"})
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
	var fast := {"dive": 26.0, "rest": 3.0, "stun": 4.0, "die": 2.0, "wind_dive": 20.0, "idle": 9.0}.get(act, 13.0) as float; ph = fposmod(ph + dt * fast / TAU, 1.0); var f := sin(ph * TAU); var up := 24.0; var amp := 40.0; var lean := 12.0; var y := 0.03 * cos(ph * TAU); var roll := 0.0; var gone := 0.0; var tw := 0.0
	match act:
		"rest", "hurt": up = 58.0; amp = 6.0; lean = 22.0 + sin(t * 8.0) * 4.0; y = -0.10; if act == "hurt": lean = -28.0 * (1.0 - smoothstep(0.05, 0.3, t))
		"wind_spit": lean = -20.0 * smoothstep(0.0, 0.3, t); tw = sin(t * 60.0) * 2.0
		"stun": var g := smoothstep(0.25, 0.0, lift); up = lerpf(20.0, 62.0, g); amp = lerpf(30.0, 5.0, g); roll = sin(t * 15.0) * 26.0 * (1.0 - g) + sin(t * 3.4) * 12.0 * g; lean = lerpf(-24.0, 20.0, g) + sin(t * 4.4) * 7.0; y = -0.10 * g
		"spit": lean = 34.0 * (1.0 - smoothstep(0.05, 0.28, t))
		"wind_dive": lean = -34.0 * smoothstep(0.0, 0.3, t); up = 40.0
		"dive": lean = 58.0; up = 62.0; amp = 12.0
		"fall": roll = sin(t * 16.0) * 26.0; lean = -20.0
		"alert": y = 0.14 * sin(clampf(t / 0.45, 0.0, 1.0) * PI)
		"die": var g := smoothstep(0.0, 0.5, t); lean = -84.0 * g; up = 10.0; amp = 5.0; y = -0.24 * g; lift = move_toward(lift, 0.0, dt * 2.4); gone = smoothstep(0.85, 1.5, t)
	if act in ["idle", "walk", "run", "alert"] and lift == 0.0: y += 0.34   # газрын зураг дээр ч нисэж явна
	var a := up + f * amp; _r("wingL", 0, -a, 6); _r("wingR", 0, a, -6); _r("hindL", 0, -a * 0.8 - 6.0, 0); _r("hindR", 0, a * 0.8 + 6.0, 0); _r("tail", -lean * 0.35 + cos(ph * TAU) * 8.0); _r("body", lean, tw, roll, Vector3(0, y + lift, 0)); fade(gone)
