// Газар: өвс, шороо, хад гурвыг шуугианаар (holilt.png) холино. Өндрөөр нь холихоор хайрга, өвс ирмэгээрээ цухуйна
shader_type spatial;
#define WRAP .05
#define MATTE
#include "gerel.gdshaderinc"
uniform sampler2D mask : filter_linear_mipmap, repeat_disable;
uniform sampler2D a0 : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D a1 : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D a2 : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D n0 : hint_normal, filter_linear_mipmap; uniform sampler2D n1 : hint_normal, filter_linear_mipmap; uniform sampler2D n2 : hint_normal, filter_linear_mipmap;
uniform vec3 tile = vec3(2.6, 3.4, 2.1); uniform vec3 far_col : source_color = vec3(.70, .58, .36);
varying vec3 wp;
void vertex(){ wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; TANGENT = vec3(1., 0., 0.); BINORMAL = vec3(0., 0., -1.); }
void fragment(){
	cl = cloud_at(wp.xz); vec4 m = texture(mask, UV); float edge = smoothstep(17., 24., length(wp.xz)); m.rg *= 1. - edge; m.a = mix(m.a, 1., edge); m.b = mix(m.b, .5, edge);
	vec4 g = texture(a0, wp.xz / tile.x); vec4 d = texture(a1, wp.xz / tile.y); vec4 r = texture(a2, wp.xz / tile.z);
	vec3 w = vec3(1. - max(m.r, m.g), m.r, m.g * 1.05); vec3 h = vec3(g.a, d.a * .8 + .1, r.a) * .55 + w * 1.25; h *= step(.02, w); float top = max(h.x, max(h.y, h.z)) - .30; vec3 k = max(h - top, 0.); k /= k.x + k.y + k.z;
	vec3 tint = mix(vec3(.86, .98, .70), vec3(1.26, 1.06, .80), smoothstep(.40, .74, m.b));   // ногоондуу, шарласан хэсэг ээлжилнэ
	g.rgb = mix(vec3(dot(g.rgb, vec3(.33))), g.rgb, .82); vec3 c = g.rgb * tint * k.x + d.rgb * k.y + r.rgb * k.z; float dist = length(VERTEX);
	ALBEDO = mix(c, far_col, smoothstep(24., 78., dist) * .95) * (.55 + .45 * m.a); ROUGHNESS = .92; SPECULAR = .2; AO = m.a; AO_LIGHT_AFFECT = .35;
	if (detail > .5) { vec3 n = texture(n0, wp.xz / tile.x).rgb * k.x + texture(n1, wp.xz / tile.y).rgb * k.y + texture(n2, wp.xz / tile.z).rgb * k.z; NORMAL_MAP = n; NORMAL_MAP_DEPTH = 1. - smoothstep(6., 26., dist); }
}
