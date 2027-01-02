# Ойн захаас харагдах уулын ам: хоёр хадан хана, нурж буй чулуун хаалга, доор нь тулж зогсох Савар (env/uulam.glb, tools/build_savar.py). road.gd-ийн uul дотор.
# Савар араасаа гэрэлтэй хав хар сүүдэр: царай, хувцас нь 1-р бүлэгт харагдахгүй. Орчинтойгоо уусах утга: air алсын манан, tint чулууны өнгө, soil газрын өнгө (PC-д pc.gd _gate өөрчилнө)
extends Node3D
const N := "float gh(vec2 q){ q = mod(q, 64.); return fract(sin(dot(q, vec2(12.71, 31.17))) * 437.585); } float gn(vec2 q){ vec2 i = floor(q); vec2 f = q - i; f = f * f * (3. - 2. * f); return mix(mix(gh(i), gh(i + vec2(1., 0.)), f.x), mix(gh(i + vec2(0., 1.)), gh(i + vec2(1.)), f.x), f.y); } "
const TOP := "shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; uniform vec3 air = vec3(.66, .80, .84); uniform vec3 tint = vec3(.90, .95, 1.06); uniform vec3 soil = vec3(.86, 1.12, .92); uniform float mist = .26; varying vec4 vc; varying vec3 wn; varying vec3 lp; " + N
const VERT := "vc = COLOR; wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; lp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz - vec3(1.6, -.85, -344.); } "
const HEAD := TOP + "void vertex(){ " + VERT
# нар: тоглоомын бусад юмтай нэг зүгээс (зүүн дээрээс урагш). Хавцлын дотор тал араас ирэх гэрлээр ирмэглэнэ
const ROCK := HEAD + "uniform float ground = 0.; void fragment(){ vec3 n = normalize(wn); float a = ground > .5 ? 1. : vc.a; float d = smoothstep(-.10, .80, dot(n, normalize(vec3(-.42, .62, .66)))); float t = gn(lp.xy * vec2(2.1, 3.3) + lp.z) * .40 + gn(lp.xy * 7.1 + lp.z * 3.) * .30 + gn(lp.xy * vec2(23., 17.) + lp.z * 9.) * .30; t = mix(t, smoothstep(.20, .80, t), .6) - .34 * smoothstep(.045, .0, abs(gn(lp.xy * vec2(1.7, .8) + lp.z * .7 + 7.) - .5)) * (1. - ground); vec3 c = vc.rgb * (ground > .5 ? soil : mix(tint, vec3(1.), smoothstep(.86, .95, min(vc.r, vc.g)))) * (.80 + .40 * t); c *= mix(vec3(.44, .49, .68), vec3(1.16, 1.07, .92), d * smoothstep(.25, .8, a)) * mix(.50, 1., a);
	float back = max(0., -n.x * sign(lp.x)) * smoothstep(7., 2.5, abs(lp.x)) * smoothstep(8., 0., lp.y); c += vec3(1., .80, .48) * back * .30; if (ground > .5) { float s = smoothstep(2.9, .8, length((lp.xz - vec2(0., -.4)) * vec2(.55, 1.))); c *= 1. - .45 * s; c += vec3(.95, .74, .42) * smoothstep(5., 0., length((lp.xz - vec2(0., -2.5)) * vec2(.8, .7))) * .40 * (1. - s * .6); }
	float h = mist * (.45 + .85 * smoothstep(5., -.8, lp.y) + .35 * smoothstep(-1., -7., lp.z)) * (.80 + .40 * gn(lp.xy * .35 + vec2(TIME * .05, 0.))); ALBEDO = mix(c, air, clamp(h, 0., .92));}"   # ALPHA энд бүү нэм: нэг л удаа бичвэл бүх чулуу тунгалаг болж, ард талынх нь урдаа зурагдана
const GOLD := HEAD + "void fragment(){ vec3 n = normalize(wn); float d = smoothstep(-.2, .9, dot(n, normalize(vec3(-.42, .62, .66)))); float g = gn(lp.xy * 6.); float w = smoothstep(.16, .0, abs(fract((lp.x * .9 + lp.y * .6) * .07 - TIME * .11) - .5)); vec3 c = vc.rgb * (.52 + .78 * d) * (.78 + .4 * g) + vec3(1., .86, .50) * (.10 + .42 * w) * (.35 + .65 * d); ALBEDO = mix(c, air, mist * .42); }"
const MAN := TOP + "uniform float knee = 0.; uniform float low = 0.; void vertex(){ { float ky = (VERTEX.y - .72) * 2.9; float kb = exp(-ky * ky); float sd = sign(VERTEX.x); VERTEX.x += sd * kb * (.16 * low + .016 * knee * sin(TIME * 43. + sd)); VERTEX.z += kb * .22 * low; VERTEX.x += .006 * knee * sin(TIME * 51.) * smoothstep(.6, 2.4, VERTEX.y); } " + VERT + "void fragment(){ vec3 n = normalize(wn); vec3 v = normalize(CAMERA_POSITION_WORLD - lp - vec3(1.6, -.85, -344.)); float r = pow(1. - abs(dot(n, v)), 2.6); ALBEDO = mix(vec3(.050, .048, .072) + vec3(1., .78, .46) * r * .62 * smoothstep(2.6, .6, lp.y), air, mist * .10); }"
const LIGHT := "shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; uniform vec3 air = vec3(.66, .80, .84); uniform float warm = 0.; " + N + "void fragment(){ vec2 p = (UV - vec2(.5, 1.)) * vec2(10., -12.); float s = gn(p * vec2(.9, .5) + vec2(TIME * .10, TIME * .05)) * .6 + gn(p * 2.3 - vec2(TIME * .14, 0.)) * .4; vec3 c = mix(vec3(1., .93, .74), air, smoothstep(.5, 9., p.y)); ALBEDO = c * (.90 + .16 * s) * mix(vec3(1.), vec3(1., .74, .42) * (1. - .05 * p.y), warm); ALPHA = smoothstep(11., 4.5, p.y); }"
const RAY := "shader_type spatial; render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled; " + N + "void fragment(){ vec2 p = (UV - vec2(.5, 0.)) * vec2(9., 4.4); float a = p.x / (.55 + p.y * .55); float r = gn(vec2(a * 2.2 + 9., TIME * .10)) * .6 + gn(vec2(a * 5.7 + 3., TIME * .17)) * .4; ALBEDO = vec3(1., .80, .48) * smoothstep(.42, .80, r) * smoothstep(3.6, 1.2, abs(a)) * smoothstep(1., .25, UV.y) * smoothstep(0., .22, UV.y) * .26; }"
const DUST := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, fog_disabled; uniform vec3 air = vec3(.66, .80, .84); " + N + "varying float id; void vertex(){ id = MODEL_MATRIX[3].x * 2.7 + MODEL_MATRIX[3].y; } void fragment(){ vec2 p = UV * 2. - 1.; float n = gn(vec2(UV.x * 3. + id, UV.y * 2.4 + TIME * .22)) * .6 + gn(vec2(UV.x * 7. + id, UV.y * 6. + TIME * .5)) * .4; ALBEDO = mix(vec3(.92, .84, .70), air, .30) * (.86 + .24 * n); ALPHA = .62 * smoothstep(1., .1, length(p)) * smoothstep(.30, .75, n); }"
# хаалганы ирмэгээс үргэлж асгарах хайрга
const GRIT := "shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; void vertex(){ float t = fract(TIME * (.45 + .25 * UV2.x) + UV2.y); vec3 o = VERTEX; o.y -= t * t * (2.2 + 3.4 * step(3., o.y)); o.x += (UV2.x - .5) * .5 * t; vec4 e = MODELVIEW_MATRIX * vec4(o, 1.); POSITION = PROJECTION_MATRIX * (e + vec4((UV - .5) * (.022 + .040 * UV2.x) * step(fract(TIME * .07 + UV2.y * 3.), .6), 0., 0.)); } void fragment(){ ALBEDO = vec3(.34, .32, .33); }"
var mats: Array[ShaderMaterial] = []; var door := Node3D.new(); var man: MeshInstance3D; var clock := 0.0
func _ready() -> void:
	var g: Node3D = load("res://env/uulam.glb").instantiate(); var rock := _m(ROCK); var M := {"hana": rock, "haalga": rock, "asga": rock, "gazar": _m(ROCK.trim_suffix("}") + " ALPHA = vc.a; }"), "hee": _m(GOLD), "savar": _m(MAN, true)}; M.gazar.set_shader_parameter("ground", 1.0); M.gazar.render_priority = 1; add_child(door)
	for m: MeshInstance3D in g.find_children("*", "MeshInstance3D", true, false):
		var n := MeshInstance3D.new(); n.mesh = m.mesh; n.material_override = M[String(m.name)]; n.name = m.name; _flat(n)
		if n.name in ["haalga", "hee"]: door.add_child(n)
		else: add_child(n)
		if n.name == "savar": man = n
	g.free(); glow_ = _quad(LIGHT, Vector3(0, 5.5, -7.5), Vector2(10, 12)).material_override; var ray := _quad(RAY, Vector3(0, .35, -1.0), Vector2(9, 4.4)); ray.material_override.render_priority = 3
	var D := _m(DUST); D.render_priority = 2; for q in [[-3.1, .5, .9, 4.4, 1.7], [3.2, .5, 1.0, 4.4, 1.6], [0.0, .25, 1.5, 5.5, .9], [-3.9, 4.3, .5, 1.5, 3.4], [4.1, 5.2, .5, 1.5, 3.6], [-3.7, 8.6, .3, 2.2, 1.3], [3.9, 9.2, .3, 2.2, 1.3]]: var n := MeshInstance3D.new(); var b := QuadMesh.new(); b.size = Vector2(q[3], q[4]); n.mesh = b; n.material_override = D; n.position = Vector3(q[0], q[1], q[2]); _flat(n); add_child(n)
	var gr := MeshInstance3D.new(); gr.mesh = _grit(64); gr.material_override = _m(GRIT); _flat(gr); add_child(gr); veil = 1.0
func _m(c: String, lit := false) -> ShaderMaterial:   # lit: өөрөө гэрэлтэй (арын гэрэл), бүрийд бүдгэрэхгүй
	var m := ShaderMaterial.new(); m.shader = Shader.new(); if not lit: c = c.replace("shader_type spatial;", "shader_type spatial; uniform vec3 dim = vec3(1.);").trim_suffix("}") + " ALBEDO *= dim; }"; dims.append(m)
	m.shader.code = c; mats.append(m); return m
var dims: Array = []; var was_dim := Color.WHITE; var glow_: ShaderMaterial
func dusk(c: Color) -> void: if c != was_dim: was_dim = c; if glow_: glow_.set_shader_parameter("warm", clampf((1.0 - c.b) * 3.0 + (1.0 - c.r) * 2.0, 0.0, 1.0)); for m in dims: m.set_shader_parameter("dim", Vector3(c.r, c.g, c.b))   # үдэш, бүрийн өнгө (kino.gd)
func _flat(n: GeometryInstance3D) -> void: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 20.0
func _quad(c: String, p: Vector3, z: Vector2) -> MeshInstance3D: var n := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = z; n.mesh = q; n.material_override = _m(c, c in [LIGHT, RAY]); n.position = p; _flat(n); add_child(n); return n
func _grit(k: int) -> ArrayMesh:
	var r := RandomNumberGenerator.new(); r.seed = 3; var V := PackedVector3Array(); var U := PackedVector2Array(); var W := PackedVector2Array(); var I := PackedInt32Array()
	for i in k:
		var s := -1.0 if i % 2 else 1.0; var low := i % 4 < 2; var x := r.randf_range(-3.4, 3.4) if low else s * r.randf_range(3.5, 4.1); var p := Vector3(x, 2.35 + x * .125 if low else r.randf_range(4.5, 8.5), r.randf_range(-.2, .3)); var w := Vector2(r.randf(), r.randf()); for u in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]: V.append(p); U.append(u); W.append(w)
		for j in [0, 1, 2, 0, 2, 3]: I.append(i * 4 + j)
	var A := []; A.resize(Mesh.ARRAY_MAX); A[Mesh.ARRAY_VERTEX] = V; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_TEX_UV2] = W; A[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); return m
# ---- кино (kino.gd "gate", "knee"): чулуу, тоос унана, жижигхэн хүмүүс хөл доогуур нь гүйж гарна, өвдөг нь чичирч нэг суугаад дахин тулна
var veil := 1.0: set = _veil         # амыг халхалсан манан: 1 бүрэн (Савар харагдахгүй), 0 сөхөрсөн
var sheets: Array = []
const FOG := "shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled, fog_disabled; uniform vec3 air = vec3(.66, .80, .84); uniform float k = 1.; " + N + "varying float id; void vertex(){ id = MODEL_MATRIX[3].x * 1.7 + MODEL_MATRIX[3].z; } void fragment(){ vec2 p = UV * 2. - 1.; float n = gn(vec2(UV.x * 4. + id + TIME * .05, UV.y * 2.6 - TIME * .03)) * .62 + gn(vec2(UV.x * 9. - TIME * .06, UV.y * 6. + id)) * .38; ALBEDO = air * (.96 + .14 * n); ALPHA = clamp(smoothstep(1., .08, length(p * vec2(1., .92))) * (.80 + .20 * n) * smoothstep((1. - k) * 1.2 - .25, (1. - k) * 1.2 + .22, n * .9 + .06 + .20 * (1. - UV.y) * 0. + .18 * UV.y), 0., 1.) * min(1., k * 1.6); }"
func _veil(v: float) -> void:
	veil = v; door.visible = v < .985; if man: man.visible = v < .985
	if v > 0.0 and sheets.is_empty(): for q in [[0.0, 3.6, 2.2, 15.0, 11.0], [-1.6, 2.2, 3.4, 17.0, 8.0], [1.8, 4.8, 2.9, 16.0, 11.0], [.4, 1.2, 5.0, 22.0, 6.0]]: var n := _quad(FOG, Vector3(q[0], q[1], q[2]), Vector2(q[3], q[4])); n.material_override.render_priority = 4; n.material_override.set_shader_parameter("air", mats[0].get_shader_parameter("air") if mats[0].get_shader_parameter("air") != null else Vector3(.66, .80, .84)); sheets.append(n)
	for n in sheets: n.visible = v > 0.0; n.material_override.set_shader_parameter("k", v)
var sink := 0.0; var shiver := 0.0; var rocks: Array = []; var folk: Array = []; var puffs: Array = []; var drop := 0.0; var rng := RandomNumberGenerator.new()
const HUMAN := "shader_type spatial; render_mode unshaded, cull_disabled, fog_disabled; uniform vec3 air = vec3(.66, .80, .84); uniform float mist = .26; varying vec3 wn; varying vec3 wp; void vertex(){ wn = (MODEL_MATRIX * vec4(NORMAL, 0.)).xyz; wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; } void fragment(){ vec3 n = normalize(wn); float r = pow(1. - abs(dot(n, normalize(CAMERA_POSITION_WORLD - wp))), 2.2); ALBEDO = mix(vec3(.075, .065, .085) + vec3(1., .78, .46) * r * .55, air, mist * .16); }"
func drama(n: int) -> void:   # 0 бэлдэнэ, 1 хүнд агшин
	if not folk.is_empty(): return
	rng.seed = 7; var hm := _m(HUMAN, true); hm.set_shader_parameter("air", mats[0].get_shader_parameter("air")) if mats[0].get_shader_parameter("air") != null else null
	for i in 7:
		var h: Node3D = load("res://d3/hun3d.gd").make([0, 1, 2, 3, 0, 2, 1][i]); add_child(h); h.set_process(false); h.remove_from_group("suuder"); var z: float = h.scale.x * .62; h.scale = Vector3.ONE * z; h.zoom = z
		for m in h.find_children("*", "MeshInstance3D", true, false): m.material_override = hm; m.extra_cull_margin = 20.0
		h.position = Vector3(0, 0, -9); h.visible = false; folk.append([h, .35 + i * .62 + rng.randf() * .25, rng.randf_range(-.34, .34), rng.randf_range(-3.6, 3.6), rng.randf_range(2.3, 3.0)])
	var q := BoxMesh.new(); q.size = Vector3(1, .7, .8); var rm := _m(HEAD + "void fragment(){ vec3 n = normalize(wn); float d = smoothstep(-.2, .9, dot(n, normalize(vec3(-.42, .62, .66)))); ALBEDO = mix(vec3(.46, .43, .44) * tint * (.45 + .75 * d) * (.8 + .4 * gn(lp.xy * 5.)), air, mist * .4); }")
	rm.set_shader_parameter("air", hm.get_shader_parameter("air"))
	for i in 16: var m := MeshInstance3D.new(); m.mesh = q; m.material_override = rm; _flat(m); m.visible = false; add_child(m); rocks.append({"n": m, "v": Vector3.ZERO, "w": Vector3.ZERO, "t": 9.0})
	for i in 8: var b := _quad(DUST, Vector3(0, -5, 0), Vector2(1, 1)); b.material_override.render_priority = 2; b.visible = false; puffs.append([b, 9.0, 1.0])
func _rock(big: bool) -> void:
	for r in rocks:
		if r.t < 3.0: continue
		var s := rng.randf_range(.32, .62) if big else rng.randf_range(.08, .26); var x := rng.randf_range(1.9, 4.2) * (1.0 if rng.randf() < .5 else -1.0); r.n.position = Vector3(x, rng.randf_range(5.5, 9.0), rng.randf_range(.0, .9)); r.n.scale = Vector3(s, s * rng.randf_range(.7, 1.2), s); r.v = Vector3(rng.randf_range(-.5, .5), -.5, rng.randf_range(.3, 1.2)); r.w = Vector3(rng.randf_range(-4, 4), rng.randf_range(-3, 3), rng.randf_range(-4, 4)); r.t = 0.0; r.n.visible = true; r.hit = 0; return
func _puff(p: Vector3, z: float) -> void:
	for q in puffs: if q[1] > 1.6: q[0].position = p; q[1] = 0.0; q[2] = z; q[0].visible = true; return
signal thud(big: float)
func act(t: float, k: String, d: float) -> void:   # kino.gd кадр бүрд
	drop -= d; if drop <= 0.0: drop = rng.randf_range(.10, .32) if k == "gate" else rng.randf_range(.16, .5); _rock(rng.randf() < .28)
	var g := k == "gate"; var s := 0.0
	if not g: s = smoothstep(.7, 1.5, t) - smoothstep(3.1, 4.2, t)   # суугаад, дахин түлхэж босно
	sink = lerpf(sink, s, 1.0 - exp(-d * 8.0)); shiver = lerpf(shiver, .35 if g else 1.0 - .55 * smoothstep(4.0, 4.8, t), 1.0 - exp(-d * 4.0))
	for f in folk:
		var h: Node3D = f[0]; f[1] -= d; if f[1] > 0.0: continue
		h.visible = h.position.z < 13.0; var z: float = h.position.z; var w := smoothstep(.4, 7.0, z); var x: float = lerpf(f[2], f[3], w); var old := h.position; h.position = Vector3(x, 0, z + f[4] * d); h.rotation.y = atan2(h.position.x - old.x, h.position.z - old.z) if h.position != old else 0.0; h.vel = f[4] / h.zoom * .8; h.step(d)
func _fall(d: float) -> void:
	for r in rocks:
		if not r.n.visible: continue
		r.t += d; r.v.y -= 9.0 * d; r.n.position += r.v * d; r.n.rotation += r.w * d
		if r.n.position.y < r.n.scale.y * .3 and r.v.y < 0.0:
			r.n.position.y = r.n.scale.y * .3; if r.hit < 2: _puff(r.n.position + Vector3(0, .25, .3), 1.0 + 2.4 * r.n.scale.x); if r.hit == 0: thud.emit(r.n.scale.x)
			r.hit += 1; r.v = Vector3(r.v.x * .5, -r.v.y * .24 if r.hit < 3 else 0.0, r.v.z * .5); r.w *= .35
		if r.t > 2.9: r.t = 9.0
	for q in puffs:
		if not q[0].visible: continue
		q[1] += d; var u: float = q[1] / 1.6; q[0].scale = Vector3.ONE * q[2] * (.5 + 1.3 * sqrt(u)); q[0].position.y += .25 * d; if u >= 1.0: q[0].visible = false
func _process(d: float) -> void:   # хүнд хаалга аажуухан дарж, Савар буцааж түлхэнэ
	if not is_visible_in_tree(): return
	clock += d; var q := sin(clock * 1.1) * .6 + sin(clock * 2.3) * .4; var j := .006 * sin(clock * 47.0) * maxf(0.0, sin(clock * 1.1 + .6)) + .010 * shiver * sin(clock * 53.0); door.position = Vector3(j, .035 * q - .34 * sink, 0); door.rotation.z = -.016 * sink; man.scale = Vector3(1.0 - .010 * q + .05 * sink, 1.0 + .016 * q - .150 * sink, 1.0); man.material_override.set_shader_parameter("knee", shiver); man.material_override.set_shader_parameter("low", sink); _fall(d)
