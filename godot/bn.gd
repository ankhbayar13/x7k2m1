class_name BN
# What the menu's windows know: the sum of all lasting effects (studies, wonders, laws, the council's decree, clan studies), the season,
# the energy card, letters, the day's three opponents and Naadam. Same numbers as index.html (rsb, zsB, hrB, aliTB) and bal/rk.js.
# Test data only: nothing is saved.
static var law := {}; static var rv := -1; static var rc := {}
static func r(k: String) -> float:
	if rv != GS.ver: rv = GS.ver; rc = {}
	if rc.has(k): return rc[k]
	var v := 0.0; var D := HU.D; if D.is_empty(): return 0.0
	for id in GS.tal.l: v += float(D.ef.get(id, {}).get(k, 0.0)) * int(GS.tal.l[id])
	for w in [["hk", "khk"], ["ls", "lsm"], ["hs", "hsm"]]: for i in mini(5, GS.lv(w[1])): v += float(D.wef[w[0]][i].get(k, 0.0))
	for l in D.law: if law.has(l.id): v += float(l.ef.get(k, 0.0))
	if HC.hr.has("a") and HC.hr.u > GS.now() and HC.my >= 0: v += float(D.dec[HC.hr.a].ef.get(k, 0.0))
	if HC.my >= 0 and HC.cl.size() and HC.cl[HC.my].has("te"): for t in D.clan.te: if t.k == k: v += float(t.v) * HC.tlv(t)
	rc[k] = v; return v
static func sell() -> float: return 1 + 0.25 * (1 - exp(-maxf(0, r("eco_sell")) / 0.6))
static func cool() -> float: return 1 - minf(0.5, r("cul_cd"))

# ---- laws: points 3 + level / 4
static func budget() -> int: return 3 + EC.pl / 4
static func used() -> int:
	var u := 0; for l in HU.D.law: if law.has(l.id): u += int(l.c)
	return u
static func toggle(l: Dictionary) -> void:
	if law.has(l.id): law.erase(l.id)
	elif used() + int(l.c) > budget(): GS.say("Хуулийн оноо хүрэлцэхгүй"); return
	else: law[l.id] = 1; GS.say("Хууль батлагдлаа")
	GS.ver += 1

# ---- the season: two months, the first one began in December 2026 (time of Ulaanbaatar)
const S0 := 2026 * 12 + 11; const JR := [[5, [["gold", 2000]]], [10, [["alt", 10]]], [20, [["alt", 20]]], [40, [["alt", 30]]], [60, [["alt", 50], ["gold", 10000]]]]; const SREW := [[2000, 5], [5000, 10], [10000, 20], [20000, 35], [35000, 50], [50000, 80], [80000, 120]]
static var jgot := {}; static var best := 0
static func ub() -> Dictionary: return Time.get_datetime_dict_from_unix_time(int(GS.now()) + 8 * 3600)
static func month() -> int: var d := ub(); return int(d.year) * 12 + int(d.month) - 1
static func sno() -> int: return maxi(1, (month() - S0) / 2 + 1)
static func sleft() -> float: var m := maxi(S0, month()); var k := m - posmod(m - S0, 2) + 2; return maxf(0, Time.get_unix_time_from_datetime_dict({year = k / 12, month = k % 12 + 1, day = 1, hour = 0, minute = 0, second = 0}) - 8 * 3600 - GS.now())
static func days(s: float) -> String: return "%d өдөр" % ceili(s / 86400) if s >= 86400 else "%d цаг" % maxi(1, ceili(s / 3600))
static func jready() -> int: return JR.filter(func(j): return CP.sn >= j[0] and not jgot.has(j[0])).size()
static func jnext() -> int:
	for j in JR: if not jgot.has(j[0]): return j[0]
	return 60
static func jtake(j: Array) -> void:
	if CP.sn < j[0] or jgot.has(j[0]): return
	jgot[j[0]] = 1; var L := []; for q in j[1]: L += HU.ga("once", q[1]) if q[0] == "alt" else [q]
	if j[0] == 20:
		if HS.has("sorkhan"): HS.sh["sorkhan"] = HS.shn("sorkhan") + 3
		else: HS.own["sorkhan"] = 1; HS.lvl["sorkhan"] = 1; HS.newh["sorkhan"] = 1
		GS.say("Сорхон шар танай баатруудад нэгдлээ")
	HU.give(HU.sum(L), "Улирлын аялал", "%d тулаан" % j[0])

# ---- energy and coins
static func efree() -> float: return maxf(0, CP.free_at - GS.now())
static func ego() -> void: if efree() <= 0: CP.free_at = GS.now() + 4 * 3600; CP.fill(25, CP.STM + 25); GS.say("+25 тэнхээ")
static func ebuy() -> void: if HU.spend(20): CP.fill(50, 9999); GS.ver += 1; GS.say("+50 тэнхээ")
static func coins(p: Dictionary) -> void: if HU.spend(p.a): GS.res.gold += p.g; GS.ver += 1; GS.say("+%s зоос" % GS.f(p.g))

# ---- letters
static var red := {}
static func unread() -> int: return maxi(0, HU.D.mail.size() - red.size())
static func letter(t: String, b: String) -> void:  # a new letter on top
	if HU.D.is_empty(): return
	HU.D.mail.push_front([t, b]); var o := {}; for i in red: o[i + 1] = 1
	red = o
static func read(i := -1) -> void:
	if i >= 0: red[i] = 1
	else: for j in HU.D.mail.size(): red[j] = 1
	GS.ver += 1

# ---- «Тэмцээн»: three opponents a day
const ARR := [["Шинэ дайчин", 0], ["Мянгат", 150], ["Зуут", 400], ["Түмэн", 800], ["Жанжин", 1400], ["Их хаан", 2200]]; const ARN := ["Мэргид", "Татар", "Тайчууд", "Найман", "Хэрэйд", "Жалайр", "Хонгирад", "Уйгур", "Тангуд", "Хиргис"]
static var tu := {r = 0, w = 0, l = 0, n = 0, d = -1}
static func tday() -> int: return int((GS.now() + 8 * 3600) / 86400)
static func tnew() -> void: if tu.d != tday(): tu.d = tday(); tu.n = 0
static func trank() -> Array:
	var x: Array = ARR[0]; for a in ARR: if tu.r >= a[1]: x = a
	return x
static func tfoes() -> Array:
	var P := maxf(150, WG.power()); var o := []; for i in 3: var p := roundf(P * [0.85, 1.1, 1.4][i]); o.append({i = i, n = ARN[posmod(hash("%d.%d" % [tday(), i]), 10)] + " " + ["отог", "цэрэг", "жанжин"][i], p = p, pts = [15, 25, 40][i], g = roundf(p * 0.15), m = roundf(p * 0.04), bi = i * 2, c = [6, 3, 9][i]})
	return o
static func tpay() -> bool:
	tnew(); if tu.n >= 5 and not HU.spend(5): return false
	tu.n += 1; return true
static func tend(won: bool, o: Dictionary) -> String:
	if won: tu.r += o.pts; tu.w += 1; HQ.did("win"); EC.passed(5); HU.paid("war", 1); return "+%d оноо" % o.pts
	tu.l += 1; tu.r = maxi(0, tu.r - roundi(o.pts / 2.0)); return "−%d оноо" % roundi(o.pts / 2.0)
static func passn(n: float) -> int: return roundi(n * (1 + r("cul_pass")))

# ---- Naadam. Games themselves come later; the days, the fees, the titles and the training are here.
const TRN := {horseS = ["Дааганы хурд", {meat = 4, milk = 3}, 40], horseL = ["Морины тэсвэр", {meat = 5, grain = 3}, 50], wrest = ["Бөхийн хүч", {meat = 6, milk = 4}, 50], arch = ["Харваачийн сур", {wood = 4, gold = 20}, 40]}
const GM := {a = ["Сур харвалт", ["arch"]], r = ["Хурдан морь", ["horseS", "horseL"]], w = ["Үндэсний бөх", ["wrest"]]}
const AHOW := ["1-р шат давах", "3-р шат давах", "4-р шат давах", "5-р шатыг давах", "5-р шатыг 5 удаа давах", "5-р шатыг 20 удаа давж, нэг тоглолтод 15 сумнаас 10+ голд онох"]; const AALT := [1, 3, 5, 10, 20, 50]
const RHOW := ["Анх удаа айрагдах (эхний 3)", "5 удаа айрагдах", "3 удаа түрүүлэх", "10 удаа түрүүлэх", "25 удаа түрүүлэх"]; const RALT := [1, 3, 10, 25, 50]
const WST := [["Сумын наадам", "өдөр бүр", [[0, 5], [1, 6]]], ["Аймгийн наадам", "3 хоног тутам", [[2, 5], [3, 6], [4, 7], [5, 8], [6, 0], [7, 0]]], ["Улсын наадам", "ням гараг бүр", [[8, 5], [9, 6], [10, 7], [11, 8], [12, 9], [13, 0], [14, 0], [15, 0]]]]; const WALT := [0, 0, 0, 0, 0, 50, 60, 70, 0, 0, 0, 100, 120, 130, 140, 150]; const WCOL := ["7fe08a", "7ec8ff", "ffd770"]
static var nt := {}; static var ntT := {}; static var nd := {a = {n = 0, best = 0, t = -1}, r = {n = 0, best = 0, t = -1}, w = {n = 0, best = 0, t = -1}}
static func nl(k: String) -> int: return int(nt.get(k, 0))
static func ncost(k: String) -> Dictionary:
	var o := {}; for x in TRN[k][1]: o[x] = roundf(TRN[k][1][x] * (1 + nl(k) * 0.6))
	return o
static func ntrain(k: String) -> void:
	if ntT.get(k, 0.0) > GS.now() or nl(k) >= 10: return
	var c := ncost(k); if not GS.has(c): GS.say("Нөөц хүрэхгүй байна"); return
	GS.pay(c); nt[k] = nl(k) + 1; ntT[k] = GS.now() + TRN[k][2] * (1 + nl(k) * 0.3) / (1 + 0.15 * GS.lv("naadamring")); EC.gain(25); GS.ver += 1; GS.say("%s: %d-р түвшин" % [TRN[k][0], nl(k)])
static func ntitle(g: String) -> String: var t: int = nd[g].t; return "" if t < 0 else HU.D[{a = "art", r = "rat", w = "wrt"}[g]][t]
static func elig(k: int, d: int) -> bool: return k == 0 or (k == 1 and d % 3 == 0) or (k == 2 and (d + 4) % 7 == 0)
static func wev(k: int) -> Array:  # [opens at, closes at] of the next festival; from 19 to 23 o'clock
	var d0 := tday(); for i in 10:
		var d := d0 + i; if not elig(k, d): continue
		var a := d * 86400.0 - 8 * 3600 + 19 * 3600; if a + 4 * 3600 > GS.now(): return [a, a + 4 * 3600, i]
	return [0.0, 0.0, 0]
static func wlock(k: int) -> String: var t: int = nd.w.t; return "" if k == 0 or (k == 1 and t >= 1) or (k == 2 and t >= 5) else "«%s» болсны дараа" % HU.D.wrt[1 if k == 1 else 5]
static func dhm(s: float) -> String: var m := int(s / 60); return "%d хоног %d цаг" % [m / 1440, m % 1440 / 60] if m >= 1440 else "%d цаг %d мин" % [m / 60, m % 60] if m >= 60 else "%d мин" % maxi(1, m)
