# Хонгорын өөрийн тулаан («am», хавцлын ам): дөрвөн жинхэнэ мангасын хоёр нь тоглогч руу (tul3.gd m, pal), хоёр нь Хонгор руу (his) ирнэ. D = demo.gd, ard.gd эзэмшинэ
# Хонгор: зай барьж тойрно (stance) -> мангасын дайралтыг хаана, бултана, эсвэл цохиулна (answer, reel) -> хоёр сэлмээр 2-4 цохилт (combo) -> сүүлийнх нь үргэлж хүнд цохилт
# Ялагдсан мангас буцаж ирэхгүй. Хонгор түрүүлбэл тоглогчийн хоёр дахь мангасыг авна (_grab), тоглогч түрүүлбэл Хонгорынхоос авна (pass_on).
# Ганц үлдсэнийг хоёулаа: help (хажуугаас нь цохино) -> fin 1 түлхэж манаруулна, 2 хоёр сэлмээ өргөж тоглогчийн цохилтыг хүлээнэ, 3 зэрэг буулгана
extends Node3D
# **Тоонууд түр.** Нэг цохилт мангасын бүтэн амийн хэдэн хувь вэ
const CUT := {"hit1": .062, "hit2": .062, "stab": .078, "spin": .088, "hit3": .125, "smash": .15}
const AT := {"hit1": .40, "hit2": .40, "stab": .43, "spin": .36, "hit3": .50, "smash": .57}       # сэлэм хүрэх агшин, үйлдлийн хувиар
const FREE := {"hit1": .64, "hit2": .64, "stab": .68, "spin": .78, "hit3": .80, "smash": .84}     # дараагийн цохилт эхлэх
const SEQ := [["hit1", "hit2"], ["hit2", "stab"], ["hit1", "hit2", "spin"], ["stab", "hit3"], ["hit2", "hit1", "stab"], ["spin", "hit1"], ["hit1", "stab", "hit3"], ["hit2", "spin", "hit3"]]
const HEAVY := ["smash", "hit3", "spin"]
const SHARE := .28                   # ганц үлдсэн мангасын амь үүнээс доош бол хамтдаа дуусгана
const WAIT := 3.4                    # тоглогч цохихгүй бол Хонгор ингэж хүлээгээд өөрөө дуусгана
const XZ := Vector3(1, 0, 1)
var D: Node; var f: Node3D; var b: Node3D
var on := false; var fresh := false  # fresh: хөнгөн шархтай (ard.brought 0): хурдан, хүчтэй, бараг цохиулахгүй
var his: Array = []                  # {n, hp, full, cool, kv, aim, reach, done, way, reply, cut, was}
var gone: Array = []                 # унаж буй мангас: {n, kv}
var e_ := {}                         # Хонгорын яг одоо тулалдаж буй нь
var st := "stance"; var t := 0.0; var pause := 0.4; var seq: Array = []; var step_ := 0; var hit := false; var heavy := 0; var last_seq := -1
var vel := Vector3.ZERO; var push := Vector3.ZERO; var dash := Vector3.ZERO; var spot := Vector3.ZERO; var way := 1.0; var beaten := 0; var fin := 0; var ft := 0.0; var side := Vector3.ZERO
var bulk := 0.26; var aimed := 0; var foe_hits := 0

# ---- эхлэл, төгсгөл (ard.gd fight_in, fight_out)
func begin(P: Dictionary) -> void:
	on = P.get("ally", false); his.clear(); gone.clear(); e_ = {}; fin = 0; if not on: return
	f = D.f3; b = D.hongor.body; lean_ = 0.0; fresh = D.ard.brought == 0; st = "stance"; t = 0.0; pause = .25; vel = Vector3.ZERO; push = Vector3.ZERO; beaten = 0; heavy = randi() % 3; aimed = 0
	var s: Array = D.hongor.bulk[2]; if s[1] > 0.0: bulk = s[1]; s[1] = -1.0   # Хонгорын хуучин зогсоолын саад тулаанд хэрэггүй
	for n in P.rest: _add(n, D.foes.DATA[n.kind].hp * f.TOUGH * float(P.hp[P.all.find(n)]))
	P.rest.clear(); spot = _spot(); b.visible = true; b.armed = true; b.duck = 0.0; b.tip = Vector3.ZERO; b.gesture({}); b.act_name = ""; b.face.mood = "angry"
	for i in his.size():
		var n: Node3D = his[i].n
		if not n.visible or n.position.distance_to(f.mid) > f.R: n.position = D.field.solve(f.inside(b.position - f.to.rotated(Vector3.UP, [-.4, .9][i % 2]) * -2.0, f.R - .6))
		n.on = true; n.visible = true; n.fade(0.0); n.lift = 0.0; n.dig = false; n.play("alert")
func end(won: bool) -> void:
	if not on: return
	on = false; his.clear(); gone.clear(); D.hongor.bulk[2][1] = -1.0 if won else bulk; b.lift = 0.0; b.duck = 0.0; b.tip = Vector3.ZERO; b.gesture({}); b.act_name = ""; b.spr.clear()
	if not won: b.position = D.ard.at(D.Field.HOLD)
func _add(n: Node3D, full: float, hp := -1.0) -> Dictionary:
	full = roundf(full); var e := {"n": n, "hp": full if hp < 0.0 else hp, "full": full, "cool": .5 + his.size() * .8, "kv": Vector3.ZERO, "aim": Vector3.FORWARD, "reach": 1.0, "done": false, "way": 1.0 if his.size() % 2 else -1.0, "reply": "", "cut": false, "was": ""}; his.append(e); return e
func left() -> int: return his.size() if on else 0
func last() -> bool: return on and his.is_empty() and f.pal == null and (f.plan.is_empty() or f.plan.rest.is_empty())   # тоглогчийн өмнөх нь ганц үлдсэн
func floor_() -> float: return 1.0 if last() and fin < 3 else 0.0      # tul3.gd _hurt: ганц үлдсэнийг Хонгоргүйгээр дуусгахгүй

# ---- мангас солих
func pass_on() -> bool:   # tul3.gd _next: тоглогчийнх дууслаа, Хонгорынхоос нэгийг авна
	if left() == 0: return false
	var L := his.duplicate(); if L.size() > 1: L.sort_custom(func(x, y): return (x.n.position.distance_to(D.hero.position) + (3.0 if is_same(x, e_) else 0.0)) < (y.n.position.distance_to(D.hero.position) + (3.0 if is_same(y, e_) else 0.0)))
	var e: Dictionary = L[0]; his = his.filter(func(x): return not is_same(x, e)); if is_same(e, e_): e_ = {}
	f.dead.append(f.m); var n: Node3D = e.n; f.m = n; D.mob = n; D.mhp = e.hp; f.full = e.full; f.aim = e.aim; f.reach = e.reach; f.done = true; f.kv = e.kv; f.cool = 1.0; f.land_ = n.landed; if n.act == "idle": n.play("run")
	return true
func _grab() -> void:   # Хонгор хоёроо ялчихлаа: тоглогчийн хажуугийн мангасыг өөр дээрээ авна
	var n: Node3D = f.pal; if n == null or n.act in ["die", "knock"]: return
	var e := _add(n, f.pal_full, f.pal_hp); e.kv = f.pal_v; e.cool = 1.0; f.pal = null; pause = .1; st = "stance"; t = 0.0; D.duu.play("far_shout", .35, 1.5)
func _find(n: Node3D) -> Dictionary:
	for e in his: if e.n == n: return e
	return {}

# ---- кадр бүр (ard.gd fight_step)
func step(d: float) -> void:
	t += d; var lost: bool = D.over > 0.0 and D.mhp > 0.0
	for e in his.duplicate(): _beast(e, d, lost)
	for g in gone: g.kv = g.kv.move_toward(Vector3.ZERO, d * 8.0); g.n.position = D.field.move(f.inside(g.n.position + g.kv * d, f.R - .3), F_(g.n.position))
	gone = gone.filter(func(g): return g.n.visible and g.n.t < 1.7)
	if not f.m.big: _apart()
	_hongor(d, lost)
func F_(p: Vector3) -> float: return D.Field.height(p.x, p.z)
func _apart() -> void:   # бие биедээ шигдэхгүй
	var all: Array = his.map(func(e): return e.n); if f.pal: all.append(f.pal)
	if D.mhp > 0.0: all.append(f.m)
	for e in his:
		if not e.n.solid() or e.n.act in ["leap", "roll", "dive"]: continue
		for q in all + [D.hero, b]:
			if q == e.n: continue
			var w: Vector3 = (e.n.position - q.position) * XZ; var r: float = .62 if q in all else .50; if w.length() < r: e.n.position = D.field.move(e.n.position + (w.normalized() if w.length() > .01 else Vector3.RIGHT) * (r - w.length()), F_(e.n.position))
	for q in [[D.hero, .55], [D.munkh.body, .42 if D.munkh.visible else 0.0]]: var w: Vector3 = (b.position - q[0].position) * XZ; if w.length() < q[1]: b.position = D.field.move(b.position + (w.normalized() if w.length() > .01 else Vector3.RIGHT) * (q[1] - w.length()), F_(b.position))

# ---- Хонгорын мангас: тоглогчийнхтой ижил дайралтууд, зорилго нь Хонгор
func _beast(e: Dictionary, d: float, lost: bool) -> void:
	var n: Node3D = e.n; var w: Vector3 = (b.position - n.position) * XZ; var gap := w.length(); var dir: Vector3 = w / gap if gap > .02 else Vector3.FORWARD; var go := Vector3.ZERO; var turn := 9.0; e.cool -= d
	match n.act:
		"knock":
			turn = 0.0; if n.landed != e.get("land", 0): e.land = n.landed; if n.landed > 0: D.fx.dust(n.position, 6, 1.1, 2)
			if n.down > .95: n.play("run"); e.cool = .7; e.land = 0
		"alert": if n.t > .55: n.play("run")
		"hurt", "tuck": if n.t > .46: n.play("run")
		"wind_leap":
			if n.t < .50: e.aim = dir; e.reach = clampf(gap - .38, .5, 2.9)
			else: turn = 0.0
			if n.t > .66: n.play("leap"); e.done = false
		"leap":
			turn = 0.0; go = e.aim * e.reach / .46; n.lift = maxf(0.0, sin(clampf(n.t / .46, 0.0, 1.0) * PI) * .62)
			if not e.done and n.t > .26 and gap < .78: _meet(e, dir)
			elif n.t > .46: n.lift = 0.0; n.play("rest"); D.fx.dust(n.position, 4, .9, 1)
		"wind_sweep": if n.t > .62: n.play("sweep"); e.done = false
		"sweep":
			turn = 0.0; go = dir * .6; if not e.done and n.t > .10 and gap < 1.25: _meet(e, dir)
			elif n.t > .42: n.play("rest")
		"wind_roll":
			if n.t < .55: e.aim = dir
			else: turn = 0.0
			if n.t > .75: n.play("roll"); e.done = false
		"roll":
			turn = 0.0; go = e.aim * 4.6; if not e.done and gap < .66: _meet(e, dir)
			elif n.t > .74: n.play("dizzy" if not e.done else "run"); e.cool = .9
		"dizzy": turn = 0.0; if n.t > 1.7: n.play("run"); e.cool = .7
		"fall": turn = 0.0; n.lift = maxf(0.0, n.lift - d * 2.8); if n.lift <= 0.0: n.play("rest")
		"rest": n.lift = move_toward(n.lift, 0.0, d * 2.4); if n.t > (1.0 if n.high() == 0.0 else 1.5): n.play("run" if n.high() == 0.0 else "rise"); e.cool = .5
		"rise": n.lift = move_toward(n.lift, n.high(), d * 1.5); go = -dir * .8; if n.lift >= n.high(): n.play("run"); e.cool = .6
		"wind_dive": n.lift = move_toward(n.lift, n.high() + .14, d); e.aim = dir; e.reach = clampf(gap, 1.0, 2.8); if n.t > .78: n.play("dive"); e.done = false
		"dive":
			turn = 0.0; var g := clampf(n.t / .62, 0.0, 1.0); go = e.aim * e.reach / .62; n.lift = lerpf(n.high() + .14, .30, sin(minf(g * 1.25, 1.0) * PI * .5)) if g < .8 else lerpf(.30, 0.0, (g - .8) / .2)
			if not e.done and g > .4 and gap < .72: _meet(e, dir)
			elif g >= 1.0: n.lift = 0.0; n.play("rest")
		_:
			var calm: String = "idle" if lost else "run"; if n.act != calm and not (n.act in ["spit", "pop", "gust"] and n.t < .3): n.play(calm)
			if not lost:
				n.lift = move_toward(n.lift, n.high(), d * 1.5); var mine := is_same(e, e_); var near: float = (1.60 if n.kind == "navch" else 1.95) + (0.0 if mine else .55); go = dir * clampf((gap - near) * 1.9, -1.1, 1.5) + dir.cross(Vector3.UP) * float(e.way) * .55
				if e.cool <= 0.0 and gap < 3.3 and D.over <= 0.0 and not his.any(func(x): return x.n.act.begins_with("wind") or x.n.act in ["leap", "roll", "dive", "sweep"]) and (st == "stance" or not mine and st == "combo" and randf() < d * .8):
					e.reply = _choose(); e.done = false; n.play("wind_roll" if n.kind == "yast" else "wind_dive" if n.high() > 0.0 else "wind_sweep" if gap < 1.35 and randf() < .5 else "wind_leap"); e.cool = randf_range(1.0, 1.7) if mine else randf_range(2.4, 3.6); if randf() < .4: e.way = -e.way
	_sound(e); var p: Vector3 = n.position; e.kv = (e.kv as Vector3).move_toward(Vector3.ZERO, d * 9.0); n.position = D.field.move(f.inside(p + (go + e.kv) * d, f.R - .4), F_(p)); var real: float = ((n.position - p) * XZ).length() / maxf(d, .001)
	if n.act == "run" and go.length() > .3 and real < go.length() * .3: e.way = -e.way   # мананд, хаданд тулбал нөгөө тийш
	n.vel = go.length() if n.act == "run" else 0.0; if turn > 0.0: n.rotation.y = lerp_angle(n.rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-d * turn))
	elif n.act in ["leap", "roll", "dive"]: n.rotation.y = atan2(e.aim.x, e.aim.z)
	n.step(d)
func _sound(e: Dictionary) -> void:   # duu.gd зөвхөн тоглогчийн мангасыг сонсдог
	var a: String = e.n.act; if a == e.was: return
	e.was = a; if not a in ["run", "alert", "hurt"]: D.duu._all(D.duu.FOE.get(e.n.kind, {}).get(a, []), .45)
func _choose() -> String:   # энэ дайралтад юу хийх вэ. Дараалж хоёр цохиулахгүй
	var r := randf(); var bad := (.10 if fresh else .26) if aimed > 1 else 0.0; aimed += 1
	if r < bad: aimed = 0; return "hurt"
	return "guard" if r < bad + (1.0 - bad) * .55 else "dodge"
func _meet(e: Dictionary, dir: Vector3) -> void:   # мангас хүрлээ
	e.done = true; var n: Node3D = e.n; var p: Vector3 = b.position + Vector3(0, .62, 0) - dir * .32
	if b.act_name in ["hop", "roll"]: return
	if b.act_name in ["spin", "smash", "hit3"] and b.act_t < b.LEN[b.act_name] * .7: _wound(e, "stab"); e.kv = -dir * 3.0; return   # савж байсан сэлэм рүү нь өөрөө орлоо
	if e.reply != "hurt":
		if b.act_name != "cross": b.act("cross"); b.act_t = b.LEN.cross * .8
		D.sparks.append([p, 0.0, 1, Vector2(.7, .7)]); D.duu.play("clank", .55, 1.1); push = dir * 1.5; e.kv = -dir * 3.4; n.lift = 0.0; n.flash = .6; n.struck(1, 0.0); n.play("dizzy" if n.kind == "yast" else "rest"); e_ = e; _plan(.13); return
	b.act("hurt"); push = dir * 2.4; st = "reel"; t = 0.0; seq = []; D.sparks.append([p, 0.0]); D.duu.play("hit", .5, .85); b.face.mood = "sad"; foe_hits += 1; if n.act in ["leap", "dive"]: n.lift = 0.0; n.play("rest")
	e.kv = -dir * 1.6

# ---- Хонгор
func _spot() -> Vector3: return D.field.solve(f.inside(D.hero.position + f.ahead() * 1.9 - f.right() * 1.9, f.R - 1.3)) * XZ   # камерт үргэлж харагдах газар: тоглогчийн зүүн урд
func _hongor(d: float, lost: bool) -> void:
	var s := _spot(); spot = spot.move_toward(s, d * 1.7); push = push.move_toward(Vector3.ZERO, d * 7.0); var go := Vector3.ZERO; var look := Vector3.ZERO; b.duck = move_toward(b.duck, 0.0, d * 3.0)
	if not e_.is_empty() and _find(e_.n).is_empty(): e_ = {}
	if e_.is_empty() and not his.is_empty(): e_ = _pick()
	if his.is_empty() and D.over <= 0.0 and f.state == "fight" and f.pal: _grab()
	var m: Node3D = f.m; var won: bool = D.over > 0.0 and D.mhp <= 0.0 and not f.more()
	if lost or won or f.state == "out":   # дууслаа: Жангар руугаа эргэнэ
		look = D.hero.position - b.position; if won and fin == 3: _both(m, ((m.position - b.position) * XZ).normalized())
		if won: b.face.mood = "smile"; var hz: Vector3 = D.hero.global_basis.z * XZ; var hx := hz.cross(Vector3.UP).normalized(); hx *= -1.0 if (b.position - D.hero.position).dot(hx) < 0.0 else 1.0; var g: Vector3 = (D.hero.position + hx * .80 - hz.normalized() * .25 - b.position) * XZ; go = g.limit_length(.8) * 3.4 if g.length() > .12 else Vector3.ZERO; look = g if g.length() > .5 else hz
		else: b.face.mood = "wow"; go = (look * XZ).limit_length(1.0) * 2.4 if look.length() > 1.0 else Vector3.ZERO
		if not b.busy() or b.act_name in ["cross", "kneel"]: b.act_name = ""; b.gesture(D.sling.CHEER if won and D.over > .9 else {})
	elif last(): var r := _with(d, m); go = r[0]; look = r[1]
	elif e_.is_empty(): look = m.position - b.position; go = ((spot - b.position) * XZ).limit_length(1.0) * 1.6; st = "stance"; seq = []
	else: var r := _duel(d); go = r[0]; look = r[1]
	_move(d, go, look)
func _pick() -> Dictionary:   # дайрах гэж буй, эсвэл хамгийн ойрынх
	var B := his.duplicate(); B.sort_custom(func(x, y): return x.n.position.distance_to(b.position) - (2.0 if x.n.act.begins_with("wind") else 0.0) < y.n.position.distance_to(b.position) - (2.0 if y.n.act.begins_with("wind") else 0.0)); return B[0]
func _move(d: float, go: Vector3, look: Vector3) -> void:
	if b.busy() and dash != Vector3.ZERO: var g: float = b.act_t / b.LEN[b.act_name]; var S: Array = {"hop": [.02, .12, .42, .66], "roll": [0.0, .12, .78, 1.0]}.get(b.act_name, D.STRIKE.get(b.act_name, D.STRIKE.hit1).get("go", [.2, .32, .5, .66])); go = dash * smoothstep(S[0], S[1], g) * (1.0 - smoothstep(S[2], S[3], g)); vel = go
	elif b.busy(): vel = vel.move_toward(Vector3.ZERO, d * 14.0)
	else: dash = Vector3.ZERO; vel = vel.move_toward(go, d * 11.0)
	var p: Vector3 = b.position; b.position = D.field.move(f.inside(p + (vel + push) * d, f.R - .4), F_(p)); look *= XZ
	if b.act_name == "roll": look = dash
	if look.length() > .05: var y := lerp_angle(b.rotation.y, atan2(look.x, look.z), 1.0 - exp(-d * (13.0 if not b.busy() or b.act_name == "cross" else 7.0))); b.turn = rad_to_deg(angle_difference(b.rotation.y, y)) / maxf(d, .001); b.rotation.y = y
	var fw: float = vel.dot(b.global_basis.z.normalized()); b.vel = 0.0 if b.busy() else maxf(absf(fw), vel.length() * .55); b.step(d)
func _plan(wait := 0.0) -> void:   # дараагийн дараалал: өмнөхөө давтахгүй
	var i := randi() % SEQ.size(); if i == last_seq: i = (i + 1 + randi() % (SEQ.size() - 1)) % SEQ.size()
	last_seq = i; seq = SEQ[i].duplicate(); if fresh and seq.size() == 2: seq.append("hit3" if randf() < .5 else "spin")
	step_ = -1; st = "combo"; t = -wait; hit = true
func _duel(d: float) -> Array:   # [явах хурд, харах зүг]
	var n: Node3D = e_.n; var w: Vector3 = (n.position - b.position) * XZ; var gap := w.length(); var to: Vector3 = w / gap if gap > .02 else Vector3.FORWARD; var go := Vector3.ZERO
	# хажуугийнх нь дайрч байвал түүн рүү эргэнэ
	var A: Dictionary = {}
	for x in his: if x.n.act.begins_with("wind") or x.n.act in ["leap", "roll", "dive", "sweep"] and not x.done: A = x
	if not A.is_empty() and (st in ["stance", "answer"] or st == "combo" and not b.busy()): e_ = A; n = A.n; w = (n.position - b.position) * XZ; gap = w.length(); to = w / maxf(gap, .02); if st != "answer": st = "answer"; t = 0.0
	match st:
		"answer": go = _answer(A, n, to, gap)
		"reel":
			if t > (.55 if fresh else .85): b.face.mood = "angry"; _plan()   # цохиулаад уурлан шууд дайрна
			elif not b.busy(): b.duck = move_toward(b.duck, .55, d * 9.0)
		"combo":
			if t >= 0.0: go = _swing(d, n, to, gap)
			elif b.act_name == "cross" and t > -.02: b.act_name = ""
		_:   # тойрч, зайгаа тааруулна; мангас дайрахгүй бол өөрөө орно
			if b.act_name == "cross": b.act_name = ""
			var r: Vector3 = f.right(); var p: Vector3 = n.position + (-r if (b.position - n.position).dot(r) < 0.0 else r) * 1.45; p += (spot - p * XZ).limit_length(1.5) * .9; go = ((p - b.position) * XZ).limit_length(1.0) * 1.5
			if gap < 1.05: go = -to * 1.2
			if t > pause and n.act in ["run", "rest", "dizzy", "hurt", "alert"] and (n.lift < .45) and D.over <= 0.0: _plan()
	return [go, to]
func _answer(A: Dictionary, n: Node3D, to: Vector3, gap: float) -> Vector3:
	if A.is_empty():
		if b.act_name in ["hop", "roll"]: return Vector3.ZERO
		_plan(.02); return Vector3.ZERO
	var a: String = n.act; var late: bool = a == "wind_leap" and n.t > .50 or a == "wind_roll" and n.t > .62 or a == "wind_dive" and n.t > .74 or a == "wind_sweep" and n.t > .46 or not a.begins_with("wind")
	if b.busy() or not late: return -to * .5 if gap < 1.0 and not b.busy() else Vector3.ZERO
	match A.reply:
		"guard": b.act("cross"); dash = Vector3.ZERO
		"dodge":
			if a.begins_with("wind") or n.t < .04: return Vector3.ZERO
			if a == "sweep" or randf() < .4: b.act("hop"); dash = -to * 3.2
			else: var s := to.cross(Vector3.UP); s *= -1.0 if (spot - b.position).dot(s) < 0.0 else 1.0; b.act("roll"); dash = (s * .9 + to * .35).normalized() * 3.0
			D.duu.play("roll", .3)
	return Vector3.ZERO
func _swing(_d: float, n: Node3D, to: Vector3, gap: float) -> Vector3:   # хоёр сэлмийн дараалал
	if step_ >= 0 and b.busy() and b.act_name in CUT:
		var a: String = b.act_name; var g: float = b.act_t / b.LEN[a]
		if not hit and g >= AT[a]: hit = true; _land(a)
		if g < FREE[a]: return Vector3.ZERO
	elif b.busy() and not b.act_name == "cross": return Vector3.ZERO
	if n.lift > .5 and n.high() > 0.0 and step_ < 0 and n.act != "rest": st = "stance"; t = 0.0; pause = .5; return Vector3.ZERO
	if step_ + 1 >= seq.size(): st = "stance"; t = 0.0; pause = randf_range(.35, .7) if fresh else randf_range(.7, 1.25); return Vector3.ZERO
	if step_ < 0 and gap > 1.9 and t < 1.2: b.act_name = "" if b.act_name == "cross" else b.act_name; return to * 3.1   # давхиж очно
	step_ += 1; var a: String = seq[step_]; var e := _find(n)
	if not e.is_empty() and e.hp <= e.full * (.24 if fresh else .20): a = HEAVY[heavy % 3]; heavy += 1; seq = seq.slice(0, step_) + [a]   # дуусгах цохилт нь үргэлж хүнд
	var S: Array = D.STRIKE.get(a, D.STRIKE.hit1).go; b.act(a); hit = false; b.face.mood = "angry"; dash = to * clampf((gap - .74) / ((S[2] + S[3] - S[0] - S[1]) * .5 * b.LEN[a]), .15, 4.6); D.duu.play("swing_big" if a in HEAVY else "swing", .40, randf_range(.85, 1.0)); return Vector3.ZERO
func _land(a: String) -> void:   # сэлэм хүрэх агшин
	var z: Vector3 = b.global_basis.z.normalized()
	for e in his.duplicate():
		var w: Vector3 = (e.n.position - b.position) * XZ; if w.length() < (1.55 if a == "spin" else 1.35) and (a == "spin" or z.dot(w.normalized()) > .2) and e.n.act != "knock": _wound(e, a)
	if a == "smash": D.fx.dust(b.position + z * .7, 9, 1.4, 1); D.duu.play("slam", .45, 1.2)
	if last() and fin == 0: _tap(a)
func _wound(e: Dictionary, a: String) -> void:
	var n: Node3D = e.n; var w: Vector3 = (n.position - b.position) * XZ; w = w.normalized(); var big: bool = a in ["hit3", "smash"]; var hp: float = e.hp - e.full * CUT[a] * (1.15 if fresh else 1.0) * (1.25 if n.act == "dizzy" else 1.0); var over: bool = hp <= 0.0 and a in HEAVY and can_kill()
	e.hp = hp if over else maxf(1.0, hp); n.flash = 1.0; var s: float = D.STRIKE.get(a, D.STRIKE.hit3 if D.STRIKE.has("hit3") else D.STRIKE.smash).side; n.struck(2 if big else 1 if a in ["stab", "spin"] else 0, s); D.sparks.append([n.position + Vector3(0, .42 + n.lift, 0) - w * .18, 0.0, 2 if over else 1, Vector2(s, .6)]); D.fx.burst(n.position + Vector3(0, .4 + n.lift, 0), w, n.kind, 14 if over else 6, 2.3 if over else 1.5); D.duu.play("hit_big" if over or big else "hit", .6 if over else .38)
	if over: _die(e, w, 2.9 if a != "spin" else 2.4); beaten += 1; D.foes.shake(.55); D.stop = maxf(D.stop, .05); D.duu.play("far_shout", .5, 1.35); pause = .55; return
	e.kv = w * (3.2 if big else 2.2 if a in ["stab", "spin"] else 1.3)
	if n.act in ["leap", "roll", "dive"]: n.lift = 0.0
	if big and n.downs(): n.play("knock"); n.toss(2.5)
	elif n.act in ["dizzy", "stun"]: pass
	elif n.high() > 0.0 and n.lift > .1: n.play("fall")
	else: n.play("hurt")
func can_kill() -> bool: return his.size() > 1 or f.pal != null or D.mhp > 0.0   # хамгийн сүүлчийнхийг ганцаараа биш
func _die(e: Dictionary, w: Vector3, v: float) -> void:
	var n: Node3D = e.n; n.play("die"); n.toss(v); n.lift = maxf(n.lift, .02); _sound(e); f.dead.append(n); gone.append({"n": n, "kv": w * 4.4}); his = his.filter(func(x): return not is_same(x, e)); if is_same(e, e_): e_ = {}; st = "stance"; t = 0.0; seq = []

# ---- тоглогч Хонгорын мангасыг цохивол (tul3.gd _strikes, do)
func near(p: Vector3) -> Node3D:
	var o: Node3D = null; var r := 1.6
	if on: for e in his: var g: float = ((e.n.position - p) * XZ).length(); if g < r: r = g; o = e.n
	return o
func cut(h: Node3D) -> void:
	if not on: return
	var a: String = h.act_name; var S: Dictionary = D.STRIKE.get(a, {}) if h.busy() and D.DMG.has(a) else {}; var g: float = h.act_t / h.LEN[a] if not S.is_empty() else 0.0
	for e in his.duplicate():
		if S.is_empty() or g < S.at[0]: e.cut = false; continue
		var n: Node3D = e.n; var w: Vector3 = (n.position - h.position) * XZ; if e.cut or g > S.at[1] or w.length() > 1.14 + S.far or h.global_basis.z.dot(w.normalized()) < (0.0 if S.force > 0 else .35) or not n.reached(h.lift) or n.act == "knock": continue
		e.cut = true; w = w.normalized(); D.stop = maxf(D.stop, S.stop * .7); var k: float = D.hit(D.DMG[a]) * n.soft(); e.hp -= maxf(1.0, k); if not can_kill(): e.hp = maxf(1.0, e.hp)
		n.flash = 1.0; n.struck(S.force, S.side); D.nums.append([n.position + Vector3(0, .85 + n.lift, 0), str(maxi(1, roundi(k))), 0.0, D.YELLOW, [28, 31, 42][S.force]]); D.sparks.append([n.position + Vector3(0, .4 + n.lift, 0) - w * .18, 0.0, S.force, Vector2(S.side, .6)]); D.fx.burst(n.position + Vector3(0, .4, 0), w, n.kind, [5, 7, 12][S.force], 1.6); e.kv = w * (1.6 + S.force)
		if e.hp <= 0.0: _die(e, w, 2.6); D.duu.play("last", .7)
		elif S.force == 2 and n.downs(): n.lift = 0.0; n.play("knock"); n.toss(2.8)
		elif n.act == "run": n.play("fall" if n.high() > 0.0 and n.lift > .1 else "hurt")

# ---- ганц үлдсэн мангас: хоёулаа
func prey() -> bool:   # ээлжилж Хонгор руу дайрна
	if not on or not last() or fin > 0 or st == "reel" or b.position.distance_to(f.m.position) > 2.9: return false
	aimed += 1; return aimed % 2 == 0
func bitten() -> void:   # Хонгор руу дайрсан нь хүрлээ: заавал хаана
	var w: Vector3 = ((b.position - f.m.position) * XZ).normalized(); if b.act_name != "cross": b.act("cross"); b.act_t = b.LEN.cross * .8
	push = w * 1.6; f.kv = -w * 3.0; f.walk = Vector3.ZERO; f.mv = Vector3.ZERO; D.sparks.append([b.position + Vector3(0, .62, 0) - w * .3, 0.0, 1, Vector2(.7, .7)]); D.duu.play("clank", .8); D.foes.shake(.3); _plan(.12)
func _with(d: float, m: Node3D) -> Array:
	var w: Vector3 = (m.position - b.position) * XZ; var gap := w.length(); var to: Vector3 = w / gap if gap > .02 else Vector3.FORWARD; var go := Vector3.ZERO; ft += d
	if fin == 0 and D.mhp <= f.full * SHARE and D.mhp > 0.0 and D.over <= 0.0 and f.state == "fight" and not m.act in ["under", "sink", "alert"]: fin = 1; ft = 0.0; seq = []; st = "stance"
	if fin > 0: return _finish(m, to, gap)
	# тоглогчийн эсрэг биш, зүүн хажууд нь: хоёр талаас нь хавчина
	side = (-f.right() * .95 + f.to * .45).normalized(); var p: Vector3 = m.position + side * 1.25
	if f.prey_ == b and (m.act.begins_with("wind") or m.act in ["leap", "roll"]):
		if m.act.begins_with("wind") and m.t < .5 or b.busy() and b.act_name != "cross": return [Vector3.ZERO, to]
		if b.act_name != "cross": b.act("cross"); dash = Vector3.ZERO
		return [Vector3.ZERO, to]
	if st == "combo":
		if t >= 0.0: go = _swing(d, m, to, gap)
		elif t > -.02 and b.act_name == "cross": b.act_name = ""
		return [go, to]
	if st != "stance": st = "stance"; t = 0.0
	if b.act_name == "cross": b.act_name = ""
	go = ((p - b.position) * XZ).limit_length(.8) * (3.2 if gap > 2.0 else 2.0)
	if t > pause + .5 and D.mhp > 0.0 and D.over <= 0.0 and f.state == "fight" and m.act in ["run", "rest", "dizzy", "stun", "stuck"] and m.lift < .5 and gap < 2.4: _plan(); seq = seq.slice(0, 2)
	return [go, to]
func _tap(a: String) -> void:   # Хонгор тоглогчийн мангасыг цохив: tul3.gd-ийн хариу хэвээр, түлхэх зүг нь Хонгороос
	var m: Node3D = f.m; var w: Vector3 = (m.position - b.position) * XZ; if D.mhp <= 0.0 or w.length() > 1.45 or m.act in ["rise", "up", "under", "knock", "die"] or m.lift > .7: return
	var n: int = maxi(1, mini(roundi(f.full * CUT[a] * (.62 if fresh else .50)), ceili(D.mhp) - 1)); var k: int = f.row; f._hurt(n, 0.0, "smash" if a in ["hit3", "smash"] else "stab" if a in ["stab", "spin"] else "hit1"); f.row = k; f.kv = w.normalized() * (3.0 if a in HEAVY else 1.5); D.duu.play("hit", .5)
func _finish(m: Node3D, to: Vector3, gap: float) -> Array:
	var h: Node3D = D.hero; f.prey_ = null
	match fin:
		1:   # хажуугаас нь (камерт мангасыг халхлахгүй) хүрч очоод мөрөөрөө, хоёр сэлмээрээ түлхэж тэнцвэрийг нь алдуулна
			if b.busy() and b.act_name in ["cross"]: b.act_name = ""
			side = (-f.right() * .95 + f.to * .45).normalized(); var p: Vector3 = m.position + side * .92; var q: Vector3 = (p - b.position) * XZ
			if q.length() < .28 or ft > 1.3 and gap < 1.5 or ft > 2.2:
				b.act("cross"); b.act_t = b.LEN.cross * .6; push = to * 1.2; m.play("stun"); m.daze = 9.0; m.struck(1, 1.0); m.flash = .7; f._quiet(); f._drop_shots(); f.kv = to * 1.1; f.mire = 0.0; D.sparks.append([m.position + Vector3(0, .55, 0) - to * .25, 0.0, 2, Vector2(.7, .7)]); D.foes.shake(.5); D.punch = .6; D.duu.play("clank", .8, .9); D.duu.play("far_shout", .6, 1.3); fin = 2; ft = 0.0
			return [q.normalized() * 3.8 if q.length() > .1 else Vector3.ZERO, to]
		2:   # хоёр сэлмээ толгой дээрээ өргөөд тоглогчийг хүлээнэ
			m.daze = 9.0; b.face.mood = "bold"; if ft > .22 and b.act_name != "hit3": b.act("hit3"); dash = Vector3.ZERO
			if b.act_name == "hit3": b.act_t = minf(b.act_t, b.LEN.hit3 * .36)
			if h.busy() and D.DMG.has(h.act_name) and not D.struck and f.gap < 2.2 and h.act_t < h.LEN[h.act_name] * .5: fin = 3; ft = 0.0
			elif ft > WAIT: fin = 3; ft = 1.0
			return [to * 1.6 if gap > 1.15 and b.act_name != "hit3" else Vector3.ZERO, to]
	m.daze = 9.0; if b.act_name != "hit3": b.act("hit3"); b.act_t = b.LEN.hit3 * .36; hit = false
	if ft < 1.0:   # тоглогчийн сэлэм хүрэх агшинд таарч буулгана
		var k: float = h.act_t / h.LEN[h.act_name] if h.busy() else 1.0; var left_: float = (D.STRIKE.get(h.act_name, D.STRIKE.hit1).at[0] - k) * (h.LEN[h.act_name] if h.busy() else 1.0) if h.busy() and D.DMG.has(h.act_name) else 0.0
		if left_ > .09: b.act_t = b.LEN.hit3 * .36
		if D.mhp <= 0.0: _both(m, to); return [Vector3.ZERO, to]
		if ft > .7: fin = 2; ft = .3; return [Vector3.ZERO, to]   # тоглогч онож чадсангүй: дахин өргөнө
		if b.act_t > b.LEN.hit3 * .62: b.act_t = b.LEN.hit3 * .62
	elif b.act_t >= b.LEN.hit3 * AT.hit3 and D.mhp > 0.0: f._hurt(9999, 0.0, "smash"); _both(m, to)
	return [Vector3.ZERO, to]
func _both(m: Node3D, to: Vector3) -> void:   # tul3.gd _hurt: сүүлчийн цохилт, хоёр талаас зэрэг
	var w: Vector3 = (to + f.to).normalized() if (to + f.to).length() > .3 else to; f.kv = w * 5.6; m.toss(3.4); for q in [to, f.to]: D.sparks.append([m.position + Vector3(0, .5, 0) - q * .2, 0.0, 2, Vector2(.8 if q == to else -.8, .7)]); D.fx.burst(m.position + Vector3(0, .45, 0), q, m.kind, 14, 2.6)
	fin = 4; D.foes.shake(1.1); D.stop = maxf(D.stop, .14); D.punch = 1.7; D.duu.play("hit_big", 1.0, .9); D.duu.play("far_shout", .7, 1.25, .1); b.face.mood = "smile"

# ---- камер: хавцлын энгэр Жангарыг халхлахгүй (tul3.gd _want)
var lean_ := 0.0
func lean(a: float, h: Vector3, d: float) -> float:   # Хонгор дэлгэцээс гарах гэвэл камер түүн рүү бага зэрэг эргэнэ, тоглогчийн мангас үлдэнэ. a = камерын өөрийн өнцөг
	var e: Vector3 = h - Vector3(sin(a), 0, cos(a)) * 3.0; var go := func(n: Node3D) -> float: return angle_difference(a, atan2(n.position.x - e.x, n.position.z - e.z))
	var g: float = go.call(b); var w := signf(g) * clampf(absf(g) - .46, 0.0, .62); var m_: float = go.call(f.m); if D.over <= 0.0: w = clampf(w, minf(m_ - .52, 0.0), maxf(m_ + .52, 0.0))
	lean_ = lerpf(lean_, w, 1.0 - exp(-d * 3.0)); return lean_
func clear(h: Vector3, e: Vector3) -> Vector3:
	var a := h + Vector3(0, .40, 0); var up := 0.0
	for i in range(1, 9): var k := i / 8.0; var p := a.lerp(e, k); up = maxf(up, (F_(p) + .22 - p.y) / k)
	if up <= 0.0: return e
	var k := clampf(1.0 - up * .16, .62, 1.0); var o := h + (e - h) * Vector3(k, 1.0, k) + Vector3(0, minf(up, 2.2), 0); o.y = maxf(o.y, F_(o) + .35); return o

# ---- амь нь: жинхэнэ мангас гэдгийг харуулна
func draw() -> void:
	if not on: return
	var k: float = D.u()
	for e in his:
		var n: Node3D = e.n; var q: Vector3 = n.position + Vector3(0, D.foes.DATA[n.kind].tall + .08 + n.lift * .6, 0); if D.cam.is_position_behind(q): continue
		var p: Vector2 = D.at(q); p.y = maxf(p.y, 58 * k); if Rect2(Vector2.ZERO, D.size).has_point(p): D._gauge(Rect2(p - Vector2(24 * k, 4 * k), Vector2(48 * k, 6 * k)), e.hp / e.full, Color(.80, .42, .24))
