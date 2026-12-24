# =====================================================================================================================
# Everything below was written for the app: the battle thinks 20 times a second, in three small parts spread over the
# frames, and the graphics chip moves every soldier smoothly in between. The ground is painted once when the battle opens.
const TICK := 0.05
const PARTS := 3
var host                       # b_host.gd: the picture, the buttons, the fingers
var part := 0
var acc := 0.0
var step_k := 1.0              # how far the soldiers are between two ticks, 0..1
var show_t := 0.0              # the clock of what is on the screen
var tickn := 0
var stage_name := ""
var goal_name := ""
var warm := false

func start(c: Dictionary) -> void:
	rng.seed = int(c.get("seed", 7))
	map_idx = clampi(int(c.get("map", 0)), 0, 2)
	cfg = c
	game_mode = true
	hero_name = str(cfg.get("hero", hero_name))
	hero_lv = int(cfg.get("lv", hero_lv))
	enemy_name = str(cfg.get("enemy", enemy_name))
	time_left = float(cfg.get("tmax", 300.0))
	var sg = cfg.get("siege", null)
	if sg is Dictionary:
		siege = true
		siege_lv = clampi(int(sg.get("lv", 0)), 0, 6)
		wall_h = 4.6 + siege_lv * 0.35
		time_left += 180.0

# the scene in steps, so that the loading picture keeps moving
func build(step: int) -> bool:
	match step:
		0:
			Terrain.castle_half = castle_h if siege else 0.0
			terr = Terrain.new(map_idx, PLAYER_HOME, ENEMY_HOME)
		1: _materials()
		2: _env(); _ground_node(); _water()
		3: _props()
		4: _grass()
		5:
			if siege: _castle()
		6: _camps()
		7: _units()
		8: _hero(); _start_cam()
		_: return true
	return false

func _start_cam() -> void:
	var c := Vector2.ZERO
	var w := 0.0
	for r: Reg in regs:
		if r.side == PLAYER:
			c += r.pos * r.count
			w += r.count
	c = c / w if w > 0.0 else PLAYER_HOME
	view_idx = 1
	t_yaw = CAM_YAW
	t_dist = ZOOMS[view_idx]
	t_pitch = _cam_pitch(t_dist)
	t_pivot = Vector3(c.x + 22.0, 0, c.y)
	pivot = t_pivot; yaw = t_yaw; pitch = t_pitch; dist = t_dist
	_apply_camera()

func next_view() -> void:
	view_idx = (view_idx + 1) % ZOOMS.size()
	t_dist = ZOOMS[view_idx]

func _apply_camera() -> void:
	var off := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
	var cp := pivot + off
	cp.y = maxf(cp.y, maxf(terr.h(cp.x, cp.z), Terrain.WATER_Y) + 2.5)
	cam.transform = Transform3D(Basis.looking_at(pivot - cp, Vector3.UP), cp)
	# fewer blades of grass from high above, where they are smaller than a pixel
	var g := clampf(1.25 - dist / 190.0, 0.35, 1.0) * grass_k
	if absf(g - grass_now) > 0.06:
		grass_now = g
		for m: MultiMesh in grass_mm: m.visible_instance_count = int(m.instance_count * g)

func toast(s: String) -> void: if host: host.say(s)
func _toast(s: String) -> void: toast(s)

# ---------------------------------------------------------------------------------------------------- the clock
func frame(dt: float) -> void:
	dt = minf(dt, 0.1)
	_update_camera(dt)
	show_t += dt
	step_k = minf(1.0, step_k + dt / TICK)
	acc += dt * PARTS / TICK
	while acc >= 1.0:
		acc -= 1.0
		run_part()
	for u: Units in kinds.values(): u.clock(show_t, step_k)
	if hero_mats.size(): _draw_hero()
	fx_mat.set_shader_parameter("u_time", show_t); arrow_mat.set_shader_parameter("u_time", show_t)
	for m: ShaderMaterial in bit_mats: m.set_shader_parameter("u_time", show_t)
	_fly(dt)
	_marks()
	if stage_t > 0.0: stage_t -= dt
	if ring_t > 0.0: _rings(dt)

func run_part() -> void:
	match part:
		0: _think()
		1: _move(0)
		2:
			_move(1)
			if not over: _collide_figs(TICK)
			_upload()
	part = (part + 1) % PARTS

func _think() -> void:
	var dt := TICK
	tickn += 1
	anim_clock += dt
	if not over:
		elapsed += dt
		time_left = maxf(0.0, time_left - dt)
		_wake_enemy()
		_sim(dt)
		if tickn % 4 == 1: _update_engagement()
		elif tickn % 4 == 2: _plan_duels()
		if siege: _update_siege(dt)
		_check_end()
	if not over:
		for s in skills: s["c"] = maxf(0.0, s["c"] - dt)
	_update_commander(dt)
	_update_hero(dt)
	_update_catapults(dt)
	if tickn % 2 == 0: _hoof_dust(dt * 2.0)

func _move(half: int) -> void:
	# soldiers are shared between the two parts by number, not by unit
	var tot := 0
	for r: Reg in regs: tot += r.figs.size()
	var sum := 0
	for r: Reg in regs:
		var h := 0 if sum * 2 < tot else 1
		sum += r.figs.size()
		if h != half: continue
		_layout(r, TICK)
		if not over: _fig_actions(r)
		_fill(r)

# ---------------------------------------------------------------------------------------------------- soldiers' steps
func _fit_figs(r: Reg) -> void:
	var n := r.figs.size()
	if r.fph.size() == n and r.fth.size() == n and r.eng.size() == n and r.ox.size() == n:
		return
	var n0 := r.fph.size()
	r.eng.resize(n); r.ftgt.resize(n); r.fmov.resize(n)
	var t0 := r.fth.size()
	r.fth.resize(n)
	for j in range(t0, n): r.fth[j] = r.facing
	r.fanim.resize(n); r.ft0.resize(n); r.fnext.resize(n); r.fph.resize(n); r.fpush.resize(n); r.fface.resize(n); r.fkey.resize(n)
	for j in range(n0, n):
		r.fanim[j] = 255; r.ft0[j] = -100.0; r.fph[j] = rng.randf(); r.fnext[j] = anim_clock + rng.randf_range(0.0, 1.4)
		r.fpush[j] = Vector2.ZERO; r.fface[j] = r.figs[j]; r.fkey[j] = -1
	n0 = r.ox.size()
	r.ox.resize(n); r.oth.resize(n)
	for j in range(n0, n): r.ox[j] = r.figs[j]; r.oth[j] = r.fth[j]

func _layout(r: Reg, dt: float) -> void:
	var n := mini(r.nfig(), r.jit.size())
	while r.figs.size() < n: r.figs.append(r.pos)
	_fit_figs(r)
	if r.figs.size() > n: _kill_figs(r, r.figs.size() - n)
	r.rest = false
	if n == 0: return
	var figs := r.figs
	var place := dt >= 100.0
	var f := r.dir()
	var rt := Vector2(-f.y, f.x)
	var sp: float = KIND[r.kind]["sp"]
	var step := _base_speed(r) * 1.15 * dt
	if r.on_wall:
		var wcols := int(ceil(n / 3.0))
		var along := minf(1.05, (castle_h * 2.0 / 3.0 - 1.5) / maxf(1.0, float(wcols)))
		for j in n:
			var col := j % wcols
			var row := j / wcols
			var slot := r.pos + r.wall_dir * (col - (wcols - 1) * 0.5) * along - f * row * 0.7 + r.jit[j] * 0.15
			if not r.fighting: slot += r.wall_dir * _patrol(r.fph[j]).x
			figs[j] = slot if place else _step_fig(figs[j], slot, step)
		r.figs = figs
		return
	# a unit that waits in its place needs no work at all
	var calm := not place and not r.fighting and not r.near and not r.fhold and r.n_eng == 0 and r.pos == r.lastpos and r.tactic == r.lastst and r.bufn == n and r.hit_acc < 1.0
	if calm:
		r.rest = true
		return
	var slots := r.ftgt
	if not (r.fhold and slots.size() == n):
		slots = PackedVector2Array()
		slots.resize(n)
		var shield := r.tactic == "shield"
		var jk := 0.4 if shield else 1.0
		if r.tactic == "wedge":
			var wrows := int(ceil((sqrt(8.0 * n + 1.0) - 1.0) * 0.5))
			for j in n:
				var row := int(floor((sqrt(8.0 * j + 1.0) - 1.0) * 0.5))
				slots[j] = r.pos + rt * ((j - row * (row + 1) / 2 - row * 0.5) * sp * 0.9 + r.jit[j].x * 0.5) + f * (((wrows - 1) * 0.5 - row) * sp * 0.8)
		else:
			var cols := int(maxf(1.0, ceil(sqrt(n * (4.0 if shield else 1.8)))))
			var gap := sp * 0.72 if shield else sp
			var o := r.pos - rt * ((cols - 1) * 0.5 * gap) + f * ((int(ceil(float(n) / cols)) - 1) * 0.5 * gap * 0.9)
			var a := rt * gap
			var b := f * (-gap * 0.9)
			var jit := r.jit
			for j in n:
				var q := jit[j] * jk
				slots[j] = o + a * (j % cols) + b * (j / cols) + rt * q.x + f * q.y
	if place:
		r.figs = slots
		r.ox = slots.duplicate()
		for j in n: r.fth[j] = r.facing; r.oth[j] = r.facing
		return
	# move everybody one step and turn him the way he goes
	var fan := r.fanim
	var fth := r.fth
	var mov := r.fmov
	var push := r.fpush
	var key := r.fkey
	var face := r.fface
	var hold := r.fhold
	var turn := minf(1.0, dt * 5.0)
	var fade := exp(-dt * 5.0)
	var foe_pos := r.foe.pos if r.foe != null and r.foe.count >= 0.5 else Vector2.INF
	var walls_on := siege and not walls.is_empty()
	var still := true
	var mlim := 0.35 * dt + 0.002
	mlim *= mlim
	for j in n:
		var p := figs[j]
		var an := fan[j]
		if (an == Units.ANIM_HIT or an == Units.ANIM_KNOCK) and _stunned(r, j):
			if push[j] != Vector2.ZERO:
				figs[j] = _fig_wall(p, p + push[j] * dt) if walls_on else p + push[j] * dt
				var v := push[j] * fade
				push[j] = v if v.length_squared() > 0.0064 else Vector2.ZERO
			if an == Units.ANIM_KNOCK:
				mov[j] = 0
				still = false
				continue
		else:
			var q := slots[j]
			if walls_on: q = _fig_goal(p, q)
			var d2 := p.distance_squared_to(q)
			if d2 >= 0.09:
				p = p.move_toward(q, step * 1.6 if d2 > 16.0 else step)
				if walls_on: p = _fig_wall(figs[j], p)
			if push[j] != Vector2.ZERO:
				p = _fig_wall(p, p + push[j] * dt) if walls_on else p + push[j] * dt
				var v := push[j] * fade
				push[j] = v if v.length_squared() > 0.0064 else Vector2.ZERO
		var mv := p - figs[j] if push[j] == Vector2.ZERO else Vector2.ZERO
		figs[j] = p
		var want := r.facing
		var duel := hold and key[j] >= 0
		if mv.length_squared() > mlim:
			mov[j] = 1
			still = false
			want = (face[j] - p).angle() if duel and p.distance_squared_to(face[j]) < 9.0 else mv.angle()
		else:
			mov[j] = 0
			if duel: want = (face[j] - p).angle()
			elif r.eng[j] == 1 and foe_pos != Vector2.INF: want = (foe_pos - p).angle()
		var dth := wrapf(want - fth[j], -PI, PI)
		if absf(dth) > 0.002:
			fth[j] += dth * turn
			if absf(dth) > 0.03: still = false
	r.figs = figs; r.fth = fth; r.fmov = mov; r.fpush = push
	r.lastpos = r.pos if still else Vector2.INF
	r.lastst = r.tactic

func _patrol(q: float) -> Vector2:
	var t := fmod(anim_clock + q * 12.0, 12.0)
	if t < 1.6: return Vector2(-2.0 + 4.0 * t / 1.6, 1.0)
	if t < 6.0: return Vector2(2.0, 0.0)
	if t < 7.6: return Vector2(2.0 - 4.0 * (t - 6.0) / 1.6, -1.0)
	return Vector2(-2.0, 0.0)

func _kill_figs(r: Reg, k: int) -> void:
	var n := r.figs.size()
	var front := r.n_eng > 0
	for t in k:
		n = r.figs.size()
		if n == 0: return
		var j := -1
		if front:
			for tries in 10:
				var c := rng.randi_range(0, n - 1)
				if r.eng[c] == 1: j = c; break
		if j < 0: j = rng.randi_range(0, n - 1)
		var dk: int = Units.DEATHS[rng.randi_range(0, 2)]
		if r.fanim[j] == Units.ANIM_KNOCK and _busy(r, j): dk = Units.ANIM_DEATH
		_corpse(r, j, dk)
		if r.eng[j] == 1: r.n_eng = maxi(0, r.n_eng - 1)
		for a in [r.figs, r.eng, r.ftgt, r.fth, r.fmov, r.fanim, r.ft0, r.fnext, r.fph, r.fpush, r.fface, r.fkey, r.ox, r.oth]: a.remove_at(j)

# ---------------------------------------------------------------------------------------------------- drawing soldiers
# 12 numbers for each: from x, angle, z | to x, angle | team, move, height | start, way of playing, size | to z
var kinds := {}      # inf, arch, cav -> Units
var mms := {}        # inf, arch, cav -> [full, middle, far] MultiMesh
var dead := {}       # kind -> [MultiMesh, next]
var hero_mm: MultiMesh
var hero_mats: Array = []
var hero_was := Vector3.ZERO
var hero_now := Vector3.ZERO
var hero_t := -1
const DEAD_CAP := 420
const MIDDLE := 70.0  # farther than this a soldier is about 45 pixels tall or less

func _kd(k: String) -> String: return "cav" if k == "heavy" else k

func _fill(r: Reg) -> void:
	var n := r.figs.size()
	if r.count < 0.5: r.bufn = 0; r.buf.clear(); r.full.clear(); return
	if r.rest and r.bufn == n and r.full.is_empty() and r.buf.size() == n * 12: return
	var near := cam.position.distance_to(Vector3(r.pos.x, 0, r.pos.y)) < NEAR_DIST + r.radius()
	var cp := cam.position
	var b := PackedFloat32Array()
	b.resize(n * 12)
	var fb := PackedFloat32Array()
	var side := float(r.side)
	var base := Units.ANIM_RUN if r.moving else Units.ANIM_IDLE
	var shoot := r.fighting and r.ranged and not r.moving
	var durs: PackedFloat32Array = units_of[r.kind].durs
	var figs := r.figs; var ox := r.ox; var oth := r.oth; var fth := r.fth; var fph := r.fph; var fan := r.fanim; var ft0 := r.ft0; var mov := r.fmov
	var i := 0
	for j in n:
		var p := figs[j]
		var o := ox[j]
		var th := fth[j]
		var anim := Units.ANIM_RUN if mov[j] == 1 else Units.ANIM_IDLE
		var ph := fph[j]
		var mode := 0.0
		if shoot: anim = Units.ATTACKS[int(ph * 17.0) % 3]
		if r.on_wall:
			th = r.facing
			if not r.fighting:
				var pt := _patrol(ph)
				if pt.y != 0.0: th = (r.wall_dir * pt.y).angle(); anim = Units.ANIM_RUN
				else: anim = Units.ANIM_IDLE
			elif not shoot: anim = base
		var a := fan[j]
		if a != 255 and anim_clock - ft0[j] < durs[a]:
			anim = a
			mode = 2.0
			ph = ft0[j]
		var t0 := oth[j]
		t0 = th - wrapf(th - t0, -PI, PI)
		if near and fb.size() < NEAR_CAP * 12 and Vector3(p.x, 0, p.y).distance_squared_to(cp) < NEAR_DIST * NEAR_DIST:
			fb.append_array([o.x, t0, o.y, p.x, th, side, anim, r.y_off, ph, mode, 1.2, p.y])
		else:
			b[i] = o.x; b[i + 1] = t0; b[i + 2] = o.y; b[i + 3] = p.x; b[i + 4] = th; b[i + 5] = side; b[i + 6] = anim; b[i + 7] = r.y_off
			b[i + 8] = ph; b[i + 9] = mode; b[i + 10] = 1.2; b[i + 11] = p.y
			i += 12
		oth[j] = th
	if i < b.size(): b.resize(i)
	r.ox = figs.duplicate(); r.oth = oth
	r.buf = b; r.full = fb; r.bufn = n

func _upload() -> void:
	step_k = 0.0
	var cp := cam.position
	for k in mms:
		var B := [PackedFloat32Array(), PackedFloat32Array(), PackedFloat32Array()]
		for r: Reg in regs:
			if r.count < 0.5 or _kd(r.kind) != k: continue
			if r.full.size(): B[0].append_array(r.full)
			var d := cp.distance_to(Vector3(r.pos.x, 0, r.pos.y)) - r.radius()
			B[1 if d < MIDDLE * far_k else 2].append_array(r.buf)
		for i in 3:
			var m: MultiMesh = mms[k][i]
			var c := mini(B[i].size() / 12, m.instance_count)
			if c == 0 and m.visible_instance_count == 0: continue
			B[i].resize(m.instance_count * 12)
			m.buffer = B[i]
			m.visible_instance_count = c

func _corpse(r: Reg, j: int, death: int) -> void:
	var D: Array = dead[_kd(r.kind)]
	var mm: MultiMesh = D[0]
	var i: int = D[1] % mm.instance_count
	D[1] += 1
	var p := r.figs[j]
	if r.on_wall and not r.wseg.is_empty(): p += r.wseg["n"] * rng.randf_range(2.6, 4.0)
	var th := r.fth[j] + rng.randf_range(-0.25, 0.25)
	mm.set_instance_transform(i, Units.row(p, th, p, th, float(r.side), death, 0.0, anim_clock, 3.0, 1.2))
	mm.visible_instance_count = mini(D[1], mm.instance_count)

func _draw_hero() -> void:
	if hero_t != tickn:
		hero_t = tickn
		hero_was = hero_now
		hero_now = Vector3(hero_pos.x, hero_now.y + wrapf(hero_facing - hero_now.y, -PI, PI), hero_pos.y)
		var anim := Units.ANIM_IDLE
		var ph := 0.37
		var mode := 0.0
		if hero_dead: anim = Units.ANIM_DEATH2; mode = 3.0; ph = hero_died_at
		elif hero_fighting: anim = Units.ATTACKS[int(anim_clock / 1.2) % 3]; mode = 2.0; ph = floorf(anim_clock / 1.2) * 1.2
		elif hero_moving: anim = Units.ANIM_RUN
		hero_mm.set_instance_transform(0, Units.row(Vector2(hero_was.x, hero_was.z), hero_was.y, Vector2(hero_now.x, hero_now.z), hero_now.y, 2.0, anim, 0.0, ph, mode, 1.2 * HERO_SCALE))
	var k := clampf((acc + (part - 1) % PARTS) / PARTS, 0.0, 1.0)
	for m: ShaderMaterial in hero_mats: m.set_shader_parameter("u_k", k); m.set_shader_parameter("u_time", show_t)

# ---------------------------------------------------------------------------------------------------- things in the air
var arrow_mat: ShaderMaterial
var arrow_n := 0
var fx_mm: MultiMesh
var fx_mat: ShaderMaterial
var fx_n := 0
var bits: Array = []           # falling stones and planks: [MultiMesh, next]
var bit_mats: Array = []
var stones: Array = []         # thrown stones that are free to use again
var fires: Array = []
const FX_CAP := 420

func _spawn_arrow(r: Reg, e: Reg) -> void:
	if r.figs.size() == 0 or e.figs.size() == 0: return
	var a := r.figs[rng.randi() % r.figs.size()]
	var b := e.figs[rng.randi() % e.figs.size()]
	var d := a.distance_to(b)
	var ya := terr.stand(a) + 1.4 + r.y_off
	var yb := terr.stand(b) + 0.6 + e.y_off
	# from x y z, start | to x y z, time | height
	arrow_mm.set_instance_transform(arrow_n % arrow_mm.instance_count, Transform3D(Vector3(a.x, b.x, 3.0 + d * 0.18), Vector3(ya, yb, 0), Vector3(a.y, b.y, 0), Vector3(show_t, 0.5 + d / 45.0, 0)))
	arrow_n += 1
	arrow_mm.visible_instance_count = mini(arrow_n, arrow_mm.instance_count)

# one soft puff: colour 0 dust 1 light stone 2 dark smoke 3 wood 4 fire 5 white smoke
func _puffs(at: Vector3, n: int, spread: float, up: float, life: float, s0: float, s1: float, col: int, grav := 0.0, box := Vector3.ZERO) -> void:
	for i in n:
		var a := rng.randf() * TAU
		var q := spread * sqrt(rng.randf())
		var o := at + Vector3(rng.randf_range(-box.x, box.x), rng.randf_range(0, box.y), rng.randf_range(-box.z, box.z))
		var l := life * rng.randf_range(0.75, 1.15)
		# from x y z, start | speed x y z, life | sizes and colour, fall
		fx_mm.set_instance_transform(fx_n % FX_CAP, Transform3D(Vector3(o.x, cos(a) * q, s0 * rng.randf_range(0.8, 1.25)), Vector3(o.y, up * rng.randf_range(0.5, 1.0), s1 * rng.randf_range(0.8, 1.25)), Vector3(o.z, sin(a) * q, col), Vector3(show_t, l, grav)))
		fx_n += 1
	fx_mm.visible_instance_count = mini(fx_n, FX_CAP)

func _dust(at: Vector3, col: Color, amount: int, speed: float) -> void:
	var c := 4 if col.r > 0.95 else 3 if col.r < 0.5 or col.b < 0.3 else 1 if col.b > 0.44 else 0
	_puffs(at, maxi(3, amount / 3), speed * 0.45, speed * 0.55, 1.1, 0.7, 2.6, c, -3.0)
func _puff(at: Vector3, life: float) -> void: _puffs(at, 5, 0.6, 1.2, life * 0.8, 1.6, 4.0, 2)

func _fling(kind: int, at: Vector3, v: Vector3) -> void:
	var B: Array = bits[kind]
	var mm: MultiMesh = B[0]
	# when does it land?
	var t := 0.1
	while t < 3.0:
		var q := at + v * t - Vector3(0, 7.0 * t * t, 0)
		if q.y <= terr.stand(Vector2(q.x, q.z)) + 0.15: break
		t += 0.06
	mm.set_instance_transform(B[1] % mm.instance_count, Transform3D(Vector3(at.x, v.x, rng.randf_range(-6, 6)), Vector3(at.y, v.y, rng.randf_range(-6, 6)), Vector3(at.z, v.z, rng.randf() * TAU), Vector3(show_t, t, 0)))
	B[1] += 1
	mm.visible_instance_count = mini(B[1], mm.instance_count)

func _stone_node() -> MeshInstance3D:
	if stones.size():
		var m: MeshInstance3D = stones.pop_back()
		m.visible = true
		return m
	var mi := MeshInstance3D.new()
	mi.mesh = stone_mesh
	mi.material_override = prop_mat
	add_child(mi)
	return mi

func _fly(dt: float) -> void:
	if rocks.size():
		var keep := []
		for rk in rocks:
			rk["t"] += dt / rk["dur"]
			var node: MeshInstance3D = rk["node"]
			if rk["t"] >= 1.0:
				_rock_lands(rk)
				node.visible = false
				stones.append(node)
				continue
			keep.append(rk)
			var t: float = rk["t"]
			var p: Vector3 = rk["from"].lerp(rk["to"], t)
			p.y += 22.0 * 4.0 * t * (1.0 - t)
			node.position = p
			node.rotation += Vector3(dt * 4.0, dt * 3.0, 0)
		rocks = keep
	if drops.size():
		var keep := []
		for dr in drops:
			dr["t"] += dt / 0.9
			var node: MeshInstance3D = dr["node"]
			if dr["t"] >= 1.0:
				_drop_lands(dr)
				node.visible = false
				(fires if dr["fire"] else stones).append(node)
				continue
			var t: float = dr["t"]
			node.position = dr["from"].lerp(dr["to"], t) + Vector3(0, 8.0 * t * (1.0 - t), 0)
			keep.append(dr)
		drops = keep

func _rock_lands(rk: Dictionary) -> void:
	var hit: Vector3 = rk["to"]
	_dust(hit, Color(0.62, 0.52, 0.38), 26, 6.0)
	if siege and castle_mat != null and absf(_cheb(Vector2(hit.x, hit.z)) - castle_h) < 5.0: _wall_impact(hit)
	if over: return
	for e: Reg in regs:
		if e.side == ENEMY and e.count >= 0.5 and Vector2(hit.x, hit.z).distance_to(e.pos) < e.radius() + 3.0:
			e.count -= cat_dmg * rng.randf_range(0.85, 1.15) * 0.6 * AOE_HITS * CAT_KEEP / float(hp_per.get(_key(e.side, e.kind), 1.0))

func _update_drops(dt: float) -> void:
	drop_cd -= dt
	if drop_cd > 0.0 or stage < 1: return
	var left := 0.0
	var total := 0.0
	for r: Reg in regs:
		if r.side == ENEMY and (r.garrison or r.on_wall):
			left += maxf(r.count, 0.0)
			total += float(r.jit.size()) * PER_FIG
	drop_cd = 2.2 / clampf(left / maxf(total, 1.0), 0.15, 1.0)
	if left < 0.5: return
	var cands := []
	for r: Reg in regs:
		if r.side == PLAYER and r.count >= 0.5 and not _inside(r.pos) and _cheb(r.pos) < castle_h + 10.0 and not _seg_at(r.pos)["broken"]: cands.append(r)
	if not ram.is_empty() and ram["alive"] and _cheb(ram["pos"]) < castle_h + 8.0 and (cands.is_empty() or rng.randf() < 0.4): _drop(ram["pos"], null)
	elif not cands.is_empty():
		var r: Reg = cands[rng.randi() % cands.size()]
		_drop(r.figs[rng.randi() % r.figs.size()] if r.figs.size() > 0 else r.pos, r)

func _drop(at: Vector2, tgt) -> void:
	var d := (at - ENEMY_HOME).clamp(Vector2(-castle_h, -castle_h), Vector2(castle_h, castle_h))
	var w := ENEMY_HOME + d
	var fire := rng.randf() < 0.4
	var mi: MeshInstance3D
	if fire:
		if fires.size(): mi = fires.pop_back(); mi.visible = true
		else:
			mi = MeshInstance3D.new()
			mi.mesh = fire_mesh
			add_child(mi)
	else: mi = _stone_node()
	drops.append({ "from": Vector3(w.x, terr.stand(w) + wall_h + 1.0, w.y), "to": Vector3(at.x, terr.stand(at) + 0.4, at.y), "t": 0.0, "tgt": tgt, "fire": fire, "node": mi })

func _drop_lands(dr: Dictionary) -> void:
	var fire: bool = dr["fire"]
	_dust(dr["to"], Color(1.0, 0.45, 0.1) if fire else Color(0.6, 0.55, 0.45), 18, 5.0)
	if over: return
	if dr["tgt"] == null:
		if not ram.is_empty() and ram["alive"]: ram["hp"] = float(ram["hp"]) - tower_dmg * 1.5
		return
	var tr: Reg = dr["tgt"]
	if tr.count >= 0.5:
		var k := tower_dmg * AOE_HITS * (1.2 if fire else 1.0) * (0.5 if tr.tactic == "shield" else 1.0) / float(hp_per.get(_key(tr.side, tr.kind), 1.0))
		tr.count -= k
		tr.wound += k

func _hoof_dust(dt: float) -> void:
	for r: Reg in regs:
		if _kd(r.kind) != "cav" or r.count < 0.5 or r.on_wall or not r.moving or terr.in_water(r.pos): continue
		r.dust_cd2 += dt * clampf(6.0 + r.nfig() * 0.2, 6.0, 20.0)
		var c := int(r.dust_cd2)
		if c < 1: continue
		r.dust_cd2 -= c
		var rad := r.radius()
		for i in c:
			var q := r.pos + (r.dir() * rng.randf_range(-1.0, 0.45) + Vector2(-r.dir().y, r.dir().x) * rng.randf_range(-0.75, 0.75)) * rad
			_puffs(Vector3(q.x, terr.stand(q) + 0.4, q.y), 1, 0.5, 1.0, 2.4, 1.3, 4.6, 0)
	if hero_moving and not hero_dead and not terr.in_water(hero_pos) and tickn % 4 == 0:
		var q := hero_pos - Vector2.from_angle(hero_facing) * 1.5
		_puffs(Vector3(q.x, terr.stand(q) + 0.3, q.y), 1, 0.4, 0.9, 1.8, 0.8, 3.0, 0)
	smoke_t -= dt
	if smoke_t <= 0.0:
		smoke_t = 0.55
		for q: Vector3 in chimneys: _puffs(q, 1, 0.25, 1.7, 4.2, 0.6, 2.2, 5)
var smoke_t := 0.0
var chimneys: Array = []

# ---------------------------------------------------------------------------------------------------- marks on the ground
var ring_t := 0.0
var ring_m: MeshInstance3D
var ring_c := Color.WHITE
func _flash(at: Vector2, col: Color) -> void:
	ring_m.position = Vector3(at.x, terr.stand(at) + 0.5, at.y)
	ring_c = col; ring_t = 0.8; ring_m.visible = true; _rings(0.0)
func _rings(dt: float) -> void:
	ring_t -= dt
	var k := 1.0 - maxf(ring_t, 0.0) / 0.8
	ring_m.scale = Vector3(2.6 + 3.4 * k, 1, 2.6 + 3.4 * k)
	(ring_m.material_override as StandardMaterial3D).albedo_color = Color(ring_c, 1.0 - k)
	if ring_t <= 0.0: ring_m.visible = false

func _marks() -> void:  # gold rings under the chosen units
	var i := 0
	for r: Reg in last_group:
		if i >= rings.size() or r.count < 0.5: continue
		var ring: MeshInstance3D = rings[i]
		var rr := r.radius() + 1.0
		ring.visible = true
		var q := Vector3(r.pos.x, terr.stand(r.pos) + 0.35, r.pos.y)
		ring.position = ring.position.lerp(q, 0.3) if ring.position.distance_to(q) < 4.0 else q
		ring.scale = Vector3(rr, 1, rr)
		i += 1
	for j in range(i, rings.size()): rings[j].visible = false

# ---------------------------------------------------------------------------------------------------- the end
func _finish(win: bool, why: String) -> void:
	over = true
	won = win
	timed_out = why == "Хугацаа дууслаа."
	why_end = why
	if host: host.finished()
var why_end := ""
func result() -> Dictionary:
	var out := { "win": won, "timeout": timed_out, "hq": maxf(0.0, hq_hp / hq_max), "my": {}, "en": {}, "dd": {}, "t": elapsed }
	for side in 2:
		for k in ["inf", "cav", "arch", "heavy"]:
			var key := _key(side, k)
			var st: float = init_counts.get(key, 0.0)
			if st <= 0.0: continue
			var left := _sum(side, k)
			(out.my if side == 0 else out.en)[k] = { "start": st / sim_scale, "left": left / sim_scale, "frac": clampf(left / st, 0.0, 1.0) }
	for k in dealt: out.dd[k] = dealt[k]
	return out
