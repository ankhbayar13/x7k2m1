# 3D Алтанцээж: Жангартай ижил ястай (tools/build_tseej.py -> tseej.glb). seat: завилж суусан (аягатай, таяг нь дэргэдээ шаастай), үгүй бол зогсоно. armed: таягаа гартаа барьсан.
extends "res://d3/jangar3d.gd"
const SIZE := 1.06            # Жангартай харьцуулсан өндөр
const SEAT := 0.335           # суусан торны газар (build_tseej.py SEAT)
# суусан гар: аягаа хоёр гараараа барина
const SIT := {"uarmL": Vector3(-8.6, -66.4, 23.8), "farmL": Vector3(-41, 0, 0), "handL": Vector3(-10, 50, 0), "uarmR": Vector3(-8.6, 66.4, -23.8), "farmR": Vector3(-41, 0, 0), "handR": Vector3(-10, -50, 0)}
const HOLD := {"uarmR": Vector3(-8, 0, -14), "farmR": Vector3(-86, 0, 0)}   # зогсохдоо таягаа тулна
const POSE := {   # дохио (gesture): зогсож заах, таягаа өргөх; сууж байхад баруун гараараа
	"point": {"uarmR": Vector3(-8, 0, -14), "farmR": Vector3(-86, 0, 0), "uarmL": Vector3(-88, 34, 0), "farmL": Vector3(-4, 0, 0), "chest": Vector3(0, -8, 0)},
	"raise": {"uarmR": Vector3(-148, 0, -26), "farmR": Vector3(-26, 0, 0), "handR": Vector3(66, 0, 0), "uarmL": Vector3(-6, 0, 66), "farmL": Vector3(-16, 0, 0), "handL": Vector3(0, 0, 14), "chest": Vector3(-8, 0, 0)}}
var seat := false: set = _sit
func _init() -> void: super(); scale = Vector3.ONE * SIZE; zoom = SIZE; seat = false
func _file() -> String: return "res://d3/tseej.glb"
func _who() -> String: return "tseej"
func _whole() -> Array: return ["body", "stand", "sit"]
func _wear(_v: String) -> void: pass
func _arm(v: bool) -> void: armed = v; _parts()
func _sit(v: bool) -> void: seat = v; _parts()
func _parts() -> void:
	if part.is_empty() or not part.has("body_l"): return
	for k in ["", "_l"]: part["sit" + k].visible = seat; part["stand" + k].visible = not seat
	part.sword.visible = armed and not seat; part.hilt.visible = seat; part.bowl.visible = seat; hand = [2, 1 if armed and not seat else 2]; hands()
func _idle() -> void:
	var a := sin(t * 1.7); var b := sin(t * 1.7 - 0.9)
	q("pelvis", 0, b * 0.6); q("chest", a * 0.9); q("head", -a * 0.6, b * 1.2); q("uarmL", 2, 0, 9.0 + a); q("uarmR", 2, 0, -9.0 - a); q("farmL", -14); q("farmR", -14)
	if seat: for k in SIT: P[k] = SIT[k] + Vector3(a * 0.8, 0, 0)
	elif armed: for k in HOLD: P[k] = HOLD[k]
func _ground() -> void:
	if not seat: super(); return
	sk.set_bone_pose_position(rest.pelvis, sk.get_bone_rest(rest.pelvis).origin - Vector3(0, SEAT, 0))
func _slope() -> void: if not seat: super()
