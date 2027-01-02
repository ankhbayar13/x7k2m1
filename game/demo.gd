# Утсан дээр турших тоглоом: хэсэх (дээрээс), авирах, мангаст хүрэхэд хар манан хагарч хажуугаас тулалдах.
# Дүр d3/jangar3d.gd, талбай field.gd, тулааны талбар arena.gd, дайсан foes.gd, foe_*.gd.
# Утас босоо байвал зургийг өөрөө 90 хэм эргүүлнэ (зарим апп дэлгэц эргүүлдэггүй).
extends Node3D
const J := preload("res://d3/jangar3d.gd")
const Field := preload("res://field.gd")
const Arena := preload("res://arena.gd")
const Foes := preload("res://foes.gd")
const Tovch := preload("res://tovch.gd")
const Grafik := preload("res://grafik.gd")
const Bag := preload("res://bag.gd")
const Munkh := preload("res://munkh.gd")
const Sling := preload("res://sling.gd")
const Flee := preload("res://flee.gd")
const Saga := preload("res://saga.gd")
const Tseej := preload("res://tseej.gd")
const Hongor := preload("res://hongor.gd")
const Quest := preload("res://quest.gd")
const Power := preload("res://power.gd")
const Road := preload("res://road.gd")
const Signs := preload("res://signs.gd")
const Davaa := preload("res://davaa.gd")
const Coda := preload("res://coda.gd")
const Tul3 := preload("res://tul3.gd")
const Save := preload("res://save.gd")
const Menu := preload("res://menu.gd")
const Duu := preload("res://duu.gd")
const Suuder := preload("res://suuder.gd")
const Toos := preload("res://toos.gd")
const Zaavar := preload("res://zaavar.gd")
const Ehlel := preload("res://ehlel.gd")
# дэлгэцийн дээд талын тохируулга: [нэр, бага, их, алхам, бичих хэлбэр]
const KNOB := {"tilt": ["Камерын өнцөг", 15.0, 80.0, 1.0, "%d°"], "dist": ["Камерын зай", 3.0, 10.0, 0.1, "%.1f"]}
const FOV := 24.0
const YELLOW := Color(1.0, 0.85, 0.47)
const GRAV := 9.6
const JUMP := 3.7             # 0.7 биеийн өндөр
const FLIP := 4.00              # эргэж давах үсрэлт арай өндөр
const SHEATH := 10.0          # ингэж удаан цохихгүй бол сэлмээ хийнэ
# товч дарах бүрд дараалах 5 цохилт: ташуу буулгах, доороос өргөх, хатгах, эргэх, үсэрч буулгах
const CHAIN := ["hit1", "hit2", "stab", "spin", "smash"]
const DMG := {"draw": 9, "hit1": 8, "hit2": 9, "stab": 10, "spin": 12, "smash": 19}   # **түр**; 5 цохилтын секундын хор хуучин 3 цохилтынхтай ойролцоо
# at онох үе (үйлдлийн хувиар), go урагш давших үе, dash хурд, push мангасыг түлхэх, stop зогсолт (сек), punch камер, force 0..2 мангасын хариу, side түлхэх тал, cut дэлгэц дээрх зүг, far нэмэлт хүрэх зай
const STRIKE := {
	"draw": {"at": [0.32, 0.58], "go": [0.20, 0.32, 0.50, 0.66], "dash": 0.9, "push": 1.8, "stop": 0.055, "punch": 0.6, "force": 0, "side": 1.0, "cut": Vector2(1.0, -0.12), "far": 0.0},
	"hit1": {"at": [0.31, 0.58], "go": [0.20, 0.32, 0.50, 0.66], "dash": 0.9, "push": 1.7, "stop": 0.05, "punch": 0.55, "force": 0, "side": -1.0, "cut": Vector2(-1.0, 0.75), "far": 0.0},
	"hit2": {"at": [0.31, 0.58], "go": [0.20, 0.32, 0.50, 0.66], "dash": 0.9, "push": 1.7, "stop": 0.055, "punch": 0.6, "force": 0, "side": 1.0, "cut": Vector2(1.0, -1.0), "far": 0.0},
	"stab": {"at": [0.34, 0.60], "go": [0.26, 0.34, 0.46, 0.60], "dash": 2.6, "push": 2.5, "stop": 0.065, "punch": 0.8, "force": 1, "side": 0.0, "cut": Vector2.ZERO, "far": 0.20},
	"spin": {"at": [0.27, 0.60], "go": [0.16, 0.26, 0.56, 0.72], "dash": 1.0, "push": 2.6, "stop": 0.075, "punch": 0.8, "force": 1, "side": -1.0, "cut": Vector2(-1.0, 0.08), "far": 0.10},
	"smash": {"at": [0.52, 0.66], "go": [0.16, 0.26, 0.48, 0.58], "dash": 1.9, "push": 5.2, "stop": 0.13, "punch": 1.5, "force": 2, "side": 0.0, "cut": Vector2(0.12, 1.0), "far": 0.15},
	"power": {"push": 5.4, "force": 2, "side": 0.0, "cut": Vector2(0.0, 1.0)}}
var hero: Node3D
var bag: Node3D               # цүнх, хувцас, газар дээрх зүйл (bag.gd)
var flee: Node3D              # Урт цагаан мангас ялагдаад зугтах үзэгдэл (flee.gd)
var saga: Node3D              # Ойн аваргын үзэгдлүүд, яриа (saga.gd)
var tseej: Node3D             # Алтанцээж: яриа, сүүдрийн оньсого (tseej.gd)
var hongor: Node3D            # Хонгор, морь, баригдсан хүмүүс (hongor.gd)
var power: Node3D            # «Хүч» товч: хүчтэй сэлмийн цохилт (power.gd)
var road: Node3D             # ой сэргэх, хаалт чулуу, ойн зах (road.gd)
var mur: Node3D; var ger: Node3D; var naimaa: Node3D; var gol: Node3D; var ard: Node3D; var kino: Node3D               # Хонгорын хавцлын ам, хүмүүсийг хүргэх (ard.gd)
var gurav: Node3D   # эхний 4 оньсого, наймаачин
var ovoo: Node3D; var shagai: Node3D; var jil: Node3D; var aya: Node3D; var haalga: Node3D; var chad: Node3D; var nuuts: Node3D; var garalt: Node3D           # жижиг мангас анх гарч ирэх үзэгдэл
var ach: Node3D   # сахиулын нутаг: оньсого 5-8 (nutag.gd-ээс удамшина), дөрвөн дэнтэй хаалга
var plays: Array = []         # scene.gd-ээс удамшсан бүх үзэгдэл: нэг нь on бол зөвхөн тэр ажиллана. step() хэсэх үед, use() -> товчны үг ("" бол алга), pressed() дарахад
var davaa: Node3D             # хадан даваа, сал (davaa.gd)
var signs: Node3D            # замын жижиг үзэгдлүүд: тэмдэг, суудал, исгэрээ (signs.gd)
var mask: Node3D             # ярианы үед цаадхыг нуух хар манан (haar.gd)
var coda: Node3D             # бүлгийн төгсгөл: эзэн, туульч (coda.gd)
var coil: MeshInstance3D      # Жангарыг ороосон үндэс
var f3: Node3D                # туршилт: араас харсан 3D тулаан (tul3.gd)
var quest: Control            # даалгаврын мөр, зам заагч (quest.gd)
var pad: Control              # товч, joystick, гар, хулгана (tovch.gd)
var gfx: Node                 # зургийн түвшин (grafik.gd)
var save: Node                # явц хадгалах (save.gd)
var zaa: Node3D               # заавар, товч нэг нэгээр (zaavar.gd)
var ehlel: Node3D             # анхны тулаан, чирсэн мөр, замын мангасууд (ehlel.gd)
var menu: Node                # түр зогсоох цэс, тохиргоо (menu.gd)
var duu: Node                 # дуу: D.duu.play("нэр") (duu.gd)
var uge: Node   # ярианы цонхны төрх (uge.gd)
var munkh: Node3D             # Мөнх: анх танилцах яриа, дагаж явах (munkh.gd)
var sling: Node3D             # тулаан дахь Мөнх, чавх (sling.gd)
var fell := Vector3.ZERO      # мангастай тулгарсан газар
var cam := Camera3D.new()
var env := Environment.new()
var ui: Control
var fog: ColorRect
var trail: MeshInstance3D
var field: Node3D
var arena: Node3D
var knob := {"tilt": 48.0, "dist": 5.6}   # камер хэдэн хэм дээрээс, хэр холоос харах
var grab := {}                # хуруу -> тохируулагч
var tilt := 48.0
var dist := 5.6
var hist: Array = []          # сэлмийн ирний сүүлийн байрлалууд
var tint := Color(0.55, 0.82, 1.0)   # сэлмийн мөрийн өнгө
var side := false             # утас босоо, зураг эргэсэн
var size := Vector2.ZERO      # хэвтээ дэлгэцийн хэмжээ
var joy_id := -1
var joy_at := Vector2.ZERO
var joy := Vector2.ZERO       # -1..1
var press := {}               # хуруу -> товч
var yaw := 50.0
var v := Vector3.ZERO
var jv := 0.0                 # босоо хурд
var low := false              # сууж байна
var combo := 0
var want := ""                # дарааллаар хийх үйлдэл
var calm := 9.0               # сүүлийн цохилтоос хойш
var dash := Vector3.ZERO
var fps := 60.0
var slow := 0.0
var font: Font
# авирах
var spot: Array = []          # [төрөл, x]
var vault := Vector3.ZERO     # ирмэг давах эхлэл
var vaulted := 0              # аль хана (field.gd WALL)
# мангас, тулаан
var foes: Node3D              # бүх дайсан, тулааны ухаан (foes.gd)
var mob: Node3D               # тулалдаж буй (эсвэл сүүлийн) дайсан
var peace := 2.0              # хэсэг хугацаанд дайрахгүй
var fight := false
var hp := 100.0
var mhp := 1.0
var struck := false           # энэ цохилт аль хэдийн оносон
var back := Vector3.ZERO      # тулааны өмнө зогсож байсан газар
var back_yaw := 0.0
var over := 0.0               # тулаан дууссанаас хойш
var trans := -1.0             # шилжилт 0..1, -1 байхгүй
var trans_do := Callable()
var stop := 0.0               # цохилтын агшны саатал
var crawl := 0.0              # сүүлийн цохилтын удаашрал (сек)
var pace := 1.0               # энэ кадрын хугацааны хурд: удаашрал, зогсолт (toos.gd ашиглана)
var fx: Node3D                # тоос, навч, гялбаа (toos.gd)
var punch := 0.0              # камер ойртох
var nums: Array = []          # хөвөх тоо: [байрлал, бичвэр, хугацаа, өнгө]
var sparks: Array = []        # цохилтын оч: [байрлал, хугацаа]

func _ready() -> void:
	get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	var e := WorldEnvironment.new(); e.environment = env; env.background_mode = Environment.BG_COLOR; env.background_color = Field.FOG; add_child(e)
	field = Field.new(); field.env = env; add_child(field); arena = Arena.new(); add_child(arena); hero = J.new(); add_child(hero); hero.set_process(false); hero.land = Field.height; hero.position = field.solve(Vector3(0.9, 0, -0.7))
	foes = Foes.new(); foes.D = self; add_child(foes); mob = foes.all[0]
	bi = load("res://bichees.gd").new(); bi.D = self; add_child(bi); hud = load("res://huree.gd").new(); hud.D = self; add_child(hud); bag = Bag.new(); bag.D = self; add_child(bag); uge = load("res://uge.gd").new(); uge.D = self; add_child(uge); munkh = Munkh.new(); munkh.D = self; add_child(munkh); sling = Sling.new(); sling.D = self; add_child(sling)
	chad = load("res://chadvar.gd").new(); chad.D = self; add_child(chad); nuuts = load("res://nuuts.gd").new(); nuuts.D = self; flee = Flee.new(); flee.D = self; add_child(flee); saga = Saga.new(); saga.D = self; add_child(saga); tseej = Tseej.new(); tseej.D = self; add_child(tseej); hongor = Hongor.new(); hongor.D = self; add_child(hongor); power = Power.new(); power.D = self; add_child(power); road = Road.new(); road.D = self; add_child(road); signs = Signs.new(); signs.D = self; add_child(signs); coda = Coda.new(); coda.D = self; mur = _part("mur"); ger = _part("ger"); naimaa = _part("naimaa"); gol = _part("gol"); gurav = _part("gurav"); ovoo = _part("ovoo5"); shagai = _part("shagai"); jil = _part("jil"); aya = _part("ayalguu"); haalga = _part("haalga"); ach = _part("ach"); garalt = _part("garalt"); ard = _part("ard"); kino = _part("kino"); coil = foes._thing("coil", Vector3.ZERO); coil.visible = false
	trail = MeshInstance3D.new(); trail.mesh = ImmediateMesh.new(); trail.material_override = _mat("shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; varying vec4 vc; void vertex(){ vc = COLOR; } void fragment(){ float e = smoothstep(.62, .90, UV.y); float a = smoothstep(0., .45, UV.y) * (1. - smoothstep(.97, 1., UV.y)); ALBEDO = mix(vc.rgb, vec3(1.), e); ALPHA = vc.a * a * smoothstep(0., .45, UV.x) * mix(.72, 1., e); }"); trail.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); add_child(trail)
	cam.fov = FOV; cam.near = 0.3; cam.far = 60.0; add_child(cam); cam.current = true
	font = ThemeDB.fallback_font
	var cl := CanvasLayer.new(); add_child(cl)
	# хар манан: захаас бүрхэж, дараа нь шил шиг хагарч унана. p 0..0.45 бүрхэх, 0.45..1 хагарах
	fog = ColorRect.new(); fog.mouse_filter = Control.MOUSE_FILTER_IGNORE; fog.visible = false; var m := ShaderMaterial.new(); cl.add_child(fog); var sh := Shader.new()
	sh.code = "shader_type canvas_item; uniform float p = 0.; uniform float ar = 2.16; uniform float when = 0.;
vec2 h2(vec2 q){ return fract(sin(vec2(dot(q, vec2(127.1, 311.7)), dot(q, vec2(269.5, 183.3)))) * 43758.5453); }
float n2(vec2 q){ vec2 i = floor(q), f = fract(q); f = f * f * (3. - 2. * f); return mix(mix(h2(i).x, h2(i + vec2(1., 0.)).x, f.x), mix(h2(i + vec2(0., 1.)).x, h2(i + vec2(1., 1.)).x, f.x), f.y); }
void fragment(){
	vec2 q = (UV - .5) * vec2(ar, 1.); float r = length(q); float sm = n2(q * 4. + vec2(when * 1.6, -when)) * .6 + n2(q * 9. - vec2(when * 2., when)) * .4; vec3 dark = mix(vec3(.035, .02, .06), vec3(.16, .09, .22), sm * smoothstep(.0, .9, r));
	if (p < .45){ float k = p / .45; float a = smoothstep(-.12, .16, r + (sm - .5) * .5 - mix(1.25, -.35, k * k * (3. - 2. * k))); COLOR = vec4(dark, a); }
	else {
		float k = (p - .45) / .55; vec2 g = q * 5.; g.y += k * k * -2.6; vec2 b = floor(g); float d1 = 9., d2 = 9.; vec2 id = vec2(0.);
		for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++){ vec2 c = b + vec2(float(x), float(y)); float d = length(g - c - .15 - .7 * h2(c)); if (d < d1){ d2 = d1; d1 = d; id = c; } else if (d < d2) d2 = d; }
		float edge = d2 - d1; float go = h2(id + 3.).x * .35 + length(id / 5.) * .32; float l = clamp((k * 1.25 - go) / .28, 0., 1.); float shard = step(l * .95, edge * 1.3 + .001) * (1. - step(.999, l)); float crack = (1. - smoothstep(.0, .10, edge)) * smoothstep(.0, .12, k);
		COLOR = vec4(mix(dark, vec3(.72, .62, 1.), crack * .9 + l * .25), shard); }
}"
	m.shader = sh; fog.material = m
	zaa = Zaavar.new(); zaa.D = self; add_child(zaa); ehlel = Ehlel.new(); ehlel.D = self; add_child(ehlel)
	gfx = Grafik.new(); gfx.D = self; add_child(gfx); pad = Tovch.new(); pad.D = self; cl.add_child(pad)
	ui = Control.new(); ui.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(ui); ui.draw.connect(_draw_all); quest = Quest.new(); quest.D = self; ui.add_child(quest); add_child(coda)
	f3 = Tul3.new(); f3.D = self; add_child(f3)
	var sh_ := Suuder.new(); sh_.D = self; add_child(sh_); fx = Toos.new(); fx.D = self; add_child(fx)
	mask = preload("res://haar.gd").new(); mask.D = self; add_child(mask)
	davaa = Davaa.new(); davaa.D = self; add_child(davaa); plays = [mur, ger, naimaa, gol, gurav, ard, ovoo, shagai, jil, aya, haalga, signs, road, kino, coda, davaa, nuuts, chad, garalt]; add_child(nuuts)
	if Zaavar.off: solve_puzzles()
	salhi = load("res://salhi.gd").new(); salhi.D = self; add_child(salhi); menu = Menu.new(); menu.D = self; add_child(menu); save = Save.new(); save.D = self; duu = Duu.new(); duu.D = self; add_child(save); add_child(duu)   # сүүлд: бусад хэсэг бүгд бэлэн
	get_viewport().size_changed.connect(_fit); _fit(); _camera(1.0); _warm(); var bel := preload("res://beldel.gd").new(); bel.D = self; add_child(bel)
func options(o: Dictionary) -> void: menu.o = o; knob.tilt = o.tilt; knob.dist = o.dist; duu.js = save.js; duu.levels(o); gfx.set_level(); quest.refresh()   # хадгалсан тохиргоо
func _notification(w: int) -> void:   # өөр програмаас эргэж ороход зургийг дахин ачаална
	if w == NOTIFICATION_APPLICATION_FOCUS_IN and is_inside_tree(): Field.Tex.again()
func _part(n: String) -> Node3D: var p: Node3D = load("res://%s.gd" % n).new(); p.D = self; add_child(p); return p
func _mat(code: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code; return m
# эхний кадруудад бүх материалыг нэг удаа зурж, дараа нь гацахаас сэргийлнэ
func _warm() -> void:
	fog.visible = true; fog.material.set_shader_parameter("p", 0.0); hist = [[Vector3.ZERO, Vector3.UP * .01, 1.0], [Vector3.RIGHT * .01, Vector3.UP * .01, 1.0], [Vector3.RIGHT * .01, Vector3.UP * .02, 1.0]]; await get_tree().process_frame; await get_tree().process_frame; await get_tree().process_frame; arena.visible = false; bag.warm()
	for g in field.nook: g.extra_cull_margin = 0.0
	if trans < 0.0: fog.visible = false

# ---- дэлгэц: L нь хэвтээ зургийн цэг, S нь жинхэнэ дэлгэцийн цэг
func _fit() -> void:
	var s := Vector2(get_viewport().get_visible_rect().size); side = s.y > s.x; size = Vector2(maxf(s.x, s.y), minf(s.x, s.y))
	for c in [ui, fog, pad]: c.size = size; c.rotation = PI / 2 if side else 0.0; c.position = Vector2(s.x, 0) if side else Vector2.ZERO
	fog.material.set_shader_parameter("ar", size.x / size.y); cam.keep_aspect = Camera3D.KEEP_WIDTH if side else Camera3D.KEEP_HEIGHT; ui.queue_redraw(); gfx._scale()
func to_l(p: Vector2) -> Vector2: return Vector2(p.y, size.y - p.x) if side else p
func u() -> float: return size.y / 390.0        # 1 нэгж = iPhone-ы 1 pt орчим
const NAME := {"bag": "Цүнх", "hit": "Цохих", "dodge": "Бултах", "duck": "Суух", "jump": "Үсрэх", "sling": "Чавх", "whistle": "Исгэр", "mirror": "Эргүүл", "power": "Хүч", "borts": "Борц", "wind": "Исгэр", "pause": "", "use": ""}
func using() -> Node3D:   # яг энд хийх зүйлтэй үзэгдэл
	if fight or f3.on or trans >= 0.0: return null
	if bag.use() != "": return bag   # хажууд нь мангасаас унасан уут
	for s in plays: if s != coda and s.use() != "": return s
	return null
func solve_puzzles(v := true) -> void:   # шалгалтад: эхний 4 оньсогыг тайлсан, эсвэл цоо шинэ болгоно
	mur.restore({"solved": 3, "seen": {"talk": true, "false": true, "utas": true}} if v else {}); ger.restore({"done": v}); naimaa.restore({"met": v, "gone": v}); gol.restore({"done": v, "across": v, "met": v, "gave": 0 if v else -1}); gurav.restore({"done": v}); solve_land(v); quest.sync()
func solve_land(v := true) -> void: for p in [ovoo, shagai, jil, aya, haalga]: p.restore({"done": v, "seen": {"land": true} if v else {}})   # сахиулын нутаг
func puzzles_done(id: String) -> bool: return {"mur": mur.solved >= 3, "ger": ger.done, "gol": gol.done, "gurav": gurav.done, "ovoo": ovoo.done, "shagai": shagai.done, "jil": jil.done, "aya": aya.done}.get(id, true)   # эхний 4 оньсого
func buttons() -> Dictionary:
	var c := func(x: float, y: float) -> Vector2: return Vector2(size.x - x * u(), size.y - y * u())
	var all := {"hit": [c.call(96, 86), 46.0 * u()], "dodge": [c.call(204, 102), 34.0 * u()], "duck": [c.call(190, 177), 34.0 * u()], "jump": [c.call(98, 188), 36.0 * u()]}
	all["pause"] = [Vector2(size.x - 80 * u(), 40 * u()), 21.0 * u()]
	if fight: all.dodge = [c.call(200, 54), 34.0 * u()]; all.duck = [c.call(184, 138), 34.0 * u()]
	else: all["bag"] = [c.call(204, 36), 22.0 * u()]   # «Бултах»-ын доор
	var here := using()
	if here == bag: all["use"] = [c.call(194, 252), 36.0 * u()]   # уутыг нээсний дараа доорх товчнууд буцаж гарна
	elif tseej.near(): all["mirror"] = [c.call(194, 252), 36.0 * u()]
	elif not fight and signs.whistle_near(): all["whistle"] = [c.call(194, 252), 36.0 * u()]
	elif here: all["use"] = [c.call(194, 252), 36.0 * u()]
	if power.shown(): all["power"] = [c.call(284, 96), 36.0 * u()]
	if can_eat(): all["borts"] = [c.call(300, 180), 31.0 * u()]
	if not fight:
		if not all.has("whistle") and salhi and salhi.can(): all["wind"] = [c.call(290, 178), 31.0 * u()]
	elif sling.tune(): all["whistle"] = [c.call(194, 224), 36.0 * u()]
	elif sling.on: all["sling"] = [c.call(194, 224), 33.0 * u()]
	return pad.place(zaa.filter(all))
func bar(n: String) -> Rect2: var w := minf(168 * u(), size.x / 2 - 157 * u()); return Rect2(size.x * 0.5 + (-w - 26 * u() if n == "tilt" else 26 * u()), 34 * u(), w, 8 * u())
func tune(n: String, x: float) -> void: var b := bar(n); var k: Array = KNOB[n]; knob[n] = snappedf(lerpf(k[1], k[2], clampf((x - b.position.x) / b.size.x, 0.0, 1.0)), k[3]); ui.queue_redraw()

# борц: тулаанд нэг удаа, амь багасахад товч нь гарна
var ate := false
func can_eat() -> bool: return (fight or f3.on) and not ate and over <= 0.0 and hp > 0.0 and mhp > 0.0 and bag.have.get("borts", 0) > 0 and hp < bag.stat("hp") * 0.66
func eat() -> void:
	if not can_eat(): return
	ate = true; var n := roundi(bag.stat("hp") * Bag.I.HEAL); hp = minf(bag.stat("hp"), hp + n); bag._give("borts", -1); nums.append([hero.position + Vector3(0, 1.2 + hero.lift, 0), "+%d" % n, 0.0, Color(0.55, 0.95, 0.45)]); duu.play("heal", 0.9); ui.queue_redraw()
func quiver() -> float: return 1.0 if menu.o.shake else 0.0   # дэлгэц чичрэх эсэх
var idle := 9.0; var gap := 9.0       # idle: сүүлийн даралтаас хойш; gap: яг энэ даралтын өмнө хэдий хугацаанд дараагүй байсан. Хурдан дарж гүйлгэж байхад сонголт санамсаргүй сонгогдохгүй
func _run(s: Node, d: float) -> void:   # үзэгдлийн нэг кадр. hurry: дуугүй агшинг дарахад 5 дахин хурдан өнгөрнө (алхам бүр нь хэвээр тул юу ч алгасагдахгүй)
	s.act(d); var n := 0
	while n < 4 and s.on and s.hurry: s.act(d); n += 1
func ts() -> float: return menu.o.txt                       # яриа, даалгаврын бичвэрийн хэмжээ
func _input(ev: InputEvent) -> void:
	if pad.route(ev): return
	if ev is InputEventScreenTouch and ev.pressed or ev is InputEventKey and ev.pressed and not ev.echo: gap = idle; idle = 0.0
	if ev is InputEventKey and not menu.on and not bag.open and not f3.on and not fight and not quest.free_() and pad.act_of(ev) in ["up", "down", "left", "right"]:   # яриаг явах товчлуур гүйлгэхгүй
		if tseej.on and tseej.state == "puzzle" and ev.pressed: var a: String = pad.act_of(ev); if a in ["left", "right"]: tseej.rotate_by(2.0 if a == "right" else -2.0)
		return
	if menu.on: menu.input(ev); return
	if flee.on:
		flee.input(ev)
		return
	if saga.on:
		if ev is InputEventScreenTouch and ev.pressed: saga.tap(to_l(ev.position))
		elif ev is InputEventKey and ev.pressed and not ev.echo: saga.tap(Vector2.ZERO)
		return
	if tseej.on: tseej.input(ev); return
	if hongor.on: hongor.input(ev); return
	for s in plays:
		if s.on:
			if not s.has_method("early") or not s.early(ev): s.input(ev)
			return
	if f3.on: f3.input(ev); return
	if munkh.talking():
		if ev is InputEventScreenTouch and ev.pressed: munkh.tap(to_l(ev.position))
		elif ev is InputEventKey and ev.pressed and not ev.echo: munkh.tap(Vector2.ZERO)
		return
	if bag.open:
		if ev is InputEventScreenTouch and ev.pressed: bag.tap(to_l(ev.position))
		elif ev is InputEventScreenTouch: press.erase(ev.index); grab.erase(ev.index)
		elif ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode in [KEY_B, KEY_ESCAPE]: bag.show_panel(false)
		return
	if ev is InputEventScreenTouch:
		var p := to_l(ev.position)
		if ev.pressed:
			if not fight and menu.o.tools:
				for n in KNOB:
					var q := bar(n); if p.y < q.end.y + 16 * u() and p.x > q.position.x - 22 * u() and p.x < q.end.x + 22 * u(): grab[ev.index] = n; tune(n, p.x); return
			if not fight and zaa.tap(p): return
			var near := ""; var best := 1.3   # хамгийн ойрын товч
			var B: Dictionary = pad.live(buttons()); for b in B: var r: float = p.distance_to(B[b][0]) / B[b][1]; if r < best: best = r; near = b
			if near == "" and not fight and bag.touch(p): near = "use"   # уутыг өөрийг нь дарсан
			if near == "" and pad.mouse: near = "hit"   # хулганы товшилт цохино
			if near != "": press[ev.index] = near; do(near); ui.queue_redraw(); return
			if joy_id < 0 and pad.mine(p): joy_id = ev.index; joy_at = p; joy = Vector2.ZERO
		else:
			press.erase(ev.index); if grab.erase(ev.index): menu.o.tilt = knob.tilt; menu.o.dist = knob.dist; save.save_settings(menu.o)
			if ev.index == joy_id: joy_id = -1; joy = Vector2.ZERO
		ui.queue_redraw()
	elif ev is InputEventScreenDrag and grab.has(ev.index): tune(grab[ev.index], to_l(ev.position).x)
	elif ev is InputEventScreenDrag and ev.index == joy_id:
		var r: float = pad.reach(); var o := to_l(ev.position) - joy_at; joy = (o / r).limit_length(1.0)
		if o.length() > r * 1.35: joy_at += o.normalized() * (o.length() - r * 1.35)   # хуруу хол явбал joystick дагана
		ui.queue_redraw()
	elif ev is InputEventKey and not ev.echo:
		var a: String = pad.act_of(ev); if a == "use": a = pad.pick()
		if not ev.pressed: press.erase("k" + a)
		elif a != "" and not a in ["up", "down", "left", "right"]: press["k" + a] = a; do(a)
		ui.queue_redraw()
func stick() -> Vector2:
	var k: Vector2 = pad.vec(); if k == Vector2.ZERO: k = joy
	return Vector2(k.x, 0.0) if fight and absf(k.x) > 0.12 else (Vector2.ZERO if fight else k)
func chain() -> Array: return chad.strikes()   # сурсан цохилтууд (chadvar.gd)
func free_at() -> float: return {"roll": 0.8, "flip": 0.94, "hurt": 0.9, "vault": 1.0, "power": 0.86, "down": 9.0, "win": 9.0, "sheath": 0.0, "stab": 0.66, "spin": 0.74, "smash": 0.76}.get(hero.act_name, 0.62)
func next_hit() -> String:   # дарааллын дараагийн цохилт
	if not hero.armed: combo = 0; return "draw"
	var C := chain(); combo = combo % C.size() + 1 if calm < 1.1 and combo <= C.size() else 1; return C[combo - 1]
func surge(f: float) -> float: var g: Array = STRIKE[hero.act_name].go if STRIKE.has(hero.act_name) and STRIKE[hero.act_name].has("go") else [0.2, 0.32, 0.5, 0.66]; return smoothstep(g[0], g[1], f) * (1.0 - smoothstep(g[2], g[3], f))   # цохихдоо урагш давших
func spark(p: Vector3, how: String) -> void: var S: Dictionary = STRIKE.get(how, STRIKE.hit1); sparks.append([p, 0.0, S.force, S.cut])
func ahead() -> Vector3: return Vector3(sin(deg_to_rad(yaw)), 0, cos(deg_to_rad(yaw)))
func do(b: String) -> void:
	if not zaa.allow(b): return
	zaa.pressed(b)
	if b == "pause":
		if trans < 0.0: menu.open()
		return
	if trans >= 0.0 or over > 0.0: return
	if b == "bag":
		if not fight: bag.show_panel(true)
		return
	if b == "mirror": tseej.play(); return
	if b == "use":
		var s_ := using(); if s_: s_.pressed()
		return
	if b == "sling":   # Мөнх харвана: Жангарын хийж буй үйлдэлд саад болохгүй
		if fight: sling.shoot()
		return
	if b == "borts": eat(); return
	if b == "wind": salhi.call_(); return
	if b == "whistle":
		if fight: sling.whistle()
		else: signs.whistle()
		return
	if foes.bound > 0:   # үндэст баригдсан: аль ч товчийг олон дарж тасална
		foes.bound -= 1; punch = 0.35; duu.play("chop", .5, 1.3); hero.rotation_degrees.y += 24.0 * (1 if foes.bound % 2 else -1); sparks.append([hero.position + Vector3(0, 0.5, 0.2), 0.08]); if foes.bound <= 0: unbind()
		return
	if not spot.is_empty():   # авирч байхад үсрэх, бултах товч = тавьж үсрэх
		if b in ["jump", "dodge"]: _let_go(1.3)
		return
	if hero.busy() and hero.act_t < hero.LEN[hero.act_name] * free_at():
		if b != "duck": want = b
		return
	if b == "power": want = ""; power.use(); return
	want = ""; var s := stick(); var on := s.length() > 0.2
	match b:
		"duck": if hero.lift < 0.02: low = not low
		"jump":
			if hero.lift > 0.02: return
			low = false; jv = JUMP; hero.lift = 0.021
			if on:   # явж байвал агаарт урагш эргэж давна
				yaw = rad_to_deg(atan2(s.x, s.y)); jv = FLIP; hero.act("flip"); dash = ahead() * clampf(v.length() * 1.05, 1.25, 2.4)
			elif hero.act_name != "sheath": hero.act_name = ""
		"hit":
			low = false
			if fight and absf(mob.position.x - hero.position.x) < (2.4 if mob.big else 1.7) and mhp > 0.0: yaw = 90.0 if mob.position.x > hero.position.x else -90.0
			elif on: yaw = rad_to_deg(atan2(s.x, s.y))
			struck = false
			hero.act(next_hit()); dash = ahead() * STRIKE[hero.act_name].dash
			calm = 0.0
		"dodge":
			if hero.lift > 0.02: return
			low = false; combo = 0
			if on: yaw = rad_to_deg(atan2(s.x, s.y)); hero.act("roll"); dash = ahead() * 3.4
			else: hero.act("hop"); dash = ahead() * -2.7

func _process(d: float) -> void:
	fps = lerpf(fps, 1.0 / maxf(d, 0.001), 0.06); gfx.step(d); idle += d
	d = minf(d, 0.05)
	if menu.on: menu.act(d); return
	if bag.open: bag.idle(d); return   # самбар нээлттэй үед тоглоом зогсоно
	pace = 1.0
	if crawl > 0.0 and stop <= 0.0: crawl -= d; pace = 0.28 if fight or f3.on else 1.0; d *= pace   # сүүлийн цохилт
	if stop > 0.0: pace = 0.0
	power.step(d); road.tick(d); _veil(d)
	if flee.on: _run(flee, d); return
	if saga.on:
		_shift(d); if saga.on: _run(saga, d)
		return
	if tseej.on: _run(tseej, d); return
	if hongor.on: _run(hongor, d); return
	for s in plays: if s.on: _run(s, d); return
	if f3.on: f3.act(d); return
	if munkh.talking(): _run(munkh, d); return   # ярианы үед ч
	_shift(d); punch = maxf(0.0, punch - d * 4.0); stop -= d
	for n in nums: n[2] += d
	nums = nums.filter(func(n): return n[2] < 0.9)
	for s in sparks: s[1] += d
	sparks = sparks.filter(func(s): return s[1] < 0.22)
	if stop <= 0.0:
		if trans < 0.45 and trans >= 0.0: d *= 0.25   # манан бүрхэх үед удааширна
		calm += d
		if not spot.is_empty(): _climb(d)
		elif hero.act_name == "vault": _vault(d)
		else: _walk(d)
		if fight: _battle(d)
		else: peace = maxf(0.0, peace - d); foes.roam(d); bag.step(d); munkh.step(d); tseej.step(d); hongor.step(d); zaa.step(d); ehlel.step(d)
		if not fight and trans < 0.0: for s in plays: if s != coda: s.step(d); if s.on: break
	if stop > 0.0 and fight: mob.shiver(sin(stop * 190.0) * 0.05)
	_camera(1.0 - exp(-d * (7.0 if not fight else 9.0) * float(menu.o.turn))); ehlel.rise_step(d); _trail(d if stop <= 0.0 else 0.0)
	if Engine.get_process_frames() % 20 == 0 or fight or trans >= 0.0 or not nums.is_empty() or peace > 0.0: ui.queue_redraw()

func _walk(d: float) -> void:
	var s := stick() if over <= 0.0 and trans < 0.0 and foes.bound <= 0 else Vector2.ZERO; if ehlel.strolls(): s = Vector2(0, -0.46)
	var tv := Vector3.ZERO; var lock: bool = hero.busy() and hero.act_name != "sheath"
	if lock:
		var f: float = hero.act_t / hero.LEN[hero.act_name]; var k := 1.0
		match hero.act_name:
			"roll": k = smoothstep(0.0, 0.12, f) * (1.0 - smoothstep(0.78, 1.0, f))
			"hop": k = smoothstep(0.02, 0.12, f) * (1.0 - smoothstep(0.42, 0.66, f))
			"hurt": k = 1.0 - smoothstep(0.1, 0.8, f)
			"down": k = 1.0 - smoothstep(0.1, 0.5, f)
			"win": k = 0.0
			"flip":   # агаарт бага зэрэг жолооддог, буугаад гүйлтийн хурдандаа шилжинэ
				k = 1.0
				if s.length() > 0.12: yaw += clampf(rad_to_deg(angle_difference(deg_to_rad(yaw), atan2(s.x, s.y))), -110.0 * d, 110.0 * d); dash = ahead() * dash.length()
			_: k = surge(f)
		tv = dash * k; if hero.lift > 0.02 and DMG.has(hero.act_name): tv = v.lerp(tv, 0.2)
		v = tv
	else:
		if s.length() > 0.12:
			# бага зэрэг түлхвэл алхана, бүтэн түлхвэл гүйнэ, суусан бол мөлхөнө
			var a := s.length(); var sp: float = lerpf(0.45, J.WALK, smoothstep(0.12, 0.45, a)) if a < 0.6 else lerpf(J.WALK, J.RUN, smoothstep(0.6, 0.92, a)); tv = Vector3(s.x, 0, s.y).normalized() * bag.stat("spd") / 10.0 * (sp if not low else minf(sp, 0.6))
		v = v.move_toward(tv, d * (9.0 * pad.quick() if tv != Vector3.ZERO else 11.0) * (1.0 if hero.lift < 0.02 else 0.35))
		if want != "": do(want)
	if want != "" and hero.busy() and hero.act_t >= hero.LEN[hero.act_name] * free_at(): do(want)
	if not lock and v.length() > 0.05: yaw = rad_to_deg(lerp_angle(deg_to_rad(yaw), atan2(v.x, v.z), 1.0 - exp(-d * 13.0)))
	elif not lock and fight and mhp > 0.0: yaw = 90.0 if mob.position.x > hero.position.x else -90.0   # тулаанд зогсвол дайсан руугаа харна
	_turn(d)
	# өгсөхдөө удаан, уруудахдаа арай хурдан; мод чулууг тойрч гулгана, хаднаас бууж үсэрнэ
	var from := hero.position; var dir := v.normalized(); var feet: float = from.y + hero.lift
	if fight: hero.position.x = clampf(from.x + v.x * d, -foes.half, foes.half)
	else:
		var up: float = (Field.base(from.x + dir.x * .15, from.z + dir.z * .15) - Field.base(from.x - dir.x * .15, from.z - dir.z * .15)) / .3; hero.position = field.move(from + v * d * clampf(1.0 - up * 0.45, 0.72, 1.12), feet)
	var real := (hero.position - from) * Vector3(1, 0, 1) / maxf(d, 0.001)
	if hero.lift > 0.02 or from.y - hero.position.y > 0.3:
		if hero.lift <= 0.02: jv = 0.0
		jv -= GRAV * d; hero.lift = feet + jv * d - hero.position.y; hero.rise = jv
		if hero.lift <= 0.0:
			hero.lift = 0.0; jv = 0.0
			if hero.act_name == "" and not lock: v *= 0.6
			elif hero.act_name == "flip": hero.act_t = maxf(hero.act_t, hero.LEN.flip * 0.84)   # өгсүүрт эрт буувал эргэлтээ дуусгасан байна
	else: hero.lift = 0.0; jv = 0.0
	hero.duck = move_toward(hero.duck, 1.0 if low else 0.0, d * 7.0)
	var fw := v.dot(hero.global_basis.z); hero.vel = fw if hero.act_name == "flip" else fw * 0.6 if lock else clampf(real.length(), minf(v.length(), 0.35), v.length())   # саадад тулбал алхаа нь ч удааширна
	if hero.armed and calm > SHEATH and not hero.busy() and not fight and hero.lift < 0.02: hero.act("sheath")
	hero.step(d)
	if not fight and over <= 0.0 and trans < 0.0 and not lock and s.y < -0.5 and absf(s.x) < 0.75:
		var q: Array = Field.spot(hero.position + Vector3(0, hero.lift, 0))
		if not q.is_empty(): spot = q; low = false; hero.duck = 0.0; hero.armed = false; hero.act_name = ""; hero.climb = q[0]; hero.position = Vector3(hero.position.x, hero.position.y + hero.lift, hero.position.z); hero.lift = 0.0; hero.cy = hero.position.y; v = Vector3.ZERO; jv = 0.0; want = ""
func _turn(d: float) -> void:
	var old: float = hero.rotation_degrees.y; hero.rotation.y = lerp_angle(hero.rotation.y, deg_to_rad(yaw), 1.0 - exp(-d * 20.0)); hero.turn = wrapf(hero.rotation_degrees.y - old, -180.0, 180.0) / maxf(d, 0.001)

# ---- авирах
func _climb(d: float) -> void:
	var s := stick(); yaw = 180.0; _turn(d); var sp: float = {"ladder": 1.0, "holds": 0.75, "rope": 0.85}[spot[0]]; var W: Dictionary = Field.WALL[spot[2]]; var g: float = Field.foot(spot[2], spot[1]); var go := -s.y if absf(s.y) > 0.2 else 0.0
	hero.position.x = move_toward(hero.position.x, spot[1], d * 1.6); hero.position.z = move_toward(hero.position.z, W.z + {"ladder": 0.34, "holds": 0.25, "rope": 0.30}[spot[0]], d * 1.6)
	hero.position.y = maxf(g, hero.position.y + go * sp * d); hero.cy = hero.position.y; hero.vel = 0.0; hero.turn = 0.0
	if hero.position.y > W.top - 0.62: vault = hero.position; vaulted = spot[2]; spot = []; hero.climb = ""; hero.act("vault"); zaa.know("w:climb")
	elif go < 0.0 and hero.position.y <= g + 0.01: _let_go(0.0)
	hero.step(d)
func _let_go(push: float) -> void:   # тавих: push > 0 бол хойш үсэрнэ
	var y := hero.position.y; hero.position.z = Field.WALL[spot[2]].z + 0.42; var g := Field.foot(spot[2], hero.position.x); spot = []; hero.climb = ""; hero.position.y = g; hero.lift = maxf(0.021, y - g) if push > 0.0 else 0.0; v = Vector3(0, 0, push); jv = 1.6 if push > 0.0 else 0.0; yaw = 0.0 if push > 0.0 else 180.0
func _vault(d: float) -> void:
	hero.step(d); var f: float = hero.act_t / hero.LEN.vault if hero.act_name == "vault" else 1.0
	var W: Dictionary = Field.WALL[vaulted]; hero.position = Vector3(vault.x, lerpf(vault.y, W.top, smoothstep(0.05, 0.72, f)), lerpf(vault.z, W.z - 0.34, smoothstep(0.42, 0.95, f))); v = Vector3.ZERO; hero.vel = 0.0
	if f >= 1.0: hero.position = Vector3(vault.x, W.top, W.z - 0.34)

# ---- шилжилт
func _veil(d: float) -> void:   # яриа эхлэхэд тойрог хар манан босож, дараагийн даалгавар, мангасыг харуулахгүй
	var on: bool = munkh.talking() or hongor.on
	if on and mask.up <= 0.0: var q: Vector3 = hero.position; mask.set_ring(Vector3(q.x, 0, q.z), 5.4, 4.6)
	if on or mask.up > 0.0: mask.show_(clampf(mask.up + (d * 1.3 if on else -d * 1.1), 0.0, 1.0), cam.global_position)
func shift(f: Callable) -> void: trans = 0.0; trans_do = f; fog.visible = true; want = ""
func _shift(d: float) -> void:
	if trans < 0.0: return
	var was := trans; trans += d / 1.05; fog.material.set_shader_parameter("p", clampf(trans, 0.0, 1.0)); fog.material.set_shader_parameter("when", trans)
	if was < 0.45 and trans >= 0.45: trans_do.call()
	if trans >= 1.0: trans = -1.0; fog.visible = false
func _enter(first: bool) -> void:
	if not spot.is_empty(): _let_go(0.0)
	back = hero.position; back_yaw = yaw; fell = mob.position; fight = true; field.visible = false; arena.visible = true; arena.theme(mob.kind); env.background_color = arena.fog; hero.land = Arena.flat; hero.position = Vector3(-1.35, 0, 0); hero.rotation_degrees.y = 90.0; yaw = 90.0; hero.act_name = ""; hero.lift = 0.0; hero.duck = 0.0; hero.spr.clear(); low = false; v = Vector3.ZERO; jv = 0.0; combo = 0; calm = 5.0
	over = 0.0; ate = false; hp = bag.stat("hp"); nums.clear(); foes.begin(); sling.begin(); hongor.fight_begin(); ach.begin()
	if first: _hurt_mob(hit(10), 1.0)
	look = Vector3.ZERO; _camera(1.0); power.stop()
func _leave() -> void:
	var won := mhp <= 0.0; fight = false; field.visible = true; sling.finish(); hongor.fight_end(); ach.end(); arena.visible = false; env.background_color = field.sky(); hero.land = Field.height; hero.position = back; yaw = back_yaw; hero.rotation_degrees.y = yaw; hero.act_name = ""; hero.lift = 0.0; hero.spr.clear(); v = Vector3.ZERO; over = 0.0; nums.clear(); peace = 3.5; calm = minf(calm, 5.0)
	foes.finish(won); power.stop(); look = hero.position; _camera(1.0); if won: quest.won[mob.kind] = true
	if won and mob.kind == "avarga": saga.begin("heal")
	elif won: bag.drop(fell, mob.big)
func bind(n: int) -> void:   # Ойн аваргын үндэс ороолоо
	foes.bound = n; hero.act_name = ""; hero.lift = 0.0; jv = 0.0; low = false; v = Vector3.ZERO; want = ""; combo = 0; coil.position = hero.position; coil.visible = true; stop = 0.05; punch = 0.6
func unbind() -> void:
	if foes.bound > 0 or coil.visible: foes.dust(hero.position.x, hero.position.z)
	foes.bound = 0; coil.visible = false
func squeeze(n: int) -> void: hp = maxf(1.0, hp - n); nums.append([hero.position + Vector3(0, 1.15, 0), str(n), 0.0, Color(1, 0.36, 0.26)])

# ---- тулаан
func _hurt_mob(n: int, push: float, how := "hit1") -> void: foes.hurt_mob(n, push, how)
func hit(n: int) -> int: return roundi(n * bag.stat("atk") / 10.0)   # довтолгоо 10 бол DMG хэвээрээ
func _hurt_hero(n: int) -> void:
	n = maxi(2, n - int(bag.stat("def"))); hp = maxf(0.0, hp - n); var s := signf(hero.position.x - mob.position.x); if s == 0.0: s = -1.0
	if hero.act_name != "power" or hp <= 0.0: yaw = -90.0 * s; dash = Vector3(s * 2.0, 0, 0); hero.act("hurt" if hp > 0.0 else "down")   # «Хүч»-ээр сэлмээ өргөсөн үед амь хасагдана, гэхдээ цохилт нь тасрахгүй
	else: power.guard = 0.6
	low = false; want = ""; nums.append([hero.position + Vector3(0, 1.15 + hero.lift, 0), str(n), 0.0, Color(1, 0.36, 0.26)]); sparks.append([hero.position + Vector3(0, 0.55 + hero.lift, 0.2), 0.0]); punch = 0.6; stop = 0.05; struck = true
	if hp <= 0.0: over = 0.01; hero.lift = 0.0; jv = 0.0
func _battle(d: float) -> void:
	if over > 0.0 and not (trans >= 0.0 and trans < 0.7):
		over += d
		if mhp <= 0.0 and over > 0.75 and hero.lift < 0.02 and not hero.busy(): hero.act("win" if mob.kind != "avarga" else "sheath"); hero.armed = mob.kind != "avarga"
		if over > (4.6 if mob.kind == "avarga" and mhp <= 0.0 else 2.5) and trans < 0.0 and not flee.start(): shift(_leave)
	foes.battle(d); sling.step(d); hongor.fight_step(d); ach.step(d)

# ---- камер
var look := Vector3.ZERO
func _camera(k: float) -> void:
	if fight:   # хажуугаас, жаахан дээрээс; хоёулаа багтахаар ойртож, холдоно
		var a := hero.position.x; var b := mob.position.x; var mid := clampf((a + b) / 2, -2.6, 1.8); var w: Array = foes.view(); look = look.lerp(Vector3(mid, hero.lift * 0.62, 0), k); dist = lerpf(dist, clampf(absf(a - b) * w[3] + w[4], w[1], w[2]) - punch * 0.35, k) if k < 1.0 else w[1] + 0.2
		var n := Basis(Vector3.RIGHT, deg_to_rad(-13.0)); cam.position = look + Vector3(0.32, w[0], 0) + foes.jolt() + n.z * dist; cam.basis = n * Basis(Vector3.BACK, PI / 2) if side else n; tilt = 13.0; arena.follow(hero.position + Vector3(0, 0.5 + hero.lift, 0), cam.position); return
	look = look.lerp(hero.position + Vector3(0, hero.lift * 0.5, 0) + v * 0.12 + Vector3(0, 0, 0.15) + foes.pull() * 0.38 * (1.0 - foes.cone_a) + foes.ahead_ * foes.cone_a, k); var bn: float = foes.boss_near(); dist = lerpf(dist, lerpf(lerpf(knob.dist, maxf(knob.dist, 7.4), foes.cone_a), maxf(knob.dist, 9.5 if foes.boss().kind == "boss" else 11.5), bn), minf(1.0, k * (2.0 - bn))); var c := look + Vector3(0, 0.50, 0); var t: float = lerpf(knob.tilt, minf(knob.tilt, 29.0 if foes.boss().kind == "boss" else 25.0), bn)
	# дов дүрийг халхалбал камер өөрөө арай дээш гарна
	while t < 70.0:
		var z := Basis(Vector3.RIGHT, deg_to_rad(-t)).z; var ok := true
		for i in range(1, 9): var p: Vector3 = c + z * dist * i / 8.0; ok = ok and p.y > Field.height(p.x, p.z) + 0.25
		if ok: break
		t += 2.0
	tilt = lerpf(tilt, t, minf(1.0, k * 2.0)); var b := Basis(Vector3.RIGHT, deg_to_rad(-tilt)); cam.position = c + b.z * dist + Vector3(sin(road.clock * 71.0), sin(road.clock * 93.0 + 1.0), 0) * road.jolt * 0.035 * quiver(); field.follow(hero.position + Vector3(0, 0.5 + hero.air + hero.lift, 0), cam.position)
	cam.basis = b * Basis(Vector3.BACK, PI / 2) if side else b
func _trail(d: float) -> void:
	if d <= 0.0: return   # зогсолтын үед мөр нь хамт хөлдөнө
	for h in hist: h[2] -= d / 0.17
	while not hist.is_empty() and hist[0][2] <= 0.0: hist.pop_front()
	var a_: String = hero.act_name; var f: float = hero.act_t / hero.LEN[a_] if hero.busy() else 0.0; var on: Array = {"hit1": [0.25, 0.66], "stab": [2.0, 2.0], "spin": [0.20, 0.80], "smash": [0.47, 0.70], "power": [0.46, 0.72]}.get(a_, [0.2, 0.72])
	if hero.armed and (DMG.has(a_) or a_ == "power") and f > on[0] and f < on[1]: var b: Array = hero.blade(); hist.append([b[0], (b[0] as Vector3).lerp(b[1], 1.18 if a_ in ["spin", "smash", "power"] else 1.08), 1.0]); tint = Color(1.0, 0.72, 0.30) if a_ in ["smash", "power"] else Color(0.55, 0.82, 1.0)
	var m: ImmediateMesh = trail.mesh; m.clear_surfaces()
	if a_ == "stab" and hero.armed and f > 0.32 and f < 0.66:   # хатгалт: ирний дагуу урт гялбаа
		var b: Array = hero.blade(); var w := 1.0 - smoothstep(0.40, 0.66, f); var u: Vector3 = (b[1] - b[0]).normalized(); var p0: Vector3 = b[0] - u * 0.30; var p1: Vector3 = b[1] + u * (0.20 + 0.40 * w); var r := u.cross(cam.global_position - b[1]).normalized() * 0.075 * w; m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for q in [[p0, 0.0], [p0.lerp(p1, 0.62) + r, 1.0], [p0.lerp(p1, 0.62) - r, 1.0], [p1, 0.6]]: m.surface_set_color(Color(0.62, 0.86, 1.0, q[1] * w)); m.surface_set_uv(Vector2(1.0, 0.85)); m.surface_add_vertex(q[0])
		m.surface_end()
	if hist.size() < 3: return
	m.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP); var n := hist.size() - 1
	for i in n * 4 + 1:   # гөлгөр муруй
		var x := i / 4.0; var j := mini(int(x), n - 1); var w := x - j; var a: Array = hist[maxi(j - 1, 0)]; var b: Array = hist[j]; var c: Array = hist[j + 1]; var e: Array = hist[mini(j + 2, n)]
		for z in 2: m.surface_set_color(Color(tint, lerpf(b[2], c[2], w))); m.surface_set_uv(Vector2(x / n, z)); m.surface_add_vertex((b[z] as Vector3).cubic_interpolate(c[z], a[z], e[z], w))
	m.surface_end()

# ---- товч, цус, бичвэр
func at(p: Vector3) -> Vector2: return to_l(cam.unproject_position(p))
func _gauge(r: Rect2, f: float, c: Color) -> void:
	var k := u(); ui.draw_rect(r.grow(2.5 * k), Color(0.12, 0.07, 0.06, 0.9)); ui.draw_rect(r, Color(0.28, 0.22, 0.22)); ui.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(f, 0.0, 1.0), r.size.y)), c); ui.draw_rect(Rect2(r.position, Vector2(r.size.x * clampf(f, 0.0, 1.0), r.size.y * 0.35)), Color(1, 1, 1, 0.22))
func _draw_all() -> void: pad.open(); _draw_ui(); pad.shut()
func _draw_ui() -> void:
	if menu.on and pad.edit: pad.draw_edit(ui); return
	if menu.full(): menu.draw(ui); return   # «Тохиргоо» бүтэн дэлгэц
	if bag.open: own = true; bag.draw(ui); own = false; return
	if flee.on: flee.draw(ui); return
	if saga.on: saga.draw(ui); return
	if tseej.on: tseej.draw(ui); return
	if hongor.on: hongor.draw(ui); return
	for s in plays: if s.on: s.draw(ui); return
	if f3.on: f3.draw(ui); return
	if munkh.talking(): munkh.draw(ui); return
	var k := u(); var hide := trans >= 0.25 and trans < 0.75
	for s in sparks: fx.spark(ui, s, k)
	if not hide:
		foes.draw(ui); if not fight: munkh.murmur(ui); munkh.mark(); tseej.mark(); hongor.mark(); signs.mark(); road.mark()
		power.draw(ui)
		for n in nums: _text(n[1], at(n[0]) - Vector2(0, 46 * k * n[2]), (26 if n[1] != "!" else 34) if n.size() < 5 else n[4], Color(n[3], 1.0 - smoothstep(0.55, 0.9, n[2])))
		if over > 0.5 and trans < 0.45: _text(("Яллаа!" if mob.kind != "avarga" else "Зангилаа хагарлаа!") if mhp <= 0.0 else "Ялагдлаа", Vector2(size.x / 2, 92 * k), 40, YELLOW if mhp <= 0.0 else Color(0.85, 0.80, 0.95))
	if trans < 0.0 and not fight and spot.is_empty() and hero.act_name != "vault" and not zaa.sure.has("w:climb") and not Field.spot(hero.position).is_empty(): _text("Дээш түлхэж авирна", at(hero.position + Vector3(0, 1.3, 0)), 15)
	zaa.under(ui); var B := buttons(); pad.draw_all(ui, B)
	if fight:
		hongor.fight_draw(ui); hud.draw(ui)
	else:
		for n in (KNOB if foes.boss_near() < 0.6 and menu.o.tools else {}):
			var w: Array = KNOB[n]; var b := bar(n); var x: float = b.position.x + b.size.x * (knob[n] - w[1]) / (w[2] - w[1]); var m := b.position.y + b.size.y / 2
			ui.draw_line(Vector2(b.position.x, m), Vector2(b.end.x, m), Color(0.07, 0.10, 0.12, 0.55), 8 * k); ui.draw_line(Vector2(b.position.x, m), Vector2(x, m), YELLOW, 5 * k); ui.draw_circle(Vector2(x, m), 11 * k, Color(1, 0.97, 0.9)); ui.draw_arc(Vector2(x, m), 11 * k, 0, TAU, 32, Color(0.35, 0.20, 0.08), 2.5 * k, true)
			_text("%s  %s" % [w[0], w[4] % knob[n]], Vector2(b.get_center().x, 14 * k), 14)
	if not fight: bag.draw_toast(ui)
	if menu.o.fps: _text("%d FPS" % roundi(fps), Vector2(size.x * 0.5, 14 * k) if fight and not mob.big else Vector2(size.x * 0.5 if not fight else 40 * k, size.y - 16 * k), 13)
	if trans < 0.0: zaa.over(ui, B)
	if menu.on: own = true; menu.draw(ui); own = false
var salhi: Node3D; var bi: Node; var hud: Node; var own := false       # own: цүнх, «Тохиргоо» өөрийн үсгээр (эзний төрх), бусад нь bichees.gd-ийн хүрээгүй алтан үсэг
func _text(s: String, p: Vector2, z: float, c := Color(1, 0.97, 0.9)) -> void:
	if not own: bi.text(ui, s, p, z, c); return
	var f := int(z * u()); var w := font.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x; var q := p + Vector2(-w / 2, f * 0.35); ui.draw_string_outline(font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, int(z * 0.24 * u()), Color(0.12, 0.07, 0.06, c.a)); ui.draw_string(font, q, s, HORIZONTAL_ALIGNMENT_LEFT, -1, f, c)
