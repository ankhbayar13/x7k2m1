# godot -s shot2d.gd -- anim гаралт.png хугацаа...
extends SceneTree
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var J := load("res://d2/jangar2d.gd"); var times: Array = [] ; for x in a.slice(2): times.append(float(x))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.transparent_bg = true
	await process_frame; await process_frame
	var L := []
	for i in 4:
		var n: Node2D = J.new(); root.add_child(n); n.setup(["f", "q", "s", "b"][i]); n.anim = a[0]; n.set_process(false); n.position = Vector2(235 + i * 470, 610) * root.size.y / 640.0; n.scale = Vector2.ONE * 0.52 * root.size.y / 640.0; L.append(n)
	for k in times.size():
		for n in L: n.t = times[k]; n.pose()
		for z in 3: await process_frame
		root.get_texture().get_image().save_png(a[1] % k)
	quit()
