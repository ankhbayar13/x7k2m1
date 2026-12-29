# Ойн амьтан: буга (env/buga.glb), туулай (env/tuulai.glb), tools/build_road.py. mode: rest зогсоно, walk/hop goal руу явна, flee зугтаж алга болно
extends "res://foe.gd"
const UPS := {"buga": {"neck": "body", "head": "neck", "tail": "body", "fuL": "body", "flL": "fuL", "fuR": "body", "flR": "fuR", "buL": "body", "blL": "buL", "buR": "body", "blR": "buR"}, "tuulai": {"head": "body", "earL": "head", "earR": "head", "leg": "body", "arm": "body"}}
const F := preload("res://field.gd")
var way := Vector3.ZERO; var seed_ := 0.0; var graze := 0.0; var shown := 1.0
static func make(k: String, size := 1.0) -> Node3D: var n: Node3D = load("res://amitan.gd").new(); n.setup(k, size); return n
func setup(k: String, size: float) -> void: kind = k; wide = (Vector2(0.20, 0.42) if k == "buga" else Vector2(0.09, 0.12)) * size; seed_ = randf() * 9.0; clock = seed_; root.scale = Vector3.ONE * size; rig(k, UPS[k], 0.0045 if k == "buga" else 0.0030, 1.30)
func at(x: float, z: float) -> void: position = Vector3(x, F.base(x, z), z); goal = position
func off() -> float: return Vector2(goal.x - position.x, goal.z - position.z).length()
func live(d: float, speed: float) -> void:   # goal руу явна, хүрвэл амарна
	var w := goal - position; w.y = 0.0; var r := w.length(); var go := r > 0.06
	if go: rotation.y = lerp_angle(rotation.y, atan2(w.x, w.z), 1.0 - exp(-d * 7.0)); var s := minf(r, speed * d) * (1.0 if kind == "buga" else maxf(0.0, sin(ph * TAU)) * 2.0); position += w / r * s; position.y = F.base(position.x, position.z)
	vel = lerpf(vel, speed if go else 0.0, 1.0 - exp(-d * 8.0)); step(d)
func pose() -> void:
	ph = fposmod(ph + dt * (vel / (1.5 if kind == "buga" and vel > 2.0 else 0.95) if kind == "buga" else (2.6 if vel > 0.2 else 0.0)), 1.0); var s := sin(clock * 1.5)
	if kind == "tuulai":
		var a := sin(ph * TAU) if vel > 0.2 else 0.0; var up := maxf(0.0, a); lift = up * 0.13; var tw := smoothstep(0.93, 1.0, sin(clock * 2.3)); root.position = Vector3(0, lift, 0); _r("body", -12.0 * up + 7.0 * maxf(0.0, -a) + s * 0.8); _r("head", 8.0 * up - s * 1.5 + 4.0 * sin(clock * 11.0) * tw, 14.0 * sin(clock * 0.8) * (1.0 - up)); _r("leg", 46.0 * up); _r("arm", -40.0 * up); _r("earL", -26.0 * up - 16.0 * tw, 0, 3.0); _r("earR", -26.0 * up, 0, -3.0 - 10.0 * smoothstep(0.9, 1.0, sin(clock * 1.7))); return
	var w := clampf(vel, 0.0, 1.0); var g := graze * (1.0 - w); var fast := smoothstep(1.4, 2.6, vel); _r("neck", 74.0 * g + 4.0 * s * (1.0 - g) + 10.0 * fast, 16.0 * sin(clock * 0.5) * (1.0 - g) * (1.0 - w)); _r("head", -18.0 * g + 3.0 * sin(clock * 6.0) * g + 4.0 - 6.0 * fast, 12.0 * sin(clock * 0.7) * (1.0 - g)); _r("tail", 0, 0, 24.0 * sin(clock * 9.0) * smoothstep(0.8, 1.0, sin(clock * 0.9)))
	for L in [["fuL", "flL", 0.0], ["buR", "blR", 0.25], ["fuR", "flR", 0.5], ["buL", "blL", 0.75]]: var p := fposmod(ph + lerpf(L[2], 0.0 if L[0][0] == "f" else 0.5, fast), 1.0) * TAU; var A := (22.0 + 16.0 * fast) * w; _r(L[0], -sin(p) * A); _r(L[1], maxf(0.0, cos(p)) * A * 1.7)
	root.position = Vector3(0, (0.012 * absf(sin(ph * TAU)) + 0.09 * fast * maxf(0.0, sin(ph * TAU))) * w, 0)
