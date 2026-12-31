// Харагдах тэнгэр: камераа дагасан бөмбөгөр. mist: ойн гүн, хавцалд тухайн газрын өнгөөр бүрхэнэ
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_enable; uniform float turn = 0.; uniform vec4 mist = vec4(0.); varying vec3 dir;
void vertex(){ dir = VERTEX; POSITION = PROJECTION_MATRIX * vec4((VIEW_MATRIX * vec4(CAMERA_POSITION_WORLD + VERTEX, 1.)).xyz, 1.); }
void fragment(){ vec3 e = normalize(dir); vec2 u = vec2(atan(e.x, -e.z) / TAU + .5 - turn, clamp(acos(clamp(e.y, -1., 1.)) / PI * 2., .001, .999));
	vec3 c = textureLod(pic, u, 0.).rgb; c *= 1. + .35 * dot(c, vec3(.33)); float lu = dot(c, vec3(.33)); ALBEDO = mix(c, mist.rgb * (.75 + .7 * lu), mist.a * mix(1., .82, smoothstep(.0, .5, e.y))); ALPHA = 1.; }
