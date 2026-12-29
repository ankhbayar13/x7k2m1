# Сахиулын чулуун хаалга, дөрвөн дэн (docs/ZOHIOL.txt 7): нутагт анх ороход хаалга харагдана ("land"), оньсого бүрийн дараа нэг дэн асна ("lamp"), дөрвүүлээ асаад дөхөхөд нээгдэнэ ("open"). D = demo.gd
extends "res://scene.gd"
const TALK := [["hush", "", {"j": "wow", "m": "wow"}, ""], ["m", "Би энд хэзээ ч ирж байгаагүй. Гэтэл үнэр нь танил байна.", {"m": "wow", "j": "calm"}, "self"]]
const OPEN := [["hush", "", {"j": "wow", "m": "wow"}, ""],
	["m", "Энэ хаалгыг нээдэг хүн сайн хүн байсан. Тэгвэл дотор нь яагаад ийм байгаа юм бэ?", {"m": "sad", "j": "calm"}, "open"],
	["j", "Сүүдэр байна. Тэгэхээр үүсгэсэн юм нь ойрхон байна.", {"j": "bold", "m": "scared"}, "chest"]]
const HANG := 1.36
var done := false; var seen := {}; var swing := 0.0; var now_ := -1; var told := 0.0
var wing: Array = []; var den: Array = []; var fire: Array = []; var halo: Array = []; var burn := [0.0, 0.0, 0.0, 0.0]; var kin: Array = []; var lock: Array = []

func _ready() -> void:
	var f: Node3D = D.field; var M := mesh_of("nutag"); var g := at(F.GATE); var p: Node3D = f._prop(M.gate, g, "gate", f); f.soft(p, .45); kin.append(p)
	for s in [-1, 1]: var w := thing("gate_l" if s < 0 else "gate_r", f, "nutag", .006); w.position = g + Vector3(s * HANG, 0, 0); wing.append(w); kin.append(w)
	for i in 4:
		var q := g + Vector3(-1.65 + i * 1.10, 2.72, .66); var o := thing("den", f, "nutag", .005); o.position = q; o.scale = Vector3.ONE * 1.15; den.append(o); kin.append(o); var l := thing("gal_n", f, "nutag"); l.position = q; fire.append(l); kin.append(l)
		var h := MeshInstance3D.new(); var z := QuadMesh.new(); z.size = Vector2(2.2, 2.2); h.mesh = z; h.position = q + Vector3(0, .25, .10); h.material_override = D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform float k = 0.; void vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); } void fragment(){ float r = length(UV - .5) * 2.; float a = max(0., 1. - r); ALBEDO = vec3(1., .56, .20) * a * a * k * (.9 + .1 * sin(TIME * 9.)); }"); f.add_child(h); halo.append(h); kin.append(h)
	for s in [-1, 1]: for z in [-.35, 0.0, .35]: f._block(F.GATE + Vector2(s * 1.80, z), .46, 99.0)
	for x in [-1.1, -.55, 0.0, .55, 1.1]: f._block(F.GATE + Vector2(x, 0), .34, 99.0); f.solid[-1].append("lock"); lock.append(f.solid[-1])
	_show()
func parts() -> Array: return [D.ovoo, D.shagai, D.jil, D.aya]
func lit() -> int: return parts().filter(func(p): return p.done).size()
func keep() -> Dictionary: return {"done": done, "seen": seen}
func restore(d: Dictionary) -> void:
	done = d.get("done", false); seen = d.get("seen", {}); swing = 1.0 if done else 0.0; for i in 4: burn[i] = 1.0 if parts()[i].done else 0.0
	_show()
func old(j: Dictionary) -> void: if j.get("parts", {}).get("quest", {}).get("won", {}).has("avarga") or D.hero.position.z < F.GATE.y + 1.0: restore({"done": true, "seen": {"land": true}}); D.ehlel.past.call_deferred()
func _show() -> void:
	for i in 2: wing[i].rotation.y = (1 if i == 0 else -1) * 1.92 * swing
	for s in lock: s[1] = -1.0 if done else .34
	for i in 4: fire[i].visible = burn[i] > .02; fire[i].scale = Vector3.ONE * maxf(.02, burn[i]) * (1.35 + .06 * sin(st * 11.0 + i * 2.0)); halo[i].material_override.set_shader_parameter("k", burn[i] * .62)
func goal_at() -> Vector3: return at(F.GATE + Vector2(0, 1.6))
func light(i: int) -> void: now_ = i; begin("lamp", [])

func step(d: float) -> void:
	st += d; told = maxf(0.0, told - d); var far := far_(F.GATE); var near: bool = far < 21.0; for o in kin: o.visible = near
	if near:
		for i in 4: burn[i] = 1.0 if parts()[i].done else 0.0
		_show()
	if not idle_() or D.hero.busy() or not pair() or done: return
	var z: float = D.hero.position.z
	if not seen.has("land") and D.tseej.done and z < F.LAND.end.y - 2.2 and z > F.GATE.y: seen.land = true; begin("land", TALK); return
	if far > 2.7 or z < F.GATE.y: return
	if lit() == 4 and D.ehlel.beaten("melhii"): begin("open", OPEN)
	elif told <= 0.0: told = 8.0; D.bag.say("", "Дөрвөн дэн асахад нээгдэнэ  %d/4" % lit() if lit() < 4 else "Дэргэд нь мангас байна")

func started(_l: Array) -> void: quiet = 4.6 if scene == "land" else 5.2
func away() -> bool: return scene == "lamp" or scene == "land" and line == 0   # баатрууд хол, хаалгыг л харуулна
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var g := at(F.GATE); for o in kin: o.visible = true
	for n in [H, B]: n.vel = move_toward(n.vel, 0.0, d * 8.0); n.turn = 0.0
	match scene:
		"land":
			if line == 0:
				var c := .42; if t < c: dark = t / c
				else: focus = g + Vector3(0, .5, 2.5); dark = maxf(0.0, 1.0 - (t - c) / .5) if t < quiet - c else (t - quiet + c) / c
				if t - d < c and t >= c: snap()
				if D.duu.up("land", t, .6): D.duu.play("mirror", .6, .7)
			else:
				if focus != Vector3.INF: focus = Vector3.INF; snap()
				dark = maxf(0.0, dark - d * 2.6); go(B, B.position, yaw_to(B.position, H.position) - 40.0, d, 1.0); go(H, H.position, yaw_to(H.position, B.position), d, 1.0); nod(B, Vector3(-9, 0, 0), d)
		"lamp":
			if st - d <= 0.0: focus = g + Vector3(0, .5, 2.5); snap(); dark = 1.0
			dark = maxf(0.0, 1.0 - st / .35) if st < 2.6 else minf(1.0, (st - 2.6) / .35); burn[now_] = 0.0 if st < .8 else 1.0 + .9 * exp(-(st - .8) * 5.0) * absf(cos((st - .8) * 9.0)) * smoothstep(0.0, .08, st - .8); if st >= .8 and st - d < .8: D.duu.play("flame", 1.0); for k in 14: D.fx.add("mogoi", fire[now_].position + Vector3(0, .25, .1), Vector3(randf_range(-1.2, 1.2), randf_range(-.2, 1.8), randf_range(0, .9)), 1.3)
			if st >= 2.95: finish(); return
		"open":
			var a := at(F.GATE + Vector2(-.55, 2.5)); var b := at(F.GATE + Vector2(.60, 2.7)); go(H, a, 180.0 if line == 0 or L_()[0] != "j" else yaw_to(a, b) + 30.0, d, 2.0); go(B, b, 180.0 if line == 0 or L_()[0] != "m" else yaw_to(b, a) - 30.0, d, 2.2); nod(H, Vector3(-6, 0, 0), d); nod(B, Vector3(-10, 0, 0), d)
			if line == 0:
				for i in 4: burn[i] = 1.0 + .35 * smoothstep(.2, 1.0, t) * (1.0 - smoothstep(2.6, 4.2, t))
				swing = pow(smoothstep(1.2, 4.0, t), .8); if D.duu.up("haalga", t, .4): D.duu.play("flame", .8, .8)
				if D.duu.up("haalga2", t, 1.2): D.duu.play("door", 1.0)
				if D.duu.up("haalga3", t, 3.6): D.duu.play("fog", .8, .8)
				if t > 1.2 and t < 4.2 and randf() < d * 26.0: D.fx.add("dust", g + Vector3(randf_range(-1.3, 1.3), randf_range(.05, 2.0), .3), Vector3(0, .1, 1.4), 1.8)
			else: swing = 1.0
	_show()
func view() -> Array:
	var g := at(F.GATE)
	if scene == "lamp": return [g + Vector3(-.4 + .28 * now_, 2.50, 0), 6.4 - .35 * st, -7.0 + 4.0 * now_, 3.0, 3.0]
	if scene == "land": return [g + Vector3(0, 1.95, 0), 12.2 - .60 * t, 10.0 - 2.4 * t, 4.0, 3.0] if line == 0 else [D.munkh.body.position + Vector3(-.12, .62, 0), 2.9, 24.0, 6.0, 9.0]
	if line == 0: return [g + Vector3(0, 1.85 - .7 * smoothstep(2.0, 4.6, t), 0), 10.2 - 3.0 * smoothstep(1.2, 5.0, t), 0.0, 7.0, 2.4]
	return [D.munkh.body.position + Vector3(-.05, .64, 0), 2.8, -28.0, 5.0] if L_()[0] == "m" else [D.hero.position + Vector3(.05, .80, 0), 2.9, 26.0, 5.0]
func closed(n: String) -> void:
	dark = 0.0; if n == "open": done = true; swing = 1.0; D.bag.say("", "Чулуун хаалга нээгдлээ")
	if n == "lamp": burn[now_] = 1.0; var c := lit(); D.bag.say("", ["", "Нэгдүгээр дэн аслаа", "Хоёрдугаар дэн аслаа", "Гуравдугаар дэн аслаа", "Дөрвөн дэн бүгд аслаа"][c]); D.save.now.call_deferred()
	_show(); leave()
