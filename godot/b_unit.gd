class_name Units
extends RefCounted












const ANIM_IDLE := 0
const ANIM_RUN := 1
const ANIM_ATTACK := 2
const ANIM_DEATH := 3
const ANIM_ATTACK2 := 4
const ANIM_ATTACK3 := 5
const ANIM_BLOCK := 6
const ANIM_HIT := 7
const ANIM_DEATH2 := 8
const ANIM_DEATH3 := 9
const ANIM_KNOCK := 10
const ATTACKS := [ANIM_ATTACK, ANIM_ATTACK2, ANIM_ATTACK3]
const DEATHS := [ANIM_DEATH, ANIM_DEATH2, ANIM_DEATH3]

var bodies: Array = []   # full, middle, far; each with a flat shadow as its second part
var mats: Array = []     # body, shadow
var durs := PackedFloat32Array()

# one soldier as 12 numbers, see b_main.gd
static func row(a: Vector2, ta: float, b: Vector2, tb: float, team: float, anim: float, up: float, ph: float, mode: float, size: float) -> Transform3D:
	return Transform3D(Vector3(a.x, tb, ph), Vector3(ta, team, mode), Vector3(a.y, anim, size), Vector3(b.x, up, b.y))
func clock(t: float, k: float) -> void:
	for m: ShaderMaterial in mats: m.set_shader_parameter("u_time", t); m.set_shader_parameter("u_k", k)

static func _read(path: String) -> Array:
	var f := StreamPeerBuffer.new()
	f.data_array = Assets.raw(path)
	var nv := f.get_u32()
	var nt := f.get_u32()
	var pos := (f.get_data(nv * 12)[1] as PackedByteArray).to_float32_array()
	var col := (f.get_data(nv * 16)[1] as PackedByteArray).to_float32_array()
	var bone := (f.get_data(nv * 4)[1] as PackedByteArray).to_float32_array()
	var idx := (f.get_data(nt * 12)[1] as PackedByteArray).to_int32_array()
	var verts := PackedVector3Array()
	verts.resize(nv)
	var cols := PackedColorArray()
	cols.resize(nv)
	var uv2 := PackedVector2Array()
	uv2.resize(nv)
	for i in nv:
		verts[i] = Vector3(pos[i * 3], pos[i * 3 + 1], pos[i * 3 + 2])
		cols[i] = Color(col[i * 4], col[i * 4 + 1], col[i * 4 + 2], col[i * 4 + 3])
		uv2[i] = Vector2(bone[i], 0.0)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = idx
	return arr


# The place of a soldier travels as his 12 numbers instead of a usual matrix; the chip slides him from one tick to the next,
# reads the height of the ground itself and lays the shadow flat on it.
static func _code(anims: Array, shadow: bool) -> String:
	var tbl := ""
	for i in anims.size():
		var a: Array = anims[i]
		tbl += " if (k == %d) return vec4(%d.0, %d.0, %.4f, %d.0);\n" % [i, int(a[0]), int(a[1]), float(a[2]), int(a[3])]
	return ("shader_type spatial;\nrender_mode cull_disabled, unshaded, skip_vertex_transform%s;\n" % (", depth_draw_always" if shadow else "")) + load("res://b_main.gd").lit() + """
uniform highp sampler2D bones : filter_nearest, repeat_disable;
uniform highp sampler2D hmap : filter_linear, repeat_disable;
uniform highp float u_time = 0.0; uniform highp float u_k = 1.0;
uniform vec4 deck = vec4(0.0); uniform float deck_y = 0.0;
varying vec3 v_col; varying vec3 wp;
vec4 anim_info(int k) {
""" + tbl + """ return vec4(0.0, 1.0, 1.0, 1.0);
}
vec3 bone_xf(int b, int f, vec3 v) { vec4 p = vec4(v, 1.0); return vec3(dot(texelFetch(bones, ivec2(b * 3, f), 0), p), dot(texelFetch(bones, ivec2(b * 3 + 1, f), 0), p), dot(texelFetch(bones, ivec2(b * 3 + 2, f), 0), p)); }
float ground(vec2 p) {
 float h = textureLod(hmap, ((p + vec2(460.0, 340.0)) / 4.0 + 0.5) / vec2(231.0, 171.0), 0.0).r;
 if (deck.z > 0.0 && p.x > deck.x && p.y > deck.y && p.x < deck.x + deck.z && p.y < deck.y + deck.w) { h = max(h, deck_y); }
 return h;
}
void vertex() {
 mat4 M = MODEL_MATRIX;
 vec2 p = mix(vec2(M[0][0], M[2][0]), vec2(M[3][0], M[3][2]), u_k); float yaw = 1.5707963 - mix(M[1][0], M[0][1], u_k);
 int k = int(M[2][1] + 0.5); float up = M[3][1]; float ph = M[0][2]; float mode = M[1][2]; float S = M[2][2]; float team = M[1][1];
 vec4 A = anim_info(k); int row0 = int(A.x); int n = int(A.y); float fp; int f0; int f1; float sink = 0.0;
 if (A.w > 0.5 && mode < 1.0) {
  fp = fract(u_time / A.z * (0.92 + 0.16 * fract(ph * 7.31)) + ph) * float(n); f0 = int(floor(fp)); f1 = f0 + 1; if (f1 >= n) { f1 = 0; }
 } else {
  float age = u_time - ph; fp = clamp(age / A.z, 0.0, 1.0) * float(n - 1); f0 = int(floor(fp)); f1 = min(f0 + 1, n - 1);
  if (mode > 2.5) { sink = clamp((age - 16.0) / 2.5, 0.0, 1.0); }
 }
 int b = int(UV2.x + 0.5);
 vec3 v = mix(bone_xf(b, row0 + f0, VERTEX), bone_xf(b, row0 + f1, VERTEX), fp - floor(fp)) * S;
 float c = cos(yaw), s = sin(yaw); vec3 q = vec3(c * v.x + s * v.z, v.y, -s * v.x + c * v.z);
 float g = ground(p);
 if (sink >= 1.0) { q = vec3(0.0); g = -90.0; }
""" + ("""
 float t = max(q.y, 0.0) / to_sun.y; vec2 w = p + q.xz - to_sun.xz * t;
 wp = vec3(w.x, ground(w) + 0.09, w.y); if (sink > 0.0 || up > 0.5) { wp = vec3(0.0, -90.0, 0.0); }
 VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
}
void fragment() { ALBEDO = vec3(0.012, 0.016, 0.008); ALPHA = 0.36; }
""" if shadow else """
 wp = vec3(p.x + q.x, g + up + q.y - sink * 1.4, p.y + q.z);
 VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
 vec3 T = team < 0.5 ? vec3(0.1, 0.5, 1.0) : team < 1.5 ? vec3(1.0, 0.08, 0.06) : vec3(1.0, 0.78, 0.18);
 v_col = pow(mix(T, COLOR.rgb, COLOR.a), vec3(2.2));
}
void fragment() { vec3 n = normalize(cross(dFdx(wp), dFdy(wp))); if (dot(n, wp - CAMERA_POSITION_WORLD) > 0.0) { n = -n; } ALBEDO = lit(v_col, n, 1.0); }
""")

static func load_kind(kind: String, B) -> Units:
	var u := Units.new(); var base := "war/" + kind
	var info: Dictionary = JSON.parse_string(Assets.raw(base + "_info.json").get_string_from_utf8())
	var f := Assets.raw(base + "_bones.bin"); var w := f.decode_u32(0); var h := f.decode_u32(4)
	var tex := ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_RGBAH, f.slice(8, 8 + w * h * 8)))
	for a in info["anims"]: u.durs.append(float(a[2]))
	for i in 2:
		var d: Rect2 = B.terr.deck_rect
		u.mats.append(B._mat(_code(info["anims"], i == 1), { bones = tex, hmap = B.hmap, deck = Vector4(d.position.x, d.position.y, d.size.x, d.size.y), deck_y = B.terr.deck_y }))
	u.mats[1].render_priority = -1
	var far := _read(base + "_far.bin")
	for p in ["_full.bin", "_lod.bin", "_far.bin"]:
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _read(base + p)); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, far)
		for i in 2: m.surface_set_material(i, u.mats[i])
		u.bodies.append(m)
	return u
