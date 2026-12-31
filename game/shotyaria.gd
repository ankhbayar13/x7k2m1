# Дүрүүдийн яриа: godot --headless --fixed-fps 60 -s shotyaria.gd -- /tmp none [duu_web/yaria хавтас]. bad 0 бол зөв
# LINE-ийн бичвэр бүр кодод байгаа эсэх, үзэгдэл бүрд зөв дуу зөв дарааллаар эхэлж, алгасахад зогсохыг шалгана
extends "res://shotsave.gd"
const Y := preload("res://yaria.gd")
func said() -> Array: return D.duu.log.filter(func(l): return String(l[1]).begins_with("@")).map(func(l): return String(l[1]).substr(1))
func want(n: String, a: int, b: int, end := true) -> void:
	var W := []; for i in range(a, b + 1): W.append("b1_%02d" % i)
	if end: W.append("")
	var got := said().filter(func(q): return q != ""); var need := W.filter(func(q): return q != ""); ok(got == need and (not end or said()[-1] == ""), "%s: %s" % [n, said()]); D.duu.log.clear()
func run(s: Node, n: String, L: Array) -> void:   # тоглогч шиг дарж дуустал
	s.begin(n, L); var c := 0
	while s.on and s.scene == n and s.talking() and c < 3000: await wait(1); c += 1; if s.talking() and s.L_()[0] != "hush" and s.t > .4: s.tap(D.size / 2); s.t = .3 if s.full and s.t > .4 else s.t
	await wait(3)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); o = a[0]; pic = false; root.size = Vector2i(1688, 780); OS.set_environment("JANGAR_SAVE", FILE)
	var src := ""; for f in ["munkh", "signs", "mur", "garalt", "bag"]: src += FileAccess.get_file_as_string("res://%s.gd" % f)
	var names := {}; for k in Y.LINE: ok(src.contains('"' + k + '"'), "in the game: " + k); names[Y.LINE[k][0]] = 1; if a.size() > 2: ok(FileAccess.file_exists("%s/%s.mp3" % [a[2], Y.LINE[k][0]]), "file " + Y.LINE[k][0])
	ok(names.size() == Y.LINE.size(), "%d different sounds" % names.size())
	await fresh(); D.duu.log.clear(); var N: Node3D = D.munkh; N.begin(); var c := 0
	while N.talking() and c < 6000: await wait(1); c += 1; if N.talking() and N.t > .5: N.tap(D.size / 2)
	await wait(3); want("Munkh", 1, 13)
	N.begin(); await wait(30); while N.line < 1: N.tap(D.size / 2); await wait(15)
	await wait(5); N.finish(); await wait(3); ok(said() == ["b1_01", ""], "skip stops the voice %s" % [said()]); D.duu.log.clear()
	N.bark("Энэ манай нутгийнхны юм! Дээрэмдсэн байна."); await wait(400); want("bark", 14, 14, false)
	D.set_process(false); D.garalt.say(D.garalt.SAY); D.garalt.on = true; await wait(3); want("stone", 15, 15, false); D.garalt.on = false; D.garalt.doc = ""; await wait(3); ok(said() == [], "stone word plays to its end"); D.duu.log.clear(); D.set_process(true)
	var S: Dictionary = D.signs.PLAY; await run(D.signs, "mark", S.mark); want("mark", 16, 17); await run(D.signs, "seat", S.seat); want("seat", 18, 21); await run(D.signs, "seal", S.seal); want("seal", 22, 22)
	var M: Node3D = D.mur; M.solved = 0; await run(M, "talk", M.TALK); want("tracks", 23, 24); M.solved = 2; await run(M, "false", M.FALSE_); want("false", 31, 32); await run(M, "utas", M.THREAD); want("thread", 42, 43)
	var LOOK := [[25, 26, 27], [28, 29, 30], [33, 34, 35]]
	for g in 3: for q in 3: M.solved = g; M.look_ = [g, q]; await run(M, "look", [["m", M.SIGN[g][q][2], {"m": "calm", "j": "calm"}, "point"]]); want("look", LOOK[g][q], LOOK[g][q])
	var again: Array = M.LOOP + M.LAST + ["Тэр гялалзсан мөрийг дагаад үзье."]; var W := [36, 37, 38, 36, 39, 40, 41]
	for q in 7: M.solved = 1 if q < 3 else 2; await run(M, "again", [["m", again[q], {"m": "calm", "j": "calm"}, ""]]); want("again", W[q], W[q])
	print("bad ", bad); quit()
