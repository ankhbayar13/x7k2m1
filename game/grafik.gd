# График: Бага, Дунд, Өндөр, тулааны үеийн хөнгөлөлт. D = demo.gd, хандах нь D.gfx. Дахин ачаалалгүй шууд хэрэгжинэ
# Аль ч түвшинд даалгаврын тэмдэг, оньсогын эд зүйл, анхааруулах цагираг, зам хэвээр: зөвхөн зургийн нягт, холын мод, өвс, тоос өөрчлөгдөнө.
extends Node
# Нягтрал (lines), сүүдэр (shade), ирмэг (msaa) гурвыг тоглогч тусад нь сольж болно: pick("res"), pick("shadow"), D.menu.o.aa. Чанар (gfx) солиход гурвуулаа дагана (menu.gd _apply)
# lines: 3D зургийн өндөр (цэг); msaa ирмэг жигдрүүлэлт; view: манан, холын мод хэр хол; fview: тулаанд; near: өвс хэдэн м хүртэл; thin: өвсний хувь; crisp, fcrisp: нарийн мод хэдэн м хүртэл; fx: тоос, хэлтэрхийн хувь; shade: дүрийн доорх сүүдэр камераас хэдэн м хүртэл; dark түүний хүч; cast нарны эсрэг зүгт сунасан сүүдрийн хүч
const LEVEL := [
	{"name": "Бага", "lines": 560, "msaa": Viewport.MSAA_2X, "view": 0.78, "fview": 0.60, "near": 8.0, "thin": 0.5, "crisp": 6.0, "fcrisp": 4.5, "fx": 0.45, "shade": 9.0, "dark": 0.55},
	{"name": "Дунд", "lines": 900, "msaa": Viewport.MSAA_2X, "view": 1.0, "fview": 0.72, "near": 13.0, "thin": 1.0, "crisp": 10.0, "fcrisp": 6.0, "fx": 0.8, "shade": 13.0},
	{"name": "Өндөр", "lines": 4000, "msaa": Viewport.MSAA_4X, "view": 1.0, "fview": 1.0, "near": 13.0, "thin": 1.0, "crisp": 12.0, "fcrisp": 8.0, "fx": 1.0, "shade": 22.0, "cast": 0.62}]
func says() -> Dictionary: return {}   # компьютерт өөр тайлбартай мөрүүд (pc/grafik.gd)
var D: Node
var drop := 1.0; var slow := 0.0     # удаан байвал зургийн нягтыг өөрөө бууруулна (нягтрал Өндөрт үгүй)
var fast := DisplayServer.screen_get_refresh_rate() > 65.0; var quick := 0.0   # дэлгэц нь 60-аас олон зураг гаргадаг эсэх: хөтөч хэлдэггүй тул хэмжиж мэднэ
var cap := 0; var ease_ := 0         # Engine.max_fps-д тавьсан хязгаар
func of(i: float) -> Dictionary: return LEVEL[clampi(int(i), 0, 2)]
func now() -> Dictionary: return of(D.menu.o.gfx)
func pick(k: String) -> Dictionary: return of(D.menu.o[k])
func set_level() -> void:
	var V: Viewport = D.get_viewport(); var W := now(); drop = 1.0; slow = 0.0; V.msaa_3d = clampi(int(D.menu.o.aa), 0, 2) as Viewport.MSAA; _scale(); _cap(); D.field.near_ = W.near; D.field.thin = W.thin; D.field.crisp = crisp(D.f3.on); D.field.view = W.view if not D.f3.on else W.fview; D.field.seen[0] = Vector3.INF
func _cap() -> void:   # 30, 60, эсвэл дэлгэцийнхээ хурдаар (0). Дэлгэц нь 60 бол 60-ын хязгаар тавихгүй: хоёр цаг зөрж зураг алгасна
	var h := int(D.menu.o.hz); var c := h if h == 30 or h == 60 and fast else 0; if c == cap: return
	cap = c; Engine.max_fps = c; if c == 30 and OS.has_feature("web"): Engine.max_fps = 37; ease_ = 2   # хөтөч: эхний зургийг 27 мс-д тавьж, хязгаарыг дэлгэцийн хоёр зургийн дунд оруулна. Үгүй бол 17, 50 мс-ээр чичирнэ
func crisp(f: bool) -> float: return now().fcrisp if f else now().crisp
func _scale() -> void: var V: Viewport = D.get_viewport(); var z := clampf(pick("res").lines / maxf(D.size.y, 1.0), 0.4, 1.0) * drop; if absf(V.scaling_3d_scale - z) > 0.01: V.scaling_3d_scale = z
func step(d: float) -> void:   # demo.gd _process, жинхэнэ хугацаагаар
	if ease_ > 0: ease_ -= 1; if ease_ == 0: Engine.max_fps = cap
	if not fast and cap == 0: quick = quick + d if D.fps > 75.0 else 0.0; if quick > 2.0: fast = true; _cap()
	slow = slow + d if D.fps < (40.0 if cap != 30 else 23.0) else maxf(0.0, slow - d * 2.0)
	if slow > 4.0 and int(D.menu.o.res) < 2 and drop > 0.6: slow = 0.0; drop -= 0.2; _scale()
	var to: float = now().fview if D.f3.on else now().view; if D.field.view != to: D.field.view = move_toward(D.field.view, to, d * 0.45)   # манан аажим ойртоно
