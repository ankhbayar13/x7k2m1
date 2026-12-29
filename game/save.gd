# Явц хадгалах, үргэлжлүүлэх. D = demo.gd
# Хэсэг бүр өөрийнхөө төлөвийг өөрөө мэднэ: D-ийн хүүхэд (эсвэл quest) keep() -> Dictionary, restore(d) хоёртой бол өөрөө хадгалагдана. Шинэ хэсэг нэмэхэд энд юу ч бичихгүй.
# restore() хуучин хадгалалтад дутуу түлхүүр байж болохыг тооцно: d.get("нэр", анхны утга). Даалгаврыг дугаараар нь биш, төлвөөс нь мэддэг тул LIST-д шинэ мөр нэмэхэд хуучин хадгалалт эвдрэхгүй.
# Зөвхөн чөлөөтэй хэсэх үед (free_) хадгална; яриа, тулааны дундуур хаавал түүний өмнөхөөс үргэлжилнэ. Том үйл явдлын дараа шууд хадгалах бол D.save.now()
# Хөтөч дээр web/jangar.js хадгална. Компьютер дээр JANGAR_SAVE=файл өгвөл л ажиллана (шалгалтад саад болохгүй).
extends Node
const V := 1
const EACH := 8.0                    # зөвхөн байрлал өөрчлөгдсөн бол хэдэн секунд тутам
var D: Node
var js: Object                       # window.jangar (web/jangar.js), хөтөч дээр л
var call_: Object                    # JS-ээс дуудах холбоос: устгагдахгүйн тулд барина
var file := OS.get_environment("JANGAR_SAVE")
var on := false                      # тоглож эхэлсэн: үүнээс өмнө юу ч бичихгүй
var last := ""; var core := ""; var wait := 1.0; var age := 0.0; var show := 0
static var next := ""                # тайзыг дахин ачаалсны дараа хийх: "new"

func _ready() -> void:
	if OS.has_feature("web"):
		js = Engine.get_singleton("JavaScriptBridge").get_interface("jangar")
		if js: call_ = Engine.get_singleton("JavaScriptBridge").create_callback(_from_page); js.bind(call_)
	D.options(settings())
	if next == "new": next = ""; on = true; show = 24   # хуучин тоглоомоос шинээр эхлэв
	elif not js: on = file != ""; if on and FileAccess.file_exists(file): load_text(FileAccess.get_file_as_string(file))
func _from_page(a: Array) -> void:   # хуудас: ["new"|"load"|"go"|"save", бичвэр]
	if String(a[0]) in ["go", "load"]: D.options(settings())   # бүртгэлээс хожуу ирсэн байж болно
	match String(a[0]):
		"go": on = true                                     # шинэ, цэвэр тоглоом
		"new": on = false; next = "new"; get_tree().reload_current_scene.call_deferred()
		"load": load_text(String(a[1])); on = true; show = 3
		"save": now()                                       # хуудас нуугдаж байна: одоо бичихгүй бол алдана
func parts() -> Array:
	var out := []; for n in D.get_children() + [D.quest]: if n != self and n.has_method("keep") and n.has_method("restore"): out.append(n)
	return out
static func key(n: Node) -> String: return n.get_script().resource_path.get_file().get_basename()
func free_() -> bool: return not D.menu.off_limits() and D.hero.lift < 0.02 and D.spot.is_empty() and not D.hero.act_name in ["vault", "flip"]
func data() -> Dictionary:
	var d := {}; for n in parts(): d[key(n)] = n.keep()
	return d
func text(d: Dictionary) -> String: var h: Vector3 = D.hero.position; return JSON.stringify({"v": V, "at": [snappedf(h.x, 0.01), snappedf(h.y, 0.01), snappedf(h.z, 0.01), snappedf(D.yaw, 1.0)], "parts": d})
func now() -> bool:
	if not on or not free_(): return false
	var d := data(); var s := text(d); core = JSON.stringify(d); age = 0.0; if s == last: return true
	last = s
	if js: js.save(s)
	elif file != "": var f := FileAccess.open(file, FileAccess.WRITE); f.store_string(s); f.close()
	return true
func _process(d: float) -> void:
	if show > 0: show -= 1; if show == 0 and js: js.shown()   # эхний зургууд зурагдсан: нэрийн дэлгэцийг буулгаж болно
	if not on: return
	wait -= d; age += d; if wait > 0.0: return
	wait = 1.0; if not free_(): return
	if age > EACH or JSON.stringify(data()) != core: now()

# ---- буцааж сэргээх
func load_text(s: String) -> bool:
	var j: Variant = JSON.parse_string(s); if not j is Dictionary or not j.get("parts") is Dictionary: push_error("save"); return false
	var p: Array = j.get("at", []); if p.size() == 4:
		var q := Vector3(p[0], p[1], p[2]); var g: Vector3 = D.field.solve(Vector3(q.x, 0, q.z)); D.hero.position = q if D.Field.base(q.x, q.z) > 1.0 and absf(D.Field.height(q.x, q.z) - q.y) < 0.3 else g; D.yaw = p[3]; D.hero.rotation_degrees.y = D.yaw
	for n in parts():
		var d: Variant = j.parts.get(key(n))
		if d is Dictionary: n.restore(d)
		elif n.has_method("old"): n.old(j)   # энэ хэсэг нэмэгдэхээс өмнөх хадгалалт
	var H: Node3D = D.hero; H.spr.clear(); H.act_name = ""; D.v = Vector3.ZERO; D.peace = 2.5; D.bag.toast = []; D.look = H.position; D._camera(1.0); D.quest.sync(); D.duu.hush = 3; core = JSON.stringify(data()); last = text(data()); D.ui.queue_redraw(); return true

# ---- тохиргоо: шинээр эхлэхэд ч үлдэнэ
const FIRST := {"music": 0.7, "sfx": 0.9, "tools": false, "tilt": 48.0, "dist": 5.6}
func settings() -> Dictionary:
	var out := FIRST.duplicate(); var j: Variant = JSON.parse_string(js.settings()) if js and js.settings() != "" else null
	if j is Dictionary: for k in out: if typeof(j.get(k)) == typeof(out[k]): out[k] = j[k]
	return out
func save_settings(o: Dictionary) -> void: if js: js.saveSettings(JSON.stringify(o))
func where() -> String: return String(js.where()) if js else ("cloud" if file != "" else "none")   # cloud бүртгэлд, local зөвхөн энэ хөтөчид түр, none хадгалагдахгүй
