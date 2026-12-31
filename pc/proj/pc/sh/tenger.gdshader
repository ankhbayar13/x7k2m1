// HDRI: зөвхөн гэрэл, тусгал. Харагдах тэнгэр нь bumbugur.gdshader (тусдаа тул газар солигдоход гэрлийг дахин тооцохгүй)
shader_type sky;
uniform sampler2D hdri : filter_linear, repeat_enable; uniform float gain = 1.; uniform float turn = 0.; uniform vec4 cast = vec4(1., 1., 1., 0.);
void sky(){ vec2 u = vec2(atan(EYEDIR.x, -EYEDIR.z) / TAU + .5 - turn, acos(clamp(EYEDIR.y, -1., 1.)) / PI); vec3 c = textureLod(hdri, u, 0.).rgb; COLOR = mix(c, cast.rgb * dot(c, vec3(.33)), cast.a) * gain; }
