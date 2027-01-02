# Нэгдүгээр бүлгийн урт ой: зах -> гурван салаа -> анчны гэр -> хадан даваа -> гол -> хавцал -> сахиулын нутаг -> ойн гүн -> ойн зах. height(x, z) газрын өндөр (даваа, гүүртэй), move() мод, чулуу, хананд мөргөх, ирмэгээс гарахгүй.
# Газрын зураг env/forest.bin, давааны хад env/davaa.glb: tools/build_map.py. Загвар env/forest.glb (build_forest.py), env/shine.glb (build_shine.py). Зөвхөн ойрын, камерт харагдах ургамлыг зурна (_cull).
# Ой хойшоо хатна: wilt(z); ой сэргэхэд bloom() арилгана (LIFE).
# arena.gd үүнээс удамшина: TREE, GROUND, _multi, _mat, meshes-ийг тэнд ч хэрэглэдэг.
extends Node3D
# ---- газрын зураг: бүх байрлал (x, z); хойд зүг нь хасах. tools/build_map.py эндээс уншиж env/forest.bin үүсгэнэ: өөрчилбөл түүнийг дахин ажиллуулна
const DECK := 0.03                   # гүүрний банзны өндөр
const FOG := Color(0.34, 0.50, 0.60)
const BRIDGE := Vector2(-2.6, -17.0)     # жижиг горхины гүүр, урт нь z дагуу
# Мөнхийн нуугдсан газар (гуалингийн цаана), ярих үеийн хоёрын байр (munkh.gd)
const NOOK := Vector2(3.72, -7.46)       # хөндий гуалингийн төв
const MUNKH_SPOT := Vector2(3.02, -7.92)
const TALK_J := Vector2(2.02, -7.66)
const TALK_M := Vector2(2.62, -7.72)
# хар тэмдэгтэй мод, анчны суудалтай мод, исгэрээгээр нээгдэх ороонго SEAL, цаадах нууц чөлөө SECRET (signs.gd)
const MARK := Vector2(0.6, -12.1)
const SEAT := Vector2(-2.9, -20.75)
const SEAL := Vector2(14.55, -12.7)
const SECRET := Vector2(18.1, -12.9)
const SECRET_R := 2.1
const DEER := Vector2(11.6, -10.6)
const LOG := Vector2(-9.2, -12.8)
# Оньсого 1: гурван салаа. TRAIL[салаа][зүүн, дунд, баруун] жим; TRUE_[салаа] нь зөв жим. Буруу жимийн үзүүр нь салаа руугаа буцаана
const FORK: Array[Vector2] = [Vector2(1.0, -31.0), Vector2(-2.5, -42.0), Vector2(2.5, -53.0)]
const FORK_R := 2.7
const TRAIL: Array = [
	[[Vector2(1.0, -31.0), Vector2(-1.6, -33.6), Vector2(-4.0, -36.5), Vector2(-4.0, -39.5), Vector2(-2.5, -42.0)], [Vector2(1.0, -31.0), Vector2(1.2, -34.0), Vector2(2.0, -36.6), Vector2(1.7, -38.6)], [Vector2(1.0, -31.0), Vector2(4.0, -32.8), Vector2(6.8, -35.0), Vector2(8.3, -37.6)]],
	[[Vector2(-2.5, -42.0), Vector2(-5.4, -43.8), Vector2(-8.2, -46.0), Vector2(-9.2, -48.8)], [Vector2(-2.5, -42.0), Vector2(-2.7, -45.0), Vector2(-3.8, -47.6), Vector2(-3.4, -49.6)], [Vector2(-2.5, -42.0), Vector2(0.4, -44.0), Vector2(3.4, -46.2), Vector2(3.8, -49.8), Vector2(2.5, -53.0)]],
	[[Vector2(2.5, -53.0), Vector2(-0.6, -54.8), Vector2(-3.4, -57.6), Vector2(-3.0, -61.0), Vector2(-1.5, -64.0)], [Vector2(2.5, -53.0), Vector2(2.6, -56.0), Vector2(3.6, -58.6), Vector2(3.0, -60.8)], [Vector2(2.5, -53.0), Vector2(5.4, -54.6), Vector2(8.2, -56.6), Vector2(9.6, -59.4)]]]
const TRUE_ := [0, 2, 0]
# Оньсого 2: анчны гэр (хаалга нь урагшаа), хойд гарцын ороонго
const GER := Vector2(0.2, -77.4)
const GER_R := 1.9
const VINE := Vector2(5.0, -82.4)
# Хадан даваа: хоёр шат хана. z: урд нүүр, top: дээд талын өндөр, at: авирах газрууд [төрөл, x]. Хэлбэр нь forest.bin-д (terr)
const WALL := [{"z": -96.0, "top": 1.9, "at": [["ladder", -8.0], ["holds", -4.4]]}, {"z": -100.6, "top": 3.8, "at": [["rope", -6.9], ["holds", -2.6]]}]
const CAMP := Vector2(-1.4, -98.4)       # дундын тавцан дээрх хуучин түүдэг
const OVOO := Vector2(-7.6, -104.0)
const VISTA := Vector2(-4.2, -105.6)     # давааны орой: ой бүхэлдээ харагдана
const DETOUR: Array[Vector2] = [Vector2(4.2, -90.4), Vector2(9.0, -93.6), Vector2(12.0, -99.0), Vector2(12.4, -107.0), Vector2(9.0, -113.6), Vector2(3.0, -118.0)]   # голын эргээр тойрох зам
const RIVER: Array[Vector2] = [Vector2(29.0, -88.0), Vector2(21.0, -93.5), Vector2(17.4, -101.0), Vector2(17.6, -110.0), Vector2(14.0, -118.6), Vector2(7.0, -125.4), Vector2(0.0, -127.4), Vector2(-9.0, -126.4), Vector2(-17.0, -129.0), Vector2(-29.0, -130.0)]
const RIVER_R := 2.0
const SHOP := Vector2(6.6, -117.4)       # наймаачин, тэмээ
const CHEST := Vector2(-7.0, -119.0)     # авдар
const ANCIENT := Vector2(-9.2, -121.0)   # өвөг мод
const RUIN := Vector2(-2.6, -127.2)      # нурсан гүүр
const DOCK: Array[Vector2] = [Vector2(1.6, -124.6), Vector2(1.6, -130.2)]   # сал: урд, хойд эрэг
const CUB := Vector2(4.2, -133.4)        # шархтай бэлтрэг
# Оньсого 4: хавцлын аман дахь гурван хөшөө
const STATUE: Array[Vector2] = [Vector2(-1.55, -150.3), Vector2(0.0, -150.7), Vector2(1.55, -150.3)]
# хавцал: Урт цагаан мангас, баригдсан хүмүүсийн тор (хоёр хөшөөний хооронд)
const BOSS_SPOT := Vector2(0.0, -172.0)
const NET := Vector2(-3.3, -175.15)
const NET_R := 1.12
# Хонгор (hongor.gd, ard.gd): морь нь чөлөөнд хүлээнэ, өөрөө хавцлын нарийн амыг барина
const GLEN := Vector2(11.0, -154.0)
const HORSE := GLEN + Vector2(0.25, -0.45)
const HORSE_YAW := -60.0
const VALLEY: Array[Vector2] = [Vector2(4.6, -170.4), Vector2(9.0, -167.6), Vector2(12.2, -161.6), Vector2(11.0, -154.0)]   # боссын талбайгаас морь руу
const HOLD := Vector2(0.45, -185.9)      # Хонгорын зогсох газар: хойд хоолой
const AMAN := Vector2(0.0, -183.0)       # Хонгорын барьж зогсдог нарийн ам
# Алтанцээж, сүүдрийн оньсого (tseej.gd): чөлөө газрын төв, хаалгатай хад (урд талынх нь гол), толин чулуу 1-3, хөшөө [хүн, шувуу, хүн], гал, суух газар, ярих үеийн хоёрын байр
const SEER := Vector2(-2.2, -194.0)
const DOOR := SEER + Vector2(0.0, -3.2)
const MIRROR: Array[Vector2] = [SEER + Vector2(-0.7, 3.1), SEER + Vector2(3.5, 1.8), SEER + Vector2(-1.88, 0.23)]
const STONES: Array[Vector2] = [SEER + Vector2(-1.17, -2.2), SEER + Vector2(-1.21, -1.0), SEER + Vector2(-0.26, -1.6)]
const FIRE := SEER + Vector2(2.25, -0.75)
const SEER_SPOT := SEER + Vector2(2.82, -1.45)
const SEER_J := SEER + Vector2(1.4, -0.35)
const SEER_M := SEER + Vector2(2.0, 0.15)
# Сахиулын нутаг: дөрвөн оньсого, чулуун хаалга
const LAND := Rect2(-14.5, -251.5, 29.0, 50.5)
const OVOO5 := Vector2(-7.6, -211.5)
const SHAGAI := Vector2(9.0, -221.0)
const JIL := Vector2(-7.4, -233.5)
const JIL_R := 2.9
const SWAMP := Vector2(8.6, -243.0)
const NUUTS := Vector2(-1.3, -219.8)      # нууц сүүдэр (nuuts.gd): ганц мод, гурван чулуу
const GATE := Vector2(0.0, -253.6)       # дөрвөн дэнтэй чулуун хаалга
# ойн гүн: чулуун хаалганы цаана хавцал замаар орох дугуй талбай, Ойн аварга голд нь
const AVARGA_SPOT := Vector2(1.2, -268.5)
const GORGE := 1.9                   # хавцлын хагас өргөн
const DEEP := 7.4                    # гүний талбайн радиус
# гарах зам (road.gd): Ойн аваргын цаана хавцал ROAD (төв шугам, хагас өргөн LANE_R), хаалт том чулуу BOULDER, төгсгөлд нь ойн зах RIM (радиус RIM_R)
const ROAD: Array[Vector2] = [Vector2(1.2, -268.5), Vector2(-0.6, -278.4), Vector2(-3.4, -284.6), Vector2(-1.2, -293.0)]
const LANE_R := 1.75
const BOULDER := Vector2(-0.55, -278.1)
const RIM := Vector2(-1.2, -294.6)
const RIM_R := 5.2
const MOB_SPOTS: Array[Vector2] = [Vector2(-3.6, 1.2), Vector2(-6.2, -2.9), Vector2(6.0, -9.6), Vector2(-1.5, -64.0), Vector2(3.0, -87.4), Vector2(12.2, -103.0), Vector2(-1.4, -140.2), Vector2(0.0, -160.0)]
var mats: Array[ShaderMaterial] = []
var solid: Array = []                # [төв, радиус, дээд өндөр]
var shade: Array = []                # модны сүүдэр: [төв, радиус, хүч]
# дүрийг халхалсан модыг цэгчилж нэвт харуулна
const FADE := "uniform vec3 hero = vec3(0.); uniform vec3 eye = vec3(0., 5., 5.); uniform vec2 fwd = vec2(0., 1.); varying float vis;
float cover(vec3 o){ float dz = dot(o.xz - hero.xz, fwd); float ray = hero.y + dz * (eye.y - hero.y) / max(dot(eye.xz - hero.xz, fwd), .3) - o.y; return smoothstep(1.6, .9, abs(dot(o.xz - hero.xz, vec2(fwd.y, -fwd.x)))) * smoothstep(-1.3, -.6, dz) * (1. - smoothstep(TALL, TALL + .7, ray)); }
float dith(vec2 f){ return fract(52.9829189 * fract(dot(floor(f), vec2(.06711056, .00583715)))); }"
const Tex := preload("res://tex.gd")
const TREE := "shader_type spatial; render_mode unshaded; " + Tex.GRASS + "uniform float grain = 1.; varying vec3 wp; varying vec3 wn; varying vec4 vc; %s
void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; VERTEX.x += sin(TIME * 1.7 + o.x * 2. + o.z + VERTEX.y) * COLOR.a * SWAY; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vis = 1. - .80 * cover(o); vc = COLOR; }
void fragment(){ float a = min(vis, smoothstep(.8, 1.8, length(wp - eye))); if (a < .99 && a < dith(FRAGCOORD.xy)) discard;
	vec3 n = normalize(wn); float l = dot(n, normalize(vec3(-.42, .62, .66))); vec3 c = pow(vc.rgb, vec3(1.45)); float t = hee((abs(n.y) > .6 ? wp.xz : wp.xy + wp.zz * .7) * .75) - .5; t *= grain; l += t * 1.1; c *= 1. + t * 1.5;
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
	float s = COLOR.g;   // дүрийн сүүдрийг suuder.gd зурна
	c *= mix(vec3(1.), vec3(.32, .40, .54), s); ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz)));
}"
# хадан давааны шат i (0, 1): ирмэг хүртэлх зай (дотор талд сөрөг)
static func terr(i: int, x: float, z: float) -> float:
	if z > -93.5 or z < -110.0 or x < -14.0 or x > 4.0: return 9.0
	if map.is_empty(): map = _map()
	var u: float = (x + 14.0) / 0.25; var v: float = (z + 110.0) / 0.25; var n: int = map.tn; var a := clampi(int(u), 0, n - 2); var b := clampi(int(v), 0, map.tm - 2); u = clampf(u - a, 0.0, 1.0); v = clampf(v - b, 0.0, 1.0); var T: PackedByteArray = map.terr[i]; var k := (b * n + a) * 2
	return ((T.decode_s16(k) * (1.0 - u) + T.decode_s16(k + 2) * u) * (1.0 - v) + (T.decode_s16(k + n * 2) * (1.0 - u) + T.decode_s16(k + n * 2 + 2) * u) * v) * 0.001
static func rim(x: float, z: float) -> float: return terr(0, x, z)   # хадан даваа хүртэлх зай
static func level(x: float, z: float) -> int: return 0 if terr(0, x, z) >= 0.0 else (2 if terr(1, x, z) < 0.0 else 1)
static func on_bridge(x: float, z: float) -> bool: return absf(x - BRIDGE.x) < 0.66 and absf(z - BRIDGE.y) < 1.86
static func height(x: float, z: float) -> float:
	if z < -93.5 and z > -106.4: var l := level(x, z); if l > 0: return WALL[l - 1].top
	return maxf(DECK, base(x, z)) if on_bridge(x, z) else base(x, z)
# талбайн ирмэг хүртэлх зай (дотор талд сөрөг): хэлбэр нь tools/build_map.py ZONES
static func edge(q: Vector2) -> float:
	if map.is_empty(): map = _map()
	var nx: int = map.nx; var u: float = (q.x - map.x) / map.s; var v: float = (q.y - map.z) / map.s; var i := clampi(int(u), 0, nx - 2); var j := clampi(int(v), 0, map.nz - 2); u = clampf(u - i, 0.0, 1.0); v = clampf(v - j, 0.0, 1.0); var E: PackedByteArray = map.e; var k := (j * nx + i) * 2
	return ((E.decode_s16(k) * (1.0 - u) + E.decode_s16(k + 2) * u) * (1.0 - v) + (E.decode_s16(k + nx * 2) * (1.0 - u) + E.decode_s16(k + nx * 2 + 2) * u) * v) * 0.001
static func seg(q: Vector2, a: Vector2, b: Vector2) -> float: var d := b - a; return q.distance_to(a + d * clampf((q - a).dot(d) / d.length_squared(), 0.0, 1.0))
# env/forest.bin: газрын өндөр, өнгө, ирмэгийн зай, давааны шат, саад, гол горхи, ургамлын байрлал (шахсан: _cell тайлна)
static var map := {}
static func _map() -> Dictionary:
	var f := FileAccess.open("res://env/forest.bin", FileAccess.READ); var m := {"nx": f.get_32(), "nz": f.get_32(), "x": f.get_float(), "z": f.get_float(), "s": f.get_float(), "cz": f.get_32(), "back": f.get_float()}; var n: int = m.nx * m.nz
	var H := f.get_buffer(n * 2); var h := PackedFloat32Array(); h.resize(n); for i in n: h[i] = H.decode_s16(i * 2) * 0.001
	m.h = h; m.c = f.get_buffer(n * 4); m.e = f.get_buffer(n * 2); m.tn = f.get_32(); m.tm = f.get_32(); f.get_buffer(12); m.terr = [f.get_buffer(m.tn * m.tm * 2), f.get_buffer(m.tn * m.tm * 2)]; m.solid = f.get_buffer(f.get_32() * 20).to_float32_array(); m.water = []
	for i in 2: var c := f.get_32(); var w := f.get_float(); m.water.append([w, f.get_buffer(c * 8).to_float32_array()])
	m.kind = {}
	for i in f.get_32(): var k := f.get_buffer(f.get_32()).get_string_from_utf8(); var c := f.get_32(); m.kind[k] = [f.get_buffer((CX * int(m.cz) + 1) * 4).to_int32_array(), f.get_buffer(c * 12)]
	return m
static func base(x: float, z: float) -> float:   # торны гурвалжин дээр яг: хөл газарт шигдэхгүй
	if map.is_empty(): map = _map()
	var h: PackedFloat32Array = map.h; var nx: int = map.nx; var u: float = (x - map.x) / map.s; var v: float = (z - map.z) / map.s; var i := clampi(int(u), 0, nx - 2); var j := clampi(int(v), 0, map.nz - 2); u = clampf(u - i, 0.0, 1.0); v = clampf(v - j, 0.0, 1.0); var a := j * nx + i
	if u + v < 1.0: return h[a] + u * (h[a + 1] - h[a]) + v * (h[a + nx] - h[a])
	return h[a + nx + 1] + (1.0 - u) * (h[a + nx] - h[a + nx + 1]) + (1.0 - v) * (h[a + 1] - h[a + nx + 1])
static func normal(x: float, z: float) -> Vector3: var e := 0.25; return Vector3(base(x - e, z) - base(x + e, z), 2.0 * e, base(x, z - e) - base(x, z + e)).normalized()
# ойн хатсан байдал 0..1 (tools/build_map.py wilt()-тэй ижил)
static func wilt(z: float) -> float: var n := -z; return 0.5 * smoothstep(26.0, 110.0, n) + 0.45 * smoothstep(105.0, 152.0, n) - 0.2 * smoothstep(196.0, 204.0, n) + 0.25 * smoothstep(248.0, 262.0, n) - 0.8 * smoothstep(279.0, 296.0, n)

var fog := FOG
func _ready() -> void: build()
func meshes() -> Dictionary:
	var mesh := {}
	for f in ["env", "forest", "shine", "davaa"]:   # forest.glb-ийн pine, birch, rock, bush нь хуучныг орлоно
		var g: Node3D = load("res://env/%s.glb" % f).instantiate()
		for m in g.find_children("*", "MeshInstance3D", true, false): mesh[String(m.name)] = m.mesh
		g.free()
	return mesh

# ---- ой
const CELL := 4.0                    # ургамлыг 4 м-ийн нүдээр хуваасан: CX x map.cz нүд, (-28, map.back)-аас
const CX := 14
const ALL := 340.0                   # wave ийм бол ой бүхэлдээ сэргэсэн
const NEARS := Vector2(9.0, 17.0)    # манан хэдэн м-ээс эхэлж, хаана бүрхэх. Давааны оройд reach-ээр сунгана
const FAR := "smoothstep(9. * reach, 17. * reach, length(wp.xz - hero.xz))"
const OLD := "smoothstep(9.5, 16., length(wp.xz))"
const DUSK := "dusk(wp.xz)"          # хойшоо бүрий; ой сэргэхэд арилна
# ой сэргэх: wave = Ойн аваргаас тэлэх долгионы радиус (м), -1 бол эхлээгүй; lamp = асаасан дэнгийн эргэн тойрон (x, z, радиус). air = манан, тэнгэрийн өнгө (sky). murk = газраар мөлхөх хар манан
const LIFE := "uniform vec3 hero = vec3(0.); uniform float reach = 1.; uniform float wave = -1.; uniform vec4 lamp[4]; uniform vec3 air = vec3(.34, .50, .60);
float bloom(vec2 q){ float b = smoothstep(0., 6., wave - distance(q, vec2(1.2, -268.5))); for (int i = 0; i < 4; i++) b = max(b, smoothstep(0., 3., lamp[i].z - distance(q, lamp[i].xy))); return b; }
float wilt(vec2 q){ float n = -q.y; return (.5 * smoothstep(26., 110., n) + .45 * smoothstep(105., 152., n) - .2 * smoothstep(196., 204., n) + .25 * smoothstep(248., 262., n) - .8 * smoothstep(279., 296., n)) * (1. - bloom(q)); }
float dusk(vec2 q){ return clamp(.36 * smoothstep(8., 40., -q.y) + .30 * wilt(q), 0., 1.) * (1. - .92 * bloom(q)); }
float curl(vec2 q){ vec2 p = q * .55 + vec2(TIME * .10, -TIME * .07); float a = sin(p.x + 1.7 * sin(p.y * .8 + TIME * .13)) * sin(p.y * 1.3 + 1.3 * sin(p.x * .9 - TIME * .11)); p = q * 1.7 + vec2(-TIME * .16, TIME * .12); return .5 + .36 * a + .14 * sin(p.x + 1.5 * sin(p.y)) * sin(p.y * 1.2 + sin(p.x * 1.4)); }
float murk(vec2 q, float h){ float w = wilt(q); if (w < .22) return 0.; w *= 1. - .55 * smoothstep(-198., -204., q.y) * smoothstep(-252., -247., q.y); return smoothstep(.20, .9, w) * smoothstep(.80 - .32 * w, 1.02, curl(q) + .10 * w) * smoothstep(.95, .05, h) * .80; }
uniform float dawn = 0.;
vec3 tint(vec3 c, vec2 q){ if (dawn > 0.) c = mix(c, dot(c, vec3(.30, .55, .15)) * vec3(.92, .68, 1.55), dawn * .82) * (1. - .14 * dawn); return c * mix(vec3(1.), vec3(.62, .96, 1.16), smoothstep(-198., -204., q.y) * smoothstep(-256., -248., q.y) * (1. - bloom(q))); }
uniform float bow = 0.; uniform vec4 zam[8]; uniform vec4 gust = vec4(0.);
vec3 wind_(vec2 q){ if (gust.y <= 0.) return vec3(0.); vec2 d = vec2(0.); float s = 0.; float w = 0.; float m = 99.;
	for (int i = 0; i < 7; i++){ vec2 e = zam[i + 1].xy - zam[i].xy; float l = max(length(e), .01); e /= l; float u = dot(q - zam[i].xy, e); float c = clamp(u, 0., l); vec2 r = q - zam[i].xy - e * c; float k = dot(r, r); m = min(m, k); k = 1. / (k + .4); k *= k; if (i > 0) u = max(u, 0.); if (i < 6) u = min(u, l); d += e * k; s += (zam[i].z + u) * k; w += k; }
	s /= w; float x = gust.x - s + .55 * sin(q.x * 1.1 + q.y * .7) + .30 * sin(q.y * 1.9 - q.x * 1.3); float g = smoothstep(0., .8, x) * (.20 + .80 * pow(.5 + .5 * cos((x - .9) * 2.2), 1.4)) * (1. - .30 * smoothstep(3., 5., x)) * (1. - smoothstep(8., 13., x)) * (1. - smoothstep(gust.z, gust.z + 1.6, s)); return vec3(normalize(d + vec2(.0001)), g * gust.y * (1. - .75 * smoothstep(2.8, 6.5, sqrt(m) * gust.w))); }   // салхи (salhi.gd): zam жимийн 8 цэг (x, z, хэддэх метр), gust: давалгааны урд захын метр, хүч, хаана дуусах, нарийн (өргөн дэлгэцэд өргөн). Буцаах нь зүг, хүч 0..1. salhi.gd feel()-тэй ИЖИЛ байх ёстой
vec3 lean_(mat4 M, vec3 v, vec3 g){ float id = M[3].x * 5.1 + M[3].z * 3.7; float h = max((M * vec4(v, 0.)).y, 0.); float a = g.z * (1.25 + .20 * sin(TIME * 10. + id) + .10 * sin(TIME * 17. + id * 1.7)) * (.35 + .65 * min(h * 5., 1.)); float f = h * g.z * .16 * sin(TIME * 13. + id * 2.3); return transpose(mat3(M)) * vec3(g.x * h * sin(a) - g.y * f, h * (cos(a) - 1.), g.y * h * sin(a) + g.x * f) / dot(M[0].xyz, M[0].xyz); }   // намхан ургамал: үндсээрээ эргэж тонгойно
vec3 toss_(mat4 M, vec3 v, float a, vec3 g){ vec3 p = (M * vec4(v, 0.)).xyz; float f = sin(TIME * 12. + p.x * 9. + p.y * 7.) * .55 + sin(TIME * 19. - p.z * 11. + p.x * 5.) * .45; float k = a * g.z * (1. + .25 * sin(TIME * 5. + M[3].x * 2.)); return transpose(mat3(M)) * vec3(g.x * k * 5.5 - g.y * f * k * .9, f * k * .8 - k * .9, g.y * k * 5.5 + g.x * f * k * .9) / dot(M[0].xyz, M[0].xyz); }   // мод, бут: титэм нь түлхэгдэж, навч нь дэрвэнэ
vec3 bend_(mat4 M, vec3 v){ vec3 o = M[3].xyz; if (bow <= 0. || o.z > -270. || o.z < -294.) return vec3(0.); float x = o.z > -278.4 ? mix(1.2, -.6, (-268.5 - o.z) / 9.9) : (o.z > -284.6 ? mix(-.6, -3.4, (-278.4 - o.z) / 6.2) : mix(-3.4, -1.2, clamp((-284.6 - o.z) / 8.4, 0., 1.))); float s = length(M[0].xyz); float h = v.y * s; float k = bow * smoothstep(7., 2., abs(o.x - x)) * smoothstep(-270., -273., o.z) * h * h * .105; vec3 w = vec3(sign(o.x - x) * k, -k * h * .16, 0.); return transpose(mat3(M)) * w / (s * s); }   // сахиул зам нээхэд моднууд хоёр тийш бөхийнө
vec3 smoke(vec2 q){ return mix(vec3(.040, .026, .066), vec3(.135, .098, .190), smoothstep(.55, .95, curl(q + vec2(.35, .2)))); }
"
const FOG2 := Color(0.60, 0.79, 0.86)
# тэнгэр, манангийн өнгө z дагуу: ногоон зах -> бүүдгэр -> хавцал -> сахиулын хөх гэрэл -> гүн -> ойн зах
const SKY := [[-26.0, Color(0.34, 0.50, 0.60)], [-78.0, Color(0.37, 0.46, 0.49)], [-125.0, Color(0.31, 0.34, 0.38)], [-150.0, Color(0.25, 0.225, 0.32)], [-196.0, Color(0.24, 0.23, 0.33)], [-205.0, Color(0.12, 0.31, 0.42)], [-248.0, Color(0.12, 0.29, 0.40)], [-262.0, Color(0.27, 0.24, 0.35)], [-280.0, Color(0.30, 0.29, 0.38)], [-297.0, Color(0.44, 0.56, 0.62)]]
var wave := -1.0
var bow := 0.0                       # ойгоос гарах зам нээгдсэн 0..1
func set_bow(v: float) -> void:
	if v == bow: return
	bow = v; for m in mats: m.set_shader_parameter("bow", v)
var dawn := 0.0                      # эхний агшин: киноны нил ягаан өнгө 0..1 (ehlel.gd)
var dusk := 0.0                      # төгсгөлийн кино: 0 өдөр, .4 алтан үдэш, 1 хүйтэн хөх бүрий (kino.gd). Утас: kino.gd tone, PC: orchin.gd
var lamps := PackedVector4Array([Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO])
var view := 1.0                      # график, тулааны хөнгөлөлт (grafik.gd): манан, холын ургамал үүгээр ойртоно
var thin := 1.0; var near_ := 13.0   # өвс, цэцгийн хэдэн хувийг, хэдэн м хүртэл
var vast := 0.0                      # үзэгдэлд хол харах зай (davaa.gd, road.gd), 0 бол манангийн цаадахыг зурахгүй
var reach := 1.0                     # манангийн зай: давааны оройд сунгаж, ой бүхэлдээ харагдана (davaa.gd)
var gaze := INF                      # үзэгдэлд тэнгэрийн өнгийг өөр z-ийнхээр авах (davaa.gd)
var here := Vector2.ZERO             # Жангарын байр (x, z)
var env: Environment                 # арын өнгийг нь follow() шинэчилнэ
func sky() -> Color:
	var c: Color = SKY[-1][1]; var z := gaze if gaze != INF else here.y
	for i in SKY.size(): if z >= SKY[i][0]: c = SKY[0][1] if i == 0 else SKY[i][1].lerp(SKY[i - 1][1], (z - SKY[i][0]) / (SKY[i - 1][0] - SKY[i][0])); break
	var b := clampf((wave - here.distance_to(AVARGA_SPOT) + 4.0) / 12.0, 0.0, 1.0); for l in lamps: b = maxf(b, 0.35 * smoothstep(-1.0, 3.0, l.z - here.distance_to(Vector2(l.x, l.y))))
	return c.lerp(FOG2, b).lerp(Color(0.43, 0.25, 0.60), dawn)
# төрөл: [найгах, нэвт харагдах өндөр, өргөн, гэрэлтэх]
const KIND := {"pine": [.035, 3.3, .35, 0.0], "scots": [.03, 3.7, .35, 0.0], "larchy": [.035, 3.1, .35, 0.0], "larchg": [.035, 3.2, .35, 0.0], "birch": [.035, 2.9, .35, 0.0], "dead": [.02, 2.9, .35, 0.0], "husk": [.03, 3.3, .35, 0.0], "crag": [0.0, 2.6, .5, 0.0], "avmod": [0.0, 9.0, .9, 1.0], "broot": [.02, .5, 0.0, 0.0], "stump": [0.0, .3, 0.0, 0.0], "reed": [.05, -50.0, 0.0, 0.0], "cone": [0.0, -50.0, 0.0, 0.0],  "ancient": [.03, 4.2, 1.9, 0.0], "rock": [0.0, .5, 0.0, 0.0], "step": [0.0, -50.0, 0.0, 0.0], "bush": [.03, .7, 0.0, 0.0],
	"shroom": [0.0, .1, 0.0, 1.0], "gate": [0.0, 3.3, 2.2, 0.0], "menhir": [0.0, 1.4, 0.0, 1.0], "deerstone": [0.0, 1.7, 0.0, 0.0], "ovoo": [.05, -50.0, 0.0, 0.0], "log": [0.0, .3, .8, 0.0], "fern2": [.02, -50.0, 0.0, .8], "leaf": [.05, 2.9, .75, 0.0], "spring": [.03, -50.0, 0.0, 0.0], "grass": [.03, -50.0, 0.0, 0.0], "fern": [.03, -50.0, 0.0, 0.0], "flower": [.03, -50.0, 0.0, 0.0]}
const SMALL := ["grass", "fern", "flower", "spring", "reed"]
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
	for i in range(0, S.size(), 5): _block(Vector2(S[i], S[i + 1]), S[i + 2], S[i + 3], int(S[i + 4]))
	for s in [-1, 1]: for i in 18: _block(BRIDGE + Vector2(s * 0.60, -1.7 + i * 0.2), 0.05, 0.45)   # гүүрний хашлага
	_block(CHEST + Vector2(-.2, 0), .26, 9.0); _block(CHEST + Vector2(.2, 0), .26, 9.0)
	for k in map.kind:
		var small: bool = k in SMALL; var v: Array = [k, map.kind[k][0], {}, _grow(mesh[k], _plant(k, "small" if small else "tree"), null if small else _plant(k, "line")), null]
		if mesh.has(k + "_lo"): v[4] = _grow(mesh[k + "_lo"], _plant(k, "tree"), null)
		veg.append(v)
	_bed(mesh.flower); _soil(); for w in map.water: _water(w)
	_cliff(); _creep(); _flies(); _prop(mesh.bridge, Vector3(BRIDGE.x, DECK, BRIDGE.y), "log", self)
	for i in WALL.size(): for a in WALL[i].at: _prop(mesh[a[0]], Vector3(a[1], (base(a[1], WALL[i].z + .3) if i == 0 else WALL[i - 1].top) - 0.02, WALL[i].z), "step", self)
	var lg := _prop(mesh.log, Vector3(NOOK.x, base(NOOK.x, NOOK.y) - 0.03, NOOK.y), "step", self); lg.scale = Vector3(0.80, 0.95, 0.90); lg.rotation.y = -0.06
	for g in [lg, lg.get_child(0)]:   # ярианы камер ойртоход замхрахгүй
		var m: ShaderMaterial = g.material_override.duplicate(); m.shader = Shader.new(); m.shader.code = g.material_override.shader.code.replace("smoothstep(1.2, 2.8, length(wp - eye))", "1.").replace("length(wp - eye) < 2.8", "length(wp - eye) < .1"); g.material_override = m; mats.append(m); g.extra_cull_margin = 9999.0; nook.append(g)   # эхний кадрт шэйдэрээ бэлдэнэ (demo.gd _warm)
	for i in 8: _block(NOOK + Vector2(-0.88 + i * 0.25, 0.0), 0.17, base(NOOK.x, NOOK.y) + 0.36)
	chest = Node3D.new(); chest.position = Vector3(CHEST.x, base(CHEST.x, CHEST.y), CHEST.y); add_child(chest); _prop(mesh.chest, Vector3.ZERO, "step", chest); lid = _prop(mesh.lid, Vector3(0, .345, -.22), "step", chest)
var bed: MultiMeshInstance3D         # унасан хар үндэсний оронд ургах цэцэг
func _bed(mesh: Mesh) -> void:
	var L: Array[Transform3D] = []; var r := RandomNumberGenerator.new(); r.seed = 31
	for v in veg: if v[0] == "broot": for c in v[1].size() - 1: var b: PackedFloat32Array = _cell(v, c); for i in range(0, b.size(), 12):
		for j in 7: var q := Vector2(b[i + 3], b[i + 11]) + Vector2.from_angle(j * .9 + r.randf()) * r.randf_range(.06, .62); L.append(Transform3D(Basis(Vector3.UP, r.randf() * TAU).scaled(Vector3.ONE * r.randf_range(.9, 1.45)), Vector3(q.x, base(q.x, q.y) - .01, q.y)))
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = L.size(); for i in L.size(): mm.set_instance_transform(i, L[i])
	bed = MultiMeshInstance3D.new(); bed.multimesh = mm; bed.material_override = _plant("spring", "small"); bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; bed.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); bed.visible = false; add_child(bed)
func _block(c: Vector2, r: float, top: float, up: Variant = 0) -> void:   # up: давааны хэддүгээр шат дээр (0 бол газар)
	var s := [c, r, top, int(up)]; solid.append(s); var a := ((c - Vector2(r + .2, r + .2)) / 2.0).floor(); var b := ((c + Vector2(r + .2, r + .2)) / 2.0).floor()
	for x in range(int(a.x), int(b.x) + 1): for y in range(int(a.y), int(b.y) + 1): grid.get_or_add(Vector2i(x, y), []).append(s)
# ойн манан: Жангараас хэмжинэ, өнгө нь тэнгэртэйгээ яг ижил
func _haze(c: String) -> String: assert(c.contains("uniform vec3 hero = vec3(0.);")); return c.replace(OLD, FAR).replace("FOGC", "air").replace("uniform vec3 hero = vec3(0.);", LIFE)
# бүх ургамал 3 шэйдэр хуваана (утсан дээр хурдан эхэлнэ), ялгаа нь тохируулгаараа
func _plant(k: String, how: String) -> ShaderMaterial:
	var w: Array = KIND[k]; var key := str(how, w, k in AFTER, k == "broot"); if shared.has(key): return shared[key]
	if not shaders.has(how):
		var c: String = _haze((TLINE.replace("ALBEDO = vec3(.030, .038, .026);", "ALBEDO = mix(vec3(.030, .038, .026), FOGC, %s);" % OLD) if how == "line" else TREE) % FADE); var q := "smoothstep(1.6, .9, abs(dot(o.xz - hero.xz, vec2(fwd.y, -fwd.x))))"; assert(c.contains(q))
		c = c.replace(q, "(1. - smoothstep(1. + wide, 1.8 + wide, abs(dot(o.xz - hero.xz, vec2(fwd.y, -fwd.x))) - 1.4 * clamp(dz / max(dot(eye.xz - hero.xz, fwd), .3) - .1, 0., .9)))").replace("vis = 1. - .80 * cover(o);", "vis = 1. - mix(.82, 1., smoothstep(.12, .45, dot(o.xz - hero.xz, fwd) / max(dot(eye.xz - hero.xz, fwd), .3))) * cover(o);").replace("smoothstep(.8, 1.8, length(wp - eye))", "smoothstep(1.2, 2.8, length(wp - eye))").replace("length(wp - eye) < 1.8", "length(wp - eye) < 2.8").replace("SWAY", "sway").replace("TALL", "tall").replace("shader_type spatial;", "shader_type spatial; uniform float grow; uniform float sway; uniform float tall; uniform float wide; uniform float glow;")
		if how != "line": c = c.replace("ALBEDO = mix(c", "c = wither(c, wp, base_); c *= mix(vec3(1.02, 1.0, .96), vec3(.70, .84, 1.08), %s); c *= 1. + .16 * bloom(wp.xz); if (grow < -.5) c = mix(c, mix(vec3(.27, .19, .11), vec3(.42, .33, .18), clamp(wn.y, 0., 1.)) * (.75 + .5 * dot(c, vec3(1.))), smoothstep(0., .5, bloom(wp.xz))); c = tint(c, wp.xz); c = mix(c, smoke(wp.xz), murk(wp.xz, wp.y - base_)); c = mix(c, vc.rgb * (1.25 + .2 * sin(TIME * 1.8 + wp.x * 2. + wp.z)), glow * vc.a); ALBEDO = mix(c" % DUSK)
		c = c.replace("VERTEX.x += sin(TIME * 1.7", ("VERTEX *= mix(1., bloom(o.xz), grow); " if how == "small" else "if (grow > .5){ float gr = bloom(o.xz); VERTEX = mix(vec3(0., VERTEX.y * .96, 0.), VERTEX, gr * (1. + .22 * sin(gr * 3.14))); } else if (grow < -.5){ float gr = smoothstep(.25, 1., bloom(o.xz)); VERTEX = vec3(VERTEX.xz * (1. + .45 * gr * clamp(VERTEX.y * 1.4, 0., 1.)), VERTEX.y * mix(1., .13, gr)).xzy; } ") + ("" if how == "small" else "VERTEX += bend_(MODEL_MATRIX, VERTEX); ") + ("vec3 gw = wind_(o.xz); if (gw.z > 0.) VERTEX += lean_(MODEL_MATRIX, VERTEX, gw); " if how == "small" else "vec3 gw = wind_(o.xz); if (gw.z > 0.) VERTEX += toss_(MODEL_MATRIX, VERTEX, COLOR.a * sway, gw); ") + "VERTEX.x += sin(TIME * 1.7")
		if how != "line": c = c.replace("void vertex(){", "varying flat float base_; vec3 wither(vec3 k, vec3 p, float b){ float w = wilt(p.xz); float g = smoothstep(.96, 1.14, k.g / max(k.r, .01)) * (1. - smoothstep(1.0, 1.4, k.b / max(k.g, .01))); float l = dot(k, vec3(.30, .55, .15)); k = mix(k, l * vec3(1.42, 1.02, .46), g * smoothstep(.04, .42, w) * .85); return mix(k, vec3(dot(k, vec3(.33))) * vec3(.80, .74, .82), smoothstep(.45, 1., w) * .62); }\nvoid vertex(){ base_ = MODEL_MATRIX[3].y;")
		if how == "small": c = c.replace("vc = COLOR; }", "vc = COLOR; vc.rgb *= 1. + gw.z * COLOR.a * .55; }")   # тонгойсон өвс цайрч, давалгаа нүдэнд тусна
		if how == "small": c = c.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;").replace("void vertex(){ base_ = MODEL_MATRIX[3].y; vec3 o = MODEL_MATRIX[3].xyz;", "void vertex(){ base_ = MODEL_MATRIX[3].y; vec3 o = MODEL_MATRIX[3].xyz; VERTEX *= 1. - smoothstep(8.5, 10.5, min(length(o.xz - hero.xz), length(o.xz - eye.xz)));")
		var sh := Shader.new(); sh.code = c; shaders[how] = sh
	var m := ShaderMaterial.new(); m.shader = shaders[how]; m.set_shader_parameter("grow", 1.0 if k in AFTER else (-1.0 if k == "broot" else 0.0))   # broot: ой сэргэхэд хатаж, газар унана
	m.set_shader_parameter("sway", w[0]); m.set_shader_parameter("tall", w[1]); m.set_shader_parameter("wide", w[2]); m.set_shader_parameter("glow", w[3])
	if how != "line": m.set_shader_parameter("tex", Tex.get_tex())
	mats.append(m); shared[key] = m; return m
func _grow(mesh: Mesh, mat: Material, line: Material) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = 8; mm.visible_instance_count = 0
	for m in [mat, line]:   # хүрээ нь тусдаа node: материалаа хуваана
		if m == null: continue
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); add_child(n)
	return mm
func _prop(mesh: Mesh, p: Vector3, k: String, to: Node3D) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = mesh; n.position = p; n.material_override = _plant(k, "tree"); to.add_child(n); var o := MeshInstance3D.new(); o.mesh = mesh; o.material_override = _plant(k, "line"); n.add_child(o); return n
func soft(n: MeshInstance3D, g: float) -> MeshInstance3D: var m: ShaderMaterial = n.material_override.duplicate(); m.set_shader_parameter("grain", g); n.material_override = m; mats.append(m); return n   # хээг нь бүдгэрүүлнэ: эсгий гэр г.м.
# камерт харагдах, ойрын нүднүүдийн ургамлыг л MultiMesh-д хийнэ
func _cull(hero: Vector3, eye: Vector3, cam: Camera3D) -> void:
	if eye.distance_to(seen[0]) < 0.5 and cam.global_basis.z.dot(seen[1].z) > 0.9995 and cam.global_basis.x.dot(seen[1].x) > 0.9: return
	seen = [eye, cam.global_basis]; var P := cam.get_frustum(); var near := []; var far := []; var low := []; var h := Vector2(hero.x, hero.z); var e := Vector2(eye.x, eye.z); var L := minf(19.5 * reach * view, 62.0); var B: float = map.back; var wide := reach > 1.5
	for j in range(maxi(0, int((minf(h.y, e.y) - L - B) / CELL)), mini(map.cz, int((maxf(h.y, e.y) + L - B) / CELL) + 1)):
		for i in CX:
			var c := Vector2(-28 + (i + .5) * CELL, B + (j + .5) * CELL); var a := minf(c.distance_to(h), c.distance_to(e)); if a > L: continue
			var ok := true; for p in P: if p.distance_to(Vector3(c.x, 2.4, c.y)) - (absf(p.normal.x) + absf(p.normal.z)) * 3.9 - absf(p.normal.y) * 3.2 > 0.0: ok = false; break
			if not ok: continue
			if a < crisp: near.append(i + j * CX)
			else: far.append(i + j * CX)
			if a < near_: low.append(i + j * CX)
	for v in veg:
		if v[0] in AFTER and wave < 0.0 and lamps[0].z + lamps[1].z + lamps[2].z + lamps[3].z <= 0.0: continue
		if v[0] == "cone":   # холын оройн дүрс: зөвхөн давааны оройгоос
			if not wide: v[3].visible_instance_count = 0
			elif v[3].visible_instance_count <= 0: _fill(v, v[3], range(CX * int(map.cz)))
			continue
		if v[0] in SMALL: _fill(v, v[3], low, thin)
		elif v[4] == null: _fill(v, v[3], near + far)
		else: _fill(v, v[3], near); _fill(v, v[4], far)
var open_: Array[Vector2] = []        # бичээстэй хадны урд: зэгс ургахгүй (nutag.gd _memory)
func _cell(v: Array, c: int) -> PackedFloat32Array:   # нүдний ургамлыг анх хэрэг болоход нь тайлна
	var got: Dictionary = v[2]; if got.has(c): return got[c]
	var off: PackedInt32Array = v[1]; var raw: PackedByteArray = map.kind[v[0]][1]; var out := PackedFloat32Array(); out.resize((off[c + 1] - off[c]) * 12); var o := 0
	for i in range(off[c] * 12, off[c + 1] * 12, 12):
		var a := raw.decode_s16(i + 6) * (TAU / 32000.0); var q := raw.decode_s16(i + 8) * 0.001; var co := cos(a) * q; var si := sin(a) * q
		out[o] = co; out[o + 2] = si; out[o + 3] = raw.decode_s16(i) * 0.0025; out[o + 5] = raw.decode_s16(i + 10) * 0.001; out[o + 7] = raw.decode_s16(i + 2) * 0.001; out[o + 8] = -si; out[o + 10] = co; out[o + 11] = raw.decode_s16(i + 4) * 0.01; o += 12
	if v[0] == "reed": for w in open_: for i in range(0, o, 12): if Vector2(out[i + 3], out[i + 11]).distance_to(w) < 1.35: for j in [0, 2, 5, 8, 10]: out[i + j] = 0.0
	got[c] = out; return out
func _fill(v: Array, mm: MultiMesh, cells: Array, part := 1.0) -> void:
	var b := PackedFloat32Array(); var off: PackedInt32Array = v[1]
	for c in cells:
		if off[c + 1] > off[c]: b.append_array(_cell(v, c) if part >= 1.0 else _cell(v, c).slice(0, ceili((off[c + 1] - off[c]) * part) * 12))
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
	var c := _haze(GROUND).replace("DEEPG", "(1. - .55 * bloom(wp.xz) * smoothstep(3., 6.4, distance(wp.xz, vec2(1.2, -268.5))) * smoothstep(-261., -263., wp.z) * smoothstep(-277., -271.5, wp.z))").replace("vec3 c = mix(g, d, e);", "float w = wilt(wp.xz); g = mix(g, mix(vec3(.30, .255, .085), vec3(.52, .45, .19), clamp((a - .5) * 1.9 + .5 + (b - .5) * 1.6, 0., 1.)), smoothstep(.06, .46, w + (b - .5) * .25)); g = mix(g, mix(vec3(.205, .172, .155), vec3(.40, .35, .31), a), smoothstep(.50, 1., w)); d = mix(d, d * vec3(.82, .74, .78), smoothstep(.35, 1., w)); d = mix(d, mix(vec3(.26, .25, .26), vec3(.50, .48, .47), clamp(a * 1.4 - .2, 0., 1.)), smoothstep(.90, .80, n.y) * smoothstep(-84., -90., wp.z) * step(-262., wp.z)); vec3 c = mix(g, d, e);"); if both: c = c.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;")
	c = c.replace("c *= mix(vec3(1.), vec3(.32, .40, .54), s);", "c = mix(c, mix(vec3(.16, .20, .19), vec3(.44, .47, .42), smoothstep(.42, .60, a)), smoothstep(.3, .7, COLOR.b + (a - .5) * .5)); c *= mix(vec3(1.), vec3(.34, .42, .58), s); c *= mix(vec3(1.04, 1.0, .95), mix(vec3(.66, .84, 1.10), vec3(.92, .95, 1.06), e), %s); c = mix(c, c * vec3(1.16, 1.20, 1.0) + vec3(.02, .03, .0), bloom(wp.xz) * step(wp.z, -100.)); c = tint(c, wp.xz); c = mix(c, smoke(wp.xz), murk(wp.xz, .12)); c += vec3(.02, .30, .34) * COLOR.a * COLOR.a * (.8 + .5 * a);" % DUSK); c = c.replace("wn = NORMAL; }", "wn = NORMAL; gw = wind_(wp.xz); }").replace("varying vec3 wn;", "varying vec3 wn; varying vec3 gw;").replace("float a = hee(wp.xz * .42);", "float a = hee((wp.xz - gw.xy * gw.z * .13 * (1. - COLOR.r)) * .42);").replace("vec3 c = mix(g, d, e);", "g *= 1. + gw.z * vec3(.62, .50, .38) * (.35 + a); vec3 c = mix(g, d, e);"); var m := _mat(c); m.set_shader_parameter("tex", Tex.get_tex()); return m   # gw: зурсан өвс ч салхинд гулсаж, цайрна
func _soil() -> void:
	soil_mat = _soil_mat(); for cj in range(0, map.nz - 1, 18): for ci in range(0, map.nx - 1, 18): soil_left.append(Vector2i(ci, cj))
	_soil_near(Vector2(0, 0), 20)
var soil_mat: ShaderMaterial; var soil_left: Array[Vector2i] = []; var soil_at := Vector2.INF
func _soil_near(p: Vector2, n: int) -> void:   # 9 м-ийн хэсгүүд: ойрынхоос нь эхэлж, кадр бүрд цөөнийг үүсгэнэ
	if soil_left.is_empty(): return
	var far := func(c: Vector2i) -> float: return Vector2(map.x + c.x * map.s + 4.5, map.z + c.y * map.s + 4.5).distance_squared_to(p)
	if p.distance_to(soil_at) > 4.0: soil_at = p; soil_left.sort_custom(func(a, b): return far.call(a) < far.call(b))   # кадр бүр эрэмбэлэхгүй
	while n > 0 and not soil_left.is_empty(): n -= 1; _soil_piece(soil_left.pop_front())
	while not soil_left.is_empty() and far.call(soil_left[0]) < 900.0: _soil_piece(soil_left.pop_front())
func _soil_piece(at: Vector2i) -> void:
	var nx: int = map.nx; var nz: int = map.nz; var H: PackedFloat32Array = map.h; var K: PackedByteArray = map.c; var st: float = map.s; var mat := soil_mat; var Q := 18
	for cj in [at.y]:
		for ci in [at.x]:
			var w := mini(Q, nx - 1 - ci); var l := mini(Q, nz - 1 - cj); var V := PackedVector3Array(); var N := PackedVector3Array(); var C := PackedColorArray(); var I := PackedInt32Array()
			for j in range(cj, cj + l + 1):
				for i in range(ci, ci + w + 1):
					var a := j * nx + i; V.append(Vector3(map.x + i * st, H[a], map.z + j * st)); N.append(Vector3(H[a - (1 if i > 0 else 0)] - H[a + (1 if i < nx - 1 else 0)], 2.0 * st, H[a - (nx if j > 0 else 0)] - H[a + (nx if j < nz - 1 else 0)]).normalized()); C.append(Color8(K[a * 4], K[a * 4 + 1], K[a * 4 + 2], K[a * 4 + 3]))
					if i < ci + w and j < cj + l: var q := V.size() - 1; I.append_array([q, q + 1, q + w + 1, q + 1, q + w + 2, q + w + 1])
			var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
			var g := MeshInstance3D.new(); g.mesh = m; g.material_override = mat; add_child(g)
# горхи: ус урсана, эрэг дагуу хөөс
func _water(W: Array) -> void:
	var s: PackedFloat32Array = W[1]; var hw: float = W[0]; var big := hw > 1.5; var n := s.size() / 2; var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var run := 0.0
	for i in n:
		var p := Vector2(s[i * 2], s[i * 2 + 1]); var a := maxi(i - 1, 0); var b := mini(i + 1, n - 1); var t := (Vector2(s[b * 2], s[b * 2 + 1]) - Vector2(s[a * 2], s[a * 2 + 1])).normalized(); if i > 0: run += p.distance_to(Vector2(s[a * 2], s[a * 2 + 1]))
		for k in 5: var f := k / 2.0 - 1.0; var q := p + Vector2(-t.y, t.x) * f * hw; V.append(Vector3(q.x, -0.19 if not big else -0.24, q.y)); U.append(Vector2(f, run))
		if i > 0: for k in 4: var o := (i - 1) * 5 + k; I.append_array([o, o + 5, o + 1, o + 1, o + 5, o + 6])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var g := MeshInstance3D.new(); g.mesh = m
	g.material_override = _mat(_haze("shader_type spatial; render_mode unshaded, cull_disabled; " + Tex.GRASS + "uniform vec3 hero = vec3(0.); varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
void fragment(){ vec2 q = vec2(UV.x * HALFW, UV.y); float a = hee(vec2(q.x * .55, q.y * .16 - TIME * .10)); float b = hee(vec2(q.x * .40 + .4, q.y * .11 - TIME * .065)); float w = a + b - 1.; float e = abs(UV.x);
	vec3 c = mix(vec3(.030, .20, .30), vec3(.09, .42, .50), clamp(e * .8 + w * 1.6, 0., 1.)); c = mix(c, vec3(.62, .88, .92), smoothstep(.13, .20, w)); c = mix(c, vec3(.72, .92, .92), smoothstep(.70, .82, e + w * .45));
	float r = length(wp.xz - hero.xz); float rp = (1. - smoothstep(.20, .85, r)) * smoothstep(.55, .9, sin(r * 20. - TIME * 7.)) * step(hero.y, .55); c = mix(c, vec3(.80, .95, .96), rp * .8); c = mix(c, vec3(dot(c, vec3(.33))) * vec3(.86, .82, .70), .62 * smoothstep(.1, .6, wilt(wp.xz))); c *= mix(vec3(1.), vec3(.80, .90, 1.05), %s); c = mix(c, smoke(wp.xz), .7 * murk(wp.xz, .3)); ALBEDO = mix(c, FOGC, %s); }" % [DUSK, FAR]).replace("HALFW", "%.2f" % hw)); g.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(g)
# нисдэг гэрэл: Жангарыг тойрсон 44 цэг, боссын зүг олширно
func _flies() -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; var q := QuadMesh.new(); q.size = Vector2(.11, .11); mm.mesh = q; mm.instance_count = 44; var r := RandomNumberGenerator.new(); r.seed = 3
	for i in 44: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(r.randf() * 12, r.randf(), r.randf() * 12)))
	var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	here = Vector2(hero.x, hero.z); if veg.is_empty(): for m in mats: m.set_shader_parameter("hero", hero); m.set_shader_parameter("eye", eye)
	if veg.is_empty(): return
	_soil_near(here, 1); _crawl(); var a := sky(); if env and visible: env.background_color = a
	var c := get_viewport().get_camera_3d(); if c: c.far = maxf(vast, 18.5 * reach * view + eye.distance_to(hero) + 2.0)
	var P := [wave, lamps.duplicate(), reach * view * (1.0 - 0.22 * dawn), Vector3(a.r, a.g, a.b), dawn]
	if P != sent:
		bed.visible = wave > 0.0 or lamps[0].z + lamps[1].z + lamps[2].z + lamps[3].z > 0.0; sent = P; for m in mats: m.set_shader_parameter("wave", wave); m.set_shader_parameter("lamp", lamps); m.set_shader_parameter("reach", P[2]); m.set_shader_parameter("air", P[3]); m.set_shader_parameter("dawn", dawn)   # өөрчлөгдсөн үед л
	if hero.distance_squared_to(sent_at[0]) + eye.distance_squared_to(sent_at[1]) > 0.000004:
		sent_at = [hero, eye]; for m in mats: m.set_shader_parameter("hero", hero); m.set_shader_parameter("eye", eye)
var sent := []; var sent_at := [Vector3.INF, Vector3.INF]
# тавцангийн ард орвол Жангарыг халхалсан хэсэг нь нэвт харагдана (цэг бүрээр)
const CUT := "{ float cx = 1. - cover(vec3(wp.x, 0., wp.z)) * smoothstep(.1, .5, wp.z - hero.z); float a = min(cx,"
# хадан даваа: хоёр шатны хана (davaa0, 1), дээд тал (top0, 1), tools/build_map.py
func _cliff() -> void:
	var mesh := meshes()
	for i in 2:
		var q := MeshInstance3D.new(); q.mesh = mesh["davaa%d" % i]; q.material_override = _mat(_haze(TREE.replace("render_mode unshaded;", "render_mode unshaded, cull_disabled;") % FADE).replace("{ float a = min(vis,", CUT).replace("ALBEDO = mix(c", "c *= mix(vec3(1.02, 1., .96), vec3(.76, .84, 1.02), dusk(wp.xz)); ALBEDO = mix(c"), 0.0, WALL[i].top - .4); q.material_override.set_shader_parameter("tex", Tex.get_tex()); add_child(q)
		var t := MeshInstance3D.new(); t.mesh = mesh["top%d" % i]; t.material_override = _soil_mat(true); var g: ShaderMaterial = t.material_override; g.shader.code = g.shader.code.replace("void fragment(){", FADE.replace("uniform vec3 hero = vec3(0.); ", "").replace("TALL", "%.2f" % (WALL[i].top - .4)) + " void fragment(){ float cv = 1. - cover(vec3(wp.x, 0., wp.z)) * smoothstep(.1, .5, wp.z - hero.z); if (cv < .99 && cv < dith(FRAGCOORD.xy)) discard;"); add_child(t)
# газраар мөлхөх хар манан: Жангарыг дагасан нэг хөнжил, газрын хэлбэрийг дагана. Мод, газар дээрхийг шэйдэр нь өөрөө зурна (LIFE murk)
var creep := MeshInstance3D.new(); var crept := Vector2.INF
func _creep() -> void:
	creep.mesh = ArrayMesh.new(); creep.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; creep.custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 30, 370)); add_child(creep)
	creep.material_override = _mat("shader_type spatial; render_mode unshaded, blend_mix, depth_draw_never, cull_disabled; " + LIFE + "varying vec3 wp; void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; } void fragment(){ float r = length(wp.xz - hero.xz); ALBEDO = mix(smoke(wp.xz + vec2(3.7, 1.9)) * 1.25, air * .8, .16); ALPHA = murk(wp.xz + vec2(3.7, 1.9), .25) * .75 * (1. - smoothstep(6.5, 10.5, r)); }")
func _crawl() -> void:
	creep.visible = wilt(here.y) > 0.24 and reach < 1.5; var c := (here / 1.5).round() * 1.5; if not creep.visible or c == crept: return
	crept = c; var V := PackedVector3Array(); var I := PackedInt32Array(); var n := 15
	for j in n + 1:
		for i in n + 1:
			var x := c.x + (i - n * .5) * 1.5; var z := c.y + (j - n * .5) * 1.5; V.append(Vector3(x, height(x, z) + 0.20, z)); if i < n and j < n: var a := j * (n + 1) + i; I.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_INDEX] = I; (creep.mesh as ArrayMesh).clear_surfaces(); (creep.mesh as ArrayMesh).add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
# мод, чулуу, хананаас түлхэж гаргана, талбайн ирмэгээр хязгаарлана. feet: хөлийн өндөр (дээгүүр нь үсэрч болно)
func move(to: Vector3, feet := 0.0) -> Vector3:
	var q := Vector2(to.x, to.z)
	for k in 3:
		for s in grid.get(Vector2i((q / 2.0).floor()), []):
			if feet > s[2] or (s[3] > 0 and feet < WALL[s[3] - 1].top - 0.5): continue
			var d: Vector2 = q - s[0]; var r: float = s[1] + 0.17
			if d.length() < r: q = s[0] + (d.normalized() if d.length() > 0.001 else Vector2.RIGHT) * r
		if q.y < -93.5 and q.y > -109.0:
			for i in 2:
				if feet < WALL[i].top - 0.5:
					var e := terr(i, q.x, q.y); if e < 0.2: q += Vector2(terr(i, q.x + .05, q.y) - terr(i, q.x - .05, q.y), terr(i, q.x, q.y + .05) - terr(i, q.x, q.y - .05)).normalized() * (0.2 - e)
					break
		var o := edge(q); if o > 0.0: q -= Vector2(edge(q + Vector2(.05, 0)) - edge(q - Vector2(.05, 0)), edge(q + Vector2(0, .05)) - edge(q - Vector2(0, .05))).normalized() * o
	return Vector3(q.x, height(q.x, q.y), q.y)
func solve(p: Vector3) -> Vector3: return move(p, height(p.x, p.z))
# ойрхон авирах газар: [төрөл, x, хана] эсвэл []
static func spot(p: Vector3) -> Array:
	for i in WALL.size():
		var w: Dictionary = WALL[i]; if p.z < w.z or p.z > w.z + 0.62 or p.y > w.top - 0.9 or (i > 0 and p.y < WALL[i - 1].top - 0.3): continue
		for s in w.at: if absf(p.x - s[1]) < 0.42: return [s[0], s[1], i]
	return []
static func foot(i: int, x: float) -> float: return base(x, WALL[0].z + 0.3) if i == 0 else WALL[i - 1].top   # хана i-ийн хөл
