# Чулуун яст: чулуун хуяг нь цохилтыг бараг өнгөрөөхгүй. Бөмбөгөр болж өнхрөхөд нь үсэрч давбал дээш харж унана, тэр үед нь цохино. Загвар env/yast.glb
extends "res://foe.gd"
var way := 1.0; var twice := false; var spin := 0.0; var hitted := false
func _init() -> void: kind = "yast"; rig("yast", {"head": "shell", "tail": "shell", "body": "shell", "legFL": "shell", "legFR": "shell", "legBL": "shell", "legBR": "shell"})
func hint() -> String: return "Үсэр!" if act == "wind_roll" else ("Одоо цохь!" if act == "dizzy" and t < 1.2 else "")
func soft() -> float: return 1.5 if act == "dizzy" else 0.2
func reached(h: float) -> bool: return h < 0.65 and act != "roll"
func solid() -> bool: return act != "roll"
func crown() -> Vector3: return position + Vector3(0, 0.56, 0)
func hurt(_n: int) -> void: if act in ["idle", "walk", "run"]: play("tuck")
func ai(_d: float, F: Node) -> void:
	var W: Dictionary = F.data(kind); F.tv = 0.0; F.glide = act == "roll"
	match act:
		"tuck":
			if t < 0.1: F.vx = -F.s * 3.4   # цохиулбал хумигдаж ухраад, шууд өнхөрнө: зүгээр цохиод байж болохгүй
			if t > 0.45: way = F.s; twice = false; play("wind_roll")
		"wind_roll":
			F.mark(position.x + way * 0.3, position.x + way * 3.4, t / W.wind[0])
			if t > W.wind[0]: play("roll"); hitted = false; F.vx = way * W.fast
		"roll":
			F.vx = way * W.fast
			if F.ad < 0.42 and not hitted and F.open_to("jump", 0.34): hitted = true; F.strike(W.dmg[0])
			var edge: bool = way * position.x > F.half - 0.15
			if t > 0.85 or edge:
				F.vx = -way * 0.8 if edge else 0.0; if edge: F.shake(0.5)
				if F.left() < 0.5 and not twice and not hitted: twice = true; way = signf(F.dx) if F.dx != 0.0 else 1.0; play("wind_roll"); t = W.wind[0] * 0.2
				else: twice = false; play("run" if hitted else "dizzy"); F.cool = 1.2
		"dizzy": if t > W.rest: play("run"); F.cool = 0.9
		_:
			if act != "run": play("run")
			F.tv = F.s * 0.55 if F.ad > 2.0 else (-F.s * 0.8 if F.ad < 1.45 else 0.0)
			if F.cool <= 0.0 and (F.ad > 1.3 or t > 2.0 or absf(position.x) > F.half - 0.3): way = F.s if F.s != 0.0 else 1.0; play("wind_roll")
func pose() -> void:
	ph = fposmod(ph + dt * (0.8 + absf(vel) * 2.2), 1.0); var s := sin(ph * TAU); var c := cos(ph * TAU); var b := sin(clock * 2.4); var k := clampf(absf(vel) * 1.6, 0.0, 1.0) if act in ["walk", "run"] else 0.0; var ball := act in ["wind_roll", "roll"] or act == "tuck" and t < 0.36; var y := 0.0; var gone := 0.0; var tilt := Vector3.ZERO; var hd := Vector3(b * 3.0, 0, 0)
	for n in part: part[n].visible = (n == "ball") == ball or n == "ball" and ball
	var leg := func(n: String, v: float) -> void: _r(n, v * 26.0 * k, 0, 0, Vector3(0, maxf(0.0, cos(ph * TAU + (0.0 if v == s else PI))) * 0.03 * k, 0))
	leg.call("legFL", s); leg.call("legBR", s); leg.call("legFR", -s); leg.call("legBL", -s)
	match act:
		"walk", "run": y = absf(c) * 0.012 * k; tilt.z = s * 3.0 * k; hd = Vector3(s * 4.0, 0, 0)
		"alert": var f := clampf(t / 0.45, 0.0, 1.0); y = sin(f * PI) * 0.12; hd.x = -24.0 * sin(f * PI)
		"tuck": y = 0.05 * sin(clampf(t / 0.2, 0.0, 1.0) * PI)
		"wind_roll": y = 0.02 * absf(sin(t * 46.0)); spin += dt * 900.0 * smoothstep(0.1, 0.6, t)
		"roll": y = absf(sin(t * 13.0)) * 0.05; spin += dt * 940.0
		"dizzy", "die", "stun":
			var f := smoothstep(0.0, 0.25, t); tilt.z = 180.0 * f + sin(t * 9.0) * 9.0 * (1.0 - smoothstep(0.4, 2.2, t) * 0.7); y = 0.08 * f + 0.22 * sin(clampf(t / 0.28, 0.0, 1.0) * PI)
			for i in 4: _r(["legFL", "legFR", "legBL", "legBR"][i], sin(t * 15.0 + i * 1.7) * 34.0)
			hd = Vector3(-26 + sin(t * 7.0) * 12.0, sin(t * 5.0) * 22.0, 0); if act == "die": gone = smoothstep(0.85, 1.5, t)
	_r("head", hd.x, hd.y, hd.z); _r("tail", 0, s * 14.0, 0); _r("ball", fposmod(spin, 360.0)); _r("shell", tilt.x, tilt.y, tilt.z, Vector3(0, y + lift, 0)); part.ball.position.y += y + lift; fade(gone)
