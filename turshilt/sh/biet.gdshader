// Дүр, мангас: өнгө + normal + (AO, roughness, metal). Зургийг tools/gadarguu.py бэлдсэн
shader_type spatial;
#define WRAP .22
#include "gerel.gdshaderinc"
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm : hint_normal, filter_linear_mipmap;
uniform sampler2D orm : filter_linear_mipmap;
uniform float flash = 0.; uniform float gone = 0.; uniform float glow_vc = 0.; uniform float bump = 1.;
varying float eye;
void vertex(){ cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz); eye = COLOR.a * glow_vc; }
void fragment(){
	if (gone > 0. && fract(52.98 * fract(dot(floor(FRAGCOORD.xy), vec2(.0671, .00583)))) < gone) discard;
	vec3 o = texture(orm, UV).rgb; vec3 c = texture(alb, UV).rgb;
	ALBEDO = c; AO = o.r; AO_LIGHT_AFFECT = .25; ROUGHNESS = o.g; METALLIC = o.b * .85;
	if (detail > .5) { NORMAL_MAP = texture(nrm, UV).rgb; NORMAL_MAP_DEPTH = bump; }
	EMISSION = c * eye * 1.4 + vec3(1., .72, .42) * flash * .8;
}
