# Мөрний таавар (../game/mur.gd): ул мөрийг шороонд дарагдсан мэт, чирсэн зураасыг зөөлөн, тасархай ирмэгтэй болгоно. Аль мөр аль нь болох, байрлал, сэжүүр нь тоглоомынх хэвээр. P = pc.gd, D = demo.gd
extends RefCounted
const SOIL := "//pc
shader_type spatial; render_mode blend_mix, depth_draw_never, cull_disabled, unshaded, shadows_disabled;
uniform sampler2D soil : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D pic : filter_linear_mipmap, repeat_enable; varying vec3 wp; varying vec4 vc; varying float cl;
global uniform vec4 cloud; global uniform sampler2D cloud_tex : repeat_enable, filter_linear;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; vc = COLOR; cl = 1. - cloud.w * textureLod(cloud_tex, wp.xz * cloud.z + cloud.xy, 0.).r; }
"
const PRINT := SOIL + "void fragment(){ float l = dot(vc.rgb, vec3(.34, .5, .16)); float blue = smoothstep(-.02, .06, vc.b - vc.r); float n = texture(pic, wp.xz * 1.7).g; vec3 s = texture(soil, wp.xz / 1.1).rgb; float deep = 1. - smoothstep(.17, .30, l);
	vec3 c = s * mix(.62, .085, deep) * (.8 + .4 * n); c = mix(c, mix(vec3(.030, .050, .058), vec3(.20, .27, .30), smoothstep(.66, .86, l)) * (.8 + .4 * n), blue); ALBEDO = c * mix(.6, 1., cl); ALPHA = mix(smoothstep(.15, .8, n) * .62, .93, max(deep, blue)); }"
const DRAG := SOIL + "uniform float len = 5.;
void fragment(){ float x = UV.x + (texture(pic, vec2(UV.y * .11, .3)).b - .5) * .30; float s = UV.y; float n = texture(pic, vec2(x * .35, s * .22)).r; float f = texture(pic, vec2(x * 1.1, s * .30)).g; float g = 0.; float rim = 0.;
	for (int i = 0; i < 2; i++){ float w = .17 + .11 * (texture(pic, vec2(s * .17, float(i) * .37 + .1)).b - .5); float e = abs(x - (i == 0 ? -.40 : .38)) / w + (n - .5) * .75; g = max(g, 1. - smoothstep(.35, 1.15, e)); rim = max(rim, smoothstep(.95, 1.3, e) * (1. - smoothstep(1.35, 2.0, e))); }
	float mid = (1. - smoothstep(.35, .62, abs(x))) * .30 * smoothstep(.35, .8, f); float gone = smoothstep(.0, .9, s + (n - .5) * .7) * (1. - smoothstep(len - 1.1, len - .1, s + (f - .5) * .8)); g *= mix(.62, 1., smoothstep(.22, .5, f)); vec3 t = texture(soil, wp.xz / 1.3).rgb;
	ALBEDO = mix(t * .75, t * mix(.17, .09, f), g) * mix(.6, 1., cl); ALPHA = clamp(max(max(g * .90, mid * .8), rim * .30 * f), 0., 1.) * gone; }"
static func mat(P: Node, code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code; m.set_shader_parameter("soil", P.t("shoroo_a.png")); m.set_shader_parameter("pic", P.t("manan.png")); m.render_priority = -2; return m
static func fix(P: Node, D: Node) -> void:
	var U: Node3D = D.mur; var S: Script = U.get_script(); var SIGN: Array = S.get_script_constant_map().SIGN; var M: Dictionary = U.mesh_of("nuudel"); var F: Script = D.Field; var print_ := mat(P, PRINT)
	for i in 3: for j in 3:
		var o: MeshInstance3D = U.lane[i][j][0]; var c: Curve2D = U.lane[i][j][1]; var sg: Array = SIGN[i][j]; var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var s := 1.05; var n := 0; var end := minf(c.get_baked_length() - 0.6, 5.2)
		while s < end: U._print(st, M[sg[0]], c, s, 0.15 if n % 2 else -0.15, 1.12); s += 0.44; n += 1
		if sg[1] == "mur_mochir": s = 1.2; while s < end: U._print(st, M[sg[1]], c, s, 0.52 if j != 0 else -0.52, 0.94); s += 0.98
		o.mesh = st.commit(); o.material_override = print_; o.set_meta("pc", true); o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if sg[1] == "mur_chir": var g := MeshInstance3D.new(); g.mesh = _band(F, c, 0.55, end + .75, 0.52 if j != 0 else -0.52); var m := mat(P, DRAG); m.set_shader_parameter("len", end + .20); g.material_override = m; g.set_meta("pc", true); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.add_child(g)
static func _band(F: Script, c: Curve2D, a: float, b: float, side: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 40; const W := 4
	for i in n + 1:
		var s := lerpf(a, b, i / float(n)); var p := c.sample_baked(s); var v := (c.sample_baked(s + .08) - c.sample_baked(s - .08)).normalized(); var k := Vector2(-v.y, v.x)
		for j in W + 1: var x := j * 2.0 / W - 1.0; var q := p + k * (side + x * .34); st.set_uv(Vector2(x, s - a)); st.set_normal(Vector3.UP); st.add_vertex(Vector3(q.x, F.base(q.x, q.y) + .025, q.y))
	for i in n: for j in W: var o := i * (W + 1) + j; for q in [o, o + 1, o + W + 1, o + 1, o + W + 2, o + W + 1]: st.add_index(q)
	return st.commit()
