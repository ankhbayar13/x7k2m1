extends RefCounted
# --ecsim : the village's numbers from the states in /tmp/cmp/states.json, for a comparison with the current game (tools/ec/cmp.py)
var m; var done := false
static func setup(s: Dictionary) -> void:
	GX.sites = {}; GS.upg = {}; for k in GS.bld: GS.bld[k] = int(s.bld.get(k, 0))
	for k in GS.an: GS.an[k] = int(s.an[k])
	for k in GS.tt: GS.tt[k] = s.tt[k].map(func(v): return int(v))
	for k in s.res: GS.res[k] = float(s.res[k])
	for k in GX.hurt: GX.hurt[k] = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	EC.pl = int(s.pl); EC.xp = 0.0; EC.pend = {meat = 0.0, milk = 0.0, wool = 0.0, gold = 0.0}; EC.jn = 0; HU.rk.p = 0; HU.ps.vip = false; GS.tal.l = {}; BN.law = {}; HC.my = -1; EC.hungry = false; EC.told = {}; GS.dead = 0; GX.otor = null; GX.orders = []; GX.trips = []; GS.ver += 1; GS.staff()
static func sea(q: int) -> void: GX.shift = ceilf(GS.now() / 7200) * 7200 + 600 + q * 1800 - GS.now()
func tick() -> void:
	if done or m.frames < 5: return
	done = true; HQ.open(); var out := []
	for s in JSON.parse_string(FileAccess.get_file_as_string("/tmp/cmp/states.json")):
		setup(s); var o := {n = s.n, mul = EC.mul(), rate = {}, wood = EC.wood(), stone = EC.stone(), farm = EC.fields(), cap = GS.cap(), food = EC.foodh(), wage = EC.payh(), acap = WG.acap(), pop = GS.people().m, work = GS.people().w, sm = GS.sell_mult(), need = EC.need(), cost = {}}
		for q in 4: sea(q); o.rate[["spring", "summer", "autumn", "winter"][q]] = EC.rate()
		sea(0); o.quota = EC.quota(); o.trc = ["yard", "stable", "range"].map(func(k): return EC.ycap(k))
		for k in GS.bld: if GS.bld[k] > 0 and GS.bld[k] < 25 and k in GS.D.bld: o.cost[k] = GS.costs(k).get("gold", 0.0)
		o.beast = ["honi", "yamaa", "uher", "aduu", "temee"].map(func(k): return EC.herd_cost(k, GS.an[k])); o.feast = GX.fcost().gold; o.wk = GS.wk.duplicate(); o.post = GS.posts(); o.inc = EC.income()
		o.off = {}
		for h in [0.5, 2, 8, 24]:
			setup(s); sea(0); var b: Dictionary = GS.res.duplicate(); EC.work(h * 3600.0); var d := {}
			for k in GS.res: if absf(GS.res[k] - b[k]) > 0.01: d[k] = GS.res[k] - b[k]
			for k in EC.pend: d["p_" + k] = EC.pend[k]
			for k in GS.tt: d["n_" + k] = EC.men(k) - GX.su(s.tt[k])
			o.off[str(h)] = d
		setup(s); o.xp = []
		for i in 40: EC.gain(100); o.xp.append([EC.pl, EC.xp])
		out.append(o)
	var f := FileAccess.open("/tmp/cmp/app1.json", FileAccess.WRITE); f.store_string(JSON.stringify(out)); f.close()
	GS.load_all(); GS.last = GS.now(); for q in [["GS.step", func(): GS.warp += 1; GS.step()], ["EC.step", func(): EC.step(1.0)], ["staff", GS.staff], ["signs", m.world.signs_now], ["count", m.hud.count]]:
		var u := Time.get_ticks_usec(); for i in 300: q[1].call()
		print("ECSIM %s %d us" % [q[0], (Time.get_ticks_usec() - u) / 300])
	print("ECSIM done"); m.get_tree().quit()
