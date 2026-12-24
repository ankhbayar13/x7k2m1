extends RefCounted
# The wall around the village: Lv 1-5 wood, 6-10 stone, 11-15 great wall. Rules, sizes and pictures of the current game.
# Raids damage it (hit, called from the war step), workers repair it for wood or stone.
const MAXL := 15; const TN := ["Хашаа", "Модон хашлага", "Чулуун хана", "Их хэрэм"]
const TW := {1: 78.0, 2: 78.0, 3: 92.0}; const TOP := {1: 0.9, 2: 0.9, 3: 0.68}; const HC := {1: [0.04, 0.95], 2: [0.12, 0.9], 3: [0.27, 0.76]}; const GTF := {1: [0.142, 0.853], 2: [0.162, 0.833], 3: [0.174, 0.824]}
const WK := {1: 0.79, 2: 0.76, 3: 0.48}; const GK := {1: 0.5, 2: 0.62, 3: 0.44}
const X0 := 36.0; const Y0 := 88.0
var w; var lv := 0; var hp := 0.0; var fx = null; var log := []  # fx: repair {t0, t1, from}; log: raids [time, name, percent, won]
var P := {}; var tex: Texture2D; var men: Texture2D; var MP := {}; var gates := []; var segs := []; var ends := []; var box := Rect2()
var items := []; var archers := []; var guards := []; var fixer := RID(); var loop := []; var len_ := 0.0; var drawn := -1.0; var htop := 0.0; var sec := 0.0
static var meta := {}; var late := false
static func here(t: int) -> bool: return Assets.need(["deco/w%d.webp" % t, "deco/men.webp"])
static func pak() -> void:
	if meta.size(): return
	if not Assets.has("deco/meta.json") and Assets._pak("res://deco.pak"): Assets.paks.erase("res://deco.pak")  # on the web: in assets.pak, the pictures in w/
	meta = JSON.parse_string(Assets.raw("deco/meta.json").get_string_from_utf8())
func _init(world) -> void: w = world; pak()

# ---- rules
static func tier(l: int) -> int: return 0 if l <= 0 else 1 if l <= 5 else 2 if l <= 10 else 3
static func max_hp(l: int) -> float: return 100.0 + 60 * l if l > 0 else 0.0
static func base(l: int) -> float: return 0.0 if l <= 0 else 0.05 + 0.025 * (l - 1) if l <= 5 else 0.20 + 0.0375 * (l - 6) if l <= 10 else 0.40 + 0.05 * (l - 11)
func part() -> float: return clampf(hp / max_hp(lv), 0, 1) if lv else 0.0
func bonus() -> float: return base(lv) * part()
static func cost(l: int) -> Dictionary:
	var m := 5.0 if l >= 11 else 2.0 if l >= 6 else 1.0; var c := {gold = roundf(400 * pow(l, 1.6) / 10) * 10 * m}; c["stone" if l >= 6 else "wood"] = roundf(40 * pow(l, 1.3)) * m; return c
func open_land() -> bool: return not w.lock
func why() -> String:  # why the next level cannot be made
	if lv >= MAXL: return "max"
	if lv < 1 and not open_land(): return "Бүх газар нээгдэхэд"
	if lv < 1 and GS.lv("ger") < 2: return "Гол гэр Lv 2 хэрэгтэй"
	return "Гол гэр Lv %d хэрэгтэй" % (lv + 1) if lv >= GS.lv("ger") else ""
func short(c: Dictionary) -> String:
	for q in c: if GS.res[q] < c[q]: return GX.nm(q) + " дутуу"
	return ""
func up() -> void:
	var no := why(); if no == "": no = short(cost(lv + 1))
	if no: GS.say(no if no != "max" else "Дээд түвшинд хүрсэн"); return
	GS.pay(cost(lv + 1)); var t := tier(lv); lv += 1; hp = max_hp(lv); fx = null; GX.upd(); GS.say("%s боллоо" % TN[tier(lv)] if tier(lv) != t else "Хэрэм Lv %d боллоо" % lv); build()
func fix_cost() -> Dictionary:
	var M := max_hp(lv); var u := maxf(1, roundf(M * 0.01)); var n := ceilf((M - hp) / u); var c := {gold = lv * 6 * u * n}; c["stone" if lv >= 6 else "wood"] = maxf(1, roundf(lv * 0.5 * u)) * n; return c
func fix_time() -> float: return maxf(60, roundf((1 - part()) * 3600 * [1.0, 1.0, 1.5, 2.0][tier(lv)]))
func fix() -> void:
	if lv < 1 or fx != null or hp >= max_hp(lv): return
	var c := fix_cost(); var no := short(c); if no: GS.say(no); return
	GS.pay(c); fx = {t0 = GS.now(), t1 = GS.now() + fix_time(), from = hp}; GX.upd(); GS.say("Хэрмийг засаж эхэллээ")
func fast_cost() -> int: return ceili(maxf(0, fx.t1 - GS.now()) / 60) * 10
func fast() -> void:
	if fx == null: return
	var c := fast_cost(); if GS.res.alt < c: GS.say("Алт хүрэхгүй байна"); return
	GS.res.alt -= c; fx.t1 = 0.0; upd()
func upd() -> void:
	if fx == null: return
	var t := GS.now()
	if t >= fx.t1: hp = max_hp(lv); fx = null; GX.upd(); GS.say("Хэрэм засагдлаа"); build()
	else: hp = roundf(lerpf(fx.from, max_hp(lv), (t - fx.t0) / maxf(1, fx.t1 - fx.t0)))
func hit(p: float, who: String, won: bool) -> void:
	if lv < 1: return
	var d := roundf(max_hp(lv) * p); hp = maxf(0, hp - d); if fx != null: fx.from = maxf(0, fx.from - d)
	log.push_front([GS.now(), who.left(20), roundi(p * 100), won]); log = log.slice(0, 10); GX.upd(); build()

# ---- where it stands
func sc(t: int) -> float: return TW[t] / P.a[2]
func plan() -> void:
	var t := tier(lv); var s := sc(t); var x1: float = w.WW - 44; var y1: float = w.WH - 50; box = Rect2(X0, Y0, x1 - X0, y1 - Y0)
	var GW: float = P.d[2] * s * 1.05; var GH: float = P.d[3] * s * 1.05; var F: Array = GTF[t]; var sp: float = (F[1] - F[0]) * GW; var LL := roundf(GH * 1.7 + 16); var c := clampf(w.WH * 0.56, Y0 + 60, y1 - 60)
	var S := [{h = 1, a = X0, b = x1, at = Y0}, {h = 1, a = X0, b = x1, at = y1}]; gates = []
	for dir in [-1, 1]:
		var x := X0 if dir < 0 else x1; var xi: float = x - dir * sp; var yA := c - LL / 2; var yB := c + LL / 2
		S += [{h = 0, at = x, a = Y0, b = yA - GH * 0.35, ga = 0}, {h = 0, at = x, a = yB, b = y1, ga = 1}, {h = 0, at = xi, a = yA, b = yB - GH * 0.35, ga = 1}]
		for y in [yA, yB]: gates.append({cx = minf(x, xi) - F[0] * GW + GW / 2, y = y, w = GW, dir = dir, x = x, xi = xi})
	# not over water: cut there, with a tower on each end
	segs = []; ends = []
	for g in S:
		var o := [[g.a, g.b]]
		for q in w.V.ponds:
			var lo: float; var hi: float; var yl: bool = q.has("_yl")
			if g.h:
				if g.at < q.y - 6 or g.at > q.y + q.h + 6: continue
				lo = q.x - 6; hi = q.x + q.w + 6
			else:
				if g.at < q.x - 6 or g.at > q.x + q.w + 6: continue
				lo = q.y - 6 + (34 if yl else 0); hi = q.y + q.h + 6 - (22 if yl else 0)
			var nx := []
			for r in o:
				if hi <= r[0] or lo >= r[1]: nx.append(r); continue
				if lo > r[0]: nx.append([r[0], lo])
				if hi < r[1]: nx.append([hi, r[1]])
			o = nx
		for r in o:
			if r[1] - r[0] < 6: continue
			var n: Dictionary = g.duplicate(); n.a = r[0]; n.b = r[1]; segs.append(n)
			if r[0] > g.a + 0.5: ends.append(Vector2(r[0], g.at) if g.h else Vector2(g.at, r[0]))
			if r[1] < g.b - 0.5: ends.append(Vector2(r[1], g.at) if g.h else Vector2(g.at, r[1]))
func clear() -> void:  # trees, small stones and rocks in the way go
	var th: float = w.V.treeH; var R := []; var WT: float = P.b[2] * sc(tier(lv))
	for i in [0, 2]: var g: Dictionary = gates[i]; var g2: Dictionary = gates[i + 1]; var xl: float = minf(g.x, g.xi) - g.w * 0.9; var yt: float = g.y - g.w * 0.9; R.append(Rect2(xl, yt, maxf(g.x, g.xi) + g.w * 1.1 - xl, g2.y + g.w * 0.5 - yt))
	for g in segs: R.append(Rect2(g.a - 10, g.at - htop - 8, g.b - g.a + 20, htop + 8 + th * 0.55) if g.h else Rect2(g.at - WT / 2 - 12, g.a - htop - 8, WT + 24, g.b - g.a + htop + 8 + th * 0.55))
	var L := [Rect2(X0, Y0, box.size.x, 0), Rect2(X0, box.end.y, box.size.x, 0), Rect2(X0, Y0, 0, box.size.y), Rect2(box.end.x, Y0, 0, box.size.y)]
	var n: int = w.V.trees.size() + w.V.peaks.size()
	w.V.peaks = w.V.peaks.filter(func(q): var z := Rect2(q.x, q.y, q.w, q.h).grow(14); return not L.any(func(l): return l.end.x > z.position.x and l.position.x < z.end.x and l.end.y > z.position.y and l.position.y < z.end.y))
	w.V.trees = w.V.trees.filter(func(q): var z := Rect2(q[0], q[1], 16, th); return not R.any(func(r): return r.intersects(z)))
	for r in w.stones.keys(): if R.any(func(q): return q.intersects(w.stones[r])): w.rid_out(r); w.stones.erase(r)
	if w.V.trees.size() + w.V.peaks.size() != n and w.season >= 0: w.replant()

# ---- pictures. Every piece stands in the village's sorted list, so people pass before and behind it
static func hsh(a: float, b: float) -> float: var x := sin(a * 127.1 + b * 311.7) * 43758.5453; return x - floorf(x)
func dmg() -> float: var r := part(); return 0.0 if r >= 0.999 else minf(0.95, (1 - r) * 0.8 + (0.15 if r <= 0 else 0.0))
func piece(y: float, x: float) -> RID: var r: RID = w.item(w.ysort, Vector2(x, y)); return r
func put(r: RID, d: Rect2, k: String, s := Rect2(0, 0, 1, 1), a := 1.0) -> void: var q: Array = P[k]; w.img(r, tex, d, Rect2(q[0] + s.position.x * q[2], q[1] + s.position.y * q[3], s.size.x * q[2], s.size.y * q[3]), a)
func add(r: RID, b: Rect2) -> void: items.append([r, b, true])
func wipe() -> void:
	for q in items: RenderingServer.free_rid(q[0])
	for q in archers: RenderingServer.free_rid(q.r)
	for q in guards: RenderingServer.free_rid(q[0])
	if fixer.is_valid(): RenderingServer.free_rid(fixer); fixer = RID()
	items.clear(); archers.clear(); guards.clear()
func build() -> void:
	if lv < 1 or w.ysort == null: return
	late = not here(tier(lv)); if late: return  # the pictures are on their way
	wipe(); var t := tier(lv); P = meta["w%d" % t]; MP = meta.men; tex = Assets.tex("deco/w%d" % t); men = Assets.tex("deco/men"); var s := sc(t); htop = P.a[3] * s * TOP[t]
	var was := gates.size(); plan(); if was == 0 or t != drawn_t: clear()
	drawn_t = t; drawn = dmg(); var VW: float = P.b[2] * s; var n := 0; var C: Array = HC[t]; var tw: float = P.a[2] * (C[1] - C[0]) * s; var th: float = P.a[3] * s
	for g in segs:
		n += 1
		if g.h:
			var a: float = g.a - (VW / 2 if absf(g.a - box.position.x) < 0.5 else 0.0); var b: float = g.b + (VW / 2 if absf(g.b - box.end.x) < 0.5 else 0.0)
			for i in range(int(floorf(a / tw)), int(ceilf(b / tw))):
				var p := maxf(a, i * tw); var q := minf(b, (i + 1) * tw); if q <= p: continue
				var f0 := p / tw - i; var f := (q - p) / tw; var r := piece(g.at, p)
				if hsh(i, n) < drawn: var hh: float = P.e[3] * tw / (P.e[2] * 0.8); put(r, Rect2(0, -hh, q - p, hh), "e", Rect2(0.1 + 0.8 * f0, 0, 0.8 * f, 1)); add(r, Rect2(p, g.at - hh, q - p, hh))
				else: put(r, Rect2(0, -th, q - p, th), "a", Rect2(C[0] + (C[1] - C[0]) * f0, 0, (C[1] - C[0]) * f, 1)); add(r, Rect2(p, g.at - th, q - p, th))
			continue
		var va: float = g.a - (P.d[3] * s * 1.05 * GK[t] if g.ga else th * WK[t] if absf(g.a - box.position.y) < 0.5 else 0.0); var vb: float = g.b - (htop * 0.5 if absf(g.b - box.end.y) < 0.5 else 0.0); var tl: float = P.b[3] * 0.6 * s; var a := va
		while a < vb:
			var b := minf(vb, a + 30); var y := maxf(b, g.a + 0.5) if va < g.a and a < g.a + 1 else b; var r := piece(y, g.at)
			for i in range(int(floorf(a / tl)), int(ceilf(b / tl))):
				var p := maxf(a, i * tl); var q := minf(b, (i + 1) * tl); if q <= p: continue
				var f0 := p / tl - i; var f := (q - p) / tl
				if hsh(i, n) < drawn:
					put(r, Rect2(-VW / 2, p - y, VW, (q - p) * 0.5), "b", Rect2(0, 0.2 + 0.6 * f0, 1, 0.3 * f), 0.55)
					for j in 4: RenderingServer.canvas_item_add_circle(r, Vector2(-VW / 2 + VW * hsh(i, j), p - y + (q - p) * (0.4 + 0.15 * j)), 0.8 + 0.6 * hsh(j, i), Color("8a8478"))
				else: put(r, Rect2(-VW / 2, p - y, VW, q - p), "b", Rect2(0, 0.2 + 0.6 * f0, 1, 0.6 * f))
			add(r, Rect2(g.at - VW / 2, a, VW, b - a)); a += 30
	for e in ends: var r := piece(e.y + 0.2, e.x); var cw: float = P.c[2] * s; var ch: float = P.c[3] * s; put(r, Rect2(-cw / 2, 1.8 - ch, cw, ch), "c"); add(r, Rect2(e.x - cw / 2, e.y - ch, cw, ch + 2))
	var gh: float = P.d[3] * s * 1.05
	for g in gates:
		var r := piece(g.y + 0.3, g.cx); put(r, Rect2(-g.w / 2, 1.7 - gh, g.w, gh), "d"); add(r, Rect2(g.cx - g.w / 2, g.y - gh, g.w, gh + 2))
		for j in 2: guards.append([piece(g.y + 3, (g.x + g.xi) / 2 + g.w * (-0.14 if j == 0 else 0.14)), Vector2((g.x + g.xi) / 2 + g.w * (-0.14 if j == 0 else 0.14), g.y + 6), j, -1])
	round_(); for i in 30: archers.append({r = piece(0, 0), i = i, fr = ""})
	if fx != null: fixer = piece(Y0 + 2, X0 + box.size.x * 0.37)
	sides(); shown = Rect2(); cull(w.seen_rect())
var drawn_t := 0; var shown := Rect2()
func cull(v: Rect2) -> void:
	if v == shown: return
	shown = v
	for q in items: var on := v.intersects(q[1]); if on != q[2]: q[2] = on; RenderingServer.canvas_item_set_visible(q[0], on)

# the archers' round on top of the wall; at the gates it bends inwards
func round_() -> void:
	var H := htop - 1.2; var x0 := box.position.x; var x1 := box.end.x; var y0 := box.position.y; var sy := box.end.y - H; var w1: Dictionary = gates[0]; var w2: Dictionary = gates[1]; var e1: Dictionary = gates[2]; var e2: Dictionary = gates[3]
	var L := [Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, e1.y), Vector2(e1.xi, e1.y), Vector2(e1.xi, e2.y), Vector2(x1, e2.y), Vector2(x1, sy), Vector2(x0, sy), Vector2(x0, w2.y), Vector2(w1.xi, w2.y), Vector2(w1.xi, w1.y), Vector2(x0, w1.y), Vector2(x0, y0)]
	loop = []; len_ = 0.0
	for i in L.size() - 1: var l: float = L[i].distance_to(L[i + 1]); if l > 0.01: loop.append([L[i], L[i + 1], l, len_, H if absf(L[i].y - sy) < 0.01 and absf(L[i + 1].y - sy) < 0.01 else 0.0]); len_ += l
func on_wall(p: Vector2, h: bool) -> bool:
	for g in gates: if absf(p.y - g.y) < 1.5 and p.x >= minf(g.x, g.xi) - 1 and p.x <= maxf(g.x, g.xi) + 1: return true
	for g in segs:
		if g.h: if h and absf(g.at - p.y) < 1.5 and p.x >= g.a - 1 and p.x <= g.b + 1: return true
		if not g.h: if not h and absf(g.at - p.x) < 1.5 and p.y >= g.a - 1 and p.y <= g.b + 1: return true
	return false
func step(dt: float, view: Rect2) -> void:
	if lv < 1: return
	if late: build(); return
	sec += dt
	if sec > 1: sec = 0.0; upd(); if absf(dmg() - drawn) > 0.04: build()
	var t: float = Clk.t; var H := htop - 1.2
	for a in archers:
		if not a.get("on", true) and a.i % 10 != w.slow: continue  # those out of sight are only looked at now and then
		var i: int = a.i; var dir := 1 if i % 2 else -1; var d := fposmod(i * len_ / 30 + (hsh(i, 5) - 0.5) * len_ / 50 + dir * t * 6, len_); var g: Array = loop[-1]
		for q in loop: if d <= q[3] + q[2]: g = q; break
		var p: Vector2 = g[0].lerp(g[1], (d - g[3]) / g[2]); var v: Vector2 = (g[1] - g[0]) * dir; var h := absf(v.x) > absf(v.y); p.y += g[4]; var f := p - Vector2(0, H if h else 0.0); var on: bool = view.has_point(f) and on_wall(p, h)
		if on != a.get("on", true): a.on = on; RenderingServer.canvas_item_set_visible(a.r, on)
		if not on: continue
		var k := ("r" if v.x > 0 else "l") if h else ("f" if v.y > 0 else "b"); k += str(int((t * 6 + i * 7) / 2.2) % 4); var sy := p.y + (0.05 if h else 31.0); var key := k + ("h" if h else "v")
		if key != a.fr: a.fr = key; man(a.r, k, 13.5, f.y - sy)
		RenderingServer.canvas_item_set_transform(a.r, Transform2D(0, Vector2(f.x, sy)))
	for q in guards: if view.has_point(q[1]): var k: int = (int(t * 0.7) + q[2]) % 2; if k != q[3]: q[3] = k; man(q[0], "g%d" % k, 15.5, 3)
	if fixer.is_valid():
		var k := "jb3_%d" % (int(t * 2.4) % 2); var s: Array = w.V.spr[k]; var fw: float = s[5] * 0.9 if s.size() > 6 else 7.0; RenderingServer.canvas_item_clear(fixer); w.img(fixer, Assets.t(s[0]), Rect2(-fw / 2, -fw * s[4] / s[3], fw, fw * s[4] / s[3]), Rect2(s[1], s[2], s[3], s[4]))
		if fx == null: RenderingServer.free_rid(fixer); fixer = RID()
	elif fx != null: fixer = piece(Y0 + 2, X0 + box.size.x * 0.37)
func man(r: RID, k: String, h: float, y: float) -> void: var q: Array = MP[k]; var ww: float = h * q[2] / q[3]; RenderingServer.canvas_item_clear(r); w.img(r, men, Rect2(-ww / 2, y - h, ww, h), Rect2(q[0], q[1], q[2], q[3]))

# ---- animals do not walk through it; the caravan uses the gates; a tap on it
func sides() -> void: for e in w.ents: e.side = 0 if e.d.kind == "person" or e.d.type == "eagle" or w.day == null else 1 if box.has_point(w.day.pos(e.i, 0) + Vector2(e.ew / 2, e.eh)) else 2
func keep(e, p: Vector2) -> Vector2:
	var f := p + Vector2(e.ew / 2, e.eh); var q := f
	if e.side == 1: q = f.clamp(box.position + Vector2(10, 4), box.end - Vector2(10, 5))
	elif box.has_point(f):
		var D := [f.x - box.position.x, box.end.x - f.x, f.y - box.position.y, box.end.y - f.y]; var m: float = D.min(); var j := D.find(m)
		q = [Vector2(box.position.x - 8, f.y), Vector2(box.end.x + 8, f.y), Vector2(f.x, box.position.y - htop - 1), Vector2(f.x, box.end.y + 6)][j]
	return p + q - f
func route(p: Vector2, west: bool) -> PackedVector2Array:  # from a place inside out through a gate
	var g: Dictionary = gates[0 if west else 2]; var g2: Dictionary = gates[1 if west else 3]; var ym: float = (g.y + g2.y) / 2; return PackedVector2Array([p, Vector2(g.cx, g.y - 22), Vector2(g.cx, ym), Vector2(-40.0 if west else w.WW + 70, ym)])
func at(p: Vector2) -> bool:  # is there wall under the finger
	if lv < 1 or gates.is_empty(): return false
	var WT: float = [0, 2.6, 3.4, 4.4][tier(lv)] + 6
	return segs.any(func(g): return p.x >= g.a and p.x <= g.b and p.y >= g.at - htop - 4 and p.y <= g.at + 5 if g.h else absf(p.x - g.at) <= WT and p.y >= g.a - htop - 4 and p.y <= g.b + 5) or gates.any(func(g): return Rect2(g.cx - g.w / 2, g.y - 30, g.w, 34).has_point(p))
func trial() -> void:  # tests: --wall=level,strength in %
	for a in OS.get_cmdline_user_args(): if a.begins_with("--wall="): var q := a.substr(7).split_floats(","); lv = int(q[0]); hp = roundf(max_hp(lv) * q[1] / 100); log = [[GS.now() - 4000, "Хар салхи", 33, false], [GS.now() - 200000, "Дээрэмчид", 7, true]]; build()
func look() -> void:  # camera to the left gates
	if gates.is_empty(): return
	var g: Dictionary = gates[0]; w.set_cam(Vector2(g.cx - w.W / w.Z * 0.3, (g.y + gates[1].y) / 2 - w.H / w.Z * 0.5))
