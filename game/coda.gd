# Бүлгийн төгсгөл (docs/ZOHIOL.txt, 7): хар хүчний эзний өмнө сөгдсөн Урт цагаан мангас (3D), улаан нүд галын цог болж туульчийн гэрт (зураг) буцна, тооно нээгдэж одод, төгсгөлийн бичиг. D = demo.gd
# Туульчийн зураг эзний киноноос (jangar/ehlel/web/togsgol_1..3.webp): repo-д байхгүй, tools/web.sh env/ger1..3.bin болгож хуулна. Байхгүй бол галын гэрэлтэй хоосон дэвсгэр гарна.
# Мөр: [хэн: b мангас, k хар хүчний эзэн, c хүүхэд, u туульч, "" чимээгүй; бичвэр; зураглал: dark, void, ember, ger, toono, card; чимээгүй мөрийн хугацаа]
extends Node3D
const Boss := preload("res://foe_boss.gd")
const WY := 1.6                       # эзний зургийн төв: толгой нь мангасын дээгүүр харагдана
const SOUND := {"wake": ["growl", 1.0, .5, .7], "fear": ["growl", .6, .8, .1], "void": ["fog", .9, .6, 0.0], "toono": ["door", .7, .7, .9]}   # чимээгүй мөрийн дуу
const YELLOW := Color(1.0, 0.85, 0.47)
const LINES := [
	["", "", "dark", 3.0],
	["b", "Ойн сахиул чөлөөлөгдлөө. Нэг залуу… Намайг ч бас ялсан.", "dark", 0.0],
	["b", "Гарт нь… тэр сэлэм байсан.", "dark", 0.0],
	["b", "Тэр намайг цохиж чадах байсан. Гэвч өршөөсөн.", "dark", 0.0, 1],   # Сонголт 2: сэлмээ буулгасан
	["", "", "club", 1.7, 0],                                                   # дахин цохисон: шийдмийнхээ ховилыг илнэ
	["b", "Тэр хүүг би өөрөө иднэ.", "dark", 0.0, 0],
	["", "", "wake", 2.6],
	["k", "Ямар сэлэм?", "wake", 0.0],
	["", "", "fear", 2.2],
	["k", "Тэгэхээр тэр хүүхэд амьд үлджээ. Хүч нь хараахан сэрээгүй байна.", "wake", 0.0],
	["", "", "void", 1.8],
	["k", "Сэрэхээс нь өмнө ол.", "void", 0.0],
	["", "", "ember", 3.4],
	["c", "Тэгээд яасан бэ? Ээжийг нь олсон уу?", "ger", 0.0],
	["u", "Жангарын бүх бүлгийг хайлсан туульчийн нас богиносдог гэдэг.", "ger", 0.0],
	["c", "Тэгвэл бид хэзээ ч мэдэхгүй юм уу?", "ger", 0.0],
	["u", "Мэднэ ээ. Өнөөдрийн бүлэг дууслаа. Дараагийнхыг нь өөр нэг шөнө…", "ger", 0.0],
	["", "", "toono", 7.5],
	["", "", "card", 1e9]]
const TAG := {"b": ["Урт цагаан мангас", Color(0.46, 0.10, 0.12), 186.0], "k": ["Хар хүчний эзэн", Color(0.20, 0.05, 0.26), 172.0], "c": ["Хүүхэд", Color(0.60, 0.34, 0.12), 104.0], "u": ["Туульч", Color(0.42, 0.24, 0.10), 104.0]}
const END := ["«Энэ бол Жангарын жинхэнэ аяллын эхлэл байлаа…»", "НЭГДҮГЭЭР БҮЛЭГ", "ТӨГСӨВ"]
const CREDIT := "Дуу, хөгжим: ElevenLabs (Eleven Music)"
const NOISE := "float gh(vec2 q){ q = mod(q, 64.); return fract(sin(dot(q, vec2(12.71, 31.17))) * 437.585); } float gn(vec2 q){ vec2 i = floor(q); vec2 f = q - i; f = f * f * (3. - 2. * f); return mix(mix(gh(i), gh(i + vec2(1., 0.)), f.x), mix(gh(i + vec2(0., 1.)), gh(i + vec2(1.)), f.x), f.y); } "
# эзний сүүдэр: ягаан гэрлийн өмнө утаан хувцастай, эвэр титэмтэй дүрс; open улаан нүд, near томорч ойртох
const SHADOW := "shader_type spatial; render_mode unshaded; uniform float open = 0.; uniform float near = 0.; " + NOISE + "
float ell(vec2 p, vec2 r){ float k = length(p / r); return k * (k - 1.) / length(p / (r * r)); }
void fragment(){ vec2 p = (UV - vec2(.5, .5)) * vec2(16., -9.); float s = gn(p * .8 + vec2(TIME * .10, -TIME * .22)) * .6 + gn(p * 2.1 - vec2(TIME * .16, TIME * .30)) * .4;
	vec3 c = mix(vec3(.012, .006, .030), vec3(.20, .07, .34), exp(-dot(p - vec2(0., .9), p - vec2(0., .9)) * .055) * (.75 + .5 * s)); c += vec3(.10, .03, .16) * smoothstep(.55, .8, s) * smoothstep(5.5, 1., abs(p.x));
	vec2 q = (p - vec2(0., .35 + near * .35)) / (1. + near * .22); q += (s - .5) * .34 * smoothstep(1.6, -2.4, q.y); float x = abs(q.x); float d = ell(q - vec2(0., 1.55), vec2(.62, .80)); d = min(d, max(x - mix(3.4, 1.30, smoothstep(-2.8, .9, q.y)) , q.y - 1.12 + .34 * x)); d = min(d, ell(vec2(x - 1.05 - .1 * q.y, q.y - .48), vec2(.98, .60))); d = min(d, max(abs(x - 1.62 - .22 * (q.y - .8)) - .20 * (1. - smoothstep(.7, 1.75, q.y)), abs(q.y - 1.1) - .65));
	vec2 h = vec2(x - .42 - .55 * smoothstep(2., 3.6, q.y) + .30 * smoothstep(3., 3.9, q.y), q.y); d = min(d, max(abs(h.x) - .17 * (1. - smoothstep(1.9, 3.9, q.y)), abs(q.y - 2.7) - 1.05)); d = min(d, max(abs(x - .05) - .10 * (1. - smoothstep(2.2, 3.1, q.y)), abs(q.y - 2.5) - .5));
	float a = smoothstep(.10, -.06, d); c = mix(c, vec3(.006, .003, .014) + vec3(.05, .02, .08) * s * smoothstep(-1., -3., q.y), a); c += vec3(.34, .12, .60) * smoothstep(.16, .0, abs(d)) * .35;
	vec2 e = vec2(x - .245, q.y - 1.62 - (x - .245) * .34); float o = max(open, .001); float y = length(e / vec2(.150, .058 * o)); c += vec3(1., .10, .03) * smoothstep(1.1, .75, y) * step(.02, open) * 1.3 + vec3(1., .75, .35) * smoothstep(.45, .1, y) * open; c += vec3(.85, .05, .02) * open * exp(-length(e) * 5.5) * .75;
	c *= smoothstep(8.4, 5., abs(p.x)); ALBEDO = c; }"
# гэрийн зураг: a -> b холилт, гал амилуулах, тооноор од, томруулах; reveal галаас тэлэх гэрэл; sky бүтэн одот тэнгэр
const PICT := "shader_type canvas_item; uniform sampler2D a: filter_linear, repeat_disable; uniform sampler2D b: filter_linear, repeat_disable; uniform float mixk = 0.; uniform float reveal = 1.; uniform float zoom = 1.; uniform vec2 cen = vec2(.5); uniform float star = 0.; uniform float sky = 0.; uniform float ar = 2.16; uniform float have = 0.; uniform vec2 fire = vec2(.533, .80); " + NOISE + "
vec3 stars(vec2 q){ vec3 c = mix(vec3(.020, .030, .085), vec3(.055, .075, .19), gn(q * 1.6 + 3.) * .8 + .2 * (1. - q.y)); float band = exp(-pow((q.y - .45 - .28 * (q.x - .9)) * 3.4, 2.)); c += vec3(.16, .14, .26) * band * (.35 + .9 * gn(q * 5. + 9.) * gn(q * 11.));
	for (int k = 0; k < 3; k++){ float z = 13. + float(k) * 15.; vec2 g = q * z; vec2 i = floor(g); vec2 r = vec2(gh(i + float(k) * 7.), gh(i.yx + 17. + float(k) * 3.)); float m = gh(i + 29.); float w = step(.66 - .22 * band, m); vec2 f = g - i - .25 - .5 * r; float tw = .65 + .35 * sin(TIME * (1. + 3. * r.x) + r.y * 40.); float d = length(f); c += mix(vec3(1., .92, .78), vec3(.78, .88, 1.), r.x) * w * tw * (smoothstep(.085, .02, d) * (.45 + .8 * m) + .06 * exp(-d * 7.)); } return c; }
void fragment(){ vec2 s = UV; float pa = 1280. / 720.; vec2 q = vec2(.5) + (s - .5) * (ar > pa ? vec2(1., pa / ar) : vec2(ar / pa, 1.)); q = cen + (q - .5) / zoom;
	vec2 fp = (q - fire) * vec2(pa, 1.); float up = clamp(-fp.y * 5., 0., 1.); float fm = exp(-dot(fp * vec2(1.25, .8) + vec2(0., .10), fp * vec2(1.25, .8) + vec2(0., .10)) * 46.) * up; vec2 qq = q + vec2((gn(vec2(q.x * 30., q.y * 16. + TIME * 3.2)) - .5) * .022, (gn(vec2(q.x * 22. + 5., q.y * 12. + TIME * 4.)) - .5) * .020) * fm;
	vec3 c = mix(texture(a, qq).rgb, texture(b, qq).rgb, mixk); float fl = .5 + .5 * sin(TIME * 7.3) * sin(TIME * 4.1 + 1.) + .25 * sin(TIME * 13.7); vec3 g = vec3(1., .62, .26) * exp(-length(fp) * 3.2); if (have < .5) c = vec3(.10, .05, .03) + g * .9; c *= .94 + .10 * fl * exp(-length(fp) * 1.8); c += g * .07 * fl;
	vec2 t = (q - vec2(.5145, .1125)) / vec2(.0880, .0265); float hole = smoothstep(1.06, .92, length(t)) * star; vec2 sq = (q - vec2(.5145, .1125)) * vec2(pa, 1.) * mix(9., 2.2, sky) + vec2(.9, .42); c = mix(c, stars(sq) * 1.25, hole); c = mix(c, stars(vec2(s.x * ar, s.y)), sky);
	float rv = smoothstep(reveal * 2.4 - .5, reveal * 2.4 - 1.1, length((s - vec2(.533, .78)) * vec2(ar, 1.))) ; c *= mix(rv, 1., step(.999, reveal)); c *= mix(1. - .35 * pow(length((s - .5) * 1.25), 3.), 1., sky); COLOR = vec4(c, 1.); }"
var D: Node
var on := false; var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var said := 0.0; var clock := 0.0; var card := 0.0
var stage := Node3D.new(); var boss: Node3D; var wall := MeshInstance3D.new(); var shade: ShaderMaterial; var pic := ColorRect.new(); var pict := ShaderMaterial.new(); var open := 0.0; var near := 0.0; var have := false
var turn := 0.0; var fogs: Array = []; var tex: Array = []

func _ready() -> void: visible = false; add_child(stage)
func _build() -> void:   # зөвхөн төгсгөлд хүрэхэд: эхлэхийг удаашруулахгүй
	if boss: return
	boss = Boss.new(); stage.add_child(boss); boss.rotation_degrees.y = 158.0; boss._uni("tint", Vector3(.58, .46, .92)); boss.scale = Vector3.ONE * 2.35 / Boss.SIZE; boss.play("kneel"); for i in 120: boss.step(1.0 / 60.0)   # энэ үзэгдлийн камер 2.35 хэмжээнд тааруулсан
	shade = D._mat(SHADOW); var q := QuadMesh.new(); q.size = Vector2(26, 14.6); wall.mesh = q; wall.material_override = shade; wall.position = Vector3(1.0, WY, -9.0); stage.add_child(wall)
	var g := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(40, 26); g.mesh = p; g.position = Vector3(0, 0, -2); g.material_override = D._mat("shader_type spatial; render_mode unshaded; " + NOISE + "varying vec3 w; void vertex(){ w = VERTEX; } void fragment(){ float n = gn(w.xz * 1.3) * .6 + gn(w.xz * 3.7) * .4; float r = length((w.xz - vec2(.6, -3.)) * vec2(.8, 1.)); ALBEDO = (vec3(.030, .016, .055) + vec3(.13, .05, .21) * exp(-r * .30)) * (.6 + .8 * n) * smoothstep(11., 5., length(w.xz * vec2(.9, 1.))); }"); stage.add_child(g)
	var fm: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded, depth_draw_never; " + NOISE + "varying float id; void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; id = o.x * 3.7 + o.z; o.x += sin(TIME * .17 + id) * .8; vec4 e = VIEW_MATRIX * vec4(o, 1.); POSITION = PROJECTION_MATRIX * (e + vec4(VERTEX.xy, 0., 0.)); } void fragment(){ vec2 p = UV * 2. - 1.; float n = gn(vec2(UV.x * 3. + id + TIME * .12, UV.y * 2.2 - TIME * .04)) * .65 + gn(vec2(UV.x * 7. - TIME * .1, UV.y * 5. + id)) * .35; ALBEDO = vec3(.10, .045, .17); ALPHA = .75 * smoothstep(1., .1, length(p)) * smoothstep(.25, .75, n); }"); var fq := QuadMesh.new(); fq.size = Vector2(7.5, 2.0)
	for o in [Vector3(-3.4, .45, 1.2), Vector3(3.2, .4, .8), Vector3(0.6, .5, -3.4), Vector3(-2.2, .6, -4.0), Vector3(4.4, .6, -3.6), Vector3(-.4, .25, 2.4)]: var f := MeshInstance3D.new(); f.mesh = fq; f.material_override = fm; f.position = o; stage.add_child(f)
	for i in 3:
		var f := FileAccess.open("res://env/ger%d.bin" % (i + 1), FileAccess.READ); if f == null: continue
		var im := Image.new(); if im.load_webp_from_buffer(f.get_buffer(f.get_length())) == OK: im.convert(Image.FORMAT_RGBA8); tex.append(ImageTexture.create_from_image(im))   # iPhone: mipmap-гүй, RGBA
	have = tex.size() == 3; pict.shader = Shader.new(); pict.shader.code = PICT; pic.material = pict; pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic.show_behind_parent = true; pic.visible = false; D.ui.add_child(pic)
	if have: pict.set_shader_parameter("a", tex[0]); pict.set_shader_parameter("b", tex[0])
	pict.set_shader_parameter("have", 1.0 if have else 0.0)
func start() -> void:
	_build(); play = LINES.filter(func(q): return q.size() < 5 or q[4] == D.flee.spared); boss.notch(D.flee.spared == 0); on = true; D.duu.song = "none"; visible = true; line = -1; open = 0.0; near = 0.0; card = 0.0; D.field.visible = false; D.foes.visible = false; D.hero.visible = false; D.munkh.visible = false; D.tseej.visible = false; D.hongor.visible = false; D.road.visible = false; D.trail.visible = false; D.power.visible = false; for w in D.bag.lying: w[1].visible = false
	D.env.background_color = Color(0.004, 0.002, 0.010); boss.play("kneel"); boss.t = 2.0; next()
func finish() -> void:
	on = false; D.duu.song = ""; visible = false; line = -1; pic.visible = false; D.field.visible = true; D.foes.visible = true; D.hero.visible = true; D.munkh.visible = true; D.tseej.visible = true; D.hongor.visible = true; D.road.visible = true; D.trail.visible = true; D.power.visible = true; for w in D.bag.lying: w[1].visible = true
	D.env.background_color = D.field.sky(); D.road.home(); D.bag.say("", "Нэгдүгээр бүлэг төгслөө"); D.ui.queue_redraw(); D.save.now()
var play: Array = []
func L() -> Array: return play[line]
func next() -> void:
	line += 1; t = 0.0; said = 0.0; var l := L(); if l[2] in SOUND: var q: Array = SOUND[l[2]]; if l[1] == "": D.duu.play(q[0], q[1], q[2], q[3])
	if l[2] == "club": boss.play("guard"); D.duu.play("growl", .5, .6, .3)
	elif boss.act == "guard" and l[2] == "wake": boss.play("kneel"); boss.t = 2.0
	if l[2] == "ember": D.duu.song = "tuulch"
	elif l[2] == "toono": D.duu.song = "end"
	full = l[1] == ""; rows = D.munkh._wrap(l[1]); boss.hush(); if l[0] == "b": boss.speak(l[1])
	pic.visible = l[2] in ["ember", "ger", "toono", "card"]; stage.visible = not pic.visible
	if l[2] in ["toono", "card"] and have: pict.set_shader_parameter("a", tex[1]); pict.set_shader_parameter("b", tex[2])
	elif have: pict.set_shader_parameter("a", tex[0]); pict.set_shader_parameter("b", tex[0])
	D.ui.queue_redraw()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo: tap(D.munkh.skip_box().get_center() if ev.keycode == KEY_ESCAPE else button().get_center())
func tap(p: Vector2) -> void:
	if L()[2] == "card":
		if card > 5.2 and button().grow(14 * D.u()).has_point(p): finish()
		return
	if D.munkh.skip_box().grow(8 * D.u()).has_point(p): line = play.size() - 2; next(); return
	if L()[1] == "" or t < 0.25: return
	if not full: full = true; boss.hush()
	else: next()
func button() -> Rect2: var k: float = D.u(); return Rect2(D.size.x / 2 - 98 * k, D.size.y - 78 * k, 196 * k, 46 * k)
func act(d: float) -> void:
	t += d; clock += d; var l := L(); said += d * (18.0 if l[0] != "k" else 13.0); if not full and said >= l[1].length(): full = true
	if l[1] == "" and t > l[3]: next(); l = L()
	var how: String = l[2]
	if stage.visible:
		if how == "wake" or how == "void": open = move_toward(open, 1.0, d * (0.9 if t > .7 or open > 0.0 else 0.0))
		near = lerpf(near, 1.0 if how == "wake" and l[0] == "k" or how == "void" else (0.35 if how == "wake" else 0.0), 1.0 - exp(-d * 1.6)); shade.set_shader_parameter("open", open); shade.set_shader_parameter("near", near)
		if how == "fear": boss.position.x = .012 * sin(clock * 46.0); boss.clock += d * 2.0
		else: boss.position.x = 0.0
		boss.step(d); _camera(d, how, l[0])
	else: _picture(how)
	D.ui.queue_redraw()
func _camera(d: float, how: String, who: String) -> void:
	# өргөн: мангасын араас, эзэн нь урд нь; мангас ярихад нүүр талаас; эзэн ярихад нүд рүү
	var A := Vector3(.55, 2.35, -1.2); var f := 11.0; var r := -13.0; var up := -2.0; var k := 1.0 - exp(-d * 2.2)
	if how == "club": A = Vector3(-.10, .86, 0); f = 4.7; r = 118.0; up = 6.0
	elif who == "b" or how == "fear": A = Vector3(-.10, 1.02, 0); f = 5.4; r = 128.0; up = 1.0
	elif who == "k" or how == "void": A = Vector3(.9, 4.0, -5.0); f = 11.5; r = -4.0; up = -6.0
	if absf(r - turn) > 60.0 or line == 0 and t < .05: turn = r; aim = A; far = f; lift = up
	aim = aim.lerp(A, k); far = lerpf(far, f, k); turn = lerpf(turn, r, k); lift = lerpf(lift, up, k); var z := Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); var c: Camera3D = D.cam; c.fov = D.FOV; c.position = aim + z.z * far; c.position.y = maxf(c.position.y, .2); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z
	wall.position = Vector3(1.0, WY, -9.0) if turn < 60.0 else Vector3(2.0, WY, 9.0); wall.rotation.y = 0.0 if turn < 60.0 else PI   # мангасын нүүр талаас харахад ард нь хоосон харанхуй
	shade.set_shader_parameter("open", open if turn < 60.0 and how != "void" else 0.0)
var aim := Vector3.ZERO; var far := 11.0; var lift := 0.0
func _picture(how: String) -> void:
	pic.size = D.size; pict.set_shader_parameter("ar", D.size.x / D.size.y); var z := 1.0; var rv := 1.0; var mx := 0.0; var star := 0.0; var sky := 0.0; var cen := Vector2(.505, .565); var pa := 1280.0 / 720.0; var ar: float = D.size.x / D.size.y; var hf := (Vector2(1, pa / ar) if ar > pa else Vector2(ar / pa, 1)) * .5
	match how:
		"ember": rv = smoothstep(0.9, 3.4, t); z = 1.10
		"ger": z = 1.10 - .04 * smoothstep(0.0, 9.0, clock - was)
		"toono": mx = smoothstep(1.0, 2.6, t); star = smoothstep(1.4, 3.0, t); var g := smoothstep(2.8, 7.3, t); z = 1.10 + 15.0 * pow(g, 2.6); cen = cen.lerp(Vector2(.5145, .1125), smoothstep(0.0, .5, g)); sky = smoothstep(.72, .96, g); rv = 1.0
		"card": mx = 1.0; star = 1.0; sky = 1.0; card += get_process_delta_time()
	if how == "ember": was = clock
	for w in [["zoom", z], ["reveal", rv], ["mixk", mx], ["star", star], ["sky", sky], ["cen", cen.clamp(hf / z, Vector2.ONE - hf / z)]]: pict.set_shader_parameter(w[0], w[1])
var was := 0.0

func draw(ui: Control) -> void:
	var k: float = D.u(); var S: Vector2 = D.size; var l := L(); var how: String = l[2]
	if line == 0: ui.draw_rect(Rect2(Vector2.ZERO, S), Color(0, 0, 0, 1.0 - smoothstep(0.1, 1.4, t)))
	if how == "void":   # бүх юм харлаж, зөвхөн улаан нүд үлдэнэ
		var a := smoothstep(0.0, 1.5, t) if l[1] == "" else 1.0; ui.draw_rect(Rect2(Vector2.ZERO, S), Color(0, 0, 0, a)); var m := smoothstep(0.0, 1.5, t) if l[1] == "" else 1.0; var W: Array = _seen_eyes(); _eyes(ui, (W[0] as Vector2).lerp(Vector2(S.x / 2, S.y * .40), m), lerpf(W[1], 1.0, m), 1.0)
	if how == "ember": var f := smoothstep(0.0, 1.5, t); _eyes(ui, Vector2(S.x / 2, S.y * .40).lerp(Vector2(S.x * .533, S.y * .80), f * f * (3.0 - 2.0 * f)), 1.0 - .8 * f, 1.0 - smoothstep(1.3, 2.4, t))
	if how == "card": _card(ui, k, S); return
	var N: Node3D = D.munkh; var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Алгасах", s.get_center(), 14); if l[1] == "": return
	D.road.box(ui, TAG[l[0]], l[0] in ["b", "u"], rows, l[1].length() if full else int(said), full, t)
func _seen_eyes() -> Array:   # зурган дээрх нүдний дэлгэцийн байр, хэмжээ
	var g := 1.0 + near * .22; var y := (1.62 * g + .35 + near * .35) * 14.6 / 9.0; var x := .245 * g * 26.0 / 16.0; var a: Vector2 = D.at(wall.position + Vector3(-x, y, 0)); var b: Vector2 = D.at(wall.position + Vector3(x, y, 0)); return [(a + b) / 2, a.distance_to(b) / (92.0 * D.u())]
func _eyes(ui: Control, p: Vector2, z: float, a: float) -> void:
	var k: float = D.u() * z; if a <= 0.0: return
	for s in [-1.0, 1.0]:
		var c := p + Vector2(s * 46.0 * k, 0); for i in 5: ui.draw_circle(c, (46.0 - i * 8.0) * k, Color(1.0, .10, .03, .055 * a))
		var P := PackedVector2Array(); for i in 20: var w := i * TAU / 20.0; var e := Vector2(cos(w) * 27.0, sin(w) * 8.5 * (1.0 - .35 * absf(cos(w)))); P.append(c + e.rotated(-s * .30) * k)
		ui.draw_colored_polygon(P, Color(1.0, .16, .05, a)); var Q := PackedVector2Array(); for q in P: Q.append(c + (q - c) * .45)
		ui.draw_colored_polygon(Q, Color(1.0, .78, .40, a))
func _card(ui: Control, k: float, S: Vector2) -> void:
	var a := smoothstep(0.3, 1.5, card) * (1.0 - smoothstep(3.4, 4.2, card)); if a > 0.0: _fit_text(ui, END[0], Vector2(S.x / 2, S.y * .46), 25, Color(1, .97, .88, a), S.x - 90 * k)
	var b := smoothstep(4.2, 5.4, card); if b <= 0.0: return
	var y := S.y * .36 - (1.0 - b) * 14 * k; _fit_text(ui, END[1], Vector2(S.x / 2, y), 42, Color(YELLOW, b), S.x - 80 * k); _fit_text(ui, END[2], Vector2(S.x / 2, y + 56 * k), 42, Color(YELLOW, b), S.x - 80 * k)
	var w := 150.0 * k * b; ui.draw_line(Vector2(S.x / 2 - w, y + 96 * k), Vector2(S.x / 2 + w, y + 96 * k), Color(YELLOW, .8 * b), 2 * k, true); for s in [-1.0, 1.0]: ui.draw_circle(Vector2(S.x / 2 + s * w, y + 96 * k), 3.5 * k, Color(YELLOW, b))
	ui.draw_colored_polygon(PackedVector2Array([Vector2(S.x / 2, y + 88 * k), Vector2(S.x / 2 + 6 * k, y + 96 * k), Vector2(S.x / 2, y + 104 * k), Vector2(S.x / 2 - 6 * k, y + 96 * k)]), Color(YELLOW, b))
	_fit_text(ui, CREDIT, Vector2(S.x / 2, y + 150 * k), 14, Color(.86, .82, .74, b * .9), S.x - 80 * k)
	D._text("Нууц %d/1" % (1 if D.nuuts.state == "done" else 0), Vector2(S.x / 2, y + 124 * k), 17, Color(1, .97, .88, b * .9))
	if card > 5.2: var r := button(); D.munkh._box(ui, r, Color(0.42, 0.10, 0.10, .95), YELLOW, 2.5, 22); D._text("Үргэлжлүүлэх", r.get_center(), 19)
func _fit_text(ui: Control, s: String, p: Vector2, z: float, c: Color, wide: float) -> void: var w: float = D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * D.u())).x; D._text(s, p, z * minf(1.0, wide / w), c)
