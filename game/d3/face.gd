# Хувирдаг царай: нүд, хөмсөг, ам тус тусдаа солигдоно, анивчина, харц хөдөлнө, бичвэрийн үсгийг дагаж ам нь хөдөлнө.
# Зураг env/tsarai.png, солонгын байрлал d3/tsarai.gd: хоёуланг нь tools/build_face.py эзний зургаас гаргана. jangar3d.gd, munkh3d.gd хэрэглэнэ.
extends RefCounted
const Tex := preload("res://tex.gd")
const T := preload("res://d3/tsarai.gd")
# сэтгэл: [нүд, хөмсөг, хаалттай ам, ярих үеийн том ам]
const MOOD := {"calm": ["calm", "calm", "calm", "a"], "happy": ["happy", "happy", "calm", "happy"], "smile": ["happy", "wow", "i", "happy"], "laugh": ["laugh", "laugh", "happy", "laugh"], "sad": ["sad", "sad", "sad", "a"], "cry": ["cry", "cry", "cry", "cry"], "angry": ["angry", "angry", "sad", "a"],
	"wow": ["wow", "wow", "u", "a"], "scared": ["scared", "scared", "sad", "scared"], "shy": ["happy", "sad", "calm", "e"], "doubt": ["sad", "angry", "sad", "e"], "kind": ["happy", "wow", "calm", "e"], "bold": ["calm", "happy", "m", "happy"]}
# Алтанцээж: өөрийн 6 царай (T.OWN), ам нь Жангарынх, сахал дороос
const OWN_MOOD := {"tseej": {"calm": ["calm", "calm", "calm", "e"], "happy": ["happy", "happy", "calm", "e"], "laugh": ["laugh", "laugh", "laugh", "laugh"], "angry": ["angry", "angry", "sad", "a"], "wow": ["wow", "wow", "u", "a"], "sleep": ["sleep", "sleep", "calm", "e"], "wise": ["calm", "wow", "calm", "e"], "sly": ["calm", "angry", "calm", "e"]},
	"hongor": {"calm": ["calm", "calm", "calm", "a"], "bold": ["calm", "calm", "m", "happy"], "shy": ["shy", "shy", "calm", "e"], "kind": ["calm", "wow", "calm", "e"], "smile": ["shy", "laugh", "i", "happy"], "happy": ["laugh", "laugh", "happy", "laugh"], "laugh": ["laugh", "laugh", "laugh", "laugh"], "sad": ["sad", "sad", "sad", "e"], "angry": ["angry", "angry", "a", "a"], "wow": ["wow", "wow", "u", "a"]}}
# дүр: [амны дугаар, зургийн байрлал, амны хэмжээ ба шилжилт, солонго, хөмсөг]
const LOOK := {"jangar": [0.0, Vector4(0, 0, 0, 970), Vector3(1, 1, 0), Vector3(.255, .155, .135), Vector3(.10, .065, .06)], "munkh": [1.0, Vector4(0, 156, 484, 1134), Vector3(1, 1, 0), Vector3(.37, .21, .13), Vector3(.10, .065, .06)], "tseej": [0.0, Vector4(1152, 0, 1300, 1784), Vector3(1.22, 1.2, 0), Vector3(.24, .15, .12), Vector3(.27, .25, .27)],
	"hongor": [0.0, Vector4(1152, 156, 0, 970), Vector3(1, 1, 0), Vector3(.25, .14, .10), Vector3(.13, .06, .045)],
	"hun0": [1.0, Vector4(0, 156, 0, 970), Vector3(1.1, 1.1, 0), Vector3(.26, .16, .12), Vector3(.13, .09, .085)], "hun1": [0.0, Vector4(1152, 0, 1300, 1784), Vector3(1.2, 1.2, 0), Vector3(.24, .15, .12), Vector3(.45, .43, .43)], "hun2": [1.0, Vector4(0, 156, 484, 1134), Vector3(1, 1, 0), Vector3(.33, .19, .12), Vector3(.13, .08, .07)], "hun3": [0.0, Vector4(1152, 156, 0, 970), Vector3(1.05, 1.05, 0), Vector3(.25, .15, .10), Vector3(.11, .08, .075)]}
const LIKE := {"hun0": "munkh", "hun1": "tseej", "hun2": "munkh", "hun3": "hongor"}   # баригдсан хүмүүс (түр): өөр дүрийн нүд, солонго
const SOUND := {"а": "a", "я": "a", "о": "o", "ё": "o", "ө": "o", "у": "u", "ү": "u", "ю": "u", "э": "e", "е": "e", "и": "i", "ы": "i", "й": "i", "м": "m", "б": "m", "п": "m"}
# G: SDF нүднээс уншина. Нэгж нь build_face.py-ийнхтэй ижил: x голоос, y эрүүнээс дээш
const PAINT := "uniform sampler2D ts: filter_linear, repeat_disable; uniform float who = 0.; uniform vec4 spot = vec4(0., 0., 0., 970.); uniform vec3 lipq = vec3(1., 1., 0.); uniform vec3 browc = vec3(.10, .065, .06); uniform float eye = 0.; uniform vec3 brow = vec3(0.); uniform vec3 lips = vec3(0.); uniform float blink = 0.; uniform vec4 iris = vec4(32., 91., 9., 10.); uniform vec2 gaze = vec2(0.); uniform float tear = 0.; uniform float blush = 0.; uniform vec3 irisc = vec3(.27, .15, .13);
float ts_ok(){ return step(.5, textureLod(ts, vec2(2000. / 2048., 1000. / 1024.), 0.).g); }
vec3 sd(vec2 at, vec2 q, vec2 z){ return (textureLod(ts, (at + clamp(q, vec2(.5), z - .5)) / vec2(2048., 1024.), 0.).rgb - .5) * 16.; }
vec3 upper(float i, vec2 p){ return sd(spot.xy + vec2(i * 144., 0.), vec2(p.x, 140. - p.y) * 2., vec2(144., 156.)); }
vec3 mouth(float i, vec2 p){ float n = who * 14. + i; p = vec2(p.x, p.y - 33. + lipq.z) * lipq.xy + vec2(0., 33.); return sd(vec2(mod(n, 11.) * 176., 312. + floor(n / 11. + .001) * 116.), vec2(p.x + 44., 62. - p.y) * 2., vec2(176., 116.)); }
vec3 face(vec2 uv, vec3 skin){
	vec2 p = vec2(uv.x * 160. - 80., 133. - uv.y * 120.); float w = max(.45 * (length(dFdx(p)) + length(dFdy(p))), .30); vec2 m = vec2(abs(p.x), p.y);
	if (ts_ok() < .5){ float e = min(length((m - vec2(36., 88.)) * vec2(.9, 1.)) - 9., 9.); vec3 f = mix(vec3(.10, .06, .06), skin, clamp(.5 + e / w, 0., 1.)); float b = max(abs(m.y - 112. - m.x * .06) - 3., abs(m.x - 38.) - 18.); f = mix(vec3(.12, .08, .08), f, clamp(.5 + b / w, 0., 1.)); float l = max(abs(p.y - 41.) - 1.3, m.x - 22.); return mix(vec3(.35, .12, .10), f, clamp(.5 + l / w, 0., 1.)); }
	vec2 b = clamp(uv, 0., 1.); vec3 c = w > 1.1 ? textureLod(ts, (vec2(spot.w, 664.) + clamp(b * vec2(160., 120.), vec2(.5), vec2(159.5, 119.5))) / vec2(2048., 1024.), 0.).rgb : textureLod(ts, (vec2(spot.z, 664.) + clamp(b * vec2(480., 360.), vec2(.5), vec2(479.5, 359.5))) / vec2(2048., 1024.), 0.).rgb; c *= clamp(skin / vec3(1., .7216, .4784), 0., 1.);   // хуссан хажуугийн сүүдэр (build3d.py bald)
	if (blush > .01){ vec2 h = m - vec2(40., 69.); float g = exp(-dot(h * vec2(.062, .115), h * vec2(.062, .115))); float st = smoothstep(.35, .0, abs(fract((p.x * sign(1.) + p.y * .55) * .21) - .5) - .06) * smoothstep(1.0, .5, length(h * vec2(.075, .15))); c = mix(c, vec3(.96, .42, .32), blush * (g * .42 + st * .20)); c = mix(c, vec3(.96, .45, .34), blush * .30 * exp(-dot((p - vec2(0., 64.)) * .11, (p - vec2(0., 64.)) * .11))); }
	// анивчихад дээд зовхи доошилно: нүдний зургийг доод зовхи руу нь шахна
	float y0 = iris.y - iris.w * .80; vec2 q = m; if (q.y > y0) q.y = y0 + (q.y - y0) / (1. - .94 * blink); vec3 e = upper(eye, q); e.x -= blink * blink * 2.5; e.y = e.y * mix(1., .30, blink) + blink * 2.0;
	vec2 s = vec2(sign(p.x), 1.); vec2 o = (p - iris.xy * s - gaze) / iris.zw; float r = length(o); float a = w / iris.z;
	vec3 k = mix(vec3(.985, .955, .915), vec3(.80, .72, .70), smoothstep(-6.5, -1., e.y) * .75); vec3 g = mix(irisc, irisc * 1.75 + .03, smoothstep(.15, 1., length(o - vec2(0., .55)) < 1.05 ? -o.y : 0.)); g = mix(g, irisc * .42, smoothstep(.80 - a, .86 + a, r)); g = mix(vec3(.055, .03, .03), g, smoothstep(.50 - a, .54 + a, length(o * vec2(1., .94))));
	k = mix(g, k, smoothstep(1. - a, 1. + a * .4, r)); k = mix(vec3(1.), k, smoothstep(.27 - a, .30 + a, length(o - vec2(.32, .14)))); k = mix(vec3(1.), k, 1. - .55 * (1. - smoothstep(.10, .16 + a, length(o - vec2(-.34, -.40)))));
	c = mix(c, k, clamp(.5 + e.x / w, 0., 1.)); c = mix(c, vec3(.075, .045, .045), clamp(.5 + e.y / w, 0., 1.));
	float br = mix(upper(brow.x, m + vec2(0., blink * 1.2)).z, upper(brow.y, m + vec2(0., blink * 1.2)).z, brow.z); c = mix(c, mix(browc, browc * 1.9, smoothstep(.8, 3.2, br) * .7), clamp(.5 + br / w, 0., 1.));
	if (tear > .01){ float x = m.x - iris.x - 9. - 3. * smoothstep(60., 20., p.y); float d = abs(x) - 4.2; float v = step(p.y, y0 + 4.) * smoothstep(y0 - tear * 95., y0 - tear * 95. + 6., p.y); c = mix(c, mix(vec3(.80, .92, 1.), vec3(.42, .68, .90), smoothstep(-1.6, -.4, d)), clamp(.5 - d / w, 0., 1.) * v * .86); }
	vec3 l = mix(mouth(lips.x, p), mouth(lips.y, p), lips.z); float in_ = clamp(.5 + l.x / w, 0., 1.); vec3 h = mix(vec3(.20, .07, .06), vec3(.27, .075, .07), smoothstep(1.2, 2.4, l.x)); h = mix(h, mix(vec3(.80, .27, .20), vec3(.91, .38, .28), smoothstep(.5, 4., l.z)), clamp(.5 + l.z / w, 0., 1.)); h = mix(h, vec3(.985, .955, .92), clamp(.5 + l.y / w, 0., 1.)); return mix(c, h, in_);
}
"
static var shader: Shader
var mat := ShaderMaterial.new()
var name_ := "jangar"
var own: Array = T.FACES; var iris: Array = []; var moods: Dictionary = MOOD
var mood := "calm": set = _mood
var eye := "calm"; var was_eye := ""          # нүд анивчих агшинд солигдоно
var b0 := "calm"; var b1 := "calm"; var bk := 1.0
var l0 := "calm"; var l1 := "calm"; var lk := 1.0
var rest_lip := "calm"
var say := ""; var at := 0.0; var speed := 24.0; var talking := false   # ярьж буй бичвэр, хэддэх үсэг, үсэг/секунд
var held := 0.0
var gaze := Vector2.ZERO; var look := Vector2.ZERO; var drift := Vector2.ZERO; var drift_t := 1.0
var blink := 0.0; var blink_t := 1.5; var bt := -1.0
var tear := 0.0
var blush := 0.0                               # хацрын улайлт: Хонгор ичих, инээх үед
func _init(n: String, toon: String) -> void:
	name_ = n; var kin: String = LIKE.get(n, n)
	if shader == null: shader = Shader.new(); var c := "vec3 c = paint(UV) * vc.rgb;"; assert(toon.contains(c)); shader.code = toon.replace(c, "vec3 c = face(UV, vc.rgb);").replace("void fragment(){", PAINT + "void fragment(){")
	mat.shader = shader; mat.set_shader_parameter("tex", Tex.get_tex()); mat.set_shader_parameter("ts", Tex.get_face()); var k: Array = LOOK[n]; own = T.OWN.get(kin, T.FACES); moods = OWN_MOOD.get(kin, MOOD); iris = T.IRIS[kin]; mat.set_shader_parameter("who", k[0]); mat.set_shader_parameter("spot", k[1]); mat.set_shader_parameter("lipq", k[2]); mat.set_shader_parameter("irisc", k[3]); mat.set_shader_parameter("browc", k[4]); blink_t = randf_range(0.8, 3.5); _send()
func _mood(v: String) -> void:
	if v == mood: return
	mood = v; var m: Array = moods.get(v, moods.calm); if m[0] != eye: was_eye = m[0]; bt = 0.0 if bt < 0.0 else bt
	_brow(m[1]); rest_lip = m[2]; if not talking: _lip(rest_lip)
func snap() -> void: eye = moods.get(mood, moods.calm)[0]; was_eye = ""; bk = 1.0; lk = 1.0; bt = -1.0; blink = 0.0; blush = 1.0 if name_ == "hongor" and mood in ["shy", "smile", "laugh"] else 0.0; _send()   # шууд, шилжилтгүй
func _brow(n: String) -> void: if n != b1: b0 = b1 if bk > 0.5 else b0; b1 = n; bk = 0.0
func _lip(n: String) -> void: if n != l1: l0 = l1 if lk > 0.5 else l0; l1 = n; lk = 0.0
var shut := false                       # нүдээ аньсан (ухаангүй, унтаж байгаа)
func speak(s: String) -> void: say = s; at = 0.0; talking = true; held = 0.0
func hush() -> void: talking = false; _lip(rest_lip)
func step(d: float) -> void:
	# анивчих: 0.07 с хаагдаж, 0.10 с нээгдэнэ; хааяа давхар
	blink_t -= d; if blink_t <= 0.0 and bt < 0.0: bt = 0.0; blink_t = randf_range(2.2, 4.8) if randf() > 0.15 else 0.32
	if bt >= 0.0:
		bt += d; blink = clampf(bt / 0.07, 0.0, 1.0) if bt < 0.09 else 1.0 - clampf((bt - 0.09) / 0.11, 0.0, 1.0)
		if bt >= 0.08 and was_eye != "": eye = was_eye; was_eye = ""
		if bt > 0.20: bt = -1.0; blink = 0.0
	if shut: blink = 1.0; bt = -1.0; blink_t = 1.5
	bk = minf(1.0, bk + d / 0.16); lk = minf(1.0, lk + d / 0.065)
	drift_t -= d; if drift_t <= 0.0: drift_t = randf_range(0.7, 2.2); drift = Vector2(randf_range(-0.9, 0.9), randf_range(-0.5, 0.5))   # харц амьд байхаар бага зэрэг хөдөлнө
	gaze = gaze.lerp(look + drift, 1.0 - exp(-d * 18.0)); blush = move_toward(blush, {"shy": 1.0, "smile": 0.7, "laugh": 0.6, "happy": 0.5}.get(mood, 0.0) if name_ == "hongor" else 0.0, d * 2.0); tear = move_toward(tear, 1.0 if mood == "cry" else 0.0, d * 0.8)
	if talking:
		at += d * speed; held -= d; var i := int(at)
		if i >= say.length(): hush()
		elif held <= 0.0:
			var c := say[i].to_lower(); var s: String = SOUND.get(c, "")
			if c in ".,…!?": s = rest_lip
			elif s == "" and c != " ": s = "e" if i % 2 == 0 else "m"
			if s == "a": s = moods.get(mood, moods.calm)[3]
			if s == "m": s = rest_lip if rest_lip in ["calm", "sad", "m"] else "calm"   # хаасан ам нь сэтгэлдээ таарна
			if s != "" and s != l1: _lip(s); held = 0.075
	_send()
func _send() -> void:
	var F: Array = T.FACES + T.TALK; var i: Array = iris[own.find(eye)]; var shut: bool = i[2] < 2.0
	mat.set_shader_parameter("eye", float(own.find(eye))); mat.set_shader_parameter("brow", Vector3(own.find(b0), own.find(b1), bk)); mat.set_shader_parameter("lips", Vector3(F.find(l0), F.find(l1), smoothstep(0.0, 1.0, lk))); mat.set_shader_parameter("blink", 0.0 if shut else blink); mat.set_shader_parameter("iris", Vector4(i[0], i[1], i[2], i[3])); mat.set_shader_parameter("gaze", gaze); mat.set_shader_parameter("tear", tear); mat.set_shader_parameter("blush", blush)
