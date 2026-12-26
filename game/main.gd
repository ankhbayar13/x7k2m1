# 2D ба 3D Жангарыг зэрэгцүүлж харах дэлгэц. Товшиход зогсох/гүйх, хажуу тийш чирэхэд эргэнэ.
extends Node
const BG := Color(0.36, 0.43, 0.39)
var d2: Node2D
var d3: Node3D
var cam := Camera3D.new()
var yaw := 40.0
var tilt := 0.0   # камер хэдэн градус дээрээс харах вэ
var cap: Label
func _ready() -> void:
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = BG; add_child(e)
	d2 = load("res://d2/jangar2d.gd").new(); add_child(d2); d2.setup("q")
	d3 = load("res://d3/jangar3d.gd").new(); add_child(d3)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL; add_child(cam); cam.current = true
	for q in [["2D", 0.25], ["3D", 0.75]]: _label(q[0], q[1], 0.0, 64)
	cap = _label("", 0.5, 1.0, 40)
	show_yaw(yaw)
func _label(s: String, x: float, y: float, z: int) -> Label:
	var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", z); l.add_theme_color_override("font_outline_color", Color(0.1, 0.07, 0.07)); l.add_theme_constant_override("outline_size", 14)
	l.anchor_left = x; l.anchor_right = x; l.anchor_top = y; l.anchor_bottom = y; l.grow_horizontal = Control.GROW_DIRECTION_BOTH; l.grow_vertical = Control.GROW_DIRECTION_END if y < 0.5 else Control.GROW_DIRECTION_BEGIN; add_child(l); return l
func show_yaw(a: float) -> void:
	yaw = wrapf(a, -180.0, 180.0); d3.rotation_degrees.y = yaw
	# 2D-д 4 л зураг байгаа тул хамгийн ойрыг нь сонгож, нөгөө тал руу бол толинд харуулна
	var k := absf(yaw); var v := "f" if k < 20.0 else "q" if k < 65.0 else "s" if k < 135.0 else "b"
	if v != d2.view: d2.setup(v)
	d2.scale.x = absf(d2.scale.x) * (-1.0 if yaw < 0.0 and v != "f" and v != "b" else 1.0)
func _process(_d: float) -> void:
	var s := get_viewport().get_visible_rect().size; var h := minf(s.y * 0.76, s.x * 0.72)   # дүрийн өндөр, пиксел
	d2.position = Vector2(s.x * 0.25, s.y * 0.89); d2.scale = Vector2(signf(d2.scale.x), 1.0) * h / 1080.0
	cam.size = s.y / h * 1.08; var u := cam.size / s.y; var b := Basis(Vector3.RIGHT, deg_to_rad(-tilt))
	cam.basis = b; cam.position = b * Vector3(-s.x * 0.25 * u, s.y * 0.39 * u, 5.0) + Vector3(0, 0.02 * tilt / 45.0, 0)
func act(a: String) -> void: d2.anim = a; d3.anim = a
func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseMotion and ev.button_mask & 1: show_yaw(yaw + ev.relative.x * 0.5); drag += absf(ev.relative.x)
	elif ev is InputEventMouseButton and ev.button_index == 1:
		if ev.pressed: drag = 0.0
		elif drag < 8.0: act("idle" if d3.anim == "run" else "run")
var drag := 0.0
