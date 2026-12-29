# Хадан даваа, голын хөндий: зам сонгох яриа, хуучин түүдэг, давааны оройн [Кино] зураг, нурсан гүүр, сал (docs/ZOHIOL.txt «Хадан даваа»). D = demo.gd
# Сал DOCK-ийн хоёр эрэг дундуур хаашаа ч зөөнө. Загвар env/yum.glb (tools/build_yum.py)
extends "res://scene.gd"
const TALK := [
	["m", "Хоёр зам байна. Хадаар авирвал ойрхон. Голын эргээр тойрвол хол, бас мангастай.", {"m": "doubt", "j": "calm"}, "point"],
	["j", "Аав чинь алиар нь явдаг байсан бэ?", {"j": "kind", "m": "calm"}, "open"],
	["m", "Хадаар. Ээж болохоор эргээр яв гэдэг.", {"m": "happy", "j": "smile"}, "self"]]
const HILL := [
	["hush", "", {"m": "wow", "j": "calm"}, ""],
	["m", "Манан… өчигдөр тэр мод хүртэл ирээгүй байсан.", {"m": "sad", "j": "calm"}, "point"],
	["j", "Тэгвэл хурдлах хэрэгтэй.", {"j": "bold", "m": "bold"}, ""]]
const WHERE := Vector2(3.7, -89.9)   # зам салах газар
const DECK := 0.10                   # салны дээд тал, усны түвшингээс
const RIDE := 3.6                    # гатлах хугацаа (сек)
var seen := {}; var part := {}; var raft: Node3D; var ruin: Node3D; var camp: Node3D
var dock := 0; var from := 0; var told := 0.0; var rock := 0.0

func _ready() -> void:
	var g: Node3D = load("res://env/yum.glb").instantiate()
	for m in g.find_children("*", "MeshInstance3D", true, false): part[String(m.name)] = m.mesh
	g.free(); var f: Node3D = D.field
	camp = f._prop(part.gal, at(F.CAMP), "step", f); f._block(F.CAMP, .36, F.WALL[0].top + .16, 1)
	ruin = f._prop(part.ruin, Vector3(F.RUIN.x, .02, F.RUIN.y), "step", f); raft = f._prop(part.sal, _berth(0), "step", f)
func keep() -> Dictionary: return {"seen": seen, "dock": dock}
func restore(d: Dictionary) -> void: seen = d.get("seen", {}); dock = int(d.get("dock", 0)); raft.position = _berth(dock)
func old(_j: Dictionary) -> void: if D.hero.position.z < F.DOCK[1].y: seen = {"fork": true, "hill": true}; dock = 1; raft.position = _berth(1)
func _berth(i: int) -> Vector3: var a: Vector2 = F.DOCK[0]; var b: Vector2 = F.DOCK[1]; var q := a.lerp(b, .17 if i == 0 else .83); return Vector3(q.x, -.20, q.y)
func bank() -> int: return 0 if D.hero.position.z > (F.DOCK[0].y + F.DOCK[1].y) / 2 else 1

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	told = maxf(0.0, told - d); var h: Vector3 = D.hero.position; _float(d, 0.0); camp.visible = h.z < -84.0 and h.z > -114.0; raft.visible = absf(h.z + 127.0) < 22.0; ruin.visible = raft.visible
	if not idle_() or D.hero.busy() or not pair(): return
	if not seen.has("fork") and far_(WHERE) < 1.7: seen.fork = true; begin("fork", TALK); return
	if not seen.has("hill") and h.y > 3.0 and far_(F.VISTA) < 1.5: seen.hill = true; begin("hill", HILL); D.field.reach = 1.0; return
	if raft.visible and dock != bank() and far_(F.DOCK[bank()]) > 6.0: dock = bank(); raft.position = _berth(dock)   # нөгөө эрэгт үлдсэн сал: холоос өөрөө ирнэ (мухардалгүй)
	elif raft.visible and dock != bank(): dock = bank(); raft.position = _berth(dock)
func _float(d: float, go_: float) -> void: rock += d; raft.position.y = -.20 + .018 * sin(rock * 1.9); raft.rotation = Vector3(.018 * sin(rock * 1.6), .05 * sin(rock * .5) + go_ * .10 * sin(rock * 1.3), .022 * sin(rock * 1.3))
func use() -> String: return "Сал" if D.puzzles_done("gol") and raft.visible and far_(F.DOCK[bank()]) < 1.5 and idle_() else ""
func pressed() -> void: from = bank(); dock = from; raft.position = _berth(from); begin("sal", []); D.duu.play("step_wood", .8)

# ---- үзэгдэл
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body
	match scene:
		"fork": go(H, at(WHERE + Vector2(-.35, 0)), 168.0, d, 1.2); go(B, at(WHERE + Vector2(.45, .15)), 196.0 if L_()[0] == "m" else -72.0, d, 1.4); nod(H, Vector3(4, 30, 0), d); nod(B, Vector3(-10, -20, 0), d)
		"hill":
			go(H, at(F.VISTA + Vector2(-.35, .1)), 180.0 if line > 0 else 12.0, d, 1.2); go(B, at(F.VISTA + Vector2(.40, .25)), 180.0 if line > 0 else -10.0, d, 1.4); nod(H, Vector3(-3, 0, 0), d); nod(B, Vector3(-6, 0, 0), d)
			D.field.reach = lerpf(D.field.reach, 6.5 if line == 0 else 3.6, 1.0 - exp(-d * 1.6)); D.field.gaze = -34.0 if line == 0 else -146.0; D.field.vast = 170.0
			if line == 0 and randf() < d * 9.0: D.fx.add("leaf", H.position + Vector3(randf_range(-2.4, 1.0), randf_range(.5, 1.9), randf_range(-1.0, 2.2)), Vector3(3.4, .5, .3), 1.3)
		"sal":
			var a := _berth(from); var b := _berth(1 - from); var f := smoothstep(0.0, 1.0, clampf((st - .9) / RIDE, 0.0, 1.0)); var p := a.lerp(b, f); raft.position = p; _float(d, 1.0); var y := raft.position.y + DECK; var way := 180.0 if from == 0 else 0.0
			var seat := [Vector2(-.18, -.25), Vector2(.22, .35)]; var hop := smoothstep(0.0, .8, st); var end := smoothstep(RIDE + 1.0, RIDE + 1.7, st); var off := at(F.DOCK[1 - from])
			for i in 2:
				var n: Node3D = [H, B][i]; if i == 1 and not pair(): continue
				var q := Vector3(p.x + seat[i].x, y, p.z + seat[i].y * (1 if from == 0 else -1)); if not n.has_meta("from"): n.set_meta("from", n.position)
				var w: Vector3 = (n.get_meta("from") as Vector3).lerp(q, hop); w.y += .22 * sin(hop * PI); var o := off + Vector3(-.2 if i == 0 else .4, 0, 0); if end > 0.0: w = w.lerp(o, end); w.y += .22 * sin(end * PI)
				n.land = func(_x: float, _z: float) -> float: return w.y
				n.vel = 0.0; n.position = w; n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(way), 1.0 - exp(-d * 6.0)); n.duck = lerpf(n.duck, .22 if end <= 0.0 else 0.0, 1.0 - exp(-d * 4.0))
			if int(st * 1.4) != int((st - d) * 1.4) and st > .8 and st < RIDE + 1.0: D.duu.play("step_water", .5, .8)
			if st > RIDE + 1.75: finish()
func view() -> Array:
	var H: Vector3 = D.hero.position
	match scene:
		"fork": return [at(WHERE) + Vector3(.0, .62, 0), 3.9, 22.0, 9.0] if line != 1 else [H + Vector3(.1, .72, 0), 2.9, 150.0, 5.0]
		"hill":
			if line == 0: var f := smoothstep(1.0, 5.6, st); return [H + Vector3(.2, .75 + 2.4 * f, 12.0 * f), 3.0 + 25.0 * f, 170.0 + st * 3.0, 8.0 + 9.0 * f, 2.0]
			if line == 1: return [at(F.VISTA) + Vector3(.1, -1.0, -15.0), 27.0 + .5 * minf(t, 6.0), -8.0 + 1.4 * minf(t, 6.0), 19.0, 1.8]
			return [H + Vector3(.12, .78, 0), 2.6, 132.0, 3.0]
	return [raft.position + Vector3(0, .55, 0), 6.4, -14.0 if from == 0 else 14.0, 26.0, 2.2]
func started(l: Array) -> void: quiet = 6.0 if l[0] == "hush" and scene == "hill" else 2.0; if scene == "hill" and line == 0: D.duu.play("leaf", .8, .6)
func closed(n: String) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.land = F.height; B.land = F.height
	match n:
		"sal":
			dock = 1 - from; raft.position = _berth(dock); for q in [H, B]: q.remove_meta("from"); q.duck = 0.0
			H.position = at(F.DOCK[dock] + Vector2(-.2, 0)); if pair(): B.position = at(F.DOCK[dock] + Vector2(.4, 0))
		"hill": D.field.reach = 1.0; D.field.gaze = INF; D.field.seen[0] = Vector3.INF; D.field.vast = 0.0; H.rotation_degrees.y = 180.0
	leave()
