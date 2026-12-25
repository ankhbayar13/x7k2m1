extends RefCounted
# --ndloop=bu,su,mr,bu : opens each game from the Naadam window with its button, plays a little, leaves, and prints times, memory and what is left behind
var m; var L: PackedStringArray; var i := 0; var w := 0; var ph := 0; var base := []; var ft := []; var last := 0; var stay := 40
func mem() -> Array: return [Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, int(Performance.get_monitor(Performance.OBJECT_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))]
func s(a: Array) -> String: return "video %.0f MB, memory %.0f MB, objects %d, nodes %d, resources %d, orphans %d" % a
func tick() -> void:
	w += 1
	if ph == 0:
		if w == 5: m.win.open("naadam")
		if w > 60: ph = 1; w = 0; print("ND before: ", s(mem()))
	elif ph == 1:
		if w == 2: var k: String = {bu = "w", su = "a", mr = "r"}[L[i]]; m.win.pages.w_naad.start(k)
		if w > 2 and m.war and m.war.ready_: ph = 2; w = 0; ft = []
	elif ph == 2:
		var u := Time.get_ticks_usec(); if w > 3: ft.append((u - last) / 1000.0)
		last = u
		if w == 6 and L[i] == "mr": m.war.G._act("race:0")
		if w == 6 and L[i] == "bu": m.war.G.act("find")
		if w == 6 and L[i] == "su": m.war.G.start("nad")
		if w == stay: ft.sort(); print("ND %s in play: %s, frame %.0f ms, draws %d, tris %dK, script %.1f ms" % [L[i], s(mem()), ft[ft.size() / 2], Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1000, Performance.get_monitor(Performance.TIME_PROCESS) * 1000]); NDG.out()
		if m.war == null: ph = 3; w = 0
	elif ph == 3 and w > 20:
		print("ND after %s: %s, window %s" % [L[i], s(mem()), m.win.key]); i += 1; ph = 1; w = 0
		if i >= L.size(): m.get_tree().quit()
