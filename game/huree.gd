# Тулаанд Жангарын зураг, амь: дэлгэцийн дээд зүүн буланд (эзний хүсэлт 2027-01-01). D = demo.gd, хандах нь D.hud
# Хүрээ нь ганц зураг: env/huree.bin (tools/build_huree.py, git-д ордоггүй). Нүх нь тунгалаг, доогуур нь нүүр, амь зурагдана. Эзэн өөрөө зурвал зургийг нь солиод доорх тоог тааруулна. Байхгүй бол энгийн дугуй, зурвас.
extends Node
const SIZE := Vector2(1040, 360)     # зургийн хэмжээ, цэгээр
const HOLE := Vector3(158, 158, 106) # нүүрний нүх: төв, радиус
const BAR := Rect2(296, 136, 594, 44)  # амийн нүх
const Z := .225                      # нэг цэг дэлгэцийн хэдэн нэгж вэ
var D: Node
var pic: ImageTexture

func _ready() -> void: var im: Image = D.bi._image("huree"); if im: pic = ImageTexture.create_from_image(im)
func box() -> Rect2: var k: float = D.u(); return Rect2(Vector2(32, 7) * k, SIZE * Z * k)
func fight() -> bool: return D.fight or D.f3.on
func mid(w: float, m := 12.0) -> Vector2:   # тулааны үеийн дээд дунд самбар: [төвийн x, багтах өргөн]. Жангарын амь, түр зогсоох товч хоёртой давхцахгүй
	var k: float = D.u(); var a: float = box().end.x - 6 * k + m * k; var b: float = D.size.x - (106 + m) * k; w = minf(w, b - a); return Vector2(clampf(D.size.x / 2, a + w / 2, b - w / 2), w)
func draw(ui: Control) -> void:
	var k: float = D.u(); var o := box().position; var s := Z * k; var f: float = clampf(D.hp / D.bag.stat("hp"), 0.0, 1.0); var c := o + Vector2(HOLE.x, HOLE.y) * s; var r := HOLE.z * s; var b := Rect2(o + BAR.position * s, BAR.size * s)
	var g := Color(.36, .72, .30) if D.hp > 30 else Color(.90, .50, .16); var T: Script = D.Field.Tex
	if pic == null: D._gauge(Rect2(b.position + Vector2(0, 0), b.size), f, g)
	else:
		ui.draw_rect(b.grow_individual(3 * k, 1 * k, 1 * k, 1 * k), Color(.13, .06, .07)); ui.draw_rect(Rect2(b.position, Vector2(b.size.x * f, b.size.y)), g); ui.draw_rect(Rect2(b.position, Vector2(b.size.x * f, b.size.y * .38)), Color(1, 1, 1, .24)); ui.draw_rect(Rect2(b.position + Vector2(0, b.size.y * .74), Vector2(b.size.x * f, b.size.y * .26)), Color(0, 0, 0, .16))
	ui.draw_circle(c, r + 2 * k, Color(.10, .22, .50)); ui.draw_circle(c - Vector2(0, r * .25), r * .72, Color(.15, .31, .64)); ui.draw_texture_rect_region(T.get_tex(), Rect2(c - Vector2(r, r * .945), Vector2(r, r) * 1.99), T.FACE)
	if pic: var small := SIZE.x * s < SIZE.x * .62; ui.draw_texture_rect_region(pic, box(), Rect2(Vector2(0, SIZE.y), SIZE / 2) if small else Rect2(Vector2.ZERO, SIZE))
	D.bi.text(ui, "%d" % roundi(D.hp), b.get_center(), 11.5, Color(1, .98, .92))
