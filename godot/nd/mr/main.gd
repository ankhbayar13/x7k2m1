# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
const Actor = preload("res://nd/mr/actor.gd")
const Body = preload("res://nd/mr/body.gd")
const Folk = preload("res://nd/mr/folk.gd")
const Gear = preload("res://nd/mr/gear.gd")
const Hat = preload("res://nd/mr/hat.gd")
const Hud = preload("res://nd/mr/hud.gd")
const Land = preload("res://nd/mr/land.gd")
const Meta = preload("res://nd/mr/meta.gd")
const Sim = preload("res://nd/mr/sim.gd")
const KIDS:= ["Чи", "Тэмүүлэн", "Билгүүн", "Анударь", "Мөнхтулга", "Номин"]; const CO:= ["heer", "zeerd", "huren", "bor", "saaral", "har"]
var sim:= Sim.new(); var act: Array[Actor] = []; var land:= Land.new(); var cam:= Camera3D.new(); var hud:= Hud.new(); var sun:= DirectionalLight3D.new(); var dome: MeshInstance3D; var info: Dictionary; var rein:= ImmediateMesh.new(); var env: Environment
var state:= "menu"; var clock:= 0.0; var count:= 3.0; var view:= 0; var tip:= 0.0; var tips:= ""; var turned:= false; var age:= 0; var races:= 0; var endt:= 0.0; var cp:= Vector3.ZERO; var cq:= Quaternion.IDENTITY; var fv:= 50.0; var snap:= true; var blen:= -1.0
var snd:={}; var bob:= 0.0; var fps:= []; var low:= 0; var shot:= ""; var auto:= false; var acc:= 0.0; var told:={}; var mt:= Meta.new(); var lvl:= 0; var sil:= [0, 1, 2, 3, 4, 5]; var uy: Node3D; var ub: Body; var esc: Actor; var eb: Body; var ez:= 0.0; var ed:= 14.0; var ev:= 0.0; var ego:= 0.0; var tr:={}; var rew:={}; var opn:= 0.0; var got:={}; var shake:= 0.0; var msg:= ""; var msgt:= 0.0; var rel_shake:= Vector3.ZERO; var cheat:= false; var dark:= 0.0
func _ready() -> void:
	info = JSON.parse_string(FileAccess.get_file_as_string("res://nd/mr/info.json")); add_child(land); add_child(cam); cam.near = 0.05; cam.far = 1400.0; cam.current = true
	sun.look_at_from_position(Vector3(-0.5, 0.72, -0.42), Vector3.ZERO); add_child(sun); sun.light_color = Color(1.0, 0.95, 0.85); sun.light_energy = 1.45; sun.shadow_enabled = true; sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 32.0; sun.shadow_bias = 0.04; sun.shadow_normal_bias = 1.2; sun.shadow_opacity = 0.75
	var we:= WorldEnvironment.new(); env = Environment.new(); env.background_mode = Environment.BG_COLOR; env.background_color = Color(0.7, 0.8, 0.86); env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.ambient_light_color = Color(0.7, 0.8, 0.95); env.ambient_light_energy = 0.62; env.fog_enabled = true; env.fog_light_color = Color(0.62, 0.7, 0.7); env.fog_density = 0.0016; env.fog_sky_affect = 0.0; we.environment = env; add_child(we)
	_dome(); var ri:= MeshInstance3D.new(); ri.mesh = rein; var rm:= StandardMaterial3D.new(); rm.albedo_color = Color(0.8, 0.52, 0.24); rm.roughness = 0.8; ri.material_override = rm; ri.custom_aabb = AABB(Vector3(-10000.0, -1000.0, -10000.0), Vector3(20000.0, 2000.0, 20000.0)); ri.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(ri)
	for n in ["hoof", "crowd", "whip", "beep", "go", "thud", "kick"]:
		var p:= AudioStreamPlayer.new(); var w: AudioStreamWAV = load("res://nd/mr/a/" + n + ".sample"); if n in ["hoof", "crowd"]: w.loop_mode = AudioStreamWAV.LOOP_FORWARD; w.loop_begin = 0; w.loop_end = w.data.size() / 2
		p.stream = w; p.volume_db ={"hoof": -7.0, "crowd": -40.0, "whip": -8.0, "beep": -10.0, "go": -9.0, "thud": -4.0, "kick": -12.0}[n]; add_child(p); snd[n] = p
	var cl:= CanvasLayer.new(); add_child(cl); hud.m = self; hud.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; cl.add_child(hud); hud.act.connect(_act)
	for a in NDG.args():
		if a.begins_with("--shot="): shot = a.substr(7)
		elif a.begins_with("--age="): age = int(a.substr(6))
		elif a.begins_with("--view="): view = int(a.substr(7))
		elif a == "--auto": auto = true
		elif a == "--win": cheat = true
		elif a == "--live": live = true
		elif a.begins_with("--safe="): var q:= a.substr(7).split_floats(","); hud.sl = 14.0 + q[0]; hud.sr = 14.0 + q[1]
	get_viewport().size_changed.connect(_size); _size()
	if shot == "": mt.restore()
	else: _demo()
	uy = Node3D.new(); add_child(uy); ub = _man(uy)
	_deel(); age = clampi(mt.open, 0, 5) if shot == "" else age; land.build(Sim.LEN[0]); blen = Sim.LEN[0]; _spawn()
	if shot != "": _shots()
func _dome() -> void:
	var P:= PackedVector3Array(); var U:= PackedVector2Array(); var I:= PackedInt32Array(); var n:= 48; var e:= [-12.0, -4.0, 0.0, 3.0, 7.0, 14.0, 26.0, 45.0, 78.0]
	for a in e:
		for i in n + 1: var z:= i * TAU / n + 1.67; var r:= deg_to_rad(a); P.append(Vector3(cos(r) * cos(z), sin(r), cos(r) * sin(z)) * 1000.0); U.append(Vector2(i / float(n), (78.0 - a) / 90.0))
	for j in e.size() - 1:
		for i in n: var a:= j * (n + 1) + i; I.append_array([a, a + 1, a + n + 1, a + 1, a + n + 2, a + n + 1])
	var t:= P.size(); P.append(Vector3(0, 1000, 0)); U.append(Vector2(0.5, 0.0)); for i in n: I.append_array([(e.size() - 1) * (n + 1) + i, (e.size() - 1) * (n + 1) + i + 1, t])
	var A:= []; A.resize(Mesh.ARRAY_MAX); A[0] = P; A[Mesh.ARRAY_TEX_UV] = U; A[Mesh.ARRAY_INDEX] = I; var m:= ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	dome = MeshInstance3D.new(); dome.mesh = m; var s:= ShaderMaterial.new(); s.shader = load("res://nd/mr/sky.gdshader"); s.set_shader_parameter("t", load("res://nd/mr/a/sky.ctex")); s.render_priority = -100; dome.material_override = s; dome.extra_cull_margin = 9000.0; dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(dome)
func _size() -> void:
	var s:= Vector2(get_viewport().get_visible_rect().size); turned = s.y > s.x * 1.05; var w:= s.y if turned else s.x; var h:= s.x if turned else s.y; var k:= minf(h / Hud.H, w / 660.0); hud.W = w / k; hud.by = h / k - Hud.H; hud.scale = Vector2(k, k); hud.rotation = PI / 2.0 if turned else 0.0; hud.position = Vector2(s.x, 0) if turned else Vector2.ZERO
func _man(p: Node3D, belt:= true) -> Body:
	var b:= Body.new(); p.add_child(b); b.setup({"bow": true, "deel": Color.WHITE, "skin": Color.WHITE}); b.skm.set_shader_parameter("tone", Body.TONE[2]); b.skm.set_shader_parameter("hs", 1); b.skm.set_shader_parameter("bs", 2); b.wear_boot(["", 0, "6b3821", "d19a3d", "1c4a3d"]); b.wear_deel(deel(mt.deel))
	var ht:= Hat.new(); b.add_child(ht); ht.setup(Color("1d3f8f")); b.hat = ht; var at:= BoneAttachment3D.new(); b.add_child(at); at.bone_name = "pelvis"
	if not belt: return b
	var k:= Folk.khusuur(); at.add_child(k)
	k.transform = b.inv[0] * Transform3D(Basis(Vector3.UP, 1.05) * Basis(Vector3.BACK, 0.42), Vector3(0.15, 0.885, 0.15)); return b
func _escort() -> void:
	esc = Actor.new(); add_child(esc); esc.setup("ihnas", info["ihnas"], false, "zeerd" if mt.cur(age).c != "zeerd" else "bor", 0); esc.rider.visible = false; eb = _man(esc.seat, false); ek = Folk.khusuur(); eb.add_child(ek); eh = Folk.hadag(); eb.add_child(eh); eb.position = Vector3(0, -0.858, -0.13); ez = sim.len + 11.0; ed = 13.5; ev = 0.0; ego = 0.0
var ek: Node3D; var eh: MeshInstance3D
func winner() -> int:
	for r in sim.rs:
		if r.done > 0.0 and r.place == 1: return r.i
	return -1
func focus() -> int: return maxi(winner(), 0) if me_done() and (state == "end" or endt > 1.7) else 0
func _lead(dt: float) -> void:
	if esc == null: return
	var wi:= winner(); var me:= sim.rs[maxi(wi, 0)]; esc.visible = state != "menu" and me.z > sim.len - 130.0
	if not esc.visible: return
	var win:= wi >= 0; ego = move_toward(ego, 1.0 if win else 0.0, dt * 1.6); var od:= ed; var tz:= me.z + 3.4
	if win:
		me.lane = clampf(me.d, -3.0, 3.0) * 0.98; var td:= me.d + 0.55; ed = move_toward(ed, td, dt * clampf(absf(ed - td) * 1.2, 0.3, 4.2)); ev = move_toward(ev, clampf(me.v + (tz - ez) * 1.1, 2.0 if me.v > 2.0 else 0.0, 13.5), dt * 7.0); ez += ev * dt
	var th:= atan(Sim.dx(ez)); var side:= -PI / 2.0 * 0.8 if not win else clampf((ed - od) / maxf(dt, 0.001) / maxf(ev, 2.5), -0.9, 0.9); if win: side = lerpf(-PI / 2.0 * 0.8, side, smoothstep(0.0, 0.6, ego))
	var x:= Sim.cx(ez) + ed; esc.transform = Transform3D(Basis(Vector3.UP, th + side), Vector3(x, land.h(x, ez), ez)); esc.tick(dt, ev); Folk.ride(eb, clock, smoothstep(0.0, 1.0, ego), Vector3(-0.25 * ego, 0, 1), true); eb.pose(); Folk.hold(eb, ek, eh, clock, clampf(ev / 5.0, 0.0, 1.0)); eb.shine2(clock)
static func deel(i: int) -> Array:
	var d: Array = (Gear.DL[clampi(i, 0, 17)] as Array).duplicate()
	if d[1] == 0: d[4] = Color(d[2]).lightened(0.34).to_html(false); d[5] = [2, 1, 3, 3, 1, 2, 3, 2][i]
	return d
func _deel() -> void:
	ub.wear_deel(deel(mt.deel))
func _mk(i: int, coat: String) -> void: var a:= Actor.new(); add_child(a); a.setup(Sim.AGES[age], info[Sim.AGES[age]], i == 0, coat, sil[i], i); act.append(a)
func _clear() -> void:
	for a in act: a.queue_free()
	act.clear(); snap = true
	if esc: esc.queue_free(); esc = null; eb = null
func _spawn() -> void:
	if pool.is_empty(): _pool()
	_clear(); state = "menu"; sil[0] = mt.silk; sim.start(age, 1, 0); sim.rs[0].v = 0.0; var h:= mt.cur(age); _mk(0, h.c if h else "heer"); act[0].visible = not h.is_empty(); _place(0.0)
var nm: Array = KIDS.duplicate(); var pool:={}; var strikes:= 0
func _pool() -> void:
	var s = FileAccess.get_file_as_string("/tmp/pool.json") if shot != "" and FileAccess.file_exists("/tmp/pool.json") else ""  # other players: after login
	if typeof(s) != TYPE_STRING or s == "": return
	var d = JSON.parse_string(s)
	if typeof(d) == TYPE_DICTIONARY: pool = d
static func p2f(p: float) -> float: return 1.02 + (p - 1.017) / 0.945
func _pick() -> Array:
	var mine: float = p2f(mt.pf[age].p) if not mt.pf[age].is_empty() else Sim.FORM[lvl] - 0.004 + 0.008 * mt.power(age).g; mine = clampf(mine, Sim.FORM[lvl] - 0.012, Sim.FORM[lvl] + 0.034) - 0.0015 * mt.power(age).g; var C:= []
	for x in pool.get("a", []):
		if typeof(x) != TYPE_DICTIONARY or typeof(x.get("h")) != TYPE_ARRAY or x.h.size() < 6: continue
		var h = x.h[age]
		if typeof(h) != TYPE_ARRAY or h.size() < 6: continue
		C.append({"n": str(x.n), "c": Meta.COATS[clampi(int(h[0]), 0, 5)], "s": clampi(int(h[2]), 0, 11), "f": p2f(clampf(h[3] / 10000.0, 0.9, 1.12)), "ag": clampf(0.6 + h[4] / 10.0 * 0.28, 0.6, 2.2), "av": clampf(0.94 - h[5] / 10.0 * 0.05, 0.5, 0.94), "r": 0.0})
	if C.size() < 8:
		for x in pool.get("s", []):
			if typeof(x) != TYPE_DICTIONARY or C.any(func(q): return q.n == str(x.n)): continue
			var k: int = absi(hash(str(x.n))); C.append({"n": str(x.n), "c": Meta.COATS[k % 6], "s": k / 7 % 9, "f": Sim.FORM[lvl] + lerpf(0.018, -0.026, clampf(float(x.q), 0.0, 1.0)), "ag": 0.8 + (k / 63 % 7) * 0.12, "av": lerpf(0.92, 0.74, clampf(float(x.q), 0.0, 1.0)), "r": 0.012})
	var o:= []
	for t in [-0.006, -0.013, -0.021, 0.0, -0.028]:
		var b = null; var m:= 9.0
		for q in C:
			var e: float = absf(q.f - mine - t) + randf() * 0.01 + q.r
			if e < m: m = e; b = q
		if b == null: break
		C.erase(b); b.f = clampf(b.f, maxf(Sim.FORM[lvl] - 0.034, mine - 0.034), minf(Sim.FORM[lvl] + 0.04, mine + 0.026)) + randf_range(-0.003, 0.003); o.append(b)
	o.shuffle(); return o
func _race() -> void:
	var gh:= _pick(); strikes = 0; _clear(); races += 1; sim.start(age, int(Time.get_unix_time_from_system()) + races if shot == "" else 5, 2 if shot != "" else randi() % 6, lvl, mt.power(age), gh); sim.auto = auto; told.clear(); rew ={}; endt = 0.0; acc = 0.0
	if blen != sim.len: land.build(sim.len); blen = sim.len
	land.hazards(sim.obs); var o:= [0, 1, 2, 3, 4, 5]; var bd:= 9.0; var bi:= 5; var c0:= Actor.col(Actor.SILK[mt.silk][0])
	for i in 6:
		var c1:= Actor.col(Actor.SILK[i][0]); var dd:= Vector3(c0.r - c1.r, c0.g - c1.g, c0.b - c1.b).length()
		if dd < bd: bd = dd; bi = i
	o.erase(bi); sil = [mt.silk] + o; _mk(0, mt.cur(age).c); var c:= CO.duplicate(); c.shuffle()
	if shot != "": c = CO.duplicate()
	nm = KIDS.duplicate(); c.push_front(""); var free:= range(12).filter(func(q): return q != mt.silk)
	for i in gh.size():
		var g: Dictionary = gh[i]; nm[i + 1] = g.n; c[i + 1] = g.c; var k: int = g.s if g.s in free else -1
		if k < 0: k = free.filter(func(q): return q < 9).pick_random() if free.any(func(q): return q < 9) else free[0]
		free.erase(k); sil[i + 1] = k
	for i in range(gh.size() + 1, 6):
		if not sil[i] in free: sil[i] = free[0]
		free.erase(sil[i])
	for i in range(1, 6): _mk(i, c[i])
	_escort(); state = "count"; count = 3.2; _place(0.0); _say("Дугуйг урагш түлхэж давхи", 7.0); hud.win = ""
func _pop(t: String) -> void: msg = t; msgt = 2.4
func _act(n: String) -> void:
	var v:= int(n.get_slice(":", 1)) if ":" in n else 0
	match n.get_slice(":", 0):
		"age":
			if v > mt.open: _pop("Өмнөх насанд түрүүлбэл нээгдэнэ")
			elif not NDG.age(v): _pop("Адуу ачаалж байна, түр хүлээ")
			elif v != age: age = v; _spawn()
		"win": hud.win = ["box", "herd", "rank", "cloth", "naadam", "prep"][v]; hud.pg = 0; got ={}; if v == 5: tr ={"d": 0, "t": 8.0, "f": 0.0}
		"close":
			hud.win = ""; act[0].dress(mt.silk); got ={}; _rvend()
		"next", "prev":
			var l:= mt.of(age); var k:= 0
			for i in l.size(): if l[i].i == int(mt.sel[age]): k = i
			mt.sel[age] = l[posmod(k + (1 if n == "next" else -1), l.size())].i; mt.save(); _spawn()
		"buy":
			if mt.buy(age): mt.save()
			else: _pop("Алт хүрэхгүй байна")
		"open":
			if (rv < 0.0 or rv > RT + 1.0) and mt.box[age] > 0: _roll()
		"exit": mt.save(); NDG.out()
		"use": mt.sel[age] = got.i; mt.save(); hud.win = ""; got ={}; _rvend(); _spawn()
		"done": got ={}; _rvend()
		"pick": mt.sel[age] = v; mt.save(); _spawn()
		"merge":
			for l in mt.groups(age): if l[0].i == v: var h:= mt.merge(l); if h: _pop("%s %s зэрэгтэй боллоо!" % [Meta.CN[h.c], Meta.GR[h.g]]); _snd("go")
			mt.save(); _spawn()
		"pg": hud.pg += v
		"silk": _wear(mt.os, Meta.SILKP, v, "silk"); act[0].dress(mt.silk)
		"deel": _wear(mt.od, Meta.deelp(), v, "deel"); _deel()
		"train":
			mt.train(tr, v); _snd("whip" if v == 0 else "beep")
			if tr.d >= Meta.DAYS: var h:= mt.cur(age); h.q = Meta.qual(tr, h); h.n = 3; mt.save()
		"race": lvl = v; _race()
		"again": _race()
		"menu":
			if rew.get("age", -1) > 0 and NDG.age(rew.age): age = rew.age
			hud.win = ""; _spawn()
		"cam": view = 1 - view; snap = true
		"whip": if state == "race": sim.rs[0].whip = true
		"kick": if state == "race": sim.rs[0].kick_ = true; _snd("kick")
		"quit":
			if clock - quit_ < 3.0: quit_ = -9.0; _spawn()
			else: quit_ = clock
		"jump": if state == "race": sim.rs[0].jump = true
func _wear(own: Array, price: Array, v: int, key: String) -> void:
	if not v in own:
		if mt.g < price[v]: _pop("Алт хүрэхгүй байна"); return
		mt.g -= price[v]; own.append(v)
	mt.set(key, v); mt.save()
func _say(s: String, d:= 4.0) -> void: tips = s; tip = d
func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch: hud.touch(e.index, hud.transform.affine_inverse() * e.position, e.pressed)
	elif e is InputEventScreenDrag: hud.drag(e.index, hud.transform.affine_inverse() * e.position)
	elif e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_SPACE: _act("whip")
			KEY_C: _act("cam")
			KEY_Z: _act("kick")
			KEY_X: _act("jump")
func ground(z: float) -> float: return Sim.ry(z)
func _place(dt: float) -> void:
	uy.visible = state == "menu"
	if state == "menu":
		var a:= act[0]; var p:= land.home(); var y0:= 2.63; var f:= Vector3(sin(y0), 0, cos(y0)); var sl:= (land.h(p.x + f.x * 0.6, p.z + f.z * 0.6) - land.h(p.x - f.x * 0.6, p.z - f.z * 0.6)) / 1.2
		a.transform = Transform3D(Basis(Vector3.UP, y0) * Basis(Vector3.RIGHT, -atan(sl)), p); a.rider.visible = hud.win == "cloth"; a.tick(dt, 0.0)
		var q:= p + f * 1.62 + Vector3(-f.z, 0, f.x) * 0.42; q.y = land.h(q.x, q.z); uy.position = q; uy.rotation = Vector3(0, y0 + 1.05, 0); ub.palm = [Vector3(-1, 0, 0.2), Vector3(0.75, -0.2, 0.5)]; Folk.stand(ub, Vector3(0.285, 0.93, 0.07), Vector3(-0.2, 1.13, 0.33), clock, Vector3(sin(clock * 0.35) * 0.35 - 0.15, -0.05, 1)); ub.pose(); ub.shine2(clock); return
	for i in 6:
		var r:= sim.rs[i]; var a:= act[i]; a.rider.visible = true; a.visible = i == 0 or view == 1 or state != "race" or a.global_position.distance_to(cam.global_position) > 4.2; var th:= atan(Sim.dx(r.z)); var y:= ground(r.z); var sl:= (ground(r.z + 1.0) - ground(r.z - 1.0)) * 0.5
		var x:= Sim.cx(r.z) + r.d; if absf(r.d) > 12.0: y = land.h(x, r.z)
		var yaw:= th + clampf(r.vd / maxf(r.v, 4.0), -0.35, 0.35); a.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -atan(sl)) * Basis(Vector3.BACK, -r.vd * 0.022), Vector3(x, y, r.z))
		var jp:= 1.0 - r.air / Sim.AIR if r.air > 0.0 else 0.0; a.tick(dt, r.v, 0.35 if r.air > 0.0 else 1.0); a.blob.position.y = 0.02
		if r.air > 0.0: var ht:= 0.8 * sin(jp * PI); a.transform.origin.y += ht; a.transform.basis = a.transform.basis * Basis(Vector3.RIGHT, -0.3 * cos(jp * PI)); a.blob.position.y = 0.02 - ht
		if r.hurt > 0.0: a.transform.basis = a.transform.basis * Basis(Vector3.BACK, 0.1 * sin(r.hurt * 18.0) * r.hurt)
		if r.trip > 0.0: a.transform.basis = a.transform.basis * Basis(Vector3.RIGHT, 0.22 * sin((0.7 - r.trip) / 0.7 * PI))
		if r.slip and dt > 0.0:
			if i == 0: shake = 0.5 if r.trip > 0.0 else 0.2; _snd("whip" if r.trip <= 0.0 else "thud"); if r.trip > 0.0: _say("Бүдэрлээ!", 1.5)
		if r.hitd != 0 and dt > 0.0: a.strike(0 if r.hitd > 0 else 1)
		elif r.hit and dt > 0.0: a.whip(i == 0 and view == 1 and state == "race"); if i == 0: _snd("whip", 0.16)
func _snd(n: String, wait:= 0.0) -> void:
	if wait > 0.0: await get_tree().create_timer(wait).timeout
	snd[n].pitch_scale = randf_range(0.94, 1.07) if n == "whip" else 1.0; snd[n].play()
func _process(dt: float) -> void:
	if shot != "": return
	_step(minf(dt, 0.1)); _fps(dt)
func _step(dt: float) -> void:
	clock += dt; tip -= dt; msgt -= dt; dark = maxf(0.0, dark - dt * 0.95); shake = maxf(0.0, shake - dt)
	_rv(dt)
	var me:= sim.rs[0]
	if state == "count":
		var c0:= int(ceil(count)); count -= dt
		if count <= 0.0: state = "race"; _snd("go")
		elif int(ceil(count)) != c0 and c0 <= 4: _snd("beep")
	for r in sim.rs: r.hit = false; r.slip = false
	if state in ["race", "end"]:
		if not auto:
			var kx:= (1.0 if Input.is_physical_key_pressed(KEY_RIGHT) else 0.0) - (1.0 if Input.is_physical_key_pressed(KEY_LEFT) else 0.0); var up:= Input.is_physical_key_pressed(KEY_UP)
			me.steer = clampf(-(hud.stk.x * 1.25 + kx), -1.0, 1.0); me.drive = 1.0 if up else clampf((hud.stk.y + 0.22) / 0.62, 0.0, 1.0) if hud.stick_on() else 0.0
		if hud.held("whip") and state == "race" and me.cd <= 0.02: me.whip = true
		acc += dt; var hits:={}; var sl:={}; var hd:={}; var hu:={}; var bm:= false
		if cheat: me.form = 1.12
		while acc >= 1.0 / 60.0:
			acc -= 1.0 / 60.0; sim.step(1.0 / 60.0)
			for r in sim.rs:
				if r.hit: hits[r.i] = true
				if r.slip: sl[r.i] = true
				if r.hitd != 0: hd[r.i] = r.hitd
				if r.hurt > 0.98: hu[r.i] = true
			bm = bm or me.bump > 0.98
		for r in sim.rs: r.hit = hits.has(r.i); r.slip = sl.has(r.i); r.hitd = hd.get(r.i, 0)
		if bm: _snd("thud"); shake = 0.3
		if hu.has(0): dark = 1.0; shake = 0.6; _snd("whip"); _say("Морийг чинь ташуурдлаа!", 1.5)
		elif not hu.is_empty() and hd.has(0): strikes += 1; _snd("whip"); _say("Цохилоо!", 1.2)
		if me.balk > 2.35 and not told.has("bk"): told["bk"] = 1
		if me.balk > 2.3: _say("Морь саарлаа! Дөрөөгөө түр бүү дар", 2.2)
		if state == "race" and me.drive < 0.3 and sim.t > 2.0 and me.done == 0.0: _say("Дугуйг урагш түлхэж давхи", 0.5)
		elif absf(me.d) > 6.8 and me.done == 0.0: _say("Замаас гарлаа, хурд буурна", 0.5)
		if state == "race" and me.st < 0.16 and not told.has("low"): told["low"] = 1; _say("Тэнхээ дуусвал морь удааширна. Түр бүү ташуурд", 5.0)
		if state == "race" and me.done > 0.0: endt += dt
		if state == "race" and endt > (7.5 if me.place == 1 else 6.0): state = "end"; endt = 0.0; mt.learn(age, sim.len / maxf(me.done, 1.0) / sim.base, strikes, me.got.size()); rew = mt.finish(age, lvl, me.place); mt.save(); mt.share(); NDG.played()
	for q in act: q.rm.set_shader_parameter("gt", clock)
	_place(dt); _lead(dt); _reins(); _cam(dt); land.cull(cam.global_position.z); dome.global_position = cam.global_position; hud.queue_redraw(); _audio(dt, me)
var rv:= -1.0; var reel:= []; var vp: SubViewport; var va: Actor; var tick_:= 0
const RT:= 2.9
func _roll() -> void:
	got = mt.draw(age); mt.save(); rv = 0.0; tick_ = 0; reel.clear(); _snd("beep")
	for i in 30:
		var r:= randi() % 100; var g:= -1
		for k in 5:
			r -= [30, 24, 18, 11, 7][k]
			if r < 0: g = k; break
		reel.append([Meta.COATS[randi() % 6], g])
	reel[24] = [got.c, got.g] if got.has("i") else ["heer", -1]
	if vp == null:
		vp = SubViewport.new(); vp.size = Vector2i(960, 780); vp.transparent_bg = true; vp.own_world_3d = true; vp.msaa_3d = Viewport.MSAA_4X; add_child(vp); var w:= WorldEnvironment.new(); var e:= Environment.new(); e.background_mode = Environment.BG_CLEAR_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.85, 0.88, 1.0); e.ambient_light_energy = 0.75; w.environment = e; vp.add_child(w)
		var l:= DirectionalLight3D.new(); vp.add_child(l); l.look_at_from_position(Vector3(-0.7, 0.8, 0.9), Vector3.ZERO); l.light_energy = 1.5; var c:= Camera3D.new(); vp.add_child(c); c.fov = 27.0; c.look_at_from_position(Vector3(0, 1.45, 5.6), Vector3(0, 1.02, 0)); c.current = true
	if va: va.queue_free(); va = null
	if got.has("i"): va = Actor.new(); vp.add_child(va); va.setup(Sim.AGES[age], info[Sim.AGES[age]], true, got.c, 0); va.rider.visible = false; va.scale = Vector3.ONE * (1.4 / float(info[Sim.AGES[age]].h))
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
func _rvend() -> void:
	rv = -1.0
	if vp: vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if va: va.queue_free(); va = null
func reel_x() -> float: var u:= clampf(rv / (RT - 0.35), 0.0, 1.0); return (24.28 if mt.nid % 2 == 0 else 23.8) * (1.0 - pow(1.0 - u, 3.4))
func _rv(dt: float) -> void:
	if rv < 0.0: return
	var a:= rv; rv += dt
	if va: va.tick(dt, 0.0); va.rotation.y = -1.12 + 0.3 * sin(maxf(0.0, rv - RT - 0.7) * 0.6)
	if rv < RT:
		var k:= int(reel_x() + 0.5)
		if k != tick_: tick_ = k; _snd("kick")
	if a < RT and rv >= RT: _snd("thud")
	if a < RT + 0.75 and rv >= RT + 0.75: _snd("go" if got.has("i") else "beep")
func _audio(dt: float, me) -> void:
	var run: bool = me.v > 4.5
	if run and not snd.hoof.playing: snd.hoof.play()
	elif not run and snd.hoof.playing: snd.hoof.stop()
	if run: snd.hoof.pitch_scale = clampf(me.v / act[0].nat, 0.75, 1.42)
	var far:= absf(me.z - sim.len); var k:= clampf(1.0 - far / 170.0, 0.0, 1.0) if state != "menu" else 0.0; land.crowd.set_shader_parameter("joy", clampf(k * 1.6, 0.0, 1.0))
	if state == "menu" and rv > RT + 0.7 and got.get("g", 0) > 2: k = clampf(1.6 - (rv - RT) * 0.45, 0.0, 1.0) * 0.6
	if k > 0.0 and not snd.crowd.playing: snd.crowd.play()
	elif k <= 0.0 and snd.crowd.playing: snd.crowd.stop()
	snd.crowd.volume_db = linear_to_db(maxf(0.001, k * 0.55))
func _hand() -> Vector3: return ub.j[Body.PR] + Vector3(0.012, -0.025, 0.01)
func _reins() -> void:
	rein.clear_surfaces(); rein.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	if state == "menu":
		var a:= act[0]; var hd:= a.bone(a.bh) * ((a.ring[0] + a.ring[1]) * 0.5 + Vector3(0, -0.01, 0.02)); var q:= uy.global_transform * _hand(); _strap(hd, q, (hd + q) * 0.5 + Vector3(0, -0.22, 0), 10, 0.009); _strap(q, uy.global_transform * (_hand() + Vector3(0.03, -0.55, 0.02)), q + Vector3(0, -0.3, 0.06), 5, 0.009)
		if a.rider.visible: _pair(a, 7)
		rein.surface_end(); return
	for i in 6:
		var a:= act[i]; if i > 0 and (not a.visible or a.global_position.distance_to(cam.global_position) > 26.0): continue
		_pair(a, 7 if i == 0 else 4)
	if esc and esc.visible:
		var q:= esc.saddle() * esc.seat.transform.affine_inverse() * esc.seat.transform * eb.transform * (eb.j[Body.PL] + Vector3(0, -0.02, 0))
		for k in 2: var p0:= esc.bone(esc.bh) * esc.ring[k]; _strap(p0, q, (p0 + q) * 0.5 + esc.global_transform.basis.x * (0.42 if k == 0 else -0.42) + Vector3(0, 0.05, 0), 9, 0.01)
	rein.surface_end()
func _pair(a: Actor, n: int) -> void:
	var hd:= a.bone(a.bh); var hand:= a.rbone(a.bl) * Vector3(0, 0, 0.02); var sx:= a.global_transform.basis.x
	for q in 2: var p0:= hd * a.ring[q]; _strap(p0, hand, (p0 + hand) * 0.5 + sx * (0.19 if a.ring[q].x > 0.0 else -0.19) + Vector3(0, -0.05, 0), n, 0.0085)
func _strap(p0: Vector3, p1: Vector3, c: Vector3, N: int, R: float) -> void:
	var pr:= []
	for j in N + 1:
		var t:= j / float(N); var p:= p0 * (1 - t) * (1 - t) + c * 2.0 * t * (1 - t) + p1 * t * t; var d:= ((c - p0) * (1 - t) + (p1 - c) * t).normalized(); var u:= d.cross(Vector3.UP).normalized(); var w:= u.cross(d); var rg:= [p + w * R, p - w * R * 0.6 + u * R, p - w * R * 0.6 - u * R]; var nn:= [w, (u - w).normalized(), (-u - w).normalized()]
		if j > 0:
			for s in 3:
				var s2:= (s + 1) % 3
				for x in [[pr[s], nn[s]], [rg[s], nn[s]], [pr[s2], nn[s2]], [pr[s2], nn[s2]], [rg[s], nn[s]], [rg[s2], nn[s2]]]: rein.surface_set_normal(x[1]); rein.surface_add_vertex(x[0])
		pr = rg
func _cam(dt: float) -> void:
	var fo:= focus()
	if fo != foc: foc = fo; snap = true
	var r:= sim.rs[fo]; var a:= act[fo]; var f:= Vector3(Sim.dx(r.z), (ground(r.z + 2.0) - ground(r.z - 2.0)) * 0.25, 1.0).normalized(); var s:= Vector3.UP.cross(f).normalized(); var g:= a.global_position; var h: float = info[Sim.AGES[age]].h; var pos: Vector3; var look: Vector3; var fov:= 50.0; var fp:= false; var sm:= 9.0
	if state == "menu":
		var vf:= Vector3(0.93, 0, 0.37); var rt:= Vector3(-vf.z, 0, vf.x); var c:= g + Vector3(sin(2.63), 0, cos(2.63)) * 0.72; var side:= 1.35 if hud.win != "" else 0.0; pos = c - vf.rotated(Vector3.UP, sin(clock * 0.2) * 0.06) * 5.1 - rt * side + Vector3(0, 1.45, 0); look = c - rt * side + Vector3(0, 0.98, 0); fov = 35.0 if hud.win == "" else 42.0; sm = 4.0
	elif me_done() and r.done > 0.0 and r.place == 1 and esc:
		var u:= smoothstep(0.0, 2.2, endt) if state == "race" and fo == 0 else 1.0; pos = g + f * lerpf(4.6, 7.0, u) + s * lerpf(2.9, 5.2, u) * (1.0 if fo == 0 or r.d < 0.0 else -1.0) + Vector3(0, lerpf(1.5, 1.9, u), 0); look = g + f * 1.7 * u + Vector3(0, h * 0.85 + 0.25 * u, 0); look += (pos - g).cross(Vector3.UP).normalized() * ((2.7 if fo == 0 or r.d < 0.0 else 1.8) if state == "end" else 0.0); fov = 44.0; sm = 3.0
	elif state == "end" or me_done(): var w:= 0.55 + clock * 0.0; pos = g + (f * 4.6 + s * 2.9) + Vector3(0, 1.5, 0); look = g + Vector3(0, h * 0.85, 0); look += (pos - g).cross(Vector3.UP).normalized() * (1.15 if state == "end" else 0.0); fov = 44.0; sm = 3.5
	elif view == 1:
		fp = true; var e1:= a.rbone(a.bc) * Vector3(0, 0.3, 0.22); var e2:= a.saddle() * Vector3(0, 0.72, -0.03); pos = e1.lerp(e2, 0.8); look = pos + a.global_transform.basis.z * 6.0 - Vector3(0, 3.0, 0); fov = 80.0; sm = 60.0
	else: pos = g - f * (4.7 + r.bo * 0.5) + Vector3(0, 2.75, 0); look = g + f * 5.4 + Vector3(0, 0.62, 0); fov = 52.0 + r.bo * 5.0
	if not fp: pos.y = maxf(pos.y, land.h(pos.x, pos.z) + 0.5)
	act[0].headless(fp); act[0].dust.visible = not fp
	var up:= (Vector3.UP * 3.0 + a.global_transform.basis.y).normalized() if fp else Vector3.UP; var q:= Basis.looking_at(look - pos, up).get_rotation_quaternion(); var rel:= pos - g
	if snap: cp = rel; cq = q; fv = fov; snap = false
	else: var k:= 1.0 - exp(-dt * sm); cp = rel if fp else cp.lerp(rel, k); cq = q if fp else cq.slerp(q, k); fv = lerpf(fv, fov, 1.0 - exp(-dt * 4.0))
	if shake > 0.0 and state == "race": rel_shake = Vector3(sin(clock * 61.0), cos(clock * 47.0), 0) * 0.05 * shake
	else: rel_shake = Vector3.ZERO
	cam.keep_aspect = Camera3D.KEEP_WIDTH if turned else Camera3D.KEEP_HEIGHT; cam.fov = fv; cam.global_transform = Transform3D(Basis(cq) * (Basis(Vector3.BACK, PI / 2.0) if turned else Basis.IDENTITY), g + cp + rel_shake)
var foc:= 0; var quit_:= -9.0; var live:= false
func me_done() -> bool: return sim.rs[0].done > 0.0
func _fps(dt: float) -> void:
	if state != "race" or low > 2: return
	fps.append(dt); if fps.size() < 90: return
	var s:= 0.0; for x in fps: s += x
	fps.clear()
	if s / 90.0 > 1.0 / 40.0:
		low += 1
		if low == 1: NDG.sharp(0.75)
		elif low == 2: sun.shadow_enabled = false
		else: NDG.sharp(0.6); get_viewport().msaa_3d = Viewport.MSAA_DISABLED
func _demo() -> void:
	mt.keep = false; mt.g = 1240; mt.open = 3; mt.box = [3, 2, 1, 0, 0, 0]; mt.lv = [2, 1, 0, 0, 0, 0]
	for q in [["heer", 0], ["heer", 0], ["zeerd", 1], ["bor", 2], ["har", 0], ["saaral", 3], ["huren", 4]]: var h:= mt.give(0, q[0], q[1]); h.k = mt.rng.randi() % 9; h.w = h.k / 3; h.r = h.k + 2
	for a in [1, 2, 3]: mt.give(a, ["bor", "huren", "saaral"][a - 1], a)
	for a in NDG.args(): if a.begins_with("--sel="): mt.sel[0] = int(a.substr(6))
func _shots() -> void:
	var i:= 0
	for q in shot.split(";"):
		var p:= q.split(","); view = int(p[2]); var T:= float(p[1])
		if p[0] == "do":
			for b in p.slice(3): _act(b)
		elif state == "menu": lvl = 0; _race(); count = float(p[1]) if p[0] == "count" else 0.01
		var n:= 0
		if p[0] == "dark": while n < 9000 and dark < 0.85: _step(1.0 / 30.0); n += 1
		elif p[0] == "air": while n < 9000 and not (sim.rs[0].air > 0.25 and sim.rs[0].air < 0.4): sim.rs[0].jump = sim.t > T; _step(1.0 / 30.0); n += 1
		elif p[0] == "near": while n < 9000 and not sim.obs.any(func(o): return o.k == int(T) and o.z - sim.rs[0].z > 6.0 and o.z - sim.rs[0].z < 7.0 and absf(o.d - sim.rs[0].d) < 4.0): _step(1.0 / 30.0); n += 1
		elif p[0] != "count":
			while (sim.t < T if p[0] == "race" else n < T * 30.0) and n < 9000: _step(1.0 / 30.0); n += 1
		if p[0] != "dark" and p[0] != "air": _step(1.0 / 30.0)
		await RenderingServer.frame_post_draw; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("/home/claude/w/gd/s%d.png" % i); i += 1
		if i == 1: print("гурвалжин ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	get_tree().quit()
func nd_title() -> String: return "Нээгдсэн нас: " + Sim.NAMES[clampi(mt.open, 0, 5)]
