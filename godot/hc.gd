class_name HC
# Friends, clans, chat: rules of the current game (p32/alli*.js, clan*.js, chat, bal/frh.js) on made-up people.
# No server: everything here is invented for the test and forgotten when the game closes. HC.X = the tables (hud.json "clan").
static var X := {}; static var my := 0; static var cl := []; static var ch := {}; static var pid := {}; static var seen := {}
static var a := {co = 6200, da = 11400, dd = 300, dw = 2600, hp = 40, gl = 6, rcl = 1, don = 3, shop = {}, rq = null}  # what the player has given and got
static var hp := []; static var logs := []; static var reqs := []; static var ask := -1; static var last := 0.0; static var hr := {}
const BUY := 3000; const SL0 := 20; const SLP := 10; const SLC := 1000; const MAX := 100; const TT := ["Гишүүн", "Жанжин", "Ноён", "Тайж", "Мэргэн", "Бэхи"]; const MP := [0, 2000, 5000, 10000, 25000, 50000]
const NM := ["Арслан", "Бүргэд", "Барс", "Ирвэс", "Шонхор", "Тайга", "Салхи", "Хулан", "Буга", "Тэнгэр", "Начин", "Чоно", "Аянга", "Манан", "Гал", "Мөрөн", "Хад", "Нар", "Сар", "Цас", "Талын", "Дөл", "Зээрд", "Бор"]
static func open() -> void:
	if X.size(): return
	HS.open(); X = HU.D.clan; my = CW.my; var R := RandomNumberGenerator.new(); R.seed = 77; var H: Array = HU.D.hero.map(func(h): return h[0]); var P := WG.rank(); HU.folk = []
	for i in NM.size():
		var l := R.randi_range(9, 34); var hs := H.duplicate(); for j in hs.size(): var z := R.randi_range(j, hs.size() - 1); var q = hs[j]; hs[j] = hs[z]; hs[z] = q
		hs = hs.slice(0, R.randi_range(6, 18)); var pw := roundf(P * (0.35 + R.randf() * 1.5) / 10) * 10; var b := R.randi_range(40, 900); var ta := R.randi_range(12, 90); var cp := R.randi_range(10, 120)
		HU.folk.append({i = i, id = 100100 + i * 37, name = "Жишээ " + NM[i], l = l, pw = pw, c = my if i < 11 else R.randi_range(1, 19) if i < 21 else -1, sp = "npc%d" % (i % 12 + 1) if i % 3 else hs[0], fr = ["0", "r", "0", "w", "k", "0"][i % 6], bg = "s1" if i % 5 == 0 else "0", bn = i % 7 == 0, vip = i % 4 == 1,
			pvt = i % 6 == 4, ti = "", kz = R.randi_range(0, 9), er = R.randi_range(860, 2150), b = b, w = int(b * (0.4 + R.randf() * 0.4)), ms = R.randi_range(1, 14), ta = [ta, int(ta * (0.35 + R.randf() * 0.4))], cp = [cp, int(cp * (0.6 + R.randf() * 0.35))], hc = hs.size(), tp = [[hs[0], 80, 51], [hs[1], 44, 27], [hs[2], 30, 14]], sg = [[hs[0], int(pw * 0.2)], [hs[1], int(pw * 0.17)], [hs[2], int(pw * 0.14)]], hs = hs,
			wr = R.randi_range(0, 7), at = R.randi_range(0, 3), rt = R.randi_range(0, 3), ger = mini(25, l / 2 + 2), t = [0, 0, 240, 3600, 0, 9000, 86400, 0, 20000, 260000, 5400][i % 11], f = 1 if i in [1, 4, 8, 12, 15, 21] else 3 if i in [13, 22] else 0, tt = [2, 1, 0, 0, 3, 0, 4, 0, 0, 5, 0][i] if i < 11 else 0, cs = R.randi_range(0, 90), dd = R.randi_range(0, 900), dw = R.randi_range(300, 6000)})
		var x: Dictionary = HU.folk[-1]; x.cl = nm(x.c) + " клан" if x.c >= 0 else "Клангүй"
	for i in 20: cl.append({ow = -2 if i in [6, 13, 17] else -1 if i == my else (HU.folk.filter(func(f): return f.c == i).map(func(f): return f.i) + [-3])[0], sl = SL0 + 10 * R.randi_range(0, 3), jm = i % 2, mp = MP[R.randi_range(0, 3)] if i != my else 0, an = "", wb = 0.0, wu = false, n = R.randi_range(3, 17), ex = roundf(P * R.randf_range(3, 14)), ls = R.randi_range(20, 900), cu = R.randi_range(10, 500), nm = ""})
	cl[my].an = "Туршилтын мэдэгдэл: Бямба гарагт клан дайн, бүгд орно"; cl[my].pt = 27400; cl[my].te = {d1 = 3000, d2 = 900, d3 = 5200, d4 = 800, c1 = 2600, c2 = 900, r1 = 1000}
	HU.me.cl = nm(my) + " клан"; HU.me.c = my
	hp = [{i = 2, s = "Тариалан · Lv 9", h = 4, mx = 5, d = false}, {i = 5, s = "Эмчилгээ · 120 цэрэг", h = 1, mx = 5, d = false}, {i = 0, s = "Гол гэр · Lv 14", h = 5, mx = 5, d = false}, {i = 7, s = "Цэргийн шат ахиулалт · 60", h = 2, mx = 5, d = true}]
	reqs = [22, 23, 21]; var n := GS.now()
	logs = [["war", 1, 24, n - 900], ["tech", -5, 3, n - 4000, "Алт угаалга"], ["help", 4, 6, n - 7200], ["join", 10, 0, n - 30000], ["lvl", -4, 7, n - 41000], ["title", 0, 2, n - 90000], ["war", 3, 41, n - 95000], ["leave", 18, 0, n - 130000], ["ann", -1, 0, n - 131000], ["slot", -4, 30, n - 170000], ["war", -1, 35, n - 180000], ["buy", -1, 0, n - 260000]]
	ch = {w = [[3, "Туршилтын зурвас: сайн уу, бүгдээрээ", 5200], [7, "Арена дээр хэн тулах вэ?", 4100], [-1, "Би орно", 3900], [12, "Клан хайж байна", 2600], [15, "Хангай клан нээлттэй, ороорой", 2400], [1, "Модны үнэ маргааш өснө гэсэн", 900], [20, "Баярлалаа", 300]],
		c = [[0, "Туршилтын кланы чат. Өнөөдөр хэн тусалж чадах вэ?", 7000], [4, "Гол гэрт минь туслаарай", 5000], [-1, "Тусаллаа", 4800], [2, "Дайны оноо 214 боллоо", 1200]], d1 = [[1, "Сайн уу? Туршилтын хувийн зурвас", 8000], [-1, "Сайн, чи?", 7900], [1, "3v3 тулъя", 600]], d8 = [[8, "Клан дайнд бэлэн үү?", 3000]]}
	for k in ch: for m in ch[k]: m[2] = n - m[2]
	seen = {w = n - 1000, c = n - 2000, d1 = n - 700, d8 = n}
# ---- people
static func who(i: int) -> Dictionary: return HU.folk[i] if i >= 0 else HU.me
static func name(i: int) -> String: return HU.folk[i].name if i >= 0 else HU.me.name if i == -1 else "Жишээ Хаан" if i == -3 else nm(my) if i == -4 else "Технологи"
static var pf := -1; static var pv := 0.0  # the player's own power is counted once a frame: sorting a list asks for it many times
static func pw(i: int) -> float:
	if i >= 0: return HU.folk[i].pw
	if pf != Engine.get_process_frames(): pf = Engine.get_process_frames(); pv = WG.rank()
	return pv
static func lvl(i: int) -> int: return HU.folk[i].l if i >= 0 else EC.pl
static func ago(s: float) -> String: return "онлайн" if s < 900 else "%d мин" % (s / 60) if s < 3600 else "%d цаг" % (s / 3600) if s < 86400 else "%d өдөр" % (s / 86400)
static func friends() -> Array: var L := HU.folk.filter(func(f): return f.f == 1); L.sort_custom(func(x, y): return x.pw > y.pw); return L.map(func(f): return f.i)
static func asked() -> Array: return HU.folk.filter(func(f): return f.f == 3).map(func(f): return f.i)
static func top() -> Array: var L := range(-1, HU.folk.size()); L.sort_custom(func(x, y): return pw(x) > pw(y)); return L
# ---- clans
static func nm(k: int) -> String: return cl[k].nm if cl.size() > k and cl[k].nm else HU.D.clan.n[k][0]
static func col(k: int) -> Color: return Color(HU.D.clan.n[k][1])
static func mem(k: int) -> Array: var L: Array = HU.folk.filter(func(f): return f.c == k).map(func(f): return f.i) + ([-1] if k == my else []); L.sort_custom(func(x, y): return pw(x) > pw(y)); return L
static func cnt(k: int) -> int: return mem(k).size() if k == my else cl[k].n
static func force(k: int) -> float:
	if k != my: return cl[k].ex
	var s := 0.0; for i in mem(k): s += pw(i)
	return s
static func king(k: int) -> bool: return cl[k].ow == -1
static func title(i: int) -> int: return HU.folk[i].tt if i >= 0 else 0
static func rank(i: int) -> int: return 5 if cl[my].ow == i else [1, 4, 3, 2, 2, 2][title(i)]
static func lv() -> Array:  # level, points in it, points needed
	var l := 1; var r: float = cl[my].pt; while l < 50 and r >= 2000 + 600 * (l - 1): r -= 2000 + 600 * (l - 1); l += 1
	return [l, r, 0 if l >= 50 else 2000 + 600 * (l - 1)]
static func log_(e: String, i: int, v: int, s := "") -> void: logs.push_front([e, i, v, GS.now(), s])
static func gain(n: int, pts: int) -> void:
	a.da += n; a.dd += n; a.dw += n; if pts <= 0 or my < 0: return
	var l: int = lv()[0]; cl[my].pt += pts; if lv()[0] > l: log_("lvl", -4, lv()[0]); GS.say("Клан %d-р түвшинд хүрлээ" % lv()[0])
static func join(k: int) -> void:
	if my >= 0: GS.say("Эхлээд одоогийн кланаасаа гарна"); return
	if cnt(k) >= cl[k].sl: GS.say("Клан дүүрсэн"); return
	if WG.power() < cl[k].mp: GS.say("Хүч дутаж байна"); return
	if cl[k].jm: ask = k; GS.say("Хүсэлт илгээлээ"); return
	set_my(k); GS.say(nm(k) + " кланд нэгдлээ")
static func set_my(k: int) -> void:
	my = k; ask = -1; if k < 0: HU.me.cl = "Клангүй"; return
	HU.me.cl = nm(k) + " клан"; CW.my = k; if not cl[k].has("pt"): cl[k].pt = 9000; cl[k].te = {}
static func leave() -> void:
	if king(my): GS.say("Хаан кланаасаа гарч болохгүй"); return
	set_my(-1); GS.say("Кланаас гарлаа")
static func buy(k: int) -> void:
	if my >= 0 and king(my): GS.say("Чи аль хэдийн Хаан"); return
	if HU.spend(BUY): cl[k].ow = -1; set_my(k); log_("buy", -1, 0); GS.say("Чи %s кланы Хаан боллоо" % nm(k))
static func slots() -> void: if cl[my].sl < MAX and HU.spend(SLC): cl[my].sl += SLP; log_("slot", -4, cl[my].sl); GS.say("Слот %d боллоо" % cl[my].sl)
static func banner() -> void: if not cl[my].wu: cl[my].wu = true; cl[my].wb = GS.now() + 86400; log_("banner", -1, 0); GS.say("Дайны туг мандлаа. 24 цаг оноо ×1.5")
static func give(i: int) -> void: cl[my].ow = i; HU.folk[i].tt = 0; log_("give", i, 0); GS.say(name(i) + " кланы Хаан боллоо")
static func kick(i: int) -> void: HU.folk[i].c = -1; HU.folk[i].cl = "Клангүй"; log_("kick", i, 0); GS.say("Гишүүнийг хаслаа")
static func answer(i: int, yes: bool) -> void:
	reqs.erase(i)
	if yes and cnt(my) < cl[my].sl: HU.folk[i].c = my; HU.folk[i].cl = nm(my) + " клан"; HU.folk[i].tt = 0; log_("join", i, 0)
# ---- help
static func hopen() -> Array: return hp.filter(func(r): return not r.d and r.h < r.mx)
static func help(L: Array) -> void:
	var g := 0
	for r in L: r.d = true; r.h += 1; var q := mini(10, 300 - a.hp); a.hp += q; g += q; gain(q, q); a.co += q / 2
	if L.size(): GS.say("%d гишүүнд тусаллаа%s" % [L.size(), " · +%d оноо" % g if g else ""])
	if L.size() > 1: log_("help", -1, L.size())
static func jobs() -> Array: return GX.jobs("b") + GX.jobs("t")
static func help_me(j: String) -> void: a.rq = {j = j, n = 0, t = GS.now()}; GS.say("Тусламж хүслээ")
static func help_step() -> void:  # clan mates answer one by one, each cuts 3 % (5 at most)
	if a.rq == null: return
	if GX.job(a.rq.j) == null: a.rq = null; return
	if a.rq.n < 5 and GS.now() - a.rq.t > 6 * (a.rq.n + 1): a.rq.n += 1; GX.cut(a.rq.j, maxf(30, roundf(GX.left(a.rq.j) * 0.03))); GS.ver += 1
# ---- gifts: a common one with every clan level, a rare one for every 5000 points given
static func gifts() -> Array: return [maxi(0, lv()[0] - a.gl) if my >= 0 else 0, maxi(0, int(a.da / 5000) - a.rcl)]
static func gopen(rare: bool) -> void:
	var n: int = mini(gifts()[int(rare)], 10 if rare else 20); if n < 1: return
	var L := []; for i in n:
		if rare: L += [["gold", randi_range(20, 40) * 1000], ["stn", randi_range(10, 20)], ["sh", randi_range(1, 3)]] + HU.ga("gift", randi_range(10, 25))
		else: L += [["gold", randi_range(30, 80) * 100], ["stn", randi_range(2, 5)]] + ([["wood", randi_range(20, 50) * 10]] if randf() < 0.5 else []) + (HU.ga("gift", randi_range(2, 5)) if randf() < 0.2 else [])
	if rare: a.rcl += n
	else: a.gl += n
	HU.give(HU.sum(L), "Ховор бэлэг" if rare else "Энгийн бэлэг", "×%d" % n)
# ---- studies of the clan
static func texp(t: Dictionary) -> int: return int(cl[my].te.get(t.id, 0))
static func tlv(t: Dictionary) -> int:
	var l := 0; while l < t.mx and texp(t) >= 400 * (l + 1) * (l + 2): l += 1
	return l
static func topen(t: Dictionary) -> bool: return t.row == 0 or X.te.any(func(q): return q.tab == t.tab and q.row == t.row - 1 and tlv(q) >= 1)
const DON := [["gold", 3000, 100], ["wood", 1500, 100], ["grain", 1500, 100], ["alt", 10, 500]]
static func donate(t: Dictionary, o: Array) -> void:
	if o[0] != "alt": if a.don >= 20 or GS.res[o[0]] < o[1]: return
	if o[0] == "alt": if not HU.spend(o[1]): return
	else: GS.res[o[0]] -= o[1]; a.don += 1
	var l := tlv(t); cl[my].te[t.id] = texp(t) + o[2]; gain(o[2], 0); gain(0, maxi(1, roundi(o[2] / 4.0))); a.co += o[2] / 10; GS.ver += 1
	if tlv(t) > l: log_("tech", -5, tlv(t), t.n); GS.say("%s · %d-р түвшин" % [t.n, tlv(t)])
# ---- shop for clan coins
static func sbuy(q: Array) -> void:
	var n: int = a.shop.get(q[0], 0); if n >= q[4] or a.co < q[3]: return
	var J: String = {s7 = "b", s8 = "h", s9 = "u"}.get(q[0], "")
	if J:
		var k := jobs().filter(func(j): return j.begins_with("b:") if J == "b" else j == "h:" if J == "h" else j == "t:uj")
		if k.is_empty(): GS.say("Хурдасгах ажил алга"); return
		GX.cut(k[0], 1800)
	else: HU.give([{s1 = ["sh", 1], s2 = ["stn", 10], s3 = ["sh", 3], s4 = ["gold", 20000], s5 = ["wood", 1000], s6 = ["grain", 1000]}[q[0]]])
	a.co -= q[3]; a.shop[q[0]] = n + 1; GS.ver += 1; GS.say(q[2])
# ---- council of the clan: hr = {i, t, y, n, me} vote, {a, u} law in force
static func propose(i: int) -> void: hr.v = {i = i, t = GS.now(), y = 1, n = 0, me = 1}; GS.say("Зарлиг санал болголоо")
static func vote(y: bool) -> void:
	var v: Dictionary = hr.v; v.me = int(y); v["y" if y else "n"] += 1
	EC.gain(5); HU.give([["gold", 80]]); GS.say("Санал бүртгэгдлээ · +80 зоос")
static func council() -> void:  # clan mates vote one after another; more than half of the members decides
	if not hr.has("v"): return
	var v: Dictionary = hr.v; var m := cnt(my); var k := mini(m - 1, int((GS.now() - v.t) / 8)); while v.y + v.n < k + int(v.me >= 0):
		if (v.i + v.y + v.n) % 4: v.y += 1
		else: v.n += 1
		GS.ver += 1
	if v.y > m / 2.0: hr.a = v.i; hr.u = GS.now() + 7 * 86400; hr.erase("v"); GS.say("Зарлиг батлагдлаа"); GS.ver += 1
# ---- chat: rooms w (world), y (tribe), c (clan), d<i> (one friend)
static func say(room: String, s: String) -> bool:
	s = s.strip_edges().left(360); if s == "": return false
	if GS.now() - last < 3: GS.say("3 секунд хүлээнэ үү"); return false
	last = GS.now(); if not ch.has(room): ch[room] = []
	while s: ch[room].append([-1, s.left(120), last]); s = s.substr(120)
	seen[room] = last; if room[0] == "d": pid[room] = last + 4
	return true
static func fresh(room: String) -> int: return ch.get(room, []).filter(func(m): return m[0] >= 0 and m[2] > seen.get(room, 0.0)).size()
static func fresh_dm() -> int:
	var n := 0; for k in ch: if str(k)[0] == "d": n += fresh(k)
	return n
static func chat_step() -> void:  # a sample answer, so that the window can be tried
	for k in pid.keys(): if GS.now() > pid[k]: pid.erase(k); ch[k].append([int(k.substr(1)), "Туршилтын хариу", GS.now()]); GS.ver += 1
