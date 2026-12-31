// Алсын уул: зурган дэвсгэр, камераа дагаж явах цагираг. Ярих, тулаан, ил уудам газарт л гарна. mist: тухайн газрын манан, өнгө
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D pic : source_color, filter_linear_mipmap, repeat_disable; uniform float show = 1.; uniform vec4 mist = vec4(0.);
void vertex(){ POSITION = PROJECTION_MATRIX * vec4((VIEW_MATRIX * vec4(CAMERA_POSITION_WORLD + VERTEX, 1.)).xyz, 1.); }
void fragment(){ vec4 c = texture(pic, UV); ALBEDO = mix(c.rgb, mist.rgb, mist.a); ALPHA = c.a * show * smoothstep(1., .74, UV.y); }   // тал нь тэнгэрийн хаяанд уусна
