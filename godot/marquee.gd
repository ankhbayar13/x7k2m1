extends Control
# A line of text and small pictures that slides left. It is built once and then only moved; the ends fade in a shader.
const SH := """shader_type canvas_item;
uniform float x0; uniform float x1; uniform float f0 = 12.0; uniform float f1 = 12.0; varying float vx;
void vertex(){ vx = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).x; }
void fragment(){ COLOR.a *= clamp((vx - x0) / f0, 0.0, 1.0) * clamp((x1 - vx) / f1, 0.0, 1.0); }"""
var parts := []        # ["font", "text", Color] or ["picture", w, h, dy] ; ["", width] = gap
var px := 12.0; var speed := 38.0; var x0 := 0.0; var x1 := 100.0; var cy := 0.0; var shadow := 0.0
var x := 0.0; var hold := 0.0; var len := 0.0; var dens := 2.0; var line: Control

func build(f0: float, f1: float) -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	if line == null:
		line = Control.new(); line.mouse_filter = MOUSE_FILTER_IGNORE; line.texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; add_child(line); line.draw.connect(_line)
		var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = SH; line.material = m
	var k := get_global_transform().get_scale().x  # smaller screens draw the panels a little smaller
	for q in [["x0", x0], ["x1", x1], ["f0", f0], ["f1", f1]]: line.material.set_shader_parameter(q[0], q[1] * k)
	len = 0.0
	for p in parts: len += p[1] if p[1] is float else Assets.width(p[0], p[1], px)
	line.position = Vector2(x0 + x, cy); line.queue_redraw()

func _line() -> void:
	var c := line.get_canvas_item(); var q := 0.0
	Assets.hold()
	for p in parts:
		if p[1] is float:
			if p[0] != "": line.draw_texture_rect(Assets.ui(p[0]), Rect2(q + 0.6, p[3], p[1] - 1.4, p[2]), false)
			q += p[1]
			continue
		if shadow > 0:
			Assets.text(c, p[0], p[1], q, px * 0.3465 + 0.8, px, Color(0, 0, 0, 0), -1, 1.1, Color(0, 0, 0, 0.45 * shadow), 1.0, dens)
			Assets.text(c, p[0], p[1], q, px * 0.3465 + 1, px, Color(0, 0, 0, 0.8 * shadow), -1, 0.0, Color.BLACK, 1.0, dens)
		q += Assets.text(c, p[0], p[1], q, px * 0.3465, px, p[2], -1, 0.0, Color.BLACK, 1.0, dens)
	Assets.flush()

func step(dt: float) -> void:
	if hold > 0: hold -= dt; return
	x -= speed * dt
	if x < -len: x = x1 - x0
	line.position.x = x0 + x
