# Naadam: wrestling, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends RefCounted
const Body = preload("res://nd/bu/body.gd")
const Bokh = preload("res://nd/bu/bokh.gd")
const TM:= [0.0, 0.85, 1.55, 2.45]
var q: Bokh; var t:= 0.0; var K: Array = []; var F:= Vector3.RIGHT; var r0: Array[Vector3] = []; var p0:= Vector3.ZERO; var end_root:= Vector3.ZERO; var last: Array[Vector3] = []; var stood:= false
func _init(b: Bokh) -> void:
	q = b; var j:= q.j; r0.assign(j); var P:= (j[0] + j[1]) * 0.5; var S:= (j[8] + j[9]) * 0.5; var u:= (S - P).normalized()
	var H:= (u * Vector3(1, 0, 1)).normalized(); var sup:= q.b.fwd.y > 0.0; F = -H if sup else H; var L:= Vector3.UP.cross(F); p0 = P * Vector3(1, 0, 1); var U:= Vector3.UP
	var kp:= []; for s in 2: var m:= (j[s] + j[4 + s]) * 0.5; var kd: Vector3 = j[2 + s] - m; kp.append(kd.normalized() if kd.length() > 0.02 else (q.b.fwd))
	var a:= func(x: float, y: float, z: float) -> Vector3: return p0 + (F * x + L * z + U * y) * b.sc
	K.append({"P": P, "u": u, "l": (j[8] - j[9]).normalized(), "A": [j[4], j[5]], "W": [j[12], j[13]], "k": kp, "D": [(j[6] - j[4]).normalized(), (j[7] - j[5]).normalized()], "h": [(j[16] - j[12]).normalized(), (j[17] - j[13]).normalized()]})
	var fl:= (F * 0.16 - U * 0.05).normalized(); var fh:= (F * 0.9 - U * 0.3).normalized()
	if sup:
		K.append({"P": a.call(0.0, 0.14, 0.0), "u": (U * 0.8 - F * 0.55).normalized(), "l": L, "A": [a.call(0.48, 0.1, 0.17), a.call(0.52, 0.1, -0.17)], "W": [a.call(-0.34, 0.06, 0.32), a.call(-0.34, 0.06, -0.32)], "k": [U + L * 0.2, U - L * 0.2], "D": [fl, fl], "h": [(L - U * 0.2 - F * 0.4).normalized(), (-L - U * 0.2 - F * 0.4).normalized()]})
		K.append({"P": a.call(0.24, 0.36, 0.0), "u": (U * 0.72 + F * 0.7).normalized(), "l": L, "A": [a.call(0.48, 0.1, 0.17), a.call(0.52, 0.1, -0.17)], "W": [a.call(0.74, 0.56, 0.2), a.call(0.76, 0.56, -0.2)], "k": [F + U * 0.5 + L * 0.4, F + U * 0.5 - L * 0.4], "D": [fl, fl], "h": [fh, fh]})
		K.append({"P": a.call(0.44, 0.81, 0.0), "u": (U + F * 0.16).normalized(), "l": L, "A": [a.call(0.48, 0.1, 0.17), a.call(0.52, 0.1, -0.17)], "W": [a.call(0.52, 0.8, 0.33), a.call(0.52, 0.8, -0.33)], "k": [F + L * 0.4, F - L * 0.4], "D": [fl, fl], "h": [(F * 0.3 - U).normalized(), (F * 0.3 - U).normalized()]})
		end_root = a.call(0.49, 0.0, 0.0)
	else:
		var bk:= (-F * 0.9 - U * 0.3).normalized()
		K.append({"P": a.call(-0.02, 0.47, 0.0), "u": (F * 0.92 + U * 0.34).normalized(), "l": L, "A": [a.call(-0.42, 0.07, 0.13), a.call(-0.42, 0.07, -0.13)], "W": [a.call(0.5, 0.05, 0.22), a.call(0.5, 0.05, -0.22)], "k": [F - U * 0.5, F - U * 0.5], "D": [bk, bk], "h": [fh, fh]})
		K.append({"P": a.call(0.02, 0.5, 0.0), "u": (U * 0.84 + F * 0.52).normalized(), "l": L, "A": [a.call(0.32, 0.1, 0.15), a.call(-0.38, 0.13, -0.14)], "W": [a.call(0.42, 0.58, 0.16), a.call(0.42, 0.52, -0.2)], "k": [F + U * 0.4, F - U * 0.4], "D": [fl, (F * 0.5 - U * 0.8).normalized()], "h": [fh, fh]})
		K.append({"P": a.call(0.12, 0.81, 0.0), "u": (U + F * 0.16).normalized(), "l": L, "A": [a.call(0.32, 0.1, 0.15), a.call(0.02, 0.1, -0.15)], "W": [a.call(0.2, 0.8, 0.33), a.call(0.2, 0.8, -0.33)], "k": [F + L * 0.4, F - L * 0.4], "D": [fl, fl], "h": [(F * 0.3 - U).normalized(), (F * 0.3 - U).normalized()]})
		end_root = a.call(0.16, 0.0, 0.0)
func pose(dt: float) -> bool:
	t += dt; var i:= 0
	while i < 2 and t > TM[i + 1]: i += 1
	var k:= clampf((t - TM[i]) / (TM[i + 1] - TM[i]), 0.0, 1.0); var e:= lerpf(k, k * k * (3.0 - 2.0 * k), 0.75); var A: Dictionary = K[i]; var B: Dictionary = K[i + 1]; var j:= q.j
	var P: Vector3 = (A.P as Vector3).lerp(B.P, e); var u: Vector3 = (A.u as Vector3).lerp(B.u, e).normalized(); var l: Vector3 = (A.l as Vector3).lerp(B.l, e); l = (l - u * l.dot(u)).normalized()
	j[0] = P + l * q.HW; j[1] = P - l * q.HW; var sm:= P + u * q.T1; j[8] = sm + l * q.SW; j[9] = sm - l * q.SW; j[14] = sm + u * q.T2; j[15] = j[14] + (u * 0.75 + Vector3.UP * 0.35 * smoothstep(0.2, 1.0, t)).normalized() * 0.185 * q.sc
	for s in 2:
		var an: Vector3 = (A.A[s] as Vector3).lerp(B.A[s], e); if (A.A[s] as Vector3).distance_to(B.A[s]) > 0.12 and i > 0: an.y += 0.09 * sin(k * PI)
		var dv: Vector3 = an - j[s]; if dv.length() > q.LU + q.LS - 0.004: an = j[s] + dv.normalized() * (q.LU + q.LS - 0.004)
		var kp: Vector3 = (A.k[s] as Vector3).lerp(B.k[s], e); j[4 + s] = an; j[2 + s] = Bokh.ik(j[s], an, q.LU, q.LS, kp); j[2 + s].y = maxf(j[2 + s].y, 0.055)
		j[6 + s] = an + (A.D[s] as Vector3).lerp(B.D[s], e).normalized() * 0.168 * q.sc; j[6 + s].y = maxf(j[6 + s].y, 0.03)
		var w: Vector3 = (A.W[s] as Vector3).lerp(B.W[s], e); var S: Vector3 = j[8 + s]; var o:= l * (1.0 if s == 0 else -1.0); var wv:= w - S
		if wv.length() > q.AU + q.AF - 0.004: w = S + wv.normalized() * (q.AU + q.AF - 0.004)
		var fr:= l.cross(u).normalized(); j[12 + s] = w; j[10 + s] = Bokh.ik(S, w, q.AU, q.AF, o * 0.8 - fr * 0.5 - u * 0.5); j[10 + s].y = maxf(j[10 + s].y, 0.05)
		j[16 + s] = w + ((A.h[s] as Vector3).lerp(B.h[s], e).normalized() + (w - j[10 + s]).normalized() * 0.6).normalized() * 0.085 * q.sc; q.b.palm[s] = (q.b.palm[s] as Vector3).lerp(Vector3.DOWN, 0.1); q.b.toe[s] = null
	if t < 0.35: var m:= smoothstep(0.0, 0.35, t); for n in Body.N: j[n] = r0[n].lerp(j[n], m)
	for n in Body.N: j[n].y = maxf(j[n].y, 0.02)
	q.b.look = F * 0.8 - Vector3.UP * 0.35 if t > 0.5 else Vector3.ZERO; q.b.open = lerpf(q.b.open, 0.7, 0.08); last.assign(j)
	return t >= TM[3]
func stand() -> void:
	var o:= q.b.toe; q.place(end_root, F); q.b.toe = o; q.wid = 0.7; q.lean = 0.16; q.lean_t = 0.16; q.crouch = 0.05; q.crouch_t = 0.05
	for s in 2: q.foot[s] = K[3].A[s] - Vector3.UP * 0.1 * q.sc
	stood = true; t = 0.0
func blend(dt: float) -> void:
	t += dt; if t > 0.4: return
	var m:= smoothstep(0.0, 0.4, t); for n in Body.N: q.j[n] = last[n].lerp(q.j[n], m)
