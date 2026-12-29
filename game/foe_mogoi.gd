# Мөөгөн могой: газар доогуур орж, Жангарын доороос цухуйна (овгор чичирмэгц бултана). Цухуйсны дараа толгой нь эргэж, цохих зав гарна. Загвар env/mogoi.glb
extends "res://foe.gd"
var hitted := false; var deep := 0.0
func _init() -> void: kind = "mogoi"; rig("mogoi", {"s1": "s0", "s2": "s1", "s3": "s2", "head": "s3", "jaw": "head"})
func hint() -> String: return "Бултах!" if act in ["wind_pop", "wind_bite"] else ("Одоо цохь!" if act == "rest" and t < 0.9 else "")
func reached(h: float) -> bool: return deep < 0.6 and h < 0.75
func solid() -> bool: return deep < 0.6
func shade() -> Array: var L := super(); L[0][5] *= 1.0 - deep; return L
func wake() -> void: play("sink")
func crown() -> Vector3: return Vector3(part.head.global_position.x, position.y + maxf(0.30, part.head.global_position.y + 0.30), part.head.global_position.z)
func hurt(_n: int) -> void: if act in ["idle", "walk", "run", "rest", "hurt"]: play("hurt")
func ai(d: float, F: Node) -> void:
	var W: Dictionary = F.data(kind); F.tv = 0.0; F.glide = false
	match act:
		"hurt":
			if t > 0.3:
				if F.row >= 4: F.row = 0; play("sink")
				else: play("rest"); t = 0.7
		"sink": if t > 0.4: play("under")
		"under":
			F.tv = clampf(F.dx * 5.0, -W.fast, W.fast)
			if t > 0.8 and F.ad < 0.12 or t > 1.7: play("wind_pop")
		"wind_pop": F.ring(position.x, 0.5, t / W.wind[0]); if t > W.wind[0]: play("pop"); hitted = false; F.shake(0.4)
		"pop":
			if t < 0.18 and F.ad < 0.48 and not hitted and F.open_to("jump", 0.68): hitted = true; F.strike(W.dmg[0])
			if t > 0.35: play("rest"); F.row = 0
		"wind_bite": F.mark(position.x, position.x + F.s * 1.15, t / W.wind[1]); if t > W.wind[1]: play("bite"); hitted = false
		"bite":
			if t > 0.06 and t < 0.2 and F.ad < 1.12 and not hitted and F.open_to("roll"): hitted = true; F.strike(W.dmg[1])
			if t > 0.45: play("rest"); t = 0.6
		"rest": if t > W.rest: play("sink") if randf() < 0.7 or F.ad > 1.3 else play("wind_bite")
		_: if F.cool <= 0.0 or F.ad < 0.9: play("sink")
func toss(_v: float) -> void: tossed = true; vy = 0.0; lift = 0.0; down = 0.0; landed = 0   # газраас ургасан: шидэгдэхгүй, мод шиг ардаа савж унана
func pose() -> void:
	ph = fposmod(ph + dt * (0.55 + absf(vel) * 0.9), 1.0); var a := ph * TAU; var bend := 0.0; var side_ := 13.0; var up := 0.0; var hd := 0.0; var jaw := 5.0 + 5.0 * maxf(0.0, sin(clock * 2.1)); var gone := 0.0; var sh := Vector3.ZERO; var want := 0.0; var wave := 7.0; var tw := sin(clock * 0.9) * 16.0; var lash := Vector3.ZERO; var nod := sin(a * 1.0) * 9.0; var fall := 0.0
	match act:
		"walk", "run": bend = 8.0; side_ = 18.0; hd = -18.0; want = 0.22; wave = 11.0
		"alert": var f := sin(clampf(t / 0.45, 0.0, 1.0) * PI); up = 0.16 * f; jaw = 48.0 * f; bend = -10.0 * f; hd = 26.0 * f; tw = 0.0
		"sink": want = smoothstep(0.0, 0.4, t); bend = 6.0; tw = 300.0 * smoothstep(0.0, 0.4, t); side_ = 5.0   # эрэг шиг эргэж орно
		"under": want = 1.0; sh = Vector3(sin(t * 17.0) * 0.015, 0.025 * absf(sin(t * 22.0)), 0)
		"wind_pop": var f := smoothstep(0.0, 0.7, t); want = 1.0; sh = Vector3(sin(t * 70.0) * 0.024 * (0.4 + f), 0.04 + 0.05 * f + 0.03 * absf(sin(t * 40.0)), cos(t * 61.0) * 0.018 * f)
		"pop": var f := clampf(t / 0.35, 0.0, 1.0); want = 1.0 - smoothstep(0.0, 0.10, t); up = 0.13 * sin(f * PI); jaw = 54.0; hd = -34.0; tw = 520.0 * (1.0 - f) * (1.0 - f); side_ = 4.0; bend = -7.0 * sin(f * PI)
		"wind_bite": var f := smoothstep(0.0, 0.32, t); var g := smoothstep(0.4, 0.7, t); bend = -19.0 * f - 3.0 * g; jaw = 54.0 * f; hd = 34.0 * f; sh.x = sin(t * 60.0) * 0.014 * g; side_ = 13.0 * (1.0 - f) + 4.0 * sin(t * 50.0) * g; tw = 0.0; wave = 0.0; up = -0.05 * f
		"bite": var f := smoothstep(0.0, 0.09, t) * (1.0 - smoothstep(0.24, 0.45, t)); bend = 29.0 * f; hd = -44.0 * f; jaw = 54.0 * (1.0 - smoothstep(0.08, 0.13, t)) + 4.0; side_ = 3.0; tw = 0.0; wave = 0.0; up = 0.05 * f
		"rest": bend = 8.0 + sin(t * 6.0) * 4.0; side_ = 19.0; hd = 12.0; jaw = 14.0 + 8.0 * sin(t * 7.0); up = 0.02 * sin(t * 7.0)
		"stun": bend = 8.0 + sin(t * 3.6) * 6.0; side_ = 22.0; hd = 14.0; jaw = 20.0; up = 0.05 * sin(clampf(t / 0.35, 0.0, 1.0) * PI)
		"hurt": var f := hit_(); var k := 1.0 + 0.5 * force; bend = -15.0 * f * k; lash = Vector3(0, 0, -side * 17.0 * k); side_ = 13.0 * (1.0 - f); jaw = 36.0 * f; tw = -side * 34.0 * f; nod = 0.0   # ташуур шиг савлана
		"knock", "die": fall = 1.0 - (smoothstep(0.58, 0.92, down) if act == "knock" else 0.0); side_ = 3.0 + 10.0 * (1.0 - fall); wave = 7.0 * (1.0 - fall); jaw = 40.0 * fall; tw = 0.0; nod = 0.0; if act == "die": gone = smoothstep(0.85, 1.5, t); want = 0.45 * smoothstep(0.7, 1.4, t)
	deep = want if act in ["sink", "under", "wind_pop", "pop", "die"] else move_toward(deep, want, dt * 3.0); part.head.visible = deep < 0.97; if act == "knock" and landed == 0 and t > 0.20: landed = 1
	for i in 4:
		var e := bend + sin(a * 1.0 - i * 1.1) * wave; var l := lash * smoothstep(0.02 * i, 0.06 + 0.03 * i, t) * hit_() if act == "hurt" else Vector3.ZERO
		if fall > 0.0: var g := smoothstep(0.02 * i, 0.16 + 0.035 * i, t); e = -(24.0 * g - 5.0 * sin(clampf((t - 0.20 - 0.03 * i) / 0.22, 0.0, 1.0) * PI)) * fall + e * (1.0 - fall)   # ардаа унаад нэг ойно
		_r("s%d" % i, e, tw if i == 0 else 0.0, sin(a - i * 0.9) * side_ * (0.4 if i == 0 else 1.0) + l.z, Vector3(0, up - deep * 0.86 + lift, 0) if i == 0 else Vector3.ZERO)
	_r("head", hd - bend * 1.6 + (-26.0 * fall if fall > 0.0 else 0.0), nod, -sin(a - 3.0) * side_ * 0.9 - (lash.z * 1.4 * hit_() if act == "hurt" else 0.0)); _r("jaw", jaw); _r("mound", 0, 0, 0, sh); fade(gone)
