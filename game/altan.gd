# Салхины авч яваа алтан тоос (2027-01-02, эзэн «Хий»): salhi.gd-ийн давалгаатай хамт баатрыг нэг тойроод, жимээр урсана. D = demo.gd, W = salhi.gd, хандах нь D.salhi.gold
# Гурван нимгэн сүлжилдсэн утас + гялтганасан ширхгүүд. **Бичиг, сум, цагаан зураас байхгүй.** Зам нь salhi.gd pts (quest.gd-ийн жим, зөвхөн одоогийн даалгавар): нууц руу хэзээ ч заахгүй
# Зөв зүгт FADE м ойртвол бүдгэрч арилна, буруу эргэвэл эргэж тодорно (_need). Төөрсөн үед (quest.gd lost) бүдгэрэхгүй
# Зардал: салхи бүрд нэг удаа бэлдэх ганц mesh, нэг зурах дуудлага, зураггүй (iPhone-д хар гарах зүйл алга). Хөдөлгөөн бүгд шэйдэрт
extends MeshInstance3D
const STEP := .15                    # утасны цэг хоорондын м
const HIGH := .44                    # газраас дээш м
const SIDE := .78                    # баатрын хажуугаар эргэх радиус
const HOOK := -2.5                   # эргэлтийн урт, м (хасах): тойрог битүүрэхгүй, дэгээ шиг
const LAG := 2.7                     # сүүл нь ийм секундийн дараа хөдөлнө
const FADE := [1.8, 4.6]             # зөв зүгт хэдэн м ойртоход бүдгэрч эхлэх, арилах
var D: Node; var W: Node3D
var mid := PackedVector3Array(); var at0 := 0.0     # дунд шугамын цэгүүд; эхнийх нь замын хэдэн м дээр
var shine := 0.0; var head := 0.0; var tail := 0.0
var far := INF; var low := INF       # хэдэн м үлдсэн үеэс зөв явж байгаа, хамгийн ойртсон нь
var rng := RandomNumberGenerator.new(); var mat: ShaderMaterial; var turn := 0.0
const CODE := "shader_type spatial; render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, shadows_disabled, fog_disabled;
uniform float head = -99.; uniform float tail = -99.; uniform float shine = 0.; uniform float dark = 0.; uniform float pc = 0.; uniform vec3 hero = vec3(0.); uniform float pace = 3.7;
varying vec2 q; varying float a; varying float hot; varying flat float kind; varying float m; varying flat float thin; varying float wide_;
float hash(vec2 p){ p = fract(p * vec2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
void vertex(){
	vec3 p = VERTEX; vec3 t = normalize(NORMAL); m = UV.x; kind = COLOR.a; q = UV2; float age = (head - m) / pace; vec3 eye = CAMERA_POSITION_WORLD; float far_ = 1. - smoothstep(13., 19., distance(p.xz, hero.xz)); vec3 up = vec3(0., 1., 0.); vec3 s = normalize(cross(t, up) + vec3(.0001, 0., 0.));
	float px = 2. * distance(p, eye) / (PROJECTION_MATRIX[1][1] * VIEWPORT_SIZE.y);
	if (kind > .5) {
		thin = step(.01, UV.y); float w = .5 + .5 * sin(m * .9 + UV.y * 9. - TIME * .8); float b = m * 1.5 + UV.y * 6.283 - TIME * 1.3; p += (s * cos(b) + up * sin(b) * .7) * .095 * w * thin + up * .03 * sin(m * 2.1 - TIME * 2.3) + s * .03 * sin(m * 1.3 - TIME * 1.7);
		a = smoothstep(0., 1.5, head - m) * smoothstep(0., 3.2, m - tail) * far_; hot = exp(-max(head - m, 0.) * .9); vec3 c = normalize(cross(t, eye - p)); wide_ = max(mix(.13, .030, thin), 2.4 * px); p += c * q.x * wide_;
	} else {
		float life = 1.3 + 1.9 * COLOR.r; float k = age / life + COLOR.b * .35; float f = fract(k); float id = floor(k); vec3 r = fract(vec3(COLOR.r * 7.13, COLOR.g * 5.77, COLOR.b * 9.31) + id * .37) * 2. - 1.;
		float out_ = .05 + .34 * sqrt(f) * (.35 + .65 * COLOR.g); p += (s * r.x + up * (r.y * .7 + .25) + t * r.z) * out_ + t * (.15 + .75 * f) * (.4 + COLOR.b) + up * .05 * sin(TIME * 2.7 + UV.y * 40.);
		a = step(0., age) * smoothstep(0., .12, f) * (1. - f) * smoothstep(-.6, 1.6, m - tail) * far_ * (.45 + .55 * sin(TIME * (5. + 6. * COLOR.g) + UV.y * 90.)); a = max(a, 0.); hot = COLOR.r * COLOR.r; float z = max(.012 + .024 * COLOR.g * COLOR.g * COLOR.g, 1.5 * px) * 2.;
		vec3 x = normalize(cross(up, eye - p)); vec3 y = normalize(cross(eye - p, x)); p += (x * q.x + y * q.y) * z;
	}
	a *= shine; if (a < .004 && kind < .5) p = eye + vec3(0., 50., 0.); VERTEX = p;
}
void fragment(){
	float e; float c;
	if (kind > .5) {
		float v = q.x * q.x; float run = .50 + .30 * sin(m * 4.3 - TIME * 6. + thin * 2.) + .20 * sin(m * 11.1 - TIME * 9.);
		if (thin > .5) { c = exp(-v * 9.); e = c * (.22 + .80 * run * run); }
		else {   // нунтаг тоос: зөөлөн гэрэл дотор гүйх нарийн ширхэг
			vec2 g = vec2(m * 22. - TIME * 8., q.x * 2.6); vec2 i = floor(g); vec2 f = fract(g) - .5; float h = hash(i + 7.); f += (vec2(hash(i + 31.), hash(i + 57.)) - .5) * .8; c = smoothstep(.34, .06, length(f * vec2(.9, 1.) )) * step(.60, h) * (.4 + .6 * sin(TIME * 5. + h * 60.)); c = max(c, 0.) * (1. - v);
			e = exp(-v * 3.2) * (1. - v) * (.13 + .22 * run * run) + c * .95;
		}
	}
	else { float r = length(q); c = smoothstep(.50, .12, r); e = c + max(0., 1. - r) * max(0., 1. - r) * .65; }
	e = clamp(e * a * (1.12 + .50 * dark + .40 * hot), 0., 1.); vec3 g = mix(vec3(1., .76, .28), mix(vec3(1., .86, .44), vec3(1., .93, .64), hot), c);
	ALBEDO = pc > .5 ? pow(g * e, vec3(2.2)) * (1.1 + .9 * c) : pow(g * e, vec3(2.2)); ALPHA = e * mix(.45, .20, dark);
}"

func _ready() -> void:
	mat = D._mat(CODE); material_override = mat; cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; custom_aabb = AABB(Vector3(-90, -5, -330), Vector3(180, 40, 370)); visible = false; rng.seed = 5; set_meta("pc", true)   # pc/: шугаман өнгөө энд өөрөө тооцно, хувиргахгүй
	mat.set_shader_parameter("pc", 0.0 if RenderingServer.get_current_rendering_method() == "gl_compatibility" else 1.0); mat.set_shader_parameter("pace", W.C)
func start() -> void: far = INF; low = INF; shine = 0.0   # шинэ салхи

# ---- дунд шугам: баатрын хажуугаас гарч, нэг тойроод жимээр
func _free(p: Vector2) -> bool: var G: AStarGrid2D = D.quest.grid; var c := Vector2i((p / D.quest.CELL).round()); return not G.is_in_boundsv(c) or not G.is_point_solid(c)
func _line(ring: bool) -> void:
	mid.clear(); at0 = HOOK if ring else 0.0; var h: Vector3 = W.pts[1]; var f: Vector2 = W.spot(.6)[1]; var r := Vector2(-f.y, f.x); if not _free(Vector2(h.x, h.z) + r * SIDE) and _free(Vector2(h.x, h.z) - r * SIDE): r = -r   # хажуу нь хад бол нөгөө талаар
	var s := at0; var k := 1.0 if ring else 0.0; var end: float = W.len_[-1]; var y := h.y
	while s < end:
		if s < 0.0:
			var u := 1.0 - s / at0; var a := deg_to_rad(lerpf(318.0, 90.0, u)); var R := lerpf(.42, SIDE, smoothstep(0.0, .7, u)); var q := Vector2(h.x, h.z) + (f * cos(a) + r * sin(a)) * R; mid.append(Vector3(q.x, maxf(h.y, D.Field.height(q.x, q.y)) + lerpf(.06, HIGH + .10, u * u * (3.0 - 2.0 * u)), q.y))
		else:
			var o: Array = W.spot(s); var n := Vector2(-o[1].y, o[1].x) * (1.0 if r.dot(Vector2(-f.y, f.x)) > 0.0 else -1.0); var w := (SIDE * exp(-s / 1.3) if ring else 0.0) + .17 * sin(s * 1.15) * smoothstep(0.0, 3.0, s); var p := Vector2(o[0].x, o[0].z)
			k = move_toward(k, 1.0 if _free(p + n * (w + .10 * signf(w))) else 0.0, .12 if s > .2 else 1.0); var q := p + n * w * k; var g: float = D.Field.height(q.x, q.y); if D.field.edge(q) > 0.0: g = maxf(g, y)   # гол дээгүүр: усан доогуур орохгүй
			y = g if s < STEP else lerpf(y, g, .45); mid.append(Vector3(q.x, maxf(y, g) + HIGH + .10 * cos(s * .8) * smoothstep(0.0, 2.0, s) + .10 * exp(-s), q.y))
		s += STEP
	for i in 9:   # булан, огцом шилжилтгүй
		var b := mid.duplicate(); for j in range(1, mid.size() - 1): b[j] = (mid[j - 1] + mid[j] * 2.0 + mid[j + 1]) * .25
		mid = b
	for i in mid.size(): mid[i].y = maxf(mid[i].y, D.Field.height(mid[i].x, mid[i].z) + .12)
func build(ring: bool) -> void:
	_line(ring); mesh = null; var n := mid.size(); if n < 4: return
	var V := PackedVector3Array(); var N := PackedVector3Array(); var U := PackedVector2Array(); var Q := PackedVector2Array(); var C := PackedColorArray(); var I := PackedInt32Array(); var T := PackedVector3Array(); var few: bool = W.low(); T.resize(n)
	for i in n: T[i] = (mid[mini(i + 1, n - 1)] - mid[maxi(i - 1, 0)]).normalized()
	for j in (2 if few else 3):
		var b := V.size(); var c := Color(1, 1, 1, 1)
		for i in n:
			for e in [-1.0, 1.0]: V.append(mid[i]); N.append(T[i]); U.append(Vector2(at0 + i * STEP + W.off, j / 3.0)); Q.append(Vector2(e, 0)); C.append(c)
			if i > 0: var v := b + i * 2; I.append_array([v - 2, v - 1, v, v - 1, v + 1, v])
	for i in int(n * STEP * (7.0 if few else 14.0)):   # ширхгүүд
		var x := rng.randf() * (n - 1.001); var a := int(x); var p := mid[a].lerp(mid[a + 1], x - a); var c := Color(rng.randf(), rng.randf(), rng.randf(), 0); var id := rng.randf(); var b := V.size()
		for e in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: V.append(p); N.append(T[a]); U.append(Vector2(at0 + x * STEP + W.off, id)); Q.append(e); C.append(c)
		I.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_NORMAL] = N; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_TEX_UV2] = Q; A[Mesh.ARRAY_COLOR] = C; A[Mesh.ARRAY_INDEX] = I; var M := ArrayMesh.new(); M.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); mesh = M

# ---- кадр бүр
func _need() -> float:   # 1: тод, 0: зөв явж байгаа тул хэрэггүй
	var Q: Node = D.quest; if Q.lost > 0.0: return 1.0
	if Q.path.is_empty() or Q.left <= 0.0: return 1.0
	if far == INF: far = Q.left; low = far
	low = minf(low, Q.left); if Q.left > low + 1.0: far = Q.left; low = far   # буруу эргэв: дахин гарна
	return 1.0 - smoothstep(FADE[0], FADE[1], far - low)
func step(d: float, on: bool) -> void:
	var g: float = W.g; var to := 0.0
	if on and g >= 0.0: to = maxf(_need(), .85 * (1.0 - smoothstep(1.8, 2.6, g))) * (1.0 - smoothstep(W.TIME_ - 1.5, W.TIME_ - .2, g))
	shine = move_toward(shine, to, d * (2.2 if to > shine else .9 if on else 4.0)); visible = shine > .004 and mesh != null and D.field.visible; if not visible: return
	if g >= 0.0: head = W.FROM + W.C * g; tail = W.FROM - 3.3 + W.C * 1.1 * maxf(0.0, g - LAG)
	var z: float = D.hero.position.z; mat.set_shader_parameter("head", minf(head, (W.len_[-1] if not W.len_.is_empty() else 0.0) + W.off + 1.5)); mat.set_shader_parameter("tail", tail); mat.set_shader_parameter("shine", shine); mat.set_shader_parameter("hero", D.hero.position); mat.set_shader_parameter("dark", clampf(.15 + D.Field.wilt(z), 0.0, 1.0))
func way(h: Vector3) -> Vector2:   # шалгалтад: h-ийн дэргэдэх тоос хаашаа урсаж байна. Харагдахгүй бол ZERO
	if not visible or shine < .25: return Vector2.ZERO
	var b := -1; var n := 1.7
	for i in mid.size():
		var s := at0 + i * STEP; if s < 0.0 or s + W.off > head or s + W.off < tail: continue
		var l := Vector2(mid[i].x - h.x, mid[i].z - h.z).length(); if l < n: n = l; b = i
	if b < 0: return Vector2.ZERO
	var e := mid[mini(b + 5, mid.size() - 1)]; if (at0 + (b + 5) * STEP) + W.off > head: return Vector2.ZERO
	return Vector2(e.x - h.x, e.z - h.z).normalized()
