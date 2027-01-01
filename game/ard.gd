# Хонгорын хавцлын ам, гурван хүнийг морь хүртэл хүргэх, Сонголт 3, хамтдаа тулалдах, яриа (docs/ZOHIOL.txt 5). D = demo.gd; төлөв нь hongor.gd state
# Дараалал: rumble (газар доргино, Хонгор ганцаараа) -> meet (уулзана, гуйна) -> [escort: хүмүүс араас дагана, ard1 тулаан] -> half (Хонгорын дуу тасарна, Сонголт 3)
#   -> хүргэх: ard2 тулаан, home (морины дэргэд) | буцах: Мөнх хүмүүсийг цааш авч явна -> [back] -> join (өвдөг дээрээ) -> am тулаан, Хонгор хамт -> after (яриа) -> page -> Хонгор явна
# brought: Сонголт 3. 1 хүргэж дуусгасан (бэлэг ирнэ, Хонгор хүнд шархадсан), 0 яаран буцсан (Хонгор бага шархадсан, сүүлийн тулаанд илүү хүчтэй), -1 сонгоогүй
# Тулаан нь tul3.gd, төлөвлөгөө нь ehlel.gd EXTRA. folk: мангас ээлжлэн хүмүүс рүү дайрна (prey); ally: дөрвөн мангасын хоёртой нь Хонгор өөрөө тулалдана (hos.gd)
extends "res://scene.gd"
const PLAY := {
	"rumble": [["hush", "", {"j": "wow", "m": "wow"}, ""], ["m", "Тэр хүн ганцаараа юу?!", {"j": "wow", "m": "wow"}, "point"]],
	"meet": [
		["hush", "", {"j": "wow", "m": "wow", "h": "wow"}, ""],
		["h", "Та… Жангар мөн үү?", {"j": "wow", "h": "shy"}, "shy"],
		["h", "Уучлаарай, тулааны дууг чинь сонссон. Гэхдээ энэ амыг орхивол бүгд орж ирэх байсан.", {"j": "calm", "m": "doubt", "h": "shy"}, "shy"],
		["j", "Би туслая!", {"j": "bold", "m": "bold", "h": "wow"}, "chest"],
		["h", "Үгүй, би энд зогсоно. Тэд одоо ч ирсээр байна.", {"j": "calm", "m": "wow", "h": "bold"}, "self"],
		["h", "Та тэр хүмүүсийг миний морь хүртэл хүргээч. Гуйя.", {"j": "sad", "m": "sad", "h": "sad"}, "ask"]],
	"half": [
		["hush", "", {"j": "wow", "m": "wow", "w": "sad"}, ""],
		["m", "Хүмүүсийг би цааш нь хүргэж чадна. Чи түүн рүү очих уу?", {"j": "sad", "m": "bold", "w": "sad"}, "self", ["Хүргэж дуусгах", "Яаран буцах"]]],
	"home": [["hush", "", {"j": "smile", "m": "happy", "w": "smile"}, ""]],
	"join": [["hush", "", {"j": "wow", "m": "wow", "h": "sad"}, "knee"], ["hush", "", {"j": "angry", "m": "bold", "h": "wow"}, "run"], ["hush", "", {"j": "bold", "m": "bold", "h": "bold"}, "back"]],
	"after": [
		["hush", "", {"j": "smile", "m": "wow", "h": "smile"}, ""],
		["m", "Чи айгаагүй юм уу?", {"j": "calm", "m": "wow", "h": "calm"}, ""],
		["h", "Айсан. Маш их.", {"j": "calm", "m": "wow", "h": "shy"}, "shy"],
		["m", "Тэгээд яагаад зогсоод байсан юм?", {"j": "calm", "m": "doubt", "h": "calm"}, "open"],
		["h", "Ард минь хүмүүс байсан болохоор.", {"j": "smile", "m": "kind", "h": "smile"}, ""],
		["hush", "", {"j": "calm", "m": "calm", "h": "sad"}, "hand"],
		["h", "Заримдаа дотор минь нэг юм архираад байх шиг болдог.", {"j": "wow", "m": "wow", "h": "sad"}, "self"],
		["h", "Гаргах гэхээр л чимээгүй болчихдог юм.", {"j": "calm", "m": "calm", "h": "sad"}, ""],
		["j", "Надад ч бас тийм юм бий. Сэлэм минь надаас илүү их зүйл мэддэг юм шиг.", {"j": "sad", "m": "calm", "h": "wow"}, "chest"],
		["h", "Харин олон мангасыг нэг дор унагадаг нэг цохилт бий. Хараарай.", {"j": "wow", "m": "wow", "h": "bold"}, "self"],
		["hush", "", {"j": "wow", "m": "wow", "h": "angry"}, "smash_h"],
		["h", "Үсрээд, бүх жингээрээ буулга. Одоо та.", {"j": "bold", "m": "happy", "h": "smile"}, "ask"],
		["hush", "", {"j": "angry", "m": "wow", "h": "smile"}, "smash_j"],
		["h", "Яг тэгж! Би бол гурван өдөр сурсан шүү.", {"j": "smile", "m": "laugh", "h": "laugh"}, "shy"],
		["h", "Хүмүүсийг би аюулгүй газар хүргэе. Та цаашаа яв. Би буцаж ирнэ.", {"j": "calm", "m": "happy", "h": "bold"}, "self"],
		["j", "Чи миний нэрийг яаж мэдсэн юм бэ?", {"j": "wow", "m": "wow", "h": "calm"}, "open"],
		["h", "Алтанцээж хэлсэн. Намайг энд зогс гэж явуулсан хүн.", {"j": "wow", "m": "wow", "h": "calm"}, "point"],
		["h", "Манангийн захад цай чанаад сууж байгаа. Асуултаас нь болгоомжлоорой.", {"j": "smile", "m": "doubt", "h": "smile"}, ""]]}
const PAGE := ["Хонгор", ["Туульд гардаг", "Жангарын хамгийн дотны анд. Багадаа ичимхий хүү байсан ч тулаанд «Арслан» нэрийг олжээ."], ["Бидний зохиосон", "Хавцлын амыг ганцаараа барьж зогссон нь."]]
const HALF := Vector2(8.6, -167.9)   # Хонгорын дуу тасрах газар
const WHERE := {"ard1": Vector2(5.0, -170.2), "ard2": Vector2(12.0, -161.0)}   # отолт
const HEARTS := 3                    # хүмүүс хэдэн цохилт даах
const SPACE := 0.62                  # цуварч явах зай
const PIT := Vector2(.1, -183.6)     # хамт тулалдах талбайн төв: хавцлын амны өмнөх тойрог
const ROOM := 4.7
const BACKS := [Vector2(.46, -184.1), Vector2(-.18, -184.2)]   # нуруугаа түшиж зогсох газар: Жангар, Хонгор
const PACK := [Vector2(1.75, -185.5), Vector2(2.55, -184.1), Vector2(-1.45, -185.6), Vector2(-2.35, -184.2)]   # дөрвөн мангас: эхний хоёр нь Жангар руу, сүүлийн хоёр нь Хонгор руу (ehlel.gd "am")
var brought := -1
var G: Node3D                        # hongor.gd
var trail: Array = []; var near_ := false; var heard := 0.0; var walkers := false   # walkers: Мөнх хүмүүсийг авч явж байна
var road_: PackedVector2Array = []; var leaving := false; var way_: PackedVector2Array = []
var gang: Array = []                 # хавцлын цаанаас дайрч буй мангасууд: {n, p, home, t, v, hp}
var lock: Array = []; var wall := MeshInstance3D.new(); var up := 1.0; var jolt := 0.0; var hold := 0.0; var beat := 0.0; var hit_ := false; var told := 0.0
# тулаанд
var hearts := HEARTS; var foe_ := 0; var hurt_ := -1; var cry := 0.0; var hos: Node3D = preload("res://hos.gd").new(); var beat_ := 0

func _ready() -> void:
	G = D.hongor; hos.D = D; add_child(hos)
	for i in 14: D.field._block(Vector2(-2.6 + i * .42, F.HOLD.y - 1.15), .30, 99.0, false); D.field.solid[-1].append("lock"); lock.append(D.field.solid[-1])
	for i in 3: var n: Node3D = D.foes.MAKE[["navch", "yast", "navch"][i]].new(); add_child(n); n.visible = false; gang.append({"n": n, "p": Vector2.ZERO, "home": F.HOLD + Vector2([-1.5, 0.2, 1.7][i], [-2.9, -3.7, -3.1][i]), "t": i * -1.1, "v": Vector2.ZERO, "hp": true})
	for g in gang: g.p = g.home
	_wall()
func _wall() -> void:   # хавцлын амны хар манан: мангасууд дотроос нь гарч ирнэ. Хонгортой ялахад арилна
	var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var n := 22
	for l in 3: for i in n + 1: for j in 4: var x := -4.4 + i * .42; var z := F.HOLD.y - 2.5 - l * .5 - .5 * sin(i * .9 + l); V.append(Vector3(x, F.base(x, z) - .15 + j * (.85 + .12 * l), z)); U.append(Vector2(i / float(n) * .32 + l * .21, j / 3.0)); if i < n and j < 3: var k := (l * (n + 1) + i) * 4 + j; I.append_array([k, k + 1, k + 4, k + 1, k + 5, k + 4])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); wall.mesh = m; add_child(wall); var q: ShaderMaterial = D._mat(FOG_); wall.material_override = q
const FOG_ := "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform float up = 1.; uniform vec3 hero; uniform vec3 eye = vec3(0., 0., 999.); varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
float n(vec2 p){ return sin(p.x + sin(p.y * 1.7)) * sin(p.y + sin(p.x * 1.3)) * .5 + .5; }
void fragment(){ vec2 q = vec2(UV.x * 40., UV.y * 3.2); float a = n(q + vec2(TIME * .4, -TIME * .6)) * .6 + n(q * 2.3 + vec2(-TIME * .6, -TIME)) * .4; float h = UV.y + (a - .5) * .6; float k = smoothstep(up * 1.05, up * .35 - .1, h) * step(.001, up);
	ALBEDO = mix(vec3(.030, .014, .055), vec3(.20, .10, .30), smoothstep(.45, .95, a) * smoothstep(.1, .8, UV.y)); ALPHA = k * .90 * (1. - smoothstep(14., 20., length(wp.xz - hero.xz))) * smoothstep(.2, 2., eye.z - wp.z); }"   # камер манангийн цаана орвол манан нь арилна
func _process(d: float) -> void:   # манан: ойрхон байхад л
	var h: Vector3 = D.hero.position; if G.saved(): up = maxf(0.0, up - d / 1.8)
	wall.visible = up > 0.0 and h.z < F.HOLD.y + 20.0 and h.z > F.HOLD.y - 9.0 and G.state != "off" and D.field.visible
	if wall.visible: wall.material_override.set_shader_parameter("up", up); wall.material_override.set_shader_parameter("hero", h); wall.material_override.set_shader_parameter("eye", D.cam.global_position)
func keep() -> Dictionary: return {"brought": brought}
func restore(d: Dictionary) -> void:
	brought = int(d.get("brought", -1)); trail = []; walkers = false; leaving = false
	if G.saved(): _unlock()
	for i in 3: if G.freed: G.folk[i].position = _spot(i); G.folk[i].spr.clear()
	if G.state == "back" and brought == 0 and pair(): D.munkh.state = "away"; D.munkh.visible = false
func old(j: Dictionary) -> void:   # энэ хэсгээс өмнөх хадгалалт: Алтанцээжээс цааш явсан бол буцаж явуулахгүй
	var P: Dictionary = j.get("parts", {}); restore({}); var past: bool = P.get("tseej", {}).get("state", "") == "done" or P.get("quest", {}).get("won", {}).has("avarga")
	if past and G.freed: G.state = "saved"; G._vanish(); for s in G.bulk: s[1] = -1.0
	if past: _unlock()
func lines(n: String) -> Array: return PLAY[n].filter(func(l): return pair() or l[0] != "m")
func _unlock() -> void: for s in lock: s[1] = -1.0
func who_is(k: String) -> Node3D: return super(k)
func cast() -> Array: return [D.hero, D.munkh.body, G.body] + G.folk if scene != "rumble" else [D.hero, D.munkh.body] + G.folk
func _spot(i: int) -> Vector3:   # төлөвт нь тохирох байр
	if G.state in ["back", "saved"]: return at(F.HORSE + [Vector2(-1.05, .75), Vector2(-1.35, -.15), Vector2(-.55, 1.25)][i])
	return G.by_net(i) if G.state != "escort" else D.hero.position - D.hero.global_basis.z * (.8 + SPACE * i)
func goal_at() -> Vector3: return at(F.HORSE + Vector2(-.9, .6)) if near_ or trail.size() > 3 else G.folk[0].position
func words() -> String: return "Хүмүүсийг морь хүртэл хүргэ" if near_ else "Гурван хүнийг дагуул"

# ---- хавцлын цаанаас дайрч буй мангасууд, Хонгор тэднийг буцаана (хэсэх үед, үзэгдэлд)
func _hold(d: float, busy := true) -> void:
	var b: Node3D = G.body; var tired: bool = G.state == "back"; b.armed = true; var best := 9.0; var to := Vector2(0, -1); var me := Vector2(b.position.x, b.position.z)
	for g in gang:
		var n: Node3D = g.n; g.t += d; n.visible = b.visible or on; var w: Vector2 = me - g.p; var r := w.length()
		if not g.hp:   # шидэгдсэн: манан руу
			g.p += g.v * d; g.v = g.v.move_toward(Vector2.ZERO, d * 3.0); n.fade(clampf((g.t - .5) / .5, 0.0, 1.0)); if g.t > 1.0: g.hp = true; g.t = randf_range(-1.6, -.4); g.p = g.home + Vector2(randf_range(-.4, .4), 0); n.play("idle")
		elif not busy: n.fade(0.0); if n.act != "idle": n.play("idle")
		elif g.t < 0.0: n.fade(clampf(-g.t * 1.4, 0.0, 1.0)); if n.act != "idle": n.play("idle")
		else:
			n.fade(0.0); if n.act != "run": n.play("run")
			g.p += w.normalized() * 1.9 * d; if r < best: best = r; to = -w
			if r < (.85 if b.act_name != "spin" else 1.45) and b.act_name in CUT and b.act_t > b.LEN[b.act_name] * .40: g.hp = false; g.t = 0.0; g.v = -w.normalized() * 3.6; n.flash = 1.0; n.play("die"); D.sparks.append([at(g.p) + Vector3(0, .45, 0), 0.0]); if G._far(me) < 9.0: D.duu.play("hit", .35)
			elif r < .62: g.p -= w.normalized() * (.62 - r)
		n.position = at(g.p); n.rotation.y = lerp_angle(n.rotation.y, atan2(w.x, w.y), 1.0 - exp(-d * 8.0)); n.vel = 1.9 if n.act == "run" else 0.0; n.step(d)
	if best < 1.15 and not b.act_name in CUT: _cut(b, me)
	if busy: b.rotation.y = lerp_angle(b.rotation.y, atan2(to.x, to.y), 1.0 - exp(-d * 9.0)); b.vel = 0.0; b.face.mood = "angry" if not tired else "sad"; b.duck = .18 + .05 * sin(beat + b.t * 5.0) if tired and b.act_name == "" else 0.0
const CUT := ["hit1", "hit2", "hit3", "spin"]
func _cut(b: Node3D, me: Vector2) -> void:   # хоёр сэлмээр ээлжлэн; хоёроос олон мангас ойртвол эргэж зэрэг шиднэ
	var n := gang.filter(func(g): return g.hp and g.t >= 0.0 and g.n.visible and g.p.distance_to(me) < 1.75).size(); beat += 1.0; b.act("spin" if n >= 2 else ["hit1", "hit2", "hit3", "hit2", "hit1", "spin"][int(beat) % 6]); if n >= 2 and G._far(me) < 9.0: D.duu.play("swing_big", .5)
func _hide_gang() -> void: for g in gang: g.n.visible = false

# ---- хэсэх үед
func step(d: float) -> void:
	if G.state == "off": return
	told = maxf(0.0, told - d); var h: Vector3 = D.hero.position; var hh := Vector2(h.x, h.z)
	if leaving: _go_away(d); return
	if G.saved(): return
	if G.body.visible: _hold(d); G.body.step(d)
	else: _hide_gang()
	if not G.freed: return
	if G.state == "escort": _follow(d)
	elif not walkers: for n in G.folk: if n.visible: n.vel = 0.0; G._head(n, h, d, 3.5); n.step(d)
	if walkers: _walkers(d)
	if not idle_() or D.hero.act_name in ["hit1", "hit2", "hit3", "stab", "spin", "smash"]: return
	match G.state:
		"wait":
			if hh.distance_to(F.HOLD) < 2.7: begin("meet", lines("meet"))
		"escort":
			if not near_: return
			for id in WHERE: if not D.ehlel.beaten(id) and hh.distance_to(WHERE[id]) < 2.1 and (id == "ard1" or brought == 1) and D.peace <= 0.0: _ambush(id); return
			if D.ehlel.beaten("ard1") and brought < 0 and hh.distance_to(HALF) < 2.4:
				if pair(): begin("half", PLAY.half)
				else: brought = 1   # Мөнхгүй бол сонголт алга
			elif D.ehlel.beaten("ard2") and hh.distance_to(F.HORSE) < 2.5: begin("home", lines("home"))
		"back":
			if hh.distance_to(F.HOLD) < 3.3: begin("join", lines("join"))
func _follow(d: float) -> void:   # гурвуулаа Жангарын мөрөөр цувна; хол хоцорвол хүлээнэ
	var h: Vector3 = D.hero.position; var all_near := true; heard += d
	if trail.is_empty() and G.folk.all(func(n): return n.position.distance_to(h) > 3.4): 
		for n in G.folk: n.vel = 0.0; G._head(n, h, d, 9.0); n.step(d)
		near_ = false; return
	if trail.is_empty() or trail[-1].distance_to(h) > .16: trail.append(h); if trail.size() > 160: trail.pop_front()
	for i in 3:
		var n: Node3D = G.folk[i]; var want := SPACE * (i + 1) + .35; var p := h; var l := 0.0
		for k in range(trail.size() - 1, -1, -1):
			l += p.distance_to(trail[k]); p = trail[k]; if l >= want: break
		var gap := Vector2(n.position.x - h.x, n.position.z - h.z).length(); var off := Vector2(n.position.x - p.x, n.position.z - p.z).length(); var go_ := l >= want or gap > want + .6; if not go_: p = n.position
		if off > 5.0 and gap > 7.0: all_near = false
		D.munkh._go(n, p, yaw_to(n.position, h), d, clampf(off * 2.4 + .3, .5, 3.3)); n.duck = move_toward(n.duck, 0.0, d * 3.0); n.face.mood = "scared" if i != 1 else "sad"; n.tip = Vector3.ZERO; n.step(d)
	near_ = all_near
	if heard > 7.0 and brought < 0 and D.ehlel.beaten("ard1") == false: heard = -9.0; D.bag.say("", "Алсад Хонгорын хашхирах дуу сонсогдоно"); D.duu.play("far_shout", .45, .92)
func _ambush(id: String) -> void: var h: Vector3 = D.hero.position; var p: Vector2 = WHERE[id]; var w := p - Vector2(h.x, h.z); D.ehlel.spring(id, D.field.solve(h + Vector3(w.x, 0, w.y).normalized() * 2.6) if w.length() > .3 else D.field.solve(h + Vector3(0, 0, -2.6)))

# ---- Сонголт 3
func picked(i: int) -> void: brought = 1 - i; next()
func closed(n: String) -> void:
	var B: Node3D = D.munkh.body
	match n:
		"rumble": leave()
		"meet": G.state = "escort"; trail = []; heard = 0.0; leave(); D.save.now.call_deferred()
		"half":
			if brought == 0: G.state = "back"; walkers = true; road_ = D.quest.route(B.position, at(F.HORSE + Vector2(-.9, .6))); D.munkh.state = "away"; B.armed = true
			leave(); D.save.now.call_deferred()
		"home": G.state = "back"; for i in 3: G.folk[i].gesture({})
		"join": _begin_am(); return
		"after": begin("page", []); return
		"page": G.state = "saved"; _unlock(); leaving = true; way_ = D.quest.route(G.body.position, at(F.HORSE)); leave(); G.body.armed = false; D.save.now.call_deferred()
	if n == "home": leave(); D.save.now.call_deferred()
func _walkers(d: float) -> void:   # Мөнх чавхаа тэнийн түрүүлж, хүмүүс араас нь
	var B: Node3D = D.munkh.body; var p := Vector2(B.position.x, B.position.z); while road_.size() > 1 and p.distance_to(road_[0]) < .7: road_ = road_.slice(1)
	var L: Array = [B] + G.folk; var end := road_.size() <= 1 and p.distance_to(road_[0]) < .4
	for i in 4:
		var n: Node3D = L[i]; var q: Vector3 = at(road_[0]) if i == 0 else L[i - 1].position; var w := q - n.position; w.y = 0.0; if i > 0: q = n.position if w.length() < .62 else q
		D.munkh._go(n, q, rad_to_deg(n.rotation.y), d, 1.9 if i == 0 else clampf(w.length() * 2.2, .5, 2.8)); n.step(d)
	if end or far_(p) > 15.0: walkers = false; B.visible = false; D.munkh.visible = false; for i in 3: G.folk[i].position = _spot(i); G.folk[i].spr.clear()
func _munkh_back(p: Vector3) -> void:   # Мөнх гүйцэж ирнэ
	if D.munkh.state != "away": return
	var B: Node3D = D.munkh.body; walkers = false; D.munkh.state = "follow"; D.munkh.visible = true; B.visible = true; B.position = p; B.armed = false; B.spr.clear(); D.munkh.trail = [p]; for i in 3: G.folk[i].position = _spot(i)
func _go_away(d: float) -> void:   # Хонгор морь руугаа явна; хол болмогц хүмүүсийн хамт алга болно
	var b: Node3D = G.body; var p := Vector2(b.position.x, b.position.z); while way_.size() > 1 and p.distance_to(way_[0]) < .6: way_ = way_.slice(1)
	b.duck = 0.0; D.munkh._go(b, at(way_[0]), rad_to_deg(b.rotation.y), d, 2.3); b.tip = Vector3.ZERO; b.step(d); G.gone = false; b.visible = far_(p) < 17.0
	if far_(p) > 14.0 or way_.size() <= 1 and p.distance_to(way_[0]) < 1.5: leaving = false; G._vanish(); for s in G.bulk: s[1] = -1.0

# ---- үзэгдэл бүрийн байрлал
func begin(n: String, L: Array) -> void: hit_ = false; hold = 0.0; beat_ = 0; super(n, L); if n in ["meet", "after"]: G.body.gesture({})
func act(d: float) -> void:
	hold -= d; if hold > 0.0: d *= .06
	quiet = {"rumble": 3.0, "meet": 1.7, "half": 2.6, "home": 2.2, "after": 1.8 if not talking() or not L_()[3].begins_with("smash") else 2.5}.get(scene, 1.9)
	if scene == "join": quiet = [2.75, 1.7, 1.7][clampi(line, 0, 2)]
	jolt = maxf(0.0, jolt - d * 1.6); for s in D.sparks: s[1] += d
	D.sparks = D.sparks.filter(func(s): return s[1] < .22); super(d)
func stage(d: float) -> void:
	var H: Node3D = D.hero; var M: Node3D = D.munkh.body; var b: Node3D = G.body; var k: String = L_()[0] if talking() else ""; var hold_ := at(F.HOLD)
	match scene:
		"rumble":   # тор талаас хойш харна
			if fmod(st, .55) < d and line == 0: jolt = .7; D.duu.play("tread", .8, .7)
			go(H, at(Vector2(-.9, -178.3)), 178.0, d, 2.6); go(M, at(Vector2(-1.5, -177.9)), 172.0, d, 2.6); _hold(d); b.visible = true; b.step(d)
			for i in 3: go(G.folk[i], at(F.NET + [Vector2(1.6, .3), Vector2(1.2, 1.0), Vector2(2.0, 1.2)][i]), 165.0, d, 1.6); G.folk[i].duck = .35; G.folk[i].face.mood = "scared"
		"meet":
			var calm := line > 0; go(H, hold_ + Vector3(-.75, 0, 1.25), 150.0, d, 2.2); go(M, hold_ + Vector3(-1.45, 0, 1.55), 145.0, d, 2.2); H.rotation.y = lerp_angle(H.rotation.y, deg_to_rad(yaw_to(H.position, b.position)), 1.0 - exp(-d * 6.0))
			_hold(d, not calm or st < 1.2)
			if calm or st > 1.2: b.duck = 0.0; b.vel = 0.0; b.rotation.y = lerp_angle(b.rotation.y, deg_to_rad(yaw_to(b.position, H.position) + (24.0 if k == "h" else 0.0)), 1.0 - exp(-d * 7.0)); b.face.mood = L_()[2].get("h", "shy") if talking() else "shy"
			b.face.look = Vector2(2.4, -2.0) if k == "h" and L_()[3] == "shy" else Vector2.ZERO; nod(b, Vector3(9, 14, 0) if k == "h" and L_()[3] == "shy" else Vector3(2, 0, 0), d); nod(M, Vector3(-9, 0, 0), d)
		"half":
			var q := at(HALF); go(H, q, 262.0 if line == 0 else yaw_to(H.position, M.position), d, 2.0); go(M, q + Vector3(.75, 0, .35), 250.0 if line == 0 else yaw_to(M.position, H.position), d, 2.2)
			for i in 3: go(G.folk[i], q + [Vector3(1.55, 0, -.45), Vector3(1.75, 0, .55), Vector3(1.25, 0, -1.05)][i], 262.0, d, 2.4); G.folk[i].duck = .15
			b.visible = false; _hide_gang(); G.horse.visible = false; M.armed = line == 1
		"home":
			go(H, at(F.HORSE + Vector2(-2.3, 1.1)), 60.0, d, 2.0); go(M, at(F.HORSE + Vector2(-2.6, .35)), 70.0, d, 2.0); b.visible = false; _hide_gang(); var o: Node3D = G.horse; o.visible = true; o.gait = "idle"; o.vel = 0.0; o.step(d)
			for i in 3: go(G.folk[i], _spot(i), [250.0, 255.0, 20.0][i], d, 1.9); G.folk[i].duck = 0.0
			if st > .8: G.folk[0].gesture(D.munkh.GEST.cheer); G.folk[2].gesture(H3.POSE.pet)
		"join": _join(d, H, M, b)
		"after", "page":
			_hide_gang(); go(H, hold_ + Vector3(-1.05, 0, .75), yaw_to(H.position, b.position), d, 2.0); go(M, hold_ + Vector3(-.35, 0, 1.45), yaw_to(M.position, b.position), d, 3.2); b.duck = move_toward(b.duck, 0.0, d * 2.0)
			if b.armed and b.act_name == "" and st > .6: b.act("sheath")
			go(b, hold_, yaw_to(b.position, H.position if not k == "m" else M.position) if scene == "after" else 60.0, d, 1.6); nod(M, Vector3(-9, 0, 0), d); var hand: bool = talking() and L_()[3] == "hand"; nod(b, Vector3(20, -8, 0) if hand else Vector3(3, 0, 0), d); b.gesture(D.munkh.GEST.show if hand else H3.POSE.get(L_()[3], {}) if k == "h" else {}) if talking() else null
			if scene == "page": b.face.mood = "smile"
			if talking() and L_()[3].begins_with("smash"): _show(d, b if L_()[3] == "smash_h" else H, t <= d * 1.5)
	for i in 3: G.folk[i].visible = G.folk[i].position.distance_to(D.cam.position) < 16.0
func _join(d: float, H: Node3D, M: Node3D, b: Node3D) -> void:
	var c := at(F.HOLD); var c2 := F.HOLD; b.visible = true; b.armed = true; b.vel = 0.0; if beat_ == 0 and line == 0: beat_ = 1; b.act_name = ""; b.gesture({}); for i in 3: gang[i].hp = true; gang[i].v = Vector2.ZERO; gang[i].p = F.HOLD + [Vector2(1.25, -1.15), Vector2(.25, -2.2), Vector2(-1.45, -.95)][i]
	for i in 3:   # энэ үзэгдлийн гурван мангас: хоёр нь энд ялагдаж, нэг нь манан руу ухарна
		var g: Dictionary = gang[i]; var n: Node3D = g.n; g.t += d; n.visible = true; var w: Vector2 = F.HOLD - g.p; g.p += g.v * d; g.v = g.v.move_toward(Vector2.ZERO, d * 7.0)
		if not g.hp: n.fade(clampf((g.t - .5) / .5, 0.0, 1.0))
		elif line == 2: n.fade(minf(1.0, n.faded + d * 2.2)); g.p += Vector2(0, -1.2) * d
		else:
			n.fade(0.0); if n.act in ["idle", "hurt", "rest", "dizzy", "leap", "roll"] and n.t > .5: n.play("run")
			if n.act == "run" and w.length() > 1.15: g.p += w.normalized() * .9 * d
		n.position = at(g.p); n.rotation.y = atan2(w.x, w.y); n.lift = .5 * sin(clampf(n.t / .34, 0.0, 1.0) * PI) if n.act == "leap" else maxf(n.lift if n.act == "die" else 0.0, 0.0); n.vel = .9 if n.act == "run" else 0.0; n.step(d)
	if line == 0:   # ганцаараа гурвын эсрэг: хаана, цавчина, эргэнэ, нэгийг нь алдана
		var k: int = [.10, .36, .58, .78, 1.12, 1.36, 1.72, 2.02, 2.25].filter(func(q): return st >= q).size()
		while beat_ <= k:
			match beat_:
				1: _spring(0, "leap"); b.act("cross")
				2: _bounce(0, "rest", 3.4); D.duu.play("clank", .8)
				3: b.act("hit1"); D.duu.play("swing", .6)
				4: _bounce(0, "hurt", 3.0); D.duu.play("hit", .7)
				5: _spring(1, "roll"); b.act("spin"); D.duu.play("swing_big", .7)
				6: _bounce(1, "dizzy", 4.4); _bounce(2, "hurt", 2.0); D.duu.play("hit_big", .7)
				7: _spring(2, "leap")
				8: _bounce(2, "rest", 1.4); b.act("hurt"); D.duu.play("hurt", .6, .8); jolt = .5
				9: pass
			beat_ += 1
		var q: int = 0 if beat_ <= 5 else 1 if beat_ <= 7 else 2; b.duck = lerpf(b.duck, .78 if beat_ > 9 else 0.0, 1.0 - exp(-d * 7.0)); nod(b, Vector3(10.0 * b.duck, 0, 0), d); b.face.mood = "angry" if beat_ <= 8 else "sad"; b.rotation.y = lerp_angle(b.rotation.y, deg_to_rad(yaw_to(b.position, at(gang[q].p))), 1.0 - exp(-d * 11.0)); go(H, c + Vector3(.1, 0, 4.2), 180.0, d, 2.4); go(M, c + Vector3(-1.3, 0, 4.6), 180.0, d, 2.4) if pair() else null
	elif line == 1:   # Жангар гүйж ирээд хамгийн ойрынхыг, Хонгор босоод нөгөөг нь цохино
		var q := at(gang[0].p) + Vector3(.1, 0, .78) if not hit_ else H.position; if not hit_: go(H, q, yaw_to(H.position, at(gang[0].p)), d, 5.6); H.armed = true
		if pair(): go(M, c + Vector3(-1.7, 0, 2.3), 165.0, d, 3.4)
		if H.position.distance_to(q) < .7 and H.act_name != "hit3" and not hit_: H.rotation.y = deg_to_rad(yaw_to(H.position, at(gang[0].p))); H.act("hit3")
		if H.act_name == "hit3" and H.act_t > H.LEN.hit3 * .45 and not hit_: hit_ = true; hold = .12; jolt = 1.0; _slain(0); D.duu.play("hit_big", 1.0); beat_ = 20; gang[0].t = 0.0
		if beat_ == 20 and gang[0].t > .12: beat_ = 21; b.act("hit3"); b.face.mood = "angry"; D.duu.play("far_shout", .6, 1.3)
		if beat_ == 21 and b.act_name == "hit3" and b.act_t > b.LEN.hit3 * .48: beat_ = 22; hold = .08; jolt = .8; _slain(2); D.duu.play("hit_big", .9, .9)
		if beat_ >= 21: b.rotation.y = lerp_angle(b.rotation.y, deg_to_rad(yaw_to(b.position, at(gang[2].p))), 1.0 - exp(-d * 16.0))
		b.duck = lerpf(b.duck, .78 if not hit_ else 0.0, 1.0 - exp(-d * (5.0 if not hit_ else 12.0))); nod(b, Vector3(4, 0, 0), d)
	else:   # нуруугаа түшинэ; манангаас жинхэнэ дөрвөн мангас гарч ирнэ
		go(H, at(BACKS[0]), 118.0, d, 2.2); go(b, at(BACKS[1]), 232.0, d, 2.2); b.duck = 0.0; nod(b, Vector3.ZERO, d); b.face.mood = "angry"
		if pair(): go(M, c + Vector3(-1.5, 0, 3.4), 165.0, d, 2.4)
		var L: Array = D.ehlel.gang["am"]
		for i in 4:
			var n: Node3D = L[i]; var a: Vector2 = PACK[i] + Vector2(-.35 * signf(PACK[i].x), -1.5 if i % 2 == 0 else -2.4); var f := smoothstep(.1 + .12 * i, 1.55, st); var p := a.lerp(PACK[i], f); n.visible = true; n.fade(1.0 - smoothstep(.05 + .12 * i, .75 + .12 * i, st)); n.dig = false; n.lift = n.high() * f; if n.act != "run": n.play("run")
			n.position = D.field.solve(at(p)); n.rotation.y = lerp_angle(n.rotation.y, atan2(BACKS[i / 2].x - p.x, BACKS[i / 2].y - p.y), 1.0 if st < .1 else .2); n.vel = 1.2 if f < 1.0 else 0.0; n.step(d)
func _spring(i: int, a: String) -> void: var g: Dictionary = gang[i]; var w: Vector2 = F.HOLD - g.p; g.n.play(a); g.v = w.normalized() * maxf(0.0, w.length() - .5) * 4.6; D.duu._all(D.duu.FOE.get(g.n.kind, {}).get(a, []), .7)
func _bounce(i: int, a: String, v: float) -> void: var g: Dictionary = gang[i]; var w: Vector2 = (F.HOLD - g.p).normalized(); g.v = -w * v; g.n.play(a); g.n.flash = 1.0; g.n.struck(1, 1.0 if i else -1.0); D.sparks.append([at(F.HOLD - w * .45) + Vector3(0, .6, 0), 0.0])
func _slain(i: int) -> void: var g: Dictionary = gang[i]; var w: Vector2 = (g.p - F.HOLD).normalized() if i else Vector2(.5, -.85); g.hp = false; g.t = 0.0; g.v = w * 4.6; g.n.flash = 1.0; g.n.play("die"); g.n.toss(2.4); D.sparks.append([at(g.p) + Vector3(0, .5, 0), 0.0])
func view() -> Array:
	var h: Vector3 = D.hero.position; var m: Vector3 = D.munkh.body.position; var b: Vector3 = G.body.position; var k: String = L_()[0] if talking() else ""; var j := Vector3(sin(st * 71.0), sin(st * 93.0), 0) * jolt * .05 * float(D.quiver()); var c := at(F.HOLD)
	match scene:
		"rumble": return [c + Vector3(-.2, .8, 1.2) + j, 5.4 - .3 * st, -4.0, 9.0, 5.0] if line == 0 and st > .7 else [m + Vector3(.15, .62, 0) + j, 2.6, 20.0 if line else 0.0, 5.0]
		"meet":
			if line <= 0: return [c + Vector3(-.3, .75, .5), 4.6, 6.0, 8.0]
			if k == "h": return [b + Vector3(-.05, .74, 0), 2.7 if L_()[3] != "ask" else 3.0, -10.0, 4.0]
			return [h + Vector3(.12, .74, 0), 2.8, 128.0, 5.0]
		"half":
			var q := at(HALF)
			if line == 0: return [q + Vector3(.5, .72, 0), 3.7 + .15 * st, -76.0, 7.0, 1.6]
			return [m.lerp(h, .4) + Vector3(0, .62, 0), 3.0, -12.0, 6.0]
		"home": return [at(F.HORSE) + Vector3(-1.1, .8, .5), 5.2 - .25 * st, -14.0, 9.0, 2.6]
		"join": return [[c + Vector3(0, .58, -.35) + j, 4.3 - .30 * st, -16.0, 9.0], [c + Vector3(.1, .66, .1) + j, 4.6, 12.0, 9.0, 6.0], [at(PIT) + Vector3(.1, .62, -1.0), 6.9 - .35 * st, 0.0, 13.0, 4.0]][clampi(line, 0, 2)]
		"page": return [b + Vector3(.78, .72, 0), 3.6, -14.0, 3.0]
	if k == "h": return [b + Vector3(-.10, .74, 0), 2.7, -24.0, 4.0]
	if k == "m": return [m + Vector3(0, .60, 0), 2.4, 192.0, 4.0]
	if k == "j": return [h + Vector3(.05, .76, 0), 2.7, 60.0, 4.0]
	return [c + Vector3(-.45, .72, .5), 4.0 if L_()[3] != "hand" else 3.0, -10.0, 6.0] if not L_()[3].begins_with("smash") else [(b if L_()[3] == "smash_h" else h) + Vector3(0, .66, 0) + j, 3.9, -14.0 if L_()[3] == "smash_h" else 24.0, 8.0]
func _show(d: float, n: Node3D, first: bool) -> void:   # үсэрч буулгахыг үзүүлнэ: "after" үзэгдэл
	if first: n.armed = true; n.act_name = ""; n.act("smash"); D.duu.play("swing_big", .9)
	if n.act_name == "smash" and n.act_t >= n.LEN.smash * .62 and n.act_t - d < n.LEN.smash * .62: jolt = 1.0; D.duu.play("slam", .9); var p: Vector3 = n.position + Basis(Vector3.UP, n.rotation.y) * Vector3(0, 0, .75); D.fx.dust(p, 12, 1.5, 0); D.fx.burst(p, Vector3.UP, "yast", 8, 2.2)
	if n.armed and n.act_name == "" and t > 1.5: n.act("sheath")
func tap(p: Vector2) -> void:
	if scene == "page":
		if st > .8: finish()
		return
	super(p)
func draw(ui: Control) -> void:
	for s in D.sparks: D.fx.spark(ui, s, D.u(), 1.2)
	if scene == "page": D.tseej.page(ui, PAGE, st); return
	super(ui); if scene == "half" and line == 0: D._text("Хонгорын дуу чимээгүй болов…", Vector2(D.size.x / 2, D.munkh.text_box().get_center().y), 22, Color(1, .95, .84, smoothstep(.5, 1.2, t)))

# ---- тулаан (tul3.gd)
func _begin_am() -> void:
	on = false; scene = ""; _hide_gang(); D.hero.position = at(BACKS[0]); G.body.position = at(BACKS[1]); D.yaw = D.hero.rotation_degrees.y; D.hero.spr.clear(); D.hero.act_name = ""; D.hero.armed = true; D.look = D.hero.position; if pair(): D.munkh.trail = [D.munkh.body.position]; D.munkh.run = Vector3.ZERO
	var L: Array = D.ehlel.gang["am"]; for i in 4: L[i].position = D.field.solve(at(PACK[i])); L[i].fade(0.0)
	D.ehlel.spring("am", L[0].position)
func fight_in(P: Dictionary) -> void:   # тулаан эхлэв
	hearts = HEARTS + mini(2, int(D.ehlel.lost.get(P.get("id", ""), 0))); foe_ = 0; hurt_ = -1; cry = 9.0
	if P.get("folk", false): D.f3.cool = 0.1   # шууд хүмүүс рүү дайрна
	hos.begin(P)
func prey() -> Node3D:   # дараагийн дайралт хүмүүс рүү юү: ээлжлэн
	foe_ += 1; return G.folk[(foe_ / 2) % 3] if foe_ % 2 == 1 else null
func bite(n: Node3D) -> void:
	if hos.on: hos.bitten(); return
	hearts -= 1; hurt_ = G.folk.find(n); cry = 0.0; n.duck = 1.0; D.nums.append([n.position + Vector3(0, .95, 0), "!", 0.0, Color(1, .36, .26), 40]); D.sparks.append([n.position + Vector3(0, .5, 0), 0.0]); D.foes.shake(.7); D.punch = .5; D.duu.play("hurt", .9, 1.3); if hearts <= 0: D.over = .01; D.want = ""; D.f3._quiet()
func saved_(n: Node3D) -> void: D.nums.append([n.position + Vector3(0, 1.0, 0), "Сайн!", 0.0, D.YELLOW, 26])
func fight_step(d: float, P: Dictionary) -> void:
	var f: Node3D = D.f3; cry += d
	if P.get("folk", false):   # цагиргийн голд бөөгнөрнө
		for i in 3: var n: Node3D = G.folk[i]; n.visible = true; go(n, D.field.solve(f.mid + [Vector3(.0, 0, .28), Vector3(-.36, 0, -.16), Vector3(.34, 0, -.20)][i]), yaw_to(n.position, f.m.position), d, 2.6); n.duck = move_toward(n.duck, .55 if f.prey_ != n else .95, d * 4.0); n.face.mood = "scared"; n.step(d)
		return
	if not P.get("ally", false): return
	hos.step(d)
func fight_out(P: Dictionary, won: bool) -> void:
	for n in G.folk: n.duck = 0.0
	if P.get("folk", false): trail = [D.hero.position]
	if P.get("ally", false):
		_hide_gang(); hos.end(won)
		if won: _after.call_deferred()
	if won and P.get("folk", false): D.bag.say.call_deferred("", "Хүмүүс бүгд эсэн мэнд")
func _after() -> void: _munkh_back(at(F.HOLD) + Vector3(-1.2, 0, 6.0)); begin("after", lines("after"))
func fight_draw(ui: Control, P: Dictionary) -> void:
	hos.draw()
	if not P.get("folk", false) or D.f3.state != "fight": return
	var k: float = D.u(); var n := HEARTS + mini(2, int(D.ehlel.lost.get(P.get("id", ""), 0))); var w := (86 + n * 22) * k; var A: Vector2 = D.hud.mid(w); var r := Rect2(A.x - w / 2, (10 if A.y >= w else 62) * k, w, 30 * k); D.munkh._box(ui, r, Color(.10, .11, .14, .74), Color(YELLOW, .7), 1.5, 14); D._text("Хүмүүс", r.position + Vector2(44 * k, 15 * k), 14)
	for i in n: var p := r.position + Vector2((92 + i * 22) * k, 14 * k); var a := i < hearts; var z := (8.0 + (5.0 * maxf(0.0, .4 - cry) / .4 if i == hearts else 0.0)) * k; var c := Color(.93, .30, .24) if a else Color(.35, .33, .36); for s in [-1, 1]: ui.draw_circle(p + Vector2(s * z * .46, -z * .22), z * .54, c); ui.draw_colored_polygon(PackedVector2Array([p + Vector2(-z * .96, 0), p + Vector2(z * .96, 0), p + Vector2(0, z * 1.05)]), c)
	var q: Node3D = D.f3.prey_
	if q and D.f3.m.act.begins_with("wind") and D.zaa.brief("w:hamgaal", 12.0) and not D.cam.is_position_behind(q.position): var p: Vector2 = D.at(q.position + Vector3(0, 1.05, 0)); D._text("Хамгаал!", p + Vector2(0, -6 * k * absf(sin(D.f3.clock * 7.0))), 22, Color(1, .62, .25))
