# Naadam: wrestling, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
const Bokh = preload("res://nd/bu/bokh.gd")
static func put(q: Bokh, p0: Vector3, F: Vector3, d: Dictionary) -> void:
	var L:= Vector3.UP.cross(F); var U:= Vector3.UP; var s_:= q.sc; var j:= q.j
	var c:= func(v: Vector3) -> Vector3: return F * v.x + U * v.y + L * v.z
	var P: Vector3 = p0 + c.call(d.P) * s_; var u: Vector3 = (c.call(d.u) as Vector3).normalized(); var l: Vector3 = L + (c.call(d.get("tw", Vector3.ZERO)) as Vector3); l = (l - u * l.dot(u)).normalized()
	j[0] = P + l * q.HW; j[1] = P - l * q.HW; var sm:= P + u * q.T1; j[8] = sm + l * q.SW; j[9] = sm - l * q.SW; j[14] = sm + u * q.T2; j[15] = j[14] + (u * 0.7 + U * 0.4).normalized() * 0.185 * s_
	for s in 2:
		var k:= 1.0 if s == 0 else -1.0; var an: Vector3 = p0 + c.call(d.A[s]) * s_; var dv: Vector3 = an - j[s]
		if dv.length() > q.LU + q.LS - 0.004: an = j[s] + dv.normalized() * (q.LU + q.LS - 0.004)
		j[4 + s] = an; j[2 + s] = Bokh.ik(j[s], an, q.LU, q.LS, F + L * k * float(d.get("k", 0.3))); j[2 + s].y = maxf(j[2 + s].y, 0.055)
		j[6 + s] = an + (c.call(d.D[s]) as Vector3).normalized() * 0.168 * s_; j[6 + s].y = maxf(j[6 + s].y, 0.03)
		var S: Vector3 = j[8 + s]; var w: Vector3 = p0 + c.call(d.W[s]) * s_; var wv:= w - S
		if wv.length() > q.AU + q.AF - 0.004: w = S + wv.normalized() * (q.AU + q.AF - 0.004)
		var e: Vector3 = d.get("e", Vector3(-0.5, -0.5, 0.8)); j[12 + s] = w; j[10 + s] = Bokh.ik(S, w, q.AU, q.AF, F * e.x + U * e.y + L * e.z * k); var hd: Vector3 = (w - j[10 + s]).normalized()
		if d.has("h"): hd = (hd + (c.call(Vector3(d.h.x, d.h.y, d.h.z * k)) as Vector3) * 1.4).normalized()
		j[16 + s] = w + hd * 0.085 * s_; q.b.palm[s] = c.call(Vector3(d.get("pm", Vector3(0, 0, -1)).x, d.get("pm", Vector3(0, 0, -1)).y, d.get("pm", Vector3(0, 0, -1)).z * k)); q.b.toe[s] = null
	q.b.look = c.call(d.get("lk", Vector3(1, 0, 0))); q.b.open = lerpf(q.b.open, float(d.get("o", 0.5)), 0.2)
static func run(ph: float, v: float) -> Dictionary:
	var A:= []; var W:= []; var D:= []; var st:= lerpf(0.16, 0.4, v)
	for s in 2:
		var f:= ph + PI * s; var up:= maxf(0.0, sin(f)); A.append(Vector3(-st * cos(f), 0.1 + lerpf(0.1, 0.34, v) * up - 0.0, 0.085 if s == 0 else -0.085))
		D.append(Vector3(0.16, -0.05 - 0.22 * up * maxf(0.0, cos(f)), 0)); W.append(Vector3(0.1 + 0.3 * cos(f) * lerpf(0.5, 1.0, v), 1.1 + 0.1 * cos(f), 0.25 if s == 0 else -0.25))
	return{"P": Vector3(0, 0.845 + 0.035 * absf(sin(ph)), 0), "u": Vector3(0.1 + 0.16 * v, 1, 0), "tw": Vector3(0.18 * cos(ph), 0, 0), "A": A, "W": W, "D": D, "k": 0.1, "e": Vector3(-1.0, -0.5, 0.3), "o": 0.25}
static func jump(c: float, h: float) -> Dictionary:
	var up:= clampf(h / 0.25, 0.0, 1.0); var sw:= lerpf(-0.36 * c, 0.1, up); var y:= 0.845 - 0.36 * c + h
	return{"P": Vector3(-0.12 * c, y, 0), "u": Vector3(0.75 * c, 1, 0), "A": [Vector3(0.02, 0.1 + h, 0.15), Vector3(0.02, 0.1 + h, -0.15)], "D": [Vector3(0.16, -0.05 - 0.2 * up, 0.05), Vector3(0.16, -0.05 - 0.2 * up, -0.05)],
		"W": [Vector3(sw + 0.1, lerpf(0.86 - 0.25 * c, y + 1.02, up), 0.27), Vector3(sw + 0.1, lerpf(0.86 - 0.25 * c, y + 1.02, up), -0.27)], "k": 0.35, "lk": Vector3(1, 0.25 * up, 0)}
static func stretch(a: float) -> Dictionary:
	var w:= lerpf(0.2, 0.5, a)
	return{"P": Vector3(-0.06 * a, 0.845 - 0.4 * a, 0.3 * a), "u": Vector3(0.34 * a, 1, -0.62 * a), "A": [Vector3(0.02, 0.1, w), Vector3(0.02, 0.1, -w - 0.12 * a)], "D": [Vector3(0.14, -0.05, 0.1), Vector3(0.12, -0.05 + 0.06 * a, -0.1)],
		"W": [Vector3(0.1 + 0.1 * a, lerpf(0.95, 0.62, a), lerpf(0.24, 0.4, a)), Vector3(0.08 + 0.06 * a, lerpf(0.95, 0.34, a), lerpf(-0.24, -0.5, a))], "k": 0.75, "lk": Vector3(1, -0.25 * a, -0.5 * a), "h": Vector3(0.2, -0.5, 0)}
static func stone_y(v: float) -> float: return lerpf(0.24, 1.16, smoothstep(0.0, 0.55, v)) + (0.92) * smoothstep(0.62, 1.0, v)
static func stone(v: float) -> Dictionary:
	var a:= smoothstep(0.0, 0.5, v); var y:= stone_y(v); var x:= lerpf(0.42, 0.3, a) - 0.24 * smoothstep(0.62, 1.0, v)
	return{"P": Vector3(lerpf(-0.16, 0.0, a), lerpf(0.46, 0.84, a), 0), "u": Vector3(lerpf(0.95, 0.02, a), 1, 0), "A": [Vector3(0.06, 0.1, 0.21), Vector3(0.06, 0.1, -0.21)], "D": [Vector3(0.15, -0.05, 0.07), Vector3(0.15, -0.05, -0.07)],
		"W": [Vector3(x, y - 0.02, 0.24), Vector3(x, y - 0.02, -0.24)], "k": 0.6, "e": Vector3(0.2, -0.8, 0.6), "pm": Vector3(0, 0.3, -1), "h": Vector3(0.4, 0.3, -0.2), "lk": Vector3(1, 0.3 * smoothstep(0.6, 1.0, v), 0), "o": 0.6}
static func flex() -> Dictionary: return{"P": Vector3(0, 0.84, 0), "u": Vector3(0, 1, 0), "A": [Vector3(0, 0.1, 0.18), Vector3(0, 0.1, -0.18)], "D": [Vector3(0.14, -0.05, 0.08), Vector3(0.14, -0.05, -0.08)], "W": [Vector3(0.1, 1.66, 0.4), Vector3(0.1, 1.66, -0.4)], "e": Vector3(0, 0.0, 1), "pm": Vector3(-0.2, 0, -1), "o": 0.0, "h": Vector3(0, 0.2, -0.6)}
