# Ойн том талбай: зам, дов, горхи, гүүр, мод, хадан тавцан, авдар, хамгийн цаана боссын газар. height(x, z) газрын өндөр (тавцан, гүүртэй), move() мод, чулуу, хананд мөргөх, ирмэгээс гарахгүй.
# Газрын зураг env/forest.bin, загвар env/forest.glb: хоёуланг нь tools/build_forest.py үүсгэнэ. Зөвхөн ойрын, камерт харагдах ургамлыг зурна (_cull).
# arena.gd үүнээс удамшина: TREE, GROUND, _multi, _mat, meshes-ийг тэнд ч хэрэглэдэг.
extends Node3D
const MID := Vector2(0.0, -19.5)     # явж болох талбай: төв, хагас хэмжээ, булангийн дугуй (tools/build_forest.py edge()-тэй ижил)
const HALF_ := Vector2(15.5, 26.7)
const ROUND := 9.0
const DECK := 0.03                   # гүүрний банзны өндөр
const FOG := Color(0.34, 0.50, 0.60)
const TOP := 1.9                     # хадан тавцангийн өндөр
const BOX := Rect2(-12.6, -13.9, 6.8, 4.5)   # тавцан: x, z
const FACE := -9.4                   # авирах хананы z
const SPOT := [["ladder", -10.9], ["holds", -9.2], ["rope", -7.5]]
const CHEST := Vector2(-9.0, -24.0)      # авдар
const ANCIENT := Vector2(-10.9, -26.3)   # өвөг мод
const BRIDGE := Vector2(-2.6, -17.0)     # гүүрний төв, урт нь z дагуу
# боссын талбайн төв, жижиг мангасуудын үүр (x, z). Тулааны код эндээс уншина
const BOSS_SPOT := Vector2(0.0, -41.0)
# ойн гүн: боссын цаана хавцал замаар орох дугуй талбай, Ойн аварга голд нь (tools/build_forest.py lobe()-той ижил)
const AVARGA_SPOT := Vector2(1.2, -57.5)
const GORGE := 1.9                   # хавцлын хагас өргөн
const DEEP := 7.4                    # гүний талбайн радиус
# Мөнхийн нуугдсан газар (гуалингийн цаана), ярих үеийн хоёрын байр (munkh.gd)
const NOOK := Vector2(3.72, -7.46)       # хөндий гуалингийн төв
const MUNKH_SPOT := Vector2(3.02, -7.92)
const TALK_J := Vector2(2.02, -7.66)
const TALK_M := Vector2(2.62, -7.72)
# Алтанцээж, сүүдрийн оньсого (tseej.gd): чөлөө газрын төв, хаалгатай хад (урд талынх нь гол), толин чулуу 1-3, хөшөө [хүн, шувуу, хүн], гал, суух газар, ярих үеийн хоёрын байр
const SEER := Vector2(-2.2, -27.0)
const DOOR := Vector2(-2.2, -30.2)
const MIRROR: Array[Vector2] = [Vector2(-2.9, -23.9), Vector2(1.3, -25.2), Vector2(-4.08, -26.77)]
const STONES: Array[Vector2] = [Vector2(-3.37, -29.2), Vector2(-3.41, -28.0), Vector2(-2.46, -28.6)]
const FIRE := Vector2(0.05, -27.75)
const SEER_SPOT := Vector2(0.62, -28.45)
const SEER_J := Vector2(-0.80, -27.35)
const SEER_M := Vector2(-0.20, -26.85)
# Хонгор (hongor.gd): чөлөөний төв, морь, түүний зүг, ороонгын гурван үндэс, уулзах үеийн байр [Хонгор, Жангар, Мөнх]; баригдсан хүмүүсийн тор (хоёр хөшөөний хооронд), дотор нь гурван хүн
const GLEN := Vector2(9.1, -41.3)
const HORSE := Vector2(9.35, -41.75)
const HORSE_YAW := -60.0
const THORN: Array[Vector2] = [Vector2(7.75, -43.15), Vector2(11.5, -42.5), Vector2(10.6, -39.85)]
const RED := Vector2(8.25, -40.95)
const RED_J := Vector2(7.30, -40.75)
const RED_M := Vector2(6.72, -40.28)
const NET := Vector2(-3.3, -44.15)
const NET_R := 1.12
# гарах зам (road.gd): Ойн аваргын цаана хавцал ROAD (төв шугам, хагас өргөн LANE_R), хаалт том чулуу BOULDER, төгсгөлд нь ойн зах RIM (радиус RIM_R)
const ROAD: Array[Vector2] = [Vector2(1.2, -57.5), Vector2(-0.6, -67.4), Vector2(-3.4, -73.6), Vector2(-1.2, -82.0)]
const LANE_R := 1.75
const BOULDER := Vector2(-0.55, -67.1)
const RIM := Vector2(-1.2, -83.6)
const RIM_R := 5.2
# 3-р хэсгийн жижиг газрууд (signs.gd): хар тэмдэгтэй мод, анчны суудалтай мод, исгэрээгээр нээгдэх ороонго SEAL, цаадах нууц чөлөө SECRET (хүзүү SEAL-аас)
const MARK := Vector2(0.6, -12.1)
const SEAT := Vector2(-2.9, -20.75)
const SEAL := Vector2(14.55, -12.7)
const SECRET := Vector2(18.1, -12.9)
const SECRET_R := 2.1
const MOB_SPOTS: Array[Vector2] = [Vector2(-3.6, 1.2), Vector2(-6.2, -2.9), Vector2(6.0, -9.6), Vector2(12.4, -20.0), Vector2(-7.6, -19.6), Vector2(-10.5, -30.0), Vector2(9.8, -27.5), Vector2(5.6, -36.0)]
var mats: Array[ShaderMaterial] = []
var solid: Array = []                # [төв, радиус, дээд өндөр]
var shade: Array = []                # модны сүүдэр: [төв, радиус, хүч]
# дүрийг халхалсан модыг цэгчилж нэвт харуулна
const FADE := "uniform vec3 hero = vec3(0.); uniform vec3 eye = vec3(0., 5., 5.); uniform vec2 fwd = vec2(0., 1.); varying float vis;
float cover(vec3 o){ float dz = dot(o.xz - hero.xz, fwd); float ray = hero.y + dz * (eye.y - hero.y) / max(dot(eye.xz - hero.xz, fwd), .3) - o.y; return smoothstep(1.6, .9, abs(dot(o.xz - hero.xz, vec2(fwd.y, -fwd.x)))) * smoothstep(-1.3, -.6, dz) * (1. - smoothstep(TALL, TALL + .7, ray)); }
float dith(vec2 f){ return fract(52.9829189 * fract(dot(floor(f), vec2(.06711056, .00583715)))); }"
const Tex := preload("res://tex.gd")
const TREE := "shader_type spatial; render_mode unshaded; " + Tex.GRASS + "varying vec3 wp; varying vec3 wn; varying vec4 vc; %s
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX.x += sin(TIME * 1.7 + o.x * 2. + o.z + VERTEX.y) * COLOR.a * SWAY; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vis = 1. - .80 * cover(o); vc = COLOR; }
void fragment(){ float a = min(vis, smoothstep(.8, 1.8, length(wp - eye))); if (a < .99 && a < dith(FRAGCOORD.xy)) discard;
	vec3 n = normalize(wn); float l = dot(n, normalize(vec3(-.42, .62, .66))); vec3 c = pow(vc.rgb, vec3(1.45)); float t = hee((abs(n.y) > .6 ? wp.xz : wp.xy + wp.zz * .7) * .75) - .5; l += t * 1.1; c *= 1. + t * 1.5;
	c *= mix(vec3(.50, .56, .70), vec3(1.), smoothstep(-.12, .16, l)) * (1. + .22 * smoothstep(.50, .75, l)); ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz))); }"
const TLINE := "shader_type spatial; render_mode unshaded, cull_front; varying vec3 wp; %s
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX.x += sin(TIME * 1.7 + o.x * 2. + o.z + VERTEX.y) * COLOR.a * SWAY; VERTEX += NORMAL * .012; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vis = 1. - cover(o); }
void fragment(){ if (vis < .97 || length(wp - eye) < 1.8) discard; ALBEDO = vec3(.030, .038, .026); }"
const GROUND := "shader_type spatial; render_mode unshaded; " + Tex.GRASS + "uniform vec3 hero = vec3(0.); varying vec3 wp; varying vec3 wn;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = NORMAL; }
void fragment(){
	float a = hee(wp.xz * .42); float b = hee(wp.zx * .11 + .3); vec3 n = normalize(wn); float dirt = COLOR.r * DEEPG + .75 * smoothstep(.885, .82, n.y);   // эгц хажууд шороо ил гарна
	
	float e = smoothstep(.35, .65, dirt + (a - .5) * .9); vec3 g = mix(vec3(.130, .250, .055), vec3(.360, .500, .130), clamp((a - .5) * 1.9 + .5 + (b - .5) * 2.2, 0., 1.)); vec3 d = mix(vec3(.36, .235, .125), vec3(.58, .42, .245), clamp((a - .5) * 1.3 + .5, 0., 1.));
	vec3 c = mix(g, d, e); float l = dot(n, normalize(vec3(-.42, .62, .66))); c *= mix(vec3(.42, .50, .68), vec3(1.15, 1.10, 1.), smoothstep(.20, .82, l));
	vec2 q = wp.xz - hero.xz - vec2(.05, -.07); float s = COLOR.g; s = max(s, .80 * (1. - smoothstep(.14, .36, length(q * vec2(1., 1.15)))) * (1. - clamp((hero.y - wp.y) * 1.5, 0., .7)));
	c *= mix(vec3(1.), vec3(.32, .40, .54), s); ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz)));
}"
# тавцангийн ирмэг хүртэлх зай (дотор талд сөрөг)
static func rim(x: float, z: float) -> float:
	var c := BOX.get_center(); var h := BOX.size * 0.5 - Vector2(0.5, 0.5); var q := Vector2(absf(x - c.x), absf(z - c.y)) - h; return Vector2(maxf(q.x, 0), maxf(q.y, 0)).length() + minf(maxf(q.x, q.y), 0.0) - 0.5
static func on_bridge(x: float, z: float) -> bool: return absf(x - BRIDGE.x) < 0.66 and absf(z - BRIDGE.y) < 1.86
static func height(x: float, z: float) -> float:
	if rim(x, z) < 0.0: return TOP
	return maxf(DECK, base(x, z)) if on_bridge(x, z) else base(x, z)
# талбайн ирмэг хүртэлх зай (дотор талд сөрөг)
static func edge(q: Vector2) -> float:
	var d := (q - MID).abs() - HALF_ + Vector2(ROUND, ROUND); var e := Vector2(maxf(d.x, 0), maxf(d.y, 0)).length() + minf(maxf(d.x, d.y), 0.0) - ROUND
	if q.y > -44.0: return minf(e, pocket(q))
	var a := AVARGA_SPOT - BOSS_SPOT; var t := clampf((q - BOSS_SPOT).dot(a) / a.length_squared(), 0.0, 1.0); e = minf(e, minf(q.distance_to(BOSS_SPOT + a * t) - GORGE, q.distance_to(AVARGA_SPOT) - DEEP)); return minf(e, lane(q)) if q.y < -60.0 else e
# гарах зам, ойн зах; нууц чөлөө
static func seg(q: Vector2, a: Vector2, b: Vector2) -> float: var d := b - a; return q.distance_to(a + d * clampf((q - a).dot(d) / d.length_squared(), 0.0, 1.0))
static func lane(q: Vector2) -> float:
	var e := q.distance_to(RIM) - RIM_R; for i in ROAD.size() - 1: e = minf(e, seg(q, ROAD[i], ROAD[i + 1]) - LANE_R)
	return e
static func pocket(q: Vector2) -> float: return minf(q.distance_to(SECRET) - SECRET_R, seg(q, SEAL, SECRET) - 0.85) if q.x > 13.0 and q.y < -8.0 and q.y > -18.0 else 99.0
# env/forest.bin: газрын өндрийн тор, өнгө, саад, горхи, ургамлын байрлал
static var map := {}
static func _map() -> Dictionary:
	var f := FileAccess.open("res://env/forest.bin", FileAccess.READ); var m := {"nx": f.get_32(), "nz": f.get_32(), "x": f.get_float(), "z": f.get_float(), "s": f.get_float()}; var n: int = m.nx * m.nz
	m.h = f.get_buffer(n * 4).to_float32_array(); m.c = f.get_buffer(n * 4); m.solid = f.get_buffer(f.get_32() * 20).to_float32_array(); m.stream = f.get_buffer(f.get_32() * 8).to_float32_array(); m.kind = {}
	for i in f.get_32(): var k := f.get_buffer(f.get_32()).get_string_from_utf8(); var c := f.get_32(); m.kind[k] = [f.get_buffer((CX * CZ + 1) * 4).to_int32_array(), f.get_buffer(c * 48).to_float32_array()]
	return m
static func base(x: float, z: float) -> float:   # торны гурвалжин дээр яг: хөл газарт шигдэхгүй
	if map.is_empty(): map = _map()
	var h: PackedFloat32Array = map.h; var nx: int = map.nx; var u: float = (x - map.x) / map.s; var v: float = (z - map.z) / map.s; var i := clampi(int(u), 0, nx - 2); var j := clampi(int(v), 0, map.nz - 2); u = clampf(u - i, 0.0, 1.0); v = clampf(v - j, 0.0, 1.0); var a := j * nx + i
	if u + v < 1.0: return h[a] + u * (h[a + 1] - h[a]) + v * (h[a + nx] - h[a])
	return h[a + nx + 1] + (1.0 - u) * (h[a + nx] - h[a + nx + 1]) + (1.0 - v) * (h[a + 1] - h[a + nx + 1])
static func normal(x: float, z: float) -> Vector3: var e := 0.25; return Vector3(base(x - e, z) - base(x + e, z), 2.0 * e, base(x, z - e) - base(x, z + e)).normalized()

var fog := FOG
func _ready() -> void: build()
func meshes() -> Dictionary:
	var mesh := {}
	for f in ["env", "forest"]:   # forest.glb-ийн pine, birch, rock, bush нь хуучныг орлоно
		var g: Node3D = load("res://env/%s.glb" % f).instantiate()
		for m in g.find_children("*", "MeshInstance3D", true, false): mesh[String(m.name)] = m.mesh
		g.free()
	return mesh

# ---- ой
const CELL := 4.0                    # ургамлыг 4 м-ийн нүдээр хуваасан: CX x CZ нүд, (-28, BACK)-аас
const BACK := -100.0
const CX := 14
const CZ := 30
const FAR := "smoothstep(9., 17., length(wp.xz - hero.xz))"
const OLD := "smoothstep(9.5, 16., length(wp.xz))"
const DUSK := "clamp((-wp.z - 8.) / 30., 0., 1.) * (1. - .92 * bloom(wp.xz))"   # боссын зүг улам бүрий; ой сэргэхэд арилна
# ой сэргэх: wave = Ойн аваргаас тэлэх долгионы радиус (м), -1 бол эхлээгүй. air = манан, тэнгэрийн өнгө (road.gd хөдөлгөнө)
const LIFE := "uniform vec3 hero = vec3(0.); uniform float wave = -1.; uniform vec3 air = vec3(.34, .50, .60); float bloom(vec2 q){ return smoothstep(0., 6., wave - distance(q, vec2(1.2, -57.5))); } "
const FOG2 := Color(0.60, 0.79, 0.86)
var wave := -1.0
func sky() -> Color: return FOG.lerp(FOG2, clampf(wave / 26.0, 0.0, 1.0))
# төрөл: [найгах, нэвт харагдах өндөр, өргөн, гэрэлтэх]
const KIND := {"pine": [.035, 3.3, .35, 0.0], "scots": [.03, 3.7, .35, 0.0], "larchy": [.035, 3.1, .35, 0.0], "larchg": [.035, 3.2, .35, 0.0], "birch": [.035, 2.9, .35, 0.0], "dead": [.02, 2.9, .35, 0.0], "ancient": [.03, 4.2, 1.9, 0.0], "rock": [0.0, .5, 0.0, 0.0], "step": [0.0, -50.0, 0.0, 0.0], "bush": [.03, .7, 0.0, 0.0],
	"shroom": [0.0, .1, 0.0, 1.0], "menhir": [0.0, 1.4, 0.0, 1.0], "deerstone": [0.0, 1.7, 0.0, 0.0], "ovoo": [.05, -50.0, 0.0, 0.0], "log": [0.0, .3, .8, 0.0], "fern2": [.02, -50.0, 0.0, .8], "leaf": [.05, 2.9, .75, 0.0], "spring": [.03, -50.0, 0.0, 0.0], "grass": [.03, -50.0, 0.0, 0.0], "fern": [.03, -50.0, 0.0, 0.0], "flower": [.03, -50.0, 0.0, 0.0]}
const SMALL := ["grass", "fern", "flower", "spring"]
const AFTER := ["leaf", "spring"]     # ой сэргэхэд л гарна: хатсан модны навч, шинэ цэцэг. Долгион хүрэхэд ургана (grow)
static var shaders := {}
var shared := {}
var veg: Array = []                  # [төрөл, нүдний эхлэл, байрлалууд, ойрын MultiMesh, холын MultiMesh | null]
var chest: Node3D
var nook: Array = []
var lid: Node3D
var opened := -1.0                   # авдар: -1 түгжээтэй, 0..1 нээгдэж байна
var told := 0.0
var crisp := 10.0                    # үүнээс цааш мод хөнгөн загвартай (tul3.gd багасгана)
var seen := [Vector3.INF, Basis()]
var grid := {}                       # саадыг 2 м-ийн нүдээр: move() хурдан
func build() -> void:
	base(0, 0); var mesh := meshes(); mesh.spring = mesh.flower; var S: PackedFloat32Array = map.solid
	for i in range(0, S.size(), 5): _block(Vector2(S[i], S[i + 1]), S[i + 2], S[i + 3], S[i + 4] > 0.5)
	for s in [-1, 1]: for i in 18: _block(BRIDGE + Vector2(s * 0.60, -1.7 + i * 0.2), 0.05, 0.45, false)   # гүүрний хашлага
	_block(CHEST + Vector2(-.2, 0), .26, 9.0, false); _block(CHEST + Vector2(.2, 0), .26, 9.0, false)
	for k in map.kind:
		var small: bool = k in SMALL; var v: Array = [k, map.kind[k][0], map.kind[k][1], _grow(mesh[k], _plant(k, "small" if small else "tree"), null if small else _plant(k, "line")), null]
		if mesh.has(k + "_lo"): v[4] = _grow(mesh[k + "_lo"], _plant(k, "tree"), null)
		veg.append(v)
	_soil(); _water(); _cliff(); _flies(); _prop(mesh.bridge, Vector3(BRIDGE.x, DECK, BRIDGE.y), "log", self)
	for s in SPOT: _single(mesh[s[0]], Vector3(s[1], base(s[1], FACE + .2) - 0.02, FACE))
	var lg := _prop(mesh.log, Vector3(NOOK.x, base(NOOK.x, NOOK.y) - 0.03, NOOK.y), "step", self); lg.scale = Vector3(0.80, 0.95, 0.90); lg.rotation.y = -0.06
	for g in [lg, lg.get_child(0)]:   # ярианы камер ойртоход замхрахгүй
		var m: ShaderMaterial = g.material_override.duplicate(); m.shader = Shader.new(); m.shader.code = g.material_override.shader.code.replace("smoothstep(1.2, 2.8, length(wp - eye))", "1.").replace("length(wp - eye) < 2.8", "length(wp - eye) < .1"); g.material_override = m; mats.append(m); g.extra_cull_margin = 9999.0; nook.append(g)   # эхний кадрт шэйдэрээ бэлдэнэ (demo.gd _warm)
	for i in 8: _block(NOOK + Vector2(-0.88 + i * 0.25, 0.0), 0.17, base(NOOK.x, NOOK.y) + 0.36, false)
	chest = Node3D.new(); chest.position = Vector3(CHEST.x, base(CHEST.x, CHEST.y), CHEST.y); add_child(chest); _prop(mesh.chest, Vector3.ZERO, "step", chest); lid = _prop(mesh.lid, Vector3(0, .345, -.22), "step", chest)
func _block(c: Vector2, r: float, top: float, up: bool) -> void:
	var s := [c, r, top, up]; solid.append(s); var a := ((c - Vector2(r + .2, r + .2)) / 2.0).floor(); var b := ((c + Vector2(r + .2, r + .2)) / 2.0).floor()
	for x in range(int(a.x), int(b.x) + 1): for y in range(int(a.y), int(b.y) + 1): grid.get_or_add(Vector2i(x, y), []).append(s)
# ойн манан: Жангараас хэмжинэ, өнгө нь тэнгэртэйгээ яг ижил
func _haze(c: String) -> String: assert(c.contains("uniform vec3 hero = vec3(0.);")); return c.replace(OLD, FAR).replace("FOGC", "air").replace("uniform vec3 hero = vec3(0.);", LIFE)
# бүх ургамал 3 шэйдэр хуваана (утсан дээр хурдан эхэлнэ), ялгаа нь тохируулгаараа
func _plant(k: String, how: String) -> ShaderMaterial:
	var w: Array = KIND[k]; var key := str(how, w, k in AFTER); if shared.has(key): return shared[key]
	if not shaders.has(how):
		var c: String = _haze((TLINE.replace("ALBEDO = vec3(.030, .038, .026);", "ALBEDO = mix(vec3(.030, .038, .026), FOGC, %s);" % OLD) if how == "line" else TREE) % FADE); var q := "smoothstep(1.6, .9, abs(dot(o.xz - hero.xz, vec2(fwd.y, -fwd.x))))"; assert(c.contains(q))
		c = c.replace(q, "(1. - smoothstep(1. + wide, 1.8 + wide, abs(dot(o.xz - hero.xz, vec2(fwd.y, -fwd.x))) - 1.4 * clamp(dz / max(dot(eye.xz - hero.xz, fwd), .3) - .1, 0., .9)))").replace("vis = 1. - .80 * cover(o);", "vis = 1. - mix(.82, 1., smoothstep(.12, .45, dot(o.xz - hero.xz, fwd) / max(dot(eye.xz - hero.xz, fwd), .3))) * cover(o);").replace("smoothstep(.8, 1.8, length(wp - eye))", "smoothstep(1.2, 2.8, length(wp - eye))").replace("length(wp - eye) < 1.8", "length(wp - eye) < 2.8").replace("SWAY", "sway").replace("TALL", "tall").replace("shader_type spatial;", "shader_type spatial; uniform float grow; uniform float sway; uniform float tall; uniform float wide; uniform float glow;")
		if how != "line": c = c.replace("ALBEDO = mix(c", "c *= mix(vec3(1.02, 1.0, .96), vec3(.70, .84, 1.08), %s); c *= 1. + .16 * bloom(wp.xz); c = mix(c, vc.rgb * (1.25 + .2 * sin(TIME * 1.8 + wp.x * 2. + wp.z)), glow * vc.a); ALBEDO = mix(c" % DUSK)
		c = c.replace("VERTEX.x += sin(TIME * 1.7", ("VERTEX *= mix(1., bloom(o.xz), grow); " if how == "small" else "if (grow > .5){ float gr = bloom(o.xz); VERTEX = mix(vec3(0., VERTEX.y * .96, 0.), VERTEX, gr * (1. + .22 * sin(gr * 3.14))); } ") + "VERTEX.x += sin(TIME * 1.7")
		if how == "small": c = c.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;").replace("void vertex(){ vec3 o = MODEL_MATRIX[3].xyz;", "void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX *= 1. - smoothstep(8.5, 10.5, min(length(o.xz - hero.xz), length(o.xz - eye.xz)));")
		var sh := Shader.new(); sh.code = c; shaders[how] = sh
	var m := ShaderMaterial.new(); m.shader = shaders[how]; m.set_shader_parameter("grow", 1.0 if k in AFTER else 0.0); m.set_shader_parameter("sway", w[0]); m.set_shader_parameter("tall", w[1]); m.set_shader_parameter("wide", w[2]); m.set_shader_parameter("glow", w[3])
	if how != "line": m.set_shader_parameter("tex", Tex.get_tex())
	mats.append(m); shared[key] = m; return m
func _grow(mesh: Mesh, mat: Material, line: Material) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = 8; mm.visible_instance_count = 0
	for m in [mat, line]:   # хүрээ нь тусдаа node: материалаа хуваана
		if m == null: continue
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3(-40, -5, -110), Vector3(80, 20, 140)); add_child(n)
	return mm
func _prop(mesh: Mesh, p: Vector3, k: String, to: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = mesh; n.position = p; n.material_override = _plant(k, "tree"); to.add_child(n); var o := MeshInstance3D.new(); o.mesh = mesh; o.material_override = _plant(k, "line"); n.add_child(o); return n
# камерт харагдах, ойрын нүднүүдийн ургамлыг л MultiMesh-д хийнэ
func _cull(hero: Vector3, eye: Vector3, cam: Camera3D) -> void:
	if eye.distance_to(seen[0]) < 0.5 and cam.global_basis.z.dot(seen[1].z) > 0.9995 and cam.global_basis.x.dot(seen[1].x) > 0.9: return
	seen = [eye, cam.global_basis]; var P := cam.get_frustum(); var near := []; var far := []; var low := []; var h := Vector2(hero.x, hero.z); var e := Vector2(eye.x, eye.z)
	for j in CZ:
		for i in CX:
			var c := Vector2(-28 + (i + .5) * CELL, BACK + (j + .5) * CELL); var a := minf(c.distance_to(h), c.distance_to(e)); if a > 19.5: continue
			var ok := true; for p in P: if p.distance_to(Vector3(c.x, 2.4, c.y)) - (absf(p.normal.x) + absf(p.normal.z)) * 3.9 - absf(p.normal.y) * 3.2 > 0.0: ok = false; break
			if not ok: continue
			if a < crisp: near.append(i + j * CX)
			else: far.append(i + j * CX)
			if a < 13.0: low.append(i + j * CX)
	for v in veg:
		if v[0] in AFTER and wave < 0.0: continue
		if v[0] in SMALL: _fill(v, v[3], low)
		elif v[4] == null: _fill(v, v[3], near + far)
		else: _fill(v, v[3], near); _fill(v, v[4], far)
func _fill(v: Array, mm: MultiMesh, cells: Array) -> void:
	var b := PackedFloat32Array(); var off: PackedInt32Array = v[1]; var all: PackedFloat32Array = v[2]
	for c in cells: if off[c + 1] > off[c]: b.append_array(all.slice(off[c] * 12, off[c + 1] * 12))
	var n := b.size() / 12; if n == 0 and mm.visible_instance_count == 0: return
	if n > mm.instance_count: mm.instance_count = n + n / 3
	b.resize(mm.instance_count * 12); mm.buffer = b; mm.visible_instance_count = n
func _mat(code: String, sway := 0.0, tall := 0.0) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code.replace("SWAY", "%.4f" % sway).replace("TALL", "%.2f" % tall).replace("FOGC", "vec3(%f, %f, %f)" % [fog.srgb_to_linear().r, fog.srgb_to_linear().g, fog.srgb_to_linear().b]); mats.append(m); return m
func _multi(mesh: Mesh, L: Array, k: String) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = L.size()
	for i in L.size(): mm.set_instance_transform(i, L[i])
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var small := k in ["grass", "flower"]
	var tall: float = {"pine": 3.0, "birch": 2.7, "bush": .7, "rock": .5}.get(k.trim_suffix("_far"), -50.0); n.material_override = _mat(TREE % FADE, 0.03 if small else 0.035, tall); n.material_override.set_shader_parameter("tex", Tex.get_tex())
	if small: n.material_override.shader.code = n.material_override.shader.code.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;")
	elif not k.ends_with("_far"): n.material_override.next_pass = _mat(TLINE % FADE, 0.035, tall)   # холын модонд хүрээгүй: хөнгөн
	n.custom_aabb = AABB(Vector3(-18, -2, -18), Vector3(36, 12, 36)); add_child(n)
func _soil_mat(both := false) -> ShaderMaterial:   # COLOR: r зам, g сүүдэр, b горхины ёроол, a мөөгний гэрэл
	var c := _haze(GROUND).replace("DEEPG", "(1. - .55 * bloom(wp.xz) * smoothstep(3., 6.4, distance(wp.xz, vec2(1.2, -57.5))) * step(wp.z, -50.) * step(-64., wp.z))"); if both: c = c.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;")
	c = c.replace("c *= mix(vec3(1.), vec3(.32, .40, .54), s);", "c = mix(c, mix(vec3(.16, .20, .19), vec3(.44, .47, .42), smoothstep(.42, .60, a)), smoothstep(.3, .7, COLOR.b + (a - .5) * .5)); c *= mix(vec3(1.), vec3(.34, .42, .58), s); c *= mix(vec3(1.04, 1.0, .95), mix(vec3(.66, .84, 1.10), vec3(.92, .95, 1.06), e), %s); c = mix(c, c * vec3(1.16, 1.20, 1.0) + vec3(.02, .03, .0), bloom(wp.xz) * step(wp.z, -44.)); c += vec3(.02, .30, .34) * COLOR.a * COLOR.a * (.8 + .5 * a);" % DUSK); var m := _mat(c); m.set_shader_parameter("tex", Tex.get_tex()); return m
func _soil() -> void:
	var nx: int = map.nx; var nz: int = map.nz; var H: PackedFloat32Array = map.h; var K: PackedByteArray = map.c; var st: float = map.s; var mat := _soil_mat(); var Q := 18
	for cj in range(0, nz - 1, Q):
		for ci in range(0, nx - 1, Q):   # 9 м-ийн хэсгүүд: харагдахгүй нь зурагдахгүй
			var w := mini(Q, nx - 1 - ci); var l := mini(Q, nz - 1 - cj); var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array()
			for j in range(cj, cj + l + 1):
				for i in range(ci, ci + w + 1):
					var a := j * nx + i; V.append(Vector3(map.x + i * st, H[a], map.z + j * st)); N.append(Vector3(H[a - (1 if i > 0 else 0)] - H[a + (1 if i < nx - 1 else 0)], 2.0 * st, H[a - (nx if j > 0 else 0)] - H[a + (nx if j < nz - 1 else 0)]).normalized()); C.append(Color8(K[a * 4], K[a * 4 + 1], K[a * 4 + 2], K[a * 4 + 3]))
					if i < ci + w and j < cj + l: var q := V.size() - 1; I.append_array([q, q + 1, q + w + 1, q + 1, q + w + 2, q + w + 1])
			var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
			var g := MeshInstance3D.new(); g.mesh = m; g.material_override = mat; add_child(g)
# горхи: ус урсана, эрэг дагуу хөөс
func _water() -> void:
	var s: PackedFloat32Array = map.stream; var n := s.size() / 2; var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var run := 0.0
	for i in n:
		var p := Vector2(s[i * 2], s[i * 2 + 1]); var a := maxi(i - 1, 0); var b := mini(i + 1, n - 1); var t := (Vector2(s[b * 2], s[b * 2 + 1]) - Vector2(s[a * 2], s[a * 2 + 1])).normalized(); if i > 0: run += p.distance_to(Vector2(s[a * 2], s[a * 2 + 1]))
		for k in 5: var f := k / 2.0 - 1.0; var q := p + Vector2(-t.y, t.x) * f * 1.12; V.append(Vector3(q.x, -0.19, q.y)); U.append(Vector2(f, run))
		if i > 0: for k in 4: var o := (i - 1) * 5 + k; I.append_array([o, o + 5, o + 1, o + 1, o + 5, o + 6])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var g := MeshInstance3D.new(); g.mesh = m
	g.material_override = _mat(_haze("shader_type spatial; render_mode unshaded, cull_disabled; " + Tex.GRASS + "uniform vec3 hero = vec3(0.); varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment(){ vec2 q = vec2(UV.x * 1.12, UV.y); float a = hee(vec2(q.x * .55, q.y * .16 - TIME * .10)); float b = hee(vec2(q.x * .40 + .4, q.y * .11 - TIME * .065)); float w = a + b - 1.; float e = abs(UV.x);
	vec3 c = mix(vec3(.030, .20, .30), vec3(.09, .42, .50), clamp(e * .8 + w * 1.6, 0., 1.)); c = mix(c, vec3(.62, .88, .92), smoothstep(.13, .20, w)); c = mix(c, vec3(.72, .92, .92), smoothstep(.70, .82, e + w * .45));
	float r = length(wp.xz - hero.xz); float rp = (1. - smoothstep(.20, .85, r)) * smoothstep(.55, .9, sin(r * 20. - TIME * 7.)) * step(hero.y, .55); c = mix(c, vec3(.80, .95, .96), rp * .8); c *= mix(vec3(1.), vec3(.80, .90, 1.05), %s); ALBEDO = mix(c, FOGC, %s); }" % [DUSK, FAR])); g.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(g)
# нисдэг гэрэл: Жангарыг тойрсон 44 цэг, боссын зүг олширно
func _flies() -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(.11, .11); mm.mesh = q; mm.instance_count = 44; var r := RandomNumberGenerator.new(); r.seed = 3
	for i in 44: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(r.randf() * 12, r.randf(), r.randf() * 12)))
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.custom_aabb = AABB(Vector3(-40, -5, -110), Vector3(80, 20, 140)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.material_override = _mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; uniform vec3 hero = vec3(0.); varying float k; varying float hue;
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; float id = o.x * 7.1 + o.z * 3.3; vec3 p = o + vec3(sin(TIME * .31 + id), 0., cos(TIME * .27 + id * 1.7)) * .9; p.xz = hero.xz + mod(p.xz - hero.xz, 12.) - 6.; p.y = hero.y - .1 + o.y * 1.7 + .18 * sin(TIME * .8 + id);
	k = (.45 + .55 * sin(TIME * 1.6 + id * 2.)) * step(fract(id * .37), .25 + .75 * clamp((-p.z - 6.) / 26., 0., 1.)) * (1. - smoothstep(4.5, 6., length(p.xz - hero.xz))); hue = fract(id); POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(p, 1.) + vec4(VERTEX.xy, 0., 0.)); }
void fragment(){ float r = length(UV - .5) * 2.; float g = max(0., 1. - r); ALBEDO = mix(vec3(.35, .95, .85), vec3(1., .85, .35), step(.6, hue)) * (g * g * .9 + smoothstep(.35, .15, r)) * max(k, 0.); }"); add_child(n)
# авдар: түлхүүртэй очиход онгойно, доторх нь (items.gd CHEST) урд нь унана. bag.gd step() дуудна
func keep() -> Dictionary: return {"chest": opened >= 0.0}
func restore(d: Dictionary) -> void: if d.get("chest", false): opened = 1.0; lid.rotation.x = -1.95
func chest_step(bag: Node, h: Vector3, d: float) -> void:
	told = maxf(0.0, told - d); var by := Vector2(h.x, h.z).distance_to(CHEST) < 1.05 and h.y < 1.0
	if opened < 0.0:
		if by and bag.have.has("tulhuur"): opened = 0.0; bag._give("tulhuur", -1); bag.say("tulhuur", "Авдар онгойлоо!")
		elif by and told <= 0.0: told = 6.0; bag.say("tulhuur", "Түгжээтэй. Түлхүүр нь хадан дээр бий")
	elif opened < 1.0:
		var was := opened; opened = minf(1.0, opened + d / 0.7); lid.rotation.x = -1.95 * (1.0 - pow(1.0 - opened, 3.0)) - 0.12 * sin(opened * PI)
		if was < 0.6 and opened >= 0.6: var L: Array = bag.I.CHEST; for i in L.size(): bag._lay(L[i], solve(Vector3(CHEST.x + (i - (L.size() - 1) / 2.0) * 0.8, 0, CHEST.y + 0.95)))
func follow(hero: Vector3, eye: Vector3) -> void:
	if not veg.is_empty(): var cam := get_viewport().get_camera_3d(); if cam: _cull(hero, eye, cam)
	var a := sky(); var c := Vector3(a.r, a.g, a.b)
	for m in mats: m.set_shader_parameter("hero", hero); m.set_shader_parameter("eye", eye); m.set_shader_parameter("wave", wave); m.set_shader_parameter("air", c)
func _single(mesh: Mesh, p: Vector3) -> void:
	var n := MeshInstance3D.new(); n.mesh = mesh; n.position = p; n.material_override = _mat(TREE % FADE, 0.0, -50.0); n.material_override.set_shader_parameter("tex", Tex.get_tex()); n.material_override.next_pass = _mat(TLINE % FADE, 0.0, -50.0); add_child(n)
# тавцангийн ард орвол Жангарыг халхалсан хэсэг нь нэвт харагдана (цэг бүрээр)
const CUT := "{ float cx = 1. - cover(vec3(wp.x, 0., wp.z)) * smoothstep(.1, .5, wp.z - hero.z); float a = min(cx,"
# хадан тавцан: хажуу нь чулуу, дээд тал нь өвс
func _cliff() -> void:
	var rng := RandomNumberGenerator.new(); rng.seed = 5; var L: Array[Vector2] = []; var c := BOX.get_center(); var hs := BOX.size * 0.5; var n := 84
	for i in n:   # захын цэгүүд: төвөөс туяагаар rim() = 0 хүртэл
		var a := Vector2.from_angle(i / float(n) * TAU) * Vector2(hs.x, hs.y); a = a.normalized(); var lo := 0.0; var hi := 6.0
		for k in 18:
			var m := (lo + hi) / 2
			if rim(c.x + a.x * m, c.y + a.y * m) < 0.0: lo = m
			else: hi = m
		L.append(c + a * lo)
	var rows := 6; var G: Array = []
	for r in rows + 1:
		var row: Array[Vector3] = []; var f := r / float(rows)
		for i in n:
			var o := (L[i] - c).normalized(); var climb := 1.0
			for s in SPOT: if absf(L[i].y - FACE) < 0.05 and absf(L[i].x - s[1]) < 0.5: climb = 0.25
			var out: float = (0.10 * (1.0 - f) + rng.randf_range(-0.05, 0.09)) * climb if r < rows else 0.0; var p := L[i] + o * out; var b := base(p.x, p.y) - 0.15; row.append(Vector3(p.x, lerpf(b, TOP, f) + (rng.randf_range(-0.07, 0.07) if r > 0 and r < rows else 0.0), p.y))
		G.append(row)
	var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray()
	for r in rows:
		for i in n:
			var j := (i + 1) % n; var tint := rng.randf_range(0.86, 1.12)
			for t in [[G[r][i], G[r + 1][i], G[r][j]], [G[r][j], G[r + 1][i], G[r + 1][j]]]:
				var nn: Vector3 = (t[2] - t[0]).cross(t[1] - t[0]).normalized(); if nn.dot(Vector3(t[0].x - c.x, 0, t[0].z - c.y)) < 0.0: nn = -nn; t = [t[0], t[2], t[1]]
				for v: Vector3 in t: V.append(v); N.append(nn); var g := clampf((v.y - TOP + 0.36) / 0.3, 0.0, 1.0); var k := Color(0.60, 0.57, 0.52).lerp(Color(0.36, 0.52, 0.22), g * 0.8) * tint * (0.78 + 0.22 * clampf(v.y / 1.2, 0.0, 1.0)); k.a = 0.0; C.append(k)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var q := MeshInstance3D.new(); q.mesh = m; q.material_override = _mat(_haze(TREE.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;") % FADE).replace("{ float a = min(vis,", CUT), 0.0, 1.5); q.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(q)
	V = PackedVector3Array(); N = PackedVector3Array(); C = PackedColorArray(); var ring := [0.0, 0.45, 0.8, 1.0]
	for r in 3:
		for i in n:
			var j := (i + 1) % n; var P := [L[i], L[j]]; var w := []
			for f in [ring[r], ring[r + 1]]: for p: Vector2 in P: var x := c + (p - c) * float(f); w.append(Vector3(x.x, TOP, x.y))
			for k in [0, 1, 2, 1, 3, 2]: V.append(w[k]); N.append(Vector3.UP); C.append(Color(0.22 if r == 2 and k > 1 else 0.0, 0, 0, 0))
	A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; m = ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var t := MeshInstance3D.new(); t.mesh = m; t.material_override = _soil_mat(true); var g: ShaderMaterial = t.material_override; g.shader.code = g.shader.code.replace("void fragment(){", FADE.replace("uniform vec3 hero = vec3(0.); ", "").replace("TALL", "1.5") + " void fragment(){ float cv = 1. - cover(vec3(wp.x, 0., wp.z)) * smoothstep(.1, .5, wp.z - hero.z); if (cv < .99 && cv < dith(FRAGCOORD.xy)) discard;"); add_child(t)
# мод, чулуу, хананаас түлхэж гаргана, талбайн ирмэгээр хязгаарлана. feet: хөлийн өндөр (дээгүүр нь үсэрч болно)
func move(to: Vector3, feet := 0.0) -> Vector3:
	var q := Vector2(to.x, to.z)
	for k in 3:
		for s in grid.get(Vector2i((q / 2.0).floor()), []):
			if feet > s[2] or (s[3] and feet < TOP - 0.25): continue
			var d: Vector2 = q - s[0]; var r: float = s[1] + 0.17
			if d.length() < r: q = s[0] + (d.normalized() if d.length() > 0.001 else Vector2.RIGHT) * r
		if feet < TOP - 0.25:
			var e := rim(q.x, q.y); if e < 0.2: q += Vector2(rim(q.x + .02, q.y) - rim(q.x - .02, q.y), rim(q.x, q.y + .02) - rim(q.x, q.y - .02)).normalized() * (0.2 - e)
		var o := edge(q); if o > 0.0: q -= Vector2(edge(q + Vector2(.02, 0)) - edge(q - Vector2(.02, 0)), edge(q + Vector2(0, .02)) - edge(q - Vector2(0, .02))).normalized() * o
	return Vector3(q.x, height(q.x, q.y), q.y)
func solve(p: Vector3) -> Vector3: return move(p, height(p.x, p.z))
# ойрхон авирах газар: [төрөл, x] эсвэл []
static func spot(p: Vector3) -> Array:
	if p.y > 1.0 or rim(p.x, p.z) > 1.2 or p.z < FACE or p.z > FACE + 0.62: return []
	for s in SPOT: if absf(p.x - s[1]) < 0.42: return s
	return []
