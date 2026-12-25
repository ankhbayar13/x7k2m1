shader_type spatial;
render_mode specular_disabled;
uniform sampler2D nz : repeat_enable, filter_linear_mipmap;
uniform float len = 900.;
void fragment(){
	vec2 q = UV; float d = abs(q.x);   // UV: зах руу хэдэн метр, урагш хэдэн метр
	float a = texture(nz, q * .013).r, c = texture(nz, q * .11).r, e = texture(nz, q * .53).r;
	vec3 g = mix(vec3(.150,.190,.045), vec3(.33,.30,.095), smoothstep(.35,.68, a)); g *= .68 + .42 * c + .25 * e;
	float w = 6.3 + (c - .5) * 3.2 + (e - .5) * 1.6; float k = 1. - smoothstep(w - .9, w + .9, d);
	float rut = texture(nz, vec2(q.x * .30, q.y * .018)).r;
	vec3 t = mix(vec3(.30,.205,.115), vec3(.47,.345,.205), smoothstep(.3,.7, rut)); t *= .74 + .5 * e;
	float hoof = smoothstep(.55,.75, texture(nz, q * vec2(1.7,1.1) + .37).r); t *= 1. - .16 * hoof; t *= .86 + .28 * c;
	vec3 o = mix(g, t, k);
	float ln = max(step(abs(q.y), .16), step(abs(q.y - len), .22)) * step(d, 7.2); o = mix(o, vec3(.86), ln * (.55 + .4 * e));
	ALBEDO = o; ROUGHNESS = 1.;
}
