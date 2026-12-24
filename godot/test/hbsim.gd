extends SceneTree
func _init() -> void:
	Assets.open(); GS.load_all(); CP.here(); print("ok ", CP.D.size())
	var A := OS.get_cmdline_user_args(); var N := int(A[1]) if A.size() > 1 else 6; var T := CP.best(); print(T, " power ", CP.pow_(T))
	if A[0] == "ar": quit(); return
	for c in range(int(A[0].get_slice("-", 0)), int(A[0].get_slice("-", 1)) + 1):
		for s in [0, CP.ns(c) - 1]:
			var w := 0; var tt := 0.0; var st := 0; var k := CP.need(c, s) / CP.pow_(T); var lv := mini(30, c + 1)
			for n in N:
				var F := CP.fight(c, s, false, T)
				for u in F.U: if u.side == 0: u.mx *= k; u.hp = u.mx; u.atk *= k; u.lv = lv; u.b.sl = [1, 1, 1, 1] if c < 4 else [2, 2, 2, 2] if c < 9 else [3, 3, 3, 3] if c < 19 else [4, 4, 4, 4]; u.star = mini(6, c / 5)
				F.pw = (0.12 if c < 3 else 0.18 if c < 10 else 0.25 if c < 20 else 0.3); F.start(); F.wait = false
				for u in F.U: var i := F.U.find(u) % 5; u.hx = [333, 215, 249, 97, 130][i]; u.hy = [238, 203, 275, 203, 275][i]; if u.side: u.hx = 844 - u.hx
				for u in F.U: u.x = u.hx; u.y = u.hy
				while not F.over: F.step(0.05); F.dm.clear(); F.fx.clear(); F.feed.clear()
				w += int(F.won); tt += F.t; if F.won: st += F.live(0).size()
			print("ch %d %s win %d/%d alive %.1f time %.0f" % [c + 1, "boss" if s else "1", w, N, st / maxf(1, w), tt / N])
	quit()
