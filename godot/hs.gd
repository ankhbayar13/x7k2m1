class_name HS
# Heroes: what the player has and the rules (levels, stars, skills, weapons, charms, armour, calling). Tables come from the
# current game (hero.json in hero.pak, tools/dump.js + tools/heroart.py). Test data only, like gs.gd: nothing is saved.
static var D := {}; static var H := {}; static var ids := []
static var own := {}; static var lvl := {}; static var sh := {}; static var sl := {}; static var hw := {}; static var rel := {}; static var heq := {}; static var newh := {}
static var it := []; static var eq := {}; static var nx := 1; static var sp := 0; static var fsum := 2; static var R := {}

# ---- pictures: hero.pak joins the other packs of assets.gd, so they load one in a frame and are let go like all window pictures
static func open() -> void:
	if D.is_empty():
		Assets._pak("res://hero_data.pak"); D = JSON.parse_string(Assets.raw("hero.json").get_string_from_utf8())
		for h in D.H: H[h.id] = h; ids.append(h.id)
		for r in D.R: R[r.id] = r
		reset()
	Assets.more()
	if not GS.D.at.has("ha_chinggis"): GS.D.at.merge(D.at)
	if not GS.it.has("bkS"): GS.it.bkS = 5; GS.it.bkL = 2
	if not GS.res.has("stn"): GS.res.stn = float(D.S.stn)
static func reset() -> void:
	var s: Dictionary = D.S.duplicate(true); own = s.h; lvl = s.l; sh = s.sh; sl = s.sl; hw = s.hw; rel = s.r; heq = s.q; newh = s.nw; it = s.it; eq = s.eq; nx = int(s.nx); sp = int(s.sp); fsum = 2; GS.res.stn = float(s.stn)

# ---- numbers
static func has(id: String) -> bool: return own.get(id, 0) > 0
static func lv(id: String) -> int: return int(lvl.get(id, 1))
static func star(id: String) -> int: return clampi(int(own.get(id, 1)) - 1, 0, 6)
static func shn(id: String) -> int: return int(sh.get(id, 0))
static func stc(id: String) -> int:  # shards for the next star: by the hero's class; a limited hero keeps the old price
	if id == "jamukha": return int(D.K.jam)
	return int((D.K.stc if limited(id) else D.K.stg[H[id].s - 1])[star(id)])
static func limited(id: String) -> bool: return id == "yesukhei" or bool(H[id].lim)
# more shards than a six star hero needs: magic stones, or half of them to a hero of the same class
static func extra(id: String) -> int: return shn(id) if has(id) and star(id) >= int(D.K.stm) else 0
static func same(id: String) -> Array: return [] if limited(id) else own.keys().filter(func(i): return i != id and has(i) and not limited(i) and H[i].s == H[id].s and star(i) < int(D.K.stm))
static func to_stone(id: String, n: int) -> void:
	n = mini(n, extra(id)); if n < 1: return
	var g: int = n * int(D.K.sx[H[id].s - 1]); sh[id] = shn(id) - n; GS.res.stn += g; GS.say("%s %d хэлтэрхий → +%d Ид шидийн чулуу" % [H[id].n, n, g])
static func to_hero(id: String, to: String) -> void:
	var n := extra(id) / 10 * 10; if n < 10 or not same(id).has(to): return
	sh[id] = shn(id) - n; sh[to] = shn(to) + n / 2; var k := 0
	while can_star(to): star_up_quiet(to); k += 1
	GS.say("%s %d → %s +%d хэлтэрхий" % [H[id].n, n, H[to].n, n / 2] + (" · %d одтой боллоо!" % star(to) if k else ""))
static func can_star(id: String) -> bool: return has(id) and star(id) < 6 and shn(id) >= stc(id)
static func skl(id: String, i: int) -> int: return clampi(int(sl[id][i]), 1, 10) if sl.has(id) else 1
static func skcap(id: String) -> int: return int(D.K.cap[star(id)])
static func skcost(id: String, i: int) -> int: return skl(id, i) * 2 + i
static func skopen(id: String, i: int) -> bool: return has(id) and lv(id) >= int(D.K.ul[i])
static func sktext(id: String, i: int) -> String: var d: Array = H[id].k[i].d; return d[mini(skl(id, i), d.size()) - 1]
static func can_sk(id: String, i: int) -> bool: return skopen(id, i) and skl(id, i) < mini(10, skcap(id)) and stn() >= skcost(id, i)
static func stn() -> int: return int(GS.res.get("stn", 0))
static func lvcost(id: String) -> Dictionary: return {gold = lv(id) * 120.0, stn = ceilf(lv(id) * 1.2) + 1}
static func can_lv(id: String) -> bool: return has(id) and lv(id) < 30 and GS.has(lvcost(id))
static func red(id: String) -> bool:
	if not has(id): return false
	if can_star(id): return true
	for i in 4: if can_sk(id, i): return true
	return false
static func wl(id: String, k: String) -> int: return int(hw.get(id, {}).get(k, 0))
static func wcost(l: int) -> Dictionary: return {gold = (l + 1) * 200.0, stn = (l + 1) * 2.0}
# armour
static func item(id):
	for x in it: if x.id == id: return x
	return null
static func who(id) -> String:
	for h in eq: for s in eq[h]: if eq[h][s] == id: return h
	return ""
static func worn(h: String, s: String): return item(eq[h][s]) if eq.has(h) and eq[h].has(s) else null
static func val(x, h: String) -> float: return 0.0 if x == null else D.G.v[x.r] * (1 + D.G.stM * (x.st - 1)) + (D.G.hb if x.get("h", "") == h and h != "" else 0.0)
static func arm(h: String, t: String) -> float:
	var v := 0.0; for s in D.G.sl: if s[3] == t: v += val(worn(h, s[0]), h)
	return v
static func hx(id: String, t: String) -> float:
	var v := 0.03 * (lv(id) - 1); for w in D.W: if w.st == t: v += w.v / 100.0 * wl(id, w.k)
	return v + arm(id, t)
static func soft(x: float) -> float: return D.K.rel * (1 - exp(-x / D.K.rel))
static func mul(id: String) -> Array:  # [attack, life]
	if not has(id): return [1.0, 1.0]
	var A := load("res://w_army.gd"); var ty: String = {heavy = "foot"}.get(H[id].t, H[id].t); var o := []
	for t in ["a", "h"]:
		var r := 0.0; for q in heq.get(id, []): if (R[q].st == "atk") == (t == "a"): r += R[q].v / 100.0
		var g := 0.0; for s in A.SL[ty]: var l: int = GS.gear[ty].get(s[0], 0); if l and s[2] == t: g += A.GV[l - 1] / 100.0
		var u := BN.r("mil_atk" if t == "a" else "mil_hp")
		o.append(1 + soft(r) + g + u + hx(id, t) + (0.03 * GS.lv("temple") if t == "a" else 0.04 * GS.lv("healer")))
	return o
static func hxp(id: String) -> float: return (hx(id, "a") + hx(id, "h")) / 2
static func power0(id: String) -> float:
	var r: float = 0.5 + 0.1 * H[id].s; var k: float = D.K.rk[H[id].s - 1] / r  # bal/rk.js: the class counts more than before
	if not has(id): return floorf(floorf(D.K.base * r) * k)
	return floorf(floorf(D.K.base * r * (1 + 0.15 * (lv(id) - 1)) * (1 + 0.2 * star(id)) * (1 + clampf(hxp(id), 0, 0.5))) * k)
static func power(id: String) -> float:
	if not has(id): return power0(id)
	var m := mul(id); return floorf(power0(id) / (1 + hxp(id)) * ((m[0] + m[1]) / 2))
static func stats(id: String) -> Dictionary:
	var b: Dictionary = D.BT[H[id].t]; var m := mul(id); var p := power0(id); return {p = power(id), a = p * 0.5 * b.atk * m[0], h = p * 14 * b.hp * m[1], s = b.spd, r = b.rng}
static func next_power(id: String) -> float: var l = lvl.get(id); lvl[id] = lv(id) + 1; var v := power(id); lvl[id] = l if l != null else 1; return v
static func order() -> Array:
	var L := []; for i in ids.size(): var id: String = ids[i]; L.append([0 if has(id) else 1, -H[id].s, -power(id) if has(id) else 0.0, i, id])
	L.sort(); return L.map(func(q): return q[4])

# ---- actions; each returns true when something changed
static func pay(c: Dictionary) -> bool:
	if not GS.has(c): GS.say("Зоос эсвэл Ид шидийн чулуу хүрэхгүй" if c.has("gold") else "Ид шидийн чулуу хүрэхгүй"); return false
	GS.pay(c); return true
static func level(id: String) -> void:
	if lv(id) >= 30 or not pay(lvcost(id)): return
	lvl[id] = lv(id) + 1; EC.gain(3); GS.say("%s Lv %d боллоо" % [H[id].n, lv(id)])
static func star_up(id: String) -> void:
	if not can_star(id): return
	EC.gain(20 * (star(id) + 1)); sh[id] = shn(id) - stc(id); own[id] = star(id) + 2; GS.say("%s %d одтой боллоо" % [H[id].n, star(id)])
static func skill_up(id: String, i: int) -> void:
	if not skopen(id, i) or skl(id, i) >= mini(10, skcap(id)) or not pay({stn = float(skcost(id, i))}): return
	if not sl.has(id): sl[id] = [1, 1, 1, 1]
	sl[id][i] = skl(id, i) + 1; GS.say("%s · Lv %d боллоо" % [H[id].k[i].n, sl[id][i]])
static func weapon_up(id: String, k: String) -> void:
	var l := wl(id, k); if l >= 10 or not pay(wcost(l)): return
	if not hw.has(id): hw[id] = {}
	hw[id][k] = l + 1
static func buy_stone(p: Dictionary) -> void:
	if GS.res.alt < p.a: GS.say("Алт хүрэхгүй байна"); return
	GS.res.alt -= p.a; GS.res.stn += p.n; GS.say("+%d Ид шидийн чулуу" % p.n)
static func rel_free(r: String) -> int:
	var n := int(rel.get(r, 0)); for h in heq: if has(h): n -= heq[h].count(r)
	return n
static func rel_on(h: String, q: int, r: String) -> void:
	if not heq.has(h): heq[h] = []
	if rel_free(r) < 1: return
	if q < heq[h].size(): heq[h].remove_at(q)
	if heq[h].size() < 3: heq[h].append(r)
static func rel_off(h: String, q: int) -> void:
	if heq.has(h) and q < heq[h].size(): heq[h].remove_at(q)
static func add_item(s: String, r: int) -> Dictionary: var x := {id = nx, s = s, r = r, st = 1}; nx += 1; it.append(x); return x
static func put_on(h: String, id) -> void:
	var x = item(id); if x == null: return
	var o := who(id); if o: eq[o].erase(x.s)
	if not eq.has(h): eq[h] = {}
	eq[h][x.s] = id
static func take_off(h: String, s: String) -> void:
	if eq.has(h): eq[h].erase(s)
static func star_cost(x: Dictionary) -> int: return 0 if x.st >= 5 else int(D.G.up[x.st] * D.G.upM[x.r])
static func item_up(x: Dictionary) -> void:
	if x.st >= 5 or not pay({stn = float(star_cost(x))}): return
	x.st += 1; GS.say("%s %d★ боллоо" % [slname(x.s), x.st])
static func slname(s: String) -> String:
	for q in D.G.sl: if q[0] == s: return q[1]
	return ""
# joining armour: need(r) pieces of grade r -> one of the next grade
static func need(r: int) -> int: return int(D.G.fu[r]) if r < 5 else 0
static func free_of(r: int) -> Array: return it.filter(func(x): return x.r == r and who(x.id) == "")
static func easy(r: int) -> Array: return free_of(r).filter(func(x): return x.st == 1 and not x.get("h"))
static func auto(r: int) -> Array:  # takes first from the kind there is most of
	var n := need(r); var L := easy(r); if n == 0 or L.size() < n: return L.slice(0, n).map(func(x): return x.id)
	var by := {}; for s in D.G.sl: by[s[0]] = L.filter(func(x): return x.s == s[0])
	var o := []
	while o.size() < n:
		var b := ""; for s in D.G.sl: if b == "" or by[s[0]].size() > by[b].size(): b = s[0]
		if by[b].is_empty(): break
		o.append(by[b].pop_back().id)
	return o
static func lacking(r: int) -> String:  # the kind there is least of
	var b := ""; var m := 1 << 30; for s in D.G.sl:
		var n := it.filter(func(x): return x.s == s[0] and x.r >= r).size(); if n < m: m = n; b = s[0]
	return b
static func fuse(L: Array, s: String) -> Dictionary:  # {x = new piece, back = stones given back}
	var P := L.map(item); if P.is_empty() or P.has(null): return {}
	var r := int(P[0].r); if P.size() != need(r) or need(r) == 0: return {}
	var back := 0; for x in P:
		if x.r != r or who(x.id): return {}
		for i in range(1, int(x.st)): back += int(floor(D.G.up[i] * D.G.upM[r] / 2))
	for x in P: it.erase(x)
	GS.res.stn += back; return {x = add_item(s, r + 1), back = back}

# ---- calling heroes and charms
static func price(n: int, one: float) -> int: return roundi(one * 4.5) if n == 5 else int(one * n)
static func give(id: String) -> Dictionary:
	var g := {id = id, s = int(H[id].s), nw = false, up = 0, st = 0}
	if not has(id): own[id] = 1; g.nw = true; newh[id] = 1; EC.gain({5: 80, 4: 40, 3: 20}.get(g.s, 20))
	else:
		sh[id] = shn(id) + int(D.K.dup); while can_star(id): EC.gain(20 * (star(id) + 1)); star_up_quiet(id); g.up += 1
	g.st = star(id); return g
static func star_up_quiet(id: String) -> void: sh[id] = shn(id) - stc(id); own[id] = star(id) + 2
static func pool(s: int) -> Array: return ids.filter(func(i): return H[i].s == s and not H[i].lim)
static func roll() -> String:
	var x := randf() * 100; var a := 0.0; var s := 1
	for q in D.K.rates:
		a += q[1]; if x < a: s = int(q[0]); break
	return pool(s).pick_random()
static func summon(n: int, free := false) -> Array:
	var F: Array = []
	if free:
		if fsum < 1: return []
		F = D.free[0] if fsum >= 2 else D.free[1]; fsum -= 1; n = 1
	else:
		var c := price(n, D.K.sum); if GS.res.alt < c: GS.say("Алт хүрэхгүй байна"); return []
		GS.res.alt -= c
	var o := []
	for i in n:
		var id: String = F.pick_random() if free else roll(); sp += 1
		if H[id].s >= 5: sp = 0
		elif sp >= int(D.K.pity): id = pool(5).pick_random(); sp = 0
		o.append(give(id))
	EC.passed(2 * n); o.sort_custom(func(a, b): return a.s > b.s); return o
static func rbox(n: int) -> Array:
	var c := price(n, D.K.rb); if GS.res.alt < c: GS.say("Алт хүрэхгүй байна"); return []
	GS.res.alt -= c; var o := []
	for i in n:
		var x := randf() * 100; var s := 1
		for q in range(1, 6):
			if x < D.K.rw[str(q)]: s = q; break
			x -= D.K.rw[str(q)]
		var P: Array = D.R.filter(func(r): return r.s == s); var r: Dictionary = P.pick_random(); rel[r.id] = int(rel.get(r.id, 0)) + 1; o.append(r)
	EC.passed(5 * n); o.sort_custom(func(a, b): return a.s > b.s); return o

# ---- hero school: 24 hours for a level; seats by the school's level
const DAY := 86400.0
static var sc: Array = [null, null, null]
static func seats() -> int: var l := GS.lv("school"); return 0 if l < 1 else 1 if l <= 10 else 2 if l <= 16 else 3
static func sfree() -> Array:
	var used := sc.filter(func(q): return q != null).map(func(q): return q.id); var o := own.keys().filter(func(q): return has(q) and H.has(q) and not used.has(q) and lv(q) < 30)
	o.sort_custom(func(a, b): return lv(a) > lv(b)); return o
static func sput(i: int, id: String) -> bool:
	if i >= seats() or not has(id) or sc.any(func(q): return q != null and q.id == id): return false
	sc[i] = {id = id, t = GS.now()}; return true
static func sout(i: int) -> void: sc[i] = null
static func sleft(q: Dictionary) -> float: return maxf(0, DAY - (GS.now() - q.t))
static func school(quiet := false) -> void:  # levels earned since the last look, also while away
	for i in 3:
		var q = sc[i]; if q == null: continue
		var up := false; while GS.now() - q.t >= DAY and lv(q.id) < 30: lvl[q.id] = lv(q.id) + 1; q.t += DAY; up = true
		var n: String = str(H[q.id].n).split(" ")[0]
		if lv(q.id) >= 30: sc[i] = null; GS.say("%s дээд түвшинд хүрч төгслөө" % n)
		elif up and not quiet: GS.say("%s Lv %d боллоо" % [n, lv(q.id)])

# ---- training books: experience, a level costs 80 + 40 for each level held
const BOOK := {bkS = ["Жижиг ном", 150], bkL = ["Том ном", 900]}
static var xp := {}
static func xneed(l: int) -> int: return 80 + l * 40
static func read(k: String, id: String) -> void:
	if int(GS.it.get(k, 0)) < 1: GS.say("Ном алга"); return
	var l := lv(id); var l0 := l; if not has(id) or l >= 30: return
	var x: int = int(xp.get(id, 0)) + BOOK[k][1]
	while l < 30 and x >= xneed(l): x -= xneed(l); l += 1
	lvl[id] = l; xp[id] = 0 if l >= 30 else x; GS.it[k] -= 1
	GS.say("%s +%d туршлага%s" % [str(H[id].n).split(" ")[0], BOOK[k][1], " · Lv %d" % l if l > l0 else ""])
