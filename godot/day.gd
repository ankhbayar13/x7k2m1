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
func xy(e: int, i: int) -> Vector2: return Vector2(at(0, e, i), at(1, e, i)) / 16.0 - Vector2(64, 64)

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
