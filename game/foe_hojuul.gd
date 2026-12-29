# Хожуул мангас: жирийн хожуул шиг хөдөлгөөнгүй сууж байгаад гэнэт босно (still, touch_). Тулаанд савж дэлсэнэ; олон цохиулбал хожуул болж хатуураад, дахин огцом босно. Загвар env/hojuul.glb, ухаан нь tul3.gd _hojuul
extends "res://foe.gd"
var wake_ := 0.0                                 # 0 унтаа хожуул .. 1 боссон
func _init() -> void: kind = "hojuul"; still = true; touch_ = 1.5; wide = Vector2(0.42, 0.42); rig("hojuul", {"eyes": "trunk", "jaw": "trunk", "armL": "trunk", "armR": "trunk", "handL": "armL", "handR": "armR"})
func soft() -> float: return 0.2 if act in ["sit", "wind_rise"] else 1.0
func downs() -> bool: return not act in ["sit", "wind_rise"]
func crown() -> Vector3: return position + Vector3(0, 0.86, 0)
func hurt(_n: int) -> void: if not act in ["slam", "rise", "sit", "wind_rise"]: play("hurt")
func pose() -> void:
	var asleep := act in ["idle", "sit", "wind_rise"]; wake_ = move_toward(wake_, 0.0 if asleep else 1.0, dt * (9.0 if not asleep else 6.0)); var w := wake_; var v := absf(vel); ph = fposmod(ph + dt * (0.8 + v * 1.7), 1.0); var s := sin(ph * TAU); var c := cos(ph * TAU); var b := sin(clock * 2.6); var y := 0.0; var sq := 1.0 + b * 0.012 * w; var tilt := Vector3.ZERO; var over := 0.0; var gone := 0.0; var o := Vector3.ZERO
	var aL := Vector3(b * 6.0, 0, 6.0); var aR := Vector3(-b * 6.0, 0, -6.0); var hL := Vector3.ZERO; var hR := Vector3.ZERO; var jaw := 4.0 + 4.0 * b; var leg := 0.0; var up := 0.0
	match act:
		"walk", "run": tilt = Vector3(5.0, s * 9.0, s * 11.0) * minf(1.0, v * 1.5 + 0.3); y = absf(c) * 0.05; aL.x = -s * 34.0; aR.x = s * 34.0; leg = s * 24.0   # найган дайвалзаж алхана
		"alert": var f := clampf(t / 0.5, 0.0, 1.0); var g := sin(f * PI); y = 0.24 * g; sq = 1.0 + 0.22 * sin(f * TAU); aL = Vector3(-120 * g, 0, 60 * g); aR = Vector3(-120 * g, 0, -60 * g); jaw = 34.0 * g
		"wind_rise": var f := smoothstep(0.0, 0.7, t); o = Vector3(sin(t * 70.0) * 0.018 * f, 0, cos(t * 61.0) * 0.014 * f); sq = 1.0 - 0.13 * f
		"rise": var f := clampf(t / 0.42, 0.0, 1.0); var g := sin(f * PI); y = 0.34 * g; sq = 1.0 + 0.26 * sin(minf(f * 1.5, 1.0) * PI); aL = Vector3(-60, 0, 108) * g; aR = Vector3(-60, 0, -108) * g; tilt.y = 260.0 * smoothstep(0.0, 0.9, f); jaw = 40.0 * g
		"wind_slam": var f := smoothstep(0.0, 0.40, t); var g := smoothstep(0.5, 0.8, t); tilt = Vector3(-20.0 * f - 5.0 * g, 0, sin(t * 50.0) * 2.0 * g); aL = Vector3(-168 * f, 0, 14); aR = Vector3(-168 * f, 0, -14); hL.x = -26.0 * f; hR.x = -26.0 * f; jaw = 26.0 * f; o.z = -0.06 * f
		"slam": var f := smoothstep(0.0, 0.13, t) * (1.0 - smoothstep(0.34, 0.5, t)); tilt.x = 34.0 * f; aL = Vector3(-76 + 40.0 * (1.0 - f), 0, 4); aR = Vector3(-76 + 40.0 * (1.0 - f), 0, -4); hL.x = 20.0 * f; hR.x = 20.0 * f; o.z = 0.14 * f; sq = 1.0 - 0.10 * f
		"rest": var p := sin(t * 9.0); tilt = Vector3(16.0 + p * 3.0, sin(t * 2.6) * 10.0, sin(t * 3.4) * 6.0); aL = Vector3(-8, 0, 2); aR = Vector3(-8, 0, -2); jaw = 16.0 + 8.0 * p; sq = 0.96
		"hurt": var f := hit_(); var k := 1.0 + 0.5 * force; tilt = Vector3(-18.0 * k, -side * 36.0, side * -12.0) * f; aL = Vector3(-70, 0, 60) * f; aR = Vector3(-70, 0, -60) * f; jaw = 30.0 * f; y = 0.04 * f
		"stun": tilt = Vector3(8.0 + sin(t * 4.0) * 7.0, sin(t * 2.0) * 16.0, sin(t * 3.0) * 11.0); aL = Vector3(-10 + sin(t * 4.0) * 10.0, 0, 6); aR = Vector3(-10 - sin(t * 4.0) * 10.0, 0, -6); jaw = 22.0
		"knock", "die":   # хажуулдаж өнхрөөд унана
			var g := smoothstep(0.52, 0.88, down) if act == "knock" else 0.0; over = -450.0 * fly() if down < 0.0 else -90.0 * (1.0 - g); up = 0.05 * (1.0 - g) * (1.0 if down >= 0.0 else 0.0); var k := sin(t * 26.0) * (1.0 - smoothstep(0.2, 0.6, down) if act == "die" else 1.0); aL = Vector3(-120 + k * 30.0, 0, 60) * (1.0 - g); aR = Vector3(-120 - k * 30.0, 0, -60) * (1.0 - g); leg = k * 26.0 * (1.0 - g); jaw = 30.0 * (1.0 - g); if act == "die": gone = smoothstep(0.85, 1.5, t)
	root.scale = Vector3(1.0 / sqrt(sq), sq, 1.0 / sqrt(sq)); root.rotation_degrees = Vector3(over, 0, 0); var C := Vector3(0, 0.34, 0); root.position = (C - Basis(Vector3.RIGHT, deg_to_rad(over)) * C if over != 0.0 else Vector3.ZERO) + o + Vector3(0, y + up + lift, 0); fade(gone)
	_s("trunk", tilt.x, tilt.y, tilt.z); _s("jaw", jaw * w); var a := maxf(0.02, w); part.armL.scale = Vector3.ONE * a; part.armR.scale = Vector3.ONE * a; part.armL.visible = w > 0.05; part.armR.visible = w > 0.05; part.eyes.scale = Vector3(1, maxf(0.05, smoothstep(0.2, 0.9, w) * (0.12 if fposmod(clock, 3.7) < 0.12 else 1.0)), 1); part.eyes.visible = w > 0.15
	_s("armL", aL.x, aL.y, aL.z); _s("armR", aR.x, aR.y, aR.z); _s("handL", hL.x, 0, 0); _s("handR", hR.x, 0, 0); _s("legL", leg, 0, 0); _s("hegR", leg, 0, 0); _s("legR", -leg, 0, 0); _s("hegL", -leg, 0, 0)
