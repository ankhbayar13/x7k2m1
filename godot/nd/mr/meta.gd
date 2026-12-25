# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends RefCounted
const Gear = preload("res://nd/mr/gear.gd")
const GR:= ["D", "C", "B", "A", "S"]; const ODDS:= [40, 22, 10, 4, 1]; const NONE:= 23; const PRICE:= 120; const MISS:= 25
const COATS:= ["heer", "huren", "zeerd", "bor", "saaral", "har"]; const CN:={"heer": "Хээр", "huren": "Хүрэн", "zeerd": "Зээрд", "bor": "Бор", "saaral": "Саарал", "har": "Хар"}
const LV:= ["Сумын наадам", "Аймгийн наадам", "Улсын наадам"]; const PAY:= [80, 60, 45, 30, 20, 10]; const MUL:= [1.0, 1.7, 2.6]; const SILKP:= [0, 0, 0, 120, 120, 120, 350, 350, 350, 900, 900, 1200]; const DAYS:= 5
var g:= 300; var hs: Array = []; var sel: Array = [0, 0, 0, 0, 0, 0]; var open:= 0; var lv: Array = [0, 0, 0, 0, 0, 0]; var box: Array = [1, 0, 0, 0, 0, 0]; var silk:= 0; var deel:= 0; var os: Array = [0, 1, 2]; var od: Array = [0, 1, 2, 3, 4, 5, 6, 7]; var nid:= 1; var pf: Array = [{}, {}, {}, {}, {}, {}]; var rng:= RandomNumberGenerator.new(); var keep:= true
func _init() -> void: rng.randomize(); give(0, "heer", 0)
static func deelp() -> Array: return Gear.DL.slice(0, 18).map(func(d): return Gear.PR[d[1]])
func give(a: int, c: String, gr: int) -> Dictionary:
	var h:={"i": nid, "a": a, "c": c, "g": gr, "w": 0, "k": 0, "r": 0, "q": 0.0, "n": 0, "o": rng.randi_range(52, 78)}; nid += 1; hs.append(h)
	if not cur(a) or cur(a).a != a: sel[a] = h.i
	return h
func by(i: int) -> Dictionary:
	for h in hs: if h.i == i: return h
	return{}
func cur(a: int) -> Dictionary: return by(int(sel[a]))
func of(a: int) -> Array:
	var o:= hs.filter(func(h): return h.a == a); o.sort_custom(func(x, y): return x.g > y.g if x.g != y.g else (x.c < y.c if x.c != y.c else x.i < y.i)); return o
func groups(a: int) -> Array:
	var o:= []; for h in of(a):
		if not o.is_empty() and o[-1][0].c == h.c and o[-1][0].g == h.g: o[-1].append(h)
		else: o.append([h])
	return o
func merge(l: Array) -> Dictionary:
	if l.size() < 3 or l[0].g >= 4: return{}
	var a: int = l[0].a; var was:= false; var n:= give(a, l[0].c, l[0].g + 1)
	for i in 3: var h: Dictionary = l[i]; n.w += h.w; n.k += h.k; n.r += h.r; was = was or h.i == int(sel[a]); hs.erase(h)
	if was or not cur(a): sel[a] = n.i
	return n
func draw(a: int) -> Dictionary:
	if box[a] < 1: return{}
	box[a] -= 1; var r:= rng.randi_range(1, 100); var gr:= -1
	for i in 5:
		r -= ODDS[i]
		if r <= 0: gr = i; break
	if gr < 0: g += MISS; return{"none": true}
	return give(a, COATS[rng.randi() % 6], gr)
func buy(a: int) -> bool:
	if g < PRICE: return false
	g -= PRICE; box[a] += 1; return true
func finish(a: int, l: int, place: int) -> Dictionary:
	var h:= cur(a); var gold:= int(PAY[place - 1] * MUL[l]); g += gold; h.r += 1; h.n = maxi(0, h.n - 1); var o:={"gold": gold, "box": 0, "age": -1, "lv": -1}
	if place <= 5: h.k += 1
	if place == 1:
		h.w += 1; box[a] += 1; o.box = 1
		if l == lv[a] and l < 2: lv[a] = l + 1; o.lv = l + 1
		if a == open and a < 5: open = a + 1; o.age = a + 1; give(a + 1, COATS[rng.randi() % 6], 0); box[a + 1] += 1
	return o
func learn(a: int, pace: float, hits: int, bad: int) -> void:
	if pace < 0.93: return
	var p: Dictionary = pf[a]
	if p.is_empty(): pf[a] ={"p": pace, "s": float(hits), "e": float(bad), "n": 1}
	else: p.p = lerpf(p.p, pace, 0.6 if pace > p.p else 0.25); p.s = lerpf(p.s, hits, 0.35); p.e = lerpf(p.e, bad, 0.35); p.n += 1
func share() -> void:
	return  # other players: after login
	var o:= []; var top:= []
	for a in 6:
		var h:= cur(a); var b:= best(a); top.append([COATS.find(b.c), b.g, b.k, b.w] if b and b.k > 0 else [])
		o.append([COATS.find(h.c), h.g, silk, roundi(pf[a].p * 10000.0), roundi(pf[a].s * 10.0), roundi(pf[a].e * 10.0)] if h and not pf[a].is_empty() else [])
	JavaScriptBridge.eval("try{localStorage.setItem('dxx_mrme',JSON.stringify({t:Date.now(),h:" + JSON.stringify(o) + ",k:" + JSON.stringify(top) + "}))}catch(e){}", true)
func best(a: int) -> Dictionary:
	var l:= of(a); l.sort_custom(func(x, y): return x.k > y.k if x.k != y.k else x.w > y.w); return l[0] if l else{}
func train(p: Dictionary, k: int) -> void:
	if p.d >= DAYS: return
	p.d += 1
	match k:
		0: p.t += rng.randf_range(20.0, 29.0); p.f += rng.randf_range(22.0, 32.0)
		1: p.t += rng.randf_range(9.0, 16.0); p.f += rng.randf_range(8.0, 14.0)
		2: p.t -= rng.randf_range(0.0, 5.0); p.f -= rng.randf_range(28.0, 40.0)
	p.t = clampf(p.t, 0.0, 100.0); p.f = clampf(p.f, 0.0, 100.0)
static func qual(p: Dictionary, h: Dictionary) -> float: return clampf(1.12 - absf(p.t - h.o) / 32.0, -0.4, 1.0) * (1.0 - maxf(0.0, p.f - 18.0) / 100.0) if p.t <= h.o + 20.0 else -0.4
static func qn(q: float) -> String: return "Маш сайн" if q > 0.85 else "Сайн" if q > 0.6 else "Дунд" if q > 0.3 else "Муу"
func power(a: int) -> Dictionary: var h:= cur(a); return{"g": h.g, "q": h.q if h.n > 0 else 0.0}
func save() -> void:
	if not keep: return
	var s:= JSON.stringify({"g": g, "hs": hs, "sel": sel, "open": open, "lv": lv, "box": box, "silk": silk, "deel": deel, "os": os, "od": od, "nid": nid, "pf": pf})
	NDG.save.mr = s
func restore() -> void:
	var s = NDG.save.get("mr", "")
	if typeof(s) != TYPE_STRING or s == "": return
	var d = JSON.parse_string(s)
	if typeof(d) != TYPE_DICTIONARY or not d.has("hs") or d.hs.is_empty(): return
	for k in ["g", "open", "silk", "deel", "nid"]: set(k, int(d[k]))
	for k in ["sel", "lv", "box", "os", "od"]: set(k, d[k].map(func(x): return int(x)))
	hs = d.hs; for i in 8: if not i in od: od.append(i)
	for i in 3: if not i in os: os.append(i)
	if typeof(d.get("pf")) == TYPE_ARRAY and d.pf.size() == 6: pf = d.pf.map(func(x): return x if typeof(x) == TYPE_DICTIONARY and x.get("p", 0.0) > 0.93 else{})
	deel = clampi(deel, 0, 17); silk = clampi(silk, 0, 11)
	for h in hs: for k in ["i", "a", "g", "w", "k", "r", "n", "o"]: h[k] = int(h[k])
