extends Control
# The window manager: full-screen windows, the sheet on top of them, touches and short messages.
var main; var dens := 2.0; var sl := 8.0; var sr := 8.0; var sb := 6.0
var key := ""; var back := []; var page = null; var pages := {}
var bg := TextureRect.new(); var shade := Control.new(); var head := Kit.new(); var body := Control.new(); var panes: Array[Pane] = []
var dim := ColorRect.new(); var sheet := Control.new(); var spanes: Array[Pane] = []; var skey := ""; var sbox := Rect2(); var toast := Kit.new(); var msg := ""; var msg_t := 0.0
var slow: Array = []  # layers that are off screen: drawn one in a frame
var sec := -1; var ver := -1; var tk: Kit = null; var tp: Pane = null; var ti := -1; var t0 := Vector2.ZERO; var lp := Vector2.ZERO; var lt := 0; var moved := false; var wait := 0.0; var drag := Callable()

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; visible = true
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	for c in [bg, shade, body, head, dim, sheet, toast]: c.mouse_filter = MOUSE_FILTER_IGNORE; add_child(c); c.visible = false
	shade.draw.connect(func():
		var S := shade.size; var a := Color("0a0503a6"); var b := Color("0a050340"); var c := Color("0a050380")
		for q in [[0.0, S.y * 0.3, a, b], [S.y * 0.3, S.y, b, c]]: shade.draw_polygon(PackedVector2Array([Vector2(0, q[0]), Vector2(S.x, q[0]), Vector2(S.x, q[1]), Vector2(0, q[1])]), PackedColorArray([q[2], q[2], q[3], q[3]])))
	head.paint = _head; toast.paint = _toast; dim.color = Color(0, 0, 0, 0.62); toast.visible = true
	GS.note = say; HU.load_all(self)
	for f in ["w_rw", "w_pow", "w_input", "w_prof", "w_vip", "w_gift", "w_buy", "w_soc", "w_guild", "w_chat", "w_hmenu", "w_quest", "w_naad", "w_guide", "w_bld", "w_army", "w_shop", "w_res", "w_store", "w_more", "w_seal", "w_hero", "w_harm", "w_sum", "w_school", "w_war", "w_camp", "w_clan", "w_lvl"]:
		if ResourceLoader.exists("res://%s.gd" % f): var o = load("res://%s.gd" % f).new(); o.w = self; pages[f] = o

func on() -> bool: return key != "" or skey != ""
func full() -> bool: return key != ""
func say(s: String) -> void: msg = s; msg_t = 2.4; toast.queue_redraw()
func later() -> void: say("Энэ хэсэг дараагийн алхамд нээгдэнэ")

func find(k: String):
	for f in pages: if pages[f].has(k): return pages[f]
	return null
func open(k: String, from := "") -> void:
	var gk: String = {buy = "shop", soc = "fr", chat = "chat", patrol = "gift", zasag = "zasag", herem = "herem"}.get(k.get_slice(":", 0), "")
	if gk and EC.shut(gk): say(EC.why(gk)); return
	if k == "camp": var a: Array = main.camp_at; main.camp_at = []; back.clear(); main.go_camp(a); return  # the campaign has screens of its own
	var p = find(k); if p == null: later(); return
	if p.has_method("small") and p.small(k): ask(k); return  # it is only a sheet
	if k != key:
		if from: back.append(from)
		else: back.clear()
	idle = 0.0; unsheet(); key = k; page = p; if p.has_method("enter"): p.enter(k)
	bg.texture = Assets.now("win/bg_" + p.bg(k)); build(true)
func close() -> void:
	if back.size(): var b: String = back.pop_back(); var q := back.duplicate(); open(b); back = q; return
	idle = 0.0; bg.texture = null; key = ""; page = null; unsheet(); for c in [bg, shade, body, head]: c.visible = false
	for p in panes: p.queue_free()
	panes.clear(); main.woke()
func tab() -> void: unsheet(); build(true)  # another page of the same window, from its top
func shut() -> void: back.clear(); close()  # straight back to the village
func relay() -> void:
	for c in [bg, shade, body, head, dim, sheet, toast]: c.size = size
	head.dens = dens; toast.dens = dens; toast.queue_redraw(); shade.queue_redraw()
	if key: build(true)
	if skey: build_sheet(true)

# areas of the window: [rect, paint, sideways?]
func build(fresh := false) -> void:
	for c in [bg, shade, body, head]: c.visible = true
	var L: Array = page.layout(key, Rect2(sl, 58, size.x - sl - sr, size.y - 58 - sb)); _fill(body, panes, L, fresh); head.queue_redraw(); main.slept()
func _fill(par: Control, P: Array[Pane], L: Array, fresh: bool) -> void:
	while P.size() > L.size(): P.pop_back().queue_free()
	while P.size() < L.size(): var p := Pane.new(); par.add_child(p); P.append(p)
	for i in L.size():
		P[i].put(L[i][0], dens, L[i][1], L[i].size() > 2 and L[i][2])
		if fresh: P[i].off = L[i][3] if L[i].size() > 3 else 0.0; P[i].v = 0.0; P[i].place()
func redraw() -> void:  # something changed: same places, new content
	ver = GS.ver
	if key: build()
	if skey: build_sheet()
func act(f: Callable) -> Callable: return func() -> void: f.call(); redraw()

func ask(k: String) -> void: skey = k; dim.visible = true; sheet.visible = true; build_sheet(true)
func unsheet() -> void:
	skey = ""; dim.visible = false; sheet.visible = false
	for p in spanes: p.queue_free()
	spanes.clear(); if key == "": main.woke()
func build_sheet(fresh := false) -> void:
	var o = find(skey); if o == null: unsheet(); return
	var L: Array = o.layout(skey, Rect2(Vector2.ZERO, size)); sbox = L[0][0]; _fill(sheet, spanes, L, fresh)

func _head(k: Kit) -> void:
	if page == null: return
	var t: String = page.title(key); var w := maxf(196, minf(312, k.tw(Kit.TI, t, 22) + 130))
	k.im("h_ttl", Rect2(sl + 26, 5, w, 45))
	k.tx(Kit.TI, t, sl + 64, 26, k.fpx(Kit.TI, t, 22, w - 116), Color("f8d58a"))
	k.im("h_back", Rect2(sl + 1, 2, 52, 52), Color(1.2, 1.2, 1.2) if k.down == 0 else Color.WHITE); k.hit(Rect2(0, 0, sl + 70, 58), close)
	page.header(k, key, Rect2(sl + 26 + w, 4, size.x - sr - sl - 26 - w, 48))
func _toast(k: Kit) -> void:
	if msg_t <= 0: return
	var w := k.tw(Kit.B7, msg, 14) + 36; var r := Rect2((size.x - w) / 2, size.y * 0.5 - 21, w, 42); k.box(r, Color(0, 0, 0, 0.87), 2, Color("ffd770"), 10); k.tx(Kit.B7, msg, size.x / 2, r.get_center().y, 14, Color("f3e6c8"), 0, false)

var idle := 0.0; var late := 0.0
func pictures(dt: float) -> void:  # one waiting picture in a frame, then the layers that waited for it
	if Assets.want.size():
		var all := Assets.more()
		if key and bg.texture == null: bg.texture = Assets.now("win/bg_" + page.bg(key)); if bg.texture: return
		if not all and not Assets.here():
			late += dt; if key and msg_t <= 0 and late > 0.8: say("Зураг ачаалж байна")
			return
		late = 0.0
		if Assets.next(): idle = 0.0
		elif all: Assets.want.clear()
		for k in get_tree().get_nodes_in_group("kits"):
			if k.miss.size() and k.miss.keys().all(func(id): return Assets.pics.has(id)): k.queue_redraw()
	elif idle < 6.0:
		idle += dt; if idle >= (6.0 if key == "" else 1.0): Assets.trim(0.0 if key == "" else Assets.KEEP); idle = 6.0
func beat() -> bool:  # the village's work, once a second, also while a battle is on
	var s := int(GS.now()); if s == sec: return false
	sec = s; GS.step(); return true
var flies: Array = []
func fly(L: Array) -> void:  # prizes fly up to the line of resources: [[picture, from, place in the line], ..]
	for q in L:
		var t := TextureRect.new(); var a := Assets.at(q[0]); var x := AtlasTexture.new(); x.atlas = Assets.now(a[0]); x.region = Rect2(a[1], a[2], a[3], a[4]); t.texture = x; t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		t.mouse_filter = MOUSE_FILTER_IGNORE; t.size = Vector2(44, 44); t.position = q[1] - t.size / 2; add_child(t); flies.append([t, q[1], main.hud.slot(q[2]), -0.14 * flies.size()])
func tick(dt: float) -> void:
	for q in flies.duplicate():
		q[3] += dt; var f := clampf(q[3] / 0.75, 0, 1); var e := 2 * f * f if f < 0.5 else 1 - pow(-2 * f + 2, 2) / 2; var u := 1 - e; var m := Vector2((q[1].x + q[2].x) / 2, minf(q[1].y, q[2].y) - 90)
		q[0].scale = Vector2.ONE * (1 - 0.55 * e); q[0].position = u * u * q[1] + 2 * u * e * m + e * e * q[2] - Vector2(22, 22) * q[0].scale.x
		if f >= 1: q[0].queue_free(); flies.erase(q)
	pictures(dt)
	while slow.size():
		var k = slow.pop_front()
		if is_instance_valid(k): k.queue_redraw(); break
	if msg_t > 0: msg_t -= dt; if msg_t <= 0: toast.queue_redraw()
	if wait > 0: wait -= dt; if wait <= 0 and tk and not moved: tk.down = ti; tk.queue_redraw()
	for p in panes: p.step(dt)
	for p in spanes: p.step(dt)
	if beat():
		if GS.ver != ver: redraw()
		elif skey and find(skey).live(skey): redraw()
		elif key and page.live(key):
			var a: Array = page.parts()
			if a.is_empty(): redraw()
			else: for i in a: panes[i].k.queue_redraw()

func press(q: Vector2) -> bool:
	if not on(): return false
	tk = null; tp = null; ti = -1; moved = false; t0 = q; lp = q; lt = Time.get_ticks_msec(); drag = Callable()
	var P := spanes if skey else panes
	for i in range(P.size() - 1, -1, -1):
		var p := P[i]
		if Rect2(p.position, p.size).has_point(q):
			tp = p; var a := p.k.at(q - p.position - p.k.position)
			if a >= 0: tk = p.k; ti = a
			break
	if skey == "" and tk == null:
		var a := head.at(q); if a >= 0: tk = head; ti = a
	if tk and tk.hits[ti].size() > 1 and tk.hits[ti][1].is_valid() and tk.hits[ti][1].get_method() == "slide": drag = tk.hits[ti][1]; if skey == "" and page.has_method("grab"): page.grab()
	if drag.is_valid(): drag.call(q - tp.position - tp.k.position)
	if tk: wait = 0.05
	if tp: tp.held = true; tp.v = 0.0
	return true
func motion(q: Vector2) -> void:
	if drag.is_valid(): drag.call(q - tp.position - tp.k.position); return
	if not moved and (q - t0).length() > 7:
		moved = true; wait = 0.0; if tk and tk.down >= 0: tk.down = -1; tk.queue_redraw()
	if moved and tp and (tp.room() > 0):
		var d := (q.x - lp.x) if tp.side else (q.y - lp.y); tp.move(d); var t := Time.get_ticks_msec(); var dt := maxf(1, t - lt) / 1000.0; tp.v = lerpf(tp.v, d / dt, 0.5); lt = t
	lp = q
func release(q: Vector2) -> void:
	wait = 0.0
	if tp: tp.held = false; if Time.get_ticks_msec() - lt > 80: tp.v = 0.0
	if tk and not drag.is_valid():
		var cb: Callable = tk.hits[ti][1] if ti < tk.hits.size() else Callable(); var o := tk
		if o.down >= 0: o.down = -1; o.queue_redraw()
		if not moved and cb.is_valid(): tk = null; tp = null; cb.call(); return
	elif tk == null and skey and not moved and not sbox.has_point(q): unsheet()
	tk = null; tp = null; drag = Callable()
