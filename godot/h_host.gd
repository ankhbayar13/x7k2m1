extends Control
# The fight of heroes on the screen: a field picture, up to ten fighters from sheets, effects, numbers, the team tray before and the
# skill buttons during the fight. hb.gd keeps the rules; cp.gd says who fights and what it brings. Everything is flat pictures: about
# thirty small jobs for the graphics chip.
var main; var dens := 2.0; var sl := 8.0; var sr := 8.0; var sb := 6.0
var E := {}; var F: HB; var ready_ := false; var T := []; var phase := "team"  # team, fight, end
var back := TextureRect.new(); var fld := Control.new(); var glow := Control.new(); var marks := Kit.new(); var top := Kit.new(); var cmd := Kit.new(); var tray := Pane.new(); var over := Kit.new()
var S := {}; var FX := {}; var Q := []; var qn := 1; var kx := 1.0; const H0 := 84.0
var sp := 1.0; var pick := -1; var key := ""; var tint := Color(0, 0, 0, 0); var got := {}; var clock := 0.0; var slow_t := 0.0; var feed := []; var cut := {}; var rain := []; var text := ""; var text_t := 0.0
static var fast := 1.0; static var autoc := true; static var autoa := false
const SPOT := [Vector2(0.405, 0.6), Vector2(0.255, 0.505), Vector2(0.31, 0.7), Vector2(0.115, 0.505), Vector2(0.175, 0.7)]; const ARS := [Vector2(430, 455), Vector2(357, 547), Vector2(310, 665)]
const THEME := {light = ["glow", "ffe9a0"], chain = ["chains", "b8c4d8"], claw = ["slash2", "ff6a4a"], spear = ["rain", "e8d8b0"], dust = ["wind", "d8b98a"], poison = ["poison", "8bdc4a"], fire = ["shock", "ff8a2a"], sand = ["wind", "e8c07a"], stone = ["crack", "c8baa8"], water = ["wind", "5ab8ff"], bomb = ["shock", "ffa23a"], bolt = ["stun", "9ad8ff"], night = ["shadow", "8a6aff"], snow = ["wind", "eef8ff"], rise = ["shock", "c8b89a"], spike = ["shock", "c0ccd8"], wind = ["wind", "c8f0e8"], pillar = ["shock", "e0c890"], quake = ["shock", "ff7a3a"]}
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; clip_contents = true
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; back.stretch_mode = TextureRect.STRETCH_SCALE
	for c in [back, fld, glow]: c.mouse_filter = MOUSE_FILTER_IGNORE; c.texture_filter = TEXTURE_FILTER_LINEAR; add_child(c)
	var m := CanvasItemMaterial.new(); m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD; glow.material = m
	for k in [marks, top, cmd, tray, over]: add_child(k)
	fld.draw.connect(_field); glow.draw.connect(_glow); marks.paint = _marks; top.paint = _top; cmd.paint = _cmd; over.paint = _over
func open(e: Dictionary) -> void:
	E = e; T = E.team.duplicate(); sp = fast
	if E.req and not T.has(E.req):
		if T.size() >= E.n: T.pop_back()
		T.push_front(E.req)
	_line()
func _line() -> void:  # the two sides as they will stand
	F = E.make.call(T); phase = "team"; got = {}; _seats(); _want(); pick = -1
func _want() -> void:
	Q = [] if S.has("bg") else [["bg", E.bg]]
	for u in F.U: if not S.has(u.pic): S[u.pic] = null; Q.append([u.pic, "camp/f_" + u.pic])
	for k in ["rb", "rr"]: if not S.has(k): S[k] = null; Q.append([k, "camp/" + k])
	var L := ["slash", "slash2", "arrow", "heal", "armor", "buff", "stun", "shock", "crack", "revive"]
	if E.boss and E.k != "cm" and not S.has("chief"): S.chief = null; Q.append(["chief", "camp/e%d" % (E.c + 1)])
	if E.boss: L.append(THEME[F.D.boss[E.c][8]][0]); L.append_array(["roar", "tempo", "shadow"])
	for u in F.U: if u.id: for i in 4: if F.open_(u, i): for f in F.skills(u)[i].fx: L.append(HB.AS.get(f[0], f[0]))
	for n in L: if not FX.has(n) and F.D.fx.has(n): FX[n] = null; Q.append(["fx", "camp/x_" + n, n])
	qn = maxi(qn, Q.size())
func _next() -> void:
	if Q.is_empty(): return
	Assets.pack("fx"); Assets.need(Q.map(func(x) -> String: return x[1] + ".webp")) if Assets.FL.size() else null
	if not Assets.has(Q[0][1] + ".webp"): Q.append(Q.pop_front()); return
	var q: Array = Q.pop_front(); var t := Assets.pic_raw(q[1]); if q[0] == "fx": FX[q[2]] = t
	else: S[q[0]] = t
	if q[0] == "bg": back.texture = t; relay()
func relay() -> void:
	for k in [fld, glow, marks, top, cmd, over]: k.size = size
	for k in [marks, top, cmd, over]: k.dens = dens; k.queue_redraw()
	var s := maxf(size.x / 1200, size.y / 675); back.size = Vector2(1200, 675) * s; back.position = Vector2((size.x - back.size.x) / 2, -(back.size.y - size.y) * 0.3); _seats(); _tray()
func _seats() -> void:
	if F == null: return
	kx = back.size.x / 1672.0
	for sd in 2:
		var free := [0, 1, 2, 3, 4]; var L := F.side(sd); if not F.ar: L.sort_custom(func(a, b) -> bool: return int(a.type == "archer") + 2 * int(a.boss) > int(b.type == "archer") + 2 * int(b.boss))
		for i in L.size():
			var u: HB.Un = L[i]; var p := Vector2.ZERO
			if F.ar: p = back.position + ARS[mini(i, 2)] * kx
			else:
				var o: Array = [4] if u.boss else [3, 4, 2, 1, 0] if u.type == "archer" else [0, 1, 2, 3, 4]
				var k: int = o.filter(func(x) -> bool: return free.has(x)).front() if o.any(func(x) -> bool: return free.has(x)) else free[0]; free.erase(k); p = SPOT[k] * size
			if sd: p.x = size.x - p.x
			u.hx = p.x; u.hy = p.y; if phase == "team": u.x = p.x; u.y = p.y; u.fd = 1 - 2 * sd

# ---- every frame
var tf := -1; var tu := 0; var tx := 0  # test: cost of a frame
func tick(dt: float) -> void:
	var u0 := Time.get_ticks_usec() + Kit.spent * 0; var k0 := Kit.spent; _tick(dt)
	if tf < 0: return
	var d := Time.get_ticks_usec() - u0; tu += d; tx = maxi(tx, d); tf += 1
	if tf == 1: tk = k0
	if tf == 200: print("TIME tick %d us (max %d), buttons and numbers %d us, draws %d, video %d MB" % [tu / tf, tx, (Kit.spent - tk) / tf, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576]); tf = -1
var tk := 0; var flen := 1.9; var clen := Vector2(0.95, 1.25)  # seconds: a piece of news, a hero's and a chief's great picture
func _tick(dt: float) -> void:
	clock += dt; _next(); var need := Q.any(func(q) -> bool: return q[0] != "fx")
	if not ready_:
		over.queue_redraw(); if need: return
		ready_ = true; for k in [top, cmd, over]: k.queue_redraw()
		_tray()
	tray.step(dt); fld.queue_redraw(); glow.queue_redraw(); marks.queue_redraw()
	if phase == "fight":
		if cut: cut.t += dt; over.queue_redraw(); if cut.t > (clen.y if cut.u.boss else clen.x): cut = {}; over.queue_redraw()
		else:
			var d := minf(dt, 0.05) * sp; if F.pick: d = minf(dt, 0.05)
			F.step(d); if F.cut: cut = F.cut; F.cut = {}
			if F.theme: _theme(F.theme.k); F.theme = {}
	var a := dt * (sp if phase == "fight" and not cut else 1.0)
	for q in F.dm: q.t += a
	for q in F.fx: q.t += a / q.d * 0.62
	F.dm = F.dm.filter(func(q) -> bool: return q.t < 1.3); F.fx = F.fx.filter(func(q) -> bool: return q.t < 1)
	for q in F.feed: feed.append({s = q.s, n = q.u.nm, sd = q.u.side, t = 0.0}); top.queue_redraw()
	F.feed = []; var n := feed.size(); for q in feed: q.t += dt
	feed = feed.filter(func(q) -> bool: return q.t < flen); while _many(): pass
	if n != feed.size(): top.queue_redraw()
	tint.a = maxf(0, tint.a - dt * 0.4)
	if text_t > 0: text_t -= dt; if text_t <= 0: over.queue_redraw()
	slow_t -= dt
	if slow_t <= 0:
		slow_t = 0.12; var k := _key(); if k != key: key = k; top.queue_redraw(); cmd.queue_redraw()
	if phase == "fight" and F.over: _finish()
func _many() -> bool:  # two pieces of news for each side are enough
	for sd in 2: if feed.reduce(func(n, q) -> int: return n + int(q.sd == sd), 0) > 2: feed.erase(feed.filter(func(q) -> bool: return q.sd == sd)[0]); return true
	return false
func _key() -> String:
	var s := "%s %d %s %d" % [phase, F.t, F.pick.nm if F.pick else "", pick]
	for u in F.U: s += " %d %d" % [ceili(40 * u.hp / u.mx), u.en if not F.ar else int(u.ep)]
	return s
func _finish() -> void:
	phase = "end"; got = E.end.call(F); for k in [top, cmd, over]: k.queue_redraw()
func _theme(k: String) -> void:
	var th: Array = THEME[k]; tint = Color(Color(th[1]), 0.42); var L := F.live(0); if L.is_empty(): return
	for i in 14: var u: HB.Un = L[i % L.size()]; F.fx.append({n = th[0], x = u.x + randf_range(-60, 60), y = u.y + randf_range(-14, 16), x0 = 0.0, y0 = 0.0, fly = false, t = -i * 0.055, d = 0.9, l = randf() < 0.5, c = Color(th[1]), z = randf_range(1.1, 1.7)})

# ---- the field
func _frame(u: HB.Un) -> int:
	var a: Dictionary = F.D.fr[u.pic].a
	if u.hp <= 0: return a.die[mini(int((F.t - u.dead) * 5), a.die.size() - 1)]
	if phase == "end" and F.won == (u.side == 0): return a.win[0]
	if u.at > 0: return a.atk[mini(int((0.5 - u.at) / 0.5 * a.atk.size()), a.atk.size() - 1)]
	if u.mv: return a.walk[int(clock * 9 * maxf(1, sp)) % a.walk.size()]
	return a.idle[0]
func _field() -> void:
	if not ready_: return
	var sh := Vector2(sin(clock * 47), cos(clock * 39)) * F.shake * 4; fld.position = sh; glow.position = sh
	if tint.a > 0: fld.draw_rect(Rect2(-20, -20, size.x + 40, size.y + 40), tint)
	var L := F.U.duplicate(); L.sort_custom(func(a, b) -> bool: return a.y < b.y)
	for u: HB.Un in L:
		if u.hp > 0:
			var r := 46.0 * u.z; fld.draw_set_transform(Vector2(u.x, u.y), 0, Vector2(1, 0.38)); fld.draw_circle(Vector2.ZERO, r * 0.62, Color(0, 0, 0, 0.3)); var act := F.pick == u or u.go != ""
			fld.draw_set_transform_matrix(Transform2D(clock * (0.9 if u.side == 0 else -0.9), Vector2.ZERO).scaled(Vector2(1, 0.38)).translated(Vector2(u.x, u.y))); fld.draw_texture_rect(S["rr" if u.side else "rb"], Rect2(-r, -r, r * 2, r * 2), false, Color(1.25, 1.25, 1.25) if act else Color(1, 1, 1, 0.75))
	for u: HB.Un in L:
		var D: Dictionary = F.D.fr[u.pic]; var t: Texture2D = S[u.pic]; if t == null: continue
		var q: Array = D.r[_frame(u)]; var k: float = H0 * u.z / D.h; var fa := 1.0 if u.hp > 0 else clampf(2.2 - (F.t - u.dead), 0, 1) if phase == "fight" else 0.0; if fa <= 0: continue
		var bob := sin(clock * 2.4 + u.hx) * 0.008 if u.hp > 0 and not u.mv and u.at <= 0 else 0.0; var c := Color(1, 1, 1, fa)
		if u.hurt > 0.16: c = Color(1.6, 0.75, 0.7, fa)
		fld.draw_set_transform(Vector2(u.x, u.y), 0, Vector2(k * u.fd * (1 - bob), k * (1 + bob))); fld.draw_texture_rect_region(t, Rect2(-q[4], -q[5], q[2], q[3]), Rect2(q[0], q[1], q[2], q[3]), c)
	fld.draw_set_transform(Vector2.ZERO)
	_eff(fld, 0)
func _glow() -> void: if ready_: _eff(glow, 1)
func _eff(c: Control, add: int) -> void:
	for q in F.fx:
		if q.t < 0: continue
		var X: Array = F.D.fxd.get(q.n, [0, "m", 104]); if int(X[0]) != add: continue
		var t: Texture2D = FX.get(q.n); if t == null: continue
		var w: float = X[2] * 1.12 * q.get("z", 1.0); var sz := Vector2(t.get_width() / 6.0, t.get_height()); var h := w * sz.y / sz.x; var i := mini(5, int(q.t * 6)); var p := Vector2(q.x, q.y)
		if q.fly: p = Vector2(q.x0, q.y0).lerp(p, minf(1, q.t * 1.6))
		p.y += 4 if X[1] == "b" else -28 if X[1] == "m" else -70
		c.draw_set_transform(p, 0, Vector2(-1 if q.l else 1, 1)); c.draw_texture_rect_region(t, Rect2(-w / 2, -h if X[1] == "b" else -h / 2, w, h), Rect2(i * sz.x, 0, sz.x, sz.y), q.get("c", Color(1, 1, 1, 0.96)))
	c.draw_set_transform(Vector2.ZERO)
const EC := {fire = Color("ff7a3a"), water = Color("4fb4ff"), wind = Color("6fe0a0")}; const NC := [Color("ffffff"), Color("ffa63a"), Color("ffe14a"), Color("d8d8d8"), Color("7dff7a"), Color("ffd24a")]
func _marks(c: Kit) -> void:
	if not ready_ or cut: return
	for u: HB.Un in F.U:
		if u.hp <= 0 or (phase == "end"): continue
		var w := 62.0 * u.z; var x := u.x - w / 2; var y := u.y - H0 * u.z - 9; c.flat(Rect2(x - 1.5, y - 1.5, w + 3, 9), Color(0.06, 0.03, 0.01, 0.85)); c.flat(Rect2(x, y, w * clampf(u.hp / u.mx, 0, 1), 6), Color("d8452f") if u.side else Color("5cc25a"))
		c.dot(Vector2(x - 6, y + 3), 6.5, Color("2a1408")); c.dot(Vector2(x - 6, y + 3), 5, EC.get(u.el, Color.WHITE)); c.tx(Kit.B7, u.nm, u.x, y - 9, 10.5, Color("ffc3b4") if u.side else Kit.CRM, 0)
		var n := 0; for k in [["arm", "8fc4ff"], ["atk", "ffb43a"], ["vu", "ff6a4a"], ["wk", "a08cff"], ["dot", "8bdc4a"], ["tn", "f0e0a0"], ["ct", "e0e0e0"], ["sl", "505a70"]]: if F.on(u, k[0]): c.dot(Vector2(x + 4 + n * 9, y + 13), 3.6, Color(k[1])); n += 1
		if u.stun or u.b.get("cs", 0.0) > F.t: c.tx(Kit.B9, "✦", u.x, y - 22, 14, Color("fff07a"), 0)
		if phase == "fight" and F.pick and u.side == 1 and _can_hit(): var a := 5 * absf(sin(clock * 5)); c.tx(Kit.B9, "▼", u.x, y - 24 - a, 18, Color("ff5a3a"), 0)
	if F.pick: c.tx(Kit.B9, "▼", F.pick.x, F.pick.y - H0 - 34 - 4 * absf(sin(clock * 4)), 18, Color("ffd24a"), 0)
	for q in F.dm:
		var px: float = [16.0, 22.0, 24.0, 13.0, 18.0, 20.0][q.k] * (1 + maxf(0, 0.12 - q.t) * 5); var col: Color = NC[q.k]; if q.s == 0 and q.k in [0, 1, 5]: col = Color("ff8a78") if q.k == 0 else Color("ff4a34")
		col.a = clampf((1.3 - q.t) * 2.5, 0, 1); c.tx(Kit.B9, "Алдлаа" if q.k == 3 else ("+" if q.k == 4 else "") + GS.f(q.v), q.x, q.y - H0 * 0.62 - q.t * 34, px, col, 0)

# ---- buttons and numbers
func _pwr(s: int) -> float:
	var a := 0.0; for u in F.side(s): a += maxf(0, u.hp)
	return a / maxf(1, F.e0 if s else F.p0)
func _top(c: Kit) -> void:
	if not ready_: return
	var x := size.x / 2
	c.btn(Rect2(sl, 6, 40, 34), "‹", _quit, 1, 24)
	if phase == "team": c.panel(Rect2(x - 150, 4, 300, 44), 12); c.tx(Kit.TI, E.name, x, 19, c.fpx(Kit.TI, E.name, 19, 270), Kit.GLD, 0); c.tx(Kit.B7, E.sub, x, 37, 12, Kit.SM, 0); return
	for i in 2:
		var w := 200.0; var r := Rect2(x - 34 - w if i == 0 else x + 34, 5, w, 40); c.panel(r, 11); var nm: String = "Миний баг" if i == 0 else E.name
		c.tx(Kit.B7, nm, r.position.x + 13, r.position.y + 13, c.fpx(Kit.B7, nm, 11.5, w - 70), Kit.SM); c.tx(Kit.B9, "%d%%" % ceili(_pwr(i) * 100), r.end.x - 13, r.position.y + 13, 13, Kit.CRM, 1)
		c.bar(Rect2(r.position.x + 13, r.position.y + 25, w - 26, 6), _pwr(i), Color("4f9be8") if i == 0 else Color("d8452f"))
	var tl := maxi(0, int(F.tmax - F.t)); c.panel(Rect2(x - 33, 3, 66, 44), 11); c.tx(Kit.B9, "%d:%02d" % [tl / 60, tl % 60], x, 25, 17, Kit.GLD if tl > 20 else Kit.RED, 0)
	if phase == "fight":
		var r := Rect2(size.x - sr - 44, 6, 44, 34); c.btn(r, "×%d" % int(sp), _speed, 1, 17); r.position.x -= 74; r.size.x = 70; c.btn(r, "Гар" if F.manual else "Авто", _auto, 1 if F.manual else 0, 15)
	for sd in 2:
		var n := 0
		for q in feed:
			if q.sd != sd: continue
			var w := maxf(130, c.tw(Kit.B9, q.s, 13) + 26); var r := Rect2(sl if sd == 0 else size.x - sr - w, 54 + n * 36, w, 33); c.box(r, Color(0.1, 0.05, 0.02, 0.78), 1.2, Color("5f9fe0") if sd == 0 else Color("d8553f"), 8)
			c.tx(Kit.B7, q.n, r.position.x + 10, r.position.y + 10, 10, Color("cfe0ff") if sd == 0 else Color("ffc9bd")); c.tx(Kit.B9, q.s, r.position.x + 10, r.position.y + 22.5, 13, Kit.GLD); n += 1
func _cmd(c: Kit) -> void:
	if not ready_ or phase == "end": return
	if phase == "team": _team(c); return
	var L := F.side(0); var y := size.y - sb - 62
	for i in L.size():
		var u: HB.Un = L[i]; var r := Rect2(sl + i * 60, y, 56, 60); var on_ := F.pick == u; c.tile(r, 2.0 if on_ else 1.0, Color("ffd24a") if on_ else Color("c99a4a88")); c.im("hd_" + u.id, Rect2(r.position + Vector2(8, 3), Vector2(40, 40)), Color.WHITE if u.hp > 0 else Color(0.35, 0.35, 0.35))
		c.flat(Rect2(r.position.x + 5, r.end.y - 15, 46, 5), Color("1a0a04")); c.flat(Rect2(r.position.x + 5, r.end.y - 15, 46 * clampf(u.hp / u.mx, 0, 1), 5), Color("5cc25a") if u.hp > u.mx * 0.35 else Color("e0602f"))
		if F.ar: c.flat(Rect2(r.position.x + 5, r.end.y - 8, 46, 4), Color("0a1420")); c.flat(Rect2(r.position.x + 5, r.end.y - 8, 0.46 * u.ep, 4), Color("4fb4ff"))
		else: for j in 5: c.dot(Vector2(r.position.x + 9 + j * 9.6, r.end.y - 6), 3.4, Color("4fb4ff") if j < u.en else Color("1a2a3a"))
	var P := F.pick; if P == null or not F.manual: return
	var K := F.skills(P); var n := 4 + (1 if F.ar else 0)
	for i in n:
		var r := Rect2(size.x - sr - (n - i) * 66, y - 4, 60, 66); var ok := i == 4 or F.can(P, i); var dn := c.hit(r, _skill.bind(i)); c.tile(r, 2.0 if pick == i else 1.0, Color("ffd24a") if pick == i or dn else Color("c99a4a99"))
		if i == 4: c.tx(Kit.B9, "+50%", r.get_center().x, r.position.y + 25, 15, Color("4fb4ff"), 0); c.tx(Kit.B7, "Амрах", r.get_center().x, r.end.y - 10, 11, Kit.CRM, 0); continue
		c.im("hs_%s%d" % [P.id, i], Rect2(r.position + Vector2(12, 3), Vector2(36, 36)), Color.WHITE if ok else Color(0.4, 0.4, 0.42)); var N := c.lines(Kit.B7, K[i].n, 9.5, 58)
		for j in mini(2, N.size()): c.tx(Kit.B7, N[j], r.get_center().x, r.position.y + (52 if N.size() == 1 else 46 + j * 11), 9.5, Kit.CRM if ok else Kit.SM, 0)
		if not F.open_(P, i): c.tx(Kit.B9, "Lv %d" % HB.UNL[i], r.get_center().x, r.position.y + 21, 14, Color.WHITE, 0)
		elif F.ar and P.cdn[i] > 0: c.tx(Kit.B9, str(P.cdn[i]), r.get_center().x, r.position.y + 25, 20, Color.WHITE, 0)
		else: c.dot(r.position + Vector2(50, 9), 8, Color("123a66")); c.tx(Kit.B9, str(F.cost(i)), r.position.x + 50, r.position.y + 9.5, 10.5, Color("bfe4ff") if ok else Kit.RED, 0)
	var s: String = "%s: дайсан дээр дарж цохи" % P.nm if pick < 0 else "«%s»: дайсан сонго" % K[pick].n; c.tx(Kit.B7, s, size.x - sr - n * 33, y - 16, 13, Kit.GLD, 0)

func _team(c: Kit) -> void:
	var y := size.y - sb - 100; c.flat(Rect2(0, y - 8, size.x, size.y - y + 8), Color(0.07, 0.03, 0.01, 0.62)); var me: float = CP.tpow3(T) if E.k == "ar" else CP.pow_(T) + (WG.power() - CP.pow_(CP.best()) if E.get("army") else 0.0); var ok: bool = me >= E.need * 0.98
	var x := size.x / 2; c.panel(Rect2(x - 120, 52, 240, 32), 10); c.tx(Kit.B9, GS.f(me), x - 14, 68, 16, Kit.GRN if ok else Kit.ORG, 1); c.tx(Kit.B7, "/", x, 68, 14, Kit.SM, 0); c.tx(Kit.B9, GS.f(E.need), x + 14, 68, 16, Kit.CRM)
	c.tx(Kit.B9, "%d / %d" % [T.size(), E.n], sl + 6, y + 6, 14, Kit.GLD); c.tx(Kit.B7, "Баатраа сонго" + (" · %s заавал" % HS.H[E.req].n if E.req else ""), sl + 54, y + 6, 13, Kit.CRM)
	c.btn(Rect2(size.x - sr - 168, y + 40, 168, 52), "Тулах", _go, 0, 23, "", T.is_empty()); c.btn(Rect2(size.x - sr - 168, y + 2, 168, 32), "Шилдэг", _best, 1, 14)
func _tray() -> void:
	tray.visible = phase == "team" and ready_; if not tray.visible: return
	tray.put(Rect2(sl, size.y - sb - 82, size.x - sl - sr - 178, 82), dens, _cards, true)
func _cards(c: Kit) -> float:
	var L := CP.mine(); L.sort_custom(func(a, b) -> bool: return T.has(a) and not T.has(b) if T.has(a) != T.has(b) else HS.power(a) > HS.power(b))
	for i in L.size():
		var id: String = L[i]; var on_ := T.has(id); var r := Rect2(i * 66 + 1, 1, 62, 80); var dn := c.hit(r, _tog.bind(id)); c.tile(r, 2.4 if on_ else 1.0, Color("ffd24a") if on_ else Color("ffffff") if dn else Color("c99a4a66")); c.im("hd_" + id, Rect2(r.position + Vector2(9, 5), Vector2(44, 44)), Color.WHITE if on_ else Color(0.6, 0.58, 0.56))
		c.dot(r.position + Vector2(10, 10), 7, Color("2a1408")); c.dot(r.position + Vector2(10, 10), 5.5, EC[F.D.el[id]]); var nm: String = HS.H[id].n.split(" ")[0]; c.tx(Kit.B7, nm, r.get_center().x, 57, c.fpx(Kit.B7, nm, 11, 58), Kit.CRM if on_ else Kit.SM, 0); c.tx(Kit.B9, GS.f(HS.power(id)), r.get_center().x, 71, 11.5, Kit.GLD if on_ else Kit.SM, 0)
	return L.size() * 66
func _tog(id: String) -> void:
	if T.has(id):
		if id == E.req: news("%s заавал орно" % HS.H[id].n); return
		T.erase(id)
	else:
		if T.size() >= E.n: news("%d баатар сонгосон байна. Нэгийг нь хас" % E.n); return
		var w := "" if E.n == 3 else CP.why(T, id); if w: news(w); return
		T.append(id)
	_again()
func _best() -> void:
	T = CP.best(E.n); if E.req and not T.has(E.req): T.pop_back(); T.push_front(E.req)
	_again()
func _again() -> void:
	if T.is_empty(): F.U = F.U.filter(func(u) -> bool: return u.side == 1); F.start()
	else: F = E.make.call(T); _seats(); _want()
	cmd.queue_redraw(); tray.k.queue_redraw()
func _go() -> void:
	if T.is_empty() or not Q.filter(func(q) -> bool: return q[0] != "fx").is_empty() or not E.pay.call(): return
	phase = "fight"; F.manual = not (autoa if F.ar else autoc); F.wait = false; tray.visible = false
	for k in [top, cmd, over]: k.queue_redraw()
func _speed() -> void: sp = 1.0 if sp >= 3 else sp + 1; fast = sp; top.queue_redraw()
func _auto() -> void:
	F.manual = not F.manual; if F.ar: autoa = not F.manual
	else: autoc = not F.manual
	if not F.manual and F.pick:
		var u := F.pick; F.pick = null; F.auto(u); F.tq = 0.4
	pick = -1; key = ""
func _can_hit() -> bool: return pick < 0 or F.needs(F.skills(F.pick)[pick])
func _skill(i: int) -> void:
	var u := F.pick; if u == null: return
	if i == 4: F.pick = null; F.rest(u); pick = -1; key = ""; return
	if not F.can(u, i): news("%d-р түвшинд нээгдэнэ" % HB.UNL[i] if not F.open_(u, i) else "Энерги хүрэхгүй" if not F.ar or u.cdn[i] <= 0 else "%d ээлжийн дараа" % u.cdn[i]); return
	var L := F.live(1); if F.needs(F.skills(u)[i]) and L.size() > 1: pick = -1 if pick == i else i; key = ""; return
	_cast(u, i, L[0] if L.size() else null)
func _cast(u: HB.Un, i: int, g: HB.Un) -> void:
	pick = -1; key = ""; var o := F.use(u, i, g)
	if o or u.hp <= 0: F.pick = null; F.tq = 0.4
	else: news("Дахин нэг үйлдэл хий")
func _tap(p: Vector2) -> void:
	if phase != "fight" or F.pick == null: return
	var b: HB.Un = null; var d := 70.0
	for u in F.live(1): var q := p.distance_to(Vector2(u.x, u.y - H0 * u.z * 0.5)); if q < d: d = q; b = u
	if b == null: return
	var u := F.pick
	if pick >= 0: _cast(u, pick, b); return
	if F.ar and F.on(b, "sl") and F.live(1).any(func(x) -> bool: return not F.on(x, "sl")): news("Нуугдсан байна"); return
	F.pick = null; F.attack(u, b); key = ""
func news(s: String) -> void: text = s; text_t = 1.8; over.queue_redraw()
func _quit() -> void:
	if phase == "fight" and not F.over and text != "Дахин дарж гар": news("Дахин дарж гар"); return
	var k: String = E.k; main.end_war(); main.win.open({cm = "camp", tr = "tribe", ar = "arena", to = "tour"}[k])
func _retry() -> void:
	if F.won:
		if E.s + 1 >= CP.ns(E.c): _quit()
		else: CP.camp(main, E.c, E.s + 1, E.h)
		return
	_line(); for k in [top, cmd, over]: k.queue_redraw()
	_tray()

func _over(c: Kit) -> void:
	if not ready_:
		c.flat(Rect2(Vector2.ZERO, size), Color("120a05")); c.tx(Kit.TI, E.name, size.x / 2, size.y / 2 - 26, 28, Kit.GLD, 0); c.tx(Kit.B7, E.sub, size.x / 2, size.y / 2 + 4, 15, Kit.SM, 0)
		c.bar(Rect2(size.x / 2 - 130, size.y / 2 + 30, 260, 9), clampf(1 - float(Q.size()) / qn, 0.04, 1) * 1.0); return
	if cut:
		var t: float = cut.t; var en: bool = cut.u.side == 1; var k := clampf(t / 0.16, 0, 1); var e := 1 - pow(1 - k, 3); var al := clampf(((1.25 if cut.u.boss else 0.95) - t) / 0.15, 0, 1); var H := size.y * 0.56; var y := (size.y - H) / 2
		c.flat(Rect2(Vector2.ZERO, size), Color(0, 0, 0, 0.35 * al)); c.flat(Rect2(0, y, size.x, H), Color(Color("5a0e08") if en else Color("3a2208"), 0.93 * al)); for q in [y, y + H - 3]: c.flat(Rect2(0, q, size.x, 3), Color(Color("ff9a78") if en else Color("f3cf7a"), al))
		var pic_: String = "" if cut.u.boss else "ha_" + cut.u.id; var W := size.x * 0.34; var x := lerpf(size.x, size.x - W - 30, e) if en else lerpf(-W, 30, e); var r := Rect2(x, y - 26, W, H + 23)
		if pic_: c.fit(pic_, r, Color(1, 1, 1, al), true)
		elif S.get("chief"): var tx_: Texture2D = S.chief; var h := r.size.y; var w := h * tx_.get_width() / tx_.get_height(); c.tex(tx_, Rect2(r.end.x - w, r.position.y, w, h), Color(1, 1, 1, al))
		var X := size.x * 0.33 if en else size.x * 0.42; c.tx(Kit.B7, cut.u.nm, X, size.y / 2 - 24, 17, Color(1, 0.84, 0.44, al), 0 if en else -1); c.tx(Kit.TI, cut.s, X, size.y / 2 + 10, c.fpx(Kit.TI, cut.s, 36, size.x * 0.52), Color(1, 0.95, 0.8, al), 0 if en else -1)
	if text_t > 0: var w := minf(size.x - 40, c.tw(Kit.B7, text, 14) + 34); var r := Rect2((size.x - w) / 2, 90, w, 28); c.box(r, Color(0.05, 0.025, 0.01, 0.8), 0, Color.WHITE, 14); c.tx(Kit.B7, text, size.x / 2, 104, 14, Kit.CRM, 0, false)
	if phase == "end": _result(c)
func _result(c: Kit) -> void:
	c.hit(Rect2(Vector2.ZERO, size), Callable()); c.flat(Rect2(Vector2.ZERO, size), Color(0.03, 0.015, 0, 0.62)); var L := F.side(0); var P: Array = got.get("prize", []); var W := 470.0; var hh := 330.0; var r := Rect2(size.x / 2 - W / 2, size.y / 2 - hh / 2, W, hh); c.panel(r, 24); var x := size.x / 2; var y := r.position.y
	c.tx(Kit.TI, "Ялалт" if F.won else "Ялагдал", x, y + 36, 32, Kit.GLD if F.won else Kit.RED, 0)
	if got.has("n"):
		for i in 3: var z := 30.0 if i != 1 else 36.0; c.im("st1" if i < got.n else "st0", Rect2(x - 58 + i * 40 - (3 if i == 1 else 0), y + 60 - (4 if i == 1 else 0), z, z))
	else: c.tx(Kit.B7, E.name + " · " + E.sub, x, y + 72, 14, Kit.SM, 0)
	var mx := 1.0; for u in L: mx = maxf(mx, u.dd)
	for i in L.size():
		var u: HB.Un = L[i]; var q := Rect2(x - L.size() * 41 + i * 82 + 3, y + 104, 76, 96); c.tile(q, 1.6 if u.dd == mx else 1.0, Color("ffd24a") if u.dd == mx else Color("c99a4a66")); c.im("hd_" + u.id, Rect2(q.position + Vector2(15, 5), Vector2(46, 46)), Color.WHITE if u.hp > 0 else Color(0.4, 0.4, 0.4))
		c.tx(Kit.B7, u.nm, q.get_center().x, q.position.y + 59, c.fpx(Kit.B7, u.nm, 11, 70), Kit.CRM, 0); c.tx(Kit.B9, GS.N(roundf(u.dd)), q.get_center().x, q.position.y + 74, 12.5, Kit.GLD, 0); c.bar(Rect2(q.position.x + 8, q.end.y - 11, 60, 4), u.dd / mx, Color("e8a02a"))
	var w := 0.0; for p in P: w += c.tw(Kit.B9, "+" + GS.f(p[1]), 17) + 48
	var X := x - w / 2 + 8
	for p in P: var s := "+" + GS.f(p[1]); X += c.ich("i_" + p[0], X, y + 222, 26) + 5; c.tx(Kit.B9, s, X, y + 223, 17, Kit.GRN); X += c.tw(Kit.B9, s, 17) + 16
	var nt: String = got.get("note", ""); if nt == "" and not F.won: nt = "Баатраа хүчжүүлээд дахин оролд"
	if nt: c.tx(Kit.B7, nt, x, y + 250, 14, Kit.CRM, 0)
	var two: bool = E.k == "cm"; if two: c.btn(Rect2(x - 196, r.end.y - 62, 188, 46), "Буцах", _quit, 1, 17); c.btn(Rect2(x + 8, r.end.y - 62, 188, 46), "Дахин" if not F.won else "Дараагийн үе" if E.s + 1 < CP.ns(E.c) else "Үргэлжлүүлэх", _retry, 0, 17)
	else: c.btn(Rect2(x - 95, r.end.y - 62, 190, 46), "Үргэлжлүүлэх", _quit, 0, 18)

# ---- fingers
var fin := -1; var kit = null; var hitn := -1; var t0 := Vector2.ZERO; var lp := Vector2.ZERO; var mv := false; var intray := false
func touch(i: int, p: Vector2, down: bool) -> void:
	if not ready_ or cut: return
	if down:
		if fin >= 0: return
		fin = i; t0 = p; lp = p; mv = false; kit = null; intray = tray.visible and Rect2(tray.position, tray.size).has_point(p); tray.held = intray; tray.v = 0
		for k: Kit in [over, tray.k, top, cmd] if tray.visible else [over, top, cmd]:
			var q: Vector2 = p - tray.position - tray.k.position if k == tray.k else p; if k == tray.k and not intray: continue
			var a := k.at(q); if a >= 0: kit = k; hitn = a; k.down = a; k.queue_redraw(); break
		return
	if i != fin: return
	fin = -1; tray.held = false
	if kit:
		var k: Kit = kit; kit = null; k.down = -1; k.queue_redraw(); var q: Vector2 = p - tray.position - tray.k.position if k == tray.k else p
		if not mv and hitn < k.hits.size() and k.hits[hitn][0].grow(12).has_point(q) and k.hits[hitn][1].is_valid(): k.hits[hitn][1].call()
	elif not mv: _tap(p)
func drag(i: int, p: Vector2) -> void:
	if i != fin: return
	if not mv and t0.distance_to(p) > 9: mv = true
	if intray and mv: tray.move(p.x - lp.x); tray.v = (p.x - lp.x) * 60
	lp = p
func wheel(_f: float) -> void: pass
func test(s: String) -> void:
	var a := s.split(",")
	match a[0]:
		"go": _go()
		"run": for i in int(float(a[1]) * 20): if not F.over: F.step(0.05); F.cut = {}; F.dm = F.dm.filter(func(q) -> bool: q.t += 0.05; return q.t < 1.3); F.fx = F.fx.filter(func(q) -> bool: q.t += 0.05; return q.t < 1)
		"man": F.manual = true
		"cut": cut = {u = F.side(int(a[1]))[0] if not E.boss or a[1] == "0" else F.U.filter(func(u) -> bool: return u.boss)[0], s = "Дэлхийн эзэн", t = 0.4}; over.queue_redraw()
		"time": tf = 0; tu = 0; tx = 0
