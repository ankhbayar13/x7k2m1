class_name Clk
# Day (150 s) and season (30 min) clock, same numbers as the current game.
const DAY := 150.0
const SEAS := ["spring", "summer", "autumn", "winter"]
const SEAN := ["Хавар", "Зун", "Намар", "Өвөл"]
const SEA := {"spring": [0.05, 0.45, 0.515, 0.78, 0.86], "summer": [0.04, 0.48, 0.545, 0.84, 0.91], "autumn": [0.05, 0.45, 0.515, 0.78, 0.86], "winter": [0.07, 0.42, 0.485, 0.70, 0.78]}
static var now := 0.0  # unix seconds
static var t := 0.0    # animation seconds
static var force_season := -1

static func si() -> int:
	return force_season if force_season >= 0 else int(floor(now / 1800.0)) % 4
static func season() -> String: return SEAS[si()]
static func p() -> float: return fmod(now, DAY) / DAY
static func q() -> Array: return SEA[season()]
static func phase() -> String:
	var a := q(); var x := p()
	return "dawn" if x < a[0] else "work" if x < a[1] else "meal" if x < a[2] else "work" if x < a[3] else "evening" if x < a[4] else "sleep"
static var off := false  # the player switched the dark of the night off
static func night() -> float:
	if off: return 0.0
	var a := q(); var x := p(); var d0: float = a[3] - 0.04; var d1: float = a[4] + 0.02
	if x < a[0] + 0.01: return maxf(0.0, 1.0 - x / (a[0] + 0.01))
	return 0.0 if x < d0 else ((x - d0) / (d1 - d0) if x < d1 else 1.0)
static func warm() -> float:
	var a := q(); var x := p(); var w := 0.0
	var a0: float = a[0] - 0.015; var a1: float = a[0] + 0.07; var b0: float = a[3] - 0.10; var b1: float = a[3] + 0.02
	if x >= a0 and x <= a1: w = sin(PI * (x - a0) / (a1 - a0)) * 0.9
	elif x >= b0 and x <= b1:
		var u := (x - b0) / (b1 - b0)
		w = u / 0.7 if u < 0.7 else (1.0 - u) / 0.3
	return clampf(w, 0.0, 1.0)
# x: direction, y: length, z: strength (0 = no sun)
static func sun() -> Vector3:
	var a := q(); var x := p(); var a0: float = a[0]; var b: float = a[3] + 0.03
	var A := 1.0 - minf(1.0, night() * 1.25)
	if x < a0 or x > b or A <= 0.02: return Vector3.ZERO
	var c := cos(PI * (x - a0) / (b - a0))
	return Vector3(-c, 0.28 + 0.95 * absf(c), A)
