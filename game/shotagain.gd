# «Шинээр эхлэх»: тоглож байгаад тайзыг дахин ачаалахад цэвэр эхэлж, хадгалалт шинээр явна: godot --headless --fixed-fps 60 -s shotagain.gd -- хавтас none
extends "res://shotsave.gd"
func _initialize() -> void:
	OS.set_environment("JANGAR_SAVE", FILE); if FileAccess.file_exists(FILE): DirAccess.remove_absolute(FILE)
	root.size = Vector2i(1688, 780); await wait(1); change_scene_to_file("res://demo.tscn"); await wait(20); D = current_scene; D.peace = 1e9; D.munkh.restore({"met": true}); D.quest.won["boss"] = true; D.bag.have["har"] = 2; put(0.6, -36.0, 0); await wait(80); ok(D.save.now() and FileAccess.get_file_as_string(FILE).contains("\"won\":{\"boss\":true}"), "old game saved")
	var old := D; D.save._from_page(["new"]); await wait(12); D = current_scene; ok(D != old and D.save.on and D.save.show > 0, "scene is new"); D.peace = 1e9; await wait(90); ok(now() == "munkh" and D.bag.have.is_empty() and D.munkh.state == "hide" and D.hero.position.z > -5.0, "everything from the start"); ok(not FileAccess.get_file_as_string(FILE).contains("\"won\":{\"boss\":true}"), "new save replaced the old"); D.save._from_page(["go"]); D.save._from_page(["save"])
	var us := Time.get_ticks_usec(); for x in 300: D.duu._process(0.016)
	print("sound watcher us ", (Time.get_ticks_usec() - us) / 300); us = Time.get_ticks_usec(); for x in 50: D.save.text(D.save.data())
	print("save us ", (Time.get_ticks_usec() - us) / 50, " bytes ", D.save.last.length()); print("bad ", bad); quit()
