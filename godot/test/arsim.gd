extends SceneTree
func _init() -> void:
	Assets.open(); GS.load_all(); CP.here(); var w := [0, 0, 0]; var tt := 0.0; var rd := 0; var N := 60
	for n in N:
		CP.opp = []; var L := CP.rivals(); for j in 3:
			var F := CP.afight(L[j], CP.tri()); F.manual = false; F.wait = false
			for i in F.U.size(): var u: HB.Un = F.U[i]; u.hx = 250.0 - 30 * (i % 3) if u.side == 0 else 594.0 + 30 * (i % 3); u.hy = 190.0 + 50 * (i % 3); u.x = u.hx; u.y = u.hy
			while not F.over: F.step(0.05); F.dm.clear(); F.fx.clear(); F.feed.clear()
			w[j] += int(F.won); tt += F.t; rd += F.round_
	print("arena wins weak/even/strong %s of %d, time %.0f s, rounds %.1f" % [w, N, tt / N / 3, rd / float(N * 3)]); quit()
