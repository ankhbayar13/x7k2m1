extends SceneTree
# Godot --headless --path . -s test/bsim.gd -- cfg.json seed [prof] : a whole battle without a picture, attack at once; prints the result and what a tick costs
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	Assets._pak("res://war.pak")
	var c: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[0])); c.seed = int(a[1])
	var b = load("res://b_main.gd").new(); root.add_child(b); b.start(c)
	var t0 := Time.get_ticks_msec(); var i := 0; var ts := []
	while not b.build(i): i += 1; ts.append(Time.get_ticks_msec() - t0)
	b.charge_all()
	var P := []; var n := 0
	while not b.over and n < 60 * 700:
		var t := Time.get_ticks_usec(); b.frame(1.0 / 60); P.append(Time.get_ticks_usec() - t); n += 1
	var s := 0; for x in P: s += x
	P.sort(); var r: Dictionary = b.result()
	print("RES win=%s to=%s t=%.0f hq=%.2f my=%.2f en=%.2f %s | build %s | frame ms avg %.2f p95 %.2f p99 %.2f max %.2f" % [r.win, r.timeout, r.t, r.hq, b._hp_sum(0) / b.init_weight[0], b._hp_sum(1) / b.init_weight[1], b.why_end, ts, s / 1000.0 / P.size(), P[int(P.size() * 0.95)] / 1000.0, P[int(P.size() * 0.99)] / 1000.0, P[-1] / 1000.0])
	quit()
