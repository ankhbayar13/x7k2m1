# Чулуун яст: чулуун хуяг нь цохилтыг бараг өнгөрөөхгүй. Бөмбөгөр болж өнхрөхөд нь үсэрч давбал дээш харж унана, тэр үед нь цохино. Загвар env/yast.glb
extends "res://foe.gd"
var way := 1.0; var twice := false; var spin := 0.0; var whirl := 0.0; var turn_ := 0.0; var hitted := false
func _init() -> void: kind = "yast"; rig("yast", {"head": "shell", "tail": "shell", "body": "shell", "legFL": "shell", "legFR": "shell", "legBL": "shell", "legBR": "shell"})
func hint() -> String: return "Үсэр!" if act == "wind_roll" else ("Одоо цохь!" if act == "dizzy" and t < 1.2 else "")
func soft() -> float: return 1.5 if act == "dizzy" else 0.2
func reached(h: float) -> bool: return h < 0.65 and act != "roll"
func solid() -> bool: return act != "roll"
func downs() -> bool: return act == "dizzy"      # хуягтай байхад нь шидэгдэхгүй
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
func struck(f: int, s: float) -> void: super(f, s); whirl += -s * 620.0 + randf_range(-60.0, 60.0) if act == "dizzy" else 0.0   # дээш харж хэвтэхэд нь цохивол дээрээ эргэлдэнэ
func pose() -> void:
	var v := absf(vel); ph = fposmod(ph + dt * (0.8 + v * 2.2), 1.0); var s := sin(ph * TAU); var c := cos(ph * TAU); var b := sin(clock * 2.0); var k := clampf(v * 1.6, 0.0, 1.0) if act in ["walk", "run"] else 0.0; var ball := act in ["wind_roll", "roll"] or act == "tuck" and t < 0.36; var y := 0.006 * b; var gone := 0.0; var tilt := Vector3.ZERO; var hd := Vector3(b * 4.0, sin(clock * 0.8) * 20.0, 0); var out := 0.0; var tail := sin(clock * 2.6) * 16.0; var o := Vector3.ZERO; var paw := 0.0
	for n in part: part[n].visible = (n == "ball") == ball or n == "ball" and ball
	turn_ = fposmod(turn_ + whirl * dt, 360.0); whirl *= exp(-dt * 2.6); if not act in ["dizzy", "stun", "die"]: turn_ = 0.0; whirl = 0.0
	match act:
		"walk", "run": y = absf(c) * 0.022 * k; tilt = Vector3(sin(ph * TAU * 2.0) * 2.5, s * 5.0, s * 6.0) * k; hd = Vector3(-6.0 + c * 9.0, s * 9.0, 0); out = 0.035 + 0.025 * c   # найган дүүжигнэж, хүзүүгээ сунгана
		"alert": var f := clampf(t / 0.55, 0.0, 1.0); var g := sin(f * PI); tilt.x = -34.0 * g; y = 0.10 * g; hd.x = -30.0 * g; out = 0.05 * g; paw = -46.0 * g   # хойд хөл дээрээ босно
		"tuck": var f := clampf(t / 0.24, 0.0, 1.0); y = 0.12 * sin(f * PI); spin += dt * 300.0
		"wind_roll": var f := smoothstep(0.1, 0.7, t); y = 0.03 * absf(sin(t * 46.0)) * f; o = Vector3(sin(t * 51.0) * 0.012 * f, 0, -0.13 * smoothstep(0.0, 0.5, t)); spin += dt * 1250.0 * f   # хойш ухарч, газар дээрээ эргэж хурдаа авна
		"roll": y = absf(sin(t * 10.5)) * 0.10; o.x = sin(t * 15.0) * 0.03; spin += dt * 1050.0
		"dizzy", "stun":   # яст мэлхий шиг эргэх гэж хөлөө савчина
			var f := smoothstep(0.0, 0.25, t); var r := sin(t * 5.2) * (9.0 + 15.0 * absf(sin(t * 1.7))); tilt = Vector3(sin(t * 3.4) * 9.0 * f, turn_, 180.0 * f + r * f); y = 0.08 * f + 0.24 * sin(clampf(t / 0.28, 0.0, 1.0) * PI) + 0.02 * absf(sin(t * 5.2)) * f; hd = Vector3(-30 + sin(t * 7.0) * 16.0, sin(t * 5.0) * 28.0, 0); out = 0.02; tail = sin(t * 13.0) * 26.0
		"knock":   # зоос шиг эргэж шидэгдээд хөл дээрээ бууж, толгойгоо сэгсэрнэ
			var f := fly(); tilt = Vector3(0, 540.0 * f, 180.0 + 180.0 * smoothstep(0.0, 0.9, f)); if down >= 0.0: tilt = Vector3(0, 180.0 * (1.0 - smoothstep(0.0, 0.3, down)), sin(down * 18.0) * 14.0 * (1.0 - smoothstep(0.0, 0.6, down))); hd = Vector3(12.0, sin(down * 22.0) * 34.0 * (1.0 - smoothstep(0.5, 0.95, down)), 0); y = 0.10 * sin(PI * 0.5 * maxf(0.0, 1.0 - down * 5.0))
		"die":
			var f := fly(); tilt = Vector3(0, 700.0 * f + turn_, 180.0 + 360.0 * f if down < 0.0 else 180.0 + sin(down * 11.0) * 16.0 * (1.0 - smoothstep(0.1, 0.8, down))); y = 0.08; hd = Vector3(-40, 0, 0); gone = smoothstep(0.85, 1.5, t); tail = 0.0
	var kick := act in ["dizzy", "stun"] or act in ["knock", "die"] and down < 0.0; var limp := 1.0 - smoothstep(0.0, 0.5, down) if act == "die" and down >= 0.0 else 0.0
	for i in 4:
		var n: String = ["legFL", "legBR", "legFR", "legBL"][i]; var m := 1.0 if i < 2 else -1.0; var w := m * s * 32.0 * k + (paw + 14.0 * sin(t * 24.0 + i) * signf(-paw) if i % 2 == 0 and paw != 0.0 else 0.0)
		if kick: w = sin(t * 17.0 + i * 1.7) * 42.0
		elif act == "die": w = 30.0 * m + sin(t * 20.0 + i) * 24.0 * limp
		_s(n, w, 0, 0, Vector3(0, maxf(0.0, m * c) * 0.045 * k, 0))
	_s("head", hd.x, hd.y, hd.z, Vector3(0, 0, out)); _s("tail", 0, tail, 0); _r("ball", fposmod(spin, 360.0), 0, 0, o); _r("shell", tilt.x, tilt.y, tilt.z, o + Vector3(0, y + lift, 0)); part.ball.position.y += y + lift; fade(gone)
