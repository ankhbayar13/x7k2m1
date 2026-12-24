extends Node3D

const PER_FIG := 10.0
const FIG_SCALE := 1.4
const PLAYER := 0
const ENEMY := 1
const BLUE := Color(0.1, 0.5, 1.0)
const RED := Color(1.0, 0.08, 0.06)
const BATTLE_TIME := 299.0

const KIND := {
	"inf": { "speed": 6.5, "sp": 1.45, "range": 0.0, "atk": 0.04, "def": 1.0, "cap": 200.0, "name": "Явган" },
	"arch": { "speed": 6.5, "sp": 1.45, "range": 34.0, "atk": 0.03, "def": 0.8, "cap": 400.0, "name": "Харваач" },
	"cav": { "speed": 11.0, "sp": 2.4, "range": 0.0, "atk": 0.05, "def": 1.3, "cap": 200.0, "name": "Морьт" },
	"heavy": { "speed": 9.5, "sp": 2.4, "range": 0.0, "atk": 0.05, "def": 1.6, "cap": 200.0, "name": "Хүнд" },
}
const SIDE_MULT := [4.0, 1.0]

const PLAYER_HOME := Vector2(-121, -7)
const ENEMY_HOME := Vector2(104, -7)
const HQ_MAX := 15000.0

class Reg:
	var side := 0
	var kind := "inf"
	var count := 0.0
	var pos := Vector2.ZERO
	var facing := 0.0
	var state := "hold"
	var target_pos := Vector2.ZERO
	var target: Reg = null
	var figs := PackedVector2Array()
	var jit := PackedVector2Array()
	var moving := false
	var fighting := false
	var shoot_cd := 0.0
	var dust_cd := 0.0
	var follow_off := Vector2.ZERO
	var wound := 0.0

	var eng := PackedByteArray()
	var ftgt := PackedVector2Array()
	var n_eng := 0
	var flank_m := 1.0
	var foe: Reg = null
	var fhold := false

	var tactic := ""
	var tac_t := 0.0
	var way := Vector2.ZERO
	var way_on := false
	var charge_until := -1.0
	var lured_until := -1.0
	var was_eng := false

	var on_wall := false
	var garrison := false
	var wall_dir := Vector2.ZERO
	var y_off := 0.0
	var climb := 0.0
	var climbed := false
	var assault := false
	var prev := Vector2.ZERO
	var wseg := { }
	var thru := false
	var thru_in := false

	var fth := PackedFloat32Array()
	var fmov := PackedByteArray()
	var plan_t := -10.0
	var plan_foe: Reg = null
	var plan_epos := Vector2.ZERO

	var fanim := PackedByteArray()
	var ft0 := PackedFloat32Array()
	var fnext := PackedFloat32Array()
	var fph := PackedFloat32Array()
	var fpush := PackedVector2Array()
	var fface := PackedVector2Array()
	var fkey := PackedInt32Array()
	var hit_acc := 0.0
	var near := false
	var last_n := -1.0
	var struck_t := -100.0

	# drawing: where every soldier was drawn last, and the ready numbers for the graphics chip
	var ox := PackedVector2Array()
	var oth := PackedFloat32Array()
	var buf := PackedFloat32Array()
	var bufn := 0      # how many of them are drawn with the full model (they come first in bufn2)
	var full := PackedFloat32Array()
	var rest := false   # nobody moved since the last tick
	var lastpos := Vector2.INF
	var lastst := ""
	var ranged := false
	var dust_cd2 := 0.0

	func nfig() -> int:
		if count < 0.5:
			return 0
		return int(ceil(count / 10.0))

	func dir() -> Vector2:
		return Vector2(cos(facing), sin(facing))

	func radius() -> float:
		return sqrt(float(max(nfig(), 1))) * float(KIND[kind]["sp"]) * 0.55 + 0.8

var map_idx := 0
var terr: Terrain
var regs: Array[Reg] = []
var rng := RandomNumberGenerator.new()

const CORPSE_STAY := 16.0
var units_of := { }
var anim_clock := 0.0
const UNIT_SCALE := 1.2
const NEAR_DIST := 32.0
const NEAR_CAP := 40
var arrow_mm: MultiMesh
var rocks: Array = []
var prop_mat: ShaderMaterial
var grass_mat: ShaderMaterial
var rings: Array = []

var cmd_pos := Vector2(-104, 14)
var cmd_target := Vector2(-104, 14)
var cmd_node: MeshInstance3D
var cmd_facing := 0.0

var hero_on := true
var hero_pos := Vector2(-92, 2)
var hero_facing := 0.0
var hero_hp := 80.0
var hero_max := 80.0
var hero_dead := false
var hero_died_at := -1.0
var hero_moving := false
var hero_fighting := false
var hero_hit_cd := 0.0
var hero_reg: Reg
const HERO_SCALE := 1.45

var catapults: Array = []
var hq_max := HQ_MAX
var hq_hp := HQ_MAX

var time_left := BATTLE_TIME
var elapsed := 0.0
var over := false
var init_counts := { }
var init_power := [588633.0, 96727.0]
var init_weight := [0.0, 0.0]

var game_mode := false
var cfg := { }
var sim_scale := 1.0
var side_mult := [4.0, 1.0]
var dealt := { "inf": 0.0, "cav": 0.0, "arch": 0.0 }
var hero_name := "Чингис хаан"
var hero_lv := 7
var enemy_name := "Алтан улс"
var en_kinds := ["inf", "heavy", "arch"]
var won := false
var timed_out := false

const BEATS := { "arch": "heavy", "heavy": "cav", "cav": "arch" }
const GSPD := { "inf": 6.5, "arch": 5.2, "cav": 10.4, "heavy": 6.0 }
const SPEED_K := 0.72
const CAT_CD := 5.0
const CAT_KEEP := 1.25
const AOE_HITS := 2.0
var hp_per := { }
var atk_per := { }
var cd_of := { }
var dmul := 0.26
var e0 := 1.0
var hero_atk := 0.0
var skills: Array = []
var skill_k := 1.0
var might_until := -1.0
var might_m := 1.0
var haste_until := -1.0
var ward_until := -1.0
var ext_done := false
var hq_push_done := false
var cat_hp := 0.0
var cat_dmg := 0.0

var sel_kind := ""
var sel_size := 0
var last_group: Array = []
var last_key := ""
var cmd_mode := false

const CONTACT := 2.4
const FRONT_K := 3.0
const ENEMY_MELEE_K := 1.12
var eng_t := 0.0

var cam_follow := ""

var demo := false
var siege := false
var siege_lv := 0
var stage := 0
var castle_h := 24.0
var wall_h := 5.0
var walls: Array = []
var ram := { }
var drop_cd := 3.0
var drops: Array = []
var ladders: Array = []
var stage_t := 0.0
var tower_dmg := 0.0
var ram_dmg := 0.0
var ram_hp := 0.0
var ram_sel := false

var castle_mat: ShaderMaterial
var door_mat: ShaderMaterial
var water_mat: ShaderMaterial
var scar_pts := PackedVector4Array()
const MOAT_IN := 6.5
const MOAT_OUT := 11.5
const BRIDGE_HW := 3.6
const RAM_RESPAWN := 25.0
const RAM_SPEED := 3.8

var cam: Camera3D
var pivot := Vector3(0, 0, 0)
var yaw := 0.0
var pitch := 0.95
var dist := 128.0
var t_pivot := Vector3(0, 0, 0)
var t_yaw := 0.0
var t_pitch := 0.95
var t_dist := 128.0
var view_idx := 0

const CAM_YAW := -PI / 2 + 0.38
const ZOOMS := [62.0, 105.0, 165.0]
var touches := { }
var touch_start := { }
var touch_time := 0.0
var multi_touch := false
var pinch_d := 0.0
var pinch_mid := Vector2.ZERO
var mouse_btn := 0
var mouse_moved := 0.0
var mouse_down_pos := Vector2.ZERO

func _rand_xf(p: Vector2, smin: float, smax: float) -> Transform3D:
	var s := rng.randf_range(smin, smax)
	return Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(p.x, terr.hv(p) - 0.15, p.y))

func _free_spot(p: Vector2, keep_out := 16.0) -> bool:
	if p.distance_to(PLAYER_HOME) < keep_out or p.distance_to(ENEMY_HOME) < keep_out:
		return false
	if siege and _cheb(p) < castle_h + 14.0:
		return false
	return terr.hv(p) > Terrain.WATER_Y + 0.5

func _track_z(x: float) -> float:
	var sk := 1.0 - smoothstep(55.0, 100.0, absf(x - (PLAYER_HOME.x + ENEMY_HOME.x) * 0.5))
	return -7.0 + (10.0 * sin(x * 0.018 + 0.7) + 4.0 * sin(x * 0.051 + 2.0)) * sk

const GRASS_CELL := 40.0

func _num(d, k: String) -> float:
	if typeof(d) == TYPE_DICTIONARY and d.has(k):
		return maxf(0.0, float(d[k]))
	return 0.0

func _make_game_units() -> void:
	var my = cfg.get("my", { })
	var en = cfg.get("en", { })
	var stt = cfg.get("st", { })
	var smy = stt.get("my", { }) if typeof(stt) == TYPE_DICTIONARY else { }
	var sen = stt.get("en", { }) if typeof(stt) == TYPE_DICTIONARY else { }
	var real := { }
	for k in ["inf", "cav", "arch"]:
		real["0:" + k] = _num(my, k)
	for k in ["inf", "heavy", "cav", "arch"]:
		real["1:" + k] = _num(en, k)
		if sen.has(k):
			real["1:" + k] = _num(sen[k], "n")
	var total := 0.0
	for k in real:
		total += real[k]
	sim_scale = clampf(total, 4000.0, 14000.0) / maxf(total, 1.0)
	var sim := func(key: String) -> float:
		var r: float = real[key]
		if r < 1.0:
			return 0.0
		return maxf(10.0, r * sim_scale)

	var pp := { "arch": Vector2(-98, -6), "inf": Vector2(-86, -24), "cav": Vector2(-84, 10) }
	for k in ["arch", "inf", "cav"]:
		var c: float = sim.call("0:" + k)
		if c > 0.0:
			_add_reg(PLAYER, k, c, pp[k], 0.0)

	if siege:
		_siege_army(sim)
	else:
		var c_inf: float = sim.call("1:inf")
		if c_inf > 0.0:
			_add_reg(ENEMY, "inf", c_inf, Vector2(-14, -34), PI)
		for k in ["heavy", "cav"]:
			var c: float = sim.call("1:" + k)
			if c <= 0.0:
				continue
			if c >= 40.0:
				_add_reg(ENEMY, k, c * 0.5, Vector2(30, -12), PI)
				_add_reg(ENEMY, k, c * 0.5, Vector2(32, 12), PI)
			else:
				_add_reg(ENEMY, k, c, Vector2(30, 0), PI)
		var c_arch: float = sim.call("1:arch")
		if c_arch > 0.0:
			_add_reg(ENEMY, "arch", c_arch, Vector2(76, -26), PI)
	en_kinds = ["inf", "cav" if real["1:cav"] > real["1:heavy"] else "heavy", "arch"]

	var mypow := maxf(1.0, float(cfg.get("mypow", 1.0)))
	var enpow := maxf(1.0, float(cfg.get("enpow", 1.0)))
	init_power = [mypow, enpow]

	var sim_n := { }
	for r: Reg in regs:
		var key := _key(r.side, r.kind)
		sim_n[key] = sim_n.get(key, 0.0) + r.count
	for key in sim_n:
		var side_d = smy if key.begins_with("0:") else sen
		var kind: String = key.split(":")[1]
		var d = side_d.get(kind, { }) if typeof(side_d) == TYPE_DICTIONARY else { }
		var n: float = maxf(sim_n[key], 1.0)
		hp_per[key] = maxf(_num(d, "hp"), 1.0) / n
		atk_per[key] = _num(d, "atk") / n
		cd_of[key] = maxf(_num(d, "cd"), 0.3) if _num(d, "cd") > 0.0 else 1.0
	dmul = float(cfg.get("dm", 0.26))
	e0 = maxf(_hp_sum(ENEMY), 1.0)
	hq_max = maxf(float(cfg.get("hq", e0 * 0.3)), 1.0)
	hq_hp = hq_max
	hero_atk = maxf(float(cfg.get("hatk", 0.0)), 0.0)
	skill_k = 1.0 + float(cfg.get("skb", 0.0)) / 100.0
	var sk = cfg.get("sk", [])
	if typeof(sk) == TYPE_ARRAY:
		for it in sk:
			if typeof(it) == TYPE_DICTIONARY and skills.size() < 2:
				skills.append({ "k": str(it.get("k", "might")), "n": str(it.get("n", "")), "cd": maxf(float(it.get("cd", 10.0)), 1.0), "m": float(it.get("m", 1.0)), "c": float(it.get("c", 4.0)) })
	var cat = cfg.get("cat", { })
	if typeof(cat) == TYPE_DICTIONARY:
		cat_hp = _num(cat, "hp")
		cat_dmg = _num(cat, "dmg")
	if siege:
		_siege_hp()
		_set_stage(1)

func _hp_sum(side: int) -> float:
	var s := 0.0
	for r: Reg in regs:
		if r.side == side and r.count > 0.0:
			s += r.count * float(hp_per.get(_key(r.side, r.kind), 1.0))
	return s

func _add_reg(side: int, kind: String, count: float, pos: Vector2, facing: float) -> Reg:
	var r := Reg.new()
	r.side = side
	r.kind = kind
	r.count = count
	r.pos = pos
	r.facing = facing
	r.target_pos = pos
	r.ranged = float(KIND[kind]["range"]) > 0.0
	var n := r.nfig()
	r.figs.resize(n)
	r.jit.resize(n)
	var sp: float = KIND[kind]["sp"]
	for j in n:
		r.jit[j] = Vector2(rng.randf_range(-0.22, 0.22), rng.randf_range(-0.22, 0.22)) * sp
	regs.append(r)
	_layout(r, 1000.0)
	return r

const KEYS := [{ "inf": "0:inf", "arch": "0:arch", "cav": "0:cav", "heavy": "0:heavy" }, { "inf": "1:inf", "arch": "1:arch", "cav": "1:cav", "heavy": "1:heavy" }]
func _key(side: int, kind: String) -> String:
	return KEYS[side][kind]

func _weight(side: int) -> float:
	if game_mode:
		return _hp_sum(side)
	var w := 0.0
	for r: Reg in regs:
		if r.side == side:
			w += r.count * float(KIND[r.kind]["atk"]) / 0.04
	return w

func _alive(side: int) -> Array:
	var out := []
	for r: Reg in regs:
		if r.side == side and r.count >= 0.5:
			out.append(r)
	return out

func _sum(side: int, kind: String) -> float:
	var s := 0.0
	for r: Reg in regs:
		if r.side == side and r.kind == kind:
			s += max(r.count, 0.0)
	return s

func _counter(a: String, b: String) -> float:
	var ac := a in ["cav", "heavy"]
	var bc := b in ["cav", "heavy"]
	if ac and b == "arch":
		return 1.5
	if a == "arch" and b == "inf":
		return 1.3
	if a == "inf" and bc:
		return 1.4
	if ac and b == "inf":
		return 0.9
	return 1.0

func _nearest_enemy(r: Reg) -> Reg:
	var best: Reg = null
	var bd := 1000000000.0
	for e: Reg in regs:
		if e.side != r.side and e.count >= 0.5:
			if siege and not _target_ok(r, e):
				continue
			var d := r.pos.distance_to(e.pos) - e.radius()
			if d < bd:
				bd = d
				best = e
	return best

func _sim(dt: float) -> void:
	for r: Reg in regs:
		r.prev = r.pos
		r.foe = null
		r.assault = false
		if r.count < 0.5:
			continue
		r.moving = false
		r.fighting = false
		r.dust_cd -= dt
		r.wound *= exp(-dt / 10.0)
		var k: Dictionary = KIND[r.kind]
		if r.target != null and (r.target.count < 0.5 or (siege and not _target_ok(r, r.target))):
			r.target = null
		var e: Reg = r.target if r.target != null else _nearest_enemy(r)
		var d := 1000000000.0
		var reach := 0.0
		var ranged := float(k["range"]) > 0.0
		if e != null:
			d = r.pos.distance_to(e.pos)
			var melee_reach := r.radius() + e.radius() + 1.2
			reach = float(k["range"]) + e.radius() + (8.0 if r.on_wall else 0.0) if ranged else melee_reach
		var goal := r.pos
		var go := false
		match r.state:
			"attack":
				if r.way_on:
					goal = r.way
					go = true
					if r.pos.distance_to(r.way) < 5.0 or (e != null and d < reach * 0.8 and r.tactic != "flank"):
						r.way_on = false
				elif e != null:
					if d > reach * 0.92:
						goal = e.pos
						go = true
				elif r.garrison:
					pass
				elif r.side == PLAYER and hq_hp > 0.0:
					goal = ENEMY_HOME
					go = r.pos.distance_to(ENEMY_HOME) > 13.0
				elif r.side == ENEMY:
					goal = PLAYER_HOME
					go = r.pos.distance_to(PLAYER_HOME) > 13.0
			"move":
				goal = r.target_pos
				go = r.pos.distance_to(goal) > 1.5
				if not go:
					r.state = "hold"
				if e != null and d <= reach and not ranged:
					go = false
			"retreat":
				goal = PLAYER_HOME + r.follow_off if r.side == PLAYER else ENEMY_HOME
				go = r.pos.distance_to(goal) > 3.0
				if not go:
					r.state = "hold"
			"follow":
				goal = cmd_pos + r.follow_off
				go = r.pos.distance_to(goal) > 3.0
			"feign":

				var home := PLAYER_HOME if r.side == PLAYER else ENEMY_HOME
				goal = r.pos + (home - r.pos).normalized() * 12.0
				go = true
				r.tac_t -= dt
				if r.tac_t <= 0.0:
					r.state = "attack"
					r.tactic = ""
					r.target = null
					r.charge_until = elapsed + 4.0
					if r.side == PLAYER:
						_toast(str(KIND[r.kind]["name"]) + " эргэж довтоллоо!")
		if go and siege:
			goal = _route(r, goal)
		if go:
			var step := goal - r.pos
			var sp := _base_speed(r) * dt
			if r.state == "feign":
				sp *= 1.15
			elif r.tactic == "shield":
				sp *= 0.6
			if terr.in_water(r.pos):
				sp *= 0.5
			if step.length() > sp:
				step = step.normalized() * sp
			r.pos += step
			if step.length() > 0.001:
				r.facing = lerp_angle(r.facing, step.angle(), min(1.0, dt * 2.2))
			r.moving = true

		if e != null and d <= reach and r.state != "retreat" and r.state != "feign" and (not siege or _can_hit(r, e)):
			if not r.moving or not ranged:
				if not ranged:
					r.foe = e
				_fight(r, e, dt, ranged)
		elif siege and r.side == PLAYER and r.state != "retreat" and r.state != "feign":
			_assault(r, dt)

		if r.side == PLAYER and r.state != "retreat" and r.pos.distance_to(ENEMY_HOME) < (18.0 if siege else 16.0) and hq_hp > 0.0 and (not siege or _inside(r.pos)):
			if game_mode:

				var key := _key(r.side, r.kind)
				var ef := clampf(_hp_sum(ENEMY) / e0, 0.0, 1.0)
				var hd: float = r.count * float(atk_per.get(key, 0.0)) * dmul / float(cd_of.get(key, 1.0)) * _buff() * (1.0 + 2.5 * (1.0 - ef)) * dt
				hq_hp -= hd
				dealt[r.kind] = dealt.get(r.kind, 0.0) + hd
			else:
				hq_hp -= r.count * 0.6 * dt
			r.fighting = true
	_separate()
	for r: Reg in regs:
		r.pos = terr.clamp_pos(r.pos)
		if siege and not r.on_wall:
			_wall_block(r)

func _buff() -> float:
	return might_m if elapsed < might_until else 1.0

func _fight_game(r: Reg, e: Reg, dt: float, ranged: bool) -> void:
	var key := _key(r.side, r.kind)
	var ek := _key(e.side, e.kind)
	var dmg: float = r.count * float(atk_per.get(key, 0.0)) * dmul / float(cd_of.get(key, 1.0)) * dt * _contact_mul(r, e, ranged)
	if BEATS.get(r.kind, "") == e.kind:
		dmg *= 1.5
	if r.side == PLAYER:
		dmg *= _buff()
	if e.side == PLAYER and elapsed < ward_until:
		dmg = 0.0
	var kills: float = dmg / float(hp_per.get(ek, 1.0))
	e.hit_acc += kills / PER_FIG * (1.0 if ranged else 2.4)
	e.struck_t = elapsed
	if r.side == PLAYER:
		dealt[r.kind] = dealt.get(r.kind, 0.0) + minf(kills, maxf(e.count, 0.0)) * float(hp_per.get(ek, 1.0))
	e.count -= kills
	if e.side == PLAYER:
		e.wound += minf(kills, maxf(e.count + kills, 0.0))
	r.fighting = true
	if not r.moving and r.pos.distance_to(e.pos) > 0.1:
		r.facing = lerp_angle(r.facing, (e.pos - r.pos).angle(), min(1.0, dt * 3.0))
	if ranged:
		r.shoot_cd -= dt
		while r.shoot_cd <= 0.0:
			r.shoot_cd += 1.0 / clamp(float(r.nfig()) / 5.0, 2.0, 14.0)
			_spawn_arrow(r, e)
	elif r.dust_cd <= 0.0:
		r.dust_cd = 1.2
		var mid := r.pos.lerp(e.pos, 0.5)
		_dust(Vector3(mid.x, terr.stand(mid) + 0.3, mid.y), Color(0.75, 0.62, 0.4), 10, 3.0)

func _fight(r: Reg, e: Reg, dt: float, ranged: bool) -> void:
	if game_mode:
		_fight_game(r, e, dt, ranged)
		return
	var k: Dictionary = KIND[r.kind]
	var eff: float = min(r.count, float(k["cap"]))
	var mult: float = side_mult[r.side] if game_mode else SIDE_MULT[r.side]
	if r.side == PLAYER and r.pos.distance_to(cmd_pos) < 26.0:
		mult *= 1.25
	var atk: float = k["atk"]
	if ranged and r.pos.distance_to(e.pos) < r.radius() + e.radius() + 2.0 and not (e.kind == "arch"):
		atk *= 0.5
	var kills := eff * atk * mult * _counter(r.kind, e.kind) / float(KIND[e.kind]["def"]) * dt * _contact_mul(r, e, ranged)
	if r.side == PLAYER:
		dealt[r.kind] = dealt.get(r.kind, 0.0) + minf(kills, maxf(e.count, 0.0))
	e.hit_acc += kills / PER_FIG * (1.0 if ranged else 2.4)
	e.struck_t = elapsed
	e.count -= kills
	r.fighting = true
	if not r.moving and r.pos.distance_to(e.pos) > 0.1:
		r.facing = lerp_angle(r.facing, (e.pos - r.pos).angle(), min(1.0, dt * 3.0))
	if ranged:
		r.shoot_cd -= dt
		while r.shoot_cd <= 0.0:
			r.shoot_cd += 1.0 / clamp(float(r.nfig()) / 5.0, 2.0, 14.0)
			_spawn_arrow(r, e)
	elif r.dust_cd <= 0.0:
		r.dust_cd = 1.2
		var mid := r.pos.lerp(e.pos, 0.5)
		_dust(Vector3(mid.x, terr.stand(mid) + 0.3, mid.y), Color(0.75, 0.62, 0.4), 10, 3.0)

func _separate() -> void:
	for i in regs.size():
		var a: Reg = regs[i]
		if a.count < 0.5 or a.on_wall:
			continue
		for j in range(i + 1, regs.size()):
			var b: Reg = regs[j]
			if b.count < 0.5 or b.on_wall:
				continue
			var min_d := (a.radius() + b.radius()) * (0.85 if a.side == b.side else 0.75)
			var dv := b.pos - a.pos
			var dd := dv.length()
			if dd < min_d:
				var push := (dv / maxf(dd, 0.01)) * (min_d - dd) * 0.5
				if dd < 0.01:
					push = Vector2(0, 0.5)
				a.pos -= push
				b.pos += push

func _base_speed(r: Reg) -> float:
	var sp := float(KIND[r.kind]["speed"])
	if game_mode:
		sp = float(GSPD.get(r.kind, 6.5))
		if r.side == PLAYER and elapsed < haste_until:
			sp *= 1.4
	return sp * SPEED_K

func _step_fig(a: Vector2, b: Vector2, step: float) -> Vector2:
	var d := a.distance_to(b)
	if d < 0.3:
		return a
	if d > 4.0:
		step *= 1.6
	return a.move_toward(b, step)

func _stunned(r: Reg, j: int) -> bool:
	var a := r.fanim[j]
	if a != Units.ANIM_HIT and a != Units.ANIM_KNOCK:
		return false
	return anim_clock - r.ft0[j] < float(units_of[r.kind].durs[a]) * (0.55 if a == Units.ANIM_HIT else 0.9)

func _busy(r: Reg, j: int) -> bool:
	var a := r.fanim[j]
	return a != 255 and anim_clock - r.ft0[j] < float(units_of[r.kind].durs[a])

func _play(r: Reg, j: int, anim: int) -> void:
	r.fanim[j] = anim
	r.ft0[j] = anim_clock

func _fig_actions(r: Reg) -> void:
	var n := r.figs.size()
	if r.count < 0.5 or n == 0 or r.fanim.size() != n:
		r.hit_acc = 0.0
		return
	var ranged := r.ranged
	var u: Units = units_of[r.kind]
	var foot := r.kind == "inf" or r.kind == "arch"

	r.hit_acc = minf(r.hit_acc, 6.0)
	while r.hit_acc >= 1.0:
		r.hit_acc -= 1.0
		var j := -1
		for tries in 8:
			var c := rng.randi_range(0, n - 1)
			if (r.n_eng == 0 or r.eng[c] == 1) and not _busy(r, c):
				j = c
				break
		if j < 0:
			continue
		if r.kind == "inf" and rng.randf() < 0.3:
			_play(r, j, Units.ANIM_BLOCK)
			r.fnext[j] = anim_clock + u.durs[Units.ANIM_BLOCK] + 0.2
			continue
		_play(r, j, Units.ANIM_HIT)
		r.fnext[j] = anim_clock + u.durs[Units.ANIM_HIT] + rng.randf_range(0.1, 0.5)
		var away := Vector2.from_angle(r.fth[j] + PI)
		r.fpush[j] = away * (2.2 if foot else 1.2)
	if ranged or not r.fighting:
		return

	for j in n:
		if r.eng[j] != 1 or anim_clock < r.fnext[j] or _busy(r, j):
			continue
		var roll := rng.randf()
		var a: int
		if r.kind == "inf" and roll < 0.14:
			a = Units.ANIM_BLOCK
		elif roll < 0.5:
			a = Units.ANIM_ATTACK
		elif roll < 0.78:
			a = Units.ANIM_ATTACK2
		else:
			a = Units.ANIM_ATTACK3
		_play(r, j, a)
		r.fnext[j] = anim_clock + u.durs[a] + rng.randf_range(0.15, 0.9)

var coll_t := 0.0

func _collide_figs(dt: float) -> void:
	coll_t += dt
	if coll_t < 0.065:
		return
	coll_t = 0.0
	var mine: Array[Reg] = []
	var theirs: Array[Reg] = []
	for r: Reg in regs:
		if r.near and r.count >= 0.5 and not r.on_wall and r.fanim.size() == r.figs.size() and r.figs.size() > 0:
			if r.side == PLAYER:
				mine.append(r)
			else:
				theirs.append(r)
	if mine.is_empty() or theirs.is_empty():
		return
	var g := { }
	for li in theirs.size():
		var figs := theirs[li].figs
		for j in figs.size():
			var p := figs[j]
			var c := Vector2i(floori(p.x * 0.5), floori(p.y * 0.5))
			if g.has(c):
				g[c].append(li * 8192 + j)
			else:
				g[c] = PackedInt32Array([li * 8192 + j])
	for a: Reg in mine:
		var acav := a.kind == "cav" or a.kind == "heavy"
		var afigs := a.figs
		for j in afigs.size():
			var p := afigs[j]
			var p0 := p
			var cx := floori(p.x * 0.5)
			var cy := floori(p.y * 0.5)
			for dx in 3:
				for dy in 3:
					var cell := Vector2i(cx + dx - 1, cy + dy - 1)
					if not g.has(cell):
						continue
					for kb in g[cell]:
						var b: Reg = theirs[int(kb) / 8192]
						var jb: int = int(kb) % 8192
						var q := b.figs[jb]
						var bcav := b.kind == "cav" or b.kind == "heavy"
						var md := 1.8 if (acav or bcav) else 1.05
						var dv := q - p
						var d2 := dv.length_squared()
						if d2 >= md * md:
							continue
						var d := sqrt(d2)
						var nv := dv / d if d > 0.001 else Vector2.from_angle(float(j % 7))
						var over_d := md - d

						var wa := 0.5
						if acav != bcav:
							wa = 0.2 if acav else 0.8
						p -= nv * over_d * wa
						b.figs[jb] = _fig_wall(q, q + nv * over_d * (1.0 - wa))
						if acav != bcav:
							if acav:
								_charge_knock(a, j, b, jb)
							else:
								_charge_knock(b, jb, a, j)
			if p != p0:
				afigs[j] = _fig_wall(p0, p)

func _charge_knock(c: Reg, jc: int, f: Reg, jf: int) -> void:
	if not (c.moving or c.fmov[jc] == 1):
		return
	if f.fanim[jf] == Units.ANIM_KNOCK and anim_clock - f.ft0[jf] < 3.0:
		return
	_play(f, jf, Units.ANIM_KNOCK)
	f.fnext[jf] = anim_clock + units_of[f.kind].durs[Units.ANIM_KNOCK] + 0.3
	var dirv := Vector2.from_angle(c.fth[jc])
	var side := (f.figs[jf] - c.figs[jc]).normalized()
	f.fpush[jf] = (dirv * 0.7 + side * 0.5).normalized() * 6.5
	f.fth[jf] = (c.figs[jc] - f.figs[jf]).angle()
	if c.kind == "cav" or c.kind == "heavy":
		if not _busy(c, jc) and rng.randf() < 0.5:
			_play(c, jc, Units.ATTACKS[rng.randi_range(0, 2)])

func _wake_enemy() -> void:
	var woke: Array[Reg] = []
	for r: Reg in regs:
		if r.side != ENEMY or r.count < 0.5:
			continue
		if r.last_n < 0.0:
			r.last_n = r.count

		var hurt := elapsed - r.struck_t < 0.6 or r.count < r.last_n * 0.85
		if r.state != "hold" or r.garrison or r.on_wall:
			continue
		var wake := hurt
		if not wake:
			for p: Reg in regs:
				if p.side == PLAYER and p.count >= 0.5 and r.pos.distance_to(p.pos) - r.radius() - p.radius() < 26.0:
					wake = true
					break
		if wake:
			woke.append(r)

	if not woke.is_empty():
		for o: Reg in regs:
			if o.side == ENEMY and o.count >= 0.5 and o.state == "hold" and not o.garrison and not o.on_wall:
				o.state = "attack"

func _update_commander(dt: float) -> void:
	var dv := cmd_target - cmd_pos
	if dv.length() > 0.5:
		var st := dv.normalized() * minf(dv.length(), 10.0 * dt)
		cmd_pos += st
		cmd_facing = lerp_angle(cmd_facing, st.angle(), min(1.0, dt * 5.0))
	cmd_target = terr.clamp_pos(cmd_target)
	cmd_node.position = Vector3(cmd_pos.x, terr.stand(cmd_pos), cmd_pos.y)
	var f := Vector2(cos(cmd_facing), sin(cmd_facing))
	cmd_node.rotation.y = atan2(f.x, f.y)

func _siege_engine_hurt(p: Vector2, dt: float) -> float:
	var hurt := 0.0
	for e: Reg in regs:
		if e.side != ENEMY or e.count < 0.5:
			continue
		if siege and stage == 1 and (e.garrison or e.on_wall):
			continue
		var key := _key(e.side, e.kind)
		var d := p.distance_to(e.pos) - e.radius()
		if float(KIND[e.kind]["range"]) > 0.0:
			if d < float(KIND[e.kind]["range"]) and not e.fighting:
				hurt += e.count * float(atk_per.get(key, 0.0)) * dmul / float(cd_of.get(key, 1.0)) * dt * 0.06
		elif d < 5.0:
			hurt += e.count * float(atk_per.get(key, 0.0)) * dmul / float(cd_of.get(key, 1.0)) * dt * 0.5
	return hurt

func _update_catapults(dt: float) -> void:
	for c in catapults:
		var arm: MeshInstance3D = c["arm"]
		if c["swing"] > 0.0:
			c["swing"] -= dt
			arm.rotation.x = lerpf(arm.rotation.x, 5.68, minf(1.0, dt * 14.0))
		else:
			arm.rotation.x = lerpf(arm.rotation.x, 2.4, minf(1.0, dt * 1.5))
		if over:
			continue
		if game_mode and c["hp"] > 0.0:
			c["hp"] -= _siege_engine_hurt(c["pos"], dt)
		c["cd"] -= dt
		if c["cd"] > 0.0 and not (game_mode and c["hp"] <= 0.0):
			continue
		var p: Vector2 = c["pos"]
		var best: Reg = null
		var bd := 1000000000.0 if game_mode else 75.0
		var danger := false
		var wseg_t := { }
		for e: Reg in regs:
			if e.side == ENEMY and e.count >= 0.5:
				var d := p.distance_to(e.pos) - e.radius()
				if siege and stage == 1 and (e.garrison or e.on_wall) and d >= 5.0:
					continue
				if d < 5.0:
					danger = true
				if d < bd:
					bd = d
					best = e
		if game_mode:
			if c["hp"] <= 0.0:
				if not c.get("broken", false):
					c["broken"] = true
					_toast("Катапульт эвдэрлээ!")
					var nb: Node3D = c["node"]
					nb.rotation.z = 0.5
					nb.position.y -= 0.6
					_dust(nb.position + Vector3(0, 1, 0), Color(0.35, 0.3, 0.25), 20, 5.0)
				continue
			if best == null and wseg_t.is_empty():
				c["cd"] = 1.0
				continue
			c["cd"] = CAT_CD
		elif best == null or danger:
			c["cd"] = 1.0
			continue
		else:
			c["cd"] = CAT_CD
		c["swing"] = 0.5
		var node: Node3D = c["node"]
		var tgt: Vector2
		var ty := 0.3
		if not wseg_t.is_empty():
			tgt = wseg_t["mid"] + wseg_t["n"] * 1.4 + wseg_t["t"] * rng.randf_range(-4.0, 4.0)
			ty = wall_h * 0.6
		else:
			tgt = best.pos + Vector2(rng.randf_range(-3, 3), rng.randf_range(-3, 3))
		node.rotation.y = lerp_angle(node.rotation.y, atan2(tgt.x - p.x, tgt.y - p.y), 1.0)
		var mi := _stone_node()
		rocks.append({ "node": mi, "from": Vector3(p.x, terr.hv(p) + 4.0, p.y), "to": Vector3(tgt.x, terr.stand(tgt) + ty, tgt.y), "t": 0.0, "dur": 1.7, "seg": wseg_t })

func _check_end() -> void:
	if game_mode:
		_check_end_game()
		return
	var my := _alive(PLAYER).size()
	var en := _alive(ENEMY).size()
	if en == 0 or hq_hp <= 0.0:
		_finish(true, "Дайсны ШТАБ унав!" if hq_hp <= 0.0 else "Дайсны цэрэг бүгд ялагдлаа!")
	elif my == 0:
		_finish(false, "Манай цэрэг бүгд унав.")
	elif time_left <= 0.0:
		var mine := _weight(PLAYER) / maxf(init_weight[0], 1.0)
		var theirs := _weight(ENEMY) / maxf(init_weight[1], 1.0)
		_finish(mine > theirs, "Хугацаа дууслаа.")

func _check_end_game() -> void:
	for r: Reg in regs:
		if r.count < 0.5:
			r.count = 0.0
	if hq_hp <= 0.0:
		hq_hp = 0.0
		_finish(true, "Дайсны ШТАБ унав!")
		return
	if _alive(PLAYER).size() == 0:
		_finish(false, "Манай цэрэг бүгд унав.")
		return
	var ef := _hp_sum(ENEMY) / e0
	if ef < 0.05 and not ext_done:
		ext_done = true
		time_left += 60.0
		_toast("Дайсан бараг дууслаа · +1 минут")
	if _alive(ENEMY).size() == 0 and not hq_push_done:
		hq_push_done = true
		charge_all()
		_toast("Дайсны цэрэг дууслаа · ШТАБ руу!")
	if time_left <= 0.0:
		_finish(false, "Хугацаа дууслаа.")

func _selected(split: bool) -> Array:
	var key := sel_kind + "|" + str(sel_size)
	if key == last_key:
		var still := []
		for r: Reg in last_group:
			if r.count >= 0.5:
				still.append(r)
		if still.size() > 0:
			return still
	var kinds := [sel_kind] if sel_kind != "" else ["arch", "cav", "inf"]
	var out := []
	for k in kinds:
		var rs := []
		var total := 0.0
		for r: Reg in regs:
			if r.side == PLAYER and r.kind == k and r.count >= 0.5:
				rs.append(r)
				total += r.count
		if rs.is_empty():
			continue
		if sel_size == 0 or total <= sel_size:
			out.append_array(rs)
			continue
		rs.sort_custom(func(a, b): return a.count > b.count)
		var big: Reg = rs[0]
		if big.count <= sel_size + 0.5 or not split:
			out.append(big)
		else:
			out.append(_split(big, float(sel_size)))
	last_key = key
	last_group = out
	return out

func _split(big: Reg, n: float) -> Reg:
	var r := Reg.new()
	r.side = big.side
	r.kind = big.kind
	r.count = n
	r.facing = big.facing
	r.state = big.state
	r.ranged = big.ranged
	var take := r.nfig()
	big.count -= n
	var figs := big.figs
	var keep := big.nfig()
	r.figs = figs.slice(keep)
	big.figs = figs.slice(0, keep)
	var sum := Vector2.ZERO
	for p in r.figs:
		sum += p
	r.pos = sum / max(1, r.figs.size())
	r.target_pos = r.pos
	r.jit.resize(take)
	var sp: float = KIND[r.kind]["sp"]
	for j in take:
		r.jit[j] = Vector2(rng.randf_range(-0.22, 0.22), rng.randf_range(-0.22, 0.22)) * sp
	regs.append(r)
	return r

func order(state: String) -> void:
	if over:
		return
	if ram_sel:
		_ram_order(state)
		return
	var g := _selected(true)
	var i := 0
	for r: Reg in g:
		r.state = state
		r.target = null
		r.tactic = ""
		r.way_on = false
		if state == "follow":
			r.follow_off = Vector2(-10.0 - (i % 3) * 9.0, ((i / 3) - 0.5) * 12.0 + (i % 3 - 1) * 10.0)
		if state == "retreat":
			r.follow_off = Vector2(rng.randf_range(4, 14), rng.randf_range(-14, 14))
		i += 1
	var names := { "follow": "Дага", "hold": "Зогс", "attack": "Дайр!", "retreat": "Ухар" }
	_toast(_sel_name() + " — " + names[state])

func charge_all() -> void:
	if over:
		return
	for r: Reg in regs:
		if r.side == PLAYER:
			r.state = "attack"
			r.target = null
	_toast("Бүх цэрэг — ДАЙР!")

func _sel_name() -> String:
	var k := "Бүх цэрэг" if sel_kind == "" else str(KIND[sel_kind]["name"])
	var s := { 0: "бүгд", 10: "арван", 100: "зуут", 1000: "мянгат" }
	return k + " (" + s[sel_size] + ")"

func tap(o: Vector3, d: Vector3) -> void:
	if over:
		return
	var hv = terr.ray_hit(o, d)
	if hv == null:
		return
	var hit3: Vector3 = hv
	var hit := terr.clamp_pos(Vector2(hit3.x, hit3.z))
	if ram_sel and not ram.is_empty() and ram["alive"]:
		if siege and not walls[1]["broken"] and hit.distance_to(walls[1]["mid"]) < 14.0:
			ram["mode"] = "attack"
			_toast("Хуц — хаалга руу дайр!")
		else:
			ram["mode"] = "move"
			ram["tgt"] = hit
			_toast("Хуц хөдөллөө")
		_flash(hit, Color(0.55, 0.8, 1.0))
		return
	if cmd_mode:
		cmd_mode = false
		cmd_target = hit
		_flash(hit, Color(1.0, 0.85, 0.3))
		_toast("Цуглах туг шилжлээ")
		return
	var foe: Reg = null
	for e: Reg in regs:
		if e.side == ENEMY and e.count >= 0.5 and hit.distance_to(e.pos) < e.radius() + 3.0:
			foe = e
	var g := _selected(true)
	for r: Reg in g:
		r.way_on = false
		if r.tactic != "wedge":
			r.tactic = ""
		if foe != null:
			r.state = "attack"
			r.target = foe
		else:
			r.state = "move"
			r.target = null
	if foe == null:

		var n := g.size()
		var cen := Vector2.ZERO
		for r: Reg in g:
			cen += r.pos
		cen /= maxf(1.0, float(n))
		var fwd := (hit - cen).normalized() if hit.distance_to(cen) > 1.0 else Vector2(1, 0)
		var side := Vector2(-fwd.y, fwd.x)

		var row_of := { "cav": 1.0, "heavy": 1.0, "inf": 0.0, "arch": -1.0 }
		for idx in n:
			var r: Reg = g[idx]
			var lane := float(idx) - (n - 1) * 0.5
			var depth: float = row_of.get(r.kind, 0.0) if n > 1 else 0.0
			r.target_pos = terr.clamp_pos(hit + side * lane * 12.0 + fwd * depth * 10.0)
		_flash(hit, Color(1.0, 0.85, 0.3))
		_toast(_sel_name() + " — тийш яв")
	else:
		_flash(foe.pos, Color(1.0, 0.25, 0.2))
		_toast(_sel_name() + " — довтол!")

func _update_camera(dt: float) -> void:
	var k := minf(1.0, dt * 8.0)
	if cam_follow != "":
		var c := Vector2.ZERO
		var w := 0.0
		for r: Reg in regs:
			if r.side == PLAYER and r.kind == cam_follow and r.count >= 0.5:
				c += r.pos * r.count
				w += r.count
		if w > 0.0:
			c /= w
			var kf := minf(1.0, dt * 2.5)
			t_pivot.x = lerpf(t_pivot.x, c.x, kf)
			t_pivot.z = lerpf(t_pivot.z, c.y, kf)
		else:
			cam_follow = ""
	t_pivot.y = maxf(terr.h(t_pivot.x, t_pivot.z), Terrain.WATER_Y)
	t_yaw = CAM_YAW
	t_pitch = _cam_pitch(t_dist)
	pivot = pivot.lerp(t_pivot, k)
	yaw = lerp_angle(yaw, t_yaw, k)
	pitch = lerp(pitch, t_pitch, k)
	dist = lerp(dist, t_dist, k)
	_apply_camera()

func _cam_pitch(d: float) -> float:
	return lerpf(0.66, 1.0, clampf((d - 28.0) / 150.0, 0.0, 1.0))

func zoom(f: float) -> void:
	t_dist = clamp(t_dist * f, 28.0, 200.0)

func pan(rel: Vector2) -> void:
	var right := Vector3(cos(t_yaw), 0, -sin(t_yaw))
	var fwd := Vector3(-sin(t_yaw), 0, -cos(t_yaw))
	var s := t_dist * 0.0022
	cam_follow = ""
	t_pivot += (-right * rel.x + fwd * rel.y) * s
	t_pivot.x = clamp(t_pivot.x, -140.0, 140.0)
	t_pivot.z = clamp(t_pivot.z, -90.0, 90.0)

func pick_kind(k: String) -> void:
	ram_sel = false
	sel_kind = "" if sel_kind == k else k
	last_key = ""
	cam_follow = sel_kind
	if cam_follow != "" and _sum(PLAYER, k) >= 0.5:
		t_dist = clampf(t_dist, 40.0, 80.0)
		_toast("Сонгосон: " + _sel_name() + " · камер дагана (хуруугаар зөөвөл зогсоно)")
	else:
		cam_follow = ""
		_toast("Сонгосон: " + _sel_name())

func pick_size(n: int) -> void:
	sel_size = n
	ram_sel = false
	if n == 0:
		cam_follow = ""
	last_key = ""
	if n == 0:
		sel_kind = ""
		_toast("Бүх цэрэг сонгогдлоо · газар дээр дарж илгээ")
		return
	_toast("Сонгосон: " + _sel_name())

func recall() -> void:
	if over:
		return
	var i := 0
	for r: Reg in regs:
		if r.side != PLAYER or r.count < 0.5:
			continue
		r.state = "follow"
		r.target = null
		r.tactic = ""
		r.way_on = false
		var a := PI + (float(i) - 1.0) * 0.9
		var rad := 14.0 + 7.0 * float(i / 3)
		r.follow_off = Vector2(cos(a), sin(a)) * rad
		i += 1
	if not ram.is_empty() and ram["alive"]:
		ram["mode"] = "follow"
	_flash(cmd_pos, Color(0.4, 0.7, 1.0))
	_toast("Бүх цэрэг туг руу цугларч байна!")

func cast(i: int) -> void:
	if over or i >= skills.size():
		return
	var sk: Dictionary = skills[i]
	if sk["c"] > 0.0:
		_toast("Чадвар бэлэн биш")
		return
	var mine := _alive(PLAYER)
	var foes := _alive(ENEMY)
	if mine.is_empty():
		return
	var k: float = skill_k * float(sk["m"])
	var kind: String = sk["k"]
	match kind:
		"might":
			might_m = 1.0 + 0.3 * k
			might_until = elapsed + 8.0
		"haste":
			haste_until = elapsed + 8.0
		"heal":

			for r: Reg in mine:
				var add := minf(r.wound, r.count * 0.2 * k)
				add = minf(add, maxf(float(r.jit.size()) * PER_FIG - r.count, 0.0))
				r.count += add
				r.wound -= add
		"ward":
			ward_until = elapsed + 2.5 + minf(1.0, 0.3 * k)
		"volley", "charge":
			if foes.is_empty():
				return
			var front: Reg = mine[0]
			for r: Reg in mine:
				if r.pos.x > front.pos.x:
					front = r
			var tg: Array = []
			if kind == "volley":
				foes.sort_custom(func(a, b): return a.pos.distance_to(front.pos) < b.pos.distance_to(front.pos))
				tg = foes.slice(0, 3)
			else:
				var big: Reg = foes[0]
				for e: Reg in foes:
					if e.count * float(hp_per.get(_key(e.side, e.kind), 1.0)) > big.count * float(hp_per.get(_key(big.side, big.kind), 1.0)):
						big = e
				tg = [big]
			var m := 2.2 if kind == "volley" else 3.5
			for e: Reg in tg:
				var dmg := hero_atk * m * k * AOE_HITS
				e.count -= dmg / float(hp_per.get(_key(e.side, e.kind), 1.0))
				_flash(e.pos, Color(1.0, 0.6, 0.2))
				if kind == "volley":
					for j in 6:
						_spawn_arrow(front, e)
	sk["c"] = sk["cd"]
	_flash(cmd_pos, Color(1.0, 0.85, 0.3))
	_toast(hero_name + ": " + str(sk["n"]))

func real(n: float) -> float:
	return ceil(maxf(n, 0.0) / sim_scale) if game_mode else ceil(maxf(n, 0.0))

func fmt(n: float) -> String:
	var s := str(int(max(n, 0.0)))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

func _contact_mul(r: Reg, e: Reg, ranged: bool) -> float:
	var m := 1.0
	if not ranged and not e.on_wall:
		var nf := maxf(1.0, float(r.figs.size()))
		m = minf(1.0, float(r.n_eng) / nf * FRONT_K) * r.flank_m
	if r.side == ENEMY and not ranged:
		m *= ENEMY_MELEE_K
	if elapsed < r.charge_until:
		m *= 1.4
	if elapsed < e.lured_until:
		m *= 1.35
	if e.tactic == "shield":
		m *= 0.5 if ranged else 0.65
	if r.tactic == "shield":
		m *= 0.85
	return m

func _update_engagement() -> void:
	var grid := [{ }, { }]
	for r: Reg in regs:
		if r.count < 0.5 or r.on_wall:
			continue
		var g: Dictionary = grid[r.side]
		for p in r.figs:
			var c := Vector2i(int(floor(p.x / 3.0)), int(floor(p.y / 3.0)))
			if g.has(c):
				g[c].append(p)
			else:
				g[c] = [p]
	var c2 := CONTACT * CONTACT
	var c2h := (CONTACT + 0.8) * (CONTACT + 0.8)
	for r: Reg in regs:
		var n := r.figs.size()
		var was := r.eng.duplicate()
		r.eng.resize(n)
		r.ftgt.resize(n)
		r.n_eng = 0
		r.fhold = false
		if r.count < 0.5 or n == 0:
			continue
		var ranged := r.ranged
		if r.on_wall or (ranged and not r.fighting):
			r.eng.fill(0)
			continue
		var og: Dictionary = grid[1 - r.side]
		var e: Reg = r.foe
		var ef := e.dir() if e != null else Vector2.ZERO
		var wsum := 0.0
		for j in n:
			var p := r.figs[j]
			var hit := false
			var lim := c2h if (j < was.size() and was[j] == 1) else c2
			if r.assault and absf(_cheb(p) - castle_h) < 3.4:
				hit = true
			else:
				var cx := int(floor(p.x / 3.0))
				var cy := int(floor(p.y / 3.0))
				for dx in 3:
					for dy in 3:
						var cell := Vector2i(cx + dx - 1, cy + dy - 1)
						if og.has(cell):
							for q in og[cell]:
								if p.distance_squared_to(q) < lim:
									hit = true
									break
						if hit:
							break
					if hit:
						break
			r.eng[j] = 1 if hit else 0
			if hit:
				r.n_eng += 1
				if e != null:
					var dd := (p - e.pos).normalized().dot(ef)
					wsum += 1.3 if dd < -0.35 else (1.15 if dd < 0.35 else 1.0)
		r.flank_m = wsum / float(r.n_eng) if (r.n_eng > 0 and e != null and wsum > 0.0) else 1.0

		if r.n_eng > 0 and not r.was_eng and r.tactic == "wedge":
			r.charge_until = elapsed + 4.0
		r.was_eng = r.n_eng > 0

func _fig_at(k: int) -> Vector2:
	var ri := k / 8192
	if ri < 0 or ri >= regs.size():
		return Vector2(INF, INF)
	var r: Reg = regs[ri]
	var j := k % 8192
	if r.count < 0.5 or j >= r.figs.size():
		return Vector2(INF, INF)
	return r.figs[j]

func _plan_duels() -> void:
	for r: Reg in regs:
		r.near = false
	for i in regs.size():
		var a: Reg = regs[i]
		if a.count < 0.5 or a.on_wall:
			continue
		for j in range(i + 1, regs.size()):
			var b: Reg = regs[j]
			if b.side == a.side or b.count < 0.5 or b.on_wall:
				continue
			if a.pos.distance_to(b.pos) - a.radius() - b.radius() < 12.0:
				a.near = true
				b.near = true
	var grid := [{ }, { }]
	for ri in regs.size():
		var r: Reg = regs[ri]
		if not r.near or r.count < 0.5:
			continue
		_fit_figs(r)
		var g: Dictionary = grid[r.side]
		for j in r.figs.size():
			var p := r.figs[j]
			var c := Vector2i(floori(p.x / 3.0), floori(p.y / 3.0))
			if g.has(c):
				g[c].append(ri * 8192 + j)
			else:
				g[c] = PackedInt32Array([ri * 8192 + j])
	var claims := { }
	var by := { }
	var duelers: Array[int] = []
	for ri in regs.size():
		var r: Reg = regs[ri]
		var n := r.figs.size()
		if r.fkey.size() != n:
			continue
		var ranged := r.ranged
		var duel := not ranged and r.near and not r.assault and r.count >= 0.5 and r.state != "retreat" and r.state != "feign" and ((r.fighting and r.foe != null) or r.state == "attack")

		if siege and r.foe != null and not _can_hit(r, r.foe):
			duel = false
		if not duel:
			r.fkey.fill(-1)
			continue
		duelers.append(ri)

		for j in n:
			var k := r.fkey[j]
			if k < 0:
				continue
			var q := _fig_at(k)
			if q.x == INF or q.distance_to(r.fface[j]) > 4.0 or int(claims.get(k, 0)) >= 2:
				r.fkey[j] = -1
				continue
			claims[k] = int(claims.get(k, 0)) + 1
			if not by.has(k):
				by[k] = ri * 8192 + j
	for ri in duelers:
		var r: Reg = regs[ri]
		var n := r.figs.size()
		var e: Reg = r.foe if r.foe != null else _nearest_enemy(r)
		var ei := regs.find(e) if e != null else -1
		var og: Dictionary = grid[1 - r.side]
		var rcav := r.kind == "cav" or r.kind == "heavy"
		var cap := 1 if (r.tactic == "encircle" or r.tactic == "flank") else 2
		for j in n:
			var p := r.figs[j]
			var me := ri * 8192 + j
			var best := r.fkey[j]
			var kept := best >= 0
			if best < 0 and by.has(me):

				var k0: int = by[me]
				var q0 := _fig_at(k0)
				if q0.x != INF and p.distance_to(q0) < 9.0 and int(claims.get(k0, 0)) < 2:
					best = k0
			if best < 0:
				var bs := 1000000000.0
				var cx := floori(p.x / 3.0)
				var cy := floori(p.y / 3.0)
				for dx in 5:
					for dy in 5:
						var cell := Vector2i(cx + dx - 2, cy + dy - 2)
						if not og.has(cell):
							continue
						for k in og[cell]:
							var c := int(claims.get(k, 0))
							if c >= cap:
								continue
							var sc := p.distance_to(_fig_at(k)) + float(c) * 2.5
							if sc < bs:
								bs = sc
								best = k
			if best < 0 and ei >= 0 and e.figs.size() > 0:

				var bs2 := 1000000000.0
				for t in 10:
					var k := ei * 8192 + rng.randi_range(0, e.figs.size() - 1)
					var c := int(claims.get(k, 0))
					if c >= 2:
						continue
					var sc := p.distance_to(_fig_at(k)) + float(c) * 6.0
					if sc < bs2:
						bs2 = sc
						best = k
			if best < 0:
				r.fkey[j] = -1
				r.ftgt[j] = p
				continue
			var second := int(claims.get(best, 0)) >= (1 if not kept else 2)
			if not kept:
				claims[best] = int(claims.get(best, 0)) + 1
				if not by.has(best):
					by[best] = me
			r.fkey[j] = best
			var q := _fig_at(best)
			var qr: Reg = regs[best / 8192]
			var dd := 2.3 if (rcav or qr.kind == "cav" or qr.kind == "heavy") else 1.35
			var dv := p - q
			if dv.length() < 0.05:
				dv = r.pos - q
			if dv.length() < 0.05:
				dv = Vector2.from_angle(r.fph[j] * TAU)
			dv = dv.normalized()
			if second:
				dv = dv.rotated(0.75 if (j % 2 == 0) else -0.75)
			r.ftgt[j] = terr.clamp_pos(q + dv * dd)
			r.fface[j] = q
		r.fhold = true

func _plan_flank(r: Reg, e: Reg) -> void:
	var n := r.figs.size()
	var a0 := (r.pos - e.pos).angle()
	var r0 := e.radius() + 0.9
	var sp: float = KIND[r.kind]["sp"]
	var maxa := PI if r.tactic == "encircle" else PI * 0.8
	var front := clampf(r.radius() / maxf(r0, 1.0) * 0.6, 0.2, 0.8)
	var sides := [[], []]
	for j in n:
		if r.eng[j] == 1:
			r.ftgt[j] = r.figs[j]
			continue
		var off := wrapf((r.figs[j] - e.pos).angle() - a0, -PI, PI)
		sides[0 if off < 0.0 else 1].append(Vector2(absf(off), float(j)))
	for si in 2:
		var arr: Array = sides[si]
		arr.sort_custom(func(x, y): return x.x < y.x)
		var sgn := -1.0 if si == 0 else 1.0
		var ring := 0
		var k := 0
		for it: Vector2 in arr:
			var rr := r0 + ring * sp * 1.05
			var a := front + (k + 0.5) * sp / rr
			if a > maxa:
				ring += 1
				k = 0
				rr = r0 + ring * sp * 1.05
				a = front + 0.5 * sp / rr
			var ang := a0 + sgn * a
			r.ftgt[int(it.y)] = terr.clamp_pos(e.pos + Vector2(cos(ang), sin(ang)) * rr)
			k += 1
	r.fhold = true

func tactic(t: String) -> void:
	if over:
		return
	var g := _selected(true)
	if g.is_empty():
		_toast("Сонгосон цэрэг алга")
		return
	var cen := Vector2.ZERO
	for r: Reg in g:
		cen += r.pos
	cen /= float(g.size())
	var foe: Reg = null
	var bd := 1000000000.0
	for e: Reg in regs:
		if e.side == ENEMY and e.count >= 0.5 and (not siege or _target_ok(g[0], e)):
			var d := cen.distance_to(e.pos)
			if d < bd:
				bd = d
				foe = e
	var n := g.size()
	var i := 0
	for r: Reg in g:
		r.tactic = ""
		r.way_on = false
		match t:
			"encircle":
				r.tactic = "encircle"
				r.state = "attack"
				if foe != null:
					r.target = foe
					var a0 := (cen - foe.pos).angle()
					var a := a0 + (lerpf(-2.4, 2.4, float(i) / float(n - 1)) if n > 1 else 0.0)
					r.way = terr.clamp_pos(foe.pos + Vector2(cos(a), sin(a)) * (foe.radius() + r.radius() + 7.0))
					r.way_on = true
			"flank":
				r.tactic = "flank"
				r.state = "attack"
				if foe != null:
					r.target = foe
					var fwd := (foe.pos - cen).normalized()
					var side := Vector2(-fwd.y, fwd.x) * (1.0 if i % 2 == 0 else -1.0)
					r.way = terr.clamp_pos(foe.pos + side * (foe.radius() + r.radius() + 22.0) + fwd * (foe.radius() * 0.5 + 4.0))
					r.way_on = true
			"feign":
				r.tactic = "feign"
				r.state = "feign"
				r.tac_t = 5.0
				r.target = null
				for e: Reg in regs:
					if e.side != r.side and e.count >= 0.5 and not e.on_wall and not e.garrison and e.pos.distance_to(r.pos) < r.radius() + e.radius() + 40.0:
						e.state = "attack"
						e.target = r
						e.lured_until = elapsed + 10.0
			"wedge":
				r.tactic = "wedge"
				r.state = "attack"
				r.target = foe
				r.was_eng = false
			"shield":
				r.tactic = "shield"
				r.state = "hold"
				r.target = null
		i += 1
	var msg := {
		"encircle": "Бүслэх: дайсныг олон талаас хүрээлнэ",
		"flank": "Жигүүр: хажуугаар тойроод ар талаас нь цохино",
		"feign": "Хуурамч ухралт: зугтаж байгаа мэт ухраад эргэж цохино",
		"wedge": "Шаантаг: гурвалжин жагсаалаар нэвт цохино",
		"shield": "Хамгаалалт: нягт жагсаал, хохирол бага авна",
	}
	_toast(_sel_name() + " — " + str(msg[t]))
	if foe != null and t in ["encircle", "flank", "wedge"]:
		_flash(foe.pos, Color(1.0, 0.25, 0.2))

func _cheb(p: Vector2) -> float:
	return maxf(absf(p.x - ENEMY_HOME.x), absf(p.y - ENEMY_HOME.y))

func _inside(p: Vector2) -> bool:
	return siege and _cheb(p) < castle_h

func _seg_at(p: Vector2) -> Dictionary:
	if walls.is_empty():
		return { }
	var d := p - ENEMY_HOME
	var side := 0
	var along := 0.0
	if absf(d.x) >= absf(d.y):
		side = 3 if d.x > 0.0 else 0
		along = d.y
	else:
		side = 2 if d.y > 0.0 else 1
		along = d.x
	var i := clampi(int(floor((along + castle_h) / (castle_h * 2.0 / 3.0))), 0, 2)
	return walls[side * 3 + i]

func _passable(seg: Dictionary, p: Vector2) -> bool:
	if seg.is_empty() or not seg["broken"]:
		return false
	var mid: Vector2 = seg["mid"]
	var t: Vector2 = seg["t"]
	var half := 4.2 if seg["gate"] else castle_h / 3.0
	return absf((p - mid).dot(t)) < half

func _any_breach() -> bool:
	for w in walls:
		if w["broken"]:
			return true
	return false

func _wall_block(r: Reg) -> void:
	if r.climbed:
		return
	var m := 1.6
	var co := _cheb(r.prev)
	var cn := _cheb(r.pos)
	if co >= castle_h:
		if cn < castle_h + m and not _passable(_seg_at(r.pos), r.pos):
			var d := r.pos - ENEMY_HOME
			if absf(d.x) >= absf(d.y):
				d.x = signf(d.x) * (castle_h + m)
			else:
				d.y = signf(d.y) * (castle_h + m)
			r.pos = ENEMY_HOME + d
	elif cn > castle_h - m and not _passable(_seg_at(r.pos), r.pos):
		var d := r.pos - ENEMY_HOME
		d.x = clampf(d.x, -(castle_h - m), castle_h - m)
		d.y = clampf(d.y, -(castle_h - m), castle_h - m)
		r.pos = ENEMY_HOME + d

func _route(r: Reg, goal: Vector2) -> Vector2:
	if r.on_wall:
		return r.pos
	var ri := _cheb(r.pos) < castle_h
	var gi := _cheb(goal) < castle_h
	if ri == gi or r.climbed:
		r.thru = false
		return goal
	var best := { }
	var bd := 1000000000.0
	for w in walls:
		if w["broken"]:
			var d := r.pos.distance_to(w["mid"])
			if d < bd:
				bd = d
				best = w
	if best.is_empty():
		if ri:
			return r.pos

		var gate: Dictionary = walls[1]
		return _detour(r.pos, gate["mid"] + gate["n"] * 3.0)
	var n: Vector2 = best["n"]
	var outp: Vector2 = best["mid"] + n * 7.0
	var inp: Vector2 = best["mid"] - n * 8.0

	if r.thru and r.thru_in == ri:
		return inp if not ri else outp
	var near := outp if not ri else inp

	var rel: Vector2 = r.pos - best["mid"]
	var mouth: bool = absf(rel.dot(best["t"])) < 9.0 and (rel.dot(n) < 7.5 if not ri else rel.dot(n) > -8.5)
	if r.pos.distance_to(near) <= 3.5 or mouth:
		r.thru = true
		r.thru_in = ri
		return inp if not ri else outp
	return _detour(r.pos, near) if not ri else near

func _detour(p: Vector2, q: Vector2) -> Vector2:
	if not siege or _inside(p) or not _seg_hits_box(p, q, castle_h + 1.0):
		return q
	var e := castle_h + 6.0
	var best := q
	var bl := 1000000000.0
	for cx in [-1.0, 1.0]:
		for cy in [-1.0, 1.0]:
			var k := ENEMY_HOME + Vector2(cx, cy) * e
			if p.distance_to(k) < 2.0 or _seg_hits_box(p, k, castle_h + 1.0):
				continue
			var l := p.distance_to(k) + k.distance_to(q)
			if l < bl:
				bl = l
				best = k
	return best

func _seg_hits_box(p: Vector2, q: Vector2, h: float) -> bool:
	var a := p - ENEMY_HOME
	var d := q - p
	var t0 := 0.0
	var t1 := 1.0
	for ax in 2:
		var o := a.x if ax == 0 else a.y
		var v := d.x if ax == 0 else d.y
		if absf(v) < 1e-06:
			if absf(o) > h:
				return false
		else:
			var ta := (-h - o) / v
			var tb := (h - o) / v
			if ta > tb:
				var tmp := ta
				ta = tb
				tb = tmp
			t0 = maxf(t0, ta)
			t1 = minf(t1, tb)
			if t0 > t1:
				return false
	return true

func _fig_goal(a: Vector2, b: Vector2) -> Vector2:
	if not siege or walls.is_empty():
		return b
	var ai := _cheb(a) < castle_h
	if ai == (_cheb(b) < castle_h):
		return b
	var gate: Dictionary = walls[1]
	if not gate["broken"]:
		return b
	var m: Vector2 = gate["mid"]
	var t: Vector2 = gate["t"]
	var n: Vector2 = gate["n"]
	var al := (a - m).dot(t)
	var nd := (a - m).dot(n)
	var side := -1.0 if not ai else 1.0
	if absf(al) < 2.2 and absf(nd) < 4.5:
		return m + n * side * 5.5 + t * clampf(al, -1.5, 1.5)
	return m - n * side * 4.0 + t * clampf(al, -1.8, 1.8)

func _fig_wall(old: Vector2, nw: Vector2) -> Vector2:
	if not siege or walls.is_empty():
		return nw
	var gate: Dictionary = walls[1]
	if gate["broken"] and absf((nw - gate["mid"]).dot(gate["t"])) < 2.6 and absf((nw - gate["mid"]).dot(gate["n"])) < 6.0:
		return nw
	var band := 2.0
	if _cheb(old) >= castle_h:
		if _cheb(nw) < castle_h + band:
			var d := nw - ENEMY_HOME
			if absf(d.x) >= absf(d.y):
				d.x = signf(d.x) * (castle_h + band)
			else:
				d.y = signf(d.y) * (castle_h + band)
			return ENEMY_HOME + d
	elif _cheb(nw) > castle_h - band:
		var d := nw - ENEMY_HOME
		d.x = clampf(d.x, -(castle_h - band), castle_h - band)
		d.y = clampf(d.y, -(castle_h - band), castle_h - band)
		return ENEMY_HOME + d
	return nw

func _target_ok(r: Reg, e: Reg) -> bool:
	if r.on_wall:
		return true
	var ranged := r.ranged
	if e.on_wall:
		return ranged or _inside(r.pos) or r.climbed or _any_breach()
	if _inside(r.pos) == _inside(e.pos):
		return true
	if r.side == PLAYER and _inside(r.pos) and not e.on_wall:
		return false
	return _any_breach() or r.climbed

func _can_hit(r: Reg, e: Reg) -> bool:
	if r.on_wall:
		return true
	var ranged := r.ranged
	if e.on_wall:
		return ranged or _inside(r.pos) or r.climbed
	if ranged:
		return _inside(r.pos) == _inside(e.pos) or _any_breach()
	if _inside(r.pos) == _inside(e.pos):
		return true

	return _passable(_seg_at(r.pos), r.pos) or _passable(_seg_at(e.pos), e.pos)

func _assault(r: Reg, dt: float) -> void:
	if walls.is_empty() or _inside(r.pos) or r.climbed:
		return
	if r.ranged:
		return
	if r.state != "attack" and r.state != "move":
		return
	if _cheb(r.pos) > castle_h + 3.2 + r.radius() * 0.35:
		return
	var seg := _seg_at(r.pos)
	if seg.is_empty() or seg["broken"] or not seg["gate"]:
		return

	pass

func _hit_wall(seg: Dictionary, dmg: float) -> void:
	if seg["broken"] or not seg["gate"]:
		return
	seg["hp"] = float(seg["hp"]) - dmg
	if float(seg["hp"]) <= 0.0:
		_break_wall(seg)

func _break_wall(seg: Dictionary) -> void:
	seg["broken"] = true
	seg["hp"] = 0.0
	var mid: Vector2 = seg["mid"]
	if seg["gate"]:
		var leaves: Array = seg.get("leaves", [])
		if leaves.size() == 2:

			var l0: Node3D = leaves[0]
			var l1: Node3D = leaves[1]
			var tw := create_tween()
			tw.tween_property(l0, "rotation", Vector3(-PI / 2.0 * 0.97, 0.15, 0.0), 0.75).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			var tw2 := create_tween()
			tw2.tween_property(l1, "rotation", Vector3(-0.18, 1.35, 0.32), 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
			door_mat.set_shader_parameter("dmg", 1.0)
		var n0: Vector2 = seg["n"]
		for k in 6:
			var at := Vector3(mid.x, terr.hv(mid) + rng.randf_range(0.8, 3.5), mid.y) + Vector3(seg["t"].x, 0, seg["t"].y) * rng.randf_range(-2.0, 2.0)
			_fling(1, at, Vector3(-n0.x, 0, -n0.y) * rng.randf_range(2.0, 6.0) + Vector3(rng.randf_range(-1, 1), rng.randf_range(2.0, 5.0), rng.randf_range(-1, 1)))
		_puff(Vector3(mid.x, terr.hv(mid) + 2.0, mid.y), 7.0)
		_toast("Хаалга эвдэрлээ! Цайз руу ор!")
	for k in 3:
		var q: Vector2 = mid + seg["t"] * (k - 1) * 4.0
		_dust(Vector3(q.x, terr.stand(q) + 2.0, q.y), Color(0.72, 0.66, 0.55), 26, 7.0)

	for r: Reg in regs:
		if r.on_wall and r.wseg == seg:
			r.on_wall = false
			r.y_off = 0.0
			r.garrison = true
			r.state = "attack"
			r.pos = mid - seg["n"] * 5.0
	if stage < 3:
		_set_stage(3)

func _set_stage(n: int) -> void:
	if n <= stage:
		return
	stage = n
	var titles := ["", "1-р шат · Хээрийн тулаан", "2-р шат · Хаалга эвд", "3-р шат · Ордон эзэл"]
	var goals := ["", "Цайзын гадна байгаа дайсны цэргийг устга", "Катапульт, хуцаар хаалгыг эвд (хэрмээр гарахгүй)", "Цайз руу орж хамгаалагчдыг дийлээд ордныг эзэл"]
	stage_name = titles[n]; goal_name = goals[n]; stage_t = 3.5
	if n == 2 and not ram.is_empty() and ram["alive"]:
		_toast("Хуц хаалга руу явлаа · «Хуц» товчоор удирдана")
	if n == 3:
		for r: Reg in regs:
			if r.garrison and r.count >= 0.5:
				r.state = "attack"

func _siege_hp() -> void:
	var lvk := 1.0 + 0.15 * siege_lv
	for w in walls:
		var mx := e0 * (0.09 + 0.02 * siege_lv) * (0.75 if w["gate"] else 1.0)
		w["hp"] = mx
		w["max"] = mx
	ram_hp = e0 * (0.03 + 0.004 * siege_lv)
	ram_dmg = cat_dmg * 0.55 if cat_dmg > 0.0 else e0 * 0.0066
	tower_dmg = e0 * 0.0012 * lvk
	if not ram.is_empty():
		ram["hp"] = ram_hp

func _update_siege(dt: float) -> void:

	if stage == 1:
		var field := false
		for r: Reg in regs:
			if r.side == ENEMY and r.count >= 0.5 and not r.garrison and not r.on_wall:
				field = true
				break
		if not field:
			_set_stage(2)
	if stage < 3:
		for r: Reg in regs:
			if r.side == PLAYER and r.count >= 0.5 and _inside(r.pos):
				_set_stage(3)
				break
	_update_ram(dt)
	_update_drops(dt)

func _update_ram(dt: float) -> void:
	if ram.is_empty():
		return
	if not ram["alive"]:
		if over or walls.is_empty() or walls[1]["broken"]:
			return
		ram["respawn"] = float(ram.get("respawn", RAM_RESPAWN)) - dt
		if ram["respawn"] <= 0.0:
			ram["respawn"] = RAM_RESPAWN
			ram["alive"] = true
			ram["hp"] = ram_hp if ram_hp > 0.0 else 1.0
			ram["pos"] = PLAYER_HOME + Vector2(26, 22)
			ram["mode"] = "auto"
			var rn: Node3D = ram["node"]
			rn.visible = true
			_toast("Шинэ хуц хуарангаас гарлаа")
		return
	var node: Node3D = ram["node"]
	var gate: Dictionary = walls[1]
	var p: Vector2 = ram["pos"]
	var mode: String = ram["mode"]
	if mode == "auto":

		mode = "attack" if (stage >= 2 and not gate["broken"]) else "behind"
	var tgt := p
	match mode:
		"attack":
			if gate["broken"]:
				ram["mode"] = "hold" if ram["mode"] == "attack" else ram["mode"]
			else:
				tgt = gate["mid"] + gate["n"] * 4.6
		"behind":
			var c := Vector2.ZERO
			var w := 0.0
			for r: Reg in regs:
				if r.side == PLAYER and r.count >= 0.5:
					c += r.pos * r.count
					w += r.count
			if w > 0.0:
				c /= w
				tgt = Vector2(minf(c.x - 24.0, 20.0), c.y + 16.0)
				if tgt.x < -94.0:
					tgt.x = -94.0
		"follow":
			tgt = cmd_pos + Vector2(-8, 10)
		"retreat":
			tgt = PLAYER_HOME + Vector2(26, 22)
		"move":
			tgt = ram["tgt"]
		_:
			tgt = p
	var at_gate: bool = mode == "attack" and not gate["broken"] and p.distance_to(gate["mid"] + gate["n"] * 4.6) < 1.2
	var lg: Node3D = ram["log"]
	if not at_gate:
		var way := _detour(p, tgt)
		var dv := way - p
		if dv.length() > 0.8:
			var np := p + dv.normalized() * minf(dv.length(), RAM_SPEED * dt)
			p = _fig_wall(p, terr.clamp_pos(np))
			node.rotation.y = lerp_angle(node.rotation.y, atan2(dv.x, dv.y), minf(1.0, dt * 2.0))
		lg.position.z = lerpf(lg.position.z, -0.6, minf(1.0, dt * 2.0))
	else:
		node.rotation.y = lerp_angle(node.rotation.y, atan2(-gate["n"].x, -gate["n"].y), minf(1.0, dt * 3.0))
		ram["cd"] = float(ram["cd"]) - dt
		if ram["cd"] <= 0.0:
			ram["cd"] = 2.5
			lg.position.z = 1.6
			_hit_wall(gate, ram_dmg)
			_gate_hit(gate)
			var q: Vector2 = gate["mid"] + gate["n"] * 1.8
			_dust(Vector3(q.x, terr.stand(q) + 1.4, q.y), Color(0.55, 0.42, 0.28), 14, 4.0)
		else:
			lg.position.z = lerpf(lg.position.z, -0.6, minf(1.0, dt * 2.0))
	ram["pos"] = p

	if not over:
		var hurt := 0.0
		for r: Reg in regs:
			if r.side != ENEMY or r.count < 0.5:
				continue
			var key := _key(r.side, r.kind)
			var per := r.count * float(atk_per.get(key, 0.0)) * dmul / float(cd_of.get(key, 1.0)) * dt
			var d := r.pos.distance_to(p) - r.radius()
			if r.on_wall:
				if d < 42.0:
					hurt += per * 0.08
			elif r.ranged:
				if d < float(KIND[r.kind]["range"]) and not r.fighting:
					hurt += per * 0.06
			elif d < 4.0:
				hurt += per * 0.5
		ram["hp"] = float(ram["hp"]) - hurt
	node.position = Vector3(p.x, terr.stand(p), p.y)
	if float(ram["hp"]) <= 0.0:
		ram["alive"] = false
		ram["hp"] = 0.0
		node.visible = false
		if ram_sel:
			ram_sel = false
		_dust(Vector3(p.x, terr.stand(p) + 1.5, p.y), Color(0.45, 0.33, 0.2), 24, 5.0)
		_toast("Хуц эвдэрлээ!")

func _ram_order(state: String) -> void:
	if ram.is_empty() or not ram["alive"]:
		_toast("Хуц алга")
		return
	match state:
		"attack":
			if walls[1]["broken"]:
				_toast("Хаалга аль хэдийн эвдэрсэн")
				return
			ram["mode"] = "attack"
			_toast("Хуц — хаалга руу дайр!")
		"hold":
			ram["mode"] = "hold"
			_toast("Хуц — зогс")
		"retreat":
			ram["mode"] = "retreat"
			_toast("Хуц — хуаран руу ухар")
		"follow":
			ram["mode"] = "follow"
			_toast("Хуц — туганд дага")

func pick_ram() -> void:
	ram_sel = not ram_sel
	if ram_sel and (ram.is_empty() or not ram["alive"]):
		ram_sel = false
		_toast("Хуц эвдэрсэн")
	if ram_sel:
		sel_kind = ""
		cam_follow = ""
		last_key = ""
		var rp: Vector2 = ram["pos"]
		t_pivot = Vector3(rp.x, 0, rp.y)
		_toast("Хуц сонгогдлоо · «Дайр»: хаалга эвд · газар дээр дарж явуул")

func _wall_impact(hit: Vector3) -> void:
	var c := ENEMY_HOME
	var d := Vector2(hit.x, hit.z) - c
	var n := Vector2(signf(d.x), 0.0) if absf(d.x) >= absf(d.y) else Vector2(0.0, signf(d.y))
	var face := c + n * (castle_h + 1.55) + Vector2(-n.y, n.x) * Vector2(-n.y, n.x).dot(d)
	var y := terr.hv(face) + rng.randf_range(1.8, wall_h + 0.6)
	var at := Vector3(face.x, y, face.y)
	if scar_pts.size() >= 16:
		scar_pts.remove_at(0)
	scar_pts.append(Vector4(at.x, at.y, at.z, rng.randf_range(1.4, 2.1)))
	castle_mat.set_shader_parameter("scars", scar_pts)
	castle_mat.set_shader_parameter("nscars", scar_pts.size())
	for k in 5:
		var v := Vector3(n.x, 0, n.y) * rng.randf_range(1.5, 4.0) + Vector3(rng.randf_range(-1.5, 1.5), rng.randf_range(1.0, 4.0), rng.randf_range(-1.5, 1.5))
		_fling(0, at + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.4, 0.4), rng.randf_range(-0.6, 0.6)), v)
	_dust(at, Color(0.7, 0.64, 0.54), 30, 5.0)
	_dust(Vector3(face.x, terr.hv(face) + 0.6, face.y) + Vector3(n.x, 0, n.y) * 1.5, Color(0.62, 0.56, 0.46), 18, 3.0)
	_puff(at, 6.0)

func _gate_hit(seg: Dictionary) -> void:
	if seg["broken"]:
		return
	var k := 1.0 - clampf(float(seg["hp"]) / maxf(float(seg["max"]), 1e-06), 0.0, 1.0)
	door_mat.set_shader_parameter("dmg", k)
	var leaves: Array = seg.get("leaves", [])
	for i in leaves.size():
		var leaf: Node3D = leaves[i]
		var tw := create_tween()
		var s := -1.0 if i == 0 else 1.0
		tw.tween_property(leaf, "rotation:y", s * (0.05 + 0.08 * k), 0.08)
		tw.tween_property(leaf, "rotation:y", s * 0.03 * k, 0.5).set_trans(Tween.TRANS_ELASTIC)
	var mid: Vector2 = seg["mid"]
	var n: Vector2 = seg["n"]
	for j in 2:
		var at := Vector3(mid.x + n.x * 1.2, terr.hv(mid) + rng.randf_range(1.0, 2.5), mid.y + n.y * 1.2)
		_fling(1, at, Vector3(n.x, 0, n.y) * rng.randf_range(1.0, 3.0) + Vector3(0, rng.randf_range(2.0, 4.0), 0))

func _siege_army(sim: Callable) -> void:
	var c := ENEMY_HOME
	var c_inf: float = sim.call("1:inf")
	if c_inf > 0.0:
		var g := c_inf * 0.4 if c_inf * 0.4 >= 20.0 else 0.0
		_add_reg(ENEMY, "inf", c_inf - g, Vector2(4, -24), PI)
		if g > 0.0:
			for sg in [-1.0, 1.0]:
				var rr := _add_reg(ENEMY, "inf", g * 0.5, c + Vector2(-13, sg * 9.0), PI)
				rr.garrison = true
	for k in ["heavy", "cav"]:
		var cc: float = sim.call("1:" + k)
		if cc <= 0.0:
			continue
		if cc >= 40.0:
			_add_reg(ENEMY, k, cc * 0.5, Vector2(30, -12), PI)
			_add_reg(ENEMY, k, cc * 0.5, Vector2(32, 12), PI)
		else:
			_add_reg(ENEMY, k, cc, Vector2(30, 0), PI)
	var c_arch: float = sim.call("1:arch")
	if c_arch > 0.0:
		var wa := c_arch * 0.5 if c_arch * 0.5 >= 40.0 else 0.0
		_add_reg(ENEMY, "arch", c_arch - wa, Vector2(54, -20), PI)
		if wa > 0.0:
			var segs := [walls[0], walls[2], walls[3], walls[6]]
			for seg in segs:
				var n: Vector2 = seg["n"]
				var rr := _add_reg(ENEMY, "arch", wa / float(segs.size()), seg["mid"] - n * 0.6, n.angle())
				rr.on_wall = true
				rr.wseg = seg
				rr.wall_dir = seg["t"]
				rr.y_off = wall_h - 0.1
				rr.state = "wall"
				_layout(rr, 1000.0)

func _hero_lead() -> Reg:
	var best: Reg = null
	var bd := 1000000000.0
	for r: Reg in regs:
		if r.side != PLAYER or r.count < 0.5:
			continue
		var d := r.pos.distance_to(ENEMY_HOME) + (0.0 if r.kind == "cav" else 60.0)
		if d < bd:
			bd = d
			best = r
	return best

func _hero_foe() -> Reg:
	var best: Reg = null
	var bd := 22.0
	for e: Reg in regs:
		if e.side != ENEMY or e.count < 0.5 or e.on_wall:
			continue
		if siege and not _target_ok(hero_reg, e):
			continue
		var d := hero_pos.distance_to(e.pos) - e.radius()
		if d < bd:
			bd = d
			best = e
	return best

func _update_hero(dt: float) -> void:
	hero_moving = false
	hero_fighting = false
	if hero_dead or over:
		return
	var lead := _hero_lead()
	var retreat := lead != null and (lead.state == "retreat" or lead.state == "feign")
	var foe: Reg = null if retreat else _hero_foe()
	var goal := hero_pos
	if foe != null:
		var away := hero_pos - foe.pos
		if away.length() < 0.1:
			away = Vector2(-1, 0)
		goal = foe.pos + away.normalized() * (foe.radius() + 1.2)
	elif lead != null:
		var side := Vector2(-3.0, -lead.radius() - 2.5).rotated(lead.facing)
		goal = lead.pos + side
	hero_reg.prev = hero_reg.pos
	if siege:
		goal = _route(hero_reg, goal)
	var step := goal - hero_pos
	var sp := float(GSPD["cav"] if game_mode else KIND["cav"]["speed"]) * SPEED_K * 1.05 * dt
	if terr.in_water(hero_pos):
		sp *= 0.5
	if step.length() > 1.0:
		if step.length() > sp:
			step = step.normalized() * sp
		hero_pos += step
		hero_facing = lerp_angle(hero_facing, step.angle(), min(1.0, dt * 4.0))
		hero_moving = true
	hero_pos = terr.clamp_pos(hero_pos)
	hero_reg.pos = hero_pos
	if siege:
		_wall_block(hero_reg)
		hero_pos = hero_reg.pos

	if foe != null and hero_pos.distance_to(foe.pos) < foe.radius() + 2.6 and (not siege or _can_hit(hero_reg, foe)):
		hero_fighting = true
		hero_facing = lerp_angle(hero_facing, (foe.pos - hero_pos).angle(), min(1.0, dt * 5.0))
		var ek := _key(foe.side, foe.kind)
		var kills: float
		if game_mode:
			var a := hero_atk if hero_atk > 0.0 else _hp_sum(PLAYER) * 0.002
			kills = a * dmul * 0.8 * _buff() * dt / float(hp_per.get(ek, 1.0))
		else:
			kills = 6.0 * _counter("cav", foe.kind) / float(KIND[foe.kind]["def"]) * dt
		kills = minf(kills, maxf(foe.count, 0.0))
		foe.count -= kills
		dealt["cav"] = dealt.get("cav", 0.0) + kills * (float(hp_per.get(ek, 1.0)) if game_mode else 1.0)
		var share := clampf(3.0 / float(maxi(foe.nfig(), 1)), 0.05, 0.4)
		var hurt: float
		if game_mode:
			var fk := _key(foe.side, foe.kind)
			hurt = foe.count * float(atk_per.get(fk, 0.0)) * dmul / float(cd_of.get(fk, 1.0)) * share * dt
		else:
			var k: Dictionary = KIND[foe.kind]
			hurt = minf(foe.count, float(k["cap"])) * float(k["atk"]) * SIDE_MULT[ENEMY] * _counter(foe.kind, "cav") / float(KIND["cav"]["def"]) * share * dt
		if elapsed < ward_until:
			hurt = 0.0
		hero_hp -= hurt
		hero_hit_cd -= dt
		if hero_hit_cd <= 0.0:
			hero_hit_cd = 1.4
			var mid := hero_pos.lerp(foe.pos, 0.3)
			_dust(Vector3(mid.x, terr.stand(mid) + 0.3, mid.y), Color(0.75, 0.62, 0.4), 8, 3.0)
	elif hero_hp < hero_max:
		hero_hp = minf(hero_max, hero_hp + hero_max * 0.01 * dt)
	if hero_hp <= 0.0:
		hero_hp = 0.0
		hero_dead = true
		hero_died_at = anim_clock
		_toast(hero_name + " унав!")
		_flash(hero_pos, Color(1.0, 0.8, 0.3))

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

# ---------------------------------------------------------------------------------------------------- the scene
const SUN := "vec3(1.0, 0.8714, 0.6750) * 1.15"   # colour of the sun and of the sky light, as the first version had them
const SKY := "vec3(0.4005, 0.4851, 0.6120) * 0.55"
# colours go to the screen as they are written here (this renderer changes nothing for unshaded things), so light is turned into screen strength
const LIT := "\nuniform vec3 to_sun = vec3(0.0, 1.0, 0.0);\nvec3 sunny(vec3 n, float s) { return SKYC + SUNC * max(dot(n, to_sun), 0.0) * s; }\nvec3 lit(vec3 c, vec3 n, float s) { return c * pow(sunny(n, s), vec3(0.4545)); }\n"
static func lit() -> String: return LIT.replace("SKYC", SKY).replace("SUNC", SUN)
const INNER := Rect2(-220, -160, 440, 320)
var sun_dir := (Basis.from_euler(Vector3(deg_to_rad(-38), deg_to_rad(-38), 0)) * Vector3(0, 0, -1)).normalized()
var grain: Texture2D
var hmap: ImageTexture
var stone_mesh: Mesh
var fire_mesh: Mesh
var casters: Array = []        # still things whose shadow is painted on the ground
var grass_mm: Array = []
var grass_now := 1.0
var grass_k := 1.0             # quality: share of the grass
var far_k := 1.0
var ground_mi: MeshInstance3D
var ground_full: Shader
var castle_parts: Array = []
var torch_at := PackedVector3Array()

func _mat(code: String, more := {}) -> ShaderMaterial:
	var sh := Shader.new(); sh.code = code
	var m := ShaderMaterial.new(); m.shader = sh
	m.set_shader_parameter("to_sun", -sun_dir)
	for k in more: m.set_shader_parameter(k, more[k])
	return m

func _materials() -> void:
	grain = Assets.pic_raw("war/grain", true)
	# heights for the graphics chip: soldiers and their shadows stand on the ground by themselves
	var f := terr.hts.duplicate()
	for i in f.size(): f[i] = maxf(f[i], Terrain.WATER_Y - 0.75)
	var im := Image.create_from_data(terr.nx, terr.nz, false, Image.FORMAT_RF, f.to_byte_array()); im.convert(Image.FORMAT_RH)
	hmap = ImageTexture.create_from_image(im)
	prop_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded;\n" + lit() + "varying vec3 v_col; varying vec3 wp;\nvoid vertex() { v_col = pow(COLOR.rgb, vec3(2.2)); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() { vec3 n = normalize(cross(dFdx(wp), dFdy(wp))); if (dot(n, wp - CAMERA_POSITION_WORLD) > 0.0) { n = -n; } ALBEDO = lit(v_col, n, 1.0); }\n")
	grass_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, world_vertex_coords;\n" + lit() + "varying vec3 v_col;\nfloat hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }\nvoid vertex() {\n float h = UV.y; vec2 base = VERTEX.xz;\n float gust = sin(TIME * 0.55 - base.x * 0.035 - base.y * 0.012) * 0.5 + 0.5; gust *= gust;\n float flutter = sin(TIME * 2.3 + base.x * 0.9 + base.y * 0.6 + UV.x * 5.0);\n float bend = (0.12 + 0.55 * gust) + flutter * (0.05 + 0.10 * gust);\n float k = h * h * (0.75 + 0.5 * UV.x);\n VERTEX.xz += vec2(0.9524, 0.3048) * bend * k; VERTEX.y -= bend * bend * k * 0.35;\n vec3 c = COLOR.rgb * mix(0.72, 1.22, h) * (0.9 + 0.2 * hash(floor(base * 0.35)));\n c = mix(c, c * vec3(1.08, 1.04, 0.85), gust * h * 0.6);\n v_col = lit(pow(c, vec3(2.2)), vec3(0.0, 1.0, 0.0), 1.0);\n}\nvoid fragment() { ALBEDO = v_col; }\n")
	stone_mesh = Meshes.rock()
	var sm := SphereMesh.new(); sm.radius = 0.45; sm.height = 0.9; sm.radial_segments = 6; sm.rings = 3
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(1.0, 0.55, 0.1); fm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; sm.material = fm
	fire_mesh = sm

func _env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.72, 0.74, 0.74)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.fog_enabled = true
	env.fog_light_color = Color(0.74, 0.79, 0.86)
	env.fog_density = 0.0008
	env.fog_sky_affect = 0.0
	var we := WorldEnvironment.new(); we.environment = env; add_child(we)
	cam = Camera3D.new(); cam.fov = 40.0; cam.near = 1.0; cam.far = 900.0; add_child(cam)

func _solid(mesh: Mesh, mat: Material, at := Transform3D.IDENTITY, casts := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh; mi.material_override = mat; mi.transform = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if casts: casters.append(mi)
	return mi

func _ground_node() -> void:
	ground_full = Shader.new()
	ground_full.code = Assets.raw("war/ground.txt").get_string_from_utf8().replace("float dist = length(VERTEX);", "").replace("1.0 - smoothstep(70.0, 230.0, dist)", "1.0")
	var m := _mat("shader_type spatial;\nrender_mode unshaded;\nuniform sampler2D near_t : filter_linear_mipmap_anisotropic, repeat_disable;\nuniform sampler2D wide_t : filter_linear_mipmap, repeat_disable;\nuniform sampler2D grain : filter_linear_mipmap, repeat_enable;\nuniform vec4 inner; uniform vec4 all;\nvarying vec2 p; varying float cd;\nvoid vertex() { p = VERTEX.xz; cd = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz); }\nvoid fragment() {\n vec2 u = (p - inner.xy) / inner.zw;\n vec2 e = min(u, 1.0 - u); float k = smoothstep(0.0, 0.06, min(e.x, e.y));\n vec3 c = mix(texture(wide_t, (p - all.xy) / all.zw).rgb, texture(near_t, clamp(u, 0.0, 1.0)).rgb, k);\n float g = texture(grain, p * 0.125).r;\n c *= mix(1.0, 0.42 + 1.16 * g, 0.75 * (1.0 - smoothstep(45.0, 170.0, cd)));\n ALBEDO = c * 1.14;\n}\n", { inner = Vector4(INNER.position.x, INNER.position.y, INNER.size.x, INNER.size.y), all = Vector4(-Terrain.HX, -Terrain.HZ, Terrain.HX * 2, Terrain.HZ * 2), grain = grain })
	ground_mi = _solid(terr.ground_mesh(), m)

func _water() -> void:
	water_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded;\n" + "uniform vec3 deep = vec3(0.04, 0.20, 0.36);\nuniform vec3 shallow = vec3(0.10, 0.38, 0.52);\nuniform vec3 skyc = vec3(0.50, 0.68, 0.86);\nuniform float bright = 1.35; uniform vec3 to_sun; uniform sampler2D grain : filter_linear, repeat_enable;\nvarying float flow; varying vec3 wp;\nfloat noise(vec2 p) { return textureLod(grain, p / 64.0, 0.0).g; }\nfloat wave(vec2 p, float t) {\n vec2 q = flow > 0.5 ? vec2(p.x * 1.7, p.y * 0.7 - t * 1.6) : p * 0.8 + vec2(t * 0.12, t * 0.07);\n vec2 q2 = flow > 0.5 ? vec2(p.x * 3.1 + 4.0, p.y * 1.4 - t * 2.3) : p * 1.9 - vec2(t * 0.09, -t * 0.11);\n return noise(q) * 0.65 + noise(q2) * 0.35;\n}\nvoid vertex() { flow = COLOR.r; wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }\nvoid fragment() {\n vec2 p = UV; float e = 0.05;\n float h0 = wave(p, TIME), hx = wave(p + vec2(e, 0.0), TIME), hz = wave(p + vec2(0.0, e), TIME);\n float k = flow > 0.5 ? 0.06 : 0.04;\n vec3 n = normalize(vec3(-(hx - h0) / e * k, 1.0, -(hz - h0) / e * k)); vec3 v = normalize(CAMERA_POSITION_WORLD - wp);\n float fres = pow(1.0 - clamp(dot(n, v), 0.0, 1.0), 3.0);\n vec3 c = mix(deep, shallow, h0 * 0.8); c = mix(c, skyc, clamp(fres * 0.6 + 0.05, 0.0, 0.6));\n if (flow > 0.5) { c += vec3(0.10) * smoothstep(0.7, 0.92, noise(vec2(p.x * 4.0, p.y * 1.1 - TIME * 2.4))); }\n float s = pow(max(dot(n, normalize(v + to_sun)), 0.0), 60.0);\n ALBEDO = c * bright * pow(vec3(0.22, 0.27, 0.34) + vec3(1.15, 1.0, 0.78) * max(dot(n, to_sun), 0.0), vec3(0.4545)) + s * 0.25;\n}\n", { grain = grain })
	_solid(terr.water_mesh(), water_mat)

# many copies of one thing: one job for the graphics chip. Cells far from the camera are skipped as a whole.
func _scatter(mesh: Mesh, xf: Array, casts := true, mat: Material = null) -> MultiMeshInstance3D:
	if xf.is_empty(): return null
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = xf.size()
	for i in xf.size(): mm.set_instance_transform(i, xf[i])
	var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.material_override = mat if mat else prop_mat
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(q)
	if casts: casters.append(q)
	return q
func _cells(mesh: Mesh, xf: Array, casts: bool, size := 150.0) -> void:
	var C := {}
	for x: Transform3D in xf:
		var c := Vector2i(floori(x.origin.x / size), floori(x.origin.z / size))
		if not C.has(c): C[c] = []
		C[c].append(x)
	for c in C: _scatter(mesh, C[c], casts)
# different still things joined into one body
func _join(L: Array) -> ArrayMesh:  # [mesh, place, team colour]
	var V := PackedVector3Array(); var K := PackedColorArray(); var I := PackedInt32Array()
	for q in L:
		var a: Array = q[0].surface_get_arrays(0)
		var v: PackedVector3Array = q[1] * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array)
		var c: PackedColorArray = a[Mesh.ARRAY_COLOR]
		var t: Color = q[2]
		var o := V.size()
		V.append_array(v)
		for x in c: K.append(Color(lerpf(t.r, x.r, x.a), lerpf(t.g, x.g, x.a), lerpf(t.b, x.b, x.a)))
		if a[Mesh.ARRAY_INDEX] != null:
			for i in a[Mesh.ARRAY_INDEX]: I.append(o + i)
		else:
			for i in v.size(): I.append(o + i)
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = V; arr[Mesh.ARRAY_COLOR] = K; arr[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); return m
func _one(mesh: Mesh, team := Color.WHITE) -> ArrayMesh: return _join([[mesh, Transform3D.IDENTITY, team]])

func _props() -> void:
	var trees := {}
	var pine := [Meshes.pine_v(0), Meshes.pine_v(1), Meshes.pine_v(2)]
	var larch := [Meshes.larch_v(0), Meshes.larch_v(1), Meshes.larch_v(2)]
	var birch := [Meshes.birch_v(0), Meshes.birch_v(1), Meshes.birch_v(2)]
	var fn := FastNoiseLite.new(); fn.frequency = 0.018; fn.seed = 77 + map_idx
	var tries := 0
	var placed := 0
	while tries < 9000 and placed < 950:
		tries += 1
		var p := Vector2(rng.randf_range(-400, 400), rng.randf_range(-300, 300))
		if not _free_spot(p, 18.0): continue
		var h := terr.hv(p)
		var sl := terr.slope(p.x, p.y)
		var dens := (fn.get_noise_2d(p.x, p.y) + 1.0) * 0.5
		var want := smoothstep(0.45, 0.7, dens) * terr.forest
		if terr.bounds.grow(6.0).has_point(p): want *= 0.04
		if h > 3.0 and h < 45.0: want += 0.35 * terr.forest * smoothstep(0.5, 0.75, dens)
		if h > 52.0 or sl > 0.9: want = 0.0
		if rng.randf() > want: continue
		placed += 1
		var xf := _rand_xf(p, 0.8, 1.6)
		var roll := rng.randf()
		var mesh: Mesh = birch[rng.randi() % 3] if h < 12.0 and roll < 0.28 else larch[rng.randi() % 3] if roll < 0.62 else pine[rng.randi() % 3]
		if p.x < -300.0: continue  # behind the camera for the whole battle
		if not trees.has(mesh): trees[mesh] = []
		trees[mesh].append(xf)
	for m in trees: _cells(m, trees[m], true)
	var big := [[], [], [], []]
	tries = 0
	var nbig := 0
	while tries < 4000 and nbig < 260:
		tries += 1
		var p := Vector2(rng.randf_range(-380, 380), rng.randf_range(-280, 280))
		if not _free_spot(p, 20.0): continue
		var inside := terr.bounds.has_point(p)
		if inside and rng.randf() > 0.12: continue
		if terr.slope(p.x, p.y) < 0.12 and not inside and rng.randf() > 0.3: continue
		var s := rng.randf_range(1.2, 3.6) if not inside else rng.randf_range(1.0, 2.0)
		big[rng.randi() % 4].append(Transform3D(Basis.from_euler(Vector3(rng.randf_range(-0.2, 0.2), rng.randf() * TAU, rng.randf_range(-0.2, 0.2))).scaled(Vector3(s * rng.randf_range(0.9, 1.4), s * rng.randf_range(0.8, 1.1), s * rng.randf_range(0.9, 1.3))), Vector3(p.x, terr.hv(p) - 0.12 * s, p.y)))
		nbig += 1
	for i in 4: _cells(Meshes.boulder_v(i), big[i], true, 300.0)
	var piles := [[], [], []]
	for i in 70:
		var p := Vector2(rng.randf_range(-150, 150), rng.randf_range(-80, 80))
		if _free_spot(p, 20.0) and absf(p.y - _track_z(p.x)) > 5.0: piles[rng.randi() % 3].append(_rand_xf(p, 0.8, 1.6))
	for i in 3: _scatter(Meshes.stones_v(i), piles[i])
	var bushes := []
	for i in 260:
		var p := Vector2(rng.randf_range(-200, 200), rng.randf_range(-130, 130))
		if _free_spot(p, 12.0) and terr.hv(p) < 40.0: bushes.append(_rand_xf(p, 0.7, 1.6))
	_cells(Meshes.bush(), bushes, true, 200.0)
	var fl := []
	for i in 22:
		var c := Vector2(rng.randf_range(-150, 150), rng.randf_range(-85, 85))
		for k in 7:
			var p := c + Vector2(rng.randf_range(-6, 6), rng.randf_range(-4, 4))
			if _free_spot(p, 14.0): fl.append(_rand_xf(p, 1.0, 1.8))
	_scatter(Meshes.flowers(), fl, false)
	var peb := []
	tries = 0
	while tries < 3000 and peb.size() < 200:
		tries += 1
		var p := Vector2(rng.randf_range(-260, 260), rng.randf_range(-200, 200))
		var h := terr.hv(p)
		if h > Terrain.WATER_Y + 0.05 and h < Terrain.WATER_Y + 1.1: peb.append(_rand_xf(p, 0.8, 1.6))
	_scatter(Meshes.pebbles(), peb, false)

func _grass() -> void:
	var gm := [Meshes.tall_grass(0), Meshes.tall_grass(1), Meshes.tall_grass(2)]
	var fn := FastNoiseLite.new(); fn.frequency = 0.03; fn.seed = 501 + map_idx
	var cells := {}
	var n := 0
	var tries := 0
	while tries < 30000 and n < 6000:
		tries += 1
		var p := Vector2(rng.randf_range(-175, 175), rng.randf_range(-115, 115))
		if rng.randf() > smoothstep(0.5, 0.66, (fn.get_noise_2d(p.x, p.y) + 1.0) * 0.5) * 0.97 + 0.01: continue
		if not _free_spot(p, 11.0) or terr.hv(p) > 30.0 or terr.slope(p.x, p.y) > 0.45: continue
		if absf(p.y - _track_z(p.x)) < 4.5 and absf(p.x) < 150.0: continue
		var s := rng.randf_range(1.1, 1.8)
		# neighbours use one of the three shapes: a third of the jobs
		var c := Vector2i(floori(p.x / 60.0), floori(p.y / 60.0))
		if not cells.has(c): cells[c] = []
		cells[c].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.3, s * rng.randf_range(0.8, 1.2), s * 1.3)), Vector3(p.x, terr.hv(p) - 0.05, p.y)))
		n += 1
	for c in cells:
		var q := _scatter(gm[absi(c.x * 7 + c.y) % 3], cells[c], false, grass_mat)
		grass_mm.append(q.multimesh)

func _at(p: Vector2, ry := 0.0, s := 1.0) -> Transform3D: return Transform3D(Basis(Vector3.UP, ry).scaled(Vector3(s, s, s)), Vector3(p.x, terr.hv(p), p.y))
func _camps() -> void:
	var L := []
	var h := PLAYER_HOME
	var ger := Meshes.ger(BLUE)
	L.append([ger, _at(h, PI / 2, 1.45), BLUE])
	chimneys.append(_at(h).origin + Vector3(0, 4.2, 0))
	var spots := [Vector2(-6, -9), Vector2(-7, 8), Vector2(3, -12), Vector2(3, 12), Vector2(-12, 0), Vector2(8, -7), Vector2(8, 7), Vector2(-3, 15), Vector2(-3, -16)]
	for i in spots.size():
		L.append([ger, _at(h + spots[i], PI / 2 + rng.randf_range(-0.3, 0.3), rng.randf_range(0.85, 1.0)), BLUE])
		if i % 3 == 0: chimneys.append(_at(h + spots[i]).origin + Vector3(0, 3, 0))
	L.append([Meshes.tower(BLUE), _at(h + Vector2(14, -17)), BLUE])
	for q in [Vector2(15, -5), Vector2(15, 5), Vector2(-15, -14), Vector2(-15, 12), Vector2(0, 5.5)]: L.append([Meshes.flag(BLUE), _at(h + q, PI / 2), BLUE])
	var post := Meshes.fence_post()
	for i in 34:
		var a := TAU * i / 34.0
		if cos(a) > 0.8: continue
		var p := h + Vector2(cos(a) * 19.0, sin(a) * 21.0)
		var d := h + Vector2(cos(a + TAU / 34) * 19.0, sin(a + TAU / 34) * 21.0) - p
		L.append([post, Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)) * Basis.from_scale(Vector3(1, 1, d.length() / 1.5)), Vector3(p.x, terr.hv(p), p.y)), BLUE])
	if not siege:
		h = ENEMY_HOME
		L.append([Meshes.ger(RED), _at(h, -PI / 2, 1.15), RED])
		chimneys.append(_at(h).origin + Vector3(0, 3.4, 0))
		L.append([Meshes.tower(RED), _at(h + Vector2(-7, -3)), RED])
		L.append([Meshes.flag(RED), _at(h + Vector2(-4.2, 6)), RED])
		for i in 22:
			var a := TAU * i / 22.0
			if cos(a) < -0.85: continue
			var p := h + Vector2(cos(a) * 11.0, sin(a) * 9.0)
			var d := h + Vector2(cos(a + TAU / 22) * 11.0, sin(a + TAU / 22) * 9.0) - p
			L.append([post, Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)) * Basis.from_scale(Vector3(1, 1, d.length() / 1.5)), Vector3(p.x, terr.hv(p), p.y)), RED])
	_solid(_join(L), prop_mat, Transform3D.IDENTITY, true)

func _units() -> void:
	_make_game_units()
	for r: Reg in regs:
		var key := _key(r.side, r.kind)
		init_counts[key] = init_counts.get(key, 0.0) + r.count
	for k in ["inf", "cav", "arch"]:
		if not init_counts.has(_key(PLAYER, k)): init_counts[_key(PLAYER, k)] = 0.0
	init_weight = [_weight(PLAYER), _weight(ENEMY)]
	var box := AABB(Vector3(-300, -5, -300), Vector3(600, 40, 600))
	for q in [["inf", "infantry"], ["arch", "archer"], ["cav", "cavalry"]]:
		var tot := 0
		for r: Reg in regs: if _kd(r.kind) == q[0]: tot += r.figs.size() + 8
		if tot == 0 and q[0] != "cav": continue
		var u := Units.load_kind(q[1], self)
		kinds[q[0]] = u
		mms[q[0]] = []
		for i in 3: mms[q[0]].append(_soldiers(u.bodies[i], NEAR_CAP if i == 0 else maxi(tot, 1), box))
		dead[q[0]] = [_soldiers(u.bodies[2], mini(DEAD_CAP, maxi(tot, 1)), box), 0]
	units_of = { "inf": kinds.get("inf"), "arch": kinds.get("arch"), "cav": kinds.cav, "heavy": kinds.cav }
	var a := MultiMesh.new(); a.transform_format = MultiMesh.TRANSFORM_3D; a.mesh = _one(Meshes.arrow()); a.instance_count = 420; a.visible_instance_count = 0; a.custom_aabb = box
	arrow_mm = a
	arrow_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, skip_vertex_transform;\nuniform highp float u_time;\nvarying vec3 v_col;\nvoid vertex() {\n mat4 M = MODEL_MATRIX;\n vec3 a = vec3(M[0][0], M[1][0], M[2][0]); vec3 b = vec3(M[0][1], M[1][1], M[2][1]); float h = M[0][2];\n float t = (u_time - M[3][0]) / M[3][1];\n vec3 v = VERTEX; if (t < 0.0 || t > 1.0) { v = vec3(0.0); t = 0.0; a.y = -90.0; b.y = -90.0; }\n vec3 p = mix(a, b, t); p.y += h * 4.0 * t * (1.0 - t);\n vec3 f = normalize(b - a + vec3(0.0, h * 4.0 * (1.0 - 2.0 * t), 0.0)); vec3 r = normalize(cross(vec3(0.0, 1.0, 0.0), f)); vec3 u = cross(f, r);\n VERTEX = (VIEW_MATRIX * vec4(p + r * v.x + u * v.y + f * v.z, 1.0)).xyz;\n v_col = pow(COLOR.rgb, vec3(2.2)) * 0.95;\n}\nvoid fragment() { ALBEDO = v_col; }\n")
	_mminst(a, arrow_mat)
	fx_mm = MultiMesh.new(); fx_mm.transform_format = MultiMesh.TRANSFORM_3D; var qm := QuadMesh.new(); fx_mm.mesh = qm; fx_mm.instance_count = FX_CAP; fx_mm.visible_instance_count = 0; fx_mm.custom_aabb = box
	fx_mat = _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, skip_vertex_transform, depth_draw_never;\nuniform highp float u_time;\nvarying vec4 v_col;\nvoid vertex() {\n mat4 M = MODEL_MATRIX;\n vec3 o = vec3(M[0][0], M[0][1], M[0][2]); vec3 s = vec3(M[1][0], M[1][1], M[1][2]);\n float t = u_time - M[3][0]; float l = M[3][1]; float k = t / l; int c = int(M[2][2] + 0.5);\n float z = 0.0;\n if (k >= 0.0 && k <= 1.0) { z = mix(M[2][0], M[2][1], sqrt(k)); }\n vec3 p = o + s * (1.0 - exp(-2.2 * t)) / 2.2; p.y += M[3][2] * 0.12 * t * t;\n vec3 q = (VIEW_MATRIX * vec4(p, 1.0)).xyz; q.xy += VERTEX.xy * z; VERTEX = q;\n vec4 C = vec4(0.80, 0.69, 0.50, 0.40);\n if (c == 1) { C = vec4(0.72, 0.66, 0.56, 0.60); } if (c == 2) { C = vec4(0.40, 0.38, 0.35, 0.40); } if (c == 3) { C = vec4(0.48, 0.36, 0.23, 0.6); } if (c == 4) { C = vec4(1.0, 0.52, 0.12, 0.8); } if (c == 5) { C = vec4(0.86, 0.86, 0.83, 0.34); }\n C.a *= smoothstep(0.0, 0.12, k) * (1.0 - smoothstep(0.35, 1.0, k)); v_col = C;\n}\nvoid fragment() { float d = length(UV - 0.5) * 2.0; float a = (1.0 - smoothstep(0.15, 1.0, d)) * v_col.a; ALBEDO = v_col.rgb; ALPHA = a; }\n")
	_mminst(fx_mm, fx_mat)
	cmd_node = _solid(_one(Meshes.flag(BLUE), BLUE), prop_mat); cmd_node.scale = Vector3.ONE * 1.1
	var cn := clampi(int(_num(cfg.get("cat", {}), "n")), 0, 5)
	var base := _one(Meshes.catapult_base(BLUE), BLUE)
	var armm := _one(Meshes.catapult_arm(), BLUE)
	for i in cn:
		var p := Vector2(-98, -50 + i * 10)
		var b := _solid(base, prop_mat, _at(p, PI / 2, 1.4))
		var arm := MeshInstance3D.new(); arm.mesh = armm; arm.material_override = prop_mat; arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		arm.position = Vector3(0, 1.95, -0.12); arm.rotation.x = 2.4; b.add_child(arm)
		catapults.append({ "pos": p, "node": b, "arm": arm, "cd": 1.2 + i * CAT_CD / float(cn), "swing": 0.0, "hp": cat_hp, "max": cat_hp })
	var tm := TorusMesh.new(); tm.inner_radius = 0.965; tm.outer_radius = 1.0; tm.rings = 32; tm.ring_segments = 4
	var rmat := StandardMaterial3D.new(); rmat.albedo_color = Color(1.0, 0.85, 0.3); rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in 12:
		var ring := _solid(tm, rmat); ring.visible = false; rings.append(ring)
	var t2 := TorusMesh.new(); t2.inner_radius = 0.87; t2.outer_radius = 1.0; t2.rings = 24; t2.ring_segments = 4
	var m2 := rmat.duplicate(); m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_m = _solid(t2, m2); ring_m.visible = false

func _mminst(mm: MultiMesh, mat: Material) -> void:
	var q := MultiMeshInstance3D.new(); q.multimesh = mm; q.material_override = mat; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.custom_aabb = mm.custom_aabb; q.ignore_occlusion_culling = true; add_child(q)
func _soldiers(mesh: ArrayMesh, cap: int, box: AABB) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = mesh; mm.instance_count = cap; mm.visible_instance_count = 0; mm.custom_aabb = box
	_mminst(mm, null); return mm

func _hero() -> void:
	var u: Units = kinds.cav
	hero_mats = u.mats.map(func(m): return m.duplicate())
	var mesh: ArrayMesh = u.bodies[0].duplicate()
	for i in 2: mesh.surface_set_material(i, hero_mats[i])
	hero_mm = _soldiers(mesh, 1, AABB(Vector3(-300, -5, -300), Vector3(600, 40, 600))); hero_mm.visible_instance_count = 1
	hero_reg = Reg.new(); hero_reg.side = PLAYER; hero_reg.kind = "cav"; hero_reg.count = 10.0
	var lead := _hero_lead()
	if lead != null: hero_pos = lead.pos + Vector2(-4.0, -lead.radius() - 2.0).rotated(lead.facing)
	hero_pos = terr.clamp_pos(hero_pos); hero_reg.pos = hero_pos; hero_now = Vector3(hero_pos.x, 0, hero_pos.y)
	hero_max = maxf(_hp_sum(PLAYER) * 0.06, 1.0); hero_hp = hero_max
	for r: Reg in regs: _fill(r)
	_upload()

# ---------------------------------------------------------------------------------------------------- the castle
func _castle() -> void:
	var c := ENEMY_HOME
	var hh := castle_h
	var ln := hh * 2.0 / 3.0
	var gy := terr.hv(c)
	# the same stone look, but its spots and stains are read from a picture instead of being worked out again and again,
	# and the sun's shadow comes from a picture made once
	var code: String = Castle.STONE_SHADER
	code = code.replace("render_mode cull_disabled;", "render_mode cull_disabled, unshaded;\nuniform sampler2D grain : filter_linear, repeat_enable;\nuniform highp sampler2D sun_t : filter_nearest, repeat_disable;\nuniform mat4 sun_m;\nuniform vec3 torch[8]; uniform int ntorch = 0; uniform float glow = 1.0;" + lit())
	var i0 := code.find("float noise(vec2 p) {"); var i1 := code.find("void vertex()")
	code = code.substr(0, i0) + "float noise(vec2 p) { return textureLod(grain, p / 64.0, 0.0).g; }\nfloat sun_at(vec3 w) {\n vec3 q = (sun_m * vec4(w, 1.0)).xyz; if (q.x < 0.0 || q.y < 0.0 || q.x > 1.0 || q.y > 1.0) { return 1.0; }\n float s = 0.0; vec2 g = q.xy * 1024.0 - 0.5; vec2 f = fract(g); ivec2 b = ivec2(floor(g)); vec4 r;\n for (int i = 0; i < 4; i++) { vec2 e = texelFetch(sun_t, clamp(b + ivec2(i & 1, i >> 1), ivec2(0), ivec2(1023)), 0).rg; e = clamp((e - 0.3) / 0.6, 0.0, 1.0); float d = (floor(e.x * 127.0 + 0.5) * 128.0 + floor(e.y * 127.0 + 0.5)) / 16383.0; r[i] = q.z - 0.0035 > d ? 0.0 : 1.0; }\n return mix(mix(r.x, r.y, f.x), mix(r.z, r.w, f.x), f.y);\n}\n" + code.substr(i1)
	code = code.replace("	ALBEDO = col;\n	ROUGHNESS = rough;", "	vec3 L = sunny(wn, sun_at(wp + wn * 0.12) * 0.86 + 0.14);\n	if (dist < 120.0) { for (int i = 0; i < 8; i++) { if (i >= ntorch) { break; } vec3 d = torch[i] - wp; float q = dot(d, d) / 56.0; if (q < 1.0) { L += vec3(1.0, 0.34, 0.066) * 1.8 * glow * (1.0 - q) * (1.0 - q) * max(dot(normalize(d), wn) * 0.6 + 0.4, 0.0); } } }\n	ALBEDO = col * pow(L, vec3(0.4545));")
	castle_mat = _mat(code, { team = RED, grain = grain })
	door_mat = castle_mat.duplicate()
	var flames := []
	var flags := []
	var sides := [Vector2(-1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(1, 0)]
	for si in 4:
		var n: Vector2 = sides[si]
		var t := Vector2(0, 1) if n.x != 0.0 else Vector2(1, 0)
		for i in 3:
			var mid := c + n * hh + t * (-hh + (i + 0.5) * ln)
			var gate := si == 0 and i == 1
			var at := Transform3D(Basis(Vector3.UP, atan2(n.x, n.y)), Vector3(mid.x, terr.hv(mid) - 0.1, mid.y))
			var root: Node3D
			var leaves := []
			if gate:
				root = Node3D.new(); add_child(root); root.transform = at
				_stone(Castle.gatehouse(6.0, wall_h, 3.0), at)
				var piece := (ln - 13.6) * 0.5
				for sgn in [-1.0, 1.0]:
					var o := Vector3(sgn * (6.8 + piece * 0.5), 0, 0)
					_stone(Castle.wall_seg(piece + 0.1, wall_h, 3.0), at * Transform3D(Basis.IDENTITY, o))
					for q: Vector3 in Castle.wall_torches(piece + 0.1, wall_h, 3.0): flames.append(at * (o + q))
				for q: Vector3 in Castle.gate_torches(6.0, wall_h, 3.0): flames.append(at * q); torch_at.append(at * q)
				for sgn in [-1.0, 1.0]: flags.append(at * Vector3(sgn * 4.9, wall_h + 9.0, 0.4))
				for k in 2:
					var leaf := Node3D.new(); root.add_child(leaf); leaf.position = Vector3(-3.0 if k == 0 else 3.0, 0, 0.6)
					var lm := MeshInstance3D.new(); lm.mesh = Castle.gate_leaf(3.0, wall_h - 0.3, k == 1); lm.material_override = door_mat; lm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; leaf.add_child(lm)
					leaves.append(leaf)
			else:
				_stone(Castle.wall_seg(ln + 0.05, wall_h, 3.0), at)
				if (si + i) % 2 == 0:
					for q: Vector3 in Castle.wall_torches(ln + 0.05, wall_h, 3.0): flames.append(at * q)
			walls.append({ "mid": mid, "n": n, "t": t, "a": mid - t * ln * 0.5, "b": mid + t * ln * 0.5, "hp": 1.0, "max": 1.0, "gate": gate, "node": root, "leaves": leaves, "broken": false })
	var pts := [c + Vector2(-hh, -hh), c + Vector2(-hh, hh), c + Vector2(hh, -hh), c + Vector2(hh, hh)]
	if siege_lv >= 3: pts.append_array([c + Vector2(0, -hh), c + Vector2(0, hh), c + Vector2(hh, 0)])
	if siege_lv >= 5: pts.append_array([c + Vector2(-hh, -hh / 3.0), c + Vector2(-hh, hh / 3.0)])
	var th := wall_h + 3.5
	var tmesh := Castle.round_tower(th, 3.2)
	for p in pts:
		var at := Transform3D(Basis(Vector3.UP, atan2((p - c).x, (p - c).y)), Vector3(p.x, terr.hv(p) - 0.1, p.y))
		_stone(tmesh, at)
		flags.append(at * Vector3(0.05, th + 7.4, 0))
		for q: Vector3 in Castle.tower_torches(th, 3.2): flames.append(at * q)
	var pal := Transform3D(Basis.IDENTITY, Vector3(c.x + 4.0, gy, c.y))
	_stone(Castle.palace(siege_lv), pal)
	for q: Vector3 in Castle.palace_flags(siege_lv): flags.append(pal * q)
	for q: Vector3 in Castle.palace_lanterns(siege_lv): flames.append(pal * q); if torch_at.size() < 8: torch_at.append(pal * q)
	var home := Transform3D(Basis.IDENTITY, Vector3(c.x, gy, c.y))
	var tn: Array = Castle.town(hh, siege_lv)
	_stone(tn[0], home)
	_stone(Castle.clutter(hh, siege_lv), home).visibility_range_end = 120.0
	for k in mini(tn[1].size(), 3): chimneys.append(home * tn[1][k])
	var mo: Array = Castle.moat(hh + MOAT_IN, hh + MOAT_OUT, BRIDGE_HW)
	_solid(mo[0], castle_mat, home)
	var wm: ShaderMaterial = water_mat.duplicate()
	wm.set_shader_parameter("deep", Vector3(0.05, 0.1, 0.09)); wm.set_shader_parameter("shallow", Vector3(0.12, 0.2, 0.15)); wm.set_shader_parameter("skyc", Vector3(0.36, 0.46, 0.5))
	_solid(mo[1], wm, home)
	_stone(Castle.bridge(hh + MOAT_IN, hh + MOAT_OUT, BRIDGE_HW, 0.75), home)
	terr.deck_rect = Rect2(c.x - hh - MOAT_OUT - 1.4, c.y - BRIDGE_HW, MOAT_OUT - MOAT_IN + 2.8, BRIDGE_HW * 2.0)
	terr.deck_y = gy + 0.73
	_scatter(Castle.flag_cloth(), flags.map(func(p): return Transform3D(Basis(Vector3.UP, -0.5).scaled(Vector3.ONE * 1.3), p)), false, _mat(Castle.FLAG_SHADER.replace("render_mode cull_disabled;", "render_mode cull_disabled, unshaded;").replace("* shade;", "* shade * 0.95;"), { team = RED }))
	_scatter(Castle.flame(), flames.map(func(p): return Transform3D(Basis.IDENTITY, p)), false, _mat(Castle.FLAME_SHADER))
	for m in [castle_mat, door_mat]: m.set_shader_parameter("torch", torch_at); m.set_shader_parameter("ntorch", torch_at.size())
	for q in [[Castle.chunk(), Color(0.55, 0.51, 0.44)], [Castle.plank(1.6), Color(0.40, 0.26, 0.14)]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = q[0]; mm.instance_count = 48; mm.visible_instance_count = 0; mm.custom_aabb = AABB(Vector3(-300, -5, -300), Vector3(600, 60, 600))
		var bm := _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, skip_vertex_transform;\n" + lit() + "uniform vec3 tone; uniform highp float u_time; varying vec3 wp;\nvoid vertex() {\n mat4 M = MODEL_MATRIX; vec3 o = vec3(M[0][0], M[0][1], M[0][2]); vec3 s = vec3(M[1][0], M[1][1], M[1][2]);\n float t = u_time - M[3][0]; float q = clamp(t, 0.0, M[3][1]); vec2 r = vec2(M[2][0], M[2][1]) * q + M[2][2];\n vec3 v = VERTEX; if (t > 12.0) { v = vec3(0.0); }\n v.yz = mat2(vec2(cos(r.x), sin(r.x)), vec2(-sin(r.x), cos(r.x))) * v.yz; v.xz = mat2(vec2(cos(r.y), sin(r.y)), vec2(-sin(r.y), cos(r.y))) * v.xz;\n wp = o + s * q - vec3(0.0, 7.0 * q * q + max(t - 10.0, 0.0) * 0.25, 0.0) + v; VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;\n}\nvoid fragment() { vec3 n = normalize(cross(dFdx(wp), dFdy(wp))); if (dot(n, wp - CAMERA_POSITION_WORLD) > 0.0) { n = -n; } ALBEDO = lit(pow(tone, vec3(2.2)), n, 1.0); }\n", { tone = Vector3(q[1].r, q[1].g, q[1].b) })
		_mminst(mm, bm); bits.append([mm, 0]); bit_mats.append(bm)
	# the ram
	var rn := _solid(_one(Meshes.ram(BLUE), BLUE), prop_mat); rn.scale = Vector3.ONE * 1.2
	var lg := MeshInstance3D.new(); lg.mesh = _one(Meshes.ram_log(), BLUE); lg.material_override = prop_mat; lg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; rn.add_child(lg); lg.position = Vector3(0, 1.9, -0.6)
	var rp := Vector2(-94, c.y + 22)
	ram = { "pos": rp, "node": rn, "log": lg, "hp": 1.0, "cd": 1.0, "alive": true, "mode": "auto", "tgt": rp }
	rn.position = Vector3(rp.x, terr.hv(rp), rp.y); rn.rotation.y = PI / 2.0

func _stone(mesh: Mesh, at: Transform3D) -> MeshInstance3D:
	var mi := _solid(mesh, castle_mat, at, true); castle_parts.append(mi); return mi

# ---------------------------------------------------------------------------------------------------- painted once
# Two pictures of the ground from straight above, with the sun and the shadows of everything that stands still.
# For a siege also the distance from the sun, so that the castle throws shadows on itself.
var ovens: Array = []
func bake_start() -> void:
	RenderingServer.directional_shadow_atlas_set_size(4096, true)
	_oven(Vector2i(2048, 1490), INNER)
	_oven(Vector2i(1024, 757), Rect2(-Terrain.HX, -Terrain.HZ, Terrain.HX * 2, Terrain.HZ * 2))
	if siege:
		var v := _viewport(Vector2i(1024, 1024))
		var c := Vector3(ENEMY_HOME.x, terr.hv(ENEMY_HOME) + 6.0, ENEMY_HOME.y)
		var cm := Camera3D.new(); cm.projection = Camera3D.PROJECTION_ORTHOGONAL; cm.size = 92.0; cm.near = 1.0; cm.far = 161.0; v.add_child(cm)
		cm.look_at_from_position(c - sun_dir * 80.0, c, Vector3.UP); cm.current = true
		var dm := _mat("shader_type spatial;\nrender_mode cull_disabled, unshaded, fog_disabled;\nvarying float d;\nvoid vertex() { d = -(MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).z; }\nvoid fragment() { float q = floor(clamp((d - 1.0) / 160.0, 0.0, 1.0) * 16383.0); vec2 e = vec2(floor(q / 128.0), mod(q, 128.0)) / 127.0 * 0.6 + 0.3; ALBEDO = vec3(e, 0.0); }\n")
		for q: MeshInstance3D in castle_parts:
			var m := MeshInstance3D.new(); m.mesh = q.mesh; m.transform = q.transform; m.material_override = dm; v.add_child(m)
		var bg := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.9, 0.9, 0); bg.environment = e; v.add_child(bg)
		# world -> picture (x, y down, depth)
		var P := Projection(Vector4(1 / 92.0, 0, 0, 0), Vector4(0, -1 / 92.0, 0, 0), Vector4(0, 0, -1 / 160.0, 0), Vector4(0.5, 0.5, -1 / 160.0, 1)) * Projection(cm.transform.affine_inverse())
		for m in [castle_mat, door_mat]: m.set_shader_parameter("sun_m", P)

func _viewport(s: Vector2i) -> SubViewport:
	var v := SubViewport.new(); v.own_world_3d = true; v.size = s; v.render_target_update_mode = SubViewport.UPDATE_ALWAYS; v.positional_shadow_atlas_size = 0
	add_child(v); ovens.append(v); return v
func _oven(s: Vector2i, r: Rect2) -> void:
	var v := _viewport(s)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = r.size.y; c.near = 1.0; c.far = 330.0; v.add_child(c)
	c.position = Vector3(r.get_center().x, 200, r.get_center().y); c.rotation.x = -PI / 2; c.current = true
	var sun := DirectionalLight3D.new(); sun.rotation = Vector3(deg_to_rad(-38), deg_to_rad(-38), 0); sun.light_color = Color(1.0, 0.94, 0.84); sun.light_energy = 1.15; sun.shadow_enabled = true; sun.shadow_opacity = 0.82
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sun.directional_shadow_max_distance = 330.0; v.add_child(sun)
	var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.66, 0.72, 0.8); e.ambient_light_energy = 0.55; e.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var we := WorldEnvironment.new(); we.environment = e; v.add_child(we)
	var g := MeshInstance3D.new(); g.mesh = ground_mi.mesh; var m := ShaderMaterial.new(); m.shader = ground_full
	m.set_shader_parameter("water_y", Terrain.WATER_Y); m.set_shader_parameter("home_a", PLAYER_HOME); m.set_shader_parameter("home_b", ENEMY_HOME); g.material_override = m; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; v.add_child(g)
	for q: GeometryInstance3D in casters:
		var d: GeometryInstance3D = q.duplicate(); d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; d.material_override = null; v.add_child(d)

func bake_end() -> void:
	var names := ["near_t", "wide_t"]
	for i in ovens.size():
		var im: Image = ovens[i].get_texture().get_image()
		if i < 2:
			im.convert(Image.FORMAT_RGB8); im.generate_mipmaps()
			(ground_mi.material_override as ShaderMaterial).set_shader_parameter(names[i], ImageTexture.create_from_image(im))
		else:
			if OS.has_environment("SUNPNG"): im.save_png("/tmp/god/out/sun.png")
			im.convert(Image.FORMAT_RG8)
			for m in [castle_mat, door_mat]: m.set_shader_parameter("sun_t", ImageTexture.create_from_image(im))
		ovens[i].queue_free()
	ovens.clear(); casters.clear(); castle_parts.clear(); ground_full = null
	RenderingServer.directional_shadow_atlas_set_size(256, true)
