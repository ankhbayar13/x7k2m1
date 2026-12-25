# Naadam: horse race, from the user's own build on main; made by tools/nd/port.py, see ndg.gd
extends RefCounted
const AGES:= ["daaga", "shudlen", "hyazaalan", "soyolon", "ihnas", "azarga"]
const NAMES:= ["Даага", "Шүдлэн", "Хязаалан", "Соёолон", "Их нас", "Азарга"]
const LEN:= [750.0, 850.0, 950.0, 1050.0, 1150.0, 1050.0]
const BASE:= [10.9, 11.2, 11.5, 11.8, 12.0, 11.9]
const W:= 0.95
class R:
	var i:= 0; var z:= 0.0; var d:= 0.0; var v:= 0.0; var vd:= 0.0; var st:= 1.0; var bo:= 0.0; var cd:= 0.0; var steer:= 0.0; var whip:= false
	var done:= 0.0; var place:= 0; var form:= 1.0; var plan:= 1.0; var lane:= 0.0; var think:= 0.0; var hit:= false; var kick:= 0.8; var draft:= false; var eco:= 1.0; var got:={}; var trip:= 0.0; var mud:= false; var slip:= false; var drive:= 1.0; var kick_:= false; var sb:= 0.0; var heat:= 0.0; var balk:= 0.0; var jump:= false; var air:= 0.0; var jcd:= 0.0; var hurt:= 0.0; var safe:= 0.0; var acd:= 0.0; var shove:= 0.0; var sdir:= 0.0; var hitd:= 0; var bump:= 0.0; var av:= 0.0; var ag:= 1.0
var rs: Array[R] = []; var len:= 900.0; var base:= 11.0; var t:= 0.0; var age:= 0; var fin:= 0; var rng:= RandomNumberGenerator.new(); var auto:= false; var lvl:= 0; var obs: Array = []
const LMUL:= [1.0, 1.2, 1.4]; const FORM:= [1.002, 1.018, 1.036]; const ROCK:= [3, 5, 8]; const MUD:= [3, 4, 6]; const PEB:= [4, 7, 10]; const AGG:= [0.1, 0.18, 0.28]; const AIR:= 0.64
static func cx(z: float) -> float: var k:= smoothstep(20.0, 190.0, z); return k * (24.0 * sin(z / 135.0) + 8.0 * sin(z / 61.0 + 1.0))
static func dx(z: float) -> float: return (cx(z + 0.5) - cx(z - 0.5))
static func ry(z: float) -> float: return 2.6 * sin(z / 88.0) + 1.2 * sin(z / 37.0 + 2.0)
func start(a: int, seed_: int, lane: int, lv:= 0, pw:={"g": 0, "q": 0.0}, gh:= []) -> void:
	age = a; lvl = lv; len = LEN[a] * LMUL[lv]; base = BASE[a]; t = 0.0; fin = 0; rs.clear(); rng.seed = seed_
	var f:= [0.0, 0.012, 0.02, -0.01, 0.004, -0.022]; var ln:= [0, 1, 2, 3, 4, 5]; ln.erase(lane)
	for i in 6:
		var r:= R.new(); r.i = i; var l: int = lane if i == 0 else ln[i - 1]; r.d = (l - 2.5) * 1.95; r.lane = r.d
		if i > 0: r.form = FORM[lv] + f[i] * 0.75 + rng.randf_range(-0.006, 0.006); r.plan = rng.randf_range(0.8, 1.25); r.kick = rng.randf_range(0.72, 0.88); r.think = rng.randf() * 0.5; r.av = [0.62, 0.74, 0.86][lv]
		else: r.form = 1.0 + 0.0095 * pw.g + 0.01 * pw.q; r.eco = 1.0 - 0.035 * pw.g - 0.06 * maxf(0.0, pw.q)
		rs.append(r)
	for i in gh.size(): rs[i + 1].form = gh[i].f; rs[i + 1].av = gh[i].av; rs[i + 1].ag = gh[i].ag
	obs.clear()
	for k in 3:
		for i in int([ROCK, MUD, PEB][k][lv] * len / 900.0):
			var ok:= false; var z:= 0.0; var d:= 0.0
			for tr in 20:
				z = rng.randf_range(70.0, len - 45.0); d = rng.randf_range(-5.6, 5.6); ok = true
				for o in obs: if absf(o.z - z) < 11.0: ok = false
				if ok: break
			if ok: obs.append({"z": z, "d": d, "k": k, "r": [0.62, 1.45, 2.1][k], "s": rng.randf()})
func step(dt: float) -> void:
	t += dt
	for r in rs:
		if r.done > 0.0: r.bo = maxf(0.0, r.bo - dt); r.v = move_toward(r.v, 5.5 if t < (r.done if r.place != 1 or rs[0].done == 0.0 else rs[0].done) + 18.0 and r.z < len + 105.0 else 0.0, dt * 2.0); r.z += r.v * dt; r.d += clampf(r.lane - r.d, -1.0, 1.0) * dt * 0.5; continue
		if r.i > 0 or auto: _bot(r, dt)
		r.cd = maxf(0.0, r.cd - dt); r.hit = false; r.slip = false; r.hitd = 0; r.bump = maxf(0.0, r.bump - dt); r.hurt = maxf(0.0, r.hurt - dt); r.safe = maxf(0.0, r.safe - dt); r.acd = maxf(0.0, r.acd - dt); r.jcd = maxf(0.0, r.jcd - dt); r.air = maxf(0.0, r.air - dt); r.balk = maxf(0.0, r.balk - dt); r.sb = maxf(0.0, r.sb - dt * 0.42); r.heat = maxf(0.0, r.heat - dt * 0.21); r.trip = maxf(0.0, r.trip - dt); r.mud = false
		if r.jump and r.jcd <= 0.0 and r.v > 3.0: r.air = AIR; r.jcd = 1.15; r.st = maxf(0.0, r.st - 0.014)
		r.jump = false
		if r.kick_:
			r.kick_ = false
			if r.balk <= 0.0:
				r.sb = minf(1.0, r.sb + 0.4); r.heat += 0.22; r.st = maxf(0.0, r.st - 0.003)
				if r.heat > 1.0: r.balk = 2.4; r.heat = 0.45; r.sb = 0.0; r.slip = r.i == 0
		var tg:= near(r) if (r.i == 0 or r.acd <= 0.0) and r.whip and r.cd <= 0.0 else null
		if tg: r.cd = 0.93; r.whip = false; r.hit = true; r.bo = minf(1.0, r.bo + 0.22); r.st = maxf(0.0, r.st - 0.045 * r.eco); strike(r, tg)
		if r.whip and r.cd <= 0.0: r.whip = false; r.cd = 0.93; r.hit = true; r.bo = minf(1.0, r.bo + 0.46 * smoothstep(-0.02, 0.22, r.st)); r.st = maxf(0.0, r.st - 0.058 * r.eco)
		elif r.whip and r.cd > 0.35: r.whip = false
		r.bo = maxf(0.0, r.bo - dt * 0.17)
		for oi in obs.size():
			var o: Dictionary = obs[oi]
			if o.k != 0 and r.air > 0.06: continue
			if absf(o.z - r.z) < (o.r if o.k < 2 else 0.25) + 0.5 and absf(o.d - r.d) < o.r:
				if o.k == 1:
					r.mud = true
					if not r.got.has(oi): r.got[oi] = 1; r.slip = true
				elif not r.got.has(oi): r.got[oi] = 1; r.v *= 0.6 if o.k == 0 else 0.74; r.st = maxf(0.0, r.st - 0.05); r.bo *= 0.3; r.trip = 0.7; r.slip = true
		var hill:= ry(r.z + 0.5) - ry(r.z - 0.5)
		r.draft = false; var block:= 99.0
		for o in rs:
			if o == r: continue
			var gz:= o.z - r.z; var gd:= absf(o.d - r.d)
			if gz > 1.6 and gz < 7.5 and gd < 1.1: r.draft = true
			if gz > 0.0 and gz < 2.9 and gd < W * 0.85: block = minf(block, o.v + (gz - 2.45) * 2.0)
		r.st = clampf(r.st + dt * (0.0135 + (0.013 if r.draft else 0.0) - 0.03 * r.bo * r.eco - maxf(0.0, hill) * 0.1), 0.0, 1.0)
		var tv:= base * r.form * (1.0 + 0.25 * r.bo) * (0.86 + 0.14 * smoothstep(0.0, 0.14, r.st)) * (1.0 if absf(r.d) < 6.6 else 0.91) * (0.74 if r.mud else 1.0) * (1.0 - hill * 0.35) * (0.42 + 0.58 * r.drive) * (1.0 + 0.045 * r.sb) * (0.86 if r.balk > 0.0 else 1.0)
		tv = minf(tv, block); r.v = move_toward(r.v, tv, dt * ((5.0 if r.drive > 0.8 else 1.7) if tv < r.v else (3.6 if r.v < 8.0 else 2.2)))
		r.vd = move_toward(r.vd, r.steer * (3.3 if r.air <= 0.0 else 1.5) * clampf(r.v / 8.0, 0.0, 1.0), dt * 9.0); r.d = clampf(r.d + r.vd * dt, -11.0, 11.0)
		var m:= dx(r.z); var kk:= (dx(r.z + 2.0) - dx(r.z - 2.0)) / 4.0; r.d -= kk * r.v * r.v * 0.5 * dt; r.z += r.v * dt / sqrt(1.0 + m * m) / (1.0 - r.d * kk)
		if r.z >= len and r.done == 0.0: r.done = t - (r.z - len) / maxf(r.v, 1.0); r.lane = r.d
	for a in 6:
		for b in range(a + 1, 6):
			var p:= rs[a]; var q:= rs[b]
			if absf(p.z - q.z) < 2.2 and absf(p.d - q.d) < W: var s:= (W - absf(p.d - q.d)) * 0.5 * minf(1.0, dt * 9.0); var g:= 1.0 if p.d > q.d else -1.0; p.d += g * s; q.d -= g * s; var pp:= maxf(0.0, -g * p.steer) * (1.35 if p.shove > 0.0 else 1.0); var qq:= maxf(0.0, g * q.steer) * (1.35 if q.shove > 0.0 else 1.0); var n:= g * (qq - pp) * 2.4 * dt; p.d += n; q.d += n; p.v *= 1.0 - 0.05 * dt * (1.0 + 2.0 * qq); q.v *= 1.0 - 0.05 * dt * (1.0 + 2.0 * pp); if pp + qq > 0.5 and p.bump <= 0.0 and q.bump <= 0.0: p.bump = 1.0; q.bump = 1.0
	var o:= rs.duplicate(); o.sort_custom(func(x, y): return (x.done if x.done > 0.0 else 1000000.0 - x.z) < (y.done if y.done > 0.0 else 1000000.0 - y.z))
	fin = 0
	for i in 6: o[i].place = i + 1; fin += int(o[i].done > 0.0)
func near(r: R) -> R:
	var b: R = null; var m:= 9.0
	for o in rs:
		if o != r and o.done == 0.0 and absf(o.z - r.z) < 2.1 and absf(o.d - r.d) < 1.95 and absf(o.d - r.d) < m: m = absf(o.d - r.d); b = o
	return b
func strike(r: R, o: R) -> void:
	r.hitd = 1 if o.d > r.d else -1; r.acd = 3.5
	if o.safe > 0.0: return
	o.safe = 2.2; o.hurt = 1.0; o.v *= 0.86 if o.i > 0 else 0.91; o.st = maxf(0.0, o.st - 0.035); o.bo *= 0.4
func _bot(r: R, dt: float) -> void:
	r.think -= dt; r.shove = maxf(0.0, r.shove - dt); var p:= r.z / len
	if r.think <= 0.0:
		r.think = rng.randf_range(0.25, 0.5); r.lane = clampf(r.lane, -5.5, 5.5)
		for o in rs:
			var gz:= o.z - r.z
			if o != r and gz > 0.0 and gz < 8.0 and absf(o.d - r.d) < 1.15 and o.v < r.v + 1.0: r.lane = clampf(o.d + (1.5 if r.d > o.d else -1.5), -5.6, 5.6); break
		for oi in obs.size():
			var o: Dictionary = obs[oi]; var gz: float = o.z - r.z
			if o.k == 2: continue
			if gz > 0.0 and gz < 15.0 and absf(o.d - r.lane) < o.r + 0.55 and fmod(o.s * 97.0 + r.i * 13.7, 1.0) < r.av: r.lane = o.d + (o.r + 0.75) * (1.0 if r.d > o.d else -1.0); r.lane = r.lane if absf(r.lane) < 6.0 else o.d - (o.r + 0.75) * signf(r.lane)
		if t > 5.0 and p < 0.97:
			var o:= near(r)
			if o and r.shove <= 0.0 and rng.randf() < AGG[lvl] * r.ag * 1.8 * (1.6 if o.i == 0 else 0.4): r.shove = rng.randf_range(0.8, 1.4); r.sdir = signf(o.d - r.d)
			elif o and r.acd <= 0.0 and o.safe <= 0.0 and r.st > 0.15 and rng.randf() < AGG[lvl] * r.ag * (1.5 if o.i == 0 else 0.4): r.whip = true
		var want:= 1.0 - 0.78 * pow(p, r.plan)
		if t > 2.5 and ((p > r.kick and r.st > 0.15) or (r.st > want + 0.05 and r.bo < 0.55)) and rng.randf() < 0.75: r.whip = true
	r.steer = clampf((r.lane - r.d) * 1.3, -1.0, 1.0)
	if r.shove > 0.0 and absf(r.d) < 6.4: r.steer = r.sdir
	for oi in obs.size():
		var o: Dictionary = obs[oi]; var gz: float = o.z - r.z
		if o.k == 2 and gz > 0.0 and gz < r.v * 0.34 and absf(o.d - r.d) < o.r + 0.1 and fmod(o.s * 53.0 + r.i * 7.3, 1.0) < r.av + 0.1: r.jump = true
