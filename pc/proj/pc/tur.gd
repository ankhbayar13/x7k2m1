# Шэйдэр хувиргагч: ../game-ийн гэрэлгүй (unshaded) шэйдэр бүрийг нэг нар, сүүдэр, HDRI-тай шинэ гадаргуу болгоно. Тоглоомын код, тохируулгын нэрс хэвээр.
# turn(код) -> шинэ код. Төрлийг нь кодын доторх тэмдэгт мөрөөр таньдаг; танихгүй бол эффект гэж үзээд зөвхөн өнгөний орон зайг тааруулна.
extends RefCounted
const MARK := "//pc\n"
const LIT := "#include \"res://pc/sh/gerel.gdshaderinc\"\n"
# өнгө: тоглоомын шэйдэр дэлгэцийн өнгө бичдэг, шинэ гэрэл шугаман өнгө хүснэ
const LIN := "vec3 lin(vec3 c){ return pow(max(c, vec3(0.)), vec3(2.2)); }\n"
# гурван зүгээс тавих хээ (UV-гүй загварт): a = ширхэг, n = товгор
const TRI := "uniform sampler2D had_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D had_n : hint_normal, filter_linear_mipmap, repeat_enable;
vec3 triw(vec3 n){ vec3 w = pow(abs(n), vec3(4.)); return w / (w.x + w.y + w.z); }
float trig(vec3 p, vec3 w){ return texture(had_a, p.zy).a * w.x + texture(had_a, p.xz).a * w.y + texture(had_a, p.xy).a * w.z; }
vec3 trin(vec3 p, vec3 n, vec3 w, float k){ vec2 x = texture(had_n, p.zy).rg * 2. - 1.; vec2 y = texture(had_n, p.xz).rg * 2. - 1.; vec2 z = texture(had_n, p.xy).rg * 2. - 1.; return normalize(n + k * (vec3(0., x.y, x.x) * w.x + vec3(y.x, 0., -y.y) * w.y + vec3(z.x, z.y, 0.) * w.z)); }
"
const GONE := "shader_type spatial; render_mode unshaded, shadows_disabled; void vertex(){ POSITION = vec4(2., 2., 2., 1.); } void fragment(){ discard; }"   # хар хүрээ
const AIR := "ALBEDO = mix(c, air, "

static func kind(c: String) -> String:
	if c.contains("uniform float melt"): return "fx"      # нууц дүр (foe_suuder.gd): өөрийн төрх, хүрээ хэвээр
	if c.contains("cull_front"): return "line"
	if not c.contains("unshaded") or c.contains("uniform float dead"): return ""   # dead: хажуугаас харсан хуучин талбай (arena.gd), тоглоомд гарахгүй
	if c.contains("blend_mul") and c.contains("world_vertex_coords"): return "blob"
	if c.contains("render_mode unshaded; ") or c.contains("render_mode unshaded, cull_disabled; "):
		if c.contains("vec3 c = paint(UV) * vc.rgb"): return "toon"
		if c.contains("float hee(") and c.contains("vec3 c = pow(vc.rgb, vec3(1.45))"): return "world"
		if c.contains("float hee(") and c.contains("float dirt ="): return "soil"
		if c.contains("float hee(") and c.contains("float rp ="): return "water"
		if c.contains("uniform float flash") and c.contains("varying vec4 vc"): return "foe"
	return "fx"

static func turn(c: String) -> String:
	if c.begins_with(MARK): return c
	match kind(c):
		"line", "blob": return MARK + GONE
		"world": c = _world(c)
		"soil": c = _soil(c)
		"water": c = _water(c)
		"foe": c = _foe(c)
		"toon": c = _toon(c)
		"fx": c = _fx(c)
	return MARK + dawn(c)
static func dawn(c: String) -> String: return c.replace("vec3(.92, .68, 1.55), dawn * .82)", "vec3(1.12, .82, 1.20), dawn * .50)").replace("vec3 c = vec3(.62, .30, .95)", "vec3 c = vec3(.50, .36, .42)").replace("vec3(.55, .28, .85), vec3(1., .80, 1.)", "vec3(.50, .34, .42), vec3(1., .86, .74)")   # эхний агшин: ягаан туяатай үүр, өнгө нь бүдгэрэхгүй

static func _head(c: String, wrap := .12, extra := "") -> String:
	return c.replace("render_mode unshaded, cull_disabled;", "render_mode cull_disabled;").replace("render_mode unshaded;", "").replace("shader_type spatial;", "shader_type spatial;\n#define WRAP %.2f\n%s%s%s" % [wrap, LIT, LIN, extra])
static func _cut(c: String, a: String, b: String, by: String) -> String:   # a-аас эхлээд b-г дуустал хэсгийг солино
	var i := c.find(a); if i < 0: push_error("pc tur: no " + a); return c
	var j := c.find(b, i); return c.substr(0, i) + by + c.substr(j + b.length())
static func _end(c: String, air := "air") -> String:   # алсын манан, мөлхөх манан хоёр гэрэлтэхгүй, өөрийн өнгөөр
	c = c.replace("c = mix(c, smoke(wp.xz), murk(wp.xz, wp.y - base_));", "float mk = murk(wp.xz, wp.y - base_);").replace("c = mix(c, smoke(wp.xz), murk(wp.xz, .12));", "float mk = murk(wp.xz, .12);").replace("c = mix(c, smoke(wp.xz), .7 * murk(wp.xz, .3));", "float mk = .7 * murk(wp.xz, .3);")
	if not c.contains("float mk ="): c = c.replace("ALBEDO = mix(c, ", "float mk = 0.; ALBEDO = mix(c, ")
	var i := c.rfind("ALBEDO = mix(c, "); var s := c.substr(i); var j := s.find(";"); var F := s.substr(16, j - 17); var k := F.find(", smoothstep("); var col := F.substr(0, k); var f := F.substr(k + 2)
	var out: String = c.substr(0, i) + "float fg = %s; vec3 hz = vec3(1.); GLOWFOG ALBEDO = lin(c) * (1. - mk) * (1. - fg); EMISSION = EMISSION * (1. - mk) * (1. - fg) + lin(smoke(wp.xz)) * mk * (1. - fg) + lin(%s) * hz * fg;" % ["(%s) * .94" % f, col] + s.substr(j + 1)
	return out.replace("GLOWFOG", "if (glow > .5) { fg *= .62; hz = vec3(.42, .46, .52) * (1. + .9 * t); }" if c.contains("uniform float glow;") else "")   # алсын аварга мод: мананд ч холтос нь мэдэгдэнэ

static func _world(c: String) -> String:   # мод, чулуу, эд зүйл: цэгийн өнгө + хадны ширхэг
	c = _head(c, .30, TRI)
	c = _cut(c, "float t = hee(", "- .5;", "vec3 tw = triw(n); float t = trig(wp * .8, tw) - .5; if (detail > .5) { vec3 nn = trin(wp * .8, n, tw, .9 * grain); NORMAL = normalize((VIEW_MATRIX * vec4(FRONT_FACING ? nn : -nn, 0.)).xyz); }") if c.contains("uniform float grain") else _cut(c, "float t = hee(", "- .5;", "vec3 tw = triw(n); float t = trig(wp * .8, tw) - .5;")
	c = _cut(c, "c *= mix(vec3(.50, .56, .70)", ";", "ROUGHNESS = .88; SPECULAR = .25;")
	c = c.replace("c *= 1. + t * 1.5;", "c *= 1. + t * .8; { float gq = smoothstep(1.06, 1.35, c.g / max(max(c.r, c.b), .01)); c = mix(c, dot(c, vec3(.3, .55, .15)) * vec3(1.02, 1.0, .52), gq * .72); float wd = smoothstep(1.45, 1.9, c.r / max(c.g, .01)) * step(c.b, c.g * 1.15) * (1. - step(.72, c.r)) * (1. - smoothstep(2.6, 3.2, c.r / max(c.g, .01))); float br = trig(wp * vec3(2.6, .9, 2.6) + 7., tw); c = mix(c, dot(c, vec3(.45, .45, .1)) * vec3(1.42, 1.02, .74) * (.55 + .95 * br), wd * .85); }")
	c = c.replace("c = mix(c, vc.rgb * (1.25 + .2 * sin(TIME * 1.8 + wp.x * 2. + wp.z)), glow * vc.a);", "EMISSION = lin(vc.rgb) * (1.5 + .3 * sin(TIME * 1.8 + wp.x * 2. + wp.z)) * glow * vc.a;")
	if c.contains("uniform vec3 hero") and c.contains("ALBEDO = mix(c, "): c = _end(c)
	c = c.replace("void vertex(){", "void vertex(){ cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz); ")
	if c.contains("uniform float glow") and c.contains("void vertex(){"): c = c.replace("void vertex(){", "void vertex(){ if (glow > .5 && VERTEX.y > 6. && PROJECTION_MATRIX[3][3] < .5) VERTEX.y += (VERTEX.y - 6.) * 7. * smoothstep(-.62, -.34, CAMERA_DIRECTION_WORLD.y); ")   # аварга мод: доороос харахад орой нь тэнгэрт хүрнэ (дээрээс харах камерт хэвээр)
	return _veil(_ring(c) if c.contains("base_") else c)
static func _veil(c: String) -> String:   # камерыг халхалсан зүйл: цэгэн тор үлдээхгүй, бүрэн арилна; арилах явц нь навчны бөөгнөрлөөр
	if not c.contains("* cover(o);") or not c.contains("float a = min(vis,"): return c
	var i := c.find("* cover(o);") + 11; c = c.insert(i, " vis = smoothstep(.38, .70, vis);")
	return c.replace("smoothstep(1.2, 2.8, length(wp - eye))", "smoothstep(1.9, 2.2, length(wp - eye))").replace("a < dith(FRAGCOORD.xy)", "a < clump(wp)").replace("float cover(vec3 o)", "float clump(vec3 p){ return clamp(.5 + .52 * sin(p.x * 19. + 2. * sin(p.y * 13.)) * sin(p.y * 23. + 2. * sin(p.z * 11.)) + .25 * sin(p.z * 21. + p.x * 7.), .02, .98); }\nfloat cover(vec3 o)")
static func _ring(c: String) -> String:   # тулааны манангийн цагирагт багтсан мод, хад: доод хэсэг нь мананд орно, цагираг хаана ч тасрахгүй
	var i := c.rfind("}"); return c.replace("shader_type spatial;", "shader_type spatial; global uniform vec4 ring;").insert(i + 26, " if (ring.w > 0.) { float rn = texture(cloud_tex, vec2(wp.x + wp.z, wp.y * 1.3) * .13 + vec2(TIME * .012, -TIME * .02)).r; float rf = smoothstep(ring.z - 2.0, ring.z - .3, length(wp.xz - ring.xy)) * ring.w * smoothstep(2.7 + rn * 1.1, .5 + rn * .9, wp.y - base_) * mix(.94, .80, vc.g); ALBEDO *= 1. - rf; ROUGHNESS = mix(ROUGHNESS, 1., rf); SPECULAR *= 1. - rf; EMISSION = EMISSION * (1. - rf) + vec3(.020, .014, .028) * (.5 + rn) * (.35 + 2.2 * dot(c, vec3(.33))) * rf; } ")

const GTEX := "uniform sampler2D uvs_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D uvs_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D shoroo_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D shoroo_n : hint_normal, filter_linear_mipmap, repeat_enable; uniform sampler2D had_a : source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D had_n : hint_normal, filter_linear_mipmap, repeat_enable;
vec3 dis(vec3 c){ return pow(c, vec3(.4545)); }
"
static func _soil(c: String) -> String:   # газар: өвс, шороо, хадны зураг. Аль нь хаана байх, хэр хатсан нь field.gd-ийн тооцоогоор (e, w)
	c = _head(c, .05, GTEX)
	c = _cut(c, "float e = smoothstep(.35, .65", "vec3 c = mix(g, d, e);", "float w = wilt(wp.xz); vec4 tg = texture(uvs_a, wp.xz / 2.6); vec4 td = texture(shoroo_a, wp.xz / 3.4); vec4 tr = texture(had_a, wp.xz / 2.1); float big = texture(cloud_tex, wp.xz * .035 + .31).r;
	float e = smoothstep(.42, .60, dirt + (a - .5) * .5 + (td.a - tg.a) * .22); float rk = smoothstep(.90, .80, n.y) * smoothstep(-84., -90., wp.z) * step(-262., wp.z);
	vec3 g = dis(tg.rgb) * mix(vec3(.92, .93, .68), vec3(1.12, .92, .72), smoothstep(.30, .72, big)); float lg = dot(g, vec3(.33)); g = mix(g, lg * vec3(1.30, 1.10, .66), smoothstep(.06, .46, w + (b - .5) * .25)); g = mix(g, lg * vec3(.86, .76, .72), smoothstep(.50, 1., w));
	vec3 d = dis(td.rgb) * vec3(1.0, .96, .92); d = mix(d, dot(d, vec3(.33)) * vec3(.98, .84, .80), smoothstep(.20, .8, w) * .80); g = mix(vec3(dot(g, vec3(.33))), g, .84); g = mix(g, dot(g, vec3(.33)) * vec3(.88, 1.18, .62), .72 * bloom(wp.xz)); d = mix(d, dis(tr.rgb) * vec3(.92, .92, .95), rk); vec3 c = mix(g, d, e); float dist = length(VERTEX);
	if (detail > .5) { vec3 nm = mix(texture(uvs_n, wp.xz / 2.6).rgb, mix(texture(shoroo_n, wp.xz / 3.4).rgb, texture(had_n, wp.xz / 2.1).rgb, rk), e); NORMAL_MAP = nm; NORMAL_MAP_DEPTH = 1. - smoothstep(6., 26., dist); }")
	c = _cut(c, "c *= mix(vec3(.42, .50, .68), vec3(1.15, 1.10, 1.)", ";", "")
	c = c.replace("c *= mix(vec3(1.), vec3(.34, .42, .58), s);", "AO = 1. - .5 * s; ROUGHNESS = .92; SPECULAR = .2;")
	c = _end(c)
	return c.replace("wn = NORMAL; }", "wn = NORMAL; cl = cloud_at(wp.xz); TANGENT = normalize(vec3(1., 0., 0.) - NORMAL * NORMAL.x); BINORMAL = -cross(TANGENT, NORMAL); }")
static func leaf(c: String) -> String:   # мөчир нь тунгалаг хавтгай мод (nutag.gd): "world" шэйдэрээс, өнгийг mod.png-ээс
	if not c.begins_with(MARK): c = turn(c)
	c = _cut(c, "vec3 c = pow(vc.rgb, vec3(1.45));", ";", "vec4 tx = texture(alb, UV); vec3 fn = normalize(cross(dFdx(VERTEX), dFdy(VERTEX))); float thin = smoothstep(.10, .32, abs(dot(fn, VIEW))); ALPHA = mix(1., min(tx.a * 1.25, 1.) * thin, vc.g); ALPHA_SCISSOR_THRESHOLD = .42; if (ring.w > 0. && lift > .5 && vc.g > .5) { float up_ = (wp.y - base_) - 2.5 - .9 * texture(cloud_tex, wp.xz * .3).r; ALPHA *= 1. - step(clump(wp), ring.w * smoothstep(.25, -.35, up_) * smoothstep(ring.z + .4, ring.z - .4, length(wp.xz - ring.xy))); } vec3 c = pow(tx.rgb * mix(vec3(mix(1., .30, lift * smoothstep(1.9, 3.4, wp.y - base_))), hue * (.55 + .9 * hv) * (.26 + .86 * vc.r * vc.r), vc.g), vec3(.4545)); AO = vc.b * mix(1., vc.r, vc.g); AO_LIGHT_AFFECT = .3; if (!FRONT_FACING) NORMAL = -NORMAL;")
	c = _cut(c, "vec3 tw = triw(n);", "}", "float t = 0.; vec3 tw = vec3(0.);").replace("wd * .85", "0.")
	c = c.replace("uniform float grain = 1.;", "uniform sampler2D alb : source_color, filter_linear_mipmap; uniform vec3 hue = vec3(1.); uniform float lift = 0.; varying flat float hv; uniform float grain = 1.;").replace("void vertex(){", "void vertex(){ hv = fract(sin(dot(MODEL_MATRIX[3].xz, vec2(12.7, 31.1))) * 437.5); ").replace("glow * vc.a", "0.")
	if not c.contains("cull_disabled"): c = c.replace("shader_type spatial;", "shader_type spatial; render_mode cull_disabled;")
	c = c.replace("min(vis, smoothstep(1.9", "min(max(vis, (1. - vc.g) * step(wp.y - base_, .55) * (1. - ring.w)), smoothstep(1.9")   # халхалсан мод бүтнээрээ арилна, хожуул хэсэг нь үлдэж "энд мод бий" гэдгийг хэлнэ
	return c.replace("#define WRAP .30", "#define WRAP .50\n#define MATTE").replace("#define WRAP 0.30", "#define WRAP .50\n#define MATTE")
static func _water(c: String) -> String:   # урсгал: хоёр давхар долгио, эрэг орчим гүехэн, голдоо гүн; тэнгэрийг тусгана
	c = _head(c, .05, "uniform sampler2D had_n : hint_normal, filter_linear_mipmap, repeat_enable;\n")
	c = _cut(c, "vec3 c = mix(vec3(.030", "e + w * .45));", "vec2 fl = vec2(q.x * .9, q.y * .45); vec3 n1 = texture(had_n, fl * .55 + vec2(.0, -TIME * .055)).rgb * 2. - 1.; vec3 n2 = texture(had_n, fl * 1.3 + vec2(.37, -TIME * .10)).rgb * 2. - 1.; vec2 nx = n1.xy * .55 + n2.xy * .45; float w2 = nx.x + nx.y;
	vec3 c = mix(vec3(.07, .24, .29), vec3(.24, .50, .52), clamp(.38 + w2 * 1.5, 0., 1.)); c = mix(c, vec3(.30, .29, .20), smoothstep(.45, .98, e) * .75); c = mix(c, vec3(.66, .80, .80), smoothstep(.12, .24, w + w2 * .16) * .55); c = mix(c, vec3(.80, .86, .82), smoothstep(.90, .97, e + w * .20 + w2 * .05) * .70); NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(nx.x, 0., nx.y, 0.)).xyz * .8);")
	c = _end(c)
	return c.replace("wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz;", "wp = (MODEL_MATRIX * vec4(VERTEX, 1.)).xyz; cl = cloud_at(wp.xz); NORMAL = vec3(0., 1., 0.);").replace("float fg =", "ROUGHNESS = .16; SPECULAR = .55; if (!FRONT_FACING) NORMAL = -NORMAL; float fg =")
static func _foe(c: String) -> String:   # мангас, амьтан, бусад цэгийн өнгөтэй бие. vc.a: өөрөө гэрэлтэх хэсэг (нүд, суварга)
	c = _head(c, .22, TRI)
	c = c.replace("varying vec4 vc;", "varying vec4 vc; varying vec3 op; varying vec3 on_;").replace("vc = COLOR; }", "vc = COLOR; op = VERTEX; on_ = NORMAL; cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz); }").replace("lp = VERTEX; }", "lp = VERTEX; op = VERTEX; on_ = NORMAL; cl = cloud_at(w.xz); }")
	var i := c.rfind("c *= mix(mix("); var j := c.find("ALBEDO = ", i); var k := c.find(";", j); var ex := c.contains("smoothstep(.08, 1., vc.a)")
	c = c.substr(0, i) + "vec3 on = normalize(on_); vec3 tw = triw(on); float t = trig(op * 2.2, tw) - .5; float sat = (max(c.r, max(c.g, c.b)) - min(c.r, min(c.g, c.b))) / max(max(c.r, max(c.g, c.b)), .02); float gold = smoothstep(.05, .2, min(c.r, c.g) - c.b * 1.6) * step(.25, c.r); float gl = %s;
	if (detail > .5) { vec3 dn = trin(op * 2.2, on, tw, .55) - on; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(mat3(MODEL_MATRIX) * dn, 0.)).xyz / max(length(MODEL_MATRIX[0].xyz), .001)); }
	c *= 1. + t * .55; ROUGHNESS = mix(.74 - .25 * t, .55, gold); METALLIC = gold * .25; SPECULAR = .35; ALBEDO = lin(c * tint) * (1. - gl); EMISSION = lin(c * tint) * gl * 2.2 + vec3(1., .72, .42) * flash * .5" % ("smoothstep(.08, 1., vc.a)" if ex else "vc.a") + c.substr(k)
	i = c.rfind("}"); return c.replace("shader_type spatial;", "shader_type spatial; global uniform vec4 ring;").insert(i + 26, " if (ring.w > 0.) EMISSION += pow(1. - clamp(dot(NORMAL, VIEW), 0., 1.), 1.6) * vec3(.10, .075, .26) * ring.w * (1. - smoothstep(.02, .10, dot(ALBEDO, vec3(.33)))); ")   # хар манангийн өмнө бараан бие ялгарна
static func _toon(c: String) -> String:   # хүн дүрүүд: будгийг atlas-аас, гэрэл сүүдрийг жинхэнээр. vc.a нь цэгт шингээсэн сүүдэр, sk арьс
	c = _head(c, .18)
	c = c.replace("vc = COLOR;", "vc = COLOR; cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz);")
	var i := c.find("vec3 n = normalize(wn); float l"); var j := c.rfind("}")
	return c.substr(0, i) + "float gold = smoothstep(.05, .2, min(c.r, c.g) - c.b * 1.6) * (1. - sk); AO = vc.a; AO_LIGHT_AFFECT = .3; ROUGHNESS = mix(mix(.72, .54, sk), .40, gold); METALLIC = gold * .55; SPECULAR = .35; ALBEDO = lin(c * mix(vec3(1.), vec3(.81, .77, .78), sk)) * (.60 + .40 * smoothstep(.1, .9, vc.a)); EMISSION = vec3(1., .5, .12) * glow_ * (.10 + .95 * pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 1.6));\n}" + c.substr(j + 1)
static func face(c: String) -> String:   # царай: хөдөлдөг нүд, ам нь face.gd-ийнх, арьсны гэрэл шинэ
	c = _head(c, .16).replace("#include", "#define GLOW vec3(1., .70, .58)\n#include").replace("vc = COLOR;", "vc = COLOR; cl = cloud_at((MODEL_MATRIX * vec4(VERTEX, 1.)).xz);").replace("shader_type spatial;", "shader_type spatial; uniform sampler2D orm : filter_linear_mipmap; global uniform float fill; uniform sampler2D pore : hint_normal, filter_linear_mipmap, repeat_enable; uniform float dark = 0.;")
	var i := c.find("vec3 n = normalize(wn); float l")
	return MARK + c.substr(0, i) + "vec3 o = texture(orm, UV2).rgb; ALBEDO = pow(max(c, vec3(0.)) * vec3(.81, .77, .78), vec3(2.2)) * (.62 + .38 * smoothstep(.15, .85, o.r)); AO = o.r; AO_LIGHT_AFFECT = .2; ROUGHNESS = .54; SPECULAR = .4;\n	if (detail > .5) { NORMAL_MAP = texture(pore, UV * 7.).rgb; NORMAL_MAP_DEPTH = .28; }\n	EMISSION = vec3(1., .5, .12) * glow_ * (.10 + .95 * pow(1. - max(dot(normalize(NORMAL), VIEW), 0.), 1.6)) + ALBEDO * fill;\n}"
static func _fx(c: String) -> String:   # эффект: гэрэлгүй хэвээр, өнгийг шугаман болгоно. lit: хар хүчний эзний үзэгдэл (ezen.gd), утсан дээрхтэй адил уншигдахаар арай гэгээвтэр
	if c.contains("uniform float rows"):   # хар манангийн цагираг (haar.gd): ил газар намхан, дээгүүр нь тэнгэр, уул харагдана
		c = c.replace("uniform float rows", "global uniform float day; uniform float rows").replace("up * 1.02, up * .55 - .1, h)", "up * mix(1.02, .86, day), up * mix(.45, .34, day) - .1, h)").replace("ALPHA = k * .985", "ALPHA = k * mix(.98, .96, day)")
	if c.contains("o.x += sin(TIME * .13 + id) * .5"): var q := c.rfind("}"); c = c.substr(0, q) + " ALPHA *= .40; }" + c.substr(q + 1)   # Алтанцээжийн чөлөөний манан
	if c.contains("float claw"): c = c.replace("mix(c, vec3(.60, .43, .25), rim * (1. - a)); a = max(a, rim * .42);", "mix(c, vec3(.30, .20, .12), rim * (1. - a)); a = max(a, rim * .20 * r);").replace("smoothstep(.55, 1.05, e + (r - .5) * .7)", "smoothstep(.30, 1.20, e + (r - .5) * 1.1)").replace("g * .74", "g * (.55 + .30 * r)").replace("a *= smoothstep(0., .9, s)", "a *= smoothstep(0., 1.6, s + (r - .5) * 1.2) * (1. - smoothstep(len - 1.8, len - .3, s + (r - .5) * 1.4))").replace("varying vec3 wp;", "uniform float len = 99.; varying vec3 wp;")   # чирсэн мөр
	var i := c.rfind("}"); return c.substr(0, i) + " ALBEDO = pow(max(ALBEDO, vec3(0.)), vec3(%s)); }" % ("1.9" if c.contains("uniform float lit = 0.;") else "2.2") + c.substr(i + 1)
