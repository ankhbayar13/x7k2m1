extends Node

signal resources_changed
signal kingdom_changed
signal notification(message: String)

const SAVE_PATH := "user://tal_nutgiin_khaan_save.json"
const SAVE_VERSION := 2

var resources := {
	"food": 176000,
	"water": 6700,
	"stone": 6500,
	"wood": 346000,
	"brick": 506000,
	"gems": 39100,
	"coins": 1000000000
}
var kingdom_level := 1
var player_level := 37
var player_name := "Хаан"
var selected_hero := "Чингис хаан"
var unlocked_chapters: Array[int] = [1]
var completed_quests: Array[String] = []
var army := {"infantry": 0, "cavalry": 0, "archers": 0}

func add_resource(resource_id: String, amount: int) -> void:
	if not resources.has(resource_id):
		push_warning("Unknown resource: " + resource_id)
		return
	resources[resource_id] = maxi(0, int(resources[resource_id]) + amount)
	resources_changed.emit()

func spend_resource(resource_id: String, amount: int) -> bool:
	if amount < 0 or not resources.has(resource_id):
		return false
	if int(resources[resource_id]) < amount:
		notification.emit("Нөөц хүрэлцэхгүй байна.")
		return false
	resources[resource_id] = int(resources[resource_id]) - amount
	resources_changed.emit()
	return true

func save_game() -> bool:
	var data := {
		"save_version": SAVE_VERSION,
		"resources": resources,
		"kingdom_level": kingdom_level,
		"player_level": player_level,
		"player_name": player_name,
		"selected_hero": selected_hero,
		"unlocked_chapters": unlocked_chapters,
		"completed_quests": completed_quests,
		"army": army,
		"building_levels": BuildingSystem.levels,
		"livestock_herds": LivestockSystem.herds
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Save failed: " + str(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return file.get_error() == OK

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Save file is invalid.")
		return false

	# Keep compatibility with version 1 saves; missing fields retain safe defaults.
	var loaded_resources = parsed.get("resources", resources)
	if typeof(loaded_resources) == TYPE_DICTIONARY:
		for resource_id in resources.keys():
			if loaded_resources.has(resource_id):
				resources[resource_id] = maxi(0, int(loaded_resources[resource_id]))
	kingdom_level = maxi(1, int(parsed.get("kingdom_level", kingdom_level)))
	player_level = maxi(1, int(parsed.get("player_level", player_level)))
	player_name = str(parsed.get("player_name", player_name))
	selected_hero = str(parsed.get("selected_hero", selected_hero))

	var chapters = parsed.get("unlocked_chapters", unlocked_chapters)
	if typeof(chapters) == TYPE_ARRAY:
		unlocked_chapters.clear()
		for chapter_id in chapters:
			if int(chapter_id) > 0 and not unlocked_chapters.has(int(chapter_id)):
				unlocked_chapters.append(int(chapter_id))

	var quests = parsed.get("completed_quests", completed_quests)
	if typeof(quests) == TYPE_ARRAY:
		completed_quests.assign(quests)
	var loaded_army = parsed.get("army", army)
	if typeof(loaded_army) == TYPE_DICTIONARY:
		army = loaded_army.duplicate(true)

	var building_levels = parsed.get("building_levels", {})
	if typeof(building_levels) == TYPE_DICTIONARY:
		BuildingSystem.levels = building_levels.duplicate(true)
	var livestock_herds = parsed.get("livestock_herds", {})
	if typeof(livestock_herds) == TYPE_DICTIONARY:
		for animal_id in LivestockSystem.herds.keys():
			if livestock_herds.has(animal_id):
				LivestockSystem.herds[animal_id] = maxi(0, int(livestock_herds[animal_id]))

	resources_changed.emit()
	kingdom_changed.emit()
	return true
