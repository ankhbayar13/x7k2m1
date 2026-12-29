# Тулааны бичлэг: shottul.gd-г тоглуулж, хоёр кадр тутам зураг авна: KIND=navch shotbich.gd -- хавтас win none; дараа нь ffmpeg -framerate 30 -i хавтас/k%04d.jpg
extends "res://shottul.gd"
var c := 0; var k := 0
func wait(n: int) -> void:
	for i_ in n:
		c += 1
		if c % 2 == 0 and D and D.f3 and D.f3.on and not D.menu.on:
			RenderingServer.render_loop_enabled = true; await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/k%04d.jpg" % [o, k], 0.9); k += 1; RenderingServer.render_loop_enabled = false
		else: await process_frame
