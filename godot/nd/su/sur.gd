# Naadam: archery, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
const Archer = preload("res://nd/su/archer.gd")
const Body = preload("res://nd/su/body.gd")
const Bow = preload("res://nd/su/bow.gd")
const Gear = preload("res://nd/su/gear.gd")
const Hat = preload("res://nd/su/hat.gd")
const Lite = preload("res://nd/su/lite.gd")
const SBody = preload("res://nd/su/sbody.gd")
const SurWall = preload("res://nd/su/wall.gd")
const D:= 75.0; const TZ:= -75.0
const RK:= ["Цолгүй харваач", "Сумын мэргэн", "Аймгийн мэргэн", "Улсын мэргэн", "Улсын хошой мэргэн", "Улсын гоц мэргэн", "Даяар дуурсах мэргэн", "Даян дуурсах мэргэн", "Дархан мэргэн"]
const EV:= [["Сумын наадам", 3, 0.6], ["Аймгийн наадам", 4, 1.2], ["Улсын наадам", 5, 1.7], ["Улсын наадам", 5, 2.2], ["Улсын наадам", 6, 2.6], ["Улсын их наадам", 6, 3.0], ["Улсын их наадам", 7, 3.4], ["Улсын их наадам", 7, 3.8], ["Улсын их наадам", 8, 4.0]]
const ST:= [["Гарын хүч", "Нум хурдан татаж, сум шулуун нисэнэ"], ["Тогтвор", "Гар бага чичирнэ"], ["Нүд", "Бай том, тод харагдана"], ["Амьсгал", "Нумаа удаан барина"]]
const COLS:= [["Хөх", "1d3f8f"], ["Хүрэн", "6b2a17"], ["Ногоон", "1f5a35"], ["Улаан", "8f1716"], ["Бор", "7a5227"], ["Мөнгөлөг", "8b93a3"], ["Хар", "1b1b22"], ["Ягаан хүрэн", "5a1440"]]
const NMS:= ["Болд", "Ганбат", "Дорж", "Тулга", "Энхболд", "Цогт", "Мөнхбат", "Очир", "Гантулга", "Төмөр", "Баяр", "Жаргал", "Сүхбат", "Наранбат", "Эрдэнэ", "Алтангэрэл", "Батболд", "Отгон", "Зориг", "Түвшин", "Лхагва", "Идэр", "Амар", "Чулуун", "Даваа", "Пүрэв"]
const MKT:= ["Чадвар", "Царай", "Хөмсөг", "Нүд", "Хамар", "Ам", "Арьс", "Үс", "Сахал"]; const MKK:= ["", "face", "", "", "", "", "skin", "hair", "beard"]
const SLD:={2: [["Өтгөн", "bt", -1], ["Байрлал", "", 0], ["Налуу", "", 1]], 3: [["Хэмжээ", "", 2], ["Нээлттэй", "", 3], ["Налуу", "", 4]], 4: [["Өргөн", "", 5], ["Урт", "", 6], ["Өндөр", "", 7]], 5: [["Өргөн", "", 8], ["Зузаан", "", 9], ["Булан", "", 10]]}
var LV:= [0.0]; var rk:= [0]; var shop:= false; var swx:= [0.0, 0.0]
var look:={"h": 0.35, "w": 0.1, "m": 0.1, "face": 0, "skin": 1, "hair": 1, "beard": 0, "bt": 0.5, "fx": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "deel": 0, "hat": 3, "boot": 0, "bow": 0}
var own:= [[], [], []]; var pick:= 0; var tab:= 0; var smsg:= ""; var smt:= 0.0
var lk:= Vector2.ZERO; var lkt:= 9.0; var lkon:= false; var sp0:= Vector3.ZERO; var sl0:= Vector3.ZERO; var trail: Array = []; var trm: MeshInstance3D; var tapp:= Vector2.ZERO
var sk:= [0, 0, 0, 0]; var pts:= 2
var cam:= Camera3D.new(); var ui: Control; var st:= "menu"; var t:= 0.0; var gt:= 0.0; var mkt:= 0; var mky:= 0.3; var mkd:= 0.0; var mkdirty:= false
var me: Archer; var wall: SurWall; var walls: Array = []; var bots: Array = []; var jud: Array = []
var shot:= 0; var res: Array = []; var marks: Array = []; var aim:= Vector2(0.9, 1.6); var trem:= Vector2.ZERO; var held:= false; var hold:= 0.0; var fpk:= 0.0; var fov:= 50.0; var relt:= 0.0
var wind:= Vector2.ZERO; var fl:={}; var hitn:= 0; var msg:= ""; var msgt:= 0.0; var msgc:= Color.WHITE; var arw: MeshInstance3D; var passed:= false; var rise_:= false; var gust:= 0.0; var stuck: Array = []
var cp:= Vector3(1.9, 1.45, -2.6); var ct:= Vector3(1.0, 1.05, 0); var cf:= 36.0; var snd:={}; var touch:={}; var fgl: Array = []; var tick:= 0; var ucel:= 0.0; var uout:= 0.0; var tip_:= true
var shots: Array = []; var outp:= ""; var auto:= false; var fpsn:= 0; var fpst:= 0.0; var ui_fps:= false; var wb:= 0.0; var sim_:= 0; var tot:= [0, 0]; var dbg:= []
func _ready() -> void:
	randomize(); Gear.link()
	for a in NDG.args():
		if a.begins_with("--seed="): seed(int(a.substr(7)))
		if a.begins_with("--shots="): shots = Array(a.substr(8).split_floats(","))
		if a.begins_with("--out="): outp = a.substr(6)
		if a == "--auto": auto = true
		if a.begins_with("--cam="): dbg = Array(a.substr(6).split_floats(","))
		if a == "--fps": ui_fps = true
		if a.begins_with("--lk="): lk = Vector2(float(a.substr(5)), 0.0); lkon = true
		if a == "--dragtest": dragt()
		if a == "--prac": start.call_deferred("prac")
		if a == "--now": Gear.forced = Gear.local() + 1200.0
		if a.begins_with("--bow="): look.bow = int(a.substr(6))
		if a.begins_with("--rk="): rk[0] = int(a.substr(5))
		if a.begins_with("--sk="): sk = Array(a.substr(5).split(",")).map(func(q): return int(q))
		if a.begins_with("--sim="): mode = "nad"; sim_ = int(a.substr(6)); auto = true; outp = "x"
	if outp == "" and DisplayServer.get_name() != "headless": load_()
	scene(); sounds()
	var bd:= SBody.new(); add_child(bd); bd.setup({"bow": true, "deel": Color(Gear.DL[look.deel][2]), "skin": Color(1, 1, 1)}); var h:= Hat.new(); bd.add_child(h); h.setup(Color(COLS[look.hat][1])); h.rank(-1); bd.hat = h
	me = Archer.new(bd); me.place(Vector3.ZERO, Vector3.RIGHT); dress(); me.pose(0.016)
	for i in 3:
		var w:= SurWall.new(); add_child(w); w.position = Vector3([0.0, -5.8, 5.8][i], 0, TZ); w.build(20, 3); walls.append(w)
	wall = walls[0]
	for i in 4: spawn(i)
	bag ={}
	for i in 6:
		var L:= Lite.new(); add_child(L); L.setup(skin_(randi_range(0, 6))); var a:= Archer.new(L, false); a.q.resize(); var s:= -1.0 if i < 3 else 1.0; a.place(Vector3(s * (1.75 + 0.72 * (i % 3)), 0, TZ - 0.25 + 0.35 * (i % 3)), Vector3(-s * 0.25, 0, 1).normalized()); a.nk = 0.0; L.box(a.q.root, 1.6)
		for k in 3: a.pose(0.1)
		jud.append(a)
	ui = load("res://nd/su/sur_ui.gd").new(); ui.m = self; ui.set_process(false); var cl:= CanvasLayer.new(); add_child(cl); cl.add_child(ui)
	arw = MeshInstance3D.new(); arw.mesh = Bow.arrow_mesh(); arw.material_override = Bow.arrow_mat(); add_child(arw); arw.visible = false; outfit()
	trm = MeshInstance3D.new(); trm.mesh = ImmediateMesh.new(); trm.custom_aabb = AABB(Vector3(-30, -5, -100), Vector3(60, 40, 120)); trm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; trm.material_override = shd("shader_type spatial; render_mode unshaded, blend_add, cull_disabled, depth_draw_never; void fragment(){ ALBEDO=COLOR.rgb; ALPHA=COLOR.a*(1.-abs(UV.y*2.-1.)); }"); add_child(trm)
	neww(); goto_("menu"); mode = "nad" if auto else ""
	for a in NDG.args():
		if a.begins_with("--st="):
			var s:= a.substr(5); if s == "duel": rival(); start("duel")
			if s in ["find", "nadw", "rank"]: act(s)
			if s == "idle" or s == "aim": start("nad"); if s == "aim": act("shoot")
			if s.begins_with("make"): act("make"); mkt = int(s.substr(4))
			if s == "wear": act("wear")
			if s.begins_with("shop"): act("shop"); act("k" + s[4]); act("c" + s.substr(6))
			if s == "end": start("nad"); shot = 8; res = [1, 0, 1, 1, 0, 1, 1, 0]; next_()
			if s == "tie": start("nad"); shot = 8; res = [1, 0, 1, 0, 0, 1, 1, 0]; bots[1].res = [1, 0, 1, 1, 0, 0, 1, 0]; for i in [0, 2, 3]: bots[i].res = [0, 0, 1, 0, 0, 0, 1, 0]
			if s == "tie": next_()
var bag:={}
func draw_(k: String, of: Array) -> Variant:
	if (bag.get(k, []) as Array).is_empty(): var b:= of.duplicate(); b.shuffle(); bag[k] = b
	return (bag[k] as Array).pop_back()
func pick_(k: int, r: int) -> int:
	var L:= Gear.list(k); var t_:= clampi(int(r * 0.5 + randf_range(-0.4, 1.1)), 0, 3); var o:= range(L.size()).filter(func(i): return L[i][1] == t_ or L[i][1] == 4 and t_ >= 2 and r >= Gear.need(k, i))
	var w: Array = bag.get("g%d" % k, []); var f:= o.filter(func(i): return not i in w)
	if f.is_empty() and k == 0: f = range(L.size()).filter(func(i): return L[i][1] <= t_ and not i in w)
	var x: int = (o if f.is_empty() else f).pick_random(); w.append(x); bag["g%d" % k] = w; return x
func skin_(r: int) -> Dictionary:
	var fx:= []; for i in 11: fx.append(randf_range(-0.7, 0.7))
	var ab:= [0, 0, 0, 0]; var ln:= [randf_range(0.4, 1.6), randf_range(0.4, 1.6), randf_range(0.4, 1.6), randf_range(0.4, 1.6)]
	for i in 2 + 3 * r + randi_range(0, 2):
		var x: float = randf() * (ln[0] + ln[1] + ln[2] + ln[3]); var q:= 0; while q < 3 and x > ln[q]: x -= ln[q]; q += 1
		for z in 4: if ab[q] >= 10: q = (q + 1) % 4
		ab[q] += 1
	return{"deel": pick_(0, r), "boot": pick_(1, r), "bow": pick_(2, r), "hat": Color(COLS[draw_("hat", range(8))][1]), "tone": draw_("tone", [0, 0, 1, 1, 2, 2, 3, 4]), "face": draw_("face", range(8)), "fx": fx, "hair": draw_("hair", [0, 1, 1, 2, 2]), "beard": draw_("beard", [0, 0, 0, 1, 2, 3, 4]), "bt": randf(), "sc": randf_range(0.93, 1.07), "bulk": clampf(0.87 + ab[0] * 0.012 + randf_range(0.0, 0.1), 0.86, 1.08), "ab": ab}
func skill(ab: Array) -> float: return (ab[0] * 0.15 + ab[1] * 0.4 + ab[2] * 0.25 + ab[3] * 0.2) / 10.0
func names() -> Array: var a: Array = Gear.net.get("nm", []); return a if a.size() >= 8 else NMS
func ghosts(r: int) -> Array:
	var a: Array = Gear.net.get("sh", []); a = a.filter(func(q): return q is Dictionary and q.get("ab") is Array and q.ab.size() == 4 and q.get("lk") is Dictionary and absi(int(q.get("rk", 0)) - r) <= 1); a.shuffle(); return a
func ghost(c: Dictionary, g: Dictionary) -> void:
	var l: Dictionary = g.lk; for q in 3: c[["deel", "boot", "bow"][q]] = clampi(int(l.get(["deel", "boot", "bow"][q], 0)), 0, Gear.list(q).size() - 1)
	c.hat = Color(COLS[clampi(int(l.get("hat", 3)), 0, 7)][1]); c.tone = clampi(int(l.get("skin", 1)), 0, 5); c.face = clampi(int(l.get("face", 0)), 0, 7); c.hair = clampi(int(l.get("hair", 1)), 0, 2); c.beard = clampi(int(l.get("beard", 0)), 0, 4); c.bt = clampf(float(l.get("bt", 0.5)), 0.0, 1.0); c.ab = g.ab.map(func(x): return clampi(int(x), 0, 10))
	var f = l.get("fx", []); if f is Array and f.size() == 11: c.fx = f.map(func(x): return clampf(float(x), -1.0, 1.0))
func near_() -> int: return clampi(rk[0] + randi_range(-1, 1), 0, 8)
func dress() -> void:
	var s:= 0.0
	for x in sk: s += x
	var g:= clampf(s / 34.0, 0.0, 1.0); look.w = lerpf(0.06, 0.42, g); look.m = clampf(0.05 + sk[0] * 0.05 + g * 0.35, 0.0, 0.9)
	me.b.wear(look, 0.0); me.b.bulk = lerpf(0.86, 1.045, g); me.q.resize()
	outfit()
	var c:= Color(COLS[look.hat][1]).srgb_to_linear(); (me.b.hat.get_node("crown").material_override as ShaderMaterial).set_shader_parameter("base", Vector3(c.r, c.g, c.b))
func outfit() -> void:
	var o:= [int(look.deel), int(look.boot), int(look.bow)]; if st == "shop": o[tab] = pick
	me.b.wear_deel(Gear.DL[o[0]]); me.b.wear_boot(Gear.GL[o[1]]); me.bow.style(Gear.BW[o[2]]); if arw != null: Bow.dye(arw.material_override, Gear.BW[o[2]])
func shop_n() -> Array:
	if tab == 0: var a:= [int(look.deel) if int(look.deel) < 8 else plain]; a.append_array(range(8, Gear.DL.size())); return a
	return range(Gear.list(tab).size())
var plain:= 0
const LK:= ["deel", "boot", "bow"]
func has(k: int, i: int) -> bool: var t_: int = Gear.list(k)[i][1]; return t_ == 0 or (rk[0] >= Gear.need(k, i) if t_ == 4 else i in own[k])
func buy() -> void:
	if has(tab, pick): look[LK[tab]] = pick; sfx("grab"); smsg = "Өмслөө" if tab < 2 else "Авлаа"; smt = 1.6
	elif Gear.list(tab)[pick][1] == 4: smsg = RK[Gear.need(tab, pick)] + " цол авбал нээгдэнэ"; smt = 2.2
	elif Gear.alt() < Gear.price(tab, pick): smsg = "Алт хүрэхгүй байна"; smt = 1.8
	else: Gear.set_alt(Gear.alt() - Gear.price(tab, pick)); own[tab].append(pick); look[LK[tab]] = pick; clap(); smsg = "Авлаа!"; smt = 1.8
	if int(look.deel) < 8: plain = int(look.deel)
	save_(); outfit()
func ladder() -> Array:
	var g:= RandomNumberGenerator.new(); g.seed = 77; var o:= []
	for i in 40: var p:= int(2650.0 - 1850.0 * pow(i / 39.0, 0.75)) + g.randi_range(-14, 14); o.append([NMS[(i * 11 + 5) % NMS.size()], p, clampi(int((p - 800) / 215.0), 0, 8), false])
	if Gear.live: o = []; for q in Gear.net.get("top", []): if q is Array and q.size() == 3: o.append([str(q[0]), int(q[1]), clampi(int(q[2]), 0, 8), false])
	o.append(["Та", pt, rk[0], true]); o.sort_custom(func(x, y): return x[1] > y[1]); return o
func trace() -> void: print("%.1f %s %s shot %d res %s opp %s bots %s pt %d gain %d" % [gt, st, mode, shot, res, opp.res, bots.map(func(B): return "%s %s %s" % [B.s, B.res, B.tb]), pt, gain])
func save_() -> void:
	if outp != "": return
	if Gear.live:
		var lk_:={}; for q in ["deel", "boot", "bow", "hat", "skin", "face", "hair", "beard"]: lk_[q] = int(look[q])
		lk_["bt"] = snappedf(look.bt, 0.01); lk_["fx"] = (look.fx as Array).map(func(x): return snappedf(x, 0.01))
		Gear.send({"sv": {"look": look, "rk": rk[0], "sk": sk, "pts": pts, "pt": pt, "own": own, "plain": plain, "out": out_}, "rec": {"rk": rk[0], "pt": pt, "ab": sk, "lk": lk_}}); return
	var f:= ConfigFile.new(); f.set_value("a", "look", look); f.set_value("a", "rk", rk[0]); f.set_value("a", "sk", sk); f.set_value("a", "pts", pts); f.set_value("a", "pt", pt); f.set_value("a", "own", own); f.set_value("a", "plain", plain); f.set_value("a", "out", out_); f.save("user://sur.cfg")
static func same(x: Variant, d: Variant) -> Variant:
	if d is int: return int(x) if x is float or x is int else d
	if d is float: return float(x) if x is float or x is int else d
	if d is Array: return (x as Array).map(func(y): return float(y)) if x is Array and x.size() == d.size() else d
	return d
func load_() -> void:
	if Gear.live:
		var v = Gear.net.get("sv", null); if not v is Dictionary: return
		var lq = v.get("look", {}); if lq is Dictionary: for k in look: if lq.has(k): look[k] = same(lq[k], look[k])
		var ow_ = v.get("own", []); if ow_ is Array and ow_.size() == 3: own = ow_.map(func(a): return (a as Array).map(func(i): return int(i)))
		var s_ = v.get("sk", []); if s_ is Array and s_.size() == 4: sk = s_.map(func(i): return clampi(int(i), 0, 10))
		plain = clampi(int(v.get("plain", 0)), 0, 7); rk[0] = clampi(int(v.get("rk", 0)), 0, 8); pts = int(v.get("pts", 2)); pt = int(v.get("pt", 1000)); out_ = int(v.get("out", -1)); tip_ = false
		for q in 3: var K: String = LK[q]; look[K] = clampi(int(look[K]), 0, Gear.list(q).size() - 1)
		return
	var f:= ConfigFile.new()
	if f.load("user://sur.cfg") != OK: return
	var q = f.get_value("a", "look", {}); if q is Dictionary: for k in look: if q.has(k): look[k] = q[k]
	var ow = f.get_value("a", "own", []); if ow is Array and ow.size() == 3: own = ow
	plain = clampi(int(f.get_value("a", "plain", 0)), 0, 7); if int(look.deel) < 8: plain = int(look.deel)
	out_ = int(f.get_value("a", "out", -1)); pt = int(f.get_value("a", "pt", 1000)); var s = f.get_value("a", "sk", []); if s is Array and s.size() == 4: sk = s
	rk[0] = clampi(int(f.get_value("a", "rk", 0)), 0, 8); pts = int(f.get_value("a", "pts", 2)); tip_ = false
func shd(code: String, tex:={}) -> ShaderMaterial:
	var m:= ShaderMaterial.new(); m.shader = Shader.new(); m.shader.code = code
	for k in tex: m.set_shader_parameter(k, tex[k])
	return m
func put(mesh: Mesh, mat: Material, p: Vector3, sh:= true) -> MeshInstance3D:
	var i:= MeshInstance3D.new(); i.mesh = mesh; i.material_override = mat; i.position = p; add_child(i)
	if not sh: i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return i
func strip(R: float, y0: float, H: float, a0: float, a1: float, n: int, c: Vector3) -> ArrayMesh:
	var P:= PackedVector3Array(); var U:= PackedVector2Array(); var I:= PackedInt32Array()
	for i in n + 1: var a:= lerpf(a0, a1, float(i) / n); for y in 2: P.append(c + Vector3(sin(a) * R, y0 + y * H, cos(a) * R)); U.append(Vector2(a, 1.0 - y))
	for i in n: var k:= i * 2; I.append_array([k, k + 1, k + 2, k + 1, k + 3, k + 2])
	var q:= []; q.resize(Mesh.ARRAY_MAX); q[0] = P; q[Mesh.ARRAY_TEX_UV] = U; q[Mesh.ARRAY_INDEX] = I; var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, q); return m
func scene() -> void:
	add_child(cam); cam.near = 0.06; cam.far = 260.0
	var sun:= DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-44, 112, 0); sun.light_color = Color(1.0, 0.95, 0.85); sun.light_energy = 1.15; sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 15.0; sun.shadow_blur = 1.2; add_child(sun)
	var fill:= DirectionalLight3D.new(); fill.rotation_degrees = Vector3(-15, -20, 0); fill.light_color = Color(0.65, 0.78, 1.0); fill.light_energy = 0.55; add_child(fill)
	var we:= WorldEnvironment.new(); var e:= Environment.new(); we.environment = e; add_child(we); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.1, 0.4, 0.77); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.7, 0.78, 0.92); e.ambient_light_energy = 0.72
	var bk:= Body.tex("back"); var UN:= "shader_type spatial; render_mode unshaded, cull_disabled; uniform sampler2D t: source_color, filter_linear_mipmap; "
	put(strip(168.0, -14.0, 150.0, 0.0, TAU, 72, Vector3(0, 0, -20)), shd("shader_type spatial; render_mode unshaded, cull_disabled; uniform sampler2D hl: source_color, filter_linear_mipmap; float h(vec2 p){ return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5); } float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y); }\nvoid fragment(){ float u=abs(mod((UV.x-3.14159)/1.047198+1.65,2.)-1.); float y=(1.-UV.y)*150.-14.; float v=1.-(y+3.2)/62.; vec3 c=textureLod(hl,vec2(.003+u*.994,clamp(v,.003,.995)),0.).rgb; float e=atan(y,168.); vec3 sky=mix(vec3(.020,.205,.70),vec3(.008,.13,.56),smoothstep(.30,.75,e)); vec2 q=vec2(UV.x*5.+TIME*.006,e*11.); float f=n(q)*.5+n(q*2.1+3.)*.27+n(q*4.3+7.)*.15+n(q*8.7)*.08; float cl=smoothstep(.52,.80,f)*smoothstep(.27,.40,e)*(1.-smoothstep(.62,.80,e)); sky=mix(sky,vec3(.90,.94,1.),cl*.85); c=mix(c,sky,smoothstep(.22,.05,v)); ALBEDO=c; }", {"hl": Body.tex("hill")}), Vector3.ZERO, false)
	var cw:= Body.tex("crowd"); fest.append(put(strip(14.0, 0.0, 6.0, -PI * 0.56, PI * 0.56, 28, Vector3.ZERO), shd(UN + "void fragment(){ float u=abs(mod(UV.x*1.02+.30,2.)-1.); vec4 c=texture(t,vec2(u*.99+.005,UV.y*.985+.004)); ALBEDO=c.rgb*.97; ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.5; }", {"t": cw}), Vector3.ZERO, false))
	var cm:= shd(UN + "varying float w; void vertex(){ w=float(INSTANCE_ID%2); } void fragment(){ float u=w>.5?1.-UV.x:UV.x; vec4 c=texture(t,vec2(.335+u*.66,.500+UV.y*.485)); ALBEDO=c.rgb*.95; ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.5; }", {"t": cw}); var qm:= QuadMesh.new(); qm.size = Vector2(8.4, 2.75); var mm:= MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = qm; mm.instance_count = 18
	for i in 18: var s:= -1.0 if i < 9 else 1.0; mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, -s * PI * 0.5), Vector3(s * 19.0, 1.33, 3.0 - 8.4 * (i % 9))))
	var mi:= MultiMeshInstance3D.new(); mi.multimesh = mm; mi.material_override = cm; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi); fest.append(mi)
	var pm:= PlaneMesh.new(); pm.size = Vector2(380, 390)
	put(pm, shd("shader_type spatial; render_mode specular_disabled; uniform sampler2D di: source_color, filter_linear_mipmap_anisotropic, repeat_enable; uniform sampler2D gr: source_color, filter_linear_mipmap_anisotropic, repeat_enable; varying vec3 p; void vertex(){ p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }\nvec2 mr(vec2 u){ return abs(mod(u,2.)-1.); }\nvoid fragment(){ vec2 q=p.xz; float n=texture(di,mr(q*.13)).g; vec3 a=mix(texture(di,mr(q*vec2(.33,.55))).rgb,texture(di,mr(q.yx*.21+.37)).rgb,.45)*.74; vec3 b=mix(texture(gr,mr(q*vec2(.42,1.1))).rgb,texture(gr,mr(q.yx*vec2(.3,.8)+.2)).rgb,.4)*.60; float big=texture(di,mr(q*.021)).g; b=mix(b,b*vec3(1.25,1.12,.8),smoothstep(.45,.75,big)*.6);\n float nn=(n-.55); float k=smoothstep(-.12,.12,min(1.5+nn-abs(q.y-.15),8.4+nn-abs(q.x))); k=max(k,smoothstep(-.15,.15,min(2.6+nn-abs(q.y+75.2),16.+nn-abs(q.x)))); vec3 c=mix(b,a,k);\n float w=0.; float fw=fwidth(q.y)+.004; w=1.-smoothstep(.035,.035+fw,abs(q.y+.62)); w*=step(abs(q.x),8.3); float lx=min(abs(abs(q.x)-2.9),abs(abs(q.x)-8.7)); float fx=fwidth(q.x)+.004; w=max(w,(1.-smoothstep(.03,.03+fx,lx))*step(q.y,-72.)*step(-78.,q.y)); w=max(w,(1.-smoothstep(.035,.035+fw,abs(q.y+72.)))*step(abs(q.x),14.)); w=max(w,(1.-smoothstep(.035,.035+fw,abs(q.y+75.)))*step(abs(q.x),14.)*.8);\n c=mix(c,vec3(.80,.78,.72),w*.85*(.6+n*.6)); float d=length(q-vec2(0.,-20.)); c=mix(c,c*vec3(.86,1.10,.72),1.-k); c=mix(c,vec3(.215,.335,.030),smoothstep(45.,140.,d)*.85*(1.-k)); ALBEDO=c; ROUGHNESS=1.; }", {"di": Body.tex("dirt"), "gr": Body.tex("grass")}), Vector3(0, 0, -60), false)
	var gm:= shd("shader_type spatial; render_mode cull_disabled; uniform sampler2D di: source_color, filter_linear_mipmap, repeat_enable; varying vec3 q; void vertex(){ q=VERTEX; }\nvoid fragment(){ vec3 c=COLOR.rgb; float k=COLOR.a; float ang=atan(q.x,q.z); vec2 u=vec2(ang*1.6,q.y*.7+length(q.xz)*.4);\n if(k>.4&&k<.6){ float n=texture(di,u*.9).g; float m=texture(di,u*.23+.3).g; c*=.80+.30*n+.16*(m-.5); float st=smoothstep(.55,.0,q.y)*smoothstep(.35,.75,m); c=mix(c,vec3(.36,.29,.19),st*.45); float sm=abs(fract(ang*1.2732+.25)-.5); if(q.y<1.35) c*=1.-.22*(1.-smoothstep(.006,.018,sm)); ROUGHNESS=.95; SPECULAR=.15; }\n else if(k>.6&&k<.9){ float w=texture(di,u*2.).g; c*=.75+.5*w; ROUGHNESS=.8; SPECULAR=.2; }\n else if(k>.9){ c*=.7+.6*step(.5,fract((ang*9.+q.y*14.))); ROUGHNESS=1.; SPECULAR=.1; }\n else { c*=.78+.42*texture(di,vec2(q.x*1.7+q.z*.6,q.y*.35)).g; ROUGHNESS=.7; SPECULAR=.3; }\n float ao=mix(.55,1.,smoothstep(-.05,.55,q.y)); ALBEDO=c*ao; }", {"di": Body.tex("dirt")})
	var gs:= [[Vector3(-27, 0, -104), 0], [Vector3(-15.5, 0, -99), 0], [Vector3(-6, 0, -108), 0], [Vector3(6.5, 0, -102), 0], [Vector3(16, 0, -107), 0], [Vector3(28, 0, -100), 0], [Vector3(-17, 0, 25), 1], [Vector3(-7.5, 0, 31), 1], [Vector3(3.5, 0, 26), 1], [Vector3(14, 0, 32), 1], [Vector3(-30, 0, 34), 1], [Vector3(-44, 0, -34), 2], [Vector3(46, 0, -46), 3]]
	var gme:= load_mesh("ger")
	for side in 4:
		var gg:= gs.filter(func(x): return x[1] == side)
		var g3:= MultiMesh.new(); g3.transform_format = MultiMesh.TRANSFORM_3D; g3.mesh = gme; g3.instance_count = gg.size(); var sh:= MultiMesh.new(); sh.transform_format = MultiMesh.TRANSFORM_3D; var sq:= PlaneMesh.new(); sq.size = Vector2(10.5, 10.5); sh.mesh = sq; sh.instance_count = gg.size(); var sk_:= MultiMesh.new(); sk_.transform_format = MultiMesh.TRANSFORM_3D; var q2:= QuadMesh.new(); q2.size = Vector2(2.6, 5.4); q2.center_offset = Vector3(0, 2.6, 0); sk_.mesh = q2; sk_.instance_count = gg.size()
		for i in gg.size():
			var p: Vector3 = gg[i][0]; var ry: float = [atan2(-p.x, 100.0 + p.z * 0.2) * 0.7, PI + atan2(p.x, p.z) * 0.8, PI * 0.5, -PI * 0.5][gg[i][1]] + sin((i + side * 7) * 2.3) * 0.12; var sc:= 1.0 + 0.09 * sin((i + side * 7) * 3.7); var b:= Basis(Vector3.UP, ry).scaled(Vector3(sc, sc * (1.0 + 0.03 * cos(i * 1.9)), sc)); g3.set_instance_transform(i, Transform3D(b, p)); sh.set_instance_transform(i, Transform3D(Basis(), p + Vector3(-0.5, 0.02, 0.3))); sk_.set_instance_transform(i, Transform3D(Basis(), p + b * Vector3(0.12, 3.6, 0.22)))
		for q in [[sh, shd("shader_type spatial; render_mode unshaded, depth_draw_never; void fragment(){ float r=length(UV-.5)*2.; ALBEDO=vec3(.02,.03,.0); ALPHA=.62*(1.-smoothstep(.52,1.,r)); }")], [g3, gm], [sk_, shd("shader_type spatial; render_mode unshaded, depth_draw_never, cull_disabled; varying float id; float h(vec2 p){ return fract(sin(dot(p,vec2(12.98,78.23)))*43758.5); } float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+1.),f.x),f.y); }\n\tvoid vertex(){ id=float(INSTANCE_ID); vec3 w=MODEL_MATRIX[3].xyz; vec3 d=normalize(vec3(CAMERA_POSITION_WORLD.x-w.x,0.,CAMERA_POSITION_WORLD.z-w.z)); vec3 x=cross(vec3(0.,1.,0.),d); vec3 p=w+x*VERTEX.x+vec3(0.,VERTEX.y,0.); POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.); }\n\tvoid fragment(){ float y=1.-UV.y; float t=TIME*.35+id*3.1; float bend=y*y*.55*sin(id*1.7+TIME*.11)+.10*sin(y*5.-TIME*.9+id)*y; float x=(UV.x-.5-bend*.6)*2.; float w=mix(.055,.60,pow(y,.8)); float a=1.-smoothstep(.2,1.,abs(x)/w); float m=n(vec2(x*2.2+id,y*4.-t*2.2))*.6+n(vec2(x*5.,y*9.-t*4.))*.4; ALBEDO=vec3(.80,.82,.86); ALPHA=a*smoothstep(.15,.75,m+.25*(1.-y))*.75*(1.-smoothstep(.45,1.,y))*smoothstep(0.,.03,y); }")]]:
			var mi2:= MultiMeshInstance3D.new(); mi2.multimesh = q[0]; mi2.material_override = q[1]; mi2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi2.extra_cull_margin = 8.0; add_child(mi2)
	var tq:= QuadMesh.new(); tq.size = Vector2(1, 1); tq.center_offset = Vector3(0, 0.5, 0); var tl:= []; var rn:= RandomNumberGenerator.new(); rn.seed = 21
	for q in [[-39, -116, 0], [-35, -121, 1], [-31.5, -115, 0], [-21.5, -117, 1], [-10.8, -119, 0], [-1.0, -121, 1], [11.5, -118, 0], [13.6, -122, 1], [22, -116, 0], [34, -114, 0], [37.5, -120, 1], [42, -115, 0], [-48, -108, 0], [50, -106, 1], [-37, 42, 0], [-24, 41, 1], [-21.5, 45, 0], [-12, 44, 0], [-2, 43, 1], [8.8, 42, 0], [21, 41, 1], [24, 45, 0], [30, 38, 0], [-52, -20, 0], [-55, -50, 1], [-50, -72, 0], [54, -20, 1], [56, -62, 0], [51, -84, 1], [58, 8, 0], [-56, 12, 1]]: tl.append([Vector3(q[0], 0, q[1]), q[2], rn.randf_range(7.5, 12.5)])
	for i in 26: var a_:= rn.randf() * TAU; var r_:= rn.randf_range(34.0, 62.0); var p_:= Vector3(sin(a_) * r_, 0, cos(a_) * r_ - (0.0 if cos(a_) > 0.0 else 58.0)); if absf(p_.x) > 7.0 or p_.z > 0.0: tl.append([p_, 2, rn.randf_range(2.2, 4.2)])
	var tm_:= MultiMesh.new(); tm_.transform_format = MultiMesh.TRANSFORM_3D; tm_.use_custom_data = true; tm_.mesh = tq; tm_.instance_count = tl.size() * 2
	for i in tl.size():
		for j in 2: var hh: float = tl[i][2]; tm_.set_instance_transform(i * 2 + j, Transform3D(Basis(Vector3.UP, i * 1.7 + j * PI * 0.5).scaled(Vector3(hh * 0.6, hh, hh * 0.6)), tl[i][0] - Vector3(0, hh * 0.012, 0))); tm_.set_instance_custom_data(i * 2 + j, Color(tl[i][1], rn.randf(), 0, 0))
	var tm2:= MultiMeshInstance3D.new(); tm2.multimesh = tm_; tm2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; tm2.extra_cull_margin = 10.0; add_child(tm2)
	tm2.material_override = shd("shader_type spatial; render_mode unshaded, cull_disabled; uniform sampler2D t: source_color, filter_linear_mipmap; varying float k; varying float r; void vertex(){ k=INSTANCE_CUSTOM.x; r=INSTANCE_CUSTOM.y; VERTEX.x+=sin(TIME*1.1+r*20.)*.012*VERTEX.y*VERTEX.y; } void fragment(){ vec4 c=texture(t,vec2((k+clamp(UV.x,.01,.99))/3.,UV.y)); ALBEDO=c.rgb*mix(vec3(.62,.66,.60),vec3(1.05,1.02,.9),r)*mix(.6,1.,smoothstep(1.,.7,UV.y)); ALPHA=c.a; ALPHA_SCISSOR_THRESHOLD=.42; }", {"t": Body.tex("tree")})
	var ct_:= load_mesh("cart")
	for q in [[Vector3(-12.2, 0, 21.5), 2.5], [Vector3(-11.0, 0, -94), 1.1], [Vector3(20.5, 0, -97), -0.7], [Vector3(9.0, 0, 24.5), 0.6]]: var o:= put(ct_, gm, q[0], false); o.rotation.y = q[1]
	var pc:= CylinderMesh.new(); pc.top_radius = 0.035; pc.bottom_radius = 0.05; pc.height = 6.0; pc.radial_segments = 8; var wm:= StandardMaterial3D.new(); wm.albedo_color = Color(0.38, 0.2, 0.09); var fm:= PlaneMesh.new(); fm.size = Vector2(1.9, 1.2); fm.subdivide_width = 12; fm.subdivide_depth = 3; fm.orientation = PlaneMesh.FACE_Z; fm.center_offset = Vector3(0.95, 0, 0)
	for q in [[Vector3(-17.0, 0, -73), 0], [Vector3(17.0, 0, -73), 1], [Vector3(-3.2, 0, -79.5), 0], [Vector3(3.2, 0, -79.5), 1], [Vector3(-16.5, 0, -40), 1], [Vector3(16.5, 0, -40), 0], [Vector3(-16.5, 0, -14), 0], [Vector3(16.5, 0, -14), 1]]:
		put(pc, wm, q[0] + Vector3(0, 3, 0)); var m:= shd("shader_type spatial; render_mode cull_disabled; uniform vec3 c; uniform sampler2D o; uniform float tm; uniform float pw; void vertex(){ float k=UV.x; float s=sin(k*7.-tm*(4.+pw*2.))*.16*k*(.4+min(pw,3.)*.3); VERTEX.z+=s; VERTEX.y-=k*k*(1.1-min(pw,3.)*.33)*.8; } void fragment(){ vec2 u=(UV-vec2(.42,.5))*vec2(1.58,1.)*1.25+.5; float g=step(0.,u.x)*step(u.x,1.)*step(0.,u.y)*step(u.y,1.)*texture(o,u).g; float b=step(.94,max(abs(UV.y-.5)*2.,UV.x)); ALBEDO=mix(c,vec3(.85,.80,.66),max(g,b)); ROUGHNESS=.7; }", {"o": Body.tx("orn"), "c": Vector3(0.02, 0.07, 0.36) if q[1] == 0 else Vector3(0.42, 0.02, 0.02)}); var f:= put(fm, m, q[0] + Vector3(0, 5.3, 0)); fgl.append(f)
	var sm:= CylinderMesh.new(); sm.top_radius = 0.19; sm.bottom_radius = 0.17; sm.height = 0.36; var smm:= StandardMaterial3D.new(); smm.albedo_color = Color(0.45, 0.2, 0.08)
	for q in SEAT: fest.append(put(sm, smm, (q as Vector3) + Vector3(0, 0.18, 0.06)))
func load_mesh(n: String) -> ArrayMesh:
	var b:= FileAccess.get_file_as_bytes(NDG.at("su", n)); var nv:= b.decode_u32(0); var nt:= b.decode_u32(4); var o:= 8; var a:= []; a.resize(Mesh.ARRAY_MAX); a[0] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12; a[1] = b.slice(o, o + nv * 12).to_vector3_array(); o += nv * 12; a[Mesh.ARRAY_COLOR] = b.slice(o, o + nv * 16).to_color_array(); o += nv * 24; a[Mesh.ARRAY_INDEX] = b.slice(o, o + nt * 12).to_int32_array()
	var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m
var fest: Array = []; var fulls:= -1
func full() -> bool: return mode == "nad" or mode == "" and Gear.nad_left() > 0.0
func field() -> void:
	var f:= full(); var v:= (2 if f else 0) + (1 if f or mode == "duel" else 0)
	if v == fulls: return
	var was:= fulls; fulls = v; for n in fest: n.visible = f
	for a in jud: a.hide(v == 0)
	walls[1].visible = f; walls[2].visible = f
	if not f or was < 2: benches(); crew()
	for B in bots: B.a.hide(not f); B.n.visible = false
	if f: snd.murmur.play()
	else: snd.murmur.stop()
func sounds() -> void:
	for fn in ["snd", "snd2"]:
		var b:= FileAccess.get_file_as_bytes(NDG.at("su", fn)); var hl:= b.decode_u32(0); var h: Dictionary = JSON.parse_string(b.slice(4, 4 + hl).get_string_from_utf8())
		for k in h:
			var s:= AudioStreamWAV.new(); s.format = AudioStreamWAV.FORMAT_16_BITS; s.mix_rate = 22050; s.data = b.slice(4 + hl + int(h[k][0]), 4 + hl + int(h[k][0]) + int(h[k][1]))
			if k == "murmur": s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_end = int(h[k][1]) / 2
			var p:= AudioStreamPlayer.new(); p.stream = s; add_child(p); snd[k] = p
	var vl:={"murmur": -17.0, "clap": -5.0, "twang": -5.0, "whoosh": -8.0, "knock": -2.0, "grass": -7.0, "creak": -12.0}; for q in vl: snd[q].volume_db = vl[q]
	var tb:= AudioStreamPlayer.new(); tb.stream = snd.twang.stream; tb.volume_db = -20.0; add_child(tb); snd.far = tb
func clap(v:= 0.0) -> void: snd.clap.volume_db = (-5.0 if full() else -15.0) + v; sfx("clap")
func sfx(k: String) -> void: snd[k].pitch_scale = randf_range(0.94, 1.06); snd[k].play()
const LANE:= [-3.1, 3.4]; const SEAT:= [Vector3(-3.6, 0, 4.4), Vector3(-0.9, 0, 4.9), Vector3(4.0, 0, 4.4), Vector3(-6.4, 0, 4.0), Vector3(6.8, 0, 4.2)]
func spawn(i: int) -> void:
	var L:= Lite.new(); add_child(L); L.setup(skin_(0)); var a:= Archer.new(L); var n:= Label3D.new(); n.font_size = 34; n.pixel_size = 0.0042; n.outline_size = 10; n.modulate = Color(1, 0.95, 0.8); n.outline_modulate = Color(0.08, 0.05, 0.03); n.no_depth_test = false; add_child(n)
	var ar:= MeshInstance3D.new(); ar.mesh = Bow.arrow_mesh(); ar.material_override = Bow.arrow_mat(); ar.visible = false; add_child(ar)
	var B:={"a": a, "n": n, "s": "", "t": 0.0, "lane": -1, "seat": -1, "left": 2, "res": [], "tb": [], "rk": 0, "ab": [0, 0, 0, 0], "ar": ar, "sp": 1.0, "sk": 0.5, "acc": 0.0, "f": {}}; bots.append(B); person(B)
	if i < 2 and nad_on(): B.lane = i; a.place(Vector3(LANE[i], 0, 0), Vector3.RIGHT); B.s = "nock"; B.t = -randf() * 2.5; B.left = 1 + randi() % 2; a.nk = 0.0
	else: B.seat = i; a.place(SEAT[i], Vector3(0, 0, -1)); B.s = "sit"; a.sit = 1.0; a.nk = 0.0; B.t = randf() * 4.0
	for k in 4: a.pose(0.08)
	n.position = a.q.j[Body.HD] + Vector3(0, 0.36, 0)
func nad_on() -> bool: return mode == "nad" or Gear.nad_left() > 0.0 and full()
var tie:= 0; var alive: Array = []; var win:= -2; var tb: Array = []; var out_:= -1
func can() -> bool: return Gear.nad_left() > 0.0 and Gear.nad_id() != out_
func entrants() -> void:
	tie = 0; alive = []; win = -2; tb = []; benches(); bag ={"g0": [int(look.deel)]}; var ro:= [0, 0, -1, 1]; ro.shuffle(); var gs:= ghosts(rk[0])
	for i in 4:
		var B: Dictionary = bots[i]; person(B, clampi(rk[0] + ro[i], 0, 8), gs.pop_back() if not gs.is_empty() else{}); B.res = []; B.tb = []
		if i < 2: B.lane = i; B.seat = -1; B.s = "nock"; B.t = -randf() * 1.5; B.left = 2; B.a.sit = 0.0; B.a.place(Vector3(LANE[i], 0, 0), Vector3.RIGHT); for k in 4: B.a.pose(0.08)
func want(B: Dictionary) -> bool:
	if mode != "nad": return true
	if st == "end": return false
	return B.res.size() < mini(shot + 1, 8) if tie == 0 else bots.find(B) in alive and B.tb.size() < tie
func score(B: Dictionary) -> void:
	if mode != "nad" or not want(B): return
	(B.res if tie == 0 else B.tb).append(1 if B.hit else 0); if B.hit and st in ["idle", "aim"]: clap(-9.0)
func fill() -> void:
	for i in 4:
		var B: Dictionary = bots[i]; if not B.f.is_empty() and not B.f.has("sc"): B.f.sc = true; score(B)
		if tie == 0: while B.res.size() < mini(shot, 8): B.res.append(1 if randf() < B.sk else 0)
		elif i in alive: while B.tb.size() < tie: B.tb.append(1 if randf() < B.sk else 0)
func hits(i: int) -> int: return (res if i < 0 else bots[i].res).count(1)
func tbs(i: int) -> Array: return tb if i < 0 else bots[i].tb
func rank_(i: int) -> int: return hits(i) * 1000 + tbs(i).count(1) * 10 + (5 if i == win else 0)
func table() -> Array: var o:= [-1, 0, 1, 2, 3]; o.sort_custom(func(x, y): return rank_(x) > rank_(y) if rank_(x) != rank_(y) else x < y); return o
func judged() -> bool:
	if tie == 0: var b:= hits(table()[0]); alive = range(-1, 4).filter(func(i): return hits(i) == b)
	else: var ok:= alive.filter(func(i): return tbs(i).back() == 1); if not ok.is_empty(): alive = ok
	while alive.size() > 1 and not -1 in alive:
		for i in alive: bots[i].tb.append(1 if randf() < bots[i].sk else 0)
		var ok:= alive.filter(func(i): return tbs(i).back() == 1); if not ok.is_empty(): alive = ok
	if alive.size() == 1: win = alive[0]; return true
	tie += 1; return false
func crew() -> void:
	if nad_on():
		if mode == "nad" and tie > 0:
			for i in 4: if bots[i].lane >= 0 and bots[i].s == "nock" and not i in alive: bots[i].s = "leave"; bots[i].ph = 0
		for l in 2: if not bots.any(func(o): return o.lane == l): call_next(l)
	else:
		for B in bots: if B.lane >= 0 and B.s in ["walk", "turn", "nock"]: B.s = "leave"; B.ph = 0
func benches() -> void:
	for i in bots.size(): var B: Dictionary = bots[i]; B.lane = -1; B.seat = i; B.s = "sit"; B.t = randf() * 4.0; B.f ={}; B.ar.visible = false; var a: Archer = B.a; a.sit = 1.0; a.nk = 0.0; a.up = 0.0; a.dr = 0.0; a.cel = 0.0; a.walk = 0.0; a.bow.arrow.visible = false; a.place(SEAT[i], Vector3(0, 0, -1)); for k in 3: a.pose(0.08)
func person(B: Dictionary, r:= -1, g:={}) -> void:
	if r < 0: r = near_()
	if not g.is_empty(): r = clampi(int(g.get("rk", r)), 0, 8)
	var c:= skin_(r)
	if not g.is_empty(): ghost(c, g)
	(B.a.b as Lite).paint(c); B.a.q.resize(); B.a.bow.style(Gear.BW[c.bow]); B.rk = r; B.ab = c.ab; B.n.text = str(g.n) if g.has("n") else draw_("name", names()); B.sp = randf_range(0.9, 1.15); B.sk = clampf(0.17 + 0.7 * skill(c.ab) + randf_range(-0.03, 0.03), 0.1, 0.95); B.left = 2
func go_to(a: Archer, g: Vector3, sp: float, dt: float) -> bool:
	var v:= g - a.q.root; v.y = 0.0; var L:= v.length(); a.walk = move_toward(a.walk, 1.0 if L > 0.12 else 0.0, dt * 4.0)
	if L > 0.03: a.q.root += v / L * minf(L, sp * dt); a.q.f = a.q.f.slerp((v / L + Vector3(0.001, 0, 0)).normalized(), 1.0 - exp(-dt * 7.0)).normalized()
	return L < 0.12
func turn_(a: Archer, f: Vector3, dt: float) -> bool: a.walk = 0.0; a.q.f = a.q.f.slerp(f, 1.0 - exp(-dt * 6.0)).normalized(); return a.q.f.dot(f) > 0.985
func bot(B: Dictionary, dt: float) -> void:
	var a: Archer = B.a; B.t += dt * B.sp; a.cel = move_toward(a.cel, 0.0, dt * 2.0); a.sad = move_toward(a.sad, 0.0, dt * 1.5); if st == "end" and mode == "nad" and win >= 0 and bots[win] == B and B.s in ["nock", "after", "leave"] and t < 5.0: B.s = "nock"; B.t = 0.0; a.nk = 0.0; a.up = 0.0; a.dr = 0.0; a.cel = minf(1.0, a.cel + dt * 4.0); return
	match B.s:
		"walk":
			a.nk = move_toward(a.nk, 0.0, dt * 3.0); a.sit = move_toward(a.sit, 0.0, dt * 2.0)
			if a.sit < 0.3 and go_to(a, Vector3(LANE[B.lane], 0, 0), 1.35, dt): B.s = "turn"
		"turn":
			if turn_(a, Vector3.RIGHT, dt): B.s = "nock"; B.t = 0.0
		"nock":
			a.q.f = Vector3.RIGHT; a.bow.arrow.visible = B.t > 0.7; a.nk = smoothstep(0.7, 1.5, B.t); a.up = 0.0; a.dr = 0.0; if B.t > 2.2: if want(B): B.s = "raise"; B.t = 0.0
		"raise":
			var td:= lerpf(1.7, 0.8, B.ab[0] / 10.0); a.up = smoothstep(0.0, 0.9, B.t); a.dr = smoothstep(0.7, 0.7 + td, B.t); a.A = Vector3(0, 0.07, -1).normalized(); a.trem = Vector3(sin(B.t * 31.0), cos(B.t * 27.0), 0) * lerpf(0.02, 0.003, B.ab[1] / 10.0) * a.dr; if B.t > 1.6 + td:
				if want(B): loose_bot(B)
				else: B.s = "nock"; B.t = 1.6
		"after":
			a.dr = 0.0; a.up = 1.0 - smoothstep(0.9, 1.7, B.t)
			if B.t > 1.5 and B.hit: a.cel = 0.8 * smoothstep(1.5, 1.9, B.t) * (1.0 - smoothstep(3.0, 3.5, B.t))
			elif B.t > 1.5: a.sad = 1.0 if B.t < 3.0 else 0.0
			if B.t > 3.5:
				B.left -= 1; B.t = 0.0; B.s = "nock" if B.left > 0 and nad_on() else "leave"; B.ph = 0
		"leave":
			a.nk = 0.0; a.bow.arrow.visible = false; var s:= signf(LANE[B.lane]); if B.lane >= 0 and B.ph == 0 and go_to(a, Vector3(LANE[B.lane] + s * 0.6, 0, 2.3), 1.35, dt): B.ph = 1
			if B.ph == 1 and (mode == "nad" or go_to(a, Vector3(s * 12.8, 0, 3.0), 1.5, dt)): B.lane = -1; B.s = "come"; if mode != "nad": person(B)
		"come":
			if B.seat < 0:
				for i in SEAT.size(): if not bots.any(func(o): return o.seat == i): B.seat = i; break
			elif go_to(a, SEAT[B.seat], 1.35, dt): B.s = "sitd"
		"sitd":
			if turn_(a, Vector3(0, 0, -1), dt): B.s = "sit"; B.t = 0.0
		"sit": a.nk = 0.0; a.sit = move_toward(a.sit, 1.0, dt * 1.6)
func call_next(l: int) -> void:
	var w:= bots.filter(func(o): return o.s == "sit" and want(o)); if w.is_empty(): return
	w.sort_custom(func(x, y): return x.t > y.t); w[0].lane = l; w[0].seat = -1; w[0].s = "walk"; w[0].left = 2
func loose_bot(B: Dictionary) -> void:
	var a: Archer = B.a; a.bow.arrow.visible = false; a.nk = 0.0; a.trem = Vector3.ZERO; B.s = "after"; B.t = 0.0; B.hit = randf() < B.sk
	if st in ["idle", "menu", "aim", "nadw", "rank"]: snd.far.pitch_scale = randf_range(0.85, 1.1); snd.far.play()
	var w: SurWall = walls[B.lane + 1]; var p:= a.bow.transform * Vector3(0, 0, 0); var tx:= w.position.x + randf_range(-0.8, 0.8) * w.width() * 0.5 if B.hit else w.position.x + (1.0 if randf() < 0.5 else -1.0) * (w.width() * 0.5 + randf_range(0.1, 0.5)); var ty:= randf_range(0.06, w.top() * 0.85) if B.hit else randf_range(0.05, 0.9); var T:= lerpf(1.5, 1.15, B.ab[0] / 10.0)
	B.f ={"p": p, "v": Vector3((tx - p.x) / T, (ty - p.y) / T + 4.9 * T, (TZ - p.z) / T), "t": 0.0, "T": T, "w": w}; (B.ar as MeshInstance3D).visible = true
func aim_tf(p: Vector3, d: Vector3) -> Transform3D: var x:= d.normalized(); var z:= x.cross(Vector3.UP).normalized(); return Transform3D(Basis(x, z.cross(x), z), p - x * 0.92)
func people(dt: float) -> void:
	tick += 1; field()
	if tick % 30 == 0 and full(): crew()
	for i in (bots.size() if full() else 0):
		var B: Dictionary = bots[i]
		if not B.f.is_empty():
			var f: Dictionary = B.f; f.t += dt; var tt: float = minf(f.t, f.T); (B.ar as Node3D).transform = aim_tf(f.p + f.v * tt + Vector3(0, -4.9 * tt * tt, 0), f.v + Vector3(0, -9.8 * tt, 0))
			if f.t >= f.T and not f.has("d"):
				f.d = true; if not f.has("sc"): f.sc = true; score(B)
				if B.hit: var w: SurWall = f.w; w.strike(w.to_local(f.p + f.v * f.T + Vector3(0, -4.9 * f.T * f.T, 0)), f.v)
			if f.t > f.T + 1.0: B.ar.visible = false; B.f ={}; if f.w.dyn.count(0) < 40: f.w.build(f.w.cols, f.w.rows)
		bot(B, dt); B.acc += dt
		var far:= st in ["fly", "hit", "ohit"]; if (tick + i) % (2 if not far else 8) == 0: B.a.pose(minf(B.acc, 0.1)); B.acc = 0.0; B.n.position = B.a.q.j[Body.HD] + Vector3(0, 0.36, 0)
		B.a.hide(B.a.q.root.distance_to(Vector3(cp.x, 0, cp.z)) < 1.25 or st == "shop" and absf(B.a.q.root.x) < 3.2 or st in ["make", "wear", "shop"] and B.a.q.root.x > 1.0)
		B.n.visible = B.a.b.visible and st in ["idle", "menu", "nadw", "rank", "end", "opp"] and B.s != "leave" and B.n.position.distance_to(cp) > 3.0
	ucel = move_toward(ucel, 0.0, dt * 0.28) if ucel > 0.0 else 0.0; uout = maxf(0.0, uout - dt * 0.4); var near:= st in ["fly", "hit", "ohit"]
	if (near or tick % 6 == 0) and fulls > 0:
		for i in 6:
			if near and (tick + i) % 2: continue
			var a: Archer = jud[i]; a.cel = move_toward(a.cel, 1.0 if ucel > 0.12 else 0.0, 0.12); a.out = move_toward(a.out, 1.0 if uout > 0.2 else 0.0, 0.1); a.pose(0.033 if near else 0.1)
	for w in walls: w.step(minf(dt, 0.033))
func neww() -> void:
	var m: float = EV[mini(rk[0], 8)][2]; wind = Vector2(randf_range(0.35, 1.0) * m * (1.0 if randf() < 0.5 else -1.0), randf_range(-0.4, 0.4) * m); wind.x = snappedf(wind.x, 0.1); wb = wind.x
func goto_(s: String) -> void: st = s; t = 0.0
func act(k: String) -> void:
	match k:
		"go": if can(): start("nad")
		"nadw": goto_("nadw")
		"now" when not Gear.live: Gear.forced = Gear.local() + Gear.LONG; field(); clap()
		"rank": goto_("rank")
		"prac": start("prac")
		"find": rival(); goto_("find")
		"again":
			if mode == "duel": act("find")
			elif mode == "nad" and not can(): act("menu"); act("nadw")
			else: start(mode)
		"home" when Gear.live: save_(); NDG.out()
		"home": NDG.out()
		"menu":
			goto_("menu"); mode = "nad" if auto else ""; tie = 0; if opp.has("a"): opp.a.hide(true); opp.n.visible = false
			me.up = 0.0; me.dr = 0.0; me.cel = 0.0
		"make": goto_("make"); mkt = 0
		"wear": goto_("wear"); mky = 0.3
		"shop": goto_("shop"); mky = 0.3; act("k0")
		"buy": if st == "shop": buy()
		"done": save_(); goto_("menu"); dress()
		"shoot": if st == "idle" and t > 0.15: sp0 = cp; sl0 = ct; lk = Vector2.ZERO; lkt = 9.0; lkon = false; goto_("aim"); hold = 0.0; relt = 0.0; aim = Vector2(randf_range(0.7, 1.5) * (1.0 if randf() < 0.5 else -1.0), randf_range(0.9, 1.7)); trem = Vector2.ZERO
		"rnd": look.face = randi() % 8; look.skin = [0, 1, 1, 2, 2, 3, 4][randi() % 7]; look.hair = randi() % 5; look.beard = [0, 0, 1, 2, 3, 4][randi() % 6]; look.bt = randf(); for i in 11: look.fx[i] = snappedf(randf_range(-0.7, 0.7), 0.01)
		"zero": for q in sld(): if q[2] >= 0: look.fx[q[2]] = 0.0
	if k in ["rnd", "zero"]: mkdirty = true
	if k.begins_with("+") and pts > 0 and sk[int(k)] < 10: sk[int(k)] += 1; pts -= 1; sfx("grab"); mkdirty = true
	if k.begins_with("t") and st == "make": mkt = int(k.substr(1))
	if k.begins_with("o") and st == "make": look[MKK[mkt]] = int(k.substr(1)); mkdirty = true
	if k.begins_with("d") and k.length() == 2: look.deel = int(k.substr(1)); plain = look.deel; dress()
	if k.length() == 2 and k[0] == "k" and st == "shop": tab = int(k[1]); pick = int(look[LK[tab]]); outfit()
	if k.begins_with("c") and st == "shop": pick = clampi(int(k.substr(1)), 0, Gear.list(tab).size() - 1); outfit()
	if k.begins_with("h") and k.length() == 2: look.hat = int(k.substr(1)); dress()
var mode:= ""; var opp:={"res": [], "rk": 0, "name": ""}; var pt:= 1000; var gain:= 0; var made:= [0, 0]
func start(m: String) -> void:
	mode = m; tip_ = tip_ and rk[0] == 0; res = []; marks = []; shot = 0; made = [0, 0]; opp.res = []; ground_clear(); neww(); field(); for w in walls: w.build(20, 3)
	if m == "nad": entrants()
	if opp.has("a"): opp.a.hide(m != "duel"); opp.n.visible = m == "duel"
	next_()
func maxw() -> float: return EV[mini(rk[0], 8)][2]
func rival() -> void:
	opp.rk = clampi(rk[0] + randi_range(-1, 1), 0, 8); opp.name = names().pick_random(); var gs:= ghosts(rk[0]); var g: Dictionary = gs[0] if not gs.is_empty() else{}
	if g.has("n"): opp.name = str(g.n); opp.rk = clampi(int(g.rk), 0, 8)
	opp.pt = maxi(400, pt + randi_range(-120, 120)); bag ={"g0": [int(look.deel)]}; var c:= skin_(opp.rk)
	if not g.is_empty(): ghost(c, g)
	opp.ab = c.ab; opp.p = clampf(0.38 + 0.74 * skill(c.ab) + randf_range(-0.04, 0.04), 0.3, 0.92)
	if not opp.has("a"):
		var L:= Lite.new(); add_child(L); L.setup(c); opp.a = Archer.new(L); var n:= Label3D.new(); n.font_size = 34; n.pixel_size = 0.0042; n.outline_size = 10; n.modulate = Color(1, 0.8, 0.45); n.outline_modulate = Color(0.08, 0.05, 0.03); add_child(n); opp.n = n
	var a: Archer = opp.a; (a.b as Lite).paint(c); a.q.resize(); a.bow.style(Gear.BW[c.bow]); a.place(Vector3(LANE[1], 0, 0), Vector3.RIGHT); a.nk = 0.0; for k in 4: a.pose(0.08)
	opp.n.text = opp.name; opp.n.position = a.q.j[Body.HD] + Vector3(0, 0.36, 0); a.hide(true); opp.n.visible = false
func opp_turn() -> void: goto_("opp"); wall.build(wall.cols, wall.rows); ground_clear(); arw.visible = false; opp.a.hide(false); opp.n.visible = true; me.nk = 0.0; me.dr = 0.0; me.up = 0.0
func opp_step(dt: float) -> void:
	var a: Archer = opp.a
	if st == "opp":
		a.bow.arrow.visible = t > 0.25; a.nk = smoothstep(0.2, 0.7, t); a.up = smoothstep(0.7, 1.4, t); a.dr = smoothstep(1.2, lerpf(2.4, 1.8, opp.ab[0] / 10.0), t); a.A = Vector3(0, 0.07, -1).normalized(); a.trem = Vector3(sin(t * 31.0), cos(t * 27.0), 0) * lerpf(0.016, 0.003, opp.ab[1] / 10.0) * a.dr
		if t > 2.7:
			a.bow.arrow.visible = false; a.nk = 0.0; a.dr = 0.0; a.trem = Vector3.ZERO; sfx("twang"); sfx("whoosh"); var ok: bool = randf() < float(opp.p); var hw:= wall.width() * 0.5; opp.ok = ok; opp.to = Vector3(randf_range(-hw * 0.85, hw * 0.85), randf_range(0.05, wall.top() * 0.95), TZ) if ok else Vector3((hw + randf_range(0.1, 0.5)) * (1.0 if randf() < 0.5 else -1.0), randf_range(0.1, 0.5), TZ); opp.hit = false; goto_("ohit"); arw.visible = true
	elif st == "ohit":
		var k:= t / 0.75; var to: Vector3 = opp.to; var v:= Vector3(-3.0, -6.0, -54.0); a.up = maxf(0.0, 1.0 - t)
		if k < 1.0: arw.transform = aim_tf(to - v * (0.75 - t) + Vector3(0, -4.9, 0) * (0.75 - t) * (0.75 - t), v)
		elif not opp.hit:
			opp.hit = true; arw.visible = false; opp.res.append(1 if opp.ok else 0)
			if opp.ok: wall.strike(to - wall.position, v); sfx("knock"); ucel = 1.0; clap(); say(opp.name + " оновоо", Color(1, 0.7, 0.4), 1.6)
			else: sfx("grass"); uout = 1.0; say(opp.name + " алдлаа", Color.WHITE, 1.6)
		if t > 2.7: next_()
func after_hit() -> void:
	if mode == "duel": opp_turn()
	else: next_()
func next_() -> void:
	if mode == "nad" and shot > 0:
		fill()
		if shot >= 8:
			if judged(): finish(); return
			wall.build(15, 2); ground_clear(); marks = []; wb = snappedf(randf_range(-1.0, 1.0) * maxw(), 0.1); wind.x = wb; crew(); goto_("idle"); me.nk = 0.0; me.up = 0.0; me.dr = 0.0; me.cel = 0.0; arw.visible = false; fpk = 0.0; say("Тэнцлээ! Шийдвэрлэх сум", Color(1, 0.84, 0.35), 2.4); return
	if shot >= 8:
		if mode != "prac": finish(); return
		made[0] += res.count(1); made[1] += 8; res = []; shot = 0; wall.build(20, 3); ground_clear(); marks = []; neww()
	if shot == 4: for w in walls: w.build(15, 2)
	if shot == 4: ground_clear(); marks = []
	elif shot > 0: wall.build(wall.cols, wall.rows); wb = snappedf(clampf(wb + randf_range(-0.4, 0.4) * EV[mini(rk[0], 8)][2], -4.0, 4.0), 0.1); wind.x = wb
	goto_("idle"); me.nk = 0.0; me.up = 0.0; me.dr = 0.0; me.cel = 0.0; arw.visible = false; fpk = 0.0
	if shot in [0, 4]: say("Хана харваа" if shot == 0 else "Хасаа харваа", Color(1, 0.84, 0.35), 1.8)
func finish() -> void:
	NDG.played(); hitn = res.count(1); passed = win == -1; goto_("end"); rise_ = passed and rk[0] < 8; gain = 0
	if mode == "duel":
		var o: int = opp.res.count(1); passed = hitn > o; rise_ = false; gain = 20 if passed else 0 if hitn == o else -15; pt = maxi(0, pt + gain); if passed: clap()
		opp.a.cel = 0.0; save_(); return
	gain = hitn * 2 + (30 if passed else 0); pt += gain
	if passed: clap(); if rk[0] < 8: rk[0] += 1; pts += 3
	if not rise_: out_ = Gear.nad_id()
	save_(); mkdirty = true
func say(s: String, c: Color, tm:= 1.3) -> void: msg = s; msgc = c; msgt = tm
func mk_opts() -> Array: return{1: ["1", "2", "3", "4", "5", "6", "7", "8"], 6: ["", "", "", "", "", ""], 7: ["Хусуулсан", "Богино", "Хажуу хуссан", "Гэзэгтэй", "Өтгөн"], 8: ["Сахалгүй", "Өргөстэй", "Сахалтай", "Эрүү сахал", "Бүтэн сахал"]}.get(mkt, [])
func sld() -> Array: return SLD.get(mkt, [])
func sget(i: int) -> float: var d: Array = SLD[mkt][i]; return float(look[d[1]]) if d[2] < 0 else float(look.fx[d[2]]) * 0.5 + 0.5
func mk_set(i: int, v: float) -> void:
	var d: Array = SLD[mkt][i]; v = clampf(v, 0.0, 1.0); mkdirty = true
	if d[2] < 0: look[d[1]] = v
	else: look.fx[d[2]] = 0.0 if absf(v - 0.5) < 0.04 else v * 2.0 - 1.0
func cm(_q: Dictionary, _g: float) -> Array: return [0, 0]
func f_steady() -> float: return lerpf(0.45, 0.16, sk[1] / 10.0)
func f_breath() -> float: return lerpf(2.4, 6.5, sk[3] / 10.0)
func f_time() -> float: return lerpf(1.15, 0.55, sk[0] / 10.0)
func f_speed() -> float: return lerpf(50.0, 68.0, sk[0] / 10.0)
func f_zoom() -> float: return lerpf(7.6, 4.6, sk[2] / 10.0)
func tired() -> float: return clampf((hold - f_time() - f_breath() * 0.55) / (f_breath() * 0.8), 0.0, 1.0)
func aiming(dt: float) -> void:
	fpk = minf(1.0, fpk + dt / 0.75)
	if fpk >= 1.0 and auto and not held and relt <= 0.0: held = true
	if held and fpk >= 0.999:
		if hold == 0.0: sfx("creak")
		hold += dt; me.dr = minf(1.0, hold / f_time()); if auto: aim = aim.lerp(Vector2(-wind.x * 0.17 * pow(D / f_speed(), 2.0), 0.17), 1.0 - exp(-dt * 5.0)); if hold > f_time() + 1.0: release()
	elif not held and hold > 0.0: release()
	var am:= f_steady() * (1.0 + 2.6 * tired()) * (0.35 + 0.65 * me.dr); trem = Vector2(sin(gt * 2.3) * 0.62 + sin(gt * 3.9 + 1.0) * 0.38 + sin(gt * 9.7) * 0.1 * (1.0 + tired() * 2.0), (sin(gt * 1.9 + 2.0) * 0.6 + sin(gt * 4.6) * 0.4 + sin(gt * 11.3) * 0.1 * (1.0 + tired() * 2.0)) * 0.7) * am
	me.trem = Vector3(trem.x, trem.y, 0) * 0.02 * me.dr
func release() -> void:
	held = false
	if me.dr < 0.45: hold = 0.0; me.dr = 0.0; snd.creak.stop(); say("Нумаа удаан тат", Color.WHITE); return
	var p:= aim + trem; var s0:= me.bow.transform * Vector3(0.1, 0, 0); var sp:= f_speed(); var T:= D / sp; var g:= 9.8; var v:= Vector3((p.x - s0.x) / T, (p.y - s0.y) / T + g * T * 0.5, (TZ - s0.z) / T) * lerpf(0.72, 1.0, clampf((me.dr - 0.45) / 0.5, 0.0, 1.0))
	fl ={"p": s0, "v": v, "a": Vector3(wind.x * 0.34, -g, wind.y * 0.6), "t": 0.0, "sl": false, "q": s0, "dn": false, "s": 0.0}; me.dr = 0.0; me.nk = 0.0; me.trem = Vector3.ZERO; me.bow.arrow.visible = false; arw.visible = true; snd.creak.stop(); sfx("twang"); sfx("whoosh"); hold = 0.0; relt = 0.12; goto_("fly")
func fly(dt: float) -> void:
	if fl.dn: return
	var z: float = fl.q.z; var sl:= 0.42 if z < TZ + 9.0 and not fl.sl else 1.0; var d:= dt * sl; var o: Vector3 = fl.q
	if not fl.sl:
		fl.t += d; fl.q = fl.p + fl.v * fl.t + fl.a * 0.5 * fl.t * fl.t; var vv: Vector3 = fl.v + fl.a * fl.t; fl.vv = vv
		if fl.q.y < 0.03: fl.q.y = 0.03; fl.sl = true; fl.vv = Vector3(vv.x, 0, vv.z * 0.55); sfx("grass")
	else:
		fl.q += fl.vv * d; fl.vv *= exp(-d * 2.2); if fl.vv.length() < 1.5 or fl.q.z < TZ - 4.0: fl.dn = true
	arw.transform = aim_tf(fl.q, fl.vv + Vector3(0, 0.0001, 0)); var q: Vector3 = fl.q
	if o.z > TZ and q.z <= TZ:
		var k:= (o.z - TZ) / (o.z - q.z); var h:= o.lerp(q, k); var n:= wall.strike(h - wall.position, fl.vv); if n > 0: q = h; marks.append([Vector2(h.x, h.y), n > 0]); land(n > 0, h)
	elif fl.dn: marks.append([Vector2(q.x, 0.0), false]); land(false, q)
func glow() -> void:
	var im: ImmediateMesh = trm.mesh; var d: Array = Gear.BW[int(look.bow)]
	if st == "fly" and arw.visible and d[1] >= 3:
		trail.push_front(fl.q)
		if trail.size() > 26: trail.pop_back()
	elif not trail.is_empty(): trail.pop_back()
	im.clear_surfaces(); if trail.size() < 3: return
	var c:= Color(d[10]).srgb_to_linear(); im.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in trail.size():
		var k:= 1.0 - float(i) / trail.size(); var v: Vector3 = (trail[maxi(i - 1, 0)] - trail[mini(i + 1, trail.size() - 1)]).normalized(); var s:= v.cross(cam.global_position - trail[i]).normalized() * (0.012 + 0.03 * k)
		for y in 2: im.surface_set_color(Color(c.r, c.g, c.b, 0.85 * k * k)); im.surface_set_uv(Vector2(0, y)); im.surface_add_vertex(trail[i] + s * (y * 2.0 - 1.0))
	im.surface_end()
func called(j: bool) -> void:
	if j: ucel = 1.0; clap()
	say("Уухай!" if j else "Оновоо!", Color(1, 0.84, 0.35), 2.2)
func land(ok: bool, h: Vector3) -> void:
	if fl.has("got"): return
	if sim_ > 0 and OS.has_environment("DBG"): print("%s w %.1f aim %s trem %s at %s" % [ok, wind.x, aim, trem, h])
	fl.got = true; if tie > 0: tb.append(1 if ok else 0)
	else: res.append(1 if ok else 0); shot += 1
	goto_("hit"); var m:= MeshInstance3D.new(); m.mesh = Bow.arrow_mesh(); m.material_override = arw.material_override; add_child(m); stuck.append(m)
	if ok: m.transform = Transform3D(Basis(Vector3(0.25, 0.0, -1).normalized(), Vector3.UP, Vector3(1, 0, 0.25).normalized()), Vector3(h.x, 0.02, TZ - randf_range(0.5, 1.2))); sfx("knock"); called(fulls > 0)
	else: m.transform = aim_tf(Vector3(h.x, 0.04, h.z - (2.0 if h.z < TZ + 0.1 else 0.0)), Vector3(0.1, -0.12, -1)); uout = 1.0; say("Дутлаа" if h.z > TZ + 0.5 else "Давлаа" if h.y > wall.top() else "Зүүн тийш" if h.x < 0.0 else "Баруун тийш", Color(1, 1, 1), 1.8); if h.z < TZ + 0.1: sfx("grass")
	arw.visible = false; fl.at = h; fl.ok = ok; fl.dn = true
func ground_clear() -> void:
	for m in stuck: m.queue_free()
	stuck.clear()
func fp_mode(on: bool) -> void:
	for n in ["skin", "eye_l", "eye_r", "boot", "sole", "bootrim", "strap", "deel_skirt", "deel_belt"]: (me.b.get_node(n) as Node3D).visible = not on
	me.b.hat.visible = not on
	if on: me.b.get_node("hair3").visible = false; me.b.get_node("hair4").visible = false
	else: me.b.get_node("hair3").visible = int(look.hair) == 3; me.b.get_node("hair4").visible = int(look.hair) == 4
	for n in ["deel_top", "hand0", "hand1", "hand2"]: (me.b.get_node(n) as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if on else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for c in me.bow.get_children(): (c as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if on else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
var fpon:= false
func camera(dt: float) -> void:
	var a:= 1.0 - exp(-dt * 4.0); var P:= cp; var L:= ct; var F:= cf; var snap_:= false; var fp:= st == "aim" and fpk > 0.8 or st == "fly" and t < 0.13
	if fp != fpon: fpon = fp; fp_mode(fp)
	match st:
		"menu", "nadw", "rank", "find": P = Vector3(1.75, 1.3, -3.75); L = Vector3(0.02, 1.2, 0); F = 35.0
		"opp": P = Vector3(LANE[1] + 1.95, 1.42, -2.75); L = Vector3(LANE[1] + 0.45, 1.16, 0); F = 36.0; if t < 0.02: a = 1.0
		"ohit": P = Vector3(0.6 - t * 0.1, 1.0, TZ + 4.4 - t * 0.18); L = Vector3(0.0, 0.62 + 0.12 * minf(t, 1.0), TZ); F = 40.0; a = 1.0
		"idle":
			P = Vector3(1.95, 1.42, -2.75); L = Vector3(1.02, 1.12, 0); F = 36.0
			if lkon or lkt < 3.5 or lk.length() > 0.01:
				var v0:= L - P; var yw:= atan2(v0.x, v0.z) + lk.x; var pt:= clampf(v0.normalized().y + lk.y, -0.35, 0.45); var dd:= Vector3(sin(yw), 0, cos(yw)); var am:= smoothstep(0.0, 0.5, absf(lk.x)); var dn:= smoothstep(0.9, 0.992, -dd.z)
				P += Vector3(dd.x * (2.0 if dd.x < 0.0 else 0.3), 0.12, -0.25) * am; L = P + (dd + Vector3(0, lerpf(pt, clampf(lk.y, -0.2, 0.3) - 0.004, dn), 0)) * 3.0; F = lerpf(lerpf(36.0, 42.0, am), 15.0, dn); a = 1.0 - exp(-dt * 11.0)
		"end": P = Vector3(2.1, 1.38, -3.7); L = Vector3(0.42, 1.22, 0); F = 34.0
		"make": var y:= lerpf(1.05, 1.62, 1.0 if mkt > 0 else 0.0) * me.q.sc; var ds:= 4.2 if mkt == 0 else 1.5; var d:= Vector3(1, 0, 0); P = me.q.root + d * ds + Vector3(0, y + 0.05, -ds * 0.2); L = me.q.root + Vector3(0, y, -ds * 0.2); F = 32.0; a = 1.0 - exp(-dt * 9.0)
		"shop":
			a = 1.0 - exp(-dt * 9.0); if tab == 0: P = me.q.root + Vector3(3.7, 1.15, -0.95); L = me.q.root + Vector3(0, 0.98, -0.95); F = 33.0
			elif tab == 1: P = me.q.root + Vector3(1.75, 0.62, -0.46); L = me.q.root + Vector3(0, 0.27, -0.46); F = 32.0
			else: P = me.q.root + Vector3(2.55, 1.35, -0.68); L = me.q.root + Vector3(0, 1.12, -0.68); F = 33.0
		"wear": var ds:= 3.9; P = me.q.root + Vector3(ds, 1.2, -ds * 0.24); L = me.q.root + Vector3(0, 1.0, -ds * 0.24); F = 33.0; a = 1.0 - exp(-dt * 9.0)
		"aim", "fly", "hit":
			var hd:= me.q.j[Body.HD]; var eye:= Vector3(hd.x + 0.03, 1.665 * me.q.sc, hd.z - 0.1); var tg:= Vector3(aim.x, aim.y, TZ)
			if st == "aim" or t < 0.13:
				var k:= smoothstep(0.0, 1.0, fpk); snap_ = true
				if k >= 0.999: P = eye; L = tg; var z:= lerpf(50.0, f_zoom(), smoothstep(0.0, 1.0, maxf(0.55 * smoothstep(0.75, 1.0, fpk), me.dr)) if held or st == "fly" else 0.72 * smoothstep(0.0, 1.0, 1.0)); F = lerpf(cf, z, 1.0 - exp(-dt * 6.0))
				else:
					var s0:= Vector3(1.95, 1.42, -2.75); var a0:= atan2(s0.x, s0.z); var a1:= PI * 0.02; var an:= lerpf(a0, a1, k); var r:= lerpf(Vector2(s0.x, s0.z).length(), 0.0, smoothstep(0.35, 1.0, k)); P = Vector3(sin(an) * r, lerpf(s0.y, eye.y, k), cos(an) * r) + eye * Vector3(1, 0, 1) * k; L = Vector3(1.02, 1.12, 0).lerp(P + (tg - P).normalized() * 3.0, smoothstep(0.15, 0.85, k)); F = lerpf(36.0, 50.0, k); var kk:= smoothstep(0.0, 0.45, k); P = sp0.lerp(P, kk); L = sl0.lerp(L, kk)
			elif st == "fly":
				var q: Vector3 = fl.q; var v: Vector3 = fl.vv.normalized(); snap_ = true; var near:= smoothstep(TZ + 16.0, TZ + 5.0, q.z); P = (q - v * 1.9 + Vector3(0.22, 0.3, 0)).lerp(Vector3(0.6, 1.0, TZ + 4.4), near); L = (q + v * 6.0).lerp(Vector3(0.0, 0.62, TZ), near); F = lerpf(46.0, 40.0, near)
			else: P = Vector3(0.6 - t * 0.1, 1.0, TZ + 4.4 - t * 0.18); L = Vector3(0.0, 0.62 + 0.12 * minf(t, 1.0), TZ); F = 40.0; a = 1.0 - exp(-dt * 9.0)
	if snap_ or cp.distance_to(P) > 8.0: a = 1.0
	cp = cp.lerp(P, a); ct = ct.lerp(L, a); cf = lerpf(cf, F, a)
	if dbg.size() == 7: cp = Vector3(dbg[0], dbg[1], dbg[2]); ct = Vector3(dbg[3], dbg[4], dbg[5]); cf = dbg[6]
	var z:= (cp - ct).normalized(); var x:= Vector3.UP.cross(z).normalized(); var y:= z.cross(x); var s:= get_viewport().get_visible_rect().size; cam.fov = cf
	if s.x < s.y: cam.keep_aspect = Camera3D.KEEP_WIDTH; cam.global_transform = Transform3D(Basis(y, -x, z), cp)
	else: cam.keep_aspect = Camera3D.KEEP_HEIGHT; cam.global_transform = Transform3D(Basis(x, y, z), cp)
	if opp.has("n"):
		opp.n.basis = Basis(x, y, z); opp.n.visible = st in ["idle", "opp", "end"] and mode == "duel" and opp.a.b.visible
	for B in bots: (B.n as Label3D).basis = Basis(x, y, z)
	var zf:= tan(deg_to_rad(cf) * 0.5) / tan(deg_to_rad(50.0) * 0.5) if fpon and cf < 50.0 else 1.0; me.bow.zoom(zf); for d in me.b.dms: d.set_shader_parameter("zf", zf)
	me.b.skm.set_shader_parameter("zf", zf)
func _process(rd: float) -> void:
	var dt:= minf(rd, 0.05); if outp != "": dt = 1.0 / 60.0
	gt += dt; t += dt; smt -= dt; me.b.shine2(gt); me.bow.mt.set_shader_parameter("gt", gt); glow()
	if not lkon:
		lkt += dt; if lkt > 3.5: lk = lk.lerp(Vector2.ZERO, 1.0 - exp(-dt * 4.0))
	lk.x = wrapf(lk.x, -PI, PI)
	msgt -= dt; mkd -= dt
	if mkdirty and mkd <= 0.0: mkdirty = false; mkd = 0.14; dress()
	match st:
		"menu", "make", "wear", "shop", "nadw", "rank", "find":
			var f:= Vector3.RIGHT if st in ["menu", "nadw", "rank", "find"] else Vector3(cos(mky), 0, -sin(mky)); me.q.f = me.q.f.slerp(f, 1.0 - exp(-dt * 10.0)).normalized(); me.nk = move_toward(me.nk, 1.0 if st in ["menu", "nadw", "rank", "find"] or st == "shop" and tab == 2 else 0.0, dt * 2.0); me.bow.arrow.visible = me.nk > 0.4; me.up = move_toward(me.up, 0.0, dt * 2.0)
			me.face = me.q.j[Body.HD] + me.q.f if st in ["make", "wear", "shop"] else Vector3.ZERO
		"idle":
			me.face = Vector3.ZERO; me.q.f = Vector3.RIGHT; me.nk = smoothstep(0.25, 0.8, t); me.bow.arrow.visible = t > 0.3; if auto and t > 1.4: act("shoot")
		"aim": me.nk = 1.0; me.bow.arrow.visible = true; me.up = smoothstep(0.0, 0.85, fpk); aiming(dt)
		"fly": fly(dt); me.up = 1.0 - smoothstep(0.5, 1.2, t)
		"hit": me.up = 0.0; if t > (2.9 if fl.ok else 2.1): after_hit()
		"opp", "ohit": opp_step(dt)
		"end": me.up = 0.0; me.nk = 0.0; me.bow.arrow.visible = false; me.cel = move_toward(me.cel, 1.0 if passed and t < 5.0 else 0.0, dt * 1.6); me.sad = 0.0 if passed else 1.0
	if st == "find" and t > 2.7: start("duel")
	var dv:= Vector3(aim.x + trem.x, aim.y + trem.y + 2.0, TZ).normalized(); me.A = dv if st in ["aim", "fly"] else Vector3(0, 0, -1)
	if not (st in ["fly", "hit", "ohit"]) or t < 0.2: me.pose(dt)
	if mode == "duel" and opp.has("a") and (st == "opp" or st == "idle" and tick % 2 == 0 or st == "end"):
		opp.a.cel = move_toward(opp.a.cel, 1.0 if st == "end" and gain < 0 and t < 5.0 else 0.0, dt * 1.6)
		if st != "opp": opp.a.nk = 0.0; opp.a.up = 0.0
		opp.a.pose(dt * (2.0 if st == "idle" else 1.0))
	people(dt); camera(dt)
	var wv:= wind * (1.0 + 0.12 * sin(gt * 1.3)); var ang:= atan2(wv.y, wv.x + 0.0001)
	for f in fgl: (f as Node3D).rotation.y = ang + sin(gt * 0.7 + f.position.x) * 0.1; (f.material_override as ShaderMaterial).set_shader_parameter("tm", gt); (f.material_override as ShaderMaterial).set_shader_parameter("pw", wv.length())
	if st in ["idle", "aim"]: wind.x = snappedf(wb + (sin(gt * 0.55) * 0.7 + sin(gt * 1.3 + 2.0) * 0.3) * 0.16 * clampf(rk[0] - 1, 0, 6) / 6.0 * EV[mini(rk[0], 8)][2], 0.1)
	if OS.has_environment("TRC") and tick % 240 == 0: trace()
	ui.queue_redraw(); fpst += rd; fpsn += 1
	if fpst > 0.5: ui.fps = fpsn / fpst; fpst = 0.0; fpsn = 0
	if outp != "" and not shots.is_empty() and gt >= shots[0]: snap()
	if sim_ > 0 and st == "end":
		tot[0] += hitn; tot[1] += int(passed); sim_ -= 1; if rise_: rk[0] -= 1
		if sim_ == 0: print("hits/8 %.2f  pass %d" % [tot[0] / float(simn), tot[1]]); get_tree().quit(); sim_ = -1
		else: start("nad")
var simn:= 20
func snap() -> void:
	var s = shots.pop_front(); await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s_%05.2f.png" % [outp, s]); print("%.2f %s res %s dr %.2f wind %s marks %s" % [s, st, res, me.dr, wind, marks])
	if shots.is_empty(): get_tree().quit()
func lpt(p: Vector2) -> Vector2: var s:= get_viewport().get_visible_rect().size; return (Vector2(p.y, s.x - p.x) if s.x < s.y else p) - Vector2(ui.sl, 0)
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		var p:= lpt(e.position); var q: Vector2 = p / ui.k
		if not e.pressed:
			if touch.get(e.index, [""])[0] == "a": held = false
			if touch.get(e.index, [""])[0] == "l": lkon = false; lkt = 0.0
			touch.erase(e.index); return
		if st == "make": var i: int = ui.slider(q); if i >= 0: touch[e.index] = ["s", i]; mk_set(i, ui.sval(q)); return
		var k: String = ui.hit(p)
		if k != "":
			ui.pop[k] = 1.0; act(k)
			if k == "shoot" and st == "aim": held = true; touch[e.index] = ["a", p]
			return
		if st == "aim" and not touch.values().any(func(o): return o[0] == "a"): held = true; touch[e.index] = ["a", p]
		elif st in ["make", "wear", "shop"]: touch[e.index] = ["r", p]
		elif st == "idle": touch[e.index] = ["l", p]; lkon = true; lkt = 0.0
		elif st == "hit" and t > 0.7: t = 9.0
		elif st == "opp" and t < 2.4 and t > 0.4: t = 2.5
		elif st == "ohit" and t > 1.5: t = 9.0
	elif e is InputEventScreenDrag:
		var o: Array = touch.get(e.index, [""]); var p:= lpt(e.position)
		if o[0] == "s": mk_set(o[1], ui.sval(p / ui.k))
		elif o[0] == "r": mky += (p.x - o[1].x) / ui.k * 0.012; touch[e.index] = ["r", p]
		elif o[0] == "l": var d: Vector2 = (p - o[1]) / ui.k; lk = Vector2(lk.x + d.x * 0.0052, clampf(lk.y + d.y * 0.0022, -0.3, 0.4)); touch[e.index] = ["l", p]
		elif o[0] == "a" and st == "aim": var d: Vector2 = (p - o[1]) / ui.k * 0.0105; aim = Vector2(clampf(aim.x + d.x, -6.0, 6.0), clampf(aim.y - d.y, -0.6, 4.0)); touch[e.index] = ["a", p]
	elif e is InputEventKey and not e.echo and e.physical_keycode == KEY_SPACE:
		if e.pressed: if st == "idle": act("shoot"); held = st == "aim"
		else: held = false
func dragt() -> void:
	await get_tree().create_timer(1.0).timeout; var e:= InputEventScreenTouch.new(); e.pressed = true; e.position = Vector2(400, 300); _input(e)
	for i in 10: var d:= InputEventScreenDrag.new(); d.position = Vector2(400 - 22 * (i + 1), 300); _input(d); await get_tree().process_frame
	await get_tree().create_timer(3.0).timeout; e = InputEventScreenTouch.new(); e.pressed = false; _input(e); print("released ", gt)
func nd_title() -> String: return RK[rk[0]]
