extends SceneTree
# nvsim.gd: sea battles played by the computer on both sides; args: power ratio list
func _init() -> void:
	Assets.open(); GS.load_all(); WG.open(); NV.here(); var P := WG.power()
	for r in [0.6, 0.8, 1.0, 1.25]:
		for bs in [false, true]:
			var w := 0; var tr := 0; var al := 0; var N := 60
			for n in N:
				var B := NV.make(22, CP.ns(22) - 1 if bs else 6, P / r, bs)
				while true:
					var u := B.next_()
					while u and not B.ended(): var q := B.ai(u); B.act(u, q[0], q[1]); u = B.next_()
					if B.ended(): break
					B.theirs()
					for e in B.es: 
						if e.hp <= 0 or B.over: continue
						if e.stun: e.stun = false
						else: var q := B.ai(e); B.act(e, q[0], q[1]); B.ended()
					if B.over: break
					B.close_round(); if B.ended(): break
					B.begin(); B.out.clear()
				w += int(B.won); tr += B.round_; al += B.live(0).size() if B.won else 0
			print("power x%.2f boss %s: win %d/%d, rounds %.1f, ships left %.1f" % [r, bs, w, N, float(tr) / N, float(al) / maxf(1, w)])
	quit()
