# 2D Жангар: салгасан зургийн хэсгүүдийг ясаар холбосон дүр. Байрлал rig.json-д.
# view: "f" урд, "s" хажуу, "q" хагас эргэсэн, "b" ард. Хөл нь (0,0), өндөр нь ойролцоогоор 1000.
extends Node2D
var view := "f"
var anim := "idle"
var speed := 1.0
var t := 0.0
var bone := {}

func setup(v: String) -> void:
	view = v
	for c in get_children(): c.queue_free()
	bone = {}
	var rig: Array = JSON.parse_string(FileAccess.get_file_as_string("res://d2/rig.json"))[v]
	var at := {"": Vector2.ZERO}
	for r in rig:
		# [нэр, эх яс, зураг, эргэх цэг x y, байрлал x y, масштаб x y, өнцөг, давхарга]
		var n := Node2D.new(); n.name = r[0]
		var p := Vector2(r[5], r[6]); at[r[0]] = p
		n.position = p - at[r[1]]
		(bone[r[1]] if r[1] != "" else self).add_child(n); bone[r[0]] = n; n.set_meta("p", n.position)
		if r[2] == "": continue
		var s := Sprite2D.new(); s.texture = load("res://d2/parts/%s.png" % r[2]); s.centered = false
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		s.scale = Vector2(r[7], r[8]); s.rotation_degrees = r[9]
		s.position = -(Vector2(r[3], r[4]) * s.scale).rotated(s.rotation)
		s.z_index = int(r[10]); n.add_child(s)
	pose()

func _process(d: float) -> void:
	t += d * speed; pose()

func rot(n: String, deg: float) -> void:
	if bone.has(n): bone[n].rotation_degrees = deg
func off(n: String, o: Vector2) -> void:
	if bone.has(n): bone[n].position = bone[n].get_meta("p") + o

func pose() -> void:
	if anim == "run": _run()
	else: _idle()

func _idle() -> void:
	var a := sin(t * 2.4); var b := sin(t * 2.4 - 0.9)
	off("torso", Vector2(0, a * 4.0)); off("head", Vector2(0, a * 2.0)); rot("head", b * 0.8)
	rot("arma", a * 1.6); rot("armb", -a * 1.6)
	rot("tail", b * 5.0); rot("ribbon", b * 7.0); rot("btail", b * 3.0); rot("tuft", b * 1.5)

func _run() -> void:
	var w := t * TAU * 1.55; var s := sin(w); var c := cos(w)
	var side := view == "s" or view == "q"; var k := 1.0 if view == "s" else 0.7
	off("hip", Vector2(0, -absf(c) * 26.0 + 8.0))
	if side:
		rot("torso", 9.0 * k); rot("head", -6.0 * k)
		rot("lega", -s * 48.0 * k); rot("legb", s * 48.0 * k)
		rot("boota", (18.0 + 52.0 * maxf(0.0, -c)) * k); rot("bootb", (18.0 + 52.0 * maxf(0.0, c)) * k)
		rot("arma", s * 46.0 * k); rot("armb", -s * 46.0 * k); rot("bra", -72.0 * k); rot("brb", -72.0 * k)
		rot("skl", -s * 9.0 + 4.0); rot("skf", -8.0 - absf(s) * 12.0); rot("skr", 10.0 + absf(s) * 10.0)
		rot("tail", 34.0 + s * 7.0); rot("ribbon", 30.0 + c * 10.0); rot("btail", 24.0 + c * 8.0); rot("scab", 4.0 * s)
	else:
		for q in [["a", s], ["b", -s]]:
			var u := maxf(0.0, q[1]); off("leg" + q[0], Vector2(0, -u * 62.0)); off("arm" + q[0], Vector2(0, -u * 14.0)); off("br" + q[0], Vector2(0, -u * 46.0))
		rot("torso", s * 2.0); rot("head", -s * 2.0); rot("tail", c * 9.0); rot("ribbon", c * 12.0); rot("btail", c * 8.0)
