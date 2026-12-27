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
	ph = fposmod(ph + dt * (1.2 + absf(vel) * 1.7), 1.0); var s := sin(ph * TAU); var c := cos(ph * TAU); var b := sin(clock * 3.0); var sq := 1.0 + b * 0.015; var lean := 0.0; var y := 0.0; var spin := 0.0; var roll := 0.0; root.position = Vector3.ZERO; var gone := 0.0
	var aL := Vector3(b * 5.0, 0, 8); var aR := Vector3(-b * 5.0, 0, -8); var lL := 0.0; var lR := 0.0; var hd := Vector3(0, b * 3.0, 0)
	match act:
		"walk", "run":
			var k := 1.0 if act == "walk" else 1.7; roll = s * 6.0; lean = 5.0 * k; lL = s * 32.0 * k; lR = -s * 32.0 * k; y = absf(c) * 0.03 * k; aL = Vector3(-s * 30.0 * k - (40.0 if act == "run" else 0.0), 0, 10); aR = Vector3(s * 30.0 * k - (40.0 if act == "run" else 0.0), 0, -10)
		"alert": var f := clampf(t / 0.45, 0.0, 1.0); y = sin(f * PI) * 0.22; sq = 1.0 + 0.18 * sin(f * TAU); aL = Vector3(-150 * sin(f * PI), 0, 30); aR = Vector3(-150 * sin(f * PI), 0, -30)
		"wind_leap": var f := smoothstep(0.0, 0.35, t); sq = 1.0 - 0.26 * f + 0.02 * sin(t * 50.0); lean = 16.0 * f; aL = Vector3(60, 0, 30) * f; aR = Vector3(60, 0, -30) * f; lL = -20 * f; lR = -20 * f
		"leap": sq = 1.12; lean = 34.0 - t * 50.0; aL = Vector3(-150, 0, 26); aR = Vector3(-150, 0, -26); lL = 46; lR = 46
		"wind_sweep": var f := smoothstep(0.0, 0.3, t); sq = 1.0 - 0.12 * f; spin = -78.0 * f; lean = 8.0 * f; aL = Vector3(-20, 0, 74) * f; aR = Vector3(-20, 0, -74) * f
		"sweep": spin = -78.0 + 900.0 * smoothstep(0.0, 0.42, t); sq = 0.80; aL = Vector3(-10, 0, 82); aR = Vector3(-10, 0, -82)
		"rest": sq = 0.93 + 0.03 * sin(t * 16.0); lean = 12; aL = Vector3(-24, 0, 6); aR = Vector3(-24, 0, -6)
		"hurt": var f := 1.0 - smoothstep(0.05, 0.3, t); lean = -34.0 * f; sq = 1.0 + 0.10 * f; aL = Vector3(-70, 0, 46) * f; aR = Vector3(-70, 0, -46) * f; lL = -24 * f; lR = -24 * f
		"stun": sq = 0.95 + 0.02 * sin(t * 6.0); lean = 8.0 + sin(t * 4.2) * 7.0; roll = sin(t * 3.1) * 13.0; spin = sin(t * 2.1) * 16.0; aL = Vector3(-14 + sin(t * 4.2) * 12.0, 0, 10); aR = Vector3(-14 - sin(t * 4.2) * 12.0, 0, -10); lL = 8.0 * sin(t * 3.1); lR = -lL; hd = Vector3(10.0 + cos(t * 5.0) * 9.0, 0, sin(t * 5.0) * 9.0)
		"die": var f := smoothstep(0.0, 0.5, t); lean = -96.0 * f; y = sin(clampf(t / 0.45, 0.0, 1.0) * PI) * 0.26 + 0.10 * f; aL = Vector3(-120, 0, 50) * f; aR = Vector3(-120, 0, -50) * f; lL = -46 * f; lR = -30 * f; gone = smoothstep(0.85, 1.5, t); sq = 1.0
	root.rotation_degrees = Vector3(lean, spin, roll); root.position.y = y + lift; root.scale = Vector3(1.0 / sqrt(sq), sq, 1.0 / sqrt(sq)); fade(gone)
	_r("body", hd.x, hd.y, hd.z); _r("armL", aL.x, aL.y, aL.z); _r("armR", aR.x, aR.y, aR.z); _r("legL", -lL, 0, 0); _r("legR", -lR, 0, 0)
