# Naadam: wrestling, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends RefCounted
const Body = preload("res://nd/bu/body.gd")
const Bokh = preload("res://nd/bu/bokh.gd")
var LU:= 0.44; var LS:= 0.4; var AU:= 0.29; var AF:= 0.26; var HW:= 0.1; var SW:= 0.2; var T1:= 0.5; var T2:= 0.1
var sc:= 1.0; var girth:= 0.0; var mus:= 0.8; var wgt:= 0.6
var b: Body
var j: Array[Vector3] = []
var pj: Array[Vector3] = []
var root:= Vector3.ZERO
var f:= Vector3.RIGHT
var sway:= Vector2.ZERO
var sv:= Vector2.ZERO
var stam:= 1.0
var push:= 0.0
var crouch:= 0.1; var crouch_t:= 0.1
var lean:= 0.5; var lean_t:= 0.5
var twist:= 0.0; var twist_t:= 0.0
var tilt:= 0.0
var hipoff:= Vector3.ZERO
var foot: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var ft:= [-1.0, -1.0]
var ff: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var fto: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var fover:= [null, null]
var hand:= [Vector3.ZERO, Vector3.ZERO]
var hcur:= [Vector3.ZERO, Vector3.ZERO]
var hinit:= false
var palm:= [Vector3.DOWN, Vector3.DOWN]
var rag:= false
var rag_t:= 0.0
var landed:= false
var land_v:= 0.0
var idle:= 0.0
var ph:= randf() * 6.0
var stepped:= false
var look_at:= Vector3.ZERO
var le:= 0.0; var hp:= 0.0; var tp:= 0.0
var tight:= 0.0; var tight_t:= 0.0
var strain:= 0.0; var pp:= 0.0; var dip:= 0.0
var koff: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var aoff: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]; var toff:= Vector3.ZERO
var wv:= 0.0
var akimbo:= 0.0
var wid:= 1.0
var held:= false
func _init(body: Body) -> void:
	b = body; resize(); j.assign(Body.REST); pj.assign(Body.REST)
func resize() -> void:
	var R:= Body.REST; sc = b.sc; girth = b.girth; mus = b.mus; wgt = b.wgt; LU = (R[0] - R[2]).length() * sc; LS = (R[2] - R[4]).length() * sc; AU = (R[8] - R[10]).length() * sc; AF = (R[10] - R[12]).length() * sc; HW = Body.HW * sc; SW = Body.SW * sc; T1 = Body.T1 * sc; T2 = Body.T2 * sc
func left() -> Vector3: return Vector3.UP.cross(f)
func stance(i: int) -> Vector3:
	var s:= 1.0 if i == 0 else -1.0
	return root + f * (lerpf(0.2, 0.24, tight) if i == 0 else lerpf(-0.24, -0.36, tight)) * wid * sc + left() * s * lerpf(0.2, 0.27, tight) * wid * sc
func place(r: Vector3, face: Vector3) -> void:
	root = r; f = face; sway = Vector2.ZERO; sv = Vector2.ZERO; rag = false; landed = false; held = false; rag_t = 0.0
	stam = 1.0; push = 0.0; crouch = 0.1; crouch_t = 0.1; lean = 0.5; lean_t = 0.5; twist = 0.0; twist_t = 0.0; tilt = 0.0; hipoff = Vector3.ZERO; hoff = Vector3.ZERO; hinit = false; le = 0.0; hp = 0.0; tp = 0.0; tight = 0.0; tight_t = 0.0; strain = 0.0; pp = 0.0; dip = 0.0; toff = Vector3.ZERO; b.toe = [null, null]
	for i in 2: koff[i] = Vector3.ZERO; aoff[i] = Vector3.ZERO
	for i in 2: foot[i] = stance(i); ft[i] = -1.0; fover[i] = null
func feet(dt: float, vel: Vector3) -> void:
	stepped = false
	for i in 2:
		if fover[i] != null:
			foot[i] = foot[i].lerp(fover[i], 1.0 - exp(-dt * 16.0)); ft[i] = -1.0; continue
		if ft[i] >= 0.0:
			ft[i] += dt / lerpf(0.27, 0.33, tight)
			fto[i] = fto[i].lerp(stance(i) + vel * 0.1, 1.0 - exp(-dt * 9.0)); fto[i].y = 0.0
			var k: float = minf(ft[i], 1.0); var e:= k * k * (3.0 - 2.0 * k)
			foot[i] = ff[i].lerp(fto[i], e) + Vector3.UP * sin(k * PI) * lerpf(0.085, 0.055, tight)
			if k >= 1.0: ft[i] = -1.0; foot[i].y = 0.0; stepped = true; dip = 0.03
	idle += dt
	if ft[0] < 0.0 and ft[1] < 0.0 and fover[0] == null and fover[1] == null:
		var d0:= (stance(0) + vel * 0.12 + f * sway.x * 0.22 - foot[0]).length(); var d1:= (stance(1) + vel * 0.12 + f * sway.x * 0.22 - foot[1]).length()
		var i:= 0 if d0 > d1 else 1; var d:= maxf(d0, d1)
		if d > lerpf(0.13, 0.15, tight) or (idle > 0.7 and d > 0.05) or foot[i].y > 0.03:
			ft[i] = 0.0; ff[i] = foot[i]; fto[i] = stance(i) + vel * 0.12 + f * sway.x * 0.22; fto[i].y = 0.0; idle = 0.0
func plant() -> void:
	stepped = false; idle = 0.0
	for i in 2: ft[i] = -1.0; foot[i] = stance(i); foot[i].y = 0.0
func foot_up() -> bool: return ft[0] >= 0.0 or ft[1] >= 0.0
func trunk(dt: float) -> void:
	var a:= 1.0 - exp(-dt * 9.0)
	crouch = lerpf(crouch, crouch_t, a); lean = lerpf(lean, lean_t, a); twist = lerpf(twist, twist_t, a)
	ph += dt
	le = lerpf(le, push, 1.0 - exp(-dt * 13.0)); hp = lerpf(hp, le, 1.0 - exp(-dt * 10.0)); tp = lerpf(tp, hp, 1.0 - exp(-dt * 10.0))
	tight = lerpf(tight, tight_t, 1.0 - exp(-dt * 7.0)); dip = lerpf(dip, 0.0, 1.0 - exp(-dt * 9.0))
	var l:= left(); var sup:= 0.0
	if ft[0] >= 0.0: sup = -0.05
	if ft[1] >= 0.0: sup = 0.05
	tilt = lerpf(tilt, sup, 1.0 - exp(-dt * 8.0))
	var mid:= (foot[0] + foot[1]) * 0.5; mid.y = 0.0
	var gp:= mid.lerp(root, 0.55)
	var hm:= gp + Vector3.UP * (0.86 * sc - crouch - dip - absf(hp) * 0.035 * tight + sin(ph * 2.1) * 0.006) + f * (sway.x * 0.2 - lean * 0.18 + hp * 0.1 * tight) + l * (sway.y * 0.2 + tilt) + hipoff
	for i in 2:
		var an: Vector3 = foot[i] + Vector3.UP * 0.1 * sc; var hh:= hm + l * (HW if i == 0 else -HW); var dd:= hh - an
		if dd.length() > LU + LS - 0.02: hm -= dd.normalized() * (dd.length() - LU - LS + 0.02)
	var la:= lean + sway.x * lerpf(0.55, 0.42, tight) + tp * 0.13 * tight
	var up:= (Vector3.UP * cos(la) + f * sin(la) + l * (tilt * -0.8 + sway.y * 0.5 - 0.1 * tight)).normalized()
	var hl:= l.rotated(Vector3.UP, -0.22 + twist * 0.4); var sl:= l.rotated(Vector3.UP, twist)
	sl = (sl - up * sl.dot(up)).normalized()
	var hx:= (hl - up * hl.dot(up) * 0.4).normalized()
	j[Body.HL] = hm + hx * HW; j[Body.HR] = hm - hx * HW
	var br:= 1.0 + sin(ph * 2.1) * 0.004
	var sm:= hm + up * T1 * br
	var tr:= strain * strain * 0.0065; sm += (l * sin(ph * 81.0) + Vector3.UP * sin(ph * 67.0 + 1.0) + f * sin(ph * 93.0 + 2.0)) * tr
	j[Body.SL] = sm + sl * SW; j[Body.SR] = sm - sl * SW
	j[Body.NK] = sm + up * T2
	var hup:= (up * lerpf(0.75, 0.8, tight) + Vector3.UP * lerpf(0.55, 0.38, tight) - l * 0.26 * tight).normalized()
	j[Body.HD] = j[Body.NK] + hup * 0.185 * sc
static func ik(a: Vector3, t: Vector3, l1: float, l2: float, pole: Vector3) -> Vector3:
	var d:= t - a; var L:= clampf(d.length(), 0.08, l1 + l2 - 0.002); var n:= d.normalized()
	var x:= (l1 * l1 - l2 * l2 + L * L) / (2.0 * L); var h:= sqrt(maxf(0.0, l1 * l1 - x * x))
	var p:= pole - n * n.dot(pole); p = p.normalized() if p.length_squared() > 1e-06 else Vector3.UP
	return a + n * x + p * h
func chest() -> Basis:
	return Body.body_fr(Vector3.ZERO, j[8] + j[9] - j[0] - j[1], j[8] - j[9]).basis * rchest()
static var _rc = null
static func rchest() -> Basis:
	if _rc == null: var R:= Body.REST; _rc = Body.body_fr(Vector3.ZERO, R[8] + R[9] - R[0] - R[1], R[8] - R[9]).basis.inverse()
	return _rc
func limbs(dt: float) -> void:
	var l:= left()
	var tup:= ((j[Body.SL] + j[Body.SR]) * 0.5 - (j[Body.HL] + j[Body.HR]) * 0.5).normalized()
	for i in 2:
		var s:= 1.0 if i == 0 else -1.0
		var an:= foot[i] + Vector3.UP * 0.1 * sc
		var lift:= clampf(foot[i].y / 0.08, 0.0, 1.0)
		var hj: Vector3 = j[Body.HL + i]; var d:= an - hj
		if d.length() > LU + LS - 0.002: an = hj + d.normalized() * (LU + LS - 0.002)
		j[Body.AL + i] = an
		j[Body.KL + i] = ik(hj, an, LU, LS, f + l * s * lerpf(0.42, 0.62, tight))
		var td: Vector3 = (f + l * s * 0.38).normalized()
		if b.toe[i] != null: td = b.toe[i]
		var tl:= (td * 0.16 + Vector3.DOWN * (0.05 + 0.06 * lift)).normalized(); var sd:= (an - j[Body.KL + i]).normalized()
		var ex:= acos(clampf(sd.dot(tl), -1.0, 1.0)) - 2.15
		if ex > 0.0:
			ex = minf(ex, 0.75); var ax:= td.cross(Vector3.DOWN).normalized(); tl = tl.rotated(ax, ex); an += Vector3.UP * sin(ex) * 0.15; j[Body.AL + i] = an; j[Body.KL + i] = ik(hj, an, LU, LS, f + l * s * lerpf(0.42, 0.62, tight))
		j[Body.TL + i] = an + tl * 0.168 * sc
		var sh: Vector3 = j[Body.SL + i]
		if not hinit: hcur[i] = hand[i]
		hcur[i] = (hcur[i] as Vector3).lerp(hand[i], 1.0 - exp(-dt * 15.0))
		var w: Vector3 = hcur[i]; var dv:= w - sh
		if dv.length() > AU + AF - 0.004: w = sh + dv.normalized() * (AU + AF - 0.004)
		elif dv.length() < 0.345 * sc: w = sh + (dv + f * 0.1 - tup * 0.06).normalized() * 0.345 * sc
		j[Body.WL + i] = w
		var ud:= (w - sh).normalized(); var wish:= l * s * lerpf(0.9, 0.75, tight) - tup * lerpf(0.7, 0.9, tight) - f * 0.15
		var pole:= Body.clamp_pole(ud, Body.arm_pole(i, chest(), ud), wish - ud * ud.dot(wish), 1.1)
		if akimbo > 0.01: var wo:= l * s - f * 0.42; pole = pole.lerp((wo - ud * ud.dot(wo)).normalized() * pole.length(), akimbo)
		j[Body.EL + i] = ik(sh, w, AU, AF, pole)
		var fd:= (w - j[Body.EL + i]).normalized(); var pn: Vector3 = palm[i]
		var hd:= (fd - pn * fd.dot(pn) * hbend).normalized()
		j[Body.PL + i] = w + hd * 0.085 * sc
		b.palm[i] = (b.palm[i] as Vector3).lerp(pn, 1.0 - exp(-dt * 12.0))
	hinit = true; b.open = lerpf(b.open, open, 1.0 - exp(-dt * 9.0))
	b.look = look_at - j[Body.HD] if look_at != Vector3.ZERO else f
func hips() -> void:
	akimbo = 1.0; hbend = 1.0; open = 0.35; var l:= left(); var hm:= (j[0] + j[1]) * 0.5; var tup:= ((j[8] + j[9]) * 0.5 - hm).normalized()
	for i in 2: var s:= 1.0 if i == 0 else -1.0; hand[i] = hm + l * s * (HW + (0.092 + maxf(0.0, girth) * 0.55 + 0.03 * maxf(0.0, wgt - 0.4)) * sc) + tup * 0.145 * sc + f * 0.015; palm[i] = (-l * s - tup * 0.25).normalized()
func show(dt: float) -> void:
	for i in Body.N: b.j[i] = j[i]
	b.pose()
const SEG:= [[0, 2, 0.092], [2, 4, 0.076], [1, 3, 0.092], [3, 5, 0.076], [4, 6, 0.046], [5, 7, 0.046]]
static func near(a: Vector3, b2: Vector3, c: Vector3, d2: Vector3) -> Vector2:
	var u:= b2 - a; var v:= d2 - c; var w:= a - c
	var A:= u.dot(u) + 1e-09; var B:= u.dot(v); var C:= v.dot(v) + 1e-09; var D:= u.dot(w); var E:= v.dot(w)
	var den:= A * C - B * B; var x:= clampf((B * E - C * D) / den, 0.0, 1.0) if den > 1e-08 else 0.5
	var y:= clampf((B * x + E) / C, 0.0, 1.0); x = clampf((B * y - D) / A, 0.0, 1.0)
	return Vector2(x, y)
static func hm_sm(j: Array[Vector3]) -> Array: return [(j[0] + j[1]) * 0.5, (j[8] + j[9]) * 0.5]
static func trunks(A: Bokh, V: Bokh, dt: float) -> void:
	var k:= exp(-dt * 7.0)
	for q: Bokh in [A, V]:
		q.toff *= k
		for i in [0, 1, 8, 9, 14, 15]: q.j[i] += q.toff
	for it in 2:
		var a:= hm_sm(A.j); var v:= hm_sm(V.j); var n:= near(a[0], a[1], v[0], v[1])
		var p: Vector3 = (a[0] as Vector3).lerp(a[1], n.x) - (v[0] as Vector3).lerp(v[1], n.y); var L:= p.length(); var R:= 0.295 + (A.girth + V.girth) * 0.8
		if L < R:
			var h:= Vector3(p.x, 0, p.z); h = h.normalized() if h.length() > 0.02 else (A.root - V.root).normalized(); h *= (R - L) * 0.5
			A.toff += h; V.toff -= h
			for i in [0, 1, 8, 9, 14, 15]: A.j[i] += h; V.j[i] -= h
func refit(i: int) -> void:
	var h: Vector3 = j[i]; var kn: Vector3 = j[2 + i]; var an: Vector3 = j[4 + i]; var d:= an - h
	if an.y < 0.1 * sc: an.y = 0.1 * sc; d = an - h
	if d.length() > LU + LS - 0.002: an = h + d.normalized() * (LU + LS - 0.002); d = an - h
	var n:= d.normalized(); var po:= (kn - h) - n * n.dot(kn - h)
	var tv: Vector3 = j[6 + i] - j[4 + i]
	j[4 + i] = an; j[2 + i] = ik(h, an, LU, LS, po); j[6 + i] = an + tv
static func legs(A: Bokh, V: Bokh, dt: float) -> void:
	var k:= exp(-dt * 11.0)
	for q: Bokh in [A, V]:
		for i in 2:
			q.koff[i] *= k; q.aoff[i] *= k; q.j[2 + i] += q.koff[i]; q.j[4 + i] += q.aoff[i]; q.j[6 + i] += q.aoff[i]; q.refit(i)
	for it in 4:
		var hit:= false
		for x in SEG:
			for y in SEG:
				var R: float = x[2] + y[2]; var a: Vector3 = A.j[x[0]]; var b2: Vector3 = A.j[x[1]]; var c: Vector3 = V.j[y[0]]; var d2: Vector3 = V.j[y[1]]
				if (a + b2 - c - d2).length() * 0.5 > R + 0.46: continue
				var n:= near(a, b2, c, d2); var p:= a.lerp(b2, n.x) - c.lerp(d2, n.y); var L:= p.length()
				if L >= R: continue
				hit = true; p = p / L if L > 0.004 else A.left(); p.y *= 0.35; p = p.normalized() * (R - L) * 0.56
				A.nudge(x, n.x, p); V.nudge(y, n.y, -p)
		if not hit: break
		for q: Bokh in [A, V]: for i in 2: q.refit(i)
func nudge(x: Array, t: float, p: Vector3) -> void:
	var i: int = x[0] % 2
	if x[0] < 2: j[2 + i] += p; koff[i] += p
	elif x[0] < 4:
		j[2 + i] += p * (1.0 - t * 0.6); koff[i] += p * (1.0 - t * 0.6); j[4 + i] += p * t; j[6 + i] += p * t; aoff[i] += p * t
	else: j[4 + i] += p; j[6 + i] += p; aoff[i] += p
	koff[i] = koff[i].limit_length(0.3); aoff[i] = aoff[i].limit_length(0.22)
static func arms(A: Bokh, V: Bokh) -> void:
	var v:= hm_sm(V.j)
	for i in 2:
		var sh: Vector3 = A.j[8 + i]; var w: Vector3 = A.j[12 + i]; var el: Vector3 = A.j[10 + i]; var hd: Vector3 = A.j[16 + i] - w
		for t in [[12 + i, 0.175], [10 + i, 0.19]]:
			var q: Vector3 = A.j[t[0]]; var n:= near(q, q, v[0], v[1]); var g:= q - (v[0] as Vector3).lerp(v[1], n.y)
			if g.length() < t[1]:
				g = g.normalized() * (t[1] - g.length())
				if t[0] >= 12: w += g
				else: el += g
		var n2:= near(el, w, v[0], v[1]); var g2:= el.lerp(w, n2.x) - (v[0] as Vector3).lerp(v[1], n2.y)
		if g2.length() < 0.18: el += g2.normalized() * (0.18 - g2.length()) * 1.5
		for z in [[8, 10], [9, 11]]:
			for it in 2:
				var a0: Vector3 = V.j[z[0]]; var b0: Vector3 = V.j[z[1]]
				var n3:= near(el, w, a0, b0); var g3:= el.lerp(w, n3.x) - a0.lerp(b0, n3.y); var rr:= lerpf(0.158, 0.128, minf(1.0, n3.y * 3.0))
				if g3.length() < rr and g3.length() > 0.001: var ps:= g3.normalized() * (rr - g3.length()); el += ps * (1.2 - n3.x * 0.6); w += ps * (0.35 + n3.x * 0.75)
		var dv:= w - sh
		if dv.length() > A.AU + A.AF - 0.004: w = sh + dv.normalized() * (A.AU + A.AF - 0.004)
		var u:= (w - sh).normalized(); A.j[12 + i] = w; A.j[10 + i] = ik(sh, w, A.AU, A.AF, Body.clamp_pole(u, Body.arm_pole(i, A.chest(), u), (el - sh) - u * u.dot(el - sh), 1.35)); A.j[16 + i] = w + hd
static func depth(A: Bokh, V: Bokh) -> float:
	var m:= 0.0
	for x in SEG:
		for y in SEG:
			var a: Vector3 = A.j[x[0]]; var b2: Vector3 = A.j[x[1]]; var c: Vector3 = V.j[y[0]]; var d2: Vector3 = V.j[y[1]]
			var n:= near(a, b2, c, d2); m = maxf(m, x[2] + y[2] - (a.lerp(b2, n.x) - c.lerp(d2, n.y)).length())
	return m
const RAD:= [0.13, 0.13, 0.065, 0.065, 0.07, 0.07, 0.035, 0.035, 0.115, 0.115, 0.055, 0.055, 0.04, 0.04, 0.09, 0.1, 0.025, 0.025]
const RSEG:= [[0, 2, 0.09], [1, 3, 0.09], [2, 4, 0.074], [3, 5, 0.074], [4, 6, 0.045], [5, 7, 0.045], [0, 8, 0.1], [1, 9, 0.1], [8, 10, 0.06], [9, 11, 0.06], [10, 12, 0.045], [11, 13, 0.045], [14, 15, 0.09]]
static var links: Array = []
static var mins: Array = []
static var tone: Array = []
static var why:={}
static var limits:= true
static var ab:= ""
const SELF:= [[0, 2, 0.085, 1, 3, 0.085], [2, 4, 0.07, 3, 5, 0.07], [0, 2, 0.085, 3, 5, 0.07], [2, 4, 0.07, 1, 3, 0.085], [10, 12, 0.045, 0, 2, 0.085], [11, 13, 0.045, 1, 3, 0.085], [10, 12, 0.045, 11, 13, 0.045], [14, 15, 0.085, 2, 4, 0.07], [14, 15, 0.085, 3, 5, 0.07], [14, 15, 0.1, 10, 12, 0.05], [14, 15, 0.1, 11, 13, 0.05]]
var vp: Array[Vector3] = []
static func build() -> void:
	if not links.is_empty(): return
	var R:= Body.REST
	for p in [[0, 1], [8, 9], [0, 8], [1, 9], [0, 9], [1, 8], [14, 8], [14, 9], [14, 0], [14, 1], [0, 2], [1, 3], [2, 4], [3, 5], [4, 6], [5, 7], [8, 10], [9, 11], [10, 12], [11, 13], [12, 16], [13, 17], [14, 15]]:
		links.append([p[0], p[1], (R[p[0]] - R[p[1]]).length()])
	for p in [[0, 4, 0.46], [1, 5, 0.46], [8, 12, 0.3], [9, 13, 0.3], [2, 3, 0.21], [4, 5, 0.17], [2, 8, 0.64], [3, 9, 0.64], [2, 9, 0.62], [3, 8, 0.62], [15, 8, 0.265], [15, 9, 0.265], [15, 0, 0.7], [15, 1, 0.7], [10, 0, 0.27], [11, 1, 0.27], [12, 0, 0.21], [13, 1, 0.21], [12, 1, 0.24], [13, 0, 0.24], [10, 11, 0.38], [15, 2, 0.62], [15, 3, 0.62], [12, 15, 0.21], [13, 15, 0.21], [15, 10, 0.255], [15, 11, 0.255]]: mins.append(p)
	for p in [[8, 2, 0.84], [9, 3, 0.84], [0, 4, 0.7], [1, 5, 0.7], [8, 12, 0.44], [9, 13, 0.44], [2, 3, 0.34], [15, 0, 0.8], [15, 1, 0.8]]: tone.append(p)
func go_rag(dt: float, add: Callable) -> void:
	build(); rag = true; rag_t = 0.0; tgt = Vector3.ZERO; landed = false; vp.assign(j)
	for i in Body.N:
		var v:= (j[i] - pj[i]) / maxf(dt, 0.004); v = v.limit_length(5.0)
		v = v * 0.75 + (add.call(i, j[i]) as Vector3); vp[i] = j[i] - v / 120.0
var acc:= 0.0
func ragstep(dt: float, blocks: Array, pins: Dictionary) -> void:
	rag_t += dt; acc += dt
	while acc >= 1.0 / 120.0:
		acc -= 1.0 / 120.0; _sub(blocks, pins)
	b.look = Vector3.ZERO
	for i in 2:
		b.palm[i] = (b.palm[i] as Vector3).lerp(b.fwd * 0.5 + Vector3.DOWN, 0.1)
func _arm(i: int, up: Vector3, fw: Vector3) -> void:
	if ab.contains("D"): return
	var o:= up.cross(fw).normalized(); o = o * (1.0 if i == 0 else -1.0)
	var S0: Vector3 = j[8 + i]; var u: Vector3 = (j[10 + i] - S0).normalized()
	var x:= u.dot(fw); var y:= u.dot(o)
	if x < -0.42: _mv(10 + i, fw * minf((-0.42 - x) * 0.3, 0.022), 1.0)
	if y < 0.05 - maxf(0.0, x) * 0.55: _mv(10 + i, o * minf((0.05 - maxf(0.0, x) * 0.55 - y) * 0.16, 0.012), 0.5)
	var e: Vector3 = j[10 + i] - S0; var n: Vector3 = (j[12 + i] - S0).normalized(); e -= n * n.dot(e)
	var ps:= Body.arm_pole(i, Body.body_fr(Vector3.ZERO, up, up.cross(fw)).basis * rchest(), n); ps = (ps - n * n.dot(ps)).normalized(); var k:= e.dot(ps) + e.length() * 0.1
	if k < -0.01: var g:= ps * minf((-0.01 - k) * 0.5, 0.014); j[10 + i] += g; vp[10 + i] += g; j[12 + i] -= g * 0.5; vp[12 + i] -= g * 0.5
	var hm:= (j[0] + j[1]) * 0.5; var w: Vector3 = j[12 + i] - hm; var wz:= w.dot(fw); var wx:= w.dot(o); var wy:= w.dot(up)
	if wz < -0.1 and wx < 0.2 and wy > -0.12 and wy < 0.62: var g2:= o * minf((0.2 - wx) * 0.15, 0.012); j[12 + i] += g2; vp[12 + i] += g2; j[16 + i] += g2; vp[16 + i] += g2
func _mv(k: int, g: Vector3, w: float) -> void:
	j[k] += g; vp[k] += g; j[k + 2] += g * w; vp[k + 2] += g * w; j[k + 6 if k < 12 else k] += g * w; vp[k + 6 if k < 12 else k] += g * w
var hoff:= Vector3.ZERO
var hbend:= 0.55; var open:= 0.0
const HR_:= 0.118
static func hblocks(V: Bokh) -> Array: return [[8, 9, 0.105], [8, 10, 0.078], [9, 11, 0.078], [10, 12, 0.055], [11, 13, 0.055], [14, 14, 0.085], [15, 15, HR_ - 0.008], [0, 2, 0.095], [1, 3, 0.095], [2, 4, 0.075], [3, 5, 0.075]]
static func head_pen(A: Bokh, V: Bokh) -> float:
	var m:= 0.0; var h:= A.j[15] + (A.j[15] - A.j[14]).normalized() * -0.01
	for q in hblocks(V): var n:= near(h, h, V.j[q[0]], V.j[q[1]]); m = maxf(m, HR_ + q[2] - (h - V.j[q[0]].lerp(V.j[q[1]], n.y)).length())
	return m
static func heads(A: Bokh, V: Bokh, dt: float) -> void:
	for q in [[A, V], [V, A]]:
		var X: Bokh = q[0]; var Y: Bokh = q[1]
		if X.rag: continue
		X.hoff *= exp(-dt * 5.0); X.j[15] += X.hoff; var before: Vector3 = X.j[15]
		var up:= (X.j[8] + X.j[9] - X.j[0] - X.j[1]).normalized()
		for it in 5:
			for z in hblocks(Y):
				var a: Vector3 = Y.j[z[0]]; var b2: Vector3 = Y.j[z[1]]; var n:= near(X.j[15], X.j[15], a, b2); var g: Vector3 = X.j[15] - a.lerp(b2, n.y); var nd: float = HR_ + z[2]
				if g.length() < nd: X.j[15] += (g.normalized() + up * 0.25).normalized() * (nd - g.length()) * 0.8
			for z in [[8, 10, 12], [9, 11, 13]]:
				for y in 2:
					var a1: Vector3 = X.j[z[0]].lerp(X.j[z[1]], 0.3) if y == 0 else X.j[z[1]]; var b1: Vector3 = X.j[z[1 + y]]; var n1:= near(X.j[15], X.j[15], a1, b1); var g1: Vector3 = X.j[15] - a1.lerp(b1, n1.y); var r1:= HR_ + 0.068
					if g1.length() < r1: X.j[15] += g1.normalized() * (r1 - g1.length()) * 0.8
			var hd:= Body.swing_max(up, (X.j[15] - X.j[14]).normalized(), 0.8); X.j[15] = X.j[14] + hd * 0.185 * X.sc
		X.hoff = (X.hoff + (X.j[15] - before) * 0.6).limit_length(0.16)
		var rest:= head_pen(X, Y)
		if rest > 0.004 and not X.held:
			var aw:= (X.j[14] - (Y.j[8] + Y.j[9]) * 0.5) * Vector3(1, 0, 1); X.toff += aw.normalized() * minf(rest * 0.35, 0.02); Y.toff -= aw.normalized() * minf(rest * 0.2, 0.01)
func _apart(a: int, b2: int, r1: float, c: int, d2: int, r2: float) -> void:
	var n:= near(j[a], j[b2], j[c], j[d2]); var p:= j[a].lerp(j[b2], n.x) - j[c].lerp(j[d2], n.y); var L:= p.length()
	if L >= r1 + r2 or L < 0.002: return
	p = p / L * minf((r1 + r2 - L) * 0.55, 0.02); j[a] += p * (1.0 - n.x); j[b2] += p * n.x; j[c] -= p * (1.0 - n.y); j[d2] -= p * n.y
	vp[a] += p * (1.0 - n.x); vp[b2] += p * n.x; vp[c] -= p * (1.0 - n.y); vp[d2] -= p * n.y
func fold() -> Array:
	var hm:= (j[0] + j[1]) * 0.5; var sm:= (j[8] + j[9]) * 0.5; var up:= (sm - hm).normalized(); var a:= 180.0; var o:= 0.0
	for i in 2: a = minf(a, rad_to_deg(up.angle_to((j[2 + i] - j[i]).normalized())))
	for q in SELF:
		var n:= near(j[q[0]], j[q[1]], j[q[3]], j[q[4]]); var oo: float = q[2] + q[5] - (j[q[0]].lerp(j[q[1]], n.x) - j[q[3]].lerp(j[q[4]], n.y)).length()
		if oo > 0.03: why[str(q[0], q[1], "-", q[3], q[4])] = why.get(str(q[0], q[1], "-", q[3], q[4]), 0) + 1
		o = maxf(o, q[2] + q[5] - (j[q[0]].lerp(j[q[1]], n.x) - j[q[3]].lerp(j[q[4]], n.y)).length())
	return [a, rad_to_deg(up.angle_to((j[15] - j[14]).normalized())), o]
var tgt:= Vector3.ZERO
func _sub(blocks: Array, pins: Dictionary) -> void:
	var h:= 1.0 / 120.0
	if limits and rag_t < 2.0 and not ab.contains("F"):
		if tgt != Vector3.ZERO:
			var u0:= (j[8] + j[9] - j[0] - j[1]).normalized(); var c0:= (j[0] + j[1] + j[8] + j[9]) * 0.25
			var B0:= Body.body_fr(Vector3.ZERO, u0, j[0] - j[1] + j[8] - j[9]).basis; var T0:= Basis(tgt.cross(Vector3.UP), tgt, Vector3.UP)
			var q:= (T0 * B0.inverse()).orthonormalized().get_rotation_quaternion(); var an:= q.get_angle(); var ax:= q.get_axis()
			if an > PI: an = TAU - an; ax = -ax
			if an > 0.05:
				var st_:= Basis(ax, minf(an * 4.5, 5.0) * h * clampf((2.0 - rag_t) * 2.0, 0.0, 1.0))
				for i in Body.N: var o0:= st_ * (j[i] - c0) + c0 - j[i]; j[i] += o0; vp[i] += o0
	var damp:= 0.9985 if not landed else 0.985
	for i in Body.N:
		var v:= ((j[i] - vp[i]) * damp).limit_length(0.055); vp[i] = j[i]; j[i] += v + Vector3.DOWN * 9.8 * h * h
	if not landed:
		for i in 2: j[Body.WL + i] += Vector3.DOWN * 0.0009; j[Body.EL + i] += Vector3.DOWN * 0.0004
	for it in 9:
		for q in links:
			var a: Vector3 = j[q[0]]; var d: Vector3 = j[q[1]] - a; var L:= d.length() + 1e-06
			var c: Vector3 = d * ((L - q[2] * sc) / L * 0.5); j[q[0]] += c; j[q[1]] -= c
		for q in mins:
			var d: Vector3 = j[q[1]] - j[q[0]]; var L:= d.length() + 1e-06
			if L < q[2] * sc: var c: Vector3 = d * ((L - q[2] * sc) / L * 0.4); j[q[0]] += c; j[q[1]] -= c
		if limits and it % 3 == 0 and not ab.contains("G"):
			var ts:= (0.03) if not landed else 0.01
			for i in 2: _arm(i, (j[8] + j[9] - j[0] - j[1]).normalized(), (j[0] - j[1] + j[8] - j[9]).cross(j[8] + j[9] - j[0] - j[1]).normalized())
			for q in tone:
				var d: Vector3 = j[q[1]] - j[q[0]]; var L:= d.length() + 1e-06; var c: Vector3 = d * ((L - q[2] * sc) / L * ts); j[q[0]] += c; j[q[1]] -= c
		for k in pins: j[k] = j[k].lerp(pins[k], 0.5)
	if limits:
		for q in SELF: _apart(q[0], q[1], q[2], q[3], q[4], q[5])
		var hm:= (j[0] + j[1]) * 0.5; var sm:= (j[8] + j[9]) * 0.5
		for i in [10, 11, 12, 13, 16, 17]:
			var n:= near(j[i], j[i], hm, sm); var g: Vector3 = j[i] - hm.lerp(sm, n.y); var need:= 0.165 if i > 11 else 0.2
			if n.y < 0.92 and g.length() < need: var gg:= g.normalized() * minf(need - g.length(), 0.012); j[i] += gg; vp[i] += gg
	var hx:= j[0] - j[1]; var up:= (j[8] + j[9] - j[0] - j[1]).normalized(); var fw:= hx.cross(up).normalized()
	if limits:
		for i in 2:
			var th:= j[2 + i] - j[i]; var back:= -th.dot(fw) - LU * 0.3
			if ab.contains("E"): back = 0.0
			if back > 0.0: var bk:= fw * minf(back, 0.006); j[2 + i] += bk; vp[2 + i] += bk; j[4 + i] += bk * 0.6; vp[4 + i] += bk * 0.6
			var out:= th.dot(hx.normalized() * (1.0 if i == 0 else -1.0)) - LU * 0.68
			if out > 0.0: var ob:= hx.normalized() * (1.0 if i == 0 else -1.0) * minf(out, 0.008); j[2 + i] -= ob; vp[2 + i] -= ob
		for i in 2:
			var sh_:= (j[4 + i] - j[2 + i]).normalized(); var tv: Vector3 = j[6 + i] - j[4 + i]; var tw:= (j[2 + i] - j[i]).normalized(); var kv:= fw * 0.3 + tw; var kf:= kv - sh_ * sh_.dot(kv)
			var want:= Body.swing_max((kf.normalized() * 0.94 + sh_ * 0.34).normalized(), tv.normalized(), 0.6); var mv:= (want * 0.168 * sc - tv) * 0.35; if ab.contains("A"): mv *= 0.0
			j[6 + i] += mv; vp[6 + i] += mv
			var fd:= (j[12 + i] - j[10 + i]).normalized(); var hv: Vector3 = j[16 + i] - j[12 + i]; var hw:= Body.swing_max(fd, hv.normalized(), 0.75); var mh:= (hw * 0.085 * sc - hv) * 0.4; if ab.contains("B"): mh *= 0.0
			j[16 + i] += mh; vp[16 + i] += mh
		var hn:= hx.normalized(); var sa:= 0.1 - (j[4] - j[5]).dot(hn)
		if ab.contains("C"): sa = 0.0
		if sa > 0.0: var ka:= hn * minf(sa * 0.35, 0.01); j[4] += ka; vp[4] += ka; j[5] -= ka; vp[5] -= ka
		var sp:= 0.185 - (j[2] - j[3]).dot(hn)
		if ab.contains("C"): sp = 0.0
		if sp > 0.0: var kb:= hn * minf(sp * 0.5, 0.018); j[2] += kb; vp[2] += kb; j[3] -= kb; vp[3] -= kb; j[4] += kb * 0.5; vp[4] += kb * 0.5; j[5] -= kb * 0.5; vp[5] -= kb * 0.5
		var nd:= j[15] - j[14]; var al:= nd.normalized().dot(up)
		if al < 0.72: var nb:= up * minf((0.72 - al) * 0.06, 0.01); j[15] += nb; vp[15] += nb
	for i in 2:
		var n:= (j[4 + i] - j[i]).normalized(); var bd: Vector3 = j[2 + i] - j[i]; bd -= n * n.dot(bd)
		var k:= bd.dot(fw)
		if k < 0.03: j[2 + i] += fw * minf(0.012, 0.03 - k); j[4 + i] -= fw * minf(0.006, 0.03 - k)
		if limits: _arm(i, up, fw)
	if limits:
		for q in SELF: _apart(q[0], q[1], q[2], q[3], q[4], q[5])
	for q in blocks:
		for x in RSEG:
			var a: Vector3 = j[x[0]]; var b2: Vector3 = j[x[1]]
			if (a + b2 - q[0] - q[1]).length() * 0.5 > 1.0: continue
			var n:= near(a, b2, q[0], q[1]); var d:= a.lerp(b2, n.x) - (q[0] as Vector3).lerp(q[1], n.y); var L:= d.length(); var rr: float = q[2] + x[2]
			if L < rr and L > 0.001:
				d = d / L * minf(rr - L, 0.02); var k:= 1.0 / ((1.0 - n.x) * (1.0 - n.x) + n.x * n.x); var m0:= d * (1.0 - n.x) * k; var m1:= d * n.x * k
				j[x[0]] += m0; j[x[1]] += m1; vp[x[0]] += m0 * 0.9; vp[x[1]] += m1 * 0.9
	for i in Body.N:
		if j[i].y < RAD[i]:
			var vy:= (vp[i].y - j[i].y) / h
			j[i].y = RAD[i]
			var fr:= 0.3 if not landed else 0.5
			vp[i].x = lerpf(vp[i].x, j[i].x, fr); vp[i].z = lerpf(vp[i].z, j[i].z, fr); vp[i].y = j[i].y + (vp[i].y - j[i].y) * -0.12 if vp[i].y > j[i].y else j[i].y
			if not landed and i in [0, 1, 2, 3, 8, 9, 10, 11, 14, 15] and rag_t > 0.05:
				landed = true; land_v = vy
static func nd_free() -> void: _rc = null; links = []; mins = []; tone = []; why = {}; limits = true; ab = ""
