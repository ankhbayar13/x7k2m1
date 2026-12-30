# Алтанцээж: манан дундах галын дэргэд уулзах, оньсого таах, толин чулуугаар гэрэл тусгаж гурван хөшөөний сүүдрээр хаалга гаргах, «Туулийн хуудас» (docs/ZOHIOL.txt, 6). D = demo.gd
# state: wait -> meet (яриа) -> puzzle (on: тоглож байна) -> open (хад нээгдэнэ) -> last (сүүлийн үг) -> page -> done. Мөнхтэй уулзаагүй бол ярихгүй: гурав дахь аяга эзэнгүй.
# Байрлал field.gd SEER, DOOR, MIRROR, STONES..., загвар env/seer.glb (tools/build_seer.py), дүр d3/tseej3d.gd
extends Node3D
const T3 := preload("res://d3/tseej3d.gd")
const F := preload("res://field.gd")
const YELLOW := Color(1.0, 0.85, 0.47)
# мөр: [хэн: s Алтанцээж, j Жангар, m Мөнх, hush чимээгүй, ask оньсого; бичвэр; Жангарын, Мөнхийн, Алтанцээжийн сэтгэл; дохио]
const PLAY := {
	"meet": [
		["s", "Удлаа шүү. Цай хөрөх нь.", "wow", "wow", "calm", ""],
		["j", "Та биднийг ирэхийг мэдсэн юм уу?", "wow", "doubt", "calm", "open"],
		["s", "Би олон юм мэднэ. Харин чи өөрийгөө мэдэх үү?", "calm", "calm", "wise", ""],
		["hush", "", "sad", "sad", "wise", ""],
		["j", "Мангас миний сэлмээс айсан. Би өөрөө айлгасангүй.", "sad", "sad", "calm", "chest"],
		["s", "Сэлэм эзнийхээ унтаж байгааг мэддэг. Чи сэрэхэд тэр ч сэрнэ.", "wow", "wow", "wise", ""],
		["m", "Жангар сэрүүн байна шүү дээ.", "calm", "doubt", "happy", "open"],
		["s", "Нүд нь сэрүүн байна, хүү минь.", "calm", "wow", "happy", ""],
		["j", "Тэгвэл би яаж сэрэх вэ?", "bold", "calm", "calm", "open"],
		["s", "Өвлийн мөсийг цохиж хагалбал ус гарна. Харин хавар болгож чадахгүй.", "wow", "wow", "wise", "point"],
		["m", "Энэ чинь юу гэсэн үг вэ?", "calm", "doubt", "happy", "open"],
		["s", "Унага төрсөн өдрөө босдог. Гэвч тэр өдрөө уралдаанд гардаггүй.", "calm", "wow", "happy", ""],
		["hush", "", "sad", "calm", "calm", ""],
		["s", "Тэр сэлэм чамаас ах. Хүлээж сурсан. Чи л яараад байна.", "wow", "calm", "wise", ""],
		["s", "Улаан үстэйг хавцлын аманд би зогсоосон юм. Тэгээгүй бол тэр хүмүүс гарч чадахгүй байсан.", "wow", "wow", "calm", ""],
		["j", "Хонгор ч бас дотор нь нэг юм архирдаг гэсэн.", "calm", "calm", "wise", "chest"],
		["s", "Нойрмог арсланг эрт сэрээвэл эхлээд эзнээ хаздаг.", "wow", "scared", "wise", ""],
		["j", "Та шууд хэлж болохгүй юу?", "calm", "smile", "happy", "open"],
		["s", "Шууд хэлсэн үг чихэнд үлддэг. Өөрөө олсон нь зүрхэнд үлддэг.", "calm", "calm", "wise", ""],
		["s", "Амархнаас нь эхэлье.", "calm", "calm", "happy", ""],
		["ask", "Өглөө урт, үдэд богино. Гэрэлд дагаж, харанхуйд алга болно. Тэр юу вэ?", "calm", "doubt", "sly", ""],
		["j", "Сүүдэр!", "bold", "happy", "happy", "chest"]],
	"last": [
		["s", "Энэ хаалганы цаана сахиулын нутаг бий.", "wow", "wow", "wise", "point"],
		["s", "Зүрхэнд нь хүрэхийн тулд дөрвөн дэнг асаах хэрэгтэй.", "calm", "wow", "calm", ""],
		["s", "Сахиул хүчтэнд биш, ёс мэддэг хүнд замаа нээдэг байсан.", "calm", "calm", "wise", ""],
		["j", "Байсан гэж үү?", "wow", "wow", "calm", ""],
		["s", "Явахын өмнө нэг юм сур. Сүүдэр эзнээ тойрдог. Сэлэм ч бас тойрч чадна.", "wow", "wow", "wise", "point"],
		["hush", "", "bold", "wow", "wise", "spin"],
		["s", "Одоо ард чинь ч бас хамгаалалттай боллоо.", "smile", "happy", "happy", ""],
		["s", "Санаж яв. Сүүдэр байгаа газар түүнийг үүсгэсэн нэг юм заавал бий.", "wow", "wow", "wise", "point"]]}
const ANSWERS := ["Утаа", "Сүүдэр", "Салхи"]
const RIGHT := 1
const HILT := 12                     # Жангар сэлмээ харах мөр
const ASK := 20                      # PLAY.meet дахь оньсогын мөр
const PAGE := ["Алтанцээж", ["Туульд гардаг", "Өнгөрсөн 99, ирээдүйн 99 жилийг хардаг мэргэн."], ["Бидний зохиосон", "Ойд цай бэлдэж хүлээсэн нь."]]
const HINT := ["Гэрлийг дараагийн толинд тусга", "Гэрлийг дараагийн толинд тусга", "Гурван сүүдрийг нийлүүлж хаалга болго"]
# толь: [эхний өнцөг, бага, их] градус, 0 нь хойш (-z), + нь баруун тийш. Зөв өнцгийг байрлалаас нь бодно
const TURN := [[14.0, -70.0, 112.0], [-14.0, -112.0, 70.0], [-20.0, -52.0, 56.0]]
const SLOPE := 0.55                  # зөв үед гэрлийн хазайлт: tan (хөшөөний байрлал үүнээс, field.gd STONES)
const SNAP := [6.0, 6.0, 3.0]        # ийм ойртоход өөрөө тогтоно
const POST := 0.62                   # хаалганы хоёр баганын зай / 2
# камер: [хараа, зай, эргэлт, налуу] толь бүрд
const VIEW := [[Vector3(1.4, 0.3, 2.1), 9.0, 0.0, 36.0], [Vector3(0.8, 0.3, 1.0), 9.6, 0.0, 36.0], [Vector3(-0.55, 0.72, -1.6), 8.8, 24.0, 21.0]]   # F.SEER-ээс
var D: Node
var state := "wait"; var on := false
var gone := false                    # ойн зах руу явсан (road.gd)
var done := false                    # бүгд дууссан: quest.gd үүнийг харна
var body: Node3D
var stage := Node3D.new()
var disc: Array = []; var ang := [0.0, 0.0, 0.0]; var step_ := 0
var leaf: Node3D; var wall: ShaderMaterial; var rays: MeshInstance3D; var dark: MeshInstance3D; var glow: MeshInstance3D; var flame: ShaderMaterial; var mist: ShaderMaterial
var lock: Array = []                 # хаалганы саадууд: нээгдэхэд арилна
var line := -1; var t := 0.0; var full := false; var rows: PackedStringArray = []; var wrong := {}; var nod := 0.0
var aim := Vector3.ZERO; var far := 5.0; var turn := 0.0; var lift := 30.0
var finger := -1; var last := Vector2.ZERO; var moved := 0.0; var idle := 0.0; var flash := 0.0; var lit := [0.0, 0.0, 0.0]; var opened := 0.0; var told := 0.0

func _ready() -> void:
	D.field.add_child(stage); body = T3.new(); stage.add_child(body); body.set_process(false); body.land = F.height; body.seat = true; body.position = at(F.SEER_SPOT); body.rotation_degrees.y = -40.0; body.pose()
	for m in body.part: D.munkh._share(body.part[m], D.hero.part.get(m, D.hero.part.body))
	var g: Node3D = load("res://env/seer.glb").instantiate(); var mesh := {}
	for m in g.find_children("*", "MeshInstance3D", true, false): mesh[String(m.name)] = m.mesh
	g.free()
	var shine: ShaderMaterial = D._mat("shader_type spatial; render_mode unshaded; varying vec3 p; void vertex(){ p = VERTEX; } void fragment(){ vec3 v = reflect(-VIEW, normalize(NORMAL)); vec2 q = p.xy - vec2(0., .58); float k = q.x * .7 + q.y + v.x * .25 + v.y * .2; vec3 c = mix(vec3(.62, .44, .20), vec3(1., .86, .52), smoothstep(-.30, .28, k)); c = mix(c, vec3(1., .97, .84), .85 * smoothstep(.035, .02, abs(k - .06)) + .6 * smoothstep(.02, .01, abs(k - .13))); ALBEDO = c * mix(1., .72, smoothstep(.20, .25, length(q))); }")
	for i in 3:
		D.field._prop(mesh.toli_s, at(F.MIRROR[i]), "step", stage); var n: Node3D = D.field._prop(mesh.toli_d, at(F.MIRROR[i]), "step", stage); disc.append(n); var sh := MeshInstance3D.new(); sh.mesh = mesh.toli_g; sh.material_override = shine; n.add_child(sh); D.field._block(F.MIRROR[i], .30, 1.2, false); ang[i] = TURN[i][0]
		D.field._prop(mesh[["hun", "shuvuu", "hun2"][i]], at(F.STONES[i]), "menhir", stage); D.field._block(F.STONES[i], [.26, .16, .26][i], 9.0, false)
	D.field._prop(mesh.gal, at(F.FIRE), "step", stage); D.field._block(F.FIRE, .30, .4, false); D.field._block(F.SEER_SPOT, .30, 1.0, false)
	var tb := F.FIRE + Vector2(-0.45, 0.32); var tbn: Node3D = D.field._prop(mesh.shiree, at(tb), "step", stage); tbn.rotation_degrees.y = 38.0; D.field._block(tb, .20, .3, false)
	for s in [-.17, .17]: D.field._prop(mesh.ayaga, Vector3(s, .085, .0), "step", tbn)   # Жангар, Мөнх хоёрын аяга, гурав дахь нь өөрт нь
	wall = D.field._mat(D.field._haze(WALL)); wall.set_shader_parameter("tex", F.Tex.get_tex()); wall.set_shader_parameter("door", at(F.DOOR))
	for k in ["hana", "haalga"]: var w := MeshInstance3D.new(); w.mesh = mesh[k]; w.position = at(F.DOOR); w.material_override = wall; stage.add_child(w); leaf = w
	for i in 19:
		var x := -3.3 + i * 6.6 / 18.0; if absf(x) < 0.85: continue
		for z in [-.38, -.72]: D.field._block(F.DOOR + Vector2(x, z - .7 * pow(absf(x) / 3.3, 4.0)), .36, 99.0, false)
	for s in [-1, 1]: for z in [-.34, -.52, -.70]: D.field._block(F.DOOR + Vector2(s * .84, z), .34, 99.0, false)
	for x in [-.36, -.12, .12, .36]: D.field._block(F.DOOR + Vector2(x, -.20), .17, 99.0, false); D.field.solid[-1].append("lock"); lock.append(D.field.solid[-1])
	rays = _im("blend_add", "ALBEDO = COLOR.rgb * COLOR.a * pow(max(0., 1. - abs(UV.y * 2. - 1.)), 1.4) * (.82 + .18 * sin(UV.x * 9. - TIME * 5.));"); dark = _im("blend_mix", "ALBEDO = vec3(.04, .05, .10); ALPHA = COLOR.a * smoothstep(0., .25, UV.y) * smoothstep(1., .75, UV.y);")
	glow = MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(1.1, 1.1); glow.mesh = q; glow.material_override = D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never; uniform float k = 0.; void vertex(){ POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(0., 0., 0., 1.) + vec4(VERTEX.xy, .25, 0.)); } void fragment(){ vec2 p = UV * 2. - 1.; float r = length(p); float a = atan(p.y, p.x); ALBEDO = vec3(1., .82, .42) * k * (pow(max(0., 1. - r), 2.5) * 1.5 + pow(max(0., 1. - r), 1.5) * .5 * pow(abs(sin(a * 6. + TIME * .4)), 6.)); }"); stage.add_child(glow); glow.visible = false; glow.extra_cull_margin = 2.0
	# дөл: камер руу харсан хавтгай, гэрлийн толбо; манан: цөөн том зөөлөн хавтгай
	flame = D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled; " + NOISE + "void vertex(){ POSITION = PROJECTION_MATRIX * (MODELVIEW_MATRIX * vec4(0., VERTEX.y, 0., 1.) + vec4(VERTEX.x, 0., 0., 0.)); }
void fragment(){ vec2 p = vec2(UV.x * 2. - 1., 1. - UV.y); float n = gn(vec2(p.x * 2.5, p.y * 3. - TIME * 2.6)) - .5; float n2 = gn(vec2(p.x * 5. + 7., p.y * 6. - TIME * 4.)) - .5; float w = (1. - p.y) * (.62 + .25 * sin(p.y * 3.)); float d = abs(p.x + (n * .9 + n2 * .35) * p.y) / max(w, .02) + p.y * .35; float a = smoothstep(1., .55, d) * step(.0, p.y); ALBEDO = mix(vec3(1., .30, .04), mix(vec3(1., .62, .12), vec3(1., .92, .55), smoothstep(.45, .1, d)), smoothstep(.85, .4, d)) * a; }")
	var fq := QuadMesh.new(); fq.size = Vector2(.46, .60); fq.center_offset = Vector3(0, .30, 0); _still(fq, flame, at(F.FIRE) + Vector3(0, .06, 0)); var pq := PlaneMesh.new(); pq.size = Vector2(3.6, 3.6)
	_still(pq, D._mat("shader_type spatial; render_mode unshaded, blend_add, depth_draw_never; void fragment(){ float r = length(UV * 2. - 1.); ALBEDO = vec3(.42, .20, .05) * pow(max(0., 1. - r), 1.6) * (.85 + .15 * sin(TIME * 9.) * sin(TIME * 5.3)); }"), at(F.FIRE) + Vector3(0, .035, 0))
	mist = D._mat("shader_type spatial; render_mode unshaded, depth_draw_never; uniform float k = 1.; " + NOISE + "varying float id; void vertex(){ vec3 o = MODEL_MATRIX[3].xyz; id = o.x * 3.7 + o.z; o.x += sin(TIME * .13 + id) * .5; vec4 e = VIEW_MATRIX * vec4(o, 1.); POSITION = PROJECTION_MATRIX * (e + vec4(VERTEX.xy, 0., 0.)); }
void fragment(){ vec2 p = UV * 2. - 1.; float n = gn(vec2(UV.x * 3. + id + TIME * .10, UV.y * 2.2 - TIME * .03)) * .65 + gn(vec2(UV.x * 7. - TIME * .08, UV.y * 5. + id)) * .35; ALBEDO = vec3(.62, .74, .80); ALPHA = k * .62 * smoothstep(1., .15, length(p)) * smoothstep(.22, .75, n); }")
	var mq := QuadMesh.new(); mq.size = Vector2(4.4, 1.5)
	for p in [[-3.0, -1.4], [-2.7, 1.8], [4.3, -1.3], [4.1, .8], [-.4, -2.9], [1.8, -2.6], [-1.4, 3.8]]: _still(mq, mist, at(F.SEER + Vector2(p[0], p[1])) + Vector3(0, .42, 0))
	for n in stage.find_children("*", "GeometryInstance3D", true, false): if not n is MultiMeshInstance3D: n.set_meta("m", n.extra_cull_margin); n.extra_cull_margin = 9999.0   # эхний кадруудад шэйдэрээ бэлдэнэ
	_light(0.0); _warm()
func _warm() -> void:
	for i in 4: await get_tree().process_frame
	for n in stage.find_children("*", "GeometryInstance3D", true, false): if n.has_meta("m"): n.extra_cull_margin = n.get_meta("m")
	rays.extra_cull_margin = 9999.0; dark.extra_cull_margin = 9999.0
const NOISE := "float gh(vec2 q){ q = mod(q, 64.); return fract(sin(dot(q, vec2(12.71, 31.17))) * 437.585); } float gn(vec2 q){ vec2 i = floor(q); vec2 f = q - i; f = f * f * (3. - 2. * f); return mix(mix(gh(i), gh(i + vec2(1., 0.)), f.x), mix(gh(i + vec2(0., 1.)), gh(i + vec2(1.)), f.x), f.y); } "
# хад: ойн чулуутай ижил будалт, дээр нь тусгасан гэрэл, гурван хөшөөний сүүдэр (sh: x-ууд), сийлсэн хаалганы зураас, алтан гэрэл
const WALL := "shader_type spatial; render_mode unshaded, cull_disabled; " + F.Tex.GRASS + "uniform vec3 hero = vec3(0.); uniform vec3 eye = vec3(0., 5., 5.); uniform vec3 door = vec3(0.); uniform vec4 sh = vec4(9., 9., 9., 0.); uniform float mid = 0.; uniform float gold = 0.; varying vec3 wp; varying vec3 wn; varying vec4 vc;
float cover(vec3 o){ float dz = o.z - hero.z; float ray = hero.y + dz * (eye.y - hero.y) / max(eye.z - hero.z, .3); return smoothstep(1.5, .8, abs(o.x - hero.x)) * smoothstep(.1, .5, dz) * smoothstep(ray + 1.2, ray + .6, 0.); }
float dith(vec2 f){ return fract(52.9829189 * fract(dot(floor(f), vec2(.06711056, .00583715)))); }
float man(vec2 p, float hat){ float b = max(abs(p.x) - mix(.245, .205, clamp(p.y / .95, 0., 1.)), p.y - 1.02); float h = length(p - vec2(0., 1.24)) - .16; float c = max(abs(p.x) - mix(.205, .03, (p.y - 1.29) / .25), max(1.27 - p.y, p.y - 1.54)); return min(min(b, h), hat > .5 ? c : length((p - vec2(0., 1.34)) * vec2(.85, 1.1)) - .15); }
float bird(vec2 p){ float x = abs(p.x); float a = max(x - .045, p.y - 1.5); float b = length((p - vec2(0., 1.57)) * vec2(1.4, 1.)) - .16; float h = length(p - vec2(0., 1.78)) - .075; float top = 1.68 - .27 * x * x; float lo = top - .20 * pow(max(0., 1. - x / .86), .6) - .06; return min(min(a, b), min(h, max(max(p.y - top, lo - p.y), x - .80))); }
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; vc = COLOR; }
void fragment(){ float cv = 1. - cover(wp); if (cv < .99 && cv < dith(FRAGCOORD.xy)) discard;
	vec3 n = normalize(wn); float l = dot(n, normalize(vec3(-.42, .62, .66))); vec3 c = pow(vc.rgb, vec3(1.45)); float t = hee((abs(n.y) > .6 ? wp.xz : wp.xy + wp.zz * .7) * .75) - .5; l += t * 1.1; c *= 1. + t * 1.5; c *= mix(vec3(.50, .56, .70), vec3(1.), smoothstep(-.12, .16, l)) * (1. + .22 * smoothstep(.50, .75, l));
	vec2 p = wp.xy - door.xy; float front = smoothstep(.25, .6, n.z) * step(door.z - .9, wp.z); float px = max(length(fwidth(p)), .004);
	float win = sh.w * front * smoothstep(2.5, 1.5, abs(p.x - mid)) * smoothstep(2.25, 1.9, p.y); float s = min(min(man(p - vec2(sh.x, 0.), 1.), man(p - vec2(sh.z, 0.), 0.)), bird(p - vec2(sh.y, 0.))); s = smoothstep(.02 + px, -.02, s);
	vec2 q = abs(p - vec2(0., .5)) - vec2(.5, .95); float edge = min(abs(max(q.x, q.y)), max(abs(p.x), q.y)); float cut = front * smoothstep(.016 + px, .010, edge); c *= mix(1., .45, cut);
	c = mix(c * mix(1., .80, sh.w * front), c * vec3(1.75, 1.55, 1.15) + vec3(.05, .035, .01), win * (1. - s)); c = mix(c, c * vec3(.42, .42, .60), win * s); float g = front * gold * (smoothstep(.07, .0, edge) + .35 * smoothstep(.30, .0, edge)); c += vec3(1., .66, .18) * g;
	ALBEDO = mix(c, FOGC, smoothstep(9.5, 16., length(wp.xz))); }"
func _im(mode: String, code: String) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = ImmediateMesh.new(); m.material_override = D._mat("shader_type spatial; render_mode unshaded, %s, depth_draw_never, cull_disabled; void fragment(){ %s }" % [mode, code]); m.custom_aabb = AABB(Vector3(-20, -2, F.SEER.y - 14), Vector3(40, 14, 30)); stage.add_child(m); return m
func _still(q: Mesh, m: Material, p: Vector3) -> void: var n := MeshInstance3D.new(); n.mesh = q; n.material_override = m; n.position = p; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; stage.add_child(n)
func at(q: Vector2) -> Vector3: return Vector3(q.x, F.height(q.x, q.y), q.y)
func goal_at() -> Vector3: return at(F.MIRROR[step_])
func talking() -> bool: return state in ["meet", "last"]
func keep() -> Dictionary: return {"state": "wait" if state in ["wait", "meet"] else ("puzzle" if state == "puzzle" else "done"), "step": step_, "ang": ang}
func restore(d: Dictionary) -> void:
	var s: String = d.get("state", "wait"); if s == "wait": return
	state = s; step_ = clampi(int(d.get("step", 0)), 0, 2); var a: Array = d.get("ang", ang); for i in 3: ang[i] = clampf(a[i], TURN[i][1], TURN[i][2]) if a.size() == 3 else ang[i]
	if s == "done":
		done = true; step_ = 2; for i in 3: ang[i] = goal(i)
		opened = 1.0; leaf.position = at(F.DOOR) + Vector3(0, -1.86, 0); for q in lock: q[1] = -1.0
		_rest(); body.face.mood = "happy"
	_light(0.0)
func busy() -> bool: return on
func who() -> RefCounted: return {"s": body.face, "ask": body.face, "j": D.hero.face, "m": D.munkh.body.face}.get(L()[0])
func L() -> Array: return PLAY[state][line]
static func dir(a: float) -> Vector3: return Vector3(sin(deg_to_rad(a)), 0, -cos(deg_to_rad(a)))
static func goal(i: int) -> float: return rad_to_deg(atan(SLOPE)) if i == 2 else rad_to_deg(atan2(F.MIRROR[i + 1].x - F.MIRROR[i].x, F.MIRROR[i].y - F.MIRROR[i + 1].y))

# ---- хэсэх үед кадр бүрд
func step(d: float) -> void:
	var h: Vector3 = D.hero.position; var r := Vector2(h.x - F.SEER.x, h.z - F.SEER.y).length(); stage.visible = r < 19.0; if not stage.visible: return
	told = maxf(0.0, told - d); _alive(d, h) if not gone else null
	if state == "done" and not gone and not body.seat and r > 8.0: _rest()
	if D.trans >= 0.0 or D.hero.lift > 0.02 or D.hero.act_name in ["roll", "flip", "hop", "vault"]: return
	if state == "wait" and Vector2(h.x - F.FIRE.x, h.z - F.FIRE.y).length() < 1.75 or state == "wait" and Vector2(h.x - F.SEER_J.x, h.z - F.SEER_J.y).length() < 0.6:
		if D.munkh.state == "follow": begin("meet")
		elif told <= 0.0: told = 7.0; D.bag.say("", "Гурав дахь аяга эзнээ хүлээж байна. Ойд нуугдсан хүүг ол")
func _alive(d: float, h: Vector3) -> void:   # Алтанцээж амьсгалж, ойртсон хүн рүү харна
	var to := h - body.position; var y := clampf(wrapf(rad_to_deg(atan2(to.x, to.z)) - body.rotation_degrees.y, -180, 180), -50.0, 50.0) if to.length() < 5.0 else 0.0; body.face.mood = "happy" if state == "done" and to.length() < 2.2 else "calm"; body.tip = body.tip.lerp(Vector3(0, y, 0), 1.0 - exp(-d * 3.0)); body.vel = 0.0; body.step(d)
func _rest() -> void: body.seat = true; body.armed = false; body.gesture({}); body.position = at(F.SEER_SPOT); body.rotation_degrees.y = -40.0; glow.visible = false
func near() -> bool: return state == "puzzle" and not on and Vector2(D.hero.position.x, D.hero.position.z).distance_to(F.MIRROR[step_]) < 2.2 and D.hero.lift < 0.02
func _calm() -> void:   # тоглогчийн удирдлагыг зогсооно
	D.joy_id = -1; D.joy = Vector2.ZERO; D.press.clear(); D.grab.clear(); D.want = ""; D.low = false; D.v = Vector3.ZERO; D.jv = 0.0; D.hero.duck = 0.0; D.hero.lift = 0.0; D.bag.toast = []; D.hist.clear(); finger = -1
	if D.hero.armed: D.hero.act("sheath")
	elif D.hero.act_name != "": D.hero.act_name = ""
	aim = D.cam.position - D.cam.global_basis.z * D.dist; far = D.dist; turn = 0.0; lift = D.tilt
func begin(n: String) -> void: state = n; on = true; line = -1; _calm(); next()
func next() -> void:
	line += 1; t = 0.0; full = false; if line >= PLAY[state].size(): _over(); return
	var l := L(); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; H.face.hush(); B.face.hush(); body.face.hush(); H.face.mood = l[2]; B.face.mood = l[3]; body.face.mood = l[4]; rows = _wrap(l[1], D.munkh.text_box().size.x - 52 * D.u(), 19)
	H.gesture(D.munkh.GEST[l[5]] if l[0] == "j" and l[5] != "" else {}); H.hand = [2, 2] if l[0] == "j" and l[5] != "" else [0, 0]; H.hands(); B.gesture(D.munkh.GEST[l[5]] if l[0] == "m" and l[5] != "" else {}); body.gesture(T3.POSE[l[5]] if l[0] == "s" and l[5] != "" else {})
	H.face.look = Vector2(0, -3) if l[0] == "hush" else Vector2(0.8, -0.6); B.face.look = Vector2(0.8, 0.0); body.face.look = Vector2(-0.6, 1.0)
	if l[0] != "hush": who().speak(l[1])
	D.ui.queue_redraw()
func _over() -> void:
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body
	for n in [H, B, body]: n.face.hush(); n.gesture({}); n.tip = Vector3.ZERO; n.face.look = Vector2.ZERO
	H.hand = [0, 0]; H.hands(); H.face.mood = "calm"; B.face.mood = "happy"
	if state == "meet": state = "puzzle"; play()
	else: state = "page"; t = 0.0; body.gesture(T3.POSE.raise); body.face.mood = "sleep"; glow.visible = true
	D.ui.queue_redraw()
func play() -> void: on = true; _calm(); t = 0.0; idle = 0.0; moved = 0.0; D.ui.queue_redraw()
func leave() -> void:   # оньсогоос түр гарах, хуудсыг хаах
	var H: Node3D = D.hero; var B: Node3D = D.munkh.body; on = false; finger = -1; H.gesture({}); H.hand = [0, 0]; H.hands(); H.vel = 0.0; H.position = D.field.solve(H.position); B.position = D.field.solve(B.position); D.yaw = H.rotation_degrees.y; D.munkh.yaw = B.rotation_degrees.y; D.munkh.trail = [H.position]; D.munkh.run = Vector3.ZERO; H.spr.clear(); B.spr.clear(); D.look = H.position; D.peace = maxf(D.peace, 2.5); D.ui.queue_redraw()
	if state == "page": state = "done"; done = true; body.gesture({}); body.face.mood = "happy"; D.bag.say("", "Далд зам нээгдлээ")

# ---- оролт
func input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed:
		if state == "puzzle" and ev.keycode in [KEY_LEFT, KEY_RIGHT]: rotate_by(2.0 if ev.keycode == KEY_RIGHT else -2.0)
		elif ev.echo: return
		elif ev.keycode == KEY_ESCAPE: tap(D.munkh.skip_box().get_center())
		elif state != "puzzle": tap(answer_box(RIGHT).get_center() if talking() and L()[0] == "ask" and full else Vector2.ZERO)
	elif ev is InputEventScreenTouch:
		var p: Vector2 = D.to_l(ev.position)
		if ev.pressed:
			tap(p)
			if on and state == "puzzle" and finger < 0: finger = ev.index; last = p
		elif ev.index == finger: finger = -1
	elif ev is InputEventScreenDrag and ev.index == finger and state == "puzzle":   # гэрлийн үзүүр хурууг дагана
		var p: Vector2 = D.to_l(ev.position); var m := at(F.MIRROR[step_]) + Vector3(0, .58, 0); var a: float = ang[step_]; var o: Vector2 = D.at(m); var e: Vector2 = D.at(m + dir(a) * 2.6); var e2: Vector2 = D.at(m + dir(a + 1.0) * 2.6); var v := e2 - e; var n := v.normalized(); rotate_by((p - last).dot(n) / maxf(v.length(), 0.5 * D.u())); last = p
func rotate_by(a: float) -> void: a = clampf(a, -9.0, 9.0); ang[step_] = clampf(ang[step_] + a, TURN[step_][1], TURN[step_][2]); moved += absf(a); idle = 0.0; _check()
func _check() -> void:
	if absf(ang[step_] - goal(step_)) > SNAP[step_]: return
	ang[step_] = goal(step_); flash = 1.0; finger = -1; moved = 0.0; idle = 0.0
	if step_ < 2: step_ += 1
	else: state = "open"; t = 0.0
func tap(p: Vector2) -> void:
	if state == "page":
		if t > 0.8: leave()
	elif state == "open": return
	elif D.munkh.skip_box().grow(8 * D.u()).has_point(p):
		if state == "puzzle": leave()
		elif state == "meet" and line < ASK: line = ASK - 1; next()   # оньсого хүртэл алгасна
		elif state == "meet" and L()[0] == "ask": who().hush(); full = true
		else: _over()
	elif talking():
		var l := L(); if t < 0.2 or l[0] == "hush": return
		if not full: full = true; who().hush()
		elif l[0] == "ask":
			for i in 3:
				if answer_box(i).grow(5 * D.u()).has_point(p): _answer(i)
		else: next()
func _answer(i: int) -> void:
	if i == RIGHT: next()
	elif not wrong.has(i): wrong[i] = true; nod = 1.0; body.face.mood = "laugh"

# ---- яриа, оньсого, нээгдэх, хуудас: demo.gd _process-оос зөвхөн энэ ажиллана
func act(d: float) -> void:
	t += d; flash = maxf(0.0, flash - d * 1.4); nod = maxf(0.0, nod - d * 0.8); var H: Node3D = D.hero; var B: Node3D = D.munkh.body; var k := 1.0 - exp(-d * 5.0); D.v = Vector3.ZERO
	if talking():
		var l := L()
		if state != "last": _go(H, at(F.SEER_J), 126.0, d, 1.5); _go(B, at(F.SEER_M), 150.0, d, 1.3)   # last-д хаалганы дэргэд зогсоно: хоёр байр руу зэрэг явуулбал газар дээрээ гүйнэ
		if l[5] == "spin":   # Жангар эргэж цавчихыг сурна
			if t <= d * 1.5: H.armed = true; H.act_name = ""; H.act("spin"); D.duu.play("swing_big", 1.0)
			if t > .28 and t - d <= .28: D.fx.dust(H.position, 10, 1.6, 0)
			if t > 1.15 and H.armed and H.act_name == "": H.act("sheath")
			if t > 2.7: next(); return
		elif l[0] == "hush" and t > 1.9: next(); return
		if l[0] != "hush" and not full and not who().talking: full = true
		if nod <= 0.0 and body.face.mood == "laugh": body.face.mood = l[4]
		H.tip = H.tip.lerp(Vector3(14 if l[0] == "hush" and state != "last" else 4, 0, 0) if state != "meet" or line != HILT else Vector3(26, 38, 0), k); B.tip = B.tip.lerp(Vector3(-4, 0, 0), k); body.tip = body.tip.lerp(Vector3(-6 if body.seat else 2, (-10.0 if line % 2 else 6.0) + 16.0 * sin(nod * 18.0) * nod, 0), k)
	elif state == "puzzle":
		idle += d; var q := at(F.MIRROR[step_]); _go(H, at(F.MIRROR[step_] + Vector2(-0.42, 0.62)), rad_to_deg(atan2(q.x - H.position.x, q.z - H.position.z)), d, 2.6); _go(B, at(F.MIRROR[step_] + Vector2(0.75, 0.85)), rad_to_deg(atan2(q.x - B.position.x, q.z - B.position.z)), d, 2.3)
		var there: bool = H.position.distance_to(at(F.MIRROR[step_] + Vector2(-0.42, 0.62))) < 0.1; H.gesture(D.munkh.GEST.open if there else {}); H.face.mood = "bold"; B.face.mood = "wow"; H.tip = H.tip.lerp(Vector3.ZERO, k); B.tip = B.tip.lerp(Vector3.ZERO, k); body.face.mood = "calm"; body.tip = body.tip.lerp(Vector3(0, clampf(wrapf(rad_to_deg(atan2(q.x - body.position.x, q.z - body.position.z)) + 40.0, -180, 180), -55, 55), 0), k)
	elif state == "open":   # алтан хүрээ гэрэлтэж, хаалга газарт шингэнэ
		H.gesture({}); H.face.mood = "wow"; B.face.mood = "wow"; var c := at(F.DOOR); _go(H, at(F.DOOR + Vector2(-0.35, 2.9)), rad_to_deg(atan2(c.x - H.position.x, c.z - H.position.z)), d, 2.4); _go(B, at(F.DOOR + Vector2(0.45, 2.7)), rad_to_deg(atan2(c.x - B.position.x, c.z - B.position.z)), d, 2.4)
		opened = clampf((t - 1.3) / 1.5, 0.0, 1.0); leaf.position = c + Vector3(0.012 * sin(t * 60.0) if opened > 0.0 and opened < 1.0 else 0.0, -1.86 * smoothstep(0.0, 1.0, opened), 0)
		if t > 3.3: _stand(); begin("last"); return
	if state in ["last", "page"]: _go(H, at(F.DOOR + Vector2(-0.35, 2.9)), 30.0, d, 2.4); _go(B, at(F.DOOR + Vector2(0.45, 2.7)), 30.0, d, 2.4)
	if state == "page": glow.position = body.global_position; _staff_glow(minf(1.0, t))
	H.step(d); B.step(d); body.vel = 0.0; body.step(d); _light(d); _camera(d); D.ui.queue_redraw()
func _stand() -> void:
	for s in lock: s[1] = -1.0
	body.seat = false; body.armed = true; body.position = at(F.DOOR + Vector2(1.45, 1.75)); body.rotation_degrees.y = -28.0; body.spr.clear()
func _staff_glow(k: float) -> void: glow.global_position = body.sk.global_transform * (body.sk.get_bone_global_pose(body.rest.handR) * Vector3(0.0, -0.05, 0.30)); glow.material_override.set_shader_parameter("k", k)
func _go(n: Node3D, to: Vector3, face: float, d: float, v: float) -> void: D.munkh._go(n, to, face, d, v)
# гэрэл, сүүдэр: толь бүрийн эргэлт, туяа, хадан дээрх сүүдрийн байрлал
func _light(d: float) -> void:
	var sun := Vector3(-.42, .62, .66).normalized(); var R: ImmediateMesh = rays.mesh; var S: ImmediateMesh = dark.mesh; R.clear_surfaces(); S.clear_surfaces(); var fin := state in ["open", "last", "page", "done"]; var go := 3 if fin else step_ + 1
	for i in 3: lit[i] = move_toward(lit[i], 1.0 if i < go else 0.0, d * 3.0 if d > 0.0 else 1.0); var out := dir(ang[i]); var inn := sun if i == 0 else -dir(goal(i - 1)); var n := (out + inn * Vector3(1, 0, 1).normalized()).normalized() if i == 0 else (out + inn).normalized(); disc[i].rotation.y = atan2(n.x, n.z)
	mist.set_shader_parameter("k", 1.0 - 0.75 * opened); wall.set_shader_parameter("gold", (flash if state == "open" else 0.0) + (clampf(t / 0.8, 0.0, 1.0) * (1.0 - opened) if state == "open" else 0.0)); var tn := tan(deg_to_rad(ang[2])); var c := F.DOOR; var x := []; for q in F.STONES: x.append(q.x - c.x + (q.y - c.y) * tn)
	wall.set_shader_parameter("sh", Vector4(x[0], x[1], x[2], lit[2])); wall.set_shader_parameter("mid", F.MIRROR[2].x + (F.MIRROR[2].y - c.y) * tn - c.x)
	R.surface_begin(Mesh.PRIMITIVE_TRIANGLES); var A := at(F.MIRROR[0]) + Vector3(0, .58, 0); _ray(R, A + sun * 7.0, A, .55, .26, Color(1, .88, .55, .55), sun.cross(Vector3.UP).normalized())
	for i in 3:
		var p := at(F.MIRROR[i]) + Vector3(0, .58, 0); var v := dir(ang[i]); var w: float = lit[i] * (1.0 - .45 * opened); if w <= 0.0: continue
		var done: bool = i < step_ or fin; var len := 5.4 if not done else (at(F.MIRROR[mini(i + 1, 2)]) + Vector3(0, .58, 0)).distance_to(p); var cc := Color(1, .86, .48, w * (1.0 if done or i == 2 else .85))
		if i < 2: _ray(R, p, p + v * len, .11, .11 if done else .20, cc, Vector3.UP); _ray(R, p, p + v * len, .11, .11 if done else .20, cc, v.cross(Vector3.UP)); _ray(R, p + Vector3(0, -.55, 0), p + v * len + Vector3(0, -.55, 0), .22, .30, Color(cc, w * .35), v.cross(Vector3.UP))
		else:   # гурав дахь толь: хөшөөнүүд рүү тэлсэн гэрэл
			var z: float = (p.z - c.y) / maxf(.3, -v.z); _ray(R, p + Vector3(0, -.545, 0), p + v * z + Vector3(0, -.545, 0), .25, 1.9, Color(1, .80, .42, w * .42), v.cross(Vector3.UP)); _ray(R, p, p + v * z * .8, .16, 1.1, Color(1, .86, .5, w * .22), v.cross(Vector3.UP))
	R.surface_end()
	if lit[2] > 0.01:   # хөшөөнөөс хад хүртэлх газрын сүүдэр
		S.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 3: var a := at(F.STONES[i]) + Vector3(0, .03, 0); var b := Vector3(c.x + x[i], a.y, c.y + .02); _ray(S, a, b, [.22, .06, .22][i], [.22, .06, .22][i], Color(1, 1, 1, .52 * lit[2]), Vector3(1, 0, 0))
		S.surface_end()
func _ray(m: ImmediateMesh, a: Vector3, b: Vector3, wa: float, wb: float, c: Color, s: Vector3) -> void:
	var l := a.distance_to(b); for q in [[a, -wa, 0, 0], [a, wa, 0, 1], [b, wb, 1, 1], [a, -wa, 0, 0], [b, wb, 1, 1], [b, -wb, 1, 0]]: m.surface_set_color(Color(c, c.a * (1.0 if q[2] == 0 else (.55 if l > 5.3 else 1.0)))); m.surface_set_uv(Vector2(q[2] * l, q[3])); m.surface_add_vertex(q[0] + s * q[1])

func _camera(d: float) -> void:
	var A := aim; var f := far; var r := 0.0; var up := 8.0; var k := 1.0 - exp(-d * 3.2)
	if state == "meet":
		var l := L(); var s := body.position
		if state == "meet" and line == HILT: A = D.hero.position + Vector3(.05, .52, 0); f = 2.2; r = rad_to_deg(D.hero.rotation.y) + 66.0; up = 6.0
		elif line == 0 or l[0] == "hush": A = at(F.FIRE).lerp(at(F.SEER_J), .30) + Vector3(0, .42, 0); f = 5.2; r = 16.0; up = 13.0
		elif l[0] in ["s", "ask"]: A = s + Vector3(-.02, .50 if l[0] == "s" else .46, 0); f = 2.7 if l[0] == "s" else 3.1; r = -5.0; up = 6.0
		elif l[0] == "m": A = D.munkh.body.position + Vector3(0, .58, 0); f = 2.5; r = 128.0; up = 5.0
		else: A = at(F.SEER_J) + Vector3(.16, .70, .10); f = 3.1; r = 112.0; up = 6.0
	elif state == "puzzle": var v: Array = VIEW[step_]; A = v[0] + Vector3(F.SEER.x, 0, F.SEER.y); f = v[1]; r = v[2]; up = v[3]; k = 1.0 - exp(-d * 2.6)
	elif state == "open": A = at(F.DOOR) + Vector3(-.35, .78, 0); f = 7.2; r = 24.0; up = 13.0; k = 1.0 - exp(-d * 1.8)
	elif state == "last" and L()[5] == "spin": A = D.hero.position + Vector3(0, .62, 0); f = 3.7; r = 34.0; up = 11.0
	elif state == "last" and L()[0] == "j": A = D.hero.position + Vector3(0, .74, 0); f = 2.8; r = 40.0; up = 4.0
	elif state == "last": A = body.position + Vector3(-.10, .74, 0); f = 3.5; r = -14.0; up = 4.0
	else: A = body.position + Vector3(.95, .74, 0); f = 4.0; r = -14.0; up = 3.0
	if absf(r - turn) > 60.0 or talking() and aim.distance_to(A) > 1.2 and state == "last": turn = r; aim = A; far = f; lift = up
	aim = aim.lerp(A, k); far = lerpf(far, f, k); turn = lerpf(turn, r, k); lift = lerpf(lift, up, k)
	var z := Basis.from_euler(Vector3(deg_to_rad(-lift), deg_to_rad(turn), 0)); var c: Camera3D = D.cam; c.position = aim - z.y * far * (0.05 if talking() else 0.0) + z.z * far; c.position.y = maxf(c.position.y, F.base(c.position.x, c.position.z) + 0.25); c.basis = z * Basis(Vector3.BACK, PI / 2) if D.side else z; D.tilt = lift; D.dist = far; D.field.follow(D.hero.position + Vector3(0, 0.5, 0), c.position)

# ---- бичвэр, товч
func _wrap(s: String, w: float, z: float) -> PackedStringArray:
	var out: PackedStringArray = []; var f := int(z * D.u()); var cur := ""
	for x in s.split(" "):
		var n: String = x if cur == "" else cur + " " + x
		if D.font.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, f).x > w and cur != "": out.append(cur); cur = x
		else: cur = n
	out.append(cur); return out
func answer_box(i: int) -> Rect2: var k: float = D.u(); var w := 158 * k; var r: Rect2 = D.munkh.text_box(); return Rect2(D.size.x / 2 + (i - 1) * (w + 16 * k) - w / 2, r.position.y - 82 * k, w, 48 * k)
func draw(ui: Control) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh
	if state == "page": page(ui, PAGE, t); return
	if state == "open": return
	var s: Rect2 = N.skip_box(); N._box(ui, s, Color(0.10, 0.11, 0.14, 0.72), Color(YELLOW, 0.7), 1.5, 18); D._text("Гарах" if state == "puzzle" else "Алгасах", s.get_center(), 14)
	if state == "puzzle": _guide(ui); return
	var l := L(); if l[1] == "": return
	var r: Rect2 = N.text_box(); N._box(ui, r, Color(0.09, 0.08, 0.09, 0.90), YELLOW, 2.5, 14); var j: bool = l[0] == "j"; var w := (108.0 if l[0] in ["j", "m"] else 142.0) * k; var tag := Rect2(r.position.x + 22 * k if j else r.end.x - 22 * k - w, r.position.y - 19 * k, w, 32 * k); var m: bool = l[0] == "m"; N._box(ui, tag, Color(0.16, 0.30, 0.62) if j else Color(0.68, 0.36, 0.10) if m else Color(0.13, 0.36, 0.24), YELLOW, 2.0, 16); D._text("Жангар" if j else "Мөнх" if m else "Алтанцээж", tag.get_center(), 17)
	var c: int = l[1].length() if full else int(who().at); var y := r.position.y + (r.size.y - (rows.size() - 1) * 26 * float(D.ts()) * k) / 2 + 9 * k
	for q in rows:
		if c > 0: ui.draw_string(D.font, Vector2(r.position.x + 26 * k, y), q.left(c), HORIZONTAL_ALIGNMENT_LEFT, -1, int(19 * float(D.ts()) * k), Color(1, 0.97, 0.90))
		c -= q.length() + 1; y += 26 * float(D.ts()) * k
	if not full: return
	if l[0] == "ask":
		for i in 3: var b := answer_box(i); var no := wrong.has(i); N._box(ui, b, Color(0.12, 0.16, 0.22, 0.55 if no else 0.94), Color(0.5, 0.5, 0.5, 0.6) if no else YELLOW, 2.5, 22); D._text(ANSWERS[i], b.get_center(), 20, Color(0.7, 0.7, 0.7, 0.7) if no else Color(1, 0.97, 0.9))
	else: var e := Vector2(r.end.x - 20 * k, r.end.y - 17 * k + 2.5 * k * sin(t * 6.0)); ui.draw_colored_polygon(PackedVector2Array([e + Vector2(-7, -5) * k, e + Vector2(7, -5) * k, e + Vector2(0, 5) * k]), YELLOW)
func _guide(ui: Control) -> void:   # заавар нэг мөр, идэвхтэй толины хоёр сум, хүрэх ёстой толь дээр цагираг, хуруу
	var k: float = D.u(); var N: Node3D = D.munkh; var f := int(18 * k); var w: float = D.font.get_string_size(HINT[step_], HORIZONTAL_ALIGNMENT_LEFT, -1, f).x + 44 * k; var b := Rect2((D.size.x - w) / 2, 14 * k, w, 40 * k); N._box(ui, b, Color(0.09, 0.08, 0.09, 0.82), YELLOW, 2.0, 18); D._text(HINT[step_], b.get_center(), 18)
	for i in 3: ui.draw_circle(Vector2(D.size.x / 2 + (i - 1) * 20 * k, 66 * k), 5 * k, YELLOW if i < step_ else Color(1, 1, 1, 0.35 + (0.4 * absf(sin(t * 3.0)) if i == step_ else 0.0)))
	var m := at(F.MIRROR[step_]) + Vector3(0, .58, 0); var o: Vector2 = D.at(m); var r := 46.0 * k; var a := dir(ang[step_]); var e: Vector2 = (D.at(m + a * 1.2) - o).normalized(); var h := e.angle(); var pul := 1.0 + 0.05 * sin(t * 5.0)
	for s in [-1.0, 1.0]:
		var h0: float = h + s * 0.32; var h1: float = h + s * 1.02; ui.draw_arc(o, r * pul, h0, h1, 16, Color(0.15, 0.08, 0.02, 0.8), 9 * k, true); ui.draw_arc(o, r * pul, h0, h1, 16, YELLOW, 5 * k, true); var p := o + Vector2.from_angle(h1) * r * pul; var tn := Vector2.from_angle(h1 + s * PI / 2); var nn := Vector2.from_angle(h1); ui.draw_colored_polygon(PackedVector2Array([p + tn * 15 * k, p + nn * 10 * k, p - nn * 10 * k]), YELLOW)
	if step_ < 2: var g: Vector2 = D.at(at(F.MIRROR[step_ + 1]) + Vector3(0, .58, 0)); var z := fposmod(t * 0.8, 1.0); ui.draw_arc(g, (26 + 20 * z) * k, 0, TAU, 40, Color(YELLOW, 1.0 - z), 4 * k, true); ui.draw_arc(g, 26 * k, 0, TAU, 40, Color(YELLOW, 0.9), 3 * k, true)
	if moved < 8.0 or idle > 7.0:   # хуруугаар чирэхийг үзүүлнэ
		var c: Vector2 = D.at(m + dir(ang[step_]) * 2.0); var v := e.orthogonal() * (34.0 * k * sin(t * 2.4)); var q := c + v; ui.draw_circle(q, 17 * k, Color(1, 1, 1, 0.35)); ui.draw_circle(q, 11 * k, Color(1, 1, 1, 0.85)); ui.draw_arc(q, 17 * k, 0, TAU, 32, Color(0.2, 0.1, 0.05, 0.8), 2 * k, true)
func page(ui: Control, PAGE: Array, t: float, head := "Туулийн хуудас") -> void:   # «Туулийн хуудас»: hongor.gd ч хэрэглэнэ
	var k: float = D.u(); var N: Node3D = D.munkh; var a := smoothstep(0.3, 0.9, t); if a <= 0.0: return
	var w := minf(400 * k, D.size.x * 0.56); var r := Rect2(D.size.x - w - 40 * k, 34 * k + (1.0 - a) * 30 * k, w, D.size.y - 68 * k); N._box(ui, r, Color(0.95, 0.88, 0.72, 0.97 * a), Color(0.62, 0.40, 0.14, a), 4.0, 14); ui.draw_rect(r.grow(-11 * k), Color(0.72, 0.50, 0.20, 0.8 * a), false, 1.5 * k)
	var ink := Color(0.24, 0.13, 0.06, a); var red := Color(0.62, 0.18, 0.10, a); var x := r.position.x + 32 * k; var y := 0.0; var put := func(h: float, s: String, z: float, c: Color) -> void: ui.draw_string(D.font, Vector2(x, r.position.y + 46 * k + h), s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(z * k), c)
	var z := 19.0; var fits := func() -> bool: 
		var h: float = 88 * k
		for p in PAGE.slice(1): h += 39 * k + _wrap(p[1], w - 64 * k, z).size() * z * 1.37 * float(D.ts()) * k
		return h < r.size.y - 100 * k
	while z > 13.0 and not fits.call(): z -= 1.0   # нарийн дэлгэцэнд багтаана
	put.call(y, head, 15, red); y += 38 * k; put.call(y, PAGE[0], 32, ink); y += 16 * k; ui.draw_line(Vector2(x, r.position.y + 46 * k + y), Vector2(r.end.x - 32 * k, r.position.y + 46 * k + y), Color(0.72, 0.50, 0.20, a), 2 * k); y += 34 * k
	for p in PAGE.slice(1):
		put.call(y, p[0], 16, red); y += 27 * k
		for q in _wrap(p[1], w - 64 * k, z): put.call(y, q, z, ink); y += z * 1.37 * float(D.ts()) * k
		y += 12 * k
	if t > 0.9: var b := Rect2(r.get_center().x - 62 * k, r.end.y - (58 if r.position.y + 46 * k + y < r.end.y - 36 * k else 20) * k, 124 * k, 38 * k); N._box(ui, b, Color(0.42, 0.22, 0.10), YELLOW, 2.0, 18); D._text("Хаах", b.get_center(), 17)
func mark() -> void:   # газрын зураг дээрх тэмдэг: уулзаагүй бол толгой дээр нь, оньсого дутуу бол толин дээр
	if not stage.visible or D.trans >= 0.0: return
	var p := body.position + Vector3(0, 1.0, 0) if state == "wait" else at(F.MIRROR[step_]) + Vector3(0, 1.25, 0); if state in ["wait", "puzzle"] and p.distance_to(D.hero.position) < 8.0 and not D.cam.is_position_behind(p): D._text("!", D.at(p + Vector3(0, 0.04 * sin(Time.get_ticks_msec() * 0.005), 0)), 26, YELLOW)
