# Салхины бичлэг, явах камераар: EHLEL= godot --fixed-fps 60 --resolution 1266x585 -s shotfilm.gd -- хавтас x z [секунд] [walk|stand|uut|lost] (uut: мангасаас уут унаж, хажууд нь очоод дарж нээнэ; KEYS=1 бол гараар) [хэдэн кадр тутам]. Дараа нь ffmpeg -framerate 30 -i хавтас/k%04d.jpg
# Эхний секундэд тайван, дараа нь салхи нэг удаа үлээнэ. walk: үлээж эхэлснээс хойш зорьсон зүг рүү алхана
extends "res://shotfield.gd"
var wrong := Vector2.ZERO; var turned := -1
func put_bag(o: Vector3) -> void: var w: Array = D.bag.lying[-1]; w[3] = D.field.solve(D.hero.position + o); w[1].base = w[3]; w[1].from = w[3] + Vector3(1.6, 0, -.5)
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var o := a[0]; var s := float(a[3]) if a.size() > 3 else 7.0; var mode := a[4] if a.size() > 4 else "stand"; var walk := mode == "walk"; var step := int(a[5]) if a.size() > 5 else 2; root.size = DisplayServer.window_get_size()
	D = load("res://demo.tscn").instantiate(); root.add_child(D); RenderingServer.render_loop_enabled = false; await wait(4)
	if OS.has_environment("GOAL"): D.quest.LIST = D.quest.LIST.filter(func(q): return q.id == OS.get_environment("GOAL"))   # GOAL=avarga: зөвхөн тэр даалгавар руу
	D.munkh.state = "follow"; D.quest.sync(); D.peace = 1e9; for f in D.foes.all: f.on = false; f.wait = 1e9; f.visible = false
	put(float(a[1]), float(a[2]), 150); D.munkh.body.position = D.hero.position + Vector3(-.5, 0, .5); D.munkh.trail = []; D._camera(1.0); await wait(100); D.salhi.g = -1.0; D.salhi.seen = D.quest.now; RenderingServer.render_loop_enabled = true; await wait(30)
	D.pad.keys = OS.has_environment("KEYS"); var n := 0; var j := Vector2(130 * D.u(), D.size.y - 110 * D.u()); var on := false
	for i in int(s * 60):
		if mode == "uut":
			if i == 30: D.bag.toast = []; D.bag.restore({"worn": {"body": "deel", "foot": "gutal"}, "lvl": {}, "ground": 99}); D.bag.drop(D.hero.position + Vector3(2.0, 0, .9)); D.pad.keys = OS.has_environment("KEYS"); put_bag(Vector3(1.9, 0, .5))
			if i > 130 and i < 200 and not D.bag.lying.is_empty(): var t: Vector3 = D.bag.lying[-1][3] - D.hero.position; D.joy = Vector2(t.x, t.z).normalized() * .55 if Vector2(t.x, t.z).length() > .62 else Vector2.ZERO
			if i == 200: D.joy = Vector2.ZERO
			if i == 240:
				if D.pad.keys: var e := InputEventKey.new(); e.physical_keycode = KEY_E; e.pressed = true; D._input(e)
				else: tap(2, D.buttons().use[0], true)
			if i == 250 and not D.pad.keys: tap(2, Vector2(9, 9), false)
		elif mode == "lost":   # буруу тийш алхана, салхи өөрөө ирэхэд зогсоод алтан тоосыг дагана
			if i == 0: D.salhi._path(); wrong = -D.salhi.dir
			if D.salhi.g < 0.0 and turned < 0: D.joy = wrong * .8
			elif turned < 0: turned = i; D.joy = Vector2.ZERO
			elif i > turned + 130: var w: Vector2 = D.salhi.gold.way(D.hero.position); if w != Vector2.ZERO: wrong = w
			if turned >= 0 and i > turned + 130: D.joy = wrong * .8
		elif i == 50: D.salhi.blow()
		if walk and i > 110 and D.salhi.dir != Vector2.ZERO:
			var w: Vector2 = D.salhi.way() if D.salhi.has_method("way") else D.salhi.dir
			if not on: on = true; tap(0, j, true)
			drag(0, j + w * 40 * D.u())
		RenderingServer.render_loop_enabled = i % step == 0; await process_frame
		if i % step == 0: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/k%04d.jpg" % [o, n], .9); n += 1
	quit()
