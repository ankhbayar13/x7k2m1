import re
k=open('/tmp/god/war/keep.gd').read()
def sub(a,b,n=1):
    global k
    assert a in k,a[:80]; k=k.replace(a,b) if n==0 else k.replace(a,b,n)
# --- head: no UI
i=k.index('var font: FontFile'); j=k.index('class Reg'); 
if j<i: j=k.index('\nfunc ',i)
k=k[:i]+k[j:]
for v in ['var lbl_stage: Label\n','var lbl_goal: Label\n','var skill_btns: Array = []\n','var result_btn: Button\n','var tac_btns := { }\n','var hero_bar: ProgressBar\n','static var demo_siege := false\n','var reported := false\n']: sub(v,'')
k=re.sub(r'const DEMO_CFG := .*\n','',k); k=re.sub(r'const TACTICS := .*\n','',k); k=re.sub(r'const VIEWS := \[.*?\n\]\n','',k,flags=re.S)
sub('static var map_idx := 0','var map_idx := 0')
sub('	func nfig() -> int:','''	# drawing: where every soldier was drawn last, and the ready numbers for the graphics chip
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

	func nfig() -> int:''')
# --- the rest
k=re.sub(r'\n\t+print\("(BREAK|STAGE|RAM|CAT)[^\n]*','',k)
sub('''	if lbl_stage:
		lbl_stage.text = titles[n]
		lbl_stage.modulate.a = 1.0
		stage_t = 3.5
	if lbl_goal:
		lbl_goal.text = "Зорилт: " + goals[n]
''','''	stage_name = titles[n]; goal_name = goals[n]; stage_t = 3.5
''')
sub('''	if stage_t > 0.0 and lbl_stage:
		stage_t -= dt
		if stage_t < 0.8:
			lbl_stage.modulate.a = maxf(stage_t / 0.8, 0.0)
''','')
sub('''		var mi := MeshInstance3D.new()
		mi.mesh = Meshes.rock()
		mi.material_override = prop_mat
		add_child(mi)
''','''		var mi := _stone_node()
''')
sub('_refresh_sel()\n','',0) if False else None
k=re.sub(r'\t+_refresh_sel\(\)\n','',k)
k=k.replace('float(KIND[r.kind]["range"]) > 0.0','r.ranged')
k=k.replace('t_dist = clampf(t_dist, 40.0, 80.0)','t_dist = clampf(t_dist, 40.0, 80.0)')
# one key per side and kind is made once
sub('''func _key(side: int, kind: String) -> String:
	return str(side) + ":" + kind''','''const KEYS := [{ "inf": "0:inf", "arch": "0:arch", "cav": "0:cav", "heavy": "0:heavy" }, { "inf": "1:inf", "arch": "1:arch", "cav": "1:cav", "heavy": "1:heavy" }]
func _key(side: int, kind: String) -> String:
	return KEYS[side][kind]''')
sub('	r.target_pos = pos\n	var n := r.nfig()','	r.target_pos = pos\n	r.ranged = float(KIND[kind]["range"]) > 0.0\n	var n := r.nfig()')
sub('	r.state = big.state\n','	r.state = big.state\n	r.ranged = big.ranged\n')
# taps come in as a ray
sub('''func _tap(pos: Vector2) -> void:
	if over:
		return
	var o := cam.project_ray_origin(pos)
	var d := cam.project_ray_normal(pos)
	var hv = terr.ray_hit(o, d)
	if hv == null:
		return
	var hit3: Vector3 = hv
	var hit := terr.clamp_pos(Vector2(hit3.x, hit3.z))
''','''func tap(o: Vector3, d: Vector3) -> void:
	if over:
		return
	var hv = terr.ray_hit(o, d)
	if hv == null:
		return
	var hit3: Vector3 = hv
	var hit := terr.clamp_pos(Vector2(hit3.x, hit3.z))
''')
sub('func _zoom(f: float)','func zoom(f: float)'); sub('func _pan(rel: Vector2)','func pan(rel: Vector2)')
for a in ['order','tactic','cast','pick_kind','pick_size','recall','pick_ram','charge_all','fmt','real']: k=re.sub(r'\b_%s\('%a,a+'(',k)
# the ground height is read once per wall hit, falling pieces are drawn by the graphics chip
sub('func _wall_impact(hit: Vector3)','func _wall_impact(hit: Vector3)')
k=k.replace('_fling(chunk_mesh, ','_fling(0, ').replace('_fling(plank_mesh, ','_fling(1, ').replace(', door_mat)\n',')\n')
sub('''	else:
		var node: MeshInstance3D = seg["node"]
		node.mesh = Meshes.rubble(castle_h * 2.0 / 3.0, 3.0)
		_toast("Хэрэм нурлаа! Цайз руу ор!")
''','')
# engagement and duels on two different ticks
sub('		r.was_eng = r.n_eng > 0\n	_plan_duels()\n','		r.was_eng = r.n_eng > 0\n')
sub('const NEAR_DIST := 40.0','const NEAR_DIST := 32.0'); sub('const NEAR_CAP := 70','const NEAR_CAP := 40')
for v in ['hero_mm','hero_mat','unit_mm','near_mm','dead_mm','dead_next','dying','fading','dust_fx','dust_tex','dust_mat','arrows','effects_alive','unit_mat','chunk_mesh','plank_mesh','torch_lights','debris','ui_root','units_of_']:
    k=re.sub(r'(?m)^var %s\b.*\n'%v,'',k)
k=k.replace('_apply_camera(false)','_apply_camera()').replace(' and effects_alive < 10','')
new=open('/tmp/god/war/new.gd').read()+'\n'+open('/tmp/god/war/view.gd').read()
open('/tmp/god/project/b_main.gd','w').write(re.sub(r'\n{3,}','\n\n',k).rstrip()+'\n\n'+new)
