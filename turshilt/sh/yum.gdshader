// Чулуу (COLOR.r AO, COLOR.g дээрх хөвд), мод биш эд зүйлс
shader_type spatial;
#include "gerel.gdshaderinc"
uniform sampler2D alb : source_color, filter_linear_mipmap_anisotropic; uniform sampler2D nrm : hint_normal, filter_linear_mipmap; uniform vec3 moss : source_color = vec3(.50, .46, .24); uniform float painted = 0.;
void vertex(){ cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz); }
void fragment(){
	vec4 t = texture(alb, UV); vec3 c = mix(t.rgb, moss * (.5 + t.a), smoothstep(.55, .95, COLOR.g + (t.a - .5) * .7) * .75);
	ALBEDO = c * (.6 + .4 * COLOR.r); AO = COLOR.r; AO_LIGHT_AFFECT = .3; ROUGHNESS = .86 - t.a * .16; SPECULAR = .35; if (detail > .5) { NORMAL_MAP = texture(nrm, UV).rgb; NORMAL_MAP_DEPTH = 1.1; }
}
