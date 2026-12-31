// Бүх гадаргуу нэг гэрлээр: нэг нар, зөөлөн шилжилт, газар дээгүүр нүүх үүлний сүүдэр.
global uniform sampler2D cloud_tex : repeat_enable, filter_linear;
global uniform vec4 cloud;      // xy: шилжилт, z: 1/хэмжээ, w: сүүдрийн хүч
global uniform float detail;    // 1: normal map-тай, 0: Бага түвшин
varying float cl;
float cloud_at(vec2 p){ return 1. - cloud.w * textureLod(cloud_tex, p * cloud.z + cloud.xy, 0.).r; }
#ifndef WRAP
#define WRAP .12
#endif
#ifndef GLOW
#define GLOW vec3(1.)
#endif
void light(){
	float nl = dot(NORMAL, LIGHT); float d = clamp((nl + WRAP) / (1. + WRAP), 0., 1.); float at = ATTENUATION * cl;
	vec3 tone = mix(GLOW, vec3(1.), smoothstep(.0, .45, d));                 // арьс: гэрэл сүүдрийн зааг дулаан
	DIFFUSE_LIGHT += LIGHT_COLOR * (at * d / PI) * tone;
	#ifndef MATTE
	if (nl > 0.) {
		vec3 h = normalize(LIGHT + VIEW); float nh = max(dot(NORMAL, h), 0.); float nv = max(dot(NORMAL, VIEW), 1e-3); float lh = max(dot(LIGHT, h), 0.);
		float a = max(ROUGHNESS * ROUGHNESS, .01); float a2 = a * a; float q = nh * nh * (a2 - 1.) + 1.; float D = a2 / (PI * q * q); float k = a * .5; float G = .25 / ((nl * (1. - k) + k) * (nv * (1. - k) + k));
		vec3 f0 = mix(vec3(.04), ALBEDO, METALLIC); vec3 F = f0 + (1. - f0) * pow(1. - lh, 5.);
		SPECULAR_LIGHT += min(D * G, 12.) * F * LIGHT_COLOR * at * nl;
	}
	#endif
}
