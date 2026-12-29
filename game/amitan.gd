# Ойн амьтан: буга (env/buga.glb), туулай (env/tuulai.glb), tools/build_road.py. mode: rest зогсоно, walk/hop goal руу явна, flee зугтаж алга болно
extends "res://foe.gd"
const FOUR := {"neck": "body", "head": "neck", "tail": "body", "fuL": "body", "flL": "fuL", "fuR": "body", "flR": "fuR", "buL": "body", "blL": "buL", "buR": "body", "blR": "buR"}
const UPS := {"tuulai": {"head": "body", "earL": "head", "earR": "head", "leg": "body", "arm": "body"}, "temee": {"neck": "body", "head": "neck", "jaw": "head", "tail": "body"}, "temee2": {"neck": "body", "head": "neck", "jaw": "head", "tail": "body", "fuL": "body", "flL": "fuL", "fuR": "body", "flR": "fuR", "buL": "body", "blL": "buL", "buR": "body", "blR": "buR"}}
const PACE := {"temee2": 1.45, "buga": 0.95, "chono": 0.74, "yamaa": 0.66, "beltreg": 0.32}   # нэг алхааны урт
const LOW := {"buga": 0.34, "chono": 0.26, "yamaa": 0.25, "beltreg": 0.095}    # хэвтэхэд бие ийм доошилно
var lie := 0.0; var sleep := 0.0; var limp := 0.0; var gaze_ := Vector2.ZERO; var sniff := 0.0   # хэвтэх, доголох 0..1; толгойн зүг (градус)
const F := preload("res://field.gd")
var way := Vector3.ZERO; var seed_ := 0.0; var graze := 0.0; var shown := 1.0
static func make(k: String, size := 1.0) -> Node3D: var n: Node3D = load("res://amitan.gd").new(); n.setup(k, size); return n
func setup(k: String, size: float) -> void: kind = k; wide = {"buga": Vector2(0.20, 0.42), "chono": Vector2(0.17, 0.36), "yamaa": Vector2(0.17, 0.30), "beltreg": Vector2(0.09, 0.16), "temee": Vector2(0.62, 0.95), "temee2": Vector2(0.50, 0.85)}.get(k, Vector2(0.09, 0.12)) * size; seed_ = randf() * 9.0; clock = seed_; root.scale = Vector3.ONE * size; rig(k, UPS.get(k, FOUR), {"tuulai": 0.0030, "beltreg": 0.0034, "temee": 0.0065, "temee2": 0.0065}.get(k, 0.0045), 1.30)
func at(x: float, z: float) -> void: position = Vector3(x, F.base(x, z), z); goal = position
func off() -> float: return Vector2(goal.x - position.x, goal.z - position.z).length()
func live(d: float, speed: float) -> void:   # goal руу явна, хүрвэл амарна
	var w := goal - position; w.y = 0.0; var r := w.length(); var go := r > 0.06
	if go: rotation.y = lerp_angle(rotation.y, atan2(w.x, w.z), 1.0 - exp(-d * 7.0)); var s := minf(r, speed * d) * (1.0 if kind != "tuulai" else maxf(0.0, sin(ph * TAU)) * 2.0); position += w / r * s; position.y = F.base(position.x, position.z)
	vel = lerpf(vel, speed if go else 0.0, 1.0 - exp(-d * 8.0)); step(d)
func pose() -> void:
	ph = fposmod(ph + dt * (vel / (float(PACE.get(kind, 0.95)) * root.scale.x * (1.6 if vel > 2.0 else 1.0)) if kind != "tuulai" else (2.6 if vel > 0.2 else 0.0)), 1.0); var s := sin(clock * 1.5)
	if kind == "tuulai":
		var a := sin(ph * TAU) if vel > 0.2 else 0.0; var up := maxf(0.0, a); lift = up * 0.13; var tw := smoothstep(0.93, 1.0, sin(clock * 2.3)); root.position = Vector3(0, lift, 0); _r("body", -12.0 * up + 7.0 * maxf(0.0, -a) + s * 0.8); _r("head", 8.0 * up - s * 1.5 + 4.0 * sin(clock * 11.0) * tw, 14.0 * sin(clock * 0.8) * (1.0 - up)); _r("leg", 46.0 * up); _r("arm", -40.0 * up); _r("earL", -26.0 * up - 16.0 * tw, 0, 3.0); _r("earR", -26.0 * up, 0, -3.0 - 10.0 * smoothstep(0.9, 1.0, sin(clock * 1.7))); return
	if kind == "temee":   # хэвтээ: хивнэ, ойртсон хүн рүү харна
		var c := sin(clock * 3.1); _r("neck", 2.0 * s + gaze_.y * .3, gaze_.x * .5); _r("head", 3.0 * sin(clock * 0.7) + gaze_.y * .7, gaze_.x * .5); _r("jaw", 4.0 + 4.0 * c, 0, 0, Vector3(.012 * sin(clock * 3.1 + 1.2), 0, 0)); _r("tail", 0, 14.0 * sin(clock * 1.3)); return
	var w := clampf(vel, 0.0, 1.0) if kind == "buga" else clampf(vel * 2.6, 0.0, 1.0); var g := graze * (1.0 - w); var fast := smoothstep(1.4, 2.6, vel); _r("neck", 74.0 * g + 4.0 * s * (1.0 - g) + 10.0 * fast, 16.0 * sin(clock * 0.5) * (1.0 - g) * (1.0 - w)); _r("head", -18.0 * g + 3.0 * sin(clock * 6.0) * g + 4.0 - 6.0 * fast, 12.0 * sin(clock * 0.7) * (1.0 - g)); _r("tail", 0, 0, 24.0 * sin(clock * 9.0) * smoothstep(0.8, 1.0, sin(clock * 0.9)))
	for L in [["fuL", "flL", 0.0], ["buR", "blR", 0.25], ["fuR", "flR", 0.5], ["buL", "blL", 0.75]]: var p := fposmod(ph + lerpf(L[2], 0.0 if L[0][0] == "f" else 0.5, fast), 1.0) * TAU; var A := (22.0 + 16.0 * fast) * w; _r(L[0], -sin(p) * A); _r(L[1], maxf(0.0, cos(p)) * A * 1.7)
	root.position = Vector3(0, (0.012 * absf(sin(ph * TAU)) + 0.09 * fast * maxf(0.0, sin(ph * TAU))) * w, 0)
	if kind == "buga": return
	part.neck.rotation_degrees += Vector3(gaze_.y * .4, gaze_.x * .5, 0); part.head.rotation_degrees += Vector3(gaze_.y * .6 + 7.0 * sin(clock * 9.0) * sniff, gaze_.x * .5, 0)
	if limp > 0.0 and w > 0.0: part.fuL.rotation_degrees = Vector3(-34, 0, 0); part.flL.rotation_degrees = Vector3(62, 0, 0); root.rotation.z = -0.05 * limp * (1.0 + sin(ph * TAU)); root.position.y += 0.018 * absf(sin(ph * TAU)) * root.scale.x
	else: root.rotation.z = 0.0
	if lie > 0.0:
		root.position.y -= float(LOW[kind]) * lie * root.scale.x; for k in ["fuL", "fuR"]: part[k].rotation_degrees = part[k].rotation_degrees.lerp(Vector3(-82, 0, 0), lie)
		for k in ["flL", "flR"]: part[k].rotation_degrees = part[k].rotation_degrees.lerp(Vector3(4, 0, 0), lie)
		for k in ["buL", "buR"]: part[k].rotation_degrees = part[k].rotation_degrees.lerp(Vector3(-58, 0, 0), lie)
		for k in ["blL", "blR"]: part[k].rotation_degrees = part[k].rotation_degrees.lerp(Vector3(-26, 0, 0), lie)
		part.neck.rotation_degrees = part.neck.rotation_degrees.lerp(Vector3(34 + 2.0 * s, 16, 0), lie * sleep); part.head.rotation_degrees = part.head.rotation_degrees.lerp(Vector3(10, 10, 0), lie * sleep)
