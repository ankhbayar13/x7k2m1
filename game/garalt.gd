# Жижиг мангасын шинэ төрөл анх гарч ирэх 4–5 секундийн үзэгдэл: төрөл бүрд нэг удаа, дарвал хурдан өнгөрнө, төгсгөлд нэр нь, тэр чигтээ тулаан (tul3.gd touch() эхлээд due()-г асууна). D = demo.gd
# KEY: камер, мангасын үүрээс: x баруун, y дээш, z Жангараас цааш. [сек, нүд, харах цэг, өнцөг]. MOVE: _navch, _yast, … мангасын хөдөлгөөн
extends "res://scene.gd"
const Zaavar := preload("res://zaavar.gd")
const KEY := {
	"navch": [[0.0, Vector3(.95, .34, -1.75), Vector3(0, .20, 0), 40.0], [1.15, Vector3(.80, .28, -1.50), Vector3(0, .24, 0), 40.0], [1.45, Vector3(1.25, .42, -2.7), Vector3(0, .95, -.3), 46.0], [2.0, Vector3(1.0, .36, -2.6), Vector3(0, .50, -.8), 42.0], [4.3, Vector3(.45, .42, -2.45), Vector3(0, .50, -.8), 38.0]],
	"yast": [[0.0, Vector3(1.55, .55, -1.55), Vector3(-.10, .35, -.3), 44.0], [1.7, Vector3(1.35, .45, -1.45), Vector3(0, .32, -.1), 42.0], [2.5, Vector3(.80, .30, -1.75), Vector3(0, .36, 0), 40.0], [4.8, Vector3(.45, .34, -1.60), Vector3(0, .40, 0), 38.0]],
	"ervee": [[0.0, Vector3(.10, .62, -2.7), Vector3(0, .85, 0), 40.0], [1.5, Vector3(.05, .62, -2.2), Vector3(0, .88, 0), 38.0], [2.2, Vector3(.35, .55, -2.7), Vector3(0, .90, 0), 44.0], [4.5, Vector3(.60, .60, -2.3), Vector3(0, .92, 0), 42.0]],
	"mogoi": [[0.0, Vector3(.85, .55, -1.5), Vector3(0, .12, 0), 38.0], [1.3, Vector3(.65, .36, -1.35), Vector3(0, .16, 0), 38.0], [2.7, Vector3(.55, .22, -1.9), Vector3(0, .55, 0), 44.0], [4.6, Vector3(.20, .30, -1.8), Vector3(0, .58, 0), 42.0]],
	"hojuul": [[0.0, Vector3(-1.1, .60, -1.9), Vector3(0, .28, 0), 40.0], [1.35, Vector3(-.65, .45, -1.6), Vector3(0, .32, 0), 38.0], [1.6, Vector3(-.60, .32, -2.2), Vector3(0, .50, 0), 44.0], [4.2, Vector3(.10, .40, -2.0), Vector3(0, .50, 0), 40.0]],
	"aalz": [[0.0, Vector3(.80, .40, -2.4), Vector3(0, .35, 0), 46.0], [.95, Vector3(.80, .30, -2.4), Vector3(0, 1.90, 0), 48.0], [2.3, Vector3(.75, .30, -2.3), Vector3(0, .50, 0), 44.0], [4.6, Vector3(.35, .40, -1.95), Vector3(0, .42, 0), 40.0]],
	"heree": [[0.0, Vector3(-.6, .45, -2.6), Vector3(.2, 2.3, 2.5), 50.0], [1.5, Vector3(-.5, .40, -2.7), Vector3(0, 1.6, 0), 48.0], [2.2, Vector3(.55, .50, -2.7), Vector3(0, 1.12, 0), 44.0], [4.4, Vector3(.30, .70, -2.2), Vector3(0, 1.15, 0), 42.0]],
	"melhii": [[0.0, Vector3(.70, .40, -1.6), Vector3(0, .08, 0), 40.0], [1.35, Vector3(.55, .26, -1.45), Vector3(0, .14, 0), 38.0], [1.7, Vector3(1.25, .30, -2.5), Vector3(0, .85, -.4), 50.0], [2.3, Vector3(.95, .32, -2.5), Vector3(0, .42, -.8), 42.0], [4.5, Vector3(.10, .40, -2.35), Vector3(0, .42, -.8), 38.0]]}
const SAY := "Жаахан амарч суухгүй юу…"   # Мөнх: суух гэсэн чулуу нь мангас байв
static var force := false                 # шалгалтад
var seen: Array = []; var f: Node3D; var first := false; var P := Vector3.ZERO; var a := Vector3.FORWARD; var s := Vector3.RIGHT; var beat := 0; var from := Vector3.ZERO; var piles := {}; var bare_ := false
func keep() -> Dictionary: return {"seen": seen}
func restore(d: Dictionary) -> void: seen = Array(d.get("seen", [])).filter(func(k): return k is String)
func due(m: Node3D, hit: bool) -> bool: return not m.big and KEY.has(m.kind) and not m.kind in seen and not hit and (force or not Zaavar.off) and D.trans < 0.0
func cast() -> Array: return [D.hero, D.munkh.body] if pair() else [D.hero]
func p_(q: Vector3) -> Vector3: return P + s * q.x + a * q.z + Vector3(0, q.y, 0)
func open(m: Node3D, hit: bool) -> void:
	f = m; first = hit; seen.append(m.kind); var H: Node3D = D.hero; var arm: bool = H.armed; bare_ = not arm
	H.armed = false; begin("show", []); H.armed = arm; if arm: H.act_name = ""
	a = (f.position - H.position) * Vector3(1, 0, 1); a = a.normalized() if a.length() > .1 else H.global_basis.z * Vector3(1, 0, 1); var w: Vector3 = H.position + a * maxf(2.3, Vector2(f.position.x - H.position.x, f.position.z - H.position.z).length())
	if f.dig: w = f.position   # хонгил ухаж байсан газраасаа
	elif f.kind == "yast" and D.field.move(H.position, H.position.y).distance_to(H.position) > 5.0: w = f.position
	P = D.field.solve(w); P.y = F.height(P.x, P.z); a = (P - H.position) * Vector3(1, 0, 1); a = a.normalized(); s = a.cross(Vector3.UP); f.dig = false; f.position = P; f.rotation.y = atan2(-a.x, -a.z); f.lift = 0.0; f.vel = 0.0; f.run = Vector3.ZERO; f.visible = true; beat = 0; D.nums.clear(); for q in D.foes.all: if q != f and q.guard != "first": q.visible = false
	D.field.crisp = D.gfx.crisp(true)
	D.yaw = rad_to_deg(atan2(a.x, a.z)); from = P; call("_" + f.kind, 0.0); D.duu.play("creak", .5, .8)
func act(d: float) -> void:
	t += d; st += d; D.v = Vector3.ZERO; D.punch = 0.0; D.foes.quake = maxf(0.0, D.foes.quake - d * 2.4); var H: Node3D = D.hero; H.vel = 0.0; H.rotation.y = lerp_angle(H.rotation.y, atan2(a.x, a.z), 1.0 - exp(-d * 8.0)); H.turn = 0.0
	if pair():
		var B: Node3D = D.munkh.body
		if f.kind != "yast" or beat > 2: var c := H.position - s * .62 - a * .30; go(B, c, D.yaw, d, 2.8)
		B.face.mood = "scared" if beat > 0 else "calm"
	call("_" + f.kind, d); H.face.mood = "wow" if beat > 0 else "calm"
	if bare_ and t > over() - 1.1 and not H.armed and H.act_name == "": H.act("draw")
	for n in cast(): n.step(d)
	cam_(); D.ui.queue_redraw(); if t > over(): finish()
func over() -> float: return KEY[f.kind][-1][0]
func cam_() -> void:
	var K: Array = KEY[f.kind]; var i := 0
	while i < K.size() - 2 and t > K[i + 1][0]: i += 1
	var q := smoothstep(0.0, 1.0, clampf((t - K[i][0]) / (K[i + 1][0] - K[i][0]), 0.0, 1.0)); var e := p_((K[i][1] as Vector3).lerp(K[i + 1][1], q)); var l := p_((K[i][2] as Vector3).lerp(K[i + 1][2], q)); e.y = maxf(e.y, F.height(e.x, e.z) + .22); var x := Transform3D(Basis.looking_at(l - e, Vector3.UP), e); var j: float = D.foes.quake * .05 * float(D.quiver()); x.origin += x.basis.x * sin(t * 71.0) * j + x.basis.y * sin(t * 93.0 + 1.0) * j
	D.cam.fov = lerpf(K[i][3], K[i + 1][3], q); D.cam.transform = Transform3D(x.basis * Basis(Vector3.BACK, PI / 2), x.origin) if D.side else x; D.f3._fwd(Vector2(e.x - P.x, e.z - P.z).normalized()); D.field.follow(D.hero.position + Vector3(0, .5, 0), e)
func finish() -> void:   # шууд тулаан
	for k in piles: piles[k].queue_free()
	piles.clear(); doc = ""; dark = 0.0; var H: Node3D = D.hero; H.face.mood = "calm"; on = false; scene = ""; f.visible = true; f.fade(0.0); f.lift = 0.0; f.position = D.field.solve(f.position); f.position.y = F.height(f.position.x, f.position.z); H.armed = true; if H.act_name != "draw": H.act_name = ""
	if pair(): D.munkh.body.position = D.field.solve(D.munkh.body.position); D.munkh.body.duck = 0.0; D.munkh.body.face.hush()
	D.mob = f; D.f3.touch(f, first)
func at_t(q: float, d: float) -> bool: return t >= q and t - d < q
func go_(n: String) -> void: f.play(n)
func boom(p: Vector3, z: float) -> void: D.foes.shake(z); D.fx.dust(p, 9, 1.5, 4)
# ---- овоолсон навч (Навчин шулмас, замын отолт)
static func pile(D_: Node, p: Vector3, to: Node3D) -> MeshInstance3D:
	var g := RandomNumberGenerator.new(); g.seed = 11; var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var L := [Color(.30, .36, .10), Color(.42, .40, .12), Color(.52, .34, .12), Color(.30, .17, .34), Color(.22, .28, .10)]
	for i in 74:
		var h := 1.0 - sqrt(g.randf()) * .98; var an := i * 2.399; var r := (1.0 - h * h) * .56 + .04; var o := Vector3(cos(an) * r, h * .40 + .02, sin(an) * r); var n := Vector3(cos(an) * (1.0 - h), .55 + h, sin(an) * (1.0 - h)).normalized(); var u := n.cross(Vector3.UP.rotated(Vector3.RIGHT, g.randf() * 3.0)).normalized().rotated(n, g.randf() * TAU); var v := n.cross(u); var z := g.randf_range(.11, .19); var c: Color = L[g.randi() % 5] * g.randf_range(.8, 1.15); c.a = 0.0
		var q := [o - u * z, o + v * z * .42 + n * .02, o + u * z, o - v * z * .42 + n * .02]
		for w in [[0, 1, 2], [0, 2, 3]]: for k in w: V.append(q[k]); N.append(n); C.append(c)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var y := F.height(p.x, p.z); var x: MeshInstance3D = D_.field._prop(m, Vector3(p.x, y - .02, p.z), "step", to); return x
func burst(p: Vector3) -> void:
	for i in 26: var q := i * TAU / 26; D.fx.add("leaf", p + Vector3(cos(q) * .3, randf_range(.1, .4), sin(q) * .3), Vector3(cos(q) * randf_range(.6, 2.2), randf_range(1.2, 3.4), sin(q) * randf_range(.6, 2.2)), 1.5)
	D.duu.play("leaf", 1.0, .9); D.duu.play("burst", .7, 1.1)
func use() -> String: return "Чулуу" if not on and D.foes.can_lure() else ""
func pressed() -> void: D.foes.lure()
# ---- төрөл бүр. d = 0 үед бэлдэнэ
func _navch(d: float) -> void:   # овоолгоос үсрэн гарна
	if d == 0.0: piles.a = pile(D, P, self); f.visible = false; go_("idle"); return
	var n: Node3D = piles.get("a")
	if beat == 0:
		var k: float = maxf(0.0, sin(t * 7.0)) * float(t > .35) * smoothstep(.3, 1.0, t); n.scale = Vector3(1.0 + .06 * k, 1.0 + .22 * k * absf(sin(t * 31.0)), 1.0 + .06 * k); n.rotation.z = .05 * k * sin(t * 40.0); if k > .4 and randf() < d * 22.0: D.fx.add("leaf", P + Vector3(randf_range(-.3, .3), .35, randf_range(-.3, .3)), Vector3(randf_range(-.4, .4), randf_range(.4, 1.0), randf_range(-.4, .4)), .9)
		if at_t(.45, d) or at_t(.85, d): D.duu.play("leaf", .8, 1.2)
		if t > 1.18: beat = 1; burst(P); n.visible = false; f.visible = true; go_("leap"); D.duu.play("navch", 1.0); D.foes.shake(.6)
	if beat == 1:
		var q := clampf((t - 1.18) / .72, 0.0, 1.0); f.position = P - a * .85 * q; f.position.y = F.height(f.position.x, f.position.z); f.lift = 1.15 * sin(q * PI) + .0; f.t = minf(f.t, .30); if q >= 1.0: beat = 2; f.lift = 0.0; go_("alert"); boom(f.position, .7)
	if beat == 2 and t > 2.75: beat = 3; go_("wind_sweep")
	if beat == 3 and f.t > .5: f.t = .5
	f.step(d)
func _yast(d: float) -> void:   # Мөнх суух гэсэн чулуу нь мангас байв
	if d == 0.0: f.act = "tuck"; f.t = .30; f.dt = 0.0; f.pose(); if pair(): doc_who = "m"; doc_t = 0.0; D.munkh.body.position = at(Vector2(P.x, P.z) - Vector2(a.x, a.z) * 1.15 - Vector2(s.x, s.z) * .55); D.munkh.body.spr.clear()
	if d == 0.0: return
	var B: Node3D = D.munkh.body
	if beat == 0:
		if pair():
			if at_t(.1, d): say(SAY)
			var c := P - a * .42 - s * .06; go(B, c, D.yaw + 180.0, d, 1.5); B.duck = .75 * smoothstep(1.05, 1.5, t)
		var k := smoothstep(1.35, 1.75, t); f.hub.position = Vector3(sin(t * 60.0) * .012 * k, 0, 0); f.position = P
		if at_t(1.45, d): D.duu.play("yast", .6, .8); D.foes.shake(.25)
		if t > 1.85: beat = 1; doc = ""; go_("alert"); D.duu.play("yast", 1.0); boom(P, .7); D.nums.append([B.position + Vector3(0, .95, 0), "!", 0.0, Color(1, .36, .26), 40]); f.lift = .02
	elif pair():
		B.duck = maxf(0.0, B.duck - d * 6.0); if beat == 1: beat = 2; from = B.position
		var q := clampf((t - 1.85) / .40, 0.0, 1.0); B.lift = .30 * sin(q * PI) / B.zoom; B.position = at(Vector2(from.x, from.z).lerp(Vector2((P - a * 1.35 - s * .7).x, (P - a * 1.35 - s * .7).z), q)) if beat == 2 else B.position; if q >= 1.0 and beat == 2: beat = 3; B.lift = 0.0
	if beat > 0:
		f.lift = 0.0; if f.act == "alert" and f.t > 1.5: go_("idle")
		f.step(d)
	for n in D.nums: n[2] += d
	D.nums = D.nums.filter(func(n): return n[2] < .9)
func _ervee(d: float) -> void:   # харанхуйд хоёр гэрэл, далавчаа дэлгэнэ
	if d == 0.0: f.visible = false; f.lift = .56; go_("idle"); dark = .30; return
	dark = lerpf(.30, .72, smoothstep(0.0, .5, t)) if beat == 0 else lerpf(.72, 0.0, smoothstep(1.5, 2.0, t)); f.lift = .56
	if at_t(.55, d): D.duu.play("ervee", .4, .7)
	if beat == 0 and t > 1.5: beat = 1; f.visible = true; go_("rise"); D.duu.play("ervee", 1.0); D.foes.shake(.5); for i in 18: var q := i * TAU / 18; D.fx.add("hojuul" if i % 2 else "leaf", P + Vector3(cos(q) * .3, .9, sin(q) * .3), Vector3(cos(q), .3, sin(q)) * 1.8, 1.2)
	if beat == 1 and t > 2.3: beat = 2; go_("wind_spit")
	if beat == 2 and f.t > .6: go_("idle"); beat = 3
	f.step(d)
func _mogoi(d: float) -> void:   # мөөг өндийхөд доороо могой биетэй
	if d == 0.0: go_("idle"); f.deep = .82; return
	if beat == 0:
		f.clock += d; f.act = "idle"; f.dt = 0.0; f.deep = .80 - .05 * absf(sin(t * 5.0)) * float(fmod(t, .9) > .5); f.pose(); if fmod(t, .9) > .5 and randf() < d * 6.0: D.fx.dust(P, 1, .5, 1)
		if at_t(.6, d): D.duu.play("dig", .5, 1.2)
		if t > 1.3: beat = 1; D.duu.play("mogoi", .9, .85); D.foes.shake(.4); D.fx.dust(P, 8, 1.1, 5)
	elif beat == 1:
		var k := smoothstep(1.3, 2.55, t); f.act = "sink"; f.t = .4 * (1.0 - lerpf(.30, 1.0, k)); f.dt = d; f.clock += d; f.pose(); if randf() < d * 14.0: D.fx.dust(P, 1, .7, 2)
		if k >= 1.0: beat = 2; go_("alert"); f.deep = 0.0; D.duu.play("mogoi", 1.0); D.foes.shake(.5)
	else:
		if f.act == "alert" and f.t > 1.0: go_("idle")
		f.step(d)
func _hojuul(d: float) -> void:   # зүгээр хожуул байх шиг
	if d == 0.0: go_("idle"); f.wake_ = 0.0; f.rotation.y += PI; f.step(.01); return
	if beat > 0: f.rotation.y = lerp_angle(f.rotation.y, atan2(-a.x, -a.z), 1.0 - exp(-d * 9.0))
	if at_t(.75, d): D.duu.play("creak", .8, .9); D.foes.shake(.25); f.bv.z += 60.0
	if beat == 0 and t > 1.38: beat = 1; go_("alert"); D.duu.play("hojuul", 1.0); boom(P, .8)
	if beat == 1 and t > 2.5: beat = 2; go_("wind_slam")
	if beat == 2 and f.t > .7: beat = 3; go_("run")
	f.step(d)
func _aalz(d: float) -> void:   # дээрээс утсаараа бууна
	if d == 0.0: f.visible = false; go_("idle"); return
	if at_t(.35, d): D.duu.play("aalz", .5, .8); D.fx.dust(P + Vector3(0, 2.2, 0), 3, .4, 0)
	if t > .7: f.visible = true; var k := smoothstep(.7, 2.15, t); f.lift = 3.3 * (1.0 - k) + .10 * sin(t * 6.0) * (1.0 - k)
	if beat == 0 and t > 2.15: beat = 1; f.lift = 0.0; go_("alert"); D.duu.play("aalz", 1.0); boom(P, .5)
	if beat == 1 and t > 3.1: beat = 2; go_("wind_leap")
	if beat == 2 and f.t > .45: f.t = .45
	f.step(d)
func _heree(d: float) -> void:   # тэнгэрээс эргэж бууна
	if d == 0.0: go_("run"); f.lift = 3.0; f.position = P + a * 5.0; return
	var k := smoothstep(0.0, 1.7, t); f.vel = 2.0 * (1.0 - k); f.position = P + a * 5.0 * (1.0 - k) + s * 2.2 * sin(k * PI); f.position.y = F.height(f.position.x, f.position.z); f.lift = lerpf(3.0, .98, k) - .35 * sin(k * PI)
	if at_t(.3, d): D.duu.play("caw", .6, .9)
	if beat == 0 and t > 1.75: beat = 1; go_("alert"); D.duu.play("caw", 1.0, .8); D.foes.shake(.5); D.fx.dust(P, 10, 1.6, 3); for i in 10: D.fx.add("heree", P + Vector3(randf_range(-.4, .4), 1.1, randf_range(-.3, .3)), Vector3(randf_range(-.8, .8), randf_range(.1, .8), randf_range(-.8, .8)), 1.4)
	if beat == 1 and t > 2.9: beat = 2; go_("run")
	f.step(d)
func _melhii(d: float) -> void:   # шавраас хоёр нүд, дараа нь үсэрнэ
	if d == 0.0: go_("idle"); f.faded = 1.0; return
	if beat == 0:
		f.position = P - Vector3(0, lerpf(.62, .40, smoothstep(.2, 1.0, t)) - .015 * sin(t * 5.0), 0); if fmod(t, .30) < d: D.fx.dust(P + Vector3(randf_range(-.3, .3), .02, randf_range(-.3, .3)), 1, .5, 0)
		if at_t(.5, d): D.duu.play("splash", .5, .8)
		if t > 1.42: beat = 1; f.faded = 0.0; f.position = P; go_("hop"); D.duu.play("croak", 1.0, .8); D.duu.play("splash", .9); D.fx.burst(P, Vector3.UP, "melhii", 14, 2.4); D.foes.shake(.5)
	elif beat == 1:
		var q := clampf((t - 1.42) / .70, 0.0, 1.0); f.position = P - a * .85 * q; f.position.y = F.height(f.position.x, f.position.z); f.lift = 1.2 * sin(q * PI); if q >= 1.0: beat = 2; f.lift = 0.0; go_("croak"); boom(f.position, .9); D.duu.play("croak", .9, .7)
	elif beat == 2 and t > 3.3: beat = 3; go_("idle")
	f.step(d); if beat == 0: f.faded = 1.0   # сүүдэргүй: газар доор байна
# ---- зурах
func draw(ui: Control) -> void:
	var s_ := doc; doc = ""; super(ui); doc = s_; if doc != "": D.munkh.low(ui, doc, smoothstep(.1, .35, t))   # Мөнхийн үг доод зүүн буланд
	var k: float = D.u(); var T := over()
	if f.kind == "ervee" and beat == 0 and t > .35:   # харанхуй дундах нүд
		var g := smoothstep(.35, .8, t) * (1.0 if fmod(t, 1.05) < .95 else .1); for i in [-1, 1]: var p: Vector2 = D.at(P + s * .085 * i + Vector3(0, .98, 0) - a * .1); ui.draw_circle(p, 17 * k * g, Color(1.0, .82, .40, .20)); ui.draw_circle(p, 6.5 * k * g, Color(1.0, .90, .55, .95))
	if f.kind == "aalz" and beat == 0 and t > .7: ui.draw_line(D.at(f.position + Vector3(0, f.lift + .45, 0)), D.at(f.position + Vector3(0, 5.5, 0)), Color(.90, .90, 1.0, .55), 1.6 * k, true)
	for n in D.nums: if not D.cam.is_position_behind(n[0]): D._text(n[1], D.at(n[0]) - Vector2(0, 46 * k * n[2]), n[4] if n.size() > 4 else 28, Color(n[3], 1.0 - smoothstep(.55, .9, n[2])))
	var u := t - (T - 2.0); if u > 0.0: var al := smoothstep(0.0, .25, u); var c := Vector2(D.size.x / 2, D.size.y * .82); var w := 170.0 * k * smoothstep(0.0, .45, u); for y in [-24, 24]: ui.draw_line(c + Vector2(-w, y * k), c + Vector2(w, y * k), Color(.92, .72, .36, al), 1.6 * k, true)
	if u > 0.0: D._text(D.foes.DATA[f.kind].name, Vector2(D.size.x / 2, D.size.y * .82), 32, Color(1.0, .90, .72, smoothstep(0.0, .25, u)))
