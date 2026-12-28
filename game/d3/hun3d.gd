# Баригдсан хүмүүс (түр загвар): hun0 эмэгтэй, hun1 өвгөн, hun2 охин. tools/build_hongor.py person(). ride: морин дээр Хонгорын ард
extends "res://d3/hongor3d.gd"
const SIZES := [0.96, 0.98, 0.68]
static var next_ := 0            # _init-ээс өмнө аль хүн болохыг өгнө
var who_ := 0
static func make(i: int) -> Node3D: next_ = i; return load("res://d3/hun3d.gd").new()
func _init() -> void: who_ = next_; super(); zoom = SIZES[who_]; scale = Vector3.ONE * zoom; t = who_ * 1.7
func _file() -> String: return "res://d3/hun%d.glb" % who_
func _who() -> String: return ["hun0", "hun1", "hun2"][who_]
func _arm(_v: bool) -> void: armed = false; if not part.is_empty(): hand = [2, 2]; hands(); part.sword.visible = false; part.hilt.visible = false
func _idle() -> void:
	var a := sin(t * 1.9); var b := sin(t * 1.9 - 0.9); q("pelvis", 0, b * 0.8); q("chest", a * 1.0 + (7.0 if who_ == 1 else 0.0)); q("head", -a * 0.7 - (6.0 if who_ == 1 else 0.0), b * 1.5); q("uarmL", -6, 0, 6.0 + a); q("uarmR", -6, 0, -6.0 - a); q("farmL", -20); q("farmR", -20)
	if ride: q("uarmL", -52, 0, 14); q("uarmR", -52, 0, -14); q("farmL", -30); q("farmR", -30)   # урд хүнээ тэвэрнэ
