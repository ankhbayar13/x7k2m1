extends RefCounted
# --ecnew : a new player's village played by a simple bot on a fast clock, no gifts of materials: does it ever get stuck?
var m; var t := 0.0; var best := 0; var last := 0.0; var log := []; var upn := 0; var lim := 20.0 * 86400; var act := {}
func start(main) -> void: m = main
func setup() -> void:
	GX.shift = 0; EC.fresh(); EC.jn = 0; HQ.open(); GX.placed = {ger = 1}; CP.done = [{}, {}] if CP.D.size() else CP.done; HQ.mc = {}; HQ.sc = {}; for s in HQ.D.S: HQ.sc[s.id] = 0
	HQ.cc = {}; for k in HQ.c: HQ.c[k] = 0
	HS.own = {}; HS.lvl = {}; GX.orders = []; GX.trips = []; GX.hurt = {t_spr = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0], t_arc = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0], t_cav = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]}; HU.rk.p = 0; HC.my = -1; GS.guards = 99; GX.sites = {}; GS.upg = {}; GX.world = null
	for k in GS.WS: GS.ws[k] = {m = 0, ready = 0.0, t = 0.0, n = 0, d = 0, b = 0.0}
func hop(s: float) -> void: GS.warp += s; t += s; GS.step()
func did(k: String) -> void: act[k] = act.get(k, 0) + 1
func play() -> void:
	EC.touch = GS.now(); EC.take_all(); HU.hold = []; for p in 3: HQ.all(p)
	HU.hold = null; EC.q = []; EC.up = {}; if EC.off: EC.off_take()
	for k in GS.D.bld:
		if GX.placed.has(k) or GX.bwhy(k) != "" or k in ["khk", "lsm", "hsm", "quarry"] or GX.black(k) != "" or GX.sites.size() > 1: continue
		GX.put(k); GX.placed[k] = 1; did("put")
	var L: Array = GS.D.bld.keys().filter(func(k): return GS.lv(k) > 0 and GS.lack(k) == "" and not GS.upg.has(k)); L.sort_custom(func(a, b): return GS.lv(a) < GS.lv(b))
	if GS.lack("ger") == "": L.push_front("ger")
	for k in L: if GS.lack(k) == "" and not GS.upg.has(k): if GS.upgrade(k): upn += 1
	for k in GS.WS: if GS.lv(k) > 0 and GS.ws[k].n == 0 and (k == "esgii" or GS.res.milk > GS.cap() * 0.5): GS.worder(k)
	var a: Array = GS.D.an.keys(); for i in 6:  # animals while a building does not need the money
		var k: String = a[randi() % a.size()]; var c := EC.herd_cost(k, GS.an[k]); if GS.lv("hashaa") > 0 and GS.an[k] < int(GS.D.pencap[GS.lv("hashaa")]) and GS.res.gold > c * 3: GS.res.gold -= c; GS.an[k] += 1; did("herd")
	for o in GX.orders.duplicate(): if GX.trips.size() < GX.carts() and GS.has(o.need) and GS.lv("orders") > 0: GX.send(o); did("ord")
	var W = m.win.find("agh"); for k in ["milk", "wool", "meat"]:  # what is over goes to the market
		if GS.res[k] > maxf(W.keep(k), GS.cap() * 0.3): GS.sell(k, GS.res[k] - maxf(W.keep(k), GS.cap() * 0.2))
func tick() -> void:
	if m.frames < 5: return
	if log.is_empty(): setup(); log.append("start")
	var u := Time.get_ticks_msec()
	while Time.get_ticks_msec() - u < 400:
		for i in 10: hop(10.0)  # with the player: a look every 100 seconds for two hours, then ten hours away
		play(); if fmod(t, 43200) > 7200: hop(36000.0 - 200)
		if GS.lv("ger") > best: best = GS.lv("ger"); log.append("ger %d on day %.2f, level %d, gold %s, herd %d, army %d" % [best, t / 86400, EC.pl, GS.cn(GS.res.gold), GX.herd(), WG.army()]); last = t
		if t > lim or best >= 14: break
	if t > lim or best >= 14:
		for x in log: print("ECNEW ", x)
		print("ECNEW end day %.1f level %d ups %d %s lack ger: %s, low %s, res %s" % [t / 86400, EC.pl, upn, act, GS.lack("ger"), GS.low().slice(0, 4).map(func(k): return "%s %d %s" % [k, GS.lv(k), GS.lack(k)]), GS.res]); m.get_tree().quit()
