# Хар хүчний эзний үзэгдлийн зураг: godot --fixed-fps 60 --resolution 1688x780 -s shotezen.gd -- хавтас [ui]  (ui-гүй бол бичвэргүй). Мөр бүрийг өөрөө гүйлгэж, туульчийн гэр хүрээд зогсоно
extends "res://shotend.gd"
const AT := {"dark": [.9, 2.7], "wake": [.9, 1.5, 2.4], "fear": [1.0], "void": [.3, .8, 1.6], "ember": [.5, 1.1, 1.7, 2.3]}
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = true; seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(10); D.peace = 1e9; RenderingServer.render_loop_enabled = false; D.flee.spared = 0 if "cut" in a else -1; D.coda.start(); var C: Node3D = D.coda; var n := 0; if not "ui" in a: D.ui.self_modulate.a = 0.0
	for w in a: if w.begins_with("from="): while C.line < int(w.right(-5)): C.open = 1.0; C.next()   # from=3: тэр мөрөөс эхэлнэ
	while C.on and C.L()[2] != "ger" and n < 3000:
		await wait(1); n += 1; var l: Array = C.L()
		if l[1] == "":
			for q in AT.get(l[2], []): if C.t > q and C.L() == l: await once("%d_%s%.1f" % [C.line, l[2], q])
		else:
			if C.t > 1.6: await once("%d_say" % C.line)
			if C.t > 3.4 and l[0] == "k": await once("%d_end" % C.line)
			if C.full and C.t > (3.6 if l[0] == "k" else 1.8): C.next()
	print("bad ", bad); quit()
