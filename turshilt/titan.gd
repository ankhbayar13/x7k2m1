# Аварга биетүүдийн хөдөлгөөний суурь. Поз бүр зорилго л өгнө (G суваг), биеийн хэсэг бүр пүршээр дагана: хүч хөлөөс бөгс, цээж, гар, шийдмийн үзүүр рүү дамжина.
# Хөл нь газарт наалдаж (IK), бие холдвол алхаж дэлсэнэ. Шийдэм баруун гарт үргэлж атгаатай, хоёр гараар барихад зүүн гар нь бариулаа олно. Урт: загварын нэгж (1.0 = бүтэн өндөр), өнцөг: градус.
# Суваг: hip ташааны шилжилт, pel, tor, nek эргэлт, R L гарын атга хаана, C шийдмийн зүг (хажуу, дээш өнцөг), eR eL тохой хаашаа, fL fR хөл хаана (хажуу, 0, урагш), m = (эрүү, хоёр гараар 0..1, доош дарагдах)
extends "res://foe.gd"
var SCALE := 3.0; var BASE := {}; var KEYS := {}; var UP_ := {}; var HAND := "hand"; var FAST := {"hip": 1.15, "pel": 1.1, "tor": 1.0, "nek": 0.75, "R": 0.95, "L": 0.85, "C": 0.85, "eR": 0.8, "eL": 0.8, "fL": 1.2, "fR": 1.2, "m": 1.1}
var X := {}; var V := {}; var key := {}; var w_ := 8.0
var feet := {}; var thuds: Array = []            # thuds: газарт хөл дэлссэн цэгүүд (tul3.gd авч тоос, чичиргээ гаргана)
var ground := Callable()                         # (x, z) -> газрын өндөр; хоосон бол тэгш
var gaze := Vector3.INF; var look_ := Vector2.ZERO   # ширтэх цэг (дэлхийн)
var legup := {"L": 0.0, "R": 0.0}; var CLUB := 0.0   # CLUB: атгаас шийдмийн үзүүр хүртэл
var air := false; var was := Vector3.INF; var trail := {}; var lead := Vector3.ZERO; var push := Vector3.ZERO; var pv := Vector3.ZERO; var busy_ := 0.0
func setup(file: String, up: Dictionary, size: float, ink: float, gamma: float) -> void:
	SCALE = size; UP_ = up; root.scale = Vector3.ONE * size; for n in BASE: X[n] = BASE[n]; V[n] = Vector3.ZERO
	rig(file, up, ink, gamma)
func keys_of(a: String) -> Array: return KEYS.get(a, [])
func _goal(a: String, s: float) -> Dictionary:   # энэ агшны зорилго
	var g := BASE.duplicate(); w_ = 7.0; var K: Array = keys_of(a)
	for k in K: if s >= k[0]: g.merge(k[1], true); w_ = k[2] if k.size() > 2 else 9.0
	return g
func extra(_g: Dictionary) -> void: pass         # төрлийн нэмэлт хөдөлгөөн
func step(d: float) -> void:
	var n := maxi(1, ceili(d * 90.0)); n = mini(n, 400); var e := d / n
	for i in n: _sim(e, t + d * float(i + 1) / n)
	super(d)
func _sim(e: float, s: float) -> void:
	key = _goal(act, s); clock += e * 0.0; _walk(e); extra(key)
	for c in key:
		var w: float = w_ * FAST.get(c, 1.0); var z := 0.82 if w_ < 16.0 else 0.72; var x: Vector3 = X[c]; var v: Vector3 = V[c]; v += ((key[c] - x) * w * w - v * 2.0 * z * w) * e; X[c] = x + v * e; V[c] = v
	pv += (-push * 60.0 - pv * 9.0) * e; push += pv * e
func struck(f: int, s: float) -> void: super(f, s); var a := deg_to_rad(rotation_degrees.y); var _u := a; pv += Vector3(-s * [0.10, 0.16, 0.0][f], -0.03 * f, -[0.16, 0.26, 0.60][f])
# ---- хөл: дэлхийн цэгт тулна
func _floor(x: float, z: float) -> float: return ground.call(x, z) if ground.is_valid() else (global_position.y if is_inside_tree() else position.y)
func _me() -> Transform3D: return global_transform if is_inside_tree() else transform
func _spot(s: String, k := 1.0) -> Vector3:
	var o: Vector3 = key["f" + s]; var p := _me() * (Vector3(o.x, 0, o.z) * SCALE) + lead * k; p.y = _floor(p.x, p.z); return p
func plant() -> void:
	key = _goal(act, t); lead = Vector3.ZERO
	for s in ["L", "R"]: feet[s] = {"p": _spot(s), "a": _yaw(s), "f": Vector3.ZERO, "fa": 0.0, "k": 1.0, "y": 0.0}
func _yaw(s: String) -> float: return _me().basis.get_euler().y + deg_to_rad(key["f" + s].y)
func _walk(e: float) -> void:
	var me := _me().origin
	if was == Vector3.INF or was.distance_to(me) > SCALE * 0.7 or feet.is_empty(): was = me; plant()
	var v := (me - was) / maxf(e, 0.0001); if v.length() > 0.01 or e > 0.0: lead = lead.lerp((v * Vector3(1, 0, 1)).limit_length(SCALE) * 0.30, 1.0 - exp(-e * 9.0))
	was = me; busy_ = 0.0
	for s in ["L", "R"]:
		var f: Dictionary = feet[s]; var o: Dictionary = feet["R" if s == "L" else "L"]; var to := _spot(s)
		if air: f.p = f.p.lerp(_me() * (Vector3(key["f" + s].x * 0.9, 0, key["f" + s].z) * SCALE), 1.0 - exp(-e * 16.0)); f.k = 1.0; f.y = 0.0; f.a = lerp_angle(f.a, _yaw(s), 1.0 - exp(-e * 12.0)); continue
		if f.k >= 1.0:
			var off := Vector2(to.x - f.p.x, to.z - f.p.z).length() / SCALE; var twist := absf(angle_difference(f.a, _yaw(s))); var free: bool = o.k >= 1.0 or o.k > 0.86 or w_ > 16.0
			if free and (off > ((0.10 + minf(lead.length() * 0.22, 0.09)) if w_ < 16.0 else 0.06) or twist > 0.55) or free and off > 0.035 and lead.length() < 0.02 and o.k >= 1.0 and w_ < 16.0 and t > 0.25: f.k = 0.0; f.f = f.p; f.fa = f.a; f.d = clampf(0.56 - lead.length() * 0.28, 0.32, 0.52) if w_ < 16.0 else 0.13; f.h = clampf(off * 0.55, 0.03, 0.10)
		if f.k < 1.0:
			f.k = minf(1.0, f.k + e / f.d); var q := smoothstep(0.0, 1.0, f.k); f.p = (f.f as Vector3).lerp(to, q); f.a = lerp_angle(f.fa, _yaw(s), q); f.y = sin(pow(f.k, 0.8) * PI) * f.h; busy_ = sin(f.k * PI) * (1.0 if s == "L" else -1.0)
			if f.k >= 1.0: f.y = 0.0; thuds.append([f.p, f.h * 10.0])
# ---- поз тавих
static func _frame(dir: Vector3, pole: Vector3) -> Basis: var y := -dir.normalized(); var x := y.cross(pole).normalized(); return Basis(x, y, x.cross(y))   # -y нь мөчний дагуу, z нь pole зүг
func _two(a: Vector3, b: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:   # тохой, өвдөгний цэг
	var g := b - a; var d := clampf(g.length(), absf(l1 - l2) + 0.004, (l1 + l2) * 0.9985); var u := g.normalized(); var c := (l1 * l1 + d * d - l2 * l2) / (2.0 * d); var h := sqrt(maxf(l1 * l1 - c * c, 0.0)); var p := (pole - u * pole.dot(u)).normalized(); return a + u * c + p * h
func _limb(up: String, lo: String, end: String, base: Transform3D, a: Vector3, g: Vector3, pole: Vector3, rest: Vector3) -> Array:   # base: эцгийн байрлал (root дотор). Буцаана: доод мөчний байрлал
	var r1: Vector3 = piv[lo]; var r2: Vector3 = piv[end]; var e := _two(a, g, r1.length(), r2.length(), pole); var u := g - a; var d: float = minf(u.length(), (r1.length() + r2.length()) * 0.9985); var gg := a + u.normalized() * d
	var b1 := _frame(e - a, pole) * _frame(r1, rest).inverse(); var b2 := _frame(gg - e, pole) * _frame(r2, rest).inverse()
	part[up].transform = base.affine_inverse() * Transform3D(b1, a); var t1 := Transform3D(b1, a); part[lo].transform = t1.affine_inverse() * Transform3D(b2, e); return [Transform3D(b2, e), gg]
static func _dir(c: Vector3) -> Vector3: var y := deg_to_rad(c.x); var p := deg_to_rad(c.y); return Vector3(cos(p) * sin(y), sin(p), cos(p) * cos(y))
static func _eul(v: Vector3) -> Basis: return Basis.from_euler(Vector3(deg_to_rad(v.x), deg_to_rad(v.y), deg_to_rad(v.z)))
var hands := {}                                  # {R: байрлал, L: ...} root дотор: сэлмийн мөр, шийдмийн үзүүр
func pose() -> void:
	if X.is_empty(): return
	if feet.is_empty(): _walk(0.0)
	var m: Vector3 = X.m; var inv := _me().affine_inverse(); var loc := {}
	for s in feet: var f: Dictionary = feet[s]; var p: Vector3 = inv * f.p; loc[s] = p / SCALE + Vector3(0, f.y + legup[s], 0)
	root.position = Vector3(0, lift, 0); if lift > 0.0 and not air: for s in loc: loc[s].y -= lift / SCALE
	# ташаа: алхахад тулсан хөл рүүгээ жин шилжүүлнэ
	var b := sin(clock * 1.7); var mid: Vector3 = (loc.L + loc.R) * 0.5; var hip: Vector3 = X.hip + Vector3(-busy_ * 0.030, -absf(busy_) * 0.012 + b * 0.004 - m.z * 0.08, 0) + push * 0.35; if not air: hip += Vector3(mid.x * 0.35, minf(0.0, minf(loc.L.y, loc.R.y) + 0.0), mid.z * 0.35)
	var dz: float = loc.L.z - loc.R.z; var P := Transform3D(_eul(X.pel + Vector3(0, -dz * 26.0 * (0.0 if air else 1.0), busy_ * 3.0)), piv.pelvis + hip); part.pelvis.transform = P
	var T := P * Transform3D(_eul(X.tor + Vector3(b * 1.2 + push.z * 60.0, dz * 40.0 * (0.0 if air else 1.0), -busy_ * 4.0 + push.x * 60.0)), piv.torso); part.torso.transform = P.affine_inverse() * T
	# толгой ширтэнэ
	var H := T * Transform3D(Basis(), piv.head); var want := Vector2.ZERO
	if gaze != Vector3.INF: var g: Vector3 = Transform3D(_eul(Vector3(0, X.tor.y + X.pel.y, 0)), H.origin).affine_inverse() * (inv * gaze / SCALE); want = Vector2(clampf(rad_to_deg(atan2(g.x, g.z)), -58, 58), clampf(-rad_to_deg(atan2(g.y, Vector2(g.x, g.z).length())), -30, 46))
	look_ = look_.lerp(want, 1.0 - exp(-dt * 6.0)) if dt > 0.0 else want
	var tilt := _eul(Vector3(X.nek.x + look_.y, X.nek.y + look_.x, X.nek.z)); var hb := _eul(Vector3(0, X.tor.y + X.pel.y, 0)) * tilt if gaze != Vector3.INF else T.basis * tilt; H.basis = hb; part.head.transform = T.affine_inverse() * H
	if part.has("jaw"): _r("jaw", m.x)
	# хөл
	for s in ["L", "R"]:
		var a := P * (piv["thigh" + s] as Vector3); var f: Dictionary = feet[s]; var ya: float = f.a - _me().basis.get_euler().y; var fw := Vector3(sin(ya), 0, cos(ya)); var q: Vector3 = loc[s] + Vector3(0, ankle, 0) - fw * back_; var L: float = (piv["shin" + s] as Vector3).length() + (piv["foot" + s] as Vector3).length(); var pit := 0.0
		if air: pit = 0.6; q.y = maxf(q.y, a.y - L * 0.86)
		else:
			var over := (q - a).length() - L * 0.975
			if over > 0.0: pit = clampf(over * 9.0, 0.0, 0.95); q += (a - q).normalized() * over; q += Vector3(0, 0, 0)
			if f.k < 1.0: pit += sin(f.k * PI) * 0.45 * (1.0 - f.k) * 1.6
		var out := 1.0 if s == "L" else -1.0; var r := _limb("thigh" + s, "shin" + s, "foot" + s, P, a, q, (fw + Vector3(out * 0.30, 0, 0)).normalized(), Vector3(out * 0.12, 0, 1)); part["foot" + s].transform = (r[0] as Transform3D).affine_inverse() * Transform3D(Basis(Vector3.UP, ya) * Basis(Vector3.RIGHT, pit), r[1])
	# гар, шийдэм
	var C := _dir(X.C); if CLUB > 0.0 and not air: var ry: float = X.R.y; if ry + C.y * CLUB < 0.035: var sy := clampf((0.035 - ry) / CLUB, -1.0, 1.0); var hz := Vector2(C.x, C.z).normalized() * sqrt(1.0 - sy * sy); C = Vector3(hz.x, sy, hz.y)   # үзүүр нь газар руу орохгүй
	hands.C = C; _arm("R", T, X.R + push * 0.3, C, X.eR); var two := clampf(m.y, 0.0, 1.0); hands.R = X.R
	var gl: Vector3 = (hands.R_at as Vector3) - C * 0.108; var free_: Vector3 = X.L; _arm("L", T, free_.lerp(gl, smoothstep(0.0, 1.0, two)), C if two > 0.5 else (_dir(X.D) if X.has("D") else Vector3(-0.35, 0.10, 0.93).normalized()), X.eL)
	_cloth()
	if not air: pass
	fade(_gone())
func _gone() -> float: return 0.0
var ankle := 0.078; var back_ := 0.0; var fist := Vector3(.007, -.074, .002)   # fist: гарын хэсгийн төвөөс атга хүртэл (зүүн гарынх)
func _arm(s: String, T: Transform3D, g: Vector3, c: Vector3, pole: Vector3) -> void:
	var a := T * (piv["uarm" + s] as Vector3); var out := 1.0 if s == "L" else -1.0; var o := Vector3(fist.x * out, fist.y, fist.z); var hb := Basis(); var g0 := g; var r: Array
	var e := _two(a, g, (piv["farm" + s] as Vector3).length(), (piv[HAND + s] as Vector3).length() + fist.length() * 0.8, pole)
	for i in 2:
		var y := (e - g0).normalized(); y = (y - c * y.dot(c)); y = y.normalized() if y.length() > 0.05 else Vector3.UP; hb = Basis(y.cross(c), y, c); r = _limb("uarm" + s, "farm" + s, HAND + s, T, a, g0 - hb * o, pole, Vector3(0, 0, -1)); e = (r[0] as Transform3D).origin
	part[HAND + s].transform = (r[0] as Transform3D).affine_inverse() * Transform3D(hb, r[1]); hands[s + "_at"] = (r[1] as Vector3) + hb * o; hands[s + "_b"] = hb
# үс, сахал, нөмрөг, банзал: дүүжин шиг хоцорч дагана. [хэсэг, татах хүч, эцгийн налалтыг хэр эсэргүүцэх, хязгаар]
var CLOTH: Array = []
func _cloth() -> void:
	for c in CLOTH:
		var n: String = c[0]; if not part.has(n): continue
		var pr: Transform3D = _xf(UP_[n]); var p: Vector3 = _me() * (root.transform * (pr * (piv[n] as Vector3))); if not trail.has(n): trail[n] = [p, Vector2.ZERO, Vector2.ZERO]
		var st: Array = trail[n]; var v: Vector3 = ((p - st[0]) / maxf(dt, 0.001)).limit_length(9.0) if dt > 0.0 else Vector3.ZERO; st[0] = p; var l: Vector3 = (_me().basis * pr.basis.orthonormalized()).inverse() * v / SCALE; var up: Vector3 = pr.basis.orthonormalized().inverse() * Vector3.UP
		var c1: float = c[1]; var c2: float = c[2]; var g := Vector2(rad_to_deg(atan2(up.z, maxf(up.y, 0.2))) * c2, -rad_to_deg(atan2(up.x, maxf(up.y, 0.2))) * c2) + Vector2(l.z, -l.x) * c1 + Vector2(sin(clock * 1.8 + p.x), cos(clock * 1.3)) * 1.3
		var x: Vector2 = st[1]; var q: Vector2 = st[2]; var k := maxi(1, ceili(dt * 90.0)); k = mini(k, 30)
		for i in k: var e := minf(dt, 0.33) / k; q += ((g - x) * 80.0 - q * 6.5) * e; x += q * e
		x = Vector2(clampf(x.x, c[3][0], c[3][1]), clampf(x.y, -c[3][2], c[3][2])); st[1] = x; st[2] = q; _r(n, x.x + (c[4] if c.size() > 4 else 0.0), 0, x.y)
func _xf(n: String) -> Transform3D:   # root дотор
	var x: Transform3D = part[n].transform
	while UP_.has(n): n = UP_[n]; x = part[n].transform * x
	return x
func pt(n: String, o := Vector3.ZERO) -> Vector3: return _me() * (root.transform * (_xf(n) * o))   # хэсэг дээрх цэг дэлхийд
