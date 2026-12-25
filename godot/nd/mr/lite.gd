# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends "res://nd/mr/body.gd"
static var LM: ArrayMesh = null
var lm: ShaderMaterial
const LSH:= "shader_type spatial; render_mode cull_disabled; uniform vec3 deel; uniform vec3 hatc; uniform vec3 tone; uniform sampler2D orn: filter_linear_mipmap, repeat_enable;\nvarying flat float code; void vertex(){ code=COLOR.a; }\nvoid fragment(){ vec3 c=COLOR.rgb; vec2 p=UV; float g=0.; int k=int(code*4.+.5); ROUGHNESS=.55; RIM=.2; RIM_TINT=.7; vec3 gold=vec3(.72,.42,.08); if(k==1 && UV2.y>1.02) discard;\n if(k==1){ c*=deel*(.8+.3*texture(orn,p*9.).b); float cuff=UV2.y; float f=step(.0,UV2.x); float col=smoothstep(.0,.006,p.y-1.485); vec2 a=vec2(.0,1.49),b=vec2(-.15,1.40),e=vec2(-.185,1.22); vec2 q=p-a; vec2 r=b-a; float d1=length(q-r*clamp(dot(q,r)/dot(r,r),0.,1.)); q=p-b; r=e-b; float d2=length(q-r*clamp(dot(q,r)/dot(r,r),0.,1.)); g=max(col,(1.-smoothstep(.013,.018,min(d1,d2)))*f*step(cuff,.01)); g=max(g,smoothstep(.915,.92,cuff)*step(cuff,1.2)); }\n else if(k==2){ c*=deel*(.8+.3*texture(orn,p*9.).b); g=max(1.-smoothstep(.435,.440,p.y),1.-smoothstep(.008,.010,abs(p.y-.465))); }\n else if(k==3){ c=hatc; float a=fract(p.x*4.+.5); g=max(1.-smoothstep(.030,.045,abs(a-.5)*mix(.55,.14,p.y)*2.),1.-smoothstep(.012,.018,abs(p.y-.30))); }\n else if(k==4) c*=tone;\n c=mix(c,gold*COLOR.rgb,g); if(!FRONT_FACING) c*=.4; ALBEDO=c; }"
func setup(c: Dictionary) -> void:
	load_data()
	for bn in data.bones: add_bone(bn)
	j.assign(REST); inv.clear()
	for x in _frames(true): inv.append(x.affine_inverse())
	var skin:= Skin.new()
	for i in inv.size(): skin.add_bind(i, inv[i])
	if LM == null:
		var b:= FileAccess.get_file_as_bytes(NDG.at("mr", "lite")); var nv:= b.decode_u32(0); var nt:= b.decode_u32(4); var o:= 8; var a:= []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
		a[Mesh.ARRAY_NORMAL] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
		a[Mesh.ARRAY_COLOR] = b.slice(o, o + nv * 16).to_color_array(); o += nv * 16
		a[Mesh.ARRAY_TEX_UV] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
		a[Mesh.ARRAY_TEX_UV2] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8
		a[Mesh.ARRAY_BONES] = b.slice(o, o + nv * 16).to_int32_array(); o += nv * 16
		a[Mesh.ARRAY_WEIGHTS] = b.slice(o, o + nv * 16).to_float32_array(); o += nv * 16
		a[Mesh.ARRAY_INDEX] = b.slice(o, o + nt * 12).to_int32_array()
		LM = ArrayMesh.new(); LM.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	var mi:= MeshInstance3D.new(); mi.mesh = LM; mi.skin = skin; mi.skeleton = NodePath(".."); lm = ShaderMaterial.new(); lm.shader = lsh(); lm.set_shader_parameter("orn", tx("orn")); mi.material_override = lm
	mi.name = "m"; add_child(mi); box(Vector3.ZERO, 15.0); paint(c); pose()
static var _s: Shader = null
static func lsh() -> Shader:
	if _s == null: _s = Shader.new(); _s.code = LSH
	return _s
func paint(c: Dictionary) -> void:
	for q in [["deel", c.deel], ["hatc", c.hat]]: var l:= (q[1] as Color).srgb_to_linear(); lm.set_shader_parameter(q[0], Vector3(l.r, l.g, l.b))
	var t: Color = TONE[int(c.tone)]; lm.set_shader_parameter("tone", Vector3(t.r, t.g, t.b)); sc = c.get("sc", 1.0); bulk = c.get("bulk", 1.0)
func box(o: Vector3, r: float) -> void: (get_node("m") as MeshInstance3D).custom_aabb = AABB(o + Vector3(-r, -1, -r), Vector3(r * 2.0, 4, r * 2.0))
static func nd_free() -> void: LM = null; _s = null
