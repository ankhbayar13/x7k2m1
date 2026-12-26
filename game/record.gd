# godot -s record.gd -- хавтас : харьцуулах бичлэгийн зургууд (30 кадр/сек)
extends SceneTree
func _initialize() -> void:
	var o := OS.get_cmdline_user_args()[0]; root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED; root.msaa_3d = Viewport.MSAA_4X
	await process_frame; await process_frame
	var m = load("res://main.tscn").instantiate(); root.add_child(m); m.d2.set_process(false); m.d3.set_process(false); var f := 0
	for q in [["idle", 78, "Зогсох"], ["run", 78, "Гүйх"], ["turn", 96, "Дээрээс харж эргэх"]]:
		m.act("run" if q[0] == "turn" else q[0]); m.cap.text = q[2]; m.tilt = 38.0 if q[0] == "turn" else 0.0
		for i in q[1]:
			m.show_yaw({"idle": 30.0, "run": 90.0, "turn": i * 360.0 / 96.0}[q[0]])
			for d in [m.d2, m.d3]: d.t = i / 30.0; d.pose()
			await process_frame; await process_frame
			root.get_texture().get_image().save_jpg("%s/%04d.jpg" % [o, f], 0.95); f += 1
	quit()
