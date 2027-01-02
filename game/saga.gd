# Ойн аваргын үзэгдлүүд (docs/ZOHIOL.txt, 5, 6): "giant" Урт цагаан мангастай тулалдахын өмнө (4.3-ын өмнөх), "meet" алчуур (хоёулаа газрын зураг дээр, нэг удаа), "stop" 3-р үеийн эхэнд Мөнх зогсооно (тулааны талбар), "heal" эдгэрсний дараах яриа. D = demo.gd
# Мөр: [хэн: a аварга (giant-д мангас), m Мөнх, j Жангар, t Жангарын бодол, hush чимээгүй; бичвэр; Жангарын сэтгэл; Мөнхийн сэтгэл; аваргын царай; аваргын поз; ярьж буй хүний дохио (munkh.gd GEST)]. Аваргын 12 царай foe_avarga.gd FACE-д
extends Node3D
const YELLOW := Color(1.0, 0.85, 0.47)
const F := preload("res://field.gd")
const Yaria := preload("res://yaria.gd")
const PLAY := {
	"meet": [
		["m", "Ээжийн алчуур…", "sad", "sad", "grim", "idle", "", ],
		["m", "Энэ мод урьд нь энд байгаагүй…", "calm", "doubt", "sleep", "tree", "tree"],
		["hush", "", "wow", "wow", "sleep", "tree", "wake"],       # навч нь сэрхийж, нүд нь нээгдэнэ
		["hush", "", "wow", "scared", "snarl", "uproot", "uproot"],   # үндсээ сугалан босож эргэнэ
		["hush", "", "wow", "scared", "grim", "idle", "tower"],    # доороос дээш: дэлгэцэнд багтахгүй, сүүдэр нь хоёрыг хучна
		["m", "Энэ… энэ мод амьд байна!", "wow", "scared", "snarl", "idle", "beg"],
		["j", "Миний ард бай.", "bold", "scared", "snarl", "idle", "open"],
		["hush", "", "bold", "scared", "roar", "roar", "ring"]],   # архирахад газраас үндэс цухуйж талбайг хаана, нэр нь гарна. Тэр чигтээ тулаан руу (boss4.gd)
	"stop": [
		["m", "Жангар, боль! Энэ чинь тэр… Энэ чинь сахиул!", "wow", "scared", "pain", "pain", "cheer"],
		["m", "Ээжийн исгэрээ… Би исгэрье!", "calm", "bold", "pain", "pain", "self"],
		["t", "Сүүдэр байгаа газар түүнийг үүсгэсэн юм заавал бий…", "bold", "calm", "pain", "pain", ""]],
	"aid1": [   # 2-р үе: Хонгорын хоёр сэлэм. Дохио нь hongor.gd aid_step, aid_view-ийн үе
		["hush", "", "angry", "angry", "snarl", "hold", "vain"],
		["hush", "", "wow", "wow", "snarl", "hold", "ride"],
		["h", "Энэ удаа хоцрохгүй!", "smile", "happy", "snarl", "hold", "bold"],
		["hush", "", "wow", "wow", "snarl", "hold", "cut"],
		["hush", "", "wow", "scared", "rage", "hold", "cross"],
		["h", "Жангар, одоо! Би удаан барьж чадахгүй!", "angry", "scared", "rage", "hold", "beg"],
		["hush", "", "angry", "bold", "rage", "hold", "throw"]],
	"aid2": [
		["hush", "", "angry", "wow", "pain", "pain", "loose"],
		["h", "Алтанцээж хаалгаа онгорхой орхисон байна лээ.", "smile", "happy", "pain", "pain", "bold"],
		["h", "Миний чадах нь энэ. Үлдсэнийг нь чамд даатгалаа, Жангар.", "bold", "wow", "pain", "pain", "kneel"],
		["h", "Тэд чамд явуулсан юм.", "wow", "wow", "pain", "pain", "offer", "gift"],
		["hush", "", "smile", "happy", "pain", "pain", "charm", "gift"],
		["hush", "", "wow", "wow", "rage", "wind_sweep", "fling", "gift"],   # аварга гараараа савж, Хонгор өвсөн дээр шидэгдэн ухаан алдана
		["hush", "", "angry", "scared", "rage", "sweep", "down", "gift"]],
	"giant": [
		["hush", "", "wow", "wow", "", "idle", "net"],     # торон доторх гурван хүн; Жангар тэдэн рүү гүйнэ
		["hush", "", "wow", "scared", "", "idle", "quake"],  # чимээгүй, газар доргино
		["hush", "", "wow", "scared", "", "walk", "eyes"],   # манан дотроос улаан хоёр нүд
		["hush", "", "wow", "scared", "", "crush", "crush"], # гарч ирээд хадыг бут цохино
		["hush", "", "wow", "scared", "", "idle", "pan"],    # камер хөлөөс нь толгой руу, Мөнх нуугдана
		["a", "Эднийг манаад уйдаж байлаа. Жижигхэн хоёр амттан өөрсдөө хүрээд ирэх нь тэр.", "wow", "scared", "", "idle", ""],
		["m", "Энэ… энэ ярьдаг юм байна!", "wow", "scared", "", "idle", "guard"],
		["j", "Чи мангас ярьдаггүй гэсэн биз дээ.", "calm", "scared", "", "idle", ""],
		["m", "Урьд нь ярьдаггүй байсан!", "calm", "scared", "", "idle", ""],
		["hush", "", "bold", "scared", "", "roar", "blow"]],  # архирахад Жангар ухарч, нэр нь гарна. Тэр чигтээ тулаан руу (boss3.gd)
	"heal": [
		["hush", "", "wow", "wow", "sleep", "sit", ""],
		["a", "Үүнийг… би хийсэн үү?", "calm", "sad", "wow", "sit", ""],
		["hush", "", "sad", "sad", "sad", "sit", ""],
		["m", "Та биш. Сүүдэр.", "calm", "kind", "sad", "sit", "open"],
		["a", "Бяцхан Мөнх. Чи том болжээ.", "smile", "sad", "kind", "offer", ""],
		["hush", "", "kind", "cry", "calm", "offer", ""],
		["j", "Хүмүүс минь хаана байна?", "sad", "cry", "soft", "sit", "open"],
		["a", "Хар хүч тэднийг уулсын цаана авч явсан. Би харсан.", "wow", "sad", "sad", "sit", ""],
		["a", "Зогсоох гэсэн боловч хар зангилаа намайг барьчихсан байсан. Тэд амьд байгаа.", "calm", "wow", "stern", "sit", ""],
		["m", "Ээж, аав бас уу?", "calm", "wow", "soft", "sit", "self"],
		["a", "Хоёулаа хамт байгаа.", "smile", "smile", "kind", "sit", ""],
		["a", "Ээж чинь алчуураа чамд зориулж үлдээсэн. Чамайг ирнэ гэж мэдэж байсан.", "smile", "cry", "kind", "sit", ""],
		["a", "Энэ сэлмийг би таньж байна…", "wow", "calm", "wow", "touch", ""],
		["j", "Та юу мэддэг юм бэ?", "wow", "calm", "soft", "touch", "chest"],
		["a", "Хариулт нь надад биш, Бумбын оронд бий.", "calm", "wow", "calm", "sit", ""],
		["m", "Бумбын орон гэж юу вэ?", "calm", "wow", "soft", "sit", ""],
		["a", "Өвөл нь хүйтэн биш, зун нь халуун биш. Хэн ч хорин таван наснаас цааш хөгширдөггүй, хэн ч үхдэггүй нутаг.", "wow", "wow", "laugh", "sit", ""],
		["a", "Зам нь уулсын цаагуур, хүмүүсийг чинь авч явсан зүгт.", "calm", "calm", "soft", "sit", ""],
		["j", "Тэгвэл бидний зам нэг юм байна.", "bold", "happy", "kind", "sit", "chest"],
		["a", "Чи намайг ялж чадах байсан. Гэвч гараа татсан.", "calm", "calm", "kind", "sit", ""],
		["a", "Унтаж байгаа хүчийг уур биш, энэ л сэрээдэг юм. Цаг нь болоогүй байна.", "wow", "calm", "soft", "touch", ""],
		["hush", "", "wow", "wow", "kind", "touch", "gold"],   # сэлэм нэг агшин бүлээцээд, дахин чимээгүй болно
		["a", "Яарах хэрэггүй. Зам чинь дөнгөж эхэлж байна.", "calm", "calm", "kind", "sit", ""],
		["hush", "", "wow", "wow", "soft", "idle", "stand"],
		["a", "Би бусад ой, байгалиа сэргээнэ. Их ажил хүлээж байна.", "calm", "calm", "kind", "idle", ""],
		["m", "Бид энэ ойгоор яаж гарах вэ? Зам нь төөрүүлдэг шүү дээ.", "calm", "doubt", "soft", "idle", "open"],
		["a", "Одоо төөрүүлэхгүй. Ой та нарыг таньдаг болсон. Амархан гарна аа.", "smile", "wow", "laugh", "idle", ""],
		["hush", "", "wow", "wow", "kind", "bless", "path"],   # моднууд хоёр тийш бөхийж, гэрэлтэй зам нээгдэнэ
		["m", "Дахиад исгэрвэл ирэх үү?", "smile", "sad", "soft", "idle", "self"],
		["a", "Хаана ч байсан сонсоно.", "smile", "happy", "kind", "idle", ""],
		["hush", "", "smile", "happy", "kind", "walk", "leave"]]}   # ойн гүн рүү алхана, гишгэсэн газраас нь ногоорно; дараа нь road.gd farewell()
const STAND := Vector3(1.2, 0, -2.9) # Урт цагаан мангас ярихдаа зогсох газар, хаанаас алхаж гарах (home-оос)
const BACK := Vector3(1.9, 0, -4.6)
const FACE_A := 62.0                 # ярианд аварга энэ зүг рүү, хоёр баатар өөдөөс нь
const AT_J := Vector3(2.45, 0, 0.75)
const AT_M := Vector3(1.45, 0, 1.85)
const CLOTH := Vector3(1.1, 0, 3.0)  # алчуур аваргаас
var D: Node
var fig: Node3D                      # ярьж буй том дүр: Ойн аварга эсвэл Урт цагаан мангас
var on := false; var name_ := ""; var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var met := false; var greeted := false
var aim := Vector3.ZERO; var far := 8.0; var turn := 0.0; var lift := 13.0
var cloth: MeshInstance3D
var play: Array = []; var hurry := false
const SAY := {   # Хонгорын үзэгдэл: киноны хэв (kino.gd film): дууны урт, [хадмал хэзээ, хадмал]
	"Энэ удаа хоцрохгүй шүү!": [1.85], "Жангар, одоо! Би удаан барьж дийлэхгүй!": [3.40], "Май! Тэр хүмүүс чамд явуулсан юм.": [1.91],
	"Алтанцээж гуай хаалгаа онгорхой орхичихсон байна лээ!": [4.21, [0.0, "Алтанцээж гуай хаалгаа"], [1.55, "онгорхой орхичихсон байна лээ!"]],
	"Миний чадах нь энэ. Үлдсэнийг нь чамд даатгалаа, Жангар!": [3.66, [0.0, "Миний чадах нь энэ."], [1.35, "Үлдсэнийг нь чамд даатгалаа, Жангар!"]]}
var bar := 0.0
const WAIT := {"gold": 3.4, "net": 1.6, "quake": 1.9, "eyes": 1.8, "crush": 1.9, "pan": 2.5, "blow": 2.3, "vain": 2.0, "ride": 2.5, "cut": 2.6, "cross": 2.3, "throw": 2.1, "loose": 1.5, "charm": 1.7, "fling": 2.05, "down": 1.9, "tree": 1.9, "wake": 1.7, "uproot": 2.7, "tower": 2.6, "ring": 1.9, "stand": 2.2, "path": 4.6, "leave": 6.2}   # чимээгүй мөрийн хугацаа
func _ready() -> void:
	fig = D.foes.avarga(); cloth = D.foes._thing("cloth", Vector3.ZERO); cloth.reparent(D.field); var c: Vector3 = av().home + CLOTH; cloth.position = Vector3(c.x, F.base(c.x, c.z) + 0.02, c.z); cloth.rotation.y = 0.5
func av() -> Node3D: return fig
func keep() -> Dictionary: return {"met": met, "greeted": greeted}
func restore(d: Dictionary) -> void: met = d.get("met", false); greeted = d.get("greeted", false); cloth.visible = not met
func L() -> Array:
	var l: Array = play[line]; if name_ != "giant" or l[0] != "a" or not D.hongor.freed: return l
	l = l.duplicate(); l[1] = l[1].trim_prefix("Эднийг манаад уйдаж байлаа. "); return l   # хуучин хадгалалт: тор хоосон
func map() -> bool: return not name_ in ["stop", "aid1", "aid2"]
func aid() -> bool: return name_.begins_with("aid")
func meet(f: Node3D) -> bool:   # тулааны өмнөх яриа, нэг удаа
	if f.kind == "boss":
		if greeted or D.munkh.state != "follow": return false
		greeted = true; begin("giant"); return true
	if met: return false
	met = true; begin("meet"); return true
func begin(n: String) -> void:
	name_ = n; on = true; bar = 0.0; play = Yaria.fix(PLAY[n].filter(func(q): return q.size() < 8 or D.hongor.gift())); fig = D.foes.all[-2] if n == "giant" else D.foes.avarga(); line = -1; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; H.duck = 0.0; H.lift = 0.0; D.jv = 0.0; B.duck = 0.0; D.bag.hush()
	if H.armed and map(): H.act("sheath")
	elif H.act_name != "": H.act_name = ""
	aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = D.tilt; D.sling._drop(); D.sling._clear(); B.gesture({}); B.armed = false
	if n == "heal":
		var o: Vector3 = av().home; av().rotation_degrees.y = FACE_A; H.position = _g(o + AT_J); B.position = _g(o + AT_M); H.act_name = ""; H.armed = false; D.yaw = -70.0; H.rotation_degrees.y = -70.0; B.rotation_degrees.y = -50.0; H.spr.clear(); B.spr.clear(); aim = o + Vector3(1.0, 1.2, 0.4); far = 7.6; lift = 10.0; cloth.visible = false; D.road.revive()
	elif n == "meet":
		D.munkh.trail.clear(); var a := av(); a.play("tree"); a.rotation.y = LURK; a.snap(); a.gaze = Vector3.INF; a.ground = func(x: float, z: float) -> float: return F.height(x, z); D.f3.mist.set_ring(D.f3.B4.MID, D.f3.B4.R + .6, D.f3.B4.TALL); D.f3.B4.grow = 0.0
	elif n == "stop":   # тулаан дундуур: хажуугаас харуулна
		D.nums.clear(); D.sparks.clear()
		var a := av(); var s := -1.0 if H.position.x <= a.position.x else 1.0; var c: Vector3 = D.f3.mid; a.position = Vector3(c.x - s * 1.5, 0, c.z); H.position = Vector3(c.x + s * 1.3, 0, c.z); B.position = Vector3(c.x + s * 2.2, 0, c.z + .15); a.rotation.y = s * PI / 2 * .75; a.plant(); H.spr.clear(); B.spr.clear(); D.f3.strip.visible = false; turn = 400.0
	elif aid(): D.hongor.aid_begin(n)
	av().get_meta("ring").visible = false; D.hist.clear(); (D.trail.mesh as ImmediateMesh).clear_surfaces(); (D.foes.arc.mesh as ImmediateMesh).clear_surfaces(); D.foes.tip.clear()
	next()
func _g(p: Vector3) -> Vector3: return Vector3(p.x, F.height(p.x, p.z), p.z)
func who() -> RefCounted: return {"j": D.hero.face, "t": D.hero.face, "m": D.munkh.body.face, "h": D.hongor.body.face}.get(L()[0])
func next() -> void:
	line += 1; t = 0.0; full = false; hurry = false; if line >= play.size(): finish(); return
	var l := L(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var a := av(); H.face.hush(); B.face.hush(); D.hongor.body.face.hush(); a.hush(); H.face.mood = l[2]; B.face.mood = l[3]; a.face(l[4]); if a.act != l[5] and (l[5] != "walk" or name_ == "giant" or l[6] == "leave"): a.play(l[5])
	rows = D.munkh._wrap(l[1]); H.gesture(D.munkh.GEST[l[6]] if l[0] == "j" and l[6] != "" else {}); B.gesture(D.munkh.GEST.get(l[6], {}) if l[0] == "m" else {}); H.face.look = Vector2(-1.0, 2.0); B.face.look = Vector2(-1.0, 2.4)
	if l[0] == "a": a.speak(l[1])
	elif l[0] == "t": H.face.at = 0.0   # дотоод бодол: ам хөдлөхгүй
	elif l[0] != "hush": who().speak(l[1])
	if name_ == "meet": cloth.visible = line < 1
	if aid(): D.hongor.aid_enter(l[6])   # дохионы дараа
	D.ui.queue_redraw()
func finish() -> void:
	on = false; var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.face.hush(); B.face.hush(); av().hush(); H.gesture({}); B.gesture({}); H.tip = Vector3.ZERO; B.tip = Vector3.ZERO; H.face.look = Vector2.ZERO; B.face.look = Vector2.ZERO; H.face.mood = "calm"; av().spin = Vector3.ZERO; cloth.visible = not met; D.look = H.position
	match name_:
		"giant":   # тасралтгүй тулаан руу. Мод шидэх хэсэг тэнд
			var a := av(); a.vanish = 0.0; a.eyes(0.0); a.position = _g(a.home + STAND); D.flee.wipe(); rock.visible = false; B.face.mood = "scared"; D.mob = a; if a.act != "roar": a.plant()
			if H.position.distance_to(_g(D.f3.B3.HERO)) > 0.8: H.position = _g(D.f3.B3.HERO); B.position = _g(D.f3.B3.HERO + Vector3(-1.1, 0, .3)); H.spr.clear(); B.spr.clear(); a.rotation.y = 0.0; D.cam.position = _g(D.f3.B3.HERO) + Vector3(.6, 1.6, 4.0)
			H.armed = true; if H.act_name != "draw": H.act_name = ""
			D.f3.touch(a, false)
		"meet":
			var a := av(); B.face.mood = "scared"; D.mob = a; D.f3.B4.title = 9.0; a.position = a.home; a.face("grim"); if absf(angle_difference(a.rotation.y, 0.0)) > 1.0: a.rotation.y = 0.0
			if a.act != "roar": a.play("walk"); a.snap()
			var c: Vector3 = _g(D.f3.B4.HERO); if H.position.distance_to(c) > .9: H.position = c; B.position = _g(c + Vector3(-1.1, 0, .3)); H.spr.clear(); B.spr.clear(); D.cam.position = c + Vector3(.6, 1.6, 4.0)
			H.armed = true; if H.act_name != "draw": H.act_name = ""
			D.f3.touch(a, false)
		"stop": B.face.mood = "bold"; D.hero.armed = true; D.f3.resume(); D.f3.cool = 1.5; D.foes.call_out("«Исгэр» дарж аваргыг зогсоо!")
		"aid1", "aid2": D.hongor.aid_done(name_); D.f3.resume()
		"heal":
			B.face.mood = "happy"; D.peace = 3.0; D.power.burst = 0.0; if H.armed: H.act("sheath")
			D.munkh.trail = [B.position]; D.munkh.run = Vector3.ZERO; D.yaw = H.rotation_degrees.y; D.road.farewell()
	D.ui.queue_redraw()
func tap(_p: Vector2) -> void:
	if L()[0] == "hush": hurry = true; return
	if t < .1: return
	if aid(): next(); return
	if not full: full = true; D.hero.face.hush(); D.munkh.body.face.hush(); D.hongor.body.face.hush(); av().hush()
	else: next()
func said() -> int: var l := L(); return l[1].length() if full else int(av().at if l[0] == "a" else who().at)
func act(d: float) -> void:
	t += d; var l := L(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var a := av()
	if l[0] == "hush":
		if t > WAIT.get(l[6], 1.9 if name_ != "heal" or line > 0 else 3.4): next()
		if not on: return
		l = L()
	elif l[0] == "t":
		H.face.at += d * 20.0; if H.face.at >= l[1].length(): full = true
	elif not full and not (a.talking if l[0] == "a" else who().talking): full = true
	if aid():   # тулааны талбар дээр: Хонгор
		bar = minf(1.0, bar + d * 2.2); if l[1] != "" and t > SAY.get(l[1], [l[1].length() / 13.0])[0] + .5: next(); if not on: return
		l = L()
		D.stop = 0.0; for s in D.sparks: s[1] += d
		D.sparks = D.sparks.filter(func(s): return s[1] < .22); for n in D.nums: n[2] += d
		D.nums = D.nums.filter(func(n): return n[2] < .9); D.foes.crumbs(d); D.foes.quake = maxf(0.0, D.foes.quake - d * 2.4); D.foes.clock += d; D.punch = maxf(0.0, D.punch - d * 4.0)
		H.vel = 0.0; B.vel = 0.0 if l[6] != "throw" else B.vel; D.hongor.aid_step(l[6], t, d); if not on: return
		D.yaw = H.rotation_degrees.y; H.step(d); B.step(d); a.vel = 0.0; a.step(d); _camera(d); D.ui.queue_redraw(); return
	var k := 1.0 - exp(-d * 6.0); var to := a.position - H.position; var yj := rad_to_deg(atan2(to.x, to.z)); var tb := a.position - B.position; var yb := rad_to_deg(atan2(tb.x, tb.z))
	if name_ == "stop": yj = 74.0 * signf(to.x); yb = (62.0 if l[0] != "m" or line == 1 else 20.0) * signf(tb.x)
	elif name_ == "meet" and line == 0: var c := cloth.position - B.position; yb = rad_to_deg(atan2(c.x, c.z)); if Vector2(c.x, c.z).length() > 0.55: B.position = _g(B.position + Vector3(c.x, 0, c.z).normalized() * 2.0 * d); B.vel = 2.0 / B.zoom
	if name_ == "meet" and line == 0 and Vector2(cloth.position.x - B.position.x, cloth.position.z - B.position.z).length() <= 0.55 or line > 0 or name_ != "meet": B.vel = move_toward(B.vel, 0.0, d * 8.0)
	if name_ == "heal" and l[6] != "path": yj += 26.0; yb += 34.0   # царай нь камерт харагдана
	H.rotation.y = lerp_angle(H.rotation.y, deg_to_rad(yj), k); D.yaw = H.rotation_degrees.y; B.rotation.y = lerp_angle(B.rotation.y, deg_to_rad(yb), k); H.vel = 0.0; H.turn = 0.0; B.turn = 0.0
	if name_ == "giant": _rise(d, l[6])
	if name_ == "stop":   # аваргаас ухарч зогсоно
		var s := -signf(to.x); var gx: float = a.position.x + s * 2.9
		var go := clampf(gx - H.position.x, -2.6 * d, 2.6 * d); H.position.x += go; H.vel = -absf(go) / maxf(d, 0.001) * 0.6; B.position.x = move_toward(B.position.x, gx + s * 0.75, d * 2.6)
	if l[6] == "gold":   # сэлмээ сугалж аваргын гарт ойртуулна
		if t > .25 and t < 2.4 and not H.armed and H.act_name == "": H.act("draw")
		if t > .75: H.gesture(D.road.RAISE if t < 2.75 else {})
		D.power.burst = 1.5 * smoothstep(.9, 1.5, t) * (1.0 - smoothstep(1.9, 2.5, t)); if t >= 1.0 and t - d < 1.0: D.duu.play("charge", .5, 1.3)
	elif name_ == "heal" and D.power.burst > 0.0: D.power.burst = 0.0
	if name_ == "heal":
		if H.armed and l[6] != "gold" and H.act_name == "": H.act("sheath")
		_part(d, l[6])
	var up: bool = l[0] in ["a", "hush"] or name_ == "heal" or name_ == "giant" and l[0] == "m" and line == 3
	H.tip = H.tip.lerp(Vector3(-15 if up else 4, 0, 0), k); B.tip = B.tip.lerp(Vector3(18 if name_ == "meet" and line == 0 else (-20 if up else -8), 0, 0), k); H.step(d); B.step(d)
	if name_ == "meet": _wake(d, l[6])
	if name_ == "giant": a.rotation.y = lerp_angle(a.rotation.y, atan2(-to.x, -to.z), k)
	if name_ == "heal":   # аварга ярьж буй хүн рүү харна; сэрээд эргэн тойрноо харна
		var g := Vector3(0, 26.0 * sin(t * 1.6), 0) if line == 1 and not full else (Vector3(2, -4, 0) if l[0] == "m" or l[6] == "" and l[1].contains("Мөнх") else Vector3(-2, 8, 0)); a.spin = a.spin.lerp(g, 1.0 - exp(-d * 3.0))
	a.vel = 0.0 if l[6] != "leave" else 1.25; a.step(d); if map(): D.foes.clock += d
	else: D.hongor.fight_step(d)   # ард нь Хонгор тулалдсаар
	_camera(d); D.ui.queue_redraw()
func l_idle() -> bool: return L()[5] == "idle"
const AWAY := Vector2(.86, -.52)      # аварга ойн гүн рүү явах зүг
func _part(d: float, k: String) -> void:   # салах: босно, зам нээнэ, явна
	var a := av(); D.foes.quake = maxf(0.0, D.foes.quake - d * 2.4)
	if k == "" and l_idle(): a.rotation.y = lerp_angle(a.rotation.y, deg_to_rad(FACE_A), 1.0 - exp(-d * 3.0))
	match k:
		"stand":
			if t < .05: for i in 14: D.fx.add("leaf", a.spot("uarmL", Vector3.ZERO) + Vector3(randf_range(-1.3, .3), randf_range(-.2, .5), randf_range(0, .5)), Vector3(randf_range(-.5, .5), randf_range(.2, .9), randf_range(0, .6)))
			for q in [.45, .95]: if t >= q and t - d < q: D.foes.shake(.5); D.duu.play("tread", .8, .8)
		"path":
			if t >= .7 and t - d < .7: D.duu.play("creak", .8, .7); D.duu.play("leaf", 1.0, .7); D.duu.play("leaf", .9, .9, .5)
			a.rotation.y = lerp_angle(a.rotation.y, atan2(-.30, -1.0), 1.0 - exp(-d * 3.0)); D.field.set_bow(smoothstep(.6, 2.3, t)); D.road.lane(smoothstep(1.2, 3.8, t))
		"leave":
			D.road.near = false; a.rotation.y = lerp_angle(a.rotation.y, atan2(AWAY.x, AWAY.y), 1.0 - exp(-d * 2.0)); var v := smoothstep(.5, 1.4, t) * 1.25; a.position += Vector3(AWAY.x, 0, AWAY.y) * v * d; a.position.y = F.base(a.position.x, a.position.z); a.fade(smoothstep(5.0, 6.1, t))
			if v > .3 and D.duu.ch("bye", int(a.ph * 2.0)): D.foes.shake(.35); D.duu.play("tread", .7 * (1.0 - t / 7.0), .8); D.duu.play("leaf", .6, 1.2)
const NEAR := Vector3(-2.55, 0, -172.55)   # торны урд, Жангар зогсох газар
var rock: MeshInstance3D; var name_t := 0.0
func _rise(d: float, k: String) -> void:   # Жангар тор руу гүйнэ; газар доргиж, манангаас мангас гарч ирнэ. Цаадхыг хар манан халхална
	var a := av(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var g: Node3D = D.hongor; var M: Node3D = D.f3.mist; D.foes.quake = maxf(0.0, D.foes.quake - d * 2.4); D.flee.fume(d); D.f3.B3.marks_step(d); a.visible = true; a.gaze = H.position + Vector3(0, .8, 0)
	if rock == null: rock = D.field._prop(D.field.meshes().rock, Vector3.ZERO, "step", self); rock.visible = false
	if k == "net" and t - d <= 0.0: M.set_ring(D.f3.B3.MID, D.f3.B3.R, D.f3.B3.TALL); rock.position = _g(a.home + STAND + Vector3(-.40, 0, 2.95)) - Vector3(0, .05, 0); rock.scale = Vector3.ONE * 1.35; rock.visible = true; a.vanish = 1.0; a.ground = func(x: float, z: float) -> float: return F.height(x, z)
	M.show_(minf(1.0, M.up + d * 1.1), D.cam.global_position)
	match k:
		"net": a.vanish = 1.0; a.position = _g(a.home + BACK); D.munkh._go(H, _g(NEAR), g_yaw(H.position, g.at(D.Field.NET)), d, 3.4); D.munkh._go(B, _g(NEAR + Vector3(-.75, 0, .35)), g_yaw(B.position, g.at(D.Field.NET)), d, 3.2)
		"quake":
			for i in 3: var q: float = [.25, .90, 1.50][i]; if t >= q and t - d < q: D.foes.shake(.45 + .3 * i); D.duu.play("tread", .6 + .2 * i, .75); D.fx.dust(H.position + Vector3(.5, 0, -.6), 4 + 2 * i, 1.0, 1); D.fx.burst(H.position + Vector3(.7, .1, -.5), Vector3.UP, "yast", 4 + 2 * i, 1.2)
		"eyes":
			a.eyes(smoothstep(.25, .6, t) * (1.0 - smoothstep(1.55, 1.8, t) * .4)); if t >= .3 and t - d < .3: D.duu.play("growl", .9, .75)
			if fmod(t, .07) < d: D.flee._puff(a.position)
		"crush":
			a.vanish = 1.0 - smoothstep(.05, .55, t); a.eyes(1.0 - smoothstep(.3, .7, t)); var f := smoothstep(.0, .75, t); a.position = _g(a.home + BACK.lerp(STAND, f)); if t < .7 and fmod(t, .04) < d: D.flee._puff(a.position)
			if t >= .92 and t - d < .92: rock.visible = false; var p := rock.position + Vector3(0, .35, 0); D.foes.shake(1.5); D.fx.burst(p, Vector3(-.3, .5, 1), "yast", 28, 3.2); D.fx.dust(p, 14, 2.2, 5); D.f3.B3.crack(rock.position, 1.0)
		"pan": if t < .05: D.duu.play("growl", .7, .7)
		"blow":
			if t >= .5 and t - d < .5: D.duu.play("roar", 1.0); for i in 26: var q := i * TAU / 26; D.fx.add("dust" if i % 3 else "leaf", a.position + Vector3(cos(q), .4, sin(q)) * .8, Vector3(cos(q), .22, sin(q)) * 5.0, 1.6)
			if t > .5 and t < 1.35: D.foes.shake(.7)
			if t > .55: var c: Vector3 = _g(D.f3.B3.HERO); var w := smoothstep(.55, 1.45, t); H.position = _g(H.position.lerp(c, 1.0 - exp(-d * 5.5))); B.position = _g(B.position.lerp(c + Vector3(-1.1, 0, .3), 1.0 - exp(-d * 5.0))); if w < .9 and fmod(t, .05) < d: D.fx.dust(H.position, 2, .8, 1)
			if t > 1.25 and not H.armed and H.act_name == "": H.act("draw")
			D.f3.B3.title = maxf(0.0, t - .6)
	if not k in ["net", "quake", "eyes", "crush"]: a.vanish = 0.0; a.eyes(0.0); a.position = _g(a.home + STAND)
	if k == "" or k == "pan" or k == "guard": D.munkh._go(B, H.position + (H.position - a.position).normalized() * Vector3(1, 0, 1) * .62, rad_to_deg(B.rotation.y), d, 1.8)   # Жангарын ард нуугдана
	for q in a.thuds: if a.vanish < .5: D.foes.shake(.35); D.fx.dust(q[0], 5, 1.0, 1); D.duu.play("tread", .7, .9)
	a.thuds.clear()
const LURK := 2.75                    # мод шиг зогсож буй зүг: нуруугаараа
func _wake(d: float, k: String) -> void:   # анхны уулзалт: мод биш, аварга байлаа
	var a := av(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var M: Node3D = D.f3.mist; D.foes.quake = maxf(0.0, D.foes.quake - d * 2.4); D.f3.B4.marks_step(d); a.position = a.home; a.visible = true; M.show_(minf(1.0, M.up + d * 1.1), D.cam.global_position)
	if k in ["wake", "tree", ""]: a.rotation.y = LURK
	match k:
		"wake":
			if t >= .25 and t - d < .25: D.duu.play("creak", 1.0, .6); D.foes.shake(.35)
			if t > .3 and t < 1.0 and fmod(t, .06) < d: D.fx.add("leaf", a.position + Vector3(randf_range(-1.2, 1.2), randf_range(2.0, 3.3), randf_range(-.6, .8)), Vector3(randf_range(-.5, .5), randf_range(-.2, .5), randf_range(-.3, .5)), 1.2)
			a.spin = a.spin.lerp(Vector3(-16, 26.0 * smoothstep(.8, 1.2, t), 0), 1.0 - exp(-d * 7.0)); if t > .55: a.face("wow" if t < .95 else "grim")
			if t >= .75 and t - d < .75: D.duu.play("growl", .7, .6)
		"uproot":
			a.spin = a.spin.lerp(Vector3.ZERO, 1.0 - exp(-d * 4.0)); a.rotation.y = lerp_angle(LURK, atan2(H.position.x - a.position.x, H.position.z - a.position.z), smoothstep(.75, 2.3, t))
			for q in [.08, .55, 1.15]: if t >= q and t - d < q: D.foes.shake(.9); D.duu.play("crack", .8, .7); D.duu.play("creak", .9, .8); D.f3.B4.crack(a.position + Vector3(sin(q * 9.0) * .5, 0, .35), 1.25); D.fx.burst(a.position + Vector3(sin(q * 9.0) * .6, .1, .4), Vector3(0, 1, .4), "yast", 16, 2.6); D.fx.dust(a.position, 14, 2.0, 7); D.foes.dust(a.position.x, a.position.z + .4)
		"tower":
			a.gaze = H.position + Vector3(0, .6, 0); if t >= .5 and t - d < .5: D.duu.play("avarga_s", 1.0, .8)
			D.munkh._go(B, H.position + Vector3(-.35, 0, .62), rad_to_deg(B.rotation.y), d, 1.8)
		"ring":
			if t >= .45 and t - d < .45: D.duu.play("avarga", 1.0); D.foes.shake(1.0); D.f3.B4.grow = .01; for i in 26: var q := i * TAU / 26; D.fx.add("dust" if i % 3 else "leaf", a.position + Vector3(cos(q), .4, sin(q)) * .8, Vector3(cos(q), .22, sin(q)) * 5.0, 1.6)
			if t > .45 and t < 1.3: D.foes.shake(.7)
			if t > .5: var c: Vector3 = _g(D.f3.B4.HERO); H.position = _g(H.position.lerp(c, 1.0 - exp(-d * 5.5))); B.position = _g(B.position.lerp(c + Vector3(-1.1, 0, .3), 1.0 - exp(-d * 5.0))); if t < 1.3 and fmod(t, .05) < d: D.fx.dust(H.position, 2, .8, 1)
			if t > 1.1 and not H.armed and H.act_name == "": H.act("draw")
			D.f3.B4.title = maxf(0.0, t - .5)
	if k in ["beg", "open", "ring", "tower"]: a.gaze = H.position + Vector3(0, .6, 0); a.rotation.y = lerp_angle(a.rotation.y, atan2(H.position.x - a.position.x, H.position.z - a.position.z), 1.0 - exp(-d * 4.0))
	if k in ["beg", "open"]: D.munkh._go(B, H.position + Vector3(-.35, 0, .62), rad_to_deg(B.rotation.y), d, 1.8)
	for q in a.thuds: D.foes.shake(.35); D.fx.dust(q[0], 5, 1.0, 1); D.duu.play("tread", .7, .8)
	a.thuds.clear()
	for w in D.foes.bits.duplicate(): D.f3._bits(d); break
func g_yaw(a: Vector3, b: Vector3) -> float: return rad_to_deg(atan2(b.x - a.x, b.z - a.z))
func _camera(d: float) -> void:
	var l := L(); var o := av().position; var h: Vector3 = D.hero.position; var b: Vector3 = D.munkh.body.position; var A := Vector3.ZERO; var f := 5.0; var r := 0.0; var up := 5.0; var k := 1.0 - exp(-d * 3.0)
	match name_:
		"heal":
			if l[0] == "a": A = av().spot("head", Vector3(0, 0.02, 0.06)) + Vector3(0.35, -0.12, 0); f = 4.0; r = 14.0; up = 1.0
			elif l[0] == "m": A = b + Vector3(-0.12, 0.62, 0.06); f = 2.5; r = -58.0; up = 3.0
			elif l[0] == "j": A = h + Vector3(-0.12, 0.76, 0.06); f = 2.8; r = -58.0; up = 3.0
			else: A = o + Vector3(1.05, 1.18, 0.5); f = 7.4; up = 7.0
			if l[5] in ["offer", "touch"] and l[0] != "j": A = o + Vector3(1.15, 1.22, 0.6); f = 5.7; r = 4.0; up = 4.0
			if l[6] == "stand" or l[5] == "idle" and l[0] == "a": A = o + Vector3(.75, 2.0 if l[6] == "stand" else 1.75, .4); f = 8.4 if l[6] == "stand" else 7.6; r = 8.0; up = 1.0
			elif l[6] == "path": A = Vector3(-.85, 1.75, o.z - 6.0); f = 14.5; r = 5.0; up = 8.0
			elif l[6] == "leave": A = o.lerp(av().home, .5) + Vector3(.4, 1.85, .2); f = 11.0; r = -12.0; up = 7.0
			if l[6] == "gold": A = h + Vector3(-.35, 1.0, 0); f = 4.0; r = -30.0; up = 2.0
			if l[3] == "cry" and l[0] == "hush": A = b + Vector3(-0.05, 0.62, 0); f = 2.3; r = -58.0; up = 3.0
		"giant":
			if l[6] == "net": A = D.hongor.at(D.hongor.out(1.5, 0.0)) + Vector3(0, .62, 0); f = 5.4; r = 8.0; up = 9.0
			elif l[6] == "quake": A = h + Vector3(.7, .72, -.8); f = 5.2 - t * .3; r = -14.0; up = 5.0
			elif l[6] == "eyes": A = _g(o) + Vector3(-.5, 1.75, .6); f = 9.0 - t * 1.1; r = -10.0; up = 1.0
			elif l[6] == "crush": A = _g(av().home + STAND) + Vector3(-.7, 1.35, 1.2); f = 9.4; r = -24.0; up = -1.0
			elif l[6] == "pan": A = o + Vector3(-.15, lerpf(.45, 2.75, smoothstep(.25, 2.1, t)), .4); f = lerpf(5.2, 6.2, smoothstep(.25, 2.1, t)); r = -30.0 + 9.0 * t; up = -9.0
			elif l[6] == "blow": A = o.lerp(h, 0.42) + Vector3(0, 1.75, 0); f = 10.4; r = 7.0; up = 2.0; k = 1.0 - exp(-d * 4.0)
			elif l[0] == "a": A = o.lerp(h, 0.30) + Vector3(0, 1.75, 0); f = 9.0; r = -6.0; up = 1.0
			else: A = h.lerp(b, 0.5) + Vector3(0, 0.62, 0); f = 3.1; r = 168.0; up = 6.0
			if t < .03 and l[6] in ["eyes", "crush", "pan"] or l[6] == "blow" and t < .03: turn = r; aim = A; far = f; lift = up   # огцом солино
		"meet":
			match l[6]:
				"": A = b + Vector3(0.15, 0.24, 0); f = 5.1; r = 112.0; up = 11.0
				"tree": A = o + Vector3(.25, lerpf(1.1, 2.3, smoothstep(.2, 2.6, t)), .6); f = 7.2; r = 16.0; up = -4.0
				"wake": A = av().spot("head", Vector3(0, .02, .08)); f = 3.0 - t * .35; r = rad_to_deg(LURK) - 26.0; up = -8.0
				"uproot": A = o + Vector3(0, lerpf(.7, 1.7, smoothstep(.6, 2.2, t)), .2); f = 7.6; r = 26.0 - 8.0 * t; up = 3.0
				"tower": A = o.lerp(h, .30) + Vector3(0, lerpf(1.0, 3.0, smoothstep(.15, 2.1, t)), 0); f = 5.6; r = 12.0; up = lerpf(-6.0, -17.0, smoothstep(.15, 2.1, t))
				"ring": A = o.lerp(h, .42) + Vector3(0, 1.75, 0); f = 10.4; r = 8.0; up = 6.0; k = 1.0 - exp(-d * 5.0)
				_: A = h.lerp(b, 0.45) + Vector3(0, 0.68, 0); f = 2.9; r = 108.0; up = 4.0
			if t < .03: turn = r; aim = A; far = f; lift = up   # огцом солино
		"aid1", "aid2": var W: Array = D.hongor.aid_view(l[6], l[0]); A = W[0]; f = W[1]; r = W[2]; up = W[3]; k = 1.0 - exp(-d * 4.5); if t < .03 and not l[6] in ["beg", "charm", "offer"]: turn = r; aim = A; far = f; lift = up
		"stop":
			var s := signf(o.x - h.x)
			if line == 0: A = Vector3(lerpf(b.x, o.x, 0.42), 1.45, o.z); f = 7.6; r = 10.0 * s
			elif l[0] == "m": A = b + Vector3(0.12 * s, 0.62, 0); f = 2.4; r = 18.0 * s
			else: A = Vector3(lerpf(h.x, o.x, 0.45), 1.35, o.z); f = 6.8; r = 0.0
	if absf(r - turn) > 60.0: turn = r; aim = A; far = f; lift = up   # эсрэг талаас: шууд огцом солино
	aim = aim.lerp(A, k); far = lerpf(far, f, k); turn = lerpf(turn, r, k); lift = lerpf(lift, up, k)
	var z := Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); var c: Camera3D = D.cam; c.position = aim - z.y * far * 0.05 + z.z * far + (D.foes.jolt() if name_ in ["giant", "meet", "aid1", "aid2", "heal"] else Vector3.ZERO); c.position.y = maxf(c.position.y, F.base(c.position.x, c.position.z) + 0.25); if name_ in ["giant", "meet"]: c.look_at(aim, Vector3.UP); z = c.basis
	c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = lift; D.dist = far; D.field.follow(h + Vector3(0, 0.5, 0), c.position)
	if D.f3.on: c.fov = D.FOV; D.f3.mist.show_(1.0, c.position); var e: Vector3 = c.position - h; D.f3._fwd(Vector2(e.x, e.z).normalized())
func draw(ui: Control) -> void:
	if name_ == "giant" and on and L()[6] == "blow": D.f3.B3.draw_title(ui)
	if name_ == "meet" and on and L()[6] == "ring": D.f3.B4.draw_title(ui)
	var k: float = D.u(); var N: Node3D = D.munkh
	if aid():
		for q in D.sparks: D.fx.spark(ui, q, k)
		for n in D.nums: D._text(n[1], D.at(n[0]) - Vector2(0, 46 * k * n[2]), 26, Color(n[3], 1.0 - smoothstep(.55, .9, n[2])))
		D.hongor.fight_draw(ui)
	D.power.draw(ui)
	var l := L()
	if aid():
		var z := ""; if l[1] != "": var q: Array = SAY.get(l[1], [0.0]); z = l[1]; for i in range(1, q.size()): if t >= q[i][0]: z = q[i][1]
		D.kino.film(ui, bar, z); return
	if l[1] == "": return
	var n: String = {"a": "Ойн аварга" if name_ != "giant" else "Урт цагаан мангас", "m": "Мөнх", "j": "Жангар", "t": "Жангар (дотроо)", "h": "Хонгор"}[l[0]]; var c: Color = {"a": Color(0.20, 0.42, 0.14) if name_ != "giant" else Color(0.46, 0.10, 0.12), "m": Color(0.68, 0.36, 0.10), "j": Color(0.16, 0.30, 0.62), "t": Color(0.24, 0.26, 0.40), "h": Color(0.62, 0.13, 0.11)}[l[0]]
	D.uge.talk(ui, N.text_box(), n, c, l[0] == "a" if name_ == "heal" else l[0] in ["j", "t"], rows, said(), full, t)
