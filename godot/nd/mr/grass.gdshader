shader_type spatial;
render_mode cull_disabled, specular_disabled, shadows_disabled;
varying vec3 c;
void vertex(){
	float t = UV.y; vec3 w = (MODEL_MATRIX * vec4(0.,0.,0.,1.)).xyz;
	VERTEX.x += sin(TIME * 2.4 + w.x * .35 + w.z * .22) * .10 * t * t;
	c = COLOR.rgb * mix(.55, 1.25, t); NORMAL = vec3(0.,1.,0.);
}
void fragment(){ ALBEDO = c; ROUGHNESS = 1.; NORMAL = normalize((VIEW_MATRIX * vec4(0.,1.,0.,0.)).xyz); }
