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
var ride := false:
	set(v): ride = v; if not part.is_empty(): _left()
var rush := 0.0
var beat := 0.0          # морины үе: савлах
var shine := 0.0:        # дотор нь сэрэх гээд унтарсан хүч: алтан туяа 0..1
	set(v): shine = v; if mat: mat.set_shader_parameter("glow_", v)
func _init() -> void: super(); scale = Vector3.ONE * SIZE; zoom = SIZE
func _file() -> String: return "res://d3/hongor.glb"
func _who() -> String: return "hongor"
func _whole() -> Array: return ["body"]
func _wear(_v: String) -> void: pass
# хоёр сэлэм: зогсоход нуруун дээр зөрсөн, тулаанд хоёр гарт. Зүүн гар нь атгасан нударга (handL0), сэлэм нь swordL
func _arm(v: bool) -> void:
	super(v); if part.is_empty(): return
	hand[0] = 2 if not v else 0; hand[1] = 1 if v else 2; hands(); _left()
func _left() -> void: if part.has("swordL"): var l := armed and not ride; part.swordL.visible = l; part.hiltL.visible = not l   # морин дээр зүүн гар нь жолоотой
static var own := {}
func _acts() -> Dictionary:   # Жангарын цохилтоос: hit1 баруун гараар, hit2 толин тусгалаар зүүн гараар, hit3 хоёуланг дээрээс, spin хоёр сэлэм дэлгэж тойрно
	if own.is_empty():
		own = ACT.duplicate(true); own.hit2 = ACT.hit1.map(func(k): return [k[0], _flip(k[1])])
		for k in own.hit1: if not k[1].is_empty(): k[1].uarmL = Vector3(-58, -22, 22); k[1].farmL = Vector3(-84, 0, 0); k[1].handL = Vector3(20, 0, 0)
		for k in own.hit2: if not k[1].is_empty(): k[1].uarmR = Vector3(-58, 22, -22); k[1].farmR = Vector3(-84, 0, 0); k[1].handR = Vector3(20, 0, 0)
		for n in ["hit3", "spin"]: for k in own[n]: for b in ["uarm", "farm", "hand"]: if k[1].has(b + "R"): k[1][b + "L"] = (k[1][b + "R"] as Vector3) * Vector3(1, -1, -1)
		var over := {"chest": Vector3(-6, 0, 0), "head": Vector3(8, 0, 0), "uarmR": Vector3(-168, 12, -26), "farmR": Vector3(-116, 0, 0), "handR": Vector3(-30, 0, 0), "uarmL": Vector3(-168, -12, 26), "farmL": Vector3(-116, 0, 0), "handL": Vector3(-30, 0, 0)}
		own.sheath = [[0.0, {}], [0.45, over], [0.78, over], [1.0, {}]]; own.draw = [[0.0, {}], [0.20, over], [0.55, {"pelvis": Vector3(8, 0, 0), "chest": Vector3(10, 0, 0), "head": Vector3(-10, 0, 0), "uarmR": Vector3(-40, 0, -52), "farmR": Vector3(-20, 0, 0), "handR": Vector3(40, 0, 0), "uarmL": Vector3(-40, 0, 52), "farmL": Vector3(-20, 0, 0), "handL": Vector3(40, 0, 0), "thighL": Vector3(-40, 0, 8), "shinL": Vector3(50, 0, 0), "footL": Vector3(-10, 0, 0), "thighR": Vector3(10, 0, -8), "shinR": Vector3(24, 0, 0), "footR": Vector3(-30, 0, 0)}], [1.0, {}]]
		var brace := {"pelvis": Vector3(16, 0, 0), "belly": Vector3(8, 0, 0), "chest": Vector3(8, 0, 0), "head": Vector3(-24, 0, 0), "uarmR": Vector3(-70, 8, -6), "farmR": Vector3(-50, 0, 0), "handR": Vector3(10, 45, 0), "uarmL": Vector3(-70, -8, 6), "farmL": Vector3(-50, 0, 0), "handL": Vector3(10, -45, 0), "thighL": Vector3(-66, 0, 10), "shinL": Vector3(68, 0, 0), "footL": Vector3(-14, 0, 0), "thighR": Vector3(26, 0, -10), "shinR": Vector3(24, 0, 0), "footR": Vector3(-40, 0, 0)}
		own.cross = [[0.0, {}], [0.70, brace], [1.0, brace]]
		var knee := {"pelvis": Vector3(10, 0, 0), "belly": Vector3(12, 0, 0), "chest": Vector3(12, 0, 0), "head": Vector3(4, 0, 0), "uarmR": Vector3(-52, 10, -20), "farmR": Vector3(-30, 0, 0), "handR": Vector3(128, 0, 0), "uarmL": Vector3(-52, -10, 20), "farmL": Vector3(-30, 0, 0), "handL": Vector3(128, 0, 0), "thighL": Vector3(-92, 0, 12), "shinL": Vector3(90, 0, 0), "footL": Vector3(-4, 0, 0), "thighR": Vector3(-6, 0, -8), "shinR": Vector3(98, 0, 0), "footR": Vector3(34, 0, 0)}
		own.kneel = [[0.0, {}], [0.80, knee], [1.0, knee]]   # хоёр сэлэм дээрээ тулж өвдөглөнө
	return own
static func _flip(d: Dictionary) -> Dictionary:   # зүүн, баруун талыг солино
	var o := {}
	for b in d:
		var n: String = b
		if n.ends_with("L"): n = n.trim_suffix("L") + "R"
		elif n.ends_with("R"): n = n.trim_suffix("R") + "L"
		o[n] = d[b] if n == "a" or n == "o" else (d[b] as Vector3) * Vector3(1, -1, -1)
	return o
func _guard() -> void:   # зэвсэгтэй зогсоход, гүйхэд зүүн гар нь баруунтайгаа адил
	if not armed or ride: return
	P.uarmL = (P.uarmR as Vector3) * Vector3(1, -1, -1); P.farmL = P.farmR; P.handL = P.get("handR", Vector3.ZERO)
func _run() -> void: super(); _guard()
func _walk() -> void: super(); _guard()
func _idle() -> void:
	super(); _guard()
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
