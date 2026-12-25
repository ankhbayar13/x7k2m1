shader_type spatial;
render_mode cull_disabled;
uniform vec3 cs : source_color; uniform vec3 cp : source_color; uniform vec3 ct : source_color; uniform vec3 cb : source_color; uniform float num = 0.;
uniform vec3 pc : source_color = vec3(1.); uniform sampler2D pt : filter_linear_mipmap, repeat_enable; uniform sampler2D em : filter_linear_mipmap, repeat_enable; uniform int pat = 0; uniform float gl = 0.; uniform float gt = 0.;
varying vec3 vc; varying vec3 rp; varying float cloth;
float pk(vec2 u) { if (pat == 4) return texture(em, u * .5).g; vec3 t = texture(pt, u).rgb; return pat == 1 ? t.r : (pat == 2 ? t.g : t.b); }
void vertex(){
	float t = floor(UV.x + .5); cloth = 0.; rp = vec3(UV2, (COLOR.r - .5) * .7);
	if (t > 4.5) { vc = vec3(.52, .008, .008); if (abs(UV.y - num) > .4) VERTEX = vec3(0.); }
	else if (t > 3.5) { vc = cb * UV.y; cloth = .5; } else if (t > 2.5) { vc = ct * UV.y; cloth = 1.; } else if (t > 1.5) { vc = cp * UV.y; cloth = 1.; } else if (t > .5) { vc = cs * UV.y; cloth = 1.; }
	else vc = COLOR.rgb;
}
void fragment(){
	vec3 c = vc; float o = 0.;
	if (pat > 0 && cloth > .75) { float sz = pat == 1 ? 11. : (pat == 2 ? 7. : 7.5); vec3 fn = normalize(cross(dFdx(rp), dFdy(rp)) + 1e-9); float wx = smoothstep(.55, .80, abs(fn.x)); o = mix(pk(vec2(rp.x, -rp.y) * sz), pk(vec2(rp.z, -rp.y) * sz), wx) * .92; }
	c = mix(c, pc, o); ALBEDO = c; ROUGHNESS = mix(.62, .38, o * step(.01, gl)); SPECULAR = .35; float sw = smoothstep(.07, 0., abs(fract((rp.y * .8 + rp.x * .5) - gt * .20) - .5)); EMISSION = c * o * gl * (.15 + 1.0 * sw);
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
