shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;
uniform vec3 b : source_color; uniform vec3 l : source_color; uniform vec3 p : source_color; uniform vec3 z : source_color; uniform vec3 h : source_color; uniform vec3 f : source_color;
uniform float leg = 1.; uniform float dap = 0.;
varying vec3 vc; varying float hr;
void vertex(){
	float t = floor(UV.x + .5); vec4 c = COLOR;
	if (t < .5) { vec3 o = mix(b, l, c.r); o *= 1. - .32 * dap * UV.y; o = mix(o, p, c.g * leg); o = mix(o, z, c.b); vc = o * c.a * 1.2; }
	else if (t < 1.5) vc = h * c.r * 2.5;
	else if (t < 2.5) vc = f;
	else vc = c.rgb;
	hr = t < .5 ? 1. : 0.;
}
void fragment(){
	ALBEDO = vc; ROUGHNESS = mix(.8, .55, hr); SPECULAR = .3;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
