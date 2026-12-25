# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
const Body = preload("res://nd/su/body.gd")
const Gear = preload("res://nd/su/gear.gd")
const L:= 0.82; const NS:= 14
const SH:= "shader_type spatial; render_mode cull_disabled; uniform float d=0.; uniform float zf=1.; uniform vec3 c1; uniform vec3 c2; uniform vec3 wr; uniform vec3 bd; uniform vec3 oc; uniform int ok=0; uniform float gl=0.; uniform float gt=0.; uniform sampler2D pt: filter_linear_mipmap, repeat_enable; varying float s_; varying float a_; varying float w_;\nfloat th(float u,float dd){ return mix(.10,.80,smoothstep(.0,.55,u))-1.05*smoothstep(.62,.86,u)+dd*.62*smoothstep(.05,.55,u); }\nvoid vertex(){ float s=UV.y; float u=abs(s); vec2 p=vec2(0.); int n=int(ceil(u*14.-.001)); float h=u/float(max(n,1)); for(int i=0;i<n;i++){ float t=th((float(i)+.5)*h,d); p+=vec2(-sin(t),cos(t))*h*.82; }\n float t=th(u,d); vec2 nr=vec2(cos(t),sin(t)); float sg=s<0.?-1.:1.; vec2 q=p+nr*VERTEX.x; VERTEX=vec3(q.x,q.y*sg,VERTEX.z); NORMAL=normalize(vec3(nr.x*NORMAL.x,nr.y*NORMAL.x*sg,NORMAL.z)); s_=u; a_=UV.x; w_=UV2.x; PROJECTION_MATRIX[0][0]*=zf; PROJECTION_MATRIX[1][1]*=zf; }\nvoid fragment(){ vec3 birch=c1*(.75+.4*fract(sin(floor(s_*60.))*43.7)); vec3 horn=c2*(.65+.7*fract(sin(floor(s_*34.))*91.3)); vec3 c=a_<.5?birch:horn; vec2 q=vec2(s_,w_); float o=0.; float in_=step(.10,s_)*step(s_,.645);\n if(ok==1){ float k=fract(s_*11.); o=step(abs(k-.5),.045)+step(abs(k-.36),.02)+step(abs(k-.64),.02); } else if(ok==2){ o=texture(pt,vec2(s_*13.,w_*.40+.25)).r; } else if(ok==3){ vec2 u=vec2(s_*46.,w_*2.); u.x+=mod(floor(u.y),2.)*.5; vec2 f=vec2(fract(u.x)-.5,fract(u.y)); float r=length(f*vec2(1.,.8)); o=smoothstep(.40,.46,r)*step(r,.62)+step(r,.13); o=max(o,smoothstep(.80,.90,abs(w_))); } else if(ok==4){ o=texture(pt,vec2(s_*7.,w_*.5+.5)).g; o=max(o,smoothstep(.82,.92,abs(w_))); }\n o=clamp(o,0.,1.)*in_; c=mix(c,oc,o); float w=step(s_,.085); c=mix(c,wr*(.6+.5*step(.4,fract(s_*150.))),w); float b=1.-step(.008,abs(s_-.092)); b=max(b,1.-step(.010,abs(s_-.66))); b=max(b,1.-step(.006,abs(s_-.70))); if(ok>1){ b=max(b,1.-step(.005,abs(s_-.38))); b=max(b,1.-step(.003,abs(s_-.40))); } c=mix(c,bd,b); c=mix(c,vec3(.72,.62,.44),step(.94,s_)); ALBEDO=c; ROUGHNESS=mix(.38,.22,max(o,b)*step(1.5,float(ok))); float gm=max(o,b)*gl; float sw=smoothstep(.08,.0,abs(fract(s_*.9-gt*.45)-.5)); EMISSION=c*gm*(.16+1.4*sw); SPECULAR=.55; }"
static var _m: ArrayMesh; static var _s: Shader; static var _am: ArrayMesh; static var _as: Shader
var mt: ShaderMaterial; var st: Array = []; var arrow: MeshInstance3D; var sm: Array = []; var draw:= 0.0; var nock:= Vector3.ZERO
static func th(u: float, d: float) -> float: return lerpf(0.1, 0.8, smoothstep(0.0, 0.55, u)) - 1.05 * smoothstep(0.62, 0.86, u) + d * 0.62 * smoothstep(0.05, 0.55, u)
static func tip(d: float) -> Vector2:
	var p:= Vector2.ZERO
	for i in NS: var t:= th((i + 0.5) / NS, d); p += Vector2(-sin(t), cos(t)) * L / NS
	return p
static func mesh() -> ArrayMesh:
	if _m == null:
		var P:= PackedVector3Array(); var N:= PackedVector3Array(); var U:= PackedVector2Array(); var U2:= PackedVector2Array(); var I:= PackedInt32Array(); var R:= 44; var K:= 8
		for r in R + 1:
			var s:= -1.0 + 2.0 * r / R; var u:= absf(s); var w:= lerpf(0.0125, 0.019, smoothstep(0.08, 0.3, u)) * (1.0 - 0.62 * smoothstep(0.55, 0.9, u)); var h:= lerpf(0.017, 0.0095, smoothstep(0.07, 0.2, u)) * (1.0 + 0.25 * smoothstep(0.6, 0.8, u))
			for k in K: var a:= TAU * k / K; P.append(Vector3(cos(a) * h, 0, sin(a) * w)); N.append(Vector3(cos(a) * w, 0, sin(a) * h).normalized()); U.append(Vector2(0.2 if cos(a) > 0.1 else 0.8, s)); U2.append(Vector2(sin(a), 0))
		for r in R: for k in K: var a:= r * K + k; var b:= r * K + (k + 1) % K; I.append_array([a, b, a + K, b, b + K, a + K])
		var q:= []; q.resize(Mesh.ARRAY_MAX); q[0] = P; q[1] = N; q[Mesh.ARRAY_TEX_UV] = U; q[Mesh.ARRAY_TEX_UV2] = U2; q[Mesh.ARRAY_INDEX] = I; _m = ArrayMesh.new(); _m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q)
	return _m
static func arrow_mat() -> ShaderMaterial:
	if _as == null: _as = Shader.new(); _as.code = "shader_type spatial; render_mode cull_disabled; uniform float zf=1.; uniform vec3 fe=vec3(.82,.80,.74); uniform vec3 fa=vec3(.6,.06,.04); uniform vec3 sh=vec3(.55,.34,.14); void vertex(){ PROJECTION_MATRIX[0][0]*=zf; PROJECTION_MATRIX[1][1]*=zf; } void fragment(){ vec3 c=COLOR.rgb; int k=int(COLOR.a*10.+.5); if(k==3) c=fe; else if(k==2) c=fa; else if(k==6) c=sh; ALBEDO=c; ROUGHNESS=.6; }"
	var m:= ShaderMaterial.new(); m.shader = _as; return m
static func arrow_mesh() -> ArrayMesh:
	if _am == null:
		var P:= PackedVector3Array(); var N:= PackedVector3Array(); var C:= PackedColorArray(); var I:= PackedInt32Array()
		var prof:= [[0.0, 0.0062, Color(0.5, 0.05, 0.03)], [0.03, 0.0062, Color(0.5, 0.05, 0.03)], [0.031, 0.0052, Color(1, 1, 1, 0.6)], [0.86, 0.0055, Color(1, 1, 1, 0.6)], [0.861, 0.0095, Color(0.75, 0.62, 0.42)], [0.885, 0.017, Color(0.75, 0.62, 0.42)], [0.915, 0.019, Color(0.7, 0.56, 0.36)], [0.925, 0.0, Color(0.6, 0.47, 0.3)]]
		var K:= 8
		for q in prof: for k in K: var a:= TAU * k / K; P.append(Vector3(q[0], cos(a) * q[1], sin(a) * q[1])); N.append(Vector3(0, cos(a), sin(a))); C.append(q[2])
		for r in prof.size() - 1: for k in K: var a:= r * K + k; var b:= r * K + (k + 1) % K; I.append_array([a, a + K, b, b, a + K, b + K])
		for f in 3:
			var a:= TAU * f / 3.0 + 0.5; var o:= Vector3(0, cos(a), sin(a)); var n:= Vector3(0, -sin(a), cos(a)); var b:= P.size()
			for q in [[0.045, 0.005], [0.035, 0.026], [0.15, 0.024], [0.215, 0.005]]: P.append(Vector3(q[0], 0, 0) + o * q[1]); N.append(n); C.append(Color(1, 1, 1, 0.3 if f > 0 else 0.2))
			I.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
		var q:= []; q.resize(Mesh.ARRAY_MAX); q[0] = P; q[1] = N; q[Mesh.ARRAY_COLOR] = C; q[Mesh.ARRAY_INDEX] = I; _am = ArrayMesh.new(); _am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q)
	return _am
func _init() -> void:
	if _s == null: _s = Shader.new(); _s.code = SH
	var mi:= MeshInstance3D.new(); mi.mesh = mesh(); mt = ShaderMaterial.new(); mt.shader = _s; mi.material_override = mt; mi.custom_aabb = AABB(Vector3(-1, -1, -1), Vector3(2, 2, 2)); add_child(mi)
	for i in 2:
		var s:= MeshInstance3D.new(); var c:= BoxMesh.new(); c.size = Vector3(0.0028, 1, 0.0028); s.mesh = c; var m:= ShaderMaterial.new(); m.shader = arrow_mat().shader; m.shader = strsh(); s.material_override = m; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(s); st.append(s); sm.append(m)
	arrow = MeshInstance3D.new(); arrow.mesh = arrow_mesh(); var am:= arrow_mat(); arrow.material_override = am; add_child(arrow); sm.append(am); am_ = am
	for q in [st[0], st[1], arrow]: (q as GeometryInstance3D).custom_aabb = AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10))
	mt.set_shader_parameter("pt", Body.tx("pat")); style(Gear.BW[0])
var am_: ShaderMaterial; var heads: Array = []
func style(d: Array) -> void:
	for q in [["c1", 2], ["c2", 3], ["wr", 4], ["bd", 5], ["oc", 6]]: mt.set_shader_parameter(q[0], Body.v3(d[q[1]]))
	mt.set_shader_parameter("ok", d[7]); mt.set_shader_parameter("gl", 0.0 if d[1] < 2 else 0.35 if d[1] == 2 else 1.0); dye(am_, d)
	if d[1] == 4 and heads.is_empty():
		for i in 2: var h:= MeshInstance3D.new(); h.mesh = eagle(); var m:= arrow_mat(); h.material_override = m; sm.append(m); h.custom_aabb = AABB(Vector3(-5, -5, -5), Vector3(10, 10, 10)); add_child(h); heads.append(h)
	for h in heads: h.visible = d[1] == 4
	set_draw(draw, nock if nock != Vector3.ZERO else Vector3(rest_x(), 0, 0))
static func dye(m: ShaderMaterial, d: Array) -> void: m.set_shader_parameter("fe", Body.v3(d[10])); m.set_shader_parameter("fa", Body.v3(d[5] if d[1] > 0 else "c8463a")); m.set_shader_parameter("sh", Body.v3(d[11]))
static var _eg: ArrayMesh
static func eagle() -> ArrayMesh:
	if _eg == null:
		var S:= SurfaceTool.new(); S.begin(Mesh.PRIMITIVE_TRIANGLES); var gold:= Color(0.78, 0.46, 0.07, 1); var bl:= Color(0.02, 0.01, 0.01, 1)
		var ell:= func(c: Vector3, r: Vector3, bend: float, col: Color) -> void:
			var P:= func(i: int, k: int) -> Vector3: var a:= PI * i / 7.0; var b:= TAU * k / 10.0; var v:= Vector3(cos(a), sin(a) * cos(b), sin(a) * sin(b)) * r; v.y -= bend * maxf(0.0, v.x) * maxf(0.0, v.x); return c + v
			for i in 7: for k in 10: for q in [[i, k], [i, k + 1], [i + 1, k], [i, k + 1], [i + 1, k + 1], [i + 1, k]]: S.set_color(col); S.add_vertex(P.call(q[0], q[1]))
		ell.call(Vector3(0, 0, 0), Vector3(0.026, 0.021, 0.017), 0.0, gold); ell.call(Vector3(0.02, -0.002, 0), Vector3(0.027, 0.011, 0.009), 26.0, Color(0.9, 0.72, 0.25, 1)); ell.call(Vector3(-0.022, -0.012, 0), Vector3(0.024, 0.019, 0.014), 0.0, gold.darkened(0.25))
		for z in [-1.0, 1.0]: ell.call(Vector3(0.008, 0.006, 0.0145 * z), Vector3(0.0045, 0.0045, 0.0035), 0.0, bl)
		S.generate_normals(); _eg = S.commit()
	return _eg
static var _ss: Shader
static func strsh() -> Shader:
	if _ss == null: _ss = Shader.new(); _ss.code = "shader_type spatial; uniform float zf=1.; void vertex(){ PROJECTION_MATRIX[0][0]*=zf; PROJECTION_MATRIX[1][1]*=zf; } void fragment(){ ALBEDO=vec3(.75,.68,.55); }"
	return _ss
func zoom(z: float) -> void:
	mt.set_shader_parameter("zf", z); for m in sm: m.set_shader_parameter("zf", z)
func set_draw(d: float, n: Vector3) -> void:
	draw = d; nock = n; mt.set_shader_parameter("d", d); var t:= tip(d)
	for i in 2:
		var a:= Vector3(t.x, t.y * (1.0 if i == 0 else -1.0), 0); var v:= n - a; var y:= v.normalized(); var x:= y.cross(Vector3(0, 0, 1)).normalized()
		(st[i] as Node3D).transform = Transform3D(Basis(x, v, x.cross(y)), (a + n) * 0.5)
	arrow.transform = Transform3D(Basis(), n)
	for i in heads.size(): var sg:= 1.0 if i == 0 else -1.0; var a2:= th(1.0, d); (heads[i] as Node3D).transform = Transform3D(Basis(Vector3(0, 0, 1), (0.55 - a2 * 0.5) * sg).scaled(Vector3(1, sg, 1)), Vector3(t.x + 0.012, (t.y + 0.012) * sg, 0))
static func rest_x() -> float: return tip(0.0).x
static func nd_free() -> void: _m = null; _s = null; _am = null; _as = null; _eg = null; _ss = null
