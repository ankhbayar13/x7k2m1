shader_type spatial;
render_mode cull_disabled;
uniform sampler2D orn : filter_linear_mipmap, repeat_enable;
uniform float joy = 0.;
varying flat float code; varying flat vec3 dl; varying flat float rn;
void vertex(){
	code = COLOR.a; dl = INSTANCE_CUSTOM.rgb; rn = INSTANCE_CUSTOM.a; float r = rn * 6.28;
	VERTEX.y += max(0., sin(TIME * (5. + r) + r * 9.)) * .10 * joy; VERTEX.x += sin(TIME * 1.3 + r * 7.) * .02 * VERTEX.y;
}
void fragment(){
	vec3 c = COLOR.rgb; vec2 p = UV; float g = 0.; int k = int(code * 4. + .5); vec3 gold = vec3(.72, .42, .08);
	if (k == 1) { c *= dl * (.8 + .3 * texture(orn, p * 9.).b); vec2 a = vec2(0., 1.49), b = vec2(-.15, 1.40), e = vec2(-.185, 1.22); vec2 q = p - a; vec2 r = b - a; float d1 = length(q - r * clamp(dot(q, r) / dot(r, r), 0., 1.)); q = p - b; r = e - b; float d2 = length(q - r * clamp(dot(q, r) / dot(r, r), 0., 1.)); g = max(smoothstep(0., .006, p.y - 1.485), (1. - smoothstep(.013, .02, min(d1, d2))) * step(0., UV2.x) * step(UV2.y, .01)); g = max(g, smoothstep(.915, .92, UV2.y) * step(UV2.y, 1.2)); }
	else if (k == 2) { c *= dl * (.8 + .3 * texture(orn, p * 9.).b); g = max(1. - smoothstep(.435, .440, p.y), 1. - smoothstep(.008, .010, abs(p.y - .465))); }
	else if (k == 3) { vec3 h[5] = vec3[](vec3(.02,.09,.40), vec3(.36,.02,.03), vec3(.03,.18,.07), vec3(.16,.05,.02), vec3(.02,.02,.03)); c = h[int(rn * 4.99)]; float a = fract(p.x * 4. + .5); g = max(1. - smoothstep(.030, .045, abs(a - .5) * mix(.55, .14, p.y) * 2.), 1. - smoothstep(.012, .018, abs(p.y - .30))); }
	else if (k == 4) c *= mix(1.05, .68, fract(rn * 7.3));
	c = mix(c, gold * COLOR.rgb, g); if (!FRONT_FACING) c *= .4; ALBEDO = c; ROUGHNESS = .6; SPECULAR = .3;
}
