// Цэгийн өнгөтэй бэлэн загвар (гэр, овоо): өнгө нь цэгт, нарийн хээ нь шуугианаас
shader_type spatial;
render_mode cull_disabled;
#include "gerel.gdshaderinc"
uniform sampler2D nrm : hint_normal, filter_linear_mipmap; uniform sampler2D grain : filter_linear_mipmap; uniform float k = 2.; uniform float rough = .85;
varying vec3 op; varying vec3 on;
void vertex(){ cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz); op = VERTEX; on = abs(NORMAL); }
void fragment(){
	vec2 u = on.y > .6 ? op.xz : (on.x > on.z ? op.zy : op.xy); float g = texture(grain, u * k).a; vec3 c = pow(COLOR.rgb, vec3(2.2)); ALBEDO = c * (.72 + .5 * g); ROUGHNESS = rough; SPECULAR = .3;
}
