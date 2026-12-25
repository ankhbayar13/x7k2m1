shader_type spatial;
render_mode cull_disabled;
// цэнхэр хадаг: хоёр үзүүр нь салхинд намирна
uniform vec3 root = vec3(0.); uniform float wind = 0.; uniform float ph = 0.;
varying vec2 u;
vec3 at(float t, float k){
	float w = ph * 7. + k * 1.9; vec3 d = normalize(mix(vec3(-.10 - .10 * k, -1., -.10), vec3(-.22 + .30 * k, -.34 - .16 * k, -1.), wind)); float a = t * t * (.30 + .70 * wind);
	return root + vec3(k * .02, 0., k * .012) + d * t * (.74 - .14 * k) + vec3(sin(w - t * 5.5) * .085 * a, cos(w * .9 - t * 6.5) * .10 * a - t * t * .05, sin(w * .8 - t * 5.) * .05 * a) + vec3(k * .10, -k * .05, 0.) * smoothstep(0., .4, t);
}
void vertex(){
	float t = UV.x, k = UV2.x; u = vec2(t, UV.y); vec3 p = at(t, k); vec3 g = normalize(at(t + .02, k) - p); float tw = .5 + k * .7 + sin(ph * 4. - t * 4. + k) * .45 * t;
	vec3 s = normalize(cross(g, vec3(sin(tw), .25, cos(tw)))); float hw = mix(.014, .046, smoothstep(0., .22, t));
	VERTEX = p + s * (UV.y - .5) * 2. * hw; NORMAL = normalize(cross(g, s));
}
void fragment(){
	float e = abs(u.y - .5) * 2.; vec2 q = vec2(u.x * 11., (u.y - .5) * 1.6); vec2 f = vec2(fract(q.x) - .5, q.y); float r = length(f); float o = smoothstep(.05, .0, abs(r - .30)) + smoothstep(.12, .07, abs(f.x) + abs(f.y));
	vec3 c = mix(vec3(.055, .33, .78), vec3(.30, .66, .96), clamp(o, 0., 1.) * .55); c = mix(c, vec3(.42, .74, .98), smoothstep(.80, .92, e) * .6);
	if (u.x > .93 && fract(u.y * 9.) > .62) discard;
	ALBEDO = c; ROUGHNESS = .38; SPECULAR = .5; EMISSION = c * .10; if (!FRONT_FACING) NORMAL = -NORMAL;
}
