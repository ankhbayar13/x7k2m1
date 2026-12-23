extends Page
# Workshops: all of them on one page, and one workshop with its recipe, order and speeding up.
var vm := -1; var hrs := false
func has(k: String) -> bool: return k == "cehuud" or k == "hrs" or k.begins_with("cex:")
func enter(_k: String) -> void: vm = -1
func title(k: String) -> String: return "Цехүүд" if k == "cehuud" else GS.D.items[GS.wdef(k.substr(4)).out][0]
func bg(_k: String) -> String: return "fac"
func live(k: String) -> bool: return GS.WS.any(func(q): return GS.ws[q].n > 0 and (k == "cehuud" or k == "cex:" + q)) or k == "hrs"
func header(c: Kit, k: String, r: Rect2) -> void:
	var x := r.end.x
	if k != "cehuud":
		var q := k.substr(4); c.btn(Rect2(x - 100, r.position.y + 3, 100, 40), "Lv %d ▲" % GS.lv(q), go("bld:" + q), 0, 15); c.btn(Rect2(x - 212, r.position.y + 3, 106, 40), "Бүх цех", go("cehuud"), 1, 15); return
	var P := []; for u in ["milk", "wool", "meat", "grain"]: P += [["i_" + u, 25], [Kit.B9, GS.cn(GS.res[u]), 16, Color.WHITE]]
	c.row(P, x - 6, r.position.y + 23, 7, 1)
func layout(k: String, r: Rect2) -> Array:
	if k == "hrs": var z := Rect2(r.get_center() - Vector2(210, 86), Vector2(420, 172)); return [[z, _hrs]]
	if k == "cehuud": return [[Rect2(r.position, r.size), _hub]]
	var q := k.substr(4); var W := (r.size.x - 14) / 3; return [[Rect2(r.position, Vector2(W, r.size.y)), _rec.bind(q)], [Rect2(r.position + Vector2(W + 7, 0), Vector2(W, r.size.y)), _ord.bind(q)], [Rect2(r.position + Vector2(2 * W + 14, 0), Vector2(W, r.size.y)), _spd.bind(q)]]

func _hub(c: Kit) -> float:
	var S := c.size; var N := 3; var W := (S.x - 14) / N; var H := (S.y - 7) / 2
	for i in 5:
		var k: String = GS.WS[i]; var r := Rect2((i % N) * (W + 7), (i / N) * (H + 7), W, H); var s: Dictionary = GS.ws[k]; var st := GS.wstate(k); var o: String = GS.wdef(k).out; c.panel(r, 18); c.hit(r, go("cex:" + k))
		c.fit(GS.pic(k), Rect2(r.position + Vector2(14, 14), Vector2(84, H - 28))); c.tag(Rect2(r.position + Vector2(9, 9), Vector2(30, 23)), str(GS.lv(k)), 13); var x := r.position.x + 106; var nm: String = GS.D.items[o][0]
		c.tx(Kit.TI, nm, x, r.position.y + 25, c.fpx(Kit.TI, nm, 19, W - 118), Kit.GLD)
		if st == "run": c.tx(Kit.B9, GS.T(GS.wleft(k)), x, r.position.y + 48, 15, Color.WHITE); c.bar(Rect2(x, r.position.y + 62, W - 126, 8), (s.d + s.t / GS.wper(k)) / maxf(1, s.n))
		else: c.row([["i_" + o, 24], [Kit.B9, GS.N(floorf(s.ready)), 17, Kit.GRN]] if st == "rdy" else [[Kit.B8, "Зогссон" if st == "idle" else GS.wlack(k), 14.5, Kit.ORG]], x, r.position.y + 50, 5, -1)
		if st != "run": c.btn(Rect2(x - 4, r.end.y - 56, W - 114, 43), {rdy = "Хураах", idle = "Захиалах", lack = "Нээх"}[st], go("cex:" + k) if st == "lack" else w.act(GS.wgo.bind(k)), 1 if st == "lack" else 0, 16)
		else: c.row([["i_" + o, 22], [Kit.B9, GS.N(GS.res[o]), 15, Color.WHITE]], x, r.end.y - 34, 5, -1)
	var q := Rect2(2 * (W + 7), H + 7, W, H); c.panel(q, 18); var on := GS.WS.any(func(k): return GS.wstate(k) in ["rdy", "idle"]); c.tx(Kit.TI, "Бүх цех", q.get_center().x, q.position.y + 40, 21, Kit.GLD, 0); c.btn(Rect2(q.position + Vector2(18, H - 84), Vector2(W - 36, 62)), "Хурааж, захиалах" if on else "Ажиллаж байна", w.act(all), 0 if on else 1, 19, "", not on); return 0
func all() -> void:
	var a := 0; var o := 0
	for k in GS.WS: if GS.ws[k].ready >= 1 and GS.wtake(k) > 0: a += 1
	var L := GS.WS.filter(func(k): return (GS.ws[k].ready < 1 or GS.ws[k].n) and GS.wmax(k) >= 1)
	for i in L.size():  # workshops that use the same raw thing share it evenly
		var k: String = L[i]; var u: String = GS.wdef(k).inp.keys()[0]; var same := 0
		for j in range(i, L.size()): if GS.wdef(L[j]).inp.keys()[0] == u: same += 1
		if GS.worder(k, mini(GS.wmax(k), int(GS.res[u] / GS.wdef(k).inp[u] / same))): o += 1
	GS.say(", ".join(PackedStringArray((["%d цехээс хураалаа" % a] if a else []) + (["%d цехэд захиаллаа" % o] if o else []))) if a or o else "Бүх цех ажиллаж байна")

func nm(k: String, m: int) -> String: return GS.D.items[GS.wdef(k, m).out][0]
func view(k: String) -> int: return vm if vm >= 0 else int(GS.ws[k].m)
func see(k: String, m: int) -> void:
	var s: Dictionary = GS.ws[k]; if m != s.m and not s.n and s.ready < 1 and not (m and GS.lv(k) < GS.D.wslv): s.m = m; vm = -1
	else: vm = m if m != s.m else -1
# the recipe: smallest whole numbers
func recipe(k: String, m: int) -> Array:
	var c := GS.wcost(k, 1000, m); var n := 1
	while n < 8 and not c.values().all(func(v): var q: float = v * n / 1000.0; return absf(q - round(q)) < 0.01): n *= 2
	var o := {}; for x in c: o[x] = roundf(c[x] * n / 1000.0)
	return [o, n]
func _rec(c: Kit, k: String) -> float:
	var S := c.size; var m := view(k); c.panel(Rect2(0, 0, S.x, S.y)); var hw := (S.x - 36) / 2
	for i in 2: var lk: bool = i == 1 and GS.lv(k) < GS.D.wslv; c.btn(Rect2(16 + i * (hw + 4), 15, hw, 42), nm(k, i), w.act(see.bind(k, i)), 0 if m == i else 1, 14, "Lv %d" % GS.D.wslv if lk else "")
	c.fit(GS.pic(k), Rect2(26, 62, S.x - 52, S.y - 196)); var R := recipe(k, m); var y := S.y - 124; c.tile(Rect2(15, y, S.x - 30, 109)); var P: Array = R[0].keys(); var N := P.size() + 1; var cw := (S.x - 38) / N
	for i in N:
		var x: String = P[i] if i < P.size() else GS.wdef(k, m).out; var cx := 19 + cw * (i + 0.5); c.fit("i_" + x, Rect2(cx - 24, y + 8, 48, 42)); c.tx(Kit.B9, GS.N(R[0][x] if i < P.size() else R[1]), cx, y + 64, 22, Color.WHITE, 0); var hv := GS.N(GS.res[x]); c.tx(Kit.B7, hv, cx, y + 88, 14, Kit.SM, 0)
		if i < N - 1: c.tx(Kit.B9, "➜" if i == N - 2 else "+", 19 + cw * (i + 1), y + 34, 22, Color("ffd770"), 0)
	return 0
func _ord(c: Kit, k: String) -> float:
	var S := c.size; var H := S.y - 55; c.panel(Rect2(0, 0, S.x, H)); var s: Dictionary = GS.ws[k]; var m := view(k); var o: String = GS.wdef(k).out; var st := GS.wstate(k); var cx := S.x / 2; var B := Rect2(18, H - 78, S.x - 36, 60); var hw := (S.x - 7) / 2
	c.btn(Rect2(0, S.y - 48, hw, 46), "Ажилчид", go("wk"), 1, 16)
	if s.n: c.btn(Rect2(hw + 7, S.y - 48, hw, 46), "Цуцлах", w.act(GS.wcancel.bind(k)), 1, 16)
	else: c.btn(Rect2(hw + 7, S.y - 48, hw, 46), "Агуулах", go("agh"), 1, 16)
	if m != s.m:
		if GS.lv(k) < GS.D.wslv: c.tex(Assets.lock(), Rect2(cx - 34, 40, 68, 68)); c.tx(Kit.TI, "Lv %d-д нээгдэнэ" % GS.D.wslv, cx, H * 0.55, 20, Kit.GLD, 0); c.btn(B, "Цехээ ахиулах", go("bld:" + k), 0, 18)
		else: c.para(Kit.B8, "%s солиход үлдсэн захиалга цуцлагдаж, материал буцна" % nm(k, m), 24, H * 0.25, 16, S.x - 48, Kit.CRM, 0); c.btn(B, "Солих", w.act(swap.bind(k, m)), 0, 20)
		return 0
	c.tx(Kit.TI, {rdy = "Бэлэн боллоо", run = "Хийж байна", idle = "Захиалга", lack = "Захиалга"}[st], cx, 32, 21, Kit.GLD, 0); c.fit("i_" + o, Rect2(cx - 46, 48, 92, H * 0.27))
	var y := 62 + H * 0.27
	if st == "lack": c.tx(Kit.B8, GS.wlack(k), cx, y + 14, 17, Kit.ORG, 0); var u: String = GS.wdef(k).inp.keys()[0]; c.btn(B, "Тариалан" if u in ["grain", "guril"] else "Мал үзэх", go("grp:tar" if u in ["grain", "guril"] else "mal"), 0, 19); return 0
	if st == "idle": var n := GS.wmax(k); c.tx(Kit.B9, GS.N(n * (1.15 if GS.lv(k) >= 10 else 1.0)), cx, y + (6 if H > 262 else 1), 27, Color.WHITE, 0); c.row([["e_clock", 18], [Kit.B8, GS.T(n * GS.wper(k)), 16, Kit.CRM]], cx, y + (36 if H > 262 else 25), 6); c.btn(Rect2(B.position, Vector2(B.size.x - 64, 60)), "Захиалах", w.act(GS.wgo.bind(k)), 0, 20); c.btn(Rect2(B.end.x - 60, B.position.y + 4, 60, 52), "", hours.bind(k), 1, 24, "", false, "e_clock"); return 0
	if st == "rdy":
		c.tx(Kit.B9, GS.N(floorf(s.ready)), cx, y + 6, 27, Kit.GRN, 0)
		if s.n: c.tx(Kit.B8, GS.T(GS.wleft(k)), cx, y + 36, 15, Kit.CRM, 0)
	else: c.tx(Kit.B9, GS.T(GS.wleft(k)), cx, y + 6, 23, Color.WHITE, 0); c.bar(Rect2(28, y + 30, S.x - 56, 12), (s.d + s.t / GS.wper(k)) / maxf(1, s.n))
	if st == "rdy": c.btn(B, "Хураах", w.act(GS.wgo.bind(k)), 0, 20)
	else: c.row([[Kit.B9, GS.N(s.n - s.d), 19, Color.WHITE], ["i_" + o, 26], [Kit.B8, "үлдсэн", 15, Kit.CRM]], cx, H - 46, 6)
	return 0
func swap(k: String, m: int) -> void:
	if GS.ws[k].ready >= 1: GS.wtake(k)
	if GS.ws[k].ready >= 1: GS.say("Агуулах дүүрэн байна"); return
	if GS.ws[k].n: GS.wcancel(k)
	GS.ws[k].m = m; vm = -1; GS.say(nm(k, m) + " сонгогдлоо")
var hk := ""
func hours(k: String) -> void: hk = k; w.ask("hrs")
func _hrs(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("1c0f08"), 2, Color("c99a4a"), 14); c.tx(Kit.TI, "Хэдэн цагийн захиалга?", S.x / 2, 34, 21, Kit.GLD, 0); var W := (S.x - 57) / 4
	for i in 4: var h: int = [1, 4, 8, 99][i]; var n := mini(GS.wmax(hk), int(h * 3600 / GS.wper(hk))); c.btn(Rect2(18 + i * (W + 7), 66, W, 78), "%d цаг" % h if i < 3 else "Дүүрэн", func(): w.unsheet(); GS.wgo(hk, n); w.redraw(), 0, 17, GS.N(n), n < 1)
	return 0
func _spd(c: Kit, k: String) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var q: bool = GS.ws[k].n > 0; c.tx(Kit.TI, "Хурдасгах", S.x / 2, 32, 21, Kit.GLD, 0); var W := S.x - 36; var hw := (W - 7) / 2; var al := maxi(1, ceili(GS.wleft(k) / 360)); var h := (S.y - 76 - 24) / 3
	c.btn(Rect2(18, 56, W, minf(62, h)), "Хурдасгагч", w.find("spd").speed.bind("w:" + k), 1, 18, "", not q)
	c.btn(Rect2(18, 56 + h + 8, W, minf(62, h)), "Үлдэгдэл цаг", w.act(GX.usebank.bind("w:" + k)), 1, 17, GS.tm(GX.bank) if GX.bank >= 60 else "Алга", not q or GX.bank < 60)
	c.btn(Rect2(18, 56 + 2 * (h + 8), W, minf(64, h)), "Шууд дуусгах", func(): w.find("ask").confirm("Захиалгыг шууд дуусгах уу?", "%d Алт" % al, alt.bind(k)), 0, 18, "%d Алт" % al if q else "Захиалга алга", not q or GS.res.alt < al, "", "i_alt" if q else ""); return 0
func alt(k: String) -> void: var a := maxi(1, ceili(GS.wleft(k) / 360)); GS.res.alt -= a; GS.wcut(k, INF)
