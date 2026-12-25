# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends "res://nd/su/body.gd"
const Gear = preload("res://nd/su/gear.gd")
const SBody = preload("res://nd/su/sbody.gd")
static var LM: Array = []; static var FM: Array = []; static var _s: Shader = null
var lm: ShaderMaterial
const LSH:= "shader_type spatial; render_mode cull_disabled; uniform vec3 deel; uniform vec3 tc; uniform vec3 pc; uniform int pat=0; uniform int emb=0; uniform float gl=0.; uniform vec3 hatc; uniform vec3 tone: source_color; uniform int hs=1; uniform int bs=0; uniform float bw=.5;\nuniform vec3 lea: source_color; uniform vec3 bo: source_color; uniform vec3 pip: source_color; uniform sampler2D orn: filter_linear_mipmap, repeat_enable; uniform sampler2D pt: filter_linear_mipmap, repeat_enable; uniform sampler2D em: filter_linear_mipmap, repeat_enable; uniform sampler2D sk: source_color, filter_linear_mipmap; uniform sampler2D hm: filter_linear_mipmap; uniform sampler2D gu: filter_linear_mipmap, repeat_enable;\nvarying flat float code; void vertex(){ code=COLOR.a; }\nfloat pk(vec2 u){ if(pat==4) return texture(em,u*.5).g; vec3 t=texture(pt,u).rgb; return pat==1?t.r:pat==2?t.g:t.b; }\nfloat rd(vec2 q,vec2 c,float r){ vec2 u=(q-c)/r; if(max(abs(u.x),abs(u.y))>1.) return 0.; vec3 t=textureLod(em,u*vec2(.5,-.5)+.5,max(0.,log2(length(fwidth(q))/r*256.)-.6)).rgb; return emb==1?t.r:t.b; }\nvoid fragment(){ vec3 c=COLOR.rgb; vec2 p=UV; float g=0.; int k=int(code*8.+.5); ROUGHNESS=.55; RIM=.2; RIM_TINT=.7; vec3 gold=vec3(.72,.42,.08); if(k==1 && UV2.y>1.02) discard;\n if(k==1 || k==2){ vec3 ao=c; vec3 rp=vec3(UV,UV2.x); c=deel*(.8+.3*texture(orn,p*9.).b); float ks=0.,kn=0.;\n  if(k==1){ /*CUT*/ /*KNOT*/ } else g=max(1.-smoothstep(.435,.440,p.y),1.-smoothstep(.008,.010,abs(p.y-.465)));\n  float ot=0.; if(pat>0){ float sz=pat==1?8.:pat==2?4.6:pat==3?5.:5.2; vec3 fn=normalize(cross(dFdx(rp),dFdy(rp))+1e-9); float wx=smoothstep(.55,.80,abs(fn.x)); ot=mix(pk(vec2(rp.x,-rp.y)*sz),pk(vec2(rp.z,-rp.y)*sz),wx)*(emb>0?.28:.92); }\n  if(emb>0){ float o=0.; float cl=1.; if(k==1){ if(UV2.y<.01){ vec2 q=vec2(rp.x*(rp.z>.035?1.:-1.),rp.y); o=rd(q,vec2(.0,1.30),.125); cl=step(length(q-vec2(.0,1.30)),.125); } else cl=0.; } else { float a=atan(rp.x,rp.z-.03); float s=floor(a/1.0472+.5)*1.0472; vec2 q=vec2(rp.x*cos(s)-(rp.z-.03)*sin(s),rp.y); o=rd(q,vec2(.0,.72),.125); cl=step(length(q-vec2(.0,.72)),.125); } ot=mix(ot,o,cl); c=mix(c,deel*.62,cl); if(cl>.5) g*=.0; }\n  c=mix(c,pc*(.8+.35*texture(orn,p*22.).b),ot*(1.-g)); c=mix(c,tc*(.7+.5*texture(orn,p*22.).b),g); c=mix(mix(c,c*.25,ks),tc*1.5+.05,kn)*ao; EMISSION=c*max(ot,g)*gl*.22; }\n else if(k==3){ float a=fract(p.x*4.+.5); g=max(1.-smoothstep(.030,.045,abs(a-.5)*mix(.55,.14,p.y)*2.),1.-smoothstep(.012,.018,abs(p.y-.30))); c=mix(hatc,gold,g)*c; }\n else if(k==4){ vec3 s=texture(sk,UV).rgb*tone; vec2 u=(UV-vec2(0.005859375,0.01953125))/vec2(0.9941406,0.9746094); float in_=step(.002,u.x)*step(u.x,.998)*step(.002,u.y)*step(u.y,.998); u.x/=3.; vec3 a=texture(hm,u).rgb*in_; vec3 b=texture(hm,u+vec2(1./3.,0.)).rgb*in_; vec3 br=texture(hm,u+vec2(2./3.,0.)).rgb*in_; float bb=bw<.5?mix(br.r,br.g,bw*2.):mix(br.g,br.b,bw*2.-1.);\n  float h=hs==0?a.r*.30:hs==2?a.g:a.r; float q=bs==1?a.b*.55:bs==2?b.r+a.b*.10:bs==3?max(b.r,b.g)+a.b*.12:bs==4?max(b.r,max(b.g,b.b)):a.b*.10; h=clamp(max(max(h,q*.93),bb),0.,1.); c=mix(s,vec3(.012,.0095,.009),h)*c; RIM=.16*(1.-h); RIM_TINT=.8; }\n else if(k==5){ vec3 b=texture(gu,UV).rgb; float o=smoothstep(.50,.60,b.r)*smoothstep(.31,.40,b.g); float q=smoothstep(.0,.05,b.g-b.r)*(1.-o); float l=b.r/.42; l*=l; vec3 s=lea*clamp(l,.25,1.6); s=mix(s,pip*(.7+.3*l),q); s=mix(s,bo*(.55+.55*b.r),o); c*=s; }\n if(!FRONT_FACING) c*=.4; ALBEDO=c; }"
static func load_lite() -> void:
	if not LM.is_empty(): return
	var b:= FileAccess.get_file_as_bytes(NDG.at("su", "lite")); var nv:= b.decode_u32(0); var nt:= b.decode_u32(4); var o:= 8; var a:= []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
	a[Mesh.ARRAY_NORMAL] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
	a[Mesh.ARRAY_COLOR] = b.slice(o, o + nv * 16).to_color_array(); o += nv * 16
	a[Mesh.ARRAY_TEX_UV] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
	a[Mesh.ARRAY_TEX_UV2] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
	a[Mesh.ARRAY_BONES] = b.slice(o, o + nv * 16).to_int32_array(); o += nv * 16
	a[Mesh.ARRAY_WEIGHTS] = b.slice(o, o + nv * 16).to_float32_array(); o += nv * 16
	a[Mesh.ARRAY_INDEX] = b.slice(o, o + nt * 12).to_int32_array(); o += nt * 12; LM = a
	var m:= b.decode_u32(o); o += 4
	for i in m: var n:= b.decode_u32(o); o += 4; FM.append([b.slice(o, o + n * 4).to_int32_array(), b.slice(o + n * 4, o + n * 16).to_vector3_array(), b.slice(o + n * 16, o + n * 28).to_vector3_array()]); o += n * 28
	_s = Shader.new(); _s.code = LSH.replace("/*CUT*/", SBody.CUT).replace("/*KNOT*/", SBody.KNOT.replace("float kn=0.,ks=0.;", ""))
func setup(c: Dictionary) -> void:
	load_data(); load_lite()
	for bn in data.bones: add_bone(bn)
	j.assign(REST); inv.clear()
	for x in _frames(true): inv.append(x.affine_inverse())
	var skin:= Skin.new()
	for i in inv.size(): skin.add_bind(i, inv[i])
	var mi:= MeshInstance3D.new(); mi.skin = skin; mi.skeleton = NodePath(".."); lm = ShaderMaterial.new(); lm.shader = _s; mi.material_override = lm
	for q in [["orn", "orn"], ["pt", "pat"], ["em", "emb"], ["sk", "skin"], ["hm", "hairm"], ["gu", "gutal"]]: lm.set_shader_parameter(q[0], tx(q[1]))
	mi.name = "m"; add_child(mi); box(Vector3.ZERO, 15.0); paint(c); pose()
func paint(c: Dictionary) -> void:
	var d: Array = Gear.DL[c.deel]; var b: Array = Gear.GL[c.boot]; var h:= (c.hat as Color).srgb_to_linear()
	for q in [["deel", v3(d[2])], ["tc", v3(d[3])], ["pc", v3(d[4])], ["pat", d[5]], ["emb", d[6]], ["gl", 0.0 if d[1] < 2 else 0.45 if d[1] == 2 else 1.0], ["hatc", Vector3(h.r, h.g, h.b)], ["tone", TONE[int(c.tone)]], ["hs", c.hair], ["bs", c.beard], ["bw", c.bt], ["lea", Color(b[2])], ["bo", Color(b[3])], ["pip", Color(b[4])]]: lm.set_shader_parameter(q[0], q[1])
	sc = c.sc; bulk = c.bulk; var a:= LM.duplicate(); var P: PackedVector3Array = (LM[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate(); var N_: PackedVector3Array = (LM[Mesh.ARRAY_NORMAL] as PackedVector3Array).duplicate()
	var fl:= [] if int(c.face) == 0 else [[int(c.face) - 1, 1.0]]; var fx: Array = c.fx
	for i in fx.size(): if absf(fx[i]) > 0.02: fl.append([7 + i * 2 + (0 if fx[i] > 0.0 else 1), absf(fx[i]) * (0.62 if fx[i] < 0.0 and i in [2, 3] else 1.0)])
	for q in fl:
		var f: Array = FM[q[0]]; var w: float = q[1]; var ix: PackedInt32Array = f[0]; var dp: PackedVector3Array = f[1]; var dn: PackedVector3Array = f[2]
		for v in ix.size(): P[ix[v]] += dp[v] * w; N_[ix[v]] = (N_[ix[v]] + dn[v] * w).normalized()
	a[Mesh.ARRAY_VERTEX] = P; a[Mesh.ARRAY_NORMAL] = N_; var am:= ArrayMesh.new(); am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); (get_node("m") as MeshInstance3D).mesh = am
func box(o: Vector3, r: float) -> void: (get_node("m") as MeshInstance3D).custom_aabb = AABB(o + Vector3(-r, -1, -r), Vector3(r * 2.0, 4, r * 2.0))
static func nd_free() -> void: LM = []; FM = []; _s = null
