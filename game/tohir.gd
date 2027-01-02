# «Тохиргоо»-ны бүтэн дэлгэцийн төрх (2027-01-02, эзэн «Хий»): манантай шөнийн тал, нисэх оч, сонгосон мөрийн алтан тоос. D = demo.gd, хандах нь D.menu.look
# Зураг: tools/build_tohir.py -> env/tohir.bin, env/tohir_m.bin (бичиг, товчны зурагтай адил: mipmap-гүй RGBA, ажиллах үедээ үүсгэнэ, iPhone дээр хар гарахгүй). Зөвхөн нээлттэй үед санах ойд байна
# Нээлттэй үед цаад 3D огт зурагдахгүй тул утас амарна. Мөр, товч, үсгийг menu.gd зурна (D.ui дээр)
extends Node
const ASPECT := 1600.0 / 900.0
const IN := 0.30                     # хэдэн секундэд гарч ирэх
const SPARKS := 30; const GRAINS := 84
var D: Node
var back := ColorRect.new(); var dust := Control.new(); var m := ShaderMaterial.new()
var on := false; var t := 0.0; var a := 0.0
var bands: Array = []                # алтан тоос урсах мөрүүд (цэгээр), menu.gd draw() өгнө

func _ready() -> void:
	var sh := Shader.new()
	sh.code = "shader_type canvas_item; render_mode unshaded; uniform sampler2D pic : filter_linear, repeat_disable; uniform sampler2D mist : filter_linear, repeat_enable; uniform vec4 fit = vec4(0., 0., 1., 1.); uniform float a = 0.;
void fragment(){ vec2 p = fit.xy + UV * fit.zw; vec3 c = texture(pic, p).rgb; float n = texture(mist, vec2(p.x * 1.1 - TIME * .012, p.y * 2.0 + TIME * .002)).r * .6 + texture(mist, vec2(p.x * 2.3 + TIME * .017, p.y * 3.7)).r * .4;
	float f = smoothstep(.40, .74, n) * smoothstep(.44, .66, p.y) * (1. - .75 * smoothstep(.74, 1., p.y)); float w = (p.x - .8) / .3; c = mix(c, mix(vec3(.21, .17, .23), vec3(.46, .28, .22), exp(-w * w)), f * .46); COLOR = vec4(c, a); }"
	m.shader = sh; back.material = m
	var ds := Shader.new(); ds.code = "shader_type canvas_item; render_mode unshaded, blend_add; void fragment(){ COLOR = texture(TEXTURE, UV) * COLOR; }"; var dm := ShaderMaterial.new(); dm.shader = ds; dust.material = dm; dust.draw.connect(_draw_dust)
	for c in [back, dust]: c.mouse_filter = Control.MOUSE_FILTER_IGNORE; c.visible = false; D.ui.get_parent().add_child(c); D.ui.get_parent().move_child(c, D.ui.get_index())   # товчнуудын дээр, бичгийн доор
func _pic(n: String) -> ImageTexture:
	var b := FileAccess.get_file_as_bytes("res://env/%s.bin" % n); var im := Image.new(); if b.is_empty() or im.load_webp_from_buffer(b) != OK: push_error("env/%s.bin" % n); return null
	im.convert(Image.FORMAT_RGBA8); return ImageTexture.create_from_image(im)
func _load() -> void: m.set_shader_parameter("pic", _pic("tohir")); m.set_shader_parameter("mist", _pic("tohir_m"))
func _notification(w: int) -> void: if w == NOTIFICATION_APPLICATION_FOCUS_IN and on: _load()   # iPhone: эргэж ороход дахин илгээнэ
func turn(v: bool) -> void:          # menu.gd кадр бүр, хаахдаа дуудна
	if v == on: return
	on = v; t = 0.0; a = 0.0; back.visible = v; dust.visible = v
	if v: _load()
	else: get_viewport().disable_3d = false; m.set_shader_parameter("pic", null); m.set_shader_parameter("mist", null); bands = []
func step(d: float) -> void:
	if not on: return
	t += d; a = smoothstep(0.0, IN, t); m.set_shader_parameter("a", a); if t > IN and t - d <= IN: get_viewport().disable_3d = true
	for c in [back, dust]: c.size = D.ui.size; c.rotation = D.ui.rotation; c.position = D.ui.position
	var s: Vector2 = D.size; var k := s.x / s.y / ASPECT; m.set_shader_parameter("fit", Vector4(0.0, (1.0 - 1.0 / k) * .62, 1.0, 1.0 / k) if k > 1.0 else Vector4((1.0 - k) * .70, 0.0, k, 1.0)); dust.queue_redraw()

# ---- оч, алтан тоос: төлөвгүй, зөвхөн цагаас хамаарна
static func _r(i: int, j: int) -> float: return fposmod(sin(i * 12.9898 + j * 78.233) * 43758.5453, 1.0)
func _draw_dust() -> void:
	var k: float = D.u(); var s: Vector2 = D.size
	for i in SPARKS:                 # талын доороос аажуу өгсөх оч
		var p := fposmod(t * lerpf(.035, .085, _r(i, 1)) + _r(i, 2), 1.0); var x := s.x * (pow(_r(i, 3), .6) + .05 * sin(p * 9.0 + i)) - p * 34.0 * k; var y := s.y * (1.02 - p * lerpf(.35, .95, _r(i, 4)))
		var q := sin(p * PI) * (.55 + .45 * sin(t * lerpf(2.0, 6.0, _r(i, 5)) + i)) * a; D.bi.glow(dust, Vector2(x, y), lerpf(1.5, 3.6, _r(i, 6) ** 2) * k, Color(1.0, lerpf(.42, .78, _r(i, 7)), .22, .85 * q)); if i % 5 == 0: D.bi.glow(dust, Vector2(x, y), 11.0 * k, Color(1.0, .45, .15, .16 * q))
	for b in bands: _band(b, k)
func _band(r: Rect2, k: float) -> void:   # салхинд урсах алтан тоос, өнгө нь altan.gd-ийнхтэй адил: бөөгнөрсөн гэрэл, долгионтох нимгэн судал, баруун тийш сарниж нисэх ширхгүүд
	var c := r.get_center(); var h := r.size.y; D.bi.band(dust, r.grow_individual(14 * k, 5 * k, 34 * k, 5 * k), Color(1.0, .62, .17, .32 * a))
	for j in 5: var g := _r(j, 20); D.bi.glow(dust, Vector2(r.position.x + r.size.x * (.06 + .15 * j + .03 * sin(t * .7 + j * 2.0)), c.y + sin(t * (.5 + g) + j * 1.7) * h * .16), h * lerpf(.50, .95, g), Color(1.0, lerpf(.58, .76, g), .25, .26 * a * (.75 + .25 * sin(t * 1.3 + j)) * (1.0 - .13 * j)))
	for j in 3:
		var P := PackedVector2Array(); var C := PackedColorArray(); var ph := j * 2.6
		for i in 33: var x := i / 32.0; P.append(Vector2(r.position.x - 14 * k + x * (r.size.x + 58 * k), c.y + (sin(x * (2.6 + j) - t * (.55 + .2 * j) + ph) * .30 + sin(x * 8.0 - t * 1.3 + ph) * .07) * h * (.45 + .65 * x))); C.append(Color(1.0, .86, .46, a * sin(x * PI) * (.05 + .55 * pow(.5 + .5 * sin(x * 6.0 - t * 1.7 + ph), 4.0))))
		dust.draw_polyline_colors(P, C, maxf(1.0, (1.4 - .3 * j) * k), true)
	for i in GRAINS:
		var big := _r(i, 15) ** 3; var p := fposmod(t * lerpf(.07, .20, _r(i, 11)) * (1.2 - .5 * big) + _r(i, 12), 1.0); var x := r.position.x - 10 * k + p * (r.size.x + 76 * k); var y := c.y + (_r(i, 13) - .5) * h * (.55 + 1.0 * p) + sin(t * 1.4 + i) * 2.0 * k
		var q := pow(sin(p * PI), .7) * (.55 + .45 * sin(t * lerpf(3.0, 9.0, _r(i, 14)) + i * 1.7)) * a; var w := Color(1.0, lerpf(.68, .95, _r(i, 16)), lerpf(.24, .72, _r(i, 16)), q); D.bi.glow(dust, Vector2(x, y), lerpf(1.5, 3.9, big) * k, w); if i % 3 == 0: D.bi.glow(dust, Vector2(x, y), .9 * k * lerpf(1.0, 1.8, big), Color(1, .97, .85, q))
