# Бүлгийн төгсгөл (docs/ZOHIOL.txt, 7): ясан сэнтий дээрээ суугаа хар хүчний эзний (ezen.gd, аварга хав хар сүүдэр) хөлд сөгдсөн Урт цагаан мангас, эзний хүйтэн нүд галын цог болж туульчийн гэрт (зураг) буцна, тооно нээгдэж одод, төгсгөлийн бичиг. D = demo.gd
# Туульчийн зураг эзний киноноос (jangar/ehlel/web/togsgol_1..3.webp): repo-д байхгүй, tools/web.sh env/ger1..3.bin болгож хуулна. Байхгүй бол галын гэрэлтэй хоосон дэвсгэр гарна.
# Мөр: [хэн: b мангас, k хар хүчний эзэн, c хүүхэд, u туульч, "" чимээгүй; бичвэр; зураглал: dark, void, ember, ger, toono, card; чимээгүй мөрийн хугацаа]
extends Node3D
const Boss := preload("res://foe_boss.gd")
const Yaria := preload("res://yaria.gd")
const Ezen := preload("res://ezen.gd")
const LORD := Vector3(.55, 0, -18.0)    # эзний сэнтийн байр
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
const SAY := {   # хэлсэн үг (yaria.gd) -> [дууны урт (сек), [хадмал хэзээ гарах, хадмал], ...], kino.gd-ийн адил
	"Ойн сахиул чөлөөлөгдчихлөө, эзэн минь. Нэг залуу… намайг ч бас ялсан.": [5.15, [0.0, "Ойн сахиул чөлөөлөгдчихлөө, эзэн минь."], [2.75, "Нэг залуу… намайг ч бас ялсан."]],
	"Намайг цохиж чадах байсан юм. Гэтэл… өршөөчихсөн.": [4.18, [0.0, "Намайг цохиж чадах байсан юм."], [2.28, "Гэтэл… өршөөчихсөн."]],
	"Гарт нь… тэр сэлэм байсан.": [2.38], "Тэр хүүг би өөрөө иднэ. Өөрөө!": [3.0], "Ямар… сэлэм?": [2.27], "Сэрэхээс нь өмнө ол.": [1.88], "Тэгээд, тэгээд яасан бэ? Ээжийг нь олсон уу?": [2.77], "Ээ, тэгвэл бид хэзээ ч мэдэхгүй юм уу?": [3.37],
	"Тэгэхээр тэр хүүхэд амьд үлджээ. Хүч нь хараахан сэрээгүй.": [4.75, [0.0, "Тэгэхээр тэр хүүхэд амьд үлджээ."], [2.95, "Хүч нь хараахан сэрээгүй."]],
	"Жангарын бүх бүлгийг хайлсан туульчийн нас богиносдог гэдэг юм аа.": [4.49, [0.0, "Жангарын бүх бүлгийг хайлсан"], [1.95, "туульчийн нас богиносдог гэдэг юм аа."]],
	"Мэднэ ээ, мэднэ. Өнөөдрийн бүлэг дууслаа. Дараагийнхыг нь өөр нэг шөнө…": [5.85, [0.0, "Мэднэ ээ, мэднэ."], [1.65, "Өнөөдрийн бүлэг дууслаа."], [3.60, "Дараагийнхыг нь өөр нэг шөнө…"]]}
const TAIL := {"b": .55, "k": .95, "c": .45, "u": .70}   # мөрийн дараах амьсгаа
const END := ["«Энэ бол Жангарын жинхэнэ аяллын эхлэл байлаа…»", "НЭГДҮГЭЭР БҮЛЭГ", "ТӨГСӨВ"]
const CREDIT := "Дуу, хөгжим: ElevenLabs (Eleven Music)"
const NOISE := "float gh(vec2 q){ q = mod(q, 64.); return fract(sin(dot(q, vec2(12.71, 31.17))) * 437.585); } float gn(vec2 q){ vec2 i = floor(q); vec2 f = q - i; f = f * f * (3. - 2. * f); return mix(mix(gh(i), gh(i + vec2(1., 0.)), f.x), mix(gh(i + vec2(0., 1.)), gh(i + vec2(1.)), f.x), f.y); } "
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
var on := false; var line := -1; var t := 0.0; var full := false; var said := 0.0; var clock := 0.0; var card := 0.0
var stage := Node3D.new(); var boss: Node3D; var lord: Node3D; var pic := ColorRect.new(); var pict := ShaderMaterial.new(); var open := 0.0; var near := 0.0; var have := false
var floor_: MeshInstance3D; var shot := ""; var eye := Vector3.ZERO; var spot := Vector3.ZERO; var lens := 24.0
var turn := 0.0; var fogs: Array = []; var tex: Array = []

func _ready() -> void: visible = false; add_child(stage)
func _build() -> void:   # зөвхөн төгсгөлд хүрэхэд: эхлэхийг удаашруулахгүй
	if boss: return
	boss = Boss.new(); stage.add_child(boss); boss.rotation_degrees.y = 158.0; boss._uni("tint", Vector3(.58, .46, .92)); boss.scale = Vector3.ONE * 2.35 / Boss.SIZE; boss.play("kneel"); for i in 120: boss.step(1.0 / 60.0)   # энэ үзэгдлийн камер 2.35 хэмжээнд тааруулсан
	lord = Ezen.new(); lord.position = LORD; stage.add_child(lord)
	var g := MeshInstance3D.new(); var p := PlaneMesh.new(); p.size = Vector2(70, 56); g.mesh = p; g.position = Vector3(0, 0, -8); floor_ = g; g.material_override = D._mat("shader_type spatial; render_mode unshaded; uniform float lit = 0.; " + NOISE + "varying vec3 w; void vertex(){ w = VERTEX; } void fragment(){ vec2 q = w.xz; float n = gn(q * .9) * .55 + gn(q * 2.7) * .30 + gn(q * 7.) * .15; float cr = smoothstep(.055, .0, abs(gn(q * .8 + 9.) - .5)) * .7 + smoothstep(.05, .0, abs(gn(q * 2.1 + 31.) - .5)) * .4; float r = length((q - vec2(.55, -7.)) * vec2(.8, 1.)); vec3 c = (vec3(.022, .012, .045) + vec3(.120, .060, .250) * exp(-r * .17) * lit) * (.45 + 1. * n); c += vec3(.16, .12, .30) * smoothstep(.62, .80, n) * exp(-r * .13) * (.25 + .75 * lit) * .55; ALBEDO = c * (1. - .55 * cr) * smoothstep(34., 16., length((q + vec2(0., 8.)) * vec2(.95, 1.)));}"); stage.add_child(g)
	var fm: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded, depth_draw_never; " + NOISE + "varying float id; void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; id = o.x * 3.7 + o.z; o.x += sin(TIME * .17 + id) * .8; vec4 e = VIEW_MATRIX * vec4(o, 1.); POSITION = PROJECTION_MATRIX * (e + vec4(VERTEX.xy, 0., 0.)); } void fragment(){ vec2 p = UV * 2. - 1.; float n = gn(vec2(UV.x * 3. + id + TIME * .12, UV.y * 2.2 - TIME * .04)) * .65 + gn(vec2(UV.x * 7. - TIME * .1, UV.y * 5. + id)) * .35; ALBEDO = vec3(.10, .045, .17); ALPHA = .75 * smoothstep(1., .1, length(p)) * smoothstep(.25, .75, n); }"); var fq := QuadMesh.new(); fq.size = Vector2(7.5, 2.0)
	for o in [Vector3(-3.4, .45, 1.2), Vector3(3.2, .4, .8), Vector3(0.6, .5, -3.4), Vector3(-2.2, .6, -4.0), Vector3(4.4, .6, -3.6), Vector3(-.4, .25, 2.4)]: var f := MeshInstance3D.new(); f.mesh = fq; f.material_override = fm; f.position = o; stage.add_child(f)
	for i in 3:
		var f := FileAccess.open("res://env/ger%d.bin" % (i + 1), FileAccess.READ); if f == null: continue
		var im := Image.new(); if im.load_webp_from_buffer(f.get_buffer(f.get_length())) == OK: im.convert(Image.FORMAT_RGBA8); tex.append(ImageTexture.create_from_image(im))   # iPhone: mipmap-гүй, RGBA
	have = tex.size() == 3; pict.shader = Shader.new(); pict.shader.code = PICT; pic.material = pict; pic.mouse_filter = Control.MOUSE_FILTER_IGNORE; pic.show_behind_parent = true; pic.visible = false; D.ui.add_child(pic)
	if have: pict.set_shader_parameter("a", tex[0]); pict.set_shader_parameter("b", tex[0])
	pict.set_shader_parameter("have", 1.0 if have else 0.0)
func start() -> void:
	_build(); play = Yaria.fix(LINES.filter(func(q): return q.size() < 5 or q[4] == D.flee.spared)); boss.notch(D.flee.spared == 0); ask = play.find(play.filter(func(q): return q[0] == "k")[0]); on = true; D.duu.song = "none"; visible = true; line = -1; open = 0.0; near = 0.0; card = 0.0; lord.fresh(); shot = ""; D.field.visible = false; D.foes.visible = false; D.hero.visible = false; D.munkh.visible = false; D.tseej.visible = false; D.hongor.visible = false; D.signs.visible = false; D.road.visible = false; D.trail.visible = false; D.power.visible = false; for w in D.bag.lying: w[1].visible = false
	D.env.background_color = Color(0.004, 0.002, 0.010); boss.play("kneel"); boss.t = 2.0; next()
func finish() -> void:
	on = false; D.duu.song = ""; visible = false; D.cam.fov = D.FOV; line = -1; pic.visible = false; D.field.visible = true; D.foes.visible = true; D.hero.visible = true; D.munkh.visible = true; D.tseej.visible = true; D.hongor.visible = true; D.signs.visible = true; D.road.visible = true; D.trail.visible = true; D.power.visible = true; for w in D.bag.lying: w[1].visible = true
	D.env.background_color = D.field.sky(); D.road.home(); D.bag.say("", "Нэгдүгээр бүлэг төгслөө"); D.ui.queue_redraw(); D.save.now()
var play: Array = []; var hurry := false; var ask := 99   # ask: эзний эхний мөр («Ямар сэлэм?»), дараагийнх дээр нь урагш тонгойно
func L() -> Array: return play[line]
func next() -> void:
	line += 1; t = 0.0; said = 0.0; hurry = false; var l := L(); if l[2] in SOUND: var q: Array = SOUND[l[2]]; if l[1] == "": D.duu.play(q[0], q[1], q[2], q[3])
	if l[2] == "club": boss.play("guard"); D.duu.play("growl", .5, .6, .3)
	elif boss.act == "guard" and l[2] == "wake": boss.play("kneel"); boss.t = 2.0
	if l[2] == "ember": D.duu.song = "tuulch"
	elif l[2] == "toono": D.duu.song = "end"
	full = l[1] == ""; boss.hush(); if l[0] == "b": boss.speak(l[1])
	pic.visible = l[2] in ["ember", "ger", "toono", "card"]; stage.visible = not pic.visible
	if l[2] in ["toono", "card"] and have: pict.set_shader_parameter("a", tex[1]); pict.set_shader_parameter("b", tex[2])
	elif have: pict.set_shader_parameter("a", tex[0]); pict.set_shader_parameter("b", tex[0])
	D.ui.queue_redraw()
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch and ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo: tap(button().get_center())
func tap(p: Vector2) -> void:
	if L()[2] == "card":
		if card > 5.2 and button().grow(14 * D.u()).has_point(p): finish()
		return
	if t > .25: next()   # кино: товчгүй, дарвал дараагийн мөр
func dur() -> float: var l := L(); return l[3] if l[1] == "" else float(SAY.get(l[1], [l[1].length() / 13.0])[0]) + TAIL[l[0]]
func button() -> Rect2: var k: float = D.u(); return Rect2(D.size.x / 2 - 98 * k, D.size.y - 78 * k, 196 * k, 46 * k)
func act(d: float) -> void:
	t += d; clock += d; var l := L(); said += d * (18.0 if l[0] != "k" else 13.0); if not full and said >= l[1].length(): full = true
	if t > dur(): next(); l = L()
	var how: String = l[2]
	if stage.visible:
		if how == "wake" or how == "void": open = move_toward(open, 1.0, d * (0.9 if t > .7 or open > 0.0 else 0.0))
		near = 1.0 if how == "wake" and l[0] == "k" or how == "void" else (0.35 if how == "wake" else 0.0); var A: Dictionary = lord.aim; lord.open = open * open * (3.0 - 2.0 * open) if how != "void" else 0.0;   # void: нүдийг draw() зурна
		A.wake = 1.0 if open > .05 else 0.0; A.lit = 1.0 if open > .05 or how == "fear" else .30; A.grip = 1.0 if near > .9 else 0.0; A.lean = 1.0 if near > .9 and line > ask else 0.0; lord.step(d); floor_.material_override.set_shader_parameter("lit", lord.lit)
		if how == "fear": boss.position.x = .012 * sin(clock * 46.0); boss.clock += d * 2.0
		else: boss.position.x = 0.0
		boss.step(d); _camera(d, how, l[0])
	else: _picture(how)
	D.ui.queue_redraw()
func _camera(d: float, how: String, who: String) -> void:
	# мангасын царай, шийдэм (орбит); үлдсэн нь газраас өөд харсан хоёр өргөн зураг: lord бүхэлдээ, face эзний толгой, мөр, хоёр гар
	var c: Camera3D = D.cam; var z: Basis; var n := "lord"; c.far = maxf(c.far, 90.0)
	if how == "club" or who == "b" or how == "fear":
		n = "club" if how == "club" else "b"; var W: Array = [Vector3(-.10, .86, 0), 4.7, 118.0, 6.0] if n == "club" else [Vector3(-.10, 1.02, 0), 5.4, 128.0, 1.0]; var k := 1.0 - exp(-d * 2.2) if shot in ["b", "club"] else 1.0
		aim = aim.lerp(W[0], k); far = lerpf(far, W[1], k); turn = lerpf(turn, W[2], k); lift = lerpf(lift, W[3], k); shot = n; z = Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); c.fov = D.FOV; c.position = aim + z.z * far; c.position.y = maxf(c.position.y, .2)
	else:
		if who == "k" or how == "void": n = "face" if line <= ask else "lean"
		var W: Array = {"lord": [Vector3(1.9, .80, 11.0), LORD + Vector3(-.35, 7.7, 0), 39.0], "face": [Vector3(1.6, 1.3, -1.6), LORD + Vector3(0, 8.9, .8), 42.0], "lean": [Vector3(1.2, 1.7, -3.4), LORD + Vector3(0, 9.3, 1.0), 39.0]}[n]; var go: Vector3 = W[0]
		if n == "lord": go += Vector3(0, 0, -.45 * t); if line == 0: go += Vector3(0, .5 * (1.0 - smoothstep(0.0, 3.0, t)), 0)
		else: go += (W[1] - W[0]).normalized() * .16 * minf(t, 9.0)
		var k := 1.0 - exp(-d * 1.5) if shot in ["face", "lean"] and n in ["face", "lean"] else 1.0; eye = eye.lerp(go, k); spot = spot.lerp(W[1], k); lens = lerpf(lens, W[2], k); shot = n; var j := .035 * smoothstep(0.0, .25, open) * (1.0 - smoothstep(.5, 1.0, open)); c.fov = lens; c.position = eye + Vector3(sin(clock * 61.0), sin(clock * 83.0), 0) * j; z = Basis.looking_at(spot - c.position, Vector3.UP)
	c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z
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
	if how == "void":   # бүх юм харлаж, зөвхөн хүйтэн нүд үлдэнэ
		var a := smoothstep(0.0, 1.5, t) if l[1] == "" else 1.0; ui.draw_rect(Rect2(Vector2.ZERO, S), Color(0, 0, 0, a)); var m := smoothstep(0.0, 1.5, t) if l[1] == "" else 1.0; var W: Array = _seen_eyes(); _eyes(ui, (W[0] as Vector2).lerp(Vector2(S.x / 2, S.y * .40), m), lerpf(W[1], 1.0, m), 1.0, 0.0)
	if how == "ember": var f := smoothstep(0.0, 1.5, t); _eyes(ui, Vector2(S.x / 2, S.y * .40).lerp(Vector2(S.x * .533, S.y * .80), f * f * (3.0 - 2.0 * f)), 1.0 - .8 * f, 1.0 - smoothstep(1.3, 2.4, t), smoothstep(.25, 1.2, t))
	if how == "card": D.kino.film(ui, maxf(0.0, 1.0 - card * 1.6), ""); _card(ui, k, S); return
	var z := ""; if l[1] != "":
		var q: Array = SAY.get(l[1], [0.0]); z = l[1]; for i in range(1, q.size()): if t >= q[i][0]: z = q[i][1]
		if q[0] > 0.0 and t > q[0] + .45: z = ""
	D.kino.film(ui, 1.0, z)
func _seen_eyes() -> Array:   # зурган дээрх нүдний дэлгэцийн байр, хэмжээ
	var P: Array = lord.seen(); var a: Vector2 = D.at(P[0]); var b: Vector2 = D.at(P[1]); return [(a + b) / 2, a.distance_to(b) / (92.0 * D.u())]
func _eyes(ui: Control, p: Vector2, z: float, a: float, hot: float) -> void:   # hot 0: эзний хүйтэн цайвар нүд, 1: голомтын улаан цог
	var k: float = D.u() * z; if a <= 0.0: return
	var G := Color(.42, .28, 1.0).lerp(Color(1.0, .22, .04), hot); var M := Color(.72, .64, 1.0).lerp(Color(1.0, .30, .06), hot); var C := Color(.97, .95, 1.0).lerp(Color(1.0, .82, .44), hot)
	for s in [-1.0, 1.0]:
		var c := p + Vector2(s * 46.0 * k, 0); for i in 16: ui.draw_set_transform(c, 0.0, Vector2(1.0, .62)); ui.draw_circle(Vector2.ZERO, (64.0 - i * 3.6) * k, Color(G, .020 * a), true, -1.0, true)
		ui.draw_set_transform(Vector2.ZERO)
		var P := PackedVector2Array(); for i in 28: var w := i * TAU / 28.0; var e := Vector2(cos(w) * 29.0, sin(w) * (7.6 if sin(w) > 0.0 else 5.2) * (1.0 - .55 * cos(w) * cos(w))); P.append(c + e.rotated(-s * .20) * k)
		ui.draw_colored_polygon(P, Color(M, a)); var Q := PackedVector2Array(); for q in P: Q.append(c + (q - c) * .72)
		ui.draw_colored_polygon(Q, Color(C, a))
func _card(ui: Control, k: float, S: Vector2) -> void:
	var a := smoothstep(0.3, 1.5, card) * (1.0 - smoothstep(3.4, 4.2, card)); if a > 0.0: _fit_text(ui, END[0], Vector2(S.x / 2, S.y * .46), 25, Color(1, .97, .88, a), S.x - 90 * k)
	var b := smoothstep(4.2, 5.4, card); if b <= 0.0: return
	var y := S.y * .36 - (1.0 - b) * 14 * k; _fit_text(ui, END[1], Vector2(S.x / 2, y), 42, Color(YELLOW, b), S.x - 80 * k); _fit_text(ui, END[2], Vector2(S.x / 2, y + 56 * k), 42, Color(YELLOW, b), S.x - 80 * k)
	var w := 150.0 * k * b; ui.draw_line(Vector2(S.x / 2 - w, y + 96 * k), Vector2(S.x / 2 + w, y + 96 * k), Color(YELLOW, .8 * b), 2 * k, true); for s in [-1.0, 1.0]: ui.draw_circle(Vector2(S.x / 2 + s * w, y + 96 * k), 3.5 * k, Color(YELLOW, b))
	ui.draw_colored_polygon(PackedVector2Array([Vector2(S.x / 2, y + 88 * k), Vector2(S.x / 2 + 6 * k, y + 96 * k), Vector2(S.x / 2, y + 104 * k), Vector2(S.x / 2 - 6 * k, y + 96 * k)]), Color(YELLOW, b))
	_fit_text(ui, CREDIT, Vector2(S.x / 2, y + 150 * k), 14, Color(.86, .82, .74, b * .9), S.x - 80 * k)
	D._text("Нууц %d/1" % (1 if D.nuuts.state == "done" else 0), Vector2(S.x / 2, y + 124 * k), 17, Color(1, .97, .88, b * .9))
	if card > 5.2: var r := button(); D.uge.pill(ui, r, "Үргэлжлүүлэх", false, 19)
func _fit_text(ui: Control, s: String, p: Vector2, z: float, c: Color, wide: float) -> void: var w: float = D.font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * D.u())).x; D._text(s, p, z * minf(1.0, wide / w), c)
