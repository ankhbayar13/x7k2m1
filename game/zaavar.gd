# Тоглож байхад нь заах: товч хэрэгтэй болоход нь нэг нэгээр гарна, хуруу, богино өгүүлбэр. D = demo.gd, хандах нь D.zaa
# Хаана ч тоглоомыг түгжихгүй: алхам бүр тоглогч өөрөө хийж дуустал хүлээнэ. «Алгасах» дарвал бүх товч нэг дор гарч, заавар дахиж гарахгүй.
# Шинэ товч заах: HAVE-д нэр, SAY-д өгүүлбэр, хэрэгтэй агшинд нь teach("нэр"). Тулаанд дайсныг хүлээлгэх бол hold().
extends Node3D
static var off := false              # хуучин шалгалтууд: бүгд заагдсан, хуучин эхлэх цэгээс (shotdemo.gd)
const F := preload("res://field.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
const HAVE := ["jump", "bag", "hit", "dodge", "duck"]   # нэг нэгээр гарах товчнууд; бусад нь (Чавх, Исгэр, Эргүүл, Хүч) түүхээрээ өөрөө гарна
const SAY := {
	"move": "Дугуйг дээш чирж яв", "jump": "Унасан модыг үсэрч дав", "bag": "Олсон зүйлээ цүнхнээс өмс", "hit": "Дараалан дарж цохь", "dodge": "Улаан зурааснаас булт",
	"leap": "Цагираг гарвал үсэр", "sling": "Хуяг нь хатуу. Чавхаар мануул", "duck": "Дээгүүр савахад суу", "wind": "Исгэр дарвал салхи зам заана"}
const NEED := {"leap": "jump"}       # заавар -> дарах товч (ижил бол бичихгүй)
var D: Node
var got := {}                        # гарсан товч -> гарснаас хойш (сек)
var past := {}                       # дууссан заавар
var skip := false                    # «Алгасах» дарсан эсвэл хуучин хадгалалт
var step_ := ""                      # одоогийн заавар, "" бол алга
var t := 0.0; var gone := 9.0; var last := ""; var ran := 0.0; var from := Vector3.INF; var hits := 0; var safe := 0.0; var clock := 0.0
var held := false                    # дайсан тоглогчийг хүлээж байна
var order: Array = []                # анхны тулааны хоёр дахь мангас ингэж дайрна

func _ready() -> void:
	process_priority = 15; if off: all_()
	else: step_ = "move"
func all_() -> void: skip = true; cue = {}; step_ = ""; order = []; held = false; for b in HAVE: if not got.has(b): got[b] = 9.0
func keep() -> Dictionary: return {"got": HAVE.filter(func(b): return got.has(b)), "past": SAY.keys().filter(func(s): return past.has(s)), "skip": skip, "sure": sure.keys()}
func restore(d: Dictionary) -> void:
	got = {}; past = {}; step_ = ""; order = []; held = false; skip = d.get("skip", false)
	for b in d.get("got", []): if b in HAVE: got[b] = 9.0
	for s in d.get("past", []): past[s] = true
	sure = {}; cue = {}; spent = {}; for s in d.get("sure", []): sure[s] = -9.0
	if skip: all_()
	elif not past.has("move"): step_ = "move"; from = Vector3.INF; ran = 0.0
func old(_j: Dictionary) -> void: all_()   # зааваргүй үеийн хадгалалт: товч бүгд хэвээр
func has(b: String) -> bool: return got.has(b) or not b in HAVE
func filter(B: Dictionary) -> Dictionary:
	for b in HAVE: if not got.has(b): B.erase(b)
	return B
func learn(b: String) -> void: if b in HAVE and not got.has(b): got[b] = 0.0; D.duu.play("news", 0.6)
func teach(s: String) -> void:   # заавар эхлэх. Нэг л удаа
	if skip or past.has(s) or step_ == s: return
	step_ = s; t = 0.0; learn(key(s)); D.ui.queue_redraw()
func key(s: String) -> String: return NEED.get(s, s)
func finish(s: String) -> void:   # тоглогч хийчихлээ
	if past.has(s): return
	past[s] = true; if WORD.has(s): know(_id(WORD[s], D.mob.kind))
	if step_ == s: last = s; gone = 0.0; step_ = ""; held = false; D.duu.play("done", 0.5, 1.15)
func allow(b: String) -> bool: return b == "pause" or has(b) and (not held or b == key(step_))   # дайсан хүлээж байхад зөвхөн заасан товч
func pop(b: String) -> float: var g: float = got.get(b, 9.0); return 1.0 if g > 0.6 else (1.25 * smoothstep(0.0, 0.28, g) if g < 0.28 else lerpf(1.25, 1.0, smoothstep(0.28, 0.6, g)))
func busy() -> bool: return step_ != ""

# ---- хэсэх үед (demo.gd _process)
func step(d: float) -> void:
	_tick(d); if skip: return
	var h: Vector3 = D.hero.position; if D.ehlel.strolls() or D.ehlel.rising() and not D.ehlel.quick: from = h; return
	if from == Vector3.INF: from = h
	if step_ == "move": ran += minf(0.2, Vector2(h.x - from.x, h.z - from.z).length()); from = h; if ran > 1.3: finish("move")
	if not past.has("jump"):
		var T: Vector2 = D.Ehlel.TRUNK
		if step_ == "" and h.z < T.y + 1.75 and h.z > T.y: teach("jump")
		if h.z < T.y - 0.32: learn("jump"); if step_ == "jump": finish("jump")
		if h.z < T.y - 0.32: past["jump"] = true   # тойрч гарсан ч товчтой болно
	if not past.has("bag") and not D.bag.have.is_empty() and step_ == "": teach("bag")
	if step_ == "bag" and t > 7.0: finish("bag")   # заавал биш
	if not past.has("wind") and step_ == "" and past.has("bag") and D.salhi.can() and D.salhi.g < 0.0 and D.bag.quiet(): teach("wind")   # Мөнх хамт явж эхэлмэгц
	if step_ == "wind" and (t > 9.0 or not D.salhi.can()): finish("wind")
func _tick(d: float) -> void:
	if not cue.is_empty(): _judge()
	clock += d; t += d; gone += d; safe = maxf(0.0, safe - d); for b in got: got[b] += d
	if step_ != "" or gone < 1.0 or got.values().any(func(g): return g < 0.7): D.ui.queue_redraw()
func pressed(b: String) -> void:   # demo.gd, tul3.gd do()
	know("n:" + b + (D.using().use() if b == "use" and D.using() else ""))
	if b in ["bag", "wind"] and step_ == b: finish(b)

# ---- нэг л удаа (эзний хүсэлт 2027-01-01): товчны нэр, мангасын дээрх сануулга тоглогч өөрөө хийтэл л гарна, сурсны дараа дахиж гарахгүй. Хадгалалтад үлдэнэ
const WORD := {"dodge": "Бултах!", "leap": "Үсэр!", "duck": "Суу!"}   # заавар -> ижил утгатай сануулга
const WIDE := ["Бултах!", "Одоо цохь!", "Түүнийг цохь!"]            # бүх мангаст ижил: ганц удаа. Бусад нь (Үсэр, Суу, Холдо) шинэ мангас бүрд нэг удаа
var sure := {}                       # сурсан зүйл -> хэзээ: "n:hit" товчны нэр, "w:Бултах!" сануулга
var cue := {}                        # яг одоо гарч байгаа сануулга
var spent := {}
func know(n: String) -> void: if not sure.has(n): sure[n] = clock
func first(n: String) -> bool: var a := not sure.has(n); know(n); return a
func brief(n: String, long := 4.0) -> bool:   # анхны нэг удаад нь л, long секунд
	if sure.has(n): return false
	if not spent.has(n): spent[n] = clock
	if clock - spent[n] > long: know(n); return false
	return true
func name_a(b: String, label := "") -> float:   # товчны нэр хэр тод: анх дартал 1, дараа нь аажим алга болно
	if step_ != "" and key(step_) == b: return 1.0
	var n := "n:" + b + label; return 1.0 if not sure.has(n) else 1.0 - smoothstep(.1, .6, clock - float(sure[n]))
func _id(w: String, who: String) -> String: return "w:" + w + ("" if w in WIDE else who)
func tell(w: String, who := "") -> String:   # мангасын дээрх сануулга: зөв хийтэл нь л буцаана
	if w == "" or step_ != "" and WORD.get(step_, "") == w: return ""   # заавар нь дээр хэлж байна
	var n := _id(w, who)
	if cue.get("n", "") != n:
		if not cue.is_empty(): cue.last = -9.0; _judge()
		if sure.has(n): return ""
		cue = {"n": n, "w": w, "hp": D.hp, "mob": D.mhp, "at": D.hero.position, "did": false}
	cue.last = clock; return w
func _judge() -> void:   # сануулгыг дагасан, цохиулаагүй бол сурсан
	var h: Node3D = D.hero; var far: bool = Vector2(h.position.x - cue.at.x, h.position.z - cue.at.z).length() > .55
	match cue.w:
		"Бултах!", "Холдо!": cue.did = cue.did or far or h.act_name in ["roll", "hop"]
		"Үсэр!", "Үсэрч цохь!": cue.did = cue.did or h.lift > .02
		"Суу!": cue.did = cue.did or h.duck > .5
		"Одоо цохь!", "Түүнийг цохь!": cue.did = cue.did or D.mhp < cue.mob
		_: cue.did = true
	if clock - float(cue.last) < .7: return
	if cue.did and D.hp >= cue.hp and D.over <= 0.0: know(cue.n)
	cue = {}

# ---- анхны тулаан, замын тулаан (tul3.gd)
func begin(p: Dictionary) -> void:   # тулаан эхлэв
	hits = 0; order = []; held = false; if step_ in ["bag", "jump", "move"]: past[step_] = true; step_ = ""
	if p.is_empty() or p.id != "first": for b in ["jump", "hit", "dodge"]: learn(b)
	else: learn("jump"); learn("hit"); if not past.has("hit"): teach("hit")
func wave(p: Dictionary) -> void:   # дараагийн мангас орж ирэв
	if p.id == "first": finish("hit"); if not skip: order = ["wind_leap", "wind_sweep"].filter(func(a): return not past.has({"wind_leap": "dodge", "wind_sweep": "leap"}[a]))
func ended(p: Dictionary) -> void:   # тулаан дууссаны дараа заагаагүй үлдсэн товч байхгүй
	held = false; order = []; if step_ != "": past[step_] = true; step_ = ""
	if not p.is_empty() and p.id == "first": for b in ["jump", "hit", "dodge"]: learn(b)
func tame(p: Dictionary) -> bool: return not p.is_empty() and p.id == "first" and p.i == 0 and not skip   # эхний мангас дайрахгүй: цохилтоо сурна
func hit_() -> void: hits += 1; if step_ == "hit" and hits >= 6: finish("hit")
func fight(d: float) -> void:   # tul3.gd act(), foes.gd battle()
	_tick(d); if skip: held = false; return
	var h: Node3D = D.hero
	if held:
		if step_ == "dodge" and h.act_name in ["roll", "hop"]: safe = 0.9; order.erase("wind_leap"); finish("dodge")
		elif step_ == "leap" and h.lift > 0.02: safe = 0.9; order.erase("wind_sweep"); finish("leap")
		elif step_ == "duck" and h.duck > 0.5: safe = 0.7; finish("duck")
func hold(m: Node3D) -> bool:   # дайсан бэлдчихээд тоглогчийг хүлээх үү. tul3.gd, foes.gd хугацааг нь зогсооно
	if skip or D.over > 0.0: held = false; return false
	var s := ""
	if m.act == "wind_leap" and not m.big and order.has("wind_leap"): s = "dodge"
	elif m.act == "wind_sweep" and not m.big and order.has("wind_sweep"): s = "leap"
	elif m.big and (m.act == "wind_high" or m.hint() == "Суу!") and not past.has("duck"): s = "duck"
	if s == "": held = false; return false
	if m.t > 0.42: if step_ != s: teach(s); held = step_ == s
	return true
func want(p: Dictionary, sling: Node) -> bool:   # чавх заах: харвах хүртэл мангас дайрахгүй
	if skip or p.is_empty() or p.teach != "sling" or past.has("sling") or not sling.on: return false
	if sling.busy() or sling.left <= 0: finish("sling"); return false
	teach("sling"); return true

# ---- зурах
func say_(s: String) -> String: return D.pad.say(s) if D.pad.keys else SAY.get(s, "")   # компьютерт товчлуурын нэртэй
func card() -> Rect2: var k: float = D.u(); var w: float = D.bi.wide(say_(step_ if step_ != "" else last), 18 * float(D.ts())) + 56 * k; return Rect2(D.size.x / 2 - w / 2, (14 if not (D.fight and D.mob.big) and (not D.hud.fight() or D.size.x / 2 - w / 2 > D.hud.box().end.x) else 58) * k, w, 40 * k)
func skip_box() -> Rect2: var k: float = D.u(); return Rect2(40 * k, D.quest.line_box().end.y + 7 * k if D.quest.visible else (D.hud.box().end.y + 4 * k if D.hud.fight() else 60 * k), 128 * k, 30 * k)
func early() -> bool: return not skip and (step_ != "" or not D.ehlel.fought)
func tap(p: Vector2) -> bool:   # «Заавар алгасах»
	if not early() or not skip_box().grow(5 * D.u()).has_point(p): return false
	all_(); D.duu.play("tick"); D.ui.queue_redraw(); return true
func under(ui: Control) -> void:   # товчны доор: дайсан хүлээж байхад дэлгэц бүрхэнэ
	if held: D.pad.dim(Color(0.02, 0.03, 0.08, 0.40 * smoothstep(0.0, 0.25, t)))
func over(ui: Control, B: Dictionary) -> void:
	var k: float = D.u()
	if early(): var s := skip_box(); D.bi.text(ui, "Заавар алгасах", Vector2(s.position.x + 28 * k, s.get_center().y), 11.5, Color(.93, .89, .80, .85), -1)
	var a := smoothstep(0.0, 0.25, t) if step_ != "" else 1.0 - smoothstep(0.55, 0.9, gone); var n := step_ if step_ != "" else last
	if n == "" or a <= 0.01: return
	var r := card(); var ok := step_ == ""; D.bi.soft(ui, r, Color(D.bi.DARK, .80), a); if ok: var e := Vector2(r.position.x + 12 * k, r.get_center().y); ui.draw_polyline(PackedVector2Array([e + Vector2(-7, 0) * k, e + Vector2(-2, 6) * k, e + Vector2(8, -7) * k]), Color(.62, .92, .45, a), 3.5 * k, true)
	D._text(say_(n), r.get_center() + Vector2(8 * k if ok else 0.0, 0), 18 * float(D.ts()), Color(Color(0.72, 0.95, 0.55) if ok else Color(1, 0.97, 0.9), a))
	if ok: return
	var b := key(n)
	if D.pad.keys:   # товчлуурын мөрийг анивчуулна
		var q: Vector2 = D.pad.spot_of(b, B); if q != Vector2.INF: var w: float = maxf(24 * k, D.font.get_string_size(D.pad.cap(b), HORIZONTAL_ALIGNMENT_LEFT, -1, int(13 * k)).x + 14 * k); var e: float = (6 + 2.5 * sin(clock * 6.0)) * k; D.bi.band(ui, Rect2(q - Vector2(w / 2, 11.5 * k), Vector2(w, 23 * k)).grow_individual(e * 3, e, e * 3, e), Color(1, 0.80, 0.36, .62 * a)); D.pad.plate(ui, D.pad.cap(b), q, YELLOW)
		if n == "hit": pips(ui, D.at(D.hero.position + Vector3(0, 1.25, 0)), 6 * k)
		return
	if n == "move":
		var c: Vector2 = D.joy_at if D.joy_id >= 0 else D.pad.home(); if D.joy.length() > 0.3: return
		var f := fposmod(t / 1.7, 1.0); var e := smoothstep(0.12, 0.55, f); var p := c + Vector2(0, -50 * k * e); ui.draw_line(c, p, Color(1, 1, 1, 0.55 * a), 7 * k, true); D.bi.glow(ui, p, 40 * k, Color(YELLOW, 0.8 * a)); _hand(ui, p, a * (1.0 - smoothstep(0.85, 1.0, f)), f > 0.08); return
	if not B.has(b): return
	var p: Vector2 = B[b][0]; var z: float = B[b][1]; for i in 2: var f := fposmod(clock * 0.9 + i * 0.5, 1.0); D.pad.aura(p, z + (22 * f - 2) * k, Color(1, 0.90, 0.55, (1.0 - f) * a))
	if n == "hit": pips(ui, p, z)
	if n != "hit" or hits < 3: _hand(ui, p + Vector2(z * 0.25, z * 0.35), a, fposmod(clock * 1.5, 1.0) < 0.5)
func pips(ui: Control, p: Vector2, z: float) -> void:   # 5 цохилтын дараалал: товчны дээр 5 цэг
	var k: float = D.u(); var N: int = D.chain().size(); for i in N: var q := p + Vector2.from_angle(deg_to_rad(-90.0 + (i - (N - 1) / 2.0) * 34.0)) * (z + 13 * k); var on: bool = i < D.combo and D.calm < 1.1; D.bi.glow(ui, q, (12 if i < 4 else 15) * k, Color(1, .74, .28, .9) if on else Color(D.bi.DARK, .9)); D.bi.dia(ui, q, (7.0 if i < 4 else 9.0) * k, 1.0 if on else .38)
func _hand(ui: Control, p: Vector2, a: float, down: bool) -> void:   # заасан хуруу: үзүүр нь p дээр
	var k: float = D.u(); var o := p + Vector2(0, 0 if down else 7) * k; var u := Vector2(0.30, 0.954); var v := Vector2(0.954, -0.30)
	if down: ui.draw_arc(p, 15 * k, 0, TAU, 28, Color(1, 1, 1, 0.8 * a), 3 * k, true)
	for w in [[3.2, Color(0.12, 0.07, 0.06, a)], [0.0, Color(1.0, 0.90, 0.78, a)]]:
		var e: float = w[0] * k; var c: Color = w[1]
		var bar := func(s: Vector2, q: Vector2, r: float) -> void: ui.draw_line(s, q, c, 2.0 * (r * k + e)); ui.draw_circle(s, r * k + e, c); ui.draw_circle(q, r * k + e, c)
		bar.call(o + u * 6 * k, o + u * 34 * k, 6.0); bar.call(o + u * 27 * k + v * 11 * k, o + u * 38 * k + v * 9 * k, 5.4); bar.call(o + u * 29 * k + v * 20 * k, o + u * 39 * k + v * 17 * k, 5.0); bar.call(o + u * 36 * k - v * 9 * k, o + u * 26 * k - v * 13 * k, 4.8); bar.call(o + u * 42 * k + v * 0.5 * k, o + u * 44 * k + v * 12 * k, 9.5)
