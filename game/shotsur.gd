# Хонгор, Алтанцээж хоёр цохилт заах үзэгдлүүдийн зургууд: -- хавтас ard|tseej
extends "res://shotfield.gd"
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); var o: String = A[0]; root.size = Vector2i(1266, 585)
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(20); D.peace = 999.0; D.munkh.restore({"met": true}); D.quest.won["boss"] = true; var P: Node; var kind := A[1]
	if kind == "ard": P = D.ard; D.hongor.state = "saved"; var h: Vector3 = P.at(D.Field.HOLD); put(h.x - 1.0, h.z + .8, 0); await wait(5); P._after()
	else: P = D.tseej; put(D.Field.SEER.x + .3, D.Field.SEER.y + 1.6, 180); await wait(10); P.begin("last") 
	await wait(40); var n := 0; var last := -1; var i := 0
	while (P.on if "on" in P else P.state == "last") and n < 1500:
		var l: Array = P.L_() if kind == "ard" and P.has_method("L_") else P.L(); var act: String = l[3] if kind == "ard" else l[5]; var hush: bool = l[0] == "hush"
		if hush:
			if n % 8 == 0 and i < 40: await snap(o + "/%s_h%02d.png" % [kind, i]); i += 1
			await wait(1); n += 1
		else:
			if P.line != last: last = P.line; await wait(50); await snap(o + "/%s_%d.png" % [kind, last]); print(last, l[1])
			P.next(); await wait(3)
	print("end ", n); quit()
