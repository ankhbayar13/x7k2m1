class_name CW
# The clan war: two clans fight for a week; a beaten base of the other clan brings points. Same rules as index.html (wmOpp, wmCwPts, WM_TAC, cwClaim).
# Clan mates and the other clan are samples until the login step. Nothing is saved.
const CL := [["Хэнтий", "e0b030"], ["Онон", "d9534f"], ["Хэрлэн", "e67e22"], ["Хангай", "2e86c1"], ["Алтай", "8e44ad"], ["Говь", "16a085"], ["Туул", "95a5a6"], ["Хөвсгөл", "27ae60"], ["Сэлэнгэ", "c0392b"], ["Орхон", "5dade2"], ["Архангай", "1abc9c"], ["Дорнод", "e84393"], ["Сүхбаатар", "d35400"], ["Увс", "3498db"], ["Завхан", "6c5ce7"], ["Ховд", "fd79a8"], ["Баянхонгор", "b8860b"], ["Өвөрхангай", "00b894"], ["Дундговь", "a29bfe"], ["Өмнөговь", "e17055"]]
const TAC := [["Хуурамч ухрах", "heavy"], ["Сумны шуурга", "cav"], ["Бүслэлт", "archer"], ["Хоёр жигүүр", ""]]; const TI := {heavy = "b_inf", cav = "b_cav", archer = "b_arch"}
const NICK := ["Батзориг", "Сарнай", "Тэнгис", "Оюука"]
static var my := 0; static var own := 0; static var B := []; static var wk := -1; static var got := false; static var LAST := {a = 412, b = 377, own = 35}
static func week() -> int: return int((GS.now() + 8 * 3600) / 604800)
static func left() -> float: return (week() + 1) * 604800.0 - 8 * 3600 - GS.now()
static func opp() -> int:  # every week another clan
	var n := CL.size(); var m := n - 1; var h := n / 2; var r := week() % m
	if my == m: return (r * h) % m
	var y := posmod(r - my, m); return m if y == my else y
static func bases() -> Array:
	if wk == week() and B.size(): return B
	if wk >= 0 and wk != week(): own = 0
	wk = week(); B = []; var P := maxf(150, WG.power()); var R := RandomNumberGenerator.new(); R.seed = wk * 97 + opp(); var N := NICK.duplicate()
	for i in 6:
		var real := i in [1, 4]; var nm: String = N.pop_at(R.randi() % N.size()) if real else "Клан цэрэг %d" % (i + 1)
		B.append({id = "cw%d" % i, n = nm, p = roundf(P * (0.65 + 0.13 * i)), ty = ["heavy", "cav", "archer"][(i + wk) % 3], real = real})
	return B
static func total() -> Array: return [214 + own, 198 + int(GS.now() / 3600) % 24]  # sample points of the clan mates
static func right(e: Dictionary, t: int) -> bool: return t >= 0 and TAC[t][1] == e.ty
static func pts(e: Dictionary, t: int) -> int:
	var a := clampf(roundf(15 * e.p / maxf(150, WG.power())), 5, 30) * (1.5 if e.real else 1.0); return int(roundf(a)) + (2 if right(e, t) else 0)
static func might(e: Dictionary, t: int) -> float: return maxf(30, roundf(e.p * (0.78 if right(e, t) else 0.95 if t == 3 else 1.0)))
static func prize(e: Dictionary, t: int) -> Array: var k := 1.4 if right(e, t) else 1.1 if t == 3 else 1.0; return [["gold", roundf(e.p * 0.3 * k)], ["meat", roundf(e.p * 0.12 * k)], ["alt", 1.0]]
static func attack(main, e: Dictionary, t: int) -> void:
	if WG.left(e.id) > 0: GS.say("%s дараа" % GS.tm(WG.left(e.id))); return
	var q := pts(e, t); var P := prize(e, t)
	WG.fight(main, {n = e.n, p = might(e, t), ty = e.ty, kt = "clan", bi = 3, g = P[0][1], m = P[1][1], alt = 1}, func(r: Dictionary) -> void:
		if r.win: own += q; EC.gain(30); EC.passed(8); WG.cd[e.id] = GS.now() + 1800
		main.win.open("clanwar"); GS.say("+%d оноо" % q if r.win else "Ялагдлаа. Оноо аваагүй"))
static func won_last() -> bool: return LAST.a > LAST.b and LAST.own > 0
static func claim() -> void:
	if got or not won_last(): return
	got = true; var g := roundf(maxf(500, WG.power()) * 0.8); g += 8 * 300 * maxi(1, GS.lv("ger")); EC.passed(30); GS.add("gold", g); GS.ver += 1; GS.say("+%s зоос" % GS.f(g))
