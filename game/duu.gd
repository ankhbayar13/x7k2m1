# Дуу чимээ, хөгжим. Хаанаас ч: D.duu.play("нэр", чанга 0..1, өндөр 1.0, хэдэн секундын дараа). Нэрс duu_map.gd SFX-д, дууг нь tools/build_duu.py үүсгэнэ, хөтөч дээр web/jangar.js тоглуулна.
# Ихэнх дууг энэ файл тоглоомын төлвийг кадр бүрд ажиглаж өөрөө гаргана: бусад файлд бараг юм бичээгүй. Шинэ дайсан, шинэ цохилтын дууг FOE, ACT хүснэгтэд нэмнэ.
# Хөгжим: music() шийднэ. Тусгай үзэгдэлд D.duu.song = "нэр" (эсвэл "none" чимээгүй) гэвэл түүнийг тоглоно, "" бол буцаад өөрөө.
extends Node
const MAP := preload("res://duu_map.gd")
# үйлдэл -> [[дуу, чанга, өндөр, хойшлуулах], ...]
const ACT := {"power": [["charge", .9, .75, 0.0], ["swing_big", 1.0, .85, .56], ["slam", .8, 1.2, .64]], "hit1": [["swing", .75, 1.0, .07]], "hit2": [["swing", .75, 1.12, .06]], "stab": [["swing", .85, 1.3, .10]], "spin": [["swing_big", .7, 1.15, .09], ["swing", .6, .9, .22]], "smash": [["hop", .5, 1.0, .10], ["swing_big", 1.0, .92, .34], ["slam", .55, 1.45, .45]], "hit3": [["swing_big", .9, 1.0, .16]], "roll": [["roll", .7, 1.0, 0.0]], "hop": [["hop", .6, 1.0, 0.0]], "flip": [["hop", .7, 1.15, 0.0], ["swing", .3, .7, .25]], "draw": [["draw", .8, 1.0, .06]], "sheath": [["sheath", .6, 1.0, .45]], "hurt": [["hurt", .9, 1.0, 0.0]], "down": [["hurt", 1.0, .8, 0.0], ["fall", .9, 1.0, .45]], "vault": [["cloth", .7, 1.0, .1]]}
const FOE := {
	"navch": {"wind_leap": [["leaf", .7, .8, 0.0]], "leap": [["swing_low", .6, 1.4, 0.0]], "wind_sweep": [["leaf", .7, 1.0, 0.0]], "sweep": [["swing_low", .7, 1.6, 0.0], ["leaf", .6, 1.3, 0.0]], "hurt": [["leaf", .4, 1.2, 0.0]], "die": [["foe_die", .8, 1.1, 0.0], ["leaf", .8, .7, .1]]},
	"yast": {"tuck": [["clank", .5, .8, 0.0]], "wind_roll": [["grind", .7, 1.0, 0.0]], "roll": [["rolling", .9, 1.0, 0.0]], "dizzy": [["clank", .8, .6, 0.0], ["stars", .4, .8, .25]], "die": [["foe_die", .8, .8, 0.0], ["clank", .7, .5, .1]]},
	"ervee": {"wind_spit": [["charge", .6, 1.0, 0.0]], "spit": [["orb", .7, 1.0, 0.0]], "wind_dive": [["flutter", .7, 1.2, 0.0]], "dive": [["flutter", .9, .8, 0.0]], "fall": [["flutter", .6, .6, 0.0]], "die": [["foe_die", .7, 1.4, 0.0]]},
	"mogoi": {"sink": [["dig", .8, 1.0, 0.0]], "under": [["dig", .5, .8, 0.0]], "wind_pop": [["dig", .7, 1.3, 0.0]], "pop": [["burst", .9, 1.0, 0.0]], "wind_bite": [["hiss", .7, 1.0, 0.0]], "bite": [["swing_low", .7, 1.5, 0.0]], "die": [["foe_die", .8, .9, 0.0], ["hiss", .5, .7, .1]]},
	"hojuul": {"alert": [["creak", .8, 1.1, 0.0]], "wind_rise": [["creak", .6, 1.4, 0.0], ["dig", .5, 1.2, 0.0]], "rise": [["burst", .9, 1.1, 0.0], ["swing_big", .6, .8, .05]], "wind_slam": [["creak", .7, .9, 0.0], ["growl", .4, 1.3, .1]], "slam": [["swing_low", .7, 1.1, 0.0], ["slam", .7, 1.25, .12]], "sit": [["creak", .5, .7, 0.0]], "hurt": [["chop", .4, .9, 0.0]], "die": [["foe_die", .8, .7, 0.0], ["crack", .7, .8, .1]]},
	"aalz": {"alert": [["hiss", .6, 1.1, 0.0]], "wind_web": [["hiss", .5, 1.4, 0.0]], "spit": [["web", .9, 1.0, 0.0]], "wind_leap": [["hiss", .7, .9, 0.0]], "leap": [["swing_low", .6, 1.4, 0.0]], "hurt": [["hiss", .4, 1.6, 0.0]], "die": [["foe_die", .8, 1.25, 0.0], ["hiss", .6, .7, .1]]},
	"heree": {"alert": [["caw", .8, 1.0, 0.0]], "wind_dive": [["caw", .8, 1.1, 0.0]], "dive": [["swing_low", .7, 1.5, 0.0]], "stuck": [["chop", .8, .8, 0.0], ["caw", .4, 1.4, .2]], "wind_gust": [["flutter", .8, .9, 0.0]], "gust": [["flutter", 1.0, .7, 0.0], ["fog", .5, 1.4, 0.0]], "up": [["flutter", .7, 1.0, 0.0]], "fall": [["caw", .7, 1.3, 0.0]], "die": [["caw", .9, .7, 0.0], ["flutter", .5, .7, .1]]},
	"melhii": {"alert": [["croak", .9, 1.0, 0.0]], "wind_hop": [["croak", .7, 1.15, 0.0]], "hop": [["hop", .8, .7, 0.0], ["step_water", .8, .8, .60], ["slam", .7, 1.35, .60]], "wind_tongue": [["croak", .5, 1.4, 0.0]], "tongue": [["web", .8, 1.3, 0.0]], "wind_puff": [["growl", .5, 1.5, 0.0]], "puff": [["croak", 1.0, .75, 0.0], ["fog", .5, 1.5, 0.0]], "die": [["foe_die", .8, .8, 0.0], ["croak", .6, .6, .1]]},
	"boss": {"roar": [["roar", 1.0, 1.0, .45]], "wind_slam": [["growl", .6, 1.0, 0.0]], "wind_low": [["growl", .5, 1.15, 0.0]], "wind_high": [["growl", .5, 1.25, 0.0]], "wind_jump": [["growl", .7, .85, 0.0]], "slam": [["swing_low", .8, .9, 0.0], ["slam", 1.0, 1.0, .12]], "low": [["swing_low", .9, 1.0, 0.0]], "high": [["swing_low", .9, 1.15, 0.0]], "jump": [["swing_low", .7, .7, 0.0], ["slam", 1.0, .85, .75]], "kneel": [["growl", .9, .7, 0.0], ["slam", .8, 1.1, .55]], "recoil": [["growl", .6, 1.3, .1]], "threat": [["roar", .6, 1.2, 0.0]], "leave": [["fog", .9, .8, .3]]},
	"avarga": {"roar": [["roar", 1.0, .72, .45]], "wind_slam": [["creak", .8, 1.0, 0.0]], "wind_pound": [["creak", .8, 1.15, 0.0]], "wind_root": [["creak", .7, .8, 0.0]], "wind_grab": [["creak", .8, .7, 0.0]], "wind_sweep": [["creak", .7, 1.3, 0.0]], "slam": [["slam", 1.0, .8, .13]], "pound": [["slam", 1.0, .9, .12]], "root": [["burst", 1.0, .8, 0.0]], "grab": [["burst", 1.0, .8, 0.0]], "hold": [["burst", 1.0, .7, 0.0], ["creak", .7, .9, .2]], "sweep": [["swing_low", 1.0, .75, 0.0]], "still": [["mirror", .7, .6, 0.0]], "flinch": [["knot", 1.0, 1.0, 0.0]], "pain": [["roar", .6, .6, 0.0]], "die": [["knot", 1.0, .7, 0.0], ["heal", 1.0, 1.0, .7]]}}
const BIG := {"wood": "step_wood", "stone": "step_stone", "water": "step_water", "dirt": "step"}
var D: Node
var js: Object
var hush := 3                        # эхний хэдэн кадрт (ачаалсны дараа ч) зөвхөн төлвийг санана, дуугарахгүй
var song := ""                       # үзэгдэл өөрөө хөгжмөө сонгох
var log: Array = []                  # шалгалтад: [кадр, нэр, чанга, өндөр, хойшлуулах], хөтөч дээр хоосон
var rng := RandomNumberGenerator.new()   # тоглоомын санамсаргүйд нөлөөлөхгүй
var was := {}; var seen: Array = []; var now_song := "?"; var amb := {}; var slow := 0.0; var beat := 0.0; var tone := {}

func _ready() -> void: process_priority = 10; js = D.save.js if D.save else null
func play(n: String, vol := 1.0, pitch := 1.0, wait := 0.0) -> void:
	if not MAP.SFX.has(n): push_warning("no sound: " + n); return
	if hush > 0: return
	pitch *= 1.0 + rng.randf_range(-0.04, 0.04) if MAP.SFX[n][2] else 1.0
	if js: js.play(n, vol, pitch, wait)
	else: log.append([Engine.get_process_frames(), n, vol, pitch, wait])
func levels(o: Dictionary) -> void: if js: js.levels(o.music, o.sfx)
func _loop(n: String, vol: float, fade: float) -> void:
	if js: js.loop(n, vol, fade)
	else: log.append([Engine.get_process_frames(), "~" + n, vol, 1.0, fade])
func ch(k: String, v: Variant) -> bool: var old: Variant = was.get(k); was[k] = v; return old != null and old != v   # өөрчлөгдсөн үү
func up(k: String, v: float, over := 0.0) -> bool: var old: float = was.get(k, v); was[k] = v; return old <= over and v > over   # босгыг давсан уу
func _all(L: Array, f := 1.0) -> void: for s in L: play(s[0], s[1] * f, s[2], s[3])
func near(p: Vector3, r: float) -> float: return clampf(1.0 - D.hero.position.distance_to(p) / r, 0.0, 1.0)

func _process(d: float) -> void:
	_hero(); _foes(); _things(); _music(d); if hush > 0: hush -= 1
func _again(k: String, a: String, t: float) -> bool:   # үйлдэл шинээр эхэлсэн үү (нэртэй нь дахин эхэлсэн ч)
	var o: Array = was.get(k, [a, t]); was[k] = [a, t]; return a != "" and (o[0] != a or t < o[1])
func ground() -> String:
	if D.fight: return "dirt"
	var p: Vector3 = D.hero.position; var F: Script = D.Field
	if F.level(p.x, p.z) > 0: return "stone"
	if absf(p.x - F.BRIDGE.x) < 0.85 and absf(p.z - F.BRIDGE.y) < 2.7: return "wood"
	return "water" if F.base(p.x, p.z) < -0.10 else "dirt"
func _hero() -> void:
	var h: Node3D = D.hero; if D.bag.open: return
	if _again("act", h.act_name, h.act_t) and ACT.has(h.act_name): _all(ACT[h.act_name])
	if up("lift", h.lift, 0.02) and D.jv > 0.5: play("jump", 0.6)
	if h.lift <= 0.02 and was.get("air", 0.0) > 0.12: play(BIG[ground()], 0.9, 0.8); play("land", minf(1.0, was.air * 0.9))
	was.air = maxf(was.get("air", 0.0), h.lift) if h.lift > 0.02 else 0.0
	var side := int(fposmod(h.ph - 0.25, 1.0) * 2.0)
	if ch("foot", side) and h.vel > 0.12 and h.lift <= 0.02 and h.act_name in ["", "sheath"] and h.climb == "": play(BIG[ground()], (0.22 if D.low else 0.34 + 0.22 * clampf(h.vel - 0.8, 0.0, 1.0)))
	if ch("climb", int(h.position.y / 0.32) if h.climb != "" else -9) and h.climb != "": play("cloth" if h.climb == "rope" else BIG["wood" if h.climb == "ladder" else "stone"], 0.5)
	var S: Node3D = D.sling if not D.f3.on else D.f3.sling
	if up("pull", S.pull, -0.5): play("pull", 0.7)
	if up("fly", S.fly, -0.5): play("sling", 0.8)
	if up("song", S.song, -0.5): play("whistle", 1.0)
func _foes() -> void:
	var F: Node3D = D.foes; var m: Node3D = D.mob
	if (D.fight or D.f3.on) and _again("mob", m.kind + m.act, m.t):
		if m.act == "stun": play("bonk", 0.9); play("stars", 0.7, 1.0, 0.1)
		_all(FOE.get(m.kind, {}).get(m.act, []))
	if D.fight and m.big and m.act == "walk" and ch("tread", int(m.ph * 2.0)) and absf(m.vel) > 0.2: play("tread", 0.6, 1.0 if m.kind == "boss" else 0.8)
	for n in D.nums:   # хөвөх тоо: цохилт бүр энд гарна
		if seen.any(func(q): return is_same(q, n)): continue
		var s := String(n[1])
		if s == "!": play("alert", 0.6)
		elif s.ends_with("хатуу"): play("clank", 0.8)
		elif s.contains("/"): play("knot", 0.9, 1.2)
		elif n[3] == Color(1, 0.36, 0.26):
			if D.hero.act_name != "hurt" and D.hero.act_name != "down": play("hurt", 0.6)
		elif int(s) > 0: play("hit_big" if int(s) >= 13 else "hit", 0.95)
	seen = D.nums.duplicate()
	if ch("shots", F.shots.size()) and F.shots.any(func(w): return w.kind == "wave" and w.t < 0.05): play("rolling", 0.5, 0.7)
	if ch("bound", D.coil.visible) and D.coil.visible: play("creak", 0.9, 0.8)
	if up("over", D.over) and not (D.f3.on and D.f3.more()): play("win" if D.mhp <= 0.0 else "lose", 0.9, 1.0, 0.7 if D.mhp <= 0.0 else 0.4) if D.mob.kind != "avarga" or D.mhp > 0.0 else null
	if up("trans", D.trans, -0.5): play("fog", 0.8)
	if up("break", D.trans, 0.45): play("shatter", 0.7)
func _things() -> void:
	var B: Node3D = D.bag; var T: Node3D = D.tseej; var G: Node3D = D.hongor; var Q: Control = D.quest
	if ch("bag", B.open): play("panel", 0.8, 1.0 if B.open else 0.85)
	var lie: int = B.lying.size(); if lie < was.get("lie", lie): play("pickup", 0.8)
	was.lie = lie
	if ch("worn", str(B.worn)): play("cloth", 0.9)
	if up("chest", D.field.opened, -0.5): play("chest", 0.9)
	if ch("quest", Q.now): play("done" if Q.said != "" else "news", 0.7); if Q.said != "": play("news", 0.6, 1.0, 1.5)
	var talk := str(D.munkh.line, D.saga.line, D.saga.on, D.flee.line, T.line, G.line, G.scene, D.plays.map(func(s): return s.line)); if ch("talk", talk): play("tick", 0.45)
	if ch("tseej", T.state):
		if T.state == "open": play("door", 1.0, 1.0, 1.2)
		elif T.state == "page": play("page", 0.9)
	if up("flash", T.flash, 0.5): play("mirror", 0.9, 1.0 + 0.12 * T.step_)
	var a: float = T.ang[0] + T.ang[1] + T.ang[2]; if T.on and absf(a - was.get("ang", a)) > 7.0: was.ang = a; play("grind", 0.3, 1.5)
	elif not was.has("ang") or not T.on: was.ang = a
	if ch("wrong", T.wrong.size()) and not T.wrong.is_empty(): play("wrong", 0.6)
	var cuts: int = G.net; if cuts < was.get("cuts", cuts): play("chop", 0.9)
	was.cuts = cuts
	if ch("freed", G.freed) and G.freed: play("crack", 0.9)
	if ch("page", D.ard.scene) and D.ard.scene == "page": play("page", 0.9)
	var H: Node3D = G.horse; if H.visible:
		var v := 1.0 if D.fight else near(H.position, 9.0)
		if ch("gait", H.gait) and H.gait == "rear" or up("kick", 1.0 if G.aid == "scene" and G.ride > .5 and H.visible else 0.0, 0.5): play("neigh", 0.8 * maxf(v, 0.4))
		if H.gait in ["walk", "trot", "gallop"] and ch("hoof", int(H.ph * (4.0 if H.gait == "walk" else 2.0))) and v > 0.05: play("hoofs" if H.gait == "gallop" else "hoof", (0.8 if H.gait == "gallop" else 0.45) * v)

# ---- хөгжим, орчны чимээ
func music() -> String:
	if song != "": return song
	if D.saga.on: return "boss" if D.saga.name_ in ["stop", "giant", "aid1", "aid2"] else "calm"
	if D.fight or D.trans >= 0.0 and D.trans < 0.45 and D.trans_do.is_valid() and D.trans_do.get_method() == "_enter":
		return "none" if D.over > 0.0 and not D.flee.on else ("boss" if D.mob.big else "fight")
	if D.f3.on and D.f3.state in ["in", "fight"]: return "none" if D.over > 0.0 else "fight"
	return "calm"
func _want(n: String, v: float, fade: float) -> void:
	if absf(amb.get(n, 0.0) - v) > 0.04 or v == 0.0 and amb.get(n, 0.0) != 0.0: amb[n] = v; _loop(n, v, fade)
func _music(d: float) -> void:
	slow -= d; if slow > 0.0 or hush > 0: return
	slow = 0.2; var m := music(); var paused: bool = D.menu.on or D.bag.open
	for n in MAP.MUSIC: _want(n, (0.35 if paused or D.flee.on else 1.0) if n == m else 0.0, 0.5 if m in ["fight", "boss"] else 2.2)
	var p: Vector3 = D.hero.position; var q := Vector2(p.x, p.z); var out: bool = not D.fight and not D.coda.on; var w := 99.0; 
	for W in D.Field.map.water: var s: PackedFloat32Array = W[1]; for i in range(0, s.size() - 1, 8 if W[0] > 1.5 else 24): w = minf(w, q.distance_to(Vector2(s[i], s[i + 1])) - (1.0 if W[0] > 1.5 else 0.0))
	_want("oi", 0.4 if out else (0.0 if D.coda.on else 0.12), 1.5); _want("gorhi", 0.7 * pow(clampf(1.0 - w / 9.0, 0.0, 1.0), 1.5) if out else 0.0, 0.8); _want("gal", 0.6 * clampf(1.0 - q.distance_to(D.Field.FIRE) / 6.0, 0.0, 1.0) if out else (0.6 if D.coda.on and D.coda.pic.visible and D.coda.L()[2] != "card" else 0.0), 0.8)
