shader_type spatial;
render_mode cull_disabled, specular_disabled;
varying vec3 c;
void vertex(){ float t = UV.x; vec4 w = MODEL_MATRIX * vec4(VERTEX, 1.); VERTEX.z += sin(TIME * 6. - t * 5. + w.x) * .13 * t; VERTEX.y += cos(TIME * 4. - t * 3. + w.z) * .05 * t; c = COLOR.rgb; }
void fragment(){ ALBEDO = c; ROUGHNESS = .9; if (!FRONT_FACING) NORMAL = -NORMAL; }
