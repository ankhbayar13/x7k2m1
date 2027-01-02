# Дуу чимээ, хөгжим. Хаанаас ч: D.duu.play("нэр", чанга 0..1, өндөр 1.0, хэдэн секундын дараа). Нэрс duu_map.gd SFX-д, дууг нь tools/build_eleven.py бэлдэнэ (ElevenLabs), хөтөч дээр web/jangar.js тоглуулна.
# Ихэнх дууг энэ файл тоглоомын төлвийг кадр бүрд ажиглаж өөрөө гаргана: бусад файлд бараг юм бичээгүй. Шинэ дайсан, шинэ цохилтын дууг FOE, ACT хүснэгтэд нэмнэ.
# Хөгжим: music() шийднэ. Тусгай үзэгдэлд D.duu.song = "нэр" (эсвэл "none" чимээгүй) гэвэл түүнийг тоглоно, "" бол буцаад өөрөө.
extends Node
const MAP := preload("res://duu_map.gd")
const Yaria := preload("res://yaria.gd")
# үйлдэл -> [[дуу, чанга, өндөр, хойшлуулах], ...]
const ACT := {"power": [["charge", .9, .75, 0.0], ["swing_big", 1.0, .85, .56], ["slam", .8, 1.2, .64]], "hit1": [["swing", .75, 1.0, .07]], "hit2": [["swing", .75, 1.12, .06]], "stab": [["swing", .85, 1.3, .10]], "spin": [["swing_big", .7, 1.15, .09], ["swing", .6, .9, .22]], "smash": [["hop", .5, 1.0, .10], ["swing_big", 1.0, .92, .34], ["slam", .5, 1.45, .45]], "hit3": [["swing_big", .9, 1.0, .16]], "roll": [["roll", .7, 1.0, 0.0]], "hop": [["hop", .6, 1.0, 0.0]], "flip": [["hop", .7, 1.0, 0.0], ["swing", .25, .7, .25]], "draw": [["draw", .8, 1.0, .06]], "sheath": [["sheath", .6, 1.0, .50]], "hurt": [["hurt", .85, 1.0, 0.0], ["hit", .35, .8, 0.0]], "down": [["hurt", 1.0, .85, 0.0], ["fall", .9, 1.0, .45]], "vault": [["climb", .8, 1.0, .1]]}
# мангас бүр өөрийн дуутай: navch, yast, ervee, mogoi, hojuul, aalz, caw (хэрээ), croak (мэлхий), avarga; төгсгөлдөө _s, yelp нь богино хэсэг. roar, rage, growl Урт цагаан мангас
const FOE := {
	"navch": {"alert": [["navch", .9, 1.0, 0.0]], "wind_leap": [["yelp", .7, 1.0, 0.0], ["leaf", .6, .8, 0.0]], "leap": [["swing_low", .5, 1.4, 0.0]], "wind_sweep": [["leaf", .7, 1.0, 0.0], ["yelp", .5, .85, 0.0]], "sweep": [["swing_low", .6, 1.6, 0.0], ["leaf", .6, 1.3, 0.0]], "hurt": [["leaf", .4, 1.2, 0.0]], "die": [["foe_die", .8, 1.15, 0.0], ["yelp", .8, .8, 0.0], ["leaf", .7, .7, .1]]},
	"yast": {"alert": [["yast", .9, 1.0, 0.0]], "tuck": [["stone_put", .6, 1.1, 0.0]], "wind_roll": [["yast_s", .7, 1.0, 0.0], ["grind", .6, 1.0, 0.0]], "roll": [["rolling", .9, 1.0, 0.0]], "dizzy": [["stone_put", .9, .8, 0.0], ["stars", .4, .8, .25]], "die": [["foe_die", .8, .85, 0.0], ["yast_s", .8, .75, 0.0]]},
	"ervee": {"alert": [["ervee", .9, 1.0, 0.0]], "wind_spit": [["charge", .6, 1.0, 0.0]], "spit": [["orb", .7, 1.0, 0.0]], "wind_dive": [["ervee_s", .8, 1.1, 0.0], ["flutter", .5, 1.2, 0.0]], "dive": [["flutter", .8, .9, 0.0]], "fall": [["flutter", .6, .7, 0.0]], "die": [["foe_die", .7, 1.35, 0.0], ["ervee_s", .8, .8, 0.0]]},
	"mogoi": {"alert": [["mogoi", .9, 1.0, 0.0]], "sink": [["burrow", .8, 1.0, 0.0]], "under": [["dig", .5, .8, 0.0]], "wind_pop": [["dig", .7, 1.2, 0.0]], "pop": [["burst", .9, 1.0, 0.0]], "wind_bite": [["mogoi_s", .8, 1.0, 0.0]], "bite": [["swing_low", .6, 1.5, 0.0]], "die": [["foe_die", .8, .95, 0.0], ["mogoi_s", .8, .75, 0.0]]},
	"hojuul": {"alert": [["hojuul", .9, 1.0, 0.0], ["creak", .5, 1.1, 0.0]], "wind_rise": [["creak", .6, 1.4, 0.0], ["dig", .5, 1.1, 0.0]], "rise": [["burst", .9, 1.1, 0.0], ["swing_big", .6, .8, .05]], "wind_slam": [["hojuul_s", .8, 1.0, 0.0], ["creak", .5, .9, 0.0]], "slam": [["swing_low", .6, 1.1, 0.0], ["slam", .7, 1.25, .12]], "sit": [["creak", .5, .7, 0.0]], "hurt": [["chop", .4, .9, 0.0]], "die": [["foe_die", .8, .75, 0.0], ["crack", .7, .9, .1], ["hojuul_s", .7, .75, 0.0]]},
	"aalz": {"alert": [["aalz", .9, 1.0, 0.0]], "wind_web": [["aalz_s", .7, 1.2, 0.0]], "spit": [["web", .9, 1.0, 0.0]], "wind_leap": [["aalz_s", .8, .95, 0.0]], "leap": [["swing_low", .5, 1.4, 0.0]], "hurt": [["aalz_s", .4, 1.4, 0.0]], "die": [["foe_die", .8, 1.2, 0.0], ["aalz_s", .8, .75, 0.0]]},
	"heree": {"alert": [["caw", .9, 1.0, 0.0]], "wind_dive": [["caw", .8, 1.08, 0.0]], "dive": [["swing_low", .6, 1.5, 0.0]], "stuck": [["chop", .8, .8, 0.0], ["caw_s", .5, 1.25, .2]], "wind_gust": [["flutter", .8, 1.0, 0.0]], "gust": [["flutter", 1.0, .8, 0.0], ["fog", .5, 1.3, 0.0]], "up": [["flutter", .7, 1.0, 0.0]], "fall": [["caw_s", .8, 1.2, 0.0]], "die": [["caw", .9, .75, 0.0], ["foe_die", .6, 1.2, .1]]},
	"melhii": {"alert": [["croak", .9, 1.0, 0.0]], "wind_hop": [["croak_s", .8, 1.1, 0.0]], "hop": [["hop", .8, .7, 0.0], ["splash", .6, 1.0, .60], ["slam", .5, 1.35, .60]], "wind_tongue": [["croak_s", .6, 1.3, 0.0]], "tongue": [["web", .8, 1.25, 0.0]], "wind_puff": [["croak", .7, .8, 0.0]], "puff": [["croak", 1.0, .7, 0.0], ["fog", .5, 1.4, 0.0]], "die": [["foe_die", .8, .85, 0.0], ["croak_s", .7, .7, .1]]},
	"suuder": {"alert": [["mirror", .8, .7, 0.0]], "wind_leap": [["swing_low", .5, 1.5, 0.0]], "leap": [["swing", .8, .85, 0.0]], "wind_sweep": [["swing_low", .5, 1.2, 0.0]], "sweep": [["swing_big", .8, .9, .04]], "wind_slam": [["charge", .6, .8, 0.0]], "slam": [["swing_big", .9, .8, .10], ["slam", .8, 1.1, .40]], "hop": [["cloth", .8, .9, 0.0]], "sink": [["fog", .9, 1.1, 0.0]], "wind_pop": [["fog", .6, 1.5, 0.0]], "pop": [["burst", .7, .8, 0.0], ["swing", .7, .8, .05]], "die": [["fog", 1.0, .8, 0.0]]},
	"boss": {"roar": [["roar", 1.0, 1.0, .35]], "wind_slam": [["growl", .7, 1.0, 0.0]], "wind_low": [["growl", .6, 1.12, 0.0]], "wind_high": [["growl", .6, 1.2, 0.0]], "wind_jump": [["growl", .8, .88, 0.0]], "slam": [["swing_low", .7, .9, 0.0], ["slam", 1.0, 1.0, .12]], "low": [["swing_low", .9, 1.0, 0.0]], "high": [["swing_low", .9, 1.15, 0.0]], "jump": [["swing_low", .7, .7, 0.0], ["slam", 1.0, .88, .68]], "kneel": [["growl", .9, .75, 0.0], ["slam", .7, 1.1, .55]], "stomp": [["slam", .9, 1.1, .09]], "wind_stomp": [["growl", .6, 1.05, 0.0]], "stagger": [["growl", .9, .8, 0.0]], "wind_tree": [["growl", .8, .8, 0.0]], "tree": [["swing_low", 1.0, .8, 0.0]], "crush": [["swing_low", .8, .8, .75], ["burst", 1.0, .85, .92], ["slam", .8, 1.0, .92]], "recoil": [["growl", .6, 1.2, .1]], "threat": [["rage", .6, 1.0, 0.0]], "leave": [["fog", .9, .85, .3]]},
	"avarga": {"roar": [["avarga", 1.0, 1.0, .1]], "wind_slam": [["creak", .7, 1.0, 0.0], ["avarga_s", .6, 1.0, 0.0]], "wind_pound": [["creak", .7, 1.15, 0.0], ["avarga_s", .6, 1.1, 0.0]], "wind_root": [["creak", .8, .8, 0.0]], "wind_grab": [["creak", .8, .7, 0.0], ["avarga_s", .7, .88, 0.0]], "wind_sweep": [["creak", .8, 1.3, 0.0]], "slam": [["slam", 1.0, .8, .13]], "pound": [["slam", 1.0, .9, .12]], "root": [["burst", 1.0, .8, 0.0]], "grab": [["burst", 1.0, .8, 0.0]], "hold": [["burst", 1.0, .7, 0.0], ["creak", .7, .9, .2]], "sweep": [["swing_low", 1.0, .75, 0.0]], "still": [["mirror", .7, .7, 0.0]], "flinch": [["avarga_s", .7, 1.2, .05]], "stagger": [["avarga_s", .9, .8, 0.0], ["creak", .8, .8, .1]], "wind_stomp": [["creak", .7, .95, 0.0]], "stomp": [["slam", .9, 1.0, .09]], "pain": [["avarga", .8, 1.15, 0.0]], "die": [["knot", 1.0, .7, 0.0], ["heal", 1.0, 1.0, .7]]}}
const BIG := {"wood": "step_wood", "stone": "step_stone", "water": "step_water", "dirt": "step"}
var D: Node
var js: Object
var hush := 3                        # эхний хэдэн кадрт (ачаалсны дараа ч) зөвхөн төлвийг санана, дуугарахгүй
var song := ""                       # үзэгдэл өөрөө хөгжмөө сонгох
var log: Array = []                  # шалгалтад: [кадр, нэр, чанга, өндөр, хойшлуулах], хөтөч дээр хоосон
var rng := RandomNumberGenerator.new()   # тоглоомын санамсаргүйд нөлөөлөхгүй
var was := {}; var seen: Array = []; var now_song := "?"; var amb := {}; var slow := 0.0; var beat := 0.0; var tone := {}
var clock := 0.0; var last := {}     # last: дуу бүр хамгийн сүүлд хэзээ гарсан
var foggy := false; var tea := false; var wild := 20.0; var whine := 6.0
const GAP := {"shout": 5.0, "rope": .55, "climb": .4, "scared": 9.0, "mirror": .5, "navch": 1.4, "yast": 1.4, "ervee": 1.4, "mogoi": 1.4, "hojuul": 1.2, "aalz": 1.4, "caw": 1.0, "croak": 1.0, "avarga_s": 1.6, "growl": .5, "dig": .16, "splash": .5}   # ийм ойрхон давтахгүй

func _ready() -> void: process_priority = 10; js = D.save.js if D.save else null
func play(n: String, vol := 1.0, pitch := 1.0, wait := 0.0) -> void:
	if not MAP.SFX.has(n): push_warning("no sound: " + n); return
	if hush > 0 or clock - float(last.get(n, -99.0)) < float(GAP.get(n, 0.0)): return
	last[n] = clock; pitch *= 1.0 + rng.randf_range(-0.04, 0.04) if MAP.SFX[n][2] else 1.0
	if js: js.play(n, vol, pitch, wait)
	else: log.append([Engine.get_process_frames(), n, vol, pitch, wait])
func levels(o: Dictionary) -> void: if js: js.levels(o.music, o.sfx, o.voice)
func _loop(n: String, vol: float, fade: float) -> void:
	if js: js.loop(n, vol, fade)
	else: log.append([Engine.get_process_frames(), "~" + n, vol, 1.0, fade])
func ch(k: String, v: Variant) -> bool: var old: Variant = was.get(k); was[k] = v; return old != null and old != v   # өөрчлөгдсөн үү
func up(k: String, v: float, over := 0.0) -> bool: var old: float = was.get(k, v); was[k] = v; return old <= over and v > over   # босгыг давсан уу
func _all(L: Array, f := 1.0) -> void: for s in L: play(s[0], s[1] * f, s[2], s[3])
func near(p: Vector3, r: float) -> float: return clampf(1.0 - D.hero.position.distance_to(p) / r, 0.0, 1.0)

func _process(d: float) -> void:
	clock += d; _hero(); _foes(); _things(); _yaria(); _music(d); if hush > 0: hush -= 1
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
	if _again("act", h.act_name, h.act_t) and ACT.has(h.act_name): _all(ACT[h.act_name]); if rng.randf() < {"smash": .55, "hit3": .35, "spin": .20, "hit1": .06, "hit2": .06, "stab": .08}.get(h.act_name, 0.0): play("shout", .8, 1.0, .30 if h.act_name == "smash" else .08)   # Жангар хааяа л хашхирна
	if up("lift", h.lift, 0.02) and D.jv > 0.5: play("jump", 0.6)
	if h.lift <= 0.02 and was.get("air", 0.0) > 0.12: play(BIG[ground()], 0.9, 0.8); play("land", minf(1.0, was.air * 0.9))
	was.air = maxf(was.get("air", 0.0), h.lift) if h.lift > 0.02 else 0.0
	var side := int(fposmod(h.ph - 0.25, 1.0) * 2.0)
	if ch("foot", side) and h.vel > 0.12 and h.lift <= 0.02 and h.act_name in ["", "sheath"] and h.climb == "": play(BIG[ground()], (0.22 if D.low else 0.34 + 0.22 * clampf(h.vel - 0.8, 0.0, 1.0)))
	if ch("climb", int(h.position.y / 0.32) if h.climb != "" else -9) and h.climb != "": play("climb" if h.climb == "holds" else "rope", 0.6)
	var S: Node3D = D.sling if not D.f3.on else D.f3.sling
	if up("pull", S.pull, -0.5): play("pull", 0.7)
	if up("fly", S.fly, -0.5): play("sling", 0.8)
	if up("song", S.song, -0.5): play("whistle", 1.0)
func _foes() -> void:
	var F: Node3D = D.foes; var m: Node3D = D.mob
	if ch("f3", D.f3.on) and D.f3.on and m.kind in ["ervee", "heree"]: _all(FOE[m.kind].alert)   # тэд шууд дээш нисдэг
	if _again("mob", m.kind + m.act, m.t) and (D.fight or D.f3.on):
		if m.act == "stun": play("bonk", 0.9); play("stars", 0.7, 1.0, 0.1)
		if m.kind == "boss" and m.act == "roar" and m.stage > 0: play("rage", 1.0, 1.0, .2)
		else: _all(FOE.get(m.kind, {}).get(m.act, []))
	if D.fight and m.big and m.act == "walk" and ch("tread", int(m.ph * 2.0)) and absf(m.vel) > 0.2: play("tread", 0.6, 1.2 if m.kind == "boss" else 0.95)
	for n in D.nums:   # хөвөх тоо: цохилт бүр энд гарна
		if seen.any(func(q): return is_same(q, n)): continue
		var s := String(n[1])
		if s == "!":
			if n[3] == Color(1, .36, .26): play("scared", .7, .85)
			elif not D.f3.on: play("alert", 0.7)
		elif s.begins_with("+"): play("pickup", 0.6, .9)
		elif s.ends_with("хатуу"): play("clank", 0.8)
		elif s.contains("/"): play("knot", 0.9, 1.2)
		elif n[3] == Color(1, 0.36, 0.26):
			if D.hero.act_name != "hurt" and D.hero.act_name != "down": play("hurt", 0.6)
		elif int(s) > 0: play("hit_big" if int(s) >= 13 else "hit", 0.95)
	seen = D.nums.duplicate()
	if ch("shots", F.shots.size()) and F.shots.any(func(w): return w.kind == "wave" and w.t < 0.05): play("rolling", 0.5, 0.7)
	if ch("bound", D.coil.visible) and D.coil.visible: play("creak", 0.9, 0.8)
	if ch("fell", D.over > 0.0 and D.mhp <= 0.0 and D.fight) and was.fell and D.mob.big: play("last", .9)
	if up("over", D.over) and not (D.f3.on and D.f3.more()): play("win" if D.mhp <= 0.0 else "lose", 0.9, 1.0, 0.7 if D.mhp <= 0.0 else 0.4) if D.mob.kind != "avarga" or D.mhp > 0.0 else null
	if up("trans", D.trans, -0.5): play("fog", 0.8)
	if up("break", D.trans, 0.45): play("shatter", 0.7)
func _things() -> void:
	var B: Node3D = D.bag; var T: Node3D = D.tseej; var G: Node3D = D.hongor; var Q: Control = D.quest
	if ch("bag", B.open): play("panel", 0.8, 1.0 if B.open else 0.85)
	var lie: int = B.lying.filter(func(w): return not w[0] in B.I.DROP).size(); if lie < was.get("lie", lie): var what: String = str(B.toast[0]) if not B.toast.is_empty() else ""; play({"tulhuur": "key", "zoos": "coin"}.get(what, "pickup"), 0.9)
	was.lie = lie
	if ch("worn", str(B.worn)): play("cloth", 0.9)
	if up("chest", D.field.opened, -0.5): play("key", .9); play("chest", 0.9, 1.0, .45)
	if ch("quest", Q.now): play("done" if Q.said != "" else "news", 0.7); if Q.said != "": play("news", 0.6, 1.0, 1.5)
	var talk := str(D.munkh.line, D.saga.line, D.saga.on, D.flee.line, T.line, G.line, G.scene, D.plays.map(func(s): return s.line)); if ch("talk", talk): play("tick", 0.45)
	if ch("mline", D.munkh.line) and D.munkh.line == 0: play("scared", .8)
	if ch("fear", D.munkh.body.face.mood == "scared") and was.fear and D.munkh.state == "follow": play("scared", .5)
	if ch("tseej", T.state):
		if T.state == "open": play("door", 1.0, 1.0, 1.2)
		elif T.state == "page": play("page", 0.9)
	if up("flash", T.flash, 0.5): play("mirror", 0.9, 1.0 + 0.12 * T.step_)
	var a: float = T.ang[0] + T.ang[1] + T.ang[2]; if T.on and absf(a - was.get("ang", a)) > 7.0: was.ang = a; play("mirror", 0.4)
	elif not was.has("ang") or not T.on: was.ang = a
	if ch("wrong", T.wrong.size()) and not T.wrong.is_empty(): play("wrong", 0.6)
	var cuts: int = G.net; if cuts < was.get("cuts", cuts): play("chop", 0.9)
	was.cuts = cuts
	if ch("freed", G.freed) and G.freed: play("crack", 0.9)
	if ch("page", D.ard.scene) and D.ard.scene == "page": play("page", 0.9)
	var H: Node3D = G.horse; if H.visible:
		var v := 1.0 if D.fight else near(H.position, 9.0)
		if ch("gait", H.gait) and H.gait == "rear" or up("kick", 1.0 if G.aid == "scene" and G.ride > .5 and H.visible else 0.0, 0.5): play("neigh", 0.8 * maxf(v, 0.4))
		if H.gait in ["walk", "trot"] and ch("hoof", int(H.ph * (4.0 if H.gait == "walk" else 2.0))) and v > 0.05: play("hoof", 0.45 * v)

# ---- дүрүүдийн яриа (yaria.gd): одоо хэлж байгаа мөр солигдоход өмнөх дуу зогсоод шинэ нь эхэлнэ
func spoken() -> Array:   # [бичвэр, аль мөр, дараагийн бичвэр]
	var M: Node3D = D.munkh; if M.talking(): return [M.LINES[M.line][1], "m%d" % M.line, _after(M.LINES, M.line)] if M.line >= 0 and M.line < M.LINES.size() else ["", "", ""]
	for s in [D.saga, D.hongor, D.coda]: if s.on and s.line >= 0 and s.line < s.play.size(): return [str(s.L()[1]), str(s.name, s.play.size(), s.play[0], s.line), _after(s.play, s.line)]   # хэдэн үзэгдэл нэг файлд: эхний мөр нь ялгана
	if D.tseej.on and D.tseej.talking() and D.tseej.line >= 0 and D.tseej.line < D.tseej.PLAY[D.tseej.state].size(): return [str(D.tseej.L()[1]), str("s", D.tseej.state, D.tseej.line), _after(D.tseej.PLAY[D.tseej.state], D.tseej.line)]
	if D.flee.on and D.flee.line >= 0 and D.flee.line < D.flee.seq.size(): return [str(D.flee.L_()[1]), "f" + str(D.flee.at_()), _after(D.flee.seq.map(func(q): return D.flee.SAY[q]), D.flee.line)]
	if D.naimaa.on and D.naimaa.scene == "shop": return [D.naimaa.note[0], "n%d" % D.naimaa.notes, ""]
	for s in D.plays: if s.on:
		if s.has_method("talking") and s.talking() and s.has_method("L_"): return [str(s.L_()[1]), str(s.name, s.scene, s.line), _after(s.play, s.line)]
		var w := str(s.get("doc")) if s.get("doc") else ""; return [w, "d" + w, ""]
	return [M.word, "w" + M.word, ""]
func _after(L: Array, i: int) -> String:   # дараагийн дуутай мөр: урьдчилж татна
	for l in L.slice(i + 1): var n: String = Yaria.clip(Yaria.text(str(l[1]))); if n != "": return n
	return ""
var saying := ""; var loose := false
func _yaria() -> void:
	var S := spoken(); if not ch("said", S[1]): return
	var n: String = Yaria.clip(S[0]) if hush <= 0 else ""
	if S[0] == "" and S[1] in ["d", "w"] and saying != "" and loose: return   # тоглолт зогсоодоггүй үг: бичвэр нь алга болсон ч дуугаа дуусгана
	loose = S[1].left(1) in ["d", "w"]
	if n == "" and saying == "": return
	saying = n
	if js: js.talk(n, S[2])
	else: log.append([Engine.get_process_frames(), "@" + n, 1.0, 1.0, 0.0])

# ---- хөгжим, орчны чимээ. Зэрэг ганц хөгжим; орчны чимээ нэг дор 2-3-аас илүүгүй
func place() -> String:   # чөлөөтэй хэсэх үеийн хөгжим
	if D.road.ended: return "calm"
	if D.road.awake: return "end"
	var q := Vector2(D.hero.position.x, D.hero.position.z); var F: Script = D.Field
	if q.y < F.LAND.end.y + 1.0 and q.y > F.LAND.position.y: return "sahiul"
	foggy = F.wilt(q.y) > (.22 if foggy else .32); tea = q.distance_to(F.SEER) < (9.0 if tea else 7.0); return "manan" if foggy and not tea else "calm"
func near_boss() -> bool:   # ялаагүй боссын ойролцоо бараг чимээгүй болно
	for f in D.foes.all.slice(-2): if f.on and not f.calm and f.position.distance_to(D.hero.position) < 13.0: return true
	return false
func music() -> String:
	if song != "": return song
	if D.saga.on: return {"heal": "end", "giant": "none", "meet": "none"}.get(D.saga.name_, "boss")
	if D.fight or D.trans >= 0.0 and D.trans < 0.45 and D.trans_do.is_valid() and D.trans_do.get_method() == "_enter":
		return "none" if D.over > 0.0 and not D.flee.on else ("boss" if D.mob.big else "fight")
	if D.f3.on and D.f3.state in ["in", "fight"]: return "none" if D.over > 0.0 and not D.flee.on else ("boss" if D.f3.m.big else "suuder" if D.f3.m.kind == "suuder" else "fight")
	return "none" if near_boss() or D.nuuts.hushed() else place()
func _want(n: String, v: float, fade: float) -> void:
	if absf(amb.get(n, 0.0) - v) > 0.04 or v == 0.0 and amb.get(n, 0.0) != 0.0: amb[n] = v; _loop(n, v, fade)
func _soon(n: String) -> void: if js and not last.has("~" + n): last["~" + n] = clock; js.soon(n)   # урьдчилж татна
func _music(d: float) -> void:
	slow -= d; if slow > 0.0 or hush > 0: return
	slow = 0.2; var m := music(); var paused: bool = D.menu.on or D.bag.open; var F: Script = D.Field; var hot: bool = m in ["fight", "boss", "suuder"]
	for n in MAP.MUSIC: _want(n, (0.35 if paused or D.flee.on else .55 if D.kino.on else 1.0) if n == m else 0.0, 0.5 if hot else 2.8)
	_soon("fight"); if m == "none": _soon("boss")
	var p: Vector3 = D.hero.position; var q := Vector2(p.x, p.z); var out: bool = not D.fight and not D.coda.on; var w := [99.0, 99.0]
	for W in F.map.water: var s: PackedFloat32Array = W[1]; var big := int(W[0] > 1.5); for i in range(0, s.size() - 1, 8 if big else 24): w[big] = minf(w[big], q.distance_to(Vector2(s[i], s[i + 1])) - float(big))
	var land: bool = q.y < F.LAND.end.y + 1.0 and q.y > F.LAND.position.y; var healed: bool = D.road.awake; var wl: float = 0.0 if healed else F.wilt(q.y); var ger: bool = D.ger.on and D.ger.inside.visible
	var k := (0.0 if not out else .45 if D.f3.on else .25 if ger else .45 if m == "none" else 1.0); var gol := pow(clampf(1.0 - w[1] / 15.0, 0.0, 1.0), 1.4); var bog := pow(clampf(1.0 - (q.distance_to(F.SWAMP) - 3.5) / 8.0, 0.0, 1.0), 1.3) if land else 0.0; var calm_ := k * (1.0 - .65 * maxf(gol, bog))   # усны дэргэд бусад нь намдана
	var hill: float = smoothstep(1.0, 3.4, p.y); var raft: bool = out and (D.davaa.on and D.davaa.scene == "sal" or D.gol.on and D.gol.phase == "go")
	var L := {"shuvuu": calm_ * (.35 if land else .9 * (1.0 - smoothstep(.08, .30, wl)) * (1.0 - .5 * hill)), "salhi": calm_ * ((.30 if land else .40) + .45 * hill) + (.20 * k if D.salhi.g >= 0.0 else 0.0) + (.45 if D.kino.on and D.kino.GATE.has(D.kino.key()) else 0.0), "har": calm_ * (0.0 if land else .75 * smoothstep(.30, .60, wl) * (.4 if tea else 1.0)),
		"gol": k * .95 * gol * (.6 if raft else 1.0), "gorhi": k * .8 * pow(clampf(1.0 - w[0] / 9.0, 0.0, 1.0), 1.5), "sal": .9 if raft else 0.0, "namag": k * .9 * bog,
		"gal": (0.0 if D.kino.GATE.has(D.kino.key()) else .8) if D.kino.on and D.kino.scene == "fire" else .7 if ger and D.ger.fire.visible else (.7 * clampf(1.0 - minf(q.distance_to(F.FIRE), q.distance_to(D.kino.GAL) if D.kino.camp else 99.0) / 6.0, 0.0, 1.0) if out else (.6 if D.coda.on and D.coda.pic.visible and D.coda.L()[2] != "card" else 0.0)),
		"zurh": 0.0 if paused or D.over > 0.0 or not (D.fight or D.f3.on) or D.hp <= 0.0 or D.flee.on or D.saga.on else 1.0 * (1.0 - smoothstep(.22, .34, D.hp / D.bag.stat("hp"))),
		"mori": 0.0 if paused or not D.hongor.horse.visible or D.hongor.horse.gait != "gallop" else (.9 if D.fight else near(D.hongor.horse.position, 14.0))}
	for n in L: _want(n, snappedf(L[n], .01), .25 if n == "mori" else .6 if n in ["zurh", "sal"] or n == "salhi" and D.salhi.g >= 0.0 else 1.6)
	if not out or paused or D.f3.on: return
	if foggy and not tea and m == "manan":   # харанхуй ойд хааяа шар шувуу, холын чоно
		wild -= .2; if wild <= 0.0: wild = rng.randf_range(26.0, 50.0); var o := rng.randf() < .75; play("owl" if o else "howl", rng.randf_range(.35, .6) if o else .25)
	var C: Node3D = D.gol.who.beltreg; if C.visible and not D.gol.on and near(C.position, 7.0) > 0.0: whine -= .2; if whine <= 0.0: whine = rng.randf_range(7.0, 12.0); play("pup", .7 * near(C.position, 9.0))   # шархтай бэлтрэг гинших
