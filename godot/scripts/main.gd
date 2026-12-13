extends Node3D

const MOVE_SPEED := 5.0
const ATTACK_RANGE := 3.0

var hero: CharacterBody3D
var enemy: Node3D
var move_vector := Vector2.ZERO
var attack_timer := 0.0
var enemy_hp := 100
var status_label: Label

func _ready() -> void:
	GameState.load_game()
	_build_world()
	_build_hero()
	_build_enemy()
	_build_camera()
	_build_mobile_ui()

func _physics_process(delta: float) -> void:
	attack_timer = maxf(0.0, attack_timer - delta)
	if not is_instance_valid(hero):
		return
	var direction := Vector3(move_vector.x, 0.0, move_vector.y)
	if direction.length() > 1.0:
		direction = direction.normalized()
	hero.velocity.x = direction.x * MOVE_SPEED
	hero.velocity.z = direction.z * MOVE_SPEED
	if direction.length() > 0.05:
		hero.look_at(hero.global_position + direction, Vector3.UP)
	hero.velocity.y -= 18.0 * delta
	hero.move_and_slide()
	if hero.global_position.y < -5.0:
		hero.global_position = Vector3(0, 1, 5)

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.79, 0.82)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)

	var ground := StaticBody3D.new()
	ground.name = "Grassland"
	var ground_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	ground_mesh.mesh = plane
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.43, 0.55, 0.27)
	grass.roughness = 1.0
	ground_mesh.material_override = grass
	ground.add_child(ground_mesh)
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(100, 0.2, 100)
	ground_collision.shape = ground_shape
	ground_collision.position.y = -0.1
	ground.add_child(ground_collision)
	add_child(ground)

	# Central dirt road and a Mongolian ger as the first scene landmarks.
	var road := MeshInstance3D.new()
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(9, 0.06, 65)
	road.mesh = road_mesh
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.63, 0.48, 0.29)
	road.material_override = road_mat
	road.position = Vector3(0, 0.03, 0)
	add_child(road)
	_add_ger(Vector3(0, 0, -7))
	for i in range(18):
		var tree := _make_tree()
		var side := -1.0 if i % 2 == 0 else 1.0
		tree.position = Vector3(side * (12.0 + float(i % 4) * 2.0), 0, -22.0 + float(i) * 2.7)
		add_child(tree)

func _add_ger(at: Vector3) -> void:
	var ger := Node3D.new()
	ger.position = at
	var wall := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 2.5
	cylinder.bottom_radius = 2.8
	cylinder.height = 2.1
	cylinder.radial_segments = 12
	wall.mesh = cylinder
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.83, 0.79, 0.68)
	wall.material_override = wall_mat
	wall.position.y = 1.05
	ger.add_child(wall)
	var roof := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.12
	cone.bottom_radius = 2.65
	cone.height = 1.15
	cone.radial_segments = 12
	roof.mesh = cone
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.56, 0.31, 0.19)
	roof.material_override = roof_mat
	roof.position.y = 2.65
	ger.add_child(roof)
	add_child(ger)

func _make_tree() -> Node3D:
	var tree := Node3D.new()
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.18
	trunk_mesh.bottom_radius = 0.25
	trunk_mesh.height = 1.8
	trunk.mesh = trunk_mesh
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.29, 0.19, 0.12)
	trunk.material_override = bark
	trunk.position.y = 0.9
	tree.add_child(trunk)
	for level in range(3):
		var crown := MeshInstance3D.new()
		var cone := CylinderMesh.new()
		cone.top_radius = 0.0
		cone.bottom_radius = 1.15 - float(level) * 0.23
		cone.height = 1.7
		cone.radial_segments = 7
		crown.mesh = cone
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.13, 0.29 + float(level) * 0.04, 0.17)
		crown.material_override = leaves
		crown.position.y = 1.8 + float(level) * 0.75
		tree.add_child(crown)
	return tree

func _build_hero() -> void:
	hero = CharacterBody3D.new()
	hero.name = "ChinggisKhaan"
	hero.position = Vector3(0, 1, 5)
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.42
	capsule.height = 2.0
	collision.shape = capsule
	hero.add_child(collision)
	_add_humanoid(hero, Color(0.08, 0.14, 0.27), true)
	add_child(hero)

func _build_enemy() -> void:
	enemy = Node3D.new()
	enemy.name = "EnemyGuard"
	enemy.position = Vector3(2.8, 0, 2.0)
	_add_humanoid(enemy, Color(0.48, 0.10, 0.08), false)
	add_child(enemy)

func _add_humanoid(parent: Node3D, tunic_color: Color, is_khan: bool) -> void:
	var tunic := StandardMaterial3D.new()
	tunic.albedo_color = tunic_color
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.73, 0.48, 0.31)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.16, 0.11, 0.08)
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(0.82, 0.57, 0.19)
	var fur := StandardMaterial3D.new()
	fur.albedo_color = Color(0.79, 0.71, 0.56)
	_box(parent, Vector3(0, 1.0, 0), Vector3(0.82, 0.95, 0.42), tunic)
	_box(parent, Vector3(-0.2, 0.28, 0), Vector3(0.23, 0.58, 0.25), dark)
	_box(parent, Vector3(0.2, 0.28, 0), Vector3(0.23, 0.58, 0.25), dark)
	_sphere(parent, Vector3(0, 1.78, 0), Vector3(0.34, 0.39, 0.31), skin)
	_box(parent, Vector3(0, 1.48, 0.23), Vector3(0.82, 0.16, 0.12), fur if is_khan else gold)
	_box(parent, Vector3(0, 0.82, 0.25), Vector3(0.78, 0.10, 0.08), gold)
	_box(parent, Vector3(-0.49, 1.0, 0), Vector3(0.22, 0.82, 0.25), tunic)
	_box(parent, Vector3(0.49, 1.0, 0), Vector3(0.22, 0.82, 0.25), tunic)
	_box(parent, Vector3(0, 2.13, 0), Vector3(0.72, 0.22, 0.65), dark)
	if is_khan:
		_box(parent, Vector3(0, 2.30, 0), Vector3(0.50, 0.22, 0.48), gold)
		_box(parent, Vector3(-0.15, 1.98, 0.29), Vector3(0.20, 0.06, 0.05), dark)
		_box(parent, Vector3(0.15, 1.98, 0.29), Vector3(0.20, 0.06, 0.05), dark)
		_box(parent, Vector3(0, 1.73, 0.30), Vector3(0.12, 0.20, 0.06), dark)
		_box(parent, Vector3(0.55, 1.25, 0.2), Vector3(0.08, 0.85, 0.08), dark)
		_box(parent, Vector3(0.55, 1.70, 0.2), Vector3(0.12, 0.48, 0.05), gold)

func _box(parent: Node3D, at: Vector3, size: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	mesh_instance.position = at
	parent.add_child(mesh_instance)

func _sphere(parent: Node3D, at: Vector3, scale_value: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh_instance.mesh = mesh
	mesh_instance.scale = scale_value
	mesh_instance.material_override = material
	mesh_instance.position = at
	parent.add_child(mesh_instance)

func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.5, 13.5)
	camera.fov = 48
	add_child(camera)
	camera.look_at(Vector3(0, 1.2, 3), Vector3.UP)

func _build_mobile_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	_make_touch_button(root, "▲", Vector2(78, -172), Vector2(58, 58), Vector2(0, 1), Vector2(0, 1), Vector2(0, 1))
	_make_touch_button(root, "◀", Vector2(18, -112), Vector2(58, 58), Vector2(0, 1), Vector2(0, 1), Vector2(0, 1))
	_make_touch_button(root, "▼", Vector2(78, -112), Vector2(58, 58), Vector2(0, 1), Vector2(0, 1), Vector2(0, 1))
	_make_touch_button(root, "▶", Vector2(138, -112), Vector2(58, 58), Vector2(0, 1), Vector2(0, 1), Vector2(0, 1))
	_make_touch_button(root, "⚔ ЦОХИХ", Vector2(-150, -142), Vector2(130, 90), Vector2(1, 1), Vector2(1, 1), Vector2(1, 1), true)
	var map_button := Button.new()
	map_button.text = "🗺 ДЭЛХИЙН АЯН"
	map_button.anchor_left = 1.0
	map_button.anchor_right = 1.0
	map_button.offset_left = -238
	map_button.offset_top = 18
	map_button.offset_right = -18
	map_button.offset_bottom = 66
	map_button.add_theme_font_size_override("font_size", 18)
	map_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/world_map.tscn"))
	root.add_child(map_button)
	status_label = Label.new()
	status_label.text = "Тал нутгийн хаан · Godot 3D эхлэл"
	status_label.position = Vector2(18, 18)
	status_label.add_theme_font_size_override("font_size", 22)
	root.add_child(status_label)

func _make_touch_button(root: Control, caption: String, offset: Vector2, button_size: Vector2, left_anchor: Vector2, top_anchor: Vector2, bottom_anchor: Vector2, attack := false) -> void:
	var button := Button.new()
	button.text = caption
	button.size = button_size
	button.anchor_left = left_anchor.x
	button.anchor_right = left_anchor.x
	button.anchor_top = top_anchor.y
	button.anchor_bottom = bottom_anchor.y
	button.offset_left = offset.x
	button.offset_top = offset.y
	button.offset_right = offset.x + button_size.x
	button.offset_bottom = offset.y + button_size.y
	button.add_theme_font_size_override("font_size", 18 if attack else 26)
	root.add_child(button)
	if attack:
		button.pressed.connect(_attack)
	else:
		var dir := Vector2.ZERO
		match caption:
			"▲": dir = Vector2(0, -1)
			"▼": dir = Vector2(0, 1)
			"◀": dir = Vector2(-1, 0)
			"▶": dir = Vector2(1, 0)
		button.button_down.connect(func(): move_vector = dir)
		button.button_up.connect(func(): move_vector = Vector2.ZERO)

func _attack() -> void:
	if attack_timer > 0.0 or not is_instance_valid(enemy):
		return
	if hero.global_position.distance_to(enemy.global_position) > ATTACK_RANGE:
		status_label.text = "Дайсан ойр биш байна — сумнуудаар ойрт."
		return
	attack_timer = 0.65
	enemy_hp = maxi(0, enemy_hp - 34)
	status_label.text = "Чингис хаан довтоллоо! Дайсны HP: %d" % enemy_hp
	if enemy_hp == 0:
		enemy.queue_free()
		status_label.text = "ЯЛАЛТ! Дайсны харуул ялагдлаа."


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		GameState.save_game()
