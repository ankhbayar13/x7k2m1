# Цүнхний цонх: хоёр хуудас утасны хэмжээгээр: -- хавтас [өргөн өндөр] [хуудас]
extends "res://shotfield.gd"
func touch(p: Vector2) -> void: tap(3, p, true); await wait(2); tap(3, p, false); await wait(3)
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); var o: String = A[0]; quick = true; root.size = Vector2i(int(A[1]), int(A[2])) if A.size() > 2 else Vector2i(1688, 780); var tail := "_%dx%d" % [root.size.x, root.size.y]
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); D.peace = 999.0; D.munkh.restore({"met": true}); var B: Node = D.bag; var C: Node = D.chad
	D.hongor.state = "saved"; D.tseej.done = not "early" in A; C.known = C.strikes(); C.picks = {"hp": 1, "atk": 2, "def": 0}
	B.restore({"worn": {"head": "malgai", "chest": "huyag", "body": "deel", "arm": "bugui", "belt": "bus", "foot": "gutal"}, "have": {"bugui2": 1, "tulhuur": 1, "zoos": 2, "borts": 1}, "lvl": {"malgai": 1, "huyag": 2, "bugui": 2, "bus": 2, "gutal": 2}, "ground": 3, "neu": ["bugui2", "borts", "gutal"]})
	if "full" in A: B.have = {"baatar": 1, "bugui2": 1, "har": 1, "tulhuur": 1, "zoos": 2, "chuluu": 1, "borts": 1}; for s in ["head", "belt", "chest", "foot"]: B._give(B.worn[s], 1); B.worn.erase(s)
	await touch(D.buttons().bag[0]); await wait(4); if "full" in A: await snap(o + "/full" + tail + ".png"); quit(); return
	await snap(o + "/huv0" + tail + ".png"); await touch(B.area(B.cell_at(B.list().find("bugui2"))).get_center()); await wait(6); await snap(o + "/huv1" + tail + ".png")
	await touch(B.area(B.TABS[1]).get_center()); await wait(6); await snap(o + "/chad0" + tail + ".png"); await touch(B.area(C.cell(4)).get_center()); await wait(6)
	for j in 6: await wait(6); await snap(o + "/chad1%s%s.png" % ["abcdef"[j], tail])
	if "jump" in A:
		for s in [1, 2, 3]: await touch(B.area(C.cell(s)).get_center()); await wait(6); for j in 3: await wait(5); await snap(o + "/st%d%s.png" % [s, "abc"[j]])
	quit()
