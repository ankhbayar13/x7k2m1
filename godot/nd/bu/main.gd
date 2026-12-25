# Naadam: wrestling, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
const Body = preload("res://nd/bu/body.gd")
const Bokh = preload("res://nd/bu/bokh.gd")
const Gym = preload("res://nd/bu/gym.gd")
const Hat = preload("res://nd/bu/hat.gd")
const Rise = preload("res://nd/bu/rise.gd")
const FREE:= 1.75; const CL:= 0.78
var NEED: float:
	get:
		if prac >= 0: return 0.5
		return 0.66 - clampf((gt - bt0 - 18.0) * 0.01, 0.0, 0.24)
var cam:= Camera3D.new(); var ui: Control
var w: Array = []
var st:= "menu"; var t:= 0.0; var gt:= 0.0
var c:= Vector3.ZERO; var phi:= 0.0; var d:= FREE; var dT:= FREE
var th:={}
var score:= [0, 0]
var inp:= 0.0; var press:={}
var msg:= ""; var msgt:= 0.0; var msgc:= Color.WHITE
var slow:= 1.0; var hs:= 0.0; var col:= true; var pen:={}; var brt:= 3.0
var ai:={"p": 0.0, "t": 0.0, "g": 0.6, "r": -1.0, "m": 1.5}
var ai0:={"p": 0.0, "t": 0.0, "g": 0.6, "r": -1.0, "m": 1.0}
var demo:= false; var winner:= -1; var reach:= 0.0
var ring: MeshInstance3D; var ringm: StandardMaterial3D
var cp:= Vector3(0, 1.2, 5.4); var ct:= Vector3(0, 0.95, 0); var shake:= 0.0
var snd:={}; var aud:={}
const RK:= ["Сумын Начин", "Сумын Заан", "Аймгийн Начин", "Аймгийн Харцага", "Аймгийн Заан", "Аймгийн Арслан", "Аймгийн Хурц Арслан", "Аймгийн Хурц Бадрангуй Арслан", "Улсын Начин", "Улсын Харцага", "Улсын Заан", "Улсын Гарьд", "Улсын Арслан", "Улсын Аварга", "Улсын Далай Аварга", "Улсын Дархан Аварга"]
const LV:= [0.0, 0.07, 0.14, 0.21, 0.29, 0.37, 0.43, 0.49, 0.53, 0.59, 0.66, 0.73, 0.81, 0.89, 0.95, 1.0]
var rk:= [-1, -1]
var bal:= [1.0, 1.0]
var cmb:={"who": -1, "t": 0.0, "k": ""}
var hist:= [[], []]
var rg:= RandomNumberGenerator.new()
const NMS:= ["Болд", "Ганбат", "Дорж", "Тулга", "Энхболд", "Цогт", "Мөнхбат", "Очир", "Гантулга", "Төмөр", "Баяр", "Жаргал", "Сүхбат", "Наранбат", "Эрдэнэ", "Алтангэрэл", "Батболд", "Хүрэлбаатар", "Отгон", "Зориг", "Түвшин", "Лхагва", "Идэр", "Амар"]
const DEF:={"h": 0.45, "w": 0.62, "m": 0.8, "face": 0, "skin": 1, "hair": 1, "beard": 0, "bt": 0.5, "fx": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "z": 0, "s": 1, "g": 0}
var own:={"z": [0, 1, 2], "s": [0, 1, 2], "g": [0, 1]}; var wal:= [12000, 1000]
var rew:= [0, 0]; var mset:= 0; var shop:= false; var pick:= 0; var smsg:= ""; var smt:= 0.0
var ONM:= "Болд"
var look:= DEF.duplicate(true); var olook:= DEF.duplicate(true); var obn:= 0; var okey:= []
var mkt:= 0; var mky:= 0.5; var mkd:= 0.0; var mkdirty:= false; var mkz:= 0.0
func rndlook(g: RandomNumberGenerator) -> Dictionary: return{"h": g.randf_range(0.1, 1.0), "w": g.randf_range(0.1, 1.0), "m": g.randf_range(0.25, 1.0), "face": g.randi() % 8, "skin": [0, 1, 1, 2, 2, 3, 3, 4][g.randi() % 8], "hair": [0, 1, 1, 1, 2, 2, 3, 4][g.randi() % 8], "beard": [0, 0, 0, 1, 1, 2, 3, 4][g.randi() % 8], "bt": g.randf_range(0.1, 1.0), "fx": range(11).map(func(_i): return snappedf(g.randf_range(-0.75, 0.75), 0.01)), "z": 0, "s": 1, "g": 0}
func oout(g: RandomNumberGenerator) -> void:
	var r: int = rk[1]; var mx:= 0 if r < 2 else 1 if r < 5 else 2 if r < 10 else 3; var pk:= []; var pb:= []
	for i in Body.CL.size(): var d: Array = Body.CL[i]; if d[1] <= mx and d[1] >= mx - 1 or (d[1] == 4 and r >= d[6] and r < d[6] + 3): pk.append(i)
	for i in Body.BL.size(): var d: Array = Body.BL[i]; if d[1] <= mx and d[1] >= mx - 1 or (d[1] == 4 and r >= d[5]): pb.append(i)
	pk = pk.filter(func(i): return i != int(look.z)); olook.z = pk[g.randi() % pk.size()]; olook.s = pk[g.randi() % pk.size()]; olook.g = pb[g.randi() % pb.size()]
func dress() -> void:
	bodyset(look, pb); w[0].b.wear(look); w[0].resize(); w[0].b.outfit(look.z, look.s, look.g)
	var k:= [rk[1], obn, look.z, osh.get("id", ""), osh.get("w", 0)]
	if k != okey and not osh.is_empty(): okey = k; olook = osh.look.duplicate(true); bodyset(olook, osh.pb); ONM = osh.n
	elif k != okey: okey = k; var g:= RandomNumberGenerator.new(); g.seed = 7919 * (rk[1] + 1) + 104729 * obn + 5; olook = rndlook(g); bodyset(olook, rndpts(g, rk[1])); oout(g); ONM = NMS[g.randi() % NMS.size()]
	w[1].b.wear(olook); w[1].resize(); w[1].b.outfit(olook.z, olook.s, olook.g)
func cm(q: Dictionary, g: float) -> Array:
	var h:= lerpf(0.93, 1.08, clampf(float(q.h) + 0.14 * g, 0.0, 1.15)) * 1.8; var x:= clampf(float(q.w) + 0.16 * g, 0.0, 1.0); var m:= clampf(float(q.m) + 0.16 * g, 0.0, 1.0); return [roundi(h * 100.0), roundi(h * h * (21.0 + 15.0 * x + 6.0 * m + 3.0 * x * x))]
var KP:= 0.78; var KA:= 1.25; var KT:= 0.5; var KL:= 1.02; var LB:= 0.6
const PMAX:= 20
var pb:= [0, 0, 0]; var pb0:= [0, 0, 0]; var look0:={}; var edited:= false
func rname(r: int) -> String: return RK[r] if r >= 0 else "Цолгүй бөх"
func ptot(r: int) -> int: return 3 * (r + 1)
func pleft() -> int: return ptot(rk[0]) - pb[0] - pb[1] - pb[2]
func bodyset(L: Dictionary, p: Array) -> void: L.h = 1.15 * p[0] / PMAX; L.w = float(p[1]) / PMAX; L.m = float(p[2]) / PMAX
func rndpts(g: RandomNumberGenerator, r: int) -> Array:
	var p:= [0, 0, 0]; var q:= [g.randf_range(0.5, 1.3), g.randf_range(0.6, 1.4), g.randf_range(0.6, 1.4)]
	for n in ptot(r):
		var b:= 0; var m:= -9.0
		for i in 3: var x: float = q[i] * (n + 2) - p[i] * 3.0 if p[i] < PMAX else -99.0; if x > m: m = x; b = i
		p[b] += 1
	return p
func fitpts() -> void:
	while pleft() < 0:
		var b:= 0
		for i in 3: b = i if pb[i] > pb[b] else b
		pb[b] -= 1
const FKEY:= ["face", "skin", "hair", "beard", "bt", "fx"]; const FCOST:= 100
func fchg() -> bool: return FKEY.any(func(k): return look[k] != look0.get(k))
func fcost() -> int: return FCOST if edited and fchg() else 0
const ND:= [{"n": "Сумын наадам", "b": 32, "d": 5, "need": -1, "t": {4: 0, 5: 1}, "op": [-1, -1, -1, 0, 1], "z": 1000, "a": 10}, {"n": "Аймгийн наадам", "b": 64, "d": 6, "need": 0, "t": {3: 2, 4: 3, 5: 4, 6: 5}, "op": [0, 1, 1, 2, 3, 4], "z": 5000, "a": 50}, {"n": "Улсын наадам", "b": 512, "d": 9, "need": 2, "t": {5: 8, 6: 9, 7: 10, 8: 11, 9: 12}, "op": [2, 3, 4, 5, 7, 8, 9, 10, 11], "z": 20000, "a": 200}]
var nv:={"k": -1, "r": 0, "s": 1}; var scr:= ""; var scrt:= 0.0; var mode:= "find"; var newt:= -9; var nres:= ""; var fnm:= ""; var fidx:= 0; var top3:= ["Дорж", "Тулга", "Очир"]
func nopp(k: int, r: int) -> int:
	var d: Dictionary = ND[k]; var o: int = d.op[r]; var left: int = d.d - r
	if k == 1 and rk[0] >= 5 and left <= 2: o = maxi(o, mini(rk[0], 7) - (left - 1))
	if k == 2 and rk[0] >= 12 and left <= 3: o = maxi(o, rk[0] - (left - 1))
	return clampi(o, -1, 15)
func nad_go(k: int) -> void:
	if nv.k < 0: nv ={"k": k, "r": 0, "s": randi() % 9999}
	save_look()
func nad_prep() -> void: rk[1] = nopp(nv.k, nv.r); obn = 1000 + int(nv.s) * 16 + int(nv.r); net_pull(); var g:= RandomNumberGenerator.new(); g.seed = obn; shset(shpick(rk[1], 0, g)); dress()
func nad_result(win: bool) -> void:
	var d: Dictionary = ND[nv.k]; newt = -9; nres = ""; var g:= RandomNumberGenerator.new(); g.seed = int(nv.s) + 77; var o0:= g.randi() % NMS.size(); var used:= [ONM]
	var nm:= func() -> String:
		while NMS[o0 % NMS.size()] in used: used.append(""); o0 += 1
		used.append(NMS[o0 % NMS.size()]); return used[-1]
	if win:
		nv.r = int(nv.r) + 1; var t0: int = d.t.get(int(nv.r), -9); var champ: bool = nv.r >= d.d
		if champ and t0 <= rk[0] and ((nv.k == 1 and rk[0] in [5, 6]) or (nv.k == 2 and rk[0] in [12, 13, 14])): t0 = rk[0] + 1
		if t0 > rk[0]: rk[0] = t0; newt = t0; w[0].b.hat.rank(t0)
		if champ: nres = d.n + ": ТҮРҮҮЛЛЭЭ!"; wal[0] += d.z; wal[1] += d.a; rew = [rew[0] + d.z, rew[1] + d.a]; top3 = ["Та", ONM, nm.call()]; nv.k = -1; plates()
		else: nres = "%d-р даваа давлаа" % nv.r
	else:
		nres = "Хасагдлаа. %d даваа давсан" % nv.r
		if nv.r == d.d - 1: top3 = [ONM, "Та", nm.call()]
		elif nv.r == d.d - 2: top3 = [ONM, nm.call(), "Та"]
		else: top3 = [nm.call(), nm.call(), nm.call()]
		nv.k = -1; plates()
	save_look()
const N0:= 19; const N1:= 23; const NTEST:= true
func ubnow() -> float: return Time.get_unix_time_from_system() + 28800.0
func nclock() -> Array:
	var x:= int(ubnow()) % 86400; var a:= N0 * 3600; var b:= N1 * 3600; return [true, b - x, NTEST] if x >= a and x < b else [false, (a - x + 86400) % 86400, NTEST]
const SKK:= ["hook", "hip", "sweep", "twist", "shoot"]
var sty:={"hook": 0.0, "hip": 0.0, "sweep": 0.0, "twist": 0.0, "shoot": 0.0, "q": 0.5}
var net: Array = []; var neton:= false; var osh:={}; var seen: Array = []
func numv(x: Variant, a: float, b: float, d0: float) -> float: return clampf(float(x), a, b) if (x is float or x is int) and is_finite(float(x)) else d0
func arrv(x: Variant, n: int) -> Array: return x if x is Array and x.size() >= n else []
func shsnap() -> Dictionary:
	var L:= look if look0.is_empty() else merged(); var p:= pb if look0.is_empty() else pb0
	return{"v": 1, "r": rk[0], "w": wins, "pb": p.duplicate(), "a": [L.face, L.skin, L.hair, L.beard, snappedf(L.bt, 0.01)] + L.fx.map(func(x): return snappedf(x, 0.01)), "c": [L.z, L.s, L.g], "f": roundi(formv()), "s": SKK.map(func(k): return roundi(sty[k])), "q": snappedf(sty.q, 0.01)}
func shread(x: Variant) -> Dictionary:
	if not (x is Dictionary): return{}
	var a:= arrv(x.get("a"), 16); var c_:= arrv(x.get("c"), 3); var p:= arrv(x.get("pb"), 3); var s:= arrv(x.get("s"), 5); var nm:= str(x.get("n", "")).strip_edges().replace("\n", " ").left(14)
	if a.is_empty() or c_.is_empty() or p.is_empty() or s.is_empty() or nm == "": return{}
	var r:= int(numv(x.get("r"), -1, 15, -1)); var q:={"id": str(x.get("id", nm)).left(64), "n": nm, "r": r, "w": int(numv(x.get("w"), 0, 99999, 0)), "f": numv(x.get("f"), 0, 100, 65), "q": numv(x.get("q"), 0, 1, 0.5)}
	var pp:= p.slice(0, 3).map(func(v): return int(numv(v, 0, PMAX, 0)))
	while pp[0] + pp[1] + pp[2] > ptot(r):
		var b:= 0
		for i in 3: b = i if pp[i] > pp[b] else b
		pp[b] -= 1
	q.pb = pp; var L:= DEF.duplicate(true); L.face = int(numv(a[0], 0, 7, 0)); L.skin = int(numv(a[1], 0, 5, 1)); L.hair = int(numv(a[2], 0, 4, 1)); L.beard = int(numv(a[3], 0, 4, 0)); L.bt = numv(a[4], 0, 1, 0.5); L.fx = a.slice(5, 16).map(func(v): return numv(v, -1, 1, 0))
	L.z = int(numv(c_[0], 0, Body.CL.size() - 1, 0)); L.s = int(numv(c_[1], 0, Body.CL.size() - 1, 1)); L.g = int(numv(c_[2], 0, Body.BL.size() - 1, 0)); q.look = L
	var t_:= 0.0; var ss:= s.slice(0, 5).map(func(v): return numv(v, 0, 999, 0)); for v in ss: t_ += v
	q.s ={}; for i in 5: q.s[SKK[i]] = ss[i] / t_ if t_ > 0.0 else 0.2
	return q
func net_pull() -> void:
	return  # other players: after login
	var j = JavaScriptBridge.eval("(function(){try{var b=window.BUKHNET;return b&&b.L?JSON.stringify(b.L):''}catch(e){return ''}})()", true)
	if j is String and j != "": net_set(JSON.parse_string(j))
func net_set(x: Variant) -> void:
	if not (x is Array): return
	neton = true; net = []
	for q in x.slice(0, 80): var z:= shread(q); if not z.is_empty(): net.append(z)
func net_push() -> void:
	return  # other players: after login
	JavaScriptBridge.eval("(function(o){try{var b=window.BUKHNET;if(b&&b.save)b.save(o)}catch(e){}})(" + JSON.stringify(shsnap()) + ")", true)
func shpick(r: int, sp: int, g: RandomNumberGenerator) -> Dictionary:
	var c_:= net.filter(func(q): return absi(q.r - r) <= sp and not (q.id in seen))
	if c_.is_empty(): return{}
	return c_[g.randi() % c_.size()]
func shset(q: Dictionary) -> void:
	osh = q
	if not q.is_empty(): rk[1] = q.r; seen.append(q.id); if seen.size() > 6: seen.pop_front()
func shlearn(k: String) -> void:
	if demo or simming or prac >= 0: return
	sty[k] += 1.0; var t_:= 0.0
	for z in SKK: t_ += sty[z]
	if t_ > 60.0: for z in SKK: sty[z] *= 0.5
func shq(ok: bool) -> void: if not demo and not simming and prac < 0: sty.q = lerpf(sty.q, 1.0 if ok else 0.0, 0.06)
func shsum() -> float: return sty.hook + sty.hip + sty.sweep + sty.twist + sty.shoot
var wins:= 0
func ranking() -> Array:
	var g:= RandomNumberGenerator.new(); g.seed = 2026; var L:= []; var rr:= [15, 14, 13, 13, 12, 12, 11, 11, 10, 9, 9, 8, 7, 6, 5, 4, 3, 3, 2, 1, 1, 0, 0, -1]
	for q in net: L.append({"n": q.n, "r": q.r, "w": q.w, "me": false, "c": false})
	if net.size() < 10: for i in rr.size(): L.append({"n": NMS[(i * 7 + 3) % NMS.size()], "r": rr[i], "w": (rr[i] + 1) * 14 + g.randi() % 12, "me": false, "c": true})
	L.append({"n": "Та", "r": rk[0], "w": wins, "me": true, "c": false}); L.sort_custom(func(x, y): return x.r * 10000 + x.w > y.r * 10000 + y.w); return L
const GK:= ["run", "jump", "str", "sto"]; const GN:= ["Гүйх", "Үсрэх", "Сунгалт", "Чулуу өргөх"]; const GE:= ["Амьсгаа", "Мэхний хурд", "Тэсэх", "Хүч"]; const GT:= 15.0
const GH:= ["Зүүн, баруун ээлжилж дар", "Од ногоон дээр байхад дар", "Одыг ногоон дотор барь", "Хурдан, олон дар"]
var fm:={"run": 65.0, "jump": 65.0, "str": 65.0, "sto": 65.0}; var fd:={}; var fday:= 0
var gk:= "run"; var gph:= 0; var gt0:= 0.0; var gv:= 0.0; var gm:= 0.0; var gz:= 0.5; var gph_:= 0.0; var gnext:= 0; var gsc: Array = []; var grep:= 0; var gsum:= 0.0; var gres:= 0.0; var ggain:= 0.0; var ghold:= false; var gjt:= 9.0; var gjh:= 0.0; var gdist:= 0.0
func today() -> int: return int(ubnow() / 86400.0)
func gdone(k: String) -> bool: return int(fd.get(k, -1)) == today()
func gtodo() -> int:
	var n:= 0
	for k in GK: n += 0 if gdone(k) else 1
	return n
func formv() -> float: return (fm.run + fm.jump + fm.str + fm.sto) * 0.25
func decay() -> void:
	var d:= today()
	if fday > 0 and d > fday:
		for k in GK: fm[k] = maxf(minf(30.0, fm[k]), fm[k] - 10.0 * (d - fday))
	if d != fday: fday = d; save_look()
func fe(k: String) -> float: return 1.0 if simming or prac >= 0 else lerpf(0.9, 1.1, clampf((fm[k] - 30.0) / 70.0, 0.0, 1.0))
func gym_go(i: int) -> void:
	gk = GK[i]; st = "gym"; scr = ""; gph = 0; gt0 = 0.0; gv = 0.0; gm = 0.0; gz = 0.5; gph_ = 0.0; gnext = 0; gsc = []; grep = 0; gsum = 0.0; gjt = 9.0; gjh = 0.0; gdist = 0.0; ghold = false; hats(false); w[1].b.visible = false; w[0].place(Vector3.ZERO, Vector3(0, 0, 1)); mkstone().visible = gk == "sto"
func gym_end() -> void: mkstone().visible = false; w[1].b.visible = true; w[0].held = false; reset(); st = "menu"; scr = "train"; hats(true)
func gym_act(k: String) -> void:
	if k == "back" or k == "gdone": gym_end(); return
	if gph != 1: return
	if gk == "run":
		var i:= 0 if k == "gL" else 1
		if i == gnext: gv = minf(1.0, gv + 0.135); gnext = 1 - gnext; sfx("step")
		else: gv = maxf(0.0, gv - 0.1)
	elif gk == "jump":
		if gjt > 0.85 and gsc.size() < 6:
			var e:= absf(gm - 0.5); var q:= 1.0 if e < 0.08 else 0.6 if e < 0.2 else 0.2; gsc.append(q); gjh = 0.12 + 0.34 * q; gjt = 0.0; say("ТӨГС!" if q == 1.0 else "Болж байна" if q > 0.5 else "Алдлаа", Color(0.6, 1, 0.6) if q > 0.5 else Color(1, 0.6, 0.45), 0.7)
	elif gk == "str": ghold = true
	elif gk == "sto": gv = minf(1.0, gv + 0.052)
func gym_step(dt: float) -> void:
	var P: Bokh = w[0]; gt0 += dt; P.held = true; P.rag = false; var F:= Vector3(0.42, 0, 0.91).normalized(); var p0:= Vector3.ZERO; var D: Dictionary
	if gph == 0 and gt0 >= 3.0: gph = 1; gt0 = 0.0
	var go:= gph == 1
	match gk:
		"run":
			if go: gv = maxf(0.0, gv - 0.52 * dt); gsum += gv * dt
			var v:= gv if go else 0.0; gph_ += dt * lerpf(0.0, 11.5, sqrt(v)); gdist += v * dt * 3.6; var a:= gdist / 2.3 + PI * 0.5; p0 = Vector3(cos(a) * 2.3, 0, sin(a) * 1.5 - 0.6); F = Vector3(-sin(a) * 2.3, 0, cos(a) * 1.5).normalized(); D = Gym.run(gph_, v)
			if v < 0.03 and not go: D = Gym.run(PI * 0.5, 0.0)
		"jump":
			gjt += dt; gph_ += dt * (2.1 + 0.25 * gsc.size()) if go else 0.0; gm = 0.5 - 0.5 * cos(gph_)
			var c_:= 0.0; var h:= 0.0
			if gjt < 0.16: c_ = 1.0
			elif gjt < 0.62: var z:= (gjt - 0.16) / 0.46; h = gjh * 4.0 * z * (1.0 - z); c_ = maxf(0.0, 1.0 - z * 6.0)
			elif gjt < 0.85: c_ = 0.7 * (1.0 - (gjt - 0.62) / 0.23)
			else: c_ = 0.25
			if gjt >= 0.62 and gjt - dt < 0.62: sfx("step"); puff(Vector3.ZERO, 8, 0.8); shake = 0.03
			D = Gym.jump(c_, h)
			if go and gsc.size() == 6 and gjt > 1.0: gt0 = GT
		"str":
			if go: gm = clampf(gm + (0.62 if ghold else -0.55) * dt, 0.0, 1.0); gz = 0.55 + 0.26 * sin(gt0 * 0.85 - 0.4); gsum += dt if absf(gm - gz) < 0.13 else 0.0
			D = Gym.stretch(clampf(gm * 1.1, 0.0, 1.0)); F = Vector3(0, 0, 1)
		_:
			if go:
				gv = maxf(0.0, gv - 0.15 * dt)
				if gv >= 1.0: grep += 1; gv = 0.0; sfx("cheer"); gjt = 0.0
			gjt += dt; gm = lerpf(gm, 1.0 if gjt < 0.7 and grep > 0 else gv, 1.0 - exp(-dt * (9.0 if gjt > 0.7 else 14.0))); D = Gym.stone(gm); var y:= Gym.stone_y(gm); var W0: Vector3 = D.W[0]; mkstone().position = (F * (W0.x + 0.02) + Vector3.UP * (y + 0.1 * smoothstep(0.6, 1.0, gm))) * P.sc
			P.b.flex = lerpf(P.b.flex, clampf(gm * 1.2, 0.0, 1.0), 0.1)
	if go and gt0 >= GT:
		gph = 2; gt0 = 0.0; var sm:= 0.0; for q in gsc: sm += q
		gres = clampf({"run": gsum / (GT * 0.72), "jump": sm / 6.0, "str": gsum / (GT * 0.72), "sto": (grep + gv) / 3.0}[gk], 0.0, 1.0)
		if gdone(gk): ggain = -1.0
		else: var b0: float = fm[gk]; fm[gk] = minf(100.0, b0 + 70.0 * gres); ggain = fm[gk] - b0; fd[gk] = today(); fday = today(); save_look()
		sfx("cheer")
	Gym.put(P, p0, F, D); P.root = p0; P.f = F; P.hinit = false
func find_go() -> void:
	scr = "find"; scrt = 0.0; mode = "find"; newt = -9; nres = ""; fidx = randi(); rk[1] = clampi(rk[0] + [-1, 0, 0, 1, 1, 2].pick_random(), -1, 15); obn = randi() % 900; fnm = ""; net_pull(); osh ={}; var g:= RandomNumberGenerator.new(); g.randomize(); var q:= shpick(rk[0], 1, g)
	if q.is_empty(): q = shpick(rk[0], 3, g)
	if q.is_empty() and net.is_empty() and shsum() >= 3.0 and not ("me" in seen.slice(-1)): var z:= shsnap(); z.n = "Таны сүүдэр"; z.id = "me"; q = shread(z)
	if q.is_empty(): seen.append(""); seen = seen.slice(-6)
	shset(q)
func scr_act(k: String) -> void:
	if k == "back": gback = Time.get_ticks_msec() * 0.001; scr = ""; save_look(); return
	if scr == "train":
		if k.begins_with("g"): gym_go(int(k.substr(1)))
		return
	if scr == "nad":
		if k == "fight" and nv.k >= 0: mode = "nad"; nad_prep(); scr = ""; score = [0, 0]; prac = -1; intro()
		elif k.begins_with("n") and nv.k < 0:
			var i:= int(k.substr(1))
			if rk[0] >= ND[i].need: nad_go(i); sfx("cheer")
			else: smsgf(["", "Эхлээд сумын цол ав", "Эхлээд аймгийн цол ав"][i])
func scr_step(dt: float) -> void:
	smt -= dt
	if scr != "find": return
	var a:= scrt; scrt += dt
	if a < 2.3 and int(a * 11.0) != int(scrt * 11.0): sfx("step")
	if a < 2.3 and scrt >= 2.3: dress(); hats(true); sfx("cheer")
	if scrt > 3.7: scr = ""; score = [0, 0]; prac = -1; intro()
func save_look() -> void:
	if outp != "" or DisplayServer.get_name() == "headless": return
	var f:= ConfigFile.new(); var L:= look if st != "make" or look0.is_empty() else merged()
	for q in [["look", L], ["rk", rk], ["own", own], ["wal", wal], ["pb", pb if st != "make" else pb0], ["edited", edited], ["nv", nv], ["top", top3], ["wins", wins], ["fm", fm], ["fd", fd], ["fday", fday], ["sty", sty]]: f.set_value("b", q[0], q[1])
	NDG.save.bu = f.encode_to_text()
func merged() -> Dictionary:
	var L:= look0.duplicate(true)
	for k in SK: L[k] = look[k]
	return L
func load_look() -> void:
	var f:= ConfigFile.new()
	if not NDG.save.has("bu") or f.parse(NDG.save.bu) != OK: return
	var sec:= "b" if f.has_section("b") else "a"; var q = f.get_value(sec, "look", {}); if q is Dictionary: for k in DEF: if q.has(k): look[k] = q[k]
	var ow = f.get_value(sec, "own", {}); if ow is Dictionary: for k in own: if ow.get(k) is Array: own[k] = ow[k]
	var wa = f.get_value(sec, "wal", []); if wa is Array and wa.size() == 2: wal = wa
	if not (look.fx is Array) or look.fx.size() != 11: look.fx = DEF.fx.duplicate()
	if sec == "a": return
	var z = f.get_value("b", "rk", [-1, -1]); if z is Array and z.size() == 2: rk = [clampi(int(z[0]), -1, 15), clampi(int(z[1]), -1, 15)]
	var p = f.get_value("b", "pb", [0, 0, 0]); if p is Array and p.size() == 3: pb = p.map(func(x): return clampi(int(x), 0, PMAX))
	edited = bool(f.get_value("b", "edited", false)); var n = f.get_value("b", "nv", {}); if n is Dictionary and n.has("k") and n.has("r") and n.has("s"): nv = n
	var tp = f.get_value("b", "top", []); if tp is Array and tp.size() == 3: top3 = tp
	fitpts(); wins = int(f.get_value("b", "wins", 0)); fday = int(f.get_value("b", "fday", 0)); var a = f.get_value("b", "fm", {}); if a is Dictionary: for k in GK: fm[k] = clampf(float(a.get(k, 65.0)), 0.0, 100.0)
	var sy = f.get_value("b", "sty", {}); if sy is Dictionary: for k in sty: sty[k] = numv(sy.get(k), 0, 99 if k != "q" else 1, sty[k])
	var a2 = f.get_value("b", "fd", {}); if a2 is Dictionary: fd = a2
const MKT:= ["Бие", "Царай", "Хөмсөг", "Нүд", "Хамар", "Ам", "Арьс", "Үс", "Сахал"]
const SLD:={2: [["Өтгөн", "bt", -1], ["Байрлал", "", 0], ["Налуу", "", 1]], 3: [["Хэмжээ", "", 2], ["Нээлттэй", "", 3], ["Налуу", "", 4]], 4: [["Өргөн", "", 5], ["Урт", "", 6], ["Өндөр", "", 7]], 5: [["Өргөн", "", 8], ["Зузаан", "", 9], ["Булан", "", 10]]}
const SK:= ["z", "s", "g"]
func mk_opts() -> Array:
	if shop: return (Body.BL if mkt == 2 else Body.CL).map(func(d): return d[0])
	return{1: ["1", "2", "3", "4", "5", "6", "7", "8"], 6: ["", "", "", "", "", ""], 7: ["Хусуулсан", "Богино", "Хажуу хуссан", "Гэзэгтэй", "Өтгөн"], 8: ["Сахалгүй", "Өргөстэй", "Сахалтай", "Эрүү сахал", "Бүтэн сахал"]}.get(mkt, [])
const MKK:= ["", "face", "", "", "", "", "skin", "hair", "beard"]
func sld() -> Array: return [] if shop else SLD.get(mkt, [])
func sget(i: int) -> float: var d: Array = SLD[mkt][i]; return float(look[d[1]]) if d[2] < 0 else float(look.fx[d[2]]) * 0.5 + 0.5
func mk_set(i: int, v: float) -> void:
	var d: Array = SLD[mkt][i]; v = clampf(v, 0.0, 1.0)
	if d[2] < 0: look[d[1]] = v
	else: look.fx[d[2]] = 0.0 if absf(v - 0.5) < 0.04 else v * 2.0 - 1.0
	mkdirty = true
func item(i: int) -> Array: return (Body.BL if mkt == 2 else Body.CL)[i]
func cost(i: int) -> Array: return [Body.PZ, Body.PS, Body.PB][mkt][item(i)[1]]
func need_rk(i: int) -> int: var d:= item(i); return int(d[-1]) if d[1] == 4 else -1
func has(i: int) -> bool: return rk[0] >= need_rk(i) if item(i)[1] == 4 else i in own[SK[mkt]]
func preview() -> void:
	var o:= [look.z, look.s, look.g]
	if shop: o[mkt] = pick
	w[0].b.outfit(o[0], o[1], o[2])
func smsgf(x: String) -> void: smsg = x; smt = 1.8
func mk_close() -> void: gback = Time.get_ticks_msec() * 0.001; pb0 = pb.duplicate(); look0 ={}; st = "menu"; shop = false; save_look(); net_push(); dress(); w[1].b.visible = true; reset(); st = "menu"; hats(true)
func mk_act(k: String) -> void:
	if k == "done":
		if fcost() > 0:
			if wal[1] < FCOST: smsgf("Алт хүрэхгүй байна"); return
			wal[1] -= FCOST
		if fchg(): edited = true
		mk_close()
	elif k == "undo": look = merged(); pb = pb0.duplicate(); mkdirty = false; mk_close()
	elif k.length() == 2 and k[0] in ["+", "-"]:
		var i:= int(k[1])
		if k[0] == "+" and pleft() > 0 and pb[i] < PMAX: pb[i] += 1; mkdirty = true; sfx("step")
		elif k[0] == "-" and pb[i] > pb0[i]: pb[i] -= 1; mkdirty = true; sfx("step")
	elif k == "rnd": var g:= RandomNumberGenerator.new(); g.randomize(); var o:= [look.z, look.s, look.g]; look = rndlook(g); look.z = o[0]; look.s = o[1]; look.g = o[2]; mkdirty = true
	elif k == "zero":
		for q in sld():
			if q[2] >= 0: look.fx[q[2]] = 0.0
		mkdirty = true
	elif k == "buy":
		if has(pick): look[SK[mkt]] = pick; save_look(); sfx("grab"); smsgf("Өмслөө")
		elif need_rk(pick) >= 0: smsgf(rname(need_rk(pick)) + " цол авбал нээгдэнэ")
		else:
			var c0:= cost(pick)
			if wal[0] < c0[0] or wal[1] < c0[1]: smsgf("Зоос хүрэхгүй байна" if wal[0] < c0[0] else "Алт хүрэхгүй байна")
			else: wal[0] -= c0[0]; wal[1] -= c0[1]; own[SK[mkt]].append(pick); look[SK[mkt]] = pick; save_look(); sfx("cheer"); smsgf("Авлаа, өмслөө!")
	elif k.begins_with("c"):
		var i:= int(k.substr(1)); shop = i < 3; mkt = i if shop else 1; pick = int(look[SK[i]]) if shop else 0; preview()
	elif k.begins_with("t"):
		mkt = int(k.substr(1))
		if shop: pick = int(look[SK[mkt]]); preview()
	elif k.begins_with("o"):
		if shop: pick = int(k.substr(1)); preview()
		else: look[MKK[mkt]] = int(k.substr(1)); mkdirty = true
func idle_step(dt: float) -> void:
	w[1].b.visible = false; var P: Bokh = w[0]; P.held = false; P.root = Vector3.ZERO; P.f = Vector3(0.2, 0, 0.98).normalized(); P.lean_t = 0.05 + 0.01 * sin(gt * 1.7); P.crouch_t = 0.035; P.tight_t = 0.0; P.wid = 0.66; P.sway = Vector2(0, 0.014 * sin(gt * 0.8)); P.push = 0.0; P.b.flex = 0.25
	P.plant(); P.trunk(dt); P.hips(); P.look_at = P.j[Body.HD] + Vector3(0.35 * sin(gt * 0.45), 0.04, 1); P.limbs(dt)
func mk_step(dt: float) -> void:
	mkd -= dt; smt -= dt
	if mkdirty and mkd <= 0.0: mkdirty = false; mkd = 0.14; bodyset(look, pb); w[0].b.wear(look); w[0].resize()
	var P: Bokh = w[0]; P.root = Vector3.ZERO; P.f = Vector3(sin(mky), 0, cos(mky)); P.lean_t = 0.06; P.crouch_t = 0.04; P.tight_t = 0.0; P.wid = 0.62; P.sway = Vector2.ZERO; P.push = 0.0
	P.plant(); P.trunk(dt); var sm:= (P.j[8] + P.j[9]) * 0.5; var l:= P.left()
	P.hips(); P.look_at = P.j[Body.HD] + P.f; P.limbs(dt)
var zs: Bokh = null; var htk:= 1.0
var lv: float:
	get: return clampf(LB + 0.16 * LV[maxi(rk[1], 0)] + 0.055 * (rk[1] - rk[0]) + (0.0 if osh.is_empty() else (osh.q - 0.5) * 0.3 + (osh.f - 65.0) * 0.0015), 0.0, 1.4)
func rep(who: int, k: String) -> int: return (hist[who] as Array).slice(-3).count(k)
const NM:={"hook": "Дэгээ", "hip": "Тонгорох", "sweep": "Хавирах", "twist": "Суйлах", "shoot": "Хөлд орох"}
const TD:={"hook": 0.52, "hip": 0.52, "sweep": 0.44, "twist": 0.58, "shoot": 0.56}
var jv:= Vector2.ZERO
var tries:= 0
var pref:={"hook": 0.1, "hip": 0.1, "sweep": 0.0, "twist": 0.05}
var uim:= ""
var qt:={}
var qfb:= ""; var qfbt:= 0.0
var hotT:={"hook": 0.0, "hip": 0.0, "sweep": 0.0, "twist": 0.0}
var prac:= -1; var pracok:= false; var pt:= 0.0; var gript:= 0.0
const PR:= ["hook", "hip", "sweep", "twist", "shoot", "def"]
const PRT:={"hook": "Жойстикоо урагш түлх. Арагшаа хазайхад «Мэх»", "hip": "Тэр түлхэж байна. Жойстикоо хойш татаад «Мэх»", "sweep": "Жойстик дээш. Тэр гишгэх агшинд «Мэх»", "twist": "Жойстик доош, дараа нь «Мэх»", "shoot": "Барихгүй. Ойртоод «Хөлд орох»", "def": "Тэр мэх хийнэ. Тэмдгийг хурдан дар"}
var shots: Array = []; var outp:= ""; var bad:= 0; var maxst:={}
var fpst:= 0.0; var fpsn:= 0; var q3:= 1.0
var dust: Array = []; var dustmi: MultiMeshInstance3D
func _ready() -> void:
	randomize()
	for a in NDG.args():
		if a == "--demo": demo = true
		if a.begins_with("--seed="): seed(int(a.substr(7)))
		if a.begins_with("--shots="): shots = Array(a.substr(8).split_floats(","))
		if a.begins_with("--out="): outp = a.substr(6)
		if a.begins_with("--force="): forced = a.substr(8)
		if a.begins_with("--show"): showc = a.substr(7)
		if a == "--nolim": Bokh.limits = false
		if a == "--nocol": col = false
		if a.begins_with("--ab="): Bokh.ab = a.substr(5)
		if a.begins_with("--ui="): uim = a.substr(5)
		if a == "--sim": simming = true; sim()
		if a.begins_with("--n="): simn = int(a.substr(4))
		if a.begins_with("--K="): var q:= a.substr(4).split_floats(","); KP = q[0]; KA = q[1]; KT = q[2]; KL = q[3]; LB = q[4]
		if a == "--nadv": nv ={"k": 2, "r": 5, "s": 5}
		if a == "--nxt": nxt = true
		if a == "--auto": auto = true; nxt = true
		if a == "--live": live = true
		if a == "--lite": lite = true
		if a.begins_with("--safe="): var q:= a.substr(7).split_floats(","); if q.size() == 2: safe = Vector2(clampf(q[0], 0, 300), clampf(q[1], 0, 300))
		if a == "--net": nett = "1"
		if a == "--me": sty.hook = 6.0; sty.shoot = 3.0
		if a == "--nadt": nadt = true; mode = "nad"; nv ={"k": 0, "r": 3, "s": 5}
		if a == "--career": careert = true
		if a == "--statue": mkstat = true
		if a.begins_with("--scr="): scrarg = a.substr(6)
		if a.begins_with("--rk="): rk = [int(a.substr(5).get_slice(",", 0)), int(a.substr(5).get_slice(",", 1))]
		if a.begins_with("--modes="): modes = a.substr(8)
		if a.begins_with("--on="): onr = a.substr(5)
		if a.begins_with("--look="): lkarg = a.substr(7)
		if a.begins_with("--L="): var q:= a.substr(4).split_floats(","); look ={"h": q[0], "w": q[1], "m": q[2], "face": int(q[3]), "skin": int(q[4]), "hair": int(q[5]), "beard": int(q[6]), "bt": q[7] if q.size() > 7 else 0.5, "fx": range(11).map(func(i): return q[8 + i] if q.size() > 18 else 0.0), "z": 0, "s": 1, "g": 0}
		if a.begins_with("--mky="): mky = float(a.substr(6))
		if a.begins_with("--shop="): var q:= a.substr(7).split(","); mkarg = int(q[0]); shop = true; pick = int(q[1])
		if a.begins_with("--tap="): taps(a.substr(6))
		if a.begins_with("--make="): mkarg = int(a.substr(7))
		if a.begins_with("--gym="): gymarg = a.substr(6)
		if a == "--z": zon = true
		if a == "--intro": intro_ = true
		if a == "--fps": ui_fps = true
		if a == "--now": quick = true
	scene()
	var A:={"skin": Color(1.0, 0.97, 0.95), "a": Color(0.76, 0.07, 0.06), "b": Color(0.07, 0.24, 0.68), "t": Color(0.93, 0.8, 0.48)}
	var B:={"skin": Color(0.86, 0.8, 0.77), "a": Color(0.06, 0.24, 0.68), "b": Color(0.74, 0.07, 0.06), "t": Color(0.93, 0.84, 0.62)}
	for q in [A, B]:
		var b:= Body.new(); add_child(b); b.setup(q); w.append(Bokh.new(b)); var hh:= Hat.new(); b.add_child(hh); hh.setup(q.a, true); hh.visible = false; hh.rank(8); b.hat = hh
	var zb:= Body.new(); add_child(zb); zb.setup({"skin": Color(0.92, 0.84, 0.78), "a": Color(0.1, 0.2, 0.5), "b": Color(0.1, 0.2, 0.5), "t": Color(0.9, 0.75, 0.4), "deel": Color(0.6, 0.3, 0.15)}); zs = Bokh.new(zb); var zh:= Hat.new(); zb.add_child(zh); zh.setup(Color(0.36, 0.1, 0.06)); zh.tail.set_shader_parameter("bk", 0.1); zh.rank(-1); zb.hat = zh; zb.visible = false
	ui = load("res://nd/bu/ui.gd").new(); ui.m = self; ui.set_process(false)
	var cl:= CanvasLayer.new(); add_child(cl); cl.add_child(ui)
	if outp == "" and DisplayServer.get_name() != "headless": load_look()
	if lkarg != "": var g:= RandomNumberGenerator.new(); g.seed = int(lkarg); look = rndlook(g); obn = int(lkarg)
	if simming or (outp != "" and mkarg < 0 and scrarg == ""): var gp:= RandomNumberGenerator.new(); gp.seed = 3; pb = rndpts(gp, rk[0])
	var tw:= Time.get_ticks_usec(); dress(); statues(); if uim == "z" or outp != "": print("wear ms %.0f" % ((Time.get_ticks_usec() - tw) / 1000.0))
	sounds(); reset(); st = "menu"
	if lite: q3 = 0.8; NDG.sharp(q3); RenderingServer.directional_shadow_atlas_set_size(1024, true)
	net_pull()
	if nett != "":
		var g:= RandomNumberGenerator.new(); g.seed = 8; var o0:= look; var X:= []; var p0:= pb; var r0: int = rk[0]
		for i in 12: look = rndlook(g); look.z = g.randi() % Body.CL.size(); look.s = g.randi() % Body.CL.size(); look.g = g.randi() % Body.BL.size(); rk[0] = clampi(r0 - 2 + i % 5, -1, 15); pb = rndpts(g, rk[0]); wins = 40 - i; sty.shoot = float(i); sty.hook = 9.0; var z:= shsnap(); z.n = "Тоглогч %d" % (i + 1); z.id = "t%d" % i; X.append(z)
		look = o0; pb = p0; rk[0] = r0; wins = 3
		X.append({"n": "муу", "a": [1]}); X.append("хог"); X.append(null); var b:= (X[0] as Dictionary).duplicate(true); b.id = "bad"; b.n = "<b>Хэт урт нэртэй хүн</b>"; b.r = 999; b.pb = [99, -5, "x"]; b.a = [99, -4, null, 1e+30, "q", 5, 5, 5, 5, 5, 5, 5, 5, 5, 5, 5]; b.c = [500, -1, 77]; b.q = "aa"; X.append(b)
		net_set(JSON.parse_string(JSON.stringify(X))); print("NET ", net.size(), " ", net[-1]); dress()
		if scr == "find": find_go(); print("FIND ", osh.get("n", "-"), " r ", rk); scrt = 0.0
	if showc != "": turn()
	if demo: start()
	if uim != "": start(); if uim.is_valid_int(): prac = int(uim)
	if quick: ai0.m = -1.0; ai0.g = 0.1
	if mkstat: dump_statue()
	if careert: career()
	if scrarg != "": scr = scrarg; if scr == "find": find_go(); scrt = 0.0; if nett == "" and sty.hook > 5.0: print("ME ", ONM, " ", osh.get("s"), " same body ", olook.h == look.h and olook.w == look.w, " lv %.2f" % lv); find_go(); print("  next ", ONM)
	if gymarg != "": gym_go(int(gymarg[0])); gph = int(gymarg[1]); gt0 = 0.0; gv = 0.85; gm = 0.7; gsc = [1.0, 0.6] if gymarg[0] == "1" else []; gjt = 0.2 if gymarg[0] == "1" else 9.0; gjh = 0.4; gres = 0.7; ggain = 25.0; grep = 1; ghold = gymarg.length() > 2
	if intro_: act("go")
	if mkarg >= 0: var pk_:= pick; act("shop" if shop else "make"); mkt = mkarg; pick = pk_; mset = 0 if mkarg == 0 and not shop else 1; preview()
var intro_:= false
var gback:= -9.0; var gymarg:= ""; var mkstat:= false; var scrarg:= ""; var lkarg:= ""; var mkarg:= -1; var forced:= ""; var onr:= ""
var ui_fps:= false
var quick:= false
func scene() -> void:
	add_child(cam); cam.fov = 30.0; cam.near = 0.1; cam.far = 60.0
	var sun:= DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-48, 38, 0); sun.light_color = Color(1.0, 0.95, 0.85); sun.light_energy = 1.15
	sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 14.0; sun.shadow_blur = 1.2; add_child(sun)
	var fill:= DirectionalLight3D.new(); fill.rotation_degrees = Vector3(-15, -60, 0); fill.light_color = Color(0.65, 0.78, 1.0); fill.light_energy = 0.22; add_child(fill)
	var we:= WorldEnvironment.new(); var e:= Environment.new(); we.environment = e; add_child(we)
	e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.25, 0.52, 0.86)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.7, 0.78, 0.92); e.ambient_light_energy = 0.55
	var im:= ImmediateMesh.new(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var R:= 13.0; var H:= 11.0; var n:= 12
	for i in n + 1:
		var a:= lerpf(PI * 1.12, PI * -0.12, float(i) / n); var u:= (a - PI * 0.5) * R / 13.0
		for y in [0.0, 1.0]:
			im.surface_set_uv(Vector2(-u, 1.0 - y)); im.surface_add_vertex(Vector3(cos(a) * R, y * H, -sin(a) * R))
	im.surface_end()
	bm = ShaderMaterial.new(); bm.shader = Shader.new()
	bm.shader.code = "shader_type spatial; render_mode unshaded, cull_disabled; uniform sampler2D t: source_color, filter_linear_mipmap; uniform sampler2D n: source_color, filter_linear_mipmap; uniform float nat=0.; void fragment(){ float u=abs(mod(UV.x,2.)-1.); if(nat>.5){ float q=1.-abs(mod(UV.x*.628+.5,2.)-1.); ALBEDO=textureLod(n,vec2(q*.99+.005,max(1.-(1.-UV.y)*1.35,0.)*.99+.004),0.).rgb; } else ALBEDO=textureLod(t,vec2(u*.99+.005,UV.y*.99+.004),0.).rgb*.97; }"
	bm.set_shader_parameter("t", Body.tex("back")); bm.set_shader_parameter("n", Body.tex("tal"))
	var bg:= MeshInstance3D.new(); bg.mesh = im; bg.material_override = bm; bg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(bg)
	var g:= MeshInstance3D.new(); var pm:= PlaneMesh.new(); pm.size = Vector2(34, 34); g.mesh = pm
	gm_ = ShaderMaterial.new(); var gm:= gm_; gm.shader = Shader.new()
	gm.shader.code = "shader_type spatial; render_mode specular_disabled;\nuniform sampler2D di: source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D gr: source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform float nat=0.; uniform sampler2D zu: source_color, filter_linear_mipmap_anisotropic, repeat_enable;\nvarying vec3 p; void vertex(){ p=VERTEX; }\nvec2 mr(vec2 u){ return abs(mod(u,2.)-1.); }\nvoid fragment(){ vec2 q=p.xz; float r=length(q);\n float n=texture(di,mr(q*.13)).g;\n vec3 a=mix(texture(di,mr(q*vec2(.33,.55))).rgb,texture(di,mr(q.yx*.21+.37)).rgb,.45)*.74;\n vec3 b=mix(texture(gr,mr(q*vec2(.42,1.1))).rgb,texture(gr,mr(q.yx*vec2(.3,.8)+.2)).rgb,.4)*.60;\n float k=smoothstep(4.5,4.75,r+(n-.55)*1.2); vec3 col=mix(a,b,k);\n float w=1.-smoothstep(.035,.06,abs(r+(n-.55)*.10-4.25)); col=mix(col,vec3(.72,.70,.64),w*.75);\n if(nat>.5){ vec3 g1=mix(texture(zu,mr(q*vec2(.42,.80))).rgb,texture(zu,mr(q.yx*vec2(.33,.55)+.4)).rgb,.35); float v=texture(gr,mr(q*.07+.3)).g; g1*=(.70+.7*v)*.60; col=mix(g1,vec3(.30,.33,.045),smoothstep(8.,13.,r)*.55); ALBEDO=col; } else\n ALBEDO=col*(1.-.18*smoothstep(8.,13.,r)); ROUGHNESS=1.; }"
	gm.set_shader_parameter("di", Body.tex("dirt")); gm.set_shader_parameter("zu", Body.tex("zul")); gm.set_shader_parameter("gr", Body.tex("grass")); g.material_override = gm; add_child(g)
	ring = MeshInstance3D.new(); var tm:= TorusMesh.new(); tm.inner_radius = 0.47; tm.outer_radius = 0.53; tm.rings = 40; tm.ring_segments = 4; ring.mesh = tm; ring.scale.y = 0.05
	ringm = StandardMaterial3D.new(); ringm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; ringm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; ring.material_override = ringm; ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ring)
	dustmi = MultiMeshInstance3D.new(); var mm:= MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; var qm:= QuadMesh.new(); mm.mesh = qm; mm.instance_count = 60; mm.visible_instance_count = 0; dustmi.multimesh = mm
	var dm:= StandardMaterial3D.new(); dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; dm.vertex_color_use_as_albedo = true; dm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; dm.billboard_keep_scale = true
	var gt2:= GradientTexture2D.new(); gt2.fill = GradientTexture2D.FILL_RADIAL; gt2.fill_from = Vector2(0.5, 0.5); gt2.fill_to = Vector2(1.0, 0.5); var gg:= Gradient.new(); gg.set_color(0, Color.WHITE); gg.set_color(1, Color(1, 1, 1, 0)); gt2.gradient = gg; gt2.width = 64; gt2.height = 64
	dm.albedo_texture = gt2; dustmi.material_override = dm; dustmi.custom_aabb = AABB(Vector3(-9, -1, -9), Vector3(18, 5, 18)); add_child(dustmi)
var bm: ShaderMaterial; var gm_: ShaderMaterial; var natv:= -1; var live:= false; var lite:= false; var tagv:= ""; var safe:= Vector2.ZERO; var nxt:= false; var auto:= false; var aut:= 0.0; var nett:= ""
func scene_bg() -> void:
	if live:
		var g:= ("nad" if mode == "nad" and prac < 0 else "prac" if prac >= 0 else "find") + ":" + st + (":" + scr if st == "menu" and scr != "" else "")
		if g != tagv: tagv = g; NDG.stage = g
	var ar:= scr == "nad" if st == "menu" else (mode == "nad" and prac < 0 and st not in ["make", "gym"]); var n:= 0 if ar or simming else 1
	if snd.has("crowd") and snd.crowd.stream_paused != (n == 1): snd.crowd.stream_paused = n == 1
	if n == natv: return
	natv = n; bm.set_shader_parameter("nat", float(n)); gm_.set_shader_parameter("nat", float(n))
	for q in stat: q.visible = n == 0
var stat: Array = []; var plt: Array = []
func statues() -> void:
	var b:= FileAccess.get_file_as_bytes(NDG.at("bu", "statue"))
	if b.size() < 100: return
	var nv_:= b.decode_u32(0); var nt:= b.decode_u32(4); var a:= []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = b.slice(8, 8 + nv_ * 12).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = b.slice(8 + nv_ * 12, 8 + nv_ * 24).to_vector3_array(); a[Mesh.ARRAY_INDEX] = b.slice(8 + nv_ * 24, 8 + nv_ * 24 + nt * 12).to_int32_array()
	var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	for i in 3:
		var x: float = [0.0, -2.7, 2.7][i]; var hh: float = [1.35, 1.05, 0.85][i]; var n:= Node3D.new(); n.position = Vector3(x, 0, -10.6 + absf(x) * 0.12); n.rotation.y = -x * 0.06; add_child(n); stat.append(n)
		var mt:= StandardMaterial3D.new(); mt.albedo_color = [Color(0.95, 0.68, 0.2), Color(0.74, 0.77, 0.82), Color(0.66, 0.38, 0.2)][i]; mt.metallic = 0.45; mt.roughness = 0.34; mt.metallic_specular = 0.8; mt.rim_enabled = true; mt.rim = 0.5; mt.rim_tint = 0.6
		var mi:= MeshInstance3D.new(); mi.mesh = m; mi.material_override = mt; mi.position.y = hh; mi.scale = Vector3.ONE * [1.12, 1.0, 1.0][i]; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(mi)
		for q in [[1.1, 0.16, 0.0, Color(0.36, 0.35, 0.34)], [0.92, hh - 0.26, 0.16, Color(0.6, 0.58, 0.54)], [1.06, 0.1, hh - 0.1, Color(0.42, 0.41, 0.4)]]:
			var bx:= MeshInstance3D.new(); var bm:= BoxMesh.new(); bm.size = Vector3(q[0], q[1], q[0] * 0.8); bx.mesh = bm; bx.position.y = q[2] + q[1] * 0.5; var sm:= StandardMaterial3D.new(); sm.albedo_color = q[3]; sm.roughness = 0.85; bx.material_override = sm; bx.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.add_child(bx)
		for z in 2:
			var lb:= Label3D.new(); lb.position = Vector3(0, hh * (0.66 if z == 0 else 0.36), 0.375); lb.pixel_size = 0.0052; lb.font_size = 64 if z == 0 else 34; lb.outline_size = 8; lb.modulate = [Color(1, 0.82, 0.3), Color(0.92, 0.95, 1), Color(0.95, 0.62, 0.36)][i] if z == 0 else Color(1, 0.97, 0.9); lb.outline_modulate = Color(0.1, 0.07, 0.04); lb.text = str(i + 1); n.add_child(lb)
			if z == 1: plt.append(lb)
	plates()
func plates() -> void: for i in plt.size(): plt[i].text = top3[i]
func dump_statue() -> void:
	set_process(false); bodyset(look, [9, 13, 16]); w[0].b.wear(look); w[0].resize(); var W: Bokh = w[0]; W.place(Vector3.ZERO, Vector3(0, 0, 1)); W.wid = 0.8
	for n in 90:
		W.lean_t = 0.06; W.crouch_t = 0.07; W.feet(0.016, Vector3.ZERO); W.trunk(0.016); var sm:= (W.j[8] + W.j[9]) * 0.5; var l:= W.left()
		for s in 2: var k:= 1.0 if s == 0 else -1.0; W.hand[s] = sm + l * k * (W.SW + (W.AU + W.AF - 0.04) * cos(0.22)) + Vector3.UP * 0.5 * sin(0.22); W.palm[s] = Vector3.DOWN
		W.hbend = 0.2; W.open = 1.0; W.look_at = W.j[Body.HD] + W.f; W.limbs(0.016); W.show(0.016)
	for i in 3: await get_tree().process_frame
	var f:= FileAccess.open("/tmp/statue.raw", FileAccess.WRITE)
	for c_ in W.b.get_children():
		if c_ is MeshInstance3D and c_.visible and c_.name in ["skin", "jacket", "brief", "boot", "sole", "hand2", "hair4"]:
			var bk: ArrayMesh = c_.bake_mesh_from_current_skeleton_pose(); var ar:= bk.surface_get_arrays(0); var P: PackedVector3Array = ar[0]; var I: PackedInt32Array = ar[Mesh.ARRAY_INDEX]; f.store_32(P.size()); f.store_32(I.size()); f.store_buffer(P.to_byte_array()); f.store_buffer(I.to_byte_array()); print(c_.name, " ", P.size())
	f.close(); get_tree().quit()
func puff(p: Vector3, n: int, v: float) -> void:
	for i in n: if dust.size() < 60: dust.append([p + Vector3(randf_range(-0.2, 0.2), 0.04, randf_range(-0.2, 0.2)), Vector3(randf_range(-1, 1), randf_range(0.1, 0.5), randf_range(-1, 1)) * v, 0.0, randf_range(0.5, 1.1)])
func sounds() -> void:
	var b:= FileAccess.get_file_as_bytes(NDG.at("bu", "snd")); var hl:= b.decode_u32(0); var h: Dictionary = JSON.parse_string(b.slice(4, 4 + hl).get_string_from_utf8())
	for k in h:
		var s:= AudioStreamWAV.new(); s.format = AudioStreamWAV.FORMAT_16_BITS; s.mix_rate = 22050; s.data = b.slice(4 + hl + int(h[k][0]), 4 + hl + int(h[k][0]) + int(h[k][1]))
		if k == "crowd": s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(h[k][1]) / 2
		var p:= AudioStreamPlayer.new(); p.stream = s; add_child(p); snd[k] = p
	snd.crowd.volume_db = -23.0; snd.step.volume_db = -17.0; snd.grab.volume_db = -9.0; snd.cheer.volume_db = -8.0; snd.thud.volume_db = 0.0
	for k in 3: snd["g%d" % k].volume_db = -9.0
func sfx(k: String) -> void:
	if k == "cheer" and natv == 1 and st in ["intro", "free", "grip", "throw", "fall", "end"]: return
	snd[k].pitch_scale = randf_range(0.92, 1.08) if k != "cheer" else 1.0; snd[k].play()
func grunt(i: int, pt:= 1.0) -> void:
	var p: AudioStreamPlayer = snd["g%d" % (randi() % 3)]; p.pitch_scale = pt * (1.04 if i == 0 else 0.9) * randf_range(0.95, 1.05); p.play()
func say(s: String, col:= Color(1, 0.84, 0.35), tm:= 1.0) -> void: msg = s; msgc = col; msgt = tm
func gap() -> float: return (w[0].girth + w[1].girth) * 0.75 + (w[0].sc + w[1].sc - 2.0) * 0.25
func u() -> Vector3: return Vector3(cos(phi), 0, sin(phi))
func reset() -> void:
	for q in w: q.hbend = 0.55; q.akimbo = 0.0; q.held = false
	w[1].b.visible = true
	c = Vector3.ZERO; phi = randf_range(-0.25, 0.25); d = 2.4; dT = FREE; th ={}; winner = -1; t = 0.0; reach = 0.0; slow = 1.0
	w[0].place(c - u() * d * 0.5, u()); w[1].place(c + u() * d * 0.5, -u())
	ai.g = 1.2; ai.r = -1.0; ai.m = 1.6; ai0.g = 1.0; ai0.m = 1.0; ai0.r = -1.0
	for q in w: q.pj.assign(q.j)
func start() -> void:
	var st0:= st; var t0:= t; zon = zon and prac < 0; reset(); rg.seed = randi(); bal = [1.0, 1.0]; cmb ={"who": -1, "t": 0.0, "k": ""}; hist = [[], []]; qt ={}; pracok = false; pt = 0.0; jv = Vector2.ZERO; bt0 = gt; st = "free"; say("Барилд!"); zs.b.visible = zon; hats(zon); rew = [0, 0]; ep = 2; et = 0.0; bow = 0.0; given = [false, false]; rs = null; lm = 0
	if zon:
		if st0 != "intro" or t0 < I3: zpos_edge()
		for i in 2: w[i].b.hat.mix = 0.0; w[i].b.hat.tgt = zs.root + Vector3(0, 1.1, 0)
	if not snd.crowd.playing: snd.crowd.play()
func act(k: String, who:= 0) -> void:
	if st == "make":
		if who == 0: mk_act(k)
		return
	if st == "gym":
		if who == 0: gym_act(k)
		return
	if st == "menu" and scr != "":
		if who == 0: scr_act(k)
		return
	if st == "menu" or edone():
		if who != 0: return
		if st == "menu" and Time.get_ticks_msec() * 0.001 - gback < 0.4: return
		if st == "menu" and k.length() == 2 and k[0] == "m":
			if Time.get_ticks_msec() * 0.001 - gback < 0.4: return
			decay(); k = ["shop", "make", "nad", "rank", "train"][int(k[1])]
			if k in ["rank", "train"]: scr = k; net_pull(); return
		if k == "make" or k == "shop": shop = k == "shop"; mset = 1 if shop else 0; pick = int(look.z); look0 = look.duplicate(true); pb0 = pb.duplicate(); st = "make"; t = 0.0; mkt = 0; w[1].b.visible = false; hats(false); w[0].place(Vector3.ZERO, Vector3(sin(mky), 0, cos(mky))); return
		if k == "next" and nadnext(): prac = -1; reset(); nad_prep(); scr = ""; score = [0, 0]; intro(); return
		if k == "nad" or (k == "next" and mode == "nad"): prac = -1; reset(); st = "menu"; scr = "nad"; hats(true); return
		if k == "find" or (k == "again" and mode == "find"): prac = -1; reset(); st = "menu"; hats(true); find_go(); return
		if k == "exit": save_look(); NDG.out(); return
		if k == "go": prac = -1; dress(); score = [0, 0]; intro()
		elif k == "again": intro()
		elif k in ["a-", "a+"]: rk[0] = wrapi(rk[0] + (1 if k[1] == "+" else -1), -1, 16); fitpts(); nv.k = -1; dress(); hats(true); save_look()
		elif k == "prac": zon = false; prac = 0; score = [0, 0]; start()
		elif k == "menu": prac = -1; reset(); st = "menu"; hats(true); gback = Time.get_ticks_msec() * 0.001
		return
	var me: Bokh = w[who]; var op: Bokh = w[1 - who]
	match k:
		"grip":
			if st == "free" and reach <= 0.0:
				if d < 1.35: reach = 0.22; dT = CL + gap()
				elif who == 0: say("Ойртоод барь", Color.WHITE, 0.7)
		"shoot":
			if st == "free" and reach <= 0.0:
				if d < 1.75: begin(who, "shoot")
				elif who == 0: say("Арай ойрт", Color.WHITE, 0.7)
		"throw":
			if st == "grip" and (gript > 0.3 or (cmb.who == who and cmb.t > 0.0)): begin(who, sel_kind() if who == 0 and not demo else kind_for(who))
			elif st == "throw" and th.v == who and th.ph == 0 and not th.has("cw") and not th.has("q"):
				if th.t > 0.08: th.cw = true
		"break":
			if st == "grip" and gript > 0.3 and me.stam > 0.12:
				me.stam -= 0.12; op.sv.x -= 2.2; me.sv.x -= 0.8; st = "free"; dT = FREE; reach = 0.0; sfx("grab"); say("Саллаа", Color.WHITE, 0.5); ai.g = randf_range(0.7, 1.6); ai0.g = ai.g
func sel_kind() -> String:
	if forced != "": return forced
	if jv.length() < 0.35: return PR[prac] if prac >= 0 and prac < 4 else kind_for(0)
	if absf(jv.x) >= absf(jv.y): return "hook" if jv.x > 0.0 else "hip"
	return "sweep" if jv.y > 0.0 else "twist"
func kind_for(who: int) -> String:
	if forced != "": return forced
	var b:= "hook"; var m:= -9.0
	for k in ["hook", "hip", "sweep", "twist"]:
		var x: float = chancek(who, k) + (pref[k] if who == 1 or demo else 0.0) + ((osh.s[k] - 0.2) * 0.45 if who == 1 and not osh.is_empty() else 0.0)
		if x > m: m = x; b = k
	return b
func chancek(who: int, k: String) -> float:
	var V: Bokh = w[1 - who]; var A: Bokh = w[who]; var f:= 1.22 - 0.55 * V.stam; var up:= V.foot_up()
	var x:= (A.stam - V.stam) * 0.25 - maxf(0.0, absf(A.sway.x) - 0.25) * 0.4
	match k:
		"hook": x += maxf(0.0, -V.sway.x) * 1.15 * f + (0.12 if up else 0.0)
		"hip": x += maxf(0.0, V.sway.x) * 1.15 * f + (0.12 if up else 0.0)
		"sweep": x += (0.36 if up else 0.05) * f + absf(V.sway.x) * 0.55 * f
		"twist": x += (0.1 if up else 0.47) * f + absf(V.sway.x) * 0.32 * f
		"shoot": x += 0.36 * f + (0.24 if V.push > 0.3 else 0.0) + clampf(1.6 - d, 0.0, 0.6) * 0.35
	x += (A.sc - V.sc) * (0.7 if k in ["hook", "twist", "sweep"] else -0.7) - (0.05 * (V.wgt - 0.6) if k in ["hip", "shoot"] else 0.0)
	if cmb.who == who and cmb.t > 0.0 and k != cmb.k: x += 0.26
	x -= 0.1 * rep(who, k) * (0.4 + lv if who == 0 else 0.5)
	return x
func chance(who: int) -> float: return chancek(who, kind_for(who))
func begin(who: int, k:= "") -> void:
	var A: Bokh = w[who]; var V: Bokh = w[1 - who]
	if A.stam < (0.15 if prac >= 0 else 0.24):
		if who == 0: say("Амьсгаа ав", Color.WHITE, 0.7)
		return
	if k == "" or (forced != "" and k != "shoot"): k = kind_for(who)
	var s:= chancek(who, k) + rg.randf_range(-0.05, 0.05); var cb: bool = cmb.who == who and cmb.t > 0.0 and k != cmb.k; var rp:= rep(who, k); cmb.t = 0.0; hist[who].append(k)
	if who == 0 and hotT.get(k, 0.0) > 0.0: s = maxf(s, NEED + 0.02)
	if quick: s = 1.0
	th ={"k": k, "a": who, "v": 1 - who, "t": 0.0, "ph": 0, "s": s, "ff": A.f, "vf": V.f, "vr": V.root, "ar": A.root, "cb": cb, "rp": rp}
	st = "throw"; t = 0.0; A.stam -= 0.1 if prac >= 0 else 0.16; tq += 1; tcnt[who * 3] += 1; sfx("grab"); reach = 0.0
	if who == 0: tries += 1; shlearn(k)
	else: say(("Залгалаа: " if cb else "") + NM[k] + "!", Color(1, 0.6, 0.45), 0.8)
	for z in pref: pref[z] = randf() * 0.22
	var r: Dictionary = ai if who == 0 else ai0
	r.r = randf_range(0.2, 0.4) if demo and randf() < (0.34 if s < NEED else 0.14) else -1.0
	if not demo: q_start(who == 0, s)
func q_start(atk: bool, s: float) -> void:
	var n:= (1 if s >= NEED + 0.1 else 2 if s >= NEED - 0.16 else 3) if atk else (3 if s >= NEED + 0.12 else 2 if s >= NEED - 0.14 else 1)
	var lim:= clampf(0.8 + 0.75 * s, 0.8, 1.5) if atk else clampf(1.6 - 0.65 * s, 0.85, 1.35)
	if prac >= 0: lim *= 1.6; n = mini(n, 2)
	else:
		lim *= maxf(0.5, KL - 0.5 * lv) * fe("jump")
		if atk: n += (1 if lv > 0.18 else 0) + (1 if lv > 0.75 else 0) + (1 if th.rp >= 2 and lv > 0.25 else 0) - (1 if th.cb else 0)
		else: n += (1 if lv > 0.3 else 0) + (1 if lv > 0.62 else 0) + (1 if lv > 1.0 else 0)
		n = clampi(n, 1, 4)
	var seq:= []; var last:= ""
	for i in n:
		var ty: String = ["tap", "swipe", "swipe", "mash"][rg.randi() % 4]
		while ty == last or (ty == "mash" and i < n - 1): ty = ["tap", "swipe"][rg.randi() % 2] if last != "swipe" else "tap"
		last = ty; seq.append([ty, rg.randi() % 4])
	qt ={"atk": atk, "seq": seq, "i": 0, "t": -0.12, "lim": lim, "perf": 0, "taps": 0, "need": 6}; th.q = true; qfbt = 0.0
func q_lim() -> float: return qt.lim * (1.45 if qt.seq[qt.i][0] == "mash" else 1.0)
func q_step(dt: float) -> void:
	qfbt -= dt
	if qt.is_empty(): return
	if st != "throw": qt ={}; return
	qt.t += dt
	if qt.t > q_lim(): q_end(false)
func q_in(ty: String, dir:= -1) -> void:
	if qt.is_empty() or qt.t < 0.0: return
	var c0: Array = qt.seq[qt.i]; var p: float = qt.t / q_lim()
	if c0[0] == "swipe":
		if ty != "swipe": return
		if dir == c0[1]: q_ok(p < 0.5)
		else: q_end(false)
	elif ty == "tap":
		if c0[0] == "tap":
			if p < 0.22: return
			q_ok(p > 0.52 and p < 0.86)
		else:
			qt.taps += 1; sfx("step")
			if qt.taps >= qt.need: q_ok(p < 0.62)
func q_ok(pf: bool) -> void:
	if pf: qt.perf += 1
	qfb = "ТӨГС!" if pf else "Сайн"; qfbt = 0.5; sfx("grab"); shake = 0.02; Input.vibrate_handheld(25)
	var A: Bokh = w[th.a]; var V: Bokh = w[th.v]
	if qt.atk: V.sv.x += signf(V.sway.x + (-0.01 if th.k != "hip" else 0.01)) * 1.2; A.strain = 0.5
	else: A.sv.x -= 0.8
	qt.i += 1; qt.t = -0.1; qt.taps = 0
	if qt.i >= qt.seq.size(): q_end(true)
func q_end(ok: bool) -> void:
	th.pf = float(qt.perf) / qt.seq.size(); shq(ok)
	if ok: th.res = "win" if qt.atk else ("cnt" if qt.perf * 3 >= qt.seq.size() * 2 else "esc")
	else: th.res = "fail"; qfb = "Алдлаа"; qfbt = 0.6
	qt ={}
func q_auto(ps: float, pp: float) -> void:
	if qt.is_empty() or qt.t < q_lim() * 0.5: return
	if randf() < ps: q_ok(randf() < pp)
	else: q_end(false)
func brain(me: int, m: Dictionary, dt: float) -> float:
	var A: Bokh = w[me]; var V: Bokh = w[1 - me]
	if st == "free":
		m.g -= dt
		if m.g < 0.0: act("shoot" if (randf() < (0.1 if me == 0 or osh.is_empty() else clampf(0.02 + osh.s.shoot * 0.45, 0.02, 0.35)) and d < 1.7) or (forced == "shoot" and me == 0) else "grip", me); m.g = 0.25
		return 1.0 if d > 1.2 and m.g < 0.8 else 0.0
	if st == "throw" and th.v == me and m.r > 0.0:
		m.r -= dt
		if m.r <= 0.0: act("throw", me)
	if st != "grip": return 0.0
	m.t -= dt; m.m -= dt
	if m.t < 0.0:
		m.t = randf_range(0.5, 1.25); var r:= randf()
		if A.stam < 0.3: m.p = 0.0 if r < 0.5 else [-0.8, 0.8].pick_random()
		elif V.push > 0.3 and r < 0.5: m.p = -1.0
		elif V.push < -0.3 and r < 0.5: m.p = 1.0
		else: m.p = [1.0, 1.0, -1.0, 0.0, 0.5].pick_random()
	if cmb.who == me and cmb.t > 0.0 and cmb.t < 0.95:
		if randf() < dt * 7.0 * (lv if me == 1 else 0.5): act("throw", me); m.m = randf_range(2.0, 4.0); return m.p
	if m.m < 0.0:
		var s:= chance(me)
		if quick and me == 0: s = 2.0; m.t = 9.0
		if s > NEED and randf() < dt * (1.2 + 1.6 * lv): act("throw", me); m.m = randf_range(1.5, 3.0) * KT * (1.2 - 0.5 * lv)
		elif me == 1 and V.stam < 0.34 and s > 0.18 and randf() < dt * 1.1 * lv: act("throw", me); m.m = randf_range(2.0, 3.6)
		elif s > 0.3 and randf() < dt * (0.22 if s > 0.42 or gt - bt0 > 14.0 else 0.08): act("throw", me); m.m = randf_range(1.5, 3.0) * KT * (1.2 - 0.5 * lv)
	return m.p
func _process(rd: float) -> void:
	var dt0:= minf(rd, 0.05)
	var tg:= 1.0
	if st == "throw" and th.ph == 0 and not qt.is_empty(): tg = 0.85 if th.t < TD[th.k] - 0.08 else 0.45
	if st == "fall": tg = 0.42 if t < 0.55 else 1.0
	slow = lerpf(slow, tg, 1.0 - exp(-dt0 * 14.0)); var dt:= dt0 * slow
	if hs > 0.0: hs -= dt0; dt *= 0.08
	gt += dt0; t += dt; msgt -= dt0
	for q in w: q.pj.assign(q.j)
	if uim != "" and st == "free": jv = Vector2(0.9, 0.1) if d > 1.25 else Vector2.ZERO; inp = jv.x; if d < 1.3: act("grip")
	if uim != "" and st == "grip": jv = Vector2(0.8, 0.15); inp = jv.x; if gript > 1.2: act("throw")
	if uim in ["tap", "swipe", "mash"] and not qt.is_empty(): qt.seq[qt.i][0] = uim
	scene_bg(); q_step(dt0)
	if auto:
		aut -= dt0
		if st == "menu" and gt > 2.0:
			mode = "nad"; nad_go(0); nad_prep(); scr = ""; score = [0, 0]; prac = -1; intro()
		if st in ["free", "grip"] and aut < 0.0:
			aut = 0.35; inp = 1.0; jv = Vector2(1.0, 0.0)
			if st == "free": act("grip")
			elif chance(0) > 0.3: act("throw")
		if st == "throw": q_auto(1.0, 1.0)
	if nxt and edone(): print("END win ", winner, " next ", nadnext(), " r ", nv.r, " k ", nv.k, " ", nres); act("next" if nadnext() else "menu"); print("  -> ", st, " scr[", scr, "] opp ", ONM, " rk ", rk)
	if not edone() or simming: step(dt)
	for q in w: q.show(dt)
	brt -= dt0
	if st == "menu" and scr != "": scr_step(dt0)
	for q in w: q.b.shine(gt)
	if brt < 0.0 and st == "grip": brt = randf_range(1.6, 2.8); snd.breath.volume_db = lerpf(-14.0, -24.0, minf(w[0].stam, w[1].stam)); sfx("breath")
	camera(dt0); fx(dt); hud(dt0); ui.queue_redraw(); perf(rd)
	if outp != "": RenderingServer.render_loop_enabled = not shots.is_empty() and gt > shots[0] - 0.06 and shots[0] < 900.0
	if not shots.is_empty() and gt >= shots[0]: snap()
func drill(dt: float) -> float:
	pt += dt; var k: String = PR[prac]; w[0].stam = maxf(w[0].stam, 0.6); w[1].stam = minf(w[1].stam, 0.55)
	if st == "free": return 1.0 if k == "def" and d > 1.2 else 0.0
	if st != "grip": return 0.0
	match k:
		"hook": return -0.35
		"hip": return 0.9
		"sweep": return 0.8 if fmod(gt, 1.5) < 0.75 else -0.8
		"def":
			if gript > 1.6: begin(1, ["hook", "sweep", "twist"].pick_random())
	return 0.0
func step(dt: float) -> void:
	var P: Bokh = w[0]; var Q: Bokh = w[1]
	if st == "make": mk_step(dt); return
	if st == "gym": gym_step(dt); return
	if st == "menu" and not simming: idle_step(dt); return
	P.push = brain(0, ai0, dt) if demo else inp; Q.push = (brain(1, ai, dt) if prac < 0 else drill(dt)) if st not in ["menu", "intro"] else 0.0
	gript = gript + dt if st == "grip" else 0.0
	if st == "grip":
		cmb.t -= dt
		for i in 2: bal[i] = minf(1.0, bal[i] + 0.008 * dt)
	if st == "grip" and not demo:
		for k in hotT: hotT[k] = 0.28 if chancek(0, k) > NEED else hotT[k] - dt
	if st in ["free", "menu", "intro"]:
		if st == "free":
			dT = clampf(dT - (P.push + Q.push) * dt * 1.1, 0.98, 2.3)
		if reach > 0.0:
			reach -= dt; dT = CL + gap()
			if reach <= 0.0:
				st = "grip"; sfx("grab"); d = minf(d, 1.0); ai.m = randf_range(1.3, 2.4); ai0.m = randf_range(0.6, 1.6); say("Барьц авлаа", Color.WHITE, 0.5)
		phi += dt * 0.16 * sin(gt * 0.31 + 1.0) - (jv.y * 0.5 * dt if not demo and st == "free" else 0.0)
	elif st == "grip":
		dT = CL + gap()
		for i in 2:
			var A: Bokh = w[i]; var V: Bokh = w[1 - i]; var pw:= 0.45 + 0.55 * A.stam
			V.sv.x += (-A.tp * pw + 0.6 * V.tp) * 6.1 * (1.0 + clampf((gt - bt0 - 12.0) * 0.035, 0.0, 0.9)) * dt
			A.stam = clampf(A.stam + (0.055 * (1.12 - 0.2 * A.wgt) * (fe("run") if A == w[0] else 1.0) * (1.0 - 0.75 * absf(V.push)) - absf(A.push) * 0.115 - absf(A.sway.x) * 0.085) * dt, clampf((gt - bt0 - 10.0) * 0.025, 0.0, 0.42), 1.0)
		var both:= P.push > 0.3 and Q.push > 0.3
		for i in 2:
			var A: Bokh = w[i]; var V: Bokh = w[1 - i]
			if A.pp > 0.3 and V.pp > 0.3 and A.push <= 0.3 and A.strain > 0.35:
				if A.push < -0.3: V.sv.x += 3.4 * A.strain; A.stam -= 0.04; grunt(i)
				else: A.sv.x -= 2.4 * A.strain
				A.strain = 0.0; V.strain = 0.0
			elif absf(A.push) > 0.5 and absf(A.pp) <= 0.3 and randf() < 0.3: grunt(i)
		for q: Bokh in w: q.strain = minf(1.0, q.strain + dt * 0.8) if both else maxf(0.0, q.strain - dt * 1.6); q.pp = q.push
		c += u() * (P.tp * (0.4 + 0.6 * P.stam) - Q.tp * (0.4 + 0.6 * Q.stam)) * 0.3 * dt
		phi += dt * (0.22 * sin(gt * 0.43) + (P.sway.y - Q.sway.y) * 0.2 - (jv.y * 0.45 if not demo else 0.0))
	if st in ["free", "menu", "end", "intro"]:
		for q in w: q.stam = minf(1.0, q.stam + 0.11 * dt)
	phi = clampf(phi, -0.75, 0.75); c = c.limit_length(2.6)
	d = lerpf(d, dT, 1.0 - exp(-dt * (6.0 if reach > 0.0 or st != "free" else 4.0)))
	var pr:= [P.root, Q.root]
	if st in ["free", "grip", "menu", "intro"]:
		var a:= 1.0 - exp(-dt * 11.0)
		P.root = P.root.lerp(c - u() * d * 0.5, a); Q.root = Q.root.lerp(c + u() * d * 0.5, a)
		for i in 2: w[i].f = (w[i].f as Vector3).slerp(u() if i == 0 else -u(), a).normalized()
	for q: Bokh in w:
		if q.rag or q.held: continue
		q.sv += (-q.sway * 14.0 - q.sv * 5.0) * dt; q.sway += q.sv * dt; q.sway = q.sway.clamp(Vector2(-1.1, -0.6), Vector2(1.1, 0.6))
		q.lean_t = 0.34 if st != "grip" else 0.9; q.crouch_t = 0.16 if st != "grip" else 0.235
		q.wid = lerpf(q.wid, 0.55 if st == "intro" else 1.0, 1.0 - exp(-dt * 8.0))
		if st == "intro": q.lean_t = 0.05; q.crouch_t = 0.04
		q.tight_t = 1.0 if st in ["grip", "throw"] else 0.25 if st in ["free", "menu", "intro"] else 0.0
		if st != "grip": q.strain = maxf(0.0, q.strain - dt * 2.0)
		q.b.flex = lerpf(q.b.flex, clampf(0.35 * q.tight + 0.45 * absf(q.hp) * q.tight + 0.5 * q.strain + (0.6 if st == "throw" else 0.0), 0.0, 1.0), 1.0 - exp(-dt * 10.0))
		q.twist_t = 0.0; q.hipoff = q.hipoff.lerp(Vector3.ZERO, 1.0 - exp(-dt * 6.0))
	if st == "intro": intro_step(dt)
	if zs.b.visible and st != "intro": zstep(dt)
	if st == "throw": throw(dt)
	elif st == "fall": falling(dt)
	elif st == "end": ending(dt)
	for i in 2:
		var q: Bokh = w[i]
		if q.rag: continue
		if not q.held:
			q.feet(dt, (q.root - pr[i]) / maxf(dt, 0.001)); q.trunk(dt)
			if q.stepped and st not in ["menu", "intro"]: sfx("step"); puff(q.foot[randi() % 2], 1 + int(q.tight * 2.0), 0.3)
	if col and not P.rag and not Q.rag and not P.held and not Q.held: Bokh.trunks(P, Q, dt)
	hands()
	for q: Bokh in w:
		if q.rag:
			var W: Bokh = w[1 - w.find(q)]; var bl:= []
			if not W.rag and col: bl = [[(W.j[0] + W.j[1]) * 0.5, (W.j[8] + W.j[9]) * 0.5, 0.175], [W.j[0], W.j[2], 0.09], [W.j[1], W.j[3], 0.09], [W.j[2], W.j[4], 0.074], [W.j[3], W.j[5], 0.074], [W.j[4], W.j[6], 0.045], [W.j[5], W.j[7], 0.045]]
			q.ragstep(dt, bl, {})
		elif not q.held:
			q.limbs(dt)
			if rs != null and rs.stood and q == rs.q: rs.blend(dt)
	if col and not P.rag and not Q.rag:
		Bokh.legs(P, Q, dt)
		if st in ["grip", "throw", "free"]:
			if not P.held: Bokh.arms(P, Q)
			if not Q.held: Bokh.arms(Q, P)
			Bokh.heads(P, Q, dt)
	check()
func hands() -> void:
	for i in 2:
		var A: Bokh = w[i]; var V: Bokh = w[1 - i]; if A.rag or A.held or st == "end": continue
		if A.akimbo > 0.0: A.akimbo = 0.0; A.hbend = 0.55
		var sm:= (A.j[8] + A.j[9]) * 0.5; var l:= A.left()
		A.look_at = V.j[Body.HD]; A.open = 0.5
		if th.get("k", "") == "shoot" and (st == "throw" or (st == "fall" and t < 0.3 and i == th.get("w", -1) and th.a == i)):
			if th.a == i:
				var kn: Vector3 = V.j[Body.KL]; var gk:= smoothstep(0.16, 0.42, th.t)
				for s in 2: A.hand[s] = (sm + A.f * 0.42 - Vector3.UP * 0.15 + l * (0.14 if s == 0 else -0.14)).lerp(kn + A.f * 0.105 + l * (0.085 if s == 0 else -0.085) + Vector3.UP * (0.05 if s == 0 else -0.03), gk); A.palm[s] = (-A.f + l * (-0.5 if s == 0 else 0.5)).normalized()
				A.open = 0.0 if gk > 0.8 else 0.5; A.look_at = A.j[Body.HD] + A.f - Vector3.UP * 0.1
			else:
				for s in 2: A.hand[s] = V.j[Body.SL + 1 - s] + Vector3.UP * 0.1 - V.f * 0.06; A.palm[s] = (Vector3.DOWN + A.f * 0.5).normalized()
				A.look_at = V.j[Body.HD]
			continue
		var g: bool = st == "grip" or (st == "throw" and not th.get("rel", false)) or (st == "fall" and t < 0.28 and i == th.get("w", -1))
		if g or reach > 0.0:
			var vf:= V.b.fwd if V.rag else V.f; var vu:= ((V.j[8] + V.j[9]) - (V.j[0] + V.j[1])).normalized()
			var vl:= (V.j[8] - V.j[9]).normalized()
			A.hand[1] = V.j[Body.SL] + vl * 0.125 + vu * 0.01 - vf * 0.115
			A.hand[0] = V.j[Body.HR] - vl * 0.125 + vu * 0.1 + vf * 0.05
			A.palm[1] = (-vl * 0.8 + vf * 0.6).normalized(); A.palm[0] = (vl - vf * 0.3).normalized()
			A.look_at = A.j[Body.HD] + (A.f * 1.0 - l * 0.3 - Vector3.UP * 0.55); A.open = 0.0
			if st == "throw" and th.k == "hip" and th.a == i:
				for s in 2: A.hand[s] = sm + A.f * 0.33 + l * (0.1 if s == 0 else -0.1) - Vector3.UP * 0.12
				if th.t < 0.1: A.hand[1] = V.j[Body.SL] + vl * 0.015 + vu * 0.085
				A.palm[0] = -A.f; A.palm[1] = -A.f; A.look_at = A.j[Body.HD] + A.f - Vector3.UP * 0.5
			elif st == "throw" and th.k == "hip" and th.t > 0.12:
				var am:= (A.j[8] + A.j[9]) * 0.5; var vm:= (V.j[8] + V.j[9]) * 0.5
				for s in 2: A.hand[s] = vm + V.f * 0.3 + V.left() * (-0.13 if s == 0 else 0.13) - Vector3.UP * 0.1; A.palm[s] = -V.f
				A.look_at = am + V.f
		elif st == "end" and i == winner: pass
		elif st == "intro":
			A.hips()
			A.look_at = A.j[Body.HD] + A.f - Vector3.UP * (0.1 if t > I2 else 0.0) + (Vector3(0, 0, 0.55) if t < I2 else Vector3.ZERO)
		else:
			var br:= sin(gt * 2.4 + i * 2.0) * 0.025
			for s in 2:
				var k:= 1.0 if s == 0 else -1.0
				A.hand[s] = sm + A.f * (0.4 if s == 0 else 0.33) + l * k * 0.2 + Vector3.UP * (-0.2 + br * k + (0.06 if s == 0 else 0.0)); A.palm[s] = (Vector3.DOWN * 0.5 + A.f * 0.6 - l * k * 0.5).normalized()
func throw(dt: float) -> void:
	th.t += dt
	if th.ph == 3: stagger(dt); return
	var hold: bool = th.ph == 0 and not qt.is_empty() and th.t > TD[th.k] - 0.06
	th.hv = lerpf(th.get("hv", 0.0), 1.0 if hold else 0.0, 1.0 - exp(-dt * 10.0)); th.hc = th.get("hc", 0.0) + dt * 3.0
	if th.ph == 0 and not qt.is_empty(): th.t = minf(th.t, TD[th.k] - 0.02); w[0].strain = maxf(w[0].strain, 0.45); w[1].strain = maxf(w[1].strain, 0.45)
	var A: Bokh = w[th.a]; var V: Bokh = w[th.v]; var T: float = th.t; var ff: Vector3 = th.ff
	if th.k == "hook":
		var al:= A.left()
		if th.ph == 0:
			var wind:= smoothstep(0.0, 0.12, T) * (1.0 - smoothstep(0.14, 0.26, T)); var k:= clampf((T - 0.12) / 0.36, 0.0, 1.0)
			A.lean_t = 0.74 - 0.1 * wind; A.crouch_t = 0.2 + 0.07 * wind; V.lean_t = lerpf(0.62, 0.22, smoothstep(0.15, 0.5, T)); A.push = 1.0; V.crouch_t = 0.17; V.sway.x = lerpf(V.sway.x, -0.42 * smoothstep(0.2, 0.5, T), 1.0 - exp(-dt * 7.0))
			A.root = A.root.lerp((th.vr as Vector3) - ff * 0.6 + al * 0.02, 1.0 - exp(-dt * 9.0))
			var vs: Vector3 = V.foot[0] * Vector3(1, 0, 1)
			if not th.has("s0"): th.s0 = A.foot[1]
			var p1: Vector3 = vs - al * 0.27 - ff * 0.06 + Vector3.UP * 0.15; var p2: Vector3 = vs - al * 0.13 + ff * 0.19 + Vector3.UP * 0.25
			if k > 0.0:
				var p0: Vector3 = th.s0; var g:= k * k * (3.0 - 2.0 * k); A.fover[1] = p0.lerp(p1, g).lerp(p1.lerp(p2, g), g)
				A.b.toe[1] = (ff * (1.0 - g) + al * (1.3 * g) - Vector3.UP * 0.1).normalized()
			if T >= 0.52: decide()
			if th.hv > 0.01: tug(A, V, 1, ff, dt)
		elif th.ph == 1:
			var k:= clampf((T - 0.52) / 0.22, 0.0, 1.0); k = k * k * (3.0 - 2.0 * k)
			if not th.has("f0"): th.f0 = V.foot[0]; th.a0 = A.foot[1]
			var pull: Vector3 = -ff * 0.36 * k + Vector3.UP * 0.32 * k + al * 0.06 * k
			A.fover[1] = th.a0 + pull; V.fover[0] = th.f0 + pull; A.b.toe[1] = (al * 1.2 - Vector3.UP * 0.1).normalized()
			A.root += ff * dt * 0.85; V.root += ff * dt * 0.7; A.push = 1.0
			A.lean_t = 1.0; V.lean_t = -0.25; V.tight_t = 0.0; V.sway.x = lerpf(V.sway.x, -1.05, 1.0 - exp(-dt * 15.0)); V.hipoff -= Vector3.UP * dt * 0.25
			if k >= 1.0:
				V.fover[0] = null; A.b.toe[1] = null; th.a1 = A.foot[1]; th.al = al; var al2:= al; shake = 0.035
				release(th.v, func(i: int, p: Vector3) -> Vector3:
					var h:= clampf(p.y / 1.4, 0.0, 1.1); return ff * (2.3 * h + 0.3) - Vector3.UP * 1.9 * h + al2 * 0.25 * h + (Vector3.UP * 0.5 if i in [4, 6, 2] else Vector3.ZERO))
	elif th.k == "sweep":
		var al:= A.left(); var vs: Vector3 = V.foot[0] * Vector3(1, 0, 1)
		if th.ph == 0:
			var k:= smoothstep(0.04, 0.38, T)
			if not th.has("s0"): th.s0 = A.foot[1]
			A.lean_t = 0.72; A.crouch_t = 0.22; V.lean_t = 0.7; V.crouch_t = 0.16; A.root = A.root.lerp((th.vr as Vector3) - ff * 0.64 + al * 0.06, 1.0 - exp(-dt * 8.0))
			A.fover[1] = (th.s0 as Vector3).lerp(vs - al * 0.36 - ff * 0.12, k) + Vector3.UP * (0.1 * sin(k * PI) + 0.05 * k); A.b.toe[1] = (ff + al * 0.5 * k).normalized(); A.sway.y = lerpf(A.sway.y, -0.12, 1.0 - exp(-dt * 8.0))
			if T >= TD.sweep: decide()
			if th.hv > 0.01: tug(A, V, -1, ff, dt)
		elif th.ph == 1:
			var k:= clampf((T - TD.sweep) / 0.24, 0.0, 1.0); var e:= k * k * (3.0 - 2.0 * k)
			if not th.has("f0"): th.f0 = V.foot[0] * Vector3(1, 0, 1); th.a0 = A.foot[1]
			var x:= lerpf(-0.34, 0.52, e); A.fover[1] = (th.f0 as Vector3) + al * x - ff * 0.1 + Vector3.UP * (0.05 + 0.16 * e); A.b.toe[1] = (ff * 0.6 + al).normalized()
			if x > -0.17: V.fover[0] = (th.f0 as Vector3) + al * (x + 0.17) + Vector3.UP * (0.03 + 0.22 * e)
			V.sway.y = lerpf(V.sway.y, 0.6, 1.0 - exp(-dt * 14.0)); V.sway.x = lerpf(V.sway.x, -0.35, 1.0 - exp(-dt * 10.0)); V.tight_t = 0.0; V.lean_t = 0.1; V.hipoff -= al * dt * 0.55; A.sway.y = lerpf(A.sway.y, -0.3, 1.0 - exp(-dt * 10.0)); A.lean_t = 0.8
			if k >= 1.0:
				V.fover[0] = null; A.b.toe[1] = null; shake = 0.035; th.al = al; th.a1 = A.foot[1]
				release(th.v, func(i: int, p: Vector3) -> Vector3:
					var h:= clampf(p.y / 1.4, 0.0, 1.1); return -al * 2.1 * h + ff * 0.5 * h - Vector3.UP * 1.6 * h + (al * 1.5 + Vector3.UP * 0.5 if i in [2, 4, 6] else Vector3.ZERO))
	elif th.k == "twist":
		var al:= A.left(); var vs: Vector3 = V.foot[0] * Vector3(1, 0, 1)
		if th.ph == 0:
			var k:= clampf((T - 0.06) / 0.44, 0.0, 1.0); var g:= k * k * (3.0 - 2.0 * k)
			if not th.has("s0"): th.s0 = A.foot[1]
			A.lean_t = 0.85; A.crouch_t = 0.27; V.lean_t = 0.62; V.crouch_t = 0.22; A.push = 1.0; A.root = A.root.lerp((th.vr as Vector3) - ff * 0.58 + al * 0.1, 1.0 - exp(-dt * 8.0))
			var p1: Vector3 = vs + al * 0.25 - ff * 0.06 + Vector3.UP * 0.1; var p2: Vector3 = vs + al * 0.13 + ff * 0.16 + Vector3.UP * 0.19
			A.fover[1] = (th.s0 as Vector3).lerp(p1, g).lerp(p1.lerp(p2, g), g); A.b.toe[1] = (ff * (1.0 - g) - al * 1.2 * g).normalized()
			if T >= TD.twist: decide()
			if th.hv > 0.01: tug(A, V, 1, ff, dt)
		elif th.ph == 1:
			var k:= clampf((T - TD.twist) / 0.3, 0.0, 1.0); k = k * k * (3.0 - 2.0 * k)
			if not th.has("f0"): th.f0 = V.foot[0]; th.a0 = A.foot[1]
			var pull: Vector3 = -al * 0.3 * k + Vector3.UP * 0.36 * k - ff * 0.12 * k
			A.fover[1] = th.a0 + pull; V.fover[0] = th.f0 + pull; A.b.toe[1] = (-al * 1.2 + Vector3.UP * 0.2).normalized()
			A.root += (ff * 0.75 + al * 0.25) * dt; V.root += ff * dt * 0.5; A.push = 1.0; A.lean_t = 1.0; A.twist_t = 0.35; V.twist_t = -0.35
			V.lean_t = -0.15; V.tight_t = 0.0; V.sway.x = lerpf(V.sway.x, -0.9, 1.0 - exp(-dt * 12.0)); V.sway.y = lerpf(V.sway.y, -0.45, 1.0 - exp(-dt * 10.0))
			if k >= 1.0:
				V.fover[0] = null; A.b.toe[1] = null; th.a1 = A.foot[1]; th.al = al; shake = 0.035
				release(th.v, func(i: int, p: Vector3) -> Vector3:
					var h:= clampf(p.y / 1.4, 0.0, 1.1); return ff * (1.9 * h + 0.2) + al * 1.1 * h - Vector3.UP * 1.8 * h + (Vector3.UP * 0.5 - al * 0.5 if i in [4, 6, 2] else Vector3.ZERO))
	elif th.k == "shoot":
		var al:= A.left()
		if th.ph == 0:
			var k:= smoothstep(0.0, 0.46, T); A.root = (th.ar as Vector3).lerp((th.vr as Vector3) - ff * 0.52 - al * 0.2, k)
			A.crouch_t = 0.2 + 0.2 * k; A.lean_t = 0.5 + 0.72 * k; A.tight_t = 0.6; V.lean_t = 0.55; V.crouch_t = 0.2; V.tight_t = 0.6
			if T >= TD.shoot: decide()
		elif th.ph == 1:
			var k:= clampf((T - TD.shoot) / 0.4, 0.0, 1.0); k = k * k * (3.0 - 2.0 * k)
			if not th.has("f0"): th.f0 = V.foot[0]
			A.crouch_t = 0.1; A.lean_t = 0.72; A.root += ff * dt * 0.95; V.root += ff * dt * 0.75
			V.fover[0] = (th.f0 as Vector3) + Vector3.UP * 0.58 * k - ff * 0.16 * k; V.sway.x = lerpf(V.sway.x, -1.0, 1.0 - exp(-dt * 9.0)); V.lean_t = -0.2; V.tight_t = 0.0
			if k >= 1.0:
				V.fover[0] = null; shake = 0.035
				release(th.v, func(i: int, p: Vector3) -> Vector3:
					var h:= clampf(p.y / 1.4, 0.0, 1.1); return ff * (2.2 * h + 0.4) - Vector3.UP * 1.9 * h + (Vector3.UP * 0.8 if i in [2, 4, 6] else Vector3.ZERO))
	else:
		var ax: Vector3 = (-ff).cross(Vector3.UP).normalized()
		if th.ph == 0:
			var k:= clampf((T - 0.1) / 0.34, 0.0, 1.0); k = k * k * (3.0 - 2.0 * k)
			A.tight_t = 0.3; V.tight_t = 0.5; A.f = ff.rotated(Vector3.UP, PI * 0.97 * k); A.root = (th.ar as Vector3).lerp((th.vr as Vector3) + (th.vf as Vector3) * 0.36, k)
			A.lean_t = lerpf(0.8, 0.55, k); A.crouch_t = 0.31; V.lean_t = 0.7; V.sway.x = lerpf(V.sway.x, 0.45, 1.0 - exp(-dt * 6.0)); V.crouch_t = 0.08
			if th.hv > 0.01:
				var pr: float = 0.0 if qt.is_empty() else float(qt.i) / qt.seq.size() + float(qt.taps) / qt.need * 0.3
				if not qt.is_empty() and not qt.atk: pr = 0.75 - pr * 0.7
				th.pg = lerpf(th.get("pg", 0.0), pr, 1.0 - exp(-dt * 14.0)); var g: float = th.pg; var o:= sin(th.hc * 5.2) * 0.5 + sin(th.hc * 8.7) * 0.5; var h: float = th.hv
				A.lean_t = lerpf(A.lean_t, 1.2 + 0.2 * g + 0.09 * o, h); A.crouch_t = 0.27 - 0.05 * g; V.lean_t = lerpf(V.lean_t, 1.12 + 0.2 * g + 0.08 * o, h); V.crouch_t = 0.03 - 0.05 * g; V.sway.x = lerpf(V.sway.x, 0.75 + 0.2 * g, 1.0 - exp(-dt * 9.0))
				V.fover[1] = V.stance(1) + V.f * 0.12 * h + Vector3.UP * h * (0.07 + 0.16 * g + 0.03 * o)
				A.strain = maxf(A.strain, 0.7); V.strain = maxf(V.strain, 0.7)
			if T >= 0.52: decide()
		elif th.ph == 1:
			ax = Vector3.UP.cross(A.f).normalized()
			A.lean_t = 1.42; A.crouch_t = 0.16
			var hp:= (A.j[0] + A.j[1]) * 0.5 + Vector3.UP * 0.1
			if not th.has("b"): th.b = V.j.duplicate(); th.p0 = hp; V.held = true; th.an = 0.0; th.w1 = 1.2
			th.w1 = minf(th.w1 + dt * 27.0, 7.8); th.an += th.w1 * dt
			for i in Body.N:
				var a: float = th.an
				if i in [2, 3]: a = maxf(0.0, a - 0.18)
				if i in [4, 5, 6, 7]: a = maxf(0.0, a - 0.38 * minf(1.0, a))
				var r: Vector3 = th.b[i] - th.p0; r = r.rotated(ax, a)
				var goal: Vector3 = hp + r + Vector3.UP * 0.34 * smoothstep(0.0, 1.5, th.an) + A.f * 1.12 * smoothstep(0.45, 2.6, th.an)
				V.j[i] = goal + th.get("off", Vector3.ZERO)
			if col:
				for hb in Bokh.hblocks(A):
					var hn:= Bokh.near(V.j[15], V.j[15], A.j[hb[0]], A.j[hb[1]]); var hg: Vector3 = V.j[15] - A.j[hb[0]].lerp(A.j[hb[1]], hn.y); var hr: float = Bokh.HR_ + hb[2]
					if hg.length() < hr:
						var hm_:= (hg.normalized() + Vector3.UP * 0.4 + A.f * 0.3).normalized() * (hr - hg.length()) * 0.5; th.off = th.get("off", Vector3.ZERO) + hm_ * 0.6
						for i in Body.N: V.j[i] += hm_ * 0.6
				for it in 3:
					var a2:= Bokh.hm_sm(A.j); a2[1] = (a2[1] as Vector3).lerp(A.j[14], 0.6); var v2:= Bokh.hm_sm(V.j); var nn:= Bokh.near(a2[0], a2[1], v2[0], v2[1]); var pv: Vector3 = (v2[0] as Vector3).lerp(v2[1], nn.y) - (a2[0] as Vector3).lerp(a2[1], nn.x); var LL:= pv.length()
					if LL < 0.27:
						var mv:= (pv / maxf(LL, 0.001) + Vector3.UP * 0.3 + A.f * 0.2).normalized() * (0.27 - LL) * 0.7; th.off = th.get("off", Vector3.ZERO) + mv
						for i in Body.N: V.j[i] += mv
			for q in 2:
				var kv:= V.j[2 + q] - V.j[q]; V.j[2 + q] = V.j[q] + kv.normalized() * V.LU; var av:= V.j[4 + q] - V.j[2 + q]; V.j[4 + q] = V.j[2 + q] + av.normalized() * V.LS; var tv:= V.j[6 + q] - V.j[4 + q]; V.j[6 + q] = V.j[4 + q] + tv.normalized() * 0.168
			V.b.look = Vector3.ZERO
			if th.an > 2.5: V.held = false; release(th.v, func(_i: int, p: Vector3) -> Vector3: return A.f * (0.35 + 1.9 * clampf(p.y / 1.3 - 0.25, 0.0, 1.0)) - Vector3.UP * 0.5)
func tug(A: Bokh, V: Bokh, lift: int, ff: Vector3, dt: float) -> void:
	if th.ph != 0: return
	var h: float = th.hv; var pr:= 0.0
	if not qt.is_empty():
		pr = float(qt.i) / qt.seq.size() + (float(qt.taps) / qt.need) * 0.3
		if not qt.atk: pr = 0.75 - pr * 0.7
	th.pg = lerpf(th.get("pg", 0.0), pr, 1.0 - exp(-dt * 14.0)); var g: float = th.pg; var o:= sin(th.hc * 5.2) * 0.5 + sin(th.hc * 8.7) * 0.5
	var up:= Vector3.UP * h * (0.05 + 0.13 * g + 0.025 * o) if lift > 0 else Vector3.ZERO; var bk:= -ff * h * (0.03 + 0.1 * g + 0.015 * o)
	if A.fover[1] != null: A.fover[1] += up + bk
	if lift > 0:
		if not th.has("vf0"): th.vf0 = V.foot[0]
		V.fover[0] = (th.vf0 as Vector3) + up + bk
	V.sway.x = lerpf(V.sway.x, (-0.55 - 0.4 * g - 0.06 * o) * h, 1.0 - exp(-dt * 12.0)); V.sway.y = lerpf(V.sway.y, (0.22 * o + (0.25 * g if lift < 0 else 0.0)) * h, 1.0 - exp(-dt * 9.0))
	V.lean_t = 0.16 - 0.22 * g; A.lean_t = 0.62 + 0.05 * o; A.crouch_t = 0.19 - 0.05 * g; A.push = 1.0; V.push = 1.0; A.strain = maxf(A.strain, 0.7); V.strain = maxf(V.strain, 0.7)
func decide() -> void:
	(w[th.v] as Bokh).fover[0] = null; (w[th.v] as Bokh).fover[1] = null
	var A: Bokh = w[th.a]; var V: Bokh = w[th.v]; var ff: Vector3 = th.ff
	var res: String = th.get("res", ""); var cnt:= false; var ok:= false
	if th.has("q"):
		if th.a == 0: ok = res == "win"; cnt = not ok and prac < 0 and rg.randf() < 0.04 + 0.38 * lv + 0.1 * th.rp * (0.4 + lv)
		else: ok = res == "fail" and th.s >= 0.08 and prac < 0; cnt = res == "cnt"
	else: cnt = th.get("cw", false) and th.s < 0.95; ok = not cnt and th.s >= NEED
	if cnt:
		A.fover[1] = null; A.b.toe[1] = null; th.ph = 2; pracok = pracok or (prac >= 0 and PR[prac] == "def")
		tcnt[th.a * 3 + 2] += 1; hs = 0.08; grunt(th.v); say("ХАРИУ МЭХ!", Color(0.55, 1, 0.6) if th.v == 0 else Color(1, 0.6, 0.45), 1.1); V.sv.x += 1.0
		if prac < 0 and not hurt(th.a, pwr(V, A) * (0.36 + (0.16 * lv if th.v == 1 else 0.14 * float(th.get("pf", 0.0))))): resist(th.a); return
		var side: Vector3 = V.left(); var sd: bool = th.k in ["hook", "sweep", "twist"]; var af:= A.f
		release(th.a, func(i: int, p: Vector3) -> Vector3:
			var h:= clampf(p.y / 1.4, 0.0, 1.1)
			return (side * 1.7 * h - ff * 0.5 * h - Vector3.UP * 0.9 * h + (Vector3.UP * 0.9 - side * 0.4 if i in [5, 7, 3] else Vector3.ZERO)) if sd else (af * 2.1 * h - Vector3.UP * 0.9 * h))
	elif ok:
		tcnt[th.a * 3 + 1] += 1; hs = 0.07; grunt(th.a); var pf: float = th.get("pf", 0.4) if th.a == 0 else 0.3 + 0.5 * lv
		var dm:= (0.17 + 0.12 * pf + clampf(th.s - NEED + 0.16, 0.0, 0.4) * 0.35 + (0.15 if th.cb else 0.0)) * (1.22 - 0.45 * V.stam) * pwr(A, V) * (fe("sto") if th.a == 0 else 2.0 - fe("str")) * (1.0 - 0.2 * mini(th.rp, 2)) * (KP - 0.28 * lv if th.a == 0 else KA + 0.34 * lv) * (1.0 + clampf((gt - bt0 - 40.0) * 0.02, 0.0, 1.0))
		if pf >= 0.99 and th.a == 0 and th.s > NEED + 0.2 and rg.randf() < 0.4 - 0.45 * lv: dm = 9.0
		if prac >= 0 or quick or hurt(th.v, dm): th.ph = 1
		else: resist(th.v)
	else:
		if prac < 0: bal[th.a] = maxf(0.06, bal[th.a] - 0.03 - 0.05 * lv * (1.0 if th.a == 0 else 0.0))
		A.fover[1] = null; A.b.toe[1] = null; A.stam = maxf(0.0, A.stam - 0.16); A.sv.x -= 2.6; V.stam = maxf(0.0, V.stam - 0.05)
		c = (A.root + V.root) * 0.5 * Vector3(1, 0, 1); d = (A.root - V.root).length()
		if th.k == "shoot": st = "free"; dT = FREE; ai.g = randf_range(0.8, 1.6); ai0.g = ai.g
		else: st = "grip"; dT = CL + gap()
		say("Мэх орсонгүй" if th.a == 0 else "Мултарлаа!", Color(1, 0.75, 0.5) if th.a == 0 else Color(0.7, 1, 0.7), 0.8); ai.m = maxf(ai.m, 1.2); ai.t = 0.0; ai.p = 1.0
		if prac < 0 and th.a == 1: bal[0] = maxf(0.06, bal[0] - 0.07 * pwr(A, V)); sw[0] += 3.0
		if prac >= 0 and PR[prac] == "def" and res == "esc": prac_next()
func pwr(A: Bokh, V: Bokh) -> float: return pow((0.72 + 0.56 * A.mus) / (0.72 + 0.4 * V.wgt + 0.16 * V.mus), 1.35)
func hurt(i: int, x: float) -> bool: bal[i] -= x; sw[i] += 5.0; return bal[i] <= 0.04
func resist(i: int) -> void:
	if onr == "r" and (forced == "" or th.k == forced) and i == th.v: onr = ""; shots = [gt + 0.03, gt + 0.16, gt + 0.3, gt + 0.44, gt + 0.58, gt + 0.8]
	var S: Bokh = w[i]; var O: Bokh = w[1 - i]; S.stam = maxf(0.05, S.stam - 0.2); th.ph = 3; th.sg = i; th.s3 = th.t; th.lg = 0 if i == th.v else 1
	th.g0 = (S.foot[th.lg] as Vector3); th.o0 = (O.foot[1] as Vector3); th.fa = (w[th.a] as Bokh).f; th.r0 = (w[th.a] as Bokh).root; S.sv.x -= 4.4; S.sv.y += rg.randf_range(-2.0, 2.0); shake = 0.05
	if i == th.v: say("Тэслээ!" if i == 0 else "Тэр тэслээ!", Color(0.7, 1, 0.7) if i == 0 else Color(1, 0.85, 0.5), 0.9)
func stagger(dt: float) -> void:
	var k: float = clampf((th.t - th.s3) / 0.6, 0.0, 1.0); var e:= k * k * (3.0 - 2.0 * k); var S: Bokh = w[th.sg]; var O: Bokh = w[1 - th.sg]; var A: Bokh = w[th.a]; var ff: Vector3 = th.ff
	var to:= S.stance(th.lg) - S.f * 0.1 * (1.0 - k); S.fover[th.lg] = (th.g0 as Vector3).lerp(to, e) + Vector3.UP * (0.2 * sin(k * PI)); S.b.toe[1] = null; O.b.toe[1] = null
	if th.k != "hip" and th.sg == th.v: O.fover[1] = (th.o0 as Vector3).lerp(O.stance(1), e) + Vector3.UP * (0.1 * sin(k * PI))
	S.lean_t = lerpf(0.25, 0.85, e); S.crouch_t = 0.26; O.lean_t = 0.85; O.crouch_t = 0.22; S.strain = maxf(S.strain, 0.8); S.push = 1.0 if k > 0.4 else 0.0; O.push = 1.0 if k < 0.4 else 0.0
	S.root -= S.f * dt * 0.55 * (1.0 - k); O.root += O.f * dt * 0.45 * (1.0 - k)
	if th.k == "hip": A.f = (th.fa as Vector3).rotated(Vector3.UP, -PI * 0.97 * e); A.root = (th.r0 as Vector3).lerp(th.ar, e)
	if not th.has("pl") and k > 0.82: th.pl = true; sfx("step"); puff(to, 7, 0.7); grunt(th.sg, 0.95); shake = 0.04
	if k >= 1.0:
		for q: Bokh in w: q.fover[0] = null; q.fover[1] = null
		c = (S.root + O.root) * 0.5 * Vector3(1, 0, 1); d = (S.root - O.root).length(); cmb ={"who": 1 - int(th.sg), "t": 1.35, "k": th.k}; ai.t = 0.0
		if th.k == "shoot": st = "free"; dT = FREE; ai.g = randf_range(0.8, 1.6); ai0.g = ai.g
		else: st = "grip"; dT = CL + gap(); ai.m = maxf(ai.m, 1.6)
var bow:= 0.0; var sw:= [0.0, 0.0]; var swx:= [0.0, 0.0]
func hats(on: bool) -> void:
	for i in 2: var h: Hat = w[i].b.hat; h.visible = on; h.mix = 1.0; h.rank(rk[i])
func intro() -> void:
	zon = true; reset(); phi = 0.0; dT = 1.62; d = 1.62; w[0].place(-u() * 0.81, u()); w[1].place(u() * 0.81, -u()); for q in w: q.wid = 0.55; q.place(q.root, q.f)
	hats(true); bal = [1.0, 1.0]; qt ={}; zs.place(Vector3(0, 0, -2.6), Vector3(0, 0, 1)); zs.b.visible = true; zs.b.hat.visible = true; st = "intro"; t = 0.0; htk = 1.0
	if not snd.crowd.playing: snd.crowd.play()
	sfx("cheer")
const I1:= 2.5; const I2:= 5.0; const I3:= 8.6
func intro_step(dt: float) -> void:
	if t >= I3: start(); return
	if t > I2 + 1.75: dT = 2.0
	if t > I1 and t - dt <= I1: sfx("cheer")
	zstep(dt)
const EDGE:= Vector3(3.3, 0, -2.9)
var zon:= false; var ep:= 0; var et:= 0.0
func circ(q: Bokh, fat: float) -> Array: return [(q.j[0] + q.j[1] + q.j[8] + q.j[9]) * 0.25, fat]
func nav(Z: Bokh, goal: Vector3, sp: float, face: Vector3, dt: float, ob: Array) -> float:
	var g:= goal - Z.root; g.y = 0.0; var L:= g.length(); var v:= g / maxf(L, 0.001)
	for o in ob:
		var r: Vector3 = (Z.root - (o[0] as Vector3)) * Vector3(1, 0, 1); var m:= r.length(); var R: float = o[1]
		if m < R + 0.24 and L > 0.25 and v.dot(r) < 0.0:
			var n:= r / maxf(m, 0.001); var tn:= Vector3(-n.z, 0, n.x)
			if (tn.dot(v) < 0.0 if absf(tn.dot(v)) > 0.12 else tn.z > 0.0): tn = -tn
			v = v.lerp((tn + n * 0.25).normalized(), clampf(1.0 - (m - R) / 0.24, 0.0, 1.0)).normalized()
	Z.wv = lerpf(Z.wv, minf(sp, L * 4.0), 1.0 - exp(-dt * 6.0)); Z.root += v * Z.wv * dt
	for o in ob:
		var r: Vector3 = (Z.root - (o[0] as Vector3)) * Vector3(1, 0, 1)
		if r.length() < o[1] - 0.02: Z.root += r.normalized() * minf(o[1] - 0.02 - r.length(), 2.5 * dt)
	var fc:= face if L < 0.5 else v; Z.f = Z.f.slerp(fc.normalized() + Vector3(0.001, 0, 0), 1.0 - exp(-dt * 6.0)).normalized()
	return L
func zwalk(goal: Vector3, sp: float, face: Vector3, dt: float) -> float:
	var ob:= []
	for q: Bokh in w:
		if q.rag or q.held: for k in [0, 8, 15, 2, 3, 4, 5, 12, 13]: ob.append([q.j[k], 0.48])
		elif st != "intro" or zs.root.z > -1.5: ob.append(circ(q, 0.74))
	return nav(zs, goal, sp, face, dt, [] if ep == 1 and st == "end" else ob)
func zpos_edge() -> void: zs.place(EDGE, Vector3(-0.75, 0, 0.66)); zs.wv = 0.0
func zstep(dt: float) -> void:
	var Z:= zs; var p0:= Z.root; Z.lean_t = 0.1; Z.crouch_t = 0.05; Z.tight_t = 0.0; Z.wid = 0.62
	var sm:= (Z.j[8] + Z.j[9]) * 0.5; var l:= Z.left(); var lo:= []; for s in 2: lo.append(sm + l * (0.21 if s == 0 else -0.21) + Z.f * 0.33 - Vector3.UP * 0.32)
	if st == "intro" and t < I2 + 2.1:
		var q:= t - I2
		if q < 0.0: Z.root = Vector3(0, 0, -2.6 if q < -0.6 else lerpf(-1.6, -0.42, 1.0 + q / 0.6)); Z.f = Vector3(0, 0, 1)
		var re:= smoothstep(0.2, 0.9, q); var tk:= smoothstep(1.0, 1.9, q)
		for s in 2:
			var k:= 1.0 if s == 0 else -1.0; var B: Bokh = w[1 - s]; var hb:= B.b.head_tf * Vector3(0, 1.775, 0.06)
			Z.hand[s] = (lo[s] as Vector3).lerp(hb - l * k * 0.1, re) if tk <= 0.0 else hb.lerp(lo[s], tk) + Vector3.UP * 0.14 * sin(tk * PI) - l * k * 0.1 * (1.0 - tk); Z.palm[s] = (Vector3.UP * 0.4 + l * k).normalized()
			var h: Hat = B.b.hat; h.mix = 1.0 if tk <= 0.0 else 0.0
			if tk > 0.0: h.tgt = Z.j[Body.WL + s] + (Z.j[Body.PL + s] - Z.j[Body.WL + s]) * 1.1 + Vector3.UP * 0.035 + l * k * 0.06 * (1.0 - tk)
		Z.look_at = Z.j[Body.HD] + Z.f + Vector3.UP * 0.02
	elif st in ["intro", "free", "grip", "throw"] or (st == "fall" and t < 0.7) or (st == "end" and ep == 2 and (lm >= 5 or rs == null)):
		var back:= st == "intro" and Z.root.z > -1.55 and Z.root.x < 1.2
		if back: Z.root.z -= 1.5 * dt; Z.f = Z.f.slerp(Vector3(0.35, 0, 1).normalized(), 1.0 - exp(-dt * 5.0))
		else: zwalk(EDGE if st != "end" else Vector3(EDGE.x * zside, 0, EDGE.z), 1.9, Vector3(-0.75 * signf(Z.root.x + 0.01), 0, 0.66), dt)
		for s in 2: zhold(s, lo[s], l, dt)
		Z.look_at = ((w[0].j[8] + w[1].j[8]) * 0.5 if st != "intro" else Z.j[Body.HD] + Z.f)
	else:
		var two:= st == "end" and ep == 2; var ri:= 1 - winner if two else winner; var W: Bokh = w[ri]; var wi:= 1 - ri; var tt:= lt if two else et; var on:= lm == 4 if two else (ep == 1 and st == "end")
		var g:= (lmeet() if two else meet()) + Vector3(zside * 1.02, 0, -0.06) if st == "end" else Vector3(lerpf(Z.root.x, 0.0, 0.3) if zside < 0.0 else 2.4, 0, -2.2)
		var L:= zwalk(g, 2.7 if not two else 1.7, Vector3(-zside, 0, 0.12), dt); zfar = L; var pu:= smoothstep(0.0, 0.85, tt) if on else 0.0
		var hb:= W.b.head_tf * Vector3(0, 1.765, 0.06); var h: Hat = W.b.hat; var fw:= Z.f * 0.1
		zhold(1 - wi, (lo[1 - wi] as Vector3), l, dt)
		if on:
			var at: Vector3 = (lo[wi] as Vector3).lerp(hb + Vector3.UP * lerpf(0.16, 0.0, smoothstep(0.6, 1.0, tt)), pu); var off:= smoothstep(1.15, 1.5, tt)
			h.mix = smoothstep(0.85, 1.08, tt); h.tgt = at + Vector3.UP * 0.03; if tt > 1.1: given[ri] = true
			Z.hand[wi] = (at - fw + l * (0.1 if wi == 0 else -0.1)).lerp(lo[wi] - Vector3.UP * 0.28 - Z.f * 0.18, off); Z.palm[wi] = (Vector3.UP * 0.4 + Z.f * 0.8).normalized(); Z.lean_t = 0.3 * pu * (1.0 - off)
		else: zhold(wi, lo[wi], l, dt)
		Z.look_at = W.j[Body.HD]
	Z.open = 0.5; Z.feet(dt, (Z.root - p0) / maxf(dt, 0.001)); Z.trunk(dt); Z.limbs(dt); Z.show(dt)
var zside:= 1.0; var zfar:= 9.0
func meet() -> Vector3:
	return lp + Vector3(zside * 1.4, 0, 0.3)
var given:= [false, false]; var lp:= Vector3.ZERO
var rs: Rise = null; var lm:= 0; var lt:= 0.0; var lbow:= 0.0
func lmeet() -> Vector3: return lp + Vector3(-zside * 0.4, 0, -0.95)
func bowpose(W: Bokh, up_: bool, bw: float, dt: float) -> float:
	bw = clampf(bw + (dt * 1.7 if up_ else -dt * 1.8), 0.0, 1.0); var e:= smoothstep(0.0, 1.0, bw)
	W.lean_t = lerpf(0.12, 1.02, e); W.crouch_t = lerpf(0.06, 0.17, e); W.tight_t = 0.0; W.open = 0.6; var l0:= W.left(); var s0:= (W.j[8] + W.j[9]) * 0.5
	for s in 2:
		var k:= 1.0 if s == 0 else -1.0; var kn: Vector3 = W.j[Body.KL + s] + Vector3.UP * 0.085 + W.f * 0.015
		W.hand[s] = (s0 + l0 * k * 0.3 - Vector3.UP * 0.42 + W.f * 0.12).lerp(kn, e); W.palm[s] = (-l0 * k).lerp(Vector3.DOWN * 0.8 - W.f * 0.5, e).normalized()
	W.look_at = W.j[Body.HD] + W.f - Vector3.UP * lerpf(0.12, 0.55, e); return bw
func loser(dt: float) -> void:
	var L: Bokh = w[1 - winner]; lt += dt
	if lm == 0:
		if lt > 0.55 and L.landed: rs = Rise.new(L); L.rag = false; L.held = true; L.b.hat.visible = true; lm = 1; grunt(1 - winner, 0.9)
	elif lm == 1:
		if rs.pose(dt): L.held = false; rs.stand(); L.b.hat.visible = true; lm = 2; lt = 0.0
	elif lm < 5:
		var dd:= nav(L, lmeet(), 1.0, Vector3(zside, 0, 0.15), dt, [circ(w[winner], 0.8)] + ([circ(zs, 0.74)] if lm == 2 else []))
		lbow = bowpose(L, (lm == 2 and dd < 0.22 and ep == 2 and zfar < 0.9) or (lm == 4 and lt < 1.25), lbow, dt)
		if lm == 2 and lbow > 0.85 and zfar < 0.16 and ep == 2: lm = 4; lt = 0.0
		elif lm == 4 and lt > 1.75: lm = 5; lt = 0.0
	else:
		nav(L, Vector3(-zside * 4.3, 0, -3.1), 1.35, Vector3(zside * 0.7, 0, 0.7), dt, [circ(w[winner], 1.15), circ(zs, 0.74)]); lbow = bowpose(L, false, lbow, dt)
func zhold(s: int, p: Vector3, l: Vector3, _dt: float) -> void:
	var Z:= zs; var k:= 1.0 if s == 0 else -1.0; Z.hand[s] = p; Z.palm[s] = (Vector3.UP * 0.4 + l * k).normalized(); var h: Hat = w[1 - s].b.hat
	if given[1 - s]: Z.hand[s] = p - Vector3.UP * 0.28 - Z.f * 0.18; Z.palm[s] = -l * k; return
	h.mix = 0.0; h.tgt = Z.j[Body.WL + s] + (Z.j[Body.PL + s] - Z.j[Body.WL + s]) * 1.1 + Vector3.UP * 0.035
func zdep(V: Bokh) -> float: return pdep(zs, V)
func pdep(Z_: Bokh, V: Bokh) -> float:
	var m:= 0.0
	for x in Bokh.RSEG: for y in Bokh.RSEG: var a: Vector3 = Z_.j[x[0]]; var b2: Vector3 = Z_.j[x[1]]; var c0: Vector3 = V.j[y[0]]; var d2: Vector3 = V.j[y[1]]; var n:= Bokh.near(a, b2, c0, d2); m = maxf(m, x[2] + y[2] - (a.lerp(b2, n.x) - c0.lerp(d2, n.y)).length())
	return m
func skip_give() -> void:
	ep = 2; et = 0.0; given[winner] = true; w[winner].b.hat.mix = 1.0; w[winner].root = meet(); if zfar < 1.6 or zs.root.distance_to(meet()) < 1.4: zs.place(meet() + Vector3(zside * 1.5, 0, -0.9), Vector3(zside, 0, -0.6))
func edone() -> bool: return st == "end" and ep == 2 and (et > (0.5 if zon else 1.6) if simming else et > 4.6 and (not zon or lm >= 5 or et > 8.0))
func nadnext() -> bool: return mode == "nad" and nv.k >= 0 and winner == 0
func prac_next() -> void:
	prac += 1; sfx("cheer")
	if prac >= PR.size(): prac = -1; reset(); st = "menu"; say("Дасгал дууслаа!", Color(1, 0.84, 0.35), 2.5)
	else: start(); say("Сайн байна!", Color(0.6, 1, 0.6), 1.2)
func release(who: int, add: Callable) -> void:
	var q: Bokh = w[who]; winner = 1 - who; th.w = winner; th.rel = true; qt ={}
	q.go_rag(get_process_delta_time() * slow, add)
	if th.v == who:
		var ff: Vector3 = th.ff; var al:= Vector3.UP.cross(ff)
		match th.k:
			"hip": q.tgt = -(w[winner] as Bokh).f
			"sweep": q.tgt = (-al * 0.9 + ff * 0.35).normalized()
			"twist": q.tgt = (ff * 0.85 + al * 0.5).normalized()
			_: q.tgt = ff
	st = "fall"; t = 0.0; zside = 1.0; if zon: zside = 1.0 if (w[winner].root.x - q.j[0].x) >= -0.25 else -1.0
func falling(dt: float) -> void:
	var W: Bokh = w[winner]; var L: Bokh = w[1 - winner]
	W.lean_t = lerpf({"hook": 1.0, "hip": 1.2, "sweep": 0.7, "twist": 0.95, "shoot": 0.8}[th.k], 0.25, clampf((t - 0.25) / 0.6, 0.0, 1.0)); W.crouch_t = 0.2 if t < 0.5 else 0.1
	if th.k == "hook" and th.a == winner and t < 0.22: W.root += (th.ff as Vector3) * dt * 0.5
	if th.k == "hip" and th.a == winner and t < 0.55: W.root -= W.f * dt * 1.1
	if th.has("a1"):
		if t < 0.34 and th.a == winner:
			var k:= t / 0.34; W.fover[1] = (th.a1 as Vector3) * Vector3(1, 0, 1) - (th.al as Vector3) * (0.3 if th.k == "hook" else -0.04) * smoothstep(0.0, 0.5, k) - (th.ff as Vector3) * (0.55 if th.k == "sweep" else 0.22) * smoothstep(0.0, 0.7, k) + Vector3.UP * (0.3 * (1.0 - k))
		else: W.fover[1] = null; th.erase("a1")
	if t > 0.3:
		var aw:= (W.root - (L.j[0] + L.j[1] + L.j[8] + L.j[9]) * 0.25) * Vector3(1, 0, 1)
		if aw.length() < 1.05: W.root += aw.normalized() * dt * 0.75
	if L.landed and not th.get("snd", false):
		th.snd = true; sfx("thud"); sfx("cheer"); hs = 0.09; shake = 0.1; grunt(1 - winner, 0.85); puff((L.j[0] + L.j[8]) * 0.5 * Vector3(1, 0, 1), 30, 1.3)
		say("УНАГАЛАА!" if winner == 0 else "УНАЛАА", Color(1, 0.84, 0.35) if winner == 0 else Color(1, 0.55, 0.42), 1.8)
		score[winner] += 1
		if prac < 0 and winner == 0 and not demo: rew = [150 + 60 * maxi(rk[1], 0), 3 + maxi(rk[1], 0) / 3]; wal[0] += rew[0]; wal[1] += rew[1]; wins += 1; save_look()
		if prac < 0 and (not demo or nadt) and mode == "nad" and nv.k >= 0 and not simming: nad_result(winner == 0)
		if prac < 0 and not demo: save_look(); net_push()
		if prac >= 0 and winner == 0 and th.a == 0:
			if th.k == PR[prac]: pracok = true
			else: say("Энэ удаа: " + NM.get(PR[prac], ""), Color.WHITE, 1.5)
	if t > 1.5:
		if prac >= 0 and pracok: prac_next(); return
		if prac >= 0: start(); return
		NDG.played(); st = "end"; t = 0.0; et = 0.0; ep = 0 if zon and zs.b.visible else 2; lp = (w[1 - winner].j[0] + w[1 - winner].j[8]) * 0.5 * Vector3(1, 0, 1); lm = 0; lt = 0.0; lbow = 0.0; rs = null
		if onr == "z": onr = "rz"; shots = range(12).map(func(x): return gt + 0.62 + x * 0.24)
		if onr == "e": onr = ""; shots = range(24).map(func(x): return gt + 0.3 + x * 0.5)
	if t > 1.4 and not L.landed: bad += 1
func ending(dt: float) -> void:
	var W: Bokh = w[winner]; et += dt
	if zon: loser(dt)
	if ep < 2:
		var g:= meet(); var v0:= g - W.root; if v0.length() > 0.03: W.root += v0.limit_length(1.0) * dt * 1.7
		W.f = W.f.slerp(Vector3(zside, 0, 0.22).normalized(), 1.0 - exp(-dt * 5.0)).normalized()
		bow = bowpose(W, (v0.length() < 0.25 and ep == 0) or (ep == 1 and et < 1.25), bow, dt); var bw:= bow
		if ep == 0 and bw > 0.85 and zfar < 0.16: ep = 1; et = 0.0; sfx("grab")
		elif ep == 0 and et > 7.0:
			if uim == "z": print("LATE side %.0f far %.2f bow %.2f win %d W %s Z %s meet %s" % [zside, zfar, bow, winner, W.root, zs.root, meet()])
			skip_give()
		elif ep == 1 and et > 1.75: ep = 2; et = 0.0; sfx("cheer")
		return
	var away:= (W.root - lp) * Vector3(1, 0, 1); var side:= signf(away.x) if absf(away.x) > 0.05 else 1.0
	var a:= smoothstep(0.5, 1.5, et); var o:= et * 0.55
	var goal:= lp + Vector3(side * (1.55 + 0.22 * sin(o)), 0, 0.35 + 0.3 * cos(o))
	var v:= (goal - W.root); if v.length() > 0.05: W.root += v.limit_length(1.0) * dt * 0.9
	W.f = W.f.slerp(Vector3(-side * 0.25 + sin(o) * 0.5, 0, 1).normalized(), 1.0 - exp(-dt * 3.5)).normalized()
	var fl:= sin(et * 1.9); var fw:= sin(et * 1.9 - 0.75)
	W.lean_t = 0.16 + 0.07 * fl; W.crouch_t = 0.09 - 0.04 * fl; W.sway.y = 0.22 * sin(o * 1.7) * a
	var sm:= (W.j[8] + W.j[9]) * 0.5; var l:= W.left()
	for s in 2:
		var k:= 1.0 if s == 0 else -1.0; var an:= 0.1 + 0.34 * fl
		W.hand[s] = sm + (l * k * lerpf(0.34, W.SW + (W.AU + W.AF - 0.035) * cos(an), a)) + Vector3.UP * lerpf(-0.38, 0.5 * sin(an), a) + W.f * lerpf(0.15, 0.07, a); W.palm[s] = (Vector3.DOWN + W.f * 0.15 + l * k * 0.3 * fw).normalized()
	W.hbend = lerpf(0.55, 0.22, a); W.open = 1.0; W.look_at = W.j[Body.HD] + W.f * 2.0 + Vector3.UP * 0.15 + l * 0.35 * sin(o * 1.7) * a
func camera(dt: float) -> void:
	var mid: Vector3 = (w[0].j[8] + w[0].j[9] + w[1].j[8] + w[1].j[9] + w[0].j[0] + w[1].j[0]) / 6.0
	var dist:= 5.2; var yaw:= 0.0; var hy:= 1.25; var ty:= 0.92
	if st == "end" and zon: mid = w[winner].root * 0.62 + lp * 0.38 + Vector3.UP
	if st == "end" and ep < 2: mid = (w[winner].j[0] + w[winner].j[8] + zs.j[0] + zs.j[8]) * 0.25 if zfar < 1.5 else (w[winner].j[0] + w[winner].j[8]) * 0.5
	if st == "end" and ep < 2 and zon: mid.x = lerpf(mid.x, lp.x, 0.36)
	match st:
		"grip": dist = 4.3
		"throw": dist = 3.8; yaw = 0.1
		"fall": dist = 3.7; yaw = 0.28; hy = 1.05; ty = 0.62
		"end":
			dist = 4.9; yaw = 0.12; ty = 0.85
			if ep < 2: dist = 4.7; yaw = 0.0; ty = 0.92
			if onr == "rz": dist = 3.0; mid = lp
		"menu": dist = 4.9
		"intro": dist = 4.0; hy = 1.35; ty = 1.12
	var tg:= Vector3(mid.x, ty, mid.z * 0.8)
	var a:= 1.0 - exp(-dt * 3.2)
	ct = ct.lerp(tg, a); cp = cp.lerp(tg * Vector3(1, 0, 1) + Vector3(sin(yaw) * dist, hy, cos(yaw) * dist), a); shake = lerpf(shake, 0.0, 1.0 - exp(-dt * 7.0))
	if st == "menu" and not simming: ct = Vector3(-0.1, 0.98 * w[0].sc, 0); cp = Vector3(-0.1, 1.12, 4.0)
	if st == "gym":
		var gp: Vector3 = w[0].root; ct = Vector3(gp.x * 0.75, 1.02 if gk != "sto" else 1.22, gp.z * 0.5); cp = ct + Vector3(0, 0.28, 4.7 if gk != "sto" else 5.3); if gk == "str": cp.z = 4.2; ct.y = 0.85
		if gk == "jump": ct.y = 1.3; cp = ct + Vector3(0, 0.15, 5.9)
	if st == "make":
		mkz = lerpf(mkz, 0.0 if mkt == 0 and not shop else 0.5 if shop and mkt == 0 else 0.0 if shop else 1.0, a); var hy_: float = lerpf(0.98, 1.6, mkz) * w[0].sc; var ds:= lerpf(4.3, 1.55, mkz)
		if shop and mkt > 0: hy_ = lerpf(hy_, 0.92 if mkt == 1 else 0.38, 1.0) * w[0].sc; ds = 2.6 if mkt == 1 else 2.2
		ct = Vector3(ds * 0.19, hy_, 0); cp = Vector3(ds * 0.19, hy_ + 0.06, ds)
	if st == "intro" and t < I2:
		var q:= 1 if t < I1 else 0; var B: Bokh = w[q]; var e:= fmod(t, I1) / I1; var hd:= B.b.head_tf * Vector3(0, 1.72, 0.06); var sg:= 1.0 if q == 0 else -1.0
		ct = hd + Vector3(0, -0.015, 0) - Vector3(0.62, 0, -0.78 * sg) * 0.22; cp = hd + Vector3(sg * lerpf(1.14, 1.04, e), lerpf(0.05, 0.09, e), lerpf(1.03, 0.87, e))
	elif st == "intro" and t - dt < I2 + 0.02: ct = tg; cp = Vector3(tg.x, hy, dist + tg.z)
	var p:= cp + Vector3(sin(gt * 71.0), cos(gt * 63.0), 0) * shake
	var z:= (p - ct).normalized(); var x:= Vector3.UP.cross(z).normalized(); var y:= z.cross(x)
	var s:= get_viewport().get_visible_rect().size
	if s.x < s.y: cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.global_transform = Transform3D(Basis(y, -x, z), p)
	else: cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.global_transform = Transform3D(Basis(x, y, z), p)
func fx(dt: float) -> void:
	ring.visible = st == "grip"
	if st == "grip":
		var V: Bokh = w[1]; var s:= 1.0 if hotT.get(sel_kind(), 0.0) > 0.0 else clampf(chancek(0, sel_kind()) / NEED, 0.0, 0.98)
		ring.position = Vector3(V.root.x, 0.012, V.root.z); ringm.albedo_color = Color(0.3, 0.85, 1.0, 0.25).lerp(Color(1, 0.78, 0.1, 0.95), s * s) if s < 1.0 else Color(1, 0.62 + 0.3 * sin(gt * 18.0), 0.1, 1.0)
	var mm:= dustmi.multimesh; var k:= 0
	for q in dust: q[2] += dt; q[0] += q[1] * dt; q[1] *= exp(-dt * 2.2)
	dust = dust.filter(func(q): return q[2] < q[3])
	for q in dust:
		var f: float = q[2] / q[3]; mm.set_instance_transform(k, Transform3D(Basis().scaled(Vector3.ONE * (0.18 + f * 0.65)), q[0])); mm.set_instance_color(k, Color(0.8, 0.64, 0.44, 0.42 * (1.0 - f))); k += 1
	mm.visible_instance_count = k
func hud(dt: float) -> void:
	for i in 2: sw[i] += (-swx[i] * 60.0 - sw[i] * 3.2 + sin(gt * 2.1 + i * 2.0) * 1.6 + (w[i] as Bokh).sv.x * 6.0) * dt; sw[i] = clampf(sw[i], -9.0, 9.0); swx[i] = clampf(swx[i] + sw[i] * dt, -0.9, 0.9)
func perf(rd: float) -> void:
	fpst += rd; fpsn += 1
	if fpst > 2.0:
		var f:= fpsn / fpst; fpst = 0.0; fpsn = 0; ui.fps = f
		if f < 48.0 and q3 > 0.62 and shots.is_empty(): q3 -= 0.13; NDG.sharp(q3)
func check() -> void:
	for i in 2:
		var key: String = st + ("_win" if i == winner else "_lose") if st in ["fall", "end"] else st; var z: Array = ang.get(key, [0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0, 0, 0, 0, 0.0]); var L: Array = w[i].b.lim; z[0] += 1
		for q in 6: z[1 + q] = maxf(z[1 + q], L[q])
		z[7] += 1 if L[0] > 35.0 else 0; z[8] += 1 if L[5] > 95.0 else 0; z[9] += 1 if L[1] > 60.0 else 0; z[10] += 1 if L[2] > 60.0 else 0; ang[key] = z
	if st in ["grip", "throw"]:
		for i in 2: var hp_:= Bokh.head_pen(w[i], w[1 - i]); var hk:= "head_" + st; var z: Array = pen.get(hk, [0.0, 0, 0]); pen[hk] = [maxf(z[0], hp_), z[1] + (1 if hp_ > 0.03 else 0), z[2] + 1]
	if st in ["fall", "end"]:
		var z: Array = w[1 - winner].fold(); fo[0] += 1; fo[1] += 1 if z[0] < 65.0 else 0; fo[2] += 1 if z[1] > 60.0 else 0; fo[3] += 1 if z[2] > 0.03 else 0; fo[4] = minf(fo[4], z[0]); fo[5] = maxf(fo[5], z[2])
		var Lz: Bokh = w[1 - winner]
		if Lz.landed and (Lz.j[4].y + Lz.j[5].y) * 0.5 > (Lz.j[8].y + Lz.j[9].y) * 0.5 + 0.55: up_[th.k] = up_.get(th.k, 0) + 1
		tot[th.k] = tot.get(th.k, 0) + 1
	if st in ["grip", "throw", "fall"]:
		var z:= Bokh.depth(w[0], w[1]); var key: String = st + ("_" + th.k if st != "grip" else ""); var o: Array = pen.get(key, [0.0, 0, 0]); pen[key] = [maxf(o[0], z), o[1] + (1 if z > 0.03 else 0), o[2] + 1]
	for q: Bokh in w:
		for v in q.j:
			if not v.is_finite(): bad += 1000; printerr("NaN ", st)
			if v.y < -0.02 or v.length() > 8.0: bad += 1
func snap() -> void:
	var s = shots.pop_front(); await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_%05.2f.png" % [outp, s]); print("%.2f %s %s sway %.2f %.2f" % [s, st, th.get("k", ""), w[0].sway.x, w[1].sway.x])
	if shots.is_empty(): print("bad=", bad); get_tree().quit()
func sim() -> void:
	await get_tree().process_frame; set_process(false)
	if uim == "prac":
		act("go"); st = "menu"; act("prac"); var el:= 0.0; var last:= -2; var cd:= 0.0
		while prac >= 0 and el < 200.0:
			var sl:= 1.0 if qt.is_empty() else 0.32; el += 1.0 / 60.0; t += sl / 60.0; gt += 1.0 / 60.0; cd -= 1.0 / 60.0
			if prac != last: print("step ", PR[prac], " at %.1f" % el); last = prac
			var k: String = PR[prac]; jv = Vector2.ZERO
			if st == "free":
				jv = Vector2(1, 0) if d > (1.5 if k == "shoot" else 1.2) else Vector2.ZERO
				if cd < 0.0 and d < (1.7 if k == "shoot" else 1.3): act("shoot" if k == "shoot" else "grip"); cd = 0.4
			elif st == "grip" and k != "def":
				jv ={"hook": Vector2(1, 0), "hip": Vector2(-1, 0), "sweep": Vector2(0, 1), "twist": Vector2(0, -1), "shoot": Vector2(0, 0)}[k]
				if k == "shoot": act("break")
				elif cd < 0.0 and hotT[k] > 0.0: act("throw"); cd = 0.5
			inp = jv.x; q_auto(0.9, 0.5); q_step(1.0 / 60.0)
			for q in w: q.pj.assign(q.j)
			step(sl / 60.0); for q in w: q.show(1.0 / 60.0)
		print("prac end ", prac, " st ", st, " %.1f s bad %d" % [el, bad]); get_tree().quit(); return
	if uim == "z":
		demo = true; var mx:={}; var tm:= []; var sides:= [0, 0]; var late:= 0; var tm2:= []; const dt_:= 0.001; var jmp:= 0.0
		for g in 14:
			if lkarg != "": var gg:= RandomNumberGenerator.new(); gg.seed = int(lkarg) * 1000 + g; look = rndlook(gg); obn = int(lkarg) * 1000 + g; dress()
			intro(); var el:= 0.0
			while not (st == "end" and ep == 2 and lm == 5 and lt > 4.0) and el < 100.0:
				el += 1.0 / 60.0; t += 1.0 / 60.0; gt += 1.0 / 60.0; for q in w: q.pj.assign(q.j)
				var e0:= ep; step(1.0 / 60.0); for q in w: q.show(1.0 / 60.0)
				if st == "end" and e0 == 1 and ep == 2: tm.append(snappedf(t, 0.1)); sides[0 if zside > 0.0 else 1] += 1
				if st == "end" and e0 == 0 and ep == 2: late += 1
				if st == "end" and lm == 5 and lt <= dt_: tm2.append(snappedf(t, 0.1))
				if st == "end":
					var z2:= pdep(w[0], w[1]); var o2: Array = mx.get("wrestlers%d" % lm, [0.0, 0, 0]); mx["wrestlers%d" % lm] = [maxf(o2[0], z2), o2[1] + (1 if z2 > 0.03 else 0), o2[2] + 1]
				if st == "end" and lm == 1: for n in Body.N: jmp = maxf(jmp, (w[1 - winner].j[n] - w[1 - winner].pj[n]).length() * 60.0)
				for q in w:
					var z:= zdep(q); if z > 0.06 and st == "intro" and randf() < 0.02: print("ov t %.2f z %.2f zsz %.2f" % [t, z, zs.root.z])
					var key: String = st + (str(ep) if st == "end" else ("_take" if st == "intro" and t < I2 + 2.1 else "")); var o: Array = mx.get(key, [0.0, 0, 0]); mx[key] = [maxf(o[0], z), o[1] + (1 if z > 0.03 else 0), o[2] + 1]
		print("give done at ", tm, " sides ", sides, " loser hat at ", tm2, " rise max speed %.1f" % jmp, " late ", late, " bad ", bad)
		for k in mx: print("zs overlap ", k, " max %.3f >3cm %.1f%%" % [mx[k][0], 100.0 * mx[k][1] / mx[k][2]])
		get_tree().quit(); return
	for mode in (["ai"] if quick else Array(modes.split(","))):
		var win:= [0, 0]; var tm:= 0.0; var kinds:={}; var b0:= bad; var stuck:= 0; var n:= simn
		demo = mode == "ai"; tq = 0; tcnt = [0, 0, 0, 0, 0, 0]; var fail:= 0; var cnt:= 0
		for g in n:
			obn = g; dress()
			if lkarg != "": var gg:= RandomNumberGenerator.new(); gg.seed = int(lkarg) * 1000 + g; look = rndlook(gg); obn = int(lkarg) * 1000 + g; dress(); if g < 2: print("look ", look, olook, " gap %.3f" % gap())
			start()
			if quick: ai0.m = -1.0; ai0.g = 0.1
			ending_sim = false; var el:= 0.0; var cd:= 0.0; var react:= -1.0; var last:= ""
			while st != "end" and el < 90.0:
				el += 1.0 / 60.0; var sl:= 1.0 if qt.is_empty() else 0.32; t += sl / 60.0; gt += 1.0 / 60.0; cd -= 1.0 / 60.0
				if mode == "good":
					inp = (1.0 if d > 1.2 else 0.0) if st == "free" else (-1.0 if w[1].push > 0.2 else 1.0) if w[0].stam > 0.3 else 0.0
					if st == "free" and cd < 0.0: act("grip"); cd = 0.3
					jv = Vector2.ZERO
					if st == "free" and d < 1.6 and randf() < 0.004: act("shoot")
					if st == "grip" and gript < 0.1: cd = randf_range(0.5, 1.6)
					if st == "grip" and chance(0) > NEED and cd < 0.0: act("throw"); cd = 1.8
					q_auto(1.0 - 0.42 * exp(-(q_lim() - 0.35) * 2.4) if not qt.is_empty() else 0.0, 0.4)
				elif mode == "mash":
					if cd < 0.0: act(["grip", "throw", "throw"].pick_random()); cd = 0.25; inp = [-1.0, 1.0, 1.0].pick_random(); jv = Vector2(inp, [-1.0, 0.0, 1.0].pick_random())
					q_auto(0.5, 0.2)
				elif mode == "idle": inp = 0.0; if st == "free" and cd < 0.0: cd = 1.0
				last = st
				if not demo: q_step(1.0 / 60.0)
				for q in w: q.pj.assign(q.j)
				step(sl / 60.0)
				for q in w: q.show(1.0 / 60.0)
			if st == "end":
				var X: Bokh = w[1 - winner]; var kk_: String = th.k + ("_c" if th.a != winner else ""); var z_: Array = fup.get(kk_, [0, 0]); z_[1] += 1; z_[0] += 1 if (X.j[0] - X.j[1] + X.j[8] - X.j[9]).cross(X.j[8] + X.j[9] - X.j[0] - X.j[1]).y > 0.0 else 0; fup[kk_] = z_
			for e_ in 90 if st == "end" else 0:
				t += 1.0 / 60.0; gt += 1.0 / 60.0; step(1.0 / 60.0); for q in w: q.show(1.0 / 60.0)
			if st != "end":
				stuck += 1
				if stuck == 1: print("stuck: ", st, " d %.2f dT %.2f need %.2f ch %.2f sway %.2f stam %.2f %.2f ai " % [d, dT, NEED, chance(1), w[0].sway.x, w[0].stam, w[1].stam], ai)
			else: win[winner] += 1; tm += el; var kk: String = th.k + ("_c" if th.a != winner else ""); kinds[kk] = kinds.get(kk, 0) + 1
			if st == "end" and not w[1 - winner].landed: fail += 1
		print(mode, " T ", tcnt, " wins ", win, " avg s %.1f" % (tm / maxi(1, n - stuck)), " ", kinds, " tech/bout %.1f" % (float(tq) / n), " stuck ", stuck, " noland ", fail, " bad ", bad - b0)
	print("fold: thigh<65deg %.1f%%, neck>60deg %.1f%%, self overlap>3cm %.1f%%, min angle %.0f, max self %.3f" % [100.0 * fo[1] / fo[0], 100.0 * fo[2] / fo[0], 100.0 * fo[3] / fo[0], fo[4], fo[5]])
	print("fold face-up at end: ", fup)
	print("fold pairs ", Bokh.why)
	for k in ang: var z: Array = ang[k]; print("angle %-10s arm back max %.0f (>35: %.1f%%)  elbow fwd %.1f%%  wrist>60 %.1f%%  ankle>60 %.1f%%  neck max %.0f" % [k, z[1], 100.0 * z[7] / z[0], 100.0 * z[8] / z[0], 100.0 * z[9] / z[0], 100.0 * z[10] / z[0], z[4]])
	for k in tot: print("legs up after landing ", k, " %.1f%%" % (100.0 * up_.get(k, 0) / tot[k]))
	for k in pen: print("overlap ", k, " max %.3f m, >3cm %.1f%%" % [pen[k][0], 100.0 * pen[k][1] / pen[k][2]])
	get_tree().quit()
var nadt:= false; var careert:= false; var simming:= false; var tcnt:= [0, 0, 0, 0, 0, 0]; var simn:= 12; var tq:= 0; var ending_sim:= false; var modes:= "ai,good,mash,idle"
var bt0:= 0.0
var touch:={}
func lpt(p: Vector2) -> Vector2:
	var s:= get_viewport().get_visible_rect().size
	return (Vector2(p.y, s.x - p.x) if s.x < s.y else p) - Vector2(ui.SL, 0)
func swipe_dir(v: Vector2) -> int:
	if absf(v.x) >= absf(v.y): return 0 if v.x > 0.0 else 2
	return 1 if v.y < 0.0 else 3
func _input(e: InputEvent) -> void:
	if st == "gym" and e is InputEventScreenTouch and not e.pressed: ghold = false
	if st == "make" and (e is InputEventScreenTouch or e is InputEventScreenDrag):
		var p:= lpt(e.position); var q: Vector2 = p / ui.k
		if e is InputEventScreenTouch and not e.pressed: touch.erase(e.index); return
		if e is InputEventScreenTouch:
			var i: int = ui.slider(q)
			if i >= 0: touch[e.index] = ["s", i]; mk_set(i, ui.sval(q)); return
			var k: String = ui.hit(p); if k != "": ui.pop[k] = 1.0; act(k); return
			touch[e.index] = ["r", p]
		else:
			var o: Array = touch.get(e.index, [""])
			if o[0] == "s": mk_set(o[1], ui.sval(q))
			elif o[0] == "r": mky += (p.x - o[1].x) / ui.k * 0.012; touch[e.index] = ["r", p]
		return
	if e is InputEventScreenTouch:
		var p:= lpt(e.position)
		if e.pressed:
			if st == "intro":
				if t > 0.4: start()
				return
			if st == "end" and ep < 2: if t > 0.3: skip_give(); return
			if st == "end" and not edone(): if et > 0.8: et = 9.0; return
			if not qt.is_empty() and p.x > ui.S.x * 0.42: touch[e.index] = ["q", p]; q_in("tap"); return
			var k: String = ui.hit(p)
			if k != "": ui.pop[k] = 1.0; touch[e.index] = ["b", p]; act(k)
			elif p.x < ui.S.x * 0.45 and st in ["free", "grip", "throw", "fall"]: touch[e.index] = ["j", p]; joy(p)
		else:
			if touch.get(e.index, [""])[0] == "j": jv = Vector2.ZERO
			touch.erase(e.index)
	elif e is InputEventScreenDrag:
		var o: Array = touch.get(e.index, [""]); var p:= lpt(e.position)
		if o[0] == "j": joy(p)
		elif o[0] == "q" and (p - o[1]).length() > 30.0 * ui.k: q_in("swipe", swipe_dir(p - o[1])); touch[e.index] = ["x", p]
	elif e is InputEventKey and not e.echo:
		var kv: Vector2 ={KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT, KEY_UP: Vector2.DOWN, KEY_DOWN: Vector2.UP, KEY_A: Vector2.LEFT, KEY_D: Vector2.RIGHT, KEY_W: Vector2.DOWN, KEY_S: Vector2.UP}.get(e.physical_keycode, Vector2.ZERO)
		if kv != Vector2.ZERO:
			if e.pressed and not qt.is_empty(): q_in("swipe", swipe_dir(Vector2(kv.x, -kv.y)))
			else: jv = (jv + kv * (1.0 if e.pressed else -1.0)).clamp(-Vector2.ONE, Vector2.ONE)
		elif e.pressed:
			if not qt.is_empty(): q_in("tap")
			else: act({KEY_J: "grip", KEY_K: "throw", KEY_SPACE: "throw", KEY_L: "break", KEY_H: "shoot", KEY_ENTER: "again" if st == "end" else "go", KEY_P: "prac"}.get(e.physical_keycode, "x"))
	inp = 0.0 if absf(jv.x) < 0.15 or absf(jv.x) < absf(jv.y) * 0.5 else jv.x
func joy(p: Vector2) -> void:
	var v: Vector2 = (p - ui.JC * ui.k) / (ui.JR * ui.k); v = v.limit_length(1.0); jv = Vector2(v.x, -v.y) if v.length() > 0.12 else Vector2.ZERO
var showc:= ""
var up_:={}; var tot:={}
var ang:={}; var fup:={}
var fo:= [0, 0, 0, 0, 180.0, 0.0]
func turn() -> void:
	set_process(false); ui.visible = false
	if showc.begins_with("ic_"):
		var q: Bokh = w[0]
		for n in get_children(): if n is Node3D and not (n is DirectionalLight3D) and n != q.b: n.visible = false
		for n in get_children(): if n is WorldEnvironment: n.environment.background_color = Color.WHITE if showc.ends_with("w") else Color.BLACK; n.environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
		var kd:= showc.substr(3).trim_suffix("w").trim_suffix("b"); bodyset(look, [9, 11, 18]); q.b.wear(look); q.resize(); q.b.outfit(0, 1, 0); q.b.hat.visible = false
		var F:= Vector3(0.55, 0, 0.84).normalized() if kd != "stretch" else Vector3(0, 0, 1); if kd in ["flex", "cloth"]: F = Vector3(0, 0, 1)
		if kd == "run": F = Vector3(0.92, 0, 0.39)
		var D: Dictionary ={"run": Gym.run(0.9, 1.0), "jump": Gym.jump(0.0, 0.3), "stretch": Gym.stretch(1.0), "stone": Gym.stone(1.0), "flex": Gym.flex(), "cloth": Gym.flex()}[kd]
		if kd == "cloth": D.W = [Vector3(0.05, 1.02, 0.44), Vector3(0.05, 1.02, -0.44)]; D.erase("h"); D.e = Vector3(-0.3, 0, 1)
		for z in 30: Gym.put(q, Vector3.ZERO, F, D); q.b.open = D.get("o", 0.5); q.b.j.assign(q.j); q.b.pose()
		if kd == "stone": var sm:= mkstone(); sm.position = F * 0.06 * q.sc + Vector3.UP * (Gym.stone_y(1.0) + 0.1) * q.sc; sm.scale *= 1.25; sm.visible = true
		var gm:= StandardMaterial3D.new(); gm.albedo_color = Color(1.0, 0.72, 0.22); gm.metallic = 0.35; gm.roughness = 0.32; gm.metallic_specular = 0.8; gm.rim_enabled = true; gm.rim = 0.7; gm.rim_tint = 0.5
		for n in q.b.get_children():
			if not (n is MeshInstance3D): continue
			if kd == "cloth": n.visible = n.name in ["jacket", "jacket_pipe", "brief", "brief_pipe"]
			else:
				n.material_override = gm
				if n.name == "rope": n.visible = false
		if kd == "stone": stn.material_override = gm
		var bx: Array ={"run": [0.92, 1.98], "jump": [1.3, 2.35], "stretch": [0.68, 1.62], "stone": [1.22, 2.55], "flex": [1.5, 1.02], "cloth": [1.17, 1.12]}[kd]
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = bx[1]; cam.global_position = Vector3(0, bx[0] + 0.25, 5.0); cam.look_at(Vector3(0, bx[0], 0))
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(outp); get_tree().quit(); return
	if showc.begins_with("hat"):
		for n in get_children(): if n is Node3D and not (n is DirectionalLight3D): n.visible = false
		var h:= Hat.new(); add_child(h); h.setup(Color.RED, true); h.rank([-1, 0, 2, 8][int(showc[3])]); h.get_node("badge").visible = false; h.get_node("tail").visible = false
		for n in get_children(): if n is WorldEnvironment: n.environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; n.environment.background_color = Color.WHITE if showc[4] == "w" else Color.BLACK
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 0.32; cam.global_position = Vector3(0, 1.93, 2.0); cam.look_at(Vector3(0, 1.865, 0.05))
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(outp); get_tree().quit(); return
	if showc.begins_with("zas"):
		for i in 2: w[i].b.visible = false
		zs.b.visible = true; zs.b.hat.visible = true; zs.b.position = Vector3.ZERO; zs.b.j.assign(Body.REST); zs.b.palm = Body.PALM.duplicate(); zs.b.pose(); var an:= deg_to_rad(float(showc.substr(3)))
		cam.global_position = Vector3(sin(an) * 1.5, 1.62, cos(an) * 1.5); cam.look_at(Vector3(0, 1.5, 0))
		for i in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(outp); get_tree().quit(); return
	if showc.begins_with("hv"):
		var q:= showc.substr(2).split_floats(","); w[1].b.visible = false; zs.b.visible = false; var B: Body = w[0].b; B.hat.visible = true; B.hat.rank(int(q[0])); B.position = Vector3.ZERO; B.j.assign(Body.REST); B.palm = Body.PALM.duplicate(); B.pose(); B.hat.last = Vector3.ZERO; B.hat.follow(B.head_tf); var an:= deg_to_rad(q[1])
		cam.global_position = Vector3(sin(an) * 1.25, 1.8, cos(an) * 1.25); cam.look_at(Vector3(0, 1.72, 0))
		for i in 5: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(outp); get_tree().quit(); return
	for i in 2: w[i].b.j.assign(Body.REST); w[i].b.palm = Body.PALM.duplicate(); w[i].b.pose()
	w[0].b.position = Vector3(-0.62, 0, 0); w[1].b.position = Vector3(0.62, 0, 0); w[1].b.rotation.y = PI * 0.82; w[0].b.rotation.y = 0.35
	for i in 2: w[i].b.hat.visible = true; w[i].b.hat.rank([12, 9][i]); w[i].b.pose()
	var f:= showc == "face"; cam.global_position = Vector3(-0.35, 1.68, 1.15) if f else Vector3(0, 1.15, 4.0); cam.look_at(Vector3(-0.6, 1.62, 0) if f else Vector3(0, 0.95, 0))
	for i in 5: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(outp); get_tree().quit()
func taps(x: String) -> void:
	await get_tree().create_timer(0.5).timeout
	for q in x.split("_"):
		var z:= q.split_floats(","); var p: Vector2 = Vector2(z[0], z[1]) * ui.k
		for pr in [true, false]: var e:= InputEventScreenTouch.new(); e.position = p; e.pressed = pr; e.index = 0; Input.parse_input_event(e)
		await get_tree().create_timer(0.4).timeout; print("tap ", q, " st ", st, " mkt ", mkt, " pick ", pick, " hit ", ui.hit(p), " scr ", scr, " shop ", shop, " mset ", mset, " gym ", gk, gph, " %.1f" % gv, " fm ", fm, " pb ", pb, " wal ", wal, " fc ", fcost())
func career() -> void:
	rk = [-1, -1]; pb = [0, 0, 0]; wal = [0, 0]
	for z in 14:
		var k:= 2 if rk[0] >= 2 and z > 3 else 1 if rk[0] >= 0 and z > 0 else 0; nad_go(k); var ops:= []
		while nv.k >= 0: rew = [0, 0]; nad_prep(); ops.append(rk[1]); nad_result(z != 5 or nv.r < 7); while pleft() > 0: var i:= randi() % 3; if pb[i] < PMAX: pb[i] += 1
		print(ND[k].n, " opp ", ops, " -> ", rname(rk[0]), " | ", nres, " pb ", pb, " ", cm({"h": 1.15 * pb[0] / 20.0, "w": pb[1] / 20.0, "m": pb[2] / 20.0}, 0.0), " top ", top3, " wal ", wal)
	get_tree().quit()
var stn: MeshInstance3D = null
func mkstone() -> MeshInstance3D:
	if stn != null: return stn
	var sp:= SphereMesh.new(); sp.radius = 0.5; sp.height = 1.0; sp.radial_segments = 14; sp.rings = 8; var a:= sp.get_mesh_arrays(); var P: PackedVector3Array = a[0]
	var nz:= FastNoiseLite.new(); nz.seed = 4; nz.frequency = 1.3
	for i in P.size(): P[i] *= 1.0 + nz.get_noise_3dv(P[i]) * 0.55
	a[0] = P; var am:= ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var sf:= SurfaceTool.new(); sf.create_from(am, 0); sf.deindex(); sf.generate_normals(); stn = MeshInstance3D.new(); stn.mesh = sf.commit()
	var mt:= StandardMaterial3D.new(); mt.albedo_color = Color(0.46, 0.44, 0.41); mt.albedo_texture = Body.tx("dirt"); mt.uv1_scale = Vector3(2, 2, 2); mt.roughness = 0.9; stn.material_override = mt; stn.scale = Vector3(0.4, 0.32, 0.46); add_child(stn); stn.visible = false; return stn
func nd_title() -> String: return rname(rk[0])
