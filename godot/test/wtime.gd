extends RefCounted
# --wtime : opens every window, scrolls it, and prints what it costs the processor (ms). Needs a real renderer (xvfb), not --headless.
const K := ["prof", "deco", "vip", "gift", "buy", "soc", "guild", "g:tech", "g:list", "chat", "quests", "patrol", "vic", "pwr", "menu", "season", "zasag", "hural", "sup", "mail", "tour", "arena", "naadam", "nd:a", "nd:w", "nd:ti", "guide", "help", "ntb", "barilga", "bld:ger", "bld:modcex", "trn:yard", "gear", "cehuud", "cex:airag", "agh", "market", "mal", "wk", "fam", "res", "hero", "arm:chinggis:sword", "forge", "summon", "rbox"]
var m; var i := -1; var n := 0; var t0 := 0; var op := 0.0; var o := []; var dr := 0; var rc := 0.0; var worst := 0.0; var end := false
func tick() -> void:
	if m.frames < 30 or end: return
	if i < 0: RenderingServer.viewport_set_measure_render_time(m.get_viewport().get_viewport_rid(), true); Engine.max_fps = 0; DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var c := RenderingServer.viewport_get_measured_render_time_cpu(m.get_viewport().get_viewport_rid())
	if n > 0:
		if n == 2: op += c + Kit.spent / 1000.0
		if n > 4: rc += c; worst = maxf(worst, c); dr = maxi(dr, int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
	if n == 0 or n > 34:
		if i >= 0: print("%-12s open %5.1f ms | scroll avg %.2f max %.2f ms | draw calls %d" % [K[i], op, rc / 30, worst, dr])
		i += 1; n = 0; rc = 0.0; worst = 0.0; dr = 0
		if i >= K.size():
			print("video MB, windows open %d" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576)); m.win.back.clear(); m.win.close(); end = true
			await m.get_tree().create_timer(9.0).timeout; print(Assets.pics.keys(), " idle ", m.win.idle, " want ", Assets.want, " kits ", m.get_tree().get_nodes_in_group("kits").map(func(k): return [k.uses.size(), k.miss.size()])); print("video MB, back in the village %d" % (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576)); m.get_tree().quit(); return
		t0 = Time.get_ticks_usec(); m.win.open(K[i])
		Kit.spent = 0
		op = (Time.get_ticks_usec() - t0) / 1000.0
	else:
		for p in m.win.panes: p.off = clampf(p.off + 9, 0, p.room()); p.place()
	n += 1
