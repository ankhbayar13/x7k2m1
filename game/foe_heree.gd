# Хар хэрээ: дээгүүр эргэлдэж байгаад шунгана. Оносонгүй бол хошуугаараа газарт зоогдоно; Мөнхийн чавх унагана. Загвар env/heree.glb, ухаан нь tul3.gd _heree. jil.gd-д модон дээр сууна (act "perch")
extends "res://foe.gd"
const HIGH := 0.98
var spat := 0
func _init() -> void: kind = "heree"; wide = Vector2(0.26, 0.34); rig("heree", {"head": "body", "jaw": "head", "wingL": "body", "wingR": "body", "tipL": "wingL", "tipR": "wingR", "tail": "body", "legL": "body", "legR": "body"}, 0.0055)
func high() -> float: return HIGH
func reached(h: float) -> bool: return h - lift > -0.62 and h - lift < 0.75
func solid() -> bool: return lift < 0.4
func wake() -> void: play("up")
func crown() -> Vector3: return position + Vector3(0, 0.72 + lift, 0)
func hurt(_n: int) -> void:
	if lift > 0.3: play("fall")
	elif act != "fall": play("hurt")
func pose() -> void:
	var air := lift > 0.05 or act in ["run", "wind_dive", "dive", "up", "wind_gust", "fall"]; var rate: float = {"dive": 2.0, "wind_dive": 20.0, "up": 26.0, "fall": 30.0, "wind_gust": 22.0, "gust": 34.0}.get(act, 11.0); ph = fposmod(ph + dt * rate / TAU, 1.0); var f := sin(ph * TAU); var c := cos(ph * TAU); var b := sin(clock * 2.2); var w := clock * 1.6
	var fold := 0.0 if air else 1.0; var flap := f * 34.0 + 8.0; var tipf := sin(ph * TAU - 0.9) * 26.0; var lean := 10.0; var roll := 0.0; var tw := 0.0; var y := 0.0; var x := 0.0; var hd := Vector3(-8.0, 0, 0); var jaw := 0.0; var leg := 60.0 if air else 0.0; var tail := 0.0; var gone := 0.0; var z := 0.0; var over := 0.0; var up := 0.0
	if air: y = -0.05 * f; x = 0.05 * sin(w); roll = -cos(w) * 14.0
	match act:
		"idle", "perch": hd = Vector3(sin(clock * 1.7) * 8.0, 34.0 * signf(sin(clock * 1.1)) * smoothstep(0.1, 0.4, absf(sin(clock * 1.1))), 14.0 * sin(clock * 0.7)); tail = 8.0 * maxf(0.0, sin(clock * 3.1)); jaw = 24.0 * maxf(0.0, sin(clock * 0.9) - 0.8) * 5.0
		"walk": var h := absf(sin(clock * 7.0)); y = 0.06 * h; lean = 16.0 - 10.0 * h; hd.x = -12.0 + 14.0 * h
		"alert": var g := sin(clampf(t / 0.45, 0.0, 1.0) * PI); fold = 1.0 - g; flap = 50.0 * g; y = 0.14 * g; jaw = 40.0 * g; lean = -16.0 * g; hd.x = -20.0 * g
		"run": lean = 16.0 + sin(w * 2.0) * 5.0
		"up": lean = -10.0; flap = f * 52.0 + 10.0
		"wind_dive": var g := smoothstep(0.0, 0.35, t); lean = -34.0 * g; flap = f * 22.0 + 34.0 * g; jaw = 34.0 * g; hd.x = 26.0 * g; z = -0.12 * g; roll = sin(t * 34.0) * 5.0 * g
		"dive": lean = 62.0; fold = 0.55; flap = 30.0; tipf = 10.0; roll = 0.0; x = 0.0; hd.x = -30.0; tail = -20.0; tw = 360.0 * smoothstep(0.0, 0.36, t)
		"stuck":   # хошуу нь газарт зоогдсон: хөл, далавчаараа савчина
			var p := sin(t * 15.0); var g := smoothstep(0.0, 0.1, t); lean = 104.0 * g; y = 0.05; fold = 0.0; flap = 26.0 + p * 34.0; tipf = p * 20.0; hd.x = -16.0; leg = 40.0 + sin(t * 22.0) * 40.0; roll = sin(t * 6.0) * 10.0; tail = 20.0 * p
		"wind_gust": var g := smoothstep(0.0, 0.4, t); lean = -30.0 * g; flap = 62.0 * g + f * 14.0; tipf = 20.0; jaw = 30.0 * g
		"gust": lean = -14.0; flap = f * 70.0; tipf = f * 30.0; jaw = 40.0
		"hurt": var g := hit_(); fold = 0.4; lean = -40.0 * g; tw = -side * 56.0 * g; roll = -side * 26.0 * g; jaw = 36.0 * g; y = 0.05 * g; flap = 40.0 * g
		"rest": var p := sin(t * 8.0); lean = 22.0 + p * 4.0; fold = 0.55; flap = -8.0 + p * 6.0; jaw = 14.0 + 10.0 * p; hd.x = 6.0
		"stun": var g := smoothstep(0.25, 0.0, lift); lean = 20.0 * g + sin(t * 4.0) * 6.0; fold = 0.3; flap = lerpf(40.0, -14.0, g) + f * 16.0 * (1.0 - g); roll = sin(t * 3.2) * 14.0; hd = Vector3(sin(t * 5.0) * 10.0, 0, cos(t * 5.0) * 14.0); jaw = 18.0; leg = lerpf(60.0, 0.0, g)
		"fall": lean = -26.0; roll = t * 620.0; flap = f * 50.0; x = 0.0
		"knock", "die":
			var g := smoothstep(0.50, 0.85, down) if act == "knock" else 0.0; x = 0.0; fold = 0.2 * (1.0 - g) + g; leg = 0.0
			if down < 0.0: over = 0.0; roll = 700.0 * fly(); lean = lerpf(-40.0, 90.0, fly()); flap = f * 40.0
			else: roll = 0.0; lean = lerpf(94.0, 10.0, g); flap = lerpf(4.0 + 30.0 * (1.0 - smoothstep(0.0, 0.25, down)), 0.0, g); y = lerpf(-0.22, 0.0, g)
			if act == "die": gone = smoothstep(0.85, 1.5, t)
			if not tossed: lift = move_toward(lift, 0.0, dt * 2.4)
	if act == "run" and lift == 0.0 and vel > 0.0: y += 0.44   # газрын зураг дээр нисэж хөөнө
	var q := Vector3(lean, tw, roll); if act in ["dive", "fall", "knock", "die"]: _r("body", q.x, q.y, q.z, Vector3(x, y + lift + up, z))
	else: _s("body", q.x, q.y, q.z, Vector3(x, y + lift + up, z)); part.body.position.y = piv.body.y + y + lift + up
	fade(gone); _s("head", hd.x - lean * 0.55, hd.y, hd.z); _s("jaw", jaw); _s("tail", tail - lean * 0.2); _s("legL", leg); _s("legR", leg if act != "stuck" else 80.0 - leg)
	_s("wingL", 12.0 * fold, 62.0 * fold, flap * (1.0 - fold) - 16.0 * fold); _s("wingR", 12.0 * fold, -62.0 * fold, -flap * (1.0 - fold) + 16.0 * fold); _s("tipL", 0, 58.0 * fold, tipf * (1.0 - fold)); _s("tipR", 0, -58.0 * fold, -tipf * (1.0 - fold))
