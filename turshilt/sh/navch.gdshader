// Шинэс: мөчир нь тунгалаг хавтгай, COLOR: r гэрэлтэлт, g 1 навч / 0 иш, b савлах, a AO
shader_type spatial;
render_mode cull_disabled;
#define WRAP .5
#define MATTE
#include "gerel.gdshaderinc"
uniform sampler2D alb : source_color, filter_linear_mipmap;
varying float hue;
void vertex(){ hue = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.7, 31.1))) * 437.5); vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; cl = cloud_at(w.xz); float s = sin(TIME * 1.3 + w.x + w.z * .7) + .5 * sin(TIME * 2.9 + w.y * 2.); VERTEX += vec3(.8, .25, .3) * s * .022 * COLOR.b; }
void fragment(){ vec4 t = texture(alb, UV); vec3 fn = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); float thin = smoothstep(.10, .32, abs(dot(fn, VIEW))); ALPHA = mix(1., min(t.a * 1.25, 1.) * thin, COLOR.g);   // ирмэгээрээ харсан мөчир зурагдахгүй
	 ALPHA_SCISSOR_THRESHOLD = .42; ALBEDO = t.rgb * mix(vec3(1.), mix(vec3(.88, .70, .48), vec3(.80, .84, .50), hue) * (.22 + .82 * COLOR.r * COLOR.r), COLOR.g); ROUGHNESS = .9; SPECULAR = .1; AO = COLOR.a * mix(1., COLOR.r, COLOR.g); }
