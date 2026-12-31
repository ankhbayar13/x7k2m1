# Бүх дайсан: тоо, нэр, газрын зураг дээр тэнүүчлэх, хөөх, тулаан, анхааруулга, шидсэн зүйлс, боссын самбар. D = demo.gd
# Нэг дайсны өөрийн ухаан, поз нь foe_<төрөл>.gd-д.
extends Node3D
const Arena := preload("res://arena.gd")
const Ehlel := preload("res://ehlel.gd")
const Foe := preload("res://foe.gd")
const MAKE := {"navch": preload("res://foe_navch.gd"), "yast": preload("res://foe_yast.gd"), "ervee": preload("res://foe_ervee.gd"), "mogoi": preload("res://foe_mogoi.gd"), "hojuul": preload("res://foe_hojuul.gd"), "aalz": preload("res://foe_aalz.gd"), "heree": preload("res://foe_heree.gd"), "melhii": preload("res://foe_melhii.gd"), "boss": preload("res://foe_boss.gd"), "avarga": preload("res://foe_avarga.gd"), "suuder": preload("res://foe_suuder.gd")}
# **Бүх нэр, тоо түр.** hp амь; dmg цохилт бүрийн хор; wind анхааруулах хугацаа (сек); fast хурд; rest цохиулах зай (сек); see харах зай; run хөөх хурд; tall цусны зурвасын өндөр; reach Жангарын сэлэм хүрэх зай; again дахин гарах хугацаа
const DATA := {
	"navch": {"name": "Навчин шулмас", "hp": 64, "dmg": [15, 11], "wind": [0.60, 0.55], "see": 3.1, "run": 1.5, "tall": 0.86, "reach": 1.08, "again": 240.0},
	"yast": {"name": "Чулуун яст", "hp": 72, "dmg": [16], "wind": [0.70], "fast": 4.3, "rest": 2.1, "see": 2.7, "run": 1.1, "tall": 0.74, "reach": 1.12, "again": 240.0},
	"ervee": {"name": "Шөнийн эрвээхэй", "hp": 48, "dmg": [10, 14], "wind": [0.75, 0.65], "fast": 3.3, "rest": 1.6, "see": 3.4, "run": 1.6, "tall": 0.84, "reach": 1.10, "again": 240.0},
	"mogoi": {"name": "Мөөгөн могой", "hp": 64, "dmg": [16, 12], "wind": [0.62, 0.60], "fast": 2.3, "rest": 1.6, "see": 2.8, "run": 1.2, "tall": 0.96, "reach": 1.08, "again": 240.0},
	# сахиулын нутгийнх: зөвхөн араас харсан тулаанд (tul3.gd)
	"hojuul": {"name": "Хожуул мангас", "hp": 90, "dmg": [19, 21], "wind": [0.70, 0.85], "rest": 1.25, "see": 2.0, "run": 0.0, "tall": 0.98, "reach": 1.10, "again": 240.0},
	"aalz": {"name": "Аалзан шулмас", "hp": 80, "dmg": [5, 20], "wind": [0.80, 0.85], "rest": 1.2, "see": 3.0, "run": 1.3, "tall": 0.86, "reach": 1.10, "again": 240.0},
	"heree": {"name": "Хар хэрээ", "hp": 70, "dmg": [19, 12], "wind": [0.85, 0.70], "rest": 1.7, "see": 3.2, "run": 1.6, "tall": 0.88, "reach": 1.10, "again": 240.0},
	"melhii": {"name": "Намгийн мэлхий", "hp": 94, "dmg": [21, 13, 15], "wind": [0.90, 0.75], "rest": 1.25, "see": 2.8, "run": 1.1, "tall": 0.82, "reach": 1.10, "again": 240.0},
	# босс: dmg = буулгах, хамах, савах, үсрэх, давалгаа; stage = амь энэ хувьд хүрэхэд уурлана; haste = анхааруулгыг хэдээр үржих; cool = цохилт хоорондын зай, walk = алхах хурд (шат бүрт)
	"suuder": {"name": "Жангарын сүүдэр", "hp": 330, "dmg": [32, 28, 38, 32], "wind": [0.62, 0.62], "rest": 1.0, "see": 3.0, "run": 1.4, "tall": 1.12, "reach": 1.10, "again": 1e9},   # нууц: nuuts.gd. Хор: хатгах, эргэх, үсэрч буулгах, газраас гарах
	"boss": {"name": "Урт цагаан мангас", "hp": 400, "dmg": [29, 21, 21, 27, 14], "wind": [1.00, 0.85, 0.85, 0.85], "fast": 3.4, "rest": 1.5, "reach": 2.25, "stage": [0.65, 0.32], "haste": [1.0, 0.86, 0.74], "cool": [0.9, 0.6, 0.35], "walk": [0.75, 0.95, 1.15], "see": 1.75, "run": 0.0, "tall": 2.55, "again": 0.0},
	# Ойн аварга (сүүлийн босс): dmg = буулгах, газар дэлдэх + давалгаа, үндэс, савах, ороосон үндсийн шахалт; still = исгэрээнд зогсох хугацаа; stage[1]-д 3-р үе: зөвхөн зангилаа, KNOTS удаа
	"avarga": {"name": "Ойн аварга", "hp": 550, "dmg": [36, 26, 28, 28, 8], "wind": [1.05, 0.90, 0.95, 0.90], "fast": 3.2, "rest": 1.5, "reach": 2.35, "stage": [0.62, 0.30], "haste": [1.0, 0.80, 0.86], "cool": [0.9, 0.45, 0.9], "walk": [0.60, 0.95, 0.70], "still": 4.2, "see": 2.7, "run": 0.0, "tall": 3.35, "again": 0.0}}
const ORDER := ["navch", "yast", "ervee", "mogoi"]   # MOB_SPOTS-ын дарааллаар ээлжилнэ
const HALF_BOSS := 4.0
const HALF_AVARGA := 4.6
var D: Node; var all: Array = []; var clock := 0.0
# тулаан
var dx := 0.0; var ad := 0.0; var s := 1.0; var tv := 0.0; var vx := 0.0; var cool := 1.0; var row := 0; var glide := false; var half := Arena.HALF; var quake := 0.0; var call := ["", 9.0]; var told := 0.0
var shots: Array = []; var bits: Array = []; var tip: Array = []   # шидсэн зүйлс: {n, x, y, v, dmg, kind, t}; тоос чулуу; шийдмийн мөр
var zone := MeshInstance3D.new(); var spotm := MeshInstance3D.new(); var arc := MeshInstance3D.new(); var stuff := {}; var rings: Array = []
var bound := 0                          # Ойн аваргын үндэс Жангарыг ороосон: товчийг ийм олон дарж тасална

func _ready() -> void:
	var F: Script = D.Field; var c: Dictionary = F.get_script_constant_map(); var L: Array = c.get("MOB_SPOTS", [Vector2(-3.0, 1.6)])
	for i in L.size(): if Ehlel.GUARDS.all(func(g): return g.at.distance_to(L[i]) > 2.5): _add(ORDER[i % ORDER.size()], L[i])   # замын мангастай нэг газар давхар тэнүүчлэхгүй
	for w in Ehlel.ROAM: _add(w[0], w[1])
	for i in 2: _add(Ehlel.FIRST.kinds[i], Ehlel.FIRST.at[i]); all[-1].guard = "first"   # ehlel.gd: эхний, замын заавал ялах мангасууд
	for g in Ehlel.GUARDS + Ehlel.EXTRA: for k in g.kinds: _add(k, g.at); all[-1].guard = g.id
	_add("boss", c.get("BOSS_SPOT", Vector2(0, 5))); _add("avarga", c.get("AVARGA_SPOT", Vector2(0, 9)))
	for n in ["zuil", "avzuil"]:
		var g: Node3D = load("res://env/%s.glb" % n).instantiate(); for m in g.find_children("*", "MeshInstance3D", true, false): stuff[String(m.name)] = m.mesh
		g.free()
	cone.mesh = ImmediateMesh.new(); cone.visible = false; cone.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); cone.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; void fragment(){ ALBEDO = COLOR.rgb; ALPHA = COLOR.a; }"); add_child(cone)
	for w in [[zone, "vec2 q = abs(UV - .5) * 2.; float e = max(q.x, q.y); float a = .16 + .30 * step(UV.x, f) + .45 * smoothstep(.93, .97, e); a *= 1. - smoothstep(.985, 1., e);"], [spotm, "float e = length(UV - .5) * 2.; float a = .16 + .30 * step(e, f) + .5 * smoothstep(.88, .92, e); a *= 1. - smoothstep(.97, 1., e);"]]:
		var p := PlaneMesh.new(); p.size = Vector2.ONE; w[0].mesh = p; w[0].visible = false; w[0].material_override = D._mat("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; uniform float f = 0.; void fragment(){ %s ALBEDO = vec3(.95, .10, .05); ALPHA = a; }" % w[1]); add_child(w[0])
	arc.mesh = ImmediateMesh.new(); arc.material_override = D._mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; void fragment(){ ALBEDO = vec3(1., .86, .66); ALPHA = COLOR.a * smoothstep(0., .6, UV.y) * .42; }"); arc.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); add_child(arc)
	for b in all.filter(func(f): return f.big):
		var r := MeshInstance3D.new(); var q := PlaneMesh.new(); q.size = Vector2(4.4, 4.4) * (1.3 if b.kind == "avarga" else 1.0); r.mesh = q; r.material_override = D._mat("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never; void fragment(){ vec2 p = UV - .5; float e = length(p) * 2.; float n = fract(atan(p.y, p.x) / 6.28318 * 18. + TIME * .12); float a = smoothstep(.92, .94, e) * (1. - smoothstep(.97, .99, e)) + smoothstep(.80, .82, e) * (1. - smoothstep(.87, .89, e)) * step(.45, n) + .16 * smoothstep(.2, .9, e) * (1. - smoothstep(.97, .99, e)); ALBEDO = vec3(.80, .05, .04); ALPHA = clamp(a, 0., 1.) * .8; }"); r.position = b.position + Vector3(0, 0.05, 0); add_child(r); rings.append(r); b.set_meta("ring", r)
func _add(k: String, at: Vector2) -> void:
	var f: Node3D = MAKE[k].new(); add_child(f); f.home = D.field.solve(Vector3(at.x, 0, at.y)) if k != "avarga" else Vector3(at.x, D.Field.base(at.x, at.y), at.y); f.position = f.home; f.goal = f.home; all.append(f)
func avarga() -> Node3D: return all[-1]
func keep() -> Dictionary: return {"boss": all[-2].on, "calm": all[-1].calm}   # жижиг мангасууд үүрнээсээ шинээр эхэлнэ
func restore(d: Dictionary) -> void:
	if d.get("calm", false): all[-1].settle(true)
	if not d.get("boss", true): all[-2].on = false; all[-2].wait = 1e9; all[-2].visible = false
	show_all(true)
func boss() -> Node3D:   # ойрын босс
	var a: Node3D = all[-1]; var b: Node3D = all[-2]; var h: Vector3 = D.hero.position; return a if a.home.distance_to(h) < b.home.distance_to(h) else b
func data(k: String) -> Dictionary: return DATA[k]
func hero() -> Node3D: return D.hero
func left() -> float: return D.mhp / float(DATA[D.mob.kind].hp)
func show_all(v: bool) -> void:
	for f in all: f.visible = v and f.on and (not D.fight or f == D.mob)
	for f in all: if f.big: f.get_meta("ring").visible = v and f.on and not f.calm and not D.fight

# ---- газрын зураг: тэнүүчилнэ, харвал хөөнө. Босс байрандаа хүлээнэ
func roam(d: float) -> void:
	clock += d; told = maxf(0.0, told - d); _pebble(d); _cone(d); var h: Node3D = D.hero; var see_ok: bool = D.peace <= 0.0 and D.spot.is_empty() and h.act_name != "vault" and D.Field.level(h.position.x, h.position.z) == 0
	for f in all:
		var to: Vector3 = h.position - f.position; to.y = 0.0; var far := to.length(); if far > 40.0 and f.on and not f.visible: continue
		if f.hid: f.visible = false; continue   # навчинд нуугдсан (ehlel.gd _lurk)
		if f.guard == "" and not f.big and not D.ehlel.fought: f.visible = false; continue   # анхны тулаанаас өмнө бусад мангас гарахгүй
		if not f.on:
			f.wait -= d; if f.wait <= 0.0 and h.position.distance_to(f.home) > 4.0: f.on = true; f.position = f.home; f.lift = 0.0; f.play("idle"); show_all(true)
			continue
		var veiled: bool = f.kind == "boss" and not D.saga.greeted and D.munkh.state == "follow"; if f.kind == "boss": f.vanish = 1.0 if veiled else 0.0   # анх уулзахаас өмнө манан дотор нуугдмал (saga.gd)
		var near := far < 15.0 and not veiled; if f.visible != near: f.visible = near; if f.big: f.get_meta("ring").visible = near and not f.calm
		if not near and not (veiled and far < 15.0): continue
		if D.trans >= 0.0 or f.dig: f.step(d); continue
		if f.big: _guard(f, d, to, far)
		else: _wander(f, d, to, far, see_ok)
		if D.trans >= 0.0 or D.peace > 0.0 or not D.spot.is_empty() or absf(h.position.y + h.lift - f.position.y) > 0.6: continue
		var g: float = h.act_t / h.LEN[h.act_name] if h.busy() else 0.0; var big: bool = f.big
		if big and (not f.keen or f.calm): continue
		if f.kind == "avarga" and D.munkh.state != "follow":   # исгэрээгүй бол ялах аргагүй: эхлээд Мөнхтэй уулзана
			if far < DATA.avarga.see and told <= 0.0: told = 7.0; D.bag.say("", "Эндээс цааш Мөнхгүй явж болохгүй")
			continue
		if not veiled and D.DMG.has(h.act_name) and g > 0.3 and g < 0.6 and far < (1.9 if f.kind == "boss" else 1.05) and not f.kind == "avarga" and h.global_basis.z.dot(to.normalized()) < -0.3: f.flash = 1.0; D.sparks.append([f.position + Vector3(0, 0.4, 0), 0.0]); D.mob = f; D.f3.sneak = f.mind != "!" and not f.act in ["alert", "run"] and f.global_basis.z.dot(to.normalized()) < 0.1; D.f3.touch(f, true); return   # түрүүлж цохивол давуутай эхэлнэ
		elif far < ((3.5 if veiled else DATA[f.kind].see) if big else f.touch_):
			if big and D.saga.meet(f): return   # анх удаа: тулааны өмнөх яриа
			D.mob = f; D.f3.caught = not big and f.act == "run" and h.global_basis.z.dot(to.normalized()) > 0.35; D.f3.touch(f, false)
			if big: f.play("roar")
			return   # энэ кадрт бусад мангасыг дахин ил гаргахгүй
func _guard(f: Node3D, d: float, to: Vector3, far: float) -> void:
	if far > DATA[f.kind].see + 1.4: f.keen = true   # босс зугтсаны дараа буцаж ирэхгүй
	f.vel = 0.0
	if f.kind == "avarga" and not D.saga.met:   # анх уулзтал мод шиг зогсоно (saga.gd "meet")
		if f.act != "tree": f.play("tree"); f.rotation.y = D.saga.LURK; f.face("sleep"); f.snap()
		f.get_meta("ring").visible = false; f.step(d); return
	if far < 7.0: f.rotation.y = lerp_angle(f.rotation.y, atan2(to.x, to.z), 1.0 - exp(-d * 2.5))
	f.step(d)
# ---- мэдрэхүй: урдаа л харна, гүйхийг холоос, алхахыг ойроос сонсоно; суугаад удаан, юмны ард явбал анзаарахгүй. «?» очиж шалгана, «!» хөөнө
const HEAR := [0.45, 1.9, 4.4]       # **Түр**: мөлхөх, алхах, гүйх чимээ хэр хол сонсогдох (м)
const FACE := 0.50                   # харах өнцгийн хагас: cos
func _loud() -> float:
	var h: Node3D = D.hero; var v: float = Vector2(D.v.x, D.v.z).length(); if D.DMG.has(h.act_name) or h.act_name == "power": return 4.0
	if h.act_name in ["roll", "flip"]: return 3.0
	return 0.0 if v < 0.12 else (HEAR[0] if D.low else (HEAR[1] if v < 1.3 else HEAR[2]))
func _hid(a: Vector3, b: Vector3) -> bool:   # хооронд нь мод, чулуу байна уу
	var p := Vector2(a.x, a.z); var q := Vector2(b.x, b.z); var hi: float = maxf(a.y, b.y) + (0.34 if D.low else 0.75)
	for w in D.field.solid: if w[2] > hi and w[1] > 0.12 and absf(w[0].x - p.x) < 7.0 and absf(w[0].y - p.y) < 7.0: if Geometry2D.get_closest_point_to_segment(w[0], p, q).distance_to(w[0]) < w[1] and w[0].distance_to(p) > w[1] + 0.05: return true
	return false
func sight(f: Node3D) -> float: return float(DATA[f.kind].see) * (1.25 if f.guard == "" else 1.4) * (0.50 if D.low else 1.0)
func _sense(f: Node3D, d: float, to: Vector3, far: float) -> void:
	var h: Vector3 = D.hero.position; f.gazed -= d
	if f.gazed <= 0.0: f.gazed = 0.12; var n: Vector3 = to / maxf(far, 0.01); f.seen_ = far < sight(f) and (f.global_basis.z.dot(n) > FACE or far < 0.8 and not D.low) and not _hid(f.position, h)
	if f.seen_: f.sus = minf(1.0, f.sus + d * lerpf(4.0, 1.1, far / sight(f))); f.heard = h
	elif far < _loud(): f.sus = minf(maxf(f.sus, 0.75), f.sus + d * 1.8); f.heard = h
	else: f.sus = maxf(0.0, f.sus - d * 0.22)
func _wander(f: Node3D, d: float, to: Vector3, far: float, see_ok: bool) -> void:
	if f.still: f.step(d); return
	var W: Dictionary = DATA[f.kind]; var v := Vector3.ZERO; var ok_: bool = see_ok and h_flat(f); if ok_: _sense(f, d, to, far)
	else: f.sus = maxf(0.0, f.sus - d); f.seen_ = false
	match f.act:
		"alert": if f.t > 0.5: f.play("run"); f.mind = "!"
		"run":
			if f.seen_: f.lost = 0.0
			else: f.lost += d
			if not see_ok or f.position.distance_to(f.home) > 7.0: f.play("idle"); f.goal = f.home; f.mind = ""; f.sus = 0.0
			elif f.lost > 1.8 and far > 1.2: f.play("walk"); f.mind = "?"; f.sus = 0.5; f.goal = f.heard   # алдчихлаа: сүүлд харсан газрыг нь шалгана
			else: v = to.normalized() * W.run
		_:
			if ok_ and f.sus >= 1.0: f.play("alert"); f.lost = 0.0; f.mind = "!"; D.nums.append([f.position + Vector3(0, W.tall + 0.1, 0), "!", 0.0, Color(1, 0.35, 0.2), 40])
			else:
				if f.sus > 0.45:
					if f.mind != "?": f.play("idle"); f.mind = "?"
					if not "?" in D.garalt.seen and D.zaa.has("duck"): D.garalt.seen.append("?"); D.bag.say("", "Мангас чимээ сонслоо. Суугаад удаан ойртвол анзаарахгүй")
					if f.sus > 0.6 or f.t < d * 1.5: f.goal = f.position + (f.heard - f.position).limit_length(4.0)
				var g: Vector3 = f.goal - f.position; g.y = 0.0; var look_: bool = f.mind == "?"
				if g.length() < (0.25 if not look_ else 0.5):
					if f.act != "idle": f.play("idle")
				elif f.act != "walk" and (not look_ or f.t > 0.45): f.play("walk")
				if f.act == "walk": v = g.normalized() * (0.5 if not look_ else 0.85)
				if look_ and f.act == "idle":
					if g.length() > 0.5: f.rotation.y = lerp_angle(f.rotation.y, atan2(g.x, g.z), 1.0 - exp(-d * 7.0))   # чимээ рүү эргэнэ
					else:
						f.rotation.y += sin(f.t * 2.2) * 1.5 * d; if f.t > 2.4: f.mind = ""; f.sus = 0.0; f.goal = f.home; f.t = 0.0
				elif not look_ and (f.act == "idle" and f.t > 1.6 or f.t > 6.0): f.goal = f.home + Vector3(randf_range(-1.3, 1.3), 0, randf_range(-1.1, 1.1)); f.t = 0.0
	f.run = f.run.move_toward(v, d * 7.0); f.position = D.field.move(f.position + f.run * d, 0.0); f.vel = f.run.length()
	if f.run.length() > 0.1 or f.act == "alert": f.rotation.y = lerp_angle(f.rotation.y, atan2(f.run.x, f.run.z) if f.act != "alert" else atan2(to.x, to.z), 1.0 - exp(-d * 10.0))
	f.step(d)
# ---- Мөнхийн чулуу: суугаад ойртоход «Чулуу» товч гарна, өөр тийш шидэж сатааруулна (garalt.gd use)
var pebble := {}; var idle_ := 0.0   # нисэж буй чулуу; дахин шидэх хүртэл
func prey() -> Node3D:   # анзаараагүй ойрын мангас
	var best := 7.5; var out: Node3D = null; for f in all: if f.on and f.visible and not f.big and not f.still and not f.dig and f.mind != "!" and not f.act in ["alert", "run"]: var l: float = f.position.distance_to(D.hero.position); if l < best: best = l; out = f
	return out
func can_lure() -> bool: return D.low and idle_ <= 0.0 and pebble.is_empty() and D.munkh.state == "follow" and prey() != null
func lure() -> void:
	var f := prey(); if f == null: return
	idle_ = 5.0; var a: Vector3 = (f.position - D.hero.position) * Vector3(1, 0, 1); a = a.normalized(); var p: Vector3 = f.position; for w in [55.0, -55.0, 100.0, -100.0, 0.0]: p = f.position + a.rotated(Vector3.UP, deg_to_rad(w)) * 2.8; if D.field.solve(p).distance_to(p) < 0.4: break
	p = D.field.solve(p); p.y = D.Field.height(p.x, p.z); var b: Vector3 = D.munkh.body.position + Vector3(0, .55, 0); pebble = {"n": _thing("stone", b, 1.1), "a": b, "b": p, "t": 0.0}; D.duu.play("sling", .8)
func _pebble(d: float) -> void:
	idle_ = maxf(0.0, idle_ - d); if pebble.is_empty(): return
	pebble.t += d; var q: float = pebble.t / .55; pebble.n.position = (pebble.a as Vector3).lerp(pebble.b, q) + Vector3(0, 1.3 * sin(q * PI), 0); if q < 1.0: return
	D.fx.dust(pebble.b, 5, .9, 3); D.duu.play("chop", .8, 1.2)
	for f in all: if f.on and f.visible and not f.big and not f.still and f.mind != "!" and f.position.distance_to(pebble.b) < 5.0: f.mind = "?"; f.sus = .55; f.heard = pebble.b; f.goal = pebble.b; f.play("idle"); f.t = 0.0
	pebble.n.queue_free(); pebble = {}
# суусан үед ойрын мангасын харах талбай газарт бүдэг харагдана
var cone := MeshInstance3D.new(); var cone_a := 0.0; var ahead_ := Vector3.ZERO   # cone_a: сэм мөлхөж буй 0..1, камер холдож мангас руу хазайна (demo.gd _camera)
func _cone(d: float) -> void:
	var f := prey() if D.low and D.trans < 0.0 and D.quest.free_() else null; cone_a = move_toward(cone_a, 1.0 if f else 0.0, d * 4.0); cone.visible = cone_a > .01
	if f == null: return
	ahead_ = ahead_.lerp(((f.position - D.hero.position) * Vector3(1, 0, 1)).limit_length(5.0) * 0.38, 1.0 - exp(-d * 3.0))
	var q: ImmediateMesh = cone.mesh; q.clear_surfaces(); q.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var a: float = f.rotation.y; var r := sight(f); var c := Color(1.0, lerpf(.86, .30, f.sus), lerpf(.45, .15, f.sus)); var V := func(u: float, e: float) -> void: var b := a - acos(FACE) + 2.0 * acos(FACE) * u; var x: float = f.position.x + sin(b) * e * r; var z: float = f.position.z + cos(b) * e * r; q.surface_set_color(Color(c, cone_a * lerpf(.34, .05, e))); q.surface_add_vertex(Vector3(x, D.Field.height(x, z) + .05, z))
	for i in 14: for j in 4: for w in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: V.call((i + w[0]) / 14.0, lerpf(.08, 1.0, (j + w[1]) / 4.0))
	q.surface_end()
func h_flat(f: Node3D) -> bool: return absf(D.hero.position.y - f.position.y) < 1.2

# ---- тулааны эхлэл, төгсгөл
func begin() -> void:
	var m: Node3D = D.mob; var big: bool = m.big; var av: bool = m.kind == "avarga"; half = HALF_AVARGA if av else (HALF_BOSS if big else Arena.HALF); bound = 0; show_all(false); m.visible = true; m.position = Vector3(1.9 if av else (1.5 if big else 1.05), 0, 0); D.hero.position.x = -2.5 if av else (-2.2 if big else -1.35); m.lift = 0.0; m.run = Vector3.ZERO; s = -1.0; m.rotation.y = facing(); m.play("roar" if big else "idle"); D.mhp = float(DATA[m.kind].hp); cool = 1.0; vx = 0.0; row = 0; call = ["", 9.0]; quake = 0.0; tip.clear()
	if av: m.fresh(); call_out("Ойн аварга!")
	elif big: m.stage = 0; m.vanish = 0.0; call_out("Боссын тулаан")
	if m.kind == "ervee": m.lift = m.HIGH; m.spat = 0
func finish(won: bool) -> void:
	var m: Node3D = D.mob; clear(); m.on = not won; m.wait = DATA[m.kind].again if m.kind != "boss" else 1e9; m.position = m.home; m.goal = m.home; m.lift = 0.0; m.play("idle"); bound = 0
	if m.big: m.keen = false; m.stage = 0
	if m.kind == "boss": m.vanish = 0.0
	elif m.kind == "avarga": m.settle(won)
	show_all(true)
func clear() -> void:
	for w in shots + bits: w.n.queue_free()
	shots.clear(); bits.clear(); tip.clear(); (arc.mesh as ImmediateMesh).clear_surfaces(); zone.visible = false; spotm.visible = false; quake = 0.0
func facing() -> float: return s * deg_to_rad(68.0 if D.mob.kind == "boss" else (52.0 if D.mob.kind == "ervee" else 80.0))   # камер руу бага зэрэг эргэж, царай нь харагдана

# ---- тулаан
func open_to(way: String, need := 0.35) -> bool:   # Жангар энэ цохилтод өртөх үү
	var h: Node3D = D.hero; if h.act_name in ["roll", "hop"] and h.act_t < h.LEN[h.act_name] * 0.75 or h.act_name in ["hurt", "down"] or D.power.guard > 0.0 or D.zaa.safe > 0.0: return false
	return h.duck <= 0.6 if way == "duck" else (h.lift < need if way == "jump" else true)
func strike(n: int) -> void: D._hurt_hero(n)
func shake(a: float) -> void: quake = maxf(quake, a)
func jolt() -> Vector3: return Vector3(sin(clock * 71.0), sin(clock * 93.0 + 1.0), 0) * quake * 0.05 * float(D.quiver())
func call_out(t: String) -> void: call = [t, 0.0]
func mark(x0: float, x1: float, f: float) -> void: zone.visible = true; zone.scale = Vector3(absf(x1 - x0), 1, 0.62); zone.position = Vector3((x0 + x1) / 2, 0.03, 0); zone.rotation.y = 0.0 if x1 > x0 else PI; zone.material_override.set_shader_parameter("f", clampf(f, 0.0, 1.0))
func ring(x: float, r: float, f: float) -> void: spotm.visible = true; spotm.scale = Vector3(r * 2.0, 1, r * 1.1); spotm.position = Vector3(x, 0.03, 0); spotm.material_override.set_shader_parameter("f", clampf(f, 0.0, 1.0))
func _thing(k: String, p: Vector3, z := 1.0) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = stuff[k]; n.material_override = all[0].mat if k != "orb" else all[0].bare; n.position = p; n.scale = Vector3.ONE * z; add_child(n); return n
func shot(k: String, x: float, y: float, v: float, n: int) -> void:
	var w := {"n": _thing(k, Vector3(x, y, 0)), "x": x, "y": y, "v": v, "dmg": n, "kind": k, "t": 0.0}; shots.append(w)
	if v < 0.0: w.n.rotation.y = PI
func dust(x: float, z := 0.0) -> void: for i in 9: bits.append({"n": _thing("stone", Vector3(x, 0.05, z), randf_range(0.6, 1.5)), "v": Vector3(randf_range(-1.6, 1.6), randf_range(1.6, 3.4), randf_range(-0.9, 0.9)), "t": 0.0})
func hurt_mob(n: int, push: float, how := "hit1") -> void:
	var m: Node3D = D.mob; if m.kind == "avarga" and m.take(self): return
	var soft: float = 1.0 if m.act == "stun" else m.soft(); if soft <= 0.0: return
	n = maxi(1, roundi(n * soft)); D.mhp = maxf(0.0 if m.kind != "avarga" else 1.0, D.mhp - n); m.flash = 1.0; row += 1; var big: bool = m.big; var S: Dictionary = D.STRIKE.get(how, D.STRIKE.hit1); m.struck(S.force if soft >= 1.0 else 0, S.side); var hv: bool = S.force == 2 and soft >= 1.0; var y: float = 1.35 if big else 0.85 + m.lift; if not big: vx = push * (-s if s != 0.0 else 1.0) * (0.3 if soft < 1.0 else 1.0)
	D.nums.append([m.position + Vector3(-0.3 * -s if big else 0.0, y, 0), str(n) if soft >= 1.0 else "%d хатуу" % n, 0.0, D.YELLOW if soft >= 1.0 else Color(0.75, 0.75, 0.78), 36 if hv else 26]); var sp: Vector3 = m.position + Vector3(s * (0.42 if big else 0.12), (0.62 if big else 0.38) + (m.lift if not big else D.hero.lift * 0.6), 0.3); D.sparks.append([sp, 0.0, S.force, S.cut * Vector2(-s, 1.0)]); D.fx.burst(sp, Vector3(-s, 0, 0.3), m.kind, 5 + 4 * S.force, 1.3 + 0.5 * S.force)
	if D.mhp <= 0.0: D.crawl = 0.45; m.play("kneel" if big else "die"); vx = -s * 3.2 if big else vx * 1.6; glide = false; D.over = 0.01; D.low = false; D.want = ""; _calm()
	elif m.act != "stun": m.hurt(n)   # манарсан үед цохилт бүр орно, манарал тасрахгүй
func daze(sec: float, n: int, p: Vector3) -> void:   # Мөнхийн чулуу онов (sling.gd). Чулуу өөрөө алахгүй
	var m: Node3D = D.mob; n = mini(n, int(ceilf(D.mhp)) - 1); D.mhp -= n; if n > 0: D.nums.append([m.crown() + Vector3(0, 0.1, 0), str(n), 0.0, Color(1, 0.97, 0.9)])
	m.flash = 1.0; m.play("stun"); m.daze = sec; glide = false; row = 0; vx = -s * (0.6 if m.big else 1.6); D.sparks.append([p, 0.0]); D.stop = 0.07; D.punch = 0.8; shake(0.35)
	for i in 4: bits.append({"n": _thing("stone", p, randf_range(0.35, 0.7)), "v": Vector3(randf_range(-1.5, 1.5), randf_range(0.8, 2.4), randf_range(-0.6, 0.9)), "t": 0.0})
func _calm() -> void:   # ялмагц аюултай бүхэн алга болно
	for w in shots: w.n.queue_free()
	shots.clear(); zone.visible = false; spotm.visible = false
func battle(d: float) -> void:
	var m: Node3D = D.mob; var h: Node3D = D.hero; clock += d; quake = maxf(0.0, quake - d * 2.4); call[1] += d; zone.visible = false; spotm.visible = false; var big: bool = m.big
	if D.trans >= 0.0 and D.trans < 0.7: m.step(d); return
	dx = h.position.x - m.position.x; ad = absf(dx); if dx != 0.0: s = signf(dx)
	# Жангарын цохилт
	if h.busy() and D.DMG.has(h.act_name) and not D.struck and D.mhp > 0.0:
		var f: float = h.act_t / h.LEN[h.act_name]; var S: Dictionary = D.STRIKE[h.act_name]; var w: Array = S.at
		if f > w[0] and f < w[1] and ad < (1.75 if m.kind == "avarga" else 1.45 if big else DATA[m.kind].reach) and -s * h.global_basis.z.x > 0.2 and m.reached(h.lift): D.struck = true; hurt_mob(D.hit(D.DMG[h.act_name]), S.push * (0.65 if S.force == 2 else 1.0), h.act_name); D.stop = S.stop; D.punch = S.punch; if S.force == 2: shake(0.7)
	cool -= d; tv = 0.0; D.zaa.fight(d)
	if not m.act in ["die", "kneel", "gone"]:
		var lag: float = D.sling.slow(); if lag < 1.0: m.t -= d * (1.0 - lag)   # чулуу нисэж байхад бэлтгэж буй цохилт нь саатна
		if bound > 0 and m.act == "stun": D.unbind()
		if m.act == "stun":
			glide = false; m.lift = maxf(0.0, m.lift - d * 3.0); m.daze -= d
			if m.daze <= 0.0 and D.over <= 0.0: m.wake(); cool = 0.7; row = 0
		elif D.over <= 0.0:
			if D.zaa.hold(m): m.t = minf(m.t, 0.45)   # анх удаа «Суух»: тоглогчийг хүлээнэ
			m.ai(d * lag if not D.zaa.held else 0.0, self)
		else: m.play("idle") if m.act != "idle" and m.lift <= 0.0 and m.t > 0.4 else null
	else:
		glide = false
		if m.kind == "avarga" and ad < 2.7 and D.hero.act_name != "sheath": h.position.x = clampf(h.position.x + s * d * 2.4, -half - 0.6, half + 0.6)
	if m.kind == "boss" and m.act == "kneel" and m.t > 0.55 and m.t - d <= 0.55: shake(1.1); dust(m.position.x)
	vx = move_toward(vx, 0.0, d * (0.0 if glide else 9.0)); m.position.x = clampf(m.position.x + (tv + vx) * d, -half - 0.3, half + 0.3); m.vel = tv
	if not glide and m.act != "die" and (not big or m.act in ["walk", "idle", "roar", "wind_root", "wind_grab"]): m.rotation.y = lerp_angle(m.rotation.y, facing(), 1.0 - exp(-d * (5.0 if big else 14.0)))
	var gap := 1.05 if m.kind == "avarga" else 0.72 if big else 0.44
	if m.solid() and not m.act in ["leap", "die", "jump", "dive"] and bound <= 0 and not h.act_name in ["roll", "down"] and h.lift < (1.3 if big else 0.45) and ad < gap and D.mhp > 0.0:
		var p := (gap - ad) * s; h.position.x = clampf(h.position.x + p * (0.5 if not big else 1.0), -half, half); if not big: m.position.x -= p * 0.5
		if big and absf(h.position.x) >= half: m.position.x -= p
	m.step(d); _shots(d); _sweep(d, m)
func _shots(d: float) -> void:
	var h: Node3D = D.hero
	for w in shots.duplicate():
		w.t += d; w.x += w.v * d; w.n.position.x = w.x; var over: bool = w.t > 2.4 or absf(w.x) > half + 1.2
		if w.kind == "wave": w.n.position.y = -0.34 * (1.0 - smoothstep(0.0, 0.12, w.t)); w.n.scale = Vector3(1, 0.9 + 0.25 * sin(w.t * 26.0), 1)
		else: w.n.rotation.x += d * 9.0; w.n.scale = Vector3.ONE * (1.0 + 0.12 * sin(w.t * 30.0))
		if not over and D.over <= 0.0 and w.t > 0.06 and absf(w.x - h.position.x) < 0.24:
			var hit: bool = open_to("jump", 0.27) if w.kind == "wave" else (open_to("roll") and w.y + 0.09 > h.lift and w.y - 0.09 < h.lift + (0.58 if h.duck > 0.6 else 0.98))
			if hit: strike(w.dmg); over = w.kind != "wave"; w.t = maxf(w.t, 2.0) if w.kind == "wave" else w.t
		if over: shots.erase(w); w.n.queue_free()
	crumbs(d)
func crumbs(d: float) -> void:   # чулууны хэлтэрхий
	for w in bits.duplicate():
		w.t += d; w.v.y -= 9.6 * d; w.n.position += w.v * d; w.n.rotation += Vector3(7, 4, 5) * d
		if w.n.position.y < 0.0 or w.t > 1.2: bits.erase(w); w.n.queue_free()
func _sweep(d: float, m: Node3D) -> void:   # шийдмийн мөр
	for p in tip: p[2] -= d / 0.16
	while not tip.is_empty() and tip[0][2] <= 0.0: tip.pop_front()
	if m.kind == "boss" and m.act in ["slam", "low", "high"] and m.t < 0.26: var a: Array = m.tip(); tip.append([a[0], a[1], 1.0])
	var q: ImmediateMesh = arc.mesh; q.clear_surfaces(); if tip.size() < 3: return
	q.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in tip.size(): for z in 2: q.surface_set_color(Color(1, 1, 1, tip[i][2])); q.surface_set_uv(Vector2(i / float(tip.size()), z)); q.surface_add_vertex(tip[i][z])
	q.surface_end()
# босс руу ойртоход камер холдож, доошилж, хоёуланг нь багтаана: 0 хол .. 1 дэргэд
func boss_near() -> float: var b := boss(); return 1.0 - smoothstep(4.5, 8.0, (b.position - D.hero.position).length()) if b.on else 0.0
func pull() -> Vector3: return ((boss().position - D.hero.position) * Vector3(1, 0, 1) + Vector3(0, 1.5 if boss().kind == "boss" else 2.7, 0)) * boss_near()
func view() -> Array: return [1.42, 10.0, 11.0, 0.5, 8.6] if D.fight and D.mob.kind == "avarga" else [1.16, 8.7, 9.6, 0.5, 7.6] if D.fight and D.mob.kind == "boss" else [0.46, 4.5, 6.4, 0.75, 3.7]   # камер: харах өндөр, хамгийн ойр, хол, зайн үржүүлэгч, суурь

# ---- самбар
func draw(ui: Control) -> void:
	var k: float = D.u()
	if D.fight:
		var m: Node3D = D.mob; var W: Dictionary = DATA[m.kind]; var f := left()
		if m.big:
			var A: Vector2 = D.hud.mid(minf(420 * k, D.size.x * 0.56)); var w := A.y; var r := Rect2(A.x - w / 2, 34 * k, w, 13 * k); D._gauge(r, f, Color(0.80, 0.16, 0.13)); D._text(W.name, Vector2(A.x, 19 * k), 17, Color(1, 0.90, 0.80))
			for q in W.stage: ui.draw_line(Vector2(r.position.x + w * q, r.position.y), Vector2(r.position.x + w * q, r.end.y), Color(0.12, 0.07, 0.06), 3 * k)
		elif D.mhp > 0.0:
			var p: Vector2 = D.at(m.position + Vector3(0, W.tall + m.lift * 0.6, 0)); D._gauge(Rect2(p - Vector2(34 * k, 6 * k), Vector2(68 * k, 7 * k)), f, Color(0.86, 0.30, 0.22)); if D.nums.is_empty() and m.hint() == "" and m.act != "stun": D._text(W.name, p - Vector2(0, 17 * k), 12)
		var tell: String = ("Одоо цохь!" if m.t > 0.15 and m.t < 1.1 else "") if m.act == "stun" else m.hint(); if D.over <= 0.0 and D.mhp > 0.0 and D.trans < 0.0: tell = D.zaa.tell(tell, m.kind)
		if D.over <= 0.0 and D.mhp > 0.0 and tell != "" and D.trans < 0.0:
			var good: bool = tell.ends_with("цохь!"); D._text(tell, D.at(D.hero.position + Vector3(0, 1.32 + D.hero.lift, 0)) if m.big else D.at(m.position + Vector3(0, W.tall + m.lift * 0.6, 0)) - Vector2(0, (34 if m.act == "stun" else 20) * k), 24 if m.big else 19, Color(0.70, 0.95, 0.50) if good else Color(1, 0.55, 0.3))
		D.sling.draw_stars(ui)
		if m.kind == "avarga" and m.knot > 0.1 and D.over <= 0.0:   # зангилаа ил гарлаа: үүнийг л цохино
			var p: Vector2 = D.at(m.spot("knot")); var r: float = (30.0 + 5.0 * sin(clock * 9.0)) * k; for i in 4: ui.draw_arc(p, r, clock * 1.6 + i * PI / 2, clock * 1.6 + i * PI / 2 + 1.0, 12, Color(1, 0.86, 1, m.knot), 4 * k, true)
			ui.draw_circle(p, 9 * k, Color(1, 0.75, 1, 0.45 * m.knot))
		if call[1] < 1.9 and D.mhp > 0.0: D._text(call[0], Vector2(D.size.x / 2, 62 * k), 21, Color(1, 0.42, 0.30, 1.0 - smoothstep(1.4, 1.9, call[1])))
	else:
		if D.trans < 0.0 and D.quest.free_(): for f in all: if f.on and f.visible and not f.big and not f.hid and (f.mind == "?" or f.sus > .12 and f.mind == ""): _wonder(ui, f, k)
		var b := boss(); if b.on and b.visible and D.trans < 0.0 and (b.kind != "avarga" or D.saga.met) and b.position.distance_to(D.hero.position) < 9.0 and not b.calm and not D.cam.is_position_behind(b.position): var p: Vector2 = D.at(b.position + Vector3(0, DATA[b.kind].tall + 0.2, 0)); p = _clear(p, D.quest._wide(DATA[b.kind].name, int(19 * k)) / 2 + 8 * k, k); D._text("БОСС", p - Vector2(0, 19 * k), 15, Color(1, 0.36, 0.26)); D._text(DATA[b.kind].name, p, 19, Color(1, 0.90, 0.80))
func _wonder(ui: Control, f: Node3D, k: float) -> void:   # толгой дээр нь «?»: хэр сэжиглэснээ цагирагаар харуулна
	var p3: Vector3 = f.position + Vector3(0, DATA[f.kind].tall + .30, 0); if D.cam.is_position_behind(p3) or f.position.distance_to(D.hero.position) > 9.0: return
	var p: Vector2 = D.at(p3); var q := Vector2(clampf(p.x, 150 * k, D.size.x - 150 * k), clampf(p.y, 96 * k, D.size.y - 60 * k)); if q.distance_to(p) > 2.0: var e := (p - q).normalized(); ui.draw_colored_polygon(PackedVector2Array([q + e * 25 * k, q + e.orthogonal() * 8 * k + e * 14 * k, q - e.orthogonal() * 8 * k + e * 14 * k]), Color(1.0, .86, .40))
	p = q; var a: float = 1.0 if f.mind == "?" else smoothstep(.12, .45, f.sus); D.bi.glow(ui, p, 26 * k, Color(D.bi.DARK, .85 * a)); ui.draw_arc(p, 13 * k, -PI / 2, -PI / 2 + TAU * clampf(f.sus, 0.0, 1.0), 28, Color(1.0, lerpf(.86, .32, f.sus), .30, a), 3 * k, true); D._text("?", p, 18, Color(1.0, .90, .55, a))
func _clear(p: Vector2, w: float, k: float) -> Vector2:   # боссын нэр: дэлгэцээс гарахгүй, даалгаврын самбар, товчтой давхцахгүй
	p = Vector2(clampf(p.x, w, D.size.x - w), maxf(p.y, 96 * k)); if not D.quest.visible: return p
	var q: Rect2 = D.quest.line_box().grow(6 * k); if Rect2(p.x - w, p.y - 32 * k, w * 2, 46 * k).intersects(q): p.y = q.end.y + 32 * k
	return p
