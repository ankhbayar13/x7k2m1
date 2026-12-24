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

	func nfig() -> int:
		if count < 0.5:
			return 0
		return int(ceil(count / 10.0))

	func dir() -> Vector2:
		return Vector2(cos(facing), sin(facing))

	func radius() -> float:
		return sqrt(float(max(nfig(), 1))) * float(KIND[kind]["sp"]) * 0.55 + 0.8

static var map_idx := 0
var terr: Terrain
var regs: Array[Reg] = []
var rng := RandomNumberGenerator.new()

var unit_mm := { }
var near_mm := { }
var dead_mm := { }
var dead_next := { }
var dying: Array = []
var fading: Array = []
const CORPSE_STAY := 16.0
var units_of := { }
var anim_clock := 0.0
const UNIT_SCALE := 1.2
const NEAR_DIST := 40.0
const NEAR_CAP := 70
var arrow_mm: MultiMesh
var arrows: Array = []
var rocks: Array = []
var effects_alive := 0
var unit_mat: ShaderMaterial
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
var hero_mm: MultiMesh
var hero_mat: ShaderMaterial
var hero_bar: ProgressBar
const HERO_SCALE := 1.45

var dust_fx := { }
var dust_tex: Texture2D
var dust_mat: StandardMaterial3D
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
var reported := false
var won := false
var timed_out := false
var result_btn: Button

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
var skill_btns: Array = []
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

var tac_btns := { }
const TACTICS := [["encircle", "◎ Бүслэх"], ["flank", "↷ Жигүүр"], ["feign", "↶ Хуурамч\nухралт"], ["wedge", "▲ Шаантаг"], ["shield", "▣ Хамгаалалт"]]

static var demo_siege := false
const DEMO_CFG := "{\"map\": 0, \"hero\": \"Чингис хаан\", \"lv\": 5, \"enemy\": \"Цайзат хот\", \"my\": {\"inf\": 2207, \"cav\": 1931, \"arch\": 1379}, \"en\": {\"heavy\": 920, \"inf\": 805, \"arch\": 575}, \"mypow\": 19136.0, \"enpow\": 14720.0, \"st\": {\"my\": {\"inf\": {\"n\": 2207.018666666667, \"hp\": 117877.76000000004, \"atk\": 3444.4800000000005, \"cd\": 1.0}, \"cav\": {\"n\": 1931.141333333333, \"hp\": 93766.4, \"atk\": 3348.7999999999997, \"cd\": 0.9}, \"arch\": {\"n\": 1379.3866666666665, \"hp\": 53580.8, \"atk\": 2631.2000000000007, \"cd\": 1.3}}, \"en\": {\"heavy\": {\"n\": 920.0, \"hp\": 140134.4, \"atk\": 2649.6000000000004, \"cd\": 1.3}, \"inf\": {\"n\": 805.0, \"hp\": 79340.80000000002, \"atk\": 2318.4, \"cd\": 1.0}, \"arch\": {\"n\": 575.0, \"hp\": 41216.0, \"atk\": 2024.0, \"cd\": 1.3}}}, \"e0\": 260691.2, \"hq\": 78207, \"hatk\": 1435.2, \"sk\": [{\"k\": \"might\", \"n\": \"Хүч нэмэх\", \"cd\": 20, \"m\": 1, \"c\": 0}, {\"k\": \"volley\", \"n\": \"Сумны бороо\", \"cd\": 25, \"m\": 1, \"c\": 0}], \"skb\": 10, \"cat\": {\"n\": 2, \"hp\": 13034.560000000001, \"dmg\": 3128.2944}, \"dm\": 0.26, \"tmax\": 300, \"siege\": {\"lv\": 3}}"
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
var lbl_stage: Label
var lbl_goal: Label
var stage_t := 0.0
var tower_dmg := 0.0
var ram_dmg := 0.0
var ram_hp := 0.0
var ram_sel := false

var castle_mat: ShaderMaterial
var door_mat: ShaderMaterial
var water_mat: ShaderMaterial
var scar_pts := PackedVector4Array()
var torch_lights: Array = []
var debris: Array = []
var chunk_mesh: ArrayMesh
var plank_mesh: ArrayMesh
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
const VIEWS := [
	[0.0, 0.95, 128.0, Vector3(0, 0, 0)],
	[0.0, 1.48, 175.0, Vector3(0, 0, 0)],
	[-1.25, 0.32, 70.0, Vector3(-45, 0, -5)],
	[0.55, 0.28, 38.0, Vector3(-10, 0, -15)],
	[2.6, 0.55, 95.0, Vector3(20, 0, -5)],
]
var touches := { }
var touch_start := { }
var touch_time := 0.0
var multi_touch := false
var pinch_d := 0.0
var pinch_mid := Vector2.ZERO
var mouse_btn := 0
var mouse_moved := 0.0
var mouse_down_pos := Vector2.ZERO

var font: FontFile
var font_serif: FontFile
var ui_root: Control
var ui_block: Array = []
var lbl_my: Array = []
var lbl_en: Array = []
var lbl_pow := []
var bar_pow := []
var lbl_timer: Label
var lbl_toast: Label
var toast_t := 0.0
var lbl_groups: Label
var lbl_cmd_hp: Label
var bar_cmd_hp: ProgressBar
var icon_lbl := { }
var icon_bar := { }
var type_btns := { }
var size_btns := { }
var hq_box: Control
var hq_bar: ProgressBar
var result_panel: Panel
var result_title: Label
var result_sub: Label
var hint: Label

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
	var n := r.nfig()
	r.figs.resize(n)
	r.jit.resize(n)
	var sp: float = KIND[kind]["sp"]
	for j in n:
		r.jit[j] = Vector2(rng.randf_range(-0.22, 0.22), rng.randf_range(-0.22, 0.22)) * sp
	regs.append(r)
	_layout(r, 1000.0)
	return r

func _key(side: int, kind: String) -> String:
	return str(side) + ":" + kind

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
	elif r.dust_cd <= 0.0 and effects_alive < 10:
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
	elif r.dust_cd <= 0.0 and effects_alive < 10:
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
	var ranged := float(KIND[r.kind]["range"]) > 0.0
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
					print("CAT broken t=", snappedf(elapsed, 0.1))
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
		var mi := MeshInstance3D.new()
		mi.mesh = Meshes.rock()
		mi.material_override = prop_mat
		add_child(mi)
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
		_charge_all()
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

func _order(state: String) -> void:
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

func _charge_all() -> void:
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

func _tap(pos: Vector2) -> void:
	if over:
		return
	var o := cam.project_ray_origin(pos)
	var d := cam.project_ray_normal(pos)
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
	_apply_camera(false)

func _cam_pitch(d: float) -> float:
	return lerpf(0.66, 1.0, clampf((d - 28.0) / 150.0, 0.0, 1.0))

func _zoom(f: float) -> void:
	t_dist = clamp(t_dist * f, 28.0, 200.0)

func _pan(rel: Vector2) -> void:
	var right := Vector3(cos(t_yaw), 0, -sin(t_yaw))
	var fwd := Vector3(-sin(t_yaw), 0, -cos(t_yaw))
	var s := t_dist * 0.0022
	cam_follow = ""
	t_pivot += (-right * rel.x + fwd * rel.y) * s
	t_pivot.x = clamp(t_pivot.x, -140.0, 140.0)
	t_pivot.z = clamp(t_pivot.z, -90.0, 90.0)

func _pick_kind(k: String) -> void:
	ram_sel = false
	sel_kind = "" if sel_kind == k else k
	last_key = ""
	_refresh_sel()
	cam_follow = sel_kind
	if cam_follow != "" and _sum(PLAYER, k) >= 0.5:
		t_dist = clampf(t_dist, 40.0, 80.0)
		_toast("Сонгосон: " + _sel_name() + " · камер дагана (хуруугаар зөөвөл зогсоно)")
	else:
		cam_follow = ""
		_toast("Сонгосон: " + _sel_name())

func _pick_size(n: int) -> void:
	sel_size = n
	ram_sel = false
	if n == 0:
		cam_follow = ""
	last_key = ""
	if n == 0:
		sel_kind = ""
		_refresh_sel()
		_toast("Бүх цэрэг сонгогдлоо · газар дээр дарж илгээ")
		return
	_refresh_sel()
	_toast("Сонгосон: " + _sel_name())

func _recall() -> void:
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

func _cast(i: int) -> void:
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

func _real(n: float) -> float:
	return ceil(maxf(n, 0.0) / sim_scale) if game_mode else ceil(maxf(n, 0.0))

func _fmt(n: float) -> String:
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
		var ranged := float(KIND[r.kind]["range"]) > 0.0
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
	_plan_duels()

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
		var ranged := float(KIND[r.kind]["range"]) > 0.0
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

func _tactic(t: String) -> void:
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
	var ranged := float(KIND[r.kind]["range"]) > 0.0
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
	var ranged := float(KIND[r.kind]["range"]) > 0.0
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
	if float(KIND[r.kind]["range"]) > 0.0:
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
	print("BREAK ", "gate" if seg["gate"] else "wall", " t=", snappedf(elapsed, 0.1))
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
			_fling(plank_mesh, at, Vector3(-n0.x, 0, -n0.y) * rng.randf_range(2.0, 6.0) + Vector3(rng.randf_range(-1, 1), rng.randf_range(2.0, 5.0), rng.randf_range(-1, 1)), door_mat)
		_puff(Vector3(mid.x, terr.hv(mid) + 2.0, mid.y), 7.0)
		_toast("Хаалга эвдэрлээ! Цайз руу ор!")
	else:
		var node: MeshInstance3D = seg["node"]
		node.mesh = Meshes.rubble(castle_h * 2.0 / 3.0, 3.0)
		_toast("Хэрэм нурлаа! Цайз руу ор!")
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
	print("STAGE ", n, " t=", snappedf(elapsed, 0.1))
	var titles := ["", "1-р шат · Хээрийн тулаан", "2-р шат · Хаалга эвд", "3-р шат · Ордон эзэл"]
	var goals := ["", "Цайзын гадна байгаа дайсны цэргийг устга", "Катапульт, хуцаар хаалгыг эвд (хэрмээр гарахгүй)", "Цайз руу орж хамгаалагчдыг дийлээд ордныг эзэл"]
	if lbl_stage:
		lbl_stage.text = titles[n]
		lbl_stage.modulate.a = 1.0
		stage_t = 3.5
	if lbl_goal:
		lbl_goal.text = "Зорилт: " + goals[n]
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
	if stage_t > 0.0 and lbl_stage:
		stage_t -= dt
		if stage_t < 0.8:
			lbl_stage.modulate.a = maxf(stage_t / 0.8, 0.0)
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
			print("RAM respawn t=", snappedf(elapsed, 0.1))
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
			elif float(KIND[r.kind]["range"]) > 0.0:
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
			_refresh_sel()
		_dust(Vector3(p.x, terr.stand(p) + 1.5, p.y), Color(0.45, 0.33, 0.2), 24, 5.0)
		_toast("Хуц эвдэрлээ!")
		print("RAM destroyed t=", snappedf(elapsed, 0.1))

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

func _pick_ram() -> void:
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
	_refresh_sel()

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
		_fling(chunk_mesh, at + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.4, 0.4), rng.randf_range(-0.6, 0.6)), v)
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
		_fling(plank_mesh, at, Vector3(n.x, 0, n.y) * rng.randf_range(1.0, 3.0) + Vector3(0, rng.randf_range(2.0, 4.0), 0), door_mat)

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
		if hero_hit_cd <= 0.0 and effects_alive < 10:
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
