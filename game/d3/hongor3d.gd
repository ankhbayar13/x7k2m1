# 3D Хонгор: Жангартай ижил ястай (tools/build_hongor.py -> hongor.glb). ride: морин дээр суусан (horse.gd-ийн seat()-д байрлуулна), rush: давхихад урагш бөхийх 0..1
extends "res://d3/jangar3d.gd"
const SIZE := 1.03
# морь унасан хөл: эмээлийг тэвэрнэ
const SEAT := {"thighL": Vector3(-64, 0, 40), "shinL": Vector3(74, 0, -14), "footL": Vector3(-14, 0, -8), "thighR": Vector3(-64, 0, -40), "shinR": Vector3(74, 0, 14), "footR": Vector3(-14, 0, 8), "skF": Vector3(-58, 0, 0), "skB": Vector3(26, 0, 0), "skL": Vector3(-20, 0, 54), "skR": Vector3(-20, 0, -54)}
const POSE := {   # дохио: ичиж үсээ маажих (алга нь чихнийхээ дэргэд харагдана: гарыг ар тийш хийвэл хоосон ханцуй л харагддаг), улаан нүүрээ буруулах; заах; морио илэх; гуйх; ялаад нударгаа өргөх
	"shy": {"uarmR": Vector3(-64, 0, -58), "farmR": Vector3(-116, 0, 0), "handR": Vector3(-10, 0, 0), "chest": Vector3(3, 4, 0)},
	"point": {"uarmL": Vector3(-84, 40, 0), "farmL": Vector3(-8, 0, 0), "chest": Vector3(0, 6, 0)},
	"pet": {"uarmR": Vector3(-84, -26, 0), "farmR": Vector3(-30, 0, 0), "chest": Vector3(-2, -8, 0)},
	"ask": {"uarmL": Vector3(-30, 0, 16), "farmL": Vector3(-62, 0, 0), "uarmR": Vector3(-34, 0, -16), "farmR": Vector3(-62, 0, 0), "chest": Vector3(6, 0, 0)},
	"self": {"uarmL": Vector3(-20, -50, 10), "farmL": Vector3(-96, 0, 0)},
	"cheer": {"uarmL": Vector3(-168, 0, 14), "farmL": Vector3(-24, 0, 0), "chest": Vector3(-8, 0, 0)}}
const REIN := {"uarmL": Vector3(-34, 0, 6), "farmL": Vector3(-58, 0, 0)}
var ride := false
var rush := 0.0
var beat := 0.0          # морины үе: савлах
func _init() -> void: super(); scale = Vector3.ONE * SIZE; zoom = SIZE
func _file() -> String: return "res://d3/hongor.glb"
func _who() -> String: return "hongor"
func _whole() -> Array: return ["body"]
func _wear(_v: String) -> void: pass
func _arm(v: bool) -> void:
	super(v); if not part.is_empty(): hand[0] = 2 if not v else 0; hand[1] = 1 if v else 2; hands()
func _idle() -> void:
	super()
	if not ride: return
	var a := sin(t * 2.0); for k in REIN: P[k] = REIN[k]
	q("pelvis", 6.0 * rush); q("belly", 8.0 * rush); q("chest", 10.0 * rush + a * 0.8 + beat * 3.0 * rush, 0); q("head", -20.0 * rush, 0); P.farmL += Vector3(beat * 8.0 * rush, 0, 0)
	q("uarmR", -20.0 if not armed else -30.0 - 30.0 * rush, 0, -8.0 if not armed else -26.0); q("farmR", -40.0 if not armed else -46.0); q("handR", 0.0 if not armed else -20.0)
func pose(d := 0.0) -> void:
	if ride: vel = 0.0; turn = 0.0
	super(d)
func _springs(d: float) -> void:
	super(d)
	if ride: for k in SEAT: P[k] = SEAT[k]; spr.erase(k)
func _ground() -> void:
	if not ride: super(); return
	for k in SEAT: sk.set_bone_pose_rotation(rest[k], Quaternion.from_euler(SEAT[k] * (PI / 180.0)))
	sk.set_bone_pose_position(rest.pelvis, sk.get_bone_rest(rest.pelvis).origin * Vector3(1, 0, 1))   # аарцаг нь эмээл дээр: position = суудлын цэг
func _slope() -> void: if not ride: super()
