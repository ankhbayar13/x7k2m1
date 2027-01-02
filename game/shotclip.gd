# Дуутай бичлэг (төгсгөлийн кино): godot --fixed-fps 30 --resolution 1280x720 -s shotclip.gd -- хавтас fight|wake|fire
# Зураг: FROM, TO (кадр) хооронд зурж c_00000.jpg болгоно, хэд хэдэн процессоор зэрэг. Дуу: --write-movie a.avi, TO=-1 (зурахгүй). MARK мөрүүд нь кадр солигдох мөч. Компьютерын хувилбарт duu.gd-г өөрөө асаана
extends "res://shotend.gd"
var f := 0; var from := 0; var to := 99999; var was := ""
func frame() -> void:
	var see := f >= from and f <= to; RenderingServer.render_loop_enabled = see or f == from - 1; root.disable_3d = not RenderingServer.render_loop_enabled; await process_frame
	if see: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/c_%05d.jpg" % [o, f], .95)
	f += 1; if to >= 0 and f > to: quit()
func mark(k: String) -> void: if k != was: was = k; print("MARK ", f, " ", k)
func _initialize() -> void:
	a = OS.get_cmdline_user_args(); o = a[0]; pic = false; if OS.has_environment("FROM"): from = int(OS.get_environment("FROM"))
	if OS.has_environment("TO"): to = int(OS.get_environment("TO"))
	seed(4); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(10); D.peace = 1e9; RenderingServer.render_loop_enabled = false; D.zaa.all_()
	for e in D.foes.all: if not e.big: e.on = false; e.wait = 1e9; e.visible = false
	if ResourceLoader.exists("res://pc/duu.gd"): var js: Node = load("res://pc/duu.gd").new(); js.P = root.get_node("Pc"); D.add_child(js); D.duu.js = js
	if a[1] == "fight": await fight()
	else:
		ready_(true, a[1] == "fire")
		if a[1] == "wake": var c: Vector2 = D.Field.AVARGA_SPOT; D.road.broken = false; await by(c.x + 2.4, c.y + 1.2); await wait(200); print("START ", Engine.get_process_frames()); D.road.farewell()
		else: await by(-1.2, -277.0); await by(-1.5, -288.6); await wait(150); await run(D.Field.RIM, .4, 500); print("START ", Engine.get_process_frames())
		while D.kino.on: mark(D.kino.key()); await frame()
		while D.coda.on and not (D.coda.L()[2] == "card" and D.coda.card > 9.0): mark("coda%d_%s" % [D.coda.line, D.coda.L()[2]]); await frame()
		if a[1] == "wake": for i in 20: mark("end"); await frame()
	mark("stop"); print("bad ", bad); quit()
func fight() -> void:
	gear(); D.hongor.state = "saved"; D.hongor.freed = true; D.hongor.gone = true; D.ard.brought = 1; D.quest.won = {"boss": true}; D.peace = 0.0; var A: Node3D = D.foes.avarga(); var p := Vector2(A.home.x, A.home.z); var n := 0
	D.munkh.state = "follow"; put(p.x + .3, p.y + 6.4, 180); D.munkh.body.position = D.field.solve(Vector3(p.x - .4, 0, p.y + 7.2)); D.munkh.trail = []; await wait(40); D.joy = Vector2(0, -1)
	while not D.saga.on and n < 400: await wait(1); n += 1
	D.joy = Vector2.ZERO; while D.saga.on: D.saga.tap(D.size / 2); await wait(6)
	D.mhp *= .62; n = 0
	while not (D.saga.on and D.saga.name_ == "aid1") and n < 3000: await wait(1); n += 1; D.hp = D.bag.stat("hp") * .55
	while D.saga.on and D.saga.line < 4:
		if D.saga.t > .4: D.saga.next()
		await wait(1)
	print("START ", Engine.get_process_frames())
	while D.saga.on: mark("aid1_%d" % D.saga.line); await frame()
	n = 0
	while not (D.saga.on and D.saga.name_ == "aid2") and n < 400:
		mark("cut"); n += 1; if n % 5 == 0: D.do("hit")
		await frame()
	while D.saga.on: mark("aid2_%d" % D.saga.line); await frame()
	for i in 30: mark("after"); await frame()
