# Хонгортой хамт тулалдах («am», ard.gd) тулааныг шалгана: godot --headless --fixed-fps 60 -s shotam.gd -- хавтас fast|slow|still|far [heavy] [pic] [keys] [clip] [lose] ("bad 0" бол зөв)
# fast дайралтаас бултаж тасралтгүй цохино, slow 2 секунд тутам л цохино, still зүгээр зогсоно, far холдож зугтана. clip: кадр бүрийг хадгална
extends "res://shotard.gd"
var clip := false; var fr := 0; var style := "fast"; var out_ := {}
func _initialize() -> void:
	var A := OS.get_cmdline_user_args(); o = A[0]; style = A[1]; pic = "pic" in A; keys = "keys" in A; lose = "lose" in A; clip = "clip" in A; seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 7); D = load("res://demo.tscn").instantiate(); root.add_child(D); await wait(12); D.munkh.state = "follow"; D.munkh.body.duck = 0.0; D.tseej.state = "wait"; if keys: D.pad.keys = true
	await go_(0 if not "heavy" in A else 1); print("bad ", bad + poor); quit()
func shoot(n: String) -> void:   # зөвхөн зураг авах кадрыг зурна: хурдан
	if pic: RenderingServer.render_loop_enabled = true; await process_frame; await snap("%s/%s.png" % [o, n]); RenderingServer.render_loop_enabled = false
func frame() -> void:   # clip: 30 кадр/сек. FROM, TO (кадр) өгвөл зөвхөн тэр хэсгийг зурна, хэд хэдэн процессоор зэрэг авч болно
	if not clip: return
	fr += 1; var k := fr / 2; var a := int(OS.get_environment("FROM")); var b := int(OS.get_environment("TO")) if OS.has_environment("TO") else 99999
	if k > b: quit()
	RenderingServer.render_loop_enabled = k >= a - 1
	if fr % 2 == 0 and k >= a: await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg("%s/c_%05d.jpg" % [o, k], .9)
func go_(br: int) -> void:
	var F := F_(); var P: Node3D = D.ard; var G: Node3D = D.hongor; after_boss(); await start(F.HOLD.x, F.HOLD.y + 6.5); G.freed = true; G.state = "back"; P.brought = br; if br == 0: D.munkh.state = "away"; D.munkh.visible = false
	D.peace = 0.0; for i in 3: G.folk[i].position = P._spot(i)
	await wait(5); push(0, -1); var n := 0
	while not P.on and n < 400: n += 1; await wait(1); await frame()
	off(); ok(P.on and P.scene == "join", "join"); n = 0
	while P.on and n < 900:
		n += 1; await wait(1); await frame(); if pic and n % 24 == 0: await shoot("j_%03d" % n)
	ok(D.f3.on, "fight"); print("  join %.1f s" % (n / 60.0)); await brawl()
	if not D.ehlel.beaten("am"):   # ялагдсан: бүгд сэргэж, дахин оролдоно
		ok(style == "still" or lose, "lost"); style = "fast"; lose = false; ok(G.state == "back" and G.body.visible and D.foes.all.all(func(q): return q.guard != "am" or not q.visible), "back to the start"); await reload(); D.peace = 0.0; push(0, -1); ok(await until(func(): return P.on, 500), "join again"); off(); await until(func(): return D.f3.on, 900); ok(D.f3.on and P.hos.his.size() == 2 and D.f3.pal != null, "four again"); await brawl()
	ok(D.ehlel.beaten("am"), "won"); await wait(5); ok(P.on and P.scene == "after", "they talk"); await says(P, "after"); await wait(80); ok(P.scene == "page", "page"); P.tap(Vector2(400, 200)); await wait(400); ok(G.saved(), "saved state"); ok(D.foes.all.all(func(q): return q.guard != "am" or not q.visible), "no monster left")
func hong() -> int: return D.ard.hos.his.size()
func hid(p: Vector3) -> int:   # камераас p хүртэл энгэр халхалж байна уу
	var e: Vector3 = D.cam.global_position; p.y += .35
	for k in range(1, 12): var q := e.lerp(p, k / 12.0); if D.Field.height(q.x, q.z) > q.y: return 1
	return 0
func sees(p: Vector3) -> int: var q: Vector3 = D.cam.global_transform.affine_inverse() * (p + Vector3(0, .4, 0)); var w := -q.z * tan(deg_to_rad(D.cam.fov * .5)); return int(w > 0.0 and absf(q.x) < w * 2.16 and absf(q.y) < w)   # утасны өргөнөөр харагдаж байна уу
var hid_ := [0, 0, 0, 0]
func brawl() -> void:
	var f: Node3D = D.f3; var n := 0; var k: float = D.u(); var j := Vector2(130 * k, D.size.y - 110 * k); var last := ""; var P: Node3D = D.ard; var b: Node3D = D.hongor.body; var acts := {}; var was := ""; var seen := 0; var mseen := 0; var see := 0; var hp_ := 999.0; var hurts := 0
	while f.on and n < 60 * 150:
		n += 1; await wait(1); await frame(); if not f.on: break
		if b.act_name != "" and (b.act_name != was): acts[b.act_name] = acts.get(b.act_name, 0) + 1
		was = b.act_name; if D.hp < hp_ - .5: hurts += 1
		hp_ = D.hp; var s := "%s/%s/%d/%d" % [f.m.kind, f.pal.kind if f.pal else "-", hong(), f.dead.size()]
		if s != last: last = s; print("   %5.1f  m %s  hp %d  mhp %d" % [n / 60.0, s, D.hp, D.mhp])
		for q in [[b, "Hongor"], [D.hero, "hero"], [f.m, "m " + f.m.kind + " " + f.m.act]] + ([[f.pal, "pal"]] if f.pal else []) + P.hos.his.map(func(e): return [e.n, "his " + e.n.kind + " " + e.n.act]): var z: float = q[0].position.z; if (z < D.Field.HOLD.y - 1.1 or not q[0].visible) and f.state == "fight" and not out_.has(q[1]): out_[q[1]] = 1; ok(false, "%.1f %s beyond the fog or hidden %s" % [n / 60.0, q[1], q[0].position.snapped(Vector3.ONE * .1)])
		if f.state == "fight" and D.over <= 0.0: see += 1; hid_[0] += 1; hid_[1] += hid(D.hero.position); hid_[2] += hid(f.m.position); hid_[3] += hid(b.position); seen += sees(b.position); mseen += sees(f.m.position)
		if pic and n % 90 == 0: await shoot("f_%04d" % n)
		if OS.has_environment("LOG") and n % 20 == 0: var H: Node3D = P.hos; print("    %.1f %s t%.2f act %s b%s e %s | %s" % [n / 60.0, H.st, H.t, b.act_name, (b.position - f.mid).snapped(Vector3.ONE * .1), H.e_.n.act if not H.e_.is_empty() else "-", H.his.map(func(e): return [e.n.kind, e.n.act, snappedf(e.n.lift, .1), (e.n.position - f.mid).snapped(Vector3.ONE * .1), roundi(e.hp), snappedf(e.cool, .1)])])
		if pic and P.hos.fin > 0 and n % 6 == 0 and (D.over < .5): await shoot("g_%04d" % n); if OS.has_environment("LOG"): print("  g%d cam %s hero %s m %s %s b %s %s w%s" % [n, D.cam.global_position.snapped(Vector3.ONE * .1), D.hero.position.snapped(Vector3.ONE * .1), f.m.position.snapped(Vector3.ONE * .1), f.m.act, b.position.snapped(Vector3.ONE * .1), b.visible, P.wall.visible])
		if f.state != "fight" or D.over > 0.0 or n % 6: continue
		if lose or style == "still": tap(0, j, false); continue
		var h: String = f.HINT.get(f.m.act, "") if not f.prey_ else "Түүнийг цохь!"
		if style == "far": tap(0, j, true); drag(0, j + Vector2(sin(n * .01), cos(n * .01)) * 58 * k); continue
		if h == "Бултах!" and f.m.t > .35: go(j, Vector2(1, 0), true); await wait(2); await frame(); await act_("dodge"); for i in 20: await wait(1); await frame(); n += 1
		elif h == "Үсэр!": await act_("jump") if f.m.t > .4 else null
		elif D.can_eat(): await act_("borts")
		elif f.gap < 1.5: go(j, Vector2.ZERO, false); await act_("hit") if style == "fast" or n % 120 < 6 else null
		else: go(j, Vector2(0, -1), true)
		if h == "Бултах!": go(j, Vector2.ZERO, false)
	go(j, Vector2.ZERO, false); print("  %.1f s, hp %.0f, hurts %d, on screen: Hongor %d%%, monster %d%%, behind the slope: hero %d%%, monster %d%%, Hongor %d%%, acts %s" % [n / 60.0, D.hp, hurts, 100 * seen / maxi(see, 1), 100 * mseen / maxi(see, 1), 100 * hid_[1] / maxi(hid_[0], 1), 100 * hid_[2] / maxi(hid_[0], 1), 100 * hid_[3] / maxi(hid_[0], 1), acts])
var down := 0
func go(j: Vector2, v: Vector2, on_: bool) -> void:   # хуруугаар бариулыг, keys үед W, D товчийг дарна
	if not keys:
		tap(0, j, on_)
		if on_: drag(0, j + v * 58 * D.u())
		return
	var c := (KEY_D if v.x > 0.0 else KEY_W) if on_ else 0
	for x in [[down, false], [c, true]]: if x[0] != 0 and down != c: var e := InputEventKey.new(); e.keycode = x[0]; e.physical_keycode = x[0]; e.pressed = x[1]; Input.parse_input_event(e)
	down = c
func act_(b: String) -> void:
	if not keys: D.f3.do(b); return
	var c: int = {"hit": KEY_J, "dodge": KEY_SHIFT, "jump": KEY_SPACE, "borts": KEY_2}.get(b, 0); if c: await key(c)
