extends RefCounted
# --monkey=seed : presses every button it can find, in random order, and checks that nothing goes below zero. Run with --headless.
var m; var n := 0; var r := RandomNumberGenerator.new(); var seen := {}; var opened := {}
func start(main, s: int) -> void: m = main; r.seed = s
func big() -> void:  # a headless window is tiny: give the windows a phone's size
	m.win.size = Vector2([844, 734, 667][r.randi() % 3], 390); m.win.dens = 2.0; m.win.relay()
func tick() -> void:
	if m.frames < 5: return
	if n == 0: big()
	n += 1; if n % 2: return
	var w = m.win
	if m.war: _war(); return
	if m.place.on() and m.place.has_method("list"):  # decorating: strokes and buttons
		var u = m.place; opened["deco " + u.cat] = 1; var Z: Vector2 = m.world.css if m.world.css.x > 600 else Vector2(844, 390)
		for i in 6:
			if not u.on(): return
			var a := Vector2(r.randf_range(0, Z.x), r.randf_range(0, Z.y))
			if r.randf() < 0.4: var k = [u.L, u.R, u.B.k][r.randi() % 3]; if k.hits.size() and not (k == u.R and r.randf() < 0.7): var h = k.hits[r.randi() % k.hits.size()]; h[1].call() if h[1].is_valid() else null; continue
			if u.press(a):
				for j in r.randi() % 5: u.drag(a + Vector2(r.randf_range(-90, 90), r.randf_range(-60, 60)))
				u.release(a)
		if r.randf() < 0.03: u.end()
		return
	if m.place.on():
		for i in 1 + r.randi() % 20: m.place.tap(Vector2(r.randf_range(0, m.world.css.x), r.randf_range(0, m.world.css.y))); if m.place.ok: break
		opened["place"] = 1; if m.place.ok and r.randf() < 0.8: m.place.done()
		else: m.place.end()
		return
	if not w.on() and OS.has_environment("CAMP") and CP.here(): CP.at = r.randi() % 8; m._camp("st", CP.at); return
	if not w.on() and (OS.has_environment("DECO") or r.randf() < 0.04):
		if r.randf() < 0.5: w.open("herem")
		else: w.find("herem").deco()
		return
	if not w.on() and OS.has_environment("WARS"): w.open(["dain", "camp", "camp", "tribe", "arena", "clanwar", "fleet"].filter(func(k) -> bool: return w.P.any(func(p) -> bool: return p.has(k)) if "P" in w else true).pick_random()); return
	if not w.on(): w.open(["menu", "season", "zasag", "hural", "sup", "mail", "tour", "naadam", "nd:a", "nd:r", "nd:w", "nd:ti", "guide", "butch", "agh", "market", "guide", "help", "ntb", "quests", "soc", "guild", "chat", "prof", "vip", "gift", "new", "buy", "g:list", "chat:clan", "barilga", "res", "market", "bld:ger", "trn:hureo", "gear", "wk", "cehuud", "mal", "bag", "trade", "orders", "hosp", "winter", "seal", "grp:tar", "grp:mod", "hero", "summon", "rbox", "forge", "arm:chinggis:sword", "arm:chinggis:boots", "school", "book"][r.randi() % 26]); return
	opened[w.skey if w.skey else w.key] = 1
	if n % 400 == 0: GS.res = {}; GS.load_all(); GS.D.at.merge(HS.D.get("at", {})); GS.D.at.merge(WG.D.get("at", {})); GS.D.at.merge(HU.D.at); GS.res.stn = 4e5; GS.res.alt = 90000.0; GS.res.gold = 9e7; GS.ver += 1
	if n % 90 == 0:  # let time pass
		for k in GS.upg: GS.upg[k].end -= 9e6
		for q in ["q", "q2"]: if GS.tal[q]: GS.tal[q].end -= 9e6
		if GS.trj: GS.trj.end -= 9e6
		if GS.uj: GS.uj.end -= 9e6
		for k in GX.sites: GX.sites[k].end -= 9e6
		for q in GX.trips: q.end -= 9e6
		if GX.otor: GX.otor.t1 -= 9e6
		if GX.heal: GX.heal.end -= 9e6
		GX.shift += 700; m.world.caravan.gone = 451.0; m.world.caravan.step(0.1); if m.world.caravan.state == "in": m.world.caravan.p.x = 400; m.world.caravan.step(0.1)
		if r.randf() < 0.5: m.world.wall.hit(0.3, "Дээрэмчид", false)
		if m.world.wall.fx: m.world.wall.fx.t1 -= 9e6
		for q in m.world.deco.later: q[0] -= 9e6
		GS.last -= [5000, 40000][r.randi() % 2]; EC.gain(r.randf() * 4000)
	if w.skey == "info": w.unsheet(); return
	if w.skey and r.randf() < 0.1: w.press(Vector2(3, 380)); w.release(Vector2(3, 380)); return
	var L := []; var A: Array = (w.spanes if w.skey else w.panes).duplicate(); if w.skey == "": A.append(null)
	var pp = A[r.randi() % A.size()]; for h in (pp.k if pp else w.head).hits: L.append([pp, h[0], h[1]])
	if L.is_empty():
		if A.size() == 1: print("MONKEY no buttons in ", w.key, " ", w.skey); w.close()
		return
	var h: Array = L[r.randi() % L.size()]; var c: Vector2 = h[1].get_center()
	if h[0]:
		var off: Vector2 = h[0].k.position; var a: Vector2 = c + off
		if not Rect2(Vector2.ZERO, h[0].size).grow(-1).has_point(a):  # bring it on screen first
			var p = h[0]; p.off = clampf((c.x - p.size.x / 2) if p.side else (c.y - p.size.y / 2), 0, p.room()); p.place(); a = c + p.k.position
			if not Rect2(Vector2.ZERO, p.size).has_point(a): print("MONKEY cannot reach ", w.key, " ", c, " room ", p.room(), " size ", p.size, " h ", p.k.h); return
		c = a + h[0].position
	var was: String = w.key + "|" + w.skey; w.press(c); if r.randf() < 0.3: w.motion(c + Vector2(3, 0))
	if r.randf() < 0.1: w.motion(c + Vector2(0, 60)); w.motion(c + Vector2(40, 90))
	w.release(c); seen[was] = int(seen.get(was, 0)) + 1
	for k in GS.res: if GS.res[k] < -0.01 or is_nan(GS.res[k]): print("MONKEY below zero ", k, " ", GS.res[k], " after ", was, " ", c); GS.res[k] = 0.0
	for k in GS.it: if GS.it[k] < 0: print("MONKEY items below zero ", k)
	for k in GX.hurt: if GX.hurt[k].any(func(v): return v < 0): print("MONKEY hurt below zero")
	for k in GS.an: if GS.an[k] < 0: print("MONKEY animals below zero")
	for k in GS.bld: if GS.bld[k] > 25: print("MONKEY level over ", k)
	if n >= 5000: print("MONKEY done, windows: ", opened.size(), " ", opened.keys()); m.get_tree().quit()

var wn := 0
func _war() -> void:  # inside a war: any button, any place
	var h = m.war; wn += 1; opened[h.get_script().resource_path.get_file()] = 1
	if wn > 900: wn = 0; m.end_war(); return
	if "dlg" in h: _camp(h); return
	if not "cmd" in h or not "over" in h:
		if wn > 40: wn = 0; m.end_war()
		return
	if not "tray" in h:
		if not h.ready_: return
		var L := [h.over, h.top, h.cmd]; var k = L[r.randi() % 3]; if k.hits.size() and r.randf() < 0.7: var q: Vector2 = k.hits[r.randi() % k.hits.size()][0].get_center(); h.touch(0, q, true); h.touch(0, q, false); return
		var p := Vector2(r.randf_range(100, 760), r.randf_range(90, 300)); h.touch(0, p, true); h.touch(0, p, false); if r.randf() < 0.1: h.test("run,6")
		return
	if not h.ready_ or h.cut: return
	var K := [h.over, h.top, h.cmd]; if h.tray.visible: K.append(h.tray.k)
	if r.randf() < 0.3: var p := Vector2(r.randf_range(400, 840), r.randf_range(100, 330)); h.touch(0, p, true); h.touch(0, p, false); return
	var k = K[r.randi() % K.size()]; if k.hits.is_empty(): if r.randf() < 0.3: h.test("run,4")
	if k.hits.is_empty(): return
	var q: Rect2 = k.hits[r.randi() % k.hits.size()][0]; if k == h.top and q.position.x < 60 and r.randf() < 0.8: return
	var p: Vector2 = q.get_center() + (h.tray.position + h.tray.k.position if k == h.tray.k else Vector2.ZERO); h.touch(0, p, true); if r.randf() < 0.2: h.drag(0, p + Vector2(40, 0))
	h.touch(0, p, false)
func _camp(h) -> void:
	if h.pg == null: return
	if h.kind == "st" and r.randf() < 0.02: h.fight(h.pg.ci, mini(h.pg.done, h.pg.n - 1), h.pg.hd); return
	if h.kind == "st" and h.dlg.kind == "" and r.randf() < 0.04: h.test(["prize,%d" % (r.randi() % 30), "pick", "end"][r.randi() % 3])
	var P := []
	if h.dlg.kind:
		for q in h.dlg.hits: P.append(q[0].get_center())
		for q in h.dlg.clipk.hits: P.append(q[0].get_center() + h.dlg.box_.position + h.dlg.clipk.position)
	else: for q in h.pg.B: P.append(q[0].get_center() * h.s + h.pg.position)
	P.append(Vector2(r.randf_range(0, 844), r.randf_range(0, 390))); opened["camp " + h.kind + h.dlg.kind] = 1; var p: Vector2 = P[r.randi() % P.size()]; h.touch(0, p, true); if r.randf() < 0.2: h.drag(0, p + Vector2(-90, r.randf_range(-60, 20)))
	h.touch(0, p, false); if h.kind == "st" and r.randf() < 0.1: h.pg.tap(Vector2(r.randf_range(200, 1400), r.randf_range(150, 800)))
