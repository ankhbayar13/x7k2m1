// Хүн дүрүүд: өнгө + normal + (AO, roughness, metal). Зургийг pc/tools/dur.py бэлдсэн. dye: баатрын дээл, glow_: үзэгдлийн гэрэлтэлт
shader_type spatial;
#define WRAP .22
#include "res://pc/sh/gerel.gdshaderinc"
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D nrm : hint_normal, filter_linear_mipmap; uniform sampler2D orm : filter_linear_mipmap;
uniform float dye = 0.; uniform float glow_ = 0.; uniform float bump = 1.; uniform float dark = 0.; uniform float gild = 1.; global uniform float fill;   // gild: шар хээ нь алт (Жангар, Хонгор) уу, эсвэл даавуу, арьс уу
void vertex(){ cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz); }
void fragment(){
	vec3 o = texture(orm, UV).rgb; vec3 c = texture(alb, UV).rgb;
	if (dye > 0.){ vec3 s = pow(c, vec3(.4545)); float bl = smoothstep(.0, .06, s.b - max(s.r, s.g * .92)) * smoothstep(.40, .60, (s.b - s.r) / max(s.b, .01)); float yl = smoothstep(.05, .2, min(s.r, s.g) - s.b * 1.5); float lu = dot(s, vec3(.3, .45, .55)); s = mix(s, vec3(1.9, .20, .16) * lu + vec3(.02, .0, .01), bl * dye); s = mix(s, s * vec3(1.25, 1.12, .8), yl * dye); c = pow(max(s, vec3(0.)), vec3(2.2)); }
	ALBEDO = c; AO = o.r; AO_LIGHT_AFFECT = .25; ROUGHNESS = mix(max(o.g, .74 * step(.3, o.b)), o.g, gild); METALLIC = o.b * .85 * gild;
	if (detail > .5) { NORMAL_MAP = texture(nrm, UV).rgb; NORMAL_MAP_DEPTH = bump; }
	EMISSION = vec3(1., .5, .12) * glow_ * (.10 + .95 * pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 1.6)) + c * fill;
}
