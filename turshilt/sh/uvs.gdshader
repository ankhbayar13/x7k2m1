// Өвсний сабаа: зураггүй, зөвхөн гурвалжин. Ёроолын өнгө нь газартайгаа нийлнэ
shader_type spatial;
render_mode cull_disabled, skip_vertex_transform;
#define WRAP .55
#define MATTE
#include "gerel.gdshaderinc"
uniform float reach = 16.; uniform vec4 feet[2];      // хөл, хөлөөр гишгэхэд дарагдана
void vertex(){
	vec4 cu = INSTANCE_CUSTOM; vec3 at = MODEL_MATRIX[3].xyz; float h = UV.y; float n = sin(TIME * 1.7 + at.x * .9 + at.z * .6) * .6 + sin(TIME * 3.9 + at.x * 2.3 - at.z * 1.7) * .25 + .5;
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; float ht = length(MODEL_MATRIX[1].xyz); w.xz += vec2(.85, .35) * n * h * h * .030 * ht * 9.;
	for (int i = 0; i < 2; i++) { vec2 v = w.xz - feet[i].xz; float l = length(v); float p = (1. - smoothstep(.0, feet[i].w, l)) * h; w.xz += v / max(l, .02) * p * feet[i].w * .5; w.y -= p * ht * .10; }
	float far = 1. - smoothstep(reach * .75, reach, distance(at, CAMERA_POSITION_WORLD)); w = mix(at, w, vec3(1., far, 1.)); cl = cloud_at(at.xz) ;
	VERTEX = (VIEW_MATRIX * vec4(w, 1.)).xyz; NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3((w.xz - at.xz) * .9, .5).xzy + vec3(0., .4, 0.)), 0.)).xyz); COLOR.rgb = mix(COLOR.rgb * .42, COLOR.rgb * (1. + cu.x * .25), smoothstep(.0, .75, h)); COLOR.a = mix(.35, 1., h);
}
void fragment(){ if (!FRONT_FACING) NORMAL = -NORMAL;   // өвсний нормаль үргэлж дээшээ
	ALBEDO = COLOR.rgb; ROUGHNESS = .85; SPECULAR = .15; AO = COLOR.a; AO_LIGHT_AFFECT = .4; }
