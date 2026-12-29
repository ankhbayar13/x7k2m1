# Аалзан шулмас: торон бөмбөлөг шидэж удаашруулаад, дараа нь үсэрч дайрна. Загвар env/aalz.glb, ухаан нь tul3.gd _aalz
extends "res://foe.gd"
const LEGS := ["l0L", "l0R", "l1L", "l1R", "l2L", "l2R", "l3L", "l3R"]
func _init() -> void:
	kind = "aalz"; wide = Vector2(0.46, 0.52); var U := {"abd": "head", "fang": "head"}
	for l in LEGS: U[l] = "head"
	rig("aalz", U)
func crown() -> Vector3: return position + Vector3(0, 0.62 + lift, 0)
func hurt(_n: int) -> void: if not act in ["leap", "spit"] and not (act == "wind_leap" and t > 0.25): play("hurt")
func pose() -> void:
	var v := absf(vel); ph = fposmod(ph + dt * (0.5 + v * 2.6), 1.0); var b := sin(clock * 2.4); var y := 0.012 * b; var tilt := Vector3.ZERO; var ab := Vector3(b * 5.0, sin(clock * 1.3) * 8.0, 0); var fang := 8.0 * maxf(0.0, sin(clock * 3.3)); var step_ := clampf(v * 1.4, 0.0, 1.0); var lift_ := 0.0; var curl := 0.0; var wave := 0.0; var over := 0.0; var gone := 0.0; var o := Vector3.ZERO; var up := 0.0
	match act:
		"walk", "run": y = 0.02 * absf(sin(ph * TAU * 2.0)); tilt.y = sin(ph * TAU) * 5.0
		"alert": var g := sin(clampf(t / 0.45, 0.0, 1.0) * PI); y = 0.10 * g; tilt.x = -26.0 * g; lift_ = 60.0 * g; fang = 40.0 * g   # урд хөлөө өргөж айлгана
		"wind_web": var f := smoothstep(0.0, 0.35, t); var g := smoothstep(0.45, 0.8, t); y = 0.12 * f; tilt.x = 14.0 * f; ab = Vector3(74.0 * f, 0, sin(t * 60.0) * 4.0 * g); fang = 20.0 * f   # гэдсээ урагш нугална
		"spit": var g := 1.0 - smoothstep(0.05, 0.30, t); ab.x = 88.0 * g; tilt.x = 6.0 * g; y = 0.08 * g; fang = 34.0 * g
		"wind_leap": var f := smoothstep(0.0, 0.3, t); var g := smoothstep(0.45, 0.8, t); y = -0.13 * f; o.z = -0.10 * f; tilt = Vector3(-8.0 * f, sin(t * 21.0) * 6.0 * (1.0 - g), 0); lift_ = 26.0 * f + 5.0 * sin(t * 50.0) * g; fang = 44.0 * f
		"leap": var f := clampf(t / 0.46, 0.0, 1.0); tilt.x = lerpf(-24.0, 20.0, f); lift_ = lerpf(70.0, -10.0, smoothstep(0.4, 1.0, f)); fang = 46.0; y = 0.05
		"rest": var p := sin(t * 9.0); y = -0.09 + 0.02 * p; ab.x = -8.0 + 6.0 * p; tilt.z = sin(t * 3.0) * 5.0; wave = 6.0
		"hurt": var f := hit_(); var k := 1.0 + 0.5 * force; tilt = Vector3(-22.0 * k, -side * 40.0, -side * 14.0) * f; lift_ = 34.0 * f; y = 0.06 * f; ab.x = 20.0 * f
		"stun": tilt = Vector3(6.0, sin(t * 2.2) * 18.0, sin(t * 3.4) * 9.0); y = -0.10; wave = 16.0
		"knock", "die":   # нуруугаараа унаж, хөлөө атируулна
			var g := smoothstep(0.55, 0.90, down) if act == "knock" else 0.0; over = -540.0 * fly() if down < 0.0 else -180.0 * (1.0 - g); up = 0.10 * (1.0 - g) * (1.0 if down >= 0.0 else 0.0); curl = (46.0 + sin(t * 24.0) * 14.0 * (1.0 - smoothstep(0.2, 0.7, down) if act == "die" else 1.0)) * (1.0 - g); if act == "die": gone = smoothstep(0.85, 1.5, t)
	var C := Vector3(0, 0.34, 0); root.rotation_degrees = Vector3(over, 0, 0); root.position = (C - Basis(Vector3.RIGHT, deg_to_rad(over)) * C if over != 0.0 else Vector3.ZERO) + o + Vector3(0, y + up + lift, 0); fade(gone)
	_s("head", tilt.x, tilt.y, tilt.z); _s("abd", ab.x, ab.y, ab.z); _s("fang", -fang)
	for i in 8:   # хөлүүд ээлжлэн алхана; биеийн хөдөлгөөнийг хэсэгчлэн засна
		var k := i / 2; var s := 1.0 if i % 2 == 0 else -1.0; var p := sin(ph * TAU + (0.0 if (k + i) % 2 == 0 else PI)); var q := maxf(0.0, cos(ph * TAU + (0.0 if (k + i) % 2 == 0 else PI))); var front := 1.0 if k == 0 else (0.35 if k == 1 else 0.0); var sw := sin(clock * 3.0 + i * 1.3) * (2.0 + wave)
		_s(LEGS[i], -lift_ * front - tilt.x * 0.6, p * 17.0 * step_ - tilt.y * 0.7, s * (q * 13.0 * step_ + sw * 0.5 + lift_ * front * 0.25 - y * 70.0 * (1.0 if over == 0.0 else 0.0)) - s * curl - tilt.z * 0.5)
