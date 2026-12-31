# Урт цагаан мангасын дараах хэсэг: тор, Хонгор, хүмүүсийг хүргэх, Сонголт 3, хамтдаа тулалдах: godot --headless --fixed-fps 60 -s shotard.gd -- хавтас rise|escort|all [hurry] [pic] [keys] [lose]
extends "res://shotonis.gd"
var hurry := false; var lose := false
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); o = A[0]; pic = "pic" in A; keys = "keys" in A; hurry = "hurry" in A; lose = "lose" in A; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 7); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.munkh.state = "follow"; D.munkh.body.duck = 0.0; D.tseej.state = "wait"
	await call(A[1]); print("bad ", bad + poor); quit()
func to(p: Vector2, near := 0.5, n := 1500, stop := Callable()) -> bool:   # жимээр явна
	var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var path: PackedVector2Array = D.quest.route(D.hero.position, at_(p)); var i := 0
	while n > 0:
		if stop.is_valid() and stop.call(): break
		var h := Vector2(D.hero.position.x, D.hero.position.z); while i < path.size() - 1 and h.distance_to(path[i]) < .7: i += 1
		if h.distance_to(p) < near: break
		var w: Vector2 = path[i] - h; tap(0, j, true); drag(0, j + w.normalized() * 58 * k); await wait(5); n -= 5
	tap(0, j, false); await wait(3); return n > 0
func says(P: Node, name: String, shots := {}, pick := -1) -> void:   # shots: мөр -> [хугацаа,...]
	var got := {}; var n := 0; if quick_: await rush_to(P, func(): return P.scene != name)
	while P.on and P.scene == name and n < 4000:
		var l: int = P.line; if pic and shots.has(l): for q in shots[l]: if P.t >= q and not got.has([l, q]): got[[l, q]] = 1; await shoot("%s_%d_%d" % [name, l, int(q * 10)])
		if P.talking() and P.L_()[0] != "hush" and P.t > (1.2 if pic else .3):
			if P.L_().size() > 4 and P.full:
				await shoot(name + "_ask"); await wait(50)
				if not keys: await tch(P.choice_box(pick).get_center())
				elif pick == 1: await key(KEY_RIGHT); await wait(30); await key(KEY_ENTER)
				else: await key(KEY_1)
			else: P.tap(Vector2(400, 200))
		await wait(3); n += 3
	ok(n < 4000, name + " ends")
var hits := 0; var saves := 0
func battle(name: String, shots := []) -> void:   # тулааныг бодитоор тоглоно: сануулгыг дагана
	var f: Node3D = D.f3; var n := 0; var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var got := {}; var kinds := []; var preys := 0; var was: Node3D = null; var h0 := 0
	while f.on and n < 60 * 120:
		n += 1; await wait(1); if not f.m: continue
		if not f.m.kind in kinds: kinds.append(f.m.kind)
		if f.prey_ and was == null: preys += 1
		was = f.prey_
		for s in shots: if not got.has(s[0]) and s[1].call(): got[s[0]] = 1; await shoot(name + "_" + s[0])
		if f.state != "fight" or D.over > 0.0 or n % 6: continue
		if lose: tap(0, j, false); continue
		var h: String = f.HINT.get(f.m.act, "") if not f.prey_ else "Түүнийг цохь!"; var go := Vector2.ZERO
		if h == "Бултах!" and f.m.t > .35: go = Vector2(1, 0); tap(0, j, true); drag(0, j + go * 58 * k); await wait(2); f.do("dodge"); await wait(20); tap(0, j, false)
		elif h == "Үсэр!": f.do("jump") if f.m.t > .4 else null
		elif D.can_eat(): f.do("borts")
		elif f.gap < 1.5: tap(0, j, false); f.do("hit")
		else: tap(0, j, true); drag(0, j + Vector2(0, -58 * k))
	tap(0, j, false); var P: Dictionary = {}; print("  %s: %.1f s, hp %.0f, hearts %d, preys %d, kinds %s" % [name, n / 60.0, D.hp, D.ard.hearts, preys, kinds]); await wait(3)
func rise() -> void:
	D.saga.greeted = false; await start(F_().BOSS_SPOT.x, F_().BOSS_SPOT.y + 6.0); D.peace = 0.0; await wait(10); await shoot("b_before"); ok(D.foes.all[-2].vanish > .9, "hidden in the fog"); await to(F_().BOSS_SPOT, .5, 400, func(): return D.saga.on); ok(D.saga.on, "scene starts")
	var got := {}
	while D.saga.on:
		var l: int = D.saga.line; for q in ([.5, 1.5] if l == 0 else [.5, 1.0, 1.5, 2.0] if l == 1 else [1.2]): if D.saga.t >= q and not got.has([l, q]): got[[l, q]] = 1; await shoot("b_%d_%d" % [l, int(q * 10)])
		if l > 1 and D.saga.t > 1.3: D.saga.tap(Vector2(400, 200))
		await wait(3)
	await until(func(): return D.f3.on and D.f3.state == "fight", 600); ok(D.f3.on and D.mob.kind == "boss" and D.mob.vanish == 0.0, "boss fight"); D.f3._hurt(9999, 0.0, "smash"); await until(func(): return D.flee.on, 400); ok(D.flee.on, "kneels")
	await rush(D.flee, func(): return D.flee.asks()); await rush(D.flee, Callable(), 160); ok(D.flee.asks() and D.flee.spared == -1, "quick taps stop at the choice, choose nothing"); await wait(50)
	if keys: await key(KEY_2)
	else: D.gap = 9.0; D.flee.tap(D.flee.choice_box(1 if hurry else 0).get_center())
	await wait(3); ok(D.flee.spared == (0 if hurry or keys else 1), "choice 2: %d" % D.flee.spared); await rush(D.flee); await until(func(): return not D.fight and D.trans < 0.0, 600); await wait(30); ok(D.quest.goal().id == "net", "then the net: " + D.quest.goal().id); D.peace = 0.0; await wait(60 * 45); ok(not D.foes.all[-2].on, "he does not come back")
func F_() -> Script: return D.Field
func after_boss() -> void: D.quest.won["boss"] = true; D.foes.all[-2].on = false; D.foes.all[-2].wait = 1e9; D.foes.all[-2].visible = false; D.saga.greeted = true; D.ehlel.won = D.ehlel.GUARDS.map(func(g): return g.id); D.ehlel._sync()
func all() -> void:
	var F := F_(); var P: Node3D = D.ard; var G: Node3D = D.hongor; after_boss(); D.bag.have["borts"] = 1; await start(F.NET.x + 1.7, F.NET.y + 1.4, 230.0); await wait(20); await shoot("t_net")
	for i in 4: if not G.freed: var w: Vector2 = F.NET - Vector2(D.hero.position.x, D.hero.position.z); D.yaw = rad_to_deg(atan2(w.x, w.y)); await wait(8); D.do("hit"); await wait(30)
	ok(G.freed and G.on, "net is cut"); while G.on: G.tap(Vector2(400, 200)); await wait(6)
	ok(P.on and P.scene == "rumble", "ground shakes"); await says(P, "rumble", {0: [.4, 1.2, 2.2, 2.8], 1: [1.0]}); ok(D.quest.goal().id == "hongor", "go to him: " + D.quest.goal().id); await wait(20); await shoot("t_after")
	ok(await to(F.HOLD, 2.6, 1500, func(): return P.on), "reached the mouth"); await says(P, "meet", {0: [.6, 1.4], 1: [1.0], 3: [1.0], 4: [1.0], 5: [1.0]}); ok(G.state == "escort", "asked"); await shoot("t_asked"); if not pic: await reload(); D.peace = 0.0; ok(G.state == "escort", "still after reload")
	ok(P.words() == "Гурван хүнийг дагуул" or P.near_, P.words()); D.zaa.skip_all() if D.zaa.has_method("skip_all") else null
	await to(Vector2(-.6, -176.8), .6); await wait(20); ok(P.near_, "they follow"); await to(Vector2(2.0, -172.0), .6); await shoot("t_walk"); await wait(2)
	ok(await to(P.WHERE.ard1, 1.0, 1500, func(): return D.f3.on), "way to the ambush"); ok(D.f3.on, "ambush 1")
	if lose:
		await battle("lost1"); ok(not D.ehlel.beaten("ard1") and G.state == "escort", "lost, still escorting"); lose = false; await wait(240); await to(P.WHERE.ard1, .8, 900, func(): return D.f3.on); ok(D.f3.on and P.hearts == 4, "again, with one more heart: %d" % P.hearts)
	await battle("ard1", [["start", func(): return D.f3.state == "fight"], ["prey", func(): return D.f3.prey_ != null and D.f3.m.t > .6], ["mid", func(): return D.f3.t > 9.0]]); ok(D.ehlel.beaten("ard1"), "won 1"); ok(G.folk.all(func(n): return n.visible), "people are there")
	await wait(30); D.peace = 0.0; await to(P.HALF, .8, 1500, func(): return P.on); ok(P.on and P.scene == "half", "his voice stops"); await says(P, "half", {0: [.6, 1.6, 2.4], 1: [1.0]}, 1 if hurry else 0); ok(P.brought == (0 if hurry else 1), "choice 3: %d" % P.brought)
	if hurry:
		await wait(60); await shoot("t_away"); ok(G.state == "back" and D.munkh.state == "away", "Munkh takes them"); if not pic: await reload(); D.peace = 0.0; ok(D.munkh.state == "away" and G.state == "back", "after reload too")
	else:
		await wait(20); D.peace = 0.0; await to(P.WHERE.ard2, .8, 1500, func(): return D.f3.on); ok(D.f3.on, "ambush 2"); await battle("ard2", [["prey", func(): return D.f3.prey_ != null and D.f3.m.t > .8]]); ok(D.ehlel.beaten("ard2"), "won 2"); await wait(40); await to(F.HORSE + Vector2(-1.2, .8), .6, 1800, func(): return P.on); ok(P.on and P.scene == "home", "at the horse %s near %s trail %d folk %s idle %s act %s" % [D.hero.position, P.near_, P.trail.size(), G.folk.map(func(n): return n.position.snapped(Vector3.ONE * .1)), P.idle_(), D.hero.act_name]); await says(P, "home", {0: [.5, 1.2, 2.0]}); await wait(30); await shoot("t_home")
	ok(D.quest.goal().id == "am", "back to him: " + D.quest.goal().id); ok(await to(F.HOLD, 2.6, 4000, func(): return P.on), "ran back"); await says(P, "join", {0: [.6, 1.5], 1: [.3, .6, .9, 1.3], 2: [.3, .8]}); await wait(3); ok(D.f3.on, "fight together")
	await battle("am", [["in", func(): return D.f3.state == "in" and D.f3.t > .5], ["start", func(): return D.f3.state == "fight" and D.f3.t > 2.0], ["pack", func(): return D.f3.t > 5.0], ["dash", func(): return P.dash_ > 0.0 and P.dash_ < .8], ["mid", func(): return D.f3.t > 14.0]]); ok(D.ehlel.beaten("am"), "won together"); await wait(10)
	ok(P.on and P.scene == "after", "they talk"); var L := {}; for i in P.play.size(): L[i] = [1.0] if i else [.4, 1.4]
	await says(P, "after", L); await wait(80); await shoot("t_page"); ok(P.scene == "page", "page"); P.tap(Vector2(400, 200)); await wait(20); ok(G.saved() and D.munkh.state == "follow", "all done"); await shoot("t_goes"); await wait(400); ok(G.gone, "he left"); ok(D.quest.goal().id == "tseej", D.quest.goal().id); if not pic: await reload(); ok(G.saved() and G.gone, "saved")
	D.peace = 9.0; ok(await to(F.SEER_J + Vector2(0, 2.4), .6, 1500, func(): return D.tseej.on), "the way north is open"); await wait(40); ok(D.hero.position.z < -187.0, "past the mouth %s" % D.hero.position)
