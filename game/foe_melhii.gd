# Намгийн мэлхий: өндөр үсэрч дээрээс буух (газар дээр цагираг), урт хэлээрээ татах. Загвар env/melhii.glb, ухаан нь tul3.gd _melhii. ayalguu.gd-д цэцэгний дэргэд вааглана (act "croak")
extends "res://foe.gd"
var tongue := 0.0                                # хэлний урт (м)
func _init() -> void: kind = "melhii"; wide = Vector2(0.40, 0.42); rig("melhii", {"jaw": "body", "sac": "body", "lidL": "body", "lidR": "body", "tong": "body", "tip": "body"})
func crown() -> Vector3: return position + Vector3(0, 0.56 + lift, 0)
func reached(h: float) -> bool: return h - lift > -0.55 and h - lift < 0.75
func hurt(_n: int) -> void: if not act in ["hop", "puff", "tongue", "wind_puff"]: play("hurt")
func soft() -> float: return 0.5 if act == "wind_puff" else 1.0   # хөөж байхад нь зай ав
func downs() -> bool: return act != "wind_puff"
func pose() -> void:
	var v := absf(vel); var b := sin(clock * 2.6); var y := 0.0; var sq := 1.0 + 0.02 * b; var tilt := Vector3.ZERO; var jaw := 0.0; var sac := 0.55 + 0.25 * maxf(0.0, sin(clock * 2.6)); var fr := 0.0; var bk := 0.0; var lid := 1.0 if fposmod(clock, 3.1) < 0.14 else 0.0; var over := 0.0; var up := 0.0; var gone := 0.0; var tng := 0.0; var o := Vector3.ZERO; ph = fposmod(ph + dt * (0.6 + v * 1.1), 1.0)
	match act:
		"walk", "run": var f := fposmod(ph * 1.6, 1.0); var g := sin(clampf(f * 1.5, 0.0, 1.0) * PI) * minf(1.0, v * 2.0); y = 0.17 * g; sq = 1.0 + 0.12 * g - 0.10 * (1.0 - g) * minf(1.0, v); fr = -30.0 * g; bk = 52.0 * g; tilt.x = -12.0 * cos(clampf(f * 1.5, 0.0, 1.0) * PI) * minf(1.0, v)   # дэвхцэнэ
		"alert", "croak": var f := clampf(t / 0.5, 0.0, 1.0); var g := sin(f * PI); sac = 0.55 + 1.5 * g; tilt.x = -14.0 * g; jaw = 12.0 * g; y = 0.03 * g; sq = 1.0 + 0.06 * g
		"wind_hop": var f := smoothstep(0.0, 0.35, t); var g := smoothstep(0.4, 0.8, t); sq = 1.0 - 0.28 * f + 0.02 * sin(t * 60.0) * g; tilt.x = -10.0 * f; bk = -14.0 * f; lid = 0.4 * f
		"hop": var f := clampf(t / 0.62, 0.0, 1.0); sq = 1.0 + 0.20 * sin(f * PI); tilt.x = lerpf(-34.0, 26.0, f); fr = -50.0 * sin(f * PI); bk = 84.0 * (1.0 - smoothstep(0.6, 1.0, f)); jaw = 14.0
		"rest": var f := 1.0 - smoothstep(0.0, 0.24, t); var p := sin(t * 8.0); sq = 0.94 - 0.26 * f * cos(t * 24.0) + 0.03 * p; jaw = 16.0 + 6.0 * p; sac = 0.9 + 0.4 * p; lid = 0.5; tilt.z = sin(t * 3.0) * 4.0
		"wind_tongue": var f := smoothstep(0.0, 0.3, t); var g := smoothstep(0.4, 0.7, t); jaw = 30.0 * f; tilt.x = -16.0 * f; sac = 0.3; o.z = -0.08 * f; o.x = sin(t * 60.0) * 0.010 * g; tng = 0.10 * f
		"tongue": var g := smoothstep(0.0, 0.10, t) * (1.0 - smoothstep(0.20, 0.38, t)); jaw = 36.0 * (1.0 - smoothstep(0.30, 0.42, t)); tilt.x = 8.0 * g; o.z = 0.10 * g; tng = maxf(0.0, tongue * g)
		"wind_puff": var f := smoothstep(0.0, 0.6, t); sac = 0.6 + 2.2 * f; sq = 1.0 + 0.12 * f; tilt.x = -12.0 * f; o.x = sin(t * 66.0) * 0.012 * f
		"puff": var f := 1.0 - smoothstep(0.05, 0.35, t); sac = 0.4; jaw = 40.0 * f; sq = 1.0 - 0.18 * f; tilt.x = 10.0 * f
		"hurt": var f := hit_(); var k := 1.0 + 0.5 * force; tilt = Vector3(-24.0 * k, -side * 40.0, -side * 14.0) * f; sq = 1.0 - 0.10 * f; jaw = 24.0 * f; lid = f; y = 0.05 * f
		"stun": sq = 0.94 + 0.03 * sin(t * 5.0); tilt = Vector3(4.0, sin(t * 2.0) * 14.0, sin(t * 3.0) * 10.0); jaw = 20.0; tng = 0.16; lid = 0.6
		"knock", "die":
			var g := smoothstep(0.55, 0.90, down) if act == "knock" else 0.0; over = -540.0 * fly() if down < 0.0 else -180.0 * (1.0 - g); up = 0.0; var k := sin(t * 22.0) * (1.0 - smoothstep(0.2, 0.7, down) if act == "die" else 1.0); fr = (-50.0 + k * 20.0) * (1.0 - g); bk = (60.0 + k * 24.0) * (1.0 - g); jaw = 22.0 * (1.0 - g); tng = 0.14 * (1.0 - g); lid = 1.0 - g; if act == "die": gone = smoothstep(0.85, 1.5, t)
	root.scale = Vector3(1.0 / sqrt(sq), sq, 1.0 / sqrt(sq)); var C := Vector3(0, 0.22, 0); root.rotation_degrees = Vector3(over, 0, 0); root.position = (C - Basis(Vector3.RIGHT, deg_to_rad(over)) * C if over != 0.0 else Vector3.ZERO) + o + Vector3(0, y + up + lift, 0); fade(gone)
	_s("body", tilt.x, tilt.y, tilt.z); _s("jaw", jaw); part.sac.scale = Vector3.ONE * maxf(0.2, sac); part.tong.visible = tng > 0.02; part.tip.visible = tng > 0.02; part.tong.scale = Vector3(1, 1, maxf(0.02, tng)); part.tip.position = Vector3(piv.tip.x, piv.tip.y, piv.tong.z + tng)
	for s in ["L", "R"]: _s("leg" + s, fr); _s("heg" + s, bk); part["lid" + s].visible = lid > 0.05; part["lid" + s].rotation_degrees.x = lerpf(-50.0, 12.0, lid)
