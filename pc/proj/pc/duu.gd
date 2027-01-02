# Компьютерт web/jangar.js-ийн оронд: дуу, хөгжим, яриа, хадгалалт. Нэр, утга нь тэндхтэй ижил тул game/duu.gd, save.gd, menu.gd өөрчлөлтгүй D.save.js, D.duu.js гэж дуудна.
# Дуунууд pc/duu/*.ogg, pc/yaria/*.ogg (../duu_kino.py). Файл нь байхгүй бол чимээгүй өнгөрнө. Хадгалалт: user://yavts.json, тохиргоо user://tohiruulga.json
extends Node
const SAVE := "user://yavts.json"
const SET := "user://tohiruulga.json"
var P: Node                                  # pc.gd: title(), shown()
var J := {"sfx": {}, "loops": {}}; var clips := {}; var pool: Array[AudioStreamPlayer] = []; var loops := {}; var voice := AudioStreamPlayer.new(); var old_voice := AudioStreamPlayer.new()
var held := false        # held: нэрийн дэлгэц, кино гарсан тул тоглоомын давтагдах дуу хүлээнэ
var still := false       # still: киноны дууны төгсгөл дуустал тоглоомын хөгжим хүлээнэ (ner.gd)
var rec := {}; var set_ := {}; var game := ""
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in ["hogjim", "duu", "yaria"]: AudioServer.add_bus(); AudioServer.set_bus_name(AudioServer.bus_count - 1, n); AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	var l := AudioEffectHardLimiter.new(); l.ceiling_db = -.5; AudioServer.add_bus_effect(0, l)
	for i in 20: var a := AudioStreamPlayer.new(); a.bus = "duu"; add_child(a); pool.append(a)
	voice.bus = "yaria"; old_voice.bus = "yaria"; add_child(voice); add_child(old_voice)
	var t := FileAccess.get_file_as_string("res://pc/duu/duu.json"); if t != "": J = JSON.parse_string(t)
	rec = _read(SAVE); set_ = _read(SET); if not rec.get("text") is String: rec = {}
	levels(set_.get("music", .7), set_.get("sfx", .9), set_.get("voice", set_.get("sfx", .9)))
func _clip(p: String) -> AudioStream:
	if not clips.has(p): clips[p] = load("res://pc/" + p) if ResourceLoader.exists("res://pc/" + p) else null
	return clips[p]
func play(n: String, v: float, p: float, w: float) -> void: if not held: hit(n, v, p, w)
func hit(n: String, v: float, p: float, w: float) -> void:
	if not J.sfx.has(n): return
	var s := _clip("duu/%s.ogg" % n); if s == null: return
	if w > 0.0: await get_tree().create_timer(w, true, false, true).timeout
	for a in pool:
		if not a.playing: a.stream = s; a.volume_db = linear_to_db(maxf(.0001, v * J.sfx[n][2])); a.pitch_scale = p; a.play(); return
func loop(n: String, v: float, fade: float) -> void:
	if not J.loops.has(n): return
	var L: Dictionary = loops.get_or_add(n, {"v": 0.0, "now": 0.0, "at": 0.0, "fade": 1.0, "p": null}); L.v = v; L.fade = maxf(.02, fade)
func soon(_n: String) -> void: pass
func talk(n: String, _next: String) -> void:
	if voice.playing: var o := old_voice; old_voice = voice; voice = o; var t := create_tween(); t.tween_property(old_voice, "volume_db", -50.0, .08); t.tween_callback(old_voice.stop)
	var s := _clip("yaria/%s.ogg" % n) if n != "" else null; if s and not held: voice.stream = s; voice.volume_db = 0.0; voice.play()
func levels(h: float, d: float, y: float) -> void: AudioServer.set_bus_volume_db(3, linear_to_db(maxf(.0001, y * y))); AudioServer.set_bus_volume_db(1, linear_to_db(maxf(.0001, h * h))); AudioServer.set_bus_volume_db(2, linear_to_db(maxf(.0001, d * d)))
func ner(on: bool, fade := 1.2) -> void: loop("tuulch", 1.0 if on else 0.0, fade); if loops.has("tuulch"): loops.tuulch.own = on
func _process(d: float) -> void:
	for n in loops:
		var L: Dictionary = loops[n]; var m: Array = J.loops[n]; var music: bool = m.size() > 4 and m[4]; var want: float = L.v if L.get("own", false) or not held and not (still and music) else 0.0
		if want > 0.0 and L.p == null:
			var s := _clip("duu/~%s.ogg" % n); if s == null: continue
			s.loop = true; s.loop_offset = m[1]; L.p = AudioStreamPlayer.new(); L.p.bus = "hogjim" if music else "duu"; L.p.stream = s; L.p.volume_db = -80.0; add_child(L.p); L.p.play(L.at if music else m[1]); L.now = 0.0
		if L.p == null: continue
		L.now = move_toward(L.now, want, d / L.fade * maxf(want, maxf(L.now, .3))); L.p.volume_db = linear_to_db(maxf(.0001, L.now * m[3]))
		if want <= 0.0 and L.now <= 0.001: L.at = 0.0 if n in ["fight", "boss"] else L.p.get_playback_position(); L.p.queue_free(); L.p = null

# ---- хадгалалт
func _read(p: String) -> Dictionary: var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else null; return j if j is Dictionary else {}
func _write(p: String, d: Dictionary) -> void:   # эхлээд түр файлд: бичиж байхад унтарсан ч хуучин нь үлдэнэ
	var f := FileAccess.open(p + ".tmp", FileAccess.WRITE); if f == null: return
	f.store_string(JSON.stringify(d)); f.close(); DirAccess.rename_absolute(p + ".tmp", p)
func save(t: String) -> void: rec = {"text": t, "at": Time.get_unix_time_from_system()}; _write(SAVE, rec)
func settings() -> String: return JSON.stringify(set_) if not set_.is_empty() else ""
func saveSettings(t: String) -> void: var j: Variant = JSON.parse_string(t); if j is Dictionary: set_ = j; _write(SET, set_)
func where() -> String: return "cloud"
func has() -> bool: return not rec.is_empty()
func title() -> void: P.title()
func shown() -> void: P.shown()
