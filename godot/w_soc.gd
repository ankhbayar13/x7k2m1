extends HPage
# Найзууд: the strongest players, friends, requests, search by number. People are made up (hc.gd).
var found = null; var num := ""
func has(k: String) -> bool: return k == "soc"
func title(_k: String) -> String: return "Найзууд"
func bg(_k: String) -> String: return "u_bfriend"
func enter(_k: String) -> void: HC.open()
func header(c: Kit, k: String, r: Rect2) -> void: tabs(c, k, r, ["Топ", "Найз", "Хүсэлт", "Хайх"], [false, false, HC.asked().size() > 0, false])
func layout(k: String, r: Rect2) -> Array:
	var a := roundf(r.size.x * 0.46); var L := Rect2(r.position, Vector2(a, r.size.y)); var R := Rect2(r.position.x + a + 7, r.position.y, r.size.x - a - 7, r.size.y + 6)
	match t(k):
		0: return [[L, _pod], [R, _list]]
		1: return [[Rect2(r.position, Vector2(r.size.x, r.size.y - 52)), _fr], [Rect2(r.position.x, r.end.y - 46, r.size.x, 46), _foot]] if HC.friends() else [[r, _none]]
		2: return [[Rect2(r.position, r.size + Vector2(0, 6)), _req]]
	return [[Rect2(r.position, Vector2(a, r.size.y)), _me], [R, _find]]
func ava(c: Kit, o: Vector2, d: float, i: int) -> void: var p := HC.who(i); w.find("prof").ava(c, o, d, p.sp, p.fr)
func see(i: int) -> Callable: return go("prof:%d" % i if i >= 0 else "prof")
func marks(c: Kit, i: int, x: float, y: float, px := 12.5) -> void:  # arena and king's rank
	var p := HC.who(i); var r := HU.rank3(p.er); var kz: int = p.get("kz", HU.rlv()); c.row([["u_rk%d" % r.i, 20], [Kit.B8, r.n, px, Color(r.c)], [Kit.B8, " ", 4, Color.WHITE], ["u_kz%d" % kz, 20], [Kit.B8, HU.D.rk.n[kz], px, Color("ffcf6a")]], x, y, 4, -1)
func row(c: Kit, y: float, H: float, i: int, n := 0, side := 0.0) -> void:
	var W := c.size.x; var me := i < 0; var r := Rect2(0, y, W, H); c.tile(r, 1.6 if me else 1.0, Color("ffd24a") if me else Color("c99a4a77"), 10); c.hit(r, see(i)); var x := 12.0; if n: c.tx(Kit.B9, str(n), 20, y + H / 2, 16, Y8, 0); x = 34
	ava(c, Vector2(x + 26, y + H / 2 + 1), 31, i); x += 65; var p := HC.who(i); var vip: bool = p.get("vip", HU.ps.vip); var X := W - x - side - 14
	c.tx(Kit.B9, p.name, x, y + 17, c.fpx(Kit.B9, p.name, 16, X - 84), Color("ffd24a") if vip else Color.WHITE); c.row([["u_em_sw", 17], [Kit.B9, GS.f(HC.pw(i)), 15.5, Color("ffd770")]], x + X, y + 17, 4, 1)
	var s := "Lv %d · #%d" % [HC.lvl(i), p.id]; if me: s += " · Би"
	elif p.f == 1: s += " · Найз"
	if H > 60: c.tx(Kit.B7, s, x, y + 35, 12.5, Kit.CRM); marks(c, i, x, y + 53)
	else: c.tx(Kit.B7, s, x, y + H - 15, 12.5, Kit.CRM)
func _pod(c: Kit) -> float:
	var S := c.size; var L := HC.top(); var W := (S.x - 12) / 3; var B := 52.0
	for j in 3:
		var i: int = L[[1, 0, 2][j]]; var h: float = (S.y - B - 8) * [0.86, 1.0, 0.8][j]; var r := Rect2(j * (W + 6), S.y - B - 8 - h, W, h); c.panel(r, 18); c.hit(r, see(i)); var cx := r.get_center().x; var d: float = [44.0, 56.0, 41.0][j]; var y := r.position.y + d * 0.5 + 30; ava(c, Vector2(cx, y), d - 3, i); y += d * 0.5 + 29
		var p := HC.who(i); c.tx(Kit.B9, p.name, cx, y, c.fpx(Kit.B9, p.name, 14, W - 24), Color.WHITE, 0); c.row([["u_em_sw", 16], [Kit.B9, GS.f(HC.pw(i)), 14.5, Color("ffd770")]], cx, y + 19, 4); c.tx(Kit.B7, "Lv %d" % HC.lvl(i), cx, y + 36, 12, Kit.CRM, 0); c.fit("u_medal%d" % [2, 1, 3][j], Rect2(cx - 20, r.end.y - 54, 40, 44))
	c.box(Rect2(0, S.y - B, S.x, B), Color("120804c8"), 1.4, Color("c99a4a"), 12); var n := L.find(-1) + 1; c.tx(Kit.B8, "Таны байр: %d" % n if n <= 20 else "Таны байр: 20-оос доош", 18, S.y - B / 2, 16, Color.WHITE); c.row([["u_em_sw", 20], [Kit.B9, GS.f(HC.pw(-1)), 18, Color("ffd770")]], S.x - 18, S.y - B / 2, 5, 1); return 0
func _list(c: Kit) -> float:
	var L := HC.top().slice(3, 20); var y := 0.0; var n := 4
	for i in L: row(c, y, 66, i, n); y += 72; n += 1
	return y
func _fr(c: Kit) -> float:
	var L := HC.friends(); var W := c.size.x; var w2 := (W - 7) / 2; var j := 0
	for i in L:
		var x := (j % 2) * (w2 + 7); var y := (j / 2) * 84.0; var p := HC.who(i); var r := Rect2(x, y, w2, 78); c.tile(r, 1.0, Color("c99a4a88"), 10); c.hit(r, see(i)); c.tx(Kit.B9, str(j + 1), x + 18, y + 39, 16, Y8, 0); ava(c, Vector2(x + 60, y + 40), 36, i)
		c.tx(Kit.B9, p.name, x + 100, y + 18, c.fpx(Kit.B9, p.name, 16, w2 - 260), Color("ffd24a") if p.vip else Color.WHITE); c.row([["u_em_sw", 16], [Kit.B9, GS.f(p.pw), 14.5, Color("ffd770")], [Kit.B7, " Lv %d · %s" % [p.l, HC.ago(p.t)], 12.5, Kit.GRN if p.t < 900 else Kit.CRM]], x + 100, y + 39, 4, -1); marks(c, i, x + 100, y + 60)
		c.btn(Rect2(x + w2 - 104, y + 8, 94, 36), "Зурвас", go("chat:dm:%d" % i), 1, 14); j += 1
	return ceilf(j / 2.0) * 84
func _foot(c: Kit) -> float:
	var S := c.size; c.box(Rect2(Vector2.ZERO, S), Color("120804c8"), 1.4, Color("c99a4a"), 12); c.tx(Kit.B8, "Найз %d / 30" % HC.friends().size(), 18, S.y / 2, 16, Color.WHITE); c.btn(Rect2(S.x - 146, 3, 140, 40), "Найз хайх", pick("soc", 3), 0, 16); return 0
func empty(c: Kit, a: String, b: String) -> void: var S := c.size; var r := Rect2(S.x / 2 - 210, S.y / 2 - 84, 420, 140); c.panel(r); c.tx(Kit.TI, a, S.x / 2, r.position.y + 52, 20, Kit.GLD, 0); c.tx(Kit.B7, b, S.x / 2, r.position.y + 84, 14.5, Kit.CRM, 0)
func _none(c: Kit) -> float: empty(c, "Найз алга байна", "ID дугаараар нь хайж найз болоорой"); c.btn(Rect2(c.size.x / 2 - 80, c.size.y / 2 + 62, 160, 44), "Найз хайх", pick("soc", 3), 0, 17); return 0
func _req(c: Kit) -> float:
	var L := HC.asked(); if L.is_empty(): empty(c, "Хүсэлт алга", "Шинэ найзын хүсэлт ирвэл энд гарна"); return 0
	var y := 0.0; var W := c.size.x
	for i in L:
		row(c, y, 70, i, 0, 214); c.btn(Rect2(W - 206, y + 13, 140, 44), "Зөвшөөрөх", w.act(HU.friend.bind(HC.who(i))), 0, 15); c.btn(Rect2(W - 60, y + 13, 50, 44), "✕", w.act(func(): HC.who(i).f = 0), 1, 16); y += 76
	return y
func _me(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); c.tx(Kit.B7, "Миний ID дугаар", S.x / 2, 60, 16, Kit.CRM, 0); c.tx(Kit.B9, "#%d" % HU.me.id, S.x / 2, 104, 38, Y8, 0); c.btn(Rect2(S.x / 2 - 90, 146, 180, 48), "Хуулах", func(): DisplayServer.clipboard_set(str(HU.me.id)); GS.say("Хуулагдлаа"), 1, 18); c.para(Kit.B7, "Найздаа энэ дугаараа өгвөл таныг хайж олно", S.x / 2, 226, 14.5, S.x - 80, Kit.CRM, 0); return 0
func look(s: String) -> void:
	num = s.lstrip("# ").strip_edges(); found = HU.folk.filter(func(p): return str(p.id) == num).map(func(p): return p.i); if num == str(HU.me.id): found = [-1]
	w.redraw()
func _find(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, 128)); c.tx(Kit.TI, "Тоглогч хайх", 24, 32, 19, Kit.GLD); var r := Rect2(22, 54, S.x - 170, 48); c.box(r, Color("0d0704"), 1.4, Color("c99a4a"), 10); c.tx(Kit.B8, "#" + num if num else "#100137", r.position.x + 16, r.get_center().y, 19, Color.WHITE if num else Color("8a7a60")); var f := func(): w.find("input").ask("Тоглогчийн ID", num, 7, look)
	c.hit(r, f); c.btn(Rect2(S.x - 140, 54, 118, 48), "Хайх", f, 0, 18)
	if found == null: return 128
	if found.is_empty(): c.panel(Rect2(0, 134, S.x, 84)); c.tx(Kit.B8, "#%s дугаартай тоглогч алга" % num, S.x / 2, 176, 16, Kit.CRM, 0); return 224
	row(c, 134, 70, found[0]); return 210
