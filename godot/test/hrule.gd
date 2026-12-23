extends SceneTree
# Checks hs.gd against numbers taken from the current game (hero.json T): godot --headless --path . -s test/hrule.gd
func _init() -> void:
	Assets.open(); GS.load_all(); HS.open(); var bad := 0
	for t in HS.D.T:
		var m := HS.mul(t[0]); var q := [HS.power0(t[0]), HS.power(t[0]), m[0], m[1], HS.hx(t[0], "a"), HS.hx(t[0], "h")]
		for i in 6: if absf(q[i] - t[i + 1]) > 1e-6: bad += 1; print("DIFF ", t[0], " ", i, " ", q[i], " ", t[i + 1])
	print("heroes ", HS.D.T.size(), " wrong ", bad); quit()
