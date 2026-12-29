# График: Бага, Дунд, Өндөр, тулааны үеийн хөнгөлөлт. D = demo.gd, хандах нь D.gfx. Дахин ачаалалгүй шууд хэрэгжинэ
# Аль ч түвшинд даалгаврын тэмдэг, оньсогын эд зүйл, анхааруулах цагираг, зам хэвээр: зөвхөн зургийн нягт, холын мод, өвс, тоос өөрчлөгдөнө.
extends Node
# lines: 3D зургийн өндөр (цэг); msaa ирмэг жигдрүүлэлт; view: манан, холын мод хэр хол; fview: тулаанд; near: өвс хэдэн м хүртэл; thin: өвсний хувь; crisp, fcrisp: нарийн мод хэдэн м хүртэл; fx: тоос, хэлтэрхийн хувь
const LEVEL := [
	{"name": "Бага", "lines": 560, "msaa": Viewport.MSAA_2X, "view": 0.78, "fview": 0.60, "near": 8.0, "thin": 0.5, "crisp": 6.0, "fcrisp": 4.5, "fx": 0.45},
	{"name": "Дунд", "lines": 900, "msaa": Viewport.MSAA_2X, "view": 1.0, "fview": 0.72, "near": 13.0, "thin": 1.0, "crisp": 10.0, "fcrisp": 6.0, "fx": 0.8},
	{"name": "Өндөр", "lines": 4000, "msaa": Viewport.MSAA_4X, "view": 1.0, "fview": 1.0, "near": 13.0, "thin": 1.0, "crisp": 12.0, "fcrisp": 8.0, "fx": 1.0}]
var D: Node
var drop := 1.0; var slow := 0.0     # удаан байвал зургийн нягтыг өөрөө бууруулна (Өндөрт үгүй)
func now() -> Dictionary: return LEVEL[clampi(int(D.menu.o.gfx), 0, 2)]
func set_level() -> void:
	var V: Viewport = D.get_viewport(); var W := now(); drop = 1.0; slow = 0.0; V.msaa_3d = W.msaa; _scale(); D.field.near_ = W.near; D.field.thin = W.thin; D.field.crisp = crisp(D.f3.on); D.field.view = W.view if not D.f3.on else W.fview; D.field.seen[0] = Vector3.INF
func crisp(f: bool) -> float: return now().fcrisp if f else now().crisp
func _scale() -> void: var V: Viewport = D.get_viewport(); var z := clampf(now().lines / maxf(D.size.y, 1.0), 0.4, 1.0) * drop; if absf(V.scaling_3d_scale - z) > 0.01: V.scaling_3d_scale = z
func step(d: float) -> void:   # demo.gd _process, жинхэнэ хугацаагаар
	slow = slow + d if D.fps < 40.0 else maxf(0.0, slow - d * 2.0)
	if slow > 4.0 and int(D.menu.o.gfx) < 2 and drop > 0.6: slow = 0.0; drop -= 0.2; _scale()
	var to: float = now().fview if D.f3.on else now().view; if D.field.view != to: D.field.view = move_toward(D.field.view, to, d * 0.45)   # манан аажим ойртоно
