# Гацаа бүртгэгч: аль үзэгдлийн аль алхамд явааг, гол урсгал 3 секунд хөдлөхгүй бол яг юун дээр зогссоныг тусдаа урсгалаас user://gatssan.txt-д бичнэ (өмнөх нээлтийнх gatssan_umnu.txt). Тоглоомд нөлөөлөхгүй, шалгалтын скриптэд асахгүй
extends Node
var beat := 0; var stage := "ehlel"; var line := ""; var shaders := ""; var stop := false; var W := Thread.new(); var Pc: Node; var F: FileAccess; var was := ""; var lock := Mutex.new()
func _enter_tree() -> void:
	if OS.has_environment("PC_TEST"): process_mode = Node.PROCESS_MODE_DISABLED; stop = true; return
	if FileAccess.file_exists("user://gatssan.txt"): DirAccess.rename_absolute("user://gatssan.txt", "user://gatssan_umnu.txt")
	process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = -4000; F = FileAccess.open("user://gatssan.txt", FileAccess.WRITE); if F == null: process_mode = Node.PROCESS_MODE_DISABLED; stop = true; return
	note("%s | %s | %s | %d threads" % [Time.get_datetime_string_from_system(), RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), OS.get_processor_count()])
	RenderingServer.frame_pre_draw.connect(func() -> void: stage = "huvirgah")
	RenderingServer.frame_post_draw.connect(func() -> void: stage = "zursan")
	(func() -> void: RenderingServer.frame_pre_draw.connect(func() -> void: stage = "zurah")).call_deferred()
	W.start(_dog)
func note(s: String) -> void: lock.lock(); F.store_line("%.2f %s" % [Time.get_ticks_msec() / 1000.0, s]); F.flush(); lock.unlock()
func _ready() -> void: Pc = get_node_or_null("/root/Pc")
func _process(_d: float) -> void:
	beat += 1; stage = "bodoh"; var D: Node = Pc.D if Pc else null
	if D == null or not is_instance_valid(D) or not D.is_inside_tree(): return
	line = "uzegdel %s %d %s" % [D.saga.name_, D.saga.line, D.saga.L()[6]] if D.saga.on else ("tulaan %s %s" % [D.f3.m.kind, D.f3.m.act] if D.f3.on and D.f3.m else ("zugtah %d" % D.flee.line if D.flee.on else "yavah z %d" % snappedi(int(D.hero.position.z), 10)))
	if beat % 30 == 0 or line != was: shaders = "sh %d pipe %d/%d/%d/%d vram %d MB nodes %d" % [Pc.conv.size() if "conv" in Pc else -1, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_MESH), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SURFACE), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_DRAW), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_PIPELINE_COMPILATIONS_SPECIALIZATION), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, get_tree().get_node_count()]
	if line != was: was = line; note(line + " | " + shaders)
func _dog() -> void:
	var last := -1; var same := 0
	while not stop:
		OS.delay_msec(500)
		if beat != last:
			if same >= 6: note("dahin hodollo")
			same = 0; last = beat; continue
		same += 1
		if same == 6 or same % 20 == 0: note("GATSSAN %d s | %s | %s | %s" % [same / 2, stage, line, shaders])
func _exit_tree() -> void:
	if stop: return
	stop = true; W.wait_to_finish(); note("heviin haagdsan")
