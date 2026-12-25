class_name HQ
# Quests (bal/qst.js of the current game): main line, side quests in steps, the campaign, a fitting enemy, the day and the week.
# Sample state only: counters live here and are fed by HQ.did().
static var D := {}; static var mc := {}; static var sc := {}; static var cc := {}; static var c := {}  # taken main quests, side steps, chapters; counters
static var day := {}; static var wk := {}; static var tg := {}; static var tgn := 0; static var L := []
const RES := ["gold", "wood", "grain", "stone", "meat", "alt", "stn"]
const POOL := [["col", "%s нөөц цуглуул", 200], ["ord", "%s захиалга хүргэ", 3], ["up", "%s барилга сайжруул", 2], ["win", "%s тулалдаанд ял", 3], ["sell", "Бараа %s удаа зар", 3], ["nd", "%s наадмын тоглоом тогло", 2]]
const WEEK := [["col", "%s нөөц цуглуул", 1500], ["ord", "%s захиалга хүргэ", 12], ["up", "%s барилга сайжруул", 8], ["win", "%s тулалдаанд ял", 12], ["nd", "%s наадмын тоглоом тогло", 8]]
static func newday() -> void:
	if D.is_empty(): return
	var K := Time.get_date_string_from_unix_time(int(GS.now()) + 8 * 3600); var P := POOL.duplicate(); P.sort_custom(func(a, b): return hash(K + a[0]) % 97 < hash(K + b[0]) % 97); day = {c = {}, cl = {}, box = false, pk = P.slice(0, 3), xl = {}, xb = false}
static func newweek() -> void: if D.size(): wk = {c = {}, cl = {}, box = false}
static func open() -> void:
	if D.size(): return
	HS.open(); D = HU.D.q; c = {tat = 4, win = 23, sell = 12, ord = 7, wsq = 5, col = 1840, nd = 1, wms = 2, ta = 6, heal = 1, won = 3}
	day = {c = {col = 34, ord = 1, up = 0, win = 1, sell = 0, nd = 1}, cl = {}, box = false, pk = [], xl = {}, xb = false}; wk = {c = {col = 1180, ord = 7, up = 8, win = 5, nd = 1}, cl = {}, box = false}
	var K := Time.get_date_string_from_system(); var P := POOL.duplicate(); P.sort_custom(func(a, b): return hash(K + a[0]) % 97 < hash(K + b[0]) % 97); day.pk = P.slice(0, 3)
	L = D.M.duplicate(); var j := 0
	for q in L: q.i = j; j += 1
	L.sort_custom(func(a, b): return a.i < b.i if a.key == b.key else a.key < b.key)
	for q in L: if val(q) >= q.g: mc[q.id] = 1  # what was done before counts, without a prize
	for s in D.S:
		var i := 0; while i < s.T.size() and sval(s) >= s.T[i]: i += 1
		sc[s.id] = maxi(0, i - (1 if s.id in ["sell", "herd"] else 0))
	for i in chap(): cc[i] = 1
	cc.erase(chap() - 1); tg = pick_tg()
static func did(k: String, n := 1) -> void:  # something happened in the village
	EC.gain(EC.XPG.get(k, 0) * n); if k == "win": EC.passed(10)
	if D.is_empty(): return
	c[k] = c.get(k, 0) + n; day.c[k] = day.c.get(k, 0) + n; wk.c[k] = wk.c.get(k, 0) + n
# ---- what is counted
static func ger() -> int: return maxi(1, GS.lv("ger"))
static func troops() -> int: return WG.army()
static func heroes() -> Array: return HS.ids.filter(func(h): return HS.has(h))
static func top(f: Callable) -> int:
	var m := 0; for h in heroes(): m = maxi(m, f.call(h))
	return m
static func chap() -> int: return CP.at if CP.D.size() else 7  # the chapter that is being fought
static func ranked() -> bool: return GS.uj != null or GS.tt.values().any(func(a): return a.slice(1).any(func(n): return n > 0))
static func gear() -> int:
	var n := 0; for a in GS.gear.values(): for v in a.values(): n += int(v)
	return n
static func studies() -> int: return GS.tal.l.values().filter(func(v): return int(v) > 0).size()
static func val(q: Dictionary) -> int:
	if q.ty != "x": return GS.lv(q.k if q.k else "ger")
	match q.id:
		"met": return 1
		"honi5": return int(GS.an.get("honi", 0))
		"hero1": return heroes().size()
		"tat1": return mini(1, c.won)
		"sell1": return c.sell
		"ord1": return c.ord
		"trp20", "trp100", "trp300": return troops()
		"gear1": return gear()
		"wsq1": return c.wsq
		"res1": return studies()
		"nd1": return c.nd
		"tup1": return int(ranked())
		"sch1": return int(HS.sc.any(func(x): return x != null) or top(HS.lv) >= 2)
		"heal1": return c.heal
		"hlv5", "hlv10": return top(HS.lv)
		"clan1": return int(HC.my >= 0)
		"ta1": return c.ta
		"wm1": return c.wms
		"herem1": return mini(1, GS.lv("herem"))
	return 0
static func ready_(q: Dictionary) -> bool:  # some are passed over until they can be done
	match q.id:
		"hlv5", "hlv10", "sch1": return heroes().size() > 0
		"ta1": return heroes().size() >= 3
		"heal1": return GS.lv("healer") > 0 and (GX.hsum() > 0 or c.heal > 0)
	return true
static func cur() -> Dictionary:
	for q in L: if not mc.has(q.id) and ready_(q): return q
	return {}
static func next(n := 2) -> Array:
	var o := []; var q0 := cur(); var on := false
	for q in L:
		if on and not mc.has(q.id) and ready_(q): o.append(q.t); if o.size() == n: break
		if q == q0: on = true
	return o
static func hint(q: Dictionary) -> String:  # what stands in the way
	if q.ty == "b" and GS.lv(q.k) < 1:
		if GX.sites.has(q.k): return "Барьж байна"
		var r := GX.breq(q.k); return "Гол гэр Lv%d хэрэгтэй" % r if ger() < r else ""
	if GS.upg.has(q.k if q.ty == "b" else "ger"): return "Сайжирч байна"
	if q.ty == "g": var l := GS.low(); if l.size(): return "Эхлээд %d барилгыг Lv%d болго" % [l.size(), ger()]
	return ""
const WH := {met = "Тосгонд явж буй Мөнлиг өвгөнийг дар", honi5 = "Мал цонхонд хонин дээрх зоосны товчийг дар", hro = "Баатар дуудах цонхонд нэг баатар дууд", tat = "Дайн цонхны «Аймгийн дайн»-д дайр", win = "Дайн цонхны аль нэг тулаанд ял", sell = "Зарах цонхонд бараагаа зар", ord = "Захиалгын самбарт бараагаа хүргэ", trp = "Цэргийн хуаранд цэрэг сурга", tup1 = "Цэргийн зэргийг сонгоод «Сайжруулах» дар", gear = "Дархны газарт зэвсэг, хуягаа сайжруул", wsq = "Цех рүүгээ ороод захиалга өг", rs = "Судалгааны цонхонд нэгийг сонгоод эхлүүл", nd = "Наадмын аль нэг тоглоомыг тогло", hlv = "Баатрын сургуульд баатраа суулга", heal1 = "Эмчийн гэрт «Эдгээх» дар", clan1 = "Клан сонгоод элсэх хүсэлт явуул", ta = "3v3 аренд орж тулалд", wm = "Дэлхийн зурагт дайснаа сонгоод цуваа илгээ", wk = "Дэлхийн зурагт улс сонгоод дайр", herem1 = "Хэрмийн цонхонд «Барих» дар", hst = "Баатар цонхонд одыг нь нэм", camp = "Түүхэн аяны бүлгээ дуусга", herd = "Мал цонхонд мал худалдаж ав", col = "Барилга, мал дээр гарсан бөмбөлгийг дар", up = "Аль нэг барилгаа сайжруул"}
const WM := {hero1 = "hro", tat1 = "tat", won = "tat", sell1 = "sell", ord1 = "ord", trp20 = "trp", trp100 = "trp", trp300 = "trp", gear1 = "gear", wsq1 = "wsq", res1 = "rs", nd1 = "nd", sch1 = "hlv", hlv5 = "hlv", hlv10 = "hlv", ta1 = "ta", wm1 = "wm"}
static func how(id: String) -> String: return WH.get(id, WH.get(WM.get(id, ""), ""))
static func bn(k: String) -> String: return "Гол гэр" if k == "ger" else GS.D.bld[k].sn
static func steps(q: Dictionary) -> Array:  # what to do, one after another
	var end := "Дуусмагц энд ирж шагналаа ав"
	if q.ty == "g" or (q.ty == "b" and GS.lv(q.k) >= 1 and GS.lv(q.k) >= ger() and ger() < q.g):
		if GS.upg.has("ger"): return ["Гол гэр сайжирч байна. Дуусахыг хүлээ", end]
		var l := GS.low()
		if l.size(): l.sort_custom(func(a, b): return GS.lv(a) < GS.lv(b)); return ["Эхлээд %s Lv %d болго" % [", ".join(l.slice(0, 3).map(bn)) + (" гэх мэт %d барилгыг" % l.size() if l.size() > 3 else "-г"), ger()], "Дараа нь Гол гэрээ сайжруул", "Энд ирж шагналаа ав"]
		return ["Доорх товчийг дар, Гол гэр нээгдэнэ", "«Сайжруулах» товчийг дар", end]
	if q.ty == "b":
		var n: String = bn(q.k)
		if GS.lv(q.k) < 1:
			if ger() < GX.breq(q.k): return ["Эхлээд Гол гэрээ Lv %d болго" % GX.breq(q.k), "Дараа нь %s барина" % n]
			if GX.sites.has(q.k): return ["Ажилчин %s барьж байна. Түр хүлээ" % n, end]
			return ["Доорх товчийг дараад «Барих» дар", "Газраа сонгоод «Тавих» дар", "Баригдмагц энд ирж шагналаа ав"]
		if GS.upg.has(q.k): return ["%s сайжирч байна. Дуусахыг хүлээ" % n, end]
		return ["Доорх товчийг дар, %s нээгдэнэ" % n, "«Сайжруулах» товчийг дар", end]
	return ["Доорх товчийг дар", how(q.id) if how(q.id) else "Даалгавраа биелүүл", "Энд ирж шагналаа ав"]
# everything that can be taken on one page (0 quests, 1 day, 2 week)
static func bag(p: int) -> Array:
	var o := []; var q := cur()
	if p == 0:
		if q and val(q) >= q.g: o.append(take)
		if cdone(ccur()): o.append(ctake)
		if tdone(): o.append(ttake)
		for s in side()[0]: o.append(stake.bind(s))
	elif p == 1:
		for x in D.dq: if not day.cl.has(x[0]) and dgo(x[0]) >= x[2]: o.append(dtake.bind(x))
		for x in day.pk: if not day.xl.has(x[0]) and dgo(x[0]) >= x[2]: o.append(xtake.bind(x, false))
		if day.cl.size() >= D.dq.size() and not day.box: o.append(dbox)
		if day.xl.size() >= 3 and not day.xb: o.append(xbox.bind(false))
	else:
		for x in WEEK: if not wk.cl.has(x[0]) and dgo(x[0], true) >= x[2]: o.append(xtake.bind(x, true))
		if wk.cl.size() >= WEEK.size() and not wk.box: o.append(xbox.bind(true))
	return o
static func all(p: int) -> void:
	HU.hold = []; for i in 60:
		var b := bag(p); if b.is_empty(): break
		b[0].call()
	var L := HU.sum(HU.hold); HU.hold = null; HU.give([], "Даалгаврын шагнал") if L.is_empty() else HU.W.find("rw").show("Даалгаврын шагнал", "", L)
static func sval(s: Dictionary) -> int:
	match s.id:
		"won": return c.won
		"trp": return troops()
		"hro": return heroes().size()
		"hlv": return top(HS.lv)
		"hst": return top(func(h): return int(HS.own.get(h, 0)))
		"gear": return gear()
		"rs": return studies()
		"wm": return c.wms
		"wk": return WG.own.size()
		"camp": return chap()
		"herd": return GX.herd()
	return c.get(s.id, 0)
# ---- prizes
static func rnd(x: float) -> float: x = maxf(10, x); var p := pow(10, maxi(1, int(floorf(log(x) / log(10) + 1e-9)) - 1)); return roundf(x / p) * p
static func rw(l: int, m: float, ex := {}) -> Dictionary:
	l = mini(l, 25); var K: float = D.lvk[l]; var r := {wood = rnd(15 * K * m), grain = rnd(10 * K * m)}
	if l >= 6: r.stone = rnd(3 * K * m)
	r.gold = rnd(maxf(D.gc[l] * 0.02, 40 * l) * m); r.merge(ex); return r
static func list(r: Dictionary) -> Array:
	var o := []; for k in r:
		if k == "alt": o += HU.ga("once", r[k])
		elif r[k]: o.append([str(k), r[k]] if RES.has(k) else ["it", r[k], str(k)])
	return HU.sum(o)
static func srw(s: Dictionary, i: int) -> Dictionary:
	var x := {}; for k in s.it: x[k] = s.it[k] * (1 + i / 2)
	if i >= 3: x.alt = 1
	return rw(maxi(int(s.u), ger()), 0.8 + 0.4 * i, x)
static func crw(i: int) -> Dictionary: return rw(maxi(2, ger()), 1 + 0.08 * i, {t1 = 1 + i / 4})
static func trw() -> Dictionary: return rw(maxi(2, ger()), 1.2, {t1 = 1})
static func take() -> void: var q := cur(); if q and val(q) >= q.g: mc[q.id] = 1; EC.gain(15 + 2 * ger()); HU.give(list(q.r), "Даалгавар биеллээ", q.t)
static func stake(s: Dictionary) -> void:
	var i: int = sc[s.id]; if i >= s.T.size() or sval(s) < s.T[i]: return
	sc[s.id] = i + 1; EC.gain(10 + ger()); HU.give(list(srw(s, i)), "Даалгавар биеллээ", s.t[i])
static func side() -> Array:  # [ready, in work, locked, first level that opens more]
	var a := []; var b := []; var lk := 0; var lo := 99
	for s in D.S:
		if sc[s.id] >= s.T.size(): continue
		if ger() < s.u: lk += 1; lo = mini(lo, int(s.u)); continue
		(a if sval(s) >= s.T[sc[s.id]] else b).append(s)
	return [a, b, lk, lo]
static func ccur() -> int:
	for i in D.camp.size(): if not cc.has(i): return i
	return -1
static func cdone(i: int) -> bool: return i >= 0 and i < chap()
static func ctake() -> void: var i := ccur(); if cdone(i): cc[i] = 1; EC.gain(15 + 2 * i); HU.give(list(crw(i)), "Түүхэн аян", "%d-р бүлэг" % (i + 1))
# ---- the enemy that fits the player's strength
static func pick_tg(no := "", mn := 0.0) -> Dictionary:
	var pw := WG.power(); var E: Array = D.tg.filter(func(e): return e.id != no and WG.left(e.id) <= 0); if E.is_empty(): return {}
	var fit := E.filter(func(e): return WG.str_of(e) <= pw * 0.95); fit.sort_custom(func(a, b): return WG.str_of(a) > WG.str_of(b)); var new := func(e): return e.t == "kingdom" and not WG.own.has(e.id)
	var pickd := {}
	if mn > 0: var up := fit.filter(func(e): return WG.str_of(e) > mn); up.reverse(); var n := up.filter(new); pickd = n[0] if n else up[0] if up else {}
	if pickd.is_empty(): var n := fit.filter(new); pickd = n[0] if n else fit[0] if fit else {}
	if pickd.is_empty(): E.sort_custom(func(a, b): return WG.str_of(a) < WG.str_of(b)); pickd = E[0]
	return {e = pickd, w = WG.own.get(pickd.id, 0), cd = WG.cd.get(pickd.id, 0.0), p = WG.str_of(pickd)}
static func tname(e: Dictionary) -> String: return e.n + " улс" if e.t == "kingdom" else "Дээрэмчдийн бааз Lv%d" % e.lv
static func tdone() -> bool: return tg.size() > 0 and (WG.own.get(tg.e.id, 0) > tg.w if tg.e.t == "kingdom" else WG.cd.get(tg.e.id, 0.0) > tg.cd)
static func ttake() -> void: if tdone(): var e: Dictionary = tg.e; var p: float = tg.p; tgn += 1; EC.gain(12 + ger()); tg = pick_tg(e.id, p); HU.give(list(trw()), tname(e), "Ялалтын шагнал")
# ---- day, week
static func drw(q: Array) -> Array: return [["gold", q[3] * ger()]] + ([["alt", q[4]]] if q[4] else [])
static func xrw(week: bool) -> Array: return HU.sum([["gold", 500 * EC.pl + 1000]] + HU.ga("wkq", 2)) if week else [["gold", 60 * EC.pl + 200]]
static func dgo(k: String, week := false) -> int: return (wk if week else day).c.get(k, 0)
static func dtake(q: Array) -> void: if not day.cl.has(q[0]) and dgo(q[0]) >= q[2]: day.cl[q[0]] = 1; EC.gain(10); HU.give(drw(q), "Өдрийн даалгавар", q[1])
static func dbox() -> void: if day.cl.size() >= D.dq.size() and not day.box: day.box = true; HU.radd(5); EC.gain(40); HU.give([["gold", 300 * ger()], ["alt", 5], ["stn", 10], ["rel", 1, 1]], "Өдрийн сав")
static func xtake(q: Array, week: bool) -> void:
	var m: Dictionary = wk.cl if week else day.xl; if m.has(q[0]) or dgo(q[0], week) < q[2]: return
	m[q[0]] = 1; EC.gain(25 if week else 8); HU.give(xrw(week), "7 хоногийн даалгавар" if week else "Нэмэлт даалгавар", q[1] % GS.f(q[2]))
static func xbr(week: bool) -> Array: return HU.sum([["gold", (3000 if week else 250) * EC.pl]] + (HU.ga("wk", 20) if week else HU.ga("dqx", 2)) + [["stn", 40 if week else 10]])
static func xbox(week: bool) -> void:
	if week and wk.cl.size() >= WEEK.size() and not wk.box: wk.box = true; HU.radd(10); EC.gain(150); HU.give(xbr(true), "7 хоногийн сав")
	elif not week and day.xl.size() >= 3 and not day.xb: day.xb = true; EC.gain(40); HU.give(xbr(false), "Өдрийн нэмэлт сав")
static func wleft() -> String: var s := CW.left(); return "%d өдөр %d цаг" % [s / 86400, int(s / 3600) % 24]
# ---- red dots: quests, day, week
static func dots() -> Array:
	open(); var a := side(); var q := cur(); var d := 0; var e := 0
	for x in D.dq: d += int(not day.cl.has(x[0]) and dgo(x[0]) >= x[2])
	for x in day.pk: d += int(not day.xl.has(x[0]) and dgo(x[0]) >= x[2])
	for x in WEEK: e += int(not wk.cl.has(x[0]) and dgo(x[0], true) >= x[2])
	return [a[0].size() + int(q.size() > 0 and val(q) >= q.g) + int(cdone(ccur())) + int(tdone()), d + int(day.cl.size() == D.dq.size() and not day.box) + int(day.xl.size() == 3 and not day.xb), e + int(wk.cl.size() == WEEK.size() and not wk.box)]
