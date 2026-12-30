# Ярианы цонх (uge.gd): godot --headless --fixed-fps 60 -s shotuge.gd -- wrap ; зураг: godot --fixed-fps 60 --resolution 844x390 -s shotuge.gd -- pic хавтас [ts] ("bad 0" бол зөв)
# wrap: эх кодын бүх ярианы мөрийг дэлгэцийн 4 хэлбэр, үсгийн 3 хэмжээнд таслаж, үг алдагдаагүй, цонхонд багтсан, уншигдах хэмжээтэй эсэхийг шалгана; pic: богино, хамгийн урт мөр, урт нэр, сонголт, зурвас
extends "res://shotfield.gd"
var bad := 0
func ok(c: bool, s: String) -> void: print("ok   " if c else "FAIL ", s); if not c: bad += 1
func lines_() -> Array:
	var X := RegEx.new(); X.compile("\\[\"([a-z]\\d?)\", \"([^\"]*[а-яөүё][^\"]*)\""); var out := []; var seen := {}
	for f in DirAccess.get_files_at("res://"):
		if f.ends_with(".gd") and not f.begins_with("shot"): for m in X.search_all(FileAccess.get_file_as_string("res://" + f)): if not seen.has(m.get_string(2)): seen[m.get_string(2)] = 1; out.append([f, m.get_string(1), m.get_string(2)])
	return out
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.peace = 9999.0; var U: Node = D.uge; var L := lines_(); L.sort_custom(func(x, y): return x[2].length() < y[2].length()); print("lines ", L.size())
	if A[0] == "wrap":
		for s in [Vector2i(844, 390), Vector2i(667, 375), Vector2i(1024, 768), Vector2i(1600, 900)]:
			root.size = s; await wait(4)
			for z in [1.0, 1.15, 1.3]:
				D.menu.o.txt = z; var n := [0, 0, 0, 0, 0, 0]; var low := 99.0; var why := ""; var q: Vector2 = U.room()
				for l in L:
					var R: PackedStringArray = U.wrap(l[2]); var e: float = U.size_of(R); n[mini(R.size(), 5)] += 1; if e < low: low = e; why = l[2]
					if " ".join(R) != l[2]: ok(false, "words lost: " + l[2])
					if U.widest(R, e) > q.x + 1 or R.size() * e * U.ROW * D.u() > q.y + 2: ok(false, "too big: " + l[2])
				ok(low >= 15.0, "%s ts %s (%.2f): rows 1..4 %s, smallest %.1f «%s»" % [s, z, D.ts(), n.slice(1, 5), low, why])
	else:
		var o: String = A[1]; if A.size() > 2: D.menu.o.txt = float(A[2])
		var i := 0; var big: String = L[-1][2]; var T := [["Хүү", Color(.68, .36, .10), false, "За!", 0], ["Жангар (дотроо)", Color(.24, .26, .40), true, big, 0], ["Аврагдсан эмэгтэй", Color(.5, .2, .3), false, L[-9][2], 0], ["Урт цагаан мангас", Color(.46, .10, .12), true, L[L.size() / 2][2], 2]]
		for c in T:
			var f := func() -> void:
				var r: Rect2 = U.box(c[4] > 0); U.skip(D.ui, D.munkh.skip_box(), "Алгасах"); U.talk(D.ui, r, c[0], c[1], c[2], U.wrap(c[3]), 999, c[4] == 0, .3); for j in c[4]: U.pill(D.ui, Rect2(D.size.x / 2 + (j - .5) * 250 * D.u() - 116 * D.u(), r.end.y + 12 * D.u(), 232 * D.u(), 48 * D.u()), ["Өршөөх", "Цохих"][j], j == 1, 20)
			D.ui.draw.connect(f); await snap("%s/u%d.png" % [o, i]); D.ui.draw.disconnect(f); i += 1
	print("bad ", bad); quit()
