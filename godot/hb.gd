class_name HB
# The fight of heroes, turn after turn: chapters, tribe raids and the 3v3 arena. Same rules as the current game (index.html btStep, turnSched,
# castSkill, arPlan; hf/lb/bs.js for the chiefs). No pictures here: h_host.gd draws `U` and takes numbers (dm), effects (fx) and news (feed).
class Un:
	var side := 0; var id := ""; var nm := ""; var type := "cav"; var cls := "cav"; var pic := ""; var el := ""; var lv := 1; var star := 0; var z := 1.0
	var x := 0.0; var y := 0.0; var hx := 0.0; var hy := 0.0; var fd := 1; var mv := false
	var hp := 1.0; var mx := 1.0; var atk := 1.0; var cd := 0.0; var dcd := 1.0; var spd := 170.0; var hq := 1.0
	var en := 1; var ep := 30.0; var cdn := [0, 0, 0, 0]; var skc := 0.0; var ski := 0; var last := -99.0; var qa := false; var xt := 0
	var s := {}; var dots := []; var stun := false; var rv := false; var rvu := false; var pas := 0  # s[k] = [how strong, until when]
	var go := ""; var tg: Un; var gt := 0.0; var did := 0
	var hurt := 0.0; var hit := 0.0; var at := 0.0; var dead := -1.0; var dd := 0.0; var tk := 0.0
	var boss := false; var b := {}
const TMUL := 2.1; const BEAT := {archer = "heavy", heavy = "cav", cav = "archer"}; const ELW := {water = "fire", fire = "wind", wind = "water"}
const SKB := [0, 7, 18, 32, 51, 72, 98]; const COST := [2, 3, 4, 5]; const UNL := [1, 5, 10, 20]
const ARDEF := {heavy = 54.0, cav = 28.0, foot = 28.0, archer = 14.0, support = 18.0}; const ARDOD := {heavy = 0.02, cav = 0.08, foot = 0.05, archer = 0.10, support = 0.05}; const ARCRIT := {heavy = 0.07, cav = 0.12, foot = 0.10, archer = 0.15, support = 0.08}
const ARCOST := [0, 20, 30, 45]; const ARCD := [1, 2, 3, 4]; const REST := 50.0; const ARTS := 4.0; const BT := {archer = [0.8, 1.1, 1.3, 22], cav = [1.0, 1.0, 0.9, 46], heavy = [1.7, 0.9, 1.3, 26], foot = [1.1, 0.9, 1.0, 28]}
var U: Array[Un] = []; var t := 0.0; var ar := false; var ts := 0; var tq := 0.0; var manual := false; var pick: Un; var gw := 0.0
var over := false; var won := false; var wait := true; var tmax := 150.0; var p0 := 1.0; var e0 := 1.0; var healb := -1.0; var healt := 0.0; var shake := 0.0; var endt := -1.0
var dm := []; var fx := []; var feed := []; var later := []; var D := {}; var round_ := 1; var been := {}; var slow := 0.0
var bt := 0.0; var bk := 0; var bi := -1; var hard := false; var pw := 0.0; var cut := {}; var theme := {}  # chief: next skill, which chapter, how hard he hits

# ---- who fights
func hero(id: String, p: float, side: int, mul: Array, lv: int, star: int, sl: Array) -> Un:
	var u := Un.new(); u.side = side; u.id = id; u.nm = HS.H[id].n.split(" ")[0]; u.type = HS.H[id].t; u.cls = D.cls[id]; u.pic = id; u.lv = lv; u.star = star; u.el = D.el[id]; u.b.sl = sl; var d: Array = BT[u.type]
	if ar: var sh: float = {heavy = 0.65, cav = 0.5, archer = 0.35, support = 0.45}.get(u.cls, 0.5); p *= D.rka.get(id, 1.0); u.mx = 28 * sh * p * 2 * mul[1]; u.atk = (1 - sh) * p * mul[0]
	else: var k: Dictionary = D.rkh.get(id, {}); u.mx = p * 14 * d[0] * mul[1] * k.get("h", 1.0); u.atk = p * 0.5 * d[1] * mul[0] * k.get("a", 1.0); u.hq = k.get("q", 1.0)
	_body(u, d); u.skc = 3 + randf() * 3; U.append(u); return u
func _body(u: Un, d: Array) -> void: u.hp = u.mx; u.dcd = d[2]; u.spd = maxf(170, d[3] * 5.5); u.cd = randf() * u.dcd
func soldiers(p: float, n: int, g: String, mixn: int) -> void:
	var mix: Array = [["heavy", "archer", "cav"], ["cav", "foot", "archer"], ["foot", "heavy", "cav", "archer"]][mixn % 3]; var ep := p / n
	for k in n:
		var u := Un.new(); u.side = 1; u.type = mix[k % mix.size()]; u.cls = u.type; var d: Array = BT[u.type]; u.nm = {archer = "Харваач", cav = "Дайчин", heavy = "Хуягт", foot = "Явган"}[u.type]
		u.mx = ep * 14 * d[0] * 0.95; u.atk = ep * 0.5 * d[1] * 0.95; u.pic = "e_" + g + ("a" if u.type == "archer" else "s" if u.type == "foot" and k % 2 else "f"); u.el = ["fire", "water", "wind"][randi() % 3]; _body(u, d); U.append(u)
func chief(ci: int, h: bool, name: String, mine: float, need: float) -> void:  # the one with the most life becomes him; the army is worth the same
	bi = ci; hard = h; var E := side(1); var B: Un = E[0]; var tot := 0.0
	for u in E: tot += u.mx; if u.mx > B.mx: B = u
	var sh := minf(0.45, 0.25 + 0.4 / E.size())
	for u in E: if u != B: var f := (1 - sh) / maxf(0.01, (tot - B.mx) / tot); u.mx *= f; u.hp = u.mx; u.atk *= maxf(0.6, f)
	var nb := tot * sh; B.atk *= minf(2.2, nb / B.mx); B.mx = nb; B.hp = nb; B.boss = true; B.nm = name; B.pic = "e_b%d" % (ci + 1); B.z = 1.16
	pw = (0.12 if ci < 3 else 0.18 if ci < 10 else 0.25 if ci < 20 else 0.3) * clampf(need / maxf(1, mine), 0.35, 1)
	var p: String = D.boss[ci][4]; B.b = {p = p, low = p == "low" or p == "bully", h = B.hp, a0 = B.atk, n = side(0).size(), e = E.size(), ult = 0, c = 0, lo = {}}
	if p == "troops": for u in E: if u != B: u.mx *= 1.15; u.hp = u.mx
	if p == "shield": B.s.arm = [0.35, 9.0]
func start() -> void:
	p0 = 0; e0 = 0
	for u in U: if u.side: e0 += u.mx
	else: p0 += u.mx
	if ar: tmax = 180.0
func side(s: int) -> Array: return U.filter(func(u) -> bool: return u.side == s)
func live(s: int) -> Array: return U.filter(func(u) -> bool: return u.side == s and u.hp > 0)

# ---- states: seconds in chapters, own turns in the arena
func on(u: Un, k: String) -> bool: return u.s.has(k) and (u.s[k][1] > 0 if ar else u.s[k][1] > t)
func amt(u: Un, k: String) -> float: return u.s[k][0] if on(u, k) else 0.0
func put(u: Un, k: String, p: float, sec: float) -> void: u.s[k] = [p, maxf(1, roundf(sec / ARTS)) + 1 if ar else t + sec]
func num(u: Un, v: float, kind := 0, d := Vector2.ZERO) -> void: dm.append({x = u.x + d.x, y = u.y + d.y, v = roundi(v), k = kind, s = u.side, t = 0.0})  # kind 0 hit, 1 skill, 2 critical, 3 missed, 4 healed, 5 better kind
func eff(n: String, u: Un, dl := 0.0, from: Un = null, d := 0.7) -> void: fx.append({n = n, x = u.x, y = u.y, x0 = from.x if from else 0.0, y0 = from.y if from else 0.0, fly = from != null, t = -dl, d = d, l = from != null and u.x < from.x})
func news(u: Un, s: String) -> void: feed.append({u = u, s = s, t = 0.0})
func hurt_(u: Un, v: float, by: Un = null) -> void:
	u.hp -= v; u.tk += v; u.hurt = 0.3
	if by: by.dd += v
	if u.id == "chinggis" and not u.rv and u.hp <= u.mx * 0.1: u.rv = true; u.hp = u.mx; u.dots = []; u.s.erase("dot"); news(u, "Тэнгэрийн ивээл"); eff("revive", u); shake = minf(1, shake + 0.4)
	if u.hp <= 0 and u.dead < 0: u.dead = t; u.go = ""
func ar_mod(u: Un, g: Un, v: float, any := false, mode := "") -> Array:  # arena: [damage, missed, critical]
	if randf() > 0.95 * (1 - ARDOD[g.cls]): return [0.0, true, false]
	var cr: bool = randf() < ARCRIT[u.cls]; var d: float = 0.0 if mode == "t" else ARDEF[g.cls] * (0.5 if cr else 1.0) * (0.5 if mode == "p" else 1.0)
	return [maxf(1, v * (randf_range(0.95, 1.05) if any else 1.0) * (1.5 if cr else 1.0) * (1 - d / (d + 100))), false, cr]

# ---- an ordinary blow
func strike(u: Un, g: Un) -> void:
	var k := 1.0; var B: Un = u if u.boss and u.b.has("p") else null
	if B: var p: String = B.b.p; B.b.c += 1; k = 1.6 if p == "third" and B.b.c % 3 == 0 else 1.8 if p == "arrow" and B.b.c == 1 else 1.4 if p == "chain" and g.b.get("cs", 0.0) > t else 1.35 if p == "bully" and g.hp < g.mx * 0.4 else 1.0
	if on(u, "wk"): k *= 0.65
	var v := u.atk * k * (randf_range(0.95, 1.05) if ar else randf_range(0.9, 1.1)) * TMUL; if on(u, "atk"): v *= amt(u, "atk")
	var em := 1.5 if ELW.get(u.el, "") == g.el else 0.75 if ELW.get(g.el, "") == u.el else 1.0; v *= em; var cr := false; u.hit = 0.25
	if ar: var r := ar_mod(u, g, v); if r[1]: num(g, 0, 3); return
	else: v = r[0]; cr = r[2]
	v *= (1 - amt(g, "arm")) * (1 + amt(g, "vu")); hurt_(g, v, u); num(g, v, 2 if cr else 5 if em > 1 else 0); shake = minf(1, shake + (0.35 if em > 1 or cr else 0.0))
	eff("arrow" if u.type == "archer" and u.cls != "support" else "orbs" if u.cls == "support" else "slash", g, 0.0, u if u.type == "archer" else null, 0.45)
	if ar and g.s.has("ct") and g.s.ct[1] > 0 and g.hp > 0 and u.hp > 0 and u.type != "archer":
		var r := ar_mod(g, u, g.atk * TMUL * 0.5, true); g.at = 0.5; if r[1]: num(u, 0, 3)
		else: hurt_(u, r[0], g); num(u, r[0])
	if B and B.b.p == "leech": B.hp = minf(B.mx, B.hp + B.mx * 0.015)
func aim(u: Un) -> Un:
	var L := live(1 - u.side); if L.is_empty(): return null
	if u.boss and u.b.get("low", false): L.sort_custom(func(a, b) -> bool: return a.hp / a.mx < b.hp / b.mx); return L[0]
	if u.side or ar: var T := L.filter(func(a) -> bool: return on(a, "tn")); if T.size(): return T.pick_random()
	if ar: var V := L.filter(func(a) -> bool: return not on(a, "sl")); if V.size(): L = V
	var best: Un; var bs := 1e9
	for o in L:
		var n := 0; for q in U: if q.go and q.tg == o: n += 1
		var sc: float = (0.0 if u.type == "archer" else Vector2(o.x - u.x, o.y - u.y).length()) + n * 70 + randf() * 60; if sc < bs: bs = sc; best = o
	return best

# ---- skills
func skills(u: Un) -> Array: return D.kit[u.id] if ar and D.kit.has(u.id) else D.sk[u.id]
func mult(u: Un, i: int) -> float: return (1 + 0.12 * (int(u.b.sl[i]) - 1)) * (1 + 0.05 * i)
func open_(u: Un, i: int) -> bool: return u.lv >= UNL[i]
func cost(i: int) -> int: return ARCOST[i] if ar else COST[i]
func can(u: Un, i: int) -> bool: return open_(u, i) and (u.ep >= ARCOST[i] and u.cdn[i] <= 0 if ar else u.en >= COST[i])
func needs(sp: Dictionary) -> bool: return sp.get("e", "") == "one"
func spend(u: Un, i: int) -> void:
	if ar: u.ep = maxf(0, u.ep - ARCOST[i]); u.cdn[i] = ARCD[i] + 1
	else: u.en -= COST[i]
func cast(u: Un, i: int, force: Un = null) -> bool:
	var sp: Dictionary = skills(u)[i]; var en := live(1 - u.side); var al := live(u.side); if sp.has("e") and en.is_empty(): return false
	var k: float = (1 + SKB[clampi(u.star, 0, 6)] / 100.0) * mult(u, i); var hn := int(sp.get("hn", 1)); u.at = 0.5; u.hit = 0.25
	if sp.has("e"):
		var T := []; if sp.e == "all": T = en
		elif sp.e == "three": en.shuffle(); T = en.slice(0, 3)
		else: T = [force if force and force.hp > 0 else aim(u)]
		if sp.has("dash"): var g: Un = T[0]; var q := 0.6 if sp.e == "one" else 0.4; u.x += (g.x - u.x) * q; u.y += (g.y - u.y) * q; u.fd = 1 if g.x >= u.x else -1
		for e: Un in T:
			var ok := not sp.has("h")
			for q in hn if sp.has("h") else 0:
				var m: float = sp.h; if sp.has("ex") and e.hp <= e.mx * sp.ex[0]: m = sp.ex[1]
				if ar and sp.has("ex") and bleeds(e): m = maxf(m, sp.h * 2)
				var v := u.atk * m * k * (1 + amt(e, "vu")); var kind := 1
				if ar:
					if not sp.has("tr") and not sp.has("pc"): v *= 1 - amt(e, "arm")
					var r := ar_mod(u, e, v, true, "t" if sp.has("tr") else "p" if sp.has("pc") else ""); if r[1]: num(e, 0, 3, Vector2(q * 8, -q * 10)); continue
					v = r[0]; if r[2]: kind = 2
				ok = true; hurt_(e, v, u); num(e, v, kind, Vector2(q * 8, -q * 14))
			if not ok: continue
			if ar and sp.has("it") and e.hp > 0: e.last = t; e.ep = maxf(0, e.ep - 20)
			if e.hp > 0:
				if sp.has("dot"): _dot(e, u.atk * sp.dot[1] * k, sp.dot[2], sp.dot[0])
				if sp.has("st"): if ar: e.stun = true
				else: e.cd = maxf(0, e.cd) + sp.st * minf(1.4, 1 + (k - 1) * 0.2)
				if sp.has("wk"): put(e, "wk", 1, sp.wk)
				if sp.has("vu"): put(e, "vu", sp.vu[0], sp.vu[1])
			_fx(sp, u, e, "pt")
		shake = minf(1, shake + (0.6 if sp.get("h", 0) >= 8 else 0.3 if sp.has("h") else 0.1))
	if sp.has("a"):
		var A := al if sp.a == "all" else [u]
		if sp.a == "low": al.sort_custom(func(a, b) -> bool: return a.hp / a.mx < b.hp / b.mx); A = [al[0]]
		if sp.has("rv") and not (sp.has("r1") and u.rvu):
			var dead := U.filter(func(x) -> bool: return x.side == u.side and x.hp <= 0); dead.sort_custom(func(a, b) -> bool: return a.mx > b.mx)
			if dead.size(): var x: Un = dead[0]; x.hp = x.mx * minf(1, sp.rv * minf(1.3, k)); x.dead = -1.0; x.dots = []; x.s = {}; x.cd = 0; x.go = ""; A = A.duplicate(); A.append(x); u.rvu = sp.has("r1")
		for a: Un in A:
			if sp.has("heal"): var h := minf(a.mx - a.hp, a.mx * minf(sp.get("hcap", 0.9), sp.heal * k * u.hq)); a.hp += h; if h > 1: num(a, h, 4)
			if sp.has("cl"): a.dots = []; a.s.erase("dot"); a.s.erase("wk"); a.s.erase("vu")
			if sp.has("arm"): var p := minf(sp.get("acap", 0.75), sp.arm[0] * (1 + (k - 1) * 0.5)); put(a, "arm", maxf(p, amt(a, "arm")), sp.arm[1])
			if sp.has("atkb"): put(a, "atk", maxf(1 + sp.atkb[0] * (1 + (k - 1) * 0.6) * u.hq, amt(a, "atk")), sp.atkb[1])
			if sp.has("en"): if ar: a.ep = minf(100, a.ep + sp.en * 20)
			else: a.en = mini(5, a.en + int(sp.en))
			if sp.has("hs") and not ar and a.go == "": a.cd = 0; a.last = -99
			_fx(sp, u, a, "a")
		if sp.has("tn"): put(u, "tn", 1, sp.tn)
		if sp.has("hs") and ar:
			var c := A if sp.a == "self" else al.filter(func(x) -> bool: return x != u); c.sort_custom(func(a, b) -> bool: return a.atk > b.atk)
			if c.size() and c[0].xt == 0: c[0].xt = 1; news(c[0], "Нэмэлт ээлж")
	_fx(sp, u, u, "c")
	if ar and sp.has("ct"): u.s.ct = [1, int(sp.ct) + 1]
	if ar and sp.has("sl"): u.s.sl = [1, int(sp.sl) + 1]
	if bi >= 0 and u.side == 0: for x in live(1): if x.boss and x.b.p == "wise" and not on(x, "arm") and x.b.get("w", 0.0) < t: put(x, "arm", 0.3, 3); x.b.w = t + 8
	news(u, sp.n); if i == 3: cut = {u = u, s = sp.n, t = 0.0}
	return true
const AS := {srk_strike = "shock", srk_wall = "guard", srk_cart = "heal", srk_save = "revive", shg_word = "shock", shg_seal = "rune", shg_clean = "glow", shg_judge = "chains"}
func _fx(sp: Dictionary, u: Un, g: Un, w: String) -> void:
	for f in sp.fx: if w.contains(f[1]): eff(AS.get(f[0], f[0]), g, f[2] if f.size() > 2 else 0.0, u if f[1] == "p" else null, 0.55 if f[1] == "p" else 0.8)
func bleeds(e: Un) -> bool: return e.dots.any(func(q) -> bool: return q.c == "b" and q.n > 0)
func _dot(e: Un, dps: float, sec: float, c: String) -> void:
	if not ar:
		if not on(e, "dot") or e.s.dot[0] <= dps: e.s.dot = [dps, t + sec, c, 0.0]
	else:
		var n := maxi(1, roundi(sec / ARTS)); if e.dots.size() < 3: e.dots.append({d = dps, n = n, c = c}); return
		var w = e.dots[0]; for q in e.dots: if q.d * q.n < w.d * w.n: w = q
		if w.d * w.n < dps * n: w.d = dps; w.n = n; w.c = c
		else: w.n = maxi(w.n, n)

# ---- turns
func turn(u: Un) -> void:  # his turn begins
	if not ar: u.en = mini(5, u.en + 1); return
	u.ep = minf(100, u.ep + 10); u.qa = false; for i in 4: u.cdn[i] = maxi(0, u.cdn[i] - 1)
	var tot := 0.0; for q in u.dots: tot += q.d * ARTS; q.n -= 1
	u.dots = u.dots.filter(func(q) -> bool: return q.n > 0); if tot > 0: hurt_(u, tot); num(u, tot)
	for k in u.s.keys(): u.s[k][1] -= 1; if u.s[k][1] <= 0: u.s.erase(k)
	if u.xt == 2: u.xt = 0
	if not been.has(u): been[u] = 1; if U.all(func(x) -> bool: return x.hp <= 0 or been.has(x)): round_ += 1; been = {}
func done_(u: Un) -> void: u.cd = u.dcd * 0.3
func attack(u: Un, g: Un) -> void: u.go = "shoot" if u.type == "archer" else "out"; u.tg = g; u.gt = 0; u.did = 0
func use(u: Un, i: int, g: Un = null) -> bool:  # a skill for his turn; true when the turn is over
	if not can(u, i) or not cast(u, i, g): return false
	spend(u, i); done_(u); if ar and skills(u)[i].has("qa") and not u.qa: u.qa = true; return false
	return true
func rest(u: Un) -> void: u.ep = minf(100, u.ep + REST); done_(u); news(u, "Амарлаа"); tq = 0.5
func auto(u: Un) -> void:
	if ar: _plan(u); return
	var L := live(1); if L.is_empty(): return
	var hurts := live(0).any(func(a) -> bool: return a.hp < a.mx * 0.7); var K := skills(u); var b := -1
	for i in K.size(): if can(u, i) and not (K[i].k == "heal" and not hurts): b = i
	if b >= 0 and cast(u, b): spend(u, b); done_(u)
	else: attack(u, aim(u))
func _plan(u: Un) -> void:  # arena: every possible act gets points, the best one is done
	var al := live(u.side); var fo := live(1 - u.side); if fo.is_empty(): return
	if u.side and randf() < slow: attack(u, fo.pick_random()); return
	var V := fo.filter(func(x) -> bool: return not on(x, "sl")); if V.is_empty(): V = fo
	var T := V.filter(func(x) -> bool: return on(x, "tn")); if T.size(): V = T
	var ma := 1.0; for x in fo: ma = maxf(ma, x.atk)
	var est := func(m: float, g: Un, tr: bool, pc: bool) -> float: var d: float = 0.0 if tr else ARDEF[g.cls] * (0.5 if pc else 1.0); return u.atk * m * (1 - d / (d + 100))
	var sc := func(g: Un, e: float, ex) -> float:
		var s := 100 * minf(1, e / maxf(1, g.hp)) + (80.0 if e >= g.hp else 30.0 if g.hp < g.mx * 0.25 else 0.0) + (15 if ELW[u.el] == g.el else -10 if ELW[g.el] == u.el else 0) + 10 * g.atk / ma
		if ex: s += (40 if bleeds(g) else 0) + (30 if g.hp <= g.mx * ex[0] else 0)
		return s
	var deb := func(x: Un, sp: Dictionary) -> float: return (20.0 if sp.has("dot") and x.dots.size() < 3 else 0.0) + (25 if sp.has("st") and not x.stun else 0) + (10 if sp.has("wk") and not on(x, "wk") else 0) + (15 if sp.has("vu") and not on(x, "vu") else 0)
	var best := {s = -1e9}
	for g in V: var s: float = sc.call(g, est.call(TMUL, g, false, false), null) * 0.55 * randf_range(0.92, 1.08); if s > best.s: best = {s = s, k = "atk", g = g}
	var want := false; var K := skills(u)
	for i in 4:
		if not open_(u, i) or u.cdn[i] > 0: continue
		if u.ep < ARCOST[i]: want = true; continue
		var sp: Dictionary = K[i]; var m := mult(u, i); var hn := int(sp.get("hn", 1)); var s := 0.0; var tg: Un = null; var h: float = sp.get("h", 0.0); var tr := sp.has("tr"); var pc := sp.has("pc")
		var ba := func(x: Un) -> float: return maxf(sp.ex[1] if x.hp <= x.mx * sp.ex[0] else h, h * 2 if bleeds(x) else 0.0) if sp.has("ex") else h
		if sp.get("e", "") == "one":
			var bv := -1.0
			for x in V: var v: float = (sc.call(x, est.call(ba.call(x) * hn * m, x, tr, pc), sp.get("ex")) if h > 0 else 0.0) + deb.call(x, sp); if v > bv: bv = v; tg = x
			s += bv
		elif sp.has("e"):
			for x in fo: var e: float = est.call(ba.call(x) * hn * m, x, tr, pc); s += (0.6 if sp.e == "three" else 1.0) * ((80 * minf(1, e / maxf(1, x.hp)) if h > 0 else 0.0) + (50 if e >= x.hp else 0) + deb.call(x, sp) * 0.7)
		if sp.has("a"):
			var G := al if sp.a == "all" else [u]; var low: Un = al[0]
			for x in al: if x.hp / x.mx < low.hp / low.mx: low = x
			if sp.a == "low": G = [low]
			if sp.has("heal"):
				var hv := 0.0; for x in G: hv += minf(minf(0.9, sp.heal * m), 1 - x.hp / x.mx) * 100
				s += hv; if hv > 10: s += (40 if low.hp < low.mx * 0.5 else 0) + (20 if low.hp < low.mx * 0.4 else 0)
			for x in G:
				if sp.has("cl"): var n: int = x.dots.size() + int(on(x, "wk")) + int(on(x, "vu")) + int(x.stun); s += 60 if n >= 2 else 15 if n == 1 else 0
				if sp.has("arm") and not on(x, "arm"): s += 8
				if sp.has("atkb") and not on(x, "atk"): s += 9
				if sp.has("en"): s += 3 * sp.en
			if sp.has("rv") and side(u.side).size() > al.size(): s += 90
			if sp.has("tn") and u.hp > u.mx * 0.6 and not al.any(func(x) -> bool: return on(x, "tn")): s += 12
		s += (25 if sp.has("hs") and al.size() > 1 else 0) + (6 if sp.has("it") else 0) + (15 if sp.has("qa") else 0) + (10 if sp.has("ct") and not on(u, "ct") else 0) + (4 if sp.has("sl") else 0)
		if s > 0: s = (s + 12 * i) * randf_range(0.92, 1.08); if s > best.s: best = {s = s, k = "sk", i = i, g = tg}
	if want: var s := (30 + (100 - u.ep) * 0.25) * randf_range(0.92, 1.08); if s > best.s: best = {s = s, k = "rest"}
	match best.k:
		"atk": attack(u, best.g)
		"rest": rest(u)
		"sk": if not use(u, best.i, best.g) and u.hp > 0 and live(1 - u.side).size(): _plan(u)
func _sched(dt: float) -> void:
	if pick: if pick.hp <= 0 or live(1).is_empty(): pick = null
	else: t -= dt; return
	for u in U: if u.go and u.hp > 0: gw += dt; if gw < 4: tq = maxf(tq, 0.12); return
	else: u.go = ""
	gw = 0; tq -= dt; if tq > 0: return
	if ar: for u in U: if u.xt == 1 and u.hp > 0: u.xt = 2; u.qa = false; _act(u); return
	for k in 2:
		var sd := (ts + k) & 1; var c: Un = null
		for u in U: if u.side == sd and u.hp > 0 and u.cd <= 0 and (c == null or u.last < c.last): c = u
		if c == null: continue
		c.last = t; ts = 1 - sd; tq = 0.26; if sd == 0 or ar: turn(c)
		if ar and (c.hp <= 0 or c.stun):
			if c.stun: news(c, "Ээлж алгаслаа"); c.stun = false
			done_(c); tq = 0.5; return
		if sd and not ar:
			var g := aim(c); if g: attack(c, g)
		else: _act(c)
		return
	tq = 0.15
func _act(u: Un) -> void:
	if u.side == 0 and manual: pick = u; return
	auto(u); tq = 0.4
func _move(u: Un, dt: float) -> void:
	var home := 1 - 2 * u.side
	if u.go == "": if absf(u.x - u.hx) + absf(u.y - u.hy) > 1: u.x += (u.hx - u.x) * minf(1, dt * 10); u.y += (u.hy - u.y) * minf(1, dt * 10)
	if u.go == "": u.mv = false; u.fd = home; return
	if u.tg.hp <= 0 and u.go in ["out", "shoot"] and u.did < 2: var n := aim(u); if n: u.tg = n
	else: u.go = "back"
	u.gt += dt; var g := u.tg
	match u.go:
		"shoot":
			u.mv = false; u.fd = 1 if g.x >= u.x else -1; if u.did == 0: u.at = 0.5; u.did = 1
			if u.did == 1 and u.gt >= 0.28: u.did = 2; if g.hp > 0: strike(u, g)
			if u.gt >= 0.62: u.go = ""; done_(u)
		"out":
			var e := Vector2(g.x + (-38 if u.hx < g.x else 38), g.y + 2); var d := e - Vector2(u.x, u.y); var L := d.length()
			if L <= maxf(6, u.spd * dt): u.x = e.x; u.y = e.y; u.mv = false; u.go = "hit"; u.gt = 0; u.did = 0; u.fd = 1 if g.x >= u.x else -1
			else: u.x += d.x / L * u.spd * dt; u.y += d.y / L * u.spd * dt; u.mv = true; if absf(d.x) > 6: u.fd = 1 if d.x > 0 else -1
		"hit":
			u.mv = false; if u.did == 0: u.at = 0.5; u.did = 1
			if u.did == 1 and u.gt >= 0.2: u.did = 2; if g.hp > 0: strike(u, g)
			if u.gt >= 0.55: u.go = "back"; u.gt = 0
		"back":
			var d := Vector2(u.hx - u.x, u.hy - u.y); var L := d.length()
			if L <= maxf(6, u.spd * 1.2 * dt): u.x = u.hx; u.y = u.hy; u.mv = false; u.fd = home; u.go = ""; done_(u)
			else: u.x += d.x / L * u.spd * 1.2 * dt; u.y += d.y / L * u.spd * 1.2 * dt; u.mv = true; if absf(d.x) > 6: u.fd = 1 if d.x > 0 else -1

# ---- one step
func step(dt: float) -> void:
	if over or wait: return
	t += dt; shake = maxf(0, shake - dt * 3)
	if not ar:
		healt += dt
		if healt >= 1:
			healt = 0; if healb < 0: healb = p0 * 0.1
			if healb > 0 and U.any(func(u) -> bool: return u.side == 0 and u.hp > 0 and u.id == "oelun"):
				for u in live(0): var a := minf(minf(u.mx - u.hp, u.mx * 0.025), healb); u.hp += a; healb -= a
		if not pick:
			for u in U: if u.hp > 0 and on(u, "dot"): var q: Array = u.s.dot; hurt_(u, q[0] * dt); q[3] += dt; if q[3] >= 1: q[3] -= 1; num(u, q[0])
	else:
		for u in U: if u.cls == "support" and u.hp > 0 and u.pas < 2 and u.hp <= u.mx * 0.5: u.pas += 1; u.hp += u.mx * 0.2; num(u, u.mx * 0.2, 4); eff("heal", u); news(u, "Сэргэлт")
	_sched(dt)
	for u in U:
		u.hit = maxf(0, u.hit - dt); u.at = maxf(0, u.at - dt); u.hurt = maxf(0, u.hurt - dt); if u.hp <= 0: continue
		if not pick: u.cd -= dt
		if u.side == 0 and not ar and not manual: u.skc -= dt; if u.skc <= 0: u.skc = 14.0 * BN.cool() if _free(u) else 1.0
		_move(u, dt)
	if bi >= 0: _chief(dt)
	var a := live(0); var b := live(1)
	if a.is_empty() or b.is_empty() or t > tmax:
		if endt < 0: endt = t + (0.0 if t > tmax else 1.2); pick = null
		if t < endt: return
		over = true; if b.is_empty(): won = true
		elif a.size():
			var x := 0.0; var y := 0.0
			for u in a: x += u.hp
			for u in b: y += u.hp
			won = x / p0 >= y / e0
func _free(u: Un) -> bool:  # chapters on "auto": besides the turns each hero uses his skills one after another
	var K := skills(u); var hurts := live(0).any(func(a) -> bool: return a.hp < a.mx * 0.85); var dead := side(0).any(func(a) -> bool: return a.hp <= 0)
	for n in 4:
		var j := (u.ski + n) % 4; if not open_(u, j): continue
		var sp: Dictionary = K[j]; if sp.has("heal") and not sp.has("e") and not sp.has("atkb") and not sp.has("arm") and not hurts and not (sp.has("rv") and dead): continue
		var lo: Un = null; if sp.has("ex"): for e in live(1): if e.hp <= e.mx * sp.ex[0] and (lo == null or e.hp > lo.hp): lo = e
		if cast(u, j, lo): u.ski = (j + 1) % 4; return true
	return open_(u, 0) and cast(u, 0, null)  # as in the current game: nothing fitted, so the first one

# ---- the chief of a chapter: a gift of his own, two skills in turn every 10 s, and the great one at half life (hard: again at a fifth)
func _bhurt(B: Un, o: Un, f: float) -> void:
	if o == null or o.hp <= 0: return
	var v := maxf(1, roundf(o.mx * f * pw * (1 - amt(o, "arm")) * (1 + amt(o, "vu")))); if bi < 3: v = minf(v, maxf(0, ceilf(o.hp) - 1))
	if v > 0: hurt_(o, v, B); num(o, v, 1, Vector2(randf_range(-7, 7), 0))
func _who(k: String, B: Un) -> Array:
	var L := live(0); if L.is_empty(): return []
	var n := mini(2, ceili(L.size() / 2.0)); var F := L.duplicate(); F.sort_custom(func(a, b) -> bool: return a.hx > b.hx); var W := L.duplicate(); W.sort_custom(func(a, b) -> bool: return a.hp / a.mx < b.hp / b.mx)
	match k:
		"A": return L
		"S": L.sort_custom(func(a, b) -> bool: return a.atk > b.atk); return [L[0]]
		"L": return [W[0]]
		"F": return F.slice(0, n)
		"B": return F.slice(-n)
		"1": return [W[0] if B.b.low else L.pick_random()]
	L.shuffle(); return L.slice(0, maxi(1, int(k)))
func _run(ops: String, B: Un, ult := false) -> void:
	var H := []; var dl := 0.55 if ult else 0.12; B.at = 0.5; B.hit = 0.25; var add := func(s: float, f: Callable) -> void: later.append([t + s, f])
	for o in ops.split(" "):
		var a := o.split(":")
		match a[0]:
			"h":
				var m := float(a[2]); var n := int(a[3]) if a.size() > 3 else 1
				if a[1] == "R": for i in n: add.call(dl + i * 0.24, func() -> void: var L := live(0); if L.size(): var u: Un = L.pick_random(); _bhurt(B, u, m); eff("slash2", u))
				else:
					var L := _who(a[1], B); H += L; for i in n: add.call(dl + i * 0.34, func() -> void: for u in L: _bhurt(B, u, m); eff("shock" if ult else "arrow" if B.type == "archer" else "slash2", u))
			"s":
				var L := _who("F", B) if a[1] == "F" else _mix(H).slice(0, int(a[1]))
				add.call(dl + 0.1, _hold.bind(L, float(a[2])))
				if pick and L.has(pick): pick = null
			"d": var L := _mix(H); add.call(dl + 0.15, func() -> void: for u: Un in L: if u.hp > 0: u.s.dot = [u.mx * float(a[2]) * pw, t + float(a[3]), a[1], 0.0])
			"w": var L := live(0) if a.size() > 2 and a[2] == "A" else _mix(H); add.call(dl, func() -> void: for u in L: put(u, "wk", 1, float(a[1])))
			"v": var L := _mix(H); add.call(dl + 0.1, func() -> void: for u: Un in L: u.s.erase("arm"); put(u, "vu", float(a[1]), float(a[2])); eff("crack", u))
			"e": for u: Un in _mix(H): u.en = maxi(0, u.en - int(a[1]))
			"c": add.call(dl, func() -> void: for u: Un in live(0): u.s.erase("arm"); u.s.erase("atk"))
			"H", "Hb", "HL":
				var L := [B] if a[0] == "Hb" else live(1); if a[0] == "HL": L.sort_custom(func(x, y) -> bool: return x.hp / x.mx < y.hp / y.mx); L = L.slice(0, 1)
				for u: Un in L: var h := minf(u.mx - u.hp, u.mx * float(a[1])); u.hp += h; eff("heal", u); if h > 1: num(u, h, 4)
			"A", "Ab": for u in [B] if a[0] == "Ab" else live(1): put(u, "arm", float(a[1]), float(a[2])); eff("armor", u)
			"K": for u in live(1): put(u, "atk", 1 + float(a[1]), float(a[2])); eff("buff", u)
			"Q": for u: Un in live(1): u.cd = minf(u.cd, 0.1); eff("tempo", u)
			"X":
				var d: Un = null; for u: Un in side(1): if u.hp <= 0 and u != B and not u.rvu: d = u; break
				if d: d.rvu = true; d.hp = d.mx * 0.4; d.dead = -1.0; d.s = {}; d.go = ""; d.x = d.hx; d.y = d.hy; d.cd = 1; eff("revive", d)
				else: _run("h:1:1.1", B)
			"ch":
				var L := live(0); L.shuffle(); if L.size() > 1: add.call(dl, func() -> void: _bhurt(B, L[1], 1); eff("shadow", L[0]); eff("slash2", L[1]); L[0].at = 0.5)
				else: _run("h:1:1", B)
func _mix(H: Array) -> Array:
	var o := []; for u in H: if not o.has(u): o.append(u)
	o.shuffle(); return o
func _hold(L: Array, sec: float) -> void:
	for u: Un in L: if u.hp > 0: u.cd = maxf(0, u.cd) + sec; u.b.cs = t + sec; eff("stun", u, 0, null, 1.0); if u.go: u.go = "back"
func _chief(dt: float) -> void:
	var L := later.filter(func(q) -> bool: return q[0] <= t); later = later.filter(func(q) -> bool: return q[0] > t); for q in L: q[1].call()
	var B: Un = null; for u in U: if u.boss: B = u
	var b := B.b; var X: Array = D.boss[bi]; var p: String = b.p; var d: float = b.h - B.hp; var e := live(1).size()
	if d > 0 and B.hp > 0:
		var c := 0.5 if p == "first" and not b.has("one") else 0.12 if p == "armor" else 0.3 if p == "early" and t < 10 else 0.05 * (e - 1) if p == "guards" else 0.2 if p == "vet" and B.hp < B.mx * 0.5 else 0.0
		if p == "first": b.one = 1
		B.hp = minf(B.mx, B.hp + d * c); if p == "thorn": for u in live(0): if u.go and u.tg == B and u.type != "archer": _bhurt(B, u, 0.12)
	if d > 0 and B.hp <= 0 and p == "save" and not b.has("sv"): b.sv = 1; B.hp = B.mx * 0.12; B.dead = -1.0; eff("revive", B)
	if B.hp <= 0: b.h = B.hp; return
	var q := 1 - B.hp / B.mx; B.atk = b.a0 * (1 + 0.12 * maxi(0, b.n - live(0).size()) if p == "rage" else 1 + 0.1 * maxi(0, b.e - e) if p == "rise" else 1 + 0.35 * q if p == "last" else 1 + 0.4 * q if p == "iron2" else 1.25 if p == "proud" and q < 0.2 else 1.0)
	if p == "iron" or p == "iron2": B.cd = minf(B.cd, 2)
	var s := int(t)
	if s != b.get("s", -1):
		b.s = s; if p == "regen" and s % 4 == 0: B.hp = minf(B.mx, B.hp + B.mx * 0.02)
		if p == "clean" and s % 8 == 0: B.s.erase("dot"); B.s.erase("wk"); B.s.erase("vu")
		if p == "fast" and s % 9 == 0: B.cd = 0
	if p == "law": for u: Un in live(0): if b.lo.has(u) and u.hp > b.lo[u] + u.mx * 0.03 and u.b.get("L", 0.0) < t: u.b.L = t + 5; _bhurt(B, u, 0.15)
	if p == "law": for u in live(0): b.lo[u] = u.hp
	b.h = B.hp; var f := B.hp / B.mx
	if (b.ult == 0 and f <= 0.5) or (b.ult == 1 and hard and f <= 0.2):
		b.ult += 1; news(B, X[2]); cut = {u = B, s = X[2], t = 0.0}; theme = {k = X[8], t = 0.0}; _run(X[7], B, true); shake = 1
	if t > 0.6: bt += dt
	if bt >= 10: bt = 0; news(B, X[bk % 2]); _run(X[5 + bk % 2], B); bk += 1; shake = maxf(shake, 0.4)
