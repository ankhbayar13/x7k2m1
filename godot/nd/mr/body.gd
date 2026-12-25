# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Skeleton3D
const Hat = preload("res://nd/mr/hat.gd")
enum{HL, HR, KL, KR, AL, AR, TL, TR, SL, SR, EL, ER, WL, WR, NK, HD, PL, PR}
const N:= 18
static var REST: Array[Vector3] = []
static var PALM: Array[Vector3] = []
static var HW:= 0.1; static var SW:= 0.2; static var T1:= 0.51; static var T2:= 0.11
static var data:={}
var inv: Array[Transform3D] = []
var j: Array[Vector3] = []
var fwd:= Vector3(0, 0, 1)
var palm:= [Vector3.DOWN, Vector3.DOWN]
var look:= Vector3.ZERO
var head_tf:= Transform3D()
var hat: Hat = null
var kneef:= Vector3(0, 0, 1)
var open:= 0.0
var hm_: Array = []
var flex:= 0.0
var toe:= [null, null]
static func load_data() -> void:
	if not data.is_empty(): return
	data = JSON.parse_string(FileAccess.get_file_as_string("res://nd/mr/body.json")); var fb:={}; for q in data.parts: if not fb.has(q.f): fb[q.f] = FileAccess.get_file_as_bytes("res://nd/%s/parts.bin" % q.f)
	for q in data.rest: REST.append(Vector3(q[0], q[1], q[2]))
	for q in data.palm: PALM.append(Vector3(q[0], q[1], q[2]))
	HW = REST[HL].x; SW = REST[SL].x; var h:= (REST[HL] + REST[HR]) * 0.5; var sm:= (REST[SL] + REST[SR]) * 0.5; T1 = (sm - h).length(); T2 = (REST[NK] - sm).length()
	data.mesh ={}
	for p in data.parts:
		var b: PackedByteArray = fb[p.f]; var o:= int(p.o); var nv:= int(p.v); var nt:= int(p.t)
		var a:= []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
		a[Mesh.ARRAY_NORMAL] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
		var ao:= b.slice(o, o + nv * 4).to_float32_array(); o += nv * 4
		var col:= PackedColorArray(); col.resize(nv); var vz: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		for i in nv: col[i] = Color(lerpf(0.34, 1.0, ao[i]), lerpf(0.2, 1.0, ao[i]), lerpf(0.16, 1.0, ao[i]), clampf(vz[i].z / 0.7 + 0.5, 0.0, 1.0))
		a[Mesh.ARRAY_COLOR] = col
		a[Mesh.ARRAY_TEX_UV] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
		a[Mesh.ARRAY_TEX_UV2] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
		a[Mesh.ARRAY_BONES] = b.slice(o, o + nv * 16).to_int32_array(); o += nv * 16
		a[Mesh.ARRAY_WEIGHTS] = b.slice(o, o + nv * 16).to_float32_array(); o += nv * 16
		a[Mesh.ARRAY_INDEX] = b.slice(o, o + nt * 12).to_int32_array()
		data.get_or_add("arr", {})[p.n] = a; var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		data.mesh[p.n] = m
func setup(c: Dictionary) -> void:
	load_data()
	for bn in data.bones: add_bone(bn)
	j.assign(REST)
	inv.clear()
	for x in _frames(true): inv.append(x.affine_inverse())
	var skin:= Skin.new()
	for i in inv.size(): skin.add_bind(i, inv[i])
	for k0 in data.mesh:
		var k: String = k0; var zz: bool = k.begins_with("deel") or k.begins_with("z_")
		if c.has("bow"):
			if k.begins_with("z_") or not (k.begins_with("deel") or k in ARCH): continue
		elif c.has("deel"):
			if not zz and not (k in ["boot", "sole", "bootrim", "strap"]): continue
		elif zz: continue
		k = k.trim_prefix("z_")
		var mi:= MeshInstance3D.new(); mi.mesh = data.mesh[k0]; mi.skin = skin; mi.skeleton = NodePath("..")
		mi.material_override = mat(k, c); mi.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 4, 6))
		if k in ["eye_l", "eye_r", "rope", "jacket_pipe", "brief_pipe", "strap", "bootrim"]: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if c.has("bow") and k == "skin": mi.mesh = split_mesh(false); var yk:= MeshInstance3D.new(); yk.mesh = split_mesh(true); yk.skin = skin; yk.skeleton = NodePath(".."); yk.material_override = mat("deel_top", c); yk.custom_aabb = AABB(Vector3(-3, -1, -3), Vector3(6, 4, 6)); yk.name = "yoke"; add_child(yk)
		mi.name = k0; add_child(mi)
		if k in ["hair3", "hair4"]: mi.visible = false
		if k.begins_with("hand"): hm_.append(mi)
	archer = c.has("bow"); pose()
const ARCH:= ["boot", "sole", "bootrim", "strap", "skin", "hand0", "hand1", "hand2", "hair3", "hair4", "eye_l", "eye_r"]
var archer:= false; var bulk:= 1.0; var dms:= []
static func head_arr() -> Array:
	if not data.has("harr"):
		var a: Array = (data.arr.skin as Array).duplicate(); var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var o:= PackedInt32Array()
		for t in range(0, I.size(), 3):
			var ok:= true
			for q in 3: var p:= P[I[t + q]]; ok = ok and p.y > 1.4 and absf(p.x) < 0.135
			if ok: o.append(I[t]); o.append(I[t + 1]); o.append(I[t + 2])
		a[Mesh.ARRAY_INDEX] = o; data.harr = a
	return data.harr
static func split_mesh(yoke: bool) -> ArrayMesh:
	var key:= "yk" if yoke else "nk"
	if data.has(key): return data[key]
	var a: Array = (data.arr.skin as Array).duplicate(); var I: PackedInt32Array = a[Mesh.ARRAY_INDEX]; var P: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var o:= PackedInt32Array()
	for t in range(0, I.size(), 3):
		var c:= (P[I[t]] + P[I[t + 1]] + P[I[t + 2]]) / 3.0; var out: bool = c.y < (1.535 if c.z < 0.0 else 1.47) or (c.y < 1.6 and c.z < 0.075 and Vector2(c.x / 0.084, (c.z - lerpf(0.014, 0.034, clampf((c.y - 1.48) / 0.1, 0.0, 1.0))) / 0.092).length() > 1.0)
		if (out and c.y > 1.37 and absf(c.x) < 0.2) if yoke else (not out and c.y > 1.42): o.append_array([I[t], I[t + 1], I[t + 2]])
	a[Mesh.ARRAY_INDEX] = o
	if yoke:
		var N: PackedVector3Array = a[Mesh.ARRAY_NORMAL]; var Q:= P.duplicate(); var U:= PackedVector2Array(); var V:= PackedVector2Array(); var C:= PackedColorArray()
		var NN:= N.duplicate()
		for i in P.size():
			var ax:= absf(P[i].x); var cap:= lerpf(1.548, 1.492, smoothstep(0.075, 0.175, ax)) - 0.012 * smoothstep(0.03, -0.08, P[i].z); Q[i] = P[i] + N[i] * lerpf(0.006, -0.004, smoothstep(0.12, 0.16, ax)); var ov:= smoothstep(cap - 0.012, cap + 0.012, Q[i].y)
			Q[i].y = minf(Q[i].y, cap + 0.004 * ov); NN[i] = N[i].lerp(Vector3(signf(P[i].x) * 0.45, 0.85, P[i].z * 2.0), ov).normalized()
		for i in P.size(): U.append(Vector2(P[i].x, P[i].y)); V.append(Vector2(0.0 if P[i].z > 0.03 else -1.0, 0.0)); C.append(Color(1, 1, 1, P[i].z / 0.7 + 0.5))
		a[Mesh.ARRAY_NORMAL] = NN; a[Mesh.ARRAY_VERTEX] = Q; a[Mesh.ARRAY_TEX_UV] = U; a[Mesh.ARRAY_TEX_UV2] = V; a[Mesh.ARRAY_COLOR] = C; a[Mesh.ARRAY_TANGENT] = null
		var A: Array = (data.mesh.deel_top as ArrayMesh).surface_get_arrays(0); var DP: PackedVector3Array = A[0]; var DB = A[Mesh.ARRAY_BONES]; var DW = A[Mesh.ARRAY_WEIGHTS]; var B = a[Mesh.ARRAY_BONES]; var W = a[Mesh.ARRAY_WEIGHTS]; var kb: int = B.size() / P.size(); var kd: int = DB.size() / DP.size(); var near:= []; var done:={}
		for i in DP.size(): if DP[i].y > 1.33 and absf(DP[i].x) < 0.24: near.append(i)
		for i in o:
			if done.has(i): continue
			done[i] = 1; var b:= -1; var m0:= 9.0
			for q in near: var d0:= DP[q].distance_squared_to(P[i]); if d0 < m0: m0 = d0; b = q
			for k in kb: B[i * kb + k] = DB[b * kd + k] if k < kd else 0; W[i * kb + k] = DW[b * kd + k] if k < kd else 0.0
		a[Mesh.ARRAY_BONES] = B; a[Mesh.ARRAY_WEIGHTS] = W
	var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if (a[Mesh.ARRAY_BONES] as PackedInt32Array).size() / P.size() == 8 else 0); data[key] = m; return m
static func head_mesh() -> ArrayMesh:
	var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, head_arr()); return m
static func tex(n: String) -> Texture2D:
	var im:= Image.new(); im.load_webp_from_buffer(FileAccess.get_file_as_bytes(NDG.at("mr", n))); im.generate_mipmaps(); return ImageTexture.create_from_image(im)
const CLOTH:= "shader_type spatial; render_mode cull_disabled;\nuniform vec3 base; uniform vec3 thread; uniform sampler2D orn: filter_linear_mipmap, repeat_enable; uniform float brief; uniform vec3 pc=vec3(.8,.6,.2); uniform sampler2D pt: filter_linear_mipmap, repeat_enable; uniform int pat=0; uniform float ps=0.; uniform float gl=0.; uniform float gt=0.;\nvarying vec3 rp; void vertex(){ rp=vec3(UV.x,UV.y,(COLOR.a-.5)*.7); }\nfloat pk(vec2 u){ vec3 t=texture(pt,u).rgb; return pat==1?t.r:pat==2?t.g:t.b; }\nvoid fragment(){\n\tvec3 c=base; float d=UV2.x; vec2 q=UV; float sleeve=(1.-brief)*step(.5,UV2.y);\n\tfloat w=texture(orn,q*vec2(11.,11.)).b; float w2=texture(orn,q*3.1).b;\n\tc*=.80+.30*w+.10*w2;\n\tfloat pm=0.; if(pat>0){ vec3 fn=normalize(cross(dFdx(rp),dFdy(rp))+1e-9); float sz=pat==1?9.5:pat==2?5.2:5.6; float wx=smoothstep(.55,.80,abs(fn.x)); pm=mix(pk(vec2(rp.x,-rp.y)*sz),pk(vec2(rp.z,-rp.y)*sz),wx)*smoothstep(.036,.040,d); }\n\tfloat aa=fwidth(d)*.8+.0004; float ln=0.;\n\tfor(int i=0;i<4;i++){ float x=.0115+float(i)*.0075; ln=max(ln,(1.-smoothstep(.0009,.0009+aa,abs(d-x)))*(i==0||i==3?1.:.75)); }\n\tfloat dash=.72+.28*step(.35,fract((q.x+q.y*1.7)*170.)); ln*=dash;\n\tfloat quilt=(1.-smoothstep(.0005,.0005+aa,abs(fract(d/.0125)-.5)*.0125))*step(.042,d)*.16;\n\tvec2 o=brief>.5?vec2(q.x/.125+.5,.5-(q.y-.955)/.125):vec2(q.x/.175+.5,.5-(q.y-1.325)/.175); float in_=step(0.,o.x)*step(o.x,1.)*step(0.,o.y)*step(o.y,1.);\n\tvec3 tx=texture(orn,o).rgb; float om=in_*(brief>.5?tx.g*step(.105,UV2.y):tx.r*(1.-sleeve))*smoothstep(.030,.036,d);\n\tfloat t=clamp(ln+om,0.,1.); float pq=pm*ps*(1.-in_*.0)*(1.-t); c=mix(c*(1.-quilt*(1.-ps)),pc*(.8+.35*w),pq); c=mix(c,thread*(.75+.4*w),t);\n\tif(!FRONT_FACING) c*=.45;\n\tALBEDO=c*COLOR.rgb; float gm=max(t,pq)*gl; ROUGHNESS=mix(mix(.50,.36,min(1.,gl+step(.5,float(pat==1)))),.62-.30*gl,max(t,pq))+.12*w*(1.-gl); SPECULAR=.45+.4*gm; RIM=.30+.25*gl; RIM_TINT=.75;\n float sw=smoothstep(.06,.0,abs(fract((rp.y*.9+rp.x*.5)-gt*.22)-.5)); EMISSION=ALBEDO*gm*(.16+1.1*sw)*step(.01,gl);\n}"
const EYE:= "shader_type spatial;\nvoid fragment(){ float r=length(UV); vec3 c=vec3(.80,.76,.72)*(1.-.35*smoothstep(.2,1.,r)); float i=smoothstep(.50,.46,r); c=mix(c,mix(vec3(.16,.075,.03),vec3(.05,.025,.012),smoothstep(.30,.48,r)),i); c=mix(c,vec3(.008),smoothstep(.23,.19,r)); c*=1.-.6*smoothstep(-.1,.5,UV.y); ALBEDO=c*step(0.,NORMAL.z+2.); ROUGHNESS=.08; SPECULAR=.7; }"
static var texs:={}
static func tx(n: String) -> Texture2D:
	if not texs.has(n): texs[n] = tex(n)
	return texs[n]
const DEEL:= "shader_type spatial; render_mode cull_disabled; uniform vec3 base; uniform sampler2D orn: filter_linear_mipmap, repeat_enable; uniform float top; uniform float cut=9.; uniform float zf=1.; uniform sampler2D pt: filter_linear_mipmap, repeat_enable; uniform sampler2D em: filter_linear_mipmap, repeat_enable; uniform vec3 pc; uniform vec3 tc=vec3(.72,.42,.08); uniform int pat=0; uniform int emb=0; uniform float gl=0.; uniform float gt=0.;\nvarying vec3 rp; float pk(vec2 u){ if(pat==4) return texture(em,u*.5).g; vec3 t=texture(pt,u).rgb; return pat==1?t.r:pat==2?t.g:t.b; }\nfloat rd(vec2 q,vec2 c,float r){ vec2 u=(q-c)/r; if(max(abs(u.x),abs(u.y))>1.) return 0.; vec3 t=textureLod(em,u*vec2(.5,-.5)+.5,max(0.,log2(length(fwidth(q))/r*256.)-.6)).rgb; return emb==1?t.r:t.b; }\nvoid vertex(){ rp=vec3(UV,(COLOR.a-.5)*.7); PROJECTION_MATRIX[0][0]*=zf; PROJECTION_MATRIX[1][1]*=zf; }\nvoid fragment(){ if(top>.5 && UV2.y>cut) discard; vec2 p=UV; float g=0.; vec3 c=base*(.8+.3*texture(orn,p*9.).b);\n if(top>.5){ float cuff=UV2.y; float f=step(.0,UV2.x); // зах, энгэр, ханцуй\n  float dn=p.y-1.485; float col=smoothstep(.0,.006,dn); vec2 a=vec2(.0,1.49),b=vec2(-.15,1.40),e=vec2(-.185,1.22); vec2 q=p-a; vec2 r=b-a; float d1=length(q-r*clamp(dot(q,r)/dot(r,r),0.,1.)); q=p-b; r=e-b; float d2=length(q-r*clamp(dot(q,r)/dot(r,r),0.,1.)); float d=min(d1,d2);\n  g=max(0.,(1.-smoothstep(.013,.016,d))*f*step(cuff,.01)*step(-.02,rp.z)); g=max(g,smoothstep(.915,.92,cuff)*step(cuff,1.2)); }\n else { g=1.-smoothstep(.435,.440,p.y); g=max(g,(1.-smoothstep(.008,.010,abs(p.y-.465)))); }\n float ot=0.; if(pat>0){ float sz=pat==1?8.:pat==2?4.6:pat==3?5.:5.2; vec3 fn=normalize(cross(dFdx(rp),dFdy(rp))+1e-9); float wx=smoothstep(.55,.80,abs(fn.x)); ot=mix(pk(vec2(rp.x,-rp.y)*sz),pk(vec2(rp.z,-rp.y)*sz),wx)*(emb>0?.28:.92); }\n if(emb>0){ float o=0.; float cl=1.; if(top>.5){ if(UV2.y<.01){ vec2 q=vec2(rp.x*(rp.z>.035?1.:-1.),rp.y); o=rd(q,vec2(.0,1.30),.125); cl=step(length(q-vec2(.0,1.30)),.125); } else { vec2 q=vec2(rp.z-.03,rp.y); o=rd(q,vec2(.0,1.36),.075); cl=step(length(q-vec2(.0,1.36)),.075); } } else { float a=atan(rp.x,rp.z-.03); float s=floor(a/1.0472+.5)*1.0472; vec2 q=vec2(rp.x*cos(s)-(rp.z-.03)*sin(s),rp.y); o=rd(q,vec2(.0,.72),.125); cl=step(length(q-vec2(.0,.72)),.125); } ot=mix(ot,o,cl); c=mix(c,base*.62,cl); if(cl>.5) g*=.0; }\n c=mix(c,pc*(.8+.35*texture(orn,p*22.).b),ot*(1.-g)); c=mix(c,tc*(.7+.5*texture(orn,p*22.).b),g); if(!FRONT_FACING) c*=.4; ALBEDO=c*COLOR.rgb; ROUGHNESS=mix(.55,.36,step(.5,float(pat))); RIM=.25; RIM_TINT=.7; float gm=max(ot,g)*gl; float sw=smoothstep(.07,.0,abs(fract((rp.y*.8+rp.x*.5)-gt*.20)-.5)); EMISSION=ALBEDO*gm*(.18+1.2*sw); }"
const TONE:= [Color(1.12, 1.1, 1.08), Color(1.0, 0.97, 0.95), Color(0.955, 0.915, 0.89), Color(0.9, 0.845, 0.81), Color(0.835, 0.765, 0.715), Color(0.76, 0.675, 0.62)]
var sc:= 1.0; var girth:= 0.0; var mus:= 0.8; var wgt:= 0.6; var key:= []; var skm: ShaderMaterial = null
static var shp:={}
static func shapes() -> void:
	if not shp.is_empty(): return
	var b:= FileAccess.get_file_as_bytes(NDG.at("mr", "shape")); var hl:= b.decode_u32(0); var h: Dictionary = JSON.parse_string(b.slice(4, 4 + hl).get_string_from_utf8()); var o0:= 4 + hl
	for p in h.parts:
		var o: int = o0 + int(p.o); var n:= int(p.v) * 12; var B:= []; var e:={"b": B, "f": []}
		for i in 4: B.append([b.slice(o, o + n).to_vector3_array(), b.slice(o + n, o + 2 * n).to_vector3_array()]); o += 2 * n
		for q in p.get("f", []):
			var a: int = o0 + int(q[0]); var m:= int(q[1]); e.f.append([b.slice(a, a + m * 4).to_int32_array(), b.slice(a + m * 4, a + m * 16).to_vector3_array(), b.slice(a + m * 16, a + m * 28).to_vector3_array()] if m > 0 else [])
		shp[p.n] = e
func wear(L: Dictionary, grow:= 0.0) -> void:
	var h:= clampf(float(L.h) + 0.14 * grow, 0.0, 1.15); var x:= clampf(float(L.w) + 0.16 * grow, 0.0, 1.0); var m:= clampf(float(L.m) + 0.16 * grow, 0.0, 1.0)
	sc = lerpf(0.93, 1.08, h); wgt = x; mus = m; var u:= minf(1.0, x / 0.75); var e:= maxf(0.0, (x - 0.75) / 0.25)
	girth = -0.028 * (1.0 - u) + 0.075 * u * (1.0 - m) + 0.06 * e * m; var c:= [(1.0 - u) * (1.0 - m), (1.0 - u) * m, u * (1.0 - m) * (1.0 + 0.3 * e), e * m]
	skm.set_shader_parameter("tone", TONE[int(L.skin)]); skm.set_shader_parameter("hs", int(L.hair)); skm.set_shader_parameter("bs", int(L.beard)); skm.set_shader_parameter("bw", float(L.get("bt", 0.5)))
	for q in ["hair3", "hair4"]: get_node(q).visible = q == "hair%d" % int(L.hair)
	var k2:= [snappedf(x, 0.01), snappedf(m, 0.01), int(L.face), (L.get("fx", []) as Array).duplicate()]
	if k2 == key: return
	key = k2; shapes(); var fl:= [] if int(L.face) == 0 else [[int(L.face) - 1, 1.0]]; var fx: Array = L.get("fx", [])
	for i in fx.size(): if absf(fx[i]) > 0.02: fl.append([7 + i * 2 + (0 if fx[i] > 0.0 else 1), absf(fx[i]) * (0.62 if fx[i] < 0.0 and i in [2, 3] else 1.0)])
	for n in shp:
		if not has_node(NodePath(n)): continue
		var S: Dictionary = shp[n]; var a: Array = (head_arr() if archer and n == "skin" else data.arr[n] as Array).duplicate(); var P: PackedVector3Array = (a[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate(); var N_: PackedVector3Array = (a[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate(); var nv:= P.size()
		for i in 4:
			var cf: float = c[i]
			if cf < 0.004: continue
			var dp: PackedVector3Array = S.b[i][0]; var dn: PackedVector3Array = S.b[i][1]
			for v in nv: P[v] += dp[v] * cf; N_[v] += dn[v] * cf
		if not S.f.is_empty():
			for q in fl:
				var f: Array = S.f[q[0]]; var am_: float = q[1]
				if f.is_empty(): continue
				var ix: PackedInt32Array = f[0]; var dp: PackedVector3Array = f[1]; var dn: PackedVector3Array = f[2]
				for v in ix.size(): P[ix[v]] += dp[v] * am_; N_[ix[v]] += dn[v] * am_
		for v in nv: N_[v] = N_[v].normalized()
		a[Mesh.ARRAY_VERTEX] = P; a[Mesh.ARRAY_NORMAL] = N_
		var am:= ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); (get_node(NodePath(n)) as MeshInstance3D).mesh = am
const HRECT:= Vector4(0.005859375, 0.01953125, 0.9941406, 0.9746094)
const SKIN:= "shader_type spatial; uniform sampler2D t: source_color, filter_linear_mipmap; uniform sampler2D hm: filter_linear_mipmap; uniform vec3 tone: source_color; uniform int hs=1; uniform int bs=0; uniform float bw=.5; uniform vec4 hr=vec4(0.,0.,1.,1.); uniform vec3 hc=vec3(.012,.0095,.009); uniform float zf=1.;\nvoid vertex(){ PROJECTION_MATRIX[0][0]*=zf; PROJECTION_MATRIX[1][1]*=zf; }\nvoid fragment(){ vec3 c=texture(t,UV).rgb*tone; vec2 u=(UV-hr.xy)/hr.zw; float in_=step(.002,u.x)*step(u.x,.998)*step(.002,u.y)*step(u.y,.998); u.x/=3.; vec3 a=texture(hm,u).rgb*in_; vec3 b=texture(hm,u+vec2(1./3.,0.)).rgb*in_; vec3 br=texture(hm,u+vec2(2./3.,0.)).rgb*in_; float bb=bw<.5?mix(br.r,br.g,bw*2.):mix(br.g,br.b,bw*2.-1.);\n float h=hs==0?a.r*.30:hs==2?a.g:a.r; float s=bs==1?a.b*.55:bs==2?b.r+a.b*.10:bs==3?max(b.r,b.g)+a.b*.12:bs==4?max(b.r,max(b.g,b.b)):a.b*.10; h=clamp(max(max(h,s*.93),bb),0.,1.);\n ALBEDO=mix(c,hc*(1.+.8*b.b*0.),h)*COLOR.rgb; ROUGHNESS=mix(.50,.62,h); SPECULAR=mix(.40,.30,h); RIM=.16*(1.-h); RIM_TINT=.8; }"
const BOOT:= "shader_type spatial; uniform sampler2D t: filter_linear_mipmap; uniform vec3 lea: source_color=vec3(.42,.22,.13); uniform vec3 orn: source_color=vec3(.82,.60,.24); uniform vec3 pip: source_color=vec3(.11,.29,.24); uniform float gl=0.; uniform float gt=0.;\nvoid fragment(){ vec3 c=texture(t,UV).rgb; float g=smoothstep(.50,.60,c.r)*smoothstep(.31,.40,c.g); float p=smoothstep(.0,.05,c.g-c.r)*(1.-g); float l=c.r/.42; l*=l; vec3 q=lea*clamp(l,.25,1.6); q=mix(q,pip*(.7+.3*l),p); q=mix(q,orn*(.55+.55*c.r),g); ALBEDO=q*COLOR.rgb; ROUGHNESS=mix(.44,.26,g*gl); SPECULAR=.45+.4*g*gl; float sw=smoothstep(.05,.0,abs(fract(UV.y*.8+UV.x*.4-gt*.22)-.5)); EMISSION=ALBEDO*g*gl*(.14+.9*sw); }"
static func C(h: String) -> Color: return Color(h)
const CL:= [["Улаан", 0, "c21210", "edcc7a", "", 0], ["Хөх", 0, "123dad", "edd69e", "", 0], ["Хүрэн", 0, "843520", "e2c48a", "", 0],
	["Оюу торго", 1, "0f8f95", "f2e2b0", "4fdcd8", 1], ["Дарс торго", 1, "8f1443", "f0c58a", "d0407a", 1], ["Ногоон торго", 1, "1a7a3c", "f3dc8c", "37b867", 1], ["Хар торго", 1, "17171d", "d9d9e2", "6a6a80", 1],
	["Үүлэн хээ", 2, "14318c", "f4e3b2", "e9eefc", 2], ["Бадам хээ", 2, "a50f12", "ffd873", "f0b13a", 3], ["Хаш хээ", 2, "2f7f63", "f3f6ec", "dff2df", 2],
	["Хааны алт", 3, "b9811f", "8c1010", "ffe08a", 3], ["Хар алт", 3, "121014", "ffcf55", "e3a52c", 1], ["Цагаан мөнгө", 3, "dfe4ec", "3b56a5", "8fa3c9", 3],
	["Аймгийн Арслан", 4, "0d3f9e", "dfe7f5", "9fc0ff", 3, 5], ["Улсын Арслан", 4, "9d0b0b", "ffd25a", "ffb52e", 1, 12], ["Аварга", 4, "3a0a5e", "ffdf70", "ffcb45", 2, 13]]
const BL:= [["Бор", 0, "6b3821", "d19a3d", "1c4a3d"], ["Хар", 0, "1d1a1c", "b98a44", "5c1512"], ["Улаан булгаар", 1, "7d1612", "f0c560", "151012"], ["Цагаан", 1, "d8d0c0", "2b57a8", "2b57a8"], ["Ногоон булгаар", 1, "1f4d2c", "f0d27a", "7a1410"], ["Хөх хатгамал", 2, "16306f", "f3f0e0", "c9a13a"], ["Хааны алтан", 3, "a8731c", "7d0f0f", "7d0f0f"], ["Аваргын", 4, "2a0a44", "ffd760", "ffd760", 13]]
const PZ:= [[0, 0], [4000, 0], [0, 160], [0, 700], [0, 0]]
const PS:= [[0, 0], [2500, 0], [0, 100], [0, 450], [0, 0]]
const PB:= [[0, 0], [2000, 0], [0, 80], [0, 350], [0, 0]]
var wm:={}
func outfit(z: int, s: int, g: int) -> void:
	for q in [["jacket", z], ["brief", s]]:
		var d: Array = CL[q[1]]; var sm: ShaderMaterial = wm[q[0]]; var a:= Color(d[2]).srgb_to_linear(); var t:= Color(d[3]).srgb_to_linear(); var p:= Color(d[4] if d[4] != "" else d[3]).srgb_to_linear()
		sm.set_shader_parameter("base", Vector3(a.r, a.g, a.b)); sm.set_shader_parameter("thread", Vector3(t.r, t.g, t.b)); sm.set_shader_parameter("pc", Vector3(p.r, p.g, p.b)); sm.set_shader_parameter("pat", d[5]); sm.set_shader_parameter("ps", 0.0 if d[1] == 0 else 0.85 if d[1] == 1 else 0.95); sm.set_shader_parameter("gl", 0.0 if d[1] < 2 else 0.45 if d[1] == 2 else 1.0)
		(wm[q[0] + "_pipe"] as StandardMaterial3D).albedo_color = Color(d[3])
	var b: Array = BL[g]; var bm: ShaderMaterial = wm.boot; bm.set_shader_parameter("lea", Color(b[2])); bm.set_shader_parameter("orn", Color(b[3])); bm.set_shader_parameter("pip", Color(b[4])); (wm.rim as StandardMaterial3D).albedo_color = Color(b[4]); bm.set_shader_parameter("gl", 0.0 if b[1] < 2 else 0.45 if b[1] == 2 else 1.0)
func shine(t: float) -> void: for k in ["jacket", "brief", "boot"]: (wm[k] as ShaderMaterial).set_shader_parameter("gt", t)
func mat(k: String, c: Dictionary) -> Material:
	if k in ["skin", "hand0", "hand1", "hand2"] and (not c.has("deel") or c.has("bow")):
		if skm == null: skm = ShaderMaterial.new(); skm.shader = Shader.new(); skm.shader.code = SKIN; skm.set_shader_parameter("t", tx("skin")); skm.set_shader_parameter("hm", tx("hairm")); skm.set_shader_parameter("hr", HRECT); skm.set_shader_parameter("tone", c.skin)
		return skm
	if k in ["skin", "hand0", "hand1", "hand2"]:
		var zm:= ShaderMaterial.new(); zm.shader = Shader.new(); zm.shader.code = SKIN; zm.set_shader_parameter("t", tx("skin")); zm.set_shader_parameter("hm", tx("hairm")); zm.set_shader_parameter("hr", HRECT); zm.set_shader_parameter("tone", c.skin); zm.set_shader_parameter("bs", 2); return zm
	if k in ["deel_top", "deel_skirt"]:
		var dm:= ShaderMaterial.new(); dm.shader = Shader.new(); dm.shader.code = DEEL; var dc: Color = (c.deel as Color).srgb_to_linear(); dm.set_shader_parameter("base", Vector3(dc.r, dc.g, dc.b)); dm.set_shader_parameter("orn", tx("orn")); dm.set_shader_parameter("pt", tx("pat")); dm.set_shader_parameter("em", tx("emb")); dm.set_shader_parameter("top", 1.0 if k == "deel_top" else 0.0); dms.append(dm); dm.set_shader_parameter("cut", 0.99 if c.has("bow") else 9.0); return dm
	if k in ["jacket", "brief", "eye_l", "eye_r"]:
		var sm:= ShaderMaterial.new(); sm.shader = Shader.new(); sm.shader.code = EYE if k.begins_with("eye") else CLOTH
		if k in ["jacket", "brief"]:
			var a: Color = (c.a if k == "jacket" else c.b).srgb_to_linear(); var t: Color = (c.t as Color).srgb_to_linear()
			sm.set_shader_parameter("base", Vector3(a.r, a.g, a.b)); sm.set_shader_parameter("thread", Vector3(t.r, t.g, t.b)); sm.set_shader_parameter("orn", tx("orn")); sm.set_shader_parameter("brief", 1.0 if k == "brief" else 0.0); sm.set_shader_parameter("pt", tx("pat")); wm[k] = sm
		return sm
	var m:= StandardMaterial3D.new(); m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.roughness = 0.7; m.metallic_specular = 0.35
	match k:
		"skin", "hand0", "hand1", "hand2": m.albedo_color = c.skin; m.albedo_texture = tx("skin"); m.roughness = 0.5; m.metallic_specular = 0.4; m.rim_enabled = true; m.rim = 0.16; m.rim_tint = 0.8
		"boot":
			var bm:= ShaderMaterial.new(); bm.shader = Shader.new(); bm.shader.code = BOOT; bm.set_shader_parameter("t", tx("gutal"))
			if not c.has("deel") or c.has("bow"): wm.boot = bm
			return bm
		"hair3", "hair4": m.albedo_color = Color(0.115, 0.1, 0.098); m.roughness = 0.55; m.rim_enabled = true; m.rim = 0.25
		"sole": m.albedo_color = Color(0.8, 0.74, 0.62)
		"bootrim":
			m.albedo_color = Color(0.07, 0.2, 0.17); m.roughness = 0.55
			if not c.has("deel") or c.has("bow"): wm.rim = m
		"strap": m.albedo_color = Color(0.2, 0.1, 0.05); m.roughness = 0.42
		"deel_top", "deel_skirt": m.albedo_color = c.deel; m.roughness = 0.6; m.rim_enabled = true; m.rim = 0.3; m.rim_tint = 0.7; m.cull_mode = BaseMaterial3D.CULL_DISABLED
		"deel_belt": m.albedo_color = Color(0.9, 0.55, 0.1); m.roughness = 0.5
		"rope": m.albedo_color = Color(0.86, 0.82, 0.72)
		"jacket_pipe", "brief_pipe": m.albedo_color = c.t; wm[k] = m
	return m
static func fr(a: Vector3, b: Vector3, ref: Vector3) -> Transform3D:
	var y:= (b - a).normalized(); var x:= y.cross(ref)
	if x.length_squared() < 1e-06: x = y.cross(Vector3(0.3, 0.5, 0.8))
	x = x.normalized(); return Transform3D(Basis(x, y, x.cross(y)), a)
static func body_fr(o: Vector3, up: Vector3, right: Vector3) -> Transform3D:
	var y:= up.normalized(); var z:= right.cross(y).normalized(); return Transform3D(Basis(y.cross(z), y, z), o)
func _bend(a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var d:= (c - a).normalized(); return (b - a) - d * d.dot(b - a)
var R0: Array[Basis] = []
var rd: Array[Vector3] = []
var lim:= [0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
static func arc(a: Vector3, b2: Vector3) -> Basis:
	var c:= a.cross(b2); var d:= a.dot(b2)
	if c.length_squared() < 1e-10:
		if d > 0.0: return Basis()
		var x:= a.cross(Vector3.UP); if x.length_squared() < 0.0001: x = a.cross(Vector3.RIGHT)
		return Basis(x.normalized(), PI)
	return Basis(c.normalized(), atan2(c.length(), d))
static func twist_to(n: Vector3, from: Vector3, to: Vector3, mx: float, k: float) -> Basis:
	var a:= from - n * n.dot(from); var b2:= to - n * n.dot(to)
	if a.length_squared() < 1e-06 or b2.length_squared() < 1e-06: return Basis()
	a = a.normalized(); b2 = b2.normalized(); return Basis(n, clampf(atan2(a.cross(b2).dot(n), a.dot(b2)) * k, -mx, mx))
static func swing_max(from: Vector3, to: Vector3, mx: float) -> Vector3:
	var a:= from.angle_to(to); return to if a <= mx else from.slerp(to, mx / a).normalized()
static var RB: Array[Vector3] = []
static var RU: Array[Vector3] = []
static func arm_pole(s: int, che: Basis, u: Vector3) -> Vector3:
	if RB.is_empty():
		for k in 2:
			var d:= (REST[WL + k] - REST[SL + k]).normalized(); var e:= REST[EL + k] - REST[SL + k]; RB.append((e - d * d.dot(e)).normalized()); RU.append(d)
	return arc((che * RU[s]).normalized(), u) * (che * RB[s])
static func clamp_pole(n: Vector3, nat: Vector3, wish: Vector3, mx: float) -> Vector3:
	return twist_to(n, nat, wish, mx, 1.0) * (nat - n * n.dot(nat))
func _core() -> Array[Transform3D]:
	var hm:= (j[HL] + j[HR]) * 0.5; var sm:= (j[SL] + j[SR]) * 0.5
	var up:= sm - hm; var hx:= j[HL] - j[HR]; var sx:= j[SL] - j[SR]
	var pel:= body_fr(hm, up, hx); var che:= body_fr(sm, up, sx)
	var bel:= Transform3D(Basis(pel.basis.get_rotation_quaternion().slerp(che.basis.get_rotation_quaternion(), 0.5)), hm.lerp(sm, 0.4))
	return [pel, bel, che]
func _frames(rest:= false) -> Array[Transform3D]:
	var c:= _core()
	if rest:
		var out: Array[Transform3D] = [c[0], c[1], c[2], Transform3D(Basis(), j[NK])]
		for s in 2:
			for q in [[SL, EL, Vector3(0, 0, -1)], [EL, WL, Vector3(0, 0, -1)], [WL, PL, PALM[s]], [HL, KL, Vector3(0, 0, 1)], [KL, AL, Vector3(0, 0, 1)], [AL, TL, Vector3.UP]]:
				out.append(fr(j[q[0] + s], j[q[1] + s], q[2])); rd.append((j[q[1] + s] - j[q[0] + s]).normalized())
		for x in out: R0.append(x.basis)
		return out
	fwd = c[2].basis.z
	var out: Array[Transform3D] = []; out.assign(c)
	var dp:= c[0].basis * R0[0].inverse(); var dc:= c[2].basis * R0[2].inverse()
	for i in lim.size(): lim[i] = 0.0
	var up: Vector3 = c[2].basis.y; var hu:= (j[HD] - j[NK]).normalized(); lim[3] = rad_to_deg(up.angle_to(hu)); hu = swing_max(up, hu, 0.82)
	var dh:= arc(up, hu) * dc
	if look.length_squared() > 0.01:
		dh = twist_to(hu, dh * Vector3(0, 0, 1), look, 1.08, 1.0) * dh
		var pt:= clampf(asin(clampf(look.normalized().dot(hu), -1.0, 1.0)), -0.45, 0.35); dh = Basis((dh * Vector3(1, 0, 0)).normalized(), -pt) * dh
	out.append(Transform3D(dh, j[NK])); head_tf = Transform3D(dh.scaled(Vector3.ONE * sc), j[NK]) * Transform3D(Basis(), -REST[NK])
	for s in 2:
		var o:= s * 6
		var ud:= (j[EL + s] - j[SL + s]).normalized(); var bn:= _bend(j[SL + s], j[EL + s], j[WL + s]); var bk:= clampf(bn.length() / 0.05, 0.0, 1.0)
		var du:= arc((dc * rd[o]).normalized(), ud) * dc
		du = twist_to(ud, du * _bend(REST[SL + s], REST[EL + s], REST[WL + s]), bn, 1.45, bk) * du
		var fd:= (j[WL + s] - j[EL + s]).normalized(); var df:= arc((du * rd[o + 1]).normalized(), fd) * du
		var hr:= (df * rd[o + 2]).normalized(); var h0:= (j[PL + s] - j[WL + s]).normalized(); lim[1] = maxf(lim[1], rad_to_deg(hr.angle_to(h0)))
		var hd:= swing_max(hr, h0, 0.75); var da:= arc(hr, hd) * df
		da = twist_to(hd, da * PALM[s], palm[s], 1.15, 1.0) * da
		var tw:= twist_to(fd, df * PALM[s], da * PALM[s], 0.9, 0.5); df = tw * df
		var td:= (j[KL + s] - j[HL + s]).normalized(); var kb:= _bend(j[HL + s], j[KL + s], j[AL + s]); var kk:= clampf(kb.length() / 0.05, 0.0, 1.0)
		var dt:= arc((dp * rd[o + 3]).normalized(), td) * dp; dt = twist_to(td, dt * Vector3(0, 0, 1), kb, 0.75, kk) * dt
		var sd:= (j[AL + s] - j[KL + s]).normalized(); var ds:= arc((dt * rd[o + 4]).normalized(), sd) * dt
		var tr:= (ds * rd[o + 5]).normalized(); var t0:= (j[TL + s] - j[AL + s]).normalized(); lim[2] = maxf(lim[2], rad_to_deg(tr.angle_to(t0)))
		var tt:= swing_max(tr, t0, 0.8); var dq:= arc(tr, tt) * ds
		out.append(Transform3D(du * R0[4 + o], j[SL + s])); out.append(Transform3D(df * R0[5 + o], j[EL + s])); out.append(Transform3D(da * R0[6 + o], j[WL + s]))
		out.append(Transform3D(dt * R0[7 + o], j[HL + s])); out.append(Transform3D(ds * R0[8 + o], j[KL + s])); out.append(Transform3D(dq * R0[9 + o], j[AL + s]))
	for s in 2:
		var ud:= (j[EL + s] - j[SL + s]).normalized(); lim[0] = maxf(lim[0], rad_to_deg(asin(clampf(-ud.dot(fwd), -1.0, 1.0))))
		var bn:= _bend(j[SL + s], j[EL + s], j[WL + s])
		if bn.length() > 0.04: var n:= (j[WL + s] - j[SL + s]).normalized(); var np:= arm_pole(s, dc, n); lim[5] = maxf(lim[5], rad_to_deg((np - n * n.dot(np)).angle_to(bn)))
	return out
func pose() -> void:
	var f:= _frames()
	if hat != null and hat.visible: hat.follow(head_tf)
	for i in f.size():
		set_bone_pose_position(i, f[i].origin); set_bone_pose_rotation(i, f[i].basis.get_rotation_quaternion())
	for i in hm_.size(): hm_[i].visible = i == (0 if open < 0.3 else 1 if open < 0.75 else 2)
	var k:= (1.0 + flex * 0.075) * sc; var k2:= (1.0 + flex * 0.05) * sc
	for i in f.size(): set_bone_pose_scale(i, Vector3.ONE * sc)
	for i in [4, 10]: set_bone_pose_scale(i, Vector3(k, sc, k)); set_bone_pose_scale(i + 1, Vector3(k2, sc, k2)); set_bone_pose_scale(i + 3, Vector3(k2, sc, k2))
	set_bone_pose_scale(2, Vector3((1.0 + flex * 0.03) * sc, sc, k2))
	if bulk != 1.0:
		for i in [0, 1, 2, 4, 5, 10, 11]: var q:= get_bone_pose_scale(i); set_bone_pose_scale(i, Vector3(q.x * bulk, q.y, q.z * bulk))
static func v3(h: String) -> Vector3: var l:= Color(h).srgb_to_linear(); return Vector3(l.r, l.g, l.b)
var zam: Array = []
func collar() -> void:
	var at:= BoneAttachment3D.new(); add_child(at); at.bone_name = "chest"; var root:= Node3D.new(); at.add_child(root); root.transform = inv[2]
	var n:= 36; var rows:= [[0.0, 0.0], [0.05, 0.1], [0.16, 0.14], [0.17, 0.115], [0.8, 0.115], [0.81, 0.14], [0.95, 0.12], [1.0, 0.0]]; zam.clear()
	var pt:= func(i: int, h: float, o: float) -> Vector3:
		var a:= i * TAU / n; var f:= cos(a) * 0.5 + 0.5; var y0:= lerpf(1.518, 1.482, f); var hh:= lerpf(0.058, 0.054, f); var rx:= lerpf(0.106, 0.088, h) + o * 0.05; var rz:= lerpf(0.114, 0.096, h) + o * 0.05
		return Vector3(sin(a) * rx, y0 + h * hh, lerpf(0.01, 0.022, h) + cos(a) * rz)
	for q in 2:
		var st:= SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in rows.size() - 1:
			if (j == 3) != (q == 0): continue
			for i in n:
				for t in [[0, 0], [1, 0], [0, 1], [1, 0], [1, 1], [0, 1]]: st.set_smooth_group(j); st.add_vertex(pt.call((i + t[0]) % n, rows[j + t[1]][0], rows[j + t[1]][1]))
		if q == 0:
			for i in n:
				for t in [[0, 0], [0, 1], [1, 0], [1, 0], [0, 1], [1, 1]]: st.set_smooth_group(9); st.add_vertex(pt.call((i + t[0]) % n, float(t[1]) * 0.98 + 0.01, -0.06))
		st.index(); st.generate_normals(); var m:= StandardMaterial3D.new(); m.roughness = 0.5; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.rim_enabled = true; m.rim = 0.25; m.rim_tint = 0.7; zam.append(m); var o:= MeshInstance3D.new(); o.mesh = st.commit(); o.material_override = m; root.add_child(o)
	var sm:= StandardMaterial3D.new(); sm.albedo_color = Color(0.93, 0.8, 0.48); sm.metallic = 0.55; sm.roughness = 0.32; var p:= (pt.call(35, 0.5, 0.2) as Vector3) + Vector3(0, 0, 0.003)
	for x in [[Vector3.ZERO, Vector3(0.0075, 0.0075, 0.006), true], [Vector3(-0.013, 0, -0.001), Vector3(0.022, 0.0045, 0.004), false], [Vector3(0.013, 0, -0.001), Vector3(0.022, 0.0045, 0.004), false], [Vector3(0, 0, -0.002), Vector3(0.004, 0.03, 0.003), false]]:
		var o:= MeshInstance3D.new(); if x[2]: var g:= SphereMesh.new(); g.radius = 1.0; g.height = 2.0; g.radial_segments = 12; g.rings = 6; o.mesh = g
		else: var g:= BoxMesh.new(); o.mesh = g
		o.material_override = sm; o.position = p + x[0]; o.scale = x[1]; root.add_child(o)
func wear_deel(d: Array) -> void:
	if zam.is_empty(): collar()
	(zam[0] as StandardMaterial3D).albedo_color = Color(d[2]).darkened(0.12); (zam[1] as StandardMaterial3D).albedo_color = Color(d[3])
	for m in dms: m.set_shader_parameter("base", v3(d[2])); m.set_shader_parameter("tc", v3(d[3])); m.set_shader_parameter("pc", v3(d[4])); m.set_shader_parameter("pat", d[5]); m.set_shader_parameter("emb", d[6]); m.set_shader_parameter("gl", 0.0 if d[1] < 2 else 0.45 if d[1] == 2 else 1.0)
func wear_boot(b: Array) -> void:
	var m: ShaderMaterial = wm.boot; m.set_shader_parameter("lea", Color(b[2])); m.set_shader_parameter("orn", Color(b[3])); m.set_shader_parameter("pip", Color(b[4])); m.set_shader_parameter("gl", 0.0 if b[1] < 2 else 0.45 if b[1] == 2 else 1.0); (wm.rim as StandardMaterial3D).albedo_color = Color(b[4])
func shine2(t: float) -> void:
	for m in dms: m.set_shader_parameter("gt", t)
	(wm.boot as ShaderMaterial).set_shader_parameter("gt", t)
static func nd_free() -> void: REST = []; PALM = []; HW = 0.1; SW = 0.2; T1 = 0.51; T2 = 0.11; data = {}; texs = {}; shp = {}; RB = []; RU = []
