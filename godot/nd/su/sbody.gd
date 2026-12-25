# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends "res://nd/su/body.gd"
const LOOP:= [2807, 2836, 3120, 2806, 3186, 3146, 3046, 3100, 2865, 2786, 2948, 3188, 3102, 3234, 2787, 3187, 2866, 3235, 3101, 2754, 2788, 3147, 3189, 3148, 3104, 3103, 2789, 3149, 3000, 3001, 2790, 3190, 2755, 2791, 2756, 2792, 3171, 3170, 2931, 2889, 3069, 3169, 3068, 3067, 3168, 3021, 3065, 2734, 3020, 3129, 2930, 3167, 3019, 2815, 3066, 2981, 2841, 2814, 3209, 2768, 2929, 3165, 2888, 2769, 3164, 2813, 3208, 3064, 2842, 3166, 3163, 2980, 2979, 3018, 3128, 3091, 2907, 3090, 2906, 3135, 2824, 3134, 2978, 2887, 3063, 2812, 3126, 2977, 2839, 2840, 3017, 3127, 3233, 2864, 2829, 2863, 3144, 2828, 3099, 3145, 3200]
var mine: Mesh = null
static func ss(a: float, b: float, x: float) -> float: return smoothstep(a, b, x)
func wear(L: Dictionary, grow:= 0.0) -> void:
	super(L, grow); var dt: MeshInstance3D = get_node("deel_top")
	if dt.mesh == mine: return
	var sk: MeshInstance3D = get_node("skin"); sk.mesh = neck((sk.mesh as ArrayMesh).surface_get_arrays(0)); mine = collar((dt.mesh as ArrayMesh).surface_get_arrays(0)); dt.mesh = mine
static func mesh_(a: Array) -> ArrayMesh: var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
static func calm(B: PackedInt32Array, G: PackedFloat32Array, v: int, s: float) -> void:
	var add:= 0.0; var ch:= -1; for k in 4: var i:= v * 4 + k; if B[i] in [4, 10]: add += G[i] * (1.0 - s); G[i] *= s
	if add <= 0.0: return
	for k in 4: if B[v * 4 + k] == 2 and G[v * 4 + k] > 0.0: ch = k
	if ch < 0: ch = 0; for k in 4: if G[v * 4 + k] < G[v * 4 + ch]: ch = k
	if B[v * 4 + ch] != 2: add += G[v * 4 + ch]; B[v * 4 + ch] = 2; G[v * 4 + ch] = 0.0
	G[v * 4 + ch] += add
static func neck(a: Array) -> ArrayMesh:
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var N_: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var B: PackedInt32Array = a[Mesh.ARRAY_BONES]; var G: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	for v in P.size():
		var p:= P[v]; if p.y > 1.625 or p.y < 1.36: continue
		calm(B, G, v, 0.0); var w:= 1.0 - ss(1.585, 1.625, p.y); if p.y > 1.545: w *= 1.0 - ss(0.075, 0.105, p.z)
		var cz:= lerpf(0.029, 0.034, clampf((p.y - 1.5) / 0.1, 0.0, 1.0)); var d:= Vector2(p.x, p.z - cz); var r:= d.length(); if r < 0.0655 or w <= 0.0: continue
		var q:= d / r * 0.0655; P[v] = Vector3(lerpf(p.x, q.x, w), p.y, lerpf(p.z, cz + q.y, w)); N_[v] = N_[v].lerp(Vector3(d.x / r, 0, d.y / r), w).normalized()
	a[Mesh.ARRAY_VERTEX] = P; a[Mesh.ARRAY_NORMAL] = N_; a[Mesh.ARRAY_BONES] = B; a[Mesh.ARRAY_WEIGHTS] = G; return mesh_(a)
static func base(t: float) -> Vector3: return Vector3(sin(t) * 0.079, 1.524 - 0.021 * cos(t), 0.03 + cos(t) * 0.077)
static func collar(a: Array) -> ArrayMesh:
	var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var N_: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var C_: PackedColorArray = a[Mesh.ARRAY_COLOR]; var U: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]; var W: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2]; var B: PackedInt32Array = a[Mesh.ARRAY_BONES]; var G: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]; var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	for v in P.size(): if P[v].y > 1.38 and absf(P[v].x) < 0.18: calm(B, G, v, ss(0.11, 0.18, absf(P[v].x)))
	var put:= func(p: Vector3, n: Vector3, w: float, ao: float, hd: float) -> void:
		P.append(p); N_.append(n); C_.append(Color(ao, ao, ao, clampf(p.z / 0.7 + 0.5, 0.0, 1.0))); U.append(Vector2(p.x, p.y)); W.append(Vector2(p.z, w)); B.append_array([2, 3, 0, 0]); G.append_array([1.0 - hd, hd, 0.0, 0.0])
	var n:= LOOP.size(); var s0:= P.size(); var R:= 6
	for k in R + 1:
		var f:= float(k) / R
		for i in n:
			var p:= P[LOOP[i]]; var t:= atan2(p.x, p.z - 0.03); var q:= base(t); var e:= Vector3(sin(t), 0, cos(t)); var g:= f * f * (0.55 + 0.45 * f)
			var o: Vector3 = Vector3(lerpf(p.x, q.x, f), lerpf(p.y, q.y, g) if q.y > p.y else lerpf(p.y, q.y, f), lerpf(p.z, q.z, f)); var nn:= (N_[LOOP[i]].lerp(Vector3(e.x * 0.55, 0.85, e.z * 0.55), minf(1.0, f * 1.6))).normalized(); put.call(o, nn, 0.0, lerpf(1.0, 0.72, f * f), 0.0)
	for k in R: for i in n: var x:= s0 + k * n + i; var y:= s0 + k * n + (i + 1) % n; I.append_array(FACE.call(x, y, y + n, x + n))
	var m:= 40; var s1:= P.size(); var PR:= [[0.0, 0.0, -0.004, 0.0], [0.0, 0.0, 0.35, 0.35], [-0.0015, 0.0, 0.8, 0.8], [-0.0035, 0.15, 0.97, 0.97], [-0.006, 1.0, 1.0, 1.0], [-0.0085, 0.6, 0.94, 0.95], [-0.0085, 0.0, 0.4, 0.9]]
	for k in PR.size():
		for i in m:
			var t:= TAU * i / m; var q:= base(t); var e:= Vector3(sin(t), 0, cos(t)); var h: float = PR[k][2]; var H:= lerpf(0.05, 0.043, 0.5 + 0.5 * cos(t)); var c:= Vector3(0, q.y, 0.03); var o: Vector3 = c + (q - c) * (1.0 - 0.05 * h) + e * PR[k][0] + Vector3(0, h * H, 0.004 * h)
			put.call(o, (e * (1.0 if k < 5 else -1.0) * (1.0 - PR[k][1]) + Vector3.UP * PR[k][1]).normalized(), -5.0 - float(PR[k][3]), 1.0 if k < 5 else 0.5, 0.18 * h)
	for k in PR.size() - 1: for i in m: var x:= s1 + k * m + i; var y:= s1 + k * m + (i + 1) % m; I.append_array(FACE.call(x, y, y + m, x + m))
	a[Mesh.ARRAY_VERTEX] = P; a[Mesh.ARRAY_NORMAL] = N_; a[Mesh.ARRAY_COLOR] = C_; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_TEX_UV2] = W; a[Mesh.ARRAY_BONES] = B; a[Mesh.ARRAY_WEIGHTS] = G; a[Mesh.ARRAY_INDEX] = I; a[Mesh.ARRAY_TANGENT] = null; return mesh_(a)
static var FACE:= func(x: int, y: int, z: int, w: int) -> Array: return [x, z, y, x, w, z]
const CUT:= " vec2 za=vec2(-.004,1.497),zb=vec2(-.15,1.40),ze=vec2(-.185,1.22); bool zc=UV2.y<-4.5; float zh=-UV2.y-5.; float zf_=step(.0,UV2.x);\n  vec2 zq=p-za,zr=zb-za; float z1=length(zq-zr*clamp(dot(zq,zr)/dot(zr,zr),0.,1.)); zq=p-zb; zr=ze-zb; float z2=length(zq-zr*clamp(dot(zq,zr)/dot(zr,zr),0.,1.));\n  if(zc) g=max(max(smoothstep(.70,.76,zh),1.-smoothstep(.07,.12,zh)),(1.-smoothstep(.0035,.0045,abs(p.x+.012)))*zf_*step(.05,UV2.x)); else g=(1.-smoothstep(.0105,.013,min(z1,z2)))*zf_*step(UV2.y,.01);\n  g=max(g,smoothstep(.915,.92,UV2.y)*step(UV2.y,1.2)); "
const KNOT:= " float kn=0.,ks=0.; if(UV2.y<.01 && UV2.x>.0){ for(int i=0;i<4;i++){ vec2 kc=i==0?vec2(-.012,1.526):i==1?vec2(-.142,1.405):i==2?vec2(-.170,1.315):vec2(-.184,1.225); vec2 kd=i<2?vec2(.6,.8):vec2(1.,.12); if(i==0) kd=vec2(1.,0.); vec2 ku=p-kc; float kl=dot(ku,kd),kw=dot(ku,vec2(-kd.y,kd.x)); float hl=i==0?.016:.026; float br=(1.-smoothstep(.0028,.0040,abs(kw)))*step(abs(kl),hl); float kr=length(ku); float bl=1.-smoothstep(.0068,.0080,kr); ks=max(ks,max(br,1.-smoothstep(.0085,.0110,kr))); kn=max(kn,max(br*.55,bl*(1.-.5*smoothstep(.0,.008,length(ku-vec2(-.002,.003)))))); } } "
static func dress_code(s: String) -> String:
	var i:= s.find("float dn=p.y-1.485;"); var k:= s.find("}\n else {", i); s = s.substr(0, i) + CUT + s.substr(k)
	return s.replace(" if(!FRONT_FACING) c*=.4;", (KNOT if true else "") + " if(top>.5) c=mix(mix(c,c*.25,ks),tc*1.5+.05,kn); if(!FRONT_FACING) c*=.4;")
func setup(c: Dictionary) -> void:
	super(c); for m in dms: var s:= Shader.new(); s.code = dress_code(DEEL); (m as ShaderMaterial).shader = s
