extends Control
# «Түүхэн аян»: the two campaign screens of the current game (a_ch.gd chapters, a_st.gd board) over everything; cp.gd keeps the rules.
var main; var dens := 2.0; var sl := 8.0; var sr := 8.0; var sb := 6.0
var pg: APage; var kind := ""; var s := 0.4; var ox := 0.0; var full := 1671.0; var ready_ := false; var toast := Kit.new(); var msg := ""; var msg_t := 0.0; static var mus := true
var todo := []; var dlg := ADlg.new()
func _init() -> void: mouse_filter = MOUSE_FILTER_IGNORE; clip_contents = true; toast.paint = _toast; dlg.host = self; dlg.mouse_filter = MOUSE_FILTER_IGNORE; dlg.close()
func open(k: String, ci := 0, res := {}) -> void:
	todo = [k, ci, res]; Assets.pack("fx"); if AY.here(): _go()
func _go() -> void:
	kind = todo[0]; if pg: remove_child(pg); pg.queue_free()
	pg = load("res://a_%s.gd" % kind).new(); pg.host = self; add_child(pg); if toast.get_parent(): remove_child(toast)
	if dlg.get_parent(): remove_child(dlg)
	add_child(dlg); add_child(toast); relay(); if kind == "st": pg.ci = todo[1]; pg.res = todo[2]
	pg.start(); ready_ = true
func relay() -> void:
	toast.size = size; toast.dens = dens; dlg.size = size; dlg.dens = dens; dlg.queue_redraw(); if pg == null: return
	var w := size.x - (sl - 8) - (sr - 8); s = minf(size.y / 941, w / (1671.0 if kind == "ch" else 1500.0)); AY.dens = dens * s; pg.scale = Vector2(s, s); pg.position = Vector2(sl - 8, 0); ox = (sl - 8) / s; full = size.x / s; pg.W = w / s; pg.H = size.y / s; pg.size = Vector2(pg.W, pg.H); pg.lay()
var tf := -1; var tu := 0; var tm := 0  # test: cost of a frame
func tick(dt: float) -> void:
	var u := Time.get_ticks_usec(); _tick(dt); if tf < 0: return
	u = Time.get_ticks_usec() - u; tu += u; tm = maxi(tm, u); tf += 1
	if tf == 200: print("TIME %s tick %d us (max %d), draws %d, video %d MB" % [kind, tu / tf, tm, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576]); tf = -1
func _tick(dt: float) -> void:
	if pg == null: if AY.here(): _go()
	if AY.late and Assets.need(["ay/board2.webp", "ay/card2.webp", "ay/ray2.webp", "ay/shade2.webp"]) and AY.here(): AY.late = false; pg.lay(); pg.pressed()
	if pg: pg.tick(minf(dt, 0.1)); dlg.tick(minf(dt, 0.1)); _gifts(dt)
	if msg_t > 0: msg_t -= dt; if msg_t <= 0: toast.queue_redraw()
var gt := 0.0
func _gifts(dt: float) -> void:  # after a won chapter, when the board is quiet: the word about shards, the closing page, the hero to choose
	if kind != "st" or dlg.kind or pg.busy or pg.opt >= 0 or not (CP.hpick or CP.ended or CP.word): gt = 0; return
	gt += dt; if gt < 1.5: return
	gt = 0; if CP.word: say(CP.word); CP.word = ""
	elif CP.ended: dlg.open("end")
	elif not CP.hpick.o.any(func(q) -> bool: return not HS.has(q)): CP.hpick = {}; say("Бүх баатар танд байна. +%d Алт" % HU.paid("once", 30))
	else: dlg.open("pick")
func say(m: String) -> void: msg = m; msg_t = 2.2; toast.queue_redraw()
func news(m: String) -> void: say(m)
func _toast(c: Kit) -> void:
	if msg_t <= 0: return
	var w := c.tw(Kit.B7, msg, 15) + 40; var r := Rect2((size.x - w) / 2, size.y * 0.42, w, 38); c.box(r, Color("2a1406f2"), 1.6, Color("d99b35"), 12); c.tx(Kit.B7, msg, size.x / 2, r.get_center().y, 15, Kit.CRM, 0)
func board(ci: int) -> void: open("st", ci)
func chapters() -> void: open("ch")
func leave() -> void: var m = main; music(-1); AY.drop(); AY.F.clear(); m.end_war(); m.win.open("dain")
func heroes() -> void: var m = main; m.camp_at = todo; music(-1); AY.drop(); AY.F.clear(); m.end_war(); m.win.open("hero", "camp")
func rank() -> void: dlg.open("rank")
func energy() -> void: dlg.open("sup")
func music(i: int) -> void:
	if OS.has_feature("web"): JavaScriptBridge.eval("window.gmus&&window.gmus(%d)" % (i + 1 if mus and i >= 0 else 0))
func mustog() -> void: mus = not mus; music(CP.at if mus else -1); pg.pressed()
# ---- fingers
var fin := -1; var hit := -1; var t0 := Vector2.ZERO; var mv := false; var lp := Vector2.ZERO
func touch(i: int, p: Vector2, down: bool) -> void:
	if pg == null: return
	if dlg.kind or dlg.kt:
		if down and fin < 0: fin = i; dlg.touch(p, true)
		elif not down and i == fin: fin = -1; dlg.touch(p, false)
		return
	var q := (p - pg.position) / s
	if down:
		if fin >= 0: return
		fin = i; t0 = p; lp = p; mv = false; hit = pg.at(q); if hit >= 0: pg.down = pg.B[hit][2]; pg.pressed()
		return
	if i != fin: return
	fin = -1; var id := pg.down; pg.down = ""; pg.pressed()
	if mv and absf(p.x - t0.x) > 60 and absf(p.x - t0.x) > absf(p.y - t0.y): pg.swipe(p.x - t0.x); return
	if mv: return
	var h := pg.at(q); if h >= 0 and pg.B[h][2] == id: pg.B[h][1].call()
	else: pg.tap(q)
func drag(i: int, p: Vector2) -> void:
	if i != fin: return
	if dlg.kind: dlg.drag(p); return
	if t0.distance_to(p) > 10: mv = true
	if pg.has_method("scroll"): pg.scroll((p.y - lp.y) / s)
	lp = p
func wheel(_f: float) -> void: pass
func test(a: String) -> void:
	if a == "end": CP.ended = {r = CP.charm(5)}; dlg.open("end"); dlg.et = 7
	elif a == "pick": CP.hpick = {c = 15, o = CP.free3()}; dlg.open("pick")
	elif a.begins_with("prize,"): var R := {note = ""}; var c := int(a.get_slice(",", 1)); var r := CP._end(c, R); pg.opi = {i = pg.n - 1, st = 3, P = [["coin", 17000.0, ""], ["meat", 5000.0, ""], ["alt", 12.0, " Алт"]] + ([["hrl_" + r.id, 1.0, " " + r.n + " " + "★".repeat(int(r.s))]] if r else []), note = R.note}; pg.opt = 2.5
	elif a.begins_with("dlg,"): dlg.open(a.get_slice(",", 1)); dlg.tab = a.get_slice(",", 2) if a.get_slice_count(",") > 2 else "top"
	elif a == "time": tf = 0; tu = 0; tm = 0
	else: pg.test(a)
func fight(ci: int, i: int, hd: bool) -> void:  # from the board into the battle; h_host/f_host or the sea one takes the screen
	var m = main; music(-1); AY.keep(["e%d" % (ci + 1), "s%d" % (ci + 1)]); CP.camp(m, ci, i, hd)
