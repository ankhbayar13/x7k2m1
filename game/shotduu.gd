# Газрын хөгжим, ус, ойн чимээ, зүрхний цохилт: godot --headless --fixed-fps 60 -s shotduu.gd -- /tmp none. bad 0 бол зөв
# Ойг эхнээс дуустал алхуулж ямар хөгжим, ямар чимээ гарахыг хэвлэнэ; нэг дор хоёр хөгжим, 4-өөс олон чимээ байх ёсгүй
extends "res://shotsave.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = false; root.size = Vector2i(1688, 780); OS.set_environment("JANGAR_SAVE", FILE)
	await fresh(); await go(); await fights(); await ending(); print("bad ", bad); quit()
func amb() -> Dictionary:
	var r := {}
	for n in D.duu.MAP.LOOPS: if D.duu.amb.get(n, 0.0) > .05: r[n] = D.duu.amb[n]
	return r
func at(q: Vector2, want: String, must: Array = [], no: Array = [], dy := 0) -> void:
	put(q.x, q.y, dy); D.peace = 1e9; await wait(30); var A := amb(); print("  z %6.1f  %-7s %s" % [q.y, songs(), A])
	ok(songs() == ([want] if want != "none" else []), "%s at %s, got %s" % [want, q, songs()]); for a in must: ok(A.has(a), "%s heard at %s" % [a, q])
	for b in no: ok(not A.has(b), "no %s at %s" % [b, q])
	ok(A.values().filter(func(v): return v > .3).size() <= 3, "calm at %s" % q)
func go() -> void:
	var F: Script = D.Field; await at(Vector2(0, 0), "calm", ["shuvuu"], ["har", "gol", "zurh", "sal"]); await at(F.BRIDGE, "calm", ["gorhi"]); await at(Vector2(0, -60), "calm", ["shuvuu"]); await at(Vector2(2, -84), "manan", ["salhi"], ["gol"])
	await at(F.VISTA, "manan", ["salhi"]); await at(F.DETOUR[3], "manan", ["gol"]); var near_: float = D.duu.amb.gol; await at(F.SHOP, "manan", ["gol"]); await at(F.DOCK[0] + Vector2(0, 1.6), "manan", ["gol"]); ok(D.duu.amb.gol >= .5, "loud at the bank %.2f" % D.duu.amb.gol); print("  detour ", near_)
	await at(Vector2(-1.4, -145.0), "manan", ["har"], ["gol", "shuvuu"]); await at(Vector2(0.0, -164.0), "none", [], ["shuvuu"]); D.foes.all[-2].on = false; D.foes.all[-2].wait = 1e9; await at(Vector2(0.0, -164.0), "manan", ["har"])
	await at(F.SEER + Vector2(1.2, 1.0), "calm", ["gal"]); await at(F.OVOO5, "sahiul", [], ["har"]); await at(F.SWAMP + Vector2(-1, 0), "sahiul", ["namag"]); await at(Vector2(1.2, -260.0), "none")
	D.duu.log.clear(); put(-1.4, -145.0, 0); D.duu.wild = .1; await wait(30); ok(count("owl") + count("howl") == 1, "one owl or wolf")
func fights() -> void:
	var f: Node3D = D.foes.all.filter(func(q): return q.kind == "navch")[0]; D.foes.all[-2].on = true; D.munkh.state = "follow"; put(f.home.x, f.home.z + 1.6, 0); await wait(6); D.saga.greeted = true; f.visible = true; D.duu.log.clear(); D.f3.touch(f, false); await wait(90); print("  fight ", songs(), " ", amb(), " ", tally()); ok(songs() == ["fight"], "small fight music"); ok(count("navch") == 1, "own voice"); ok(not amb().has("zurh"), "no heartbeat with full life")
	D.hp = D.bag.stat("hp") * .2; await wait(30); ok(D.duu.amb.get("zurh", 0.0) > .9, "heartbeat when life is low"); D.hp = D.bag.stat("hp"); await wait(30); ok(D.duu.amb.get("zurh", 0.0) == 0.0, "heartbeat stops"); D.mhp = 0.0; D.over = .01; await wait(60); ok(songs().is_empty() and count("win") == 1 and count("last") == 0, "silence and fanfare"); var n := 0; while D.f3.on and n < 900: await wait(1); n += 1
	for k in [-2, -1]:
		var b: Node3D = D.foes.all[k]; b.on = true; D.mob = b; D.duu.log.clear(); D.saga.met = true; put(b.home.x, b.home.z + 2.2, 180); D.f3.touch(b, false); await wait(160); ok(songs() == ["boss"], "boss music %s" % [songs()]); ok(count("roar" if k == -2 else "avarga") >= 1, "own roar %s" % tally())
		D.hp = 1e4; D.mhp = D.f3.full * .5; await wait(200); D.hp = 1e4; ok(b.stage >= 1 and count("rage" if k == -2 else "avarga") >= 1, "rage %s" % tally()); D.over = 0.0; D.f3._end(); await wait(60)
func ending() -> void:
	D.road.awake = true; await at(D.Field.ROAD[2], "end", ["shuvuu"], ["har"]); D.duu.log.clear(); D.coda.start(); var got := []; var n := 0
	while D.coda.L()[2] != "card" and n < 6000: await wait(1); n += 1; if n % 12 == 0: D.coda.tap(D.coda.button().get_center()); for s in songs(): if not s in got: got.append(s)
	await wait(30); for s in songs(): if not s in got: got.append(s)
	print("  coda ", got, " ", tally()); ok(got == ["tuulch", "end"], "storyteller, then the ending"); D.coda.finish(); D.road.ended = true; await at(D.Field.RIM, "calm")
