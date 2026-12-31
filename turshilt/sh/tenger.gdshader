// Тэнгэр: HDRI нь гэрэл, тусгалд үргэлж; нарийн зураг нь камерт орсон үед л зурагдана
shader_type sky;
uniform sampler2D hdri : filter_linear, repeat_enable; uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_enable; uniform float gain = 1.; uniform float turn = 0.;
void sky(){
	vec2 u = vec2(atan(EYEDIR.x, -EYEDIR.z) / TAU + .5 - turn, acos(clamp(EYEDIR.y, -1., 1.)) / PI);
	if (AT_CUBEMAP_PASS) COLOR = textureLod(hdri, u, 0.).rgb * gain;
	else { vec3 c = textureLod(pic, vec2(u.x, clamp(u.y * 2., .001, .999)), 0.).rgb; COLOR = c * (1. + .35 * dot(c, vec3(.33)) ); }
}
