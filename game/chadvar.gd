# Чадвар: сурсан цохилт (3-аар эхэлнэ, үсэрч буулгахыг Хонгор, эргэж цавчихыг Алтанцээж заана), оньсогын шагнал (хоёр оньсого тайлах бүрд амь, довтолгоо, хамгаалалтын нэгийг сонгоно)
# Сурсан эсэх нь үйл явдлаас нь мэдэгдэнэ, тусад нь хадгалахгүй: хуучин хадгалалт эвдрэхгүй. Самбарын «Чадвар» хуудсыг bag.gd-ээс дуудна. D = demo.gd
extends "res://scene.gd"
const Zaa := preload("res://zaavar.gd")
const NAME := {"hit1": "Ташуу буулгах", "hit2": "Доороос өргөх", "stab": "Хатгах", "spin": "Эргэж цавчих", "smash": "Үсэрч буулгах"}
const PICK := {"hp": ["Амь", 15], "atk": ["Довтолгоо", 1], "def": ["Хамгаалалт", 1]}   # нэг сонголтын нэмэх тоо, **түр**
const EACH := 2                      # хэдэн оньсого тутамд
static var force := false            # шалгалтад: зааваргүй үед ч шагнал гарна
var picks := {"hp": 0, "atk": 0, "def": 0}; var known: Array = []; var hold := 0.0; var got := -1; var got_t := 0.0; var show := ""

func strikes() -> Array: return D.CHAIN.filter(func(s): return taught(s))
func taught(s: String) -> bool:
	if s == "smash": return D.hongor.state == "saved"
	if s == "spin": return D.tseej.done
	return true
func solved() -> int: return [D.mur.solved >= 3, D.ger.done, D.gol.done, D.gurav.done, D.ovoo.done, D.shagai.done, D.jil.done, D.aya.done].count(true)
func taken() -> int: return picks.hp + picks.atk + picks.def
func bonus(k: String) -> float: return float(picks[k] * PICK[k][1]) if picks.has(k) else 0.0
func due() -> bool: return (force or not Zaa.off) and solved() / EACH > taken()
func words() -> String:
	if solved() >= 8: return "Бүх оньсогыг тайлсан. Цохилтон дээр дарж үзээрэй."
	var n := EACH - solved() % EACH; return "Дахиад %d оньсого тайлбал шагнал сонгоно. Цохилтон дээр дарж үзээрэй." % n
func keep() -> Dictionary: return {"picks": picks, "known": known}
func restore(d: Dictionary) -> void: var P: Dictionary = d.get("picks", {}); for k in picks: picks[k] = int(P.get(k, 0)); known = d.get("known", [])
func old(_j: Dictionary) -> void: known = ["old"]   # хуучин хадгалалт: аль хэдийн сурснаа дахин зарлахгүй

# ---- хэсэх үед
func step(d: float) -> void:
	var S := strikes(); if known.is_empty() or known == ["old"] or known.size() > S.size(): known = S
	elif S.size() > known.size() and D.bag.toast.is_empty() and D.peace > 0.0: var n: String = S.filter(func(s): return not s in known)[0]; known = known + [n]; D.bag.say("", "Шинэ цохилт: %s" % NAME[n].to_lower()); D.duu.play("orb", .9)
	hold = hold + d if due() and idle_() and not D.hero.busy() and D.bag.toast.is_empty() else 0.0
	if hold > .8: hold = 0.0; begin("pick", []); cur = 0; got = -1; got_t = 0.0; D.duu.play("panel", .7)

# ---- шагнал сонгох
func card(i: int) -> Rect2: var k: float = D.u(); var w := minf(186 * k, (D.size.x - 80 * k) / 3); return Rect2(D.size.x / 2 + (i - 1) * (w + 16 * k) - w / 2, D.size.y - 176 * k, w, 150 * k)
func choose(i: int) -> void:
	if got >= 0 or st < .35: return
	got = i; got_t = 0.0; var n: String = PICK.keys()[i]; picks[n] += 1; D.duu.play("done", .9); D.ui.queue_redraw()
func tap(p: Vector2) -> void: for i in 3: if card(i).grow(5 * D.u()).has_point(p): cur = i; choose(i); return
func input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch: if ev.pressed: tap(D.to_l(ev.position))
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		var k := key_of(ev)
		if k in ["left", "right"]: cur = posmod(cur + (1 if k == "right" else -1), 3); D.duu.play("tick", .5); D.ui.queue_redraw()
		elif k == "ok": choose(cur)
		elif ev.keycode - KEY_1 in range(3): choose(ev.keycode - KEY_1)
func stage(d: float) -> void:
	var H: Node3D = D.hero; H.vel = 0.0; H.face.mood = "smile" if got < 0 else "bold"; H.gesture(D.munkh.GEST.chest if got >= 0 else {}); D.ui.queue_redraw(); if got >= 0: got_t += d; if got_t > 1.1: finish()
	if pair(): D.munkh.body.vel = 0.0; D.munkh.body.face.mood = "happy"
func view() -> Array: return [D.hero.position + Vector3(0, .60, 0), 3.0, D.hero.rotation_degrees.y - 12.0, 7.0, 2.4]
func closed(_n: String) -> void: leave()
func draw(ui: Control) -> void:
	var k: float = D.u(); var N: Node3D = D.munkh; ui.draw_rect(Rect2(Vector2.ZERO, D.size), Color(.03, .03, .07, .34)); D._text("Оньсогын шагнал", Vector2(D.size.x / 2, 34 * k), 26, YELLOW); D._text("Нэгийг нь сонго", Vector2(D.size.x / 2, 62 * k), 16)
	for i in 3:
		var n: String = PICK.keys()[i]; var r := card(i); var on_: bool = got == i or got < 0 and D.pad.keys and cur == i; var a := 1.0 if got < 0 or got == i else maxf(.25, 1.0 - got_t * 3.0); if got == i: r = r.grow(5 * k * sin(minf(got_t * 5.0, 1.0) * PI))
		N._box(ui, r, Color(.30, .24, .12, .95 * a) if on_ else Color(.12, .135, .18, .93 * a), Color(YELLOW, a), 3.0 if on_ else 2.0, 16); glyph(ui, n, r.position + Vector2(r.size.x / 2, 50 * k), 27 * k, a)
		D._text(PICK[n][0], r.position + Vector2(r.size.x / 2, 98 * k), 18, Color(1, .97, .9, a)); D._text("+%d" % PICK[n][1], r.position + Vector2(r.size.x / 2, 125 * k), 20, Color(.60, .93, .52, a))
func glyph(ui: Control, n: String, c: Vector2, r: float, a := 1.0) -> void:   # зүрх, сэлэм, бамбай
	var P := PackedVector2Array(); var col: Color
	match n:
		"hp": col = Color(.86, .24, .20, a); for i in 40: var t_ := TAU * i / 40; P.append(c + Vector2(16 * pow(sin(t_), 3), -(13 * cos(t_) - 5 * cos(2 * t_) - 2 * cos(3 * t_) - cos(4 * t_))) * r / 17.0)
		"atk":
			col = Color(.84, .88, .95, a); var u := Vector2(.707, -.707); var v := Vector2(.707, .707); var o := c - u * r * .15
			for q in [[1.05, 0.0], [.78, .15], [-.55, .15], [-.55, -.15], [.78, -.15]]: P.append(o + u * r * q[0] + v * r * q[1])
			for q in [[-.95, .10], [-.50, .42]]: var W := PackedVector2Array([o + u * r * q[0] + v * r * q[1], o + u * r * (q[0] if q[1] > .2 else -.50) + v * r * -q[1], o + u * r * (-.62 if q[1] > .2 else -.50) + v * r * -q[1], o + u * r * (-.62 if q[1] > .2 else q[0]) + v * r * q[1]]); if q[1] < .2: W = PackedVector2Array([o + u * r * -1.0 + v * r * .10, o + u * r * -1.0 - v * r * .10, o + u * r * -.55 - v * r * .10, o + u * r * -.55 + v * r * .10]); ui.draw_colored_polygon(W, Color(.92, .68, .24, a)); ui.draw_polyline(W + PackedVector2Array([W[0]]), Color(.08, .05, .06, a), r * .09, true)
		"def": col = Color(.32, .52, .86, a); for q in [[0, -1.0], [.80, -.72], [.76, .10], [.46, .66], [0, 1.0], [-.46, .66], [-.76, .10], [-.80, -.72]]: P.append(c + Vector2(q[0], q[1]) * r)
	ui.draw_colored_polygon(P, col); ui.draw_polyline(P + PackedVector2Array([P[0]]), Color(.08, .05, .06, a), r * .11, true)
	if n == "def": ui.draw_colored_polygon(PackedVector2Array([c - Vector2(0, .52) * r, c + Vector2(.34, 0) * r, c + Vector2(0, .52) * r, c - Vector2(.34, 0) * r]), Color(.96, .80, .36, a))

# ---- самбарын «Чадвар» хуудас (bag.gd-ийн нэгжээр)
func cell(i: int) -> Rect2: return Rect2(370 + i * 79.75, 124, 75, 102)
func tap_page(p: Vector2) -> void:
	var B: Node3D = D.bag
	for i in D.CHAIN.size():
		var s: String = D.CHAIN[i]; if not B.area(cell(i)).grow(2 * B.un()).has_point(p): continue
		if not taught(s): B.note = "Энэ цохилтыг хараахан сураагүй байна."; show = ""
		else: show = s; B.doll.armed = true; B.doll.act_name = ""; B.doll.act(s); D.duu.play("swing_big" if s in ["spin", "smash"] else "swing", .8); B.note = "%s: дарааллын %d дэх цохилт, хүч %d." % [NAME[s], strikes().find(s) + 1, D.hit(D.DMG[s])]
		D.ui.queue_redraw(); return
func draw_page(ui: Control) -> void:
	var B: Node3D = D.bag; var z: float = B.un(); B._t("Цохилтын дараалал", Vector2(565, 111), 15, YELLOW)
	for i in D.CHAIN.size():
		var s: String = D.CHAIN[i]; var r := cell(i); var ok := taught(s); var m := r.get_center().x; B._box(ui, r, Color(.33, .31, .30) if show == s else Color(.15, .165, .205) if ok else Color(.12, .13, .16, .6), YELLOW if ok else Color(.36, .37, .42))
		var c: Vector2 = B.px(Vector2(m, r.position.y + 34)); _swing(ui, s, c, 21 * z, ok); var W: PackedStringArray = NAME[s].split(" ") if ok else PackedStringArray(["Хараахан", "сураагүй"])
		for j in W.size(): B._t(W[j], Vector2(m, r.position.y + 70 + (j if W.size() > 1 else .5) * 15), 11.5, Color(1, .97, .9) if ok else Color(.55, .55, .58))
	B._t("Оньсогын шагнал", Vector2(565, 244), 15, YELLOW)
	for i in 3:
		var n: String = PICK.keys()[i]; var r := Rect2(370 + i * 133.3, 258, 127.3, 66); B._box(ui, r, Color(.15, .165, .205), Color(.42, .42, .46)); glyph(ui, n, B.px(r.position + Vector2(26, 33)), 15 * z, 1.0 if picks[n] > 0 else .35)
		B._t(PICK[n][0], r.position + Vector2(82, 23), 12, Color(.86, .85, .81)); B._t("+%d" % (picks[n] * PICK[n][1]), r.position + Vector2(82, 45), 16, Color(.60, .93, .52) if picks[n] > 0 else Color(.55, .55, .58))
func _swing(ui: Control, s: String, c: Vector2, r: float, ok: bool) -> void:   # цохилтын мөр: нум, сум
	var a := 1.0 if ok else .28; var w := Color(1, .95, .80, a); var g := Color(1, .74, .30, a)
	var arc := func(m: Vector2, q: float, a0: float, a1: float) -> void:
		for i in 16: var t0 := lerpf(a0, a1, i / 16.0); var t1 := lerpf(a0, a1, (i + 1) / 16.0); ui.draw_line(m + Vector2.from_angle(deg_to_rad(t0)) * q, m + Vector2.from_angle(deg_to_rad(t1)) * q, g.lerp(w, i / 15.0), r * (.06 + .24 * i / 16.0), true)
		var e := m + Vector2.from_angle(deg_to_rad(a1)) * q; var f := Vector2.from_angle(deg_to_rad(a1 + (90 if a1 > a0 else -90))); ui.draw_colored_polygon(PackedVector2Array([e + f * r * .42, e + f.orthogonal() * r * .34, e - f.orthogonal() * r * .34]), w)
	match s:
		"hit1": arc.call(c + Vector2(-.5, .5) * r, r * 1.25, -80.0, 15.0)
		"hit2": arc.call(c + Vector2(-.5, -.5) * r, r * 1.25, 80.0, -15.0)
		"stab": ui.draw_line(c - Vector2(r, 0), c + Vector2(r * .5, 0), w, r * .2, true); ui.draw_colored_polygon(PackedVector2Array([c + Vector2(r * 1.05, 0), c + Vector2(r * .42, -r * .36), c + Vector2(r * .42, r * .36)]), w)
		"spin": arc.call(c, r * .78, -200.0, 95.0)
		"smash": arc.call(c + Vector2(-.15, .55) * r, r * 1.05, -190.0, -20.0); for q in [-.9, -.3, .3, .9]: ui.draw_line(c + Vector2(.75 + q * .25, .95) * r, c + Vector2(.75 + q * .75, .62 if absf(q) > .5 else .5) * r, g, r * .10, true)
