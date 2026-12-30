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
const BACK := [
	["hush", "", {"j": "calm", "m": "wow"}, "bow"],
	["j", "Чи үргэлж миний ард байсан юм байна.", {"j": "smile", "m": "wow"}, "chest"],
	["hush", "", {"j": "wow", "m": "wow"}, "melt"],
	["m", "Сүүдэр чинь буцаад ирлээ! Одоо зөв зүгтээ харж байна.", {"j": "smile", "m": "happy"}, "cheer"]]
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
var tree: Node3D; var bits: Array = []; var man := MeshInstance3D.new(); var tsh := MeshInstance3D.new(); var fixed_ := 0.0

func _ready() -> void:
	var f: Node3D = D.field; var T: Dictionary = f.meshes(); tree = f._prop(T.dead, at(F.NUUTS) - Vector3(0, .03, 0), "dead", f); tree.scale = Vector3(.85, .50, .85); tree.rotation.y = .7; bits.append(tree); f._block(F.NUUTS, .26, 99.0)
	for w in STONES:
		var p: Vector2 = F.NUUTS + w[0]; var s: Node3D = f._prop(T.menhir, at(p), "menhir", f); s.scale = Vector3(.55, .42, .60) * float(w[1]); s.rotation.y = p.x * 3.1; bits.append(s); f._block(p, .24 * float(w[1]), .8 * float(w[1]))
		var q := MeshInstance3D.new(); f.add_child(q); _decal(q, 2.0); lay(q, p, SUN, 1.15 * float(w[1]), .95 * float(w[1])); bits.append(q)
	f.add_child(tsh); _decal(tsh, 1.0); lay(tsh, F.NUUTS, WRONG, LONG, LONG * .85); bits.append(tsh); add_child(man); _decal(man, 0.0); man.visible = false
func _decal(n: MeshInstance3D, k: float) -> void: n.mesh = ImmediateMesh.new(); n.material_override = D._mat(SHAPE); n.material_override.set_shader_parameter("kind", k); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 1.0
func lay(n: MeshInstance3D, p: Vector2, v: Vector2, l: float, w: float) -> void:   # газрын хэлбэрийг дагасан хавтгай сүүдэр: p хөл нь, v зүг, l урт, w өргөн
	var q: ImmediateMesh = n.mesh; v = v.normalized(); var s := Vector2(-v.y, v.x); q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 8: for j in 4: for c in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: var y: float = (i + c[0]) / 8.0; var x: float = (j + c[1]) / 4.0; var o := p + v * l * y + s * w * (x - .5); q.surface_set_uv(Vector2(x, y)); q.surface_add_vertex(Vector3(o.x, F.height(o.x, o.y) + .035, o.y))
	q.surface_end()
func keep() -> Dictionary: return {"state": state, "met": met}
func restore(d: Dictionary) -> void: state = d.get("state", "wait"); met = d.get("met", false); out = false; still = 0.0; if foe: foe.visible = false
func old(_j: Dictionary) -> void: pass
func hushed() -> bool: return still > .9 or on and scene == "rise"   # хөгжим намдана
func free_() -> bool: return idle_() and not D.hero.busy() and D.peace <= 1.0 and D.bag.toast.is_empty() and not D.foes.all.any(func(f): return f.on and f.visible and f.position.distance_to(D.hero.position) < 5.0)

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
	foe.position = spot; foe.home = spot; foe.goal = spot; foe.rotation.y = atan2(h.x - spot.x, h.z - spot.z); foe.lift = 0.0; foe.play("under"); foe._veil(0.0); foe.fade(0.0); foe.visible = false
	if met: begin("rise", [RISE[2], RISE[4]])
	else: begin("rise", RISE if pair() else [RISE[0], RISE[2], RISE[3], RISE[4]])
	met = true; D.duu.play("fog", .9, .8)
func started(_l: Array) -> void: quiet = {"look": 2.0, "rise": 2.5, "draw": 1.0, "bow": 3.9, "melt": 3.0}.get(L_()[3], 1.9)
func stage(d: float) -> void:
	var H: Node3D = D.hero; var M: Node3D = D.munkh.body; var k: String = L_()[3] if talking() else ""; H.vel = 0.0; H.turn = 0.0; var h: Vector3 = H.position; var P := Vector2(h.x, h.z); var S := Vector2(spot.x, spot.z)
	if pair(): var side_ := (h - spot).normalized(); go(M, D.field.solve(h + side_ * .75 + side_.cross(Vector3.UP) * .55), yaw_to(M.position, spot), d, 2.2)
	go(H, h, yaw_to(h, spot), d, 1.0); man.visible = false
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
			if k == "melt":
				var u := smoothstep(.1, .9, t); _melt(d, u); foe.visible = u < 1.0; var w := smoothstep(.95, 1.9, t)
				if t > .85 and t < 2.3: man.visible = true; lay(man, S.lerp(P, w), (S - P).normalized().rotated(wrapf(SUN.angle() - (S - P).angle(), -PI, PI) * smoothstep(1.7, 2.2, t)), 1.3, 1.3); man.material_override.set_shader_parameter("wave", 0.0); man.material_override.set_shader_parameter("a", .95 * smoothstep(.85, 1.0, t) * (1.0 - smoothstep(2.1, 2.3, t)))
				if t >= 1.9 and t - d < 1.9: _blob(true); D.fx.burst(h + Vector3(0, .1, 0), Vector3.UP, "suuder", 16, 1.6); D.duu.play("mirror", 1.0, .8); jolt_ = 1.0
				H.mat.set_shader_parameter("glow_", 0.0); jolt_ = maxf(0.0, jolt_ - d * 1.5)
			elif not talking() or line > 2: foe.visible = false
			else: foe.t = maxf(foe.t, .6); foe.rotation.y = atan2(h.x - spot.x, h.z - spot.z); _bare(d, k)
func _bare(d: float, k: String) -> void:   # харанхуй нь хуурч, хар хувцас нь анх удаа ил гарна; дараа нь бөхийнө
	foe.step(d); if k != "bow": foe._veil(1.0); return
	foe._veil(clampf((t - .7) / 1.4, 0.0, 1.0)); foe.body.tip = Vector3(22.0 * smoothstep(2.3, 2.9, t) * (1.0 - smoothstep(3.3, 3.8, t)), 0, 0); foe.body.face.mood = "angry" if t < 1.4 else "calm"
	if t > .7 and t < 1.9 and int(t / .16) != int((t - d) / .16): D.fx.burst(spot + Vector3(0, .1 + .9 * (t - .7), 0), Vector3.UP, "suuder", 6, 1.3)
	if t >= .7 and t - d < .7: D.duu.play("fog", .9, 1.2)
	if t >= 1.9 and t - d < 1.9: D.duu.play("mirror", .9, 1.1)
var jolt_ := 0.0
func _foe(d: float, a: float, l: float) -> void:   # газраас босно
	var u := smoothstep(0.0, l, a); if foe.act != "idle": foe.play("idle")
	foe.step(d); foe.root.visible = u > .01; foe.root.scale = Vector3(1.0 + .4 * (1.0 - u), maxf(.02, u), 1.0 + .4 * (1.0 - u)); foe.flat = 1.0 - u
func _melt(d: float, u: float) -> void: foe.step(d); foe._veil(1.0 - u); foe.root.scale = Vector3(1.0 + .4 * u, maxf(.02, 1.0 - u), 1.0 + .4 * u); foe.flat = u
func view() -> Array:
	var h: Vector3 = D.hero.position; var a := yaw_to(h, spot); var k: String = L_()[3] if talking() else ""; var m := (h + spot) / 2
	if scene == "rise":
		if k == "look": return [m + Vector3(0, .15, 0), 3.0, a + 118.0, 46.0, 3.0]
		if k == "point": return [h + Vector3(0, .55, 0), 3.3, a + 205.0 + 360.0, 12.0, 3.0]
		if k == "rise": return [m + Vector3(0, .50, 0), 3.7, a + 96.0, 11.0, 3.2]
		return [h + Vector3(0, .72, 0), 2.7, a + 200.0, 7.0, 3.0] if k == "" else [m + Vector3(0, .58, 0), 3.2, a + 90.0, 6.0, 4.0]
	if k == "chest": return [h + Vector3(0, .72, 0), 2.6, a + 28.0, 6.0, 3.0]
	if k == "cheer": return [h + Vector3(0, .55, 0), 3.6, a + 20.0, 11.0, 3.0]
	return [m + Vector3(0, .45, 0), 3.7, a + 90.0, 13.0, 3.0]
func closed(n: String) -> void:
	leave()
	if n == "rise":   # тулаан: tul3.gd _suuder
		_blob(false); foe.on = true; foe.visible = true; foe.play("idle"); foe._veil(0.0); D.hero.armed = true; D.peace = 0.0; out = true; D.mob = foe; D.f3.touch(foe, false)
	else:
		foe.visible = false; _blob(true); state = "done"; if not D.bag.have.get("har", 0) and not D.bag.worn.values().has("har"): D.bag._give("har", 1); D.bag.fresh += 1; D.bag.say("har", "Хар сүүдрийн хувцас цүнхэнд орлоо"); D.duu.play("chest", .8)
		D.save.now()
func after(won: bool) -> void:   # tul3.gd _end-ээс
	out = false; foe.on = false
	if not won: foe.visible = false; _blob(true); D.peace = 5.0; return
	state = "done"; spot = D.field.solve(D.hero.position + Basis(Vector3.UP, D.hero.rotation.y) * Vector3(0, 0, 1.35)); foe.position = spot; foe.visible = true; foe.fade(0.0); foe.play("die"); foe.t = .6; foe._veil(0.0); foe.body.face.mood = "angry"; D.hero.armed = false; begin("back", BACK if pair() else BACK.slice(0, 3))
func skip() -> void: finish()
