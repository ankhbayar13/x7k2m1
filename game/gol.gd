# Оньсого 3 «Гол гатлах» (docs/ZOHIOL.txt): шархтай бэлтрэг, ямаа, өвсийг салаар нэг нэгээр нь гаргана. Дараа нь «Сонголт 1»: борцоо өгөх үү. D = demo.gd
# Сал нь davaa.gd-ийнх (raft, _berth), байр field.gd DOCK. Амьтад amitan.gd (tools/build_mal.py). gave: -1 сонгоогүй, 1 өгсөн (сүүлийн тулаанд эх чоно ирнэ), 0 үлдээсэн
extends "res://scene.gd"
const Amitan := preload("res://amitan.gd")
const TALK := [
	["hush", "", {"j": "wow", "m": "wow"}, ""],
	["j", "Чонын бэлтрэг үү?", {"j": "wow", "m": "doubt"}, "point"],
	["m", "Манан бүгдийг айлгаж байна. Чоныг ч бас. Үлдээж болохгүй.", {"m": "sad", "j": "kind"}, "self"],
	["j", "Ямаа чинь юу гэх бол?", {"j": "smile", "m": "calm"}, "open"],
	["m", "Ямаа ч дуртай биш байна.", {"m": "smile", "j": "smile"}, ""]]
const ASK := ["m", "Өлссөн байна. Гэхдээ энэ чинь бидний сүүлчийн хэрчим шүү.", {"m": "sad", "j": "calm"}, "self", ["Борцоо өгөх", "Үлдээх"]]
const HOME := [
	["m", "Цаашаа мангас олон. Чи буцаад гэрээ сахиж бай.", {"m": "kind", "j": "smile"}, "self"],
	["m", "Наймаачин ах салаар гаргаад өгнө. Удахгүй ирнэ ээ.", {"m": "smile", "j": "smile"}, "point"],
	["hush", "", {"m": "sad", "j": "kind"}, ""]]
const WHO := ["yamaa", "beltreg", "ovs"]
const NAME := {"yamaa": "Ямаа", "beltreg": "Бэлтрэг", "ovs": "Өвс"}
const BANK := [{"yamaa": Vector2(.15, -123.45), "ovs": Vector2(-1.15, -123.3), "beltreg": Vector2(3.15, -123.3)}, {"yamaa": Vector2(.15, -131.1), "ovs": Vector2(-1.15, -131.2), "beltreg": Vector2(3.15, -131.1)}]
const SEAT := [Vector2(-.34, .42), Vector2(.36, .52), Vector2(.02, -.34)]   # сал дээр: Жангар, Мөнх, ачаа (урагш -z)
const DECK := 0.10
const FAST := 2.3
var done := false; var gave := -1; var across := false; var met := false; var fails := 0
var who := {}; var mum: Node3D; var lump: MeshInstance3D; var where := {}; var hop := {}; var side := 0; var phase := "wait"; var ft := 0.0; var bad := ""; var on_ := false

func _ready() -> void:
	var f: Node3D = D.field; for k in ["yamaa", "beltreg"]: who[k] = Amitan.make(k); f.add_child(who[k])
	who.ovs = thing("ovs", f); mum = Amitan.make("chono"); f.add_child(mum); mum.visible = false
	lump = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(.26, .26); lump.mesh = q; lump.material_override = D.naimaa.lump.material_override; f.add_child(lump); lump.visible = false; _reset()
func _reset() -> void:
	side = 0; phase = "wait"; ft = 0.0; hop = {}; bad = ""; for k in WHO: where[k] = 0; who[k].position = at(BANK[0][k]); who[k].scale = Vector3.ONE
	who.yamaa.goal = who.yamaa.position; who.beltreg.goal = who.beltreg.position; who.yamaa.rotation_degrees.y = 40.0; who.beltreg.rotation_degrees.y = -50.0; who.beltreg.lie = 1.0; who.beltreg.sleep = .6; who.yamaa.graze = 0.0
func keep() -> Dictionary: return {"done": done, "gave": gave, "across": across, "met": met}
func restore(d: Dictionary) -> void: done = d.get("done", false); gave = int(d.get("gave", -1)); across = d.get("across", false); met = d.get("met", false); _reset(); _settle()
func old(j: Dictionary) -> void: if j.get("parts", {}).get("quest", {}).get("won", {}).has("boss") or D.hero.position.z < F.DOCK[1].y: done = true; gave = 0; across = true; met = true; _settle()   # борц нь цүнхэнд үлдсэн
func _settle() -> void:   # гаталсны дараах байр
	if done or across:
		for k in WHO:
			where[k] = 1; who[k].position = at(BANK[1][k]); if k != "ovs": who[k].goal = who[k].position
	who.beltreg.visible = not done
func goal_at() -> Vector3: return at(F.DOCK[0] + Vector2(0, .4)) if not across else at(Vector2(1.5, -131.8))
func rf() -> Node3D: return D.davaa.raft
func ready_() -> bool: return D.naimaa.met and pair() and not done

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	var near: bool = absf(D.hero.position.z + 127.0) < 21.0; for k in WHO: who[k].visible = near and (D.naimaa.met or done) and not done
	if not near: return
	if not done: who.yamaa.graze = lerpf(who.yamaa.graze, .0, 1.0 - exp(-d)); who.yamaa.live(d, .9); who.beltreg.live(d, .4)
	if not idle_() or D.hero.busy() or not ready_(): return
	if across: begin("after", _after()); return
	if not met and D.naimaa.gone and far_(F.DOCK[0]) < 2.6: begin("meet", TALK)
func use() -> String: return "Гатлах" if ready_() and met and not across and idle_() and far_(F.DOCK[0]) < 1.9 else ""
func pressed() -> void: play_()
func play_() -> void: _reset(); begin("puzzle", []); on_ = false; phase = "wait"; st = 0.0; say("Салд нэг л юм багтана. Чоно, ямаа хоёр хамт үлдвэл болохгүй. Ямаа, өвс ч бас."); cur = 0
func _after() -> Array: return [["hush", "", {"j": "smile", "m": "happy"}, ""], ["hush", "", {"j": "wow", "m": "wow"}, ""], ASK if D.bag.have.get("borts", 0) < 2 else ["m", "Өлссөн байна. Борцноосоо өгөх үү?", {"m": "sad", "j": "calm"}, "self", ASK[4]]]

# ---- оньсого
func load_() -> String:
	for k in WHO: if where[k] == 2: return k
	return ""
func _spot(k: String) -> Vector3: return at(BANK[where[k]][k]) if where[k] < 2 else rf().position + Vector3(SEAT[2].x, DECK, SEAT[2].y)
func move_(k: String) -> void:   # эргээс сал руу, эсвэл буцааж
	if phase != "wait" or k == "": return
	if where[k] == 2: where[k] = side
	elif where[k] == side:
		var l := load_(); if l != "": where[l] = side; hop[l] = [who[l].global_position, 0.0]
		where[k] = 2
	else: D.duu.play("wrong", .4); return
	hop[k] = [who[k].global_position, 0.0]; D.duu.play("pup" if k == "beltreg" else "hop", .7)
func cross() -> void:
	if phase != "wait" or not hop.is_empty(): return
	phase = "go"; ft = 0.0; D.duu.play("creak", .6); bad = ""; var b := func(a: String, c: String) -> bool: return where[a] == side and where[c] == side
	if b.call("yamaa", "beltreg"): bad = "beltreg"
	elif b.call("yamaa", "ovs"): bad = "ovs"
func _arrive() -> void:
	side = 1 - side; phase = "wait"; var l := load_(); if l != "": where[l] = side; hop[l] = [who[l].global_position, 0.0]; D.duu.play("hop", .7)
	cur = 0; if WHO.all(func(k): return where[k] == 1): phase = "won"; ft = 0.0; doc = ""; D.duu.play("done", .9)
	elif doc_t > 3.0: doc = ""
func marks() -> Array:   # дарж болох зүйлс: [нэр, 3D цэг]
	var out := []; for k in WHO: if where[k] == side or where[k] == 2: out.append([k, who[k].global_position + Vector3(0, {"yamaa": .95, "beltreg": .46, "ovs": .52}[k], 0)])
	return out
func go_box() -> Rect2: var k: float = D.u(); var w := (150 if D.size.x > D.size.y * 1.7 else 104) * k; return Rect2(D.size.x - w - 46 * k * (w / (150 * k)), 104 * k, w, 50 * k)
func tag_box(p: Vector2, s: String) -> Rect2: var k: float = D.u(); var w: float = D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(15 * k)).x + 26 * k; return Rect2(p.x - w / 2, p.y - 36 * k, w, 30 * k)
func input(ev: InputEvent) -> void:
	if scene != "puzzle": super(ev); return
	if ev is InputEventScreenTouch and ev.pressed:
		var p: Vector2 = D.to_l(ev.position); if D.munkh.skip_box().grow(8 * D.u()).has_point(p): _quit(); return
		if phase != "wait": return
		if go_box().grow(8 * D.u()).has_point(p): cross(); return
		var M := marks(); for m in M: if tag_box(D.at(m[1]), NAME[m[0]]).grow(5 * D.u()).has_point(p): move_(m[0]); return
		var i := close_to(p, M.map(func(m): return who[m[0]].global_position + Vector3(0, .2, 0)), 46.0); if i >= 0: move_(M[i][0]); return
		if close_to(p, [rf().position], 70.0) == 0: cross()
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode == KEY_ESCAPE: _quit(); return
		var k := key_of(ev); var M := marks(); var n := M.size() + 1
		if k in ["left", "up"]: cur = posmod(cur - 1, n); D.duu.play("tick", .5)
		elif k in ["right", "down"]: cur = posmod(cur + 1, n); D.duu.play("tick", .5)
		elif k == "ok" and phase == "wait":
			if cur >= M.size(): cross()
			else: move_(M[cur][0]); cur = marks().size() if load_() != "" else 0
func _quit() -> void: doc = ""; phase = "out"; finish()
func draw(ui: Control) -> void:
	super(ui); if scene != "puzzle" or phase != "wait" or not on_: return
	var M := marks(); for i in M.size(): if not hop.has(M[i][0]): pill(ui, tag_box(D.at(M[i][1]), NAME[M[i][0]]), NAME[M[i][0]] if where[M[i][0]] != 2 else NAME[M[i][0]], D.pad.keys and cur == i, 15)
	pill(ui, go_box(), "Гатал", D.pad.keys and cur >= M.size(), 19)

# ---- үзэгдэл
func _ride(n: Node3D, q: Vector3, y: float, d: float) -> void:   # сал дээрх дүр
	n.land = func(_x: float, _z: float) -> float: return q.y
	n.vel = 0.0; n.turn = 0.0; n.position = q; n.rotation.y = lerp_angle(n.rotation.y, deg_to_rad(y), 1.0 - exp(-d * 6.0))
func stage(d: float) -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; doc_t += d; var Y: Node3D = who.yamaa; var C: Node3D = who.beltreg
	match scene:
		"meet":
			var a := at(Vector2(2.35, -122.5)); var b := at(Vector2(1.45, -122.1)); go(H, a, yaw_to(a, C.position) if line < 3 else yaw_to(a, b), d, 2.0); go(B, b, yaw_to(b, C.position) if line < 3 else yaw_to(b, Y.position), d, 2.2); nod(H, Vector3(12 if line < 2 else 0, 0, 0), d); nod(B, Vector3(8 if line < 3 else -4, 0, 0), d)
			C.gaze_ = C.gaze_.lerp(Vector2(20, -14), 1.0 - exp(-d * 2.0)); C.sleep = lerpf(C.sleep, 0.0, 1.0 - exp(-d * 2.0)); C.live(d, 0.0)
			if line == 0 and t < .1: Y.at(-2.6, -120.6); Y.goal = at(BANK[0].yamaa)
			Y.live(d, 1.1); if Y.off() < .1: Y.gaze_ = Y.gaze_.lerp(Vector2(30, -6), 1.0 - exp(-d * 2.0))
		"puzzle": _play(d, H, B)
		"after": _after_(d, H, B, Y, C)
		"give", "keep": _choice(d, H, B, Y, C)
		"home": _home(d, H, B, Y)
func _play(d: float, H: Node3D, B: Node3D) -> void:
	var R: Node3D = rf(); ft += d; var a: Vector3 = D.davaa._berth(side); var b: Vector3 = D.davaa._berth(1 - side)
	if not on_:   # хоёул сал дээр гарна
		var e := smoothstep(0.0, .7, st)
		for i in 2:
			var n: Node3D = [H, B][i]; if not n.has_meta("from"): n.set_meta("from", n.position)
			var q: Vector3 = R.position + Vector3(SEAT[i].x, DECK, SEAT[i].y); var w: Vector3 = (n.get_meta("from") as Vector3).lerp(q, e); w.y += .24 * sin(e * PI); _ride(n, w, 180.0, d)
		if st >= .72: on_ = true; for n in [H, B]: n.remove_meta("from")
	if phase == "go":
		var e := smoothstep(0.0, 1.0, clampf(ft / FAST, 0.0, 1.0)); R.position = a.lerp(b, e); if int(ft * 1.5) != int((ft - d) * 1.5): D.duu.play("step_water", .5, .8)
		if bad != "" and ft > FAST * .42: phase = "bad"; ft = 0.0; fails += 1; D.duu.play("wrong", .8); say("Ямаа чоноос айгаад зугтчихлаа!" if bad == "beltreg" else "Ямаа өвсийг идчихлээ!")
		elif ft >= FAST: _arrive()
	elif phase == "bad":
		if bad == "beltreg": who.yamaa.goal = at(BANK[side].yamaa + Vector2(-4.2, 1.2 if side == 0 else -1.0)); who.beltreg.lie = lerpf(who.beltreg.lie, 0.0, 1.0 - exp(-d * 5.0)); who.beltreg.goal = at(BANK[side].yamaa + Vector2(.7, 0))
		else:
			who.yamaa.goal = at(BANK[side].ovs + Vector2(-.42, .05)); who.yamaa.graze = 1.0 if who.yamaa.off() < .1 else 0.0; if who.yamaa.off() < .1: who.ovs.scale = Vector3.ONE * maxf(.05, who.ovs.scale.x - d * .7)
		if ft > 2.5: dark = minf(1.0, (ft - 2.5) / .4)
		if ft > 3.0: _reset(); R.position = D.davaa._berth(0); phase = "wait"; ft = -.5; st = 9.0; cur = 0; say("Эхнээс нь оролдъё. Салд нэг л юм багтана." if fails < 2 else ("Ямаа л аль алиныг нь тавгүй болгоод байна. Түүнийг түрүүлээд гаргая." if fails < 4 else "Чоныг гаргаад, буцахдаа ямаагаа аваад ирж болно шүү дээ."))
	elif phase == "won":
		if ft > .9: across = true; doc = ""; finish(); return
	if phase == "wait": dark = maxf(0.0, dark - d * 2.6)
	D.davaa._float(d, 1.0 if phase == "go" else 0.0)
	if on_: for i in 2: _ride([H, B][i], R.position + Vector3(SEAT[i].x, DECK, SEAT[i].y), 180.0 if side == 0 or i == 1 else 0.0, d)
	for k in WHO:
		var n: Node3D = who[k]
		if hop.has(k):
			hop[k][1] += d / .5; var e: float = minf(1.0, hop[k][1]); var to := _spot(k); n.position = (hop[k][0] as Vector3).lerp(to, smoothstep(0.0, 1.0, e)) + Vector3(0, .38 * sin(e * PI), 0)
			if k != "ovs": n.goal = n.position; n.vel = 1.2; n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x - n.position.x, to.z - n.position.z) if e < .8 else (PI if where[k] == 2 else n.rotation.y), 1.0 - exp(-d * 8.0))
			if k == "beltreg": n.lie = lerpf(n.lie, 0.0, 1.0 - exp(-d * 12.0)); n.sleep = 0.0
			if e >= 1.0: hop.erase(k)
		elif where[k] == 2: n.position = _spot(k)
		if k == "ovs": continue
		if where[k] == 2 or hop.has(k): n.vel = lerpf(n.vel, 0.0, 1.0 - exp(-d * 8.0)); n.step(d)
		else: n.live(d, (3.2 if k == "yamaa" and bad == "beltreg" else 1.3) if phase == "bad" else .8)
	H.face.mood = "calm"; nod(H, Vector3(2, 0, 0), d); nod(B, Vector3(0, 0, 0), d)
func _shore(d: float, H: Node3D, B: Node3D) -> void: H.land = F.height; B.land = F.height; var a := at(Vector2(1.5, -131.9)); var b := at(Vector2(.80, -131.25)); go(H, a, yaw_to(a, who.beltreg.position), d, 1.8); go(B, b, yaw_to(b, who.beltreg.position), d, 1.9)
const NEST := Vector2(3.15, -132.35)     # бэлтрэг ямааны дэргэд
func _after_(d: float, H: Node3D, B: Node3D, Y: Node3D, C: Node3D) -> void:
	_shore(d, H, B); D.davaa.dock = 1; D.davaa.raft.position = D.davaa._berth(1); D.davaa._float(d, 0.0); nod(H, Vector3(10 if line > 0 else 2, 0, 0), d); nod(B, Vector3(2, 0, 0), d)
	if line == 0:
		if t <= d * 1.5: Y.at(2.5, -132.75); Y.rotation_degrees.y = 60.0; C.at(3.9, -131.9); C.lie = 0.0; C.goal = at(NEST); C.limp = 1.0; who.ovs.position = at(Vector2(2.1, -133.2))
		var here: float = clampf((t - 1.7) / .6, 0.0, 1.0); C.lie = here; C.sleep = here; Y.gaze_ = Y.gaze_.lerp(Vector2(-60.0, -8.0) if t > 2.6 else Vector2(20, 20), 1.0 - exp(-d * 3.0))
	else:
		C.lie = maxf(0.0, C.lie - d * 1.6); C.sleep = 0.0; if C.lie < .3: C.goal = H.position + (at(NEST) - H.position).normalized() * .48
	C.sniff = 1.0 if line > 0 and C.off() < .06 else 0.0; C.live(d, .75); Y.live(d, 0.0)
func _choice(d: float, H: Node3D, B: Node3D, Y: Node3D, C: Node3D) -> void:
	_shore(d, H, B); Y.live(d, 0.0); D.davaa._float(d, 0.0); var wood := Vector2(6.3, -133.0)
	if scene == "give":
		if line == 0:
			H.duck = lerpf(H.duck, .9, 1.0 - exp(-d * 4.0)); nod(H, Vector3(14, 0, 0), d); C.goal = H.position + (at(NEST) - H.position).normalized() * .50; C.gaze_ = C.gaze_.lerp(Vector2(0, 26 if t < 2.4 else -18), 1.0 - exp(-d * 5.0)); C.sniff = 1.0; C.live(d, .7)
			lump.visible = t < 2.3; lump.position = C.position + C.global_basis.z * .26 + Vector3(0, .10, 0); lump.scale = Vector3.ONE * clampf(1.0 - t / 2.4, .1, 1.0); lump.rotation = Vector3(-.4, 0, 0)
		else:
			H.duck = lerpf(H.duck, 0.0, 1.0 - exp(-d * 3.0)); nod(H, Vector3(-2, 14, 0), d); lump.visible = false; C.sniff = 0.0; C.gaze_ = C.gaze_.lerp(Vector2.ZERO, 1.0 - exp(-d * 3.0)); C.limp = 0.0
			if t <= d * 1.5: mum.at(wood.x, wood.y); mum.rotation_degrees.y = -80.0; mum.fade(0.0)
			mum.visible = true; mum.gaze_ = Vector2(sin(t) * 8.0, 0); if t > 1.3: C.goal = at(wood + Vector2(-.55, .15))
			if t > 3.4: mum.goal = at(wood + Vector2(1.6, -.9)); C.goal = at(wood + Vector2(1.2, -.5)); var g := smoothstep(3.7, 4.7, t); mum.fade(g); C.fade(g)
			C.live(d, 1.5); mum.live(d, 1.1)
	else: C.sniff = 0.0; C.limp = 1.0; C.gaze_ = C.gaze_.lerp(Vector2(0, 14), 1.0 - exp(-d * 2.0)); C.goal = at(wood); C.live(d, .85); C.fade(smoothstep(2.8, 3.8, st)); nod(H, Vector3(6, 0, 0), d)
func _home(d: float, H: Node3D, B: Node3D, Y: Node3D) -> void:   # ямаа гэрээ сахихаар сал руу буцна
	H.land = F.height; B.land = F.height; var a := at(Vector2(.55, -132.7)); var b := at(Vector2(1.15, -132.05)); go(H, a, yaw_to(a, Y.position), d, 1.9); go(B, b, yaw_to(b, Y.position), d, 1.9); nod(B, Vector3(8, 0, 0), d); nod(H, Vector3(5, 0, 0), d)
	if line == 0 and t <= d * 1.5: Y.at(2.7, -132.75); D.davaa.raft.position = D.davaa._berth(1)
	var r: Vector3 = D.davaa.raft.position; if line < 2: Y.goal = at(Vector2(1.95, -131.95)); Y.live(d, 1.1); if Y.off() < .1: Y.gaze_ = Y.gaze_.lerp(Vector2(-34, -10), 1.0 - exp(-d * 3.0)); Y.rotation.y = lerp_angle(Y.rotation.y, deg_to_rad(yaw_to(Y.position, B.position)), 1.0 - exp(-d * 4.0))
	else:
		var e := clampf((t - 1.5) / .5, 0.0, 1.0); var edge := at(Vector2(1.62, -130.95)); Y.goal = edge; Y.gaze_ = Y.gaze_.lerp(Vector2.ZERO, 1.0 - exp(-d * 4.0))
		if e <= 0.0: Y.live(d, 1.15)
		else: Y.position = edge.lerp(r + Vector3(0, DECK, .1), smoothstep(0.0, 1.0, e)) + Vector3(0, .34 * sin(e * PI), 0); Y.rotation.y = lerp_angle(Y.rotation.y, 0.0, 1.0 - exp(-d * 7.0)); Y.vel = 0.0; Y.step(d)
		if D.duu.up("goathop", t, 2.0): D.duu.play("step_wood", .8)
	D.davaa._float(d, 0.0)
func view() -> Array:
	var wide: bool = D.size.x > D.size.y * 1.7
	match scene:
		"meet":
			if line in [0, 1]: return [who.beltreg.position + Vector3(-.45, .42, .1), 3.5, 14.0, 15.0]
			if line == 2: return [D.munkh.body.position + Vector3(.1, .6, 0), 2.7, 30.0, 6.0]
			return [who.yamaa.position + Vector3(.75, .45, .2), 3.7, -10.0, 9.0]
		"puzzle": 
			if phase == "bad": return [Vector3(.8, .1, F.DOCK[side].y + (1.3 if side == 0 else -.7)), 6.6 if wide else 8.6, 0.0, 40.0, 4.0]
			var z: float = rf().position.z; return [Vector3(1.15, 0, z + lerpf(1.35, .15, smoothstep(-125.6, -129.2, z))), 7.6 if wide else 10.6, 0.0, 46.0, 3.0]
		"after": return [at(NEST) + Vector3(-.6, .42, 0), 4.0, -8.0, 13.0, 2.4] if line == 0 else [D.hero.position + Vector3(.50, .16 if line == 2 else .32, 0), 5.0 if line == 2 else 3.7, 4.0, 10.0]
		"give": return [D.hero.position + Vector3(.32, .28, 0), 2.3, 18.0, 13.0] if line == 0 else [at(Vector2(5.0, -132.8)) + Vector3(0, .45, 0), 4.0, -12.0, 9.0]
		"home": return [at(Vector2(1.5, -131.95)) + Vector3(0, .46, 0), 3.5, 24.0, 11.0] if line < 2 else [at(Vector2(1.5, -131.2)) + Vector3(0, .42, 0), 4.6, 6.0, 15.0]
	return [at(Vector2(3.4, -132.4)) + Vector3(0, .4, 0), 4.0, -4.0, 12.0]
func quit_word() -> String: return "Гарах" if scene == "puzzle" else "Алгасах"
func started(_l: Array) -> void:
	quiet = 3.4 if scene == "after" and line == 0 else (2.0 if scene == "after" else (2.4 if scene == "meet" else (3.2 if scene == "give" and line == 0 or scene == "home" else 4.8)))
func picked(i: int) -> void:
	if D.bag.have.get("borts", 0) < 1: D.bag._give("borts", 1)   # замдаа идчихсэн бол Мөнхөд үлдсэн хэрчим
	gave = 1 if i == 0 else 0; who_is("m").face.hush()
	if i == 0: D.bag._give("borts", -1)
	begin("give" if i == 0 else "keep", [["hush", "", {"j": "kind", "m": "happy"}, ""], ["hush", "", {"j": "smile", "m": "wow"}, ""]] if i == 0 else [["hush", "", {"j": "sad", "m": "sad"}, ""]])
func skip() -> void:   # сонголтыг алгасахгүй: асуулт дээр нь очно
	if scene == "after":
		if line < 2: line = 1; next()
		else: full = true; who_is("m").face.hush()
	else: finish()
func closed(n: String) -> void:
	dark = 0.0; doc = ""; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.land = F.height; B.land = F.height; H.duck = 0.0; for q in [H, B]: if q.has_meta("from"): q.remove_meta("from")
	match n:
		"meet": met = true; play_(); return
		"puzzle":
			if across: D.davaa.dock = 1; H.position = at(F.DOCK[1] + Vector2(-.2, -.3)); B.position = at(F.DOCK[1] + Vector2(.4, -.4)); begin("after", _after()); return
			_reset(); D.davaa.dock = 0; D.davaa.raft.position = D.davaa._berth(0); H.position = at(F.DOCK[0] + Vector2(-.2, .5)); B.position = at(F.DOCK[0] + Vector2(.4, .7)); H.rotation_degrees.y = 180.0
		"give", "keep": done = true; across = true; mum.visible = false; lump.visible = false; who.beltreg.visible = false; who.beltreg.fade(0.0); begin("home", HOME); return
		"home": who.yamaa.visible = false; leave(); n = "give" if gave == 1 else "keep"; D.bag.say("" if n == "give" else "borts", "Эх чоно чамайг харж байна" if n == "give" else "Борц цүнхэнд үлдлээ"); return
	leave()
