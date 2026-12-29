# Хонгорын морь: env/mori.glb (tools/build_horse.py). gait: idle walk trot gallop rear stuck graze; vel урагш хурд (м/с). seat(унаач): унаачийг эмээл дээр байрлуулна. Нүүр нь +z.
extends "res://foe.gd"
const UP := {"neck": "body", "head": "neck", "jaw": "head", "tail1": "body", "tail2": "tail1", "stL": "body", "stR": "body", "fuL": "body", "flL": "fuL", "fhL": "flL", "fuR": "body", "flR": "fuR", "fhR": "flR", "buL": "body", "blL": "buL", "bhL": "blL", "buR": "body", "blR": "buR", "bhR": "blR"}
const SADDLE := Vector3(0, 0.235, -0.03)   # унаачийн аарцаг, body хэсгээс
const STEP := {"walk": 0.95, "trot": 1.7, "gallop": 2.6}   # нэг үеийн урт, м
var gait := "idle"
var cur := {}                       # өнцөг гөлгөр шилжинэ
var bob := Vector3.ZERO             # x: налалт (градус), y: дээш
var land := Callable()
var blink := 0.0
func _init() -> void: kind = "horse"; wide = Vector2(0.30, 0.66); rig("mori", UP, 0.0050, 1.25)
func _w(n: String, x := 0.0, y := 0.0, z := 0.0) -> void: cur[n] = (cur.get(n, Vector3.ZERO) as Vector3).lerp(Vector3(x, y, z), 1.0 - exp(-dt * 9.0) if dt > 0.0 else 1.0)
func _x(n: String, x: float, y := 0.0, z := 0.0) -> void: cur[n] = Vector3(x, y, z)   # алхаа: шилжилтгүй
func pose() -> void:
	var s := sin(clock * 1.7); var to := Vector3.ZERO; ph = fposmod(ph + dt * maxf(absf(vel), 0.3) / STEP.get(gait, 1.0), 1.0) if STEP.has(gait) else ph
	match gait:
		"walk", "trot":
			var tr := gait == "trot"; var a := 24.0 if tr else 19.0
			for L in ([["fuL", 0.0], ["buR", 0.0], ["fuR", 0.5], ["buL", 0.5]] if tr else [["fuL", 0.0], ["buR", 0.25], ["fuR", 0.5], ["buL", 0.75]]): _leg(L[0], fposmod(ph + L[1], 1.0), a, 46.0 if tr else 34.0)
			var c := sin(ph * TAU * 2.0); _w("neck", 4.0 + c * 3.0); _w("head", 2.0 - c * 3.0); _w("jaw"); _w("tail1", 6.0 + 4.0 * c, 0, 4.0 * sin(ph * TAU)); _w("tail2", 6.0, 0, 6.0 * sin(ph * TAU - 1.0)); to = Vector3(0, (0.022 if tr else 0.008) * absf(c), 0)
		"gallop":   # урд, хойд хос хөл ээлжилнэ, дундаа агаарт
			_gal("fuL", ph, 1.0); _gal("fuR", fposmod(ph - 0.10, 1.0), 1.0); _gal("buL", fposmod(ph + 0.42, 1.0), -1.0); _gal("buR", fposmod(ph + 0.33, 1.0), -1.0)
			var c := cos(ph * TAU); var q := sin(ph * TAU); _x("neck", 20.0 + q * 9.0); _x("head", -12.0 - q * 5.0); _x("jaw", 6.0); _x("tail1", 52.0 + c * 9.0, 0, 5.0 * q); _x("tail2", 16.0 - q * 13.0); to = Vector3(-q * 6.0, 0.055 + 0.055 * c, 0)
		"rear":   # баярлаж хоёр хойд хөл дээрээ босно
			to = Vector3(-34, 0.10, 0); _w("neck", -4.0 + s * 3.0); _w("head", 12.0); _w("jaw", 20.0); _w("tail1", 24.0); _w("tail2", 10.0); for k in ["L", "R"]: _w("fu" + k, -46.0 + 14.0 * sin(clock * 9.0 + (0.0 if k == "L" else 2.0))); _w("fl" + k, 88.0); _w("fh" + k, 30.0); _w("bu" + k, 26.0); _w("bl" + k, 12.0); _w("bh" + k, -4.0)
		_:
			var st := gait == "stuck"; var j := sin(clock * 7.0) * smoothstep(0.3, 0.9, sin(clock * 0.9)) if st else 0.0   # ороонгонд: үе үе угзарна
			_w("neck", (6.0 if st else 0.0) + (46.0 if gait == "graze" else 0.0) + s * 2.0 - 14.0 * absf(j), 12.0 * j + 5.0 * sin(clock * 0.6), 0); _w("head", (8.0 if st else 2.0) - s * 1.5 + 14.0 * j, 6.0 * sin(clock * 0.45), 0); _w("jaw", 12.0 * absf(j)); _w("tail1", 4.0, 0, 14.0 * sin(clock * 2.1) * maxf(0.0, sin(clock * 0.7))); _w("tail2", 4.0, 0, 18.0 * sin(clock * 2.1 - 0.8) * maxf(0.0, sin(clock * 0.7)))
			for k in ["fuL", "fuR", "buL", "buR"]: _w(k, 6.0 * j * (1.0 if k.begins_with("f") else -1.0) if st else 0.0); var m: String = k[0]; _w(m + "l" + k[2]); _w(m + "h" + k[2])
			if gait == "idle": var u := smoothstep(0.75, 0.95, sin(clock * 0.37)); _w("buR", 10.0 * u); _w("blR", 22.0 * u); _w("bhR", -24.0 * u)
			to = Vector3(-3.0 * absf(j), 0, 0)
	_w("stL", -bob.x); _w("stR", -bob.x); bob = bob.lerp(to, 1.0 - exp(-dt * 12.0) if dt > 0.0 and gait != "gallop" else 1.0)
	for n in cur: _r(n, cur[n].x, cur[n].y, cur[n].z)
	_r("body", bob.x, 0, 0)
	# хамгийн доод туурайг газарт хүргэнэ
	var lo := 9.0
	for n in ["fhL", "fhR", "bhL", "bhR"]: var g := _xf(n); for z in [-0.06, 0.07]: lo = minf(lo, (g * Vector3(0, -0.108, z)).y)
	root.position.y = bob.y - lo + lift if lo < 5.0 else 0.0
	if land.is_valid():   # налуу: урд, хойд хөлийн газраар их бие налуулна
		var f := global_basis.z; f.y = 0.0; f = f.normalized(); var p := global_position; var a: float = land.call(p.x + f.x * 0.33, p.z + f.z * 0.33); var b: float = land.call(p.x - f.x * 0.35, p.z - f.z * 0.35); root.rotation.x = lerp_angle(root.rotation.x, -atan2(a - b, 0.68), 1.0 - exp(-dt * 8.0) if dt > 0.0 else 1.0); position.y = (a + b) / 2.0
func _leg(n: String, f: float, a: float, up: float) -> void:   # f 0..0.6 газарт хойшилно, 0.6..1 өргөж урагшилна
	var m := n[0]; var k := n[2]; var sw := f > 0.6; var q := (f - 0.6) / 0.4 if sw else f / 0.6; var x := lerpf(a, -a, smoothstep(0.0, 1.0, q)) if sw else lerpf(-a, a, q); var h := sin(q * PI) if sw else 0.0
	_x(n, x - h * (12.0 if m == "f" else 4.0)); _x(m + "l" + k, h * up * (1.0 if m == "f" else 0.8)); _x(m + "h" + k, h * 26.0 - (0.0 if sw else x * 0.55))
func _gal(n: String, f: float, w: float) -> void:
	var m := n[0]; var k := n[2]; var c := cos(f * TAU); var h := maxf(0.0, sin(f * TAU)); _x(n, -46.0 * c * (1.0 if w > 0.0 else 0.85) + 4.0 * w); _x(m + "l" + k, h * (80.0 if w > 0.0 else 58.0) + 8.0 * (1.0 - c)); _x(m + "h" + k, h * 34.0 + 10.0 * maxf(0.0, -c))
func _xf(n: String) -> Transform3D:   # root дотор
	var x: Transform3D = part[n].transform
	while UP.has(n): n = UP[n]; x = part[n].transform * x
	return x
func seat(c: Node3D) -> void: c.global_transform = global_transform * root.transform * part.body.transform * Transform3D(Basis.from_scale(c.scale), SADDLE); c.beat = sin(ph * TAU) if gait == "gallop" else 0.0
