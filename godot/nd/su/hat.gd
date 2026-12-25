# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
const Body = preload("res://nd/su/body.gd")
var tail: ShaderMaterial; var badge: StandardMaterial3D; var mix:= 1.0; var tgt:= Vector3.ZERO; var vel:= Vector3.ZERO; var last:= Vector3.ZERO
func setup(c: Color) -> void:
	var b:= FileAccess.get_file_as_bytes(NDG.at("su", "hat")); var hl:= b.decode_u32(0); var d: Dictionary = JSON.parse_string(b.slice(4, 4 + hl).get_string_from_utf8())
	for p in d.parts:
		var o: int = 4 + hl + int(p.o); var nv:= int(p.v); var a:= []; a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12; a[Mesh.ARRAY_NORMAL] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12
		a[Mesh.ARRAY_TEX_UV] = b.slice(o, o + nv * 8).to_vector2_array(); o += nv * 8; a[Mesh.ARRAY_INDEX] = b.slice(o, o + int(p.t) * 12).to_int32_array()
		var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var mi:= MeshInstance3D.new(); mi.mesh = m; mi.name = p.n; add_child(mi)
		var s:= StandardMaterial3D.new(); s.cull_mode = BaseMaterial3D.CULL_DISABLED
		match p.n:
			"crown":
				var q:= ShaderMaterial.new(); q.shader = Shader.new(); q.shader.code = "shader_type spatial; render_mode cull_disabled; uniform vec3 base; uniform sampler2D orn: filter_linear_mipmap, repeat_enable;\nvoid fragment(){ vec2 u=UV; vec3 g=vec3(.80,.52,.13); float a=fract(u.x*4.+.5); float seam=1.-smoothstep(.030,.045,abs(a-.5)*mix(.55,.14,u.y)*2.); float pt=texture(orn,vec2(a,.12+(1.-u.y)*.9)).g*step(.10,u.y)*step(u.y,.95);\n float band=1.-smoothstep(.012,.018,abs(u.y-.30)); vec3 c=mix(base*(.75+.4*texture(orn,u*vec2(9.,5.)).b),g,clamp(max(max(seam,pt*.9),band),0.,1.)); ALBEDO=c; ROUGHNESS=.42; SPECULAR=.5; RIM=.3; }"
				var l:= c.srgb_to_linear(); q.set_shader_parameter("base", Vector3(l.r, l.g, l.b)); q.set_shader_parameter("orn", Body.tx("orn")); mi.material_override = q; continue
			"brim": s.albedo_color = Color(0.035, 0.03, 0.035); s.roughness = 0.95; s.rim_enabled = true; s.rim = 0.7; s.rim_tint = 0.2
			"trim", "spire": s.albedo_color = Color(0.92, 0.7, 0.28); s.roughness = 0.32; s.metallic = 0.35
			"knot": s.albedo_color = Color(0.72, 0.05, 0.05); s.roughness = 0.5
			"tail":
				tail = ShaderMaterial.new(); tail.shader = Shader.new(); tail.shader.code = "shader_type spatial; render_mode cull_disabled; uniform float n=3.; uniform vec3 push; uniform float tm;\nvoid vertex(){ float k=UV.y>1.5?UV.y-2.:UV.y; float w=k*k; VERTEX+=push*w; VERTEX.z+=sin(k*7.-tm*5.+(UV.y>1.5?1.3:0.))*.022*k; VERTEX.x+=sin(k*4.-tm*3.1)*.012*k; }\nvoid fragment(){ float k=UV.y>1.5?UV.y-2.:UV.y; vec3 c=vec3(.52,.015,.018); float g=0.; for(int i=0;i<6;i++){ if(float(i)<n) g=max(g,1.-smoothstep(.013,.017,abs(k-(.90-float(i)*.075)))); } float e=step(.5,abs(UV.x-.5)*2.-.40); g=max(g,step(.90,abs(UV.x-.5)*2.)*.8); ALBEDO=mix(c,vec3(.86,.58,.10),g); ROUGHNESS=.45; RIM=.25; }"
				mi.material_override = tail; continue
			"badge": badge = s; s.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; s.alpha_scissor_threshold = 0.4; s.albedo_texture = Body.tx("wrb"); s.uv1_scale = Vector3(0.25, 0.25, 1); s.roughness = 0.35; s.metallic = 0.0; s.emission_enabled = true; s.emission_texture = s.albedo_texture; s.emission = Color.BLACK; s.emission_operator = BaseMaterial3D.EMISSION_OP_ADD; s.emission_energy_multiplier = 0.7
		mi.material_override = s
func rank(r: int) -> void:
	get_node("badge").visible = r >= 0; tail.set_shader_parameter("n", float(stripes(r)))
	if r >= 0: badge.uv1_offset = Vector3((r % 4) * 0.25, (r / 4) * 0.25, 0)
static func stripes(r: int) -> int: return 0 if r < 0 else [1, 2, 1, 2, 3, 4, 4, 4, 1, 2, 3, 4, 5, 6, 6, 6][r]
func follow(t: Transform3D) -> void:
	var o:= Vector3(0, 1.765, 0.06); var q:= t.basis.get_rotation_quaternion(); var fz:= q * Vector3(0, 0, 1); var up:= Quaternion(Vector3.UP, atan2(fz.x, fz.z)); var bs:= Basis(up.slerp(q, mix)).scaled(Vector3.ONE * t.basis.get_scale().x); transform = Transform3D(bs, tgt.lerp(t * o, mix) - bs * o)
	var h:= global_transform * Vector3(0, 1.75, 0); if last != Vector3.ZERO: vel = vel.lerp((h - last) * 60.0, 0.12)
	last = h; var g:= global_transform.basis.inverse() * (Vector3.DOWN * 0.0 - vel * 0.1); tail.set_shader_parameter("push", g.limit_length(0.16)); tail.set_shader_parameter("tm", Time.get_ticks_msec() * 0.001)
