# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
func setup(c: Color) -> void:
	var b:= FileAccess.get_file_as_bytes(NDG.at("mr", "hat")); var n:= b.decode_u32(0); var d: Dictionary = JSON.parse_string(b.slice(4, 4 + n).get_string_from_utf8()); var l:= c.srgb_to_linear()
	var col:={"crown": c, "brim": Color(0.055, 0.045, 0.05), "trim": Color(0.86, 0.62, 0.22), "spire": Color(0.86, 0.62, 0.22), "knot": Color(0.68, 0.08, 0.08)}
	for p in d.parts:
		if not col.has(p.n): continue
		var o: int = 4 + n + int(p.o); var v:= int(p.v); var a:= []; a.resize(Mesh.ARRAY_MAX); a[0] = b.slice(o, o + v * 12).to_vector3_array(); a[1] = b.slice(o + v * 12, o + v * 24).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = b.slice(o + v * 24, o + v * 32).to_vector2_array(); a[Mesh.ARRAY_INDEX] = b.slice(o + v * 32, o + v * 32 + int(p.t) * 12).to_int32_array()
		var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var i:= MeshInstance3D.new(); i.mesh = m; add_child(i)
		if p.n == "crown":
			var s:= ShaderMaterial.new(); s.shader = Shader.new(); s.shader.code = "shader_type spatial; render_mode cull_disabled; uniform vec3 c; void fragment(){ vec2 p=UV; float a=fract(p.x*4.+.5); float g=max(1.-smoothstep(.030,.045,abs(a-.5)*mix(.55,.14,p.y)*2.),1.-smoothstep(.012,.018,abs(p.y-.30))); ALBEDO=mix(c,vec3(.72,.42,.08),g); ROUGHNESS=.5; RIM=.2; }"; s.set_shader_parameter("c", Vector3(l.r, l.g, l.b)); i.material_override = s
		else: var s:= StandardMaterial3D.new(); s.albedo_color = col[p.n]; s.roughness = 0.75 if p.n == "brim" else 0.4; s.cull_mode = BaseMaterial3D.CULL_DISABLED; i.material_override = s
func follow(t: Transform3D) -> void: transform = t
