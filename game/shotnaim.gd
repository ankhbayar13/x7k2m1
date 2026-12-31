# Наймаачин зоосыг анзаарах: godot --headless --fixed-fps 60 -s shotnaim.gd -- . 1688 780 [keys]
extends "res://shotonis.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var P: Node3D; var F: Script
	D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); P = D.naimaa; F = D.Field; D.ger.restore({"done": true}); D.peace = 9999.0; D.hongor.state = "off"; D.tseej.state = "off"; D.solve_puzzles(false); D.ger.restore({"done": true}); await start(4.6, -112.2); await wait(20); D.munkh.state = "follow"; var far := func() -> void: D.hero.position = at_(Vector2(1.9, -118.6)); D.munkh.body.position = at_(Vector2(2.5, -118.2)); D.peace = 99.0
	var run := func(s: String) -> Array:   # үзэгдлийг дуустал өнгөрүүлж, хэлсэн үгсийг буцаана
		var W := []; ok(P.on and P.scene == s, s + " starts"); var n := 0
		while P.on and P.scene == s and n < 9000:
			if P.talking() and P.L_()[1] != "" and (W.is_empty() or W[-1] != P.L_()[1]): W.append(P.L_()[1]); ok(D.uge.script_(P.L_()[1]) != "" and preload("res://yaria.gd").clip(P.L_()[1]) != "", "voice and script: " + P.L_()[1].left(24))
			D.gap = 9.0; P.tap(Vector2(400, 200)); await wait(3); n += 3
		return W
	var near := func() -> void: mates(F.SHOP.x - .75, F.SHOP.y + .9, 180); D.peace = 99.0; await until(func(): return P.on, 60)
	# 1. зоосгүй
	await near.call(); var W: Array = await run.call("meet"); ok(P.met and not P.dealt and not P.on, "met without a coin, no shop"); ok(W.size() == 16 and "Зоосгүй" in W[-2] and "гялалзаад" in W[-1], "last words %s" % [W.slice(-2)]); ok(not W.any(func(w): return "дээл" in w.to_lower() or "зоос." in w), "no deel, no price"); ok(D.quest.goal().get("id", "") != "naim", "quest goes on")
	ok(P.use() == "Наймаа", "trade button"); P.pressed(); W = await run.call("none"); ok(W.size() == 2 and not P.on and not P.dealt, "asks for a coin only"); await reload(); ok(P.met and not P.dealt and P.opened == 0.0, "kept")
	D.bag._give("borts", -D.bag.have.get("borts", 0)); far.call(); await until(func(): return P.on, 60); W = await run.call("bye"); ok(W.is_empty() and P.gone and D.bag.have.get("borts", 0) == 1, "dried meat, no deel line"); await wait(30); ok(not P.on, "once")
	# 2. зоостой эргэж ирэв, авалгүй явав
	D.bag._give("zoos", 1); await near.call(); W = await run.call("deal"); ok(W.size() == 9 and "дээл" in " ".join(W).to_lower() and P.scene == "shop" and P.dealt, "deel now, shop opens"); P.finish(); await wait(5); far.call(); await wait(30); ok(not P.on, "bought nothing: no deel line")
	# 3. дээл авав
	await near.call(); ok(not P.on, "no second talk"); P.pressed(); ok(P.scene == "shop", "shop"); P.buy(0); ok(P.paid.has("baatar") and P.coins() == 0, "deel bought"); P.finish(); await wait(5); far.call(); await until(func(): return P.on, 60); W = await run.call("bye"); ok(W.size() == 1 and "дээлээ" in W[0] and D.bag.have.get("borts", 0) == 1, "deel line, no second meat"); await wait(30); ok(not P.on, "once"); await reload(); far.call(); await wait(20); ok(P.told and not P.on, "kept")
	# 4. анхнаасаа зоостой
	P.restore({}); D.bag._give("zoos", 1); D.bag._give("borts", -1); await near.call(); W = await run.call("meet"); ok(W.size() == 23 and P.scene == "shop" and P.dealt, "with a coin as before %d" % W.size()); P.buy(0); P.finish(); await wait(5); far.call(); await until(func(): return P.on, 60); W = await run.call("bye"); ok(W.size() == 1 and P.gone and P.told and D.bag.have.get("borts", 0) == 1, "deel line and meat")
	# 5. хуучин хадгалалт
	P.restore({"met": true, "paid": {"baatar": 1}, "gone": true}); far.call(); await wait(30); ok(P.dealt and P.told and not P.on, "old save quiet"); D.bag._give("zoos", 1); await near.call(); ok(not P.on, "old save: no talk again"); P.pressed(); ok(P.scene == "shop", "old save shops"); P.finish()
	print("bad ", bad); quit()
