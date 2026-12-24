extends RefCounted
# --deco : a sample square, fences, things, for pictures and speed (called from deco.gd trial)
static func fill(d) -> void:
	d.begin(); GS.res.gold = 9e7; var c := Vector2(300, 905); d.square(c, 0); d.square(c + Vector2(80, 0), 1)
	for i in 28: d.put("tile", i, Vector2(200 + (i % 14) * 16, 1000 + (i / 14) * 12), true)
	for i in 9: d.put("fence", i, Vector2(210 + i * 24, 1030), true); d.put("fence", i, Vector2(214 + i * 24, 1034), true)
	for i in 20: d.put("plant" if i in range(14, 20) else "prop", i, Vector2(196 + i * 14, 1052 + (i % 2) * 8), true)
	d.put("stupa", 0, Vector2(300, 985), true); d.put("tower", 0, Vector2(260, 985), true); d.undo.clear()
	if "--deco=big" in OS.get_cmdline_user_args(): for y in 60: for x in 40: d.put("tile", (x + y) % 28, Vector2(60 + x * 16, 300 + y * 4 + (x % 2) * 4), true)
