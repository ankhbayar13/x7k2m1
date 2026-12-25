shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled, depth_draw_never;
uniform sampler2D t : source_color, filter_linear;
void fragment(){ ALBEDO = texture(t, UV).rgb; }
