extends Page
# «Тамга»: the player draws an own seal of 64 x 64 dots; it shows on the gers and the animals.
const PAL := ["e9dfc4", "1a1410", "c0392b", "e67e22", "f1c40f", "2e8b57", "2f6fb5", "f5efe0", "7a4a22"]
const PRE := [["Нар", "0004400004044040004334004433334444333344004334000404404000044000"], ["Уул", "0007700000788700008888000788887078888887888888880000000011111111"], ["Цэцэг", "0002200002222220222442222244442222444422222442220225522000055000"], ["Дөрөө", "0033330003000030030000300300003003000030030000300333333033333333"], ["Очир", "0006600000677600067777606777777667777776067777600067760000066000"]]
var D := PackedByteArray(); var col := 4; var mir := true; var mode := 0; var zm := 1.0; var off := Vector2.ZERO; var past := []; var at := -1; var from := Vector2.ZERO; var pad = null; var dirty := false
func has(k: String) -> bool: return k == "seal"
func title(_k: String) -> String: return "Тамга"
func bg(_k: String) -> String: return "khan"
func enter(_k: String) -> void:
	D = GX.seal.duplicate(); if D.size() != 4096: D.resize(4096); D.fill(0)
	past = []; zm = 1.0; off = Vector2.ZERO; mode = 0; dirty = false
static func image(d: PackedByteArray, paper := false) -> Image:
	var b := PackedByteArray(); b.resize(4096 * 4); var C := []; for q in PAL: C.append(Color(q))
	for i in 4096: var c: Color = C[d[i]]; b[i * 4] = c.r8; b[i * 4 + 1] = c.g8; b[i * 4 + 2] = c.b8; b[i * 4 + 3] = 255 if d[i] or paper else 0
	return Image.create_from_data(64, 64, false, Image.FORMAT_RGBA8, b)
func header(c: Kit, _k: String, r: Rect2) -> void:
	c.btn(Rect2(r.end.x - 130, r.position.y + 3, 130, 40), "Хадгалах", save, 0, 17); c.btn(Rect2(r.end.x - 324, r.position.y + 3, 186, 40), "Мал дээр: " + ("Тийм" if GX.seal_on else "Үгүй"), w.act(func(): GX.seal_on = not GX.seal_on; GX.world.reseal()), 1, 14.5)
func layout(_k: String, r: Rect2) -> Array: return [[Rect2(r.position, Vector2(r.size.y, r.size.y)), _pad], [Rect2(r.position.x + r.size.y + 7, r.position.y, r.size.x - r.size.y - 7, r.size.y), _tools]]
func _pad(c: Kit) -> float:
	var S := c.size; c.ring(Rect2(Vector2.ZERO, S), 3, Color("c99a4a"), 10, Color("1a0d06")); c.hit(Rect2(Vector2.ZERO, S), slide)
	if pad == null or not is_instance_valid(pad): pad = load("res://seal_pad.gd").new(); pad.pg = self; c.add_child(pad)
	pad.position = Vector2(5, 5); pad.size = S - Vector2(10, 10); pad.fresh(); return 0
func _tools(c: Kit) -> float:
	var S := c.size; c.panel(Rect2(0, 0, S.x, S.y)); var W := S.x - 32; var h := (S.y - 32 - 24) / 5; var cw := (W - 8 * 5) / 9.0
	for i in 9: var r := Rect2(16 + i * (cw + 5), 16, cw, h); c.hit(r, w.act(func(): col = i; mode = mini(mode, 1))); c.box(r, Color(PAL[i]), 4 if i == col else 1.5, Color("9bf07a") if i == col else Color("c99a4a"), 8); if i == 0: c.im("e_no", Rect2(r.get_center() - Vector2(9, 9), Vector2(18, 18)))
	row(c, 16 + h + 6, h, W, [["Зурах", func(): mode = 0, mode == 0], ["Дүүргэх", func(): mode = 1, mode == 1], ["Гүйлгэх", func(): mode = 2, mode == 2]])
	row(c, 16 + 2 * (h + 6), h, W, [["Томруулах ×%d" % int(zm), zoom, zm > 1], ["Тэгш хэм", func(): mir = not mir, mir], ["Буцаах", undo, false], ["Цэвэрлэх", clear, false]])
	c.tx(Kit.TI, "Бэлэн загвар", 18, 16 + 3 * (h + 6) + h / 2 + 4, 17, Kit.GLD); var P := []; for q in PRE: P.append([q[0], ready.bind(q[1]), false])
	row(c, 16 + 4 * (h + 6), h, W, P); return 0
func row(c: Kit, y: float, h: float, W: float, L: Array) -> void:
	var bw := (W - 6 * (L.size() - 1)) / L.size(); for i in L.size(): c.btn(Rect2(16 + i * (bw + 6), y, bw, h), L[i][0], w.act(L[i][1]), 0 if L[i][2] else 1, 15)
func keep() -> void: past.append(D.duplicate()); if past.size() > 40: past.pop_front()
func undo() -> void: if past.size(): D = past.pop_back(); dirty = true
func clear() -> void: keep(); D.fill(0); dirty = true
func zoom() -> void: var m := off + Vector2(32, 32) / zm; zm = {1.0: 2.0, 2.0: 4.0, 4.0: 6.0}.get(zm, 1.0); off = (m - Vector2(32, 32) / zm).clamp(Vector2.ZERO, Vector2(64, 64) * (1 - 1 / zm))
func ready(s: String) -> void: keep(); dirty = true; for i in 4096: D[i] = s.unicode_at((i / 512) * 8 + (i % 64) / 8) - 48
func put(i: int) -> void: D[i] = col; if mir: D[(i / 64) * 64 + 63 - i % 64] = col
func grab() -> void: at = -1; if mode < 2: keep()
func slide(p: Vector2) -> void:
	var u: float = pad.size.x * zm / 64; var q := (p - Vector2(5, 5)) / u
	if mode == 2:
		if at < 0: at = 0
		else: off = (off - (q - from)).clamp(Vector2.ZERO, Vector2(64, 64) * (1 - 1 / zm))
		from = q; pad.queue_redraw(); return
	var x := int(floor(q.x + off.x)); var y := int(floor(q.y + off.y)); if x < 0 or y < 0 or x > 63 or y > 63: at = -1; return
	var i := y * 64 + x; dirty = true
	if mode == 1:
		if at < 0: fill(i); if mir: fill(y * 64 + 63 - x)
		at = i
	elif at < 0: put(i); at = i
	elif at != i:
		var a := Vector2(at % 64, at / 64); var b := Vector2(x, y); var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))); for m in n + 1: var z := a.lerp(b, float(m) / n).round(); put(int(z.y) * 64 + int(z.x))
		at = i
	pad.fresh()
func fill(i: int) -> void:
	var o := D[i]; if o == col: return
	var L := [i]
	while L.size():
		var k: int = L.pop_back(); if D[k] != o: continue
		D[k] = col; var x := k % 64
		if x > 0: L.append(k - 1)
		if x < 63: L.append(k + 1)
		if k > 63: L.append(k - 64)
		if k < 4032: L.append(k + 64)
func save() -> void:
	if not Array(D).any(func(v): return v > 0): GS.say("Эхлээд тамгаа зурна уу"); return
	GX.seal = D.duplicate(); dirty = false; GX.world.reseal(); GS.say("Хадгаллаа. Гэр, мал дээр харагдана")
