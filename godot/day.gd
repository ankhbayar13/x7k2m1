extends RefCounted
# One recorded day of all people and animals. Columns of 16-bit numbers: x, y (1/16 unit, +64), frame, flags, steps, icon.
var n := 0; var m := 0
var K := []; var icons := []; var ents := []
var b := PackedByteArray()
var says := {}  # being -> [[sample, text], ...]

func open(s: int) -> void:
	var j: Dictionary = JSON.parse_string(Assets.raw("days/%d.json" % s).get_string_from_utf8())
	n = int(j.n); K = j.K; ents = j.ents; m = ents.size()
	for c in j.I: icons.append(j.ic.get(c) if c != "" else null)
	b = Assets.raw("days/%d.gz" % s).decompress(int(j.size), FileAccess.COMPRESSION_GZIP)
	for q in j.say:
		var e := int(q[1])
		if not says.has(e): says[e] = []
		says[e].append([int(q[0]), q[2]])

func at(c: int, e: int, i: int) -> int: return b.decode_u16(((c * m + e) * n + i) * 2)
var alt := {}  # being -> [places, samples to take the picture from], when it goes another way than the recorded one
func src(e: int, i: int) -> int: return alt[e][1][i] if alt.has(e) else i
func xy(e: int, i: int) -> Vector2: return alt[e][0][i] if alt.has(e) else rec(e, i)
func rec(e: int, i: int) -> Vector2: return Vector2(at(0, e, i), at(1, e, i)) / 16.0 - Vector2(64, 64)

# place at a time of day (f in samples); the last 3 s slide to the first place of the next day
func pos(e: int, f: float) -> Vector2:
	var i := int(f); var p := xy(e, i); var q := xy(e, mini(i + 1, n - 1))
	if p.distance_squared_to(q) < 64.0: p = p.lerp(q, f - i)
	if i > n - 30: p = p.lerp(xy(e, 0), (f - (n - 30)) / 30.0)
	return p

func said(e: int, i: int) -> String:
	var r := ""
	for q in says.get(e, []):
		if q[0] > i: break
		r = q[1]
	return r

# A new way for one person. Where they stand or work near a building that was moved, the place moves with it; the walks
# in between are stretched. If that is too far for the time, they walk after it at a brisk pace.
# M: building -> [recorded rect, how far it moved]. ft: from the corner to the feet. The work is split over frames.
func lead(e: int, ft: Vector2, M: Dictionary, tree: SceneTree, go: Callable) -> void:
	var still := PackedByteArray(); still.resize(n); var S := []; var i := 0
	for q in n: var fg := at(3, e, q); still[q] = 1 if fg & 32 == 0 or fg & 16 == 0 else 0
	while i < n:  # standing spells: [from, to, offset]
		var j := i; while j < n and still[j] == still[i]: j += 1
		if still[i] and j - i >= 5:
			var p := rec(e, (i + j) / 2) + ft; var bd := 45.0; var o := Vector2.ZERO
			for k in M: var r: Rect2 = M[k][0]; var d := p.distance_to(p.clamp(r.position, r.end)); if d < bd: bd = d; o = M[k][1]
			S.append([i, j - 1, o])
		i = j
	if S.all(func(q): return q[2] == Vector2.ZERO): alt.erase(e); return
	await tree.process_frame
	if not go.call(): return
	# walking pictures for each direction: the longest recorded walk that way
	var R := {}; var d0 := ""; var st := 0; var sp := 0.0; var sn := 0
	for q in n:
		var d := "" if still[q] or q + 1 >= n else way(rec(e, q + 1) - rec(e, q))
		if d != "": sp += rec(e, q).distance_to(rec(e, q + 1)); sn += 1
		if d != d0:
			if d0 != "" and q - st > R.get(d0, [0, 0])[1]: R[d0] = [st, q - st]
			d0 = d; st = q
	if R.is_empty(): return
	for d in ["l", "r", "f", "b"]: if not R.has(d): R[d] = R.values()[0]
	await tree.process_frame
	if not go.call(): return
	var P := PackedVector2Array(); P.resize(n); var X := PackedInt32Array(); X.resize(n); var v := maxf(0.4, sp / maxi(1, sn)) * 1.6; var s := 0; var c: Vector2 = rec(e, 0) + S[0][2]; var po: Vector2 = S[0][2]; var wn := 0
	for q in n:
		while s < S.size() and S[s][1] < q: s += 1
		var o: Vector2
		if s >= S.size(): o = S[-1][2]
		elif q >= S[s][0] or s == 0: o = S[s][2]
		else: o = S[s - 1][2].lerp(S[s][2], float(q - S[s - 1][1]) / (S[s][0] - S[s - 1][1]))
		var a := rec(e, q); var m := a - (rec(e, q - 1) if q else a); var goal := a + o; var was := c
		if m.length() > 8: c += m
		var g := goal - c; var L := g.length(); var easy := o == po
		if L <= maxf(v, m.length() if easy and m.length() <= 8 else 0.0): c = goal
		else: c += g / L * v; easy = false
		po = o; P[q] = c
		if easy or c.distance_squared_to(was) < 0.01: X[q] = q; wn = 0
		else: var w: Array = R[way(c - was)]; X[q] = w[0] + wn % w[1]; wn += 1
	alt[e] = [P, X]
static func way(d: Vector2) -> String: return "" if d.length_squared() < 0.01 or d.length_squared() > 64 else ("r" if d.x > 0 else "l") if absf(d.x) >= absf(d.y) else ("f" if d.y > 0 else "b")
