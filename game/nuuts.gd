# Нууц: Жангарын сүүдэр (эзэн шийдсэн 2026-12-30). Даалгаврын мөр, сум, тэмдэг, сануулга ХААНА Ч байхгүй: тоглогч өөрөө олно. Заавал биш, олоогүй ч бүлэг дуусна (coda.gd «Нууц 0/1»)
# Сэжүүр: гурван чулууны сүүдэр нэг зүгт, модных нь эсрэг зүгт унана; тэнд Жангарын сүүдэр хоцорч хөдөлнө. Хөдлөхгүй зогсвол босож ирнэ. Ялбал хөлд нь буцаж, хар хувцсаа үлдээнэ
# Хаягдвал дахиад зогсоход шууд босно. Төлөв: state wait|done, met үзэгдлийг үзсэн. D = demo.gd
extends "res://scene.gd"
const Foe3 := preload("res://foe_suuder.gd")
const R := 2.9                       # энэ зайд сүүдэр нь салж эхэлнэ
const STAY := 2.6                    # хэдэн секунд хөдлөхгүй зогсох
const LAG := 0.55                    # сүүдэр хэдэн секунд хоцорно
const SUN := Vector2(.96, -.28)      # энд нар ийм зүгт сүүдэрлэнэ
const WRONG := Vector2(-.90, .44)    # модны сүүдэр: эсрэгээр
const LONG := 2.3
const STONES := [[Vector2(1.55, .95), 1.25], [Vector2(-1.15, 1.75), 1.0], [Vector2(.45, -1.95), 1.35]]
const RISE := [
	["hush", "", {"j": "wow", "m": "wow"}, "look"],
	["m", "Жангар аа… Сүүдэр чинь өөрөө хөдөллөө.", {"j": "wow", "m": "scared"}, "point"],
	["hush", "", {"j": "wow", "m": "scared"}, "rise"],
	["j", "Чи… би юм уу?", {"j": "wow", "m": "scared"}, ""],
	["hush", "", {"j": "bold", "m": "scared"}, "draw"]]
const BACK := [   # тэр эцсээ хүртэл хав хар: утаа болж замхраад хөлд нь нийлнэ, газарт зөвхөн эвхээстэй хувцас нь үлдэнэ (эзэн 2026-12-30)
	["hush", "", {"j": "calm", "m": "wow"}, "beat"],
	["j", "Чи үргэлж миний ард байсан юм байна.", {"j": "smile", "m": "wow"}, "chest"],
	["hush", "", {"j": "wow", "m": "wow"}, "melt"],
	["m", "Сүүдэр чинь буцаад ирлээ! Одоо зөв зүгтээ харж байна.", {"j": "smile", "m": "happy"}, "cheer"],
	["hush", "", {"j": "smile", "m": "happy"}, "take"]]
const SHAPE := "shader_type spatial; render_mode unshaded, blend_mul, cull_disabled, depth_draw_never; uniform float a = 1.; uniform float kind = 0.; uniform float wave = 0.; uniform float soft = .022;
float cap(vec2 p, vec2 q, vec2 r, float w){ vec2 u = p - q; vec2 v = r - q; return length(u - v * clamp(dot(u, v) / dot(v, v), 0., 1.)) - w; }
void fragment(){ vec2 p = vec2((UV.x - .5) * 1.0, UV.y); float d = 9.;
	if (kind < .5){ float s = sin(TIME * 5.) * wave; d = min(cap(p, vec2(-.08, .02), vec2(-.07, .34), .045), cap(p, vec2(.08, .02), vec2(.07, .34), .045)); d = min(d, max(abs(p.x) - mix(.20, .11, smoothstep(.22, .62, p.y)), abs(p.y - .43) - .19));
		d = min(d, cap(p, vec2(-.12, .60), vec2(-.24, .40 + .34 * wave + .05 * s), .038)); d = min(d, cap(p, vec2(.12, .60), vec2(.24, .38), .038)); d = min(d, length((p - vec2(.02 * s, .79)) / vec2(1., 1.15)) - .115); d = min(d, cap(p, vec2(.0, .90), vec2(.02, .96), .03)); d = min(d, cap(p, vec2(.16, .36), vec2(.34, .16), .014)); }
	else if (kind < 1.5){ float n = sin(p.y * 31. + p.x * 9.) * .018 + sin(p.y * 17. - p.x * 23.) * .02; d = min(cap(p, vec2(0., 0.), vec2(.0, .62), .030), length((p - vec2(0., .72)) / vec2(1., .9)) - .20 + n); d = min(d, length((p - vec2(-.15, .55)) / vec2(1., .8)) - .12 + n); d = min(d, length((p - vec2(.16, .50)) / vec2(1., .8)) - .13 + n); d = min(d, cap(p, vec2(0., .36), vec2(-.17, .52), .014)); d = min(d, cap(p, vec2(0., .32), vec2(.17, .48), .014)); }
	else if (kind < 2.5) d = max(abs(p.x) - mix(.15, .11, p.y), p.y - .93 + p.x * p.x * 2.);
	else d = length(p - vec2(0., .5)) - .42;
	float k = smoothstep(soft * (1. + UV.y * 1.6), -.008, d) * a * (1. - .35 * UV.y); ALBEDO = mix(vec3(1.), vec3(.16, .12, .30), k); }"
var state := "wait"; var met := false; var foe: Node3D; var still := 0.0; var trail: Array = []; var ang := 0.0; var near_ := 0.0; var spot := Vector3.ZERO; var out := false; var clock := 0.0
var tree: Node3D; var bits: Array = []; var man := MeshInstance3D.new(); var tsh := MeshInstance3D.new(); var pool := MeshInstance3D.new(); var cloth: Node3D; var stand := Vector3.ZERO; var flank := 1.0; var fixed_ := 0.0

func _ready() -> void:
	var f: Node3D = D.field; var T: Dictionary = f.meshes(); tree = f._prop(T.dead, at(F.NUUTS) - Vector3(0, .03, 0), "dead", f); tree.scale = Vector3(.85, .50, .85); tree.rotation.y = .7; bits.append(tree); f._block(F.NUUTS, .26, 99.0)
	for w in STONES:
		var p: Vector2 = F.NUUTS + w[0]; var s: Node3D = f._prop(T.menhir, at(p), "menhir", f); s.scale = Vector3(.55, .42, .60) * float(w[1]); s.rotation.y = p.x * 3.1; bits.append(s); f._block(p, .24 * float(w[1]), .8 * float(w[1]))
		var q := MeshInstance3D.new(); f.add_child(q); _decal(q, 2.0); lay(q, p, SUN, 1.15 * float(w[1]), .95 * float(w[1])); bits.append(q)
	f.add_child(tsh); _decal(tsh, 1.0); lay(tsh, F.NUUTS, WRONG, LONG, LONG * .85); bits.append(tsh); add_child(man); _decal(man, 0.0); man.visible = false; add_child(pool); _decal(pool, 3.0); pool.visible = false
func _decal(n: MeshInstance3D, k: float) -> void: n.mesh = ImmediateMesh.new(); n.material_override = D._mat(SHAPE); n.material_override.set_shader_parameter("kind", k); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 1.0
func lay(n: MeshInstance3D, p: Vector2, v: Vector2, l: float, w: float) -> void:   # газрын хэлбэрийг дагасан хавтгай сүүдэр: p хөл нь, v зүг, l урт, w өргөн
	var q: ImmediateMesh = n.mesh; v = v.normalized(); var s := Vector2(-v.y, v.x); q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8: for j in 4: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var y: float = (i + c[0]) / 8.0; var x: float = (j + c[1]) / 4.0; var o := p + v * l * y + s * w * (x - .5); q.surface_set_uv(Vector2(x, y)); q.surface_add_vertex(Vector3(o.x, F.height(o.x, o.y) + .035, o.y))
	q.surface_end()
func keep() -> Dictionary: return {"state": state, "met": met}
func restore(d: Dictionary) -> void: state = d.get("state", "wait"); met = d.get("met", false); out = false; still = 0.0; if foe: foe.visible = false
func old(_j: Dictionary) -> void: pass
func hushed() -> bool: return still > .9 or on and scene == "rise"   # хөгжим намдана
func free_() -> bool: return idle_() and not D.hero.busy() and D.peace <= 1.0 and D.bag.quiet() and not D.foes.all.any(func(f): return f.on and f.visible and f.position.distance_to(D.hero.position) < 5.0)

# ---- хэсэх үед
func step(d: float) -> void:
	clock += d; var r := far_(F.NUUTS); var see := r < 17.0; for n in bits: n.visible = see
	if not see: man.visible = false; _blob(true); trail.clear(); still = 0.0; return
	fixed_ = move_toward(fixed_, 1.0 if state == "done" else 0.0, d * .5); if fixed_ > 0.0 and fixed_ < 1.0 or state == "done" and tsh.get_meta("v", 0.0) < 1.0: _turn_tree()
	var h: Vector3 = D.hero.position; trail.append([clock, h]); while trail.size() > 2 and clock - trail[0][0] > LAG: trail.pop_front()
	if state == "done" or on: man.visible = false; return
	_make()
	near_ = move_toward(near_, 1.0 if r < R else 0.0, d * 1.6); var v: float = Vector2(D.v.x, D.v.z).length(); still = still + d if r < R and v < .05 and free_() and D.stick().length() < .12 else maxf(0.0, still - d * 4.0)
	man.visible = near_ > .02 and D.hero.lift < .3; if not man.visible: ang = 0.0; return
	var p: Vector3 = trail[0][1]; ang = lerp_angle(ang, (sin(clock * 1.3) * .5 + 2.2) * smoothstep(1.0, STAY, still), 1.0 - exp(-d * 5.0)); lay(man, Vector2(p.x, p.z), SUN.rotated(ang), 1.25, 1.25); man.material_override.set_shader_parameter("a", near_ * .95); man.material_override.set_shader_parameter("wave", smoothstep(1.4, 2.2, still))
	if still > STAY: _rise()
func _turn_tree() -> void: lay(tsh, F.NUUTS, WRONG.rotated(wrapf(SUN.angle() - WRONG.angle(), -PI, PI) * smoothstep(0.0, 1.0, fixed_)), LONG, LONG * .85); tsh.set_meta("v", fixed_)
func _blob(v: bool) -> void:   # Жангарын энгийн сүүдэр: салсан үед байхгүй
	if v and not D.hero.is_in_group("suuder"): D.hero.add_to_group("suuder")
	elif not v and D.hero.is_in_group("suuder"): D.hero.remove_from_group("suuder")

# ---- үзэгдлүүд
func _make() -> void:
	if foe == null: foe = Foe3.new(); add_child(foe); foe.visible = false; foe.on = false
func _rise() -> void:
	_make(); still = 0.0; var h: Vector3 = D.hero.position; var best := -INF; var a0: float = D.hero.rotation.y
	for i in 16:
		var v := Vector3(sin(a0 + i * TAU / 16), 0, cos(a0 + i * TAU / 16)); var q: Vector3 = D.field.solve(h + v * 1.9); var s := -(q - h - v * 1.9).length() * 6.0 - absf(q.y - h.y) * 4.0 - i * .02 - (3.0 if Vector2(q.x, q.z).distance_to(F.NUUTS) < .9 else 0.0); for w in D.field.solid: var g: float = Vector2(q.x, q.z).distance_to(w[0]) - w[1]; if g < 1.5: s -= (1.5 - g) * (1.0 + w[1] * 2.0)
		if s > best: best = s; spot = q
	foe.position = spot; foe.home = spot; foe.goal = spot; foe.rotation.y = atan2(h.x - spot.x, h.z - spot.z); foe.lift = 0.0; foe.play("under"); foe.melt(0.0); foe.fade(0.0); foe.visible = false
	if met: begin("rise", [RISE[2], RISE[4]])
	else: begin("rise", RISE if pair() else [RISE[0], RISE[2], RISE[3], RISE[4]])
	met = true; D.duu.play("fog", .9, .8)
func started(_l: Array) -> void: quiet = {"look": 2.0, "rise": 2.5, "draw": 1.0, "beat": 1.5, "melt": 3.7, "take": 3.0}.get(L_()[3], 1.9)
func stage(d: float) -> void:
	var H: Node3D = D.hero; var M: Node3D = D.munkh.body; var k: String = L_()[3] if talking() else ""; H.vel = 0.0; H.turn = 0.0; var h: Vector3 = H.position; var P := Vector2(h.x, h.z); var S := Vector2(spot.x, spot.z)
	if pair(): var side_ := (h - spot).normalized(); go(M, D.field.solve(h + side_ * .75 + side_.cross(Vector3.UP) * .55), yaw_to(M.position, spot), d, 2.2)
	go(H, h if scene == "rise" or k != "take" else spot + (stand - spot).normalized() * .46, yaw_to(h, spot), d, 1.2); man.visible = false; pool.visible = false
	match scene:
		"rise":
			_blob(false)
			if k == "look" or k == "point":   # сүүдэр нь өөрөө даллаж байна
				foe.visible = true; foe.root.visible = true; foe.root.scale = Vector3.ONE * .01; foe.position = spot - Vector3(0, .05, 0)   # шэйдэрийг нь урьдчилж бэлдэнэ: босоход зогсолт гарахгүй
				man.visible = true; lay(man, P, (S - P).normalized().rotated(.25 * sin(st * 1.7)), 1.45, 1.35); man.material_override.set_shader_parameter("a", .95); man.material_override.set_shader_parameter("wave", 1.0); nod(H, Vector3(16, 0, 0), d)
			elif k == "rise":   # хөлөөс нь салж гулсаад, босож ирнэ
				var u := smoothstep(0.0, .75, t); nod(H, Vector3(0, 0, 0), d); if t < .95: man.visible = true; lay(man, P.lerp(S, u), (S - P).normalized(), 1.45 * (1.0 - .5 * u), 1.35); man.material_override.set_shader_parameter("wave", 1.0 - u); man.material_override.set_shader_parameter("a", .95 * (1.0 - smoothstep(.75, .95, t)))
				foe.position = spot; foe.visible = t > .70; _foe(d, t - .85, 1.15); if t >= .85 and t - d < .85: D.fx.burst(spot + Vector3(0, .1, 0), Vector3.UP, "suuder", 14, 1.6); D.duu.play("burst", .6, .7)
			else:
				foe.visible = true; _foe(d, 9.0, 1.0)
				if k == "draw" and t <= d * 1.5: H.armed = true; H.act("draw"); D.duu.play("draw", .9)
		"back":
			foe.visible = true; H.hand = [0, 0]
			match k:
				"beat", "chest": foe.t = maxf(foe.t, .6); foe.rotation.y = atan2(h.x - spot.x, h.z - spot.z); foe.step(d); foe.melt(0.0, 1.0 if k == "beat" else .75 + .25 * sin(st * 3.0))
				"melt": _melt(d, S, P)
				"take": _take(H)
			if not k in ["beat", "chest", "melt"]: foe.visible = false
			if k != "" and k != "melt" and k != "beat" and k != "chest" and t > .3: H.mat.set_shader_parameter("glow_", 0.0)
func _melt(d: float, S: Vector2, P: Vector2) -> void:   # толгойноос нь доош утаа болж, газрын толбо болоод урсаж Жангарын хөлд нийлнэ
	var u := clampf((t - .15) / 1.45, 0.0, 1.0); foe.visible = u < 1.0; foe.step(d); foe.melt(u, 1.0 - smoothstep(0.0, .2, u)); var v := (P - S).normalized()
	if u > 0.0 and u < 1.0 and int(t / .07) != int((t - d) / .07): D.fx.burst(spot + Vector3(0, maxf(.08, .92 - 1.05 * u), 0), Vector3.UP, "suuder", 7, .8)
	if t >= .15 and t - d < .15: D.duu.play("fog", 1.0, .9)
	if cloth == null: cloth = fold(); add_child(cloth)
	cloth.visible = u > .45; cloth.position = spot + Vector3(0, .01, 0); cloth.rotation.y = atan2(v.x, v.y) + .75; cloth.scale = Vector3.ONE * smoothstep(.45, .85, u)
	var grow := smoothstep(.3, 1.5, t); var head := smoothstep(1.7, 2.5, t); var tail := smoothstep(1.95, 2.8, t); var a := S.lerp(P, tail) - v * .42 * grow; var b := S.lerp(P, head) + v * .42 * grow * (1.0 - .6 * head)
	if t < 2.8 and grow > .02: pool.visible = true; lay(pool, a, v, a.distance_to(b) + .02, .95 * grow * (1.0 - .45 * head)); pool.material_override.set_shader_parameter("a", .97 * (1.0 - smoothstep(2.6, 2.8, t)))
	if t > 1.75 and t < 2.5 and int(t / .1) != int((t - d) / .1): var c := S.lerp(P, head); D.fx.burst(at(c) + Vector3(0, .06, 0), Vector3.UP, "suuder", 4, .5)
	var w := smoothstep(2.4, 3.3, t); if w > .01: man.visible = true; lay(man, P, SUN, 1.3 * w, 1.3); man.material_override.set_shader_parameter("wave", 1.0 - w); man.material_override.set_shader_parameter("a", .95 * smoothstep(2.4, 2.7, t) * (1.0 - smoothstep(3.3, 3.7, t)))
	if t >= 2.5 and t - d < 2.5: _blob(true); D.fx.burst(D.hero.position + Vector3(0, .1, 0), Vector3.UP, "suuder", 16, 1.6); D.duu.play("mirror", 1.0, .8)
func _take(H: Node3D) -> void:   # эвхээстэй хувцсыг газраас авч цүнхэндээ хийнэ
	if cloth == null: return
	if t >= .75 and t - D.get_process_delta_time() < .75 and H.act_name != "take": H.act("take")
	var u := (t - .75) / 1.7; var f: Vector3 = H.position + Basis(Vector3.UP, H.rotation.y) * Vector3(0, 0, .23) + Vector3(0, .45, 0); var g := smoothstep(.42, .62, u); cloth.visible = u < .97
	cloth.position = (spot + Vector3(0, .01, 0)).lerp(f, g); cloth.scale = Vector3.ONE * (1.0 - smoothstep(.84, .97, u))
# эвхээстэй хар хувцас: бөөрөнхий өнцөгт хавтангууд, алтан хөвөө, арьсан бүс. Өнгө нь цэгт
func fold() -> Node3D:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var K := Color(.20, .185, .24); var L := Color(.27, .25, .32); var G := Color(.93, .70, .26); var B := Color(.44, .28, .17)
	for b in [[0, .032, 0, .215, .032, .160, K], [0, .062, 0, .219, .009, .164, G], [.004, .092, -.004, .205, .030, .152, L], [.004, .121, -.004, .209, .008, .156, G], [0, .146, -.006, .196, .026, .142, K], [0, .176, -.010, .150, .012, .108, G], [0, .187, -.010, .138, .012, .096, L], [-.02, .100, 0, .030, .108, .172, B], [-.02, .125, .170, .036, .030, .012, G], [-.02, .125, .178, .020, .015, .010, B]]: _slab(s, Vector3(b[0], b[1], b[2]), Vector3(b[3], b[4], b[5]), b[6])
	var o := Node3D.new(); var q := MeshInstance3D.new(); q.mesh = s.commit(); var m := ShaderMaterial.new(); m.shader = Foe._shader("c1.350", Foe.CODE.replace("GAMMA", "1.350")); var l := ShaderMaterial.new(); l.shader = Foe._shader("line", Foe.LINE); l.set_shader_parameter("w", .0045); m.next_pass = l
	q.material_override = m; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.add_child(q); return o
func _slab(s: SurfaceTool, c: Vector3, h: Vector3, col: Color) -> void:   # супер эллипсоид: булан нь зөөлөн
	var e := .32; var N := 8; var M := 20; var P := []
	for i in N + 1:
		var a := -PI / 2 + PI * i / N; var row := []
		for j in M + 1: var b := TAU * j / M; var v := Vector3(cos(a) * cos(b), sin(a), cos(a) * sin(b)); var p := Vector3(_pw(cos(a), e) * _pw(cos(b), e), _pw(sin(a), e), _pw(cos(a), e) * _pw(sin(b), e)); row.append([c + p * h, (Vector3(_pw(v.x, 2.0 - e), _pw(v.y, 2.0 - e), _pw(v.z, 2.0 - e)) / h).normalized()])
		P.append(row)
	for i in N: for j in M: for k in [[0, 0], [0, 1], [1, 0], [1, 0], [0, 1], [1, 1]]: var z: Array = P[i + k[0]][j + k[1]]; s.set_color(Color(col, 0.0)); s.set_normal(z[1]); s.add_vertex(z[0] * .84)
static func _pw(x: float, e: float) -> float: return signf(x) * pow(absf(x), e)
func _foe(d: float, a: float, l: float) -> void:   # газраас босно
	var u := smoothstep(0.0, l, a); if foe.act != "idle": foe.play("idle")
	foe.step(d); foe.root.visible = u > .01; foe.root.scale = Vector3(1.0 + .4 * (1.0 - u), maxf(.02, u), 1.0 + .4 * (1.0 - u)); foe.flat = 1.0 - u
func view() -> Array:
	var a0 := yaw_to(stand, spot)
	var h: Vector3 = D.hero.position; var a := yaw_to(h, spot); var k: String = L_()[3] if talking() else ""; var m := (h + spot) / 2
	if scene == "rise":
		if k == "look": return [m + Vector3(0, .15, 0), 3.0, a + 118.0, 46.0, 3.0]
		if k == "point": return [h + Vector3(0, .55, 0), 3.3, a + 205.0 + 360.0, 12.0, 3.0]
		if k == "rise": return [m + Vector3(0, .50, 0), 3.7, a + 96.0, 11.0, 3.2]
		return [h + Vector3(0, .72, 0), 2.7, a + 200.0, 7.0, 3.0] if k == "" else [m + Vector3(0, .58, 0), 3.2, a + 90.0, 6.0, 4.0]
	if k == "chest": return [h + Vector3(0, .72, 0), 2.6, a + 28.0, 6.0, 3.0]
	if k == "take": return [spot + Vector3(0, .46, 0), 3.3, a0 + 98.0 * flank, 12.0, 3.0]
	if k == "melt": return [m + Vector3(0, .46, 0), 3.7, a0 + 90.0 * flank, 17.0, 3.0]
	if k == "chest": return [h + Vector3(0, .68, 0).lerp(Vector3(0, .50, 0), .4) + (spot - h) * .16, 3.0, a0 + 52.0 * flank, 7.0, 3.0]
	if k == "cheer": return [h + Vector3(0, .55, 0), 3.6, a0 + 24.0 * flank, 11.0, 3.0]
	return [m + Vector3(0, .45, 0), 3.6, a0 + 90.0 * flank, 13.0, 3.0]
func closed(n: String) -> void:
	leave()
	if n == "rise":   # тулаан: tul3.gd _suuder
		_blob(false); foe.on = true; foe.visible = true; foe.play("idle"); foe.melt(0.0); D.hero.armed = true; D.peace = 0.0; out = true; D.mob = foe; D.f3.touch(foe, false)
	else:
		foe.visible = false; pool.visible = false; man.visible = false; _blob(true); state = "done"; if cloth: cloth.queue_free(); cloth = null
		if not D.bag.have.get("har", 0) and not D.bag.worn.values().has("har"): D.bag._give("har", 1); D.bag.fresh += 1; D.bag.say("har", "Хар сүүдрийн хувцас цүнхэнд орлоо"); D.duu.play("chest", .8)
		D.save.now()
func after(won: bool) -> void:   # tul3.gd _end-ээс
	out = false; foe.on = false
	if not won: foe.visible = false; _blob(true); D.peace = 5.0; return
	state = "done"; _stage_spot(D.hero.position, D.hero.rotation.y); var by: Vector3 = stand - D.hero.position; D.hero.position = stand; D.hero.rotation.y = atan2(spot.x - stand.x, spot.z - stand.z); if pair(): D.munkh.body.position = D.field.solve(D.munkh.body.position + by)
	foe.position = spot; foe.visible = true; foe.fade(0.0); foe.play("die"); foe.t = .6; foe.melt(0.0); D.hero.armed = false; begin("back", BACK if pair() else [BACK[0], BACK[1], BACK[2], BACK[4]])
func skip() -> void: finish()
func _stage_spot(h: Vector3, y: float) -> void:   # тулаан дууссан газрын ойролцоох задгай талбай: бут, чулуу, мод тэр хоёрын дээр ч, камерын өмнө ч байхгүй. stand, spot, flank-ийг олно
	var near: Array = []; var c0 := Vector2(h.x, h.z)
	for v in D.field.veg:
		if v[0] in ["grass", "flower", "reed", "spring", "leaf", "cone"]: continue
		var w: float = {"fern": .38, "fern2": .45, "shroom": .30}.get(v[0], .62)
		for c in v[2]: var b: PackedFloat32Array = v[2][c]; for i in range(0, b.size(), 12): if absf(b[i + 3] - h.x) < 7.0 and absf(b[i + 11] - h.z) < 7.0: near.append([Vector2(b[i + 3], b[i + 11]) - c0, w])
	for q in D.field.solid: if c0.distance_to(q[0]) < 7.5: near.append([q[0] - c0, float(q[1]) + .40])
	var low := INF; stand = h; spot = D.field.solve(h + Vector3(sin(y), 0, cos(y)) * 1.35)
	for g in [Vector2.ZERO, Vector2(1.3, 0), Vector2(-1.3, 0), Vector2(0, 1.3), Vector2(0, -1.3), Vector2(1.8, 1.8), Vector2(-1.8, 1.8), Vector2(1.8, -1.8), Vector2(-1.8, -1.8), Vector2(2.8, 0), Vector2(-2.8, 0), Vector2(0, 2.8), Vector2(0, -2.8)]:
		for i in 12:
			var v := Vector2(sin(y + i * TAU / 12), cos(y + i * TAU / 12)); var P: Vector2 = g; var S: Vector2 = P + v * 1.4; var m: Vector2 = P + v * .7; var s0: float = P.length() * .10 + (.10 if i > 0 else 0.0); var side := [0.0, 0.0]; var n := Vector2(-v.y, v.x)
			for q in near:
				var o: Vector2 = q[0]; s0 += maxf(0.0, q[1] - o.distance_to(S)) * 5.0 + maxf(0.0, q[1] - .10 - o.distance_to(P)) * 5.0; var a: float = (o - m).dot(n); var l: float = absf((o - m).dot(v))
				if absf(a) > .15 and absf(a) < 3.6 and l < 1.05 + q[1] * .5: side[0 if a > 0.0 else 1] += q[1]
			for k in 2:
				if s0 + side[k] >= low: continue
				var hp: Vector3 = D.field.solve(at(c0 + P)); var sp: Vector3 = D.field.solve(at(c0 + S)); var s: float = s0 + side[k] + Vector2(hp.x, hp.z).distance_to(c0 + P) * 6.0 + Vector2(sp.x, sp.z).distance_to(c0 + S) * 6.0 + (absf(hp.y - h.y) + absf(sp.y - hp.y)) * 3.0
				if s < low: low = s; stand = hp; spot = sp; flank = -1.0 if k == 0 else 1.0
