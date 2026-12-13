extends Node
signal resources_changed
signal kingdom_changed
signal notification(message: String)
const SAVE_PATH := "user://tal_nutgiin_khaan_save.json"
var resources := {"food":176000,"water":6700,"stone":6500,"wood":346000,"brick":506000,"gems":39100,"coins":1000000000}
var kingdom_level := 1
var player_level := 37
var player_name := "Хаан"
var selected_hero := "Чингис хаан"
var unlocked_chapters: Array[int] = [1]
var completed_quests: Array[String] = []
var army := {"infantry":0,"cavalry":0,"archers":0}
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
	var data := {"resources":resources,"kingdom_level":kingdom_level,"player_level":player_level,"player_name":player_name,"selected_hero":selected_hero,"unlocked_chapters":unlocked_chapters,"completed_quests":completed_quests,"army":army}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Save failed: " + str(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true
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
	resources = parsed.get("resources", resources)
	kingdom_level = int(parsed.get("kingdom_level", kingdom_level))
	player_level = int(parsed.get("player_level", player_level))
	player_name = str(parsed.get("player_name", player_name))
	selected_hero = str(parsed.get("selected_hero", selected_hero))
	unlocked_chapters.assign(parsed.get("unlocked_chapters", unlocked_chapters))
	completed_quests.assign(parsed.get("completed_quests", completed_quests))
	army = parsed.get("army", army)
	resources_changed.emit()
	kingdom_changed.emit()
	return true
