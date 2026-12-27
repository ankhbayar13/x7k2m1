# 3D Мөнх: Жангартай ижил ястай тул бүх хөдөлгөөнийг нь өвлөнө. munkh.glb-г tools/build_munkh.py үүсгэнэ. armed: чавхаа гартаа барих (үгүй бол бүсэнд нь).
extends "res://d3/jangar3d.gd"
const SIZE := 0.74            # Жангартай харьцуулсан өндөр
func _init() -> void: super(); scale = Vector3.ONE * SIZE; zoom = SIZE
func _file() -> String: return "res://d3/munkh.glb"
func _who() -> String: return "munkh"
func _whole() -> Array: return ["body"]
func _arm(v: bool) -> void:
	super(v); if not part.is_empty(): hand[0] = 2; hand[1] = 1 if v else 2; hands()   # гар нь дэлгэмэл
func _wear(_v: String) -> void: pass
func _idle() -> void:   # сэлмийн бэлтгэлгүй: чавхтай ч энгийн зогсоно
	var a := sin(t * 2.7); var b := sin(t * 2.7 - 0.9)
	q("pelvis", 0, b * 1.0); q("chest", a * 1.1); q("head", -a * 0.7, b * 1.8); q("uarmL", 4, 0, 7.0 + a * 1.4); q("uarmR", 4, 0, -7.0 - a * 1.4); q("farmL", -16); q("farmR", -16)
	q("tail1", b * 2.0, 0, a * 2.0); q("tail2", b * 3.0, 0, a * 3.0); q("tail3", b * 4.0, 0, a * 4.0); q("sash2", 0, 0, b * 2.0)
