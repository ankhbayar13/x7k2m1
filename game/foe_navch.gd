# Навчин шулмас: үсэрч дайрна (сууж өнгөрөөнө), эргэж шүүрнэ (үсэрч давна). Загвар env/mob.glb
extends "res://foe.gd"
func _init() -> void: kind = "navch"; rig("mob")
func hint() -> String: return {"wind_leap": "Суу!", "wind_sweep": "Үсэр!"}.get(act, "")
func hurt(_n: int) -> void: if not act in ["leap", "sweep"]: play("hurt")
func ai(d: float, F: Node) -> void:
	var s: float = F.s; var ad: float = F.ad; var W: Dictionary = F.data(kind); F.tv = 0.0
	match act:
		"hurt":
			if t > 0.32:
				play("run"); F.cool = minf(F.cool, 0.45)
				if F.row >= 3: F.row = 0; F.cool = 0.7; F.vx = -s * 4.6   # гурав дараалан цохиулбал ухарна
		"wind_leap": if t > W.wind[0]: play("leap"); F.vx = clampf(F.dx + s * 0.45, -2.3, 2.3) / 0.46
		"leap":
			lift = maxf(0.0, sin(clampf(t / 0.46, 0.0, 1.0) * PI) * 0.62)
			if ad < 0.42 and F.open_to("duck") and F.hero().lift < lift + 0.55: F.strike(W.dmg[0]); F.vx *= -0.4
			if t > 0.46: lift = 0.0; F.vx = 0.0; play("rest"); F.row = 0
		"wind_sweep": if t > W.wind[1]: play("sweep"); F.vx = s * 2.9
		"sweep":
			if ad < 0.58 and F.open_to("jump", 0.24): F.strike(W.dmg[1])
			if t > 0.42: F.vx = 0.0; play("rest"); F.row = 0
		"rest": if t > 0.75: play("run"); F.cool = randf_range(0.5, 1.2)
		_:
			if act != "run": play("run")
			F.tv = s * 1.15 if ad > 1.35 else (-s * 0.7 if ad < 0.8 else 0.0)
			if F.cool <= 0.0 and ad < 1.9: play("wind_leap" if randf() < 0.55 else "wind_sweep"); rotation_degrees.y = 90.0 * s
	F.glide = act in ["leap", "sweep"]
# ---- хөдөлгөөн
func pose() -> void:
	var go := absf(vel); ph = fposmod(ph + dt * (1.1 + go * 1.5), 1.0); var s := sin(ph * TAU); var c := cos(ph * TAU); var b := sin(clock * 3.0); var sq := 1.0 + b * 0.022; var lean := 0.0; var y := 0.0; var spin := 0.0; var roll := 0.0; var gone := 0.0; var sway := Vector3.ZERO; var over := 0.0; var low := 0.0
	var aL := Vector3(b * 7.0, 0, 12.0 + b * 4.0); var aR := Vector3(-b * 7.0, 0, -12.0 - b * 4.0); var lL := 0.0; var lR := 0.0; var hd := Vector3(sin(clock * 1.3) * 4.0, sin(clock * 0.9) * 13.0, sin(clock * 1.1 + 1.0) * 5.0)   # эргэн тойрноо ажиглана
	match act:
		"walk", "run":   # бөмбөрч үсэрхийлэн гүйнэ: газар хүрэхдээ шахагдаж, агаарт сунана
			var k := 1.0 if act == "walk" else 1.6; var up := absf(c); y = up * 0.045 * k; sq = 1.0 + (up - 0.55) * 0.13 * k; roll = s * 8.0; lean = 6.0 * k; spin = s * 7.0 * k; lL = s * 34.0 * k; lR = -s * 34.0 * k; hd = Vector3(-4, -s * 6.0, 0)
			if act == "run": aL = Vector3(-74.0 - s * 34.0, 0, 26.0 + c * 10.0); aR = Vector3(-74.0 + s * 34.0, 0, -26.0 + c * 10.0)   # хумсаа сарвалзуулна
			else: aL = Vector3(-s * 38.0, 0, 14); aR = Vector3(s * 38.0, 0, -14)
		"dig":   # хонгил ухаж байна (ehlel.gd)
			var q := sin(t * 12.0); var w := sin(t * 3.1); lean = 34.0 + 4.0 * q; y = 0.02 * absf(q); roll = w * 6.0; spin = w * 7.0; aL = Vector3(-74 - 46 * q, 0, 8); aR = Vector3(-74 + 46 * q, 0, -8); lL = -16.0; lR = 20.0; hd = Vector3(-8, q * 9.0, 0); sway.z = 0.03 * q
		"alert": var f := clampf(t / 0.45, 0.0, 1.0); y = sin(f * PI) * 0.26; sq = 1.0 + 0.24 * sin(f * TAU); aL = Vector3(-165 * sin(f * PI), 0, 36); aR = Vector3(-165 * sin(f * PI), 0, -36); lL = 24.0 * sin(f * PI); lR = -lL
		"wind_leap":   # намхан бөхийж, ташаагаа савлаад чичирнэ
			var f := smoothstep(0.0, 0.28, t); var g := smoothstep(0.45, 0.80, t); sq = 1.0 - 0.27 * f - 0.05 * g + 0.02 * sin(t * 60.0) * g; lean = 20.0 * f + 6.0 * g; roll = sin(t * 19.0) * 8.0 * f * (1.0 - g); spin = sin(t * 19.0 + 0.6) * 9.0 * f * (1.0 - g); aL = Vector3(76, 0, 40) * f; aR = Vector3(76, 0, -40) * f; lL = -24 * f; lR = -24 * f; hd = Vector3(-16.0 * f, 0, 0); sway.z = -0.07 * f - 0.05 * g
		"leap":   # сунаж нисээд хоёр хумсаараа дээрээс буулгана
			var f := clampf(t / 0.46, 0.0, 1.0); sq = 1.0 + 0.26 * sin(minf(f * 1.4, 1.0) * PI); lean = lerpf(46.0, 18.0, f); var r := lerpf(-172.0, -52.0, smoothstep(0.52, 0.86, f)); aL = Vector3(r, 0, 24); aR = Vector3(r, 0, -24); lL = lerpf(64.0, -30.0, f); lR = lerpf(52.0, -30.0, f); hd = Vector3(-16, 0, 0)
		"wind_sweep":   # биеэ мушгина
			var f := smoothstep(0.0, 0.34, t); sq = 1.0 - 0.17 * f; spin = -128.0 * f - 5.0 * sin(t * 40.0) * smoothstep(0.4, 0.7, t); lean = 12.0 * f; roll = -10.0 * f; aL = Vector3(-30, 0, 96) * f; aR = Vector3(40, 0, -70) * f; lL = 20.0 * f; lR = -20.0 * f; hd = Vector3(0, 60.0 * f, 0)
		"sweep": var f := smoothstep(0.0, 0.42, t); spin = -128.0 + 928.0 * f; sq = 0.84; y = 0.09 * sin(f * PI); roll = 12.0 * sin(f * PI); aL = Vector3(-12, 0, 92); aR = Vector3(-12, 0, -92); lL = 26; lR = -26
		"rest":   # буухдаа дарагдаад амьсгаадна
			var f := 1.0 - smoothstep(0.0, 0.24, t); var p := sin(t * 13.0); sq = 0.95 - 0.24 * f * cos(t * 26.0) + 0.035 * p; lean = 17.0 + p * 2.0; roll = sin(t * 3.2) * 5.0; aL = Vector3(-26 - p * 4.0, 0, 9); aR = Vector3(-26 - p * 4.0, 0, -9); hd = Vector3(11.0 + p * 4.0, sin(t * 2.4) * 10.0, 0)
		"hurt":   # цохилтын зүг рүү эргэлдэж, нэг хөл дээрээ бүдэрнэ
			var f := hit_(); var k := 1.0 + 0.45 * force; lean = -34.0 * f * k; spin = -side * 58.0 * f * k; roll = side * -16.0 * f; y = 0.07 * k * sin(clampf(t / 0.26, 0.0, 1.0) * PI); sq = 1.0 + 0.10 * f; aL = Vector3(-96.0 - 24.0 * side, 0, 66) * f; aR = Vector3(-96.0 + 24.0 * side, 0, -66) * f; lL = (-44.0 if side <= 0.0 else 14.0) * f; lR = (-44.0 if side > 0.0 else 14.0) * f; hd = Vector3(-14, side * 24.0, 0) * f
		"stun": sq = 0.95 + 0.02 * sin(t * 6.0); lean = 8.0 + sin(t * 4.2) * 7.0; roll = sin(t * 3.1) * 13.0; spin = sin(t * 2.1) * 16.0; aL = Vector3(-14 + sin(t * 4.2) * 12.0, 0, 10); aR = Vector3(-14 - sin(t * 4.2) * 12.0, 0, -10); lL = 8.0 * sin(t * 3.1); lR = -lL; hd = Vector3(10.0 + cos(t * 5.0) * 9.0, 0, sin(t * 5.0) * 9.0)
		"knock", "die":   # эргэлдэн шидэгдэж нуруугаараа унана; амьд бол сэгсэрч үсрэн босно
			var g := smoothstep(0.52, 0.86, down) if act == "knock" else 0.0; var w := (1.0 - g) * (1.0 if down >= 0.0 else 0.0); var k := sin(t * 30.0); over = -450.0 * fly() if down < 0.0 else -90.0 * (1.0 - g); low = 0.02 * w; y = 0.24 * sin(g * PI); sq = 1.0 - 0.10 * w * (1.0 - g)
			var limp := smoothstep(0.1, 0.5, down) if act == "die" else 0.0; aL = Vector3(-150.0 + k * 30.0 * (1.0 - limp), 0, 50.0 + 30.0 * limp) * (1.0 - g); aR = Vector3(-150.0 - k * 30.0 * (1.0 - limp), 0, -50.0 - 30.0 * limp) * (1.0 - g); lL = (-50.0 + k * 34.0 * (1.0 - limp)) * (1.0 - g); lR = (-50.0 - k * 34.0 * (1.0 - limp)) * (1.0 - g); hd = Vector3(0, 0, 0); if act == "die": gone = smoothstep(0.85, 1.5, t)
	root.scale = Vector3(1.0 / sqrt(sq), sq, 1.0 / sqrt(sq)); root.rotation_degrees = Vector3(lean + over, spin, roll); var C := Vector3(0, 0.36, 0); root.position = (C - Basis(Vector3.RIGHT, deg_to_rad(over)) * C if over != 0.0 else Vector3.ZERO) + sway + Vector3(0, y + low + lift, 0); fade(gone)
	_s("body", hd.x, hd.y, hd.z); _s("armL", aL.x, aL.y, aL.z); _s("armR", aR.x, aR.y, aR.z); _s("legL", -lL, 0, 0); _s("legR", -lR, 0, 0)
