extends Node3D

const COUNTRY_DATA_PATH := "res://data/world_countries.json"
const WORLD_SCALE := 0.005

var map_camera: Camera3D

func _ready() -> void:
	_build_environment()
	_build_world_map()
	_build_camera()
	_build_ui()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.08, 0.12, 0.16)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.8, 0.82, 0.78)
	env.ambient_light_energy = 1.0
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 1.1
	add_child(sun)

func _build_world_map() -> void:
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(110, 65)
	ground.mesh = plane
	var ground_material := StandardMaterial3D.new()
	ground_material.albedo_color = Color(0.28, 0.36, 0.25)
	ground_material.roughness = 1.0
	ground.material_override = ground_material
	add_child(ground)

	var file := FileAccess.open(COUNTRY_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("World country data not found: " + COUNTRY_DATA_PATH)
		return
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("World country data is not a JSON object.")
		return
	var countries = parsed.get("countries", [])
	if typeof(countries) != TYPE_ARRAY:
		push_error("World country list is invalid.")
		return

	for country in countries:
		if typeof(country) != TYPE_DICTIONARY:
			continue
		var x := float(country.get("x", 0)) * WORLD_SCALE
		var z := float(country.get("y", 0)) * WORLD_SCALE
		var marker := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.34 if int(country.get("mn", 0)) == 1 else 0.24
		sphere.height = sphere.radius * 2.0
		marker.mesh = sphere
		marker.position = Vector3(x, 0.35, z)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color.from_string(str(country.get("c", "#d4a017")), Color.GOLD)
		material.roughness = 0.65
		marker.material_override = material
		marker.name = "Country_" + str(country.get("n", "Unknown")).replace(" ", "_")
		add_child(marker)

		var label := Label3D.new()
		label.text = str(country.get("n", ""))
		label.position = Vector3(x, 0.8, z)
		label.font_size = 28 if int(country.get("mn", 0)) == 1 else 20
		label.pixel_size = 0.012
		label.outline_size = 5
		label.modulate = Color(1.0, 0.92, 0.72) if int(country.get("mn", 0)) == 1 else Color(0.9, 0.9, 0.82, 0.82)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)

func _build_camera() -> void:
	map_camera = Camera3D.new()
	map_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	map_camera.size = 92.0
	map_camera.position = Vector3(0, 75, 0)
	map_camera.rotation_degrees = Vector3(-90, 0, 0)
	map_camera.current = true
	add_child(map_camera)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var title := Label.new()
	title.text = "ТАЛ НУТГИЙН ХААН · ДЭЛХИЙН АЯН"
	title.position = Vector2(20, 18)
	title.add_theme_font_size_override("font_size", 24)
	layer.add_child(title)

	var hint := Label.new()
	hint.text = "75 улсын өгөгдөл · Веб хувилбарын координат"
	hint.position = Vector2(20, 52)
	hint.add_theme_font_size_override("font_size", 15)
	layer.add_child(hint)

	var back := Button.new()
	back.text = "‹ ТОСГОН РУУ"
	back.position = Vector2(20, 92)
	back.size = Vector2(170, 48)
	back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main.tscn"))
	layer.add_child(back)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			map_camera.size = maxf(35.0, map_camera.size - 6.0)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			map_camera.size = minf(130.0, map_camera.size + 6.0)
