# Зураг ачаалагдахгүй утсыг дуурайж нөөц өнгийг шалгана: -- хавтас on|off
extends "res://shotfield.gd"
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a[1] == "off": var im := Image.create(2048, 1024, false, Image.FORMAT_RGBA8); im.fill(Color.BLACK); load("res://tex.gd").tex = ImageTexture.create_from_image(im)
	D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(6); D.peace = 99.0; put(-0.9, -1.0, 20); await wait(30); await snap(a[0] + "/%s0.png" % a[1])
	D.knob.dist = 10.0; await wait(50); await snap(a[0] + "/%s1.png" % a[1]); D.knob.dist = 3.0; D.knob.tilt = 20.0; await wait(50); await snap(a[0] + "/%s2.png" % a[1]); D.shift(D._enter.bind(false)); await wait(75); await snap(a[0] + "/%s3.png" % a[1]); quit()
