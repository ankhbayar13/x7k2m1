# Хар манангийн дугуй хана: тулаан, яриа, боссын талбайг тойрч цаадхыг нуана. D = demo.gd
# set_ring(төв, радиус, өндөр), up 0..1 босох, eye камер. Камер цагирагийн гадна гарвал хана нь камерыг багтаатал өндөг шиг сунана.
extends MeshInstance3D
const F := preload("res://field.gd")
var D: Node; var up := 0.0; var mid := Vector3.ZERO; var r := 4.7; var mad := 0.0
const CODE := "shader_type spatial; render_mode unshaded, cull_disabled, blend_mix, depth_draw_never; uniform float up = 0.; uniform float mad = 0.; uniform float rows = 3.; uniform vec3 eye; uniform vec3 mid; uniform float rad = 5.; varying vec3 wp; void vertex(){ vec2 e = eye.xz - mid.xz; float l = length(e); vec2 w = VERTEX.xz - mid.xz; float k = max(0., l + 1.6 - rad) * smoothstep(-.35, 1., dot(normalize(w), e / max(l, .01))); w += normalize(w) * k; VERTEX.xz = mid.xz + w; VERTEX.y -= k * .45 * (1. - UV.y); wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; }
float n(vec2 p){ return sin(p.x + sin(p.y * 1.7)) * sin(p.y + sin(p.x * 1.3)) * .5 + .5; }
void fragment(){ vec2 q = vec2(UV.x * 44., UV.y * rows); float a = n(q + vec2(TIME * .5, -TIME * .7)) * .6 + n(q * 2.3 + vec2(-TIME * .7, -TIME * 1.1)) * .4; float h = UV.y + (a - .5) * .42; float k = smoothstep(up * 1.02, up * .55 - .1, h) * step(.001, up);
	vec3 c = mix(vec3(.026, .013, .048), vec3(.17, .09, .26), smoothstep(.45, .95, a) * smoothstep(.05, .7, UV.y)); c = mix(c, vec3(.30, .03, .02), mad * smoothstep(.55, .95, a) * .7);
	float d = length(wp.xz - eye.xz);
	ALBEDO = c; ALPHA = k * .985 * smoothstep(1.3, 3.0, d); }"
func _ready() -> void: visible = false; mesh = ArrayMesh.new(); material_override = D._mat(CODE)
func set_ring(c: Vector3, rr: float, tall: float) -> void:
	mid = c; r = rr; var V := PackedVector3Array(); var U := PackedVector2Array(); var I := PackedInt32Array(); var n := 64
	for i in n + 1: for j in 4: var a := i * TAU / n; var w := rr + 0.10 + 0.10 * j; var p := Vector2(c.x + cos(a) * w, c.z + sin(a) * w); V.append(Vector3(p.x, F.base(p.x, p.y) - 0.15 + j * tall / 3.0, p.y)); U.append(Vector2(i / float(n), j / 3.0)); if i < n and j < 3: var k := i * 4 + j; I.append_array([k, k + 1, k + 4, k + 1, k + 5, k + 4])
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; mesh.clear_surfaces(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	custom_aabb = AABB(c - Vector3(rr + 9.0, 4.0, rr + 9.0), Vector3(rr * 2.0 + 18.0, tall + 8.0, rr * 2.0 + 18.0))
	_u("mid", c); _u("rad", rr); _u("rows", 3.2 * tall / 1.9 if tall < 4.0 else 5.4)
func _u(n: String, v: Variant) -> void: material_override.set_shader_parameter(n, v)
func show_(k: float, eye: Vector3) -> void: up = k; visible = k > 0.001; if visible: _u("up", k); _u("eye", eye); _u("mad", mad)
