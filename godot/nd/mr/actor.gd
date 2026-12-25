# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends Node3D
const Body = preload("res://nd/mr/body.gd")
const COAT:={"heer": [[118, 64, 36], [158, 92, 52], [26, 20, 18], [52, 34, 28], [22, 17, 15], [48, 42, 38], 1.0, 0.0], "huren": [[78, 38, 26], [96, 52, 36], [50, 26, 20], [56, 34, 28], [46, 24, 18], [54, 44, 38], 0.8, 0.0],
	"zeerd": [[160, 86, 46], [205, 128, 72], [138, 74, 40], [168, 104, 74], [140, 76, 42], [120, 92, 66], 0.6, 0.0], "bor": [[142, 136, 132], [182, 176, 170], [62, 56, 55], [78, 68, 66], [66, 60, 60], [62, 56, 52], 1.0, 1.0],
	"saaral": [[186, 183, 177], [200, 196, 189], [168, 162, 156], [112, 100, 98], [178, 174, 166], [96, 88, 80], 0.8, 0.0], "har": [[31, 28, 29], [44, 38, 36], [20, 18, 19], [40, 34, 33], [15, 14, 15], [42, 38, 36], 1.0, 0.0]}
const SILK:= [
	[[34, 92, 190], [34, 92, 190], [200, 36, 32], [240, 150, 30], [236, 206, 120], 2, 0.0, "Үүлэн хөх"], [[206, 44, 40], [240, 240, 236], [206, 44, 40], [236, 170, 40], [250, 196, 80], 3, 0.0, "Бадам улаан"], [[242, 196, 40], [196, 40, 36], [196, 40, 36], [40, 110, 200], [176, 52, 20], 2, 0.0, "Наран шар"],
	[[40, 150, 84], [236, 190, 50], [40, 150, 84], [214, 70, 34], [236, 220, 120], 1, 0.0, "Хангай ногоон"], [[236, 120, 36], [30, 60, 130], [236, 120, 36], [250, 210, 70], [255, 226, 150], 3, 0.0, "Говийн улбар"], [[150, 40, 150], [60, 30, 90], [240, 196, 60], [250, 210, 70], [244, 190, 240], 2, 0.0, "Ягаан торго"],
	[[18, 128, 140], [12, 58, 84], [18, 128, 140], [242, 206, 96], [120, 236, 226], 4, 0.35, "Оюу өлзий"], [[24, 26, 34], [24, 26, 34], [140, 24, 28], [214, 166, 66], [230, 184, 84], 1, 0.5, "Хар алт"], [[232, 236, 244], [44, 80, 170], [44, 80, 170], [90, 150, 230], [70, 116, 214], 2, 0.4, "Цагаан мөнгө"],
	[[134, 14, 30], [134, 14, 30], [222, 170, 60], [245, 200, 90], [255, 206, 92], 3, 0.9, "Хааны улаан"], [[18, 34, 104], [18, 34, 104], [222, 170, 60], [245, 200, 90], [255, 212, 110], 2, 0.9, "Хааны хөх"], [[176, 124, 26], [104, 16, 18], [104, 16, 18], [255, 224, 140], [255, 240, 176], 4, 1.0, "Алтан ургийн"]]
static var HS: Shader = null; static var RS: Shader = null; static var DT: Texture2D = null
var ap: AnimationPlayer; var rp: AnimationPlayer; var sk: Skeleton3D; var rk: Skeleton3D; var seat: BoneAttachment3D; var rider: Node3D
var nat:= 9.0; var ring: Array[Vector3] = []; var dust: CPUParticles3D; var bh:= 0; var bl:= 0; var bc:= 0; var bs:= 0; var bn:= 0; var ph:= 0.0; var cur:= ""; var wt:= 0.0; var side:= 0; var hi:= false; var blob: MeshInstance3D; var rm: ShaderMaterial
static func col(a: Array) -> Color: return Color(a[0] / 255.0, a[1] / 255.0, a[2] / 255.0)
static func find(n: Node, c: String) -> Node:
	if n.is_class(c): return n
	for q in n.get_children():
		var r:= find(q, c)
		if r: return r
	return null
static func meshes(n: Node, out: Array) -> void:
	if n is MeshInstance3D: out.append(n)
	for q in n.get_children(): meshes(q, out)
func setup(age: String, info: Dictionary, detailed: bool, coat: String, silk: int, num:= 0) -> void:
	if HS == null: HS = load("res://nd/mr/horse.gdshader"); RS = load("res://nd/mr/rider.gdshader"); DT = load("res://nd/mr/a/dust.ctex")
	hi = detailed; nat = info.speed; var sfx:= "_hi.scn" if hi else "_lo.scn"
	var h: Node3D = (load("res://nd/mr/m/" + age + sfx) as PackedScene).instantiate(); add_child(h); rider = (load("res://nd/mr/m/r_" + age + sfx) as PackedScene).instantiate()
	for q in 2: ring.append(Vector3(info.ring[q][0], info.ring[q][1], info.ring[q][2]))
	var m:= ShaderMaterial.new(); m.shader = HS; var c: Array = COAT[coat]
	for i in 6: m.set_shader_parameter("blpzhf"[i], col(c[i]))
	m.set_shader_parameter("leg", c[6]); m.set_shader_parameter("dap", c[7])
	var w:= ShaderMaterial.new(); w.shader = RS; rm = w; w.set_shader_parameter("pt", Body.tx("pat")); w.set_shader_parameter("em", Body.tx("emb")); w.set_shader_parameter("num", float(num))
	dress(silk)
	var L:= []; meshes(h, L)
	for x: MeshInstance3D in L: x.material_override = m; x.extra_cull_margin = 1.0
	L.clear(); meshes(rider, L)
	for x: MeshInstance3D in L: x.material_override = w; x.extra_cull_margin = 2.0
	sk = find(h, "Skeleton3D"); rk = find(rider, "Skeleton3D"); ap = find(h, "AnimationPlayer"); rp = find(rider, "AnimationPlayer")
	seat = BoneAttachment3D.new(); sk.add_child(seat); seat.bone_name = "Saddle"; seat.add_child(rider)
	bh = sk.find_bone("Head"); bs = sk.find_bone("Saddle"); bl = rk.find_bone("LHand"); bc = rk.find_bone("Chest"); bn = rk.find_bone("Neck")
	for p in [ap, rp]:
		p.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		for n in p.get_animation_list(): p.get_animation(n).loop_mode = Animation.LOOP_LINEAR
	ph = randf(); go("Idle", 0.0); ap.seek(ph * 3.0, true); rp.seek(ph * 3.0, true)
	var b:= MeshInstance3D.new(); blob = b; var bq:= PlaneMesh.new(); bq.size = Vector2(1.1, 2.3); b.mesh = bq; b.position = Vector3(0, 0.02, 0.1); add_child(b)
	var bm:= StandardMaterial3D.new(); bm.albedo_texture = load("res://nd/mr/a/blob.ctex"); bm.albedo_color = Color(1, 1, 1, 0.5); bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; b.material_override = bm; b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dust = CPUParticles3D.new(); dust.amount = 16; dust.lifetime = 1.1; dust.local_coords = false; dust.emitting = false; dust.position = Vector3(0, 0.12, -0.7); dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX; dust.emission_box_extents = Vector3(0.25, 0.05, 0.5)
	dust.direction = Vector3(0, 0.5, 1); dust.spread = 35.0; dust.initial_velocity_min = 1.0; dust.initial_velocity_max = 3.0; dust.gravity = Vector3(0, 0.4, 0); dust.damping_min = 1.0; dust.damping_max = 2.0; dust.scale_amount_min = 0.7; dust.scale_amount_max = 1.5; dust.angle_max = 360.0
	var sc:= Curve.new(); sc.max_value = 2.0; sc.add_point(Vector2(0, 0.3)); sc.add_point(Vector2(1, 1.7)); dust.scale_amount_curve = sc
	var g:= Gradient.new(); g.set_color(0, Color(0.74, 0.6, 0.42, 0.42)); g.set_color(1, Color(0.8, 0.7, 0.55, 0.0)); dust.color_ramp = g
	var q:= QuadMesh.new(); q.size = Vector2(1, 1); var dm:= StandardMaterial3D.new(); dm.albedo_texture = DT; dm.vertex_color_use_as_albedo = true; dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; dm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES; dm.billboard_keep_scale = true; q.material = dm; dust.mesh = q; dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(dust)
func dress(k: int) -> void:
	var d: Array = SILK[k]
	for i in 4: rm.set_shader_parameter(["cs", "cp", "ct", "cb"][i], col(d[i]))
	rm.set_shader_parameter("pc", col(d[4])); rm.set_shader_parameter("pat", d[5]); rm.set_shader_parameter("gl", d[6])
func go(n: String, blend:= 0.25) -> void:
	if cur == n: return
	cur = n; ap.play(n, blend); wt = 0.0; rp.play(n, blend)
func whip(first: bool) -> void:
	if first: rp.play("WhipX", 0.12); rp.seek(0.9333 * side + 0.03, false); side = 1 - side
	else: rp.play("Whip", 0.12); rp.seek(0.0, false)
	wt = 0.9
func strike(s: int) -> void: rp.play("WhipX", 0.1); rp.seek(0.9333 * s + 0.16, false); wt = 0.77
func tick(dt: float, v: float, slow:= 1.0) -> void:
	go("Idle" if v < 0.4 else "Trot" if v < 4.5 else "Gallop"); var k:= 1.0
	if cur == "Gallop": k = clampf(v / nat, 0.75, 1.42)
	elif cur == "Trot": k = clampf(v / 3.4, 0.6, 1.5)
	k *= slow; ap.advance(dt * k); var had:= wt > 0.0; wt -= dt
	if had and wt <= 0.0: rp.play(cur, 0.18); rp.seek(fmod(ap.current_animation_position, rp.current_animation_length), false)
	rp.advance(dt * (1.0 if wt > 0.0 else k)); dust.emitting = v > 5.0 and slow > 0.9
func bone(b: int) -> Transform3D: return sk.global_transform * sk.get_bone_global_pose(b)
func saddle() -> Transform3D: return bone(bs)
func rbone(b: int) -> Transform3D: return saddle() * rider.transform * _up(rk) * rk.get_bone_global_pose(b)
func _up(n: Node3D) -> Transform3D:
	var t:= n.transform; var p:= n.get_parent()
	while p != rider and p is Node3D: t = p.transform * t; p = p.get_parent()
	return t
func headless(on: bool) -> void: rk.set_bone_pose_scale(bn, Vector3.ONE * (0.0001 if on else 1.0))
static func nd_free() -> void: HS = null; RS = null; DT = null
